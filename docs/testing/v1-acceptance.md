# V1 Acceptance Gate

## Release intent

A desktop-first, single-player learning RPG vertical slice with one polished starter zone and one introductory lesson. This is not a full Python runtime or a production online service.

## Functional acceptance

- [ ] Clean import with Godot 4.8 stable; no parser or resource errors.
- [ ] Title screen loads the brand logo and academy backdrop.
- [ ] Player name is bounded and saved before entering the world.
- [ ] Player can move, jump, look around, and interact with the mentor.
- [ ] Dialogue, lesson, pause, and settings each acquire/release only their own input lock.
- [ ] Lesson catalog rejects missing/unsupported schema and duplicate lesson IDs.
- [ ] The first lesson accepts exactly one supported literal print() statement; other forms receive clear feedback.
- [ ] A correct lesson is rewarded only once; an incorrect answer grants nothing.
- [ ] XP and level are derived from one authoritative XP value.
- [ ] Save writes use a temporary file, preserve a backup, and recover from a corrupt primary save.
- [ ] Arabic RTL and English LTR layouts work; code input stays LTR.
- [ ] Dark/light themes apply consistently to every screen.
- [ ] Camera sensitivity and master volume preferences persist.
- [ ] Escape opens/closes pause; returning to menu safely unpauses the tree.
- [ ] Headless title-screen and gameplay-scene startups pass.
- [ ] Full manual journey passes: menu → world → mentor → wrong answer → correct answer → result → close/reopen → restored progress.

## Verification evidence

- Python structure tests: run by python -m unittest discover -s tests -v.
- Godot logic/save tests: run by godot --headless --path . --script res://tests/run_godot_tests.gd.
- Godot import, title start, and gameplay start: run by the GitHub Actions workflow.
- Manual controls, display scaling, RTL shaping, and desktop export must be recorded before release.

## Explicitly deferred

- General Python execution/sandbox: V3.
- Mobile touch controls and Android APK acceptance: later platform release.
- Additional lessons, multi-zone quest chain, cloud accounts/sync, multiplayer, and online services: later roadmap releases.
- Final production 3D character/creature models, voice acting, and sound design: later art milestone.
