extends Node

const LESSON_PATHS: Array[String] = ["res://data/lessons/lesson_01.json"]

@onready var lesson_ui: CanvasLayer = $LessonUI
@onready var title_label: Label = $LessonUI/Panel/Margin/VBox/TitleLabel
@onready var content_label: Label = $LessonUI/Panel/Margin/VBox/ContentLabel
@onready var code_edit: CodeEdit = $LessonUI/Panel/Margin/VBox/CodeEdit
@onready var output_label: Label = $LessonUI/Panel/Margin/VBox/OutputLabel
@onready var hint_label: Label = $LessonUI/Panel/Margin/VBox/HintLabel
@onready var complete_button: Button = $LessonUI/Panel/Margin/VBox/Buttons/CompleteButton

var current_lesson: Dictionary = {}
var current_lesson_id: String = ""
var lessons: Dictionary = {}


func _ready() -> void:
	load_lessons()
	lesson_ui.visible = false
	$LessonUI/Panel/Margin/VBox/Buttons/RunButton.pressed.connect(run_code)
	$LessonUI/Panel/Margin/VBox/Buttons/HintButton.pressed.connect(show_hint)
	complete_button.pressed.connect(complete_lesson)
	$LessonUI/Panel/Margin/VBox/Buttons/CloseButton.pressed.connect(close_lesson)


func load_lessons() -> void:
	lessons.clear()
	for file_path: String in LESSON_PATHS:
		if not FileAccess.file_exists(file_path):
			push_error("Lesson file is missing: %s" % file_path)
			continue

		var file := FileAccess.open(file_path, FileAccess.READ)
		if file == null:
			push_error("Could not open lesson file: %s" % file_path)
			continue

		var parsed: Variant = JSON.parse_string(file.get_as_text())
		file.close()
		if typeof(parsed) != TYPE_DICTIONARY:
			push_error("Lesson JSON must contain an object: %s" % file_path)
			continue

		var lesson_data: Dictionary = parsed
		if not _is_valid_lesson(lesson_data):
			push_error("Lesson file has missing or invalid required fields: %s" % file_path)
			continue

		lessons[lesson_data["id"]] = lesson_data


func _is_valid_lesson(data: Dictionary) -> bool:
	for key: String in ["id", "title", "content", "initial_code", "expected_output", "hint"]:
		if not data.has(key) or not (data[key] is String):
			return false
	if data["id"].strip_edges().is_empty():
		return false
	if data.has("xp_reward") and not (data["xp_reward"] is int or data["xp_reward"] is float):
		return false
	return true


func start_lesson(lesson_id: String) -> void:
	if not lessons.has(lesson_id):
		push_warning("Unknown lesson ID: %s" % lesson_id)
		return

	current_lesson = lessons[lesson_id]
	current_lesson_id = lesson_id
	title_label.text = current_lesson["title"]
	content_label.text = current_lesson["content"]
	code_edit.text = current_lesson["initial_code"]
	output_label.text = ""
	hint_label.text = ""
	complete_button.visible = false
	lesson_ui.visible = true
	GameManager.set_controls_locked(true)


func run_code() -> void:
	if current_lesson.is_empty():
		return

	var evaluation := _evaluate_single_print(code_edit.text)
	if not evaluation["success"]:
		output_label.text = evaluation["message"]
		complete_button.visible = false
		return

	var actual_output: String = evaluation["output"]
	output_label.text = "الناتج: %s" % actual_output
	if actual_output == current_lesson["expected_output"]:
		var reward := int(current_lesson.get("xp_reward", 50))
		var newly_completed: bool = GameManager.complete_lesson(current_lesson_id, reward)
		if newly_completed:
			output_label.text += "\n\n✅ إجابة صحيحة! حصلت على %d XP." % reward
		else:
			output_label.text += "\n\n✅ إجابة صحيحة. سبق إكمال هذا الدرس ولن تتكرر المكافأة."
		complete_button.visible = true
	else:
		output_label.text += "\n\n❌ الناتج غير مطابق. راجع النص وعلامات التنصيص."
		complete_button.visible = false


func _evaluate_single_print(source_code: String) -> Dictionary:
	var meaningful_lines: Array[String] = []
	for raw_line: String in source_code.split("\n"):
		var trimmed := raw_line.strip_edges()
		if trimmed.is_empty() or trimmed.begins_with("#"):
			continue
		meaningful_lines.append(trimmed)

	if meaningful_lines.size() != 1:
		return {"success": false, "message": "في هذا الدرس اكتب تعليمة print واحدة فقط."}

	var statement := meaningful_lines[0]
	if not statement.begins_with("print(") or not statement.ends_with(")"):
		return {"success": false, "message": "الصيغة المطلوبة: print(\"النص\") أو print('النص')."}

	var argument := statement.substr(6, statement.length() - 7).strip_edges()
	if argument.length() < 2:
		return {"success": false, "message": "ضع النص بين علامتي تنصيص داخل print()."}

	var quote := argument.substr(0, 1)
	if quote != "\"" and quote != "'":
		return {"success": false, "message": "يجب أن يبدأ النص بعلامة تنصيص مفردة أو مزدوجة."}
	if argument.substr(argument.length() - 1, 1) != quote:
		return {"success": false, "message": "علامتا التنصيص غير متطابقتين."}

	var output := argument.substr(1, argument.length() - 2)
	if output.contains(quote) or output.contains("\\"):
		return {"success": false, "message": "هذا النموذج الأولي يدعم النصوص البسيطة فقط دون escape sequences."}

	return {"success": true, "output": output, "message": ""}


func show_hint() -> void:
	if not current_lesson.is_empty():
		hint_label.text = "💡 تلميح: " + current_lesson.get("hint", "")


func complete_lesson() -> void:
	close_lesson()


func close_lesson() -> void:
	lesson_ui.visible = false
	current_lesson.clear()
	current_lesson_id = ""
	GameManager.set_controls_locked(false)
