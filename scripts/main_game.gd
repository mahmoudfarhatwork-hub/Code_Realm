extends Node3D

const PlayerScript = preload("res://scripts/player_controller.gd")
const NpcScript = preload("res://scripts/npc_navigation.gd")
const PortalScript = preload("res://scripts/portal.gd")
const PickupScript = preload("res://scripts/pickup.gd")
const EnemyScript = preload("res://scripts/enemy_ai.gd")
const PythonLabScript = preload("res://scripts/python_lab.gd")

const PLAYER_START_POSITION := Vector3(-2.3, 0.2, 4.0)

var player: PlayerController
var ui: GameUI
var python_lab: PythonLab
var audio: Node
var _python_lab_return_screen := "menu"
var current_world_id := 0
var _world_root: Node3D
var _portal_root: Node3D
var _mentor_body: NPCNavigation
var _mentor_close := false
var _lesson_submission_pending := false
var _lesson_submission_sequence := 0
var _navigation_region: NavigationRegion3D
var _world_instances: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	randomize()
	_ensure_map_input()
	_build_environment()
	_build_nav_mesh()
	_build_portals()
	_build_player()
	_build_audio()
	_build_ui()
	load_world(ProgressStore.current_world, true)
	ui.show_menu()
	player.set_enabled(false)
	set_process_unhandled_input(true)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and python_lab != null and python_lab.visible:
		python_lab.close_lab()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_cancel") and ui != null:
		if ui.is_settings_visible():
			ui.close_settings()
		elif ui.is_mentor_dialogue_visible() or ui.is_reward_visible() or ui.is_pause_visible() or ui.is_lesson_visible() or ui.is_atlas_visible():
			_resume_game()
		elif ui.is_hud_visible():
			_pause_game()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("open_atlas") and ui != null and ui.is_hud_visible():
		ui.show_atlas()
		player.set_enabled(false)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("interact") and _mentor_close and ui != null and ui.is_hud_visible():
		_open_mentor_dialogue()
		get_viewport().set_input_as_handled()

func load_world(world_id: int, initial: bool = false) -> bool:
	if world_id < 0 or world_id >= GameCatalog.WORLDS.size():
		return false
	if world_id > ProgressStore.unlocked_world:
		if ui != null:
			ui.set_status(_localized("locked_world_message", "أكمل تحدي العالم السابق لفتح هذه البوابة."))
		return false

	# Prepare the required world scene before replacing the currently playable world.
	var world_asset := _instantiate_world_asset(world_id)
	if world_asset == null:
		if ui != null:
			ui.set_status(_localized("world_load_failed", "تعذر تحميل العالم. لم يتم تغيير تقدمك."))
		return false

	var previous_world_root := _world_root
	current_world_id = world_id
	_mentor_close = false
	_world_root = Node3D.new()
	_world_root.process_mode = Node.PROCESS_MODE_PAUSABLE
	_world_root.name = "World_" + String(GameCatalog.world(world_id).key)
	add_child(_world_root)
	_world_root.add_child(world_asset)
	_add_physics_props(world_id)
	_add_pickups(world_id)
	_add_mentor(world_id)
	_add_npcs(world_id)
	_add_enemy(world_id)
	_update_portals()
	if is_instance_valid(previous_world_root):
		previous_world_root.queue_free()
	if player != null:
		player.global_position = PLAYER_START_POSITION
		player.velocity = Vector3.ZERO
		player.restore_health()
	if ui != null:
		ui.refresh(world_id)
		if not initial:
			ui.show_hud()
			player.set_enabled(true)
	if audio != null:
		audio.call("play_sfx", "travel")
	return true

func _build_environment() -> void:
	var environment := WorldEnvironment.new()
	var resource := Environment.new()
	resource.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.035, 0.09, 0.21)
	sky_material.sky_horizon_color = Color(0.3, 0.53, 0.71)
	sky_material.ground_bottom_color = Color(0.03, 0.075, 0.09)
	sky_material.ground_horizon_color = Color(0.28, 0.43, 0.45)
	sky.sky_material = sky_material
	resource.sky = sky
	resource.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	resource.ambient_light_color = Color(0.48, 0.61, 0.78)
	resource.ambient_light_energy = 0.72
	resource.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.environment = resource
	add_child(environment)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-51, -32, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)
	var floor_body := StaticBody3D.new()
	floor_body.name = "SharedGround"
	var floor_mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(44, 0.4, 44)
	floor_mesh.mesh = box
	floor_mesh.position.y = -0.25
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.105, 0.27, 0.24)
	mat.roughness = 0.92
	floor_mesh.material_override = mat
	floor_body.add_child(floor_mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = box.size
	collision.shape = shape
	collision.position = floor_mesh.position
	floor_body.add_child(collision)
	add_child(floor_body)
	var accent_ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 10.6
	torus.outer_radius = 10.8
	accent_ring.mesh = torus
	accent_ring.position.y = 0.02
	var ring_material := StandardMaterial3D.new()
	ring_material.albedo_color = Color(0.15, 0.55, 0.68, 0.55)
	ring_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	accent_ring.material_override = ring_material
	add_child(accent_ring)

func _build_nav_mesh() -> void:
	_navigation_region = NavigationRegion3D.new()
	_navigation_region.name = "HubNavigation"
	var navmesh := NavigationMesh.new()
	navmesh.agent_radius = 0.35
	navmesh.agent_height = 1.8
	navmesh.vertices = PackedVector3Array([
		Vector3(-19, 0.02, -19), Vector3(-19, 0.02, 19),
		Vector3(19, 0.02, 19), Vector3(19, 0.02, -19)
	])
	navmesh.add_polygon(PackedInt32Array([0, 1, 2, 3]))
	_navigation_region.navigation_mesh = navmesh
	add_child(_navigation_region)

func _build_portals() -> void:
	_portal_root = Node3D.new()
	_portal_root.name = "WorldPortals"
	_portal_root.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_portal_root)
	for item in GameCatalog.WORLDS:
		var id := int(item.id)
		var angle := TAU * float(id) / float(GameCatalog.WORLDS.size())
		var position := Vector3(cos(angle) * 12.2, 0.0, sin(angle) * 12.2)
		var portal := Area3D.new()
		portal.name = "Portal_%02d_%s" % [id + 1, String(item.key)]
		portal.position = position
		portal.set_script(PortalScript)
		portal.world_id = id
		var collision := CollisionShape3D.new()
		var shape := SphereShape3D.new()
		shape.radius = 1.65
		collision.shape = shape
		collision.position.y = 1.0
		portal.add_child(collision)
		var column := MeshInstance3D.new()
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = 0.66
		cylinder.bottom_radius = 0.72
		cylinder.height = 2.25
		column.mesh = cylinder
		column.position.y = 1.12
		var color := Color.from_hsv(float(id) / 10.0, 0.56, 0.88)
		var material := StandardMaterial3D.new()
		material.albedo_color = color.darkened(0.45)
		material.metallic = 0.2
		material.roughness = 0.34
		column.material_override = material
		portal.add_child(column)
		var portal_ring := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 0.65
		torus.outer_radius = 0.78
		portal_ring.mesh = torus
		portal_ring.position.y = 2.25
		var glow := StandardMaterial3D.new()
		glow.albedo_color = color.lightened(0.28)
		glow.emission_enabled = true
		glow.emission = color
		portal_ring.material_override = glow
		portal.add_child(portal_ring)
		var label := Label3D.new()
		label.text = String(item.name_ar)
		label.position.y = 3.0
		label.font_size = 30
		label.outline_size = 4
		portal.add_child(label)
		portal.entered.connect(_on_portal_entered)
		_portal_root.add_child(portal)

func _build_player() -> void:
	player = PlayerController.new()
	player.process_mode = Node.PROCESS_MODE_PAUSABLE
	player.position = PLAYER_START_POSITION
	player.set_script(PlayerScript)
	add_child(player)
	player.health_changed.connect(_on_player_health_changed)
	player.died.connect(_on_player_died)
	player.jumped.connect(func():
		if audio != null:
			audio.call("play_sfx", "jump")
	)

func _build_audio() -> void:
	audio = Node.new()
	audio.name = "AudioManager"
	audio.process_mode = Node.PROCESS_MODE_PAUSABLE
	audio.set_script(load("res://systems/audio_manager.gd"))
	add_child(audio)

func _build_ui() -> void:
	ui = GameUI.new()
	ui.name = "GameUI"
	ui.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(ui)
	ui.start_requested.connect(_on_start)
	ui.atlas_requested.connect(func(): player.set_enabled(false))
	ui.world_requested.connect(_on_world_requested)
	ui.lesson_requested.connect(_open_mentor_dialogue)
	ui.mentor_challenge_requested.connect(_open_lesson)
	ui.lesson_submitted.connect(_on_lesson_submitted)
	ui.lesson_closed.connect(_on_lesson_closed)
	ui.resume_requested.connect(_resume_game)
	ui.menu_requested.connect(_return_to_menu)
	ui.settings_changed.connect(_on_settings_changed)
	ui.python_lab_requested.connect(_open_python_lab)
	ui.tutorial_completed_requested.connect(_on_tutorial_completed)
	python_lab = PythonLabScript.new()
	python_lab.name = "PythonLab"
	python_lab.process_mode = Node.PROCESS_MODE_ALWAYS
	python_lab.layer = 10
	python_lab.closed.connect(_on_python_lab_closed)
	add_child(python_lab)
	ProgressStore.progress_changed.connect(func(): _refresh_hud(current_world_id))
	ProgressStore.level_up.connect(_on_level_up)
	ui.set_health(player.health, PlayerController.MAX_HEALTH)

func _instantiate_world_asset(world_id: int) -> Node3D:
	var path := GameCatalog.world_model_path(world_id)
	var model := _cached_model(path)
	if model == null:
		push_error("World model could not load: " + path)
		return null
	var instance := model.instantiate() as Node3D
	if instance == null:
		push_error("World model root is not Node3D: " + path)
		return null
	instance.name = "OriginalStaticWorldAsset"
	instance.set_meta("source_asset_static", true)
	# Blender-authored world GLBs use Z-up; Godot scenes use Y-up.
	instance.rotation.x = -PI * 0.5
	instance.position.y = -0.05
	instance.scale = Vector3.ONE * 0.95
	return instance

func _add_mentor(world_id: int) -> void:
	_mentor_body = NPCNavigation.new()
	_mentor_body.name = "MentorNPC"
	_mentor_body.set_script(NpcScript)
	_mentor_body.position = Vector3(-3.2, 0.15, 2.2)
	_mentor_body.walk_speed = 1.15
	_world_root.add_child(_mentor_body)
	var path := GameCatalog.mentor_model_path(world_id)
	var packed := _cached_model(path)
	if packed == null:
		return
	var source := packed.instantiate() as Node3D
	if source == null:
		return
	# Mentor character GLBs use the same Z-up authoring convention as the player.
	source.rotation.x = -PI * 0.5
	var result := HumanoidAutoRigger.build(source)
	var rig := result.root as Node3D
	rig.name = "MentorHumanoidRig"
	rig.scale = Vector3.ONE * 0.66
	rig.position.y = -0.85
	_mentor_body.add_child(rig)
	var mentor_face := FacialAnimationController.new()
	mentor_face.name = "FacialAnimation"
	rig.add_child(mentor_face)
	rig.set_meta("face_capabilities", mentor_face.configure(rig))
	_mentor_body.set_rig_animation(rig)
	_mentor_body.set_active(true)
	var sensor := Area3D.new()
	sensor.name = "TalkRange"
	var collision := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 2.4
	collision.shape = sphere
	collision.position.y = 0.9
	sensor.add_child(collision)
	sensor.body_entered.connect(func(body: Node3D):
		if body == player:
			_mentor_close = true
			ui.set_status(_localized("mentor_interaction_hint", "اضغط E للتحدث إلى المرشد وبدء المهمة."))
	)
	sensor.body_exited.connect(func(body: Node3D):
		if body == player:
			_mentor_close = false
			ui.set_status(_localized("controls_hint", "WASD للحركة • Space للقفز • E للتفاعل • M للخريطة"))
	)
	_mentor_body.add_child(sensor)

func _add_npcs(world_id: int) -> void:
	var model_paths: Array[String] = GameCatalog.NPC_MODEL_PATHS
	for slot in 4:
		var model_index := world_id * 4 + slot
		if model_index >= model_paths.size():
			break
		var model_path := model_paths[model_index]
		if not ResourceLoader.exists(model_path):
			push_error("Exported NPC model is missing: " + model_path)
			continue
		var npc := NPCNavigation.new()
		npc.name = "NPC_%02d" % (model_index + 1)
		npc.set_script(NpcScript)
		npc.position = Vector3(-5.2 + float(slot) * 3.4, 0.15, 5.4)
		npc.walk_speed = 0.9 + float(slot % 3) * 0.18
		_world_root.add_child(npc)
		var packed := _cached_model(model_path)
		if packed == null:
			continue
		var source := packed.instantiate() as Node3D
		if source == null:
			continue
		# NPC GLBs are authored Z-up; convert before measuring and attaching rig segments.
		source.rotation.x = -PI * 0.5
		var result := HumanoidAutoRigger.build(source)
		var rig := result.root as Node3D
		rig.name = "NPCVisualRig"
		rig.scale = Vector3.ONE * 0.56
		rig.position.y = -0.8
		npc.add_child(rig)
		var face := FacialAnimationController.new()
		face.name = "FacialAnimation"
		rig.add_child(face)
		rig.set_meta("face_capabilities", face.configure(rig))
		npc.set_rig_animation(rig)
		npc.set_active(true)

func _add_enemy(world_id: int) -> void:
	var enemy := RealmEnemy.new()
	enemy.name = "RealmEnemy_%02d" % (world_id + 1)
	enemy.set_script(EnemyScript)
	enemy.position = Vector3(6.0, 0.1, 5.8)
	enemy.target = player
	_world_root.add_child(enemy)
	var model_path := "res://assets/models/enemies_obstacles/enemy_%02d.glb" % (world_id + 1)
	var packed := _cached_model(model_path)
	if packed == null:
		return
	var visual := packed.instantiate() as Node3D
	if visual == null:
		return
	visual.name = "OriginalStaticEnemyAsset"
	visual.set_meta("source_asset_static", true)
	visual.rotation.x = -PI * 0.5
	visual.scale = Vector3.ONE * 0.72
	enemy.add_child(visual)

func _add_physics_props(world_id: int) -> void:
	var crate := RigidBody3D.new()
	crate.name = "PushableSupplyCrate"
	crate.position = Vector3(3.0, 0.62, 1.8)
	crate.mass = 3.0
	crate.linear_damp = 1.1
	crate.angular_damp = 2.0
	var mesh := MeshInstance3D.new()
	var cube := BoxMesh.new()
	cube.size = Vector3(1.15, 1.15, 1.15)
	mesh.mesh = cube
	var material := StandardMaterial3D.new()
	material.albedo_color = Color.from_hsv(float(world_id) / 10.0, 0.52, 0.82)
	material.roughness = 0.7
	mesh.material_override = material
	crate.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = cube.size
	collision.shape = shape
	crate.add_child(collision)
	_world_root.add_child(crate)

func _add_pickups(world_id: int) -> void:
	for index in 4:
		var pickup := Area3D.new()
		pickup.set_script(PickupScript)
		pickup.item_id = "crystal_%02d_%d" % [world_id, index]
		pickup.name = "CrystalPickup_%d" % index
		pickup.position = Vector3(4.2 + float(index % 2) * 1.3, 0.8, -3.5 + float(index / 2) * 1.45)
		var shape := CollisionShape3D.new()
		var sphere_shape := SphereShape3D.new()
		sphere_shape.radius = 0.7
		shape.shape = sphere_shape
		pickup.add_child(shape)
		var mesh := MeshInstance3D.new()
		var sphere_mesh := SphereMesh.new()
		sphere_mesh.radius = 0.36
		sphere_mesh.height = 0.72
		mesh.mesh = sphere_mesh
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.45, 0.95, 1.0)
		mat.emission_enabled = true
		mat.emission = Color(0.08, 0.62, 0.95)
		mesh.material_override = mat
		pickup.add_child(mesh)
		pickup.collected.connect(func(item: String):
			ui.set_status(_localized("crystal_collected_prefix", "جمعت البلورة: ") + item)
			ui.refresh(current_world_id)
			audio.call("play_sfx", "collect")
		)
		_world_root.add_child(pickup)

func _cached_model(path: String) -> PackedScene:
	if not _world_instances.has(path):
		var loaded := load(path)
		if loaded is PackedScene:
			_world_instances[path] = loaded
		else:
			push_error("Expected GLB PackedScene at " + path)
			return null
	return _world_instances[path] as PackedScene

func _update_portals() -> void:
	if _portal_root == null:
		return
	for child in _portal_root.get_children():
		var portal := child as Area3D
		if portal == null:
			continue
		var open := int(portal.world_id) <= ProgressStore.unlocked_world
		portal.monitoring = open

func _pause_game() -> void:
	if ui == null or player == null or not ui.is_hud_visible():
		return
	player.set_enabled(false)
	if is_instance_valid(_mentor_body):
		_mentor_body.set_active(false)
	get_tree().paused = true
	ui.show_pause()

func _resume_game() -> void:
	if ui == null or player == null:
		return
	get_tree().paused = false
	ui.show_hud()
	player.set_enabled(true)
	if is_instance_valid(_mentor_body):
		_mentor_body.set_active(true)

func _return_to_menu() -> void:
	if ui == null or player == null:
		return
	get_tree().paused = false
	ui.show_menu()
	player.set_enabled(false)
	if is_instance_valid(_mentor_body):
		_mentor_body.set_active(true)

func _on_tutorial_completed() -> void:
	if ui == null or player == null:
		return
	ui.show_hud()
	player.set_enabled(true)
	if is_instance_valid(_mentor_body):
		_mentor_body.set_active(true)

func _on_start() -> void:
	if not ProgressStore.tutorial_seen:
		ui.show_tutorial()
		player.set_enabled(false)
	else:
		ui.show_hud()
		player.set_enabled(true)

func _on_portal_entered(world_id: int) -> void:
	if world_id > ProgressStore.unlocked_world:
		ui.set_status(_localized("locked_world_message", "أكمل تحدي العالم السابق لفتح هذه البوابة."))
		return
	_on_world_requested(world_id)

func _on_world_requested(world_id: int) -> void:
	var previous_world_id := ProgressStore.current_world
	if not load_world(world_id):
		ui.set_status(_localized("world_load_failed", "تعذر تحميل العالم. لم يتم تغيير تقدمك."))
		return
	if not ProgressStore.set_current_world(world_id):
		# The save failed: restore the previously selected world and its scene.
		load_world(previous_world_id)
		ui.set_status(_localized("world_save_failed", "تعذر حفظ انتقال العالم. أُعيدت إلى العالم السابق."))
		return

func _on_lesson_closed() -> void:
	_lesson_submission_pending = false
	_lesson_submission_sequence += 1
	player.set_enabled(true)
	player.set_talking(false)
	if is_instance_valid(_mentor_body):
		_mentor_body.set_active(true)

func _open_python_lab() -> void:
	if ui == null or python_lab == null:
		return
	if ui.is_menu_visible():
		_python_lab_return_screen = "menu"
	elif ui.is_tutorial_visible():
		_python_lab_return_screen = "tutorial"
	else:
		_python_lab_return_screen = "hud"
	player.set_enabled(false)
	player.set_talking(true)
	if is_instance_valid(_mentor_body):
		_mentor_body.set_active(false)
	ui.hide()
	python_lab.show_lab()

func _on_python_lab_closed() -> void:
	if ui == null:
		return
	ui.show()
	match _python_lab_return_screen:
		"menu":
			ui.show_menu()
			player.set_enabled(false)
		"tutorial":
			ui.show_tutorial()
			player.set_enabled(false)
		_:
			ui.show_hud()
			player.set_enabled(true)
	player.set_talking(false)
	if _python_lab_return_screen == "hud" and is_instance_valid(_mentor_body):
		_mentor_body.set_active(true)

func _open_mentor_dialogue() -> void:
	if ui == null or player == null:
		return
	if current_world_id == 0 and not ProgressStore.start_starter_quest():
		ui.set_status(_localized("starter_quest_save_failed", "تعذر حفظ بداية المهمة. حاول مرة أخرى."))
		return
	player.set_enabled(false)
	player.set_talking(true)
	if is_instance_valid(_mentor_body):
		_mentor_body.set_active(false)
	ui.show_mentor_dialogue(current_world_id)

func _open_lesson() -> void:
	if ui == null:
		return
	player.set_enabled(false)
	_mentor_body.set_active(false)
	player.set_talking(true)
	ui.show_lesson(current_world_id)

func _on_lesson_submitted(world_id: int, steps: Array[String]) -> void:
	if _lesson_submission_pending:
		return
	var result := LessonEngine.evaluate(world_id, steps, ProgressStore.language)
	ui.set_lesson_feedback(String(result.message), bool(result.ok))
	if not bool(result.ok):
		audio.call("play_sfx", "error")
		return
	var already_completed := ProgressStore.completed_worlds.has(world_id)
	if not ProgressStore.complete_world(world_id, int(result.stars)):
		ui.set_lesson_feedback(_localized("lesson_progress_save_failed", "تم حل التحدي، لكن تعذر حفظ تقدمك. حاول مرة أخرى."), false)
		audio.call("play_sfx", "error")
		return
	if already_completed:
		ui.set_lesson_feedback(_localized("challenge_already_completed", "Challenge completed again. No additional rewards were granted."), true)
		return
	_lesson_submission_pending = true
	var submission_sequence := _lesson_submission_sequence
	_update_portals()
	player.celebrate()
	audio.call("play_sfx", "success")
	await get_tree().create_timer(1.2).timeout
	if submission_sequence != _lesson_submission_sequence or not ui.is_lesson_visible():
		_lesson_submission_pending = false
		return
	ui.show_reward()
	player.set_enabled(false)
	player.set_talking(false)
	if is_instance_valid(_mentor_body):
		_mentor_body.set_active(false)

func _on_settings_changed(key: String, value: Variant) -> void:
	if not ProgressStore.set_preference(key, value):
		ui.set_status(_localized("settings_save_failed", "تعذر حفظ الإعداد. تحقق من مساحة التخزين."))
		return
	if key == "sound_enabled" and audio != null:
		audio.call("set_music_enabled", bool(value))

func _localized(key: String, fallback: String) -> String:
	return ui.translate_text(key, fallback) if ui != null else fallback

func _on_player_health_changed(health: int) -> void:
	if ui != null:
		ui.set_health(health, PlayerController.MAX_HEALTH)


func _on_player_died() -> void:
	if player == null:
		return
	player.set_enabled(false)
	if ui != null:
		ui.set_status(_localized("player_defeated", "انتهت المحاولة. ستعود إلى نقطة البداية بعد لحظات."))
	await get_tree().create_timer(2.0).timeout
	if not is_instance_valid(player):
		return
	player.global_position = PLAYER_START_POSITION
	player.velocity = Vector3.ZERO
	player.restore_health()
	player.set_enabled(ui != null and ui.is_hud_visible())
	if is_instance_valid(_mentor_body):
		_mentor_body.set_active(true)
	if ui != null:
		ui.set_status(_localized("player_respawned", "عدت إلى نقطة البداية واستُعيدت صحتك."))


func _on_level_up(_previous_level: int, new_level: int) -> void:
	var message := _localized("level_up_message", "ارتقيت إلى المستوى %d!")
	ui.set_status(message % new_level)

func _refresh_hud(_world_id: int) -> void:
	if ui != null:
		ui.refresh(current_world_id)

func _ensure_map_input() -> void:
	if not InputMap.has_action("open_atlas"):
		InputMap.add_action("open_atlas")
		var event := InputEventKey.new()
		event.physical_keycode = KEY_M
		InputMap.action_add_event("open_atlas", event)
