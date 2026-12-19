# Verified development status

**Project structure:** single Godot 4.8 project at repository root. The former nested game project has been moved into the root project; `GAME_DELIVERY/` now contains delivery assets, documentation, and tools only.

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

## Python learning status — do not overstate

The game UI now includes a Python Foundations Lab with three bilingual exercises. Completion is saved in the same profile as realm progress.

The three starter exercises still use a restricted deterministic checker. They do **not** execute arbitrary Python and do not yet provide CPython, a persistent REPL, general terminal, debugger, `pip`, or arbitrary multi-file project execution. The complete implementation plan and security requirements are documented in `docs/technical/PYTHON_WORKBENCH_ROADMAP.md`.

## Remaining game work

- The ten realm definitions currently share a hub-style play space. They are not ten separately authored playable regions.
- Current humanoid rigs attach segmented meshes as rigid parts; they are not production weighted skinning.
- Quest chains, richer NPC roles/dialogue, combat balancing, and final animation/art polish remain future work.
- Manual visual playthrough, clean Windows user-profile save/reload, scaling/accessibility review, minimum-hardware performance, upgrade/uninstall behavior, and asset redistribution license review remain release acceptance tasks.

## CI and release evidence

The unified GitHub Actions gate is expected to verify the single project from the repository root:
- Python structure and delivery-tool tests.
- Godot 4.8 import/parser, game integration, shared profile recovery, and Python foundation checks.
- Archive CRC/GLB inventory and delivery manifest/package integrity.
- Windows export, executable smoke launch, NSIS Setup creation, silent install, installed launch, and uninstall.

A CI pass does not replace manual acceptance. The Windows artifact is a release candidate until the manual acceptance work is completed.
