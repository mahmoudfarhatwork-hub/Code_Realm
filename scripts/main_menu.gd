extends Control

const TEXTS = preload("res://scripts/localization.gd")
const UI_THEME = preload("res://scripts/ui_theme.gd")
const SETTINGS_PANEL = preload("res://scripts/settings_panel.gd")

var _name_input: LineEdit
var _start_button: Button
var _settings_button: Button
var _achievements_button: Button
var _quit_button: Button
var _title: Label
var _tagline: Label
var _notice: Label
var _achievements_panel: PanelContainer
var _achievements_text: Label

func _ready() -> void:
	GameManager.set_gameplay_active(false)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_build()
	_refresh()
	GameManager.settings_changed.connect(_refresh)
	GameManager.lesson_completed.connect(_on_progress_changed)
	GameManager.level_changed.connect(_on_progress_changed)

func _build() -> void:
	var background := TextureRect.new()
	background.texture = load("res://assets/backgrounds/academy_home.svg")
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.035, 0.09, 0.48)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(510, 0)
	center.add_child(card)
	UI_THEME.apply(card, str(GameManager.settings.get("theme", "dark")))
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 13)
	card.add_child(column)
	var logo := TextureRect.new()
	logo.texture = load("res://assets/branding/code_realm_logo.svg")
	logo.custom_minimum_size = Vector2(210, 210)
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	column.add_child(logo)
	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 34)
	column.add_child(_title)
	_tagline = Label.new()
	_tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_tagline)
	_name_input = LineEdit.new()
	_name_input.max_length = 40
	_name_input.alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_name_input)
	_start_button = Button.new()
	_start_button.custom_minimum_size = Vector2(0, 54)
	_start_button.pressed.connect(_start_game)
	column.add_child(_start_button)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	column.add_child(row)
	_settings_button = Button.new()
	_settings_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_settings_button.pressed.connect(_open_settings)
	row.add_child(_settings_button)
	_achievements_button = Button.new()
	_achievements_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_achievements_button.pressed.connect(_toggle_achievements)
	row.add_child(_achievements_button)
	_achievements_panel = PanelContainer.new()
	_achievements_panel.visible = false
	column.add_child(_achievements_panel)
	_achievements_text = Label.new()
	_achievements_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_achievements_panel.add_child(_achievements_text)
	_notice = Label.new()
	_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_notice)
	_quit_button = Button.new()
	_quit_button.pressed.connect(_quit_game)
	column.add_child(_quit_button)

func _refresh(_settings_data: Dictionary = {}) -> void:
	if _title == null:
		return
	var language := str(GameManager.settings.get("language", "ar"))
	TEXTS.apply_direction(self, language)
	UI_THEME.apply(self, str(GameManager.settings.get("theme", "dark")))
	_title.text = TEXTS.text("title", language)
	_tagline.text = TEXTS.text("tagline", language)
	_name_input.placeholder_text = TEXTS.text("name", language)
	if _name_input.text.is_empty():
		_name_input.text = GameManager.player_name
	_start_button.text = TEXTS.text("continue" if GameManager.has_progress() else "start", language)
	_settings_button.text = TEXTS.text("settings", language)
	_achievements_button.text = TEXTS.text("achievements", language)
	_quit_button.text = TEXTS.text("quit", language)
	_update_achievements()
	if _notice.text.is_empty():
		_notice.text = "Learn • Build • Explore" if language == "en" else "تعلّم • ابنِ • استكشف"

func _update_achievements() -> void:
	var language := str(GameManager.settings.get("language", "ar"))
	var lines: Array[String] = []
	var achievement_ids := ["lesson_01", "lesson_02", "lesson_03"]
	var labels := ["achievement_01", "achievement_02", "achievement_03"]
	for index in range(achievement_ids.size()):
		var completed := GameManager.completed_lessons.has(achievement_ids[index])
		var mark := "🏅" if completed else "🔒"
		lines.append("%s %s" % [mark, TEXTS.text(labels[index], language)])
	_achievements_text.text = "\n".join(lines)
	_achievements_text.text += "\n⭐ %s: %d" % [TEXTS.text("level", language), GameManager.player_level]
	_achievements_text.text += "\n📘 %s: %d / 3" % [TEXTS.text("progress", language), GameManager.completed_lessons.size()]
	UI_THEME.apply(_achievements_panel, str(GameManager.settings.get("theme", "dark")))

func _start_game() -> void:
	var name := _name_input.text.strip_edges()
	if name.is_empty():
		name = "Code Explorer" if GameManager.settings.get("language", "ar") == "en" else "مستكشف الأكواد"
	if not GameManager.set_player_name(name):
		_notice.text = TEXTS.text("save_error", str(GameManager.settings.get("language", "ar")))
		return
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _open_settings() -> void:
	var settings_view := SETTINGS_PANEL.new()
	add_child(settings_view)

func _toggle_achievements() -> void:
	_achievements_panel.visible = not _achievements_panel.visible
	_update_achievements()

func _on_progress_changed(_value: Variant = null) -> void:
	_refresh()

func _quit_game() -> void:
	get_tree().quit()
