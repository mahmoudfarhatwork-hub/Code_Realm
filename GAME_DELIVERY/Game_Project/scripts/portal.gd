extends Area3D
class_name RealmPortal

signal entered(world_id: int)

@export var world_id := 0
var _near_player := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _unhandled_input(event: InputEvent) -> void:
	if _near_player and event.is_action_pressed("interact"):
		entered.emit(world_id)
		get_viewport().set_input_as_handled()

func _on_body_entered(body: Node3D) -> void:
	if body is PlayerController:
		_near_player = true

func _on_body_exited(body: Node3D) -> void:
	if body is PlayerController:
		_near_player = false
