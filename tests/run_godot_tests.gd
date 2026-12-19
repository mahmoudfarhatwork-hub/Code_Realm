extends SceneTree
const PROGRESSION = preload("res://scripts/progression_rules.gd")
const VALIDATOR = preload("res://scripts/lesson_validator.gd")
const CATALOG = preload("res://scripts/lesson_catalog.gd")
const SAVES = preload("res://scripts/save_manager.gd")
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	print("CHECKPOINT | progression")
	_check(PROGRESSION.level_for_xp(0) == 1, "zero XP starts at level one")
	_check(PROGRESSION.level_for_xp(99) == 1, "99 XP remains level one")
	_check(PROGRESSION.level_for_xp(100) == 2, "100 XP advances to level two")
	_check(PROGRESSION.level_for_xp(300) == 4, "300 XP reaches level four")
	_check(PROGRESSION.xp_into_level(125) == 25, "level progress is the remainder")
	_check(PROGRESSION.xp_to_next_level(125) == 75, "next-level XP is correct")

	print("CHECKPOINT | lesson validator")
	var valid_answer := VALIDATOR.evaluate_single_print("print(\"Hello\")")
	_check(valid_answer["success"] and valid_answer["output"] == "Hello", "double-quoted print is accepted")
	var single_quote_answer := VALIDATOR.evaluate_single_print("print('Hello')")
	_check(single_quote_answer["success"] and single_quote_answer["output"] == "Hello", "single-quoted print is accepted")
	_check(not VALIDATOR.evaluate_single_print("print(5)")["success"], "non-string print is rejected")
	_check(not VALIDATOR.evaluate_single_print("print(\"A\")\nprint(\"B\")")["success"], "multiple print statements are rejected")
	_check(not VALIDATOR.evaluate_single_print("print(\"unterminated)")["success"], "mismatched quotes are rejected")

	var variable_answer := VALIDATOR.evaluate("world = \"Code Realm\"\nprint(world)", "variable_print")
	_check(variable_answer["success"] and variable_answer["output"] == "Code Realm", "two-line variable print is accepted")
	_check(not VALIDATOR.evaluate("world = \"Code Realm\"\nprint(other)", "variable_print")["success"], "printing an undefined variable is rejected")
	var addition_answer := VALIDATOR.evaluate("print(7 + 5)", "integer_addition")
	_check(addition_answer["success"] and addition_answer["output"] == "12", "integer addition is evaluated deterministically")
	_check(not VALIDATOR.evaluate("print(7 + 4 + 1)", "integer_addition")["success"], "multiple arithmetic operators are rejected")
	_check(not VALIDATOR.evaluate("print(7 / 0)", "integer_addition")["success"], "unsupported operators are rejected")

	print("CHECKPOINT | lesson catalog")
	var paths: Array[String] = [
		"res://data/lessons/lesson_01.json",
		"res://data/lessons/lesson_02.json",
		"res://data/lessons/lesson_03.json"
	]
	var catalog := CATALOG.load_paths(paths)
	var lessons: Dictionary = catalog.get("lessons", {})
	_check(bool(catalog.get("success", false)), "all starter lessons load from the catalog")
	_check(lessons.size() == 3, "three lessons are registered")
	var lesson_02: Dictionary = lessons.get("lesson_02", {})
	var lesson_03: Dictionary = lessons.get("lesson_03", {})
	_check(lesson_02.get("requires", []) == ["lesson_01"], "lesson two requires lesson one")
	_check(lesson_03.get("requires", []) == ["lesson_02"], "lesson three requires lesson two")
	var duplicate_catalog := CATALOG.load_paths([paths[0], paths[0]])
	_check(not duplicate_catalog["success"], "duplicate lesson IDs are rejected")
	var lesson_01: Dictionary = lessons.get("lesson_01", {})
	if lesson_01.is_empty():
		_check(false, "lesson one is available for schema validation")
		_check(false, "lesson one is available for exercise validation")
	else:
		var lesson_copy: Dictionary = lesson_01.duplicate(true)
		lesson_copy["schema_version"] = 999
		_check(not CATALOG.validate_lesson(lesson_copy)["valid"], "unsupported lesson schema is rejected")
		lesson_copy = lesson_01.duplicate(true)
		lesson_copy["exercise_type"] = "arbitrary_code"
		_check(not CATALOG.validate_lesson(lesson_copy)["valid"], "unknown exercise types are rejected")

	print("CHECKPOINT | save manager start")
	_check(SAVES.is_valid_id("lesson_01"), "stable lesson IDs accept lowercase and underscore")
	_check(not SAVES.is_valid_id("../save"), "save IDs reject path separators")
	var test_path := "user://code_realm_ci_save.json"
	_remove_test_save(test_path)
	var save_data := SAVES.default_data()
	save_data["player_name"] = "CI Explorer"
	save_data["player_xp"] = 100
	save_data["completed_lessons"] = ["lesson_01"]
	_check(SAVES.write_save(save_data, test_path), "save manager writes a valid save")
	var loaded := SAVES.load_save(test_path)
	_check(loaded["ok"] and loaded["data"]["player_xp"] == 100, "save manager reads saved progress")
	save_data["player_xp"] = 200
	_check(SAVES.write_save(save_data, test_path), "second write rotates the backup")
	var corrupt := FileAccess.open(test_path, FileAccess.WRITE)
	if corrupt != null:
		corrupt.store_string("{broken json")
		corrupt.close()
	var recovered := SAVES.load_save(test_path)
	_check(recovered["ok"] and recovered["recovered"], "corrupt primary save recovers from backup")
	_check(recovered["data"]["player_xp"] == 100, "backup restores the previous verified state")
	var invalid_save := SAVES.default_data()
	invalid_save["completed_lessons"] = ["../invalid"]
	_check(not SAVES.write_save(invalid_save, test_path), "invalid completion identifiers cannot be saved")
	_remove_test_save(test_path)
	print("CHECKPOINT | save manager complete")

	print("Code Realm logic tests: %d failures" % failures)
	quit(1 if failures > 0 else 0)

func _check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		failures += 1
		push_error("FAIL: " + description)

func _remove_test_save(path: String) -> void:
	for suffix in ["", ".tmp", ".bak"]:
		var target: String = path + String(suffix)
		if FileAccess.file_exists(target):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(target))
