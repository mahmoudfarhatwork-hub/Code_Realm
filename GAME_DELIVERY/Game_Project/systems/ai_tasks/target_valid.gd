@tool
extends BTCondition
## Succeeds only while the agent has a live target in the scene tree.

func _tick(_delta: float) -> Status:
	if not is_instance_valid(agent):
		return FAILURE
	var target := agent.get("target") as Node3D
	if is_instance_valid(target) and target.is_inside_tree():
		return SUCCESS
	return FAILURE
