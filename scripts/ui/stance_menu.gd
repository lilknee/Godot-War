class_name StanceMenu
extends Control
























signal chose(stance: int)
signal dismissed

const W: = 252.0
const HEAD_H: = 26.0
const ROW_H: = 44.0
const PAD: = 6.0
const CURSOR_OFF: = Vector2(14.0, 10.0)
const EDGE_KEEP: = 8.0

const OPEN_S: = 0.14
const RISE: = 5.0

const WORDS: = ["ATTACK MOVE", "DEFEND", "AMBUSH"]
const NOTES: = ["Advance and fight as they see fit", "Hold the spot you give each man", 
	"Hidden in cover until they walk in"]






const ORDER_WORDS: = ["ATTACK MOVE", "SECURE AREA", "AMBUSH", "GET OFF THE GUN", 
	"SET UP", "PACK UP", "STEALTH", "OPEN FIRE", "SCOPE", 
	"DIRECT CONTROL", "END DIRECT CONTROL", "THROW SMOKE", "THROW GRENADE", "SUPPRESS AREA", "CEASE FIRE", 
	"AUTO", "STAND", "CROUCH", "PRONE", "FIRE FREE", "RETURN FIRE", "HOLD FIRE", 
	"FIELD OF FIRE", "CLEAR FIELD", "BREACH", "BLOW THE WALL", "BOUND", "GET HIM", "GO CODE", "DEFILADE LENS", 
	"POP SMOKE", "SHELL", "CEASE FIRE", "MOUNT ON TOP", "GET OFF", "DRONE", "RECALL DRONE"]
const ORDER_NOTES: = ["Fight your way there and take it", "Clear this ground, then hold it", 
	"Lie hidden here until they walk in", "Hands off the grips, rifle back", 
	"The missile launcher on its tripod, here", "The launcher back on their backs", 
	"Hidden, holding fire until you say", "Out of hiding, shooting what they see", 
	"Look through the sniper's thermal scope", 
	"Goes exactly where you say, holds until you say", "Back on their own judgement", 
	"On the spot you click", "On the spot you click", "Open fire on the ground you mark", 
	"Stop firing on the area", 
	"His own judgement", "Upright, at a run", "Low, at the crouch walk", "On his belly, all the way there", 
	"Shoots whoever he sees", "Only once fired on", "Not a round until you say", 
	"Watches the arc you draw first", "Back to watching everything", "A door or a window you pick", 
	"In through the wall, not the door", "Two teams, one fires, one runs", "Through anything, for a mate", 
	"They wait for your word", "The ground they can see", 
	"A screen off the hull's launchers", "The main gun on what you click", "The gun off the target", 
	"Rockets and missiles onto the vehicle you click", "Down off the vehicle, beside it", 
	"Up off the spotter's back, over the ground you click", "Back to the spotter, a new battery in"]

const SHORT: = {0: "ATTACK", 1: "SECURE", 2: "AMBUSH", 3: "OFF GUN", 4: "SET UP", 5: "PACK UP", 6: "STEALTH", 7: "OPEN FIRE", 
	8: "SCOPE", 9: "DIRECT", 10: "END DIRECT", 11: "SMOKE", 12: "GRENADE", 13: "SUPPRESS", 14: "CEASE", 
	15: "AUTO", 16: "STAND", 17: "CROUCH", 18: "PRONE", 19: "FREE", 20: "RETURN", 21: "HOLD", 
	22: "FIELD", 23: "CLEAR", 24: "BREACH", 25: "BLOW WALL", 26: "BOUND", 27: "GET HIM", 28: "GO CODE", 29: "LENS", 
	30: "SMOKE", 31: "SHELL", 32: "CEASE", 33: "ON TOP", 34: "GET OFF", 35: "DRONE", 36: "RECALL"}




const GUN_OFF: = 3




const SET_UP: = 4
const PACK_UP: = 5



const STEALTH: = 6
const OPEN_FIRE: = 7
const SCOPE: = 8



const DIRECT_ON: = 9
const DIRECT_OFF: = 10
const THROW_SMOKE: = 11
const THROW_NADE: = 12
const SUPPRESS: = 13
const CEASE: = 14


const POST_AUTO: = 15
const POST_STAND: = 16
const POST_CROUCH: = 17
const POST_PRONE: = 18
const FIRE_FREE: = 19
const FIRE_RETURN: = 20
const FIRE_HOLD: = 21
const FIELD: = 22
const FIELD_CLEAR: = 23
const BREACH: = 24
const BLOW: = 25
const BOUND: = 26
const GET_HIM: = 27
const GO_CODE: = 28
const LENS: = 29
const POP_SMOKE: = 30
const SHELL: = 31
const HULL_CEASE: = 32


const MOUNT_TOP: = 33

const GET_OFF_TOP: = 34



const DRONE: = 35
const RECALL: = 36




static func unit_row(st: int) -> bool:
	return (st >= SET_UP and st < DIRECT_ON) or st == DRONE or st == RECALL

static var ATTACK_INK: = Color(0.96, 0.3, 0.24, 0.95)

var _panel: _Panel = null
var _t: = 1.0

var _wheel: CommandWheel = null


func _init() -> void :
	name = "StanceMenu"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_panel = _Panel.new()
	_panel.menu = self
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.size = Vector2(W, HEAD_H + ROW_H * 2 + PAD)
	add_child(_panel)





func open_at(at: Vector2, current: int, men: int, rows: Array = [0, 1], 
		orders: = false) -> void :
	Dossier.type()
	if _wheel != null:
		_wheel.close()
	_panel.visible = true
	_panel.orders = orders
	_panel.current = -1 if orders else current
	_panel.men = men
	_panel.hover = -1
	_panel.rows = rows.duplicate()
	_panel.size = Vector2(W, HEAD_H + ROW_H * rows.size() + PAD)
	var box: = _panel.size
	var screen: = get_viewport_rect().size
	var p: = at + CURSOR_OFF
	p.x = clampf(p.x, EDGE_KEEP, maxf(screen.x - box.x - EDGE_KEEP, EDGE_KEEP))
	p.y = clampf(p.y, EDGE_KEEP, maxf(screen.y - box.y - EDGE_KEEP, EDGE_KEEP))
	_panel.home = p
	_t = 0.0
	_step(0.0)
	visible = true



func open_wheel(at: Vector2, inner: Array, outer: Array, lit: Dictionary, off: Dictionary, men: int, by_key: = false) -> void :
	if _wheel == null:
		_wheel = CommandWheel.new()
		_wheel.menu = self
		add_child(_wheel)
	_panel.visible = false
	_panel.orders = true
	_panel.men = men
	_panel.rows = outer + inner
	_t = 1.0
	visible = true
	_wheel.open(at, inner, outer, lit, off, men, by_key)


func close() -> void :
	visible = false
	if _wheel != null:
		_wheel.close()


func is_open() -> bool:
	return visible


func _process(delta: float) -> void :
	if visible and _t < 1.0:
		_step(delta)


func _step(delta: float) -> void :
	_t = minf(_t + delta / OPEN_S, 1.0)
	var e: = 1.0 - (1.0 - _t) * (1.0 - _t)
	_panel.position = _panel.home + Vector2(0.0, RISE * (1.0 - e))
	_panel.modulate.a = e
	_panel.queue_redraw()


func _pick(i: int) -> void :
	close()
	chose.emit(i)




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






static func glyph(c: CanvasItem, stance: int, m: Vector2, u: float, col: Color, 
		w: = 1.6) -> void :
	if stance == DRONE or stance == RECALL:

		var k: = u * 0.7
		for d in [Vector2(-1.0, -1.0), Vector2(1.0, -1.0), Vector2(-1.0, 1.0), Vector2(1.0, 1.0)]:
			var p: Vector2 = m + (d as Vector2) * k * 0.72
			c.draw_line(m, p, col, w, true)
			c.draw_arc(p, u * 0.3, 0.0, TAU, 16, Color(col, col.a * 0.85), w * 0.8, true)
		c.draw_rect(Rect2(m - Vector2(u * 0.15, u * 0.22), Vector2(u * 0.3, u * 0.44)), col, true)
		if stance == RECALL:
			c.draw_line(m + Vector2(0.0, u * 0.3), m + Vector2(0.0, u * 1.05), col, w, true)
			c.draw_polyline(PackedVector2Array([m + Vector2( - u * 0.26, u * 0.78), m + Vector2(0.0, u * 1.05), 
				m + Vector2(u * 0.26, u * 0.78)]), col, w, true)
		return
	if stance >= POST_AUTO:
		_tool_glyph(c, stance, m, u, col, w)
		return
	if stance == DIRECT_ON or stance == DIRECT_OFF:

		var open: = 1.28 if stance == DIRECT_OFF else 1.0
		var l: = u * 0.46
		for sx: float in [-1.0, 1.0]:
			for sy: float in [-1.0, 1.0]:
				var p: = m + Vector2(sx, sy) * u * open
				c.draw_line(p, p - Vector2(sx * l, 0.0), col, w, true)
				c.draw_line(p, p - Vector2(0.0, sy * l), col, w, true)
		c.draw_circle(m + Vector2(0.0, - u * 0.2), u * 0.24, col, true, -1.0, true)
		c.draw_arc(m + Vector2(0.0, u * 0.56), u * 0.4, PI, TAU, 10, col, w * 0.9, true)
		return
	if stance == THROW_SMOKE:

		c.draw_arc(m + Vector2( - u * 0.52, u * 0.16), u * 0.5, PI * 0.5, PI * 1.6, 12, col, w, true)
		c.draw_arc(m + Vector2(0.0, - u * 0.24), u * 0.6, PI * 1.05, PI * 1.95, 12, col, w, true)
		c.draw_arc(m + Vector2(u * 0.52, u * 0.16), u * 0.5, - PI * 0.6, PI * 0.5, 12, col, w, true)
		c.draw_line(m + Vector2( - u * 0.52, u * 0.66), m + Vector2(u * 0.52, u * 0.66), col, w, true)
		return
	if stance == THROW_NADE:

		var body: = PackedVector2Array()
		for k in 17:
			var a: = TAU * float(k) / 16.0
			body.append(m + Vector2(cos(a) * u * 0.56, u * 0.24 + sin(a) * u * 0.72))
		c.draw_polyline(body, col, w, true)
		c.draw_line(m + Vector2( - u * 0.24, - u * 0.62), m + Vector2(u * 0.24, - u * 0.62), col, w, true)
		c.draw_line(m + Vector2(u * 0.22, - u * 0.62), m + Vector2(u * 0.7, - u * 0.08), col, w * 0.9, true)
		c.draw_arc(m + Vector2( - u * 0.48, - u * 0.86), u * 0.22, 0.0, TAU, 10, Color(col, col.a * 0.85), w * 0.8, true)
		return
	if stance == SUPPRESS or stance == CEASE:

		for k in 3:
			var y: = (float(k) - 1.0) * u * 0.56
			var x0: = - u * (1.05 if k == 1 else 0.7)
			c.draw_line(m + Vector2(x0, y), m + Vector2(x0 + u * 0.72, y), Color(col, col.a * (1.0 if k == 1 else 0.7)), 
				w * 0.9, true)
		c.draw_arc(m + Vector2(u * 0.54, 0.0), u * 0.46, 0.0, TAU, 14, col, w, true)
		if stance == CEASE:
			c.draw_line(m + Vector2( - u, u * 0.86), m + Vector2(u, - u * 0.86), col, w, true)
		return
	if stance == SCOPE:

		c.draw_arc(m, u * 0.95, 0.0, TAU, 28, col, w, true)
		for d in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			c.draw_line(m + d * u * 0.95, m + d * u * 0.42, col, w * 1.3, true)
			c.draw_line(m + d * u * 0.42, m + d * u * 0.16, Color(col, col.a * 0.7), w * 0.6, true)
		return
	if stance == OPEN_FIRE:

		c.draw_arc(m, u * 0.62, 0.0, TAU, 24, col, w, true)
		for d in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
			c.draw_line(m + d * u * 0.3, m + d * u, col, w, true)
		return
	if stance == STEALTH:

		for k in 3:
			var x: = (float(k) - 1.0) * u * 0.62
			c.draw_polyline(PackedVector2Array([m + Vector2(x - u * 0.22, - u * 0.18), 
				m + Vector2(x, - u * 0.95), m + Vector2(x + u * 0.22, - u * 0.18)]), 
				Color(col, col.a * (0.7 if k != 1 else 1.0)), w * 0.85, true)
		var lid: = PackedVector2Array()
		for k in 9:
			var t: = float(k) / 8.0
			lid.append(m + Vector2(lerpf( - u, u, t), u * 0.3 + sin(t * PI) * u * 0.42))
		c.draw_polyline(lid, col, w, true)
		c.draw_line(m + Vector2( - u, u * 0.3), m + Vector2(u, u * 0.3), Color(col, col.a * 0.8), 
			w, true)
		return
	if stance == SET_UP or stance == PACK_UP:


		var soft: = Color(col, col.a * 0.8)
		if stance == SET_UP:
			c.draw_line(m + Vector2( - u * 1.0, - u * 0.42), m + Vector2(u * 0.9, - u * 0.42), 
				col, w * 1.6, true)
			c.draw_line(m + Vector2( - u * 0.25, - u * 0.62), m + Vector2( - u * 0.25, - u * 0.3), 
				col, w, true)
			for x in [-0.75, 0.0, 0.7]:
				c.draw_line(m + Vector2(0.0, - u * 0.3), m + Vector2(u * float(x), u * 0.95), 
					soft, w * 0.85, true)
		else:
			c.draw_line(m + Vector2( - u * 0.3, - u * 1.0), m + Vector2( - u * 0.3, u * 0.55), 
				col, w * 1.6, true)
			for x in [0.05, 0.22, 0.38]:
				c.draw_line(m + Vector2(u * float(x), - u * 0.7), m + Vector2(u * float(x), u * 0.55), 
					soft, w * 0.85, true)
			c.draw_polyline(PackedVector2Array([m + Vector2(u * 0.55, u * 0.55), 
				m + Vector2(u * 0.75, u * 0.95), m + Vector2(u * 0.95, u * 0.55)]), 
				soft, w * 0.85, true)
		return
	if stance == GUN_OFF:

		c.draw_line(m + Vector2( - u * 0.95, - u * 0.3), m + Vector2(u * 0.95, - u * 0.3), 
			col, w, true)
		c.draw_line(m + Vector2( - u * 0.95, - u * 0.3), m + Vector2( - u * 0.95, - u * 0.62), 
			col, w, true)
		c.draw_line(m + Vector2( - u * 0.1, - u * 0.3), m + Vector2( - u * 0.55, u * 0.3), 
			Color(col, col.a * 0.8), w * 0.85, true)
		c.draw_line(m + Vector2( - u * 0.1, - u * 0.3), m + Vector2(u * 0.3, u * 0.3), 
			Color(col, col.a * 0.8), w * 0.85, true)
		c.draw_polyline(PackedVector2Array([m + Vector2( - u * 0.25, u * 0.95), 
			m + Vector2( - u * 0.95, u * 0.95), m + Vector2( - u * 0.68, u * 0.7)]), 
			Color(col, col.a * 0.7), w * 0.85, true)
		return
	if stance == SoldierBrain.Stance.AMBUSH:
		var top: = PackedVector2Array()
		var bot: = PackedVector2Array()
		for k in 9:
			var t: = float(k) / 8.0
			var x: = lerpf( - u, u, t)
			var y: = sin(t * PI) * u * 0.52
			top.append(m + Vector2(x, - y))
			bot.append(m + Vector2(x, y))
		c.draw_polyline(top, col, w, true)
		c.draw_polyline(bot, col, w, true)
		c.draw_circle(m, u * 0.24, Color(col, col.a * 0.8))
		c.draw_line(m + Vector2( - u * 0.78, u * 0.78), m + Vector2(u * 0.78, - u * 0.78), 
			col, w, true)
		return
	if stance == SoldierBrain.Stance.DEFEND:
		var pts: = PackedVector2Array([
			m + Vector2(0.0, - u), m + Vector2(u * 0.86, - u * 0.62), 
			m + Vector2(u * 0.78, u * 0.12), m + Vector2(0.0, u), 
			m + Vector2( - u * 0.78, u * 0.12), m + Vector2( - u * 0.86, - u * 0.62), 
			m + Vector2(0.0, - u)])
		c.draw_polyline(pts, col, w, true)
		c.draw_line(m + Vector2(0.0, - u * 0.55), m + Vector2(0.0, u * 0.55), 
			Color(col, col.a * 0.7), w * 0.8, true)
		return
	for k in 2:
		var x: = (float(k) - 0.5) * u * 0.9
		c.draw_polyline(PackedVector2Array([m + Vector2(x - u * 0.42, - u * 0.72), 
			m + Vector2(x + u * 0.42, 0.0), m + Vector2(x - u * 0.42, u * 0.72)]), 
			Color(col, col.a * (0.55 if k == 0 else 1.0)), w, true)



static func _tool_glyph(c: CanvasItem, id: int, m: Vector2, u: float, col: Color, w: float) -> void :
	var soft: = Color(col, col.a * 0.72)
	var seg: = func(ax: float, ay: float, bx: float, by: float, k: = col, ww: = w) -> void :
		c.draw_line(m + Vector2(ax, ay) * u, m + Vector2(bx, by) * u, k, ww, true)
	match id:
		POST_AUTO:
			seg.call(-0.58, 0.9, 0.0, -0.9)
			seg.call(0.0, -0.9, 0.58, 0.9)
			seg.call(-0.32, 0.28, 0.32, 0.28, soft)
		POST_STAND:
			c.draw_circle(m + Vector2(0.0, -0.8) * u, u * 0.2, col, true, -1.0, true)
			seg.call(0.0, -0.55, 0.0, 0.18)
			seg.call(0.0, 0.18, -0.34, 1.0)
			seg.call(0.0, 0.18, 0.34, 1.0)
			seg.call(0.0, -0.36, 0.66, -0.28, soft)
		POST_CROUCH:
			c.draw_circle(m + Vector2(0.14, -0.58) * u, u * 0.2, col, true, -1.0, true)
			seg.call(0.02, -0.34, -0.3, 0.24)
			seg.call(-0.3, 0.24, 0.24, 0.36)
			seg.call(0.24, 0.36, 0.04, 1.0)
			seg.call(-0.3, 0.24, -0.66, 1.0)
			seg.call(0.02, -0.2, 0.76, -0.22, soft)
		POST_PRONE:
			c.draw_circle(m + Vector2(0.72, 0.08) * u, u * 0.19, col, true, -1.0, true)
			seg.call(0.5, 0.28, -0.72, 0.58)
			seg.call(-0.72, 0.58, -1.14, 0.62)
			seg.call(0.52, 0.14, 1.16, 0.04, soft)
			seg.call(-1.14, 0.9, 1.16, 0.9, Color(col, col.a * 0.4), w * 0.8)
		FIRE_FREE:
			glyph(c, OPEN_FIRE, m, u, col, w)
		FIRE_RETURN:
			seg.call(-1.0, -0.34, 1.0, -0.34)
			seg.call(0.62, -0.68, 1.0, -0.34)
			seg.call(0.62, 0.0, 1.0, -0.34)
			seg.call(1.0, 0.42, -1.0, 0.42, soft)
			seg.call(-0.62, 0.08, -1.0, 0.42, soft)
			seg.call(-0.62, 0.76, -1.0, 0.42, soft)
		FIRE_HOLD:
			glyph(c, OPEN_FIRE, m, u, soft, w)
			seg.call(-0.9, 0.86, 0.9, -0.86)
		FIELD, FIELD_CLEAR:
			var apex: = m + Vector2(0.0, 0.92) * u
			seg.call(0.0, 0.92, -0.92, -0.42)
			seg.call(0.0, 0.92, 0.92, -0.42)
			c.draw_arc(apex, u * 1.63, deg_to_rad(-124.0), deg_to_rad(-56.0), 12, col, w, true)
			c.draw_arc(apex, u * 0.95, deg_to_rad(-124.0), deg_to_rad(-56.0), 8, soft, w * 0.8, true)
			if id == FIELD_CLEAR:
				seg.call(-0.9, 0.86, 0.9, -0.86)
		BREACH:
			c.draw_polyline(PackedVector2Array([m + Vector2(-0.66, 1.0) * u, m + Vector2(-0.66, -1.0) * u, 
				m + Vector2(0.66, -1.0) * u, m + Vector2(0.66, 1.0) * u]), col, w, true)
			c.draw_polyline(PackedVector2Array([m + Vector2(-0.22, -0.4) * u, m + Vector2(0.24, 0.0) * u, 
				m + Vector2(-0.22, 0.4) * u]), soft, w, true)
		BLOW:
			seg.call(-1.0, -1.0, -1.0, 1.0, soft)
			seg.call(1.0, -1.0, 1.0, 1.0, soft)
			for k in 8:
				var d: = Vector2.from_angle(TAU * float(k) / 8.0 + 0.39)
				var r1: = 0.74 if k % 2 == 0 else 0.5
				c.draw_line(m + d * u * 0.22, m + d * u * r1, col, w, true)
		BOUND:
			c.draw_arc(m + Vector2(-0.46, 0.34) * u, u * 0.54, PI, TAU, 10, soft, w, true)
			c.draw_arc(m + Vector2(0.46, 0.34) * u, u * 0.54, PI, TAU, 10, col, w, true)
			seg.call(1.0, 0.34, 0.74, 0.02)
			seg.call(1.0, 0.34, 1.18, 0.0)
			seg.call(-1.14, 0.72, 1.14, 0.72, Color(col, col.a * 0.4), w * 0.8)
		GET_HIM:
			c.draw_arc(m, u, 0.0, TAU, 24, soft, w, true)
			seg.call(0.0, -0.56, 0.0, 0.56, col, w * 1.5)
			seg.call(-0.56, 0.0, 0.56, 0.0, col, w * 1.5)
		GO_CODE:
			c.draw_arc(m, u, 0.0, TAU, 24, soft, w, true)
			c.draw_colored_polygon(PackedVector2Array([m + Vector2(-0.3, -0.5) * u, m + Vector2(0.56, 0.0) * u, 
				m + Vector2(-0.3, 0.5) * u]), col)
		LENS:
			c.draw_arc(m, u, 0.0, TAU, 28, col, w, true)
			c.draw_arc(m + Vector2(0.14, 0.1) * u, u * 0.62, 0.0, TAU, 20, soft, w * 0.85, true)
			c.draw_arc(m + Vector2(0.22, 0.16) * u, u * 0.28, 0.0, TAU, 14, soft, w * 0.85, true)
		POP_SMOKE:
			glyph(c, THROW_SMOKE, m, u, col, w)
		SHELL, HULL_CEASE:
			c.draw_rect(Rect2(m - Vector2(0.56, 0.72) * u, Vector2(1.12, 1.44) * u), soft, false, w * 0.9)
			c.draw_arc(m, u * 0.4, 0.0, TAU, 14, col, w, true)
			for d in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
				c.draw_line(m + d * u * 0.4, m + d * u * 0.92, col, w, true)
			if id == HULL_CEASE:
				seg.call(-1.0, 0.92, 1.0, -0.92)
		MOUNT_TOP, GET_OFF_TOP:


			seg.call(-0.95, 0.52, 0.95, 0.52)
			seg.call(-0.95, 0.52, -0.95, 0.02)
			seg.call(-0.95, 0.02, 0.22, 0.02)
			seg.call(0.22, 0.02, 0.5, 0.26)
			seg.call(0.5, 0.26, 0.95, 0.3)
			seg.call(0.95, 0.3, 0.95, 0.52)
			c.draw_arc(m + Vector2(-0.52, 0.66) * u, u * 0.2, 0.0, TAU, 10, soft, w * 0.9, true)
			c.draw_arc(m + Vector2(0.52, 0.66) * u, u * 0.2, 0.0, TAU, 10, soft, w * 0.9, true)
			if id == MOUNT_TOP:
				c.draw_circle(m + Vector2(-0.42, -0.5) * u, u * 0.17, col, true, -1.0, true)
				seg.call(-0.42, -0.3, -0.42, 0.02)
				seg.call(-0.74, -0.62, 0.3, -0.92, col, w * 1.35)
			else:
				seg.call(-0.36, -0.92, -0.36, -0.22)
				seg.call(-0.62, -0.5, -0.36, -0.2)
				seg.call(-0.1, -0.5, -0.36, -0.2)


class _Panel:
	extends Control

	var menu: StanceMenu = null
	var current: = -1
	var men: = 0
	var hover: = -1
	var home: = Vector2.ZERO

	var orders: = false

	var rows: Array = [0, 1]

	func _row_at(p: Vector2) -> int:
		var y: = p.y - StanceMenu.HEAD_H
		if y < 0.0 or p.x < 0.0 or p.x > size.x:
			return -1
		var i: = int(y / StanceMenu.ROW_H)
		return i if i >= 0 and i < rows.size() else -1

	func _gui_input(e: InputEvent) -> void :
		if e is InputEventMouseMotion:
			var h: = _row_at(e.position)
			if h != hover:
				hover = h
				queue_redraw()
		elif e is InputEventMouseButton and e.pressed\
		and e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			var i: = _row_at(e.position)
			accept_event()
			if i >= 0:
				menu._pick(int(rows[i]))
			else:
				menu.close()
				menu.dismissed.emit()

	func _notification(what: int) -> void :
		if what == NOTIFICATION_MOUSE_EXIT and hover != -1:
			hover = -1
			queue_redraw()

	func _draw() -> void :
		var r: = Rect2(Vector2.ZERO, size)
		Dossier.glass(self, r)
		Dossier.words(self, Dossier.title_font, Vector2(14.0, 17.0), 
			"ORDERS" if orders else "STANCE", 11, Dossier.MUTE)
		if men > 0:
			Dossier.words(self, Dossier.caps_font, Vector2(size.x - 14.0, 17.0), 
				"%d %s" % [men, "MAN" if men == 1 else "MEN"], 10, Dossier.FAINT, true)
		for i in rows.size():
			var st: int = rows[i]
			var top: = StanceMenu.HEAD_H + float(i) * StanceMenu.ROW_H
			var row: = Rect2(4.0, top, size.x - 8.0, StanceMenu.ROW_H - 2.0)
			var lit: = st == current
			var quiet: = st == StanceMenu.GUN_OFF
			if quiet or (i > 0 and StanceMenu.unit_row(int(rows[i - 1])))\
			or (st >= StanceMenu.DIRECT_ON and not StanceMenu.unit_row(st)\
			and (i == 0 or int(rows[i - 1]) < StanceMenu.DIRECT_ON or StanceMenu.unit_row(int(rows[i - 1]))))\
			or st == StanceMenu.DIRECT_OFF:


				draw_line(Vector2(14.0, top), Vector2(size.x - 14.0, top), 
					Color(1.0, 1.0, 1.0, 0.07), 1.0)
			if i == hover:
				draw_rect(row, MenuStyle.FILL_HOVER if not lit else MenuStyle.FILL_FOCUS)
			elif lit:
				draw_rect(row, Color(1.0, 1.0, 1.0, 0.035))
			if lit:
				draw_rect(Rect2(row.position.x, row.position.y + 7.0, 2.0, 
					row.size.y - 14.0), MenuStyle.ACCENT)
			var ink: Color = Dossier.INK if (lit or i == hover) else Dossier.DIM
			if quiet and i != hover:
				ink = Color(ink, ink.a * 0.78)
			var mid: = top + StanceMenu.ROW_H * 0.5 - 1.0
			var gcol: Color = MenuStyle.ACCENT if lit else Color(ink, 0.9)
			if orders and st == SoldierBrain.Stance.ATTACK_MOVE:
				gcol = StanceMenu.ATTACK_INK if i == hover\
				else Color(StanceMenu.ATTACK_INK, 0.78)
			StanceMenu.glyph(self, st, Vector2(28.0, mid), 7.0, gcol)
			Dossier.words(self, Dossier.caps_font, Vector2(48.0, mid - 2.0), 
				(StanceMenu.ORDER_WORDS if orders else StanceMenu.WORDS)[st], 13, ink)
			Dossier.words(self, Dossier.body_font, Vector2(48.0, mid + 13.0), 
				(StanceMenu.ORDER_NOTES if orders else StanceMenu.NOTES)[st], 11, 
				Dossier.MUTE if not lit else Dossier.DIM)

			if orders and i == hover and KeyTips.on():
				var kk: = KeyTips.key_for(String(StanceMenu.ORDER_WORDS[st]))
				if kk != "":
					KeyTips.cap(self, size.x - 12.0, mid - 6.0, kk, true)
