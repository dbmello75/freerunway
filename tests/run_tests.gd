extends SceneTree
## Testes automáticos da simulação (sem gráficos).
## Rodar no terminal, dentro da pasta do projeto:
##   godot --headless -s res://tests/run_tests.gd

var failures := 0


func _init() -> void:
	_test_runway_detection()
	_test_full_flight_cycle()
	_test_save_load()
	_test_busy_cells_cannot_be_demolished()
	if failures == 0:
		print("TODOS OS TESTES PASSARAM")
		quit(0)
	else:
		print("FALHAS: %d" % failures)
		quit(1)


func _check(cond: bool, what: String) -> void:
	if cond:
		print("  ok   - " + what)
	else:
		print("  FALHA - " + what)
		failures += 1


func _types() -> Array:
	return [{
		"id": "t", "name": "Teste", "engine": "jet", "length": 14.0, "wingspan": 14.0,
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
	print("Detecção de pista")
	var grid := AirportGrid.new(30, 30)
	for x in range(2, 12):
		grid.set_type(Vector2i(x, 3), AirportGrid.RUNWAY)
	var rws := grid.find_runways(8)
	_check(rws.size() == 1, "uma pista encontrada")
	_check(rws[0].valid, "pista reta de 10 blocos é válida")
	grid.set_type(Vector2i(5, 4), AirportGrid.RUNWAY)
	rws = grid.find_runways(8)
	_check(not rws[0].valid, "pista torta é inválida")


func _test_full_flight_cycle() -> void:
	print("Ciclo completo de voo")
	var grid := AirportGrid.new(30, 30)
	var sim := Simulation.new(grid, _types(), 12345)
	_small_airport(grid)
	var money_before := sim.money
	for i in 30000:
		sim.tick(0.05)
		if sim.stats.departed >= 2:
			break
	_check(sim.stats.landed >= 1, "pelo menos um avião pousou (%d)" % sim.stats.landed)
	_check(sim.stats.departed >= 1, "pelo menos um avião decolou (%d)" % sim.stats.departed)
	_check(sim.money > money_before, "ganhou dinheiro")


func _test_save_load() -> void:
	print("Salvar e carregar")
	var grid := AirportGrid.new(30, 30)
	var sim := Simulation.new(grid, _types(), 7)
	_small_airport(grid)
	sim.money = 4242
	var d := sim.to_dict()
	var json := JSON.stringify(d)
	var grid2 := AirportGrid.new(30, 30)
	var sim2 := Simulation.new(grid2, _types(), 7)
	sim2.load_dict(JSON.parse_string(json))
	_check(sim2.money == 4242, "dinheiro restaurado")
	_check(grid2.cells.size() == grid.cells.size(), "blocos restaurados")
	_check(grid2.get_type(Vector2i(12, 14)) == AirportGrid.STAND, "estacionamento no lugar certo")


func _test_busy_cells_cannot_be_demolished() -> void:
	print("Não demolir embaixo de avião")
	var grid := AirportGrid.new(30, 30)
	var sim := Simulation.new(grid, _types(), 99)
	_small_airport(grid)
	sim.spawn_timer = 0.0
	sim.tick(0.05)
	_check(sim.aircraft.size() == 1, "um avião chegando")
	sim.apply_build([Vector2i(12, 14)], AirportGrid.EMPTY)
	_check(grid.get_type(Vector2i(12, 14)) == AirportGrid.STAND, "estacionamento reservado não foi demolido")
