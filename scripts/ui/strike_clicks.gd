class_name StrikeClicks
extends RefCounted































static var on: bool = not UserArgs.args.has("--oldstrikeclick")


const REFUSED_FOR: = 1.6

const MARK_ARM: = 3.6


var first_down: = false

var second_down: = false

var refused_t: = -1000000000.0


static func _now() -> float:
	return float(Time.get_ticks_msec()) * 0.001



func reset() -> void :
	first_down = false
	second_down = false
	refused_t = -1000000000.0



func input(cl, e: InputEvent) -> bool:
	if e is InputEventKey:
		if e.pressed and e.keycode == KEY_ESCAPE:
			cl._end_airstrike()
			return true
		return false
	if e is InputEventMouseMotion:

		return first_down or second_down
	if not (e is InputEventMouseButton):
		return false
	var mb: = e as InputEventMouseButton
	if mb.button_index == MOUSE_BUTTON_RIGHT:
		if mb.pressed:
			cl._end_airstrike()
		return true
	if mb.button_index != MOUSE_BUTTON_LEFT:
		return false
	if mb.pressed:
		if cl._strike_from == Vector3.INF:
			var at: Vector3 = cl._ground_under_mouse()
			if at == Vector3.INF:
				return true
			if not cl.strike_point_ok(at):
				refused_t = _now()
				return true
			cl._strike_from = Vector3(at.x, 0.0, at.z)
			first_down = true
			return true
		second_down = true
		return true
	if first_down:
		first_down = false
		return true
	if not second_down:
		return true
	second_down = false
	if cl._strike_from == Vector3.INF:
		return true

	if not cl.strike_point_ok(cl._strike_from):
		cl._strike_from = Vector3.INF
		refused_t = _now()
		return true
	var ln: Array = lane(cl)
	if ln.size() != 2:
		return true
	cl._commit_airstrike(ln[0], ln[1])
	return true




func lane(cl) -> Array:
	var from: Vector3 = cl._strike_from
	if from == Vector3.INF:
		return []
	var game = cl.game
	var up: Vector3 = game.view_up() if game != null and game.has_method("view_up") else Vector3.FORWARD
	var to: Vector3 = cl._strike_to_fixed
	if to == Vector3.INF:
		to = cl._ground_under_mouse()
	if to == Vector3.INF:
		to = from
	return CommandLayer.strike_lane(from, to, up, true)



func words(cl) -> Array:
	if _now() - refused_t < REFUSED_FOR:
		return ["AIR STRIKE  ONLY WHERE YOU CAN SEE", true]
	if cl._strike_from == Vector3.INF:
		var at: Vector3 = cl._ground_under_mouse()
		if at != Vector3.INF and not cl.strike_point_ok(at):
			return ["AIR STRIKE  ONLY WHERE YOU CAN SEE", true]
		return ["AIR STRIKE  CLICK WHERE THE FIRST BOMBS FALL", false]
	if not cl.strike_point_ok(cl._strike_from):
		return ["AIR STRIKE  ONLY WHERE YOU CAN SEE", true]
	return ["AIR STRIKE  NOW CLICK WHICH WAY IT FLIES", false]




func words_at(cl) -> Array:
	if cl._strike_from == Vector3.INF:
		var at: Vector3 = cl._ground_under_mouse()
		if at == Vector3.INF:
			return []
		var game = cl.game
		var up: Vector3 = game.view_up() if game != null and game.has_method("view_up") else Vector3.FORWARD
		up = Vector3(up.x, 0.0, up.z).normalized() * Bomber.LANE_WIDTH * 0.5
		return [at + up, at - up]
	return lane(cl)





func draw_mark(cl, im: ImmediateMesh) -> void :
	if cl._strike_from != Vector3.INF:
		return
	var at: Vector3 = cl._ground_under_mouse()
	if at == Vector3.INF:
		return
	var col: Color = CommandLayer.STRIKE_COL if cl.strike_point_ok(at) else CommandLayer.STRIKE_BLIND
	var r: = Bomber.LANE_WIDTH * 0.5
	var y: = 0.14
	var n: = 48
	cl._line_begin(im)
	var px: float = cl._px_metres(at, 1.0)
	if px > 0.0:
		for off: float in [px * 1.2, px * 2.2, - px * 1.2, - px * 2.2]:
			_ring(im, at, r + off, y, n, CommandLayer.STRIKE_INK)
			for d: Vector3 in [Vector3(1, 0, 1).normalized(), Vector3(1, 0, -1).normalized()]:
				var s: = Vector3( - d.z, 0.0, d.x) * off
				im.surface_set_color(CommandLayer.STRIKE_INK)
				im.surface_add_vertex(Vector3(at.x - d.x * MARK_ARM + s.x, y, at.z - d.z * MARK_ARM + s.z))
				im.surface_set_color(CommandLayer.STRIKE_INK)
				im.surface_add_vertex(Vector3(at.x + d.x * MARK_ARM + s.x, y, at.z + d.z * MARK_ARM + s.z))
	for k in 3:
		var c: = Color(col.r, col.g, col.b, col.a * (1.0 - 0.3 * float(k)))
		_ring(im, at, r * (1.0 + 0.012 * float(k)), y, n, c)
	for d: Vector3 in [Vector3(1, 0, 1).normalized(), Vector3(1, 0, -1).normalized()]:
		im.surface_set_color(col)
		im.surface_add_vertex(Vector3(at.x - d.x * MARK_ARM, y, at.z - d.z * MARK_ARM))
		im.surface_set_color(col)
		im.surface_add_vertex(Vector3(at.x + d.x * MARK_ARM, y, at.z + d.z * MARK_ARM))


static func _ring(im: ImmediateMesh, at: Vector3, r: float, y: float, n: int, col: Color) -> void :
	for i in n:
		var a0: = TAU * float(i) / float(n)
		var a1: = TAU * float(i + 1) / float(n)
		im.surface_set_color(col)
		im.surface_add_vertex(Vector3(at.x + sin(a0) * r, y, at.z + cos(a0) * r))
		im.surface_set_color(col)
		im.surface_add_vertex(Vector3(at.x + sin(a1) * r, y, at.z + cos(a1) * r))
