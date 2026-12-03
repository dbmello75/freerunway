class_name Aircraft
extends RefCounted
## Um avião na simulação. Só dados: a parte visual lê daqui.

enum State { APPROACH, ROLLOUT, TAXI_IN, PARKED, TAXI_OUT, HOLD, LINEUP, TAKEOFF, CLIMB }

const STATE_NAMES := {
	State.APPROACH: "Aproximação",
	State.ROLLOUT: "Pousando",
	State.TAXI_IN: "Taxiando",
	State.PARKED: "Embarque",
	State.TAXI_OUT: "Taxiando",
	State.HOLD: "Aguardando pista",
	State.LINEUP: "Alinhando",
	State.TAKEOFF: "Decolando",
	State.CLIMB: "Subindo",
}

var id: int = 0
var type: Dictionary = {}
var callsign: String = ""
var state: int = State.APPROACH

var position: Vector3 = Vector3.ZERO
var heading: float = 0.0  # radianos (Godot: 0 = olhando para -Z)
var pitch: float = 0.0
var speed: float = 0.0
var waypoints: Array = []  # Vector3

var runway_key: String = ""
var stand: Vector2i = Vector2i(-1, -1)
var route_cells: Array = []  # blocos que este avião vai usar (não podem ser demolidos)
var timer: float = 0.0
var warned: bool = false
var decel: float = 0.0
var accel: float = 0.0

# Planos de cada fase (preenchidos pela simulação)
var plan_rollout: Array = []  # Vector3
var plan_taxi: Array = []  # Vector3
var plan_lineup: Array = []  # Vector3
var plan_takeoff: Array = []  # Vector3
var runway_cells: Array = []  # Vector2i


func state_name() -> String:
	return STATE_NAMES.get(state, "?")


func remaining_distance() -> float:
	var total := 0.0
	var p := position
	for w in waypoints:
		var v: Vector3 = w
		total += p.distance_to(v)
		p = v
	return total
