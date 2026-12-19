# Code Realm — Development delivery

This branch contains the larger Godot 4.8 game prototype under `Game_Project/`. It is an early playable foundation and Windows release candidate, not a finished ten-world game or a final public V1 release.

The repository currently carries two separately rooted Godot projects:
- `main`: the smaller connected desktop learning vertical slice.
- `development/full-game`: the larger 3D game in `GAME_DELIVERY/Game_Project/`.

The unified repository workflow tests both project trees against the same resolved source revisions. Do not treat one project folder as a copy of the other.

## Contents

- `Game_Project/` — editable Godot 4.8 game.
- `Original_Assets/` — source archives and package documentation.
- `Build_Reports/` — asset inventory and generated build/test evidence.
- `Documentation/` — architecture, release scope, current limitations, and asset audit.
- `Development_Tools/` — asset audit, manifest, verification, packaging, audio generation, and Windows build tools.

## Engine and run

- Engine: **Godot 4.8.stable.official.6b1d9928d**.
- Renderer: Godot Compatibility.
- Runtime target: Windows x86_64 desktop for V1.
- Native behavior dependency: LimboAI v1.9.0, downloaded and SHA-256 verified by the Windows build workflow.

Open `Game_Project/project.godot` in Godot 4.8 and run the main scene.

Run the Godot integration tests from the project folder:

```powershell
& 'C:\path\to\Godot_v4.8-stable_win64_console.exe' --headless --path . --script res://tests/test_runner.gd
```

Run the complete Windows import, test, export, installer, install, launch, and uninstall check from the repository root:

```powershell
powershell -ExecutionPolicy Bypass -File GAME_DELIVERY/Development_Tools/run_v1_windows_checks.ps1 -GodotConsolePath 'C:\path\to\Godot_v4.8-stable_win64_console.exe'
```

## Automated verification

The unified GitHub Actions workflow validates:
- Root `main` project: Python structure tests, Godot import/parser, logic and persistence tests, and headless title/gameplay startup.
- Delivery tools: Python compilation, ZIP CRC/audit behavior, GLB inventory, manifest verification, deterministic packaging, worktree/index drift, required Windows runtime DLLs, and generated WAV structure.
- Cross-project contracts: Godot version and renderer alignment, project entry scenes and autoload paths, Arabic/English resources, release-scope documentation, asset inventory, and both projects' CI/test entry points.
- Windows delivery: LimboAI acquisition and hashes, Godot integration tests, export, executable smoke launch, NSIS setup build, silent install, installed-game launch, uninstall, and artifact upload.

The latest successful unified run before the added cross-project contract layer recorded:
- Main project: 14 Python tests and Godot logic/persistence tests with 0 failures; title and gameplay scenes launched.
- Delivery-tooling integration: 6 tests passed.
- Windows Godot suite: 120 passed, 0 failed; Windows build, installer, launch, and uninstall passed.

The workflow is being rerun after adding the cross-project contract checks. Use the newest successful run as the authoritative result.

## Current product limits

- The ten realm models still appear in one shared hub-style scene; they are not ten separately authored playable levels.
- The lesson engine validates a constrained set of learning tasks. It does not execute arbitrary Python.
- Runtime humanoid rigs attach separate mesh parts rigidly; they are not production weighted skinning.
- NPC behavior, combat, quests, and role-specific interactions remain prototype-level.
- Android/iOS and touch controls belong to V2, not the V1 Windows build.
- Asset licenses and redistribution rights still need a release/legal review.

A passing CI run proves the automated checks and build pipeline passed. It does not replace physical-device manual gameplay, clean-machine save/restore, accessibility/RTL, minimum-hardware performance, or final V1 acceptance.
