extends Node
## Loads LimboAI before the main scene parses scripts that use its native classes.

var load_status: int = ERR_UNAVAILABLE

func _enter_tree() -> void:
	var extension_path := "res://addons/limboai/bin/limboai.gdextension"
	if not ResourceLoader.exists(extension_path):
		push_warning("LimboAI extension descriptor is missing. Native AI fallbacks will be used.")
		return
	if GDExtensionManager.is_extension_loaded(extension_path):
		load_status = OK
		return
	load_status = GDExtensionManager.load_extension(extension_path)
	if load_status != OK:
		push_warning("LimboAI extension could not be loaded (" + error_string(load_status) + "). Native AI fallbacks will be used.")
