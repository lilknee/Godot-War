class_name PanelTuck
extends Button





















const TAB_W: = 22.0
const TAB_H: = 40.0

const DROP: = 4.0


const RADAR_OVERLAP: = -8.0


const EDGE_GAP: = 12.0


static var enabled: = not UserArgs.args.has("--nopaneltuck")

var game: Node = null

var target: = ""

var _tucked: = false

var _look_version: = -1


func _ready() -> void :
	name = "PanelTuck"
	focus_mode = Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_STOP

	flat = false
	ScreenFit.resize(self, Vector2(TAB_W, TAB_H))
	_dress()
	add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	pressed.connect(_on_pressed)
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)
	visible = false



func _dress() -> void :
	var look: = ConsoleLook.current()
	_look_version = ConsoleLook.version
	for state in ["normal", "hover", "pressed", "hover_pressed"]:
		add_theme_stylebox_override(state, look.tuck_box(state))
	queue_redraw()




func sync(hud: Node) -> void :
	if _look_version != ConsoleLook.version:
		_dress()
	target = _target(hud) if enabled else ""
	var want: = target != ""
	if visible != want:
		visible = want
	if not want:
		return
	var tucked: = bool(hud.get("panels_tucked"))
	var w: = get_viewport_rect().size.x
	var at: = Vector2.ZERO
	if tucked:
		at.x = w - TAB_W - EDGE_GAP
	elif target == "rts":
		at.x = w - RtsSidebar.PANEL_W - RtsSidebar.EDGE_PAD - TAB_W\
		+ ConsoleLook.current().tuck_overlap()
	else:
		at.x = w - FieldRadar.W - FieldRadar.MARGIN - TAB_W + RADAR_OVERLAP
	at.y = (RtsSidebar.EDGE_PAD if target == "rts" else FieldRadar.MARGIN) + DROP
	if position != at:
		position = at
	if tucked != _tucked:
		_tucked = tucked
		queue_redraw()




func _target(hud: Node) -> String:
	if game == null or not is_instance_valid(game) or not bool(hud.get("ui_on")):
		return ""
	var cmd = game.get("command")
	if cmd != null and is_instance_valid(cmd):
		var sb = cmd.get("_rts_sidebar")
		if sb != null and is_instance_valid(sb):
			return "rts"
	var fr = hud.get("_radar")
	if fr != null and is_instance_valid(fr) and fr.available(hud):
		return "radar"
	return ""


func _on_pressed() -> void :
	var hud = game.get("hud") if game != null else null
	if hud != null:
		hud.call("set_panels_tucked", not bool(hud.get("panels_tucked")))


func _draw() -> void :
	ConsoleLook.current().draw_tuck(self, _tucked, is_hovered())
