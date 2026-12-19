extends CharacterBody3D

signal lesson_requested(lesson_id: String)

const TEXTS = preload("res://scripts/localization.gd")
const UI_THEME = preload("res://scripts/ui_theme.gd")
const TOTAL_LESSONS := 3

@export var npc_name: String = "المعلم أحمد"
@export_multiline var npc_dialogue: String = "مرحباً! أنا دليلك في أكاديمية الشفرات. ابدأ بأول تحدٍ لتتعرف إلى عالم البرمجة."

@onready var dialogue_ui: CanvasLayer = $DialogueUI
@onready var dialogue_panel: PanelContainer = $DialogueUI/Panel
@onready var name_label: Label = $DialogueUI/Panel/Content/NameLabel
@onready var text_label: Label = $DialogueUI/Panel/Content/TextLabel
@onready var start_lesson_button: Button = $DialogueUI/Panel/Content/Buttons/StartLessonButton
@onready var close_button: Button = $DialogueUI/Panel/Content/Buttons/CloseButton

var is_interacting: bool = false

func _ready() -> void:
	add_to_group("npc")
	dialogue_ui.visible = false
	GameManager.settings_changed.connect(_on_settings_changed)
	GameManager.lesson_completed.connect(_on_lesson_completed)
	_refresh_dialogue()

func _refresh_dialogue() -> void:
	var language := str(GameManager.settings.get("language", "ar"))
	var completed_count := GameManager.completed_lessons.size()
	name_label.text = "Mentor Ahmed" if language == "en" else npc_name
	if language == "en":
		text_label.text = "Welcome to the Code Academy. You have completed %d of %d challenges. Continue your training!" % [completed_count, TOTAL_LESSONS]
		start_lesson_button.text = "Continue training" if completed_count < TOTAL_LESSONS else "Review completed path"
	else:
		text_label.text = "مرحباً بك في أكاديمية الشفرات. أنجزت %d من %d تحديات. واصل تدريبك!" % [completed_count, TOTAL_LESSONS]
		start_lesson_button.text = "تابع التدريب 📚" if completed_count < TOTAL_LESSONS else "مراجعة المسار المكتمل"
	close_button.text = "Close" if language == "en" else "إغلاق"
	TEXTS.apply_direction(dialogue_panel, language)
	UI_THEME.apply(dialogue_panel, str(GameManager.settings.get("theme", "dark")))

func _on_settings_changed(_settings: Dictionary) -> void:
	_refresh_dialogue()

func _on_lesson_completed(_lesson_id: String) -> void:
	_refresh_dialogue()

func start_interaction() -> void:
	if is_interacting:
		return
	is_interacting = true
	_refresh_dialogue()
	dialogue_ui.visible = true
	GameManager.acquire_control_lock("dialogue")

func end_interaction() -> void:
	if not is_interacting:
		return
	is_interacting = false
	dialogue_ui.visible = false
	GameManager.release_control_lock("dialogue")

func _on_start_lesson_pressed() -> void:
	lesson_requested.emit("next")
	end_interaction()

func _on_close_dialogue_pressed() -> void:
	end_interaction()
