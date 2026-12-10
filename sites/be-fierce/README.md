# Be Fierce website and Fierce Polly

Static site for **be-fierce.com**: the new homepage, About, Privacy and Accessibility pages,
and **Fierce Polly**, an original 3D endless platform game. Built with Vite and TypeScript;
the game uses Three.js. Output is plain static files for the existing S3 bucket and
CloudFront distribution. No servers, no new AWS resources.

The NFL Predictor (`/nfl/`) and the classic Polly game (`/image/index.html`) are **not** in
this folder and are never touched by the build or the deploy script.

## Quick start

```bash
cd sites/be-fierce
npm ci
npm run dev          # http://localhost:5173
npm test             # unit tests + course simulations (no browser)
npm run build        # type check + production build to dist/
CHROME=/path/to/chrome npx playwright test   # browser tests against the build
```

`/nfl/data.json` and the personal photos under `/assets/` live only in production. Locally
the homepage shows its "could not load" message for the NFL preview; the browser tests
serve `tests/fixtures/data.json`, which is **test data only**.

## Routes

| Route | Source | Notes |
|---|---|---|
| `/` | `index.html`, `src/home/` | Cinematic homepage. No WebGL; parallax, embers and live NFL preview |
| `/fierce-polly/` | `fierce-polly/index.html`, `src/game/` | The game. Three.js loads only here |
| `/about/` | `about/index.html` | The personal content that used to be the homepage |
| `/privacy/`, `/accessibility/` | their `index.html` | Plain info pages |
| `/nfl/` | not here | Existing NFL Predictor, unchanged |

## Structure

```
src/styles/tokens.css   design tokens (colour, type, spacing, motion)
src/styles/base.css     nav, buttons, cards, footer, info pages
src/partials/           nav, footer, emblem and Polly SVG, injected at build time
src/shared/site.ts      mobile menu, reveal-on-scroll, reduced-motion helper
src/home/               homepage scripts (parallax, embers canvas, NFL preview)
src/game/               Fierce Polly
  rng.ts                seeded random numbers
  worlds.ts             the seven worlds and the difficulty curve
  physics.ts            player physics and jump reach (pure, tested)
  generator.ts          procedural course and traversability checks (pure, tested)
  game.ts               renderer, loop, scoring, camera, course window
  view.ts               chunk meshes with object pools
  polly3d.ts            the 3D Polly model and animations
  input.ts              keyboard, mouse camera, touch joystick and buttons
  audio.ts              synthesised sound effects (Web Audio)
  storage.ts, skins.ts  local records, settings, achievements, unlockable looks
  main.ts               menus, HUD, settings, WebGL check, lazy engine load
tests/unit/             vitest: generator, physics bot, NFL preview helpers
tests/e2e/              Playwright: every page, game controls, touch, long session
deploy/                 deploy.sh and rollback.sh (dry run by default)
scripts/                screenshot and social-image helpers
```

## Fierce Polly

**Controls.** WASD or arrows move, Space jumps, Shift sprints, E uses the stored power-up,
Escape pauses, R twice restarts, mouse drag turns the camera. On touch screens: a floating
joystick on the left half, JUMP, sprint and power-up buttons on the right (mirrored with the
left-handed setting), pause in the HUD. Page scrolling and gestures are blocked only while a
run is active or paused.

**Course generation.** The course is built in 50 m chunks from the run seed and the chunk
index, so a seed always gives the same course. Each chunk starts with a wide checkpoint
slab joined flush to the previous chunk, then mixes ground runs (hills and valleys), hops
between floating platforms, bridges and moving platforms. Every gap and rise between
required platforms is checked against the player's real jump reach
(`physics.ts: safeGap/safeRise`, 72% of the theoretical maximum); moving platforms are
checked at both ends of their motion. A chunk that fails is regenerated with gentler
settings. Spikes always leave a 1.6 m lane or are short enough to jump; enemies and spikes
stay out of landing zones and checkpoints.

**Worlds and difficulty.** A new world every 450 m: Fierce Forest, Lava Valley, Neon City,
Arctic Adventure (slippery), Sky Kingdom (floatier), Cosmic Frontier (low gravity), Fierce
Stadium, then the cycle repeats harder. Difficulty rises smoothly with distance
(`1 - e^(-d/2200)`), never in a step at a world boundary.

**Scoring.** 1 point per metre, 10 per coin, 50 per stomp, 25 per obstacle passed, 500 per
new world. A combo of coins, stomps and new platforms without a hit multiplies coin and
stomp points up to 4×. Personal bests, achievements and settings are stored in
`localStorage` only. There is no public leaderboard; client scores are never treated as
authoritative.

**Performance.** Fixed 120 Hz physics steps, object pools for every
chunk object, a bounded chunk window, shadow and particle quality presets, adaptive pixel
ratio in Auto mode, a 30 FPS Low mode, a slower render rate behind menus, a pause when the
tab is hidden, and WebGL context-loss handling. Browsers without WebGL get a message and a
link to classic Polly.

## Deploying

See `deploy/deploy.sh`. It is a dry run unless `--apply` is given, checks the AWS account
and refuses root credentials, never deletes, backs up every object it will overwrite and
writes HTML last. **Production deployment needs the owner's approval.**

```bash
npm ci && npm run build
deploy/deploy.sh              # review the plan
deploy/deploy.sh --apply      # deploy (after approval)
deploy/rollback.sh <timestamp> --apply
```

## Asset licensing

All artwork is original to this project: the emblem, the Polly redesign (based on the
existing Polly character in `assets/polly-character.svg` on the live site), the 3D model
built from primitives, the SVG scenery, the social images (`public/img/og-*.png`, rendered by
`scripts/make-og.mjs`) and all sound effects (synthesised in code). Fonts: Bebas Neue and
Inter, SIL Open Font License 1.1, self-hosted from the `@fontsource` packages. Three.js: MIT.
No third-party images, music or characters are used.
