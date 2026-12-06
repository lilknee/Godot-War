class_name OrderDrag
extends RefCounted























const DIRECT: = preload("res://scripts/ai/direct_control.gd")
const BORROWED: = preload("res://scripts/ui/borrowed_hand.gd")


const DRAG_MIN_M: = 1.0

const MIN_SP: = 1.5
const RANK: = 2.6

const MAX_LEN: = 64.0

const SNAP: = 2.2

const REPLAN_M: = 0.3
const STALE_MS: = 300

const RIDE_WAIT: = 14.0

const PRESS_S: = 0.16

var cl = null

var on: = false
var line: = false
var a: = Vector3.INF
var b: = Vector3.INF
var plan: Array = []
var _plan_b: = Vector3.INF
var _plan_ms: = 0
var _plan_key: = 0
var _press_ms: = 0

var pending: Array = []


static var lines_given: = 0
static var clicks_given: = 0
static var handed_back: = 0
static var debussed: = 0


func _init(layer) -> void :
	cl = layer





func press(to: Vector3) -> bool:
	if not CommandLayout.on or to == Vector3.INF or cl.build_mode or cl.spectating or cl.selected_men.is_empty():
		return false
	on = true
	line = false
	a = to
	b = Vector3.INF
	plan = []
	_plan_b = Vector3.INF
	_press_ms = Time.get_ticks_msec()
	cl._defend_press = to
	cl._defend_screen = cl.get_viewport().get_mouse_position()
	cl._defend_face = Vector3.ZERO
	cl._defend_hulls = cl._hulls_face_at(to)
	cl._defend_ms = _press_ms
	cl._arrival_cache.clear()
	return true



func motion() -> bool:
	if not on:
		return false
	if cl.get_viewport().get_mouse_position().distance_to(cl._defend_screen) < cl.BOX_MIN * 2.0:
		return true
	var g: Vector3 = cl._ground_under_mouse()
	if g == Vector3.INF:
		return true
	drag_to(g)
	return true



func drag_to(g: Vector3) -> bool:
	if not on:
		return false
	var d: = Vector3(g.x - a.x, 0.0, g.z - a.z)
	var len: = d.length()
	if len < DRAG_MIN_M:
		return true
	if len > MAX_LEN:
		g = Vector3(a.x + d.x / len * MAX_LEN, g.y, a.z + d.z / len * MAX_LEN)
	b = g
	if _line_ok():
		line = true
		cl._defend_face = face()
	else:
		line = false
		cl._defend_face = d / len
	return true



func release() -> bool:
	if not on:
		return false
	var at: = a
	var was_line: = line and b != Vector3.INF
	var f: Vector3 = cl._defend_face
	var hulls: bool = cl._defend_hulls
	on = false
	cl._defend_press = Vector3.INF
	cl._defend_screen = Vector2.INF
	cl._defend_face = Vector3.ZERO
	cl._defend_hulls = false
	if at != Vector3.INF:
		cl._prune_selection()
		if was_line:
			_give_line(f, hulls)
		elif f.length_squared() > 0.01:
			_give_faced(at, f, hulls)
		else:
			_give_click(at)
	line = false
	plan = []
	b = Vector3.INF
	return true



func cancel() -> void :
	on = false
	line = false
	plan = []
	b = Vector3.INF





func _give_click(at: Vector3) -> void :
	if hands_back():
		cl.set_direct(false)
		handed_back += 1
	cl.hull_hand(false)
	cl._order_men_to(at)
	cl._order_vehicles_to(at)
	cl._say(cl.standing_said)
	clicks_given += 1



func _give_faced(at: Vector3, f: Vector3, hulls: bool) -> void :
	if _aboard(_movers()).is_empty():
		_take()
	if hulls:
		cl.hull_hand(true)
	cl._order_men_to(at, f)
	cl._order_vehicles_to(at, f if hulls else Vector3.ZERO)
	cl._say(RadioChatter.Act.MOVE)



func _give_line(f: Vector3, hulls: bool) -> void :
	var men: = _movers()
	if men.size() < 2:
		return
	var p: = _make_plan(men, f)
	var mid: = Vector3((a.x + b.x) * 0.5, (a.y + b.y) * 0.5, (a.z + b.z) * 0.5)
	var riders: = _aboard(men)
	if not riders.is_empty():
		_out(riders)
		pending.append([men, mid, f, p, float(Time.get_ticks_msec()) * 0.001])
		cl._say(RadioChatter.Act.MOVE)
		return
	_send(men, mid, f, p)
	if hulls:
		cl.hull_hand(true)
		cl._order_vehicles_to(mid, f)
	cl._say(RadioChatter.Act.MOVE)




func _send(men: Array, mid: Vector3, f: Vector3, p: Array) -> void :
	var keep: Array = cl.selected_men
	var swapped: bool = men != keep
	if swapped:
		cl.selected_men = men
	_take()
	cl._ghost_plan = p
	cl._ghost_at = mid
	cl._ghost_face = f
	cl._ghost_sel = cl._selection_key()
	cl._ghost_ms = Time.get_ticks_msec()
	cl._order_men_to(mid, f)
	if swapped:
		cl.selected_men = keep
	lines_given += 1



func _take() -> void :
	for m in cl.selected_men:
		if is_instance_valid(m) and m is SoldierBrain and DIRECT.can(m) and not m.direct_on:
			cl.set_direct(true)
			return




func hands_back() -> bool:
	if not CommandLayout.on:
		return false
	var any: = false
	for m in DIRECT.men_of(cl.selected_men):
		if BORROWED.on_loan(m):
			continue
		if int(m.body.posture) != 0 or int(m.body.fire_rule) != 0:
			return false
		any = true
	return any




func _movers() -> Array:
	var out: Array = []
	for m in cl.selected_men:
		if m != null and is_instance_valid(m) and m is SoldierBrain and m.body != null and is_instance_valid(m.body)\
		and not m.body.dead and not m.body.downed:
			out.append(m)
	return out


static func _aboard(men: Array) -> Array:
	var out: Array = []
	for m in men:
		if m.body.carrier != null and is_instance_valid(m.body.carrier):
			out.append(m)
	return out




func _line_ok() -> bool:
	if _movers().size() < 2 or cl.game == null:
		return false
	if cl._order_below(a):
		return false
	var t: Vector3 = cl._storey_target(a, true)
	return absf(t.y - a.y) < 0.6 and a.y < 1.0



func face() -> Vector3:
	var d: = Vector3(b.x - a.x, 0.0, b.z - a.z)
	if d.length_squared() < 0.0001:
		return Vector3.FORWARD
	var dir: = d.normalized()
	var n: = Vector3( - dir.z, 0.0, dir.x)
	var c: = Vector3.ZERO
	var k: = 0
	for m in _movers():
		c += m.body.global_position
		k += 1
	if k == 0:
		return dir.rotated(Vector3.UP, PI * 0.5).normalized()
	c /= float(k)
	var side: = n.dot(Vector3((a.x + b.x) * 0.5 - c.x, 0.0, (a.z + b.z) * 0.5 - c.z))
	if absf(side) < 1.0:
		return dir.rotated(Vector3.UP, PI * 0.5).normalized()
	return n if side > 0.0 else - n



func line_plan() -> Array:
	var now: = Time.get_ticks_msec()
	var key: int = cl._selection_key()
	if plan.is_empty() or key != _plan_key or now - _plan_ms > STALE_MS\
	or Vector2(_plan_b.x - b.x, _plan_b.z - b.z).length() > REPLAN_M:
		plan = _make_plan(_movers(), cl._defend_face)
		_plan_b = b
		_plan_ms = now
		_plan_key = key
	return plan




func _make_plan(men: Array, f: Vector3) -> Array:
	var out: Array = []
	var n: = men.size()
	if n == 0 or b == Vector3.INF:
		return out
	var d: = Vector3(b.x - a.x, 0.0, b.z - a.z)
	var len: = d.length()
	if len < 0.01:
		return out
	var dir: = d / len
	var per: = clampi(int(floor(len / MIN_SP)) + 1, 1, n)

	var pts: Array = []
	for i in n:
		var rank: = i / per
		var in_rank: = mini(n - rank * per, per)
		var k: = i % per
		var t: = 0.5 if in_rank <= 1 else float(k) / float(in_rank - 1)
		var p: = Vector3(a.x + dir.x * len * t, lerpf(a.y, b.y, t), a.z + dir.z * len * t) - f * (float(rank) * RANK)
		pts.append([t + float(rank) * 0.001, p])
	pts.sort_custom( func(x, y): return float(x[0]) < float(y[0]))
	var order: Array = men.duplicate()
	order.sort_custom( func(x, y):
		return dir.dot(x.body.global_position - a) < dir.dot(y.body.global_position - a))
	var mid: = Vector3((a.x + b.x) * 0.5, (a.y + b.y) * 0.5, (a.z + b.z) * 0.5)
	var taken: Array = []
	for i in n:
		var m = order[i]
		var p: Vector3 = pts[i][1]
		var slot = _slot_near(p, f, m, taken)
		if slot != null:
			taken.append(slot)
			out.append([m, slot, slot.position, CommandLayer._slot_face(slot, f)])
		else:
			out.append([m, null, cl._standable(p, mid), f])
	return out



func _slot_near(p: Vector3, f: Vector3, m, taken: Array):
	var cov = cl.game.get("cover")
	if cov == null:
		return null
	var best = null
	var best_d: = SNAP
	for c in cov.near(p, SNAP, cl.team):
		if not c.is_valid() or c.carrier != null or taken.has(c):
			continue
		if c.reserved_by != null and is_instance_valid(c.reserved_by) and c.reserved_by != m.body:
			continue
		var looks: = Vector3( - c.normal.x, 0.0, - c.normal.z)
		if looks.length_squared() > 0.01 and looks.normalized().dot(f) < -0.25:
			continue
		var dd: float = Vector2(c.position.x - p.x, c.position.z - p.z).length()
		if dd < best_d:
			best_d = dd
			best = c
	return best



func ghost_spots() -> Array:
	var spots: Array = []
	for e in line_plan():
		if is_instance_valid(e[0]):
			spots.append([e[2], e[3], SoldierBrain.DIRECT_STANCE.ghost_pose(e[0])])
	return spots






func _out(riders: Array) -> void :
	var by: = {}
	for m in riders:
		var v = m.body.carrier
		if not by.has(v):
			by[v] = []
		(by[v] as Array).append(m.body)
	for v in by:
		if v == null or not is_instance_valid(v) or v.get("bay") == null or v.bay == null:
			continue
		var mine: Array = by[v]
		if Net.puppet() or mine.size() >= int(v.bay.aboard()):
			cl._unload(v)
		else:
			v.bay.unload(cl._threat_toward(v.global_position, v.team), mine)
		debussed += mine.size()



func tick() -> void :
	if pending.is_empty():
		return
	var now: = float(Time.get_ticks_msec()) * 0.001
	for i in range(pending.size() - 1, -1, -1):
		var e: Array = pending[i]
		var out: Array = []
		var waiting: = false
		for m in e[0]:
			if m == null or not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body)\
			or m.body.dead or m.body.downed:
				continue
			if m.body.carrier != null or m.suspended:
				waiting = true
			else:
				out.append(m)
		if waiting and now - float(e[4]) < RIDE_WAIT:
			continue
		pending.remove_at(i)
		if out.is_empty():
			continue
		var p: Array = []
		for row in e[3]:
			if out.has(row[0]):
				p.append(row)

		cl._with_hand(Callable(self, "_send"), [out, e[1], e[2], p])





func draw(im: ImmediateMesh) -> void :
	if not on or a == Vector3.INF:
		return
	var ink = cl.get("_ink")
	var col: Color = ink.ink(OrderInk.Ink.MOVE) if ink != null else cl.MAN_ORDER_COL
	var up: = Vector3.UP * 0.09
	if b == Vector3.INF:

		var k: = clampf(float(Time.get_ticks_msec() - _press_ms) * 0.001 / PRESS_S, 0.0, 1.0)
		var e: = 1.0 - pow(1.0 - k, 3.0)
		var r: = lerpf(0.9, 0.42, e)
		if ink != null:
			ink.ring(a + up, Color(col, col.a * (0.35 + 0.65 * e)), r)
		else:
			cl._line_begin(im)
			cl._ring(im, a + up, r, col)
		return
	if not line:
		return
	if ink != null:
		ink.seg(a + up, b + up, col)
		ink.dot(a + up, col)
		ink.dot(b + up, col)
	else:
		cl._line_begin(im)
		im.surface_set_color(col)
		im.surface_add_vertex(a + up)
		im.surface_set_color(col)
		im.surface_add_vertex(b + up)
