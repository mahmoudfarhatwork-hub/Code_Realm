extends CharacterBody3D

@export var npc_name: String = "المعلم أحمد"
@export_multiline var npc_dialogue: String = "مرحباً! أنا هنا لأعلمك البرمجة. هل أنت مستعد للبدء؟"

@onready var dialogue_ui: CanvasLayer = $DialogueUI
@onready var name_label: Label = $DialogueUI/Panel/Content/NameLabel
@onready var text_label: Label = $DialogueUI/Panel/Content/TextLabel

var is_interacting: bool = false


func _ready() -> void:
	add_to_group("npc")
	dialogue_ui.visible = false
	name_label.text = npc_name
	text_label.text = npc_dialogue


func start_interaction() -> void:
	if is_interacting:
		return
	is_interacting = true
	text_label.text = npc_dialogue
	dialogue_ui.visible = true
	GameManager.set_controls_locked(true)


func end_interaction() -> void:
	if not is_interacting:
		return
	is_interacting = false
	dialogue_ui.visible = false
	GameManager.set_controls_locked(false)


func _on_start_lesson_pressed() -> void:
	end_interaction()
	var lesson_manager := get_tree().current_scene.get_node_or_null("LessonManager")
	if lesson_manager != null:
		lesson_manager.call("start_lesson", "lesson_01")
	else:
		push_error("LessonManager node is missing from the main scene.")


func _on_close_dialogue_pressed() -> void:
	end_interaction()
