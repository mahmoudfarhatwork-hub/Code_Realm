extends RefCounted

const SAVE_MANAGER = preload("res://scripts/save_manager.gd")
const SUPPORTED_SCHEMA_VERSION := 1
const SUPPORTED_EXERCISE_TYPES := ["print_string", "variable_print", "integer_addition"]
const REQUIRED_STRING_FIELDS := ["id", "title", "content", "initial_code", "expected_output", "hint"]

static func load_paths(paths: Array[String]) -> Dictionary:
	var lessons: Dictionary = {}
	var errors: Array[String] = []
	for file_path in paths:
		var file := FileAccess.open(file_path, FileAccess.READ)
		if file == null:
			errors.append("Cannot open lesson file: %s" % file_path)
			continue
		var parsed: Variant = JSON.parse_string(file.get_as_text())
		file.close()
		if typeof(parsed) != TYPE_DICTIONARY:
			errors.append("Lesson file is not a JSON object: %s" % file_path)
			continue
		var validation := validate_lesson(parsed)
		if not validation.get("valid", false):
			errors.append("%s: %s" % [file_path, validation.get("message", "Invalid lesson.")])
			continue
		var lesson_id := str(parsed["id"])
		if lessons.has(lesson_id):
			errors.append("Duplicate lesson ID: %s" % lesson_id)
			continue
		lessons[lesson_id] = parsed
	return {"success": errors.is_empty(), "lessons": lessons, "errors": errors}

static func validate_lesson(data: Dictionary) -> Dictionary:
	for field in REQUIRED_STRING_FIELDS:
		if not data.has(field) or not (data[field] is String) or str(data[field]).is_empty():
			return {"valid": false, "message": "Missing or invalid field: %s" % field}
	if not data.has("schema_version") or not (data["schema_version"] is int):
		return {"valid": false, "message": "Missing or invalid schema_version."}
	if int(data["schema_version"]) != SUPPORTED_SCHEMA_VERSION:
		return {"valid": false, "message": "Unsupported lesson schema version."}
	if not SAVE_MANAGER.is_valid_id(str(data["id"])):
		return {"valid": false, "message": "Invalid lesson ID."}
	if not data.has("exercise_type") or not SUPPORTED_EXERCISE_TYPES.has(str(data["exercise_type"])):
		return {"valid": false, "message": "Unsupported exercise_type."}
	var reward: Variant = data.get("xp_reward", null)
	if not (reward is int) or int(reward) < 0 or int(reward) > 1000:
		return {"valid": false, "message": "xp_reward must be an integer from 0 to 1000."}
	var requires: Variant = data.get("requires", [])
	if not (requires is Array):
		return {"valid": false, "message": "requires must be an array."}
	for required_id: Variant in requires:
		if not (required_id is String) or not SAVE_MANAGER.is_valid_id(required_id):
			return {"valid": false, "message": "Invalid required lesson ID."}
	if not data.has("translations") or not (data["translations"] is Dictionary):
		return {"valid": false, "message": "translations must be a dictionary."}
	var translations: Dictionary = data["translations"]
	if not translations.has("ar") and not translations.has("en"):
		return {"valid": false, "message": "At least one supported translation is required."}
	for language in translations.keys():
		var translated: Variant = translations[language]
		if not (translated is Dictionary):
			return {"valid": false, "message": "Each translation must be a dictionary."}
		for field in ["title", "content", "hint"]:
			if not translated.has(field) or not (translated[field] is String):
				return {"valid": false, "message": "Translation %s is missing %s." % [language, field]}
	return {"valid": true, "message": ""}
