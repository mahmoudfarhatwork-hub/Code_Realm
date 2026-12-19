extends CharacterBody3D
class_name NPCNavigation
## LimboAI chooses wander/idle behavior; NavigationAgent3D handles path queries.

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
var _limbo_player: BTPlayer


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
