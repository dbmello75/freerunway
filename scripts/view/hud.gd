extends CanvasLayer
## UI: top bar (money, time), bottom bar (tools) and messages.

signal tool_selected(tool: int)
signal speed_selected(mult: float)
signal save_requested
signal load_requested
signal new_game_requested
signal start_requested(start_year: int, months_per_day: int)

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
  A stand must touch a taxiway.
  Flights only arrive in daylight (06:00-20:00).
  At midnight history jumps forward: new aircraft
  appear and old ones retire."""

var money_label: Label
var clock_label: Label
var stats_label: Label
var status_label: Label
var hover_label: Label
var msg_label: Label
var help_panel: PanelContainer
var start_panel: PanelContainer
var era_option: OptionButton
var period_option: OptionButton
var start_cancel_button: Button
var news_panel: PanelContainer
var news_title: Label
var news_label: Label
var _era_years: Array = []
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

	_make_start_panel()
	_make_news_panel()


func _centered_panel() -> PanelContainer:
	var p := PanelContainer.new()
	p.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	p.visible = false
	add_child(p)
	return p


func _make_start_panel() -> void:
	start_panel = _centered_panel()
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	start_panel.add_child(box)
	var title := _label(box, 24)
	title.text = "New game"
	var era_label := _label(box, 16)
	era_label.text = "Start in:"
	era_option = OptionButton.new()
	era_option.focus_mode = Control.FOCUS_NONE
	box.add_child(era_option)
	var period_label := _label(box, 16)
	period_label.text = "History moves forward each game day by:\n(fixed for the whole game)"
	period_option = OptionButton.new()
	period_option.focus_mode = Control.FOCUS_NONE
	for months in GameCalendar.PERIOD_CHOICES:
		period_option.add_item(GameCalendar.period_text(months), months)
	box.add_child(period_option)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	box.add_child(buttons)
	var start := Button.new()
	start.text = "Start"
	start.focus_mode = Control.FOCUS_NONE
	start.pressed.connect(_on_start_pressed)
	buttons.add_child(start)
	start_cancel_button = Button.new()
	start_cancel_button.text = "Cancel"
	start_cancel_button.focus_mode = Control.FOCUS_NONE
	start_cancel_button.pressed.connect(func() -> void: start_panel.visible = false)
	buttons.add_child(start_cancel_button)


func _make_news_panel() -> void:
	news_panel = _centered_panel()
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	news_panel.add_child(box)
	news_title = _label(box, 24)
	news_label = _label(box, 16)
	var ok := Button.new()
	ok.text = "OK"
	ok.focus_mode = Control.FOCUS_NONE
	ok.pressed.connect(func() -> void: news_panel.visible = false)
	box.add_child(ok)


## Fills the era list (only eras marked as start options) for the new game window.
func set_eras(eras: Array) -> void:
	era_option.clear()
	_era_years.clear()
	for e in eras:
		var era: Dictionary = e
		if bool(era.get("start_option", false)):
			era_option.add_item("%d - %s" % [int(era.year), str(era.name)])
			_era_years.append(int(era.year))
	if _era_years.is_empty():
		era_option.add_item(str(GameCalendar.EARLIEST_YEAR))
		_era_years.append(GameCalendar.EARLIEST_YEAR)


func show_start(can_cancel: bool) -> void:
	news_panel.visible = false
	start_cancel_button.visible = can_cancel
	start_panel.visible = true


func is_start_open() -> bool:
	return start_panel.visible


func _on_start_pressed() -> void:
	start_panel.visible = false
	var year: int = _era_years[maxi(era_option.selected, 0)]
	start_requested.emit(year, period_option.get_selected_id())


func show_news(date_text: String, lines: Array) -> void:
	news_title.text = "News: %s" % date_text
	news_label.text = "\n".join(lines)
	news_panel.visible = true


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
	var era := sim.era_for(sim.calendar.year())
	clock_label.text = "%s   Day %d   %02d:%02d%s" % [sim.calendar.date_text(), sim.day, h, m, "" if sim.is_open() else " (closed at night)"]
	if not era.is_empty():
		clock_label.tooltip_text = str(era.name)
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
