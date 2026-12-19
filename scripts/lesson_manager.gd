extends Node

const LESSON_PATHS: Array[String] = [
	"res://data/lessons/lesson_01.json",
	"res://data/lessons/lesson_02.json",
	"res://data/lessons/lesson_03.json"
]
const LESSON_ORDER: Array[String] = ["lesson_01", "lesson_02", "lesson_03"]
const CATALOG = preload("res://scripts/lesson_catalog.gd")
const VALIDATOR = preload("res://scripts/lesson_validator.gd")
const TEXTS = preload("res://scripts/localization.gd")
const UI_THEME = preload("res://scripts/ui_theme.gd")

@onready var lesson_ui: CanvasLayer = $LessonUI
@onready var panel: PanelContainer = $LessonUI/Panel
@onready var title_label: Label = $LessonUI/Panel/Margin/VBox/TitleLabel
@onready var content_label: Label = $LessonUI/Panel/Margin/VBox/ContentLabel
@onready var code_edit: CodeEdit = $LessonUI/Panel/Margin/VBox/CodeEdit
@onready var output_label: Label = $LessonUI/Panel/Margin/VBox/OutputLabel
@onready var hint_label: Label = $LessonUI/Panel/Margin/VBox/HintLabel
@onready var run_button: Button = $LessonUI/Panel/Margin/VBox/Buttons/RunButton
@onready var hint_button: Button = $LessonUI/Panel/Margin/VBox/Buttons/HintButton
@onready var close_button: Button = $LessonUI/Panel/Margin/VBox/Buttons/CloseButton

var current_lesson: Dictionary = {}
var current_lesson_id: String = ""
var lessons: Dictionary = {}
var _result_overlay: Control
var _result_title: Label
var _result_message: Label
var _result_button: Button

func _ready() -> void:
	var catalog_result: Dictionary = CATALOG.load_paths(LESSON_PATHS)
	lessons = catalog_result.get("lessons", {})
	if not catalog_result.get("success", false):
		for error_message in catalog_result.get("errors", []):
			push_error(str(error_message))
	lesson_ui.visible = false
	run_button.pressed.connect(run_code)
	hint_button.pressed.connect(show_hint)
	close_button.pressed.connect(close_lesson)
	_build_result_overlay()
	_refresh_labels()

func _build_result_overlay() -> void:
	_result_overlay = Control.new()
	_result_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_result_overlay.visible = false
	_result_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	lesson_ui.add_child(_result_overlay)
	var shade := ColorRect.new()
	shade.color = Color(0.01, 0.03, 0.08, 0.82)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_result_overlay.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_result_overlay.add_child(center)
	var result_panel := PanelContainer.new()
	result_panel.custom_minimum_size = Vector2(440, 0)
	center.add_child(result_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	result_panel.add_child(column)
	_result_title = Label.new()
	_result_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_title.add_theme_font_size_override("font_size", 30)
	column.add_child(_result_title)
	_result_message = Label.new()
	_result_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_result_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_result_message)
	_result_button = Button.new()
	_result_button.pressed.connect(close_lesson)
	column.add_child(_result_button)

func _refresh_labels() -> void:
	var language := str(GameManager.settings.get("language", "ar"))
	TEXTS.apply_direction(panel, language)
	UI_THEME.apply(panel, str(GameManager.settings.get("theme", "dark")))
	run_button.text = TEXTS.text("run", language)
	hint_button.text = TEXTS.text("hint", language)
	close_button.text = TEXTS.text("close", language)
	code_edit.text_direction = Control.TEXT_DIRECTION_LTR
	code_edit.layout_direction = Control.LAYOUT_DIRECTION_LTR

func _localized(field: String, fallback: String = "") -> String:
	var language := str(GameManager.settings.get("language", "ar"))
	var translations: Dictionary = current_lesson.get("translations", {})
	var localized: Dictionary = translations.get(language, {})
	return str(localized.get(field, current_lesson.get(field, fallback)))

func _next_available_lesson_id() -> String:
	for lesson_id in LESSON_ORDER:
		if GameManager.completed_lessons.has(lesson_id) or not lessons.has(lesson_id):
			continue
		var requires: Array = lessons[lesson_id].get("requires", [])
		var requirements_met := true
		for required_id in requires:
			if not GameManager.completed_lessons.has(str(required_id)):
				requirements_met = false
				break
		if requirements_met:
			return lesson_id
	return ""

func _all_lessons_completed() -> bool:
	for lesson_id in LESSON_ORDER:
		if not GameManager.completed_lessons.has(lesson_id):
			return false
	return true

func start_lesson(requested_id: String) -> void:
	var lesson_id := _next_available_lesson_id() if requested_id == "next" else requested_id
	if lesson_id.is_empty():
		current_lesson.clear()
		current_lesson_id = ""
		lesson_ui.visible = true
		_refresh_labels()
		GameManager.acquire_control_lock("lesson")
		var language := str(GameManager.settings.get("language", "ar"))
		var message_key := "path_complete" if _all_lessons_completed() else "lesson_unavailable"
		_show_result(TEXTS.text("success" if _all_lessons_completed() else "wrong", language), TEXTS.text(message_key, language))
		return
	if not lessons.has(lesson_id):
		push_warning("Unknown lesson ID: %s" % lesson_id)
		return
	current_lesson = lessons[lesson_id]
	current_lesson_id = lesson_id
	for required_id in current_lesson.get("requires", []):
		if not GameManager.completed_lessons.has(str(required_id)):
			push_warning("Lesson prerequisite is incomplete: %s" % required_id)
			return
	title_label.text = _localized("title")
	content_label.text = _localized("content")
	code_edit.text = _localized("initial_code")
	output_label.text = ""
	hint_label.text = ""
	_result_overlay.visible = false
	lesson_ui.visible = true
	_refresh_labels()
	GameManager.acquire_control_lock("lesson")

func run_code() -> void:
	if current_lesson.is_empty():
		return
	var exercise_type := str(current_lesson.get("exercise_type", ""))
	var evaluation: Dictionary = VALIDATOR.evaluate(code_edit.text, exercise_type)
	var language := str(GameManager.settings.get("language", "ar"))
	if not evaluation.get("success", false):
		var message := str(evaluation.get("message", ""))
		if language == "en":
			message = "Check the required format and try again."
		output_label.text = message
		_show_result(TEXTS.text("wrong", language), message)
		return
	var actual_output := str(evaluation.get("output", ""))
	output_label.text = "%s: %s" % [TEXTS.text("output", language), actual_output]
	var expected_output := _localized("expected_output")
	if actual_output != expected_output:
		var retry_message := TEXTS.text("try_again", language)
		output_label.text += "\n" + retry_message
		_show_result(TEXTS.text("wrong", language), retry_message)
		return
	if GameManager.completed_lessons.has(current_lesson_id):
		_show_result(TEXTS.text("success", language), TEXTS.text("completed", language))
		return
	var completion: Dictionary = GameManager.complete_lesson(current_lesson_id, int(current_lesson.get("xp_reward", 50)))
	if not completion.get("completed", false):
		var failure_message := TEXTS.text("save_error", language) if not completion.get("saved", true) else TEXTS.text("completed", language)
		_show_result(TEXTS.text("wrong", language), failure_message)
		return
	var reward_message := TEXTS.text("reward", language) % int(completion.get("reward", 0))
	if _all_lessons_completed():
		reward_message += "\n" + TEXTS.text("path_complete", language)
	_show_result(TEXTS.text("success", language), reward_message)

func _show_result(title: String, message: String) -> void:
	_result_title.text = title
	_result_message.text = message
	_result_button.text = TEXTS.text("continue", str(GameManager.settings.get("language", "ar")))
	UI_THEME.apply(_result_overlay, str(GameManager.settings.get("theme", "dark")))
	TEXTS.apply_direction(_result_overlay, str(GameManager.settings.get("language", "ar")))
	_result_overlay.visible = true

func show_hint() -> void:
	if current_lesson.is_empty():
		return
	hint_label.text = "💡 " + _localized("hint")

func close_lesson() -> void:
	lesson_ui.visible = false
	_result_overlay.visible = false
	current_lesson.clear()
	current_lesson_id = ""
	GameManager.release_control_lock("lesson")
