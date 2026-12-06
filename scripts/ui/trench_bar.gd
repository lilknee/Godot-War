class_name TrenchBar
extends Control


















const W: = 536.0
const H: = 96.0
const PAD: = 16.0
const CELL_Y: = 9.0
const CELL_H: = 47.0
const ROW_Y: = 62.0
const ROW_H: = 26.0

const FOOT: = 22.0
const NOTE_H: = 22.0

const STYLE_NOTE: = {
	0: "Long bays and sharp corners. A burst or a blast stays in its own bay.", 
	4: "Slanted legs, nothing flat. Each leg looks down the next.", 
	5: "Short bays, hard square corners. The most walls between a blast and your men.", 
	1: "A long wave along the ground. Easy to walk, and no two stretches line up.", 
	2: "A straight trench with firing bays cut out forward.", 
	3: "Exactly where your hand goes.", 
	6: "Dead straight, from where you press to where you let go.", 
	7: "Press the middle and drag out the size. A ring all the way round.", 
}
const KIND_WORD: = ["FIRE", "COMMS", "SAP", "PIT", "DUGOUT"]
const KIND_NOTE: = [
	"The one to fight from: firing posts on the enemy's side.", 
	"Narrow and quick, to bring men up under cover.", 
	"A narrow cut pushed out forward.", 
	"A round firing pit. Click to place it.", 
	"A roofed shelter. Click to place it.", 
]
const FACE_NOTE: = "Which way its firing posts look. Click to turn it round."
const UNDO_NOTE: = "Take back the last line you drew, if nobody has started on it."

var cmd = null
var _hover: = ""
var _can_undo: = false
var _t: = 0.0
var _shown: = false
var _arrow: = Vector2.UP


func _init() -> void :
	name = "TrenchBar"
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	ScreenFit.resize(self, Vector2(W, H))


func _ready() -> void :
	Dossier.warm()


func _want() -> bool:
	if cmd == null or not is_instance_valid(cmd) or TrenchFit.old or not cmd.brush_active():
		return false
	var g = cmd.get("game")
	var hud = g.get("hud") if g != null else null
	return hud == null or bool(hud.get("ui_on"))


func _process(delta: float) -> void :
	var want: = _want()
	if want != _shown:
		_shown = want
		visible = want
		if want:
			_place()
			_can_undo = cmd.can_undo_stroke()
			queue_redraw()
	if not want:
		return

	var drawing: bool = cmd._dragging
	mouse_filter = Control.MOUSE_FILTER_IGNORE if drawing else Control.MOUSE_FILTER_STOP
	var goal: = 0.45 if drawing else 1.0
	if modulate.a != goal:
		modulate.a = move_toward(modulate.a, goal, delta * 6.0)
	_t -= delta
	if _t > 0.0:
		return
	_t = 0.2
	_place()
	var can: bool = cmd.can_undo_stroke()
	var arrow: = _arrow_now()
	if can != _can_undo or arrow.distance_to(_arrow) > 0.02:
		_can_undo = can
		_arrow = arrow
		queue_redraw()



func _place() -> void :
	var room: = ScreenFit.room(self)
	var left: = room.position.x
	var right: = room.end.x
	var bar = cmd.get("_rts_sidebar")
	if bar != null and is_instance_valid(bar) and bar.has_method("used_rect"):
		var r: Rect2 = bar.used_rect()
		if r.size.x > 0.0:
			right = minf(right, r.position.x)
	var at: = Vector2((left + right - W) * 0.5, room.end.y - H - FOOT)




	if cmd.has_method("panel_rects"):
		var mine: = Rect2(at, size)
		var hit: = false
		var l2: = left
		var r2: = right
		for r: Rect2 in cmd.panel_rects():
			if r.end.y <= mine.position.y - 8.0 or r.position.y >= mine.end.y + 8.0:
				continue
			if r.grow(8.0).intersects(mine):
				hit = true
			if r.get_center().x < room.get_center().x:
				l2 = maxf(l2, r.end.x)
			else:
				r2 = minf(r2, r.position.x)
		if hit and r2 - l2 >= W + 20.0:
			at.x = (l2 + r2 - W) * 0.5
	position = ScreenFit.inside(Rect2(at, size), room, 8.0).round()



func _arrow_now() -> Vector2:
	var g = cmd.get("game")
	var cam: Camera3D = g.view_camera() if g != null and g.has_method("view_camera") else null
	if cam == null:
		return Vector2.UP
	var f: Vector2 = cmd._brush_front()
	var o: = cam.unproject_position(Vector3.ZERO)
	var e: = cam.unproject_position(Vector3(f.x, 0.0, f.y) * 8.0)
	var d: = e - o
	return d.normalized() if d.length_squared() > 0.0001 else Vector2.UP


func _cell_rect(i: int) -> Rect2:
	var cw: = (W - PAD * 2.0) / float(CommandLayer.BRUSH_STYLE_ORDER.size())
	return Rect2(PAD + cw * float(i), CELL_Y, cw, CELL_H)


func _kind_rect(i: int) -> Rect2:
	var x: = PAD
	Dossier.type()
	for k in i:
		x += Dossier.width(Dossier.caps_font, KIND_WORD[k], 9) + 20.0
	return Rect2(x - 7.0, ROW_Y, Dossier.width(Dossier.caps_font, KIND_WORD[i], 9) + 14.0, ROW_H)


func _face_rect() -> Rect2:
	return Rect2(W - PAD - 134.0, ROW_Y, 76.0, ROW_H)


func _undo_rect() -> Rect2:
	return Rect2(W - PAD - 50.0, ROW_Y, 50.0, ROW_H)


func _part_at(p: Vector2) -> String:
	for i in CommandLayer.BRUSH_STYLE_ORDER.size():
		if _cell_rect(i).has_point(p):
			return "s%d" % CommandLayer.BRUSH_STYLE_ORDER[i]
	for i in KIND_WORD.size():
		if _kind_rect(i).has_point(p):
			return "k%d" % i
	if _face_rect().has_point(p):
		return "f"
	if _undo_rect().has_point(p):
		return "u"
	return ""


func _gui_input(e: InputEvent) -> void :
	if e is InputEventMouseMotion:
		var part: = _part_at((e as InputEventMouseMotion).position)
		if part != _hover:
			_hover = part
			queue_redraw()
		accept_event()
	elif e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
		var b: = e as InputEventMouseButton
		if b.button_index == MOUSE_BUTTON_LEFT:
			press(_part_at(b.position))
		accept_event()
	elif e is InputEventMouseButton:
		accept_event()



func press(part: String) -> void :
	if part == "" or cmd == null:
		return
	match part[0]:
		"s":
			cmd.set_brush_style(int(part.substr(1)))
		"k":
			cmd.set_brush_kind(int(part.substr(1)))
		"f":
			cmd.flip_brush()
			_arrow = _arrow_now()
		"u":
			cmd.undo_stroke()
			_can_undo = cmd.can_undo_stroke()
	queue_redraw()


func _notification(what: int) -> void :
	if what == NOTIFICATION_MOUSE_EXIT and _hover != "":
		_hover = ""
		queue_redraw()



static func glyph(style: int) -> PackedVector2Array:
	match style:
		0:
			return PackedVector2Array([Vector2(0.0, 0.72), Vector2(0.24, 0.72), Vector2(0.29, 0.28), 
				Vector2(0.6, 0.28), Vector2(0.65, 0.72), Vector2(0.9, 0.72), Vector2(0.95, 0.28), Vector2(1.0, 0.28)])
		4:
			return PackedVector2Array([Vector2(0.0, 0.76), Vector2(0.2, 0.24), Vector2(0.4, 0.76), 
				Vector2(0.6, 0.24), Vector2(0.8, 0.76), Vector2(1.0, 0.24)])
		5:
			return PackedVector2Array([Vector2(0.0, 0.74), Vector2(0.2, 0.74), Vector2(0.2, 0.26), 
				Vector2(0.4, 0.26), Vector2(0.4, 0.74), Vector2(0.6, 0.74), Vector2(0.6, 0.26), 
				Vector2(0.8, 0.26), Vector2(0.8, 0.74), Vector2(1.0, 0.74)])
		1:
			var out: = PackedVector2Array()
			for i in 25:
				var t: = float(i) / 24.0
				out.append(Vector2(t, 0.5 - 0.3 * sin(t * TAU * 1.5)))
			return out
		2:
			return PackedVector2Array([Vector2(0.0, 0.68), Vector2(0.16, 0.68), Vector2(0.21, 0.26), 
				Vector2(0.37, 0.26), Vector2(0.42, 0.68), Vector2(0.6, 0.68), Vector2(0.65, 0.26), 
				Vector2(0.81, 0.26), Vector2(0.86, 0.68), Vector2(1.0, 0.68)])
		3:
			var out: = PackedVector2Array()
			for i in 25:
				var t: = float(i) / 24.0
				out.append(Vector2(t, 0.56 - 0.26 * sin(t * 5.1 + 0.4) - 0.09 * sin(t * 14.0)))
			return out
		6:
			return PackedVector2Array([Vector2(0.0, 0.5), Vector2(1.0, 0.5)])
	var ring: = PackedVector2Array()
	for i in 29:
		var a: = TAU * float(i) / 28.0
		ring.append(Vector2(0.5 + cos(a) * 0.21, 0.5 + sin(a) * 0.42))
	return ring


func _draw() -> void :
	if cmd == null:
		return
	Dossier.type()
	Dossier.glass(self, Rect2(Vector2.ZERO, Vector2(W, H)))
	var line_kind: bool = TrenchBrush.is_line(cmd._brush_kind)

	for i in CommandLayer.BRUSH_STYLE_ORDER.size():
		var st: int = CommandLayer.BRUSH_STYLE_ORDER[i]
		var r: = _cell_rect(i)
		var on: bool = line_kind and st == cmd._brush_style
		var hot: = _hover == "s%d" % st
		if hot:
			draw_rect(r.grow(-1.0), Color(1.0, 1.0, 1.0, 0.06))
		var ink: Color = Dossier.INK if on or hot else (Dossier.DIM if line_kind else Dossier.MUTE)
		var box: = Rect2(r.position + Vector2(9.0, 5.0), Vector2(r.size.x - 18.0, 20.0))
		var pts: = glyph(st)
		for k in pts.size():
			pts[k] = box.position + pts[k] * box.size
		draw_polyline(pts, Color(ink, 1.0 if on else 0.8), 2.0 if on else 1.4, true)
		var word: String = CommandLayer.BRUSH_STYLE_NAME[st]
		var ww: = Dossier.width(Dossier.caps_font, word, 8)
		Dossier.words(self, Dossier.caps_font, Vector2(r.position.x + (r.size.x - ww) * 0.5, 
			r.position.y + 39.0), word, 8, ink)
		if on:
			draw_line(Vector2(r.position.x + 9.0, r.end.y), Vector2(r.end.x - 9.0, r.end.y), 
				Color(Dossier.INK, 0.9), 1.0)
	draw_line(Vector2(PAD, ROW_Y - 1.5), Vector2(W - PAD, ROW_Y - 1.5), Dossier.HAIR, 1.0)

	var base: = ROW_Y + ROW_H * 0.5 + 3.5
	for i in KIND_WORD.size():
		var r: = _kind_rect(i)
		var on: bool = i == cmd._brush_kind
		var hot: = _hover == "k%d" % i
		if hot:
			draw_rect(r.grow(-2.0), Color(1.0, 1.0, 1.0, 0.06))
		var ink: Color = Dossier.INK if on or hot else Dossier.MUTE
		Dossier.words(self, Dossier.caps_font, Vector2(r.position.x + 7.0, base), KIND_WORD[i], 9, ink)
		if on:
			draw_line(Vector2(r.position.x + 7.0, base + 4.0), Vector2(r.end.x - 7.0, base + 4.0), 
				Color(Dossier.INK, 0.9), 1.0)

	var fr: = _face_rect()
	var hot_f: = _hover == "f"
	if hot_f:
		draw_rect(fr.grow(-2.0), Color(1.0, 1.0, 1.0, 0.06))
	var fink: Color = Dossier.INK if hot_f or cmd._brush_flip else Dossier.MUTE
	Dossier.words(self, Dossier.caps_font, Vector2(fr.position.x + 7.0, base), "FACING", 9, fink)
	var c: = Vector2(fr.end.x - 13.0, fr.position.y + fr.size.y * 0.5)
	var a: = _arrow.normalized()
	var s: = Vector2( - a.y, a.x)
	var tip: = c + a * 6.0
	draw_line(c - a * 6.0, tip, fink, 1.4, true)
	draw_polyline(PackedVector2Array([tip - a * 4.5 + s * 3.5, tip, tip - a * 4.5 - s * 3.5]), fink, 1.4, true)

	var ur: = _undo_rect()
	var hot_u: = _hover == "u" and _can_undo
	if hot_u:
		draw_rect(ur.grow(-2.0), Color(1.0, 1.0, 1.0, 0.06))
	Dossier.words(self, Dossier.caps_font, Vector2(ur.end.x - 7.0, base), "UNDO", 9, 
		Dossier.INK if hot_u else (Dossier.DIM if _can_undo else Color(Dossier.MUTE, 0.45)), true)

	var note: = _note()
	if note != "":
		var nw: = Dossier.width(Dossier.body_font, note, 11) + 22.0
		var nr: = Rect2((W - nw) * 0.5, - NOTE_H - 5.0, nw, NOTE_H)
		draw_rect(nr, Color(0.03, 0.03, 0.035, 0.82))
		Dossier.words(self, Dossier.body_font, nr.position + Vector2(11.0, 15.0), note, 11, Dossier.INK)


func _note() -> String:
	if _hover == "":
		return ""
	match _hover[0]:
		"s":
			return String(STYLE_NOTE.get(int(_hover.substr(1)), ""))
		"k":
			return KIND_NOTE[int(_hover.substr(1))]
		"f":
			return FACE_NOTE
		"u":
			return UNDO_NOTE
	return ""
