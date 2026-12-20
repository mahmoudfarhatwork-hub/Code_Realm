@tool
extends BTCondition
## Checks the agent's target against the configured melee distance.

@export var extra_distance: float = 0.35

func _tick(_delta: float) -> Status:
	if not is_instance_valid(agent):
		return FAILURE
	var target := agent.get("target") as Node3D
	if not is_instance_valid(target) or not target.is_inside_tree():
		return FAILURE
	if target is PlayerController and ((target as PlayerController).health <= 0 or not (target as PlayerController).can_control):
		return FAILURE
	var attack_distance := maxf(0.0, float(agent.get("attack_distance")) + extra_distance)
	var offset := target.global_position - (agent as Node3D).global_position
	offset.y = 0.0
	return SUCCESS if offset.length_squared() <= attack_distance * attack_distance else FAILURE
