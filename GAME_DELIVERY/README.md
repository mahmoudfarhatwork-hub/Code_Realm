# Code Realm development delivery

This is an active Godot project delivery on the `development/full-game` branch. It is an early playable foundation, not the complete ten-world game or a release build.

## Contents

- `Game_Project/` — editable Godot 4.8 project.
- `Original_Assets/` — unchanged supplied archives and package documentation.
- `Build_Reports/asset_inventory.json` and `.csv` — archive checksums and inspected model metadata.
- `Build_Reports/godot_editor_import.log`, `godot_runtime_startup.log`, and `godot_tests_current.log` — latest actual engine outputs.
- `Documentation/` — verified scope, architecture, limitations, and asset/animation facts.
- `Development_Tools/` — repeatable asset audit and generated audio source.

## Engine and run

Exact tested engine: **Godot 4.8.stable.official.6b1d9928d**, Windows x86_64. Open `Game_Project/project.godot` in Godot 4.8 and run the main scene. The project uses GDScript and GL Compatibility rendering.

Run the test harness from the project folder:

```powershell
& 'C:\path\to\Godot_v4.8-stable_win64_console.exe' --headless --path . --script res://tests/test_runner.gd
```

The latest run records 78 passed checks and one failed LimboAI native extension load check. See `Documentation/STATUS.md` for detail. Runtime animation rigs are procedural rigid-part rigs made from named mesh segments; the source GLBs remain unchanged static assets and are not skinned or animated.

## Build/export

The editable project can be opened and run using the tested engine. No Windows executable or installer is included: export templates and a tested export preset were not supplied, and a distributable build has not been verified.

Re-audit the provided package folder with `python Development_Tools/audit_assets.py --source "C:\path\to\supplied-assets"`. Rebuild the SHA-256 file list with `python Development_Tools/build_manifest.py` after changing delivery files. The manifest excludes its own hash row.
