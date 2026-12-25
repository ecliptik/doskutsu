# Changelog

All notable changes to DOSKUTSU are documented here. Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), versioning follows [Semantic Versioning](https://semver.org/).

Per-wave performance detail, measurement logs, and analysis live in the project's
internal docs and git history; this file keeps the user-facing summary.

## [Unreleased]

### Fixed

- **The last fight against the Undead Core shows its hits to the end.** Once
  Misery had fallen, the damage numbers and the smoke of your hits on the Core
  were missing. They are back; the fight itself is the same.
- **The game could hang when somebody took the weapon you had just put away.**
  It happened if you switched weapons and started the talk within a tenth of a
  second, for example at the gunsmith's with the Polar Star. We have seen it
  in DOSBox-X, with 1.8.4 too.
- **The room behind the pause menu is dark again and stands still.** With 256
  colours the darkening was missing, and enemies that had just been hit went
  on shaking behind the menu.
- **The Blade at level 3 puts its star where it hits.** The star of a slash's
  last hit could appear somewhere else.
- **Ironhead shows the right picture when he is beaten.** For a few moments
  right after the last hit he was drawn wrongly, a few pixels off. The smoke
  covers much of it.
- **Small hopping critters look the right way at the top of a jump.** What they
  showed there depended on memory, and so did the blocks that count down and
  blow up.
- **Short key taps count on slow machines.** A tap that began and ended within
  one slow frame was lost.

### Changed

- **Faster drawing and room changes.** The game does less work per picture and
  per object, copies whole tiles in one go, draws the backdrop only where it
  shows, and no longer draws a picture when nothing has moved on.
- **Gravis UltraSound:** the instruments stay on the card between songs, so a
  new song should no longer stop the game for seconds. Tested in DOSBox-X only.

### Removed

- **Options > Graphics > Lights, with 256 colours.** Lights needs see-through
  drawing, which the 256-colour picture does not have. Switched on, it showed
  nothing and only slowed the game down. A saved "on" is kept in
  `SETTINGS.DAT` and counts again with 16-bit colour.

Also: a few places that read memory they should not have are repaired. We found
them with memory checkers and have not seen them do harm.

## [1.8.5] - 2026-12-25

One repair: closing Options could end the game.

### Fixed

- **Closing Options could end the game.** If you opened Options from the pause
  menu and went straight back into play, the game could drop to DOS without a
  message, or the whole computer could hang. Everything since your last save
  was gone. It happens when the computer draws the last picture of the menu
  and saves the settings in less than a fiftieth of a second. A fast machine
  or a disk cache makes that more likely. In DOSBox-X at high speed 1.8.4
  broke off every time we tried it, and 1.6.3 and 1.8.3 did it too; going by
  the source, every release since 1.0.0 has the fault. Nobody has
  reported it, and we have not seen it on a real machine.

As before, one black picture is drawn when the pause menu closes. After
Options there could be several; now it is one there too.

Your saves and settings work as before.

### Tested

- In DOSBox-X only. This release has not been tried on a real machine.
- Closing Options in three ways, 20 times each, at two speeds: 1.8.4 broke
  off 120 times out of 120, this release never. At a slow setting 1.8.4 did
  it once too.
- Ten closings in each of three rooms, one of them the Core under water:
  nothing of the menu stays on the screen, and the game goes on as in 1.8.4
  when that doesn't break off.
- A setting changed during play is still in the settings file afterwards.
- Eight recorded games: the same as in 1.8.4 at every step. Five of them
  again with a sound card in the emulator: the same.
- Under MS-DOS 6.22 on a copy of a real machine's disk: a save made with
  1.8.4 loads, and saving, a new game, the pause menu and quitting work.
- Not tested: a real machine, and the music by ear.

## [1.8.4] - 2026-12-24

The Core fight can be seen again. Two smaller repairs: what another program
left in memory no longer slows the start or changes small details in the game.

### Fixed

- **Under water the Core fight was black.** When the water rises in the
  Core, everything below the surface disappeared: the boss, Curly, your
  own character and the room. Only the damage numbers were left. The game
  also ran in slow motion for as long as the water was up. The water is
  now see-through, as in the original, and drawing it no longer holds
  the game up: in DOSBox-X, the fight up to the first high water took
  about a minute and a half instead of more than six. Every release since
  1.0.0 has this fault. The Dark Place, the room before the Core, uses the
  same water.
  `SDL_HINT_DOS_PATTERN_FAST=0` brings the old drawing back.
- **Starting the game could take much longer than usual.** DOSKUTSU read
  the clock with settings that the program before it had left in memory.
  With an unlucky leftover, loading took about 15 seconds longer in our
  test, and the date in the log was wrong. The game now uses the time
  DOS shows. If you set `TZ` yourself, it still counts.
- **Small things could behave differently from one start to the next.**
  This also came from what the program before had left in memory. The most
  our recorded games showed was a puff of smoke that drifted differently
  and two small objects that disappeared a moment earlier or later.
  Your character's position and health were never affected.

Your saves and settings work as before.

### Tested

- In DOSBox-X only. This release has not been tried on a real machine.
- The Core fight, played from a recording from the first shot to the end
  of the boss and a little beyond, with the water rising and full. The
  sound was recorded too, and it is there from start to end.
- The water compared with NXEngine-evo on Linux: same pattern, same
  colours, and the room, the boss and Curly visible behind it.
- Six other recorded games and the Core fight up to the high water, with
  a sound card in the emulator: the game ran the same as in 1.8.3.
- All these recordings again after three programs that fill the memory,
  this time without a sound card: the same every time.
- Under MS-DOS 6.22 on a copy of a real machine's disk: the start, a
  save made with 1.8.3, and saving again.
- Not tested: a real machine, and how fast the Core fight now runs there.

## [1.8.3] - 2026-12-22

Safer saves: a full or write-protected disk no longer costs you a save or
your settings. The game also keeps its timing on slow PCs.

### Fixed

- **A failed save no longer costs you the old one.** The game wrote over
  the only copy and never checked the result, so a full or
  write-protected disk destroyed the save while the game said "Game
  saved." It now writes the new save beside the old one and swaps them
  only when the new one is complete. If the game stops in between, it
  finds the good copy the next time. Save files themselves are unchanged.
  With a disk cache that delays writes, such as SMARTDRV with write-behind
  on, a power cut can still cost data; this was not tested.
- **You are told when a save fails.** The save screen stays open and says
  so, and you can try again or pick another slot.
- **A damaged or missing save no longer ends the game.** Loading one takes
  you back to the title screen, and a damaged save shows as an empty slot.
- **Your options and controls survive a failed write too.** The game's
  `settings.dat` is now written the same safe way.
- **Options > Sound no longer ends the game when sound is disabled in
  SETUP.**
- **SETUP keeps your old settings when it can't save.** A full or
  write-protected disk used to leave an empty `DOSKUTSU.CFG`, and SETUP
  then exited and lost your changes. The old file now stays, and SETUP
  returns to its menu so you can try again. If SETUP is stopped in the
  middle of a save, SETUP and the game both still find the old settings.
- **"Auto-detect best settings" asks before it replaces your settings.**
  It also resets keys, the joystick and the sound card.
- **Three timers no longer depend on the machine's speed.** On a slow PC,
  enemies stayed in their "just hit" state too long, the old room ran for
  up to four more steps after you entered a door, and the room name stayed
  up for longer than its 2.4 seconds. All three now follow the game's
  fixed 50 steps a second. On a machine that draws all 50 frames a second
  nothing changes.
  `SDL_HINT_DOS_SHAKE_FT=0`, `SDL_HINT_DOS_CATCHUP_STAGE_STOP=0` and
  `SDL_HINT_DOS_MAPNAME_FT=0` bring back the old behaviour, one by one.

### Added

- `DOS_PORT_TAS_STATEHASH=FILE` records the game state at every step, to
  check that two replays of the same input really match. Off by default.

### Tested

- On a Gateway 2000 with a Pentium OverDrive 83, an ATI Mach64 and a
  PicoGUS in Sound Blaster mode: two recorded replays, twice each (50.3
  and 50.4 fps in one, 42.8 fps both times in the other), a save, loading
  it after a restart, and a change in SETUP. No errors in the logs. The
  new timing code costs no speed: with it on and off in turns, four runs
  each way per replay, the difference was within the noise.
- In DOSBox-X and in a test on the build machine: saving with a full
  disk, with a read-only file, and with a stop after every step of a save.
- Not tested: a real power cut, and the timing changes on a real 486.

## [1.8.2] - 2026-12-21

Fixes the inventory screen. Nothing else about the game changes.

### Fixed

- **The inventory opens again.** Pressing the inventory key (Q) opened the
  inventory and closed it again at once, because the same key press was
  counted a second time when the game switched screens. A tap or a longer
  press now opens it, and a second press closes it.
  From the source, every release from 1.0.0 to 1.8.1 has this fault; it was
  seen in the two that were tested, 1.6.3 and 1.8.1. The map key was never
  affected.
  `SDL_HINT_DOS_MODE_KEY_HANDOVER=0` brings back the old behaviour for
  comparison.

## [1.8.1] - 2026-12-17

Fixes the mid-room stutter listed as a known issue in 1.8.0, and makes
plain play a little faster. Nothing else about the game changes.

### Fixed

- **Short stutters mid-room.** During play the game no longer writes to
  the disk at all. Log lines are held in memory and written out when a
  stage loads and when the game exits; warnings and errors are still
  written at once, and every line is written straight through until the
  first stage loads, so a crash at startup still leaves a full log. The
  periodic rendering and audio log lines are now written only for a
  tagged diagnostic run (`DOS_PORT_LOG_TAG`) or with
  `DOS_PORT_LOG_VERBOSE=1`. `DOS_PORT_LOG_SYNC=1` brings back per-line
  writes for debugging a hang.

### Added

- **Frame-time statistics in the run manifest.** A tagged run (or
  `DOS_PORT_FRAMESTATS=1`) keeps a frame-time histogram in memory and
  reports it once at exit: pauses over 150 and 300 ms, the longest frame,
  percentiles and the 16 worst frames, with stage loads counted apart
  from play.

### Performance

Measured on the same Gateway 2000 machine with a Pentium OverDrive 83 in
place of the 486DX2-66, in one session of four blocks that ran every
variant once, with the verdict thresholds written down before the run.
Average frames per second over the same recorded input replay:

| Variant | fps (four runs) | Mean |
|---|---|---|
| This release | 50.60 50.71 51.08 50.70 | 50.77 |
| This release, per-line log writes (`DOS_PORT_LOG_SYNC=1`) | 48.17 48.27 48.12 48.30 | 48.22 |
| This release, untagged, as for normal play | 51.00 | |

The fix is worth +2.55 fps (every block +2.39 or more). Pauses of 150 ms
or more during play:
- With per-line writes: 9-18 per run, the longest 311-323 ms.
- With this release: none in any run. The longest gameplay frame was
  40-50 ms, and 39 ms in the untagged run.

Stage loads themselves still take 0.5-0.7 s, as before.

The same session also checked 1.8.0's choices on this faster CPU:
- The two default-on rendering levers are worth +6.39 fps.
- The 486 build is 2.35 fps faster than Pentium tuning.

These numbers are not comparable with 1.8.0's DX2-66 figures, which were
taken with the old per-line logging.

## [1.8.0] - 2026-12-16

Faster on 486-class machines. The game binary changes from 1.7.0; nothing
outside rendering speed behaves differently. Both new defaults draw exactly
the same pixels as before.

### Changed

- **Two rendering levers are now on by default.** The gameplay screen was
  cleared twice per frame and is now cleared once (patch 0330), and fully
  opaque 16x16 map tiles are copied as whole words instead of pixel by
  pixel (patch 0316). Both were proven byte-identical before they were
  measured. `SDL_HINT_DOS_SINGLE_CLEAR=0` or `SDL_HINT_DOS_TILE_DWORD_COPY=0`
  turns either one back off.
- **The game is now built for the 486.** The engine and SDL3 were compiled
  with Pentium instruction scheduling (`-mtune=pentium`); they now use
  `-march=i486 -mtune=i486`. The instruction set is unchanged, so every
  machine that ran 1.7.0 runs 1.8.0.

### Performance

Measured on a real 486DX2-66 with an ATI Mach64 card in one session of
paired blocks: four blocks, each running all three builds once, with the
ship thresholds written down before any data was taken. Average frames per
second over the same recorded input replay:

| Build | fps | Gain |
|---|---|---|
| 1.7.0 defaults | 25.71 | |
| + both levers | 28.54 | +2.83 (every block +2.67 or more) |
| + 486 build (this release) | 31.21 | +2.67 more (every block +2.47 or more) |

That is +5.5 fps, or +21%, over 1.7.0. These runs had the game's own
diagnostic logging on, which costs some speed by itself (see below), so
plain play should be at least this fast. The ranking of the three builds
holds either way.

### Known issues

- **Short stutters mid-room on some machines.** The game's diagnostic log
  writes each line straight through to the disk (on a CF card, a commit
  can take 150-500 ms), and a few periodic log lines are written during
  play. On the test machine this caused 9-20 pauses of 150 ms or more in
  each 2.5-minute replay, 4-8 a minute, the longest 270-570 ms. A fix that holds log lines in memory
  until a stage loads or the game exits is in progress and will ship as
  its own release.

## [1.7.0] - 2026-08-26

Mach64 compatibility-card performance. The game binary changes from 1.6.5;
nothing outside rendering behaves differently, and every new lever is
inert or default-behavior-preserving unless noted.

### Fixed

- **The ATI Mach64 card missed the ~30 fps performance target by 2.4 fps.**
  A real-hardware occlusion census found that 78-93% of the background
  tile layer's drawn tiles are fully transparent during ordinary gameplay
  -- the game was blitting them anyway. The background tile loop now
  skips any tile whose pixels are entirely the transparent colorkey,
  computed once per map load; this is a byte-identical no-op (proven via
  tick-locked frame comparison, on both the title screen and live
  gameplay) rather than a visual change. Measured on real Mach64
  hardware: 27.3 -> 30.4 fps, clearing the target. This lever is not
  specific to the Mach64 -- it applies to every supported video card.
  (Patch 0328, on by default; `SDL_HINT_DOS_BG_BLANK_SKIP=0`
  disables it if ever needed.)

## [1.6.5] - 2026-08-06

TAS record/replay correctness. The game binary changes from 1.6.4; nothing
outside TAS behaves differently.

### Fixed

- **Replayed input was applied for a single tick instead of being held.** The
  `.TAS` format coalesces -- an event is written only when the input mask
  *changes* -- so a key held from tick 158 to 183 is two events, not 25.
  Replay applied a mask only on ticks carrying an event, leaving the input
  array as the live keyboard left it (empty) for every tick in between. Every
  recorded press therefore survived exactly one tick out of however many it
  was really held: sustained movement never happened, the player twitched in
  place, and the run diverged immediately into a coherent but wrong route.

  This is in the original TAS implementation, so playback has been wrong for
  every recording that ever held a key longer than one tick. It is also the
  cause of the long-standing "a clean replay is not proof of sync" behaviour
  noted in the project's own findings -- described there, never diagnosed.
  Found by diffing a record trace against its replay trace. (Patch 0283.)

- **Stage-load wall-clock inflated the fixed-timestep tick stream during TAS.**
  `load_stage` time landed in the accumulator's next delta and the catch-up
  loop drained the backlog at up to five logic ticks per rendered frame,
  racing the replay index. The freeze/thaw guard that prevents this existed
  but was gated behind an opt-in audio killswitch that is off by default. It
  now also fires for any open TAS stream. Ordinary play is unaffected.
  (Patch 0280.)

### Added

- `SDL_HINT_DOS_TAS_TRACE=1` emits a `[tas-trace]` tick-stream trace
  (tick, mode, map, player position, input mask) from both tick paths.
  Diffing a record trace against a replay trace localises any future
  divergence to an exact tick. Default off. (Patch 0282.)

### Changed

- TAS replay runs at the engine's normal fixed-timestep rate. An interim
  clamp that capped logic at one tick per rendered frame is now off by
  default: it bought no fidelity once the input-hold bug was fixed, and it
  made replays do less logic work per frame than real gameplay, which
  inflated measured framerates. Since these replays exist to benchmark
  hardware, playback must behave exactly as normal play does. Opt in with
  `SDL_HINT_DOS_TAS_FT_GUARD=1`. (Patches 0281, 0284.)

  Recordings made before this release replay correctly; the file format is
  unchanged. A reel captured while the interim clamp was active recorded a
  slowed-down session, so re-recording those is worthwhile.

## [1.6.4] - 2026-08-05

TAS record/replay fidelity fix. The game binary changes from 1.6.3; nothing
outside TAS behaves differently.

### Fixed

- **TAS replay ran several times too fast after a stage load, diverging from
  the recording.** A reel is indexed by logic tick, so faithful replay needs
  ticks to advance at a true 50 Hz. They did not across `load_stage`: the
  wall-clock time spent loading landed in the FIXED_TIMESTEP accumulator's
  next delta, and the catch-up loop then drained that backlog at up to five
  logic ticks per rendered frame. Game state stayed self-consistent under the
  burst -- which is why ordinary play never showed it -- but the replay index
  raced ahead of the take, so the run followed a coherent yet wrong route.
  Measured on the reference machine: a 16715-tick (334 s) recording replayed
  to end-of-file in 48 s.

  The freeze/thaw pair that prevents this already existed, and had already
  been written against a TAS symptom, but it was gated behind an opt-in audio
  killswitch that is off by default, so TAS runs never received it. The gate
  now also fires whenever a TAS record or replay stream is open. Ordinary play
  is untouched: with no TAS stream the gate is unchanged, making this a no-op
  outside TAS. Killswitch `SDL_HINT_DOS_TAS_FT_GUARD=0` restores the
  previous behaviour. (nxengine-evo patch 0280.)

  Existing `.TAS` recordings remain valid -- the file format is unchanged and
  reels recorded before this release replay correctly against it.

## [1.6.3] - 2026-07-22

Audio fixes and a redesigned SETUP sound menu. The game binary changes from
1.6.2. DOSBox-validated end-to-end; real-hardware confirmation rides the full
QA pass following this release.

### Added

- **Real music in the SETUP Gravis UltraSound test.** "Test music" on a GUS /
  PicoGUS now plays the actual title theme as GF1 wavetable MIDI (respecting
  the configured voice count) instead of the v1.6.2 reference tone.
- **Sound-effects cache.** Pixtone effects are rendered once and cached to
  `CACHE\PXT\`, so later launches skip the render. Default-on;
  `SDL_HINT_DOS_PXT_AUTOCACHE=0` disables.
- **Redesigned Sound menu.** "Music Type" is a three-state row (Organya /
  MIDI / No Music) with a separate "Select Music Card" hardware picker
  (Auto-detect / Sound Blaster (OPL3 FM) / AdLib / WaveBlaster / General MIDI /
  Gravis UltraSound). Both the music and effects pickers are always
  selectable with every device listed; incompatible combinations warn in the
  description instead of being hidden. Auto-detect moved to the top of the
  main menu, and picking a device offers an immediate test.
- **Honest Organya music preview.** SETUP's Organya "Test music" plays the
  game's own rendered music cache straight through (no looped snippet, no
  synthetic fallback); if the cache does not exist yet it says to run the
  game once first.
- **Stale-environment warning.** If a DOS `SET` left in the session overrides
  a value saved in DOSKUTSU.CFG, the game log now names the key, both values,
  and the exact `SET` command that clears it (previously the override was
  silent).
- **SETUP.BAT launcher hygiene.** The shipped SETUP.BAT clears every audio
  environment override before starting SETUP, so saved settings always take
  effect in that session.

### Fixed

- **First-launch Organya crash.** On real hardware, the first launch with
  Organya music could show "Loading..." and quit to DOS: the music pre-render
  drew its progress overlay through an i18n path before language data was
  initialized (a null dereference that DOS emulators masked). All 41 songs now
  render through to gameplay.
- **Pre-render overlay and cost disclosure.** The overlay now reads
  "Rendering music... please wait" with a "Press ESC to skip" hint, and SETUP
  describes the one-time cost up front (roughly 19 minutes / 47 MB on the
  reference Pentium; later launches skip it entirely).
- **SETUP quit screech on a PicoGUS in Sound Blaster mode** -- the audio-test
  device teardown now flushes the DMA ring, so quitting SETUP no longer
  screeches.
- **GUS voice-count selection not reaching the SETUP audio test** when a
  launcher had already set the matching environment variable.
- **Saved configs pinned the old MIDI set.** SETUP-saved configs wrote
  `MIDI_SET=wiimidi` even after OrgMIDI v2 became the intended default; saved
  configs now carry `orgmid2`, and the engine log lists the valid sets
  correctly.

### Removed

- **"Save and run DOSKUTSU"** from the SETUP main menu. Saving and launching
  are separate again: "Save and exit", then run DOSKUTSU.EXE.

## [1.6.2] - 2026-07-09

New audio and input features plus a batch of SETUP.EXE fixes. The game binary
changes from 1.6.1. g2k-validated on the reference machine.

### Added

- **PC-speaker sound effects on the AdLib path.** With `AUDIO_BACKEND=adlib`
  (OPL2 music, no DAC), the game now emits minimal PC-speaker beeps for jumping,
  picking up items, and menu confirmation, so an OPL-only machine has audible
  effect feedback. Hardware square-wave tones on PIT channel 2; default-on,
  `SDL_HINT_DOS_PCSPK_SFX=0` disables.
- **SETUP audio test for the Gravis UltraSound.** SETUP now drives the GF1
  directly (no Sound Blaster device), so a GUS / PicoGUS machine can verify its
  wavetable card from the "Test music" and "Test sound effects" buttons.

### Fixed

- **SETUP "Test music" failed on an AdLib configuration** with "Not a Sound
  Blaster at port 0x220": the audio test opened the Sound Blaster device
  unconditionally. AdLib now drives the OPL2 chip directly (no SB device), so
  the music test plays on an OPL/AdLib-only machine. Effects are correctly
  reported as unavailable (an AdLib card has no DAC).
- **SETUP FM music tests sounded different from the game.** The AdLib and OPL3
  music tests used a small placeholder instrument bank; they now load the same
  128-program DMXOPL bank (`data/opl3bank.dat`) the game uses, so the preview
  matches in-game audio.
- **Sound Blaster card-type labels were wrong.** SETUP mislabelled the BLASTER
  "T" codes (it called T3 "Sound Blaster Pro 2.0" and T4 "Sound Blaster Pro").
  Corrected to the Creative standard: T2 = Sound Blaster Pro, T3 = Sound Blaster
  2.0, T4 = Sound Blaster Pro 2 (OPL3). Picking the OPL3 card now writes the
  correct type -- important on a real Sound Blaster (the wrong code selects an
  OPL2-only card).
- **The Sound screen showed a Sound Blaster even for a no-SB config.** With a
  non-Sound-Blaster music card (AdLib / Gravis) and no SB effects, the summary
  now shows the actual music device with Port/IRQ/DMA as "n/a" instead of a
  stale Sound Blaster type.
- **The Sound hub's DESCRIPTION box overdrew the menu box border.** Fixed the
  box geometry so they no longer overlap.
- **PicoGUS-SB cave-transition screech.** On a PicoGUS in Sound Blaster mode,
  entering a new area could emit a brief screech while the level loaded. The
  load-time audio-silence flush now also quiesces the effect mixer, so no stale
  effect is re-injected into the DMA buffer during the blocking load. Default-on;
  `SDL_HINT_DOS_LOADSTAGE_SILENCE=0` disables it.
- **SETUP GUS "Test music" was silent on a PicoGUS.** It now plays an audible
  reference tone through the card's confirmed wavetable path.
- **SETUP showed "DMA 0" for a PicoGUS.** The DMA field is now seeded from the
  BLASTER environment when the card does not report one, and the summary shows
  the seed source.
- **SETUP.EXE could ship as a non-functional scaffold** in an intermediate
  build; the build now asserts the real configurator is staged before packaging.
- **A backwards BLASTER-precedence comment** in the SETUP config template that
  disagreed with the actual env-wins loader behavior.

### Changed

- **WaveBlaster music-volume control removed.** It routed through a mixer input
  the DreamBlaster daughterboard does not use, so it had no audible effect;
  removed rather than ship a misleading control.

### Known issues

- The one-time Organya music-cache build (organya backend, first launch only)
  shows a static "Loading.." screen with no progress bar. It is not frozen --
  press ESC to skip and render songs on demand instead.
- SETUP GUS "Test music" plays a single sustained tone rather than a melody; a
  real GUS tune is planned for a later release.

## [1.6.1] - 2026-07-06

Robustness fixes for hardware beyond the reference machine, from the
public-release code review. No behavior change on the reference target.

### Fixed

- **Banked VESA blit corrupted frames on cards whose bank granularity is
  smaller than the window size** (a legal, not-rare VBE configuration). The
  multi-bank walk now recomputes the bank from the VRAM offset each step.
  Default-on; `SDL_HINT_DOS_BANK_GRAN_FIX=0` restores the old walk.
- **Unbounded vertical-blank wait could hang the machine** on a display mode
  whose retrace bit never toggles. The wait is now time-bounded.
  Default-on; `SDL_HINT_DOS_VBLANK_BOUND=0` restores the old spin.
- **`GUS_VOICES=28` (the PicoGUS silent voice count) is now nudged to 27**
  instead of being accepted verbatim, with a log line explaining why.
- **Two log format strings that crashed to DOS at runtime** (an unimplemented
  TSC script opcode -- reachable by mods -- and a debug-level map log).
- **SETUP reported "Settings saved." even when the write failed** (full or
  write-protected disk). Write errors now surface the error message.
- `make sources` now exists as documented; release-script asset uploads now
  abort loudly on failure instead of publishing an incomplete release.

### Known notes

- PicoGUS firmware v4.x in Sound Blaster mode requires the BLASTER variable's
  low (D) and high (H) DMA digits to MATCH (e.g. `D1 H1 T6`); with the older
  `D1 H5` form the card never arms DMA and all Sound Blaster audio is silent.
  Doskutsu handles `H1` correctly (auto 8-bit fallback).

## [1.6.0] - 2026-07-06

Native Gravis UltraSound support -- GF1 wavetable music AND sound effects on a
real GUS or a PicoGUS in `/mode gus`. The complete GUS campaign, g2k-validated.

### Added

- **Native GUS audio backend** (`SDL_HINT_DOS_AUDIO_BACKEND=gus`). Music is
  General MIDI rendered on the GF1 wavetable using GM `.pat` instruments loaded
  from the card's `ULTRASND`/`ULTRADIR` patch directory, and Pixtone sound
  effects play on the GF1 alongside the music -- no Sound Blaster required.
  Defaults: 20 voices (44.1k-to-30.8kHz range depending on count), 5 voices
  reserved for SFX, SFX gain 70%. Tunables: `..._GUS_VOICES`,
  `..._GUS_SFX_VOICES`, `..._GUS_SFX_GAIN`.
- **GUS fidelity levers** (default-on): software note-off release ramp and
  per-note multisample residency, both ear-validated on hardware.
- **OrgMIDI v2 MIDI set** (`data/orgmid2/`, generated by `make convert-music`
  from the user's extracted Cave Story `.org` files via the bundled org2mid
  pipeline; see `docs/ASSETS.md`). Native GM percussion and richer arrangements
  than the WiiWare set.
- **SETUP: separate Music-card and SFX-card pickers** (FastDoom-style), with
  Gravis UltraSound selectable for both music and effects.
- **`docs/SOUND.md`** -- consolidated sound-configuration guide, including GUS
  patch-set guidance (compact GM sets fit the 1 MB card best) and the premium
  `pgusinit /gus44k 1` + 32-voice path.

### Changed

- Default MIDI set for all MIDI backends (GUS / OPL3 / WaveBlaster) is now
  OrgMIDI v2 (`orgmid2`); WiiWare (`wiimidi`) remains selectable in SETUP. If
  `data/orgmid2/` has not been generated, the engine falls back to WiiWare
  automatically -- a fresh install is never silent.
- GUS music DRAM reserve raised 320 KB -> 384 KB so the busiest songs load their
  full instrument set; a few rarely-used late SFX slots are budget-skipped
  instead.

### Fixed

- **GUS sound effects crashed to DOS at startup** (issue #38). The SFX-init
  completion log had a format-argument mismatch that terminated the program the
  moment the upload loop finished. Effects now upload and play.
- **Percussion silently missing from some songs.** Drum notes outside the GM
  27..87 range were dropped with no log; they are now clamped to the nearest
  defined percussion and logged at load.

### Known limitations

- On a PicoGUS, exactly 28 voices produces silence (a firmware special-case);
  the engine default avoids it. Pick any other count if tuning `GUS_VOICES`.
- GUS music instrument quality depends on the GM patch set installed in
  `ULTRADIR`; see `docs/SOUND.md` for recommendations.

## [1.5.0] - 2026-06-22

AdLib / OPL-FM-only music support -- music on a machine that has only an OPL/FM
chip and no Sound Blaster.

### Added

- **AdLib / OPL-FM music backend** (`SDL_HINT_DOS_AUDIO_BACKEND=adlib`).
  DOSKUTSU now plays music on an OPL/AdLib-only system with **no Sound Blaster**
  -- e.g. a real AdLib card, or a PicoGUS in `/mode adlib`. A PIT/IRQ-0 timer
  drives the music clock (no SB interrupt needed) and a 9-voice OPL2 backend
  renders the General MIDI on the OPL chip, using the v1.4.1 GM instrument bank.
  **Music only** -- a pure AdLib card has no DAC, so there are no PCM sound
  effects on this path. The DOS time-of-day clock is preserved (BIOS tick chained
  at the divided rate; the timer is restored on exit). g2k-validated on a PicoGUS
  in AdLib mode. (If both this and `..._AUDIO_OFF=1` are set, the explicit AdLib
  request wins.)
- `SDL_HINT_DOS_OPL_TIMER_HZ` -- AdLib music-pump tick rate (default 120).

## [1.4.1] - 2026-06-22

A real OPL3 General MIDI instrument bank, plus two correctness fixes for OPL3 and
for Sound Blaster init on cards without a 16-bit DMA channel.

### Added

- **OPL3 General MIDI instrument bank** (`data/opl3bank.dat`, DMXOPL-derived, MIT-
  licensed; see `THIRD-PARTY`). The `opl3` music backend now renders a full
  128-program GM instrument set instead of the previous 8-patch placeholder, so
  OPL3 FM music has proper, recognizable instruments. Card-agnostic -- it helps
  any Sound Blaster with an OPL3 chip. (It is a 2-op approximation of DMXOPL's
  4-op voicing; a large upgrade over the placeholder, not full DMXOPL fidelity.)

### Fixed

- **OPL3 instrument bank never loaded on real DOS.** The loader's filename
  (`opl3-patches.dat`) violated the DOS 8.3 limit, so on a real (no-LFN)
  filesystem it was never found and the engine silently used the 8-patch
  placeholder. Renamed to `opl3bank.dat` (8.3-valid); the bank now loads on
  hardware.
- **OPL3 instruments played an octave too high.** The DOPL3v1 per-program
  transpose byte is now honored, matching the GM bank's note-offset convention.
- **Hang at startup on a Sound Blaster reporting SB16 but with no valid 16-bit
  DMA channel.** Such a card (e.g. a DSP-4.x card whose `BLASTER` lacked a valid
  high-DMA channel 5/6/7) could program 16-bit DMA on an invalid channel and
  hang at the loading screen. The engine now requires a valid 16-bit channel for
  the 16-bit path and otherwise falls back to 8-bit playback. A normal SB16
  (e.g. Vibra16 with `H5`) is unaffected.

## [1.4.0] - 2026-06-21

PicoGUS in "Sound Blaster mode" (and other 8-bit Sound Blaster-class cards) is
now a supported sound configuration. Validated on the reference hardware (g2k:
PicoGUS jumpered IRQ 5 / DMA 1, DreamBlaster on its WaveBlaster header).

### Added

- **PicoGUS Sound Blaster mode / 8-bit Sound Blaster support.** A PicoGUS running
  `pgusinit /mode sb` is an 8-bit-DMA, SB-2.0-class device that reports a DSP 4.x
  version but has no 16-bit (high) DMA channel. DOSKUTSU now detects the missing
  16-bit DMA and uses the 8-bit playback path automatically -- SFX, Organya,
  OPL3 FM, and WaveBlaster MIDI all work. Real SB16 cards (e.g. Sound Blaster
  Vibra16) are unaffected: their 16-bit path is byte-identical to before.
- **`SDL_HINT_DOS_AUDIO_SB_FORCE_8BIT`** -- force the 8-bit playback path
  regardless of the card's reported DSP version (for an 8-bit card that still
  reports DSP 4.x with an `H` token present in `BLASTER`). Default off. See
  `docs/CONFIG.md`.
- **`SDL_HINT_DOS_AUDIO_SB_8BIT_STEREO`** -- restore the legacy SB Pro 8-bit
  stereo output on the 8-bit path (the default is mono, which is correct for
  SB-2.0-class cards). Default off.

### Fixed

- **8-bit Sound Blaster output: correct pitch, clean SFX, no startup burst.** On
  the 8-bit path the device now opens in mono at the engine sample rate (it was
  using SB Pro stereo at a doubled rate -> high-pitched "chipmunk" music), the
  Pixtone sound-effect mixer writes the device's 8-bit format (it was writing
  16-bit-stereo samples into the 8-bit buffer -> garbled SFX), and the DMA buffer
  is primed to silence before the speaker is enabled (it was a loud burst before
  the loading screen).

## [1.3.0] - 2026-06-20

High-quality audio tier and a Dark-Forces-style SETUP overhaul (Phase 2). All
items validated on the reference 486 DX2-66 (S3 ViRGE / Cirrus / ATI Mach64).

### Added

- **Optional high-quality Organya tier.** `SDL_HINT_DOS_AUDIO_TIER2=0`
  switches Organya music to a 22050 Hz true-stereo pre-render (the default
  stays the lighter 11025 Hz mono tier). The HQ tier costs noticeably more CPU
  on a 486, so it is opt-in; build its cache with `make org-cache TIER=1`. See
  `docs/CONFIG.md` / `docs/SETUP.md`.
- **SETUP system profile + Express setup (Dark Forces UX Phase 2).** SETUP now
  detects your CPU/MHz, RAM, sound hardware (SB16 port/IRQ/DMA, DSP version,
  OPL3, WaveBlaster), and a video-speed benchmark, written to `LOGS\PROFILE.LOG`.
  An Express path probes the hardware, shows a DETECTION COMPLETE summary, and
  applies a recommended audio configuration in one step.
- **Video-speed benchmark** in the SETUP system panel (on by default; disable
  with `SET DOSKUTSU_SETUP_VIDEOBENCH=0`). Uses a mode-13h banked fill with a
  text-mode fallback -- safe across S3 ViRGE, Cirrus, and ATI Mach64.

### Changed

- **SETUP Music screen.** The MIDI music-set list shows each set's DOS path and
  track count; user drop-in sets collapse to one row plus "+N more" (the picker
  still lists every set). The set scan now runs once per SETUP session and is
  cached, so the Music screen opens instantly after the first entry instead of
  re-scanning every directory.
- **System Speed** auto-stamps the class your detected CPU maps to (e.g. a
  DX2-66 reads Normal) instead of showing "(not set)".

### Fixed

- **SETUP display robustness.** The video-speed benchmark is run once and cached
  so it cannot corrupt the live TUI mid-session; the DETECTION COMPLETE summary
  is cleared before the follow-up dialog so modals no longer stack.

## [1.2.0] - 2026-06-18

Input remapping + gameport joystick/flightstick support. Keyboard and joystick
controls are now configurable in SETUP.EXE, and the SDL3-DOS gameport is usable
for play. Joystick axis movement validated on the reference 486 DX2-66 (SB16
gameport flightstick); keyboard + joystick coexistence validated under DOSBox-X.

### Added

- **Configurable controls (SETUP.EXE Input screens).** Remap keyboard keys and
  assign gameport buttons per action, calibrate the gameport stick, and toggle
  Invert Y axis. Settings persist to DOSKUTSU.CFG (`BIND_<ACTION>`, `JOY_CAL`,
  `JOY_INVERT_Y`); see `docs/CONFIG.md`.
- **Gameport joystick / flightstick support.** `DOSKUTSU_USE_JOYSTICK=1` enables
  the 2-axis / 4-button gameport. A bounded direct-port (0x201) read keeps the
  per-frame cost low (the legacy BIOS read cost ~80 ms/frame); killswitch
  `SDL_HINT_DOS_JOY_DIRECTREAD=0`. The stick drives movement (axes) and
  actions (buttons) alongside the keyboard.
- **Invert Y axis** (`DOS_PORT_JOY_INVERT_Y=1`) for flightsticks whose pitch
  reads opposite the platformer convention, plus a stored calibration
  (`SDL_HINT_DOS_JOY_CAL`) and a troubleshooting read cap
  (`SDL_HINT_DOS_JOY_CAP`).

### Fixed

- **SETUP save model.** The calibrate verify screen no longer silently discards a
  just-completed calibration on ESC (Enter and ESC both keep it); the main menu
  prompts to save when there are unsaved changes (discard only via "Quit without
  saving"). The calibrate capture box was widened so its prompts no longer
  overflow the frame.

## [1.1.2] - 2026-06-17

Small-polish + custom-MIDI release: three UI/correctness fixes plus user-supplied
MIDI music sets. Default-ON with killswitches; the production render path is
unchanged (the two fixes live in menus). Validated on the reference 486 DX2-66
(SB16 + DreamBlaster S2).

### Added

- **Custom MIDI drop-in directories (#39b).** A user can drop their own General
  MIDI set into `data/<name>/` (>=1 `.mid`) and select it -- via SETUP.EXE or
  `SDL_HINT_DOS_AUDIO_MIDI_SOURCE=<name>` -- instead of the bundled
  `wiimidi` / `orgmid` sets. An unknown or empty name falls back to `wiimidi`
  with no behavior change; killswitch `SDL_HINT_DOS_AUDIO_MIDI_CUSTOM_DIRS=0`
  disables the feature. SETUP's music-set picker scan now widens to list
  drop-in dirs. See `docs/ASSETS.md` and `docs/CONFIG.md`.

### Fixed

- **Options menu resolution label (item 4c).** The Video options menu showed a
  stale `640x480` while the DOS render mode is hard-locked to `320x240`; it now
  reports the locked `320x240` and the Resolution scroll is acknowledged without
  a spurious "Resolution change failed" popup. Killswitch
  `SDL_HINT_DOS_RES_LABEL_LOCK=0` restores the prior behavior.
- **Menu slide-in animation speed (item 3).** The teleporter StageSelect "WARP"
  banner and the save/load SaveSelect character pic slid in at the ~30 fps render
  rate instead of the authored 50 Hz logic rate under fixed-timestep; the slide
  step now advances in the 50 Hz logic half. Killswitch
  `SDL_HINT_DOS_MENU_SLIDE_FT=0` restores the prior behavior.

### Internal

- **Exit-stage diagnostic markers (item 2).** Opt-in shutdown-path diagnostic
  (`SDL_HINT_DOS_EXIT_MARKERS=1`, default-OFF) that brackets the
  post-`SDL_Quit` teardown; no production behavior change. Diagnostic only.

## [1.1.1] - 2026-06-16

Maintenance release: fixes an Organya pre-render regression and the title/menu
music underrun on 486-class hardware, adds a build target to pre-generate the
Organya PCM cache, and ships a redesigned SETUP.EXE interface. Validated on the
reference 486 DX2-66 (SB16 + DreamBlaster S2).

### Added

- **`make org-cache` build target.** Pre-renders every Organya song to the
  build-keyed PCM cache (`CACHE\<rate>_<channels>\`) by running the built
  DOSKUTSU.EXE headless under DOSBox-X, so a slow target cache-HITs every song
  instead of cold-rendering it in-game. The cache is Cave-Story-derived and is
  deliberately excluded from `make dist` (operator-deploy only). See
  `docs/BUILDING.md`.
- **SETUP.EXE interface redesign.** A reorganized, period-style configurator
  flow (Phase 1) with a System Speed preset screen; the chosen preset is
  recorded in DOSKUTSU.CFG as a SETUP-only key (engine-ignored).

### Fixed

- **Organya pre-render defaulted off (regression).** SETUP.EXE wrote
  `ORG_PRERENDER=0`, so the Organya backend fell back to live synthesis and
  played choppy on 486-class CPUs even with a populated cache. The default is
  now `ORG_PRERENDER=1`, so the cached real-time playback path engages.
- **Organya title/menu music underrun.** The audio pre-render pump engaged only
  during gameplay (`GM_NORMAL`), so the title / menu / inventory screens could
  starve the audio ring -- choppy/slow title music on 486-class hardware. Patch
  0222 extends the bounded pump-to-target to the title/menu loop (`run_tick`);
  inert for OPL3 / WaveBlaster and uncached playback.

## [1.1.0] - 2026-06-15

Feature release: a DOS SETUP.EXE configurator and in-game WaveBlaster (hardware-MIDI)
music, plus a SETUP music-test tempo fix and an SFX/music volume rebalance. Validated
on the reference 486 DX2-66 (SB16 + DreamBlaster S2).

### Added

- **SETUP.EXE configurator.** A period-style DOS setup tool: pick the audio backend
  (auto / OPL3 / WaveBlaster / Organya), set SFX and Music volume, run a hardware
  profiler (CPU / RAM / SB16 / video), and test SFX + each music backend before
  launching. Writes DOSKUTSU.CFG; ships in the dist zip alongside the game.
- **WaveBlaster (hardware-MIDI / MPU-401) music in-game.** Selecting the WaveBlaster
  backend plays the music through a wavetable daughterboard (e.g. DreamBlaster S2 on
  the SB16 header), default-on (cold-init + paced) when chosen. Killswitch
  `SDL_HINT_DOS_AUDIO_WB_COLD_INIT=0`.

### Fixed

- **WaveBlaster hard-freeze on the 486.** The first hot MPU-401 access while the SB16
  DMA + IRQ-5 were live stalled the ISA bus (DX2-66 class). Fixed with a DOOM-faithful
  cold-init reorder -- the MPU UART is entered on the cold bus before the SB16 opens.
  (`patches/SDL/0096`, `patches/nxengine-evo/0218`+`0220`; device-hot guard
  `patches/SDL/0099`.)
- **WaveBlaster garbled music.** Without per-byte flow control the wavetable chip's rx
  buffer overran (dropped program-changes -> wrong instruments). Fixed with a
  freeze-proof timed-delay pacing on the cold-init write path. (`patches/SDL/0097`.)
- **SETUP music-test tempo (draggy on real hardware).** The MIDI / WaveBlaster test
  serviced the sequencer only a few times a second off the menu loop on the 486,
  clumping notes; it now runs off the SB16 IRQ-5 tick (~43 Hz) like the game.
- **SETUP polish:** UniVBE boot-spawn memory, SB16 DSP-version readout, screen flicker,
  the settings-edit model, and the obsolete "WaveBlaster may freeze" warning removed.

### Changed

- **Default SFX (SB16 voice) level 31 -> 28**, matching the FM/OPL3 level so SFX no
  longer overpowers the music out of the box. (`patches/SDL/0101` + SETUP config
  defaults.)

## [1.0.8.1] - 2026-06-05

Quality release for the opt-in 486 Organya backend: removes the remaining gameplay
hitches around weapon-fire and song changes, and adds a deploy-once PCM cache so the
per-song cold-render no longer stalls play on the reference 486. The default backend
is still OPL3/WaveBlaster (auto-detect), unchanged.

### Fixed

- **Polar Star first-fire pause.** The weapon bullet + hit/muzzle/trail caret sprite
  sheets were lazy-decoded from the CF card on the first shot/impact of a session -- a
  one-time hitch on the 486. They are now eager-loaded into the stage-load band so the
  first fire does not decode mid-gameplay. Default-ON; killswitch
  `SDL_HINT_DOS_EAGER_ACTION_SHEETS=0`. (`patches/nxengine-evo/0213`.)
- **Organya cold-render stale-music blip.** When an Organya song is cold-rendered (the
  first play of an uncached song), the blocking synth pass briefly starves the audio
  pull; the SB16 ring previously looped stale music for that window. The ring and the
  DMA double-buffer are now zero-flushed before the render, so the gap is clean silence
  instead of a stutter or click. Default-ON; killswitch
  `SDL_HINT_DOS_ORG_RENDER_QUIESCE=0`.
  (`patches/nxengine-evo/0214`, `patches/SDL/0092`.)

### Added

- **Organya pre-render-to-cache batch mode.** A one-shot mode renders every Organya
  song to its PCM cache up front, eliminating the ~13-30 s per-song cold-render that
  otherwise occurs on first play on the 486. Run the game once with
  `DOS_PORT_ORG_PRECACHE_ALL=1` to generate the cache (tier-scoped, e.g.
  `CACHE\11025_1\` for the 11025 Hz mono Tier-2 set -- ~46 MB across 41 songs), then
  copy that cache directory onto the CF card alongside the game; subsequent plays
  fast-load every song with no render stall. The cache is version-keyed to the build,
  so it is regenerated when the binary changes. (`patches/nxengine-evo/0215`.)
  - Cache generation currently runs the DOS binary on a fast machine (DOSBox-X
    headless). A host-native generator that removes the DOSBox dependency is a planned
    fast-follow.

### Known issues

- The 11025 Hz Organya output has an audible high-frequency "scratch" -- a bandwidth
  limit of the playback rate itself, not the synthesizer (internal oversampling does
  not change it). The opt-in 22050 Hz stereo quality tier (planned, v1.0.9) removes it.
- An intermittent hang on quit-to-DOS, in the DOS runtime exit AFTER the SDL audio and
  video teardown completes -- dormant (not reproducing on the reference 486 DX2-66) and
  not yet root-caused (long-standing issue #18). Does not affect gameplay.
- Under Fixed-Timestep (the default), the save-select / stage-select menu slide-in
  animations play at about half speed -- cosmetic.

## [1.0.8] - 2026-06-04

Audio release: 486-class Organya music now plays at real-time tempo, as an opt-in
backend. The v1.0.7 note called Organya gameplay "tempo-limited by synthesizer
throughput" -- calibration on the reference 486 showed that was a misdiagnosis. The
synthesizer has roughly 5.65x headroom; the bottleneck was audio DELIVERY. The SB16
PCM device was running at 44100 Hz (an SDL quality-floor policy) while the Organya
content is 11025 Hz, so the DMA ring drained 4x too fast through a 4x upsampling
resampler. This release opens the device at the content rate and pre-renders each
song to a cached PCM buffer so the playback pull is a near-free memory copy.

### Added / Changed

- **Organya device-rate fix (SDL3-DOS).** The SB16 PCM device now opens at the engine
  content rate (11025 Hz in Tier-2) instead of the SDL 44100 floor, removing a 4x ring
  drain and a 4x logical-to-physical resampler. Default-ON; killswitch
  `SDL_HINT_DOS_DOS_AUDIO_DEVICE_RATE_DEFAULT=0` restores the 44100 floor.
  (`patches/SDL/0087`, `0088`, `0090`; `patches/nxengine-evo/0205`.)
- **Organya pre-render with on-disk PCM cache.** Each Organya song loop is synthesized
  once to a static PCM buffer (the per-frame producer is then a memory copy, with no
  synthesis in the playback pull) and written to `CACHE\<NAME>.PCM`, so the first-render
  cost is paid one time per song ever; subsequent plays fast-load from the CF card. A
  song that changes mid-gameplay before it has been cached falls back to live synthesis
  (slower, never a freeze) and is cached at the next stage load so the re-encounter is
  real-time. Default-ON; killswitch `SDL_HINT_DOS_ORG_PRERENDER=0` reverts to the
  v1.0.7 live-synth path. The cache is version-keyed on the build fingerprint and
  auto-invalidates on any binary change. (`patches/nxengine-evo/0206`, `0207`, `0208`,
  `0209`.) Confirmed on the reference 486 (DX2-66): real-time Organya tempo at playable
  framerate, with cache write-then-fast-load verified across reboots.

### Notes

- **`opl3` / MIDI remains the recommended default backend** for 486 gameplay
  (`SDL_HINT_DOS_AUDIO_BACKEND=opl3`); it is unchanged from v1.0.7 and has the best
  performance. Organya is an opt-in alternative. The OPL3 and WaveBlaster paths are
  byte-identical to v1.0.7 -- the pre-render pump engages only when Organya is the
  active backend.
- Two known Organya caveats on 486-class hardware: the 11025 Hz output has audible
  high-frequency "scratch" (a bandwidth limit of the playback rate itself, not the
  synthesizer -- internal oversampling does not change it), and the first time each song
  plays it renders for roughly 10-25 seconds (a one-time pause, then cached). Both are
  noted for the README polish pass.

## [1.0.7] - 2026-06-02

Bugfix release: the 486-class Organya music hang (Bug 5) is fixed. This is the
golden v1.0.6 surface plus a single SDL3-DOS audio fix; no change to the render
path or to the OPL3 / WaveBlaster audio paths.

### Fixed

- **Bug 5 -- Organya music hang on 486-class CPUs.** On DX2-66-class hardware the
  Organya music path could wedge: the cooperative-scheduler audio producer was
  starved by the main thread during the title/gameplay cooperative slack, and the
  Organya ring stopped being serviced. Fixed by an in-band cooperative yield on the
  SDL3-DOS audio WaitDevice room-path -- the audio thread now yields to the main
  thread per chunk so the ring stays fed. **Default-ON**; killswitch
  `SDL_HINT_DOS_DOS_AUDIO_COOP_YIELD=0` restores the pre-fix blocking behavior.
  Confirmed on the reference 486 (DX2-66): a deterministic 110-second Mimiga Village
  heavy-Organya replay runs to completion with a clean exit.

### Notes

- Organya gameplay on 486-class hardware remains tempo-limited by synthesizer
  throughput (a future cheaper-synth effort is planned); **`opl3` is recommended
  for 486 gameplay** (`SDL_HINT_DOS_AUDIO_BACKEND=opl3`). The Bug-5 hang fix
  above applies regardless of the selected backend.

## [1.0.6] - 2026-05-29

A small maintenance release on top of v1.0.5. No gameplay change; production render
and audio behavior is identical to v1.0.5 plus one default flip on a debug-path lever.

### Changed

- The backdrop-cache-disabled title-clamp added in v1.0.5
  (`SDL_HINT_DOS_BLITPATTERN_CLAMP`) is now **on by default** (set `=0` to
  disable). The default render path (backdrop cache on) is unaffected either way; this
  activates the clamp for the `SDL_HINT_DOS_BACKDROP_CACHE=0` debug/fallback
  config as well, where it was confirmed clean on the reference machine.
- The bundled third-party-licenses file is renamed `THIRD-PARTY.TXT` -> `3RDPARTY.TXT`
  so every file in the distribution archive is a strict DOS 8.3 name (no `THIRD-~1.TXT`
  mangling on real hardware). Content unchanged.
- Internal: the release process now mechanically verifies CHANGELOG.md carries an entry
  for the version being tagged. No user-facing effect.

## [1.0.5] - 2026-05-29

A maintenance and hardening release on top of v1.0.4. Production render and audio
behavior is byte-identical to v1.0.4; the changes are build provenance, source and
test hygiene, and an opt-in clamp for a latent out-of-bounds read on the
backdrop-cache-disabled title render path (a debug/fallback config, not the default).

### Fixed

- **Title-screen clouds clipped with the backdrop cache disabled** -- with
  `SDL_HINT_DOS_BACKDROP_CACHE=0` (a debug/fallback config), the title
  backdrop dropped its lower clouds on real hardware, from a one-row out-of-bounds
  read in the layered pattern blit. The default render path (backdrop cache on) was
  never affected -- it clips the read harmlessly. New opt-in
  `SDL_HINT_DOS_BLITPATTERN_CLAMP=1` clamps the blit's source height to the
  texture bounds; confirmed on the reference machine. Ships off by default (the
  default path has no out-of-bounds read), so v1.0.5 is production-identical to
  v1.0.4.

### Changed

- **Reproducible build stamp** -- the embedded build identifier
  (`binary_sha12` in the run manifest) is now reproducible from the release tag: it
  hashes only the applied patch set's diff content, so the same source always yields
  the same stamp (previously it mixed in the live commit hash, so a rebuild from the
  tag produced a different stamp than the shipped binary).
- **Internal hygiene** -- removed the last non-ASCII character from the active patch
  stack and re-aligned the gameplay smoke-test's banner-label table (no user-facing
  effect).

## [1.0.4] - 2026-05-28

A visual and load-time quality pass on top of v1.0.3. Fixes parallax backdrops
flashing black during camera motion, and eliminates two disk reads that were
deferred to gameplay phase (both caught by the v1.0.3 IO-audit gate). Both fixes
are default-ON with killswitches and were validated on the reference machine
(g2k: Pentium-OverDrive-83 / Cirrus CL-GD5430 / SB16 PnP + DreamBlaster S2).

### Fixed

- **Backdrop flashes black on camera motion** -- parallax backdrops rendered black
  bands during jumps and room entry in caves with terrain dips and water areas,
  filling back in on landing. A sub-region render optimization (the cached-backdrop
  clip) under-covered the backdrop while the camera moved: harmless under the
  emulator's fast render, but exposed on the reference machine's slower
  per-rendered-frame camera delta, where the uncovered rows showed through as
  black. Fixed by `patches/nxengine-evo/0183`
  (`SDL_HINT_DOS_THRASH_FULLCOVER`, default-ON): the cached backdrop now
  full-covers on every render path. Operator-confirmed on g2k -- black gone in
  water caves, Mimiga Village, and the Farm-cave entry. Killswitch `=0` restores
  the previous clip behavior.

- **First-frame disk stalls on title and stage entry** -- two reads the IO-audit
  gate flagged as deferred to gameplay phase. The title screen loaded its music and
  backdrop inside the game loop (now reclassified as a scene-load via
  `patches/nxengine-evo/0184`, `SDL_HINT_DOS_EAGER_TITLE_IO`), and each
  stage's entry music decoded on the first gameplay frame from its `<CMU>` script
  command (now preloaded during stage load via `patches/nxengine-evo/0185`,
  `SDL_HINT_DOS_PRELOAD_STAGE_MUSIC`, which peeks the stage's entry event for
  its first song and starts it before play begins). The IO-audit gate now passes
  with zero non-allowlisted gameplay-phase disk reads; its allowlist was trimmed so
  a regression of either load re-trips the gate. Both default-ON; killswitches `=0`.

## [1.0.3] - 2026-05-28

The post-v1.0.1 cycle. Ships WaveBlaster/DreamBlaster wavetable MIDI (developed
as the untagged "v1.0.2 task #1") and closes the long-standing first-SFX
stage-load pause that was deferred from v1.0.1 as Bug 1. Also adds a permanent
DOSBox-X dev gate that catches the entire class of bug that caused the pause.
All operator-validated on the reference machine (g2k: Pentium-OverDrive-83 /
Cirrus CL-GD5430 / SB16 PnP + DreamBlaster S2).

### Added

- **WaveBlaster / DreamBlaster wavetable MIDI** -- wavetable music now plays
  through a daughterboard on the SB16 WaveBlaster header (DreamBlaster S2 on
  g2k). Root cause of the prior non-function: an over-broad "do not poll MPU-401
  status" generalization. Fixed in `patches/SDL/0080` by polling the bit-6 DRR
  (Data-Read-Ready) flag before every MPU-401 write (UART entry + per byte) and
  flipping `SDL_HINT_DOS_AUDIO_WB_DIRECT_PORT` default to ON; the
  auto-detect chain (WB -> OPL3 -> Organya) now selects WB without an env
  override. Operator-validated: distinct, correct wavetable timbre across songs
  in Mimiga Village + First Cave; PicoGUS (USB mode) coexistence confirmed.

- **Permanent gameplay-IO-audit dev gate** -- `make io-gate` (also run by
  `make smoke`) drives DOSBox-X with `SDL_HINT_DOS_IO_AUDIT=1` and FAILs
  the build if any disk IO is deferred to gameplay phase (the bug class behind
  the SFX pause). The gate is a sprite-sheet re-decode detector: a sheet decoded
  more than once at `phase=gameplay` means the per-cave flush regressed. Backed
  by `patches/nxengine-evo/0180` (phase-tagged IO-audit hook) +
  `tests/io-audit-gate.sh` + `tests/io-audit-allowlist.txt`. Self-validated to
  have teeth (PASS on the shipped fix, FAIL on a simulated re-decode regression).

### Fixed

- **First-SFX stage-load pause (Bug 1)** -- the ~150-450 ms render-thread freeze
  on the first sound effect (polar star fire, ceiling bonk, etc.) after entering
  a new area. Root-caused after a multi-iteration campaign that ruled out
  cooperative-scheduler starvation, DPMI page-faults (code + PCM data), and the
  audio mix path: `load_stage` calls `Sprites::flushSheets()` on every cave
  entry, deleting all decoded sprite sheets; each sheet is then lazily re-decoded
  (PNG decode + surface alloc from the CF card) on its first blit. Action sprites
  (bullets, carets) only blit when the player fires/bonks, so their sheets
  cold-load mid-gameplay -- the operator-perceived "loads from disk" pause, which
  was the right instinct (it is disk IO, for the sprite, not the sound). Fixed by
  `patches/nxengine-evo/0178` (`SDL_HINT_DOS_SKIP_SHEET_FLUSH`, default-ON):
  sprite sheets stay resident across cave transitions instead of being flushed +
  re-decoded. Operator-confirmed on g2k: pause gone, stage-load times unchanged.
  Killswitch `=0` restores the old flush behavior. (An eager-reload alternative
  -- re-decode all sheets up front at load time -- was also built and confirmed
  to fix the pause but added ~10 s to each cave load; it is kept default-OFF as a
  low-RAM option via `SDL_HINT_DOS_EAGER_SHEET_RELOAD=1`. The shipped
  resident-sheet approach costs ~5-25 MB RAM, comfortable on the 48 MB target.)

### Changed

- **Smoke gate wiring** -- `make smoke` now also runs the IO-audit re-decode
  gate (`make io-gate`); `tests/run-gameplay-smoke.sh` BANNERS extended for the
  shipped fix + the kept diagnostics, parity maintained across REGEX/SEVERITY/
  LABEL.

### Diagnostic infrastructure

Kept default-OFF behind killswitch env-vars for ongoing investigation (the
refuted fix-candidates and one-off probes from the narrowing campaign were
dropped, leaving a clean stack):

- `patches/nxengine-evo/0175` -- `load_stage` per-phase wall-clock trace
  (`SDL_HINT_DOS_LOADSTAGE_TRACE`); owns the shared per-cave counter.
- `patches/nxengine-evo/0176` -- sprite sheet-load trace
  (`SDL_HINT_DOS_SHEETLOAD_TRACE`).
- `patches/nxengine-evo/0179` -- frame-spike detector + fire-dispatch path
  bracket (`SDL_HINT_DOS_FRAME_SPIKE_DETECT` / `..._FIREPATH_TRACE`); the
  no-fixed-window frame-spike detector is what finally localized Bug 1.

### Known issues

- **Backdrop-cache vertical-scroll black-on-jump** -- in caves with a low
  backdrop area (most visibly water rooms), part of the parallax backdrop
  renders black during a jump (camera-Y pan) and fills in on landing. Traced to
  the DOS-PORT backdrop cache (`SDL_HINT_DOS_BACKDROP_CACHE=0` disables it
  and confirms the cause, but costs perf + an incomplete title backdrop, so the
  killswitch is not a ship default). Real fix (cache to cover the vertical
  scroll range) is queued for a later release. Long-standing; not introduced
  here.

- **Backdrop-image + Organya-music lazy loads** -- the IO-audit gate's first run
  flagged two further gameplay-phase disk loads beyond sprites (a parallax
  backdrop image; the Organya music file on a mid-area `<CMU>` change). Allowed
  in the gate allowlist for now; queued as a follow-up. The default OPL3 / WB
  music backends are unaffected.

- **Lever 3 + Organya hard-freeze (Bug 5)** -- carried from v1.0.1. Only
  reachable via the legacy Organya synth + Lever 3; a defensive interlock forces
  Lever 3 off under Organya, so the default backends are unaffected.

## [1.0.1] - 2026-05-22

The post-v1.0.0 486-class hardware campaign. First release cycle specifically
targeting the slower Pentium-class machine reports -- 486DX2-66, Pentium-OD-83,
486DX-50 / Am5x86 -- where v1.0.0 surfaced bugs that didn't reproduce at higher
CPU rates: a quit-to-DOS hang during audio teardown, ~1-second stage-load
freezes, continuous SFX stutter on rapid-fire weapons, and music-tempo wobble.
This release closes the audio bugs and ships their fixes ON by default, all
operator-validated on real hardware (486DX2-66) and cross-CPU benchmarked
(Am5x86-133 / 486DX2-50 / Pentium-OverDrive-83, Cirrus CL-GD5430).

### Fixed

- **Quit-to-DOS hang during audio teardown (Bug 1)** -- the SDL3 audio thread
  could deadlock or wedge during `SDL_AudioQuit` on slow CPUs when the ring
  buffer hadn't drained in time. Fixed across three patches in the
  `patches/SDL/` slot 0066-0068 series: audio-thread hard-park during quit
  + `SDL_DOSAudioPump` mid-gap pump API export + `TryLock` + 100 ms timeout
  backstop on the device close path. Validated across 5 real-HW iters on the
  486DX2-66 reference machine.

- **Stage-load freezes mechanically closed (Bug 3)** -- ~1-second freezes
  on stage transitions traced to CPU-bound MIDI parse work (`curly.mid`'s
  5684-event parse at ~480 PPQ tempo resolution). The existing
  `SDL_HINT_DOS_PRELOAD_MIDI=1` killswitch (`patches/nxengine-evo/0112`
  + `0114` from the wave 18-63 arc) eliminates the spike class on real HW
  (count > 500 ms went 4 -> 0; max went 1095 -> 414 ms). Available via the
  killswitch (`=1`); the default-ON flip is deferred to a later release.

- **Continuous SFX stutter on rapid-fire (Bug 2)** -- root-caused to
  cooperative-scheduler audio-thread starvation (hypothesis C: the main
  thread spends ~1-2 s in `playSfx` chains before yielding, the ring drains,
  the audio thread runs in burst). Fixed by **Lever 3** -- Pixtone PCM mixed
  directly in the SB16 IRQ-5 ISR (`patches/SDL/0071` + `patches/nxengine-evo/
  0167`), bypassing the cooperative scheduler entirely for the SFX path
  (DOOM DMX-style). Operator-confirmed "stutter gone" on the 486DX2-66.

- **Music-tempo wobble on slow CPU (Bug 4)** -- the same starvation class
  warping MIDI note timing. Fixed by **Lever 2b** -- the MidiScheduler tick
  runs from the SB16 IRQ-5 ISR at the steady ~43 Hz Tier-2 rate
  (`patches/SDL/0072` + `patches/nxengine-evo/0168`), decoupling MIDI tempo
  from the render rate. Operator-confirmed "tempo much improved, no longer
  stutters when SFX happen."

- **SFX pitch + balance under Lever 3 (Bug 6)** -- enabling Lever 3 surfaced
  two follow-on issues, both root-caused by measurement on real hardware (the
  predicted causes were wrong both times): (1) SFX played an octave too high
  because the SB16 device opens at 44100 Hz while the Tier-2 Pixtone master
  renders at 11025 -- the engine now supplies its master rate and SDL computes
  a per-tier consumption divider automatically (`patches/SDL/0073` + `0074` +
  `patches/nxengine-evo/0169`); (2) SFX were too quiet against the OPL3 music
  because the SB16 CT1745 analog mixer was never programmed -- it is now set at
  init (PCM/voice 31, FM 28) to balance SFX against music. Operator-confirmed
  correct pitch + good balance, no stutter.

### Changed

- **Audio fixes ON by default** -- Lever 3 (Pixtone IRQ-mix), Lever 2b
  (MIDI tick from ISR), and the auto-RATEDIV + SB16 mixer balance are all
  default-ON as of `patches/SDL/0075` + `patches/nxengine-evo/0170`, so the
  fixes apply out of the box. Each is independently disablable as a
  killswitch (`SDL_HINT_DOS_SFX_SYNTH_IRQ_MIX=0`,
  `SDL_HINT_DOS_MIDI_ISR_TICK=0`, `SDL_HINT_DOS_SB16_MIXER_PROGRAM=0`);
  the SFX/music balance is tunable via `SDL_HINT_DOS_SB16_FM_VOL` /
  `SDL_HINT_DOS_SB16_VOICE_VOL` (0..31). The operator-validated default
  balance is FM 28 / voice 31.

- **Build infrastructure** -- the Makefile's sdl3 cmake configure step
  adds `-DSDL_TESTS=OFF` to skip SDL3 test executables (loopwave, surround,
  resample, chkkeys). These are not shipped or used in the doskutsu.exe
  link path, and they fail to link against engine-side externs
  (`g_dos_sfx_synth_active_count`) introduced for the Pixtone probe. Build-config-
  only change; doskutsu.exe behavior unaffected.

- **Smoke gate banner-emit array** -- `tests/run-gameplay-smoke.sh`
  BANNERS array updated to track the v1.0.1 audio mechanisms + assert the
  ship config on a zero-env boot (L3 + L2b ENABLED both SDL+engine,
  auto-RATEDIV master_rate, SB16 balance), 59/59/59 parity across
  REGEX/SEVERITY/LABEL.

### Performance

- **No fps regression from the audio fixes** -- the v1.0.1 ship config was
  cross-CPU benchmarked on the LP4IP1 board (CPU-swapped), video = Cirrus
  CL-GD5430, same TAS on each. fps_p50 (drop-4): 486DX2-50 **15.4**,
  486DX2-66 **18.9**, Am5x86-133 **32.3**, Pentium-OverDrive-83 **33.3**.
  All-samples medians match the pre-v1.0.1 run within rounding -- the IRQ-mix
  offload did not cost frame rate. (This benchmark TAS is a lighter scene than
  the heavy-music figures in the README Status table; the two are not directly
  comparable. Recorded as the Cirrus baseline for an upcoming S3 ViRGE/DX
  video-card comparison.)

### Known issues

- **Lever 3 + Organya hard-freeze (Bug 5)** -- deferred to v1.0.2. Only
  reachable if a user opts into the legacy Organya synth
  (`SDL_HINT_DOS_AUDIO_BACKEND=organya`) AND Lever 3; the default OPL3
  backend is unaffected, and a defensive interlock forces Lever 3 off under
  Organya. The underlying Organya-path freeze itself is a separate v1.0.2
  investigation.

### Diagnostic infrastructure

The 486-class campaign added a stack of diagnostic and instrumentation
patches that stay default-OFF in the production binary, available behind
killswitch env-vars for future investigation:

- `patches/SDL/0063-0065` -- WaitDevice ring-drain timeout quit-hang fix,
  SFX-stall instrumentation, DestroyAudioStream quit-hang markers.
- `patches/SDL/0066-0068` -- Bug 1 fix series (audio-thread hard-park +
  pump export + TryLock + timeout backstop).
- `patches/SDL/0069` -- cumulative silent-IRQ counter export
  (`dos_port_audio_silent_irq_count`); part of the Pixtone probe wiring.
- `patches/SDL/0070` -- v2 Pixtone probe `pix_active` histogram +
  `irq_count` delta fold-in to `[sdl-audiocb]` emit; closes the
  Organya-callback-vs-OPL3-backend wiring gap from v1.
- `patches/SDL_mixer/0002` -- DestroyMixer substep teardown markers.
- `patches/nxengine-evo/0160-0164` -- SFX-stall instrumentation, Approach-A
  device-frames hint plumbing, Leg A audio mid-gap pump, engine data
  cache, Leg B tick-boundary pump.
- `patches/nxengine-evo/0165` -- engine-side Pixtone multi-source probe
  (v1; the SDL-side v2 re-wire in 0070 closes the wiring gap).

All diagnostic patches stay default-OFF unless their killswitch env-var is
set; production binary behavior unchanged from v1.0.0.

### Next

v1.0.1 ship matrix pending the Lever 3 structural fix for Bug 2:

- Bug 1 quit-hang fix: carry forward.
- Bug 3 `PRELOAD_MIDI`: flip to default-ON.
- Bug 2 Lever 3 (Pixtone PCM mix in IRQ-5 ISR): author + gate + operator
  iter; ~2-week scope.
- Bug 4 Lever 2b (MidiScheduler tick from timer ISR): independently
  designed; ships parallel to Lever 3 if operator authorizes the work.
- Lever 1 (DOOM-style channel-priority preemption) + Lever 4 (audio ring
  depth + drain rate): designed and tested; ship dormant as killswitched
  future infrastructure.

## [1.0.0] -- 2026-05-18 -- correct game speed by default

The milestone release: Cave Story plays at its intended speed on the reference
PC. The render rate is hardware-bound near 30 fps, but game logic now advances
on a fixed 50 Hz clock, so movement, animation, and timing run at the speed the
game was authored for -- it no longer feels sluggish. Built on the 0.1.0
foundation across the wave 18-63 arc.

### Added

- **Three selectable music backends**, chosen with the `SDL_HINT_DOS_AUDIO_BACKEND`
  environment variable: `opl3` (default -- SB16 / Sound Blaster Pro 2 OPL3 FM synth;
  moving music off the CPU's software mixer is worth ~+8.77 fps at the canonical
  scene), `organya` (the original 2004 `.org` software synthesizer -- faithful
  timbre), and `wb` (WaveBlaster header daughterboard). MIDI source files select
  independently via `SDL_HINT_DOS_AUDIO_MIDI_SOURCE` (`wiimidi` / `orgmid`).
- **Render + audio optimization (waves 18-55).** Real-HW median climbed from the
  0.1.0 ~25 fps title to a ~30 fps production floor at the canonical Mimiga Village
  heavy-music scene. Headline wins: OPL3 audio offload, the backdrop render cache +
  skip-when-unchanged, INDEX8 fast-path tile blits, the `mds_clear` coverage LUT,
  and clear-into-backdrop. Every shipped lever has a strict env-var killswitch
  (reference: `docs/internal/BOOT.md`). Levers that measured flat or negative
  (VRAM-resident page-flip, asm opaque-span blit) stay in-tree default-OFF as
  documented failed experiments.
- **The render path is measured-closed at ~30 fps.** Every CPU and Cirrus-chip
  render lever has been measured to conclusion; the remaining gap to Cave Story's
  50 fps design rate is bounded by the reference PC's memory bandwidth and is not
  recoverable in software on the faithful render path. An opt-in **Performance
  Mode** (`SDL_HINT_DOS_PERF_MODE`, graduated fidelity reduction) trades
  visual detail for fps; its faithful-tier cuts measured flat on real hardware.
- **Fixed-Timestep mode -- now the default** (`SDL_HINT_DOS_FIXED_TIMESTEP`).
  NXEngine couples game logic 1:1 to render, so at a ~30 fps render the game played
  at ~60% of its authored 50 Hz speed ("sluggish"). Fixed-Timestep advances logic
  on a fixed 50 Hz accumulator decoupled from render, so the game plays at correct
  speed at full fidelity, with no visual cost and no render-fps regression --
  real-HW instrumentation confirms steady-state gameplay logic at ~50 Hz. Reaching
  default-ON took fixing a use-after-free crash on the `FIXED_TIMESTEP=1` path, a
  backdrop-rendering flicker, and a textbox/screen-effect timing desync, each found
  and resolved during the wave 56-63 arc. `SDL_HINT_DOS_FIXED_TIMESTEP=0`
  reverts to the legacy 1:1-coupled loop, which stays byte-identical to prior
  production.
- **Diagnostic probes + emulation harnesses.** `make probes` builds standalone
  DJGPP diagnostic binaries under `tests/probes/` (memory bandwidth, DPMI thunk
  cost, cache behavior, Cirrus BLT throughput, and more; gitignored). `tools/86box-*.sh`
  add 86Box tier-2 emulation alongside the DOSBox-X smoke. TAS record/replay gives
  deterministic, hands-off perf measurement.
- **Build + asset tooling.** `scripts/fetch-vendor-binaries.sh` + `vendor/binaries.manifest`
  fetch the DOS runtime binaries (CWSDPMI, long-filename TSRs) on demand
  (`make fetch-binaries`). `scripts/fetch-cs-midi.py` fetches the hardware-MIDI
  soundtrack. `tests/run-gameplay-smoke.sh` enforces a boot-banner emit gate;
  `make patches` verifies the patch series re-applies cleanly.

### Changed

- **KPI: 50 fps median**, matching Cave Story's `GAME_FPS=50` design rate. The
  reference PC is render-bound near 30 fps; Fixed-Timestep mode (now the default)
  closes the *speed* gap so the game plays correctly regardless of the render rate.
- **Default music backend is now OPL3** (was organya). The FM-synth offload is the
  single largest fps win; `SDL_HINT_DOS_AUDIO_BACKEND=organya` restores the
  original 2004 synthesizer.
- **Direct-VESA framebuffer path default-ON** -- writes the framebuffer straight to
  VRAM, bypassing the SDL present path; `SDL_HINT_DOS_DIRECT_VESA=0` reverts.
- Build and contributor documentation consolidated under `docs/`.

### Removed

- Vendored DOS binaries and ~13 MB of real-hardware capture photos are no longer
  tracked in git -- binaries fetch on demand, captures live outside the repo.
- Internal team-coordination plan documents removed from tracking (gitignored).

### Repository

- Git history was rewritten once (2026-04-30, `git filter-repo`) to purge the
  now-untracked binary artifacts and internal docs; all commit SHAs from the
  project's earliest history forward are new.

### Known issues

- With Fixed-Timestep mode (the default), the save-select and stage-select menu
  slide-in animations play at about half speed. Cosmetic;
  `SDL_HINT_DOS_FIXED_TIMESTEP=0` restores their original pace.
- A faint background noise is audible on the OPL3 music backend.
- Small patches of a cave's parallax backdrop briefly flicker to black in some
  "valley" terrain. Intermittent and cosmetic.

---

## [0.1.0] -- 2026-04-30 -- first playable release

**Cave Story running on vintage Pentium-class DOS hardware.** Real-HW title screen
at **25.6 fps** on the reference PC (Pentium OverDrive 83 MHz / Cirrus CL-GD5430 /
SB16) -- a 54x improvement over the 0.47 fps first-boot baseline. Music, audio,
keyboard input, the title screen, and the opening cutscene render correctly.

Release binary: `DOSKUTSU.EXE`, 6,022,940 bytes, built from the Phase 9 wave-17.6
patch series.

Built across the Phase 0-9 arc:

- **SDL3 DOS port.** NXEngine-evo cross-compiled with DJGPP against SDL3 (DOS
  backend, [PR #15377](https://github.com/libsdl-org/SDL/pull/15377)) + SDL3_mixer +
  SDL3_image, statically linked, run under CWSDPMI. The engine was migrated SDL2 ->
  SDL3 directly in source (the "Path B" plan amendment) after sdl2-compat proved
  structurally infeasible to static-link on DOS.
- **The framebuffer wall.** First visible title-screen output required opting into
  the SDL3-DOS fast-path framebuffer hint; a ladder of diagnostic patches
  root-caused why normal-path flushes were writing nowhere visible.
- **Performance: 0.47 -> 25.6 fps.** The decisive levers were INDEX8 8bpp mode
  (halving framebuffer bytes per frame), the `map_draw_backdrop` render cache, and
  dirty-rect tracking. Partial-flush approaches were tried and reverted -- per-rect
  dispatch cost exceeded the bytes-saved win -- and remain in-tree as opt-in.
- ~85 local patches across SDL3-DOS and NXEngine-evo, kept as numbered
  `patches/<vendor>/NNNN-*.patch` files rather than vendored modified source.

Known issues at 0.1.0: keyboard IRQ-1 first-fire delay (~30 s after launch);
audio chop in effect-heavy scenes; a cosmetic resolution-label bug in the options
menu (actual mode is 320x240).
