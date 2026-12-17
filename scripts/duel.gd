extends Node3D

const PlayerController = preload("res://scripts/player_controller.gd")
const TrainingDummy = preload("res://scripts/training_dummy.gd")
const DuelHUD = preload("res://scripts/duel_hud.gd")

var player: CharacterBody3D
var dummy: Node3D
var hud: Control
var health_label: Label
var status_label: Label

func _ready() -> void:
	_build_world()
	_build_dummy()
	_build_player()
	_build_hud()
	player.set_target(dummy)
	player.attack_landed.connect(_on_attack_landed)

func _process(_delta: float) -> void:
	if is_instance_valid(dummy) and is_instance_valid(health_label):
		health_label.text = "DUMMY  %d / %d" % [dummy.health, dummy.max_health]

func _build_world() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.sky.sky_material = ProceduralSkyMaterial.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.55, 0.60, 0.68)
	environment.ambient_light_energy = 0.65
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = environment
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

	var floor_body := StaticBody3D.new()
	floor_body.name = "ArenaFloor"
	add_child(floor_body)
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(18, 18)
	floor_mesh.mesh = plane
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.32, 0.32, 0.30)
	floor_mat.roughness = 1.0
	floor_mesh.material_override = floor_mat
	floor_body.add_child(floor_mesh)
	var floor_collision := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(18, 0.25, 18)
	floor_collision.shape = floor_shape
	floor_collision.position.y = -0.13
	floor_body.add_child(floor_collision)

	# Simple stone paving tiles give the arena readable scale and texture.
	for tile_x in range(12):
		for tile_z in range(12):
			var tile := MeshInstance3D.new()
			var tile_mesh := BoxMesh.new()
			tile_mesh.size = Vector3(1.46, 0.055, 1.46)
			tile.mesh = tile_mesh
			tile.position = Vector3(-8.25 + tile_x * 1.5, 0.035, -8.25 + tile_z * 1.5)
			var shade := 0.30 + float((tile_x * 7 + tile_z * 3) % 5) * 0.012
			tile.material_override = _stone_material(Color(shade, shade + 0.005, shade + 0.01))
			floor_body.add_child(tile)

	# Low stone perimeter, corner towers and simple medieval details.
	for side in 4:
		var wall := MeshInstance3D.new()
		var wall_mesh := BoxMesh.new()
		wall_mesh.size = Vector3(18, 3.0, 0.55) if side < 2 else Vector3(0.55, 3.0, 18)
		wall.mesh = wall_mesh
		wall.position = Vector3(0, 1.5, -9 if side == 0 else (9 if side == 1 else 0)) if side < 2 else Vector3(-9 if side == 2 else 9, 1.5, 0)
		wall.material_override = _stone_material(Color(0.36, 0.37, 0.38))
		add_child(wall)
		var wall_body := StaticBody3D.new()
		wall_body.position = wall.position
		add_child(wall_body)
		var wall_col := CollisionShape3D.new()
		var wall_shape := BoxShape3D.new()
		wall_shape.size = wall_mesh.size
		wall_col.shape = wall_shape
		wall_body.add_child(wall_col)

	for x in [-7.8, 7.8]:
		for z in [-7.8, 7.8]:
			_add_box(Vector3(x, 2.0, z), Vector3(1.0, 4.0, 1.0), Color(0.28, 0.29, 0.30))
			_add_box(Vector3(x, 4.15, z), Vector3(1.25, 0.35, 1.25), Color(0.40, 0.36, 0.30))

	# Training posts and a simple banner at the far end.
	_add_box(Vector3(-5.0, 1.4, -8.55), Vector3(0.18, 2.8, 0.18), Color(0.25, 0.18, 0.12))
	_add_box(Vector3(-5.0, 2.35, -8.43), Vector3(1.2, 1.0, 0.08), Color(0.42, 0.12, 0.10))
	_add_box(Vector3(5.0, 1.4, -8.55), Vector3(0.18, 2.8, 0.18), Color(0.25, 0.18, 0.12))
	_add_box(Vector3(5.0, 2.35, -8.43), Vector3(1.2, 1.0, 0.08), Color(0.12, 0.20, 0.36))

func _build_dummy() -> void:
	dummy = TrainingDummy.new()
	dummy.position = Vector3(0, 0, -4.5)
	add_child(dummy)

func _build_player() -> void:
	player = PlayerController.new()
	player.position = Vector3(0, 0, 2.2)
	add_child(player)

func _build_hud() -> void:
	hud = DuelHUD.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(hud)

	var info := Label.new()
	info.text = "WASD move  |  RMB drag: camera  |  LMB drag: attack  |  F: focus"
	info.position = Vector2(18, 14)
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.add_theme_font_size_override("font_size", 16)
	info.add_theme_color_override("font_color", Color(0.92, 0.90, 0.83))
	hud.add_child(info)

	health_label = Label.new()
	health_label.text = "DUMMY  100 / 100"
	health_label.position = Vector2(18, 42)
	health_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	health_label.add_theme_font_size_override("font_size", 20)
	health_label.add_theme_color_override("font_color", Color(0.96, 0.83, 0.60))
	hud.add_child(health_label)

	status_label = Label.new()
	status_label.text = "READY"
	status_label.position = Vector2(18, 70)
	status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	status_label.add_theme_font_size_override("font_size", 15)
	status_label.add_theme_color_override("font_color", Color(0.75, 0.85, 0.78))
	hud.add_child(status_label)
	player.combat_status_changed.connect(func(message: String): status_label.text = message)

	var focus_button := Button.new()
	focus_button.text = "FOCUS  [F]"
	focus_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	focus_button.position = Vector2(-170, 18)
	focus_button.size = Vector2(150, 44)
	focus_button.add_theme_font_size_override("font_size", 16)
	focus_button.pressed.connect(player.toggle_focus)
	hud.add_child(focus_button)

func _on_attack_landed(_direction_name: String) -> void:
	if is_instance_valid(dummy):
		dummy.take_hit(20)

func _add_box(pos: Vector3, dimensions: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh_instance.mesh = box
	mesh_instance.position = pos
	mesh_instance.material_override = _stone_material(color)
	add_child(mesh_instance)

func _stone_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	material.metallic = 0.0
	return material
