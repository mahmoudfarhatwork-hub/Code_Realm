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

The V1 baseline changes from PR #12 were merged into `main` on 2026-12-23. The merged baseline includes:

- Bilingual first-world mentor dialogue and a persisted three-stage Logic Beacon quest, including HUD status, a unique badge, and a one-time +100 XP quest reward.
- Pause screen with resume, settings return routing, and scene-tree pause.
- Arabic/English labels, tile instructions, mentor missions, completion explanations, and feedback for all ten catalogue entries. These are catalogue entries; the project still has one shared playable hub, not ten separate playable realms.
- Level/XP HUD, first-clear reward details, replay-safe feedback, and version-3 save migration from versions 1 and 2.
- Bilingual Python Foundations Lab with three restricted-checker lessons, left-to-right code editing, and saved text-scale/high-contrast preferences.
- Automated coverage for quest/progression rollback, invalid/locked world transitions, Arabic/English quest UI, and Windows validation summaries.

PR #12 is closed and merged. PR #14 is a separate Draft adding an automated GLB import audit to the real game project. PR #13 is a separate Draft for a CPython worker proof and expanded curriculum.

## Python learning status — do not overstate

The game UI includes a Python Foundations Lab with three bilingual exercises. Completion is saved in the same profile as realm progress.

The three starter exercises use a restricted deterministic checker. They do **not** execute arbitrary Python and do not yet provide CPython, a persistent REPL, general terminal, debugger, `pip`, or arbitrary multi-file project execution. The complete implementation plan and security requirements are documented in `docs/technical/PYTHON_WORKBENCH_ROADMAP.md`.

## Automated CI evidence — latest inspected Draft PR

Verified on 2026-12-25, using PR #14 head commit `cf3d1dfa47a0aa5b03ae279c27f867e76925a735847f0b833225b81d1f60191d`, based on the merged `main` baseline:

- Godot runtime integration: **567 passed, 0 failed**.
- Actual-project GLB audit: **92/92 loaded and instantiated**, 2,215 MeshInstance3D nodes, 2,215 surfaces, zero failures.
- Main-project structure tests: **7 passed**.
- Delivery-tooling tests: **6 passed**.
- Repository contract tests: **8 passed**.
- Godot 4.8 import/parser, LimboAI v1.9.0 provisioning/hash verification, main-menu startup, gameplay startup, and the all-model import audit: passed.
- Windows validation summary: `import_exit=0`, `import_errors=False`, `test_exit=0`, `passed=567`, `failed=0`.
- Windows EXE export and headless smoke launch: passed.
- NSIS Setup build, silent install, installed EXE smoke launch, and silent uninstall pipeline: passed.
- [Unified Repository Integration run 51779868772](https://github.com/mahmoudfarhatwork-hub/Code_Realm/actions/runs/51779868772).

Release-candidate artifact: `CodeRealm-Unified-Windows-V1`, **130,480,996 bytes**, SHA-256 `ffd1b9b9dca52cf7cc150ea3e1126b4895c03851b3e75098a12063c0727576df`. GitHub retention expiry: **2027-01-08 11:46 UTC**.

PR #14 is still Draft and not merged. The audit therefore validates the proposed PR head but is not yet part of `main`. PR #13's CPython worker is likewise a standalone Draft proof and is not a shipped game feature.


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
