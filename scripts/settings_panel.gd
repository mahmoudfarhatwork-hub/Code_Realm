extends Control
signal closed

const TEXTS = preload("res://scripts/localization.gd")
const UI_THEME = preload("res://scripts/ui_theme.gd")

var _language_button: Button
var _theme_button: Button
var _master_slider: HSlider
var _sensitivity_slider: HSlider
var _title: Label
var _close_button: Button
var _is_refreshing := false

func _ready() -> void:
	_build()
	GameManager.settings_changed.connect(_on_settings_changed)
	_refresh()

func _build() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	var shade := ColorRect.new()
	shade.color = Color(0.01, 0.03, 0.08, 0.78)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(520, 0)
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 18)
	panel.add_child(column)
	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 28)
	column.add_child(_title)
	_language_button = Button.new()
	_language_button.pressed.connect(_toggle_language)
	column.add_child(_language_button)
	_theme_button = Button.new()
	_theme_button.pressed.connect(_toggle_theme)
	column.add_child(_theme_button)
	_master_slider = HSlider.new()
	_master_slider.min_value = 0.0
	_master_slider.max_value = 1.0
	_master_slider.step = 0.05
	_master_slider.value_changed.connect(_on_master_changed)
	column.add_child(_labelled_slider("master_volume", _master_slider))
	_sensitivity_slider = HSlider.new()
	_sensitivity_slider.min_value = 0.0005
	_sensitivity_slider.max_value = 0.006
	_sensitivity_slider.step = 0.0001
	_sensitivity_slider.value_changed.connect(_on_sensitivity_changed)
	column.add_child(_labelled_slider("mouse_sensitivity", _sensitivity_slider))
	_close_button = Button.new()
	_close_button.pressed.connect(_on_close)
	column.add_child(_close_button)
	apply_theme()

func _labelled_slider(key: String, slider: HSlider) -> Control:
	var box := VBoxContainer.new()
	var label := Label.new()
	label.name = key
	label.text = TEXTS.text(key, str(GameManager.settings.get("language", "ar")))
	box.add_child(label)
	box.add_child(slider)
	return box

func _refresh() -> void:
	if not is_node_ready() or _title == null:
		return
	_is_refreshing = true
	var language := str(GameManager.settings.get("language", "ar"))
	var theme_mode := str(GameManager.settings.get("theme", "dark"))
	TEXTS.apply_direction(self, language)
	_title.text = TEXTS.text("settings", language)
	_language_button.text = "%s: %s" % [TEXTS.text("language", language), "English" if language == "ar" else "العربية"]
	_theme_button.text = "%s: %s" % [TEXTS.text("theme", language), TEXTS.text(theme_mode, language)]
	_master_slider.value = float(GameManager.settings.get("master_volume", 0.8))
	_sensitivity_slider.value = float(GameManager.settings.get("mouse_sensitivity", 0.002))
	_close_button.text = TEXTS.text("back", language)
	for key in ["master_volume", "mouse_sensitivity"]:
		var label := find_child(key, true, false) as Label
		if label != null:
			label.text = TEXTS.text(key, language)
	apply_theme()
	_is_refreshing = false

func apply_theme() -> void:
	UI_THEME.apply(self, str(GameManager.settings.get("theme", "dark")))

func _on_settings_changed(_settings: Dictionary) -> void:
	_refresh()

func _toggle_language() -> void:
	var next_language := "en" if GameManager.settings.get("language", "ar") == "ar" else "ar"
	GameManager.update_settings({"language": next_language})

func _toggle_theme() -> void:
	var next_theme := "light" if GameManager.settings.get("theme", "dark") == "dark" else "dark"
	GameManager.update_settings({"theme": next_theme})

func _on_master_changed(value: float) -> void:
	if not _is_refreshing:
		GameManager.update_settings({"master_volume": value})

func _on_sensitivity_changed(value: float) -> void:
	if not _is_refreshing:
		GameManager.update_settings({"mouse_sensitivity": value})

func _on_close() -> void:
	closed.emit()
	queue_free()
