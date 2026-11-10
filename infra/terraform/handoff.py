#!/usr/bin/env python3
"""Prepare or execute a retention-only CloudFormation to Terraform handoff."""
import argparse
import json
import os
import subprocess
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent
ACCOUNT = '856551316572'

def aws(*args):
    output = subprocess.check_output([
        'aws', *args, '--profile', 'keytouch-login', '--region', 'us-east-1',
        '--output', 'json', '--no-cli-pager'], text=True)
    return json.loads(output) if output.strip() else {}

def tf(directory, *args, capture=False):
    cmd = ['terraform', f'-chdir={directory}', *args]
    return subprocess.check_output(cmd, text=True) if capture else subprocess.check_call(cmd)

def check_plan(directory):
    plan = json.loads(tf(directory, 'show', '-json', 'import.tfplan', capture=True))
    manifest = json.loads((directory / 'manifest.json').read_text())
    expected = {r['address'] for r in manifest}
    changes = plan.get('resource_changes', [])
    imported = {r['address'] for r in changes if r['change'].get('importing')}
    if imported != expected:
        raise SystemExit(f'Import coverage mismatch: expected {len(expected)}, found {len(imported)}')
    unsafe = {r['address']: r['change']['actions'] for r in changes if r['change']['actions'] != ['no-op']}
    if unsafe:
        raise SystemExit(f'Refusing infrastructure changes: {unsafe}')
    print(f'Verified {len(imported)} imports with zero infrastructure changes.', flush=True)

def wait_changeset(stack, change):
    for _ in range(120):
        result = aws('cloudformation', 'describe-change-set', '--stack-name', stack, '--change-set-name', change, '--include-property-values')
        if result['Status'] == 'CREATE_COMPLETE':
            return result
        if result['Status'] == 'FAILED':
            raise SystemExit(result.get('StatusReason', 'Change set failed'))
        time.sleep(3)
    raise SystemExit('Timed out waiting for change set')

def check_changeset(result):
    for entry in result.get('Changes', []):
        resource = entry['ResourceChange']
        scopes = set(resource.get('Scope', []))
        if resource['Action'] != 'Modify' or resource.get('Replacement', 'False') != 'False':
            raise SystemExit(f'Refusing resource replacement/removal: {resource}')
        if scopes - {'DeletionPolicy', 'UpdateReplacePolicy'}:
            raise SystemExit(f'Refusing property changes in retention update: {resource}')

def main():
    os.umask(0o077)
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action', choices=['prepare', 'execute'])
    parser.add_argument('environment', choices=['staging', 'prod'])
    args = parser.parse_args()
    env = args.environment
    directory = ROOT / env
    snapshot = directory / '.migration'
    stack = f'keytouch-cards-{env}'
    if aws('sts', 'get-caller-identity')['Account'] != ACCOUNT:
        raise SystemExit('Wrong AWS account')
    check_plan(directory)
    retained = json.loads((snapshot / 'retain.json').read_text())
    expected_ids = {r['LogicalResourceId']: r['PhysicalResourceId'] for r in json.loads((snapshot / 'resources.json').read_text())['StackResourceSummaries']}
    if set(retained['Resources']) != set(expected_ids):
        raise SystemExit('Retention coverage mismatch')
    if any(r.get('DeletionPolicy') != 'Retain' or r.get('UpdateReplacePolicy') != 'Retain' for r in retained['Resources'].values()):
        raise SystemExit('Every resource must have Retain policies')
    if args.action == 'prepare':
        current = aws('cloudformation', 'get-template', '--stack-name', stack)
        original = json.loads((snapshot / 'template.json').read_text())
        if current['TemplateBody'] != original['TemplateBody']:
            raise SystemExit('CloudFormation template changed since discovery')
        aws('cloudformation', 'validate-template', '--template-body', f'file://{snapshot / "retain.json"}')
        details = json.loads((snapshot / 'stack.json').read_text())['Stacks'][0]
        parameters = [{'ParameterKey': p['ParameterKey'], 'UsePreviousValue': True} for p in details.get('Parameters', [])]
        change = f'terraform-retain-{int(time.time())}'
        aws('cloudformation', 'create-change-set', '--stack-name', stack,
            '--change-set-name', change, '--change-set-type', 'UPDATE',
            '--description', 'Retain every resource for Terraform ownership handoff; no property changes',
            '--template-body', f'file://{snapshot / "retain.json"}',
            '--parameters', json.dumps(parameters), '--capabilities', 'CAPABILITY_NAMED_IAM')
        result = wait_changeset(stack, change)
        (snapshot / 'retention-change-set.json').write_text(json.dumps(result, indent=2) + '\n')
        check_changeset(result)
        print(f'Prepared retention-only change set {change} for {stack}.', flush=True)
        return
    saved = json.loads((snapshot / 'retention-change-set.json').read_text())
    change = saved['ChangeSetId']
    live = aws('cloudformation', 'describe-change-set', '--stack-name', stack, '--change-set-name', change, '--include-property-values')
    check_changeset(live)
    if live['ExecutionStatus'] != 'AVAILABLE':
        raise SystemExit(f'Change set is not available: {live["ExecutionStatus"]}')
    # Freshly refresh and validate immediately before any cloud mutation.
    tf(directory, 'plan', '-out=import.tfplan', '-input=false', '-no-color')
    check_plan(directory)
    print(f'Applying Retain policies to {stack}.', flush=True)
    aws('cloudformation', 'execute-change-set', '--stack-name', stack, '--change-set-name', change)
    aws('cloudformation', 'wait', 'stack-update-complete', '--stack-name', stack)
    current = aws('cloudformation', 'get-template', '--stack-name', stack)['TemplateBody']
    if isinstance(current, str):
        current = json.loads(current)
    if current != retained:
        raise SystemExit('Live retention template does not exactly match the reviewed template; stopping')
    actual = aws('cloudformation', 'list-stack-resources', '--stack-name', stack)['StackResourceSummaries']
    if {r['LogicalResourceId']: r['PhysicalResourceId'] for r in actual} != expected_ids:
        raise SystemExit('Live resource IDs changed; stopping')
    print(f'Importing {stack} into Terraform state.', flush=True)
    tf(directory, 'apply', '-input=false', '-no-color', 'import.tfplan')
    state = json.loads(tf(directory, 'show', '-json', capture=True))
    addresses = {r['address'] for r in state['values']['root_module']['resources']}
    expected = {r['address'] for r in json.loads((directory / 'manifest.json').read_text())}
    if addresses != expected:
        raise SystemExit('Terraform state coverage mismatch; keeping the retained CloudFormation stack')
    # Keep an independent state snapshot before releasing CloudFormation ownership.
    (snapshot / 'imported.tfstate').write_text(tf(directory, 'state', 'pull', capture=True))
    print(f'Removing {stack} stack record; ALL resources have verified Retain policies.', flush=True)
    aws('cloudformation', 'delete-stack', '--stack-name', saved['StackId'])
    aws('cloudformation', 'wait', 'stack-delete-complete', '--stack-name', saved['StackId'])
    events = aws('cloudformation', 'describe-stack-events', '--stack-name', saved['StackId'])
    (snapshot / 'handoff-events.json').write_text(json.dumps(events, indent=2) + '\n')
    tf(directory, 'plan', '-detailed-exitcode', '-input=false', '-no-color')
    (snapshot / 'COMPLETE').write_text(f'{stack}: imported and CloudFormation ownership released\n')
    print(f'{stack}: migration complete; post-migration Terraform plan has no changes.', flush=True)

if __name__ == '__main__':
    main()
