extends Node3D
## Simple 3D aircraft model, built from basic shapes.
## It only reads the Aircraft position; the simulation does the moving.

var ac: Aircraft
var label: Label3D
var gear_height := 1.0


func setup(p_ac: Aircraft) -> void:
	ac = p_ac
	var t: Dictionary = ac.type
	var length := float(t.get("length", 14.0))
	var span := float(t.get("wingspan", 16.0))
	var body := _color(t.get("body_color", [0.95, 0.95, 0.95]))
	var tail := _color(t.get("tail_color", [0.8, 0.2, 0.2]))
	var r := length * 0.065
	gear_height = r + 0.95

	var body_mat := _mat(body)
	var tail_mat := _mat(tail)
	var dark_mat := _mat(Color(0.2, 0.22, 0.25))
	var glass_mat := _mat(Color(0.1, 0.15, 0.25), 0.2)

	# Fuselage (the nose points to -Z)
	var fus := CylinderMesh.new()
	fus.top_radius = r
	fus.bottom_radius = r
	fus.height = length * 0.7
	_part(fus, Vector3(0, 0, -length * 0.05), Vector3(deg_to_rad(90), 0, 0), body_mat)
	var nose := SphereMesh.new()
	nose.radius = r
	nose.height = r * 2.0
	var nose_mi := _part(nose, Vector3(0, 0, -length * 0.4), Vector3.ZERO, body_mat)
	nose_mi.scale = Vector3(1, 1, 1.8)
	var cockpit := BoxMesh.new()
	cockpit.size = Vector3(r * 1.3, r * 0.4, r * 0.9)
	_part(cockpit, Vector3(0, r * 0.55, -length * 0.4), Vector3.ZERO, glass_mat)
	var cone := CylinderMesh.new()
	cone.top_radius = r * 0.25
	cone.bottom_radius = r
	cone.height = length * 0.25
	_part(cone, Vector3(0, r * 0.15, length * 0.425), Vector3(deg_to_rad(90), 0, 0), body_mat)

	# Wings and tail
	var wing := BoxMesh.new()
	wing.size = Vector3(span, r * 0.3, length * 0.15)
	_part(wing, Vector3(0, -r * 0.35, -length * 0.02), Vector3.ZERO, body_mat)
	var hstab := BoxMesh.new()
	hstab.size = Vector3(span * 0.36, r * 0.22, length * 0.08)
	_part(hstab, Vector3(0, r * 0.4, length * 0.48), Vector3.ZERO, body_mat)
	var fin := BoxMesh.new()
	fin.size = Vector3(r * 0.25, length * 0.17, length * 0.12)
	_part(fin, Vector3(0, r + length * 0.07, length * 0.47), Vector3.ZERO, tail_mat)

	# Engines
	var engine_x := span * 0.27
	if str(t.get("engine", "jet")) == "prop":
		for side in [-1, 1]:
			var nac := CylinderMesh.new()
			nac.top_radius = r * 0.4
			nac.bottom_radius = r * 0.45
			nac.height = length * 0.22
			_part(nac, Vector3(side * engine_x, -r * 0.2, -length * 0.08), Vector3(deg_to_rad(90), 0, 0), body_mat)
			var prop := BoxMesh.new()
			prop.size = Vector3(r * 2.6, r * 0.12, r * 0.1)
			var prop_mi := _part(prop, Vector3(side * engine_x, -r * 0.2, -length * 0.2), Vector3.ZERO, dark_mat)
			prop_mi.set_meta("spin", true)
	else:
		for side in [-1, 1]:
			var eng := CylinderMesh.new()
			eng.top_radius = r * 0.45
			eng.bottom_radius = r * 0.45
			eng.height = length * 0.16
			_part(eng, Vector3(side * engine_x, -r * 0.95, -length * 0.08), Vector3(deg_to_rad(90), 0, 0), dark_mat)

	# Wheels
	for p in [Vector3(0, -r - 0.35, -length * 0.33), Vector3(r * 0.9, -r - 0.35, 0), Vector3(-r * 0.9, -r - 0.35, 0)]:
		var wheel := CylinderMesh.new()
		wheel.top_radius = 0.35
		wheel.bottom_radius = 0.35
		wheel.height = 0.3
		_part(wheel, p, Vector3(0, 0, deg_to_rad(90)), dark_mat)

	# Flight callsign
	label = Label3D.new()
	label.text = ac.callsign
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.pixel_size = 0.08
	label.font_size = 40
	label.outline_size = 10
	label.position = Vector3(0, r + length * 0.25 + 3.0, 0)
	add_child(label)

	position = ac.position + Vector3(0, gear_height, 0)
	rotation = Vector3(ac.pitch, ac.heading, 0)


func _process(delta: float) -> void:
	if ac == null:
		return
	position = ac.position + Vector3(0, gear_height, 0)
	var k := 1.0 - exp(-8.0 * delta)
	rotation.y = lerp_angle(rotation.y, ac.heading, k)
	rotation.x = lerp(rotation.x, ac.pitch, k)
	label.text = "%s\n%s" % [ac.callsign, ac.state_name()]
	for child in get_children():
		if child.has_meta("spin"):
			var n: Node3D = child
			n.rotate_z(30.0 * delta)


func _part(mesh: Mesh, pos: Vector3, rot: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rot
	mi.material_override = mat
	add_child(mi)
	return mi


func _mat(color: Color, rough: float = 0.5) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	return m


func _color(arr: Variant) -> Color:
	if typeof(arr) == TYPE_ARRAY and arr.size() >= 3:
		return Color(float(arr[0]), float(arr[1]), float(arr[2]))
	return Color.WHITE
