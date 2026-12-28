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

The first playable hub includes a persisted Logic Beacon starter quest: talk to the Logic Guide, complete the first-world instruction challenge, restore the beacon, and earn a unique badge. The HUD and mentor dialogue show quest progress. World completion grants +300 XP; completing the active starter quest adds +100 bonus XP and the badge. Python lessons grant +50 XP each. The game also has a level/XP bar, pause/settings flow, and versioned save migration.

The main menu and HUD also open a Python Foundations Lab with three sequenced bilingual starter lessons:
1. `print()` and text output.
2. Variables and printing a variable.
3. Integer addition.

Lesson completion is saved in the same local profile used by the game, and rewards are protected against duplicate completion.

**Important current limitation:** these three exercises still use a restricted deterministic checker. They do not execute Python source code. The current Lab screen is an integrated starter lesson interface, not yet the full CPython editor, interactive REPL, shell terminal, debugger, or package manager. Those are defined in [the Python Workbench roadmap](docs/technical/PYTHON_WORKBENCH_ROADMAP.md) and must not be described as complete until the real runtime is integrated and tested.

## Open the game

1. Install Godot 4.8 stable.
2. Open this repository root as a Godot project.
3. Press Run. Godot starts `res://scenes/main.tscn`. If LimboAI is unavailable, the game automatically uses its native Godot navigation/AI fallback.
4. On Windows, to enable LimboAI behavior trees, run `powershell -ExecutionPolicy Bypass -File .\GAME_DELIVERY\Development_Tools\prepare_limboai_windows.ps1` once before opening the project. The startup autoload loads the verified extension before gameplay scripts are initialized.

Windows V1 exports and installs through the verified pipeline in `GAME_DELIVERY/Development_Tools/build_windows_v1.ps1`.

## Run the checks

Python structure and delivery tooling checks:

```bash
python -m unittest discover -s tests -v
python -m unittest discover -s GAME_DELIVERY/Development_Tools/tests -v
```

Godot runtime integration tests:

```bash
godot --headless --path . --script res://tests/test_runner.gd
```

The GitHub Actions workflows also import/parse the project, test gameplay and persistence systems, audit source assets, verify delivery manifests, build Windows EXE/Setup/Portable outputs, install the Setup, launch the installed game, and uninstall it.

## Release status

The unified Windows V1 pipeline has produced a verified release candidate, not a final V1 release. PR #12 was merged into `main` on 2026-12-23. The current `main` baseline is `9e7cb538b4db4d24ad7609cf120096e56dda889fadc3a3529228f9aa88c11160`.

**Verified Draft PR evidence — 2026-12-25:** PR #14 source commit `cf3d1dfa47a0aa5b03ae279c27f867e76925a735847f0b833225b81d1f60191d`, tested by [Unified Repository Integration run 51779868772](https://github.com/mahmoudfarhatwork-hub/Code_Realm/actions/runs/51779868772). This run passed 567 Godot checks, imported and instantiated all 92 existing project GLBs (2,215 MeshInstance3D nodes and 2,215 surfaces, zero failures), and passed Linux project/delivery validation plus Windows EXE/Setup/install/launch/uninstall acceptance. PR #14 remains Draft, so its new asset-audit workflow is not yet in `main`.

The Windows artifact `CodeRealm-Unified-Windows-V1` is 130,480,996 bytes, SHA-256 `ffd1b9b9dca52cf7cc150ea3e1126b4895c03851b3e75098a12063c0727576df`, retained by GitHub until 2027-01-08 11:46 UTC. It remains a release candidate, not a signed final release.

Open work remains: PR #14 (Draft) adds the real-project GLB import audit; PR #13 (Draft) adds a standalone CPython worker proof and expanded curriculum, but it is not integrated into the game or an approved secure code-execution product. PR #11 (Draft) is a platform foundation proposal. None of these Draft PRs is merged.

Manual keyboard/mouse play on a physical Windows PC, Arabic shaping/RTL, display scaling/accessibility, clean-profile save/reload, minimum-device performance, upgrade/save-retention review, and asset-license review remain separate acceptance gates.


## Current limitations

- Ten realm models are available, but the game still uses a shared hub-style environment rather than ten individually authored playable worlds.
- The current character auto-rigging uses rigid-part attachments; it is not production weighted skinning.
- The single V1 Logic Beacon starter quest is implemented. Broader quest chains, expanded NPC roles/dialogue, combat balancing, and final art/animation polish remain incomplete.
- The Python learning path is currently three introductory exercises; the real interpreter, workspace, terminal, debugger, package manager, and execution sandbox are planned work.
- V1 targets Windows desktop. Android/iOS and touch adaptation remain V2.

## Delivery and design references

- `GAME_DELIVERY/Documentation/STATUS.md` — current verified status and limitations.
- `GAME_DELIVERY/Documentation/ARCHITECTURE.md` — unified runtime architecture.
- `GAME_DELIVERY/Documentation/V1_FINISH_PIPELINE.md` — Windows build and release-candidate process.
- `docs/testing/v1-acceptance.md` — automated and manual release acceptance gates.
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
