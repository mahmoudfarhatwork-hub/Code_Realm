extends SceneTree
## Import and inspect all Kenney GLB/glTF runtime scenes in Godot 4.8.

const PACK_ROOT := "res://assets/models/third_party/kenney/animated_characters_retro"
var paths: Array[String] = []
var loaded := 0
var failed := 0
var mesh_nodes := 0
var skeletons := 0
var animation_players := 0
var animation_clips := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_collect(PACK_ROOT)
	if paths.is_empty():
		push_error("KENNEY_IMPORT_FAIL | no GLB/glTF files found")
		quit(1)
		return
	for path in paths:
		var packed := load(path) as PackedScene
		if packed == null:
			push_error("KENNEY_IMPORT_FAIL | invalid scene: " + path)
			failed += 1
			continue
		var instance := packed.instantiate()
		if instance == null:
			push_error("KENNEY_IMPORT_FAIL | could not instantiate: " + path)
			failed += 1
			continue
		loaded += 1
		_count(instance)
		instance.free()
	var passed := failed == 0 and loaded > 0 and mesh_nodes > 0 and skeletons > 0 and animation_clips > 0
	print("KENNEY_CHARACTER_IMPORT_RESULT | files=%d | loaded=%d | mesh_nodes=%d | skeletons=%d | animation_players=%d | animation_clips=%d | failed=%d" % [paths.size(), loaded, mesh_nodes, skeletons, animation_players, animation_clips, failed])
	if skeletons == 0:
		push_error("KENNEY_QUALITY_FAIL | no Skeleton3D found")
	if animation_clips == 0:
		push_error("KENNEY_QUALITY_FAIL | no AnimationPlayer clips found")
	quit(0 if passed else 1)

func _collect(directory: String) -> void:
	var dir := DirAccess.open(directory)
	if dir == null:
		return
	dir.list_dir_begin()
	var entry := dir.get_next()
	while not entry.is_empty():
		var path := directory.path_join(entry)
		if dir.current_is_dir():
			if not entry.begins_with("."):
				_collect(path)
		elif entry.to_lower().ends_with(".glb") or entry.to_lower().ends_with(".gltf"):
			paths.append(path)
		entry = dir.get_next()
	dir.list_dir_end()

func _count(node: Node) -> void:
	if node is MeshInstance3D:
		mesh_nodes += 1
	if node is Skeleton3D:
		skeletons += 1
	if node is AnimationPlayer:
		animation_players += 1
		animation_clips += (node as AnimationPlayer).get_animation_list().size()
	for child in node.get_children():
		_count(child)
