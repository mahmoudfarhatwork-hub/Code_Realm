extends RefCounted

const SAVE_VERSION := 1
const DEFAULT_SAVE_PATH := "user://save_game.json"
const MAX_XP := 10000000
const MAX_COMPLETED_LESSONS := 1000

static func default_data() -> Dictionary:
	return {
		"save_version": SAVE_VERSION,
		"player_name": "",
		"player_xp": 0,
		"completed_lessons": [],
		"settings": {
			"language": "ar",
			"theme": "dark",
			"master_volume": 0.8,
			"mouse_sensitivity": 0.002
		}
	}

static func write_save(data: Dictionary, path: String = DEFAULT_SAVE_PATH) -> bool:
	var normalized := _normalize_data(data)
	if not normalized.get("valid", false):
		push_error("Refusing to save invalid Code Realm progress.")
		return false

	var temp_path := path + ".tmp"
	var backup_path := path + ".bak"
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		push_error("Could not create temporary save: %s" % FileAccess.get_open_error())
		return false
	file.store_string(JSON.stringify(normalized["data"], "\\t"))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_path))
		push_error("Could not flush the temporary save.")
		return false

	var verify_file := FileAccess.open(temp_path, FileAccess.READ)
	if verify_file == null:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_path))
		return false
	var verify_data: Variant = JSON.parse_string(verify_file.get_as_text())
	verify_file.close()
	if typeof(verify_data) != TYPE_DICTIONARY:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_path))
		return false

	var final_absolute := ProjectSettings.globalize_path(path)
	var temp_absolute := ProjectSettings.globalize_path(temp_path)
	var backup_absolute := ProjectSettings.globalize_path(backup_path)

	if FileAccess.file_exists(path):
		if FileAccess.file_exists(backup_path):
			var old_backup_error := DirAccess.remove_absolute(backup_absolute)
			if old_backup_error != OK:
				DirAccess.remove_absolute(temp_absolute)
				push_error("Could not rotate the previous backup; save was not replaced.")
				return false
		var backup_error := DirAccess.copy_absolute(final_absolute, backup_absolute)
		if backup_error != OK:
			push_error("Could not protect the previous save; new save was not installed.")
			DirAccess.remove_absolute(temp_absolute)
			return false
		var remove_error := DirAccess.remove_absolute(final_absolute)
		if remove_error != OK:
			DirAccess.remove_absolute(temp_absolute)
			return false

	var rename_error := DirAccess.rename_absolute(temp_absolute, final_absolute)
	if rename_error != OK:
		if FileAccess.file_exists(backup_path):
			DirAccess.copy_absolute(backup_absolute, final_absolute)
		push_error("Could not finalize save file: %s" % error_string(rename_error))
		return false
	return true

static func load_save(path: String = DEFAULT_SAVE_PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": true, "found": false, "recovered": false, "data": default_data(), "message": ""}

	var primary := _read_and_normalize(path)
	if primary.get("valid", false):
		return {"ok": true, "found": true, "recovered": false, "data": primary["data"], "message": ""}

	var backup_path := path + ".bak"
	if FileAccess.file_exists(backup_path):
		var backup := _read_and_normalize(backup_path)
		if backup.get("valid", false):
			var final_absolute := ProjectSettings.globalize_path(path)
			var backup_absolute := ProjectSettings.globalize_path(backup_path)
			var restore_error := OK
			if FileAccess.file_exists(path):
				restore_error = DirAccess.remove_absolute(final_absolute)
			if restore_error == OK:
				restore_error = DirAccess.copy_absolute(backup_absolute, final_absolute)
			var restore_message := "تم استرجاع آخر نسخة احتياطية سليمة."
			if restore_error != OK:
				restore_message += " تعذر استبدال الملف التالف تلقائياً."
			return {
				"ok": true,
				"found": true,
				"recovered": true,
				"restored": restore_error == OK,
				"data": backup["data"],
				"message": restore_message
			}

	return {
		"ok": false,
		"found": true,
		"recovered": false,
		"data": default_data(),
		"message": "ملف الحفظ تالف ولم توجد نسخة احتياطية سليمة."
	}

static func _read_and_normalize(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"valid": false, "data": default_data()}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"valid": false, "data": default_data()}
	return _normalize_data(parsed)

static func _normalize_data(raw: Dictionary) -> Dictionary:
	var version_value: Variant = raw.get("save_version", 0)
	if not (version_value is int or version_value is float):
		return {"valid": false, "data": default_data()}
	var version := int(version_value)
	if version < 0 or version > SAVE_VERSION:
		return {"valid": false, "data": default_data()}

	var xp_value: Variant = raw.get("player_xp", 0)
	if not (xp_value is int or xp_value is float):
		return {"valid": false, "data": default_data()}
	if xp_value is float and not is_equal_approx(float(xp_value), floorf(float(xp_value))):
		return {"valid": false, "data": default_data()}
	var xp := int(xp_value)
	if xp < 0 or xp > MAX_XP:
		return {"valid": false, "data": default_data()}

	var name_value: Variant = raw.get("player_name", "")
	if not (name_value is String) or name_value.length() > 40:
		return {"valid": false, "data": default_data()}

	var lessons_value: Variant = raw.get("completed_lessons", [])
	if not (lessons_value is Array) or lessons_value.size() > MAX_COMPLETED_LESSONS:
		return {"valid": false, "data": default_data()}
	var lessons: Array[String] = []
	for item: Variant in lessons_value:
		if not (item is String) or not is_valid_id(item):
			return {"valid": false, "data": default_data()}
		if not lessons.has(item):
			lessons.append(item)

	var settings_value: Variant = raw.get("settings", {})
	if not (settings_value is Dictionary):
		settings_value = {}
	var defaults: Dictionary = default_data()["settings"]
	var language_value: Variant = settings_value.get("language", defaults["language"])
	var theme_value: Variant = settings_value.get("theme", defaults["theme"])
	var master_value: Variant = settings_value.get("master_volume", defaults["master_volume"])
	var sensitivity_value: Variant = settings_value.get("mouse_sensitivity", defaults["mouse_sensitivity"])
	var language := "en" if language_value == "en" else "ar"
	var theme := "light" if theme_value == "light" else "dark"
	var master := 0.8
	if master_value is int or master_value is float:
		master = clampf(float(master_value), 0.0, 1.0)
	var sensitivity := 0.002
	if sensitivity_value is int or sensitivity_value is float:
		sensitivity = clampf(float(sensitivity_value), 0.0005, 0.006)

	return {
		"valid": true,
		"data": {
			"save_version": SAVE_VERSION,
			"player_name": name_value.strip_edges(),
			"player_xp": xp,
			"completed_lessons": lessons,
			"settings": {
				"language": language,
				"theme": theme,
				"master_volume": master,
				"mouse_sensitivity": sensitivity
			}
		}
	}

static func is_valid_id(value: String) -> bool:
	if value.is_empty() or value.length() > 64:
		return false
	for character_index in range(value.length()):
		var character := value.substr(character_index, 1)
		var allowed := character >= "a" and character <= "z"
		allowed = allowed or (character >= "0" and character <= "9") or character == "_"
		if not allowed:
			return false
	return true
