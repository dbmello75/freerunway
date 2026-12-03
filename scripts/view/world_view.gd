extends Node3D
## Desenha o terreno, pistas, taxiways e estacionamentos a partir do AirportGrid.

const GROUND_SHADER := """
shader_type spatial;
uniform vec3 grass : source_color = vec3(0.33, 0.52, 0.24);
uniform float cell = 10.0;
uniform float grid_strength = 0.35;
varying vec3 wpos;
void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 uv = wpos.xz / cell;
	vec2 g = abs(fract(uv - 0.5) - 0.5) / fwidth(uv);
	float line = 1.0 - min(min(g.x, g.y), 1.0);
	float n = fract(sin(dot(floor(wpos.xz * 0.5), vec2(12.9898, 78.233))) * 43758.5453);
	vec3 base = grass * (0.93 + n * 0.1);
	ALBEDO = mix(base, base * 0.7, line * grid_strength);
	ROUGHNESS = 0.95;
}
"""

var grid: AirportGrid
var tiles := {}  # Vector2i -> Node3D
var mats := {}
var preview_pool: Array = []
var cursor: MeshInstance3D
var ground_material: ShaderMaterial


func setup(p_grid: AirportGrid) -> void:
	grid = p_grid
	_make_materials()
	_make_ground()
	_make_cursor()
	grid.changed.connect(_on_cell_changed)
	grid.rebuilt.connect(rebuild_all)
	rebuild_all()


func _mat(color: Color, rough: float = 0.9) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	return m


func _make_materials() -> void:
	mats["runway"] = _mat(Color(0.18, 0.18, 0.2))
	mats["taxiway"] = _mat(Color(0.32, 0.32, 0.34))
	mats["stand"] = _mat(Color(0.62, 0.62, 0.6))
	mats["white"] = _mat(Color(0.95, 0.95, 0.95), 0.6)
	mats["yellow"] = _mat(Color(0.95, 0.78, 0.15), 0.6)
	for key in ["ok", "bad", "erase"]:
		var m := StandardMaterial3D.new()
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		match key:
			"ok":
				m.albedo_color = Color(0.3, 0.9, 1.0, 0.45)
			"bad":
				m.albedo_color = Color(1.0, 0.3, 0.2, 0.45)
			"erase":
				m.albedo_color = Color(1.0, 0.55, 0.1, 0.45)
		mats[key] = m


func _make_ground() -> void:
	var size := Vector2(grid.width, grid.height) * AirportGrid.CELL_SIZE
	var mesh := PlaneMesh.new()
	mesh.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = Vector3(size.x * 0.5, 0.0, size.y * 0.5)
	var shader := Shader.new()
	shader.code = GROUND_SHADER
	ground_material = ShaderMaterial.new()
	ground_material.shader = shader
	ground_material.set_shader_parameter("cell", AirportGrid.CELL_SIZE)
	mi.material_override = ground_material
	add_child(mi)
	# Grama fora da área construível
	var outer := MeshInstance3D.new()
	var om := PlaneMesh.new()
	om.size = size * 4.0
	outer.mesh = om
	outer.position = Vector3(size.x * 0.5, -0.05, size.y * 0.5)
	outer.material_override = _mat(Color(0.28, 0.45, 0.21))
	add_child(outer)


func _make_cursor() -> void:
	cursor = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(AirportGrid.CELL_SIZE * 0.96, 0.4, AirportGrid.CELL_SIZE * 0.96)
	cursor.mesh = bm
	cursor.material_override = mats["ok"]
	cursor.visible = false
	add_child(cursor)


func rebuild_all() -> void:
	for n in tiles.values():
		var node: Node3D = n
		node.queue_free()
	tiles.clear()
	for c in grid.cells.keys():
		_rebuild_cell(c)


func _on_cell_changed(c: Vector2i) -> void:
	_rebuild_cell(c)
	for d in AirportGrid.DIRS:
		_rebuild_cell(c + d)


func _box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)


func _rebuild_cell(c: Vector2i) -> void:
	if tiles.has(c):
		var old: Node3D = tiles[c]
		old.queue_free()
		tiles.erase(c)
	var t := grid.get_type(c)
	if t == AirportGrid.EMPTY:
		return
	var s := AirportGrid.CELL_SIZE
	var root := Node3D.new()
	root.position = AirportGrid.cell_to_world(c)
	add_child(root)
	tiles[c] = root
	match t:
		AirportGrid.RUNWAY:
			_build_runway(root, c, s)
		AirportGrid.TAXIWAY:
			_box(root, Vector3(s, 0.2, s), Vector3(0, 0.1, 0), mats["taxiway"])
			_taxi_lines(root, c, s)
		AirportGrid.STAND:
			_build_stand(root, c, s)


func _build_runway(root: Node3D, c: Vector2i, s: float) -> void:
	_box(root, Vector3(s, 0.22, s), Vector3(0, 0.11, 0), mats["runway"])
	var horiz := grid.get_type(c + Vector2i(1, 0)) == AirportGrid.RUNWAY or grid.get_type(c - Vector2i(1, 0)) == AirportGrid.RUNWAY
	var neighbors := 0
	for d in AirportGrid.DIRS:
		if grid.get_type(c + d) == AirportGrid.RUNWAY:
			neighbors += 1
	var y := 0.23
	if neighbors <= 1:
		# Cabeceira: faixas brancas
		for i in range(-3, 4):
			var off := i * s * 0.12
			if horiz:
				_box(root, Vector3(s * 0.5, 0.03, s * 0.06), Vector3(0, y, off), mats["white"])
			else:
				_box(root, Vector3(s * 0.06, 0.03, s * 0.5), Vector3(off, y, 0), mats["white"])
	else:
		# Linha central tracejada
		if horiz:
			_box(root, Vector3(s * 0.45, 0.03, s * 0.05), Vector3(0, y, 0), mats["white"])
		else:
			_box(root, Vector3(s * 0.05, 0.03, s * 0.45), Vector3(0, y, 0), mats["white"])
	# Bordas laterais
	if horiz:
		_box(root, Vector3(s, 0.03, s * 0.03), Vector3(0, y, s * 0.46), mats["white"])
		_box(root, Vector3(s, 0.03, s * 0.03), Vector3(0, y, -s * 0.46), mats["white"])
	else:
		_box(root, Vector3(s * 0.03, 0.03, s), Vector3(s * 0.46, y, 0), mats["white"])
		_box(root, Vector3(s * 0.03, 0.03, s), Vector3(-s * 0.46, y, 0), mats["white"])


func _taxi_lines(root: Node3D, c: Vector2i, s: float) -> void:
	var y := 0.21
	var w := s * 0.04
	_box(root, Vector3(w, 0.02, w), Vector3(0, y, 0), mats["yellow"])
	for d in AirportGrid.DIRS:
		var nt := grid.get_type(c + d)
		if nt == AirportGrid.EMPTY or nt == AirportGrid.RUNWAY:
			continue
		var dir := Vector3(d.x, 0, d.y)
		var size := Vector3(w, 0.02, w)
		if d.x != 0:
			size.x = s * 0.5
		else:
			size.z = s * 0.5
		_box(root, size, dir * s * 0.25 + Vector3(0, y, 0), mats["yellow"])


func _build_stand(root: Node3D, c: Vector2i, s: float) -> void:
	_box(root, Vector3(s, 0.2, s), Vector3(0, 0.1, 0), mats["stand"])
	var y := 0.21
	var w := s * 0.04
	for d in AirportGrid.DIRS:
		if grid.get_type(c + d) != AirportGrid.TAXIWAY:
			continue
		var dir := Vector3(d.x, 0, d.y)
		var size := Vector3(w, 0.02, w)
		var bar := Vector3(s * 0.35, 0.02, w * 1.5)
		if d.x != 0:
			size.x = s * 0.5
			bar = Vector3(w * 1.5, 0.02, s * 0.35)
		else:
			size.z = s * 0.5
		_box(root, size, dir * s * 0.25 + Vector3(0, y, 0), mats["yellow"])
		_box(root, bar, -dir * s * 0.1 + Vector3(0, y, 0), mats["yellow"])
		break


# ---------------------------------------------------------------- cursor / prévia

func show_cursor(c: Vector2i, visible_flag: bool) -> void:
	cursor.visible = visible_flag and grid.in_bounds(c)
	if cursor.visible:
		cursor.position = AirportGrid.cell_to_world(c) + Vector3(0, 0.3, 0)


func show_preview(cells_list: Array, mat_key: String) -> void:
	while preview_pool.size() < cells_list.size():
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(AirportGrid.CELL_SIZE * 0.92, 0.5, AirportGrid.CELL_SIZE * 0.92)
		mi.mesh = bm
		add_child(mi)
		preview_pool.append(mi)
	for i in preview_pool.size():
		var mi: MeshInstance3D = preview_pool[i]
		if i < cells_list.size():
			mi.visible = true
			mi.position = AirportGrid.cell_to_world(cells_list[i]) + Vector3(0, 0.35, 0)
			mi.material_override = mats[mat_key]
		else:
			mi.visible = false


func hide_preview() -> void:
	for p in preview_pool:
		var mi: MeshInstance3D = p
		mi.visible = false
