# Windows V1 acceptance gate

## Release intent

A single-project, desktop-first, single-player 3D programming-learning RPG. The whole game opens from the repository-root `project.godot` and `scenes/main.tscn`. V1 targets Windows x86_64 and includes the 3D adventure foundation plus a three-lesson bilingual Python foundations path. It does not include a general Python runtime or online service.

## Automated acceptance — latest inspected Draft PR head

The latest inspected end-to-end checks passed on 2026-12-25 for Draft PR #14 source commit `cf3d1dfa47a0aa5b03ae279c27f867e76925a735847f0b833225b81d1f60191d`, based on merged `main` commit `9e7cb538b4db4d24ad7609cf120096e56dda889fadc3a3529228f9aa88c11160`. PR #14 remains Draft and is not merged.

- [x] Exactly one Godot project exists at the repository root; the old nested project is absent.
- [x] Godot 4.8 imports/parses the project without script/parser or extension-load errors.
- [x] Root main scene and gameplay scene start headlessly.
- [x] LimboAI 1.9.0 native classes, enemy/NPC behavior trees, and live BTPlayer instances initialise.
- [x] Ten realm models/mentor definitions load through the shared hub runtime.
- [x] Save schema validation, version migrations, corruption recovery, backup preservation, save/reload, and forward-compatible lesson IDs are covered by automated tests.
- [x] Failed-save rollback is covered for progression and preference actions.
- [x] Invalid and locked world transitions are rejected without replacing the active world.
- [x] World/lesson rewards, XP progression, replay protection, starter-quest progression, and Arabic/English quest UI rendering are covered.
- [x] Pause/settings language rebuild preserves the active overlay and paused game state.
- [x] Python Foundations lessons are bilingual, ordered, persisted, and replay-safe; the checker remains deliberately restricted.
- [x] Delivery-tool tests validate source archives, GLB inventory, manifests, packaging, and integrity failure cases.
- [x] A Godot 4.8 headless audit imports and instantiates every GLB under `assets/models/` in the actual Code Realm project and verifies non-empty `MeshInstance3D` surface resources. This is an engine compatibility gate, not a visual-quality sign-off.
- [x] Repository contracts validate the single root project, entry scene/autoloads, LimboAI path/version, bilingual resources, and result-summary labels.
- [x] Windows Godot import and LimboAI provisioning/hash verification passed.
- [x] Windows x86_64 EXE export and headless launch passed.
- [x] Player health/death/respawn and safe enemy targeting are covered by runtime tests.
- [x] NSIS Setup build, silent install, installed EXE launch, and silent uninstall pipeline passed.

Latest results:

- Godot runtime integration: **567 passed, 0 failed**.
- Actual-project GLB audit: **92/92 imported and instantiated**, 2,215 MeshInstance3D nodes, 2,215 surfaces, zero failures.
- Main-project structure tests: **7 passed**.
- Delivery-tooling tests: **6 passed**.
- Repository contract tests: **8 passed**.
- Windows summary: `import_exit=0`, `import_errors=False`, `test_exit=0`, `passed=567`, `failed=0`.
- [Unified Repository Integration run 51779868772](https://github.com/mahmoudfarhatwork-hub/Code_Realm/actions/runs/51779868772).
- Windows artifact: 130,480,996 bytes; SHA-256 `ffd1b9b9dca52cf7cc150ea3e1126b4895c03851b3e75098a12063c0727576df`; expiry 2027-01-08 11:46 UTC.

The import audit confirms engine import and mesh-surface presence only. It does not certify visual quality, materials in live scenes, orientation/scale, collision, navigation, animation, or performance.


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

The automated Windows V1 release-candidate pipeline and Draft PR #14 asset-import audit are green on the inspected PR head. PR #14 is not merged, and this does not constitute final V1 approval. Complete the physical-device/manual checklist, review asset redistribution rights, then perform code review and release sign-off before creating a `v1.0.0` tag.
