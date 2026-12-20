extends RefCounted
class_name LimboAIFactory
## Creates LimboAI behavior trees when the GDExtension is available.
## Agents retain native NavigationAgent3D fallbacks when it is not.

static func is_available() -> bool:
	return ClassDB.class_exists("BehaviorTree") and ClassDB.class_exists("BTPlayer") and ClassDB.class_exists("BTSelector") and ClassDB.class_exists("BTSequence") and ClassDB.class_exists("BTAction") and ClassDB.class_exists("BTCondition")


static func make_enemy_tree() -> Variant:
	if not is_available():
		return null
	var selector: Object = ClassDB.instantiate("BTSelector")
	var attack_sequence: Object = ClassDB.instantiate("BTSequence")
	attack_sequence.call("add_child", _new_task("res://systems/ai_tasks/target_in_attack_range.gd"))
	attack_sequence.call("add_child", _new_task("res://systems/ai_tasks/attack_target.gd"))
	selector.call("add_child", attack_sequence)

	var chase_sequence: Object = ClassDB.instantiate("BTSequence")
	chase_sequence.call("add_child", _new_task("res://systems/ai_tasks/target_valid.gd"))
	chase_sequence.call("add_child", _new_task("res://systems/ai_tasks/chase_target.gd"))
	selector.call("add_child", chase_sequence)
	selector.call("add_child", _new_task("res://systems/ai_tasks/idle_agent.gd"))

	var tree: Object = ClassDB.instantiate("BehaviorTree")
	tree.set("root_task", selector)
	return tree


static func make_npc_tree() -> Variant:
	if not is_available():
		return null
	var tree: Object = ClassDB.instantiate("BehaviorTree")
	tree.set("root_task", _new_task("res://systems/ai_tasks/npc_wander.gd"))
	return tree


static func attach_player(agent: Node, behavior_tree: Variant) -> Node:
	if behavior_tree == null or not ClassDB.class_exists("BTPlayer"):
		return null
	var player := ClassDB.instantiate("BTPlayer") as Node
	if player == null:
		return null
	player.name = "LimboAI"
	player.set("agent_node", NodePath(".."))
	player.set("behavior_tree", behavior_tree)
	var scene_root: Node = agent.get_tree().current_scene
	if scene_root == null:
		scene_root = agent.get_parent()
	if scene_root == null:
		scene_root = agent.get_tree().root
	player.call("set_scene_root_hint", scene_root)
	agent.add_child(player)
	return player


static func _new_task(path: String) -> Node:
	var task_script := load(path) as Script
	if task_script == null:
		push_error("LimboAI task script could not be loaded: " + path)
		return Node.new()
	var task := task_script.new() as Node
	if task == null:
		push_error("LimboAI task did not instantiate as a Node: " + path)
		return Node.new()
	return task
