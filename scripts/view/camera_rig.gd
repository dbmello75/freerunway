extends Node3D
## Câmera livre: gira, aproxima, afasta e anda pelo mapa.
## - Botão direito + arrastar: girar
## - Botão do meio + arrastar (ou WASD / setas): andar
## - Rodinha do mouse: zoom
## - Q / E: girar
## - R / F: inclinar para cima / para baixo

var yaw: float = deg_to_rad(35.0)
var pitch: float = deg_to_rad(48.0)
var distance: float = 260.0
var target: Vector3 = Vector3.ZERO
var bounds_min: Vector3 = Vector3(-100, 0, -100)
var bounds_max: Vector3 = Vector3(740, 0, 740)

var camera: Camera3D
var _rotating := false
var _panning := false

const MIN_DIST := 25.0
const MAX_DIST := 900.0
const MIN_PITCH := 10.0
const MAX_PITCH := 88.0


func _ready() -> void:
	camera = Camera3D.new()
	camera.far = 5000.0
	camera.fov = 55.0
	add_child(camera)
	camera.current = true
	_update_camera()


func _process(delta: float) -> void:
	var move := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		move.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		move.y += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		move.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		move.x += 1.0
	if move != Vector2.ZERO:
		_pan(move.normalized() * distance * 1.2 * delta)
	if Input.is_key_pressed(KEY_Q):
		yaw += 1.6 * delta
	if Input.is_key_pressed(KEY_E):
		yaw -= 1.6 * delta
	if Input.is_key_pressed(KEY_R):
		pitch = clamp(pitch + 1.0 * delta, deg_to_rad(MIN_PITCH), deg_to_rad(MAX_PITCH))
	if Input.is_key_pressed(KEY_F):
		pitch = clamp(pitch - 1.0 * delta, deg_to_rad(MIN_PITCH), deg_to_rad(MAX_PITCH))
	_update_camera()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			distance = clamp(distance * 0.88, MIN_DIST, MAX_DIST)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			distance = clamp(distance / 0.88, MIN_DIST, MAX_DIST)
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			_rotating = mb.pressed
		elif mb.button_index == MOUSE_BUTTON_MIDDLE:
			_panning = mb.pressed
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _rotating:
			yaw -= mm.relative.x * 0.006
			pitch = clamp(pitch + mm.relative.y * 0.005, deg_to_rad(MIN_PITCH), deg_to_rad(MAX_PITCH))
		elif _panning:
			_pan(-mm.relative * distance * 0.0016)


func focus_on(p: Vector3) -> void:
	target = p
	_update_camera()


func _pan(v: Vector2) -> void:
	# v.x = para a direita na tela, v.y = para baixo na tela
	var right := Vector3(cos(yaw), 0.0, -sin(yaw))
	var forward := Vector3(-sin(yaw), 0.0, -cos(yaw))
	target += right * v.x - forward * v.y
	target.x = clamp(target.x, bounds_min.x, bounds_max.x)
	target.z = clamp(target.z, bounds_min.z, bounds_max.z)


func _update_camera() -> void:
	if camera == null:
		return
	var offset := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * distance
	camera.global_position = target + offset
	camera.look_at(target, Vector3.UP)
