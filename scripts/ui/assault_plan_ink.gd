class_name AssaultPlanInk
extends RefCounted





























static var on: bool = not UserArgs.args.has("--noplanink")


const PH_SUPPRESS: = 1
const PH_SCREEN: = 2
const PH_MOVE: = 3
const PH_CLOSE: = 4
const PH_GRENADE: = 5
const PH_THROUGH: = 6
const PH_FOLLOW: = 7
const PH_CONSOLIDATE: = 8
const PH_FIGHT: = 9
const PH_BACK: = 10


const REVEAL_S: = 0.85
const FADE_S: = 0.9


const OTHER_A: = 0.4
const IDLE_A: = 0.8

const OBJ_R: = 2.4
const AP_R: = 1.15
const WAY_R: = 0.2
const DOOR_R: = 0.75

const BAR_MAX: = 3.5

const WAY_DOTS_PX: = 7.0
const FIRE_DOTS_PX: = 4.5

const LIFT: = 0.12

const HEAD_PX: = 9.0
const HEAD_SPREAD: = 0.52




static var SNOW_E: = [Color(0.97, 0.74, 0.0), Color(0.0, 0.6, 0.86), Color(0.8, 0.28, 0.78)]


static var SAND_E: = [Color(0.88, 0.62, 0.0), Color(0.0, 0.54, 0.8), Color(0.74, 0.22, 0.7)]
static var SWARD_E: = [Color(1.0, 0.91, 0.24), Color(0.42, 0.88, 1.0), Color(0.96, 0.62, 1.0)]
static var AUTUMN_E: = [Color(1.0, 0.94, 0.42), Color(0.46, 0.9, 1.0), Color(0.96, 0.66, 1.0)]
static var DARK_E: = [Color(1.0, 0.9, 0.3), Color(0.44, 0.88, 1.0), Color(0.96, 0.64, 1.0)]


static var _made: = {}

static var _last: = {}

static var _clock: = 0.0

static var plans: = 0
static var drawn_strokes: = 0

static var log_on: bool = UserArgs.args.has("--planinklog")
const LOG_EVERY: = 150
static var _worst_us: = 0
static var _sum_us: = 0
static var _n: = 0

static var _cam: Camera3D = null
static var _ortho: = true
static var _ppm0: = 1.0
static var _eye: = Vector3.ZERO
static var _fwd: = Vector3.FORWARD



static func draw(cl, ink: OrderInk) -> void :
	var t0: = Time.get_ticks_usec()
	_draw(cl, ink)
	var us: = Time.get_ticks_usec() - t0
	_worst_us = maxi(_worst_us, us)
	_sum_us += us
	_n += 1
	if _n >= LOG_EVERY:
		if log_on:
			print("[planink] %d plans, %d strokes; the draw %.3f ms a frame on average, %.3f at the most (%d frames)" % [
				plans, drawn_strokes, float(_sum_us) * 0.001 / float(_n), float(_worst_us) * 0.001, _n])
		_worst_us = 0
		_sum_us = 0
		_n = 0


static func _draw(cl, ink: OrderInk) -> void :
	plans = 0
	drawn_strokes = 0
	if not on or ink == null or cl == null:
		return
	var game = cl.game
	if game == null or not is_instance_valid(game):
		return
	_clock += cl.get_process_delta_time()

	var team: = int(game.get("player_team")) if game.get("player_team") != null else int(cl.team)

	var live: Array = []
	for sq in game.squads:
		if not is_instance_valid(sq) or int(sq.team) != team or sq.assault == null:
			continue
		if int(sq.assault.phase) != 0 or not (sq.assault.net_view as Dictionary).is_empty():
			live.append(sq)
	if live.is_empty() and _last.is_empty():
		return


	if bool(game.get("view_below")) or SpeechBubbles.menu_up(game) or not _read_camera(game):
		return
	var s0: = ink.strokes
	var held: Array = cl.held_squads()
	var seen: = {}
	for sq in live:
		var v: Dictionary = sq.assault.plan_view()
		if v.is_empty():
			continue
		var id: int = sq.get_instance_id()
		seen[id] = true
		var a: = (1.0 if held.has(sq) else OTHER_A) if not held.is_empty() else IDLE_A
		var m = _made.get(id)
		if m == null or int(m[0]) != int(v.get("key", 0)):
			m = [int(v.get("key", 0)), _clock, int(v.get("phase", 0)), _clock]
			_made[id] = m
		elif int(m[2]) != int(v.get("phase", 0)):

			m[2] = int(v.get("phase", 0))
			m[3] = _clock
		_last[id] = [v, -1.0, a]
		_plan(game, ink, v, a, _clock - float(m[1]), _clock - float(m[3]))
		plans += 1

	for id in _last.keys():
		if seen.has(id):
			continue
		var l: Array = _last[id]
		if float(l[1]) < 0.0:
			l[1] = _clock
		var u: = (_clock - float(l[1])) / FADE_S
		if u >= 1.0:
			_last.erase(id)
			_made.erase(id)
			continue
		_plan(game, ink, l[0], float(l[2]) * (1.0 - u * u), 99.0, 99.0)
	drawn_strokes = ink.strokes - s0



static func team_inks(game) -> Array:
	if game == null:
		return DARK_E
	if bool(game.get("view_below")):
		return DARK_E
	var arena = game.get("arena")
	var style: int = int(arena.style) if arena != null else MatchConfig.Style.PROTOTYPE
	match style:
		MatchConfig.Style.SNOW:
			return SNOW_E
		MatchConfig.Style.DESERT:
			return SAND_E
		MatchConfig.Style.GRASS:
			return AUTUMN_E if Autumn.on else SWARD_E
	return DARK_E


static func _read_camera(game) -> bool:
	var cam: Camera3D = game.view_camera() if game.has_method("view_camera") else null
	if cam == null or not is_instance_valid(cam) or not cam.is_inside_tree():
		_cam = null
		return false
	_cam = cam
	_ortho = cam.projection == Camera3D.PROJECTION_ORTHOGONAL
	_eye = cam.global_position
	_fwd = - cam.global_transform.basis.z.normalized()
	var vh: = cam.get_viewport().get_visible_rect().size.y
	_ppm0 = vh / maxf(cam.size, 0.001) if _ortho else vh / (2.0 * tan(deg_to_rad(cam.fov) * 0.5))
	return true



static func _ppm(p: Vector3) -> float:
	if _ortho:
		return _ppm0
	return _ppm0 / maxf((p - _eye).dot(_fwd), 0.05)



static func _lift(game, p: Vector3) -> Vector3:
	var q: = Vector3(p.x, 0.0, p.z)
	var y: = Terraces.y_at(q)
	if game.has_method("bridge_ride_y"):
		y = maxf(y, float(game.bridge_ride_y(q)))
	return Vector3(p.x, y + LIFT, p.z)



static func _up(men) -> Array:
	var out: Array = []
	if men == null:
		return out
	for s in men:
		if s != null and is_instance_valid(s) and not s.dead and not s.downed:
			out.append(s)
	return out



static func _mid(game, men: Array) -> Vector3:
	var c: = Vector3.ZERO
	for s in men:
		c += s.global_position
	return _lift(game, c / float(men.size()))


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()




static func _poly(ink: OrderInk, pts: Array, col: Color, dots: float, f: = 1.0, corners: = false) -> void :
	if pts.size() < 2 or f <= 0.0:
		return
	var total: = 0.0
	for i in range(1, pts.size()):
		total += (pts[i] as Vector3).distance_to(pts[i - 1])
	var left: = total * clampf(f, 0.0, 1.0)
	for i in range(1, pts.size()):
		var a: Vector3 = pts[i - 1]
		var b: Vector3 = pts[i]
		var l: = a.distance_to(b)
		if l < 0.05:
			continue
		if left <= 0.0:
			return
		var end: = b if left >= l else a.lerp(b, left / l)
		ink.seg(a, end, col, 0.0, 0.0, - dots if dots > 0.0 else -1.0)
		left -= l
		if corners and left > 0.0 and i < pts.size() - 1:
			ink.dot(b, col, WAY_R)



static func _head(ink: OrderInk, at: Vector3, dir: Vector3, col: Color) -> void :
	var d: = Vector3(dir.x, 0.0, dir.z)
	if d.length_squared() < 1e-06:
		return
	d = d.normalized()
	var arm: = HEAD_PX / maxf(_ppm(at), 0.01)
	for s: float in [-1.0, 1.0]:
		var back: = d.rotated(Vector3.UP, PI - HEAD_SPREAD * s)
		ink.seg(at, at + back * arm, col, 0.0, 0.0, -1.0)



static func _cut(a: Vector3, b: Vector3, ca: float, cb: float) -> Array:
	var d: = b - a
	var l: = d.length()
	if l <= ca + cb + 0.2:
		return []
	d /= l
	return [a + d * ca, b - d * cb]




static func _plan(game, ink: OrderInk, v: Dictionary, a: float, age: float, step_age: float) -> void :
	if a <= 0.01:
		return
	var phase: = int(v.get("phase", 0))
	var play: = int(v.get("play", 0))
	var obj: = _lift(game, v.get("obj", Vector3.ZERO))
	var f: = clampf(age / REVEAL_S, 0.0, 1.0)
	f = 1.0 - pow(1.0 - f, 3.0)
	var red: = ink.ink(OrderInk.Ink.ATTACK, a)
	var move: = ink.ink(OrderInk.Ink.MOVE, a)
	var inks: = team_inks(game)
	var door: Array = v.get("door", [])
	var trench: Array = v.get("trench", [])

	var g: = smoothstep(0.35, 0.8, f)
	if g > 0.0:
		if phase == PH_CONSOLIDATE:
			ink.ring(obj, Color(move, move.a * g), OBJ_R * 1.7)
		else:
			ink.mark(obj, OrderInk.Mark.GOAL, Color(red, red.a * g), OBJ_R)

	var base: = _up(v.get("base", []))
	if not base.is_empty() and phase != PH_CONSOLIDATE and phase != PH_BACK:
		var bm: = _mid(game, base)
		var to: = Vector3(obj.x - bm.x, 0.0, obj.z - bm.z)
		if to.length() > 2.0:
			to = to.normalized()
			if phase == PH_FOLLOW:
				var c: = _cut(bm, obj, 1.1, OBJ_R + 0.5)
				if not c.is_empty():
					ink.seg(c[0], c[1], move, 0.0, 0.0, maxf(step_age, 0.0))
			else:
				var across: = Vector3( - to.z, 0.0, to.x)


				var lo: = -1.2
				var hi: = 1.2
				for s in base:
					var k: float = (s.global_position - bm).dot(across)
					lo = minf(lo, k - 1.0)
					hi = maxf(hi, k + 1.0)
				lo = maxf(lo, - BAR_MAX)
				hi = minf(hi, BAR_MAX)
				var front: = bm + to * 1.6
				_poly(ink, [front + across * lo, front + across * hi], red, -1.0, f)
				var c: = _cut(front, obj, 0.6, OBJ_R + 0.6)
				if not c.is_empty():
					_poly(ink, [c[0], c[1]], Color(red, red.a * 0.85), FIRE_DOTS_PX, f)

	for el: Array in v.get("els", []):
		var e: = int(el[0])
		var men: = _up(el[1])
		if men.is_empty():
			continue
		var col: Color = inks[0] if play == AssaultPlay.Play.CREEP else inks[clampi(e - 1, 0, inks.size() - 1)]
		col.a = a
		var mid: = _mid(game, men)
		var way: Array = []
		for p in el[2]:
			way.append(_lift(game, p))
		var ap_raw = el[3]
		var ap: = _lift(game, ap_raw) if ap_raw is Vector3 and ap_raw != Vector3.INF else Vector3.INF

		var target: = obj
		var tr_r: = OBJ_R + 0.4
		if door.size() == 2:
			target = _lift(game, door[0])
			tr_r = DOOR_R + 0.3
		elif trench.size() == 3:
			target = _lift(game, trench[0])
			tr_r = 0.9
		if phase == PH_SUPPRESS or phase == PH_SCREEN or phase == PH_MOVE:
			var pts: Array = [mid]
			pts.append_array(way)
			var walking: bool = phase == PH_MOVE and not way.is_empty()
			if walking:

				var c: = _cut(mid, way[0], 0.9, WAY_R + 0.25)
				if not c.is_empty():
					ink.seg(c[0], c[1], col, 0.0, 0.0, maxf(step_age, 0.0))
				pts = way.duplicate()
				if way.size() > 1:
					ink.dot(way[0], col, WAY_R)
			if pts.size() >= 2:
				var c2: = pts.duplicate()
				if not walking:
					var cc: = _cut(c2[0], c2[1], 0.9, 0.0)
					if not cc.is_empty():
						c2[0] = cc[0]
				_poly(ink, c2, col, WAY_DOTS_PX, f, true)

			var at_ap: Vector3 = ap if ap != Vector3.INF else (way[way.size() - 1] if not way.is_empty() else mid)
			if ap != Vector3.INF and f > 0.55:
				ink.ring(ap, Color(col, col.a * smoothstep(0.55, 0.9, f)), AP_R)

			if f > 0.7:
				var k: = smoothstep(0.7, 1.0, f)
				var c3: = _cut(at_ap, target, AP_R + 0.4, tr_r)
				if not c3.is_empty():
					var ck: = Color(col, col.a * k)
					_poly(ink, [c3[0], c3[1]], ck, WAY_DOTS_PX)
					_head(ink, c3[1], c3[1] - c3[0], ck)
		elif phase == PH_CLOSE or phase == PH_GRENADE or phase == PH_FIGHT:
			var c: = _cut(mid, target, 1.0, tr_r)
			if not c.is_empty():
				ink.seg(c[0], c[1], col, 0.0, 0.0, maxf(step_age, 0.0))
		elif phase == PH_THROUGH:
			if trench.size() != 3:
				var loa: Array = v.get("loa", [])
				if loa.size() == 2:
					var l0: = _lift(game, loa[0])
					var l1: = _lift(game, loa[1])
					var lm: = l0.lerp(l1, 0.5)
					var c: = _cut(mid, lm, 1.0, 0.4)
					if not c.is_empty():
						ink.seg(c[0], c[1], col, 0.0, 0.0, maxf(step_age, 0.0))
					ink.seg(l0, l1, col, 0.0, 0.0, -1.0)
		elif phase == PH_BACK:
			if not base.is_empty():
				var bm2: = _mid(game, base)
				var c: = _cut(mid, bm2, 1.0, 1.5)
				if not c.is_empty():
					_poly(ink, [c[0], c[1]], Color(col, col.a * 0.6), WAY_DOTS_PX)

	if door.size() == 2 and phase != PH_CONSOLIDATE and phase != PH_BACK and f > 0.75:
		var k: = smoothstep(0.75, 1.0, f)
		var c0: Color = inks[0]
		c0.a = a * k
		var st: = _lift(game, door[0])
		var inn: = _lift(game, door[1])
		ink.ring(st, c0, DOOR_R)
		var c: = _cut(st, inn, DOOR_R + 0.2, 0.2)
		if not c.is_empty():
			if phase >= PH_CLOSE:
				ink.seg(c[0], c[1], c0, 0.0, 0.0, maxf(step_age, 0.0))
			else:
				_poly(ink, [c[0], c[1]], c0, -1.0)
				_head(ink, c[1], c[1] - c[0], c0)

	if trench.size() == 3 and phase != PH_CONSOLIDATE and phase != PH_BACK and f > 0.75:
		var k: = smoothstep(0.75, 1.0, f)
		var c0: Color = inks[0]
		c0.a = a * k
		var end: = _lift(game, trench[0])
		var along: Vector3 = trench[1]
		var far: = _lift(game, (trench[0] as Vector3) + along * maxf(float(trench[2]), 6.0))
		ink.ring(end, c0, DOOR_R)
		var c: = _cut(end, far, DOOR_R + 0.2, 0.0)
		if not c.is_empty():
			if phase == PH_THROUGH:
				ink.seg(c[0], c[1], c0, 0.0, 0.0, maxf(step_age, 0.0))
			else:
				_poly(ink, [c[0], c[1]], c0, WAY_DOTS_PX)
				_head(ink, c[1], c[1] - c[0], c0)
