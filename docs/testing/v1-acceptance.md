# Unified Windows V1 Acceptance Gate

## Release intent

A single-project, desktop-first, single-player 3D programming-learning RPG. The whole game opens from the repository-root project.godot and scenes/main.tscn. V1 includes the 3D adventure foundation and a three-lesson bilingual Python foundations path. It does not yet include a general Python runtime or online service.

## Project and gameplay acceptance

- [ ] Exactly one project.godot exists in the repository.
- [ ] Clean import with Godot 4.8 stable; no parser, missing-resource, or extension errors.
- [ ] Main scene, player, third-person camera, mentor, NPC, navigation region, ten portals, and shared hub initialise.
- [ ] Player can move, jump, look around, interact, and pause.
- [ ] LimboAI enemy/NPC behavior classes and runtime instances initialise.
- [ ] Supplied player, mentor, NPC, and world GLBs import from root assets/models.
- [ ] Arabic RTL and English LTR game UI both load; code remains LTR.
- [ ] Shared profile handles progress, preferences, and recoverable local saves.
- [ ] World and Python lesson rewards grant XP exactly once.
- [ ] One XP award can cross multiple level thresholds and reports the resulting level.
- [ ] First-clear result screen shows the exact XP, star, and gem rewards.
- [ ] Replaying a completed challenge shows completion feedback without displaying or granting new rewards.
- [ ] HUD shows current level and progress to the next level in Arabic and English, including a visual XP bar.
- [ ] Version-one and version-two local saves migrate to version three without losing progress, XP, rewards, or preferences; the original file is retained as a backup.

## Python foundations acceptance

- [ ] The first mentor interaction starts a persisted Logic Beacon quest.
- [ ] Completing the first-world challenge completes the quest once and grants +100 bonus XP plus the unique Logic Beacon Badge.
- [ ] HUD and mentor dialogue show not-started, active, and completed quest states in Arabic and English.
- [ ] Replaying the first-world challenge cannot repeat the quest reward.
- [ ] The main menu and in-game HUD both open the Python Foundations Lab.
- [ ] Three bilingual lessons load with ordered prerequisites.
- [ ] Lesson 1 checks a string print statement.
- [ ] Lesson 2 checks a variable assignment and print.
- [ ] Lesson 3 checks integer addition.
- [ ] Incorrect answers grant no reward.
- [ ] Completing a lesson persists in the same profile as realm progress.
- [ ] Replaying a completed lesson cannot grant duplicate rewards.
- [ ] A fresh profile instance can reload Python completion from disk.
- [ ] The Lab clearly identifies that its current checker is restricted and does not execute arbitrary Python.
- [ ] Lab headings, controls, lesson buttons, hints, validation errors, and result feedback follow the selected Arabic/English language.
- [ ] The code editor remains left-to-right in both interface languages.
- [ ] Lab respects saved text-scale and high-contrast accessibility preferences.
- [ ] Closing the Lab returns to the screen from which it was opened (menu or gameplay HUD).
- [ ] First-time lesson completion shows +50 XP, +1 star, and +5 gems; replay feedback does not claim additional rewards.

## Important limitation

The Python Foundations Lab in this V1 integration is a real in-game lesson UI, but its current three exercise types use a deterministic restricted checker. It is not CPython, a persistent REPL, a general terminal, pip/package manager, debugger, or arbitrary code execution environment. The complete real Python Workbench is tracked separately in docs/technical/PYTHON_WORKBENCH_ROADMAP.md.

## Automated evidence

- Python repository structure checks: python -m unittest discover -s tests -v.
- Delivery tooling checks: python -m unittest discover -s GAME_DELIVERY/Development_Tools/tests -v.
- Godot runtime tests: godot --headless --path . --script res://tests/test_runner.gd.
- Unified GitHub Actions import/parser, gameplay startup, asset integrity, delivery manifest, and Windows build/install/uninstall checks.

## Manual Windows acceptance

- [ ] Full keyboard/mouse playthrough on a physical Windows PC.
- [ ] Arabic shaping, RTL layout, English LTR, and code-editor LTR verified.
- [ ] Window resizing, common display scaling, and accessibility options reviewed.
- [ ] Fresh Windows user-profile save/reload and corruption recovery tested.
- [ ] Upgrade over a previous install, uninstall, and save-data retention behavior reviewed.
- [ ] Minimum supported hardware performance and stability reviewed.
- [ ] Redistribution license review completed for all supplied assets and add-ons.

## Deferred

- Real CPython execution, interactive REPL, general terminal, debugger, package management, workspace/files, and Windows sandbox: Python Workbench milestone plan.
- Android/iOS touch adaptation: V2.
- Separate authored realm regions, expanded quests/NPC roles/combat, production weighted character rigs, and final art polish: later game milestones.
