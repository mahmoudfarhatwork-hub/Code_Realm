# Code Realm

**Learn to Code. Build Your World.**

Code Realm is an Arabic-first 3D learning RPG with a fantasy-tech academy setting. The project is built as a connected game experience: branded entry screen, player journey, mentor interaction, lesson flow, progress, save recovery, and shared presentation rules.

## Current implementation status

**V1 vertical-slice implementation is in progress and under automated verification.** The implementation branch now contains a branded bilingual menu, original SVG identity and background art, a procedural academy courtyard, player and mentor scenes, lesson/result flow, settings, pause menu, XP progression, and recoverable local persistence.

The repository is not marked release-complete until Godot import, automated logic tests, startup checks, a full manual playthrough, and target-platform export all pass. The current lesson validator is intentionally limited to one simple literal print() statement. It does not execute Python.

## V1 playable loop

1. Launch the branded title screen and choose a player name.
2. Enter the academy courtyard and move with WASD.
3. Look toward the mentor and press E to open the dialogue.
4. Open the first lesson, enter a print() statement, and check the answer.
5. Receive the one-time XP reward, see the result, and return to the world.
6. Pause, change language/theme/camera sensitivity, exit, and resume from saved progress.

## Presentation and accessibility direction

- **Languages:** Arabic (default, RTL) and English (LTR).
- **Themes:** Dark and light palettes applied through one shared UI theme.
- **Brand palette:** midnight navy, luminous cyan, and warm gold.
- **Desktop controls:** WASD movement, mouse camera, Space to jump, E to interact, Escape to pause.
- **Target for the first verified release:** desktop PC. Mobile controls and Android export are a later acceptance track.

See [ART_DIRECTION.md](docs/art/ART_DIRECTION.md) for the shared visual rules.

## Engine baseline

- **Godot:** 4.8 stable.
- **Scripting:** GDScript.
- **Renderer:** Compatibility.
- **External add-ons:** none required.

The engine baseline is recorded in project.godot and [ADR 0002](docs/development/decisions/ADR-0002-godot-4-8-v1-baseline.md).

## Repository map

\`\`\`text
.
├── project.godot
├── assets/       # Original SVG brand and title-screen artwork
├── scenes/       # Menu, academy world, player, mentor, HUD, lesson UI
├── scripts/      # Game state, progression, save, content, gameplay, and UI
├── data/lessons/ # Versioned bilingual lesson content (JSON)
├── tests/        # Python structure checks and Godot logic/persistence checks
├── .github/      # Godot CI workflow
└── docs/         # Product, technical, curriculum, art, and testing documents
\`\`\`

## Run locally

1. Install the Godot 4.8 stable editor.
2. Import this repository folder as a Godot project.
3. Run the project; the main scene is scenes/main_menu.tscn.

Run repository structure tests:

\`\`\`bash
python -m unittest discover -s tests -v
\`\`\`

Run Godot logic and persistence tests after importing the project:

\`\`\`bash
godot --headless --path . --script res://tests/run_godot_tests.gd
\`\`\`

The CI workflow additionally imports/parses the project and launches both the title and gameplay scenes headlessly.

## Product blueprint

See [ROADMAP.md](ROADMAP.md), [the documentation index](docs/README.md), [PROJECT_RULES.md](PROJECT_RULES.md), and [the V1 acceptance gate](docs/testing/v1-acceptance.md).

## Explicit V1 limits

- Only the first introductory lesson is implemented in this vertical slice.
- The lesson checker is a constrained text validator, not a Python interpreter.
- The world uses procedural lightweight geometry and original SVG art; final character models, animations, voice acting, and sound effects remain future art tasks.
- Arabic and English UI are supported; additional languages are not claimed.
- The first release target is desktop PC. No Android APK or mobile-device validation is claimed.
- No backend, accounts, online services, cloud save, multiplayer, or payment system is implemented.

---

**Status:** V1 implementation in progress — release approval waits for the CI and manual acceptance gates.
