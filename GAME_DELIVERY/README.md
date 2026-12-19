# Code Realm — delivery, assets, and Windows pipeline

The repository has one Godot 4.8 project at its root. Open the repository root `project.godot`; the former `GAME_DELIVERY/Game_Project` directory has been removed from the project layout.

This folder contains supporting delivery material:
- `Original_Assets/` — original source archives and package documentation.
- `Build_Reports/` — source-asset inventory, generated reports, and delivery manifest.
- `Documentation/` — architecture, release scope, implementation status, and asset notes.
- `Development_Tools/` — asset audit, manifest verification, deterministic packaging, LimboAI provisioning, and Windows build/test scripts.
- `Packaging/` — NSIS installer definition.

## Build the unified game

Open the repository root in Godot 4.8 or run the Windows build script:

    pwsh -File GAME_DELIVERY/Development_Tools/build_windows_v1.ps1 -GodotPath <Godot-Console-Executable> -WorkspaceRoot <Repository-Root>

The scripts provision the pinned LimboAI Windows extension in root `addons/limboai`, import the root project, run `tests/test_runner.gd`, export the Windows executable, build Setup and Portable packages, then smoke-test installation, launch, and uninstall.

The source delivery archive includes the root Godot project, game assets, the original source archives, tests, and delivery documentation. The delivery manifest covers `GAME_DELIVERY/` plus the root LimboAI runtime files.

See `Documentation/STATUS.md`, `Documentation/ARCHITECTURE.md`, `Documentation/V1_FINISH_PIPELINE.md`, and `../docs/technical/PYTHON_WORKBENCH_ROADMAP.md`.
