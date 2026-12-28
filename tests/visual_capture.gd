extends SceneTree
## Capture rendered application states for visual QA in CI.

var _output_directory := ""

func _initialize() -> void:
	_output_directory = OS.get_environment("VISUAL_CAPTURE_DIR")
	if _output_directory.is_empty():
		_output_directory = ProjectSettings.globalize_path("user://visual-captures")
	call_deferred("_run")

func _run() -> void:
	var mkdir_error := DirAccess.make_dir_recursive_absolute(_output_directory)
	if mkdir_error != OK and mkdir_error != ERR_ALREADY_EXISTS:
		push_error("VISUAL_CAPTURE_FAILURE | cannot create output directory: %s" % _output_directory)
		quit(1)
		return

	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("VISUAL_CAPTURE_FAILURE | main scene is not a PackedScene")
		quit(1)
		return

	var game: Node = packed.instantiate()
	if game == null:
		push_error("VISUAL_CAPTURE_FAILURE | main scene could not be instantiated")
		quit(1)
		return

	root.add_child(game)
	current_scene = game
	for frame in 90:
		await process_frame
	await create_timer(1.0).timeout

	if not _capture("01-main-menu.png"):
		quit(1)
		return

	var ui: Variant = game.get("ui")
	var player: Variant = game.get("player")
	if ui == null or player == null:
		push_error("VISUAL_CAPTURE_FAILURE | GameUI or Player was not initialized")
		quit(1)
		return

	ui.call("show_hud")
	player.call("set_enabled", false)
	for frame in 30:
		await process_frame
	await create_timer(0.5).timeout
	if not _capture("02-game-hud.png"):
		quit(1)
		return

	game.call("_open_python_lab")
	for frame in 30:
		await process_frame
	await create_timer(0.5).timeout
	if not _capture("03-python-lab.png"):
		quit(1)
		return

	print("VISUAL_CAPTURE_RESULT | captures=3 | output=%s" % _output_directory)
	quit(0)

func _capture(file_name: String) -> bool:
	var viewport := root as Window
	if viewport == null:
		push_error("VISUAL_CAPTURE_FAILURE | root window is unavailable")
		return false
	var texture := viewport.get_texture()
	if texture == null:
		push_error("VISUAL_CAPTURE_FAILURE | window texture is unavailable")
		return false
	var image := texture.get_image()
	if image == null or image.is_empty():
		push_error("VISUAL_CAPTURE_FAILURE | rendered image is empty: %s" % file_name)
		return false
	var path := _output_directory.path_join(file_name)
	var save_error := image.save_png(path)
	if save_error != OK:
		push_error("VISUAL_CAPTURE_FAILURE | could not save %s (error %d)" % [path, save_error])
		return false
	print("VISUAL_CAPTURE | %s | %dx%d | %d bytes" % [file_name, image.get_width(), image.get_height(), FileAccess.get_file_as_bytes(path).size()])
	return true
