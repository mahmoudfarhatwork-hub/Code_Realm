extends CharacterBody3D
class_name NPCNavigation

@export var walk_speed := 1.5
@export var pause_min := 1.5
@export var pause_max := 3.5

var _agent: NavigationAgent3D
var _destination_timer := 0.0
var _home := Vector3.ZERO
var _active := false
var _animation_playback: AnimationNodeStateMachinePlayback

func _ready() -> void:
	_home = global_position
	var body_shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.6
	body_shape.shape = capsule
	body_shape.position.y = 0.8
	add_child(body_shape)
	_agent = NavigationAgent3D.new()
	_agent.path_desired_distance = 0.35
	_agent.target_desired_distance = 0.6
	_agent.radius = 0.35
	_agent.avoidance_enabled = true
	add_child(_agent)
	_agent.velocity_computed.connect(_on_safe_velocity)

func set_active(value: bool) -> void:
	_active = value
	if not value:
		velocity = Vector3.ZERO
		if _animation_playback != null:
			_animation_playback.travel("Idle")

func set_rig_animation(rig: Node) -> void:
	var tree := rig.get_node_or_null("AnimationTree") as AnimationTree
	if tree != null:
		_animation_playback = tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
		if _animation_playback != null:
			_animation_playback.start("Idle")

func _physics_process(delta: float) -> void:
	if not _active or not is_inside_tree() or not _agent.is_inside_tree():
		return
	if _agent.is_navigation_finished():
		_destination_timer -= delta
		if _destination_timer <= 0.0:
			_destination_timer = randf_range(pause_min, pause_max)
			var offset := Vector3(randf_range(-4.0, 4.0), 0.0, randf_range(-4.0, 4.0))
			_agent.target_position = _home + offset
		return
	var next_position := _agent.get_next_path_position()
	var direction := global_position.direction_to(next_position)
	velocity.x = direction.x * walk_speed
	velocity.z = direction.z * walk_speed
	if direction.length_squared() > 0.01:
		look_at(global_position + Vector3(direction.x, 0.0, direction.z), Vector3.UP)
		if _animation_playback != null:
			_animation_playback.travel("Walk")
	_agent.velocity = velocity

func _on_safe_velocity(safe_velocity: Vector3) -> void:
	velocity.x = safe_velocity.x
	velocity.z = safe_velocity.z
	move_and_slide()
