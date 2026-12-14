extends CanvasLayer

@onready var xp_label: Label = $TopBar/Row/XPLabel
@onready var level_label: Label = $TopBar/Row/LevelLabel
@onready var name_label: Label = $TopBar/Row/NameLabel
@onready var interact_label: Label = $InteractLabel
@onready var level_up_message: Label = $LevelUpMessage

var _level_message_token: int = 0


func _ready() -> void:
	GameManager.xp_changed.connect(_on_xp_changed)
	GameManager.level_up.connect(_on_level_up)
	update_display()
	interact_label.visible = false
	level_up_message.visible = false


func update_display() -> void:
	xp_label.text = "⭐ XP: %d" % GameManager.player_xp
	level_label.text = "🏆 المستوى: %d" % GameManager.player_level
	name_label.text = "👤 %s" % GameManager.player_name


func _on_xp_changed(new_xp: int) -> void:
	xp_label.text = "⭐ XP: %d" % new_xp


func _on_level_up(new_level: int) -> void:
	level_label.text = "🏆 المستوى: %d" % new_level
	_level_message_token += 1
	var this_token := _level_message_token
	level_up_message.text = "🎉 وصلت للمستوى %d!" % new_level
	level_up_message.visible = true
	await get_tree().create_timer(2.5).timeout
	if this_token == _level_message_token:
		level_up_message.visible = false


func show_interact_prompt(prompt_text: String) -> void:
	interact_label.text = prompt_text
	interact_label.visible = true


func hide_interact_prompt() -> void:
	interact_label.visible = false
