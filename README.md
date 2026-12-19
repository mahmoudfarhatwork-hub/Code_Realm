# Code Realm

**Learn to Code. Build Your World.**

Code Realm is an Arabic-first 3D learning RPG that teaches programming through exploration, guided lessons, challenges, and practical projects.

## Repository layout

This repository intentionally contains two separately rooted Godot 4.8 projects:

- **Compact V1 vertical slice:** the repository root. A starter learning loop with title screen, academy zone, mentor, three bilingual introductory lessons, progression, settings, and local save recovery.
- **Larger 3D game prototype:** GAME_DELIVERY/Game_Project. It contains the shared realm hub, ten realm environment models, third-person player, mentor/NPC prototypes, LimboAI behaviors, tile-based lessons, local progression, and audio/UI foundations.

The two projects remain independent Godot roots. Unified CI validates both from the same integrated repository snapshot; it does not combine their scenes, scripts, or project settings.

## Current implementation status

Automated checks cover Godot 4.8 import/parser validation, logic and persistence tests, scene startup, delivery tooling, source-asset integrity, repository contracts, and the Windows export/installer smoke pipeline.

A passing CI run is evidence for the checks it actually performs. It is not a substitute for manual gameplay, physical-device testing, complete curriculum acceptance, or asset-license review.

### Important product limits

- The compact root project has a three-lesson introductory path. Its lesson checker is a deterministic parser for a small exercise subset; it does not execute Python.
- The larger game uses ordered instruction tiles and a deterministic lesson engine; it does not execute arbitrary Python or provide a real terminal.
- The ten realm models currently use a shared hub-style environment, not ten separately authored playable worlds.
- Current humanoid rigs are rigid-part visual approximations, not production weighted skinning.
- Quest chains, role-specific dialogue, combat, balancing, and final art/animation work remain incomplete.
- No backend accounts, cloud saves, multiplayer, payments, or isolated code-execution service are implemented.
- Windows desktop is the V1 target. Android/iOS and touch adaptation remain V2.

## Run the compact root project

1. Install Godot 4.8 stable.
2. Open the repository root as a Godot project.
3. Run the project; its main scene is scenes/main_menu.tscn.

Run its checks:

    python -m unittest discover -s tests -v
    godot --headless --path . --script res://tests/run_godot_tests.gd

## Run the larger 3D prototype

1. Install/open Godot 4.8 stable.
2. Open GAME_DELIVERY/Game_Project/project.godot as a separate project.
3. Run its main scene.

Windows LimboAI native dependencies are provisioned and hash-verified by the Windows delivery pipeline. For the full import, test, export, installer, install, launch, and uninstall process, see GAME_DELIVERY/Documentation/V1_FINISH_PIPELINE.md.

## Validation

The Unified Repository Integration workflow validates:

- Root V1 Python structure tests, Godot import/parser, logic/persistence, and title/gameplay startup.
- Delivery-tool compilation, ZIP CRC/GLB checks, manifest/index verification, deterministic packaging, negative integrity tests, and audio structure.
- Cross-project contracts: project-root separation, Godot/renderer baseline, entry scenes, autoload paths, bilingual resources, release boundaries, assets, and CI/test entry points.
- Windows Godot/LimboAI integration, EXE export, smoke launch, NSIS Setup, silent installation, installed launch, and uninstall.

See GAME_DELIVERY/Documentation/STATUS.md, docs/testing/v1-acceptance.md, and ROADMAP.md.

## Product direction

The long-term direction is a practical learning path from programming fundamentals to building desktop/mobile apps, web services, automation, games, and data/AI projects. Each realm should teach concepts through real code, then use increasingly substantial projects to verify that the learner can apply them.

A real Python interpreter, editor/runtime workbench, terminal, debugger, package management, and safely isolated code execution are future implementation work. They must not be represented as present until integrated and verified end-to-end.
