extends CharacterBody3D
class_name PlayerController

signal moved(is_moving: bool)
signal interacted
signal jumped
signal health_changed(health: int)
signal died

const SPEED := 5.2
const JUMP_VELOCITY := 5.4
const MAX_HEALTH := 3
var health := MAX_HEALTH

var can_control := false
var _was_moving := false
var _animation_tree: AnimationTree
var _animation_player: AnimationPlayer
var _animation_playback: AnimationNodeStateMachinePlayback
var _camera_pivot: Node3D

func _ready() -> void:
	name = "Player"
	_add_collision()
	_add_visual()
	_add_camera()
	_add_input_actions()

func _input(event: InputEvent) -> void:
	if not can_control or _camera_pivot == null:
		return
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		var motion := event as InputEventMouseMotion
		_camera_pivot.rotation.y -= motion.screen_relative.x * 0.004
		_camera_pivot.rotation.x = clampf(
			_camera_pivot.rotation.x - motion.screen_relative.y * 0.004,
			deg_to_rad(-35.0),
			deg_to_rad(45.0)
		)

func _physics_process(delta: float) -> void:
	if not can_control:
		velocity.x = move_toward(velocity.x, 0.0, SPEED * 7.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, SPEED * 7.0 * delta)
		move_and_slide()
		return
	if not is_on_floor():
		velocity += get_gravity() * delta
	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Vector3(input_vector.x, 0.0, input_vector.y)
	if _camera_pivot != null:
		direction = direction.rotated(Vector3.UP, _camera_pivot.global_rotation.y)
	if direction.length_squared() > 1.0:
		direction = direction.normalized()
	velocity.x = direction.x * SPEED
	velocity.z = direction.z * SPEED
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		jumped.emit()
	if direction.length_squared() > 0.001:
		look_at(global_position + direction, Vector3.UP)
	move_and_slide()
	var moving := direction.length_squared() > 0.001
	if moving != _was_moving:
		_was_moving = moving
		moved.emit(moving)
		_travel_animation("Walk" if moving else "Idle")

func set_enabled(enabled: bool) -> void:
	can_control = enabled and health > 0
	if not enabled:
		velocity.x = 0.0
		velocity.z = 0.0
		_travel_animation("Idle")

func set_talking(active: bool) -> void:
	_travel_animation("Talk" if active else ("Walk" if _was_moving else "Idle"))

func celebrate() -> void:
	_travel_animation("Celebrate")

func _on_animation_finished(animation_name: StringName) -> void:
	if animation_name == "Celebrate":
		_travel_animation("Walk" if _was_moving else "Idle")

func take_damage(amount: int = 1) -> void:
	if health <= 0 or amount <= 0:
		return
	health = maxi(0, health - amount)
	health_changed.emit(health)
	if health == 0:
		set_enabled(false)
		died.emit()


func restore_health() -> void:
	if health == MAX_HEALTH:
		return
	health = MAX_HEALTH
	health_changed.emit(health)

func camera_target() -> Node3D:
	return _camera_pivot

func _travel_animation(state: String) -> void:
	if _animation_playback != null:
		_animation_playback.travel(state)

func _add_collision() -> void:
	var shape_node := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.34
	shape.height = 1.75
	shape_node.shape = shape
	shape_node.position.y = 0.88
	add_child(shape_node)

func _add_visual() -> void:
	var avatar_path := "res://assets/models/player/player_character_v1.glb"
	if not ResourceLoader.exists(avatar_path):
		avatar_path = "res://assets/models/player/player_character_v1_standalone.glb"
	var packed := load(avatar_path) as PackedScene
	if packed == null:
		push_error("Player avatar did not import as a PackedScene: " + avatar_path)
		return
	var imported := packed.instantiate() as Node3D
	if imported == null:
		push_error("Player GLB root is not Node3D: " + avatar_path)
		return
	# The source GLB is authored Z-up; convert to Godot's Y-up before building the rig.
	imported.rotation.x = -PI * 0.5
	var result := HumanoidAutoRigger.build(imported)
	var rig := result.root as Node3D
	rig.name = "PlayerHumanoidRig"
	rig.scale = Vector3.ONE * 0.78
	rig.position.y = 0.02
	add_child(rig)
	_animation_tree = rig.get_node_or_null("AnimationTree") as AnimationTree
	_animation_player = rig.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if _animation_tree != null:
		_animation_playback = _animation_tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
		_animation_playback.start("Idle")
	if _animation_player != null:
		_animation_player.animation_finished.connect(_on_animation_finished)
	set_meta("rig_summary", {"method": "rigid-part bone attachments", "source_skin_weights": false, "mapped_meshes": result.mapped_count, "unmapped_meshes": result.unmapped_count, "animation_states": ["Idle", "Walk", "Talk", "Celebrate"]})

func _add_camera() -> void:
	_camera_pivot = Node3D.new()
	_camera_pivot.name = "CameraPivot"
	_camera_pivot.position = Vector3(0, 2.1, 0)
	add_child(_camera_pivot)
	var spring := SpringArm3D.new()
	spring.name = "SpringArm3D"
	spring.spring_length = 7.0
	spring.margin = 0.2
	spring.position.z = 0.2
	_camera_pivot.add_child(spring)
	var camera := Camera3D.new()
	camera.name = "Camera3D"
	# SpringArm3D positions its direct children at the spring endpoint.
	camera.position = Vector3.ZERO
	camera.rotation_degrees.x = -12.0
	spring.add_child(camera)
	# Prevent the spring shape from colliding with the player's own body.
	spring.add_excluded_object(get_rid())
	camera.current = true

func _add_input_actions() -> void:
	var map := {
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"move_forward": [KEY_W, KEY_UP],
		"move_back": [KEY_S, KEY_DOWN],
		"jump": [KEY_SPACE],
		"interact": [KEY_E]
	}
	for action in map:
		for keycode in map[action]:
			_ensure_physical_key(StringName(action), int(keycode))


func _ensure_physical_key(action: StringName, keycode: int) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for existing in InputMap.action_get_events(action):
		if existing is InputEventKey:
			var key_event := existing as InputEventKey
			if key_event.physical_keycode == keycode or key_event.keycode == keycode:
				return
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	InputMap.action_add_event(action, event)
