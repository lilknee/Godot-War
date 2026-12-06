class_name FortifyMenu
extends Control



















enum Choice{GARRISON, FORTIFY}

signal chose(what: int)
signal dismissed

const CURSOR_OFF: = Vector2(14.0, 10.0)
const EDGE_KEEP: = 8.0
static var PANEL_BG: = Color(0.055, 0.062, 0.07, 0.9)
static var PANEL_RIM: = Color(0.72, 0.76, 0.8, 0.55)

var _panel: PanelContainer = null
var _hold: Button = null
var _fort: Button = null


func _init() -> void :
	name = "FortifyMenu"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

	_panel = PanelContainer.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var sb: = StyleBoxFlat.new()
	sb.bg_color = PANEL_BG
	sb.border_color = PANEL_RIM
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 6.0
	sb.content_margin_right = 6.0
	sb.content_margin_top = 4.0
	sb.content_margin_bottom = 4.0
	_panel.add_theme_stylebox_override("panel", sb)

	if RideMenu.new_look and HudLook.u2_rest:
		RideMenu.pane_on(_panel)
	add_child(_panel)

	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	_panel.add_child(row)

	_hold = _button("GARRISON")
	_hold.tooltip_text = "Go in and hold the house. Free."
	_hold.pressed.connect( func() -> void : _pick(Choice.GARRISON))
	row.add_child(_hold)
	_fort = _button("FORTIFY")
	_fort.pressed.connect( func() -> void : _pick(Choice.FORTIFY))
	row.add_child(_fort)


func _button(text: String) -> Button:
	var b: = Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(112.0, 26.0)
	if RideMenu.new_look and HudLook.u2_rest:
		RideMenu.dress(b)
	return b




func open_at(at: Vector2, cost: int, afford: bool) -> void :
	_fort.disabled = not afford
	_fort.text = "FORTIFY  %d" % cost if afford else "FORTIFY  NEED %d" % cost
	_fort.tooltip_text = ("Go in and fortify it: sandbags across every window, a flag "
		+ "over the door, and walls that take two rockets instead of one. The men "
		+ "build it over about half a minute while they hold it. %d supply." % cost)
	visible = true
	_panel.reset_size()
	var box: = _panel.get_combined_minimum_size()
	var screen: = get_viewport_rect().size
	var p: = at + CURSOR_OFF
	p.x = clampf(p.x, EDGE_KEEP, maxf(screen.x - box.x - EDGE_KEEP, EDGE_KEEP))
	p.y = clampf(p.y, EDGE_KEEP, maxf(screen.y - box.y - EDGE_KEEP, EDGE_KEEP))
	_panel.position = p
	_panel.size = box


func close() -> void :
	visible = false


func is_open() -> bool:
	return visible


func _pick(what: int) -> void :
	close()
	chose.emit(what)




func _unhandled_input(e: InputEvent) -> void :
	if not visible:
		return
	if e is InputEventMouseButton and e.pressed:
		close()
		dismissed.emit()
	elif e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
		close()
		dismissed.emit()
		get_viewport().set_input_as_handled()
