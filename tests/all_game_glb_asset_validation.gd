extends SceneTree
## Validate every GLB below res://assets/models.
## Loads each imported scene, instantiates it, and checks that it contains
## at least one MeshInstance3D with one non-empty Mesh surface.

var _errors: Array[String] = []
var _paths: Array[String] = []
var _mesh_nodes := 0
var _surfaces := 0

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    _collect_glb_paths("res://assets/models", _paths)
    _paths.sort()

    var loaded := 0
    for asset_path in _paths:
        var resource := ResourceLoader.load(asset_path)
        var packed := resource as PackedScene
        if packed == null:
            _errors.append("Could not load PackedScene: " + asset_path)
            continue

        var instance := packed.instantiate()
        if instance == null:
            _errors.append("Could not instantiate: " + asset_path)
            continue

        var nodes := instance.find_children("*", "MeshInstance3D", true, false)
        if nodes.is_empty():
            _errors.append("No MeshInstance3D nodes: " + asset_path)
            instance.free()
            continue

        var asset_surfaces := 0
        var asset_invalid := false
        for child in nodes:
            var mesh_node := child as MeshInstance3D
            if mesh_node == null or mesh_node.mesh == null:
                _errors.append("Invalid MeshInstance3D: " + asset_path)
                asset_invalid = true
                continue
            var count := mesh_node.mesh.get_surface_count()
            if count <= 0:
                _errors.append("Mesh without surfaces: " + asset_path)
                asset_invalid = true
            else:
                asset_surfaces += count

        if asset_surfaces > 0 and not asset_invalid:
            loaded += 1
            _mesh_nodes += nodes.size()
            _surfaces += asset_surfaces
        instance.free()

    if _paths.is_empty():
        _errors.append("No GLB files were found under res://assets/models")

    print("ALL_GAME_GLBS_RESULT | files=%d | loaded=%d | mesh_nodes=%d | surfaces=%d | failed=%d" % [
        _paths.size(), loaded, _mesh_nodes, _surfaces, _errors.size(),
    ])
    for detail in _errors:
        push_error("ALL_GAME_GLBS_FAILURE | " + detail)

    quit(1 if not _errors.is_empty() or loaded != _paths.size() else 0)

func _collect_glb_paths(directory_path: String, output: Array[String]) -> void:
    var directory := DirAccess.open(directory_path)
    if directory == null:
        _errors.append("Could not open directory: " + directory_path)
        return

    for file_name in directory.get_files():
        if file_name.get_extension().to_lower() == "glb":
            output.append(directory_path.path_join(file_name))

    for child_directory in directory.get_directories():
        _collect_glb_paths(directory_path.path_join(child_directory), output)
