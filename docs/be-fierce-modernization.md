# Be Fierce modernization: batch 1 report

Branch `feature/be-fierce-modernization` · base `main` at `15db485` · December 9, 2026

## Summary

Batch 1 delivers the new design system, the cinematic homepage, About, Privacy and
Accessibility pages, and **Fierce Polly**, a complete 3D endless platform game, as a static
build in `sites/be-fierce/`. Everything is tested locally. **Nothing has been deployed and
no AWS or Terraform change has been made.** The NFL Predictor redesign is batch 2.

## Discovery

| Item | Finding |
|---|---|
| Repository | `alanray31/awsrepo`, default branch `main`. Holds Keytouch Terraform (`infra/terraform/`) and the dev platform pipeline (`terraform/`). No Be Fierce site code before this branch |
| AWS identity | Account `856551316572` verified with STS. The AWS connector used here signs in as IAM user `alanray`, **not** the approved `alanray-admin` Identity Center profile, so only read-only calls were made |
| Be Fierce Terraform | State at `s3://tfstate-856551316572-us-east-1/be-fierce.com/terraform.tfstate` manages the ACM certificate, its validation, the www redirect CloudFront function, a deploy IAM role and policy, two Route 53 records and an archive bucket. Its configuration files are **not in this repository** |
| Not in Terraform | Site bucket `be-fierce.com` (versioned) and CloudFront `E6YH1B970LP8F`; NFL backend is CloudFormation stack `nfl-predictor-prod` |
| Hosting | CloudFront with Origin Access Control to S3, default root object `index.html`, no CloudFront function for folder indexes. Folders such as `/nfl/` work because a copy of the page is stored under the key `nfl/`. The deploy script uses the same pattern |
| Live homepage | Personal portfolio for Alan Fleming plus an NFL feature block. Its content now lives at `/about/` |
| Polly | The original Polly is a hairless cat (`assets/polly-character.svg`). The classic game is at `/image/index.html#game-section`, and `/polly/` redirects there. `/Polly/index.html` is an old homepage variant. All are left as they are. No `/fierce-polly/` existed |
| NFL Predictor | Static app at `/nfl/` reading `/nfl/data.json` (Elo model `elo-1.6`, hourly refresh Lambda, locked picks, graded record, backtests). Untouched |

## What was built

**Design system** (`src/styles/tokens.css`, `base.css`): obsidian, graphite, silver, the
maroon of the original FIERCE SPORTS mark, electric orange and red accents; self-hosted Bebas
Neue and Inter; spacing, radius and motion tokens with reduced-motion overrides; shared nav
with mobile menu, buttons, cards, skeletons and footer as build-time partials.

**Homepage**: full-screen hero with three parallax layers (light beams, stadium silhouette
and light towers, the foreground logo), canvas embers that pause off-screen, a vector
emblem and metallic wordmark with entrance animation and cursor tilt on desktop. Sections:
NFL Predictor (live upcoming matchups from `/nfl/data.json`, loaded only when the section
nears view, with feed age and model version, and a clear message if the feed is down);
Fierce Polly (interactive Polly that tracks the pointer and jumps on tap, an animated
gameplay strip, your real best score); ecosystem cards; community (personal bests and
achievements from this device; leaderboards marked "Coming soon" with no invented data);
footer. No player counts, testimonials or statistics are invented.

**Fierce Polly**: see `sites/be-fierce/README.md` for controls, generation, worlds, scoring
and performance design. Seven worlds, moving platforms, bridges, hills and valleys, four
power-ups, seven original enemy types, spikes, checkpoints, 3 lives, combos, ten
achievements, four unlockable looks, start, pause, confirm-restart, game-over and settings
screens, keyboard, mouse camera and multi-touch controls, sound, vibration, quality presets
and full screen.

## Tests executed (all passing)

| Suite | Result |
|---|---|
| TypeScript strict type check | Pass |
| Course generator: 200 seeds × 57 chunks (1.5 world cycles) | 19,000 chunks, 119,764 required platforms, 0 unreachable |
| Physics bot: the real integrator jumps every hop of 25 seeds × 3.5 km, both ends of every moving platform | 9,868 hops, 0 failures |
| Physics: max allowed gap at every world gravity; over-long gap fails; step-up; walls; riding movers | Pass |
| NFL preview helpers | Pass |
| Playwright desktop + Pixel 7 (26 tests): every page loads with no console errors and no horizontal overflow; homepage never requests Three.js; live matchups render; feed outage handled; links resolve; keyboard reach; mobile menu; reduced motion stops the animation loop; game start, movement, jump, scoring; pause, resume and confirmed restart; two-finger touch play without page scroll | 26 passed, 6 skipped (device-specific) |
| Long session: 70 chunks (3.5 km) through all 7 worlds | Chunk window stays 4–5; geometries 41 → 73 (first use of each world's models); no texture growth; no errors |
| `npm audit` | 0 vulnerabilities (vitest upgraded to 5.1.2, released Nov 25) |
| `actionlint`, Checkov (GitHub Actions) | Pass (136 checks, 0 failed) |
| `shellcheck` on deploy scripts | Pass |
| `make check` | **Not run in full**: terraform, tflint and trivy aren't installed in this workspace. No Terraform files changed |

## Measurements (local production build, Lighthouse 12, headless Chrome, no GPU)

| Page | Mobile perf / a11y / BP / SEO | Desktop | LCP (mobile) | CLS | TBT |
|---|---|---|---|---|---|
| `/` | 100 / 100 / 100 / 100 | 100 / 100 / 100 / 100 | 1.5 s | 0–0.05 | 0–60 ms |
| `/about/` | 99 / 100 / 100 / 92* | 100 / 100 / 100 / 92* | 1.7 s | 0.05 | 0 ms |
| `/fierce-polly/` | 88 / 100 / 100 / 100 | 70 / 100 / 100 / 100 | 2.5 s | 0 | 370 ms / 18.5 s |

\*Measured before `robots.txt` was added; that was the only SEO failure.
Photos were stubbed in this environment, so `/about/` LCP on the live site will depend on the
existing 977 KB `alan-hero.jpeg`.

The game's desktop TBT comes from WebGL running in software (SwiftShader) in this sandbox,
which has no GPU; frame rates here (about 30 FPS at reduced resolution) say nothing about real
devices. **Game performance on real iPhone, iPad, Android and desktop hardware has not been
measured yet.** Homepage JS: about 12 KB gzipped; Three.js chunk (game only): 124 KB gzipped.

## Proposed infrastructure changes (not made; need approval)

None of these are required to ship batch 1.

1. **Find the be-fierce Terraform configuration.** The state exists but the `.tf` files
   aren't in `awsrepo`. Once located (or recreated and committed), import
   `aws_s3_bucket.be-fierce.com` and `aws_cloudfront_distribution.E6YH1B970LP8F` with
   `import` blocks and confirm a no-change plan before any edit.
2. **Security headers**: attach a response headers policy (HSTS, nosniff, Referrer-Policy,
   frame-ancestors). Start CSP in report-only mode, because the classic Polly game and
   older pages may use inline scripts.
3. **Custom error responses**: map 403/404 to `/Error.html` with status 404 (the page
   exists but isn't wired up, so missing pages show an S3 XML error).
4. **Remove the unused origin** `be-fierce.com.s3…` with origin path `/BE-FIERCE.COM` and no OAC.
5. **Turn on S3 Block Public Access** for `be-fierce.com`. Compatible with the current
   CloudFront-only bucket policy.
6. **Optional folder-index CloudFront function** so `/about/` works without duplicate keys.
7. **GitHub OIDC deploy role** for the site with write access limited to the new paths,
   so releases can run from Actions instead of a laptop.

Estimated incremental AWS cost of batch 1: about 1.4 MB more storage and roughly 140 KB
gzipped transfer per game visit. Under $1 a month at current traffic. No new services.

## Security findings

* Publicly reachable through CloudFront today, though not linked from the site: a 28 MB AWS
  SysOps course PDF in `image/`, the NFL predictor release source and deploy script under
  `assets/Be fiercely/`, root `deploy.sh` and `README.txt`, old HTML backups. Recommend
  moving them to `sites-archive-856551316572-us-east-1` (needs approval; it removes them
  from the site bucket).
* The AWS connector signs in as a long-lived IAM user; earlier notes say `alanray` had no
  MFA. Recommend reconnecting with the `alanray-admin` Identity Center profile.
* The new pages make no third-party requests and store only game records in
  `localStorage`. No secrets in the code; the test fixture is labelled test data.

## Imagery audit

| Asset | Status |
|---|---|
| `image/Befierce` (FIERCE SPORTS logo, 985×1309 JPEG with diagonal text) | Kept; its palette and wordmark inspired a new vector emblem. The original stays in the bucket |
| `assets/alan-hero.jpeg` 977 KB, `alan-profile.jpeg` 270 KB, `maggie.jpeg` 325 KB | Used on `/about/` with dimensions and lazy loading. **Recommend** AVIF/WebP versions at 640/1280 px (needs the originals; not converted here) |
| `image/IMG_045x.jpeg`, `BrooksSlab1`, `Mahommesrc`, `JudeA` (8.4 MB) | Not used by the new pages. The large ones should be resized if still used by `/image/index.html` |
| New | `brand/emblem.svg`, inline SVG scenery and Polly, `img/og-home.png`, `img/og-polly.png` (original, generated in code) |

## Production readiness

**Ready for staging review, not yet for production sign-off.** Before release:
1. Your approval of the design and of replacing the homepage (the old homepage is backed
   up by the deploy script and its content is on `/about/`).
2. Real-device play tests (iPhone Safari, Android Chrome, a desktop GPU).
3. AWS access through `alanray-admin`.
4. A contact address to publish (none was verified, so no contact link is shown).

## Rollback

`deploy/deploy.sh --apply` copies every object it will overwrite to
`s3://be-fierce.com/deployment-backups/<timestamp>/` first, and the bucket is versioned.
`deploy/rollback.sh <timestamp> --apply` restores them and invalidates CloudFront. New files
from the deploy are listed, not deleted.

## Batch 2 backlog

1. NFL Predictor redesign on the shared design system: matchup explorer with comparison
   charts, QB and injury impact, weather, calibration and Brier/log-loss views from data
   already in `data.json`. Keep the model, the data and the history unchanged.
2. Infrastructure items 1–7 above, through a reviewed Terraform plan.
3. Responsive AVIF/WebP photos; staging environment; Lighthouse CI.
4. Game: configurable key bindings, gamepad, optional music, an accessible assist mode, and
   a server-validated leaderboard only if wanted (rate-limited, verified scores marked).
