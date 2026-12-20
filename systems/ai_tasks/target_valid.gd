@tool
extends BTCondition
## Succeeds only while the agent has a live, active player target.

func _tick(_delta: float) -> Status:
	if not is_instance_valid(agent):
		return FAILURE
	var target := agent.get("target") as Node3D
	if not is_instance_valid(target) or not target.is_inside_tree():
		return FAILURE
	if target is PlayerController and ((target as PlayerController).health <= 0 or not (target as PlayerController).can_control):
		return FAILURE
	return SUCCESS
