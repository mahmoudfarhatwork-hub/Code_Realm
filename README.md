# Code Realm

**Learn to Code. Build Your World.**

Code Realm is an Arabic-first 3D learning RPG set in a fantasy-tech academy. It is developed as one connected experience: branded title screen, player journey, mentor interaction, a prerequisite-based lesson path, achievements, saved progression, and shared interface rules.

## Current implementation status

**V1 desktop vertical slice is implemented on the open draft branch and awaits runtime verification.** The branch contains an original SVG identity and academy backdrop, procedural academy courtyard, player and mentor scenes, a three-lesson bilingual starter path, results, achievements, settings, pause menu, XP progression, and recoverable local persistence.

The project is not release-approved until Godot import, automated logic tests, startup checks, a complete manual playthrough, and desktop export all pass. The lesson checker is a deterministic parser for a small exercise subset. It does not execute Python.

## V1 playable loop

1. Launch the branded title screen and choose a player name.
2. Enter the academy courtyard and move with WASD.
3. Talk to the mentor to receive the next unlocked challenge.
4. Complete the three-step introduction: literal print output, a variable assignment and print, then integer addition.
5. Receive 50 XP for each correct lesson. Each lesson reward is one-time and saved before the success screen is shown.
6. Unlock the three achievement marks, pause, change language/theme/camera sensitivity, and continue from saved progress.

## Presentation and accessibility

- **Languages:** Arabic (default, RTL) and English (LTR).
- **Themes:** dark and light palettes, applied through one shared UI theme.
- **Fonts:** system font fallback prioritizes Noto Sans Arabic, Noto Sans, Segoe UI, Tahoma, and DejaVu Sans; code uses a monospace stack.
- **Brand palette:** midnight navy, luminous cyan, and warm gold.
- **Desktop controls:** WASD movement, mouse camera, Space to jump, E to interact, Escape to pause.
- **First release target:** desktop PC. Mobile touch controls and Android export remain later platform work.

See [ART_DIRECTION.md](docs/art/ART_DIRECTION.md) and [the V1 starter curriculum](docs/curriculum/v1-starter-path.md).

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
└── docs/         # Product, curriculum, art, and testing documents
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

The CI workflow imports/parses the project, runs the logic tests, and attempts headless startup of the title and gameplay scenes.

## Product blueprint

See [ROADMAP.md](ROADMAP.md), [the documentation index](docs/README.md), [PROJECT_RULES.md](PROJECT_RULES.md), and [the V1 acceptance gate](docs/testing/v1-acceptance.md).

## Explicit V1 limits

- The playable curriculum currently has three introductory lessons in one starter zone.
- The exercise checker supports only literal string printing, one string variable plus print, and addition of two positive integers. It never executes arbitrary Python source.
- The world uses procedural lightweight geometry and original SVG art. Final character models, animations, voice acting, and sound design remain future art tasks.
- Arabic and English are supported; other languages are not claimed.
- The first target is desktop PC. No Android APK or mobile-device validation is claimed.
- No backend, accounts, cloud save, multiplayer, or payment system is implemented.

---

**Status:** V1 implementation awaits Godot runtime and manual acceptance; no release tag has been created.
