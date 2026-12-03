class_name Pathfinder
extends RefCounted
## Ground pathfinding (taxi).
## Rules:
## - A stand only connects to a taxiway, and is only entered if it is the destination.
## - A runway can only be the start or the destination (aircraft never taxi across a runway).


static func taxi_path(grid: AirportGrid, start: Vector2i, is_goal: Callable) -> Array:
	var prev := {start: start}
	var queue: Array = [start]
	var idx := 0
	while idx < queue.size():
		var cur: Vector2i = queue[idx]
		idx += 1
		if cur != start and is_goal.call(cur):
			return _reconstruct(prev, start, cur)
		var tc := grid.get_type(cur)
		if cur != start and (tc == AirportGrid.RUNWAY or tc == AirportGrid.STAND):
			continue
		for d in AirportGrid.DIRS:
			var n: Vector2i = cur + d
			if prev.has(n):
				continue
			var tn := grid.get_type(n)
			if tn == AirportGrid.EMPTY:
				continue
			if (tn == AirportGrid.RUNWAY or tn == AirportGrid.STAND) and not is_goal.call(n):
				continue
			if tn == AirportGrid.STAND and tc != AirportGrid.TAXIWAY:
				continue
			if tc == AirportGrid.STAND and tn != AirportGrid.TAXIWAY:
				continue
			prev[n] = cur
			queue.append(n)
	return []


static func _reconstruct(prev: Dictionary, start: Vector2i, goal: Vector2i) -> Array:
	var path: Array = [goal]
	var cur: Vector2i = goal
	while cur != start:
		cur = prev[cur]
		path.append(cur)
	path.reverse()
	return path
