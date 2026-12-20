extends Node
## Versioned local profile with validated JSON, temp writes, and one rotating backup.

signal progress_changed
signal level_up(previous_level: int, new_level: int)

const SAVE_PATH := "user://code_realm_save.json"
const TEMP_PATH := "user://code_realm_save.json.tmp"
const BACKUP_PATH := "user://code_realm_save.json.bak"
const SAVE_VERSION := 3
const MAX_EXPERIENCE := 1000000000
const WORLD_COMPLETION_XP := 300
const STARTER_QUEST_XP := 100
const PYTHON_LESSON_XP := 50
const LessonCatalogScript = preload("res://scripts/lesson_catalog.gd")
const IdValidatorScript = preload("res://scripts/id_validator.gd")
const MAX_COMPLETED_PYTHON_LESSONS := 1000

var unlocked_world: int = 0
var current_world: int = 0
var completed_worlds: Array[int] = []
var completed_python_lessons: Array[String] = []
var stars: int = 0
var gems: int = 0
var experience: int = 0
var level: int = 1
var starter_quest_stage: int = 0
var inventory: Array[String] = []
var language: String = "ar"
var text_scale: float = 1.0
var high_contrast: bool = false
var sound_enabled: bool = true
var tutorial_seen: bool = false
var save_path_override: String = ""

func _ready() -> void:
	load_game()

func _primary_path() -> String:
	return save_path_override if not save_path_override.is_empty() else SAVE_PATH

func _temporary_path() -> String:
	return _primary_path() + ".tmp"

func _backup_path() -> String:
	return _primary_path() + ".bak"

func _level_for_xp(total_xp: int) -> int:
	var remaining := maxi(0, total_xp)
	var calculated_level := 1
	while calculated_level < 10000:
		var required := calculated_level * 100
		if remaining < required:
			break
		remaining -= required
		calculated_level += 1
	return calculated_level

func xp_progress_in_level() -> int:
	var xp_before_level := int((level - 1) * level / 2) * 100
	return maxi(0, experience - xp_before_level)

func xp_required_for_next_level() -> int:
	return level * 100

func _add_experience(amount: int) -> bool:
	if amount <= 0 or experience > MAX_EXPERIENCE - amount:
		return false
	experience += amount
	level = _level_for_xp(experience)
	return true

func start_starter_quest() -> bool:
	if starter_quest_stage >= 1:
		return true
	if completed_worlds.has(0):
		return false
	var before := to_save_data()
	starter_quest_stage = 1
	if not save_game():
		load_from_data(before)
		return false
	progress_changed.emit()
	return true

func complete_world(world_id: int, reward_stars: int = 1) -> bool:
	if world_id < 0 or world_id >= GameCatalog.WORLDS.size() or world_id > unlocked_world:
		return false
	if completed_worlds.has(world_id):
		return true
	var before := to_save_data()
	var previous_level := level
	completed_worlds.append(world_id)
	stars += maxi(1, reward_stars)
	gems += 3
	if not _add_experience(WORLD_COMPLETION_XP):
		load_from_data(before)
		return false
	if world_id == 0 and starter_quest_stage == 1:
		if not _add_experience(STARTER_QUEST_XP):
			load_from_data(before)
			return false
		starter_quest_stage = 2
		if not inventory.has("logic_beacon_badge"):
			inventory.append("logic_beacon_badge")
	var collectible := "crystal_%02d" % world_id
	if not inventory.has(collectible):
		inventory.append(collectible)
	unlocked_world = mini(GameCatalog.WORLDS.size() - 1, maxi(unlocked_world, world_id + 1))
	if not save_game():
		load_from_data(before)
		return false
	progress_changed.emit()
	if level > previous_level:
		level_up.emit(previous_level, level)
	return true

func complete_python_lesson(lesson_id: String, reward_gems: int = 5) -> bool:
	if not LessonCatalogScript.load_default_lessons().get("lessons", {}).has(lesson_id):
		return false
	if completed_python_lessons.has(lesson_id):
		return true
	var before := to_save_data()
	var previous_level := level
	completed_python_lessons.append(lesson_id)
	stars += 1
	gems += maxi(0, reward_gems)
	if not _add_experience(PYTHON_LESSON_XP):
		load_from_data(before)
		return false
	if not save_game():
		load_from_data(before)
		return false
	progress_changed.emit()
	if level > previous_level:
		level_up.emit(previous_level, level)
	return true

func python_lesson_total() -> int:
	var catalog: Dictionary = LessonCatalogScript.load_default_lessons()
	return LessonCatalogScript.lesson_ids(catalog.get("lessons", {})).size()


func collect_item(item_id: String, reward_gems: int = 1) -> bool:
	var normalized_id := item_id.strip_edges()
	if normalized_id.is_empty() or normalized_id.length() > 96 or inventory.has(normalized_id):
		return false
	var before := to_save_data()
	inventory.append(normalized_id)
	gems += maxi(0, reward_gems)
	if not save_game():
		load_from_data(before)
		return false
	progress_changed.emit()
	return true

func set_preference(key: String, value: Variant) -> bool:
	var before := to_save_data()
	match key:
		"language":
			if typeof(value) != TYPE_STRING or not ["ar", "en"].has(value):
				return false
			language = String(value)
		"text_scale":
			if not _is_number(value) or not is_finite(float(value)):
				return false
			text_scale = clampf(float(value), 0.85, 1.5)
		"high_contrast":
			if typeof(value) != TYPE_BOOL:
				return false
			high_contrast = value
		"sound_enabled":
			if typeof(value) != TYPE_BOOL:
				return false
			sound_enabled = value
		_:
			return false
	if not save_game():
		load_from_data(before)
		return false
	progress_changed.emit()
	return true

func set_tutorial_seen(value: bool) -> bool:
	var before := to_save_data()
	tutorial_seen = value
	if not save_game():
		load_from_data(before)
		return false
	progress_changed.emit()
	return true

func set_current_world(world_id: int) -> bool:
	if world_id < 0 or world_id > unlocked_world:
		return false
	if current_world == world_id:
		return true
	var before := to_save_data()
	current_world = world_id
	if not save_game():
		load_from_data(before)
		return false
	progress_changed.emit()
	return true

func to_save_data() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"current_world": current_world,
		"unlocked_world": unlocked_world,
		"completed_worlds": completed_worlds.duplicate(),
		"completed_python_lessons": completed_python_lessons.duplicate(),
		"stars": stars,
		"gems": gems,
		"experience": experience,
		"level": level,
		"starter_quest_stage": starter_quest_stage,
		"inventory": inventory.duplicate(),
		"language": language,
		"text_scale": text_scale,
		"high_contrast": high_contrast,
		"sound_enabled": sound_enabled,
		"tutorial_seen": tutorial_seen
	}

func save_game() -> bool:
	var primary_path := _primary_path()
	var temporary_path := _temporary_path()
	var backup_path := _backup_path()
	var target_abs := ProjectSettings.globalize_path(primary_path)
	var temp_abs := ProjectSettings.globalize_path(temporary_path)
	var backup_abs := ProjectSettings.globalize_path(backup_path)
	var file := FileAccess.open(temporary_path, FileAccess.WRITE)
	if file == null:
		push_error("Could not open temporary save file: " + error_string(FileAccess.get_open_error()))
		return false
	file.store_string(JSON.stringify(to_save_data(), "\t"))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		_remove_file_absolute(temp_abs)
		push_error("Could not write temporary save file: " + error_string(write_error))
		return false

	# Read the temporary file back before replacing the last known-good save.
	var verification_file := FileAccess.open(temporary_path, FileAccess.READ)
	if verification_file == null:
		_remove_file_absolute(temp_abs)
		return false
	var verified_data: Variant = JSON.parse_string(verification_file.get_as_text())
	verification_file.close()
	if not _is_valid_save_data(verified_data):
		_remove_file_absolute(temp_abs)
		push_error("Temporary save verification failed.")
		return false

	var had_previous_save := FileAccess.file_exists(primary_path)
	if had_previous_save:
		_remove_file_absolute(backup_abs)
		var copy_error := DirAccess.copy_absolute(target_abs, backup_abs)
		if copy_error != OK:
			_remove_file_absolute(temp_abs)
			push_error("Could not preserve previous save: " + error_string(copy_error))
			return false
		var remove_error := DirAccess.remove_absolute(target_abs)
		if remove_error != OK:
			_remove_file_absolute(temp_abs)
			push_error("Could not replace previous save: " + error_string(remove_error))
			return false

	var rename_error := DirAccess.rename_absolute(temp_abs, target_abs)
	if rename_error != OK:
		if had_previous_save and FileAccess.file_exists(backup_path):
			DirAccess.copy_absolute(backup_abs, target_abs)
		_remove_file_absolute(temp_abs)
		push_error("Could not finalize save file: " + error_string(rename_error))
		return false
	return true

func _reset_profile() -> void:
	unlocked_world = 0
	current_world = 0
	completed_worlds.clear()
	completed_python_lessons.clear()
	stars = 0
	gems = 0
	experience = 0
	level = 1
	starter_quest_stage = 0
	inventory.clear()
	language = "ar"
	text_scale = 1.0
	high_contrast = false
	sound_enabled = true
	tutorial_seen = false


func load_game() -> void:
	_reset_profile()
	var primary_path := _primary_path()
	var backup_path := _backup_path()
	if _load_from_path(primary_path):
		return
	if FileAccess.file_exists(backup_path) and _load_from_path(backup_path, false):
		push_warning("Primary save was invalid; restored the last valid backup.")
		var target_abs := ProjectSettings.globalize_path(primary_path)
		var backup_abs := ProjectSettings.globalize_path(backup_path)
		_remove_file_absolute(target_abs)
		var restore_error := DirAccess.copy_absolute(backup_abs, target_abs)
		if restore_error == OK:
			# Re-read through the primary path so a legacy backup is migrated only
			# after it has been safely restored; never rotate away the good backup.
			_load_from_path(primary_path)
		return
	if FileAccess.file_exists(primary_path) or FileAccess.file_exists(backup_path):
		push_warning("No valid save or backup was found; starting a new profile.")

func _load_from_path(path: String, persist_migration: bool = true) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not load_from_data(parsed):
		return false
	var source_version := int(parsed.get("version", SAVE_VERSION)) if parsed is Dictionary else SAVE_VERSION
	if persist_migration and source_version < SAVE_VERSION:
		if not save_game():
			push_warning("Loaded a legacy profile, but its version upgrade could not be written. The original save remains available.")
	return true

func load_from_data(parsed: Variant) -> bool:
	if not _is_valid_save_data(parsed):
		return false
	var data: Dictionary = parsed.duplicate(true)
	var source_version := int(data.get("version", 0))
	if source_version == 1:
		data["experience"] = 0
		data["level"] = 1
	if source_version < SAVE_VERSION:
		var prior_completed_worlds: Array = data.get("completed_worlds", [])
		var prior_starter_world_completed := false
		for completed_id in prior_completed_worlds:
			if _is_integer_number(completed_id) and int(completed_id) == 0:
				prior_starter_world_completed = true
				break
		data["starter_quest_stage"] = 2 if prior_starter_world_completed else 0
		data["version"] = SAVE_VERSION
	unlocked_world = clampi(int(data.get("unlocked_world", 0)), 0, GameCatalog.WORLDS.size() - 1)
	current_world = clampi(int(data.get("current_world", 0)), 0, unlocked_world)
	completed_worlds.clear()
	for item in data.get("completed_worlds", []):
		var world_id := int(item)
		if world_id >= 0 and world_id < GameCatalog.WORLDS.size() and not completed_worlds.has(world_id):
			completed_worlds.append(world_id)
	completed_python_lessons.clear()
	for item in data.get("completed_python_lessons", []):
		var lesson_id := String(item)
		if IdValidatorScript.is_valid_id(lesson_id) and not completed_python_lessons.has(lesson_id):
			completed_python_lessons.append(lesson_id)
	stars = maxi(0, int(data.get("stars", 0)))
	gems = maxi(0, int(data.get("gems", 0)))
	experience = clampi(int(data.get("experience", 0)), 0, MAX_EXPERIENCE)
	level = _level_for_xp(experience)
	starter_quest_stage = clampi(int(data.get("starter_quest_stage", 0)), 0, 2)
	inventory.clear()
	for item in data.get("inventory", []):
		var item_id := String(item).strip_edges()
		if not item_id.is_empty() and not inventory.has(item_id):
			inventory.append(item_id)
	language = String(data.get("language", "ar"))
	text_scale = clampf(float(data.get("text_scale", 1.0)), 0.85, 1.5)
	high_contrast = bool(data.get("high_contrast", false))
	sound_enabled = bool(data.get("sound_enabled", true))
	tutorial_seen = bool(data.get("tutorial_seen", false))
	return true

func _is_valid_save_data(value: Variant) -> bool:
	if not value is Dictionary:
		return false
	var data: Dictionary = value
	var required_keys := [
		"version", "current_world", "unlocked_world",
		"completed_worlds", "stars", "gems", "inventory"
	]
	for key in required_keys:
		if not data.has(key):
			return false
	if not _is_integer_number(data.version) or not [1, 2, SAVE_VERSION].has(int(data.version)):
		return false
	var source_version := int(data.version)
	if source_version >= 2:
		if not data.has("experience") or not data.has("level"):
			return false
		if not _is_integer_number(data.experience) or not _is_integer_number(data.level):
			return false
		if int(data.experience) < 0 or int(data.experience) > MAX_EXPERIENCE:
			return false
		if int(data.level) != _level_for_xp(int(data.experience)):
			return false
	if source_version == SAVE_VERSION:
		if not data.has("starter_quest_stage") or not _is_integer_number(data.starter_quest_stage):
			return false
		if int(data.starter_quest_stage) < 0 or int(data.starter_quest_stage) > 2:
			return false
		if int(data.starter_quest_stage) == 1 and data.completed_worlds is Array and data.completed_worlds.has(0):
			return false
	for key in ["current_world", "unlocked_world", "stars", "gems"]:
		if not _is_integer_number(data[key]):
			return false
	if int(data.current_world) < 0 or int(data.unlocked_world) < 0:
		return false
	if int(data.unlocked_world) >= GameCatalog.WORLDS.size():
		return false
	if int(data.current_world) > int(data.unlocked_world):
		return false
	if int(data.stars) < 0 or int(data.gems) < 0:
		return false
	if not data.completed_worlds is Array or data.completed_worlds.size() > GameCatalog.WORLDS.size():
		return false
	var seen_worlds: Array[int] = []
	for item in data.completed_worlds:
		if not _is_integer_number(item):
			return false
		var world_id := int(item)
		if world_id < 0 or world_id >= GameCatalog.WORLDS.size() or seen_worlds.has(world_id):
			return false
		seen_worlds.append(world_id)
	if not data.inventory is Array or data.inventory.size() > 10000:
		return false
	var seen_items: Array[String] = []
	for item in data.inventory:
		if typeof(item) != TYPE_STRING:
			return false
		var item_id := String(item).strip_edges()
		if item_id.is_empty() or item_id.length() > 96 or seen_items.has(item_id):
			return false
		seen_items.append(item_id)
	if data.has("completed_python_lessons"):
		if not data.completed_python_lessons is Array or data.completed_python_lessons.size() > MAX_COMPLETED_PYTHON_LESSONS:
			return false
		var seen_python_lessons: Array[String] = []
		for item in data.completed_python_lessons:
			if typeof(item) != TYPE_STRING or not IdValidatorScript.is_valid_id(String(item)) or seen_python_lessons.has(String(item)):
				return false
			seen_python_lessons.append(String(item))
	if data.has("language") and (typeof(data.language) != TYPE_STRING or not ["ar", "en"].has(data.language)):
		return false
	if data.has("text_scale"):
		if not _is_number(data.text_scale) or not is_finite(float(data.text_scale)):
			return false
		if float(data.text_scale) < 0.85 or float(data.text_scale) > 1.5:
			return false
	for key in ["high_contrast", "sound_enabled", "tutorial_seen"]:
		if data.has(key) and typeof(data[key]) != TYPE_BOOL:
			return false
	return true

func _is_number(value: Variant) -> bool:
	return typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT


func _is_integer_number(value: Variant) -> bool:
	if typeof(value) == TYPE_INT:
		return true
	if typeof(value) != TYPE_FLOAT:
		return false
	var number := float(value)
	# JSON parsers may represent integral JSON numbers as floats. Accept only
	# finite, whole values that can be represented exactly before converting.
	return is_finite(number) and floor(number) == number and absf(number) <= 9007199254740991.0

func _remove_file_absolute(path: String) -> void:
	if FileAccess.file_exists(path):
		var error_code := DirAccess.remove_absolute(path)
		if error_code != OK:
			push_warning("Could not remove temporary file: " + error_string(error_code))
