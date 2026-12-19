extends RefCounted
class_name LimboAIFactory
## Builds small per-agent LimboAI trees. NavigationAgent3D remains responsible for pathfinding.

const TargetValidTask = preload("res://systems/ai_tasks/target_valid.gd")
const TargetInRangeTask = preload("res://systems/ai_tasks/target_in_attack_range.gd")
const AttackTargetTask = preload("res://systems/ai_tasks/attack_target.gd")
const ChaseTargetTask = preload("res://systems/ai_tasks/chase_target.gd")
const IdleAgentTask = preload("res://systems/ai_tasks/idle_agent.gd")
const NPCWanderTask = preload("res://systems/ai_tasks/npc_wander.gd")


static func make_enemy_tree() -> BehaviorTree:
	var selector := BTSelector.new()

	var attack_sequence := BTSequence.new()
	attack_sequence.add_child(TargetInRangeTask.new())
	attack_sequence.add_child(AttackTargetTask.new())
	selector.add_child(attack_sequence)

	var chase_sequence := BTSequence.new()
	chase_sequence.add_child(TargetValidTask.new())
	chase_sequence.add_child(ChaseTargetTask.new())
	selector.add_child(chase_sequence)

	selector.add_child(IdleAgentTask.new())

	var tree := BehaviorTree.new()
	tree.root_task = selector
	return tree


static func make_npc_tree() -> BehaviorTree:
	var tree := BehaviorTree.new()
	tree.root_task = NPCWanderTask.new()
	return tree


static func attach_player(agent: Node, behavior_tree: BehaviorTree) -> BTPlayer:
	var player := BTPlayer.new()
	player.name = "LimboAI"
	player.agent_node = NodePath("..")
	player.behavior_tree = behavior_tree
	player.update_mode = BTPlayer.PHYSICS

	var scene_root: Node = agent.get_tree().current_scene
	if scene_root == null:
		scene_root = agent.get_parent()
	if scene_root == null:
		scene_root = agent.get_tree().root
	player.set_scene_root_hint(scene_root)
	agent.add_child(player)
	return player
