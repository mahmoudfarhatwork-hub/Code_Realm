extends Node
## The single authoritative owner of player progress, preferences, and control-lock ownership.

signal xp_changed(new_xp: int)
signal level_changed(new_level: int)
signal player_name_changed(new_name: String)
signal lesson_completed(lesson_id: String)
signal settings_changed(settings: Dictionary)
signal save_state_changed(success: bool, message: String)

const SAVE_MANAGER = preload("res://scripts/save_manager.gd")
const PROGRESSION = preload("res://scripts/progression_rules.gd")

var player_name: String = ""
var player_xp: int = 0
var player_level: int = 1
var completed_lessons: Array[String] = []
var settings: Dictionary = {"language": "ar", "theme": "dark", "master_volume": 0.8, "mouse_sensitivity": 0.002}
var _control_lock_owners: Dictionary = {}
var _gameplay_active := false

var controls_locked: bool:
	get:
		return not _control_lock_owners.is_empty()

func _ready() -> void:
	load_game()

func set_gameplay_active(active: bool) -> void:
	_gameplay_active = active
	_update_mouse_mode()

func acquire_control_lock(owner_id: String) -> void:
	if owner_id.strip_edges().is_empty():
		return
	_control_lock_owners[owner_id] = true
	_update_mouse_mode()

func release_control_lock(owner_id: String) -> void:
	_control_lock_owners.erase(owner_id)
	_update_mouse_mode()

func release_all_control_locks() -> void:
	_control_lock_owners.clear()
	_update_mouse_mode()

func _update_mouse_mode() -> void:
	if controls_locked or not _gameplay_active:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func load_game() -> void:
	var result: Dictionary = SAVE_MANAGER.load_save()
	var data: Dictionary = result.get("data", SAVE_MANAGER.default_data())
	player_name = str(data.get("player_name", ""))
	player_xp = int(data.get("player_xp", 0))
	player_level = PROGRESSION.level_for_xp(player_xp)
	completed_lessons.clear()
	for lesson_id: Variant in data.get("completed_lessons", []):
		if lesson_id is String and not completed_lessons.has(lesson_id):
			completed_lessons.append(lesson_id)
	settings = data.get("settings", settings).duplicate(true)
	_apply_audio_settings()
	if result.get("recovered", false):
		push_warning(str(result.get("message", "Recovered backup save.")))
	elif not result.get("ok", true):
		push_warning(str(result.get("message", "Save data was reset.")))
	xp_changed.emit(player_xp)
	level_changed.emit(player_level)
	settings_changed.emit(settings)

func save_game() -> bool:
	var data := {
		"save_version": SAVE_MANAGER.SAVE_VERSION,
		"player_name": player_name,
		"player_xp": player_xp,
		"completed_lessons": completed_lessons,
		"settings": settings
	}
	var success: bool = SAVE_MANAGER.write_save(data)
	save_state_changed.emit(success, "" if success else "Save operation failed.")
	return success

func set_player_name(value: String) -> bool:
	var old_name := player_name
	var normalized := value.strip_edges()
	if normalized.length() > 40:
		normalized = normalized.substr(0, 40)
	player_name = normalized
	if not save_game():
		player_name = old_name
		return false
	player_name_changed.emit(player_name)
	return true

func add_xp(amount: int) -> bool:
	if amount <= 0 or player_xp + amount > SAVE_MANAGER.MAX_XP:
		return false
	var old_xp := player_xp
	var old_level := player_level
	player_xp += amount
	player_level = PROGRESSION.level_for_xp(player_xp)
	if not save_game():
		player_xp = old_xp
		player_level = old_level
		return false
	xp_changed.emit(player_xp)
	if player_level != old_level:
		level_changed.emit(player_level)
	return true

func complete_lesson(lesson_id: String, xp_reward: int = 50) -> Dictionary:
	if not SAVE_MANAGER.is_valid_id(lesson_id) or completed_lessons.has(lesson_id):
		return {"completed": false, "saved": true, "reward": 0, "level_up": false}
	var old_xp := player_xp
	var old_level := player_level
	completed_lessons.append(lesson_id)
	var reward := clampi(xp_reward, 0, 1000)
	player_xp = mini(player_xp + reward, SAVE_MANAGER.MAX_XP)
	player_level = PROGRESSION.level_for_xp(player_xp)
	if not save_game():
		completed_lessons.erase(lesson_id)
		player_xp = old_xp
		player_level = old_level
		return {"completed": false, "saved": false, "reward": 0, "level_up": false}
	lesson_completed.emit(lesson_id)
	xp_changed.emit(player_xp)
	if player_level != old_level:
		level_changed.emit(player_level)
	return {"completed": true, "saved": true, "reward": reward, "level_up": player_level > old_level}

func update_settings(patch: Dictionary) -> void:
	var old_settings := settings.duplicate(true)
	var updated := settings.duplicate(true)
	if patch.has("language"):
		updated["language"] = "en" if patch["language"] == "en" else "ar"
	if patch.has("theme"):
		updated["theme"] = "light" if patch["theme"] == "light" else "dark"
	if patch.has("master_volume"):
		updated["master_volume"] = clampf(float(patch["master_volume"]), 0.0, 1.0)
	if patch.has("mouse_sensitivity"):
		updated["mouse_sensitivity"] = clampf(float(patch["mouse_sensitivity"]), 0.0005, 0.006)
	settings = updated
	_apply_audio_settings()
	if not save_game():
		settings = old_settings
		_apply_audio_settings()
		settings_changed.emit(settings)
		return
	settings_changed.emit(settings)

func _apply_audio_settings() -> void:
	var master_index := AudioServer.get_bus_index("Master")
	if master_index >= 0:
		var master := maxf(float(settings.get("master_volume", 0.8)), 0.001)
		AudioServer.set_bus_volume_db(master_index, linear_to_db(master))

func reset_progress() -> bool:
	var old_name := player_name
	var old_xp := player_xp
	var old_level := player_level
	var old_lessons := completed_lessons.duplicate()
	player_name = ""
	player_xp = 0
	player_level = 1
	completed_lessons.clear()
	if not save_game():
		player_name = old_name
		player_xp = old_xp
		player_level = old_level
		completed_lessons = old_lessons
		return false
	player_name_changed.emit(player_name)
	xp_changed.emit(player_xp)
	level_changed.emit(player_level)
	return true

func has_progress() -> bool:
	return player_xp > 0 or not completed_lessons.is_empty()
