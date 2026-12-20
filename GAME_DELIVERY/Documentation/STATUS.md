# Verified development status

**Project structure:** one Godot 4.8 project at the repository root. The former nested game project has been moved into the root project; `GAME_DELIVERY/` contains delivery assets, documentation, and build tools only.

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

The current V1 working branch (PR #12) contains:
- A bilingual first-world mentor dialogue and a persisted three-stage Logic Beacon quest (not started → active → complete), including HUD status, a unique badge, and a one-time +100 XP quest reward.
- A pause screen with resume, settings return routing, and scene-tree pause.
- Arabic/English labels, tile instructions, mentor missions, completion explanations, and feedback for all ten catalogue entries. These are catalogue entries; the project still has one shared playable hub, not ten separate playable realms.
- A level/XP HUD, first-clear reward details, replay-safe feedback, and version-3 save migration from versions 1 and 2.
- A bilingual Python Foundations Lab with three restricted-checker lessons, left-to-right code editing, and saved text-scale/high-contrast preferences.

PR #12 remains a **Draft** and is not merged into `main`. Its latest commits add automated coverage for English quest UI states, pause/settings language rebuilds, failed-save rollback, and clearer Windows test-result reporting. Those additions still require a fresh CI run on the latest PR head.

## Python learning status — do not overstate

The game UI includes a Python Foundations Lab with three bilingual exercises. Completion is saved in the same profile as realm progress.

The three starter exercises use a restricted deterministic checker. They do **not** execute arbitrary Python and do not yet provide CPython, a persistent REPL, general terminal, debugger, `pip`, or arbitrary multi-file project execution. The complete implementation plan and security requirements are documented in `docs/technical/PYTHON_WORKBENCH_ROADMAP.md`.

## Automated CI evidence

The latest fully inspected successful baseline is PR #12's earlier head commit `3d84a49ba2fd46223cb4000900cf31c3c7cee86a0a5fbfec2152be16406838a9`, tested on 2026-12-19:

- Godot runtime integration: **449 passed, 0 failed**.
- Main-project Python structure suite: **7 passed**.
- Delivery tooling tests: **6 passed**.
- Repository contract tests: **7 passed**.
- Windows build pipeline: Godot import, LimboAI provisioning and hash checks, delivery manifest verification, EXE export and smoke launch, NSIS installer build, silent install, installed EXE smoke launch, and uninstall all passed.
- Unified Windows release-candidate artifact uploaded: [run 50521985337](https://github.com/mahmoudfarhatwork-hub/Code_Realm/actions/runs/50521985337).
- Separate Godot validation run: [run 50521985285](https://github.com/mahmoudfarhatwork-hub/Code_Realm/actions/runs/50521985285).

**Verification boundary:** the successful runs above predate the latest test and reporting changes now present in PR #12. They are a verified baseline, not proof that the latest PR head has passed. The latest PR commits currently need a fresh workflow execution before their new checks can be marked green.

## Remaining V1 acceptance work

- Manual visual playthrough with keyboard/mouse on a physical Windows machine.
- Clean Windows user-profile save/reload and corruption-recovery acceptance.
- Arabic shaping/RTL, English LTR, display scaling, and accessibility review.
- Minimum-target-hardware performance and stability review.
- Upgrade/uninstall behavior and save-data retention review.
- Asset and add-on redistribution license review.

## Product work still unfinished

- The ten realm definitions share one hub-style play space; they are not ten separately authored playable regions.
- Current humanoid rigs attach segmented meshes as rigid parts; they are not production weighted skinning.
- V1 includes one Logic Beacon starter quest. Broader quest chains, richer NPC roles/dialogue, combat balancing, and final animation/art polish remain future work.
- The Python Lab has three introductory exercises only; a real interpreter, workspace, terminal, debugger, package manager, and execution sandbox remain planned work.
- Android/iOS and touch adaptation remain V2.
