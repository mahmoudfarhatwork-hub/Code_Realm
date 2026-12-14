extends CanvasLayer

const TEXTS = preload("res://scripts/localization.gd")
const UI_THEME = preload("res://scripts/ui_theme.gd")

@onready var xp_label: Label = $TopBar/Row/XPLabel
@onready var level_label: Label = $TopBar/Row/LevelLabel
@onready var name_label: Label = $TopBar/Row/NameLabel
@onready var interact_label: Label = $InteractLabel
@onready var level_up_message: Label = $LevelUpMessage

var _level_message_token: int = 0
var _progress_bar: ProgressBar
var _save_indicator: Label

func _ready() -> void:
	GameManager.xp_changed.connect(_on_xp_changed)
	GameManager.level_changed.connect(_on_level_changed)
	GameManager.player_name_changed.connect(_on_name_changed)
	GameManager.settings_changed.connect(_on_settings_changed)
	update_display()
	interact_label.visible = false
	level_up_message.visible = false
	_progress_bar = ProgressBar.new()
	_progress_bar.custom_minimum_size = Vector2(150, 10)
	_progress_bar.show_percentage = false
	_progress_bar.max_value = 100
	$TopBar/Row.add_child(_progress_bar)
	_save_indicator = Label.new()
	_save_indicator.text = "●"
	$TopBar/Row.add_child(_save_indicator)
	interact_label.add_theme_font_size_override("font_size", 20)
	_on_settings_changed(GameManager.settings)

func update_display() -> void:
	var language := str(GameManager.settings.get("language", "ar"))
	xp_label.text = "⭐ %s: %d" % [TEXTS.text("xp", language), GameManager.player_xp]
	level_label.text = "🏆 %s: %d" % [TEXTS.text("level", language), GameManager.player_level]
	name_label.text = "👤 %s" % (GameManager.player_name if not GameManager.player_name.is_empty() else TEXTS.text("name", language))
	if _progress_bar != null:
		_progress_bar.value = float(GameManager.player_xp % 100)

func _on_xp_changed(_new_xp: int) -> void:
	update_display()

func _on_level_changed(new_level: int) -> void:
	update_display()
	_level_message_token += 1
	var this_token := _level_message_token
	var language := str(GameManager.settings.get("language", "ar"))
	level_up_message.text = ("🎉 Level up! %d" if language == "en" else "🎉 وصلت للمستوى %d!") % new_level
	level_up_message.visible = true
	await get_tree().create_timer(2.5).timeout
	if this_token == _level_message_token:
		level_up_message.visible = false

func _on_name_changed(_new_name: String) -> void:
	update_display()

func set_interact_prompt(visible: bool, message: String) -> void:
	interact_label.text = message
	interact_label.visible = visible

func set_save_indicator(success: bool) -> void:
	if _save_indicator != null:
		_save_indicator.text = "●"
		_save_indicator.modulate = Color("#49c995") if success else Color("#e36b78")
		_save_indicator.tooltip_text = "Progress saved" if success else "Save failed"

func _on_settings_changed(_settings: Dictionary) -> void:
	var language := str(GameManager.settings.get("language", "ar"))
	var mode := str(GameManager.settings.get("theme", "dark"))
	TEXTS.apply_direction($TopBar, language)
	TEXTS.apply_direction(interact_label, language)
	TEXTS.apply_direction(level_up_message, language)
	UI_THEME.apply($TopBar, mode)
	UI_THEME.apply(interact_label, mode)
	UI_THEME.apply(level_up_message, mode)
	update_display()
