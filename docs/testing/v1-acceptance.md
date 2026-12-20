# Windows V1 acceptance gate

## Release intent

A single-project, desktop-first, single-player 3D programming-learning RPG. The whole game opens from the repository-root `project.godot` and `scenes/main.tscn`. V1 targets Windows x86_64 and includes the 3D adventure foundation plus a three-lesson bilingual Python foundations path. It does not include a general Python runtime or online service.

## Automated checks with a verified baseline

The following are supported by successful GitHub Actions run 50521985337 on 2026-12-19, source commit `3d84a49ba2fd46223cb4000900cf31c3c7cee86a0a5fbfec2152be16406838a9`:

- [x] Exactly one Godot project exists at the repository root; the old nested project is absent.
- [x] Godot 4.8 imports/parses the project without script/parser or extension-load errors.
- [x] Root main scene and gameplay scene start headlessly.
- [x] LimboAI 1.9.0 native classes, enemy/NPC behavior trees, and live BTPlayer instances initialise.
- [x] All ten realm models/mentor definitions are loadable through the shared hub runtime.
- [x] The test harness exercises save schema validation, version 1/2 migration, corruption recovery, backup preservation, and save/reload.
- [x] World/lesson rewards, XP progression, replay protection, and starter-quest progression are covered by automated assertions.
- [x] Python foundations lessons are bilingual, ordered, persisted, and replay-safe; the checker remains deliberately restricted.
- [x] Delivery-tool tests validate source archives, GLB inventory, manifests, packaging, and integrity failure cases.
- [x] Windows Godot import, LimboAI provisioning/hash verification, EXE export, headless launch, NSIS Setup build, silent install, installed launch, and uninstall passed.

Baseline output: **449 Godot checks passed, 0 failed**. Main-project structure suite: 7 passed. Delivery-tooling suite: 6 passed. Repository contracts: 7 passed. [Unified Windows run 50521985337](https://github.com/mahmoudfarhatwork-hub/Code_Realm/actions/runs/50521985337).

**Important:** PR #12 has subsequent test additions for English quest-state rendering, pause/settings language rebuilding, failed-save rollback, and Windows result-summary labeling. Those newer changes are not covered by the baseline above until a fresh run succeeds on the current PR head.

## Current gameplay and Python acceptance scope

The following are part of the current V1 implementation and automated test coverage. Latest additions to English quest rendering and failed-save rollback still await a fresh CI result as stated above.

- Three bilingual Python starter lessons: string output, variable output, and integer addition.
- Logic Beacon quest starts from the mentor interaction; completion grants +100 bonus XP and a unique badge.
- The pause overlay freezes gameplay and supports resume, settings, and return-to-menu routing.
- Progression and local preferences use the shared versioned save.
- The ten realm definitions share one hub-style playable environment; they are not ten distinct playable regions.

## Manual Windows acceptance — still pending

- [ ] Full keyboard/mouse playthrough on a physical Windows PC.
- [ ] Arabic shaping, RTL layout, English LTR, and code-editor LTR verified visually.
- [ ] Window resizing, common display scaling, and accessibility options reviewed on screen.
- [ ] Fresh Windows user-profile save/reload and corruption recovery tested on a physical machine.
- [ ] Upgrade over a previous install, uninstall, and save-data retention behavior reviewed.
- [ ] Minimum supported hardware performance and stability reviewed.
- [ ] Redistribution license review completed for all supplied assets and add-ons.

## Product limitations and deferred work

- The Python Foundations Lab is a lesson UI with three deterministic restricted checkers. It is not CPython, a persistent REPL, general terminal, package manager, debugger, or arbitrary code execution environment. See `docs/technical/PYTHON_WORKBENCH_ROADMAP.md`.
- Android/iOS touch adaptation belongs to V2.
- Separate authored realm regions, expanded quests/NPC roles/combat, production weighted character rigs, and final art polish remain later game work.
