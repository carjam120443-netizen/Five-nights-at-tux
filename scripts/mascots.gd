extends RefCounted

const IDLE_SCRIPT = preload("res://scripts/mascot_idle.gd")

static func create_mascot(kind: String) -> Node3D:
	var root := Node3D.new()
	root.name = kind.capitalize()
	root.set_script(IDLE_SCRIPT)

	match kind.to_lower():
		"tux":
			_build_tux(root)
		"gnu":
			_build_gnu(root)
		"beastie":
			_build_beastie(root)
		"glenda":
			_build_glenda(root)
		_:
			_build_tux(root)
	return root

static func _mat(color: Color, roughness := 1.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

static func _sphere(parent: Node3D, part_name: String, at: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = part_name
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 8
	mesh.rings = 4
	instance.mesh = mesh
	instance.position = at
	instance.scale = size
	instance.material_override = _mat(color)
	parent.add_child(instance)
	return instance

static func _cone(parent: Node3D, part_name: String, at: Vector3, radius: float, height: float, color: Color, angle := Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = part_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.015
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 6
	instance.mesh = mesh
	instance.position = at
	instance.rotation = angle
	instance.material_override = _mat(color)
	parent.add_child(instance)
	return instance

static func _capsule(parent: Node3D, part_name: String, at: Vector3, size: Vector3, color: Color, angle := Vector3.ZERO) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = part_name
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.5
	mesh.radial_segments = 6
	mesh.rings = 3
	instance.mesh = mesh
	instance.position = at
	instance.scale = size
	instance.rotation = angle
	instance.material_override = _mat(color)
	parent.add_child(instance)
	return instance

static func _eyes(parent: Node3D, y: float, z: float, spacing: float, eye_color := Color.WHITE) -> void:
	for side in [-1.0, 1.0]:
		_sphere(parent, "Eye", Vector3(side * spacing, y, z), Vector3(0.14, 0.17, 0.08), eye_color)
		_sphere(parent, "Pupil", Vector3(side * spacing, y - 0.01, z - 0.065), Vector3(0.055, 0.085, 0.035), Color(0.025, 0.025, 0.03))

static func _build_tux(root: Node3D) -> void:
	var black := Color(0.035, 0.045, 0.06)
	var orange := Color(1.0, 0.43, 0.055)
	_sphere(root, "Tux body", Vector3(0, 0.78, 0), Vector3(1.12, 1.45, 0.86), black)
	_sphere(root, "White belly", Vector3(0, 0.78, -0.31), Vector3(0.78, 1.12, 0.30), Color(0.91, 0.92, 0.88))
	_sphere(root, "Tux head", Vector3(0, 1.53, -0.03), Vector3(0.88, 0.78, 0.78), black)
	_eyes(root, 1.62, -0.395, 0.18)
	_sphere(root, "Beak", Vector3(0, 1.40, -0.53), Vector3(0.27, 0.16, 0.22), orange)
	for side in [-1.0, 1.0]:
		_sphere(root, "Flipper", Vector3(side * 0.55, 0.72, -0.02), Vector3(0.27, 0.76, 0.34), black).rotation.z = side * -0.22
		_sphere(root, "Foot", Vector3(side * 0.28, 0.12, -0.16), Vector3(0.42, 0.16, 0.48), orange)

static func _build_gnu(root: Node3D) -> void:
	var fur := Color(0.48, 0.34, 0.22)
	var cream := Color(0.78, 0.67, 0.49)
	_sphere(root, "GNU body", Vector3(0, 0.82, 0.08), Vector3(1.25, 0.82, 0.68), fur)
	for side in [-1.0, 1.0]:
		_capsule(root, "Leg", Vector3(side * 0.38, 0.35, -0.05), Vector3(0.20, 0.72, 0.20), fur)
		_sphere(root, "Hoof", Vector3(side * 0.38, 0.08, -0.08), Vector3(0.25, 0.14, 0.25), Color(0.16, 0.12, 0.10))
	_sphere(root, "GNU neck", Vector3(0, 1.18, -0.28), Vector3(0.60, 0.75, 0.54), fur)
	_sphere(root, "GNU head", Vector3(0, 1.55, -0.53), Vector3(0.67, 0.62, 0.62), cream)
	_eyes(root, 1.62, -0.82, 0.18)
	_sphere(root, "Muzzle", Vector3(0, 1.37, -0.88), Vector3(0.42, 0.25, 0.22), Color(0.88, 0.79, 0.65))
	_cone(root, "Left horn", Vector3(-0.25, 2.02, -0.48), 0.12, 0.48, Color(0.86, 0.82, 0.68), Vector3(0, 0, 0.30))
	_cone(root, "Right horn", Vector3(0.25, 2.02, -0.48), 0.12, 0.48, Color(0.86, 0.82, 0.68), Vector3(0, 0, -0.30))
	_sphere(root, "Beard", Vector3(0, 1.12, -0.77), Vector3(0.22, 0.32, 0.22), fur)

static func _build_beastie(root: Node3D) -> void:
	var red := Color(0.66, 0.075, 0.055)
	var dark := Color(0.20, 0.025, 0.025)
	_sphere(root, "Beastie body", Vector3(0, 0.82, 0.05), Vector3(0.92, 1.25, 0.72), red)
	_sphere(root, "Beastie head", Vector3(0, 1.58, -0.08), Vector3(0.78, 0.72, 0.68), red)
	_eyes(root, 1.66, -0.405, 0.19, Color(1.0, 0.72, 0.18))
	_cone(root, "Left horn", Vector3(-0.28, 2.12, -0.05), 0.16, 0.46, dark, Vector3(0, 0, 0.48))
	_cone(root, "Right horn", Vector3(0.28, 2.12, -0.05), 0.16, 0.46, dark, Vector3(0, 0, -0.48))
	for side in [-1.0, 1.0]:
		_capsule(root, "Leg", Vector3(side * 0.28, 0.24, 0.03), Vector3(0.24, 0.55, 0.24), red)
		_sphere(root, "Foot", Vector3(side * 0.28, 0.08, -0.08), Vector3(0.34, 0.15, 0.38), dark)
	_sphere(root, "Tail base", Vector3(0.48, 0.78, 0.38), Vector3(0.18, 0.18, 0.42), red)
	_sphere(root, "Tail tip", Vector3(0.66, 0.90, 0.64), Vector3(0.13, 0.13, 0.16), dark)

static func _build_glenda(root: Node3D) -> void:
	var pink := Color(0.82, 0.48, 0.58)
	var pale := Color(0.96, 0.82, 0.83)
	_sphere(root, "Glenda body", Vector3(0, 0.72, 0.04), Vector3(0.92, 1.08, 0.68), pink)
	_sphere(root, "Glenda head", Vector3(0, 1.50, -0.12), Vector3(0.80, 0.78, 0.68), pink)
	_capsule(root, "Left ear", Vector3(-0.22, 2.12, -0.12), Vector3(0.25, 1.05, 0.22), pink, Vector3(0, 0, 0.12))
	_capsule(root, "Right ear", Vector3(0.22, 2.12, -0.12), Vector3(0.25, 1.05, 0.22), pink, Vector3(0, 0, -0.12))
	_eyes(root, 1.58, -0.445, 0.19)
	_sphere(root, "Muzzle", Vector3(0, 1.32, -0.48), Vector3(0.36, 0.23, 0.22), pale)
	_sphere(root, "Nose", Vector3(0, 1.39, -0.61), Vector3(0.10, 0.08, 0.06), Color(0.45, 0.16, 0.23))
	for side in [-1.0, 1.0]:
		_sphere(root, "Foot", Vector3(side * 0.27, 0.12, -0.08), Vector3(0.34, 0.16, 0.38), pale)
