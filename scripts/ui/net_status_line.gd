class_name NetStatusLine
extends CanvasLayer






















static var on: bool = not UserArgs.args.has("--oldnetline")

static var test_state: Array = []


const LAYER: = 45

const PX: = 11
static var INK: = Color(0.83, 0.68, 0.36)
static var ALERT_INK: = Color(0.93, 0.62, 0.4)

const GAP: = 10.0
const CLEAR: = 12.0

const ALERT_Y: = 116.0

const FIND_S: = 4.0
const ROOM_S: = 1.0

var game: Node = null
var compact: = ""
var short: = ""
var attention: = ""

var _view: _Lines = null
var _layers: Array = []
var _find_t: = 0.0
var _room_t: = 0.0

var _shown: = ""
var _at: = Vector2.ZERO

var _alert_y: = ALERT_Y


func _ready() -> void :
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_view = _Lines.new()
	_view.owner_line = self
	_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_view.mouse_filter = Control.MOUSE_FILTER_IGNORE


	add_child(_view)


	TopRow.follows(_view, _row_moved)
	visible = false




func show_state(c: String, s: String, a: String) -> void :
	if c == compact and s == short and a == attention:
		return
	compact = c
	short = s
	attention = a
	_room_t = 0.0
	_place_alert()
	visible = c != "" or a != ""
	_view.queue_redraw()


func _process(delta: float) -> void :
	if not visible:
		return
	_find_t -= delta
	_room_t -= delta
	if _room_t > 0.0:
		return
	_room_t = ROOM_S
	if _find_t <= 0.0:
		_find_t = FIND_S
		_layers = _ui_layers()
	_place()
	_place_alert()
	_view.queue_redraw()







static var alert_clear: bool = not UserArgs.args.has("--oldalertline")


func _place_alert() -> void :
	_alert_y = ALERT_Y
	if attention == "" or not alert_clear or not is_inside_tree():
		return
	Dossier.type()
	var view: = get_viewport().get_visible_rect()
	var w: = Dossier.width(Dossier.caps_font, attention, PX)
	var band: = Rect2(roundf(view.size.x * 0.5 - w * 0.5) - 18.0, ALERT_Y - 13.0, w + 36.0, 19.0)
	var off: = ScreenFit.room_for(band, ScreenFit.standing(get_tree().root, view, self), PackedFloat32Array([0.0]), 0.0, 
		8.0, true, view.size.y * 0.5)
	if off != Vector2.INF:
		_alert_y = ALERT_Y + off.y



func _row_moved() -> void :
	_room_t = 0.0
	if _shown != "":
		_place()
		_view.queue_redraw()



func _place() -> void :
	_shown = ""
	if compact == "":
		return
	Dossier.type()
	var x: = chip_end(game)
	var h: = float(PauseMenu.ICON_SIZE)
	var top: = float(PauseMenu.ICON_INSET)
	var room: = room_right(x, top, h) - x - CLEAR
	for s in [compact, short]:
		if s != "" and Dossier.width(Dossier.caps_font, s, PX) <= room:
			_shown = s
			break
	_at = Vector2(roundf(x), roundf(top + h * 0.5 + PX * 0.36))



static func chip_end(g: Node) -> float:


	if TopRow.on:
		return TopRow.end() + GAP
	var x: = float(PauseMenu.ICON_INSET)
	if g == null or not is_instance_valid(g):
		return x
	var corner: Array = []
	var pm = g.get("pause_menu")
	if pm != null and is_instance_valid(pm):
		corner.append(pm.get("_icon"))
	var cl = g.get("command")
	if cl != null and is_instance_valid(cl):
		var tut = cl.get("_tutorial")
		if tut != null and is_instance_valid(tut):
			corner.append(tut.get("_button"))
		var guide = cl.get("_guide")
		if guide != null and is_instance_valid(guide):
			corner.append(guide.get("chip"))
			corner.append(guide.get("keys_chip"))
			corner.append(guide.get("tips_chip"))
	var ng = g.get("net_game")
	if ng != null and is_instance_valid(ng):
		var ro = ng.get("_roster")
		if ro != null and is_instance_valid(ro) and ro.visible:
			corner.append(ro.chip())
	for b in corner:
		if b is Control and is_instance_valid(b) and (b as Control).is_visible_in_tree():
			x = maxf(x, (b as Control).get_global_rect().end.x)
	return x + GAP




func room_right(x: float, top: float, h: float) -> float:
	var vw: = get_viewport().get_visible_rect().size.x
	var edge: = vw
	var band: = Rect2(x, top, vw, h)
	for ly in _layers:
		if not is_instance_valid(ly) or ly == self or not (ly as CanvasLayer).visible:
			continue
		for n in (ly as Node).find_children("*", "Control", true, false):
			var c: = n as Control
			if not c.is_visible_in_tree() or c.size.x < 2.0 or c.size.y < 2.0:
				continue
			if c.has_meta(ScreenFit.FREE) or c.modulate.a < ScreenFit.SEEN_ALPHA:
				continue
			var r: = c.get_global_rect()

			if r.size.x >= vw * 0.8:
				continue
			if r.position.x + 0.5 < x or not r.intersects(band):
				continue
			edge = minf(edge, r.position.x)
	return edge







static var cheap_walk: bool = not UserArgs.args.has("--oldlayerwalk")



func _ui_layers() -> Array:
	if cheap_walk:
		var found: Array = ScreenFit.layers(get_tree().root)
		found.erase(self)
		return found
	var out: Array = []
	var tops: Array = get_tree().root.get_children()
	if game != null and is_instance_valid(game):
		tops.append_array(game.get_children())
	for n in tops:
		if n is CanvasLayer and n != self:
			out.append(n)




	if game != null and is_instance_valid(game):
		for n in game.find_children("*", "CanvasLayer", true, false):
			if n != self and not out.has(n):
				out.append(n)
	return out



class _Lines extends Control:
	var owner_line: NetStatusLine = null



	func screen_parts() -> Array:
		var out: Array = []
		if owner_line == null:
			return out
		Dossier.type()
		if owner_line._shown != "":
			out.append(Rect2(owner_line._at.x, owner_line._at.y - float(PX), Dossier.width(Dossier.caps_font, owner_line._shown, PX), float(PX) + 3.0))
		var a: = owner_line.attention
		if a != "":
			var w: = Dossier.width(Dossier.caps_font, a, PX)
			out.append(Rect2(roundf(size.x * 0.5 - w * 0.5) - 18.0, owner_line._alert_y - 13.0, w + 36.0, 19.0))
		return out

	func _draw() -> void :
		if owner_line == null:
			return
		Dossier.type()
		if owner_line._shown != "":
			var at: = owner_line._at
			Dossier.words(self, Dossier.caps_font, at + Vector2(1.0, 1.0), owner_line._shown, PX, Color(0, 0, 0, 0.75))
			Dossier.words(self, Dossier.caps_font, at, owner_line._shown, PX, NetStatusLine.INK)
		var a: = owner_line.attention
		if a == "":
			return
		var w: = Dossier.width(Dossier.caps_font, a, PX)
		var at2: = Vector2(roundf(size.x * 0.5 - w * 0.5), owner_line._alert_y)
		var band: = Rect2(at2.x - 18.0, at2.y - 13.0, w + 36.0, 19.0)
		var shade: = SupplyDropMark.SHADE
		var clear: = Color(shade, 0.0)
		draw_rect(band, shade)
		draw_polygon(PackedVector2Array([Vector2(band.end.x, band.position.y), Vector2(band.end.x + 28.0, band.position.y), 
			Vector2(band.end.x + 28.0, band.end.y), Vector2(band.end.x, band.end.y)]), PackedColorArray([shade, clear, clear, shade]))
		draw_polygon(PackedVector2Array([Vector2(band.position.x, band.position.y), Vector2(band.position.x - 28.0, band.position.y), 
			Vector2(band.position.x - 28.0, band.end.y), Vector2(band.position.x, band.end.y)]), PackedColorArray([shade, clear, clear, shade]))
		Dossier.words(self, Dossier.caps_font, at2, a, PX, NetStatusLine.ALERT_INK)
