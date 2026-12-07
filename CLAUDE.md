# sdl-dos-ports

The hub for porting SDL games to MS-DOS on the SDL3 DOS backend proven by
doskutsu (Cave Story). It holds the reusable DOS platform layer, port status
and the shared porting docs; each port lives in its own repo and vendors this
repo at `.sdl-dos-ports/` as a git subtree (older ports may use a submodule;
`scripts/new-port.sh`'s header says why subtree is the default).
`plans/` is gitignored planning input; `plans/SDL_DOS_PORTING_PROGRAM.md` is
the original rationale, read it before a structural change.

## What lives here

- Here: `shared/` (SDL3-DOS patches, audio/MIDI backends, build fragments,
  DOSBox-X and probe tooling, agent charters, skill templates), `docs/`,
  `templates/`, `gallery/`, `ports.yaml` (backlog + status), and the `sdldos`
  Claude Code plugin (`.claude-plugin/`, `skills/` symlinks into
  `shared/skills/`). Any skill change must bump `version` in
  `.claude-plugin/plugin.json`, or installed copies never see it (see
  `shared/skills/README.md`).
- Not here: game source, vendored engines, game assets, a port's build output.

## Starting a new port

Use `/sdldos:port`. In short: pick or add a `ports.yaml` candidate with a
pinned, verified upstream (never a guessed URL); run
`scripts/new-port.sh <name>`; set `dos_status: RESEARCH` and `port_repo_url`
in a hub commit; then follow the slice order compile -> video -> input ->
filesystem -> audio -> gameplay -> optimization, locally in DOSBox-X first
(`shared/skills/dos-emulator-workflow/`), with no giant first patch.

## Rules for `shared/` (every port inherits it on its next pin bump)

1. Nothing game-specific: ask "would every port want this?", or it belongs in that port's repo.
2. Keep DOS behaviour explicit behind `#ifdef __DJGPP__` (or a project-wide DOS macro), never hidden in a generic path.
3. Preserve upstream source: vendor by pinned SHA plus a `git format-patch` series, one concern per patch (`docs/patch-conventions.md`).
4. Use the neutral hint/log prefix from `docs/patch-conventions.md`, never a single port's (`SDL_HINT_DOSKUTSU_*`).
5. Build after every meaningful change and validate under DOSBox-X: a host build is not a DOS build.
6. Add no dependency casually: each one becomes a portability project for every port.
7. DJGPP limits apply: binary `fopen`, 32-bit `size_t`, `stubedit` stack sizing, no SIMD outside `NOSIMD_FLAGS`, no shared libraries, ASCII-only source.

## Never

- **Never contribute upstream:** no PRs, issues, bug reports or list posts to SDL, SDL_mixer, SDL_image, any game engine, DOSBox-X, 86Box or any other third-party project, from the hub or any port. The freedom to patch is worth more than upstream alignment (`shared/patches/sdl3-dos/README.md`). The owner's own tools, such as vcctrl, are not "upstream".
- **Never guess a license:** `upstream_license` stays `null` and `upstream_license_verified: false` until someone has read the LICENSE/COPYING file at the pinned revision (`docs/licensing.md`).
- **Never commit game data:** no commercial or copyrighted game data, proprietary fonts or music, here or in any port. Screenshots of a port are fine. Every port needs its own `LICENSE-REVIEW.md` before release packaging.
- **Never commit private values:** the hub is public and every port vendors it, so no tailnet names, LAN addresses, pass paths, session links or internal paths (owner rule 01M98JSSAM). The pre-push leakcheck enforces this; use `example.ts.net` and `192.0.2.x` as placeholders.

## Real hardware and QA

Real hardware (via vcctrl, `docs/hardware-testing.md`) is the authoritative
result; DOSBox-X and 86Box are regression gates, not a substitute. Make no
performance claim without a measurement, and record results in
`templates/BENCHMARK.md`'s format against `HARDWARE.md`'s matrix. A
multi-session hardware campaign runs as the self-driving loop in
`shared/skills/benchmark/references/self-driving-loop.md` (skeleton:
`templates/PORT-PLAN.md`).

## Agent rules

- Inspect the pinned upstream revision before proposing a patch, never from memory.
- Keep changes in narrow, buildable slices and commit after each one.
