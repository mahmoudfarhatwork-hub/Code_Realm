@tool
extends BTAction
## Keeps a navigation agent stationary when no valid target exists.

func _tick(delta: float) -> Status:
	var actor := agent as CharacterBody3D
	if actor == null or not is_instance_valid(agent):
		return FAILURE
	if not actor.is_on_floor():
		actor.velocity += actor.get_gravity() * delta
	elif actor.velocity.y < 0.0:
		actor.velocity.y = 0.0
	var deceleration := maxf(1.0, float(agent.get("walk_speed")) * 8.0) * delta
	actor.velocity.x = move_toward(actor.velocity.x, 0.0, deceleration)
	actor.velocity.z = move_toward(actor.velocity.z, 0.0, deceleration)
	actor.move_and_slide()
	return RUNNING
