extends CharacterBody3D
class_name NPCNavigation
## LimboAI drives wandering when installed; native navigation is the fallback.

const _LimboAIFactoryScript = preload("res://systems/limbo_ai_factory.gd")

@export var walk_speed := 1.5
@export var pause_min := 1.5
@export var pause_max := 3.5

var _agent: NavigationAgent3D
var _destination_timer := 0.0
var _home := Vector3.ZERO
var _active := false
var _has_destination := false
var _wander_target := Vector3.ZERO
var _animation_playback: AnimationNodeStateMachinePlayback
var _limbo_player: Node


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
	add_child(_agent)

	_limbo_player = _LimboAIFactoryScript.attach_player(self, _LimboAIFactoryScript.make_npc_tree())
	set_physics_process(_limbo_player == null)


func _physics_process(delta: float) -> void:
	if _limbo_player != null:
		return
	if not is_on_floor():
		velocity += get_gravity() * delta
	elif velocity.y < 0.0:
		velocity.y = 0.0
	if not _active:
		_stop_and_idle(delta)
		return
	if _destination_timer > 0.0:
		_destination_timer = maxf(0.0, _destination_timer - delta)
		_stop_and_idle(delta)
		return
	if not _has_destination:
		_wander_target = _home + Vector3(randf_range(-4.0, 4.0), 0.0, randf_range(-4.0, 4.0))
		_agent.target_position = _wander_target
		_has_destination = true
		move_and_slide()
		return
	var to_destination := _wander_target - global_position
	to_destination.y = 0.0
	if to_destination.length_squared() <= 0.55 * 0.55 or _agent.is_navigation_finished():
		_has_destination = false
		_destination_timer = randf_range(maxf(0.2, pause_min), maxf(maxf(0.2, pause_min), pause_max))
		_stop_and_idle(delta)
		return
	var direction := global_position.direction_to(_agent.get_next_path_position())
	direction.y = 0.0
	if direction.length_squared() > 0.001:
		direction = direction.normalized()
		velocity.x = direction.x * walk_speed
		velocity.z = direction.z * walk_speed
		look_at(global_position + direction, Vector3.UP)
		set_ai_animation("Walk")
	move_and_slide()


func _stop_and_idle(delta: float) -> void:
	var deceleration := maxf(1.0, walk_speed * 8.0) * delta
	velocity.x = move_toward(velocity.x, 0.0, deceleration)
	velocity.z = move_toward(velocity.z, 0.0, deceleration)
	move_and_slide()
	set_ai_animation("Idle")


func set_active(value: bool) -> void:
	_active = value
	if not value:
		_has_destination = false
		velocity.x = 0.0
		velocity.z = 0.0
		set_ai_animation("Idle")


func set_rig_animation(rig: Node) -> void:
	var tree := rig.get_node_or_null("AnimationTree") as AnimationTree
	if tree != null:
		_animation_playback = tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
		if _animation_playback != null:
			_animation_playback.start("Idle")


func set_ai_animation(state: String) -> void:
	if _animation_playback != null:
		_animation_playback.travel(state)
