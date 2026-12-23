
extends CharacterBody3D

signal attack_landed(direction_name: String)
signal combat_status_changed(message: String)

const WALK_SPEED := 4.8
const CAMERA_SENSITIVITY := 0.0032
const TOUCH_JOYSTICK_RADIUS := 105.0
const FIGHT_CURSOR_RADIUS := 78.0
const ATTACK_THRESHOLD := 25.0

var camera: Camera3D
var sword_pivot: Node3D
var target: Node3D

var focus_enabled := false
var yaw := 0.0
var pitch := -0.035

var mobile_move := Vector2.ZERO

var mouse_camera_active := false
var mouse_attack_active := false
var mouse_attack_origin := Vector2.ZERO
var mouse_attack_delta := Vector2.ZERO

var move_touch_id := -1
var fight_touch_id := -1
var camera_touch_id := -1

var move_touch_origin := Vector2.ZERO
var move_touch_position := Vector2.ZERO
var fight_touch_origin := Vector2.ZERO
var fight_touch_delta := Vector2.ZERO
var camera_touch_last := Vector2.ZERO

var attack_locked := false
var current_attack := ""

var guard_active := false
var guard_direction := Vector2.ZERO
var prepared_stance := Vector2.ZERO
var guard_tween: Tween

var sword_neutral_position := Vector3(0.43, -0.34, -0.62)


func _ready() -> void:
	_build_body()
	_build_camera_and_sword()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _build_body() -> void:
	var capsule := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()

	shape.radius = 0.34
	shape.height = 1.75

	capsule.shape = shape
	capsule.position.y = 0.88

	add_child(capsule)
	floor_snap_length = 0.25


func _build_camera_and_sword() -> void:
	camera = Camera3D.new()
	camera.name = "FirstPersonCamera"
	camera.position = Vector3(0, 1.58, 0)
	camera.current = true
	camera.fov = 78.0
	add_child(camera)

	var hand_material := _material(Color(0.20, 0.22, 0.25), 0.65, 0.25)
	var glove_material := _material(Color(0.18, 0.13, 0.09), 0.2, 0.0)

	sword_pivot = Node3D.new()
	sword_pivot.name = "SwordPivot"
	sword_pivot.position = sword_neutral_position
	camera.add_child(sword_pivot)

	_add_capsule(sword_pivot, Vector3(0.02, -0.12, 0.20), 0.095, 0.43, hand_material, Vector3(-0.45, 0.0, -0.25))
	_add_sphere(sword_pivot, Vector3(0.02, -0.02, -0.02), Vector3(0.15, 0.13, 0.15), glove_material)

	_add_capsule(sword_pivot, Vector3(-0.12, -0.22, 0.30), 0.075, 0.34, hand_material, Vector3(-0.25, 0.0, 0.25))
	_add_sphere(sword_pivot, Vector3(-0.10, -0.10, 0.09), Vector3(0.13, 0.12, 0.13), glove_material)

	_add_cylinder(sword_pivot, Vector3(0.00, 0.00, -0.12), 0.035, 0.32, glove_material, Vector3(90, 0, 0))
	_add_sphere(sword_pivot, Vector3(0.00, 0.00, 0.07), Vector3(0.09, 0.09, 0.09), _material(Color(0.55, 0.48, 0.34), 0.35, 0.6))

	_add_box(sword_pivot, Vector3(0.00, 0.00, -0.31), Vector3(0.48, 0.055, 0.075), _material(Color(0.48, 0.43, 0.34), 0.25, 0.65))
	_add_box(sword_pivot, Vector3(0.00, 0.00, -0.88), Vector3(0.105, 0.055, 1.12), _material(Color(0.72, 0.76, 0.79), 0.22, 0.82))
	_add_box(sword_pivot, Vector3(0.00, 0.034, -0.88), Vector3(0.035, 0.008, 1.02), _material(Color(0.91, 0.92, 0.91), 0.18, 0.9))


func _physics_process(delta: float) -> void:
	var keyboard_input := Input.get_vector(
		"move_left",
		"move_right",
		"move_forward",
		"move_backward"
	)

	var movement_input := keyboard_input

	if mobile_move.length() > 0.08:
		movement_input = mobile_move

	var move_direction := (
		global_transform.basis
		* Vector3(movement_input.x, 0, movement_input.y)
	).normalized()

	if move_direction.length() > 0.01:
		velocity.x = move_direction.x * WALK_SPEED
		velocity.z = move_direction.z * WALK_SPEED
	else:
		velocity.x = move_toward(velocity.x, 0.0, WALK_SPEED * 7.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, WALK_SPEED * 7.0 * delta)

	if not is_on_floor():
		velocity.y -= 20.0 * delta
	else:
		velocity.y = -0.1

	move_and_slide()

	if focus_enabled and is_instance_valid(target):
		var to_target := target.global_position - global_position
		to_target.y = 0

		if to_target.length() > 0.01:
			var wanted_yaw := atan2(-to_target.x, -to_target.z)
			yaw = lerp_angle(yaw, wanted_yaw, minf(delta * 7.5, 1.0))
			rotation.y = yaw
			camera.rotation.x = pitch


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("focus_enemy"):
		toggle_focus()
		get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			mouse_camera_active = event.pressed
			return

		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				mouse_attack_active = true
				mouse_attack_origin = event.position
				mouse_attack_delta = Vector2.ZERO
				_update_guard(Vector2.ZERO)
			else:
				if mouse_attack_active:
					mouse_attack_active = false
					_perform_attack(mouse_attack_delta)
			return

	if event is InputEventMouseMotion:
		if mouse_camera_active and not focus_enabled:
			_rotate_camera(event.relative)

		if mouse_attack_active:
			mouse_attack_delta = event.position - mouse_attack_origin
			_update_guard(mouse_attack_delta)

		return

	if event is InputEventScreenTouch:
		if event.pressed:
			_start_touch(event.index, event.position)
		else:
			_end_touch(event.index)
		return

	if event is InputEventScreenDrag:
		_update_touch(event.index, event.position, event.relative)


func _start_touch(index: int, pos: Vector2) -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var joystick_center := Vector2(viewport_size.x * 0.15, viewport_size.y * 0.79)
	var fight_center := Vector2(viewport_size.x * 0.83, viewport_size.y * 0.79)

	if move_touch_id == -1 and pos.distance_to(joystick_center) <= TOUCH_JOYSTICK_RADIUS * 1.5:
		move_touch_id = index
		move_touch_origin = joystick_center
		move_touch_position = pos
		_update_mobile_move()

	elif fight_touch_id == -1 and pos.distance_to(fight_center) <= FIGHT_CURSOR_RADIUS * 1.35:
		fight_touch_id = index
		fight_touch_origin = pos
		fight_touch_delta = Vector2.ZERO
		_update_guard(Vector2.ZERO)

	else:
		if camera_touch_id == -1:
			camera_touch_id = index
			camera_touch_last = pos


func _update_touch(index: int, pos: Vector2, relative: Vector2) -> void:
	if index == move_touch_id:
		move_touch_position = pos
		_update_mobile_move()

	elif index == fight_touch_id:
		fight_touch_delta = pos - fight_touch_origin
		_update_guard(fight_touch_delta)

	elif index == camera_touch_id:
		if not focus_enabled:
			_rotate_camera(relative)

		camera_touch_last = pos


func _end_touch(index: int) -> void:
	if index == move_touch_id:
		move_touch_id = -1
		mobile_move = Vector2.ZERO

	elif index == fight_touch_id:
		fight_touch_id = -1
		_perform_attack(fight_touch_delta)

	elif index == camera_touch_id:
		camera_touch_id = -1


func _update_mobile_move() -> void:
	var offset := move_touch_position - move_touch_origin

	mobile_move = (
		Vector2(offset.x, offset.y)
		.limit_length(TOUCH_JOYSTICK_RADIUS)
		/ TOUCH_JOYSTICK_RADIUS
	)


func _rotate_camera(relative: Vector2) -> void:
	yaw -= relative.x * CAMERA_SENSITIVITY
	pitch = clampf(pitch - relative.y * CAMERA_SENSITIVITY, -1.05, 0.75)

	rotation.y = yaw
	camera.rotation.x = pitch


func _perform_attack(delta_vector: Vector2) -> void:
	if attack_locked:
		return

	guard_active = false
	prepared_stance = Vector2.ZERO

	if guard_tween and guard_tween.is_running():
		guard_tween.kill()

	var direction_name := "Pierce"
	var normalized := Vector2.ZERO

	if delta_vector.length() >= ATTACK_THRESHOLD:
		normalized = delta_vector.normalized()
		direction_name = _classify_attack(normalized)

	_start_attack_animation(direction_name, normalized)


func _classify_attack(direction: Vector2) -> String:
	var angle := atan2(direction.y, direction.x)
	var sector := int(round(angle / (PI / 4.0)))

	match posmod(sector, 8):
		0:
			return "Right"
		1:
			return "Bottom right"
		2:
			return "Bottom"
		3:
			return "Bottom left"
		4:
			return "Left"
		5:
			return "Top left"
		6:
			return "Top"
		7:
			return "Top right"

	return "Pierce"


func _start_attack_animation(direction_name: String, _swipe: Vector2) -> void:
	attack_locked = true
	current_attack = direction_name

	combat_status_changed.emit("ATTACK: " + direction_name.to_upper())

	var target_rotation := Vector3.ZERO
	var windup_rotation := Vector3.ZERO
	var strike_rotation := Vector3.ZERO
	var horizontal_sweep := false

	match direction_name:
		"Right":
			horizontal_sweep = true
			windup_rotation = Vector3(0.0, -1.15, 0.0)
			strike_rotation = Vector3(0.0, 1.15, 0.0)

		"Left":
			horizontal_sweep = true
			windup_rotation = Vector3(0.0, 1.15, 0.0)
			strike_rotation = Vector3(0.0, -1.15, 0.0)

		"Top":
			target_rotation = Vector3(-2.0, 0.0, -0.25)
		"Bottom":
			target_rotation = Vector3(1.8, 0.0, 0.3)
		"Top left":
			target_rotation = Vector3(-1.5, -1.5, -1.5)
		"Top right":
			target_rotation = Vector3(-1.5, 1.5, 1.5)
		"Bottom left":
			target_rotation = Vector3(1.5, -1.5, -1.3)
		"Bottom right":
			target_rotation = Vector3(1.5, 1.5, 1.3)
		"Pierce":
			target_rotation = Vector3(-0.1, 0.0, 0.0)

	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)

	if horizontal_sweep:
		tween.tween_property(sword_pivot, "rotation", windup_rotation, 0.12)

		tween.set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(sword_pivot, "rotation", strike_rotation, 0.18)

		tween.tween_callback(_try_hit_dummy.bind(direction_name))
	else:
		tween.tween_property(sword_pivot, "rotation", target_rotation, 0.16)
		tween.tween_callback(_try_hit_dummy.bind(direction_name)).set_delay(0.02)

	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(sword_pivot, "rotation", Vector3.ZERO, 0.42)

	tween.tween_callback(_finish_attack)


func _try_hit_dummy(direction_name: String) -> void:
	if not is_instance_valid(target):
		return

	var to_dummy := target.global_position + Vector3.UP * 1.0 - camera.global_position
	var distance := to_dummy.length()

	var forward := -camera.global_transform.basis.z
	var alignment := forward.dot(to_dummy.normalized())

	if distance <= 4.6 and alignment >= 0.55:
		attack_landed.emit(direction_name)
		combat_status_changed.emit("HIT!  " + direction_name.to_upper())
	else:
		combat_status_changed.emit("MISS  " + direction_name.to_upper())


func _finish_attack() -> void:
	attack_locked = false
	current_attack = ""

	combat_status_changed.emit("READY")

	if prepared_stance.length() > 0.01:
		_animate_guard_pose(prepared_stance)
	else:
		guard_active = false


func _update_guard(direction: Vector2) -> void:
	guard_direction = direction.limit_length(100.0) / 100.0
	prepared_stance = guard_direction

	if attack_locked:
		return

	guard_active = true
	_animate_guard_pose(guard_direction)


func _animate_guard_pose(direction: Vector2) -> void:
	# Horizontal: inverted to correct left/right.
	# Vertical: restored to the original working signs.
	var target_rotation := Vector3(
		-direction.y * 0.65,
		-direction.x * 0.65,
		-direction.x * 0.45
	)

	if guard_tween and guard_tween.is_running():
		guard_tween.kill()

	guard_tween = create_tween()
	guard_tween.set_trans(Tween.TRANS_CUBIC)
	guard_tween.set_ease(Tween.EASE_OUT)

	guard_tween.tween_property(
		sword_pivot,
		"rotation",
		target_rotation,
		0.12
	)


func toggle_focus() -> void:
	focus_enabled = not focus_enabled

	if focus_enabled and is_instance_valid(target):
		var to_target := target.global_position - global_position
		to_target.y = 0

		if to_target.length() > 0.01:
			yaw = atan2(-to_target.x, -to_target.z)
			rotation.y = yaw

	combat_status_changed.emit("FOCUS ON" if focus_enabled else "FOCUS OFF")


func set_target(node: Node3D) -> void:
	target = node


func _material(color: Color, roughness: float, metallic: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material


func _add_box(parent: Node3D, pos: Vector3, dimensions: Vector3, material: Material) -> void:
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = material
	parent.add_child(instance)


func _add_sphere(parent: Node3D, pos: Vector3, dimensions: Vector3, material: Material) -> void:
	var instance := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	instance.mesh = mesh
	instance.scale = dimensions
	instance.position = pos
	instance.material_override = material
	parent.add_child(instance)


func _add_capsule(parent: Node3D, pos: Vector3, radius: float, height: float, material: Material, degrees: Vector3) -> void:
	var instance := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	instance.mesh = mesh
	instance.position = pos
	instance.rotation_degrees = degrees
	instance.material_override = material
	parent.add_child(instance)


func _add_cylinder(parent: Node3D, pos: Vector3, radius: float, height: float, material: Material, degrees: Vector3) -> void:
	var instance := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	instance.mesh = mesh
	instance.position = pos
	instance.rotation_degrees = degrees
	instance.material_override = material
	parent.add_child(instance)
