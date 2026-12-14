extends Node

signal xp_changed(new_xp: int)
signal level_up(new_level: int)
signal lesson_completed(lesson_id: String)

const SAVE_PATH := "user://save_game.json"
const SAVE_VERSION := 1
const MAX_PLAYER_LEVEL := 9999

var player_name: String = ""
var player_xp: int = 0
var player_level: int = 1
var completed_lessons: Array[String] = []
var controls_locked: bool = false


func _ready() -> void:
	load_game()


func add_xp(amount: int) -> void:
	if amount <= 0:
		return

	player_xp += amount
	xp_changed.emit(player_xp)
	_check_level_progression()
	save_game()


func _check_level_progression() -> void:
	while player_level < MAX_PLAYER_LEVEL and player_xp >= player_level * 100:
		player_level += 1
		level_up.emit(player_level)
		print("Level up: ", player_level)


func complete_lesson(lesson_id: String, xp_reward: int = 50) -> bool:
	var normalized_id := lesson_id.strip_edges()
	if normalized_id.is_empty() or completed_lessons.has(normalized_id):
		return false

	completed_lessons.append(normalized_id)
	lesson_completed.emit(normalized_id)
	var reward := maxi(xp_reward, 0)
	if reward > 0:
		player_xp += reward
		xp_changed.emit(player_xp)
		_check_level_progression()
	save_game()
	return true


func set_controls_locked(locked: bool) -> void:
	controls_locked = locked
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE if locked else Input.MOUSE_MODE_CAPTURED)


func save_game() -> bool:
	var save_data := {
		"save_version": SAVE_VERSION,
		"player_name": player_name,
		"player_xp": player_xp,
		"player_level": player_level,
		"completed_lessons": completed_lessons
	}

	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not open save file for writing: %s" % FileAccess.get_open_error())
		return false

	file.store_string(JSON.stringify(save_data, "\t"))
	file.close()
	return true


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("Save file exists but could not be opened.")
		return

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()

	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("Save file is invalid JSON or has an unsupported shape; starting with fresh progress.")
		return

	var save_data: Dictionary = parsed
	var raw_save_version: Variant = save_data.get("save_version", 0)
	if not (raw_save_version is int or raw_save_version is float):
		push_warning("Save version is invalid; starting with fresh progress.")
		return
	var loaded_save_version := int(raw_save_version)
	if loaded_save_version < 0 or loaded_save_version > SAVE_VERSION:
		push_warning("Save version is newer than or incompatible with this build.")
		return

	var loaded_name: Variant = save_data.get("player_name", "")
	player_name = loaded_name if loaded_name is String else ""

	var loaded_xp: Variant = save_data.get("player_xp", 0)
	if loaded_xp is int or loaded_xp is float:
		player_xp = maxi(int(loaded_xp), 0)
	else:
		player_xp = 0

	var loaded_level: Variant = save_data.get("player_level", 1)
	if loaded_level is int or loaded_level is float:
		player_level = clampi(int(loaded_level), 1, MAX_PLAYER_LEVEL)
	else:
		player_level = 1

	completed_lessons.clear()
	var loaded_lessons: Variant = save_data.get("completed_lessons", [])
	if loaded_lessons is Array:
		for lesson_id: Variant in loaded_lessons:
			if lesson_id is String:
				var normalized_id := lesson_id.strip_edges()
				if not normalized_id.is_empty() and not completed_lessons.has(normalized_id):
					completed_lessons.append(normalized_id)

	_check_level_progression()
	if loaded_save_version == 0:
		# The original prototype stored the same fields without a schema version.
		# Keep its progress and rewrite it using the versioned format.
		push_warning("Migrated a legacy Code Realm save to schema version 1.")
		save_game()


func reset_game() -> void:
	player_name = ""
	player_xp = 0
	player_level = 1
	completed_lessons.clear()
	controls_locked = false
	save_game()
	xp_changed.emit(player_xp)
