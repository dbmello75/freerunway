class_name Simulation
extends RefCounted
## Toda a lógica do jogo: dinheiro, relógio, construção e aviões.
## Não depende de gráficos, então dá para testar sem abrir o jogo.

signal message(text: String)
signal aircraft_added(ac: Aircraft)
signal aircraft_removed(ac: Aircraft)

const SAVE_VERSION := 1
const MIN_RUNWAY_LEN := 8
const APPROACH_DISTANCE := 420.0
const APPROACH_HEIGHT := 70.0
const CLIMB_DISTANCE := 450.0
const CLIMB_HEIGHT := 140.0
const MAX_STEP := 0.05

const AIRLINES := ["AZR", "VNT", "CEU", "NUV", "ASA", "RTA"]

var grid: AirportGrid
var aircraft_types: Array = []
var aircraft: Array = []  # Aircraft
var money: int = 150000
var minutes: float = 6.0 * 60.0
var day: int = 1
var stats := {"landed": 0, "departed": 0}
var runway_locks := {}  # chave da pista -> Aircraft
var stand_reserved := {}  # Vector2i -> Aircraft
var rng := RandomNumberGenerator.new()
var spawn_timer: float = 3.0
var spawn_interval: float = 20.0
var costs := {
	AirportGrid.RUNWAY: 400,
	AirportGrid.TAXIWAY: 120,
	AirportGrid.STAND: 1500,
}

var _next_id := 1
var _runways: Array = []
var _runways_dirty := true
var _last_warning := ""


func _init(p_grid: AirportGrid, p_types: Array, seed_value: int = 0) -> void:
	grid = p_grid
	aircraft_types = p_types
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	grid.changed.connect(_on_grid_changed)
	grid.rebuilt.connect(_on_grid_rebuilt)


func _on_grid_changed(_c: Vector2i) -> void:
	_runways_dirty = true


func _on_grid_rebuilt() -> void:
	_runways_dirty = true


func get_runways() -> Array:
	if _runways_dirty:
		_runways = grid.find_runways(MIN_RUNWAY_LEN)
		_runways_dirty = false
	return _runways


func valid_runways() -> Array:
	return get_runways().filter(func(r: Dictionary) -> bool: return r.valid)


# ---------------------------------------------------------------- tempo

func tick(dt: float) -> void:
	while dt > 0.0:
		var step: float = min(dt, MAX_STEP)
		_step(step)
		dt -= step


func _step(dt: float) -> void:
	minutes += dt
	while minutes >= 24.0 * 60.0:
		minutes -= 24.0 * 60.0
		day += 1
	spawn_timer -= dt
	if spawn_timer <= 0.0:
		spawn_timer = spawn_interval * rng.randf_range(0.7, 1.3)
		_try_spawn_arrival()
	for ac in aircraft.duplicate():
		_update_aircraft(ac, dt)


# ---------------------------------------------------------------- construção

func line_cells(a: Vector2i, b: Vector2i) -> Array:
	var out: Array = []
	if absi(b.x - a.x) >= absi(b.y - a.y):
		var s := 1 if b.x >= a.x else -1
		for x in range(a.x, b.x + s, s):
			out.append(Vector2i(x, a.y))
	else:
		var s := 1 if b.y >= a.y else -1
		for y in range(a.y, b.y + s, s):
			out.append(Vector2i(a.x, y))
	return out.filter(func(c: Vector2i) -> bool: return grid.in_bounds(c))


func build_cost(cells_list: Array, t: int) -> int:
	var total := 0
	for c in cells_list:
		var cur := grid.get_type(c)
		if cur == t:
			continue
		if t != AirportGrid.EMPTY:
			total += int(costs[t])
		if cur != AirportGrid.EMPTY:
			total -= int(costs[cur]) / 2
	return total


func apply_build(cells_list: Array, t: int) -> void:
	var targets: Array = []
	var blocked := 0
	for c in cells_list:
		var cell: Vector2i = c
		if not grid.in_bounds(cell):
			continue
		var cur := grid.get_type(cell)
		if cur == t:
			continue
		if cur != AirportGrid.EMPTY and is_cell_busy(cell):
			blocked += 1
			continue
		targets.append(cell)
	if targets.is_empty():
		if blocked > 0:
			message.emit("Não dá: tem avião usando esses blocos.")
		return
	var net := build_cost(targets, t)
	if net > money:
		message.emit("Dinheiro insuficiente: precisa de $%d." % net)
		return
	money -= net
	for c in targets:
		grid.set_type(c, t)
	if blocked > 0:
		message.emit("%d bloco(s) ignorado(s) porque tem avião usando." % blocked)


func is_cell_busy(c: Vector2i) -> bool:
	for ac in aircraft:
		var a: Aircraft = ac
		if a.stand == c or a.route_cells.has(c):
			return true
	return false


func build_starter_airport() -> void:
	# Aeroporto inicial de presente, para já ver aviões pousando.
	var y_rw := 30
	for x in range(22, 42):
		grid.set_type(Vector2i(x, y_rw), AirportGrid.RUNWAY)
	for y in [31, 32]:
		grid.set_type(Vector2i(24, y), AirportGrid.TAXIWAY)
		grid.set_type(Vector2i(39, y), AirportGrid.TAXIWAY)
	for x in range(24, 40):
		grid.set_type(Vector2i(x, 33), AirportGrid.TAXIWAY)
	for x in [28, 31, 34]:
		grid.set_type(Vector2i(x, 34), AirportGrid.STAND)


# ---------------------------------------------------------------- chegadas

func _warn(text: String) -> void:
	if text != _last_warning:
		_last_warning = text
		message.emit(text)


func _runway_has_waiting(key: String) -> bool:
	for ac in aircraft:
		var a: Aircraft = ac
		if a.state == Aircraft.State.HOLD and a.runway_key == key:
			return true
	return false


func _is_free_stand(c: Vector2i) -> bool:
	return grid.get_type(c) == AirportGrid.STAND and not stand_reserved.has(c)


func _has_taxi_neighbor(c: Vector2i) -> bool:
	for d in AirportGrid.DIRS:
		if grid.get_type(c + d) == AirportGrid.TAXIWAY:
			return true
	return false


func _try_spawn_arrival() -> void:
	if aircraft_types.is_empty():
		return
	var runways := valid_runways()
	if runways.is_empty():
		_warn("Construa uma pista reta com pelo menos %d blocos." % MIN_RUNWAY_LEN)
		return
	var any_free_runway := false
	for rw in runways:
		var r: Dictionary = rw
		if runway_locks.has(r.key) or _runway_has_waiting(r.key):
			continue
		any_free_runway = true
		var cells_list: Array = r.cells.duplicate()
		if rng.randf() < 0.5:
			cells_list.reverse()
		var plan := _plan_arrival(cells_list)
		if plan.is_empty():
			continue
		_spawn_arrival(r, cells_list, plan)
		_last_warning = ""
		return
	if any_free_runway:
		_warn("Nenhum estacionamento livre ligado à pista por taxiway.")


func _plan_arrival(cells_list: Array) -> Dictionary:
	var n := cells_list.size()
	var min_i := int(n * 0.45)
	var order: Array = []
	for i in range(min_i, n):
		order.append(i)
	for i in range(min_i - 1, -1, -1):
		order.append(i)
	for i in order:
		var c: Vector2i = cells_list[i]
		if not _has_taxi_neighbor(c):
			continue
		var path := Pathfinder.taxi_path(grid, c, _is_free_stand)
		if path.size() > 0:
			return {"exit": i, "path": path}
	return {}


func _spawn_arrival(rw: Dictionary, cells_list: Array, plan: Dictionary) -> void:
	var t: Dictionary = aircraft_types[rng.randi() % aircraft_types.size()]
	var ac := Aircraft.new()
	ac.id = _next_id
	_next_id += 1
	ac.type = t
	ac.callsign = "%s%d" % [AIRLINES[rng.randi() % AIRLINES.size()], rng.randi_range(100, 9899)]
	var touch := AirportGrid.cell_to_world(cells_list[0])
	var dir := (AirportGrid.cell_to_world(cells_list[1]) - touch).normalized()
	ac.position = touch - dir * APPROACH_DISTANCE + Vector3.UP * APPROACH_HEIGHT
	ac.heading = atan2(-dir.x, -dir.z)
	ac.speed = float(t.approach_speed)
	ac.waypoints = [touch]
	ac.state = Aircraft.State.APPROACH
	ac.runway_key = rw.key
	ac.runway_cells = rw.cells.duplicate()
	var exit_i: int = plan.exit
	ac.plan_rollout = _to_world(cells_list.slice(1, exit_i + 1))
	var path: Array = plan.path
	ac.plan_taxi = _to_world(path.slice(1))
	ac.stand = path[path.size() - 1]
	ac.route_cells = ac.runway_cells + path
	stand_reserved[ac.stand] = ac
	runway_locks[ac.runway_key] = ac
	aircraft.append(ac)
	aircraft_added.emit(ac)


# ---------------------------------------------------------------- partidas

func _plan_departure(ac: Aircraft, from_cell: Vector2i) -> bool:
	var runway_of := {}
	for rw in valid_runways():
		var r: Dictionary = rw
		for c in r.cells:
			runway_of[c] = r
	if runway_of.is_empty():
		return false
	var path := Pathfinder.taxi_path(grid, from_cell, func(c: Vector2i) -> bool: return runway_of.has(c))
	if path.size() < 2:
		return false
	var entry: Vector2i = path[path.size() - 1]
	var r: Dictionary = runway_of[entry]
	var rcells: Array = r.cells
	var idx := rcells.find(entry)
	var lineup: Array
	var takeoff: Array
	if idx <= (rcells.size() - 1) / 2.0:
		lineup = rcells.slice(0, idx + 1)
		lineup.reverse()
		takeoff = rcells.slice(1)
	else:
		lineup = rcells.slice(idx)
		var rev: Array = rcells.duplicate()
		rev.reverse()
		takeoff = rev.slice(1)
	ac.runway_key = r.key
	ac.runway_cells = rcells.duplicate()
	ac.plan_lineup = _to_world(lineup)
	ac.plan_takeoff = _to_world(takeoff)
	if ac.plan_takeoff.size() > 0:
		var last: Vector3 = ac.plan_takeoff[ac.plan_takeoff.size() - 1]
		ac.plan_takeoff[ac.plan_takeoff.size() - 1] = last + Vector3.UP * 5.0
	ac.waypoints = _to_world(path.slice(1, path.size() - 1))
	ac.route_cells = path.slice(0, path.size() - 1)
	return true


# ---------------------------------------------------------------- aviões

func _update_aircraft(ac: Aircraft, dt: float) -> void:
	var t: Dictionary = ac.type
	match ac.state:
		Aircraft.State.APPROACH:
			ac.speed = float(t.approach_speed)
			if _move_along(ac, dt):
				ac.state = Aircraft.State.ROLLOUT
				ac.waypoints = ac.plan_rollout.duplicate()
				var dist := ac.remaining_distance()
				var v0: float = ac.speed
				var vt := float(t.taxi_speed)
				ac.decel = (v0 * v0 - vt * vt) / (2.0 * max(dist, 1.0))
			ac.pitch = 0.05
		Aircraft.State.ROLLOUT:
			ac.speed = max(float(t.taxi_speed), ac.speed - ac.decel * dt)
			if _move_along(ac, dt):
				runway_locks.erase(ac.runway_key)
				ac.state = Aircraft.State.TAXI_IN
				ac.waypoints = ac.plan_taxi.duplicate()
				ac.route_cells = ac.route_cells.filter(func(c: Vector2i) -> bool: return not ac.runway_cells.has(c))
		Aircraft.State.TAXI_IN:
			ac.speed = float(t.taxi_speed)
			if _move_along(ac, dt):
				ac.state = Aircraft.State.PARKED
				ac.timer = float(t.boarding_time)
				ac.route_cells = []
				var fee := int(t.fee)
				money += fee
				stats.landed += 1
				message.emit("%s pousou e estacionou (+$%d)." % [ac.callsign, fee])
		Aircraft.State.PARKED:
			ac.timer -= dt
			if ac.timer <= 0.0:
				if _plan_departure(ac, ac.stand):
					stand_reserved.erase(ac.stand)
					ac.stand = Vector2i(-1, -1)
					ac.state = Aircraft.State.TAXI_OUT
					ac.warned = false
				else:
					ac.timer = 3.0
					if not ac.warned:
						ac.warned = true
						message.emit("%s não acha caminho até uma pista." % ac.callsign)
		Aircraft.State.TAXI_OUT:
			ac.speed = float(t.taxi_speed)
			if _move_along(ac, dt):
				ac.state = Aircraft.State.HOLD
		Aircraft.State.HOLD:
			var still_valid := false
			for rw in valid_runways():
				if rw.key == ac.runway_key:
					still_valid = true
			if not still_valid:
				var here := AirportGrid.world_to_cell(ac.position)
				if not _plan_departure(ac, here):
					return
				ac.state = Aircraft.State.TAXI_OUT
				return
			if not runway_locks.has(ac.runway_key):
				runway_locks[ac.runway_key] = ac
				ac.route_cells = ac.route_cells + ac.runway_cells
				ac.state = Aircraft.State.LINEUP
				ac.waypoints = ac.plan_lineup.duplicate()
		Aircraft.State.LINEUP:
			ac.speed = float(t.taxi_speed)
			if _move_along(ac, dt):
				ac.state = Aircraft.State.TAKEOFF
				ac.waypoints = ac.plan_takeoff.duplicate()
				var dist := ac.remaining_distance()
				var vr := float(t.takeoff_speed)
				ac.accel = vr * vr / (2.0 * max(dist * 0.8, 1.0))
		Aircraft.State.TAKEOFF:
			ac.speed = min(float(t.takeoff_speed), ac.speed + ac.accel * dt)
			if _move_along(ac, dt):
				runway_locks.erase(ac.runway_key)
				ac.route_cells = []
				ac.state = Aircraft.State.CLIMB
				var fwd := Vector3(-sin(ac.heading), 0.0, -cos(ac.heading))
				ac.waypoints = [ac.position + fwd * CLIMB_DISTANCE + Vector3.UP * CLIMB_HEIGHT]
				var fee := int(t.fee) / 2
				money += fee
				stats.departed += 1
				message.emit("%s decolou (+$%d)." % [ac.callsign, fee])
		Aircraft.State.CLIMB:
			ac.speed = float(t.takeoff_speed) * 1.3
			if _move_along(ac, dt):
				_remove(ac)


func _move_along(ac: Aircraft, dt: float) -> bool:
	var remaining := ac.speed * dt
	while remaining > 0.0 and ac.waypoints.size() > 0:
		var target: Vector3 = ac.waypoints[0]
		var to := target - ac.position
		var dist := to.length()
		if dist < 0.001:
			ac.waypoints.pop_front()
			continue
		var dir := to / dist
		if Vector2(dir.x, dir.z).length() > 0.01:
			ac.heading = atan2(-dir.x, -dir.z)
		ac.pitch = asin(clamp(dir.y, -1.0, 1.0))
		if remaining >= dist:
			ac.position = target
			remaining -= dist
			ac.waypoints.pop_front()
		else:
			ac.position += dir * remaining
			remaining = 0.0
	return ac.waypoints.is_empty()


func _remove(ac: Aircraft) -> void:
	aircraft.erase(ac)
	if stand_reserved.get(ac.stand) == ac:
		stand_reserved.erase(ac.stand)
	if runway_locks.get(ac.runway_key) == ac:
		runway_locks.erase(ac.runway_key)
	aircraft_removed.emit(ac)


func _to_world(cells_list: Array) -> Array:
	var out: Array = []
	for c in cells_list:
		out.append(AirportGrid.cell_to_world(c))
	return out


# ---------------------------------------------------------------- salvar / carregar

func to_dict() -> Dictionary:
	var cells_out: Array = []
	for c in grid.cells:
		var v: Vector2i = c
		cells_out.append([v.x, v.y, int(grid.cells[c])])
	return {
		"version": SAVE_VERSION,
		"money": money,
		"minutes": minutes,
		"day": day,
		"stats": stats.duplicate(),
		"grid": {"w": grid.width, "h": grid.height, "cells": cells_out},
	}


func load_dict(d: Dictionary) -> void:
	for ac in aircraft.duplicate():
		_remove(ac)
	runway_locks.clear()
	stand_reserved.clear()
	grid.cells.clear()
	var g: Dictionary = d.get("grid", {})
	for e in g.get("cells", []):
		grid.cells[Vector2i(int(e[0]), int(e[1]))] = int(e[2])
	grid.rebuilt.emit()
	money = int(d.get("money", 150000))
	minutes = float(d.get("minutes", 360.0))
	day = int(d.get("day", 1))
	var s: Dictionary = d.get("stats", {})
	stats = {"landed": int(s.get("landed", 0)), "departed": int(s.get("departed", 0))}
	spawn_timer = 3.0
	_last_warning = ""


func save_to_file(path: String) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(to_dict(), "\t"))
	f.close()
	return true


func load_from_file(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(data) != TYPE_DICTIONARY:
		return false
	load_dict(data)
	return true
