@tool
extends BTAction
## Patrols around the NPC's spawn point using its NavigationAgent3D.

var _path_wait_frames := 0


func _enter() -> void:
	_path_wait_frames = 0


func _tick(delta: float) -> Status:
	var actor := agent as CharacterBody3D
	if not is_instance_valid(agent) or actor == null:
		return FAILURE
	var navigation := agent.get("_agent") as NavigationAgent3D
	if navigation == null:
		return FAILURE

	if not bool(agent.get("_active")):
		_stop_and_idle(actor, delta)
		return RUNNING

	var pause_timer := maxf(0.0, float(agent.get("_destination_timer")))
	if pause_timer > 0.0:
		agent.set("_destination_timer", maxf(0.0, pause_timer - delta))
		_stop_and_idle(actor, delta)
		return RUNNING

	if not bool(agent.get("_has_destination")):
		var home: Vector3 = agent.get("_home")
		var offset := Vector3(randf_range(-4.0, 4.0), 0.0, randf_range(-4.0, 4.0))
		var destination := home + offset
		agent.set("_wander_target", destination)
		agent.set("_has_destination", true)
		navigation.target_position = destination
		_path_wait_frames = 0
		return RUNNING

	var destination: Vector3 = agent.get("_wander_target")
	var to_destination := destination - actor.global_position
	to_destination.y = 0.0
	if to_destination.length_squared() <= 0.55 * 0.55:
		_arrive(actor, delta)
		return RUNNING

	if navigation.is_navigation_finished():
		_path_wait_frames += 1
		if _path_wait_frames <= 2:
			_apply_gravity(actor, delta)
			actor.move_and_slide()
			return RUNNING
		_arrive(actor, delta)
		return RUNNING

	_path_wait_frames = 0
	_apply_gravity(actor, delta)
	var direction := actor.global_position.direction_to(navigation.get_next_path_position())
	direction.y = 0.0
	if direction.length_squared() > 0.001:
		direction = direction.normalized()
		var speed := maxf(0.0, float(agent.get("walk_speed")))
		actor.velocity.x = direction.x * speed
		actor.velocity.z = direction.z * speed
		actor.look_at(actor.global_position + direction, Vector3.UP)
		agent.call("set_ai_animation", "Walk")
	actor.move_and_slide()
	return RUNNING


func _arrive(actor: CharacterBody3D, delta: float) -> void:
	agent.set("_has_destination", false)
	var min_pause := maxf(0.2, float(agent.get("pause_min")))
	var max_pause := maxf(min_pause, float(agent.get("pause_max")))
	agent.set("_destination_timer", randf_range(min_pause, max_pause))
	_path_wait_frames = 0
	_stop_and_idle(actor, delta)


func _stop_and_idle(actor: CharacterBody3D, delta: float) -> void:
	_apply_gravity(actor, delta)
	var deceleration := maxf(1.0, float(agent.get("walk_speed")) * 8.0) * delta
	actor.velocity.x = move_toward(actor.velocity.x, 0.0, deceleration)
	actor.velocity.z = move_toward(actor.velocity.z, 0.0, deceleration)
	actor.move_and_slide()
	agent.call("set_ai_animation", "Idle")


func _apply_gravity(actor: CharacterBody3D, delta: float) -> void:
	if not actor.is_on_floor():
		actor.velocity += actor.get_gravity() * delta
	elif actor.velocity.y < 0.0:
		actor.velocity.y = 0.0
