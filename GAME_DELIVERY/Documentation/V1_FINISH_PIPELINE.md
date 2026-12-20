# Unified Windows V1 finish pipeline

## Purpose

Build and test the one Godot project rooted at the repository root. Windows-only work runs on a GitHub-hosted Windows runner; the local developer machine does not need Godot, Blender, NSIS, or Windows to execute the hosted pipeline.

## What the pipeline does

1. Downloads the exact source snapshot and prepares a local SHA-1 Git index for delivery-manifest tools.
2. Acquires the official Godot 4.8 Windows x86_64 editor package and verifies its pinned SHA-256.
3. Acquires the official Godot 4.8 export templates, verifies their pinned SHA-256, and extracts the Windows x86_64 release template.
4. Runs `GAME_DELIVERY/Development_Tools/prepare_limboai_windows.ps1`, which downloads the pinned official LimboAI v1.9.0 Godot 4.8 package, verifies its archive hash, and places the required Windows DLLs under root `addons/limboai/bin`.
5. Imports the root `project.godot` in headless Godot and runs `res://tests/test_runner.gd`.
6. Stages the verified root LimboAI DLLs, generates the SHA-256 delivery manifest from the Git index, verifies staged delivery files, and creates a deterministic source archive.
7. Exports `CodeRealm.exe` using the root `export_presets.cfg`.
8. Starts the exported EXE headlessly and checks its runtime log.
9. Builds `CodeRealm-Setup.exe`, silently installs it into a temporary folder, starts the installed game, and silently uninstalls it.
10. Creates portable/source archives, a build report, checksums, and diagnostic logs as GitHub Actions artifacts.

## Unified repository validation

The `Unified Repository Integration` workflow validates the single Godot project from the repository root:
- Python project-structure tests and the Godot runtime integration harness.
- Godot 4.8 import/parser and main/gameplay scene startup.
- Python delivery-tool compilation, ZIP CRC/GLB inventory, manifest/index verification, deterministic source packaging, negative integrity cases, and generated WAV validation.
- Repository contracts: exactly one `project.godot`, root main-scene/autoload resolution, LimboAI dependency path, bilingual UI/lessons, release boundaries, and asset inventory.
- Windows import, LimboAI provisioning, export, EXE smoke launch, NSIS Setup, silent install, installed launch, and silent uninstall.

The workflow validates a single source snapshot; it does not represent two separate Godot projects. The former `GAME_DELIVERY/Game_Project` folder is no longer part of the project structure.

## Verified release-candidate evidence — 2026-12-20

Source commit: `a7ab7c1c6ca55c0125676f13846cb2f5b6a1fd7d29068ca13b0e14c8ef0cbb4c`.

- Godot 4.8 import and LimboAI v1.9.0 provisioning/hash verification passed.
- Godot runtime integration: **478 passed, 0 failed**.
- Main-project structure tests: **7 passed**.
- Delivery-tooling tests: **6 passed**.
- Repository contract tests: **8 passed**.
- Main menu and gameplay headless startup passed.
- Windows validation summary: `import_exit=0`, `import_errors=False`, `test_exit=0`, `passed=478`, `failed=0`.
- Windows x86_64 EXE export and headless smoke launch passed.
- NSIS Setup build, silent install, installed EXE smoke launch, and silent uninstall pipeline passed.
- Delivery manifest, Git-index verification, source/portable packaging, and artifact upload passed.

Runs:
- [Godot V1 validation — 50680184094](https://github.com/mahmoudfarhatwork-hub/Code_Realm/actions/runs/50680184094).
- [Unified Repository Integration — 50680184097](https://github.com/mahmoudfarhatwork-hub/Code_Realm/actions/runs/50680184097).

Artifact:
- `CodeRealm-Unified-Windows-V1` — 130,476,040 bytes (about 130.5 MB).
- SHA-256: `d3c32cbddeb81cb779b02e005eb5455674a300b846fe37339b3ab915103e84b8`.
- GitHub retention expiry: 2027-01-03 21:10 UTC.

The headless Godot process printed a non-fatal `1 resources still in use at exit` diagnostic after the successful 478/0 result. The workflow remained green; cleanup is a minor follow-up, not a failing test.

## Release output

The pipeline produces a release candidate, not a final public release:
- `CodeRealm.exe` and required runtime libraries.
- `CodeRealm-Setup.exe`.
- `CodeRealm-Windows-x64-portable.zip`.
- `CodeRealm-source-delivery.zip`.
- `SHA256SUMS.txt`.
- Windows build report and raw diagnostics (inside the uploaded CI artifact).

No public v1.0.0 tag or release is created automatically. Manual visual playthrough, clean-profile save/reload, accessibility/scaling review, minimum-hardware profiling, upgrade/uninstall review, and asset-license review remain separate acceptance work.
