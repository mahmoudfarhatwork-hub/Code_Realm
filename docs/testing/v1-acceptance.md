# Windows V1 acceptance gate

## Release intent

A single-project, desktop-first, single-player 3D programming-learning RPG. The whole game opens from the repository-root `project.godot` and `scenes/main.tscn`. V1 targets Windows x86_64 and includes the 3D adventure foundation plus a three-lesson bilingual Python foundations path. It does not include a general Python runtime or online service.

## Automated acceptance — verified current PR head

The following checks passed on 2026-12-20 for source commit `196051e0029bea9216fd72bb323c5d50eb3767ac39a8015ebd32272923797536`:

- [x] Exactly one Godot project exists at the repository root; the old nested project is absent.
- [x] Godot 4.8 imports/parses the project without script/parser or extension-load errors.
- [x] Root main scene and gameplay scene start headlessly.
- [x] LimboAI 1.9.0 native classes, enemy/NPC behavior trees, and live BTPlayer instances initialise.
- [x] Ten realm models/mentor definitions load through the shared hub runtime.
- [x] Save schema validation, version 1/2 migration, corruption recovery, backup preservation, save/reload, and forward-compatible lesson IDs are covered by automated tests.
- [x] Failed-save rollback is covered for quest start, world completion, Python lesson completion, item collection, preferences, tutorial completion, and current-world selection.
- [x] Invalid and locked world transitions are rejected without replacing the active world.
- [x] World/lesson rewards, XP progression, replay protection, starter-quest progression, and Arabic/English quest UI rendering are covered.
- [x] Pause/settings language rebuild preserves the active overlay and paused game state.
- [x] Python foundations lessons are bilingual, ordered, persisted, and replay-safe; the checker remains deliberately restricted.
- [x] Delivery-tool tests validate source archives, GLB inventory, manifests, packaging, and integrity failure cases.
- [x] A Godot 4.8 headless asset audit imports and instantiates every GLB under `assets/models/`, and verifies non-empty `MeshInstance3D` surface resources in the actual Code Realm project. This is an engine compatibility gate, not a visual-quality sign-off.
- [x] Repository contracts validate the single root project, entry scene/autoloads, LimboAI path/version, bilingual resources, and result-summary labels.
- [x] Windows Godot import and LimboAI provisioning/hash verification passed.
- [x] Windows x86_64 EXE export and headless launch passed; explicit NPC model resources are validated.
- [x] Player health/death/respawn and safe enemy targeting are covered by runtime tests.
- [x] NSIS Setup build, silent install, installed EXE launch, and silent uninstall pipeline passed.

Latest results:

- Godot runtime integration: **567 passed, 0 failed**.
- Main-project structure tests: **7 passed**.
- Delivery-tooling tests: **6 passed**.
- Repository contract tests: **8 passed**.
- Windows summary: `import_exit=0`, `import_errors=False`, `test_exit=0`, `passed=567`, `failed=0`.
- [Godot V1 validation run 50683158966](https://github.com/mahmoudfarhatwork-hub/Code_Realm/actions/runs/50683158966).
- [Unified Windows run 50683158966](https://github.com/mahmoudfarhatwork-hub/Code_Realm/actions/runs/50683158966).

## Manual Windows acceptance — still pending

- [ ] Full keyboard/mouse playthrough on a physical Windows PC.
- [ ] Arabic shaping, RTL layout, English LTR, and code-editor LTR verified visually.
- [ ] Window resizing, common display scaling, and accessibility options reviewed on screen.
- [ ] Fresh Windows user-profile save/reload and corruption recovery tested on a physical machine.
- [ ] Upgrade over a previous install, uninstall, and save-data retention behavior reviewed on a clean physical machine.
- [ ] Minimum supported hardware performance and stability reviewed.
- [ ] Redistribution license review completed for all supplied assets and add-ons.

## Product limitations and deferred work

- The Python Foundations Lab is a lesson UI with three deterministic restricted checkers. It is not CPython, a persistent REPL, general terminal, package manager, debugger, or arbitrary code execution environment. See `docs/technical/PYTHON_WORKBENCH_ROADMAP.md`.
- Android/iOS touch adaptation belongs to V2.
- Separate authored realm regions, expanded quests/NPC roles/combat, production weighted character rigs, and final art polish remain later game work.

## Release decision

The automated Windows V1 release-candidate pipeline is green on the current PR head. This does not constitute final V1 approval. Complete the physical-device/manual checklist, review asset redistribution rights, then perform code review and release sign-off before creating a `v1.0.0` tag.
