extends CharacterBody3D
class_name RealmEnemy
## LimboAI controls combat when available; native navigation remains as a fallback.

signal damaged_player(remaining_health: int)

const _LimboAIFactoryScript = preload("res://systems/limbo_ai_factory.gd")

@export var walk_speed := 1.25
@export var attack_distance := 1.15
@export var attack_cooldown := 1.4

var target: PlayerController
var _agent: NavigationAgent3D
var _attack_timer := 0.0
var _limbo_player: Node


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

	_limbo_player = _LimboAIFactoryScript.attach_player(self, _LimboAIFactoryScript.make_enemy_tree())
	set_physics_process(_limbo_player == null)


func _process(delta: float) -> void:
	_attack_timer = maxf(0.0, _attack_timer - delta)


func _physics_process(delta: float) -> void:
	if _limbo_player != null:
		return
	if not is_on_floor():
		velocity += get_gravity() * delta
	elif velocity.y < 0.0:
		velocity.y = 0.0
	if not is_instance_valid(target) or not target.is_inside_tree() or target.health <= 0 or not target.can_control:
		_stop_horizontal(delta)
		move_and_slide()
		return

	var offset := target.global_position - global_position
	offset.y = 0.0
	var range_limit := attack_distance + 0.35
	if offset.length_squared() <= range_limit * range_limit:
		_stop_horizontal(delta)
		move_and_slide()
		try_attack_target()
		return

	_agent.target_position = target.global_position
	if _agent.is_navigation_finished():
		_stop_horizontal(delta)
	else:
		var direction := global_position.direction_to(_agent.get_next_path_position())
		direction.y = 0.0
		if direction.length_squared() > 0.001:
			direction = direction.normalized()
			velocity.x = direction.x * walk_speed
			velocity.z = direction.z * walk_speed
			look_at(global_position + direction, Vector3.UP)
		else:
			_stop_horizontal(delta)
	move_and_slide()


func _stop_horizontal(delta: float) -> void:
	var deceleration := maxf(1.0, walk_speed * 8.0) * delta
	velocity.x = move_toward(velocity.x, 0.0, deceleration)
	velocity.z = move_toward(velocity.z, 0.0, deceleration)


func try_attack_target() -> bool:
	if not is_instance_valid(target) or not target.is_inside_tree():
		return false
	if target.health <= 0 or not target.can_control or _attack_timer > 0.0:
		return false
	var offset := target.global_position - global_position
	offset.y = 0.0
	if offset.length_squared() > (attack_distance + 0.35) * (attack_distance + 0.35):
		return false
	target.take_damage(1)
	damaged_player.emit(target.health)
	_attack_timer = maxf(0.1, attack_cooldown)
	return true
