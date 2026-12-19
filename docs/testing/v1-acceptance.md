# V1 Acceptance Gate

## Release intent

A desktop-first, single-player learning RPG vertical slice with one academy zone and a three-lesson introductory path. This is not a full Python runtime or an online service.

## Functional acceptance

- [ ] Clean import with Godot 4.8 stable; no parser or resource errors.
- [ ] Title screen loads the original emblem and academy backdrop.
- [ ] Player name is bounded and saved before entering the world.
- [ ] Player can move, jump, look around, and interact with the mentor.
- [ ] Dialogue, lesson, pause, and settings acquire/release only their own input locks.
- [ ] Lesson catalog loads all three lessons, rejects missing/unsupported schema, invalid exercise type, duplicate IDs, invalid prerequisites, and incomplete Arabic/English translations.
- [ ] Lesson 2 is locked until lesson 1 is complete; lesson 3 is locked until lesson 2 is complete.
- [ ] The checker validates literal string print, a two-line string-variable assignment/print, and one positive-integer addition; all other forms are rejected.
- [ ] Arabic and English each use their own prompt, starter code, hint, and expected output.
- [ ] Each correct lesson is rewarded only once; incorrect answers grant nothing.
- [ ] XP and level are derived from one authoritative XP value.
- [ ] Save writes use a temporary file, rotate a backup, and recover from a corrupt primary save.
- [ ] A reward is not shown as successful if persistence fails.
- [ ] Arabic RTL and English LTR layouts work; the code editor remains LTR.
- [ ] Dark/light themes apply consistently to menu, dialogue, HUD, settings, pause, lesson, and result screens.
- [ ] Camera sensitivity and master volume preferences persist.
- [ ] Escape opens/closes pause; returning to menu safely unpauses the tree.
- [ ] Headless title-screen and gameplay-scene startups pass.
- [ ] Full manual journey passes: menu → world → mentor → lesson 1 → lesson 2 → lesson 3 → path completion → quit/reopen → restored progress.

## Verification evidence

- Python structure tests: python -m unittest discover -s tests -v.
- Godot logic/save tests: godot --headless --path . --script res://tests/run_godot_tests.gd.
- Godot import, title start, and gameplay start: GitHub Actions workflow.
- Manual controls, Arabic shaping, display scaling, clean-profile save recovery, and desktop export must be recorded before release.

## Explicitly deferred

- General Python execution/sandbox: V3.
- Mobile touch controls and Android APK acceptance: later platform release.
- Additional lesson packs and multi-zone quest chains beyond the starter path, cloud accounts/sync, multiplayer, and online services: later releases.
- Final production 3D character/creature models, voice acting, and sound design: later art milestone.
