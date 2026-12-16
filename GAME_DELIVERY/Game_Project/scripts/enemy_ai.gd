extends CharacterBody3D
class_name RealmEnemy
## Simple navigation-driven encounter. The supplied enemy mesh stays a static source asset.

signal damaged_player(remaining_health: int)

@export var walk_speed := 1.25
@export var attack_distance := 1.15
@export var attack_cooldown := 1.4

var target: PlayerController
var _agent: NavigationAgent3D
var _attack_timer := 0.0

func _ready() -> void:
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.45
	shape.shape = capsule
	shape.position.y = 0.72
	add_child(shape)
	_agent = NavigationAgent3D.new()
	_agent.radius = 0.45
	_agent.path_desired_distance = 0.5
	_agent.target_desired_distance = attack_distance
	add_child(_agent)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target) or not _agent.is_inside_tree():
		return
	_attack_timer = maxf(0.0, _attack_timer - delta)
	var offset := target.global_position - global_position
	if offset.length() <= attack_distance + 0.35:
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		if _attack_timer <= 0.0 and target.health > 0:
			target.take_damage(1)
			damaged_player.emit(target.health)
			_attack_timer = attack_cooldown
		return
	_agent.target_position = target.global_position
	if _agent.is_navigation_finished():
		return
	var direction := global_position.direction_to(_agent.get_next_path_position())
	velocity.x = direction.x * walk_speed
	velocity.z = direction.z * walk_speed
	var flat_direction := Vector3(direction.x, 0.0, direction.z)
	if flat_direction.length_squared() > 0.01:
		look_at(global_position + flat_direction, Vector3.UP)
	move_and_slide()
