extends Node
## Loads the supplied Godot 4.8 LimboAI GDExtension on supported desktop builds.

var load_status: int = ERR_UNAVAILABLE

func _ready() -> void:
	var extension_path := "res://addons/limboai/bin/limboai.gdextension"
	if ResourceLoader.exists(extension_path):
		load_status = GDExtensionManager.load_extension(extension_path)
		if load_status != OK:
			push_warning("LimboAI extension did not load (" + error_string(load_status) + "). Native Godot AI fallback remains available.")
	else:
		push_warning("LimboAI extension file missing; using native Godot AI fallback.")
