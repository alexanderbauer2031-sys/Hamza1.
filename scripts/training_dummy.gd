extends Node3D

var max_health := 100
var health := 100
var defeated := false
var visual_root: Node3D
var hit_tween: Tween

func _ready() -> void:
	_build_model()

func _build_model() -> void:
	visual_root = Node3D.new()
	visual_root.name = "DummyVisual"
	add_child(visual_root)
	var wood := _mat(Color(0.39, 0.24, 0.13))
	var dark_wood := _mat(Color(0.22, 0.13, 0.075))
	var rope := _mat(Color(0.58, 0.48, 0.31))
	var target_paint := _mat(Color(0.55, 0.12, 0.08))

	_add_cylinder(Vector3(0, 0.78, 0), 0.13, 1.55, dark_wood)
	_add_sphere(Vector3(0, 1.65, 0), Vector3(0.43, 0.43, 0.38), wood)
	_add_box(Vector3(0, 1.10, 0), Vector3(0.78, 0.18, 0.22), wood)
	_add_cylinder(Vector3(0, 0.08, 0), 0.62, 0.16, dark_wood)
	_add_box(Vector3(0, 1.16, -0.13), Vector3(0.36, 0.42, 0.035), target_paint)
	_add_box(Vector3(0, 1.16, -0.155), Vector3(0.055, 0.42, 0.02), rope)
	_add_box(Vector3(0, 1.16, -0.17), Vector3(0.36, 0.055, 0.02), rope)
	_add_box(Vector3(-0.25, 1.10, 0), Vector3(0.09, 0.45, 0.09), dark_wood)
	_add_box(Vector3(0.25, 1.10, 0), Vector3(0.09, 0.45, 0.09), dark_wood)

func take_hit(damage: int) -> void:
	if defeated:
		return
	health = maxi(health - damage, 0)
	if hit_tween and hit_tween.is_running():
		hit_tween.kill()
	visual_root.rotation.z = 0
	hit_tween = create_tween()
	hit_tween.tween_property(visual_root, "rotation:z", 0.16, 0.07)
	hit_tween.tween_property(visual_root, "rotation:z", 0.0, 0.18)
	if health <= 0:
		defeated = true
		_respawn_sequence()

func _respawn_sequence() -> void:
	var fall := create_tween()
	fall.set_parallel(true)
	fall.tween_property(visual_root, "rotation:x", 1.35, 0.35)
	fall.tween_property(visual_root, "position:y", -0.35, 0.35)
	await fall.finished
	visible = false
	await get_tree().create_timer(1.6).timeout
	health = max_health
	visual_root.rotation = Vector3.ZERO
	visual_root.position = Vector3.ZERO
	visible = true
	defeated = false

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.95
	return material

func _add_box(pos: Vector3, dimensions: Vector3, material: Material) -> void:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = material
	visual_root.add_child(instance)

func _add_sphere(pos: Vector3, dimensions: Vector3, material: Material) -> void:
	var instance := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	instance.mesh = mesh
	instance.scale = dimensions
	instance.position = pos
	instance.material_override = material
	visual_root.add_child(instance)

func _add_cylinder(pos: Vector3, radius: float, height: float, material: Material) -> void:
	var instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = material
	visual_root.add_child(instance)
