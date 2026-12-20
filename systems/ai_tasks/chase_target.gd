@tool
extends BTAction
## Uses Godot NavigationAgent3D for pathfinding while LimboAI controls the chase decision.

var _last_target_position := Vector3.ZERO
var _has_target_position := false


func _tick(delta: float) -> Status:
	var actor := agent as CharacterBody3D
	if actor == null or not is_instance_valid(agent):
		return FAILURE
	var target := agent.get("target") as Node3D
	var navigation := agent.get("_agent") as NavigationAgent3D
	if not is_instance_valid(target) or navigation == null:
		return FAILURE
	if target is PlayerController and ((target as PlayerController).health <= 0 or not (target as PlayerController).can_control):
		return FAILURE

	var attack_distance := maxf(0.0, float(agent.get("attack_distance")) + 0.35)
	var offset := target.global_position - actor.global_position
	offset.y = 0.0
	if offset.length_squared() <= attack_distance * attack_distance:
		_apply_gravity(actor, delta)
		_stop_horizontal(actor, delta)
		actor.move_and_slide()
		return SUCCESS

	if not _has_target_position or _last_target_position.distance_squared_to(target.global_position) >= 0.25:
		navigation.target_position = target.global_position
		_last_target_position = target.global_position
		_has_target_position = true

	_apply_gravity(actor, delta)
	if navigation.is_navigation_finished():
		_stop_horizontal(actor, delta)
		actor.move_and_slide()
		return RUNNING

	var direction := actor.global_position.direction_to(navigation.get_next_path_position())
	direction.y = 0.0
	if direction.length_squared() > 0.001:
		direction = direction.normalized()
		var walk_speed := maxf(0.0, float(agent.get("walk_speed")))
		actor.velocity.x = direction.x * walk_speed
		actor.velocity.z = direction.z * walk_speed
		actor.look_at(actor.global_position + direction, Vector3.UP)
	else:
		_stop_horizontal(actor, delta)
	actor.move_and_slide()
	return RUNNING


func _apply_gravity(actor: CharacterBody3D, delta: float) -> void:
	if not actor.is_on_floor():
		actor.velocity += actor.get_gravity() * delta
	elif actor.velocity.y < 0.0:
		actor.velocity.y = 0.0


func _stop_horizontal(actor: CharacterBody3D, delta: float) -> void:
	var deceleration := maxf(1.0, float(agent.get("walk_speed")) * 8.0) * delta
	actor.velocity.x = move_toward(actor.velocity.x, 0.0, deceleration)
	actor.velocity.z = move_toward(actor.velocity.z, 0.0, deceleration)
