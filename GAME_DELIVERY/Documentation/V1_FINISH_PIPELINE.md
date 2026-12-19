# Code Realm V1 finish pipeline

## Purpose

This workflow turns the Windows V1 branch into a reproducible release-candidate build. It performs Windows-only work on a GitHub-hosted Windows runner; the local developer machine does not need Godot, Blender, NSIS, or a Windows environment to run the pipeline.

## What the pipeline does

1. Checks out the exact PR commit and installs Python 3.12 for the delivery tools.
2. Downloads the official Godot 4.8 Windows x86_64 editor package and verifies its pinned SHA-256.
3. Downloads the official Godot 4.8 export-template archive, verifies its pinned SHA-256, and extracts only the Windows x86_64 release template. The extracted template is cached for later runs.
4. Runs the LimboAI Windows dependency script. It downloads the pinned official LimboAI v1.9.0 Godot 4.8 package and verifies the archive and both Windows DLLs.
5. Imports the project in headless Godot and runs the Godot integration test harness. The run fails if import/runtime errors appear, the test summary is missing, or a test fails.
6. Stages the two verified LimboAI DLLs in the temporary Actions checkout, generates the SHA-256 delivery manifest from the Git index, verifies every staged delivery file, and creates the reproducible source ZIP.
7. Exports CodeRealm.exe using the committed Windows Desktop export preset.
8. Starts the exported EXE headlessly on the Windows runner and checks the runtime log.
9. Installs NSIS, builds CodeRealm-Setup.exe, silently installs it into a temporary directory, starts the installed game, then silently uninstalls it.
10. Creates a portable ZIP, source ZIP, build report, and SHA256SUMS.txt. GitHub Actions uploads all outputs and diagnostic logs as an artifact.

## Unified repository validation

The root repository now has a separate `.github/workflows/repository-integration.yml` workflow. It resolves the exact current source revision for both project trees and runs them as one CI gate:

- Root `main` project: Python structure tests, Godot 4.8 import/parser, logic/persistence tests, and title/gameplay scene startup.
- `GAME_DELIVERY` tooling: Python compilation, asset ZIP CRC and GLB inventory, manifest/index verification, deterministic packaging, negative security/integrity cases, and generated audio validation.
- Cross-project contracts: Godot 4.8/Compatibility renderer alignment, entry scenes, autoload resources, Arabic/English localization, V1/V2 platform boundaries, asset inventory, and required CI/test entry points.
- Windows delivery: the end-to-end export, executable smoke launch, NSIS setup build, silent install, installed-game smoke launch, and silent uninstall described above.

The unified workflow tests the two existing project trees in their own layouts. It does not merge the root V1 vertical slice into `GAME_DELIVERY/Game_Project`, nor pretend they are one Godot project. The latest successful run should be checked in GitHub Actions before a release is approved.

## Workflow entry points

- Pull requests targeting fix/v1-desktop-foundation or development/full-game.
- Pushes to the pipeline branch, fix/v1-desktop-foundation, or development/full-game.
- Manual start from GitHub Actions: Code Realm V1 Windows pipeline.

The workflow uses the official Godot 4.8 stable release, not a floating latest version. The official Godot downloads and LimboAI dependencies are version/hash checked before use.

## Release output

The pipeline produces a release candidate, not a final public release:

- CodeRealm.exe plus required runtime libraries.
- CodeRealm-Setup.exe.
- CodeRealm-Windows-x64-portable.zip.
- CodeRealm-source-delivery.zip.
- SHA256SUMS.txt.
- V1_WINDOWS_BUILD_REPORT.md and raw logs.

No v1.0.0 tag or public release is created automatically.

## Manual acceptance still required

A passing Windows runner is strong evidence, but it cannot replace final human use on a physical Windows PC. Before calling V1 complete, sign off all of the following:

- Start the game from the installed shortcut and verify the main menu.
- Complete the first mentor interaction and lesson from start to reward.
- Close and reopen the game; confirm saved progress restores correctly.
- Verify keyboard and mouse movement, camera orbit, jump, and interaction.
- Check Arabic RTL and English LTR text at the target display scale.
- Review audio levels and verify the six supplied WAV files are available.
- Play for at least 20 minutes on the agreed minimum Windows hardware and review frame pacing, memory use, and thermal behavior.
- Test install, upgrade-over-existing-install, and uninstall on a clean Windows user profile.
- Confirm local save data remains outside the install directory and is not deleted by uninstall.
- Review original asset licenses before any public or commercial redistribution.

A CI pass does not mark manual acceptance complete. V1 is complete only after all mandatory checks are green and the manual checklist is signed off.
