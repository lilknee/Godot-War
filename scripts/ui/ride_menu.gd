class_name RideMenu
extends Control


































enum Choice{COVER, MOUNT, DISMOUNT, REPAIR}

signal chose(what: int)
signal dismissed




const CURSOR_OFF: = Vector2(14.0, 10.0)
const EDGE_KEEP: = 8.0

static var PANEL_BG: = Color(0.055, 0.062, 0.07, 0.9)
static var PANEL_RIM: = Color(0.72, 0.76, 0.8, 0.55)





static var new_look: = not UserArgs.args.has("--oldrightmenus") and not UserArgs.args.has("--oldhud")

var _row: HBoxContainer = null
var _cover: Button = null
var _mount: Button = null
var _off: Button = null
var _fix: Button = null
var _panel: PanelContainer = null


func _init() -> void :
	name = "RideMenu"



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
	if new_look and HudLook.u2_rest:
		pane_on(_panel)
	add_child(_panel)

	_row = HBoxContainer.new()
	_row.add_theme_constant_override("separation", 6)
	_panel.add_child(_row)

	_cover = _button("TAKE COVER")
	_cover.pressed.connect(_on_cover)
	_row.add_child(_cover)
	_mount = _button("MOUNT UP")
	_mount.pressed.connect(_on_mount)
	_row.add_child(_mount)
	_off = _button("DISMOUNT")
	_off.pressed.connect(_on_dismount)
	_row.add_child(_off)
	_fix = _button("REPAIR")
	_fix.tooltip_text = "The men you hold mend it. It must stay put."
	_fix.pressed.connect(_on_repair)
	_row.add_child(_fix)

	set_process(false)


func _button(text: String) -> Button:
	var b: = Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(112.0, 26.0)
	if new_look and HudLook.u2_rest:
		dress(b)
	return b




static func pane_on(panel: PanelContainer) -> void :
	var bare: = StyleBoxEmpty.new()
	bare.set_content_margin_all(HudLook.PAD)
	panel.add_theme_stylebox_override("panel", bare)
	panel.draw.connect( func() -> void : HudLook.pane(panel, Rect2(Vector2.ZERO, panel.size)))




static func dress(b: Button) -> void :
	Dossier.type()
	for st: Array in [["normal", HudLook.PLAIN], ["hover", HudLook.HOT], ["pressed", HudLook.ON], 
			["hover_pressed", HudLook.ON], ["disabled", HudLook.DEAD]]:
		var box: = HudLook.tile_box(int(st[1])).duplicate() as StyleBoxFlat
		box.content_margin_left = 10.0
		box.content_margin_right = 10.0
		b.add_theme_stylebox_override(String(st[0]), box)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())


	b.add_theme_font_override("font", Dossier.caps_font)
	b.add_theme_font_size_override("font_size", 16)
	b.custom_minimum_size.y = maxf(b.custom_minimum_size.y, 32.0)
	b.add_theme_color_override("font_color", Dossier.INK)
	b.add_theme_color_override("font_hover_color", Dossier.INK)
	b.add_theme_color_override("font_pressed_color", HudLook.GOLD)
	b.add_theme_color_override("font_hover_pressed_color", HudLook.GOLD)
	b.add_theme_color_override("font_disabled_color", Color(Dossier.MUTE, 0.85))


















func open_at(at: Vector2, seats: int, aboard: = 0, repair: = false, 
		cover: = true) -> void :

	_after_until = 0.0
	_panel.modulate.a = 1.0
	_mount.remove_theme_color_override("font_color")
	_mount.remove_theme_color_override("font_hover_color")
	_mount.disabled = seats <= 0
	_mount.text = "MOUNT UP" if seats > 0 else "HULL IS FULL"
	_mount.tooltip_text = "" if seats > 0 else\
	"Every seat on this hull is taken or claimed."
	_off.visible = aboard > 0
	_off.tooltip_text = "Everybody off. %d aboard." % aboard
	_fix.visible = repair
	_cover.visible = cover
	visible = true


	_panel.reset_size()
	var box: = _panel.get_combined_minimum_size()
	var screen: = get_viewport_rect().size
	var p: = at + CURSOR_OFF
	p.x = clampf(p.x, EDGE_KEEP, maxf(screen.x - box.x - EDGE_KEEP, EDGE_KEEP))
	p.y = clampf(p.y, EDGE_KEEP, maxf(screen.y - box.y - EDGE_KEEP, EDGE_KEEP))
	_panel.position = p
	_panel.size = box






const AFTER_S: = 4.5
static var NOW_GOLD: = Color(0.93, 0.78, 0.36)
var _after_until: = 0.0


func open_after(at: Vector2) -> void :
	open_at(at, 1, 0, false, true)
	_mount.text = "MOUNTING"
	_mount.add_theme_color_override("font_color", NOW_GOLD)
	_mount.add_theme_color_override("font_hover_color", NOW_GOLD)
	_after_until = float(Time.get_ticks_msec()) * 0.001 + AFTER_S
	set_process(true)


func _process(_delta: float) -> void :
	if _after_until <= 0.0:
		set_process(false)
		return
	if not visible:
		_after_until = 0.0
		set_process(false)
		return
	var left: = _after_until - float(Time.get_ticks_msec()) * 0.001

	_panel.modulate.a = clampf(left / 0.5, 0.0, 1.0)
	if left <= 0.0:
		close()
		dismissed.emit()


func close() -> void :
	visible = false
	_after_until = 0.0
	if _panel != null:
		_panel.modulate.a = 1.0
	if _mount != null:
		_mount.remove_theme_color_override("font_color")
		_mount.remove_theme_color_override("font_hover_color")


func is_open() -> bool:
	return visible


func _on_cover() -> void :
	close()
	chose.emit(Choice.COVER)


func _on_mount() -> void :
	close()
	chose.emit(Choice.MOUNT)


func _on_dismount() -> void :
	close()
	chose.emit(Choice.DISMOUNT)


func _on_repair() -> void :
	close()
	chose.emit(Choice.REPAIR)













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
