extends RefCounted

const IdValidatorScript = preload("res://scripts/id_validator.gd")
const SUPPORTED_SCHEMA_VERSION := 1
const SUPPORTED_EXERCISE_TYPES := ["print_string", "variable_print", "integer_addition"]
const REQUIRED_STRING_FIELDS := ["id", "title", "content", "initial_code", "expected_output", "hint"]
const DEFAULT_LESSON_PATHS: Array[String] = [
	"res://data/lessons/lesson_01.json",
	"res://data/lessons/lesson_02.json",
	"res://data/lessons/lesson_03.json"
]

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

static func lesson_ids(lessons: Dictionary) -> Array[String]:
	var ids: Array[String] = []
	for lesson_id in lessons.keys():
		ids.append(String(lesson_id))
	ids.sort()
	return ids


static func load_default_lessons() -> Dictionary:
	return load_paths(DEFAULT_LESSON_PATHS)


static func validate_lesson(data: Dictionary) -> Dictionary:
	for field in REQUIRED_STRING_FIELDS:
		if not data.has(field) or not (data[field] is String) or str(data[field]).is_empty():
			return {"valid": false, "message": "Missing or invalid field: %s" % field}
	var schema_version: Variant = data.get("schema_version", null)
	if not _is_integer_number(schema_version):
		return {"valid": false, "message": "Missing or invalid schema_version."}
	if int(schema_version) != SUPPORTED_SCHEMA_VERSION:
		return {"valid": false, "message": "Unsupported lesson schema version."}
	if not IdValidatorScript.is_valid_id(str(data["id"])):
		return {"valid": false, "message": "Invalid lesson ID."}
	if not data.has("exercise_type") or not SUPPORTED_EXERCISE_TYPES.has(str(data["exercise_type"])):
		return {"valid": false, "message": "Unsupported exercise_type."}
	var reward: Variant = data.get("xp_reward", null)
	if not _is_integer_number(reward) or int(reward) < 0 or int(reward) > 1000:
		return {"valid": false, "message": "xp_reward must be an integer from 0 to 1000."}
	var requires: Variant = data.get("requires", [])
	if not (requires is Array):
		return {"valid": false, "message": "requires must be an array."}
	for required_id: Variant in requires:
		if not (required_id is String) or not IdValidatorScript.is_valid_id(String(required_id)):
			return {"valid": false, "message": "Invalid required lesson ID."}
	if not data.has("translations") or not (data["translations"] is Dictionary):
		return {"valid": false, "message": "translations must be a dictionary."}
	var translations: Dictionary = data["translations"]
	for language in ["ar", "en"]:
		if not translations.has(language) or not (translations[language] is Dictionary):
			return {"valid": false, "message": "Both Arabic and English translations are required."}
		var translated: Dictionary = translations[language]
		for field in ["title", "content", "hint", "initial_code", "expected_output"]:
			if not translated.has(field) or not (translated[field] is String):
				return {"valid": false, "message": "Translation %s is missing %s." % [language, field]}
	return {"valid": true, "message": ""}


static func _is_integer_number(value: Variant) -> bool:
	if typeof(value) == TYPE_INT:
		return true
	if typeof(value) != TYPE_FLOAT:
		return false
	var number := float(value)
	return is_finite(number) and floor(number) == number and absf(number) <= 9007199254740991.0
