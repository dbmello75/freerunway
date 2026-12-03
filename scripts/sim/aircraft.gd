class_name Aircraft
extends RefCounted
## One aircraft in the simulation. Data only: the visual part reads from here.

enum State { APPROACH, ROLLOUT, TAXI_IN, PARKED, TAXI_OUT, HOLD, LINEUP, TAKEOFF, CLIMB }

const STATE_NAMES := {
	State.APPROACH: "Approach",
	State.ROLLOUT: "Landing",
	State.TAXI_IN: "Taxiing",
	State.PARKED: "Boarding",
	State.TAXI_OUT: "Taxiing",
	State.HOLD: "Holding for runway",
	State.LINEUP: "Lining up",
	State.TAKEOFF: "Taking off",
	State.CLIMB: "Climbing",
}

var id: int = 0
var type: Dictionary = {}
var callsign: String = ""
var state: int = State.APPROACH

var position: Vector3 = Vector3.ZERO
var heading: float = 0.0  # radians (Godot: 0 = facing -Z)
var pitch: float = 0.0
var speed: float = 0.0
var waypoints: Array = []  # Vector3

var runway_key: String = ""
var stand: Vector2i = Vector2i(-1, -1)
var route_cells: Array = []  # tiles this aircraft will use (cannot be demolished)
var timer: float = 0.0
var warned: bool = false
var decel: float = 0.0
var accel: float = 0.0

# Plans for each phase (filled in by the simulation)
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
