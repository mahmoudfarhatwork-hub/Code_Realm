# Changelog

Notable repository changes are recorded here. Entries describe source changes, not shipped game releases.

## Unreleased

### Runtime hardening — 2026-12-20
- Added early LimboAI extension loading and native Godot navigation/AI fallbacks for systems without the native extension.
- Made Python lesson IDs and HUD totals catalog-driven; valid future lesson completions no longer invalidate older save files.
- Added player health display, one-time death handling, respawn, and safe enemy targeting while gameplay controls are disabled.
- Replaced runtime NPC directory enumeration with an explicit 40-model export catalog and resource validation.
- Removed the unused duplicate SaveManager persistence implementation and extracted shared ID validation.
- Consolidated automatic validation into the unified workflow, added fork-aware source archive resolution, and pinned the manual Godot workflow's toolchain hash.
- Latest full verification: 567 Godot checks, 7 main-project structure tests, 6 delivery-tooling tests, 8 repository-contract tests, and Windows EXE/Setup/install/launch/uninstall all passed.


### Verification — 2026-12-20
- Added English quest-state UI coverage, pause/settings language-rebuild checks, failed-save rollback checks for persisted progression actions, and rejected-world-transition checks.
- Corrected the Windows validation summary to distinguish process exit codes from assertion counts.
- Latest PR #12 CI passed: 567 Godot checks, 7 main-project structure tests, 6 delivery-tooling tests, and 8 repository-contract tests.
- Windows V1 EXE export, Setup creation, silent installation, installed launch, and silent-uninstall pipeline passed. The uploaded output is a release candidate, not a final V1 release.

### Single Godot project integration
- Consolidated the larger 3D adventure and the compact Python starter path into one Godot 4.8 project at the repository root.
- Moved the former nested game scenes, scripts, systems, assets, audio, localization, LimboAI addon, export preset, and runtime tests into the root project.
- Removed the duplicate nested Godot project and obsolete compact-game runtime scenes/scripts.
- Preserved the brand assets, bilingual lesson JSON, lesson catalog, restricted starter checker, and save validation helpers.

### Unified learning path
- Connected a Python Foundations Lab entry point to the main game menu and HUD.
- Added shared-profile tracking for the three bilingual starter lessons, including duplicate-safe rewards and save/reload validation.
- Added headless checks for the lesson catalog, starter checker behavior, shared profile persistence, and Python Lab wiring.
- The current Lab still uses a restricted deterministic checker; it does not execute arbitrary Python. Full CPython, terminal, debugger, package manager, and isolation are planned in the Python Workbench roadmap.

### Delivery and validation
- Updated Windows import/export/installer scripts to build the root Godot project.
- Updated LimboAI provisioning and manifest verification for the addon at root `addons/limboai`.
- Updated delivery packaging to include the single project and required root runtime dependency files.
- Reworked repository contracts to require exactly one `project.godot`.
