extends Node3D
## Small, art-directed academy courtyard built from lightweight meshes for V1.

func _ready() -> void:
	_style_ground()
	_add_environment()
	_add_stone_path()
	_add_portal()
	_add_towers()
	_add_trees()
	_add_spawn_marker()

func _material(color: Color, metallic: float = 0.0, roughness: float = 0.7, glow: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	if glow:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 1.6
	return material

func _mesh(parent: Node3D, resource: Mesh, position: Vector3, material: Material, scale: Vector3 = Vector3.ONE, rotation: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = resource
	instance.position = position
	instance.scale = scale
	instance.rotation = rotation
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _style_ground() -> void:
	var ground := get_node_or_null("Ground/GroundMesh") as MeshInstance3D
	if ground != null:
		ground.material_override = _material(Color("#1d3550"), 0.12, 0.86)
	var light := get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if light != null:
		light.light_color = Color("#d7e8ff")
		light.light_energy = 1.15
		light.shadow_enabled = true

func _add_environment() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("#09172d")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#8ba9dc")
	environment.ambient_light_energy = 0.55
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_light_color = Color("#1a3155")
	environment.fog_density = 0.006
	world_environment.environment = environment
	add_child(world_environment)

func _add_stone_path() -> void:
	var stone := _material(Color("#526781"), 0.05, 0.92)
	var edge := _material(Color("#243e5e"), 0.1, 0.8)
	for row in range(9):
		for column in range(3):
			var tile := BoxMesh.new()
			tile.size = Vector3(2.5, 0.16, 2.0)
			var x := (column - 1) * 2.7
			var z := 5.0 - row * 2.0
			_mesh(self, tile, Vector3(x, -0.04, z), stone if (row + column) % 3 != 0 else edge)

func _add_portal() -> void:
	var gold := _material(Color("#c98d3c"), 0.7, 0.28)
	var cyan := _material(Color("#16cbe8"), 0.4, 0.22, true)
	var dark := _material(Color("#142846"), 0.65, 0.32)
	var pillar_mesh := CylinderMesh.new()
	pillar_mesh.top_radius = 0.34
	pillar_mesh.bottom_radius = 0.48
	pillar_mesh.height = 3.5
	_mesh(self, pillar_mesh, Vector3(-2.15, 1.75, -14), gold)
	_mesh(self, pillar_mesh, Vector3(2.15, 1.75, -14), gold)
	var lintel := BoxMesh.new()
	lintel.size = Vector3(4.8, 0.34, 0.48)
	_mesh(self, lintel, Vector3(0, 3.55, -14), gold)
	var core := SphereMesh.new()
	core.radius = 1.7
	core.height = 3.5
	_mesh(self, core, Vector3(0, 1.8, -14), cyan, Vector3(1.0, 1.0, 0.10))
	var pedestal := BoxMesh.new()
	pedestal.size = Vector3(5.8, 0.36, 1.5)
	_mesh(self, pedestal, Vector3(0, 0.0, -14), dark)
	var jewel := BoxMesh.new()
	jewel.size = Vector3(0.5, 0.5, 0.5)
	_mesh(self, jewel, Vector3(0, 4.1, -14), cyan, Vector3.ONE, Vector3(0.7, 0.7, 0.7))

func _add_towers() -> void:
	var stone := _material(Color("#3a5276"), 0.24, 0.55)
	var roof := _material(Color("#172c4d"), 0.45, 0.35)
	for position in [Vector3(-11, 2.2, -9), Vector3(11, 2.2, -9), Vector3(-12, 2.2, 8), Vector3(12, 2.2, 8)]:
		var tower := CylinderMesh.new()
		tower.top_radius = 1.0
		tower.bottom_radius = 1.35
		tower.height = 4.4
		_mesh(self, tower, position, stone)
		var roof_mesh := CylinderMesh.new()
		roof_mesh.top_radius = 0.0
		roof_mesh.bottom_radius = 1.4
		roof_mesh.height = 2.2
		_mesh(self, roof_mesh, position + Vector3(0, 3.2, 0), roof)

func _add_trees() -> void:
	var trunk_material := _material(Color("#765338"), 0.0, 0.9)
	var leaf_material := _material(Color("#28765f"), 0.0, 0.9)
	for position in [Vector3(-7, 0, -2), Vector3(7, 0, -2), Vector3(-8, 0, 5), Vector3(8, 0, 5), Vector3(-7, 0, -10), Vector3(7, 0, -10)]:
		var trunk := CylinderMesh.new()
		trunk.top_radius = 0.18
		trunk.bottom_radius = 0.28
		trunk.height = 2.0
		_mesh(self, trunk, position + Vector3(0, 1, 0), trunk_material)
		var crown := SphereMesh.new()
		crown.radius = 1.15
		crown.height = 2.2
		_mesh(self, crown, position + Vector3(0, 2.6, 0), leaf_material)

func _add_spawn_marker() -> void:
	var marker := Marker3D.new()
	marker.name = "SpawnPoint"
	marker.position = Vector3(0, 0.98, 7)
	add_child(marker)
