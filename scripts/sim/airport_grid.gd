class_name AirportGrid
extends RefCounted
## Dados do terreno do aeroporto. Não sabe nada de gráficos.

signal changed(cell: Vector2i)
signal rebuilt

const EMPTY := 0
const RUNWAY := 1
const TAXIWAY := 2
const STAND := 3

const CELL_SIZE := 10.0
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

var width: int
var height: int
var cells: Dictionary = {}  # Vector2i -> tipo (int)


func _init(w: int = 64, h: int = 64) -> void:
	width = w
	height = h


func in_bounds(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < width and c.y < height


func get_type(c: Vector2i) -> int:
	return int(cells.get(c, EMPTY))


func set_type(c: Vector2i, t: int) -> void:
	if not in_bounds(c):
		return
	if t == EMPTY:
		cells.erase(c)
	else:
		cells[c] = t
	changed.emit(c)


func clear_all() -> void:
	cells.clear()
	rebuilt.emit()


static func cell_to_world(c: Vector2i) -> Vector3:
	return Vector3((c.x + 0.5) * CELL_SIZE, 0.0, (c.y + 0.5) * CELL_SIZE)


static func world_to_cell(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x / CELL_SIZE), floori(p.z / CELL_SIZE))


static func type_name(t: int) -> String:
	match t:
		RUNWAY:
			return "Pista"
		TAXIWAY:
			return "Taxiway"
		STAND:
			return "Estacionamento"
	return "Grama"


## Encontra todas as pistas (blocos de pista ligados entre si).
## Cada item: {"cells": Array ordenado, "valid": bool, "reason": String, "key": String}
func find_runways(min_len: int) -> Array:
	var seen := {}
	var result := []
	for c in cells.keys():
		if int(cells[c]) != RUNWAY or seen.has(c):
			continue
		var comp: Array = []
		var stack: Array = [c]
		seen[c] = true
		while stack.size() > 0:
			var cur: Vector2i = stack.pop_back()
			comp.append(cur)
			for d in DIRS:
				var n: Vector2i = cur + d
				if get_type(n) == RUNWAY and not seen.has(n):
					seen[n] = true
					stack.append(n)
		result.append(_describe_runway(comp, min_len))
	return result


func _describe_runway(comp: Array, min_len: int) -> Dictionary:
	var first: Vector2i = comp[0]
	var same_row := true
	var same_col := true
	for c in comp:
		var v: Vector2i = c
		if v.y != first.y:
			same_row = false
		if v.x != first.x:
			same_col = false
	var info := {"cells": comp, "valid": false, "reason": "", "key": ""}
	if same_row:
		comp.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x < b.x)
	elif same_col:
		comp.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y)
	else:
		info.reason = "A pista precisa ser uma linha reta."
		info.key = "torta_%s" % str(first)
		return info
	info.cells = comp
	info.key = "%s_%s" % [str(comp[0]), str(comp[comp.size() - 1])]
	if comp.size() < min_len:
		info.reason = "Pista curta demais (%d de %d blocos)." % [comp.size(), min_len]
		return info
	info.valid = true
	return info
