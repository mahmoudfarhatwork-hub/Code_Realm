# Current architecture and release boundaries

## Current Godot project

`Game_Project/project.godot` is the Godot 4.8 entry point. `scenes/main.tscn` hosts `scripts/main_game.gd`, which creates the current shared hub, navigation region, portals, current realm content, player, audio, and UI.

Runtime systems:

- `systems/game_catalog.gd` — realm and lesson metadata.
- `systems/lesson_engine.gd` — deterministic token-order validation; no learner code execution.
- `systems/progress_store.gd` — validated local save data, temporary-write verification, and rotating backup.
- `systems/humanoid_auto_rigger.gd` — runtime rigid-part mesh-to-bone attachment and basic animation-state generation.
- `scripts/player_controller.gd`, `npc_navigation.gd`, `enemy_ai.gd`, `portal.gd`, and `pickup.gd` — gameplay actors and interactions.
- `scripts/game_ui.gd`, `facial_animation.gd`, and `systems/audio_manager.gd` — UI, mesh-part facial expressions, and audio playback.
- `tests/test_runner.gd` — headless Godot integration test harness.

Supplied GLBs are preserved, not modified. Runtime rigs are generated on instantiated scenes. Current rigs are rigid-part approximations with no source skin weights.

## V1: Windows desktop

V1 ships for Windows desktop only. Its required control surface is keyboard and mouse; the gameplay code reads logical Godot InputMap actions so bindings can be extended without rewriting movement code.

V1 uses the Godot Compatibility renderer and built-in Godot navigation/state logic. LimboAI v1.9.0 is retained as optional research/reference material but is deliberately not loaded as a V1 runtime dependency. This avoids a missing native-library dependency breaking clean Windows clones.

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
