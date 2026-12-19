# Changelog

Notable repository changes are recorded here. Entries describe source changes, not shipped game releases.

## Unreleased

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
