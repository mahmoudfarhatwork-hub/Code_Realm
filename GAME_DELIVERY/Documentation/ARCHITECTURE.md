# Unified game architecture and release boundaries

## Single Godot project

The repository root `project.godot` is the sole Godot project. Its main scene, `scenes/main.tscn`, hosts `scripts/main_game.gd`, which creates the 3D hub, navigation region, portals, player, mentors/NPCs, enemies, pickups, audio, and game UI.

`GAME_DELIVERY/` is not a Godot project. It stores source asset archives, delivery documentation, build reports, packaging tools, and the Windows release pipeline.

## Runtime systems

- `systems/game_catalog.gd` — realm and challenge metadata.
- `systems/lesson_engine.gd` — deterministic token-order challenges; it does not execute learner source code.
- `systems/progress_store.gd` — versioned local profile, Python lesson completion, validated writes, temporary-file verification, and rotating backup.
- `systems/humanoid_auto_rigger.gd` — runtime rigid-part mesh-to-bone attachments and basic animation state generation.
- `systems/limbo_ai_factory.gd` and `systems/ai_tasks/` — LimboAI behavior trees and custom GDScript tasks for enemy decisions and NPC wandering.
- `scripts/player_controller.gd`, `npc_navigation.gd`, `enemy_ai.gd`, `portal.gd`, and `pickup.gd` — gameplay actors and interactions.
- `scripts/game_ui.gd`, `facial_animation.gd`, and `systems/audio_manager.gd` — bilingual UI, procedural face-part expressions, and audio.
- `scripts/python_lab.gd` — the current Python foundations lesson screen.
- `scripts/lesson_catalog.gd` and `scripts/lesson_validator.gd` — bilingual starter content and restricted exercise checkers.
- `tests/test_runner.gd` — headless runtime integration test harness.

Supplied GLBs are preserved. Runtime rigs are generated on instantiated scenes. Current rigs are rigid-part approximations with no source skin weights.

## Python workbench boundary

The current Python Lab is integrated into the same main menu/HUD and profile, but still validates only three restricted introductory exercises. It is not a general Python interpreter, terminal, or debugger.

A real workbench must run learner code in a separate worker process, never inside the Godot game process. The worker must have an isolated workspace, a persistent interactive session, bounded CPU/memory/process/time usage, and a Windows-enforced resource boundary. AppContainer is a candidate boundary for restricting file, process, credential, and network access; Job Objects are a separate mechanism for process-tree and resource limits. The final combination must be proven with negative escape tests before release. See `docs/technical/PYTHON_WORKBENCH_ROADMAP.md`.

## V1: Windows desktop

V1 targets Windows desktop with keyboard and mouse. LimboAI v1.9.0 supplies behavior decisions; Godot NavigationAgent3D handles pathfinding. The Windows build provisions the pinned Godot 4.8 extension, verifies its archive and DLLs, imports the root project, runs the root test harness, exports the executable, and tests Setup installation, launch, and uninstall.

## V2: Android and iOS

V2 is a separate mobile adaptation after V1 acceptance. It requires touch movement/actions, responsive and safe-area-aware UI, mobile lesson editing, lifecycle-safe persistence, device profiling, and platform signing/export. The present project is not claimed to be mobile-ready.

## Current game structure limitations

The ten realm models currently load into one shared hub-style gameplay scene. Separate authored environments, collision/navigation layouts, world-specific missions, NPC role behavior, quests, and individual realm interactions remain future work.
