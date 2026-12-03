extends CanvasLayer
## UI: top bar (money, time), bottom bar (tools) and messages.

signal tool_selected(tool: int)
signal speed_selected(mult: float)
signal save_requested
signal load_requested
signal new_game_requested

const TOOL_NAMES := {
	0: "Select (Esc)",
	1: "Runway (1)",
	2: "Taxiway (2)",
	3: "Stand (3)",
	4: "Demolish (4)",
}

const HELP_TEXT := """CONTROLS
Camera
  Right mouse + drag: rotate
  Middle mouse + drag or WASD: pan
  Mouse wheel: zoom   Q / E: rotate   R / F: tilt

Build
  1 Runway   2 Taxiway   3 Stand   4 Demolish
  Click and drag to make a straight line.
  Esc: stop building

Game
  Space: pause   F5: save   F9: load   H: this help

How it works
  A runway must be straight and at least 8 tiles long.
  Connect the runway to stands with taxiways.
  A stand must touch a taxiway."""

var money_label: Label
var clock_label: Label
var stats_label: Label
var status_label: Label
var hover_label: Label
var msg_label: Label
var help_panel: PanelContainer
var tool_buttons := {}
var speed_buttons := {}
var _msg_time := 0.0


func _ready() -> void:
	# Top bar
	var top := PanelContainer.new()
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	add_child(top)
	var top_box := HBoxContainer.new()
	top_box.add_theme_constant_override("separation", 32)
	top.add_child(top_box)
	money_label = _label(top_box, 20)
	clock_label = _label(top_box, 20)
	stats_label = _label(top_box, 18)
	status_label = _label(top_box, 18)

	# Bottom bar
	var bottom := PanelContainer.new()
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(bottom)
	var bottom_box := HBoxContainer.new()
	bottom_box.add_theme_constant_override("separation", 8)
	bottom.add_child(bottom_box)

	var tool_group := ButtonGroup.new()
	for tool_id in TOOL_NAMES:
		var b := Button.new()
		b.text = TOOL_NAMES[tool_id]
		b.toggle_mode = true
		b.button_group = tool_group
		b.focus_mode = Control.FOCUS_NONE
		var id: int = tool_id
		b.pressed.connect(func() -> void: tool_selected.emit(id))
		bottom_box.add_child(b)
		tool_buttons[id] = b

	bottom_box.add_child(VSeparator.new())
	var speed_group := ButtonGroup.new()
	for entry in [["Pause", 0.0], ["1x", 1.0], ["2x", 2.0], ["4x", 4.0]]:
		var b := Button.new()
		b.text = entry[0]
		b.toggle_mode = true
		b.button_group = speed_group
		b.focus_mode = Control.FOCUS_NONE
		var mult: float = entry[1]
		b.pressed.connect(func() -> void: speed_selected.emit(mult))
		bottom_box.add_child(b)
		speed_buttons[mult] = b

	bottom_box.add_child(VSeparator.new())
	for entry in [["Save (F5)", "save"], ["Load (F9)", "load"], ["New game", "new"], ["Help (H)", "help"]]:
		var b := Button.new()
		b.text = entry[0]
		b.focus_mode = Control.FOCUS_NONE
		var action: String = entry[1]
		b.pressed.connect(func() -> void: _on_action(action))
		bottom_box.add_child(b)

	# Info about the tile under the mouse
	hover_label = Label.new()
	hover_label.anchor_left = 0.0
	hover_label.anchor_right = 0.0
	hover_label.anchor_top = 1.0
	hover_label.anchor_bottom = 1.0
	hover_label.offset_left = 12.0
	hover_label.offset_right = 600.0
	hover_label.offset_top = -110.0
	hover_label.offset_bottom = -70.0
	hover_label.add_theme_font_size_override("font_size", 16)
	hover_label.add_theme_constant_override("outline_size", 6)
	hover_label.add_theme_color_override("font_outline_color", Color.BLACK)
	add_child(hover_label)

	# Messages
	msg_label = Label.new()
	msg_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	msg_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg_label.position.y = 56
	msg_label.add_theme_font_size_override("font_size", 22)
	msg_label.add_theme_constant_override("outline_size", 8)
	msg_label.add_theme_color_override("font_outline_color", Color.BLACK)
	msg_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	add_child(msg_label)

	# Help
	help_panel = PanelContainer.new()
	help_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	help_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	help_panel.position.x -= 16
	var help_label := Label.new()
	help_label.text = HELP_TEXT
	help_label.add_theme_font_size_override("font_size", 15)
	help_panel.add_child(help_label)
	help_panel.visible = true
	add_child(help_panel)


func _label(parent: Control, size: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	parent.add_child(l)
	return l


func _on_action(action: String) -> void:
	match action:
		"save":
			save_requested.emit()
		"load":
			load_requested.emit()
		"new":
			new_game_requested.emit()
		"help":
			toggle_help()


func toggle_help() -> void:
	help_panel.visible = not help_panel.visible


func set_tool(tool_id: int) -> void:
	if tool_buttons.has(tool_id):
		var b: Button = tool_buttons[tool_id]
		b.button_pressed = true


func set_speed(mult: float) -> void:
	if speed_buttons.has(mult):
		var b: Button = speed_buttons[mult]
		b.button_pressed = true


func show_message(text: String) -> void:
	msg_label.text = text
	msg_label.modulate.a = 1.0
	_msg_time = 4.0


func set_hover_text(text: String) -> void:
	hover_label.text = text


func update_from(sim: Simulation) -> void:
	money_label.text = "Money: $%s" % _fmt_money(sim.money)
	var h := int(sim.minutes) / 60
	var m := int(sim.minutes) % 60
	clock_label.text = "Day %d   %02d:%02d" % [sim.day, h, m]
	stats_label.text = "Landings: %d   Takeoffs: %d   Aircraft: %d" % [sim.stats.landed, sim.stats.departed, sim.aircraft.size()]
	var runways := sim.get_runways()
	var ok := 0
	var problem := ""
	for rw in runways:
		if rw.valid:
			ok += 1
		elif problem == "":
			problem = rw.reason
	if problem != "":
		status_label.text = "Runways OK: %d   (%s)" % [ok, problem]
	else:
		status_label.text = "Runways OK: %d" % ok


func _process(delta: float) -> void:
	if _msg_time > 0.0:
		_msg_time -= delta
		if _msg_time < 1.0:
			msg_label.modulate.a = max(_msg_time, 0.0)


static func _fmt_money(v: int) -> String:
	var neg := v < 0
	var s := str(absi(v))
	var out := ""
	var count := 0
	for i in range(s.length() - 1, -1, -1):
		out = s[i] + out
		count += 1
		if count % 3 == 0 and i > 0:
			out = "," + out
	return ("-" if neg else "") + out
