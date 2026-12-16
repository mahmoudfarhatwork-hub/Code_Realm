extends Node
class_name FacialAnimationController
## Procedural expression and viseme hooks for rigs with named facial geometry.
## The supplied GLBs have no morph targets; missing mouth parts are reported as unsupported.

var _eyes: Array[Node3D] = []
var _mouth: Node3D
var _jaw: Node3D
var _base_eye_scales: Dictionary = {}
var _base_mouth_scale := Vector3.ONE
var _base_jaw_rotation := Vector3.ZERO

func configure(rig: Node) -> Dictionary:
	_eyes.clear()
	_mouth = null
	_jaw = null
	_collect_face_parts(rig)
	for eye in _eyes:
		_base_eye_scales[eye.get_instance_id()] = eye.scale
	if _mouth != null:
		_base_mouth_scale = _mouth.scale
	if _jaw != null:
		_base_jaw_rotation = _jaw.rotation
	return {"eyes": _eyes.size(), "mouth_geometry": _mouth != null, "jaw_joint": _jaw != null, "morph_targets": false}

func set_expression(expression: String) -> bool:
	match expression.to_lower():
		"neutral":
			for eye in _eyes:
				eye.scale = _base_eye_scales.get(eye.get_instance_id(), Vector3.ONE)
			if _mouth != null:
				_mouth.scale = _base_mouth_scale
			if _jaw != null:
				_jaw.rotation = _base_jaw_rotation
			return not _eyes.is_empty() or _mouth != null or _jaw != null
		"blink":
			for eye in _eyes:
				var base: Vector3 = _base_eye_scales.get(eye.get_instance_id(), Vector3.ONE)
				eye.scale = Vector3(base.x, base.y * 0.12, base.z)
			return not _eyes.is_empty()
		"happy", "surprised", "concerned":
			for eye in _eyes:
				var base: Vector3 = _base_eye_scales.get(eye.get_instance_id(), Vector3.ONE)
				var eye_scale := 1.08 if expression == "happy" else 1.18 if expression == "surprised" else 0.94
				eye.scale = Vector3(base.x * eye_scale, base.y * (0.9 if expression == "happy" else eye_scale), base.z)
			if _mouth != null:
				_mouth.scale = _base_mouth_scale * (1.12 if expression == "happy" else 1.3 if expression == "surprised" else 0.88)
			if _jaw != null:
				_jaw.rotation.x = -0.34 if expression == "surprised" else 0.08 if expression == "happy" else 0.18
			return not _eyes.is_empty() or _mouth != null or _jaw != null
		_:
			return false

func set_viseme(phoneme: String) -> bool:
	if _jaw == null:
		return false
	var openness := 0.0
	match phoneme.to_upper():
		"AA", "AH", "O": openness = 0.42
		"EE", "IH": openness = 0.18
		"OH", "UH": openness = 0.3
		"FV", "MBP", "SIL": openness = 0.0
		_: return false
	_jaw.rotation.x = _base_jaw_rotation.x - openness
	return true

func _collect_face_parts(node: Node) -> void:
	for child in node.get_children():
		var part_name := String(child.name).to_lower()
		if child is Node3D:
			if part_name.contains("eye"):
				_eyes.append(child)
			if part_name.contains("mouth"):
				_mouth = child
			if part_name.contains("jaw"):
				_jaw = child
		_collect_face_parts(child)
