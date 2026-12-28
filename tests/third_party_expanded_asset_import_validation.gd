extends SceneTree

var _errors: Array[String] = []
var _mesh_nodes := 0
var _surfaces := 0

func _initialize() -> void:
    call_deferred("_run")

func _run() -> void:
    var report_path := "res://assets/models/third_party/quaternius/EXPANDED_ASSET_IMPORT_REPORT.json"
    if not FileAccess.file_exists(report_path):
        push_error("Missing expanded CC0 asset report")
        quit(1)
        return
    var report = JSON.parse_string(FileAccess.get_file_as_string(report_path))
    if not (report is Dictionary) or not (report.get("assets") is Array):
        push_error("Expanded CC0 asset report is invalid")
        quit(1)
        return
    var assets: Array = report["assets"]
    if assets.size() != 209:
        push_error("Expected 209 expanded CC0 assets, found %d" % assets.size())
        quit(1)
        return

    var loaded := 0
    for asset in assets:
        if not (asset is Dictionary) or not asset.has("path"):
            _errors.append("Invalid asset report entry")
            continue
        var resource_path: String = "res://" + str(asset["path"])
        var packed := ResourceLoader.load(resource_path) as PackedScene
        if packed == null:
            _errors.append("Could not load PackedScene: " + resource_path)
            continue
        var instance := packed.instantiate()
        if instance == null:
            _errors.append("Could not instantiate: " + resource_path)
            continue
        var mesh_instances := instance.find_children("*", "MeshInstance3D", true, false)
        if mesh_instances.is_empty():
            _errors.append("No MeshInstance3D nodes: " + resource_path)
        else:
            var asset_surfaces := 0
            for child in mesh_instances:
                var mesh_node := child as MeshInstance3D
                if mesh_node == null or mesh_node.mesh == null:
                    _errors.append("Invalid MeshInstance3D: " + resource_path)
                    continue
                var count := mesh_node.mesh.get_surface_count()
                if count <= 0:
                    _errors.append("Empty mesh surface list: " + resource_path)
                else:
                    asset_surfaces += count
            if asset_surfaces > 0:
                loaded += 1
                _mesh_nodes += mesh_instances.size()
                _surfaces += asset_surfaces
        instance.free()

    print("THIRD_PARTY_EXPANDED_IMPORT_RESULT | files=%d | loaded=%d | mesh_nodes=%d | surfaces=%d | failed=%d" % [
        assets.size(), loaded, _mesh_nodes, _surfaces, _errors.size(),
    ])
    for detail in _errors:
        push_error("THIRD_PARTY_EXPANDED_IMPORT_FAILURE | " + detail)
    if loaded != assets.size() or not _errors.is_empty():
        quit(1)
        return
    print("THIRD_PARTY_EXPANDED_IMPORT_PASS | count=%d" % loaded)
    quit(0)
