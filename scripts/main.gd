extends Node3D
## Wires everything together: simulation, world drawing, camera, aircraft and UI.

const CameraRig := preload("res://scripts/view/camera_rig.gd")
const WorldView := preload("res://scripts/view/world_view.gd")
const AircraftView := preload("res://scripts/view/aircraft_view.gd")
const Hud := preload("res://scripts/view/hud.gd")

const SAVE_PATH := "user://save_slot1.json"

const TOOL_SELECT := 0
const TOOL_RUNWAY := 1
const TOOL_TAXIWAY := 2
const TOOL_STAND := 3
const TOOL_BULLDOZE := 4

var grid: AirportGrid
var sim: Simulation
var world_view: WorldView
var camera_rig: CameraRig
var hud: Hud
var aircraft_views := {}  # Aircraft -> Node3D

var tool := TOOL_SELECT
var speed := 1.0
var _speed_before_pause := 1.0
var dragging := false
var drag_start := Vector2i.ZERO
var hover_cell := Vector2i(-1, -1)
var hover_valid := false


func _ready() -> void:
	_make_environment()

	grid = AirportGrid.new(64, 64)
	var eras := _load_json_array("res://data/eras.json")
	sim = Simulation.new(grid, _load_json_array("res://data/aircraft.json"), 0, eras)
	sim.message.connect(_on_message)
	sim.news.connect(_on_news)
	sim.aircraft_added.connect(_on_aircraft_added)
	sim.aircraft_removed.connect(_on_aircraft_removed)

	world_view = WorldView.new()
	add_child(world_view)
	world_view.setup(grid)

	camera_rig = CameraRig.new()
	add_child(camera_rig)
	camera_rig.bounds_max = Vector3(grid.width, 0, grid.height) * AirportGrid.CELL_SIZE

	hud = Hud.new()
	add_child(hud)
	hud.tool_selected.connect(_set_tool)
	hud.speed_selected.connect(_set_speed)
	hud.save_requested.connect(_save)
	hud.load_requested.connect(_load)
	hud.new_game_requested.connect(_new_game)
	hud.start_requested.connect(_start_game)
	hud.set_eras(eras)

	sim.build_starter_airport()
	camera_rig.focus_on(AirportGrid.cell_to_world(Vector2i(31, 32)))
	hud.set_tool(TOOL_SELECT)
	_set_speed(0.0)
	hud.show_start(false)


func _make_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.32, 0.52, 0.85)
	sky_mat.sky_horizon_color = Color(0.72, 0.8, 0.9)
	sky_mat.ground_horizon_color = Color(0.6, 0.65, 0.6)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.7, 0.78, 0.88)
	env.fog_density = 0.0006
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 35, 0)
	sun.light_energy = 1.1
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 700.0
	add_child(sun)


func _load_json_array(path: String) -> Array:
	if not FileAccess.file_exists(path):
		push_error("Data file not found: " + path)
		return []
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(data) != TYPE_ARRAY:
		push_error("Invalid data file (expected a list): " + path)
		return []
	return data


# ---------------------------------------------------------------- loop

func _process(delta: float) -> void:
	sim.tick(delta * speed)
	hud.update_from(sim)
	_update_hover()
	_update_preview()


func _update_hover() -> void:
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		hover_valid = false
		return
	var mouse := get_viewport().get_mouse_position()
	var origin := cam.project_ray_origin(mouse)
	var normal := cam.project_ray_normal(mouse)
	var hit: Variant = Plane(Vector3.UP, 0.0).intersects_ray(origin, normal)
	if hit == null:
		hover_valid = false
		hud.set_hover_text("")
		return
	hover_cell = AirportGrid.world_to_cell(hit)
	hover_valid = grid.in_bounds(hover_cell)
	if hover_valid:
		var txt := "Tile (%d, %d): %s" % [hover_cell.x, hover_cell.y, AirportGrid.type_name(grid.get_type(hover_cell))]
		for ac in sim.aircraft:
			var a: Aircraft = ac
			if AirportGrid.world_to_cell(a.position) == hover_cell and a.position.y < 1.0:
				txt += "   |   %s (%s): %s" % [a.callsign, str(a.type.get("name", "")), a.state_name()]
		hud.set_hover_text(txt)
	else:
		hud.set_hover_text("")


func _update_preview() -> void:
	if tool == TOOL_SELECT or not hover_valid:
		world_view.hide_preview()
		world_view.show_cursor(hover_cell, false)
		return
	var cells: Array = sim.line_cells(drag_start, hover_cell) if dragging else [hover_cell]
	var t := _tool_tile_type()
	var cost := sim.build_cost(cells, t)
	var key := "ok"
	if t == AirportGrid.EMPTY:
		key = "erase"
	elif cost > sim.money:
		key = "bad"
	world_view.show_cursor(hover_cell, false)
	world_view.show_preview(cells, key)
	if dragging:
		if cost >= 0:
			hud.set_hover_text("%d tiles   Cost: $%d" % [cells.size(), cost])
		else:
			hud.set_hover_text("%d tiles   Refund: $%d" % [cells.size(), -cost])


func _tool_tile_type() -> int:
	match tool:
		TOOL_RUNWAY:
			return AirportGrid.RUNWAY
		TOOL_TAXIWAY:
			return AirportGrid.TAXIWAY
		TOOL_STAND:
			return AirportGrid.STAND
	return AirportGrid.EMPTY


# ---------------------------------------------------------------- input

func _unhandled_input(event: InputEvent) -> void:
	if hud.is_start_open():
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and tool != TOOL_SELECT and hover_valid:
				dragging = true
				drag_start = hover_cell
			elif not mb.pressed and dragging:
				dragging = false
				if hover_valid:
					sim.apply_build(sim.line_cells(drag_start, hover_cell), _tool_tile_type())
	elif event is InputEventKey:
		var k := event as InputEventKey
		if not k.pressed or k.echo:
			return
		match k.keycode:
			KEY_1:
				_set_tool(TOOL_RUNWAY)
			KEY_2:
				_set_tool(TOOL_TAXIWAY)
			KEY_3:
				_set_tool(TOOL_STAND)
			KEY_4:
				_set_tool(TOOL_BULLDOZE)
			KEY_ESCAPE:
				_set_tool(TOOL_SELECT)
			KEY_SPACE:
				if speed > 0.0:
					_set_speed(0.0)
				else:
					_set_speed(_speed_before_pause)
			KEY_F5:
				_save()
			KEY_F9:
				_load()
			KEY_H:
				hud.toggle_help()


func _set_tool(t: int) -> void:
	tool = t
	dragging = false
	hud.set_tool(t)


func _set_speed(mult: float) -> void:
	if mult > 0.0:
		_speed_before_pause = mult
	speed = mult
	hud.set_speed(mult)


# ---------------------------------------------------------------- simulation events

func _on_message(text: String) -> void:
	hud.show_message(text)


func _on_news(date_text: String, lines: Array) -> void:
	hud.show_news(date_text, lines)


func _on_aircraft_added(ac: Aircraft) -> void:
	var v := AircraftView.new()
	add_child(v)
	v.setup(ac)
	aircraft_views[ac] = v


func _on_aircraft_removed(ac: Aircraft) -> void:
	if aircraft_views.has(ac):
		var v: Node3D = aircraft_views[ac]
		v.queue_free()
		aircraft_views.erase(ac)


# ---------------------------------------------------------------- save / load

func _save() -> void:
	if sim.save_to_file(SAVE_PATH):
		hud.show_message("Game saved. (Aircraft in flight are not saved yet.)")
	else:
		hud.show_message("Could not save the game.")


func _load() -> void:
	if sim.load_from_file(SAVE_PATH):
		hud.show_message("Game loaded.")
	else:
		hud.show_message("No saved game found.")


func _new_game() -> void:
	_set_speed(0.0)
	hud.show_start(true)


func _start_game(start_year: int, months_per_day: int) -> void:
	sim.start_new_game(start_year, months_per_day)
	_set_speed(1.0)
	hud.show_message("Welcome to %s! Each game day moves history forward by %s." % [
		sim.calendar.date_text(), GameCalendar.period_text(months_per_day)])
