extends SceneTree
## Automated simulation tests (no graphics).
## Run in the terminal, inside the project folder:
##   godot --headless -s res://tests/run_tests.gd

var failures := 0
var checks := 0


func _init() -> void:
	var tests: Array[Callable] = [
		_test_runway_detection,
		_test_full_flight_cycle,
		_test_save_load,
		_test_busy_cells_cannot_be_demolished,
		_test_calendar,
		_test_aircraft_by_year,
		_test_midnight_news,
		_test_night_closed,
		_test_calendar_save_load,
		_test_real_data_files,
		_test_same_runway_direction,
	]
	for test in tests:
		# A script error stops a test early; a test that checked nothing counts as a failure.
		var before := checks
		test.call()
		if checks == before:
			print("  FAIL - %s ran no checks (script error?)" % test.get_method())
			failures += 1
	if failures == 0:
		print("ALL TESTS PASSED (%d checks)" % checks)
		quit(0)
	else:
		print("FAILURES: %d" % failures)
		quit(1)


func _check(cond: bool, what: String) -> void:
	checks += 1
	if cond:
		print("  ok   - " + what)
	else:
		print("  FAIL - " + what)
		failures += 1


func _types() -> Array:
	return [{
		"id": "t", "name": "Test", "engine": "jet", "length": 14.0, "wingspan": 14.0,
		"approach_speed": 30.0, "taxi_speed": 7.0, "takeoff_speed": 32.0,
		"fee": 1000, "boarding_time": 10.0,
	}]


func _small_airport(grid: AirportGrid) -> void:
	for x in range(5, 17):
		grid.set_type(Vector2i(x, 10), AirportGrid.RUNWAY)
	for y in [11, 12, 13]:
		grid.set_type(Vector2i(12, y), AirportGrid.TAXIWAY)
	grid.set_type(Vector2i(12, 14), AirportGrid.STAND)


func _test_runway_detection() -> void:
	print("Runway detection")
	var grid := AirportGrid.new(30, 30)
	for x in range(2, 12):
		grid.set_type(Vector2i(x, 3), AirportGrid.RUNWAY)
	var rws := grid.find_runways(8)
	_check(rws.size() == 1, "one runway found")
	_check(rws[0].valid, "straight 10-tile runway is valid")
	grid.set_type(Vector2i(5, 4), AirportGrid.RUNWAY)
	rws = grid.find_runways(8)
	_check(not rws[0].valid, "bent runway is invalid")


func _test_full_flight_cycle() -> void:
	print("Full flight cycle")
	var grid := AirportGrid.new(30, 30)
	var sim := Simulation.new(grid, _types(), 12345)
	_small_airport(grid)
	var money_before := sim.money
	for i in 30000:
		sim.tick(0.05)
		if sim.stats.departed >= 2:
			break
	_check(sim.stats.landed >= 1, "at least one aircraft landed (%d)" % sim.stats.landed)
	_check(sim.stats.departed >= 1, "at least one aircraft took off (%d)" % sim.stats.departed)
	_check(sim.money > money_before, "money was earned")


func _test_save_load() -> void:
	print("Save and load")
	var grid := AirportGrid.new(30, 30)
	var sim := Simulation.new(grid, _types(), 7)
	_small_airport(grid)
	sim.money = 4242
	var d := sim.to_dict()
	var json := JSON.stringify(d)
	var grid2 := AirportGrid.new(30, 30)
	var sim2 := Simulation.new(grid2, _types(), 7)
	sim2.load_dict(JSON.parse_string(json))
	_check(sim2.money == 4242, "money restored")
	_check(grid2.cells.size() == grid.cells.size(), "tiles restored")
	_check(grid2.get_type(Vector2i(12, 14)) == AirportGrid.STAND, "stand in the right place")


func _test_busy_cells_cannot_be_demolished() -> void:
	print("Do not demolish under an aircraft")
	var grid := AirportGrid.new(30, 30)
	var sim := Simulation.new(grid, _types(), 99)
	_small_airport(grid)
	sim.spawn_timer = 0.0
	sim.tick(0.05)
	_check(sim.aircraft.size() == 1, "one aircraft arriving")
	sim.apply_build([Vector2i(12, 14)], AirportGrid.EMPTY)
	_check(grid.get_type(Vector2i(12, 14)) == AirportGrid.STAND, "reserved stand was not demolished")


func _dated_types() -> Array:
	var old: Dictionary = _types()[0].duplicate()
	old.id = "old"
	old.name = "Old"
	old.year_from = 1918
	old.year_to = 1927
	var new: Dictionary = _types()[0].duplicate()
	new.id = "new"
	new.name = "New"
	new.year_from = 1925
	new.year_to = 0
	return [old, new]


func _eras() -> Array:
	return [{"id": "a", "name": "Era A", "year": 1919}, {"id": "b", "name": "Era B", "year": 1926}]


func _test_calendar() -> void:
	print("Calendar")
	var c := GameCalendar.new()
	c.setup(1919, 3)
	_check(c.date_text() == "Jan 1919", "starts in January 1919")
	c.advance()
	_check(c.date_text() == "Apr 1919", "3 months per day: April after one day")
	for i in 3:
		c.advance()
	_check(c.date_text() == "Jan 1920", "year rolls over")
	c.setup(1900, 5)
	_check(c.year() == 1919 and c.months_per_day == 1, "no start before 1919, invalid period falls back to 1 month")


func _test_aircraft_by_year() -> void:
	print("Aircraft by year")
	var sim := Simulation.new(AirportGrid.new(30, 30), _dated_types(), 1)
	_check(sim.available_types(1920).size() == 1, "1920: only the old type")
	_check(sim.available_types(1926).size() == 2, "1926: both types")
	_check(sim.available_types(1928).size() == 1 and sim.available_types(1928)[0].id == "new", "1928: old type retired")


func _test_midnight_news() -> void:
	print("Midnight news")
	var sim := Simulation.new(AirportGrid.new(30, 30), _dated_types(), 1, _eras())
	sim.start_new_game(1924, 12)
	var got: Array = []
	sim.news.connect(func(date_text: String, lines: Array) -> void: got.append([date_text, lines]))
	sim.minutes = 23.0 * 60.0 + 59.0
	sim.tick(1.0)
	_check(sim.day == 2, "a new day started at midnight")
	_check(sim.calendar.date_text() == "Jan 1925", "calendar moved forward one year")
	_check(got.size() == 1 and str(got[0][1]).contains("New"), "news announces the new aircraft")
	var lines := sim.news_between(1925, 1928)
	_check(lines.has("A new chapter begins: Era B."), "news announces the new era")
	_check(lines.has("Retired: Old."), "news announces the retired aircraft")


func _test_night_closed() -> void:
	print("No arrivals at night")
	var grid := AirportGrid.new(30, 30)
	var sim := Simulation.new(grid, _types(), 5)
	_small_airport(grid)
	sim.minutes = 22.0 * 60.0
	sim.spawn_timer = 0.0
	sim.tick(0.05)
	_check(not sim.is_open(), "airport is closed at 22:00")
	_check(sim.aircraft.is_empty(), "no aircraft arrives at night")


func _test_calendar_save_load() -> void:
	print("Calendar save and load")
	var sim := Simulation.new(AirportGrid.new(30, 30), _types(), 3)
	sim.start_new_game(1933, 6)
	sim.calendar.advance()
	var json := JSON.stringify(sim.to_dict())
	var sim2 := Simulation.new(AirportGrid.new(30, 30), _types(), 3)
	sim2.load_dict(JSON.parse_string(json))
	_check(sim2.calendar.date_text() == "Jul 1933", "date restored")
	_check(sim2.calendar.months_per_day == 6, "period per day restored")
	var old_save := sim.to_dict()
	old_save.erase("calendar")
	old_save.version = 1
	sim2.load_dict(old_save)
	_check(sim2.calendar.date_text() == "Jan 1919", "old save without calendar loads in 1919")


func _test_real_data_files() -> void:
	print("Data files")
	var types: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/aircraft.json"))
	var eras: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/eras.json"))
	_check(typeof(types) == TYPE_ARRAY and types.size() > 0, "aircraft.json is a list")
	_check(typeof(eras) == TYPE_ARRAY and eras.size() > 0, "eras.json is a list")
	var sim := Simulation.new(AirportGrid.new(30, 30), types, 1, eras)
	for e in eras:
		if bool(e.get("start_option", false)):
			_check(sim.available_types(int(e.year)).size() > 0, "aircraft exist when starting in %d" % int(e.year))


func _test_same_runway_direction() -> void:
	print("All aircraft use the runway in the same direction")
	var grid := AirportGrid.new(30, 30)
	var sim := Simulation.new(grid, _types(), 4242)
	_small_airport(grid)
	var headings := {}
	var takeoff_headings := {}
	sim.aircraft_added.connect(func(ac: Aircraft) -> void: headings[snappedf(ac.heading, 0.01)] = true)
	for i in 40000:
		sim.tick(0.05)
		for ac in sim.aircraft:
			var a: Aircraft = ac
			if a.state == Aircraft.State.CLIMB:
				takeoff_headings[snappedf(a.heading, 0.01)] = true
		if sim.stats.departed >= 4:
			break
	_check(sim.stats.landed >= 4, "several aircraft landed (%d)" % sim.stats.landed)
	_check(headings.size() == 1, "all arrivals come from the same side")
	_check(takeoff_headings.size() == 1 and takeoff_headings.keys() == headings.keys(), "takeoffs go in the same direction as landings")
