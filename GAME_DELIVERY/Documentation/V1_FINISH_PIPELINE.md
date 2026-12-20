# Unified Windows V1 finish pipeline

## Purpose

Build and test the one Godot project rooted at the repository root. Windows-only work runs on a GitHub-hosted Windows runner; the local developer machine does not need Godot, Blender, NSIS, or Windows to execute the hosted pipeline.

## What the pipeline does

1. Downloads the exact source snapshot and prepares a local SHA-1 Git index for delivery-manifest tools.
2. Acquires the official Godot 4.8 Windows x86_64 editor package and verifies its pinned SHA-256.
3. Acquires the official Godot 4.8 export templates, verifies their pinned SHA-256, and extracts the Windows x86_64 release template.
4. Runs `GAME_DELIVERY/Development_Tools/prepare_limboai_windows.ps1`, which downloads the pinned official LimboAI v1.9.0 Godot 4.8 package, verifies the archive hash, and places the required Windows DLLs under root `addons/limboai/bin`.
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

## Verified release-candidate evidence

The last fully inspected Windows pipeline was the PR #12 unified run on 2026-12-19, source commit `3d84a49ba2fd46223cb4000900cf31c3c7cee86a0a5fbfec2152be16406838a9`:

- Godot 4.8 import and LimboAI v1.9.0 dependency setup passed.
- Godot integration suite: **449 passed, 0 failed**.
- Delivery manifest and Git-index verification passed.
- Windows x86_64 EXE export and headless smoke launch passed.
- NSIS Setup build, silent install, installed EXE smoke launch, and silent uninstall passed.
- Release-candidate artifact: [CodeRealm-Unified-Windows-V1, run 50521985337](https://github.com/mahmoudfarhatwork-hub/Code_Realm/actions/runs/50521985337).

The commits subsequently added to PR #12 extend tests for English quest rendering, pause/settings language changes, failed-save rollback, and Windows summary naming. They do not yet have a verified fresh CI run. Do not reuse the earlier green run as evidence for those later changes.

## Release output

The pipeline produces a release candidate, not a final public release:
- `CodeRealm.exe` and required runtime libraries.
- `CodeRealm-Setup.exe`.
- `CodeRealm-Windows-x64-portable.zip`.
- `CodeRealm-source-delivery.zip`.
- `SHA256SUMS.txt`.
- Windows build report and raw diagnostics.

No public v1.0.0 tag or release is created automatically. Manual visual playthrough, clean-profile save/reload, accessibility/scaling review, minimum-hardware profiling, upgrade/uninstall review, and asset-license review remain separate acceptance work.
