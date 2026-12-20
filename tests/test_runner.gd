extends SceneTree

const ProgressStoreScript = preload("res://systems/progress_store.gd")
const PlayerControllerScript = preload("res://scripts/player_controller.gd")
const _LimboAIFactoryScript = preload("res://systems/limbo_ai_factory.gd")
const PythonLessonCatalog = preload("res://scripts/lesson_catalog.gd")
const PythonLessonValidator = preload("res://scripts/lesson_validator.gd")
const PYTHON_LESSON_PATHS: Array[String] = PythonLessonCatalog.DEFAULT_LESSON_PATHS

var _passed := 0
var _failed := 0
var _errors: Array[String] = []
var _progress: Node

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	print("Code Realm Godot runtime tests starting")
	_progress = root.get_node_or_null("ProgressStore")
	_check(_progress != null, "project progress autoload initializes")
	_test_python_learning_foundation()
	_test_xp_progression()
	_test_player_health_lifecycle()
	_test_starter_dialogue_content()
	_check(ClassDB.class_exists("BehaviorTree"), "LimboAI BehaviorTree native class registers")
	_check(ClassDB.class_exists("BTPlayer"), "LimboAI BTPlayer native class registers")
	_check(ClassDB.class_exists("BTSelector"), "LimboAI selector native class registers")
	_check(ClassDB.class_exists("BTSequence"), "LimboAI sequence native class registers")
	_check(ClassDB.class_exists("LimboHSM"), "LimboAI hierarchical state-machine class registers")
	var enemy_tree_probe: BehaviorTree = _LimboAIFactoryScript.make_enemy_tree()
	_check(enemy_tree_probe != null and enemy_tree_probe.root_task is BTSelector, "enemy AI builds a LimboAI selector tree")
	_check(enemy_tree_probe != null and enemy_tree_probe.root_task.get_child_count() == 3, "enemy tree includes attack, chase, and idle branches")
	var npc_tree_probe: BehaviorTree = _LimboAIFactoryScript.make_npc_tree()
	_check(npc_tree_probe != null and npc_tree_probe.root_task is BTAction, "NPC AI builds a LimboAI wander action")
	_check(GameCatalog.WORLDS.size() == 10, "catalog defines ten learning worlds")
	_check(GameCatalog.NPC_MODEL_PATHS.size() == 40, "NPC catalog explicitly lists all forty export-safe models")
	for npc_path in GameCatalog.NPC_MODEL_PATHS:
		_check(ResourceLoader.exists(npc_path), "NPC model path is available: " + npc_path)
		_check(load(npc_path) is PackedScene, "NPC model imports as a PackedScene: " + npc_path)
	for id in GameCatalog.WORLDS.size():
		var definition := GameCatalog.world(id)
		_check(not String(definition.model).is_empty(), "world %02d has an environment model" % (id + 1))
		_check(not String(definition.mentor_model).is_empty(), "world %02d has a mentor model" % (id + 1))
		var canonical_tiles: Array = definition.get("tiles", [])
		var arabic_tiles: Array = definition.get("tiles_ar", [])
		_check(arabic_tiles.size() == canonical_tiles.size(), "world %02d has a translated label for every instruction tile" % (id + 1))
		_check(not String(definition.get("explain_ar", "")).is_empty(), "world %02d has an Arabic completion explanation" % (id + 1))
		_check(not String(definition.get("dialogue_ar", "")).is_empty() and not String(definition.get("dialogue_en", "")).is_empty(), "world %02d has a bilingual mentor mission" % (id + 1))
		_check(not String(definition.get("mentor_ar", "")).is_empty() and not String(definition.get("mentor_en", "")).is_empty(), "world %02d has a bilingual mentor name" % (id + 1))
		var solution: Array[String] = []
		for token in definition.solution:
			solution.append(String(token))
		var result := LessonEngine.evaluate(id, solution, "en")
		_check(bool(result.ok) and not String(result.message).is_empty(), "world %02d accepts its documented English solution" % (id + 1))
		var arabic_result := LessonEngine.evaluate(id, solution, "ar")
		_check(bool(arabic_result.ok) and not String(arabic_result.message).is_empty(), "world %02d accepts its documented Arabic solution" % (id + 1))
		_check(String(arabic_result.message) != String(result.message), "world %02d shows a localized Arabic completion explanation" % (id + 1))
		var invalid: Array[String] = ["wrong instruction"]
		var invalid_en := LessonEngine.evaluate(id, invalid, "en")
		var invalid_ar := LessonEngine.evaluate(id, invalid, "ar")
		_check(not bool(invalid_en.ok) and not bool(invalid_ar.ok), "world %02d rejects incorrect answers in both languages" % (id + 1))
		_check(String(invalid_en.message) != String(invalid_ar.message), "world %02d localizes incorrect-answer feedback" % (id + 1))
	_check(not bool(LessonEngine.evaluate(-1, []).ok), "lesson runner rejects an invalid world id")
	var save_snapshot: Dictionary = _progress.call("to_save_data")
	var decoded_save: Variant = JSON.parse_string(JSON.stringify(save_snapshot))
	_check(bool(_progress.call("load_from_data", decoded_save)), "versioned save data round-trips through JSON")
	_check(not bool(_progress.call("load_from_data", {"version": 999})), "save loader rejects unknown future versions")
	var future_lesson_save: Dictionary = save_snapshot.duplicate(true)
	future_lesson_save["completed_python_lessons"] = ["lesson_01", "lesson_04"]
	_check(bool(_progress.call("load_from_data", future_lesson_save)), "save loader accepts a valid lesson ID added after an older game version")
	_check(_progress.get("completed_python_lessons").has("lesson_04"), "future lesson completion is preserved instead of invalidating the whole profile")
	_progress.call("load_from_data", save_snapshot)
	var missing_fields := {"version": 1}
	_check(not bool(_progress.call("load_from_data", missing_fields)), "save loader rejects incomplete profiles")
	var fractional_world := save_snapshot.duplicate(true)
	fractional_world["current_world"] = 0.5
	_check(not bool(_progress.call("load_from_data", fractional_world)), "save loader rejects fractional world identifiers")
	var negative_rewards := save_snapshot.duplicate(true)
	negative_rewards["stars"] = -1
	_check(not bool(_progress.call("load_from_data", negative_rewards)), "save loader rejects negative reward totals")
	var invalid_completed_world := save_snapshot.duplicate(true)
	invalid_completed_world["completed_worlds"] = [GameCatalog.WORLDS.size()]
	_check(not bool(_progress.call("load_from_data", invalid_completed_world)), "save loader rejects out-of-range completed worlds")
	var invalid_inventory := save_snapshot.duplicate(true)
	invalid_inventory["inventory"] = [""]
	_check(not bool(_progress.call("load_from_data", invalid_inventory)), "save loader rejects empty inventory identifiers")
	_progress.call("load_from_data", save_snapshot)
	var invalid_types := save_snapshot.duplicate(true)
	invalid_types["completed_worlds"] = "invalid"
	_check(not bool(_progress.call("load_from_data", invalid_types)), "save loader rejects invalid field types")
	_test_disk_save_recovery()
	var main_scene := load("res://scenes/main.tscn") as PackedScene
	_check(main_scene != null, "main scene is importable")
	if main_scene == null:
		_finish()
		return
	var app := main_scene.instantiate()
	root.add_child(app)
	await process_frame
	await physics_frame
	var player := app.get_node_or_null("Player") as PlayerController
	_check(player != null, "runtime creates a physics player")
	if player != null:
		var camera_pivot := player.get_node_or_null("CameraPivot") as Node3D
		var spring_arm := camera_pivot.get_node_or_null("SpringArm3D") as SpringArm3D if camera_pivot != null else null
		var camera := spring_arm.get_node_or_null("Camera3D") as Camera3D if spring_arm != null else null
		_check(spring_arm != null and camera != null and camera.get_parent() == spring_arm, "third-person camera is a direct child of SpringArm3D")
		_check(spring_arm != null and is_equal_approx(spring_arm.spring_length, 7.0), "third-person spring arm has the configured follow distance")
		if spring_arm != null:
			var player_is_excluded := spring_arm.remove_excluded_object(player.get_rid())
			_check(player_is_excluded, "spring arm excludes the player's own collider")
			if player_is_excluded:
				spring_arm.add_excluded_object(player.get_rid())
		_check(_has_physical_key("move_left", KEY_A) and _has_physical_key("move_left", KEY_LEFT), "desktop left movement binds A and Left Arrow")
		_check(_has_physical_key("move_right", KEY_D) and _has_physical_key("move_right", KEY_RIGHT), "desktop right movement binds D and Right Arrow")
		_check(_has_physical_key("move_forward", KEY_W) and _has_physical_key("move_forward", KEY_UP), "desktop forward movement binds W and Up Arrow")
		_check(_has_physical_key("move_back", KEY_S) and _has_physical_key("move_back", KEY_DOWN), "desktop reverse movement binds S and Down Arrow")
		_check(_has_physical_key("jump", KEY_SPACE), "desktop jump action binds Space even when the action already exists")
		_check(_has_physical_key("interact", KEY_E), "desktop interact action binds E even when the action already exists")
		var input_counts_before := _input_event_counts()
		player.call("_add_input_actions")
		player.call("_add_input_actions")
		_check(_input_event_counts() == input_counts_before, "reinitializing desktop input bindings does not create duplicates")
	var portals := app.get_node_or_null("WorldPortals")
	_check(portals != null and portals.get_child_count() == 10, "runtime creates all ten connected world portals")
	_check(app.get_node_or_null("HubNavigation") is NavigationRegion3D, "runtime creates a navigation region")
	var game_ui: Node = app.find_child("GameUI", true, false)
	_check(game_ui != null, "runtime creates the named game UI")
	if game_ui != null:
		var tutorial_snapshot: Dictionary = _progress.call("to_save_data").duplicate(true)
		var original_tutorial_save_override := String(_progress.get("save_path_override"))
		var tutorial_test_path := "user://code_realm_tutorial_ui_%d.json" % Time.get_ticks_usec()
		_progress.set("save_path_override", tutorial_test_path)
		var tutorial_profile: Dictionary = tutorial_snapshot.duplicate(true)
		tutorial_profile["tutorial_seen"] = false
		_check(bool(_progress.call("load_from_data", tutorial_profile)), "tutorial flow starts with an isolated first-run profile")
		app.call("_on_start")
		_check(bool(game_ui.call("is_tutorial_visible")), "new profile opens the tutorial before gameplay")
		var player_node: Node = app.get("player")
		_check(player_node != null and not bool(player_node.get("can_control")), "player controls remain disabled during the tutorial")
		var tutorial_continue := game_ui.find_child("TutorialContinue", true, false) as Button
		_check(tutorial_continue != null, "tutorial provides an explicit continue action")
		if tutorial_continue != null:
			tutorial_continue.pressed.emit()
		_check(bool(_progress.get("tutorial_seen")) and bool(game_ui.call("is_hud_visible")), "tutorial completion saves the first-run flag and opens the HUD")
		_check(player_node != null and bool(player_node.get("can_control")), "tutorial completion re-enables player movement")
		_check(bool(_progress.call("load_from_data", tutorial_snapshot)), "tutorial UI test restores the original shared profile")
		_progress.set("save_path_override", original_tutorial_save_override)
		for tutorial_path in [tutorial_test_path, tutorial_test_path + ".tmp", tutorial_test_path + ".bak"]:
			if FileAccess.file_exists(tutorial_path):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(tutorial_path))
		game_ui.call("show_menu")
		if player_node != null:
			player_node.call("set_enabled", false)
		var python_lab_node: Node = app.find_child("PythonLab", true, false)
		var menu_lab_button := game_ui.find_child("MenuPythonLabButton", true, false) as Button
		_check(python_lab_node != null and menu_lab_button != null, "Python Lab can be opened from the main menu")
		if python_lab_node != null and menu_lab_button != null:
			menu_lab_button.pressed.emit()
			_check(bool(python_lab_node.get("visible")) and not bool(game_ui.get("visible")), "main-menu Python Lab action opens the lab as a focused screen")
			var lab_heading := python_lab_node.find_child("PythonLabHeading", true, false) as Label
			var expected_lab_heading := "مختبر أساسيات Python" if String(_progress.get("language")) == "ar" else "Python Foundations Lab"
			_check(lab_heading != null and lab_heading.text == expected_lab_heading, "Python Lab heading follows the selected language")

			var previous_scale := float(_progress.get("text_scale"))
			var previous_contrast := bool(_progress.get("high_contrast"))
			_progress.set("text_scale", 1.25)
			_progress.set("high_contrast", true)
			python_lab_node.call("show_lab")
			_check(lab_heading != null and lab_heading.get_theme_font_size("font_size") == 35, "Python Lab honors the saved text-scale preference")
			_check(lab_heading != null and lab_heading.get_theme_color("font_color") == Color.WHITE, "Python Lab honors high-contrast text preference")
			_progress.set("text_scale", previous_scale)
			_progress.set("high_contrast", previous_contrast)
			python_lab_node.call("show_lab")
			var lab_editor := python_lab_node.find_child("PythonLabCodeEditor", true, false) as CodeEdit
			var lab_run_button := python_lab_node.find_child("PythonLabRun", true, false) as Button
			# Full Python lesson journey through the actual UI, isolated from the shared profile.
			var original_progress: Dictionary = _progress.call("to_save_data").duplicate(true)
			var original_save_override := String(_progress.get("save_path_override"))
			var lab_test_path := "user://code_realm_python_lab_ui_%d.json" % Time.get_ticks_usec()
			var clean_lab_profile: Dictionary = original_progress.duplicate(true)
			clean_lab_profile["current_world"] = 0
			clean_lab_profile["unlocked_world"] = 0
			clean_lab_profile["completed_worlds"] = []
			clean_lab_profile["completed_python_lessons"] = []
			clean_lab_profile["stars"] = 0
			clean_lab_profile["gems"] = 0
			clean_lab_profile["experience"] = 0
			clean_lab_profile["level"] = 1
			clean_lab_profile["inventory"] = []
			clean_lab_profile["starter_quest_stage"] = 0
			clean_lab_profile["language"] = "ar"
			_progress.set("save_path_override", lab_test_path)
			_check(bool(_progress.call("load_from_data", clean_lab_profile)), "Python Lab UI test starts from an isolated clean profile")
			python_lab_node.call("show_lab")
			var lesson_1_button := python_lab_node.find_child("PythonLessonButton_01", true, false) as Button
			var lesson_2_button := python_lab_node.find_child("PythonLessonButton_02", true, false) as Button
			var lesson_3_button := python_lab_node.find_child("PythonLessonButton_03", true, false) as Button
			var lesson_next_button := python_lab_node.find_child("PythonLabNextLesson", true, false) as Button
			_check(lesson_1_button != null and not lesson_1_button.disabled, "first Python lesson is available on a fresh profile")
			_check(lesson_2_button != null and lesson_2_button.disabled and lesson_3_button != null and lesson_3_button.disabled, "later Python lessons remain locked until prerequisites are completed")
			if lab_editor != null and lab_run_button != null:
				lab_editor.text = "print(\"مرحباً بالعالم!\")"
				lab_run_button.pressed.emit()
				_check(_progress.get("completed_python_lessons").has("lesson_01"), "Python Lab UI completes and saves lesson one")
				_check(int(_progress.get("experience")) == 50 and int(_progress.get("stars")) == 1 and int(_progress.get("gems")) == 5, "lesson one grants exactly +50 XP, +1 star, and +5 gems")
				var lesson_one_xp := int(_progress.get("experience"))
				lab_run_button.pressed.emit()
				_check(int(_progress.get("experience")) == lesson_one_xp, "re-running completed lesson one grants no duplicate XP")
				var lab_output: Label = python_lab_node.get("_output") as Label
				_check(lab_output != null and lab_output.text.contains("لا توجد مكافآت إضافية"), "re-running a completed lesson explains that no extra reward was granted")
			if lesson_2_button != null:
				_check(not lesson_2_button.disabled, "lesson two unlocks after lesson one completion")
				lesson_2_button.pressed.emit()
			if lab_editor != null and lab_run_button != null:
				lab_editor.text = "world = \"عالم الشفرات\"\nprint(world)"
				lab_run_button.pressed.emit()
				_check(_progress.get("completed_python_lessons").has("lesson_02"), "Python Lab UI completes lesson two after its prerequisite")
			if lesson_3_button != null:
				_check(not lesson_3_button.disabled, "lesson three unlocks after lesson two completion")
				lesson_3_button.pressed.emit()
			if lab_editor != null and lab_run_button != null:
				lab_editor.text = "print(7 + 5)"
				lab_run_button.pressed.emit()
				_check(_progress.get("completed_python_lessons").has("lesson_03"), "Python Lab UI completes lesson three")
			_check(int(_progress.get("experience")) == 150 and int(_progress.get("stars")) == 3 and int(_progress.get("gems")) == 15, "completing all three lessons grants exactly 150 XP, 3 stars, and 15 gems")
			if lesson_next_button != null:
				lesson_next_button.pressed.emit()
				var all_done_output: Label = python_lab_node.get("_output") as Label
				_check(String(python_lab_node.get("current_lesson_id")) == "lesson_03" and all_done_output != null and all_done_output.text.contains("اكتملت"), "Python Lab clearly reports completion of the full starter path")
			var reloaded_lab_progress := ProgressStoreScript.new()
			reloaded_lab_progress.set("save_path_override", lab_test_path)
			reloaded_lab_progress.call("load_game")
			_check(reloaded_lab_progress.get("completed_python_lessons").size() == 3 and int(reloaded_lab_progress.get("experience")) == 150, "all three UI-completed lessons survive a fresh profile reload")
			reloaded_lab_progress.free()
			for saved_path in [lab_test_path, lab_test_path + ".tmp", lab_test_path + ".bak"]:
				if FileAccess.file_exists(saved_path):
					DirAccess.remove_absolute(ProjectSettings.globalize_path(saved_path))
			_progress.set("save_path_override", original_save_override)
			_check(bool(_progress.call("load_from_data", original_progress)), "Python Lab UI test restores the previous shared profile")

			python_lab_node.call("close_lab")
			_check(bool(game_ui.get("visible")) and bool(game_ui.call("is_menu_visible")), "closing the menu Python Lab returns to the main menu")
		game_ui.call("refresh", 0)
		var hud_level_label := game_ui.find_child("HudLevelProgress", true, false) as Label
		var hud_xp_bar := game_ui.find_child("HudXPBar", true, false) as ProgressBar
		var hud_health := game_ui.find_child("HudHealth", true, false) as Label
		_check(hud_level_label != null and hud_level_label.text.contains(str(_progress.get("level"))), "HUD displays the current level and XP")
		_check(hud_health != null and hud_health.text.contains("3/3"), "HUD displays the current player health")
		_check(hud_xp_bar != null and is_equal_approx(hud_xp_bar.max_value, float(int(_progress.call("xp_required_for_next_level")))), "HUD XP bar uses the current level threshold")
		_check(hud_xp_bar != null and is_equal_approx(hud_xp_bar.value, float(int(_progress.call("xp_progress_in_level")))), "HUD XP bar displays current level progress")
		game_ui.call("show_reward")
		var reward_details := game_ui.find_child("RewardDetails", true, false) as Label
		_check(reward_details != null and reward_details.text.contains("300") and reward_details.text.contains("3"), "ordinary world completion reward lists XP, stars, and gems")
		var quest_stage_snapshot: Dictionary = _progress.call("to_save_data").duplicate(true)
		var original_quest_save_override := String(_progress.get("save_path_override"))
		var quest_ui_save_path := "user://code_realm_quest_ui_%d.json" % Time.get_ticks_usec()
		_progress.set("save_path_override", quest_ui_save_path)
		var active_quest_profile: Dictionary = quest_stage_snapshot.duplicate(true)
		active_quest_profile["starter_quest_stage"] = 0
		active_quest_profile["completed_worlds"] = []
		active_quest_profile["language"] = "ar"
		_check(bool(_progress.call("load_from_data", active_quest_profile)), "UI fixture can enter a fresh starter quest state")
		app.call("_open_mentor_dialogue")
		_check(int(_progress.get("starter_quest_stage")) == 1 and bool(game_ui.call("is_mentor_dialogue_visible")), "actual mentor interaction starts and displays the persisted starter quest")
		game_ui.call("refresh", 0)
		var hud_quest := game_ui.find_child("HudStarterQuest", true, false) as Label
		_check(hud_quest != null and hud_quest.text.contains("أكمل"), "HUD displays the active Logic Beacon objective")
		game_ui.call("show_mentor_dialogue", 0)
		var active_quest_objective := game_ui.find_child("MentorDialogueObjective", true, false) as Label
		_check(active_quest_objective != null and active_quest_objective.text.contains("المهمة النشطة"), "mentor dialogue displays the current quest objective")
		var completed_quest_profile: Dictionary = active_quest_profile.duplicate(true)
		completed_quest_profile["starter_quest_stage"] = 2
		completed_quest_profile["completed_worlds"] = [0]
		completed_quest_profile["experience"] = 400
		completed_quest_profile["level"] = 3
		completed_quest_profile["inventory"] = ["logic_beacon_badge"]
		_check(bool(_progress.call("load_from_data", completed_quest_profile)), "UI fixture can enter completed starter quest state")
		game_ui.call("show_reward")
		_check(reward_details != null and reward_details.text.contains("400") and (reward_details.text.contains("شارة") or reward_details.text.contains("Badge")), "starter quest result displays its bonus XP and unique badge")
		game_ui.call("show_mentor_dialogue", 0)
		_check(active_quest_objective != null and active_quest_objective.text.contains("اكتملت"), "mentor dialogue displays the completed quest state")

		# Verify the same quest states through the rebuilt English UI, not only translation files.
		var not_started_english_profile: Dictionary = quest_stage_snapshot.duplicate(true)
		not_started_english_profile["starter_quest_stage"] = 0
		not_started_english_profile["completed_worlds"] = []
		not_started_english_profile["language"] = "en"
		_check(bool(_progress.call("load_from_data", not_started_english_profile)), "English UI fixture loads a not-started quest profile")
		game_ui.call("_rebuild_for_language")
		await process_frame
		game_ui.call("refresh", 0)
		var not_started_quest_en := game_ui.get("_hud_quest") as Label
		_check(not_started_quest_en != null and not_started_quest_en.text.contains("Quest: Talk"), "English HUD renders the not-started quest state")

		var active_quest_english_profile: Dictionary = active_quest_profile.duplicate(true)
		active_quest_english_profile["starter_quest_stage"] = 1
		active_quest_english_profile["completed_worlds"] = []
		active_quest_english_profile["language"] = "en"
		_check(bool(_progress.call("load_from_data", active_quest_english_profile)), "English UI fixture loads an active quest profile")
		game_ui.call("_rebuild_for_language")
		await process_frame
		game_ui.call("refresh", 0)
		var active_quest_hud_en := game_ui.get("_hud_quest") as Label
		_check(active_quest_hud_en != null and active_quest_hud_en.text.contains("Quest: Complete"), "English HUD renders the active quest state")
		game_ui.call("show_mentor_dialogue", 0)
		var active_quest_objective_en := game_ui.get("_dialogue_objective") as Label
		_check(active_quest_objective_en != null and active_quest_objective_en.text.contains("Active quest:"), "English mentor dialogue renders the active quest objective")

		var completed_quest_english_profile: Dictionary = completed_quest_profile.duplicate(true)
		completed_quest_english_profile["language"] = "en"
		_check(bool(_progress.call("load_from_data", completed_quest_english_profile)), "English UI fixture loads a completed quest profile")
		game_ui.call("_rebuild_for_language")
		await process_frame
		game_ui.call("refresh", 0)
		var completed_quest_hud_en := game_ui.get("_hud_quest") as Label
		_check(completed_quest_hud_en != null and completed_quest_hud_en.text.contains("Quest complete"), "English HUD renders the completed quest state")
		game_ui.call("show_mentor_dialogue", 0)
		var completed_quest_objective_en := game_ui.get("_dialogue_objective") as Label
		_check(completed_quest_objective_en != null and completed_quest_objective_en.text.contains("Quest complete."), "English mentor dialogue renders the completed quest objective")
		game_ui.call("show_reward")
		var english_reward_details := game_ui.get("_reward_details") as Label
		_check(english_reward_details != null and english_reward_details.text.contains("+400 XP") and english_reward_details.text.contains("Beacon Badge"), "English quest reward displays bonus XP and the unique badge")

		_check(bool(_progress.call("load_from_data", quest_stage_snapshot)), "quest UI test restores the original shared progression")
		_progress.set("save_path_override", original_quest_save_override)
		game_ui.call("_rebuild_for_language")
		await process_frame
		for quest_path in [quest_ui_save_path, quest_ui_save_path + ".tmp", quest_ui_save_path + ".bak"]:
			if FileAccess.file_exists(quest_path):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(quest_path))
		game_ui.call("show_hud")
		game_ui.call("show_mentor_dialogue", 0)
		var dialogue_title := game_ui.find_child("MentorDialogueTitle", true, false) as Label
		var expected_mentor := "مرشد المنطق" if String(_progress.get("language")) == "ar" else "Logic Guide"
		_check(dialogue_title != null and dialogue_title.text.contains(expected_mentor), "mentor dialogue displays the localized mentor name")
		_check(bool(game_ui.call("is_mentor_dialogue_visible")), "mentor interaction opens the starter mission dialogue")
		var escape_dialogue := InputEventAction.new()
		escape_dialogue.action = "ui_cancel"
		escape_dialogue.pressed = true
		app.call("_unhandled_input", escape_dialogue)
		_check(bool(game_ui.call("is_hud_visible")), "Escape closes mentor dialogue and returns to gameplay")
		game_ui.call("show_mentor_dialogue", 0)
		var start_challenge := game_ui.find_child("MentorStartChallenge", true, false) as Button
		_check(start_challenge != null, "mentor dialogue exposes a start-challenge action")
		if start_challenge != null:
			start_challenge.pressed.emit()
			_check(bool(game_ui.call("is_lesson_visible")), "starting the mentor challenge opens the first-world lesson")

		game_ui.call("show_hud")
		var replay_snapshot: Dictionary = _progress.call("to_save_data").duplicate(true)
		var replay_profile: Dictionary = replay_snapshot.duplicate(true)
		replay_profile["current_world"] = 0
		replay_profile["unlocked_world"] = 1
		replay_profile["completed_worlds"] = [0]
		replay_profile["stars"] = 3
		replay_profile["gems"] = 3
		replay_profile["experience"] = 300
		replay_profile["level"] = 3
		replay_profile["inventory"] = ["crystal_00"]
		_check(bool(_progress.call("load_from_data", replay_profile)), "test can prepare a first-clear profile for replay")
		game_ui.call("show_lesson", 0)
		var replay_solution: Array[String] = []
		for token in GameCatalog.world(0).solution:
			replay_solution.append(String(token))
		app.call("_on_lesson_submitted", 0, replay_solution)
		_check(bool(game_ui.call("is_lesson_visible")) and not bool(game_ui.call("is_reward_visible")), "replaying a completed challenge shows feedback without a new reward screen")
		_check(int(_progress.get("experience")) == 300 and int(_progress.get("stars")) == 3 and int(_progress.get("gems")) == 3, "replaying a completed challenge grants no extra XP, stars, or gems")
		_check(bool(_progress.call("load_from_data", replay_snapshot)), "test restores the original shared progression profile")
		game_ui.call("show_hud")
		var hud_lab_button := game_ui.find_child("HudPythonLabButton", true, false) as Button
		_check(hud_lab_button != null, "Python Lab is available from the gameplay HUD")
		if python_lab_node != null and hud_lab_button != null:
			hud_lab_button.pressed.emit()
			_check(bool(python_lab_node.get("visible")) and not bool(game_ui.get("visible")), "HUD Python Lab action opens the lab")
			python_lab_node.call("close_lab")
			_check(bool(game_ui.call("is_hud_visible")), "closing the HUD Python Lab returns to gameplay")
		app.call("_pause_game")
		_check(app.get_tree().paused, "pause action freezes the game scene tree")
		_check(bool(game_ui.call("is_pause_visible")), "Escape pause flow has a dedicated pause screen")
		var pause_settings := game_ui.find_child("PauseSettings", true, false) as Button
		_check(pause_settings != null, "pause screen provides a settings action")
		if pause_settings != null:
			pause_settings.pressed.emit()
			_check(bool(game_ui.call("is_settings_visible")), "pause settings opens the settings screen")
			var original_pause_language := String(_progress.get("language"))
			_progress.set("language", "en" if original_pause_language != "en" else "ar")
			game_ui.call("_rebuild_for_language")
			await process_frame
			_check(bool(game_ui.call("is_settings_visible")) and app.get_tree().paused, "language rebuild preserves settings overlay and paused gameplay")
			var escape_settings := InputEventAction.new()
			escape_settings.action = "ui_cancel"
			escape_settings.pressed = true
			app.call("_unhandled_input", escape_settings)
			_check(bool(game_ui.call("is_pause_visible")) and app.get_tree().paused, "Escape closes settings back to the paused game after language rebuild")
			var pause_settings_after_language := game_ui.find_child("PauseSettings", true, false) as Button
			if pause_settings_after_language != null:
				pause_settings_after_language.pressed.emit()
			var settings_back := game_ui.find_child("SettingsBack", true, false) as Button
			_check(settings_back != null, "settings screen provides a back action after language rebuild")
			if settings_back != null:
				settings_back.pressed.emit()
				_check(bool(game_ui.call("is_pause_visible")), "settings back returns to pause instead of the main menu")
			_progress.set("language", original_pause_language)
			game_ui.call("_rebuild_for_language")
			await process_frame
			_check(bool(game_ui.call("is_pause_visible")) and app.get_tree().paused, "restoring the original language keeps the game paused")
		var pause_resume := game_ui.find_child("PauseResume", true, false) as Button
		_check(pause_resume != null, "pause screen provides a resume action")
		if pause_resume != null:
			pause_resume.pressed.emit()
			_check(not app.get_tree().paused, "resume action unpauses the game scene tree")
			_check(bool(game_ui.call("is_hud_visible")), "resume action restores the gameplay HUD")
	var python_lab := app.find_child("PythonLab", true, false)
	_check(python_lab != null and python_lab is CanvasLayer, "Python foundations lab is connected to the unified game UI")
	_check(app.find_child("PushableSupplyCrate", true, false) is RigidBody3D, "runtime creates a pushable physics prop")
	_check(app.find_child("RealmEnemy_01", true, false) is RealmEnemy, "runtime creates a navigation-driven enemy per world")
	var limbo_enemy := app.find_child("RealmEnemy_01", true, false) as RealmEnemy
	var enemy_bt_player := limbo_enemy.get_node_or_null("LimboAI") as BTPlayer if limbo_enemy != null else null
	_check(enemy_bt_player != null, "runtime attaches an active LimboAI BTPlayer to the enemy")
	_check(enemy_bt_player != null and enemy_bt_player.get_bt_instance() != null, "enemy LimboAI behavior tree successfully instantiates with its agent")
	var enemy_visual := app.find_child("OriginalStaticEnemyAsset", true, false)
	_check(enemy_visual != null and bool(enemy_visual.get_meta("source_asset_static", false)), "enemy source GLB remains a separate static visual")
	var enemy := app.find_child("RealmEnemy_01", true, false) as RealmEnemy
	if enemy != null and player != null:
		var health_before := player.health
		var controls_before := player.can_control
		player.set_enabled(true)
		enemy.target = player
		enemy.global_position = player.global_position + Vector3(0.45, 0.0, 0.0)
		var attack_applied: bool = enemy.try_attack_target()
		_check(attack_applied and player.health == health_before - 1, "enemy damages its assigned player target inside attack range")
		var cooldown_blocked: bool = not enemy.try_attack_target() and player.health == health_before - 1
		_check(cooldown_blocked, "enemy attack cooldown prevents an immediate duplicate hit")
		player.health = health_before
		player.health_changed.emit(player.health)
		player.set_enabled(controls_before)
		enemy.position = Vector3(6.0, 0.1, 5.8)
	_check(app.find_child("MentorNPC", true, false) is NPCNavigation, "runtime creates a navigation-driven mentor")
	var limbo_mentor := app.find_child("MentorNPC", true, false) as NPCNavigation
	var mentor_bt_player := limbo_mentor.get_node_or_null("LimboAI") as BTPlayer if limbo_mentor != null else null
	_check(mentor_bt_player != null, "runtime attaches a LimboAI wander tree to the mentor")
	_check(mentor_bt_player != null and mentor_bt_player.get_bt_instance() != null, "mentor LimboAI wander tree successfully instantiates with its agent")
	if player != null:
		var rig := player.get_node_or_null("PlayerHumanoidRig")
		_check(rig != null and rig.get_node_or_null("Skeleton3D") is Skeleton3D, "segmented source character builds a separate humanoid skeleton")
		var tree := rig.get_node_or_null("AnimationTree") as AnimationTree if rig != null else null
		_check(tree != null and tree.active, "runtime humanoid animation state machine activates")
		var player_visual := rig.get_node_or_null("AnimationPlayer") as AnimationPlayer if rig != null else null
		_check(player_visual != null and player_visual.get_animation_library("").get_animation_list().size() == 4, "rig exposes Idle, Walk, Talk, and Celebrate animation clips")
		if tree != null:
			var playback := tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
			playback.travel("Walk")
			for _frame in 10:
				await process_frame
			_check(playback.get_current_node() == "Walk", "animation state machine can enter Walk")
			playback.travel("Talk")
			for _frame in 10:
				await process_frame
			_check(playback.get_current_node() == "Talk", "animation state machine can enter Talk")
			playback.travel("Idle")
			for _frame in 10:
				await process_frame
			_check(playback.get_current_node() == "Idle", "animation state machine can return to Idle")
			playback.travel("Walk")
			for _frame in 10:
				await process_frame
			playback.travel("Celebrate")
			for _frame in 10:
				await process_frame
			_check(playback.get_current_node() == "Celebrate", "animation state machine can enter Celebrate from Walk")
			player.celebrate()
			# Headless CI runs frames as fast as possible; wait for real animation time,
			# not an arbitrary frame count that may complete before the clip finishes.
			await create_timer(1.2).timeout
			_check(playback.get_current_node() == "Idle", "non-looping celebration returns to Idle automatically")
		var summary: Dictionary = player.get_meta("rig_summary", {})
		_check(int(summary.get("mapped_meshes", 0)) > 0, "automatic rigid-part mapping attaches named player meshes")
		_check(not bool(summary.get("source_skin_weights", true)), "test records that source GLB has no skin weights")
	var mentor_face := app.find_child("FacialAnimation", true, false) as FacialAnimationController
	if mentor_face != null:
		_check(mentor_face.set_expression("happy"), "procedural facial expression uses compatible named face parts")
		_check(mentor_face.set_expression("blink"), "procedural blink runs on separate eye meshes")
		_check(not mentor_face.set_viseme("AA"), "lip sync correctly reports missing jaw geometry")
	var region := app.get_node_or_null("HubNavigation") as NavigationRegion3D
	if region != null:
		NavigationServer3D.map_force_update(region.get_navigation_map())
		var path := NavigationServer3D.map_get_path(region.get_navigation_map(), Vector3(-3, 0.1, 2), Vector3(3, 0.1, 2), true)
		_check(path.size() >= 2, "navigation mesh returns a path across the shared plaza")
	var saved_unlock := int(_progress.get("unlocked_world"))
	_progress.set("unlocked_world", GameCatalog.WORLDS.size() - 1)
	for id in GameCatalog.WORLDS.size():
		_check(bool(app.call("load_world", id)), "runtime loads world model and mentor %02d" % (id + 1))
		await process_frame
	_progress.set("unlocked_world", saved_unlock)

	# Rejected transitions must leave the active scene and world identity untouched.
	var retained_world_id := int(app.get("current_world_id"))
	var retained_world_root: Node = app.get("_world_root")
	var original_unlock_for_transition := int(_progress.get("unlocked_world"))
	_progress.set("unlocked_world", 0)
	_check(not bool(app.call("load_world", -1)), "world transition rejects a negative world id")
	_check(not bool(app.call("load_world", GameCatalog.WORLDS.size())), "world transition rejects an out-of-range world id")
	_check(not bool(app.call("load_world", GameCatalog.WORLDS.size() - 1)), "world transition rejects a locked destination")
	_check(int(app.get("current_world_id")) == retained_world_id and app.get("_world_root") == retained_world_root and is_instance_valid(retained_world_root), "rejected world transitions preserve the current playable world")
	_progress.set("unlocked_world", original_unlock_for_transition)

	var original_player := load("res://assets/models/player/player_character_v1.glb") as PackedScene
	if original_player != null:
		var original_node := original_player.instantiate()
		_check(original_node.find_children("*", "MeshInstance3D", true, false).size() > 0, "original player GLB still imports as static mesh geometry")
		_check(original_node.find_children("*", "Skeleton3D", true, false).is_empty(), "original player GLB remains unrigged and unchanged")
		original_node.free()
	var actor_paths: Array[String] = []
	for category in ["player", "mentors", "npcs"]:
		for file_name in DirAccess.get_files_at("res://assets/models/" + category):
			if String(file_name).to_lower().ends_with(".glb") and String(file_name) != "player_character_v1_standalone.glb":
				actor_paths.append("res://assets/models/" + category + "/" + String(file_name))
	actor_paths.sort()
	var actor_rigs_passed := 0
	var actor_rigs_failed := 0
	for path in actor_paths:
		var actor_scene := load(path) as PackedScene
		if actor_scene == null:
			actor_rigs_failed += 1
			continue
		var actor_source := actor_scene.instantiate() as Node3D
		if actor_source == null:
			actor_rigs_failed += 1
			continue
		var rig_result := HumanoidAutoRigger.build(actor_source)
		var rigged := rig_result.root as Node3D
		app.add_child(rigged)
		await process_frame
		var animation_tree := rigged.get_node_or_null("AnimationTree") as AnimationTree
		if int(rig_result.mapped_count) > 0 and animation_tree != null and animation_tree.active:
			actor_rigs_passed += 1
		else:
			actor_rigs_failed += 1
		rigged.queue_free()
		await process_frame
	_check(actor_paths.size() == 51, "test discovers 1 player, 10 mentors, and 40 NPC source models")
	_check(actor_rigs_failed == 0, "%d of %d supplied humanoids build separate rigid-part rigs and animation trees" % [actor_rigs_passed, actor_paths.size()])
	if app != null:
		app.queue_free()
	await process_frame
	_finish()



func _test_python_learning_foundation() -> void:
	var catalog_result: Dictionary = PythonLessonCatalog.load_paths(PYTHON_LESSON_PATHS)
	_check(bool(catalog_result.get("success", false)), "three bilingual Python foundation lessons load")
	var lessons: Dictionary = catalog_result.get("lessons", {})
	_check(lessons.size() == 3, "Python foundation catalog contains three starter lessons")
	if lessons.size() == 3:
		for lesson_id in ["lesson_01", "lesson_02", "lesson_03"]:
			var translations: Dictionary = lessons[lesson_id].get("translations", {})
			_check(translations.has("ar") and translations.has("en"), "Python lesson %s has Arabic and English content" % lesson_id)
		_check(lessons["lesson_01"].get("requires", []) == [], "Python lesson one has no prerequisite")
		_check(lessons["lesson_02"].get("requires", []) == ["lesson_01"], "Python lesson two follows lesson one")
		_check(lessons["lesson_03"].get("requires", []) == ["lesson_02"], "Python lesson three follows lesson two")
	var print_result: Dictionary = PythonLessonValidator.evaluate("print(\"Hello, World!\")", "print_string")
	_check(bool(print_result.get("success", false)) and str(print_result.get("output", "")) == "Hello, World!", "Python print-string checker returns the expected output")
	var variable_result: Dictionary = PythonLessonValidator.evaluate("world = \"Code Realm\"\nprint(world)", "variable_print")
	_check(bool(variable_result.get("success", false)) and str(variable_result.get("output", "")) == "Code Realm", "Python variable checker evaluates the assigned text")
	var addition_result: Dictionary = PythonLessonValidator.evaluate("print(7 + 5)", "integer_addition")
	_check(bool(addition_result.get("success", false)) and str(addition_result.get("output", "")) == "12", "Python integer-addition checker returns twelve")
	_check(not bool(PythonLessonValidator.evaluate("print(7 / 0)", "integer_addition").get("success", false)), "restricted Python checker rejects unsupported division")
	var arabic_error: Dictionary = PythonLessonValidator.evaluate("print(7 / 0)", "integer_addition", "ar")
	var english_error: Dictionary = PythonLessonValidator.evaluate("print(7 / 0)", "integer_addition", "en")
	_check(not String(arabic_error.get("message", "")).is_empty() and String(arabic_error.get("message", "")) != String(english_error.get("message", "")), "restricted Python validation errors are localized")
	_check(String(english_error.get("message", "")).contains("addition"), "English validation error explains the unsupported exercise operation")
	var isolated_path := "user://code_realm_python_lesson_test_%d.json" % Time.get_ticks_usec()
	var python_progress := ProgressStoreScript.new()
	python_progress.save_path_override = isolated_path
	_check(bool(python_progress.call("complete_python_lesson", "lesson_01")), "Python lesson completion saves to the shared profile")
	var awarded_stars := int(python_progress.get("stars"))
	var awarded_gems := int(python_progress.get("gems"))
	_check(bool(python_progress.call("complete_python_lesson", "lesson_01")), "repeating completed Python lesson is idempotent")
	_check(int(python_progress.get("stars")) == awarded_stars and int(python_progress.get("gems")) == awarded_gems, "Python lesson replay cannot duplicate rewards")
	var restored_python_progress := ProgressStoreScript.new()
	restored_python_progress.save_path_override = isolated_path
	restored_python_progress.call("load_game")
	var restored_lessons: Array = restored_python_progress.get("completed_python_lessons")
	_check(restored_lessons.has("lesson_01"), "Python completion survives shared-profile save reload")
	for suffix: String in ["", ".tmp", ".bak"]:
		var test_file: String = isolated_path + suffix
		if FileAccess.file_exists(test_file):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(test_file))
	python_progress.free()
	restored_python_progress.free()

func _test_player_health_lifecycle() -> void:
	var probe := PlayerControllerScript.new()
	var death_events: Array[int] = []
	probe.died.connect(func(): death_events.append(1))
	probe.take_damage(1)
	probe.take_damage(1)
	probe.take_damage(1)
	_check(int(probe.get("health")) == 0 and death_events.size() == 1, "player death is emitted exactly once when health reaches zero")
	probe.take_damage(1)
	_check(death_events.size() == 1, "additional damage cannot retrigger death while the player is defeated")
	probe.restore_health()
	_check(int(probe.get("health")) == PlayerControllerScript.MAX_HEALTH, "respawn restores the player's full health")
	probe.free()


func _test_xp_progression() -> void:
	var xp_path := "user://code_realm_xp_test_%d.json" % Time.get_ticks_usec()
	var xp_store := ProgressStoreScript.new()
	xp_store.save_path_override = xp_path
	var level_events: Array[Vector2i] = []
	xp_store.level_up.connect(func(previous_level: int, new_level: int):
		level_events.append(Vector2i(previous_level, new_level))
	)
	_check(int(xp_store.get("experience")) == 0 and int(xp_store.get("level")) == 1, "new profile starts at level one with zero XP")
	_check(bool(xp_store.complete_world(0)), "first world awards XP and persists completion")
	_check(int(xp_store.get("experience")) == 300 and int(xp_store.get("level")) == 3, "one world award can cross multiple level thresholds")
	_check(level_events.size() == 1 and level_events[0] == Vector2i(1, 3), "multi-level award emits one accurate level-up event")
	var quest_path := "user://code_realm_starter_quest_test_%d.json" % Time.get_ticks_usec()
	var quest_store := ProgressStoreScript.new()
	quest_store.save_path_override = quest_path
	_check(bool(quest_store.start_starter_quest()) and int(quest_store.get("starter_quest_stage")) == 1, "talking to the starter mentor starts and saves the Logic Beacon quest")
	_check(bool(quest_store.start_starter_quest()) and int(quest_store.get("starter_quest_stage")) == 1, "reopening the mentor dialogue does not reset the active quest")
	_check(bool(quest_store.complete_world(0)), "completing the first-world challenge completes the active quest")
	_check(int(quest_store.get("experience")) == 400 and int(quest_store.get("starter_quest_stage")) == 2, "first-world quest awards 300 challenge XP plus 100 quest XP exactly once")
	_check(quest_store.get("inventory").has("logic_beacon_badge"), "completing the Logic Beacon quest grants its unique badge")
	var quest_xp := int(quest_store.get("experience"))
	_check(bool(quest_store.complete_world(0)) and int(quest_store.get("experience")) == quest_xp, "replaying the completed world cannot duplicate the quest reward")
	var quest_reloaded := ProgressStoreScript.new()
	quest_reloaded.save_path_override = quest_path
	quest_reloaded.load_game()
	_check(int(quest_reloaded.get("starter_quest_stage")) == 2 and quest_reloaded.get("inventory").has("logic_beacon_badge"), "quest completion and unique badge survive a fresh profile reload")
	quest_reloaded.free()

	# Failed disk writes must roll back in-memory progression instead of awarding unsaved rewards.
	var failed_save_store := ProgressStoreScript.new()
	failed_save_store.save_path_override = "user://code_realm_missing_save_parent_%d/profile.json" % Time.get_ticks_usec()
	_check(not bool(failed_save_store.start_starter_quest()), "starter quest refuses to advance when its save cannot be opened")
	_check(int(failed_save_store.get("starter_quest_stage")) == 0, "failed starter quest save rolls back the active quest state")
	_check(not bool(failed_save_store.complete_world(0)), "world completion refuses rewards when its save cannot be opened")
	_check(failed_save_store.get("completed_worlds").is_empty() and int(failed_save_store.get("experience")) == 0 and int(failed_save_store.get("stars")) == 0 and int(failed_save_store.get("gems")) == 0, "failed world save rolls back completion and all rewards")
	_check(not bool(failed_save_store.complete_python_lesson("lesson_01")), "Python lesson completion refuses rewards when its save cannot be opened")
	_check(failed_save_store.get("completed_python_lessons").is_empty() and int(failed_save_store.get("experience")) == 0 and int(failed_save_store.get("stars")) == 0 and int(failed_save_store.get("gems")) == 0, "failed Python lesson save rolls back completion and all rewards")
	_check(not bool(failed_save_store.collect_item("rollback_test_item", 3)), "item collection refuses rewards when its save cannot be opened")
	_check(failed_save_store.get("inventory").is_empty() and int(failed_save_store.get("gems")) == 0, "failed item save rolls back inventory and gems")
	_check(not bool(failed_save_store.set_preference("language", "en")), "preference update refuses when its save cannot be opened")
	_check(String(failed_save_store.get("language")) == "ar", "failed preference save restores the original language")
	_check(not bool(failed_save_store.set_tutorial_seen(true)), "tutorial completion refuses when its save cannot be opened")
	_check(not bool(failed_save_store.get("tutorial_seen")), "failed tutorial save restores the unseen state")
	failed_save_store.set("unlocked_world", 1)
	_check(not bool(failed_save_store.set_current_world(1)), "current-world selection refuses when its save cannot be opened")
	_check(int(failed_save_store.get("current_world")) == 0, "failed current-world save restores the prior world")
	failed_save_store.free()

	var world_xp := int(xp_store.get("experience"))
	_check(bool(xp_store.complete_world(0)) and int(xp_store.get("experience")) == world_xp, "replaying a completed world cannot duplicate XP")
	_check(bool(xp_store.complete_python_lesson("lesson_01")), "Python completion awards its XP reward")
	_check(int(xp_store.get("experience")) == world_xp + 50, "Python lesson awards the configured XP amount")
	var lesson_xp := int(xp_store.get("experience"))
	_check(bool(xp_store.complete_python_lesson("lesson_01")) and int(xp_store.get("experience")) == lesson_xp, "replaying a completed Python lesson cannot duplicate XP")
	var restored_xp := ProgressStoreScript.new()
	restored_xp.save_path_override = xp_path
	restored_xp.load_game()
	_check(int(restored_xp.get("experience")) == lesson_xp and int(restored_xp.get("level")) == int(xp_store.get("level")), "XP and level survive saving and reloading")
	var invalid_xp: Dictionary = xp_store.call("to_save_data").duplicate(true)
	invalid_xp["experience"] = -1
	_check(not bool(xp_store.call("load_from_data", invalid_xp)), "save loader rejects negative XP")
	var inconsistent_level: Dictionary = xp_store.call("to_save_data").duplicate(true)
	inconsistent_level["level"] = int(inconsistent_level["level"]) + 1
	_check(not bool(xp_store.call("load_from_data", inconsistent_level)), "save loader rejects a level inconsistent with total XP")

	var legacy_path := "user://code_realm_v1_migration_test_%d.json" % Time.get_ticks_usec()
	var legacy_data := {
		"version": 1,
		"current_world": 1,
		"unlocked_world": 1,
		"completed_worlds": [0.0],
		"completed_python_lessons": ["lesson_01"],
		"stars": 12,
		"gems": 34,
		"inventory": ["crystal_00"],
		"language": "en",
		"text_scale": 1.1,
		"high_contrast": true,
		"sound_enabled": false,
		"tutorial_seen": true
	}
	var legacy_file := FileAccess.open(legacy_path, FileAccess.WRITE)
	_check(legacy_file != null, "legacy version-one fixture file can be created")
	if legacy_file != null:
		legacy_file.store_string(JSON.stringify(legacy_data))
		legacy_file.close()
	var migrated := ProgressStoreScript.new()
	migrated.save_path_override = legacy_path
	migrated.load_game()
	_check(int(migrated.get("experience")) == 0 and int(migrated.get("level")) == 1, "version-one save migrates to safe default XP and level")
	_check(int(migrated.get("current_world")) == 1 and int(migrated.get("stars")) == 12 and int(migrated.get("gems")) == 34, "version-one migration preserves existing progression and rewards")
	_check(String(migrated.get("language")) == "en" and bool(migrated.get("high_contrast")) and not bool(migrated.get("sound_enabled")), "version-one migration preserves user preferences")
	var migrated_file := FileAccess.open(legacy_path, FileAccess.READ)
	var migrated_data: Variant = JSON.parse_string(migrated_file.get_as_text()) if migrated_file != null else null
	if migrated_file != null:
		migrated_file.close()
	_check(migrated_data is Dictionary and int(migrated_data.get("version", 0)) == 3, "legacy primary file is upgraded to save schema version three")
	_check(int(migrated_data.get("starter_quest_stage", -1)) == 2, "legacy completed first world migrates as a completed starter quest without re-awarding XP")
	_check(FileAccess.file_exists(legacy_path + ".bak"), "version-one source is retained as a backup after migration")
	var legacy_backup := FileAccess.open(legacy_path + ".bak", FileAccess.READ)
	var legacy_backup_data: Variant = JSON.parse_string(legacy_backup.get_as_text()) if legacy_backup != null else null
	if legacy_backup != null:
		legacy_backup.close()
	_check(legacy_backup_data is Dictionary and int(legacy_backup_data.get("version", 0)) == 1, "migration backup retains the original version-one save")

	var fallback_path := "user://code_realm_v1_backup_migration_test_%d.json" % Time.get_ticks_usec()
	var broken_primary := FileAccess.open(fallback_path, FileAccess.WRITE)
	if broken_primary != null:
		broken_primary.store_string("{ broken primary")
		broken_primary.close()
	var valid_legacy_backup := FileAccess.open(fallback_path + ".bak", FileAccess.WRITE)
	if valid_legacy_backup != null:
		valid_legacy_backup.store_string(JSON.stringify(legacy_data))
		valid_legacy_backup.close()
	var fallback_store := ProgressStoreScript.new()
	fallback_store.save_path_override = fallback_path
	fallback_store.load_game()
	_check(int(fallback_store.get("current_world")) == 1 and int(fallback_store.get("stars")) == 12, "valid version-one backup restores after primary corruption")
	var fallback_primary_file := FileAccess.open(fallback_path, FileAccess.READ)
	var fallback_primary_data: Variant = JSON.parse_string(fallback_primary_file.get_as_text()) if fallback_primary_file != null else null
	if fallback_primary_file != null:
		fallback_primary_file.close()
	_check(fallback_primary_data is Dictionary and int(fallback_primary_data.get("version", 0)) == 3, "recovered backup is migrated to version three")
	var fallback_backup_file := FileAccess.open(fallback_path + ".bak", FileAccess.READ)
	var fallback_backup_data: Variant = JSON.parse_string(fallback_backup_file.get_as_text()) if fallback_backup_file != null else null
	if fallback_backup_file != null:
		fallback_backup_file.close()
	_check(fallback_backup_data is Dictionary and int(fallback_backup_data.get("version", 0)) == 1, "recovered legacy backup remains preserved after migration")
	var version_two_path := "user://code_realm_v2_migration_test_%d.json" % Time.get_ticks_usec()
	var version_two_data: Dictionary = xp_store.call("to_save_data").duplicate(true)
	version_two_data["version"] = 2
	version_two_data.erase("starter_quest_stage")
	var version_two_file := FileAccess.open(version_two_path, FileAccess.WRITE)
	if version_two_file != null:
		version_two_file.store_string(JSON.stringify(version_two_data))
		version_two_file.close()
	var migrated_v2 := ProgressStoreScript.new()
	migrated_v2.save_path_override = version_two_path
	migrated_v2.load_game()
	_check(int(migrated_v2.get("experience")) == int(version_two_data.experience) and int(migrated_v2.get("level")) == int(version_two_data.level), "version-two save migration preserves existing XP and level")
	_check(int(migrated_v2.get("starter_quest_stage")) == 2, "version-two save migration infers completed starter quest from existing world completion")
	var migrated_v2_file := FileAccess.open(version_two_path, FileAccess.READ)
	var migrated_v2_data: Variant = JSON.parse_string(migrated_v2_file.get_as_text()) if migrated_v2_file != null else null
	if migrated_v2_file != null:
		migrated_v2_file.close()
	_check(migrated_v2_data is Dictionary and int(migrated_v2_data.get("version", 0)) == 3, "version-two primary file is upgraded to version three")

	for path in [version_two_path, version_two_path + ".tmp", version_two_path + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	for path in [fallback_path, fallback_path + ".tmp", fallback_path + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	for path in [xp_path, xp_path + ".tmp", xp_path + ".bak", legacy_path, legacy_path + ".tmp", legacy_path + ".bak"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	xp_store.free()
	restored_xp.free()
	migrated.free()
	fallback_store.free()
	quest_store.free()
	migrated_v2.free()

func _test_starter_dialogue_content() -> void:
	var ui_source := FileAccess.get_file_as_string("res://scripts/game_ui.gd")
	var localization_regex := RegEx.new()
	_check(localization_regex.compile('_t\\("([^"]+)"') == OK, "UI localization reference pattern compiles")
	for language in ["ar", "en"]:
		var path := "res://localization/ui_%s.json" % language
		var file := FileAccess.open(path, FileAccess.READ)
		_check(file != null, "starter dialogue %s localization file opens" % language)
		if file == null:
			continue
		var parsed: Variant = JSON.parse_string(file.get_as_text())
		file.close()
		_check(parsed is Dictionary, "starter dialogue %s localization parses" % language)
		if not (parsed is Dictionary):
			continue
		for key in ["mentor_dialogue_start", "mentor_dialogue_later", "python_lab", "controls_hint", "lesson_output_placeholder", "mentor_interaction_hint", "crystal_collected_prefix", "locked_world_message", "world_load_failed", "world_save_failed", "lesson_progress_save_failed", "settings_save_failed", "level_up_message", "reward_details", "challenge_already_completed"]:
			_check(parsed.has(key) and parsed[key] is String and not String(parsed[key]).strip_edges().is_empty(), "V1 %s localization includes %s" % [language, key])
		for match in localization_regex.search_all(ui_source):
			var key := match.get_string(1)
			_check(parsed.has(key), "UI localization %s includes referenced key %s" % [language, key])

func _test_disk_save_recovery() -> void:
	var test_path := "user://code_realm_test_%d.json" % Time.get_ticks_usec()
	var save_test := ProgressStoreScript.new()
	save_test.save_path_override = test_path
	var restored := ProgressStoreScript.new()
	restored.save_path_override = test_path
	save_test.stars = 17
	_check(not save_test.complete_world(1), "progression cannot complete a locked world out of order")
	_check(save_test.collect_item("test_pickup", 2), "pickup reward is persisted before collection")
	var gems_after_pickup := save_test.gems
	_check(not save_test.collect_item("test_pickup", 2) and save_test.gems == gems_after_pickup, "duplicate pickup cannot grant duplicate gems")
	_check(save_test.complete_world(0), "the currently unlocked world can be completed")
	var stars_after_completion := save_test.stars
	var gems_after_completion := save_test.gems
	_check(save_test.complete_world(0) and save_test.stars == stars_after_completion and save_test.gems == gems_after_completion, "replaying a completed world cannot grant duplicate rewards")
	_check(save_test.save_game(), "isolated save writes to disk")
	var first_saved_stars := save_test.stars
	save_test.stars += 1
	_check(save_test.save_game(), "second save rotates the previous valid file to backup")
	restored.load_game()
	_check(restored.stars == first_saved_stars + 1, "fresh store instance reads the primary disk save")
	var corrupt_file := FileAccess.open(test_path, FileAccess.WRITE)
	if corrupt_file != null:
		corrupt_file.store_string("{ invalid json")
		corrupt_file.close()
	var recovered := ProgressStoreScript.new()
	recovered.save_path_override = test_path
	recovered.load_game()
	_check(recovered.stars == first_saved_stars, "corrupt primary save recovers from the last valid backup")
	for path in [test_path, test_path + ".tmp", test_path + ".bak"]:
		var absolute := ProjectSettings.globalize_path(path)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(absolute)
	save_test.free()
	restored.free()
	recovered.free()

func _has_physical_key(action: StringName, keycode: int) -> bool:
	if not InputMap.has_action(action):
		return false
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			var key_event := event as InputEventKey
			if key_event.physical_keycode == keycode or key_event.keycode == keycode:
				return true
	return false


func _input_event_counts() -> Dictionary:
	var counts := {}
	for action in ["move_left", "move_right", "move_forward", "move_back", "jump", "interact"]:
		counts[action] = InputMap.action_get_events(action).size()
	return counts


func _check(condition: bool, label: String) -> void:
	if condition:
		_passed += 1
		print("PASS | " + label)
	else:
		_failed += 1
		_errors.append(label)
		push_error("FAIL | " + label)

func _finish() -> void:
	print("TEST_RESULT | passed=%d | failed=%d" % [_passed, _failed])
	if _failed > 0:
		for error in _errors:
			print("FAILED_TEST | " + error)
		quit(1)
	else:
		quit(0)
