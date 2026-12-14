extends CharacterBody3D

@export var speed: float = 5.0
@export var acceleration: float = 18.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.002

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))

@onready var camera: Camera3D = $Camera3D
@onready var interaction_ray: RayCast3D = $Camera3D/RayCast3D


func _ready() -> void:
	add_to_group("player")
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _unhandled_input(event: InputEvent) -> void:
	if GameManager.controls_locked:
		return

	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clampf(camera.rotation.x, -PI / 2.0, PI / 2.0)

	if event.is_action_pressed("ui_cancel"):
		var next_mode := Input.MOUSE_MODE_VISIBLE if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
		Input.set_mouse_mode(next_mode)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	if GameManager.controls_locked:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
		move_and_slide()
		return

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	var target_x := direction.x * speed
	var target_z := direction.z * speed
	velocity.x = move_toward(velocity.x, target_x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target_z, acceleration * delta)
	move_and_slide()

	_update_interaction_prompt()
	if Input.is_action_just_pressed("interact"):
		_try_interact()


func _get_target_npc() -> Node:
	if not interaction_ray.is_colliding():
		return null

	var collider: Object = interaction_ray.get_collider()
	if collider is Node and (collider as Node).is_in_group("npc"):
		return collider as Node
	return null


func _update_interaction_prompt() -> void:
	var current_scene := get_tree().current_scene
	if current_scene == null:
		return
	var hud := current_scene.get_node_or_null("HUD")
	if hud == null:
		return

	if _get_target_npc() != null:
		hud.call("show_interact_prompt", "اضغط E للتحدث مع المعلم")
	else:
		hud.call("hide_interact_prompt")


func _try_interact() -> void:
	var target := _get_target_npc()
	if target != null and target.has_method("start_interaction"):
		target.call("start_interaction")
