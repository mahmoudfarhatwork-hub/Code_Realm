extends SceneTree
var _paths: Array[String] = []
var _errors: Array[String] = []
var _mesh_nodes := 0
var _surfaces := 0

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    _collect_glb_paths("res://assets/models/third_party/quaternius", _paths)
    _paths.sort()
    var loaded := 0
    for asset_path in _paths:
        var resource := ResourceLoader.load(asset_path)
        var packed := resource as PackedScene
        if packed == null:
            _errors.append("%s did not load as PackedScene" % asset_path)
            continue
        var instance := packed.instantiate()
        if instance == null:
            _errors.append("%s could not be instantiated" % asset_path)
            continue
        var mesh_nodes := instance.find_children("*", "MeshInstance3D", true, false)
        if mesh_nodes.is_empty():
            _errors.append("%s contains no MeshInstance3D nodes" % asset_path)
        else:
            var asset_surfaces := 0
            for child in mesh_nodes:
                var mesh_node := child as MeshInstance3D
                if mesh_node == null or mesh_node.mesh == null:
                    _errors.append("%s contains an invalid MeshInstance3D" % asset_path)
                    continue
                var surface_count := mesh_node.mesh.get_surface_count()
                if surface_count <= 0:
                    _errors.append("%s contains an empty Mesh resource" % asset_path)
                    continue
                asset_surfaces += surface_count
            _mesh_nodes += mesh_nodes.size()
            _surfaces += asset_surfaces
            if asset_surfaces > 0:
                loaded += 1
        instance.free()
    if _paths.size() != 13:
        _errors.append("Expected 13 Quaternius candidates, found %d" % _paths.size())
    print("THIRD_PARTY_IMPORT_RESULT | files=%d | loaded=%d | mesh_nodes=%d | surfaces=%d | failed=%d" % [
        _paths.size(), loaded, _mesh_nodes, _surfaces, _errors.size(),
    ])
    for detail in _errors:
        push_error("THIRD_PARTY_IMPORT_FAILURE | " + detail)
    quit(1 if not _errors.is_empty() or loaded != 13 else 0)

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
