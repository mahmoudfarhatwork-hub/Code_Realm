extends Control

@onready var name_input: LineEdit = $CenterContainer/VBoxContainer/NameInput
@onready var start_button: Button = $CenterContainer/VBoxContainer/StartButton
@onready var quit_button: Button = $CenterContainer/VBoxContainer/QuitButton
@onready var title_label: Label = $CenterContainer/VBoxContainer/TitleLabel
@onready var version_label: Label = $CenterContainer/VBoxContainer/VersionLabel


func _ready() -> void:
	title_label.text = "Code Realm"
	version_label.text = "V1 — النواة الأساسية"
	name_input.text = GameManager.player_name
	start_button.pressed.connect(_on_start_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _on_start_button_pressed() -> void:
	GameManager.player_name = name_input.text.strip_edges()
	if GameManager.player_name.is_empty():
		GameManager.player_name = "بطل البرمجة"
	GameManager.save_game()
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _on_quit_button_pressed() -> void:
	get_tree().quit()
