extends CharacterBody3D

signal pause_requested
signal interaction_prompt_changed(visible: bool, message: String)

@export var speed: float = 5.2
@export var acceleration: float = 18.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.002

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var _prompt_visible := false

@onready var camera: Camera3D = $Camera3D
@onready var interaction_ray: RayCast3D = $Camera3D/RayCast3D

func _ready() -> void:
	add_to_group("player")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not GameManager.controls_locked:
		pause_requested.emit()
		get_viewport().set_input_as_handled()
		return
	if GameManager.controls_locked:
		return
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		var sensitivity := float(GameManager.settings.get("mouse_sensitivity", mouse_sensitivity))
		rotate_y(-event.relative.x * sensitivity)
		camera.rotate_x(-event.relative.y * sensitivity)
		camera.rotation.x = clampf(camera.rotation.x, -PI / 2.0, PI / 2.0)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	if GameManager.controls_locked:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
		move_and_slide()
		_set_prompt(false)
		return

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	velocity.x = move_toward(velocity.x, direction.x * speed, acceleration * delta)
	velocity.z = move_toward(velocity.z, direction.z * speed, acceleration * delta)
	move_and_slide()

	var target := _get_target_npc()
	_set_prompt(target != null)
	if target != null and Input.is_action_just_pressed("interact"):
		target.call("start_interaction")

func _get_target_npc() -> Node:
	if not interaction_ray.is_colliding():
		return null
	var collider: Object = interaction_ray.get_collider()
	if collider is Node and (collider as Node).is_in_group("npc"):
		return collider as Node
	return null

func _set_prompt(visible: bool) -> void:
	if visible == _prompt_visible:
		return
	_prompt_visible = visible
	var language := str(GameManager.settings.get("language", "ar"))
	var message := "Press E to talk to the mentor" if language == "en" else "اضغط E للتحدث مع المعلم"
	interaction_prompt_changed.emit(visible, message)
