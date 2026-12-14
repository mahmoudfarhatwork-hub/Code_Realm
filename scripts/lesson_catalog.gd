extends RefCounted
## Loads versioned lesson JSON and rejects duplicate or malformed content.

const SUPPORTED_SCHEMA_VERSION := 1

static func load_paths(paths: Array[String]) -> Dictionary:
	var lessons: Dictionary = {}
	var errors: Array[String] = []
	for file_path in paths:
		if not FileAccess.file_exists(file_path):
			errors.append("Missing lesson file: %s" % file_path)
			continue
		var file := FileAccess.open(file_path, FileAccess.READ)
		if file == null:
			errors.append("Cannot open lesson file: %s" % file_path)
			continue
		var parsed: Variant = JSON.parse_string(file.get_as_text())
		file.close()
		if typeof(parsed) != TYPE_DICTIONARY:
			errors.append("Lesson is not a JSON object: %s" % file_path)
			continue
		var lesson: Dictionary = parsed
		var validation := validate_lesson(lesson)
		if not validation["valid"]:
			errors.append("%s: %s" % [file_path, validation["message"]])
			continue
		var lesson_id: String = lesson["id"]
		if lessons.has(lesson_id):
			errors.append("Duplicate lesson ID: %s" % lesson_id)
			continue
		lessons[lesson_id] = lesson
	return {"success": errors.is_empty(), "lessons": lessons, "errors": errors}

static func validate_lesson(data: Dictionary) -> Dictionary:
	var version: Variant = data.get("schema_version", null)
	if not (version is int) or int(version) != SUPPORTED_SCHEMA_VERSION:
		return {"valid": false, "message": "unsupported schema_version"}

	for field in ["id", "title", "content", "initial_code", "expected_output", "hint"]:
		if not data.has(field) or not (data[field] is String):
			return {"valid": false, "message": "missing or invalid field: %s" % field}

	if not _valid_id(data["id"]):
		return {"valid": false, "message": "invalid lesson id"}
	if data["title"].is_empty() or data["title"].length() > 120:
		return {"valid": false, "message": "invalid lesson title"}
	if data["content"].is_empty() or data["content"].length() > 4000:
		return {"valid": false, "message": "invalid lesson content"}
	if data["initial_code"].length() > 200 or data["expected_output"].length() > 200:
		return {"valid": false, "message": "lesson example exceeds the supported size"}

	var reward: Variant = data.get("xp_reward", 50)
	if not (reward is int) or int(reward) < 0 or int(reward) > 1000:
		return {"valid": false, "message": "invalid xp_reward"}

	if data.has("translations") and not (data["translations"] is Dictionary):
		return {"valid": false, "message": "translations must be an object"}
	return {"valid": true, "message": ""}

static func _valid_id(value: String) -> bool:
	if value.is_empty() or value.length() > 64:
		return false
	for i in range(value.length()):
		var c := value.substr(i, 1)
		if not ((c >= "a" and c <= "z") or (c >= "0" and c <= "9") or c == "_"):
			return false
	return true
