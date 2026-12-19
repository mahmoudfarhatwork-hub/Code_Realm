# Code Realm

**Learn to Code. Build Your World.**

Code Realm is an Arabic-first 3D programming-learning RPG built with Godot 4.8. The 3D adventure, progression, local profile, introductory Python learning path, and future code workbench share **one Godot project rooted in this repository**.

## One project, one entry point

- The only Godot project is the root `project.godot`.
- The only game entry scene is `scenes/main.tscn`.
- The 3D game runtime, player, realms, NPCs, enemies, LimboAI, navigation, and audio live under root `scripts/`, `systems/`, `scenes/`, `assets/`, `addons/`, and `audio/`.
- `GAME_DELIVERY/` contains source asset packages, delivery documentation, tests, and Windows build/packaging tools. It is not a second Godot project.
- The former nested `GAME_DELIVERY/Game_Project` project has been moved into the root project. Do not open a nested project.

## Current playable and learning features

The unified game contains the larger 3D adventure foundation: third-person movement, the shared realm hub, ten realm/mentor definitions, portals, NPCs, enemy behavior through LimboAI, local progression, settings, bilingual UI, and audio.

The main menu and HUD also open a Python Foundations Lab with three bilingual starter lessons:
1. `print()` and text output.
2. Variables and printing a variable.
3. Integer addition.

Lesson completion is saved in the same local profile used by the game, and rewards are protected against duplicate completion.

**Important current limitation:** these three exercises still use a restricted deterministic checker. They do not execute Python source code. The current Lab screen is an integrated starter lesson interface, not yet the full CPython editor, interactive REPL, shell terminal, debugger, or package manager. Those are defined in [the Python Workbench roadmap](docs/technical/PYTHON_WORKBENCH_ROADMAP.md) and must not be described as complete until the real runtime is integrated and tested.

## Open the game

1. Install Godot 4.8 stable.
2. Open this repository root as a Godot project.
3. Press Run. Godot starts `res://scenes/main.tscn`.

Windows V1 exports and installs through the verified pipeline in `GAME_DELIVERY/Development_Tools/build_windows_v1.ps1`.

## Run the checks

Python structure and delivery tooling checks:

    python -m unittest discover -s tests -v
    python -m unittest discover -s GAME_DELIVERY/Development_Tools/tests -v

Godot runtime integration tests:

    godot --headless --path . --script res://tests/test_runner.gd

The unified GitHub Actions workflow also imports/parses the project, tests the gameplay systems and Python foundation path, audits source assets, verifies delivery manifests, builds Windows EXE/Setup/Portable outputs, installs the Setup, launches the installed game, and uninstalls it.

A green CI run is evidence for automated checks only. Manual keyboard/mouse play, visual accessibility review, clean-profile save/reload, minimum-device profiling, and asset-license review remain separate acceptance work.

## Current limitations

- Ten realm models are available, but the game still uses a shared hub-style environment rather than ten individually authored playable worlds.
- The current character auto-rigging uses rigid-part attachments; it is not production weighted skinning.
- Quest chains, full NPC roles/dialogue, combat balancing, and final animation/art polish remain incomplete.
- The Python learning path is currently three introductory exercises; the real interpreter, workspace, terminal, debugger, package manager, and execution sandbox are planned work.
- V1 targets Windows desktop. Android/iOS and touch adaptation remain V2.

## Delivery and design references

- `GAME_DELIVERY/Documentation/STATUS.md` — current verified status and limitations.
- `GAME_DELIVERY/Documentation/ARCHITECTURE.md` — unified runtime architecture.
- `GAME_DELIVERY/Documentation/V1_FINISH_PIPELINE.md` — Windows build and release-candidate process.
- `docs/technical/PYTHON_WORKBENCH_ROADMAP.md` — architecture and acceptance gates for the complete Python learning environment.


## Long-term roadmap and platform architecture

- [Release map V1–V50](docs/roadmap/RELEASE_MAP_V1_V50.md) — the active long-term product sequence; the project is not capped at V5 or V10.
- [Platform architecture](docs/architecture/PLATFORM_ARCHITECTURE.md) — game, IDE, language runtimes, cloud services, labs, and integration boundaries.
- [Shared platform contracts](docs/architecture/contracts/README.md) — versioned project, language, worker, identity, progress, CTF, lab, and external-provider data contracts.
- [P1 foundation plan](docs/architecture/P1_FOUNDATION_PLAN.md) — the next active preparation phase.
- [IDE adoption decision](docs/architecture/IDE_ADOPTION_DECISION.md) — Theia feasibility proof and fallback choices.
- [Isolated labs architecture](docs/security/ISOLATED_LABS_ARCHITECTURE.md) — future CTF and cybersecurity training environment requirements.
- [IDE host spike](spikes/ide_host/README.md) — isolated Windows WebView bridge smoke test; generates a temporary project and does not modify the game.

The Windows V1 release candidate is awaiting the user's manual gameplay trial. Until feedback is provided, the next active engineering work is P1 platform architecture; gameplay feedback fixes are paused.
