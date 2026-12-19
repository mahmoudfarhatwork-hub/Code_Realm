@tool
extends BTAction
## Holds position and applies the enemy's cooldown-controlled contact action.

func _tick(delta: float) -> Status:
	var actor := agent as CharacterBody3D
	if actor == null or not is_instance_valid(agent):
		return FAILURE
	var target := agent.get("target") as Node3D
	if not is_instance_valid(target) or not target.is_inside_tree():
		return FAILURE
	if target is PlayerController and (target as PlayerController).health <= 0:
		return FAILURE
	var attack_distance := maxf(0.0, float(agent.get("attack_distance")) + 0.35)
	var offset := target.global_position - actor.global_position
	offset.y = 0.0
	if offset.length_squared() > attack_distance * attack_distance:
		return FAILURE

	_apply_gravity(actor, delta)
	var deceleration := maxf(1.0, float(agent.get("walk_speed")) * 8.0) * delta
	actor.velocity.x = move_toward(actor.velocity.x, 0.0, deceleration)
	actor.velocity.z = move_toward(actor.velocity.z, 0.0, deceleration)
	actor.move_and_slide()
	agent.call("try_attack_target")
	return RUNNING


func _apply_gravity(actor: CharacterBody3D, delta: float) -> void:
	if not actor.is_on_floor():
		actor.velocity += actor.get_gravity() * delta
	elif actor.velocity.y < 0.0:
		actor.velocity.y = 0.0
