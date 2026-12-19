# Current architecture and release boundaries

## Current Godot project

`Game_Project/project.godot` is the Godot 4.8 entry point. `scenes/main.tscn` hosts `scripts/main_game.gd`, which creates the current shared hub, navigation region, portals, current realm content, player, audio, and UI.

Runtime systems:

- `systems/game_catalog.gd` — realm and lesson metadata.
- `systems/lesson_engine.gd` — deterministic token-order validation; no learner code execution.
- `systems/progress_store.gd` — validated local save data, temporary-write verification, and rotating backup.
- `systems/humanoid_auto_rigger.gd` — runtime rigid-part mesh-to-bone attachment and basic animation-state generation.
- `systems/limbo_ai_factory.gd` and `systems/ai_tasks/` — LimboAI BehaviorTrees and custom GDScript tasks for enemy combat decisions and NPC wandering.
- `scripts/player_controller.gd`, `npc_navigation.gd`, `enemy_ai.gd`, `portal.gd`, and `pickup.gd` — gameplay actors and interactions.
- `scripts/game_ui.gd`, `facial_animation.gd`, and `systems/audio_manager.gd` — UI, mesh-part facial expressions, and audio playback.
- `tests/test_runner.gd` — headless Godot integration test harness.

Supplied GLBs are preserved, not modified. Runtime rigs are generated on instantiated scenes. Current rigs are rigid-part approximations with no source skin weights.

## V1: Windows desktop

V1 ships for Windows desktop only. Its required control surface is keyboard and mouse; the gameplay code reads logical Godot InputMap actions so bindings can be extended without rewriting movement code.

V1 uses the Godot Compatibility renderer as a deliberate broad-hardware choice for Windows V1 and a possible shared rendering baseline for V2 mobile. It supports desktop and mobile hardware with a wider reach, but has a smaller feature set than Godot's Mobile and Forward+ renderers; keep effects within Compatibility limits until a target-device matrix justifies a renderer change. **LimboAI v1.9.0** handles behavior decisions, and Godot `NavigationAgent3D` handles pathfinding. Enemy behavior is a selector with attack-range/attack, valid-target/chase, and idle branches. NPCs use a wander action with pauses and a home-radius destination. `BTPlayer` instances are attached to the relevant actors.

Godot auto-discovers `addons/limboai/bin/limboai.gdextension`; an autoload bootstrap is not required. The repository intentionally keeps native binaries out of the normal source tree. Before opening/importing the project on Windows, run `Development_Tools/prepare_limboai_windows.ps1`. It fetches the official Godot 4.8 package, verifies its pinned SHA-256, and installs the Windows x86_64 editor/release DLL pair. Each invocation downloads the pinned 22 MB release archive and verifies both installed DLLs against it, so the check requires internet access.

V1 acceptance requires clean-clone import, headless/runtime tests, real keyboard/mouse play, local-save recovery, Windows export, and a clean Windows machine test.

## V2: Android and iOS

V2 is a separate mobile adaptation milestone after V1 acceptance. It must add:
- Touch joystick or equivalent movement controls.
- Touch action buttons for jump/interact/menu.
- Responsive UI layouts, safe areas, and orientation handling.
- Touch-friendly lesson block selection and scrolling.
- Mobile pause/resume and save lifecycle handling.
- Performance, memory, thermal, and battery profiling on representative devices.
- Android and iOS export configuration, signing, and packaging.

The current project is not described as mobile-ready. V1 logic should remain input-action based and platform-neutral where possible, but V2 needs real device testing.

## Current game structure limitation

The ten realm models are currently loaded into one shared hub-style gameplay scene. Separate realm compositions, collision layouts, authored challenges, NPC roles, quests, and world-specific interactions remain future development work.

## Safety boundary for learner code

The present lesson engine compares finite instruction tokens and does not execute arbitrary source code. Any future Python or other code execution feature must use isolated ephemeral workers with strict time, memory, filesystem, process, and network limits. It must never execute untrusted learner code inside the Godot game process or trusted backend.
