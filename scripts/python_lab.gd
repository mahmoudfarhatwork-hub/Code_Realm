extends CanvasLayer
class_name PythonLab

signal closed

const LessonCatalog = preload("res://scripts/lesson_catalog.gd")
const LessonValidator = preload("res://scripts/lesson_validator.gd")
const LESSON_PATHS: Array[String] = [
	"res://data/lessons/lesson_01.json",
	"res://data/lessons/lesson_02.json",
	"res://data/lessons/lesson_03.json"
]
const LESSON_ORDER: Array[String] = ["lesson_01", "lesson_02", "lesson_03"]

var lessons: Dictionary = {}
var current_lesson_id := ""
var current_lesson: Dictionary = {}
var _root: Control
var _heading: Label
var _close_button: Button
var _title: Label
var _intro: Label
var _editor_label: Label
var _editor: CodeEdit
var _run_button: Button
var _hint_button: Button
var _next_button: Button
var _note: Label
var _output: Label
var _hint: Label
var _lesson_buttons: Array[Button] = []

func _ready() -> void:
	layer = 10
	var catalog_result := LessonCatalog.load_paths(LESSON_PATHS)
	lessons = catalog_result.get("lessons", {})
	if not bool(catalog_result.get("success", false)):
		for error_message in catalog_result.get("errors", []):
			push_error(str(error_message))
	_build_ui()
	visible = false

func _build_ui() -> void:
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.025, 0.05, 0.96)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(1080, 720)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("#10243d")
	panel_style.border_color = Color("#29b9e6")
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(14)
	panel_style.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	panel.add_child(column)

	var header := HBoxContainer.new()
	column.add_child(header)
	_heading = Label.new()
	_heading.name = "PythonLabHeading"
	_heading.add_theme_font_size_override("font_size", 28)
	_heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_heading)
	_close_button = Button.new()
	_close_button.name = "PythonLabClose"
	_close_button.pressed.connect(close_lab)
	header.add_child(_close_button)

	var lesson_row := HBoxContainer.new()
	lesson_row.add_theme_constant_override("separation", 8)
	column.add_child(lesson_row)
	for index in LESSON_ORDER.size():
		var lesson_id := LESSON_ORDER[index]
		var button := Button.new()
		button.name = "PythonLessonButton_%02d" % (index + 1)
		button.custom_minimum_size = Vector2(140, 42)
		button.pressed.connect(_select_lesson.bind(lesson_id))
		lesson_row.add_child(button)
		_lesson_buttons.append(button)

	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 23)
	column.add_child(_title)

	_intro = Label.new()
	_intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_intro.custom_minimum_size.y = 58
	column.add_child(_intro)

	_editor_label = Label.new()
	_editor_label.name = "PythonLabEditorLabel"
	column.add_child(_editor_label)

	_editor = CodeEdit.new()
	_editor.name = "PythonLabCodeEditor"
	_editor.custom_minimum_size = Vector2(0, 300)
	_editor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_editor.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_editor.gutters_draw_line_numbers = true
	_editor.text_direction = Control.TEXT_DIRECTION_LTR
	_editor.layout_direction = Control.LAYOUT_DIRECTION_LTR
	_editor.add_theme_font_size_override("font_size", 18)
	var highlighter := CodeHighlighter.new()
	for keyword in ["print", "if", "else", "for", "while", "def", "return", "class", "True", "False", "None"]:
		highlighter.add_keyword_color(keyword, Color("#65c8ff"))
	highlighter.add_color_region("\"", "\"", Color("#a6df8f"), false)
	highlighter.add_color_region("'", "'", Color("#a6df8f"), false)
	_editor.syntax_highlighter = highlighter
	column.add_child(_editor)

	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 10)
	column.add_child(controls)
	_run_button = Button.new()
	_run_button.name = "PythonLabRun"
	_run_button.custom_minimum_size = Vector2(180, 44)
	_run_button.pressed.connect(_run_exercise)
	controls.add_child(_run_button)
	_hint_button = Button.new()
	_hint_button.name = "PythonLabHint"
	_hint_button.custom_minimum_size = Vector2(130, 44)
	_hint_button.pressed.connect(_show_hint)
	controls.add_child(_hint_button)
	_next_button = Button.new()
	_next_button.name = "PythonLabNextLesson"
	_next_button.custom_minimum_size = Vector2(200, 44)
	_next_button.pressed.connect(_open_next_lesson)
	controls.add_child(_next_button)

	_hint = Label.new()
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_hint)
	_output = Label.new()
	_output.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_output.custom_minimum_size.y = 52
	_output.add_theme_color_override("font_color", Color("#f4d27c"))
	column.add_child(_output)

	_note = Label.new()
	_note.name = "PythonLabRuntimeNotice"
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.add_theme_color_override("font_color", Color("#9fb5d1"))
	column.add_child(_note)

	_apply_language()

func show_lab() -> void:
	visible = true
	_apply_language()
	var next_id := _next_available_lesson_id()
	if next_id.is_empty():
		next_id = LESSON_ORDER[0]
	_select_lesson(next_id)

func close_lab() -> void:
	if not visible:
		return
	visible = false
	closed.emit()

func _apply_language() -> void:
	if _root == null:
		return
	var is_arabic := ProgressStore.language == "ar"
	_root.layout_direction = Control.LAYOUT_DIRECTION_RTL if is_arabic else Control.LAYOUT_DIRECTION_LTR
	_editor.layout_direction = Control.LAYOUT_DIRECTION_LTR
	_editor.text_direction = Control.TEXT_DIRECTION_LTR
	_heading.text = "مختبر أساسيات Python" if is_arabic else "Python Foundations Lab"
	_close_button.text = "إغلاق" if is_arabic else "Close"
	_editor_label.text = "محرر الكود (اتجاه الكتابة من اليسار إلى اليمين)" if is_arabic else "Code editor (left-to-right)"
	_run_button.text = "تحقق من التمرين" if is_arabic else "Check exercise"
	_hint_button.text = "تلميح" if is_arabic else "Hint"
	_next_button.text = "الدرس التالي" if is_arabic else "Next lesson"
	_note.text = "هذه التدريبات تستخدم مدققًا محدودًا؛ لا تشغّل مفسر Python حقيقيًا ولا تنفذ أي كود عام. المفسر والطرفية وبيئة المشاريع الحقيقية مرحلة منفصلة." if is_arabic else "These exercises use a restricted checker; they do not run a real Python interpreter or execute arbitrary code. The full interpreter, terminal, and project environment are a separate milestone."
	_refresh_lesson_buttons()
	_apply_accessibility()

func _apply_accessibility() -> void:
	var scale := clampf(float(ProgressStore.text_scale), 0.85, 1.6)
	var controls: Array = [
		[_heading, 28], [_close_button, 16], [_title, 23], [_intro, 16],
		[_editor_label, 16], [_editor, 18], [_run_button, 16],
		[_hint_button, 16], [_next_button, 16], [_hint, 16],
		[_output, 16], [_note, 15]
	]
	for entry in controls:
		var control: Control = entry[0]
		control.add_theme_font_size_override("font_size", roundi(float(entry[1]) * scale))
	for button in _lesson_buttons:
		button.add_theme_font_size_override("font_size", roundi(16.0 * scale))
	var label_color := Color.WHITE if ProgressStore.high_contrast else Color("#eaf1ff")
	for label in [_heading, _title, _intro, _editor_label, _hint]:
		label.add_theme_color_override("font_color", label_color)
	_note.add_theme_color_override("font_color", Color.WHITE if ProgressStore.high_contrast else Color("#9fb5d1"))
	_output.add_theme_color_override("font_color", Color("#fff2a8") if ProgressStore.high_contrast else Color("#f4d27c"))
	_editor.layout_direction = Control.LAYOUT_DIRECTION_LTR
	_editor.text_direction = Control.TEXT_DIRECTION_LTR

func _can_open_lesson(lesson_id: String) -> bool:
	if ProgressStore.completed_python_lessons.has(lesson_id):
		return true
	var definition: Dictionary = lessons.get(lesson_id, {})
	for required_id in definition.get("requires", []):
		if not ProgressStore.completed_python_lessons.has(String(required_id)):
			return false
	return not definition.is_empty()

func _next_available_lesson_id() -> String:
	for lesson_id in LESSON_ORDER:
		if not ProgressStore.completed_python_lessons.has(lesson_id) and _can_open_lesson(lesson_id):
			return lesson_id
	return ""

func _select_lesson(lesson_id: String) -> void:
	if not lessons.has(lesson_id) or not _can_open_lesson(lesson_id):
		return
	current_lesson_id = lesson_id
	current_lesson = lessons[lesson_id]
	var translations: Dictionary = current_lesson.get("translations", {})
	var localized: Dictionary = translations.get(ProgressStore.language, translations.get("en", {}))
	_title.text = "%s — %s" % [String(localized.get("title", current_lesson.get("title", lesson_id))), lesson_id]
	_intro.text = String(localized.get("content", current_lesson.get("content", "")))
	_editor.text = String(localized.get("initial_code", current_lesson.get("initial_code", "")))
	_output.text = ""
	_hint.text = ""
	_refresh_lesson_buttons()

func _refresh_lesson_buttons() -> void:
	var is_arabic := ProgressStore.language == "ar"
	for index in _lesson_buttons.size():
		var lesson_id := LESSON_ORDER[index]
		var completed := ProgressStore.completed_python_lessons.has(lesson_id)
		_lesson_buttons[index].disabled = not _can_open_lesson(lesson_id)
		var state := " ✓" if completed else ""
		var lesson_label := "الدرس %d%s" % [index + 1, state] if is_arabic else "Lesson %d%s" % [index + 1, state]
		_lesson_buttons[index].text = lesson_label

func _run_exercise() -> void:
	if current_lesson.is_empty():
		return
	var exercise_type := String(current_lesson.get("exercise_type", ""))
	var evaluation: Dictionary = LessonValidator.evaluate(_editor.text, exercise_type, ProgressStore.language)
	var is_arabic := ProgressStore.language == "ar"
	if not bool(evaluation.get("success", false)):
		_output.text = String(evaluation.get("message", "لم يجتز التمرين." if is_arabic else "The exercise did not pass."))
		return
	var translations: Dictionary = current_lesson.get("translations", {})
	var localized: Dictionary = translations.get(ProgressStore.language, translations.get("en", {}))
	var expected_output := String(localized.get("expected_output", current_lesson.get("expected_output", "")))
	var actual_output := String(evaluation.get("output", ""))
	if actual_output != expected_output:
		_output.text = ("المتوقع: %s\nالناتج: %s" if is_arabic else "Expected: %s\nActual: %s") % [expected_output, actual_output]
		return
	var already_completed := ProgressStore.completed_python_lessons.has(current_lesson_id)
	if not ProgressStore.complete_python_lesson(current_lesson_id):
		_output.text = "اجتازت الإجابة التحقق، لكن تعذر حفظ التقدم." if is_arabic else "The answer passed, but progress could not be saved."
		return
	if already_completed:
		_output.text = "✓ إجابة صحيحة. هذا الدرس مكتمل بالفعل؛ لا توجد مكافآت إضافية." if is_arabic else "✓ Correct. This lesson is already complete; no additional rewards were granted."
	else:
		_output.text = "✓ إجابة صحيحة. تم حفظ التقدم: +50 XP، +1 نجمة، +5 جواهر." if is_arabic else "✓ Correct. Progress saved: +50 XP, +1 star, +5 gems."
	_refresh_lesson_buttons()

func _show_hint() -> void:
	if current_lesson.is_empty():
		return
	var translations: Dictionary = current_lesson.get("translations", {})
	var localized: Dictionary = translations.get(ProgressStore.language, translations.get("en", {}))
	_hint.text = "💡 " + String(localized.get("hint", current_lesson.get("hint", "")))

func _open_next_lesson() -> void:
	var next_id := _next_available_lesson_id()
	if next_id.is_empty():
		_output.text = "اكتملت كل تدريبات أساسيات Python." if ProgressStore.language == "ar" else "All Python foundation exercises are complete."
		return
	_select_lesson(next_id)
