# Code Realm

**Learn to Code. Build Your World.**

Code Realm is an Arabic-first 3D learning RPG. The long-term product vision is documented in the `docs/` directory; implementation is delivered through verified releases.

## Current implementation status

**V1 foundation work is in progress.** This branch adds the first Godot project structure, a menu-to-world flow, player movement, one NPC, a HUD, one lesson UI, local XP/save state, and a constrained first-lesson checker.

This is not yet a verified playable release. The supplied prototype archive was incomplete, and the new project still requires Godot import/runtime checks and a complete manual acceptance pass. The lesson checker does not execute Python; it only recognizes one simple literal `print()` statement. The lesson screen explicitly says so.

## V1 prototype scope

- Arabic-first menu and gameplay UI.
- WASD movement, mouse camera control, Space to jump, and E to interact.
- One teacher NPC and one introductory Python lesson.
- XP, level progression, one-time lesson rewards, and local save data.
- No backend, accounts, cloud sync, multiplayer, payment system, or Python execution service.

## Engine baseline

- **Godot:** 4.8 stable.
- **Scripting:** GDScript.
- **Renderer:** Compatibility.
- **External add-ons:** none in this branch.

The engine baseline is recorded in `project.godot` and [ADR 0002](docs/development/decisions/ADR-0002-godot-4-8-v1-baseline.md).

## Repository map

```text
.
├── project.godot
├── scenes/       # Menu, world, player, NPC, HUD, lesson UI
├── scripts/      # Game state and gameplay/UI logic
├── data/lessons/ # Versioned lesson content (JSON)
├── tests/        # Lightweight structural tests
└── docs/         # Product, technical, curriculum, and audit documents
```

## Run locally

1. Install the Godot 4.8 stable editor.
2. Import this repository folder as a Godot project.
3. Run the project; the main scene is `scenes/main_menu.tscn`.

The Python structural checks can be run with:

```bash
python -m unittest discover -s tests -v
```

A passing structural test suite does not replace Godot import, runtime, gameplay, accessibility, or export testing.

## Product blueprint

See [ROADMAP.md](ROADMAP.md), [the documentation index](docs/README.md), and [PROJECT_RULES.md](PROJECT_RULES.md).

## Current limitations

- Godot engine import/runtime verification is pending for this branch.
- The world uses basic primitive geometry only; no final art, animation, sound, or fonts are included.
- The first lesson uses a constrained checker and does not run Python.
- No Android export, APK, or physical-device test is claimed.
- No online or production service is implemented.

---

**Status:** V1 foundation in progress — not yet release-complete.  
**Repository:** [mahmoudfarhatwork-hub/Code_Realm](https://github.com/mahmoudfarhatwork-hub/Code_Realm)
