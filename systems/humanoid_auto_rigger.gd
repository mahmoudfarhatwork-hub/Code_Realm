extends RefCounted
class_name HumanoidAutoRigger
## Converts segmented, named static GLB parts into rigid bone-attached meshes.
## This does not invent skin weights or guarantee correct deformation.

const HUMANOID_BONES := [
	{"name": "Root", "parent": -1, "group": ""},
	{"name": "Pelvis", "parent": 0, "group": "pelvis"},
	{"name": "Spine", "parent": 1, "group": "spine"},
	{"name": "Head", "parent": 2, "group": "head"},
	{"name": "UpperArm_L", "parent": 2, "group": "upperarm_l"},
	{"name": "LowerArm_L", "parent": 4, "group": "lowerarm_l"},
	{"name": "Hand_L", "parent": 5, "group": "hand_l"},
	{"name": "UpperArm_R", "parent": 2, "group": "upperarm_r"},
	{"name": "LowerArm_R", "parent": 7, "group": "lowerarm_r"},
	{"name": "Hand_R", "parent": 8, "group": "hand_r"},
	{"name": "UpperLeg_L", "parent": 1, "group": "upperleg_l"},
	{"name": "LowerLeg_L", "parent": 10, "group": "lowerleg_l"},
	{"name": "Foot_L", "parent": 11, "group": "foot_l"},
	{"name": "UpperLeg_R", "parent": 1, "group": "upperleg_r"},
	{"name": "LowerLeg_R", "parent": 13, "group": "lowerleg_r"},
	{"name": "Foot_R", "parent": 14, "group": "foot_r"}
]

static func build(source: Node3D, attach_animation_graph: bool = true) -> Dictionary:
	var rig_root := Node3D.new()
	rig_root.name = "HumanoidRig"
	rig_root.set_meta("rig_method", "rigid_segment_bone_attachment")
	rig_root.set_meta("has_skin_weights", false)
	rig_root.set_meta("source_has_skin", false)
	rig_root.add_child(source)
	var segments := _collect_meshes(source)
	var bone_groups: Array[Array] = []
	for _bone in HUMANOID_BONES:
		bone_groups.append([])
	for segment in segments:
		var bone_index := _bone_for_name(String(segment.name))
		if bone_index >= 0:
			bone_groups[bone_index].append(segment)
	var pivots: Array[Vector3] = []
	for i in HUMANOID_BONES.size():
		pivots.append(_group_center(bone_groups[i], rig_root))
	var skeleton := Skeleton3D.new()
	skeleton.name = "Skeleton3D"
	rig_root.add_child(skeleton)
	for i in HUMANOID_BONES.size():
		var descriptor: Dictionary = HUMANOID_BONES[i]
		var bone_name := String(descriptor.name)
		skeleton.add_bone(bone_name)
		if int(descriptor.parent) >= 0:
			skeleton.set_bone_parent(i, int(descriptor.parent))
		var rest := Transform3D(Basis.IDENTITY, pivots[i])
		if int(descriptor.parent) >= 0:
			rest = Transform3D(Basis.IDENTITY, pivots[int(descriptor.parent)]).affine_inverse() * rest
		skeleton.set_bone_rest(i, rest)
	var attachments: Array[BoneAttachment3D] = []
	for i in HUMANOID_BONES.size():
		var attachment := BoneAttachment3D.new()
		attachment.name = "Attach_" + String(HUMANOID_BONES[i].name)
		attachment.bone_name = String(HUMANOID_BONES[i].name)
		skeleton.add_child(attachment)
		attachments.append(attachment)
	for segment in segments:
		var bone_index := _bone_for_name(String(segment.name))
		if bone_index < 0:
			continue
		var original_transform := _transform_to_ancestor(segment, rig_root)
		var bone_rest := skeleton.get_bone_global_rest(bone_index)
		segment.owner = null
		segment.reparent(attachments[bone_index], false)
		segment.transform = bone_rest.affine_inverse() * original_transform
	if attach_animation_graph:
		_add_animations(rig_root, skeleton)
	rig_root.set_meta("rigged_mesh_count", segments.size())
	rig_root.set_meta("unmapped_mesh_count", _count_unmapped(segments))
	return {"root": rig_root, "skeleton": skeleton, "mesh_count": segments.size(), "mapped_count": _count_mapped(segments), "unmapped_count": _count_unmapped(segments)}

static func _collect_meshes(node: Node) -> Array[MeshInstance3D]:
	var result: Array[MeshInstance3D] = []
	for child in node.get_children():
		if child is MeshInstance3D and child.mesh != null:
			result.append(child)
		result.append_array(_collect_meshes(child))
	return result

static func _bone_for_name(raw_name: String) -> int:
	var n := raw_name.to_lower().replace("left", "_l").replace("right", "_r")
	var side := "_l" if n.contains("_l") or n.ends_with("l") else "_r" if n.contains("_r") or n.ends_with("r") else ""
	if n.contains("pelvis") or n.contains("hip") or n.contains("belt"):
		return 1
	if n.contains("torso") or n.contains("chest") or n.contains("core") or n.contains("neck") or n.contains("backpack"):
		return 2
	if n.contains("head") or n.contains("helmet") or n.contains("visor") or n.contains("eye") or n.contains("nose") or n.contains("ear") or n.contains("face"):
		return 3
	if n.contains("shoulder") or n.contains("upperarm") or n.contains("upper_arm"):
		return 4 if side == "_l" else 7 if side == "_r" else -1
	if n.contains("forearm") or n.contains("lowerarm") or n.contains("elbow") or n.contains("wrist"):
		return 5 if side == "_l" else 8 if side == "_r" else -1
	if n.contains("glove") or n.contains("hand") or n.contains("badge"):
		return 6 if side == "_l" else 9 if side == "_r" else 2
	if n.contains("thigh") or n.contains("upperleg") or n.contains("upper_leg"):
		return 10 if side == "_l" else 13 if side == "_r" else -1
	if n.contains("shin") or n.contains("lowerleg") or n.contains("lower_leg") or n.contains("knee") or n.contains("boot") or n.contains("foot") or n.contains("leg"):
		return 11 if side == "_l" else 14 if side == "_r" else -1
	return -1

static func _group_center(meshes: Array, rig_root: Node3D) -> Vector3:
	if meshes.is_empty():
		return Vector3.ZERO
	var sum := Vector3.ZERO
	var count := 0
	for item in meshes:
		var mesh_node := item as MeshInstance3D
		sum += _point_to_ancestor(mesh_node.get_aabb().get_center(), mesh_node, rig_root)
		count += 1
	return sum / float(maxi(1, count))

static func _point_to_ancestor(point: Vector3, node: Node, ancestor: Node) -> Vector3:
	var result := point
	var current := node
	while current != ancestor and current != null:
		if current is Node3D:
			result = (current as Node3D).transform * result
		current = current.get_parent()
	return result

static func _transform_to_ancestor(node: Node, ancestor: Node) -> Transform3D:
	var result := Transform3D.IDENTITY
	var current := node
	while current != ancestor and current != null:
		if current is Node3D:
			result = (current as Node3D).transform * result
		current = current.get_parent()
	return result

static func _count_unmapped(meshes: Array) -> int:
	var total := 0
	for mesh in meshes:
		if _bone_for_name(String(mesh.name)) < 0:
			total += 1
	return total

static func _count_mapped(meshes: Array) -> int:
	return meshes.size() - _count_unmapped(meshes)

static func _add_animations(rig_root: Node3D, skeleton: Skeleton3D) -> void:
	var animation_player := AnimationPlayer.new()
	animation_player.name = "AnimationPlayer"
	animation_player.root_node = NodePath("..")
	rig_root.add_child(animation_player)
	var library := AnimationLibrary.new()
	for clip_name in ["Idle", "Walk", "Talk", "Celebrate"]:
		var clip := Animation.new()
		clip.resource_name = clip_name
		clip.length = 1.0 if clip_name != "Walk" else 0.7
		clip.loop_mode = Animation.LOOP_LINEAR if clip_name != "Celebrate" else Animation.LOOP_NONE
		if clip_name == "Walk":
			_add_rotation_track(clip, "Skeleton3D/Attach_UpperArm_L:rotation", 0.0, Vector3(0, 0, 0.55))
			_add_rotation_track(clip, "Skeleton3D/Attach_UpperArm_R:rotation", 0.0, Vector3(0, 0, -0.55))
			_add_rotation_track(clip, "Skeleton3D/Attach_UpperLeg_L:rotation", 0.0, Vector3(0, 0, -0.45))
			_add_rotation_track(clip, "Skeleton3D/Attach_UpperLeg_R:rotation", 0.0, Vector3(0, 0, 0.45))
		elif clip_name == "Talk":
			_add_rotation_track(clip, "Skeleton3D/Attach_UpperArm_R:rotation", 0.0, Vector3(0.0, 0.0, -0.25))
		elif clip_name == "Celebrate":
			_add_rotation_track(clip, "Skeleton3D/Attach_UpperArm_L:rotation", 0.0, Vector3(0, 0, 2.6))
			_add_rotation_track(clip, "Skeleton3D/Attach_UpperArm_R:rotation", 0.0, Vector3(0, 0, -2.6))
		library.add_animation(clip_name, clip)
	animation_player.add_animation_library("", library)
	var machine := AnimationNodeStateMachine.new()
	for clip_name in ["Idle", "Walk", "Talk", "Celebrate"]:
		var animation_node := AnimationNodeAnimation.new()
		animation_node.animation = clip_name
		machine.add_node(clip_name, animation_node)
	for from_state in ["Idle", "Walk", "Talk"]:
		for to_state in ["Idle", "Walk", "Talk"]:
			if from_state != to_state:
				var manual_transition := AnimationNodeStateMachineTransition.new()
				manual_transition.advance_mode = AnimationNodeStateMachineTransition.ADVANCE_MODE_ENABLED
				machine.add_transition(from_state, to_state, manual_transition)
		var enter_celebration := AnimationNodeStateMachineTransition.new()
		enter_celebration.advance_mode = AnimationNodeStateMachineTransition.ADVANCE_MODE_ENABLED
		machine.add_transition(from_state, "Celebrate", enter_celebration)

	var celebration_exit := AnimationNodeStateMachineTransition.new()
	celebration_exit.advance_mode = AnimationNodeStateMachineTransition.ADVANCE_MODE_AUTO
	celebration_exit.switch_mode = AnimationNodeStateMachineTransition.SWITCH_MODE_AT_END
	celebration_exit.xfade_time = 0.08
	machine.add_transition("Celebrate", "Idle", celebration_exit)

	var start_transition := AnimationNodeStateMachineTransition.new()
	start_transition.advance_mode = AnimationNodeStateMachineTransition.ADVANCE_MODE_DISABLED
	machine.add_transition("Start", "Idle", start_transition)
	var tree := AnimationTree.new()
	tree.name = "AnimationTree"
	tree.anim_player = NodePath("../AnimationPlayer")
	tree.tree_root = machine
	rig_root.add_child(tree)
	tree.active = true
	rig_root.set_meta("animation_states", ["Idle", "Walk", "Talk", "Celebrate"])

static func _add_rotation_track(animation: Animation, path: String, at_rest: float, target: Vector3) -> void:
	var track := animation.add_track(Animation.TYPE_VALUE)
	animation.track_set_path(track, NodePath(path))
	animation.track_set_interpolation_type(track, Animation.INTERPOLATION_CUBIC)
	animation.track_insert_key(track, at_rest, Vector3.ZERO)
	animation.track_insert_key(track, animation.length * 0.5, target)
	animation.track_insert_key(track, animation.length, Vector3.ZERO)
