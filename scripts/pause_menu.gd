extends CanvasLayer
## Pause layer remains interactive while the SceneTree is paused.

signal main_menu_requested

const TEXTS = preload("res://scripts/localization.gd")
const UI_THEME = preload("res://scripts/ui_theme.gd")
const SETTINGS_PANEL = preload("res://scripts/settings_panel.gd")

var _panel: PanelContainer
var _title: Label
var _resume: Button
var _settings: Button
var _main_menu: Button

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false
	GameManager.settings_changed.connect(_refresh)

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		close()
		get_viewport().set_input_as_handled()

func _build() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.01, 0.02, 0.07, 0.82)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(440, 0)
	center.add_child(_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	_panel.add_child(column)

	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 30)
	column.add_child(_title)
	_resume = Button.new()
	_resume.pressed.connect(close)
	column.add_child(_resume)
	_settings = Button.new()
	_settings.pressed.connect(_open_settings)
	column.add_child(_settings)
	_main_menu = Button.new()
	_main_menu.pressed.connect(_go_to_menu)
	column.add_child(_main_menu)
	_refresh()

func _refresh(_settings_data: Dictionary = {}) -> void:
	if _title == null:
		return
	var language := str(GameManager.settings.get("language", "ar"))
	TEXTS.apply_direction(_panel, language)
	_title.text = TEXTS.text("pause", language)
	_resume.text = TEXTS.text("resume", language)
	_settings.text = TEXTS.text("settings", language)
	_main_menu.text = TEXTS.text("main_menu", language)
	UI_THEME.apply(_panel, str(GameManager.settings.get("theme", "dark")))

func open() -> void:
	if visible:
		return
	visible = true
	GameManager.acquire_control_lock("pause")
	get_tree().paused = true

func close() -> void:
	get_tree().paused = false
	visible = false
	GameManager.release_control_lock("pause")

func _open_settings() -> void:
	var settings_view := SETTINGS_PANEL.new()
	settings_view.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(settings_view)

func _go_to_menu() -> void:
	get_tree().paused = false
	visible = false
	GameManager.release_control_lock("pause")
	main_menu_requested.emit()
