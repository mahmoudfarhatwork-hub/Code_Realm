# Verified development status

**Project structure:** one Godot 4.8 project at the repository root. The former nested game project has been moved into the root project; `GAME_DELIVERY/` contains source assets, documentation, tests, and build tools only.

## Release boundaries

- **V1:** Windows x86_64 desktop, keyboard/mouse, local profile, export and installer.
- **V2:** Android/iOS adaptation, touch controls, responsive mobile UI, lifecycle handling, mobile profiling, and platform export.
- The current renderer is Godot Compatibility. V2 still requires real-device performance and interaction testing.

## Unified game architecture

- Root entry: `project.godot`.
- Main scene: `scenes/main.tscn`.
- Game host: `scripts/main_game.gd`.
- Game UI: `scripts/game_ui.gd`.
- Shared local progression: `systems/progress_store.gd`.
- Realm catalogue and tile challenge engine: `systems/game_catalog.gd`, `systems/lesson_engine.gd`.
- LimboAI behavior integration: root `addons/limboai` and `systems/limbo_ai_factory.gd`.
- Python foundations: `scripts/python_lab.gd`, `scripts/lesson_catalog.gd`, `scripts/lesson_validator.gd`, and `data/lessons/`.

## Current V1 content

The current V1 working branch is PR #12:
- Bilingual first-world mentor dialogue and a persisted three-stage Logic Beacon quest, including HUD status, a unique badge, and a one-time +100 XP quest reward.
- Pause screen with resume, settings return routing, and scene-tree pause.
- Arabic/English labels, tile instructions, mentor missions, completion explanations, and feedback for all ten catalogue entries. These are catalogue entries; the project still has one shared playable hub, not ten separate playable realms.
- Level/XP HUD, first-clear reward details, replay-safe feedback, and version-3 save migration from versions 1 and 2.
- Bilingual Python Foundations Lab with three restricted-checker lessons, left-to-right code editing, and saved text-scale/high-contrast preferences.
- Automated coverage for English quest-state rendering, language rebuilds while paused, failed-save rollback across progression actions, invalid/locked world transitions, and accurate Windows validation summaries.

PR #12 remains an open **Draft** and is not merged into `main`.

## Python learning status — do not overstate

The game UI includes a Python Foundations Lab with three bilingual exercises. Completion is saved in the same profile as realm progress.

The three starter exercises use a restricted deterministic checker. They do **not** execute arbitrary Python and do not yet provide CPython, a persistent REPL, general terminal, debugger, `pip`, or arbitrary multi-file project execution. The complete implementation plan and security requirements are documented in `docs/technical/PYTHON_WORKBENCH_ROADMAP.md`.

## Automated CI evidence — latest PR head

Verified latest-head evidence (2026-12-20)

- Tested PR #12 head: `196051e0029bea9216fd72bb323c5d50eb3767ac39a8015ebd32272923797536`.
- Godot runtime integration: **567 passed, 0 failed**.
- Main-project Python structure tests: **7 passed**.
- Delivery-tooling tests: **6 passed**.
- Repository contract tests: **8 passed**.
- Godot 4.8 import/parser, LimboAI v1.9.0 provisioning/hash verification, main-menu startup, and gameplay startup: passed.
- Windows validation summary: `import_exit=0`, `import_errors=False`, `test_exit=0`, `passed=567`, `failed=0`.
- Windows EXE export and headless smoke launch: passed.
- NSIS Setup build, silent install, installed EXE smoke launch, and silent uninstall pipeline: passed.
- Git-index delivery manifest, source/portable packaging, and upload: passed.
- Godot validation run: [50683158966](https://github.com/mahmoudfarhatwork-hub/Code_Realm/actions/runs/50683158966).
- Unified integration and Windows artifact run: [50683158966](https://github.com/mahmoudfarhatwork-hub/Code_Realm/actions/runs/50683158966).

Release-candidate artifact: `CodeRealm-Unified-Windows-V1`, **130,474,858 bytes** (about 130.5 MB), SHA-256 `7cf88dac030f5a77606190e0745202c42218e7dd180e4b91aaabe5b1b647c49a`. The uploaded artifact is retained by GitHub until **2027-01-03 21:38 UTC**.

The headless Godot process also printed a non-fatal `1 resources still in use at exit` diagnostic after the successful 478/0 result. It did not fail either workflow, but cleanup of that resource reference remains a minor technical follow-up.

PR #12 remains open as a **Draft** and is not merged. The verified Windows output is a release candidate, not final V1 approval.

## Remaining V1 acceptance work

These still require a physical Windows device and/or human review; CI cannot substitute for them:

- Full visual keyboard/mouse playthrough on a physical Windows machine.
- Clean Windows user-profile save/reload and corruption-recovery acceptance.
- Arabic shaping/RTL, English LTR, display scaling, and accessibility review.
- Minimum-target-hardware performance and stability review.
- Upgrade/uninstall behavior and save-data retention review on a clean physical machine.
- Asset and add-on redistribution license review.

## Product work still unfinished

- The ten realm definitions share one hub-style play space; they are not ten separately authored playable regions.
- Current humanoid rigs attach segmented meshes as rigid parts; they are not production weighted skinning.
- V1 includes one Logic Beacon starter quest. Broader quest chains, richer NPC roles/dialogue, combat balancing, and final animation/art polish remain future work.
- The Python Lab has three introductory exercises only; a real interpreter, workspace, terminal, debugger, package manager, and execution sandbox remain planned work.
- Android/iOS and touch adaptation remain V2.
