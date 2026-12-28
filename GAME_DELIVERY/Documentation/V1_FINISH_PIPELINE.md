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

## Verified release-candidate evidence — 2026-12-25

Latest inspected source: Draft PR #14 commit `cf3d1dfa47a0aa5b03ae279c27f867e76925a735847f0b833225b81d1f60191d`, based on merged `main` commit `9e7cb538b4db4d24ad7609cf120096e56dda889fadc3a3529228f9aa88c11160`.

- Godot 4.8 import and LimboAI v1.9.0 provisioning/hash verification passed.
- Godot runtime integration: **567 passed, 0 failed**.
- Actual-project asset audit: **92/92 GLBs imported and instantiated**, 2,215 MeshInstance3D nodes, 2,215 surfaces, zero failures.
- Main-project structure tests: **7 passed**.
- Delivery-tooling tests: **6 passed**.
- Repository contract tests: **8 passed**.
- Main menu and gameplay headless startup passed.
- Windows validation summary: `import_exit=0`, `import_errors=False`, `test_exit=0`, `passed=567`, `failed=0`.
- Windows x86_64 EXE export and headless smoke launch passed.
- NSIS Setup build, silent install, installed EXE smoke launch, and silent uninstall pipeline passed.
- Delivery manifest, Git-index verification, source/portable packaging, and artifact upload passed.

Run:
- [Unified Repository Integration — 51779868772](https://github.com/mahmoudfarhatwork-hub/Code_Realm/actions/runs/51779868772).

Artifact:
- `CodeRealm-Unified-Windows-V1` — 130,480,996 bytes.
- SHA-256: `ffd1b9b9dca52cf7cc150ea3e1126b4895c03851b3e75098a12063c0727576df`.
- GitHub retention expiry: 2027-01-08 11:46 UTC.

PR #14 remains Draft and is not merged. The all-model import audit is verified for its proposed head, not yet part of `main`. This is a release candidate, not final commercial V1 approval.


## Release output

The pipeline produces a release candidate, not a final public release:
- `CodeRealm.exe` and required runtime libraries.
- `CodeRealm-Setup.exe`.
- `CodeRealm-Windows-x64-portable.zip`.
- `CodeRealm-source-delivery.zip`.
- `SHA256SUMS.txt`.
- Windows build report and raw diagnostics (inside the uploaded CI artifact).

No public v1.0.0 tag or release is created automatically. Manual visual playthrough, clean-profile save/reload, accessibility/scaling review, minimum-hardware profiling, upgrade/uninstall review, and asset-license review remain separate acceptance work.
