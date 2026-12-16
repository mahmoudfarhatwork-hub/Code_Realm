# Current architecture

`Game_Project/project.godot` is the Godot 4.8 entry point. `scenes/main.tscn` hosts `scripts/main_game.gd`, which creates the hub, navigation region, portals, current realm content, player, audio, and UI. Runtime systems are separated into:

- `systems/game_catalog.gd` — realm and lesson metadata.
- `systems/lesson_engine.gd` — safe deterministic token-order validation; no learner code execution.
- `systems/progress_store.gd` — local versioned save and progression.
- `systems/humanoid_auto_rigger.gd` — runtime rigid-part mesh-to-bone attachment and animation state machine generation.
- `scripts/player_controller.gd`, `npc_navigation.gd`, `portal.gd`, and `pickup.gd` — gameplay actors/interactions.
- `scripts/game_ui.gd`, `facial_animation.gd`, and `systems/audio_manager.gd` — UI, face-part expressions, and sound playback.
- `tests/test_runner.gd` — headless Godot integration test harness.

Supplied assets are copied, not mutated. Runtime transformations happen on instantiated scenes. LimboAI is held under `addons/limboai`; its runtime load currently returns `Unavailable`, therefore live NPC behavior uses Godot's built-in navigation classes.
