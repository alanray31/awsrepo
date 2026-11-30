#!/usr/bin/env bash
# Tests the deployment safeguards with fake terraform and aws commands.
# Never contacts AWS or a real Terraform backend.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/bin"

cat >"$tmp/bin/terraform" <<'STUB'
#!/usr/bin/env bash
case " $* " in
  *" show "*) cat "$FAKE_PLAN" ;;
  *" apply "*) touch "$FAKE_APPLIED" ;;
esac
STUB
cat >"$tmp/bin/aws" <<'STUB'
#!/usr/bin/env bash
echo "$FAKE_ACCOUNT"
STUB
chmod +x "$tmp/bin/terraform" "$tmp/bin/aws"

export PATH="$tmp/bin:$PATH" FAKE_PLAN="$tmp/plan.json" FAKE_APPLIED="$tmp/applied"
export FAKE_ACCOUNT=111111111111 EXPECTED_AWS_ACCOUNT_ID=111111111111 TF_STATE_BUCKET=fake
unset GITHUB_STEP_SUMMARY

# make_plan ACTIONS_JSON VALUE
make_plan() {
  jq -n --argjson actions "$1" --arg value "$2" \
    '{resource_changes: [{address: "test.example", change: {actions: $actions, before: null, after: {value: $value}}}]}' \
    >"$FAKE_PLAN"
}

fingerprint() {
  "$root/scripts/plan.sh" dev | sed -n 's/^Plan fingerprint: //p'
}

# refuses NAME EXPECTED_MESSAGE COMMAND...
refuses() {
  local name="$1" message="$2" output
  shift 2
  rm -f "$FAKE_APPLIED"
  if output="$("$@" 2>&1)"; then
    echo "FAIL: $name (command succeeded)"
    exit 1
  fi
  [[ "$output" == *"$message"* ]] || { echo "FAIL: $name (unexpected error: $output)"; exit 1; }
  [[ ! -e "$FAKE_APPLIED" ]] || { echo "FAIL: $name (apply ran)"; exit 1; }
  echo "PASS: $name"
}

make_plan '["create"]' hidden-value
good="$(fingerprint)"

refuses "rejects prod" "Only 'dev'" "$root/scripts/deploy.sh" prod "$good"
refuses "rejects staging plans" "Only 'dev'" "$root/scripts/plan.sh" staging
refuses "requires a fingerprint" "64-character" "$root/scripts/deploy.sh" dev
refuses "rejects the wrong account" "but expected" \
  env FAKE_ACCOUNT=222222222222 "$root/scripts/deploy.sh" dev "$good"

make_plan '["create"]' changed-value
refuses "rejects a plan whose values changed" "has changed" "$root/scripts/deploy.sh" dev "$good"

for actions in '["delete"]' '["delete","create"]' '["create","delete"]' '["forget"]'; do
  make_plan "$actions" hidden-value
  refuses "rejects actions $actions" "Refusing to apply" "$root/scripts/deploy.sh" dev "$(fingerprint)"
done

make_plan '["create"]' hidden-value
output="$("$root/scripts/plan.sh" dev)"
[[ "$output" != *hidden-value* ]] || { echo "FAIL: plan output exposes values"; exit 1; }
echo "PASS: plan output hides values"

rm -f "$FAKE_APPLIED"
"$root/scripts/deploy.sh" dev "$good" >/dev/null
[[ -e "$FAKE_APPLIED" ]] || { echo "FAIL: the reviewed plan was not applied"; exit 1; }
echo "PASS: applies a reviewed, unchanged plan"
echo "All safeguard tests passed."
