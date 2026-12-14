extends Node3D
## Connects gameplay actors and UI through signals, without cross-scene node-path lookups.

@onready var player: CharacterBody3D = $Player
@onready var mentor: CharacterBody3D = $NPC
@onready var hud: CanvasLayer = $HUD
@onready var lesson_manager: Node = $LessonManager
@onready var pause_menu: CanvasLayer = $PauseMenu
@onready var spawn_point: Marker3D = $World/SpawnPoint

func _ready() -> void:
	GameManager.release_all_control_locks()
	GameManager.set_gameplay_active(true)
	player.global_position = spawn_point.global_position
	player.connect("interaction_prompt_changed", Callable(self, "_on_interaction_prompt_changed"))
	player.connect("pause_requested", Callable(pause_menu, "open"))
	mentor.connect("lesson_requested", Callable(lesson_manager, "start_lesson"))
	pause_menu.connect("main_menu_requested", Callable(self, "_return_to_menu"))
	GameManager.save_state_changed.connect(_on_save_state_changed)

func _on_interaction_prompt_changed(visible: bool, message: String) -> void:
	hud.call("set_interact_prompt", visible, message)

func _on_save_state_changed(success: bool, _message: String) -> void:
	hud.call("set_save_indicator", success)

func _return_to_menu() -> void:
	get_tree().paused = false
	GameManager.release_all_control_locks()
	GameManager.set_gameplay_active(false)
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
