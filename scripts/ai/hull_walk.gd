class_name HullWalk
extends RefCounted





































const SELF_PATH: = "res://scripts/ai/hull_walk.gd"
const HULL_BODY: = preload("res://scripts/units/hull_body.gd")
const HULL_SKIN: = preload("res://scripts/vehicles/hull_skin.gd")

const BLIND_TAKE_SCRIPT: = preload("res://scripts/units/blind_take.gd")
const BLIND_BODY_SCRIPT: = preload("res://scripts/units/blind_body.gd")

static var on: bool = not UserArgs.args.has("--oldhullcover")

static var debug: bool = UserArgs.args.has("--hullwalklog")


static var round_on: bool = not UserArgs.args.has("--nohullround")





const PACE: = 3.1
const PACE_FIRE: = 2.3



const OFF: = 0.7
const OFF_BOX: = 0.46
const OFF_NOSE: = 2.4

const ROW: = 1.25
const COL: = 1.12


const ROW_IN: = 0.22
const STEP_OUT_PAST: = 0.42

const ROBUST: = 0.21



const LEE_DEAD: = 0.19
const LEE_DONE: = 0.03

const THREAT_EASE: = 0.3

const MIN_OFF: = 0.46






const CLEAR: = 0.47



const ROUND_OUT: = 1.25
const ROUND_R: = 22.0
const ROUND_HIT: = 0.34




const ROUND_KEEP: = 1.5


const LIP_OFF: = 0.3







const OTHERS_R: = 18.0



const JOIN_R: = 3.6
const KEEP_R: = 2.4

const SLIDE: = 1.2

const LEE_SLEW: = 0.36

const CONTACT_KEEP: = 14.0

const THREAT_R: = 170.0

const LAG_SLOW: = 1.5
const LAG_STOP: = 5.0


const STRAGGLE: = 8.0

const TURN_V: = 1.9

const PLAN_DT: = 0.2

const KEEP_S: = 20.0

const TUCK_S: = 1.6

const OUT_S: = Vector2(2.2, 3.8)
const IN_S: = Vector2(1.3, 2.6)

const WALK_WILD: = 1.7

const REST_WILD: = 1.1

const OVER_S: = Vector2(1.8, 3.2)
const OVER_DOWN_S: = Vector2(2.4, 4.8)

const SLOW: = 0.4



const SMOKE_OUT: = 18.0
const SMOKE_NEAR: = 26.0
const SMOKE_FAR: = 150.0
const SMOKE_AGAIN: = 26.0

const MIN_PLAN: = 6.0
const MIN_HIGH: = 1.5

const DUE_S: = 16.0


static var live: Array = []

static var attached: = 0
static var dropped: = 0
static var ended: = 0
static var smokes_thrown: = 0
static var lay_outs: = 0
static var over_rounds: = 0
static var edge_rounds: = 0
static var walk_rounds: = 0

static var ways_round: = 0

static var _stamp: = 0

var game: Node = null
var hull: Vehicle = null

var skin = null

var men: Array = []
var recs: = {}

var lee: = Vector3.ZERO
var threat_at: = Vector3.INF
var contact: = false
var _contact_at: = -1000000000.0

var _shape: Array = []
var _cols: = 0
var _count: = 0
var _lee_turning: = false

var _st_cache: Array = []
var _st_a: = Vector3.ZERO
var _st_total: = -1

var cap: = PACE
var holding: = false
var _far: = 3.0
var _plan_at: = -1000000000.0

var by_hand: = false

var _keep_until: = 0.0




var _due: = {}

var _smoked_at: = -1000000000.0
var _contact_first: = -1000000000.0
var _smoke_said: = -1000000000.0

var _others: Array = []







static func can_cover(v) -> bool:
	if not on or v == null or not is_instance_valid(v) or not (v is Vehicle) or v.dead or v.heli != null:
		return false
	var box: Vector3 = Vehicle.HULL[v.kind]
	return box.x * box.z >= MIN_PLAN and box.y >= MIN_HIGH



static func can_walk(m) -> bool:
	if m == null or not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body):
		return false
	var b: Soldier = m.body
	return not b.dead and not b.downed and not b.surrendered and b.carrier == null and not m.suspended\
	and not m.net_stub




static func aboard_this(v, m) -> bool:
	if v == null or m == null or not is_instance_valid(v) or not is_instance_valid(m) or m.body == null\
	or not is_instance_valid(m.body):
		return false
	var b: Soldier = m.body
	return not b.dead and not b.downed and b.carrier == v and v.bay != null







static func under_way(cp) -> bool:
	if not on or cp == null or cp.carrier == null or not is_instance_valid(cp.carrier) or not (cp.carrier is Vehicle):
		return false
	var v: Vehicle = cp.carrier
	return not v.dead and (v.has_orders() or absf(v._speed) > 0.2)



static func of(m):
	return m.hull_walk if m != null and is_instance_valid(m) else null






static func attach(g: Node, v: Vehicle, brains: Array, hand: = false) -> RefCounted:

	if not can_cover(v) or v.net_puppet:
		return null
	var w = v.hull_walk
	var fresh: bool = w == null
	if fresh:
		w = load(SELF_PATH).new()
		w.game = g
		w.hull = v
		w.skin = HULL_SKIN.of(v)
	var took: = 0
	var squads: = {}
	var off: Array = []
	for m in brains:

		if hand and aboard_this(v, m) and m.body.team == v.team:
			off.append(m)
			continue
		if not can_walk(m) or m.body.team != v.team:
			continue
		if m.hull_walk != null and m.hull_walk != w:
			m.hull_walk.drop(m, "another hull")
		w._take(m, hand)
		took += 1
		if m.squad != null and is_instance_valid(m.squad):
			squads[m.squad] = true
	if took == 0 and off.is_empty():
		return null if fresh else w
	if not off.is_empty():
		var bodies: Array = []
		var t_now: float = w._now()
		for m in off:
			bodies.append(m.body)
			w._due[m] = [t_now + DUE_S, int(m.direct_serial), SimClock.ms()]
		v.bay.unload(Vector3.INF, bodies)
		if debug:
			print("[hullwalk] %d men told off the %s to walk behind it" % [off.size(), Vehicle.KIND_NAME[v.kind]])
	w.by_hand = w.by_hand or hand


	for sq in squads:
		if not sq.formed:
			continue
		var whole: = true
		for x in sq.alive():
			if x.hull_walk != w:
				whole = false
				break
		if whole:
			sq.order_work(v.global_position)
		else:
			for x in sq.alive():
				if x.hull_walk == w:
					sq.send_alone(x)
	if fresh:
		v.hull_walk = w
		live.append(w)
		w.lee = w._lee_want(w._now())
	w._count = -1
	w._plan(w._now(), true)
	if debug:
		print("[hullwalk] %s: %d men in the cover of the %s at (%.0f, %.0f)%s" % ["new" if fresh else "more", took, 
			Vehicle.KIND_NAME[v.kind], v.global_position.x, v.global_position.z, " by hand" if hand else ""])
	return w


func _take(m, hand: bool) -> void :
	var b: Soldier = m.body


	if m.field_order != null and is_instance_valid(m.field_order):
		m.field_order.release(m)
	if m.direct_on:
		SoldierBrain.DIRECT.set_on(m, false)
	if TroopBay.boarding(b):
		for v in game.vehicles if game != null else []:
			if is_instance_valid(v) and v.bay != null:
				v.bay.let_go(b)
	if m.has_order():
		m.clear_order(true)
	if not recs.has(m):
		men.append(m)
		attached += 1
	var rec: = {
		"phi": 0.0, "rho": 4.0, "phi_w": 0.0, "rho_w": 4.0, "col": -1, "row": 0, "edge": 0, 
		"joined": false, "gap": 99.0, "best": 99.0, "best_at": _now(), "lost": false, 
		"out": false, "beat": _now() + randf_range(0.4, 1.6), "side": 0.0, 
		"ov_on": false, "ov_beat": _now() + randf_range(0.6, 2.6), 
		"tuck": false, "tuck_until": 0.0, "way": 0, 
		"peek": Vector3.ZERO, "prev": Vector3.INF, "vel": Vector3.ZERO, 
		"stamp": _stamp, "hand": hand, 


		"serial": int(m.direct_serial), "his": SimClock.ms(), 
	}
	recs[m] = rec
	_seed(m, rec)
	m.hull_walk = self
	if b.hull_body == null:
		b.hull_body = HULL_BODY.new()
	b.hull_body.begin(b, hull)



func _seed(m, rec: Dictionary) -> void :
	var l: Vector3 = hull.global_transform.affine_inverse() * m.body.global_position
	rec.phi = atan2(l.x, l.z)
	rec.rho = maxf(Vector2(l.x, l.z).length(), _skin(rec.phi) + MIN_OFF)



func drop(m, why: = "") -> void :
	if not recs.has(m):
		return
	recs.erase(m)
	men.erase(m)
	dropped += 1
	if is_instance_valid(m):
		if m.hull_walk == self:
			m.hull_walk = null
		if m.body != null and is_instance_valid(m.body):
			var b: Soldier = m.body
			if b.hull_body != null:
				b.hull_body.end(b)
				b.hull_body = null
	if debug:
		print("[hullwalk] a man out (%s), %d left" % [why, men.size()])
	_count = -1
	if men.is_empty() and _due.is_empty():
		end(why)



func end(why: = "") -> void :
	for m in men.duplicate():
		if recs.has(m):
			recs.erase(m)
			dropped += 1
			if is_instance_valid(m):
				if m.hull_walk == self:
					m.hull_walk = null
				if m.body != null and is_instance_valid(m.body) and m.body.hull_body != null:
					m.body.hull_body.end(m.body)
					m.body.hull_body = null
	men.clear()
	recs.clear()
	_due.clear()
	if hull != null and is_instance_valid(hull) and hull.hull_walk == self:
		hull.hull_walk = null
	if live.has(self):
		live.erase(self)
		ended += 1
		if debug:
			print("[hullwalk] over (%s)" % why)



static func clear_all() -> void :
	for w in live.duplicate():
		w.end("cleared")
	live.clear()







func _his_since(m) -> bool:
	var rec: Dictionary = recs[m]
	if not bool(rec.hand):
		return false
	return int(m.direct_serial) != int(rec.serial) or int(m.get_meta(&"his_ms", 0)) > int(rec.his)



static func _sig(m) -> Array:
	var sq = m.squad
	return [CommandLayer._order_sig(m), m.direct_serial, m.field_order, 
		[sq.cmd, sq.cmd_at, sq.breach_at] if sq != null and is_instance_valid(sq) else []]



static func snapshot(held: Array) -> Dictionary:
	_stamp += 1
	var out: = {}
	if live.is_empty():
		return out
	for m in held:
		if is_instance_valid(m) and m is SoldierBrain and m.hull_walk != null:
			out[m] = [m.hull_walk, _sig(m)]
	return out




static func settle(before: Dictionary) -> void :
	for m in before:
		if not is_instance_valid(m):
			continue
		var was: Array = before[m]
		var w = was[0]
		if w == null or m.hull_walk != w or not w.recs.has(m):
			continue
		if int(w.recs[m].stamp) == _stamp:
			continue
		if _sig(m) != was[1]:
			w.drop(m, "another order")




func _now() -> float:
	return float(SimClock.ms()) * 0.001


func _box() -> Vector3:
	return Vehicle.HULL[hull.kind]



func _skin(phi: float) -> float:
	var box: = _box()
	var sx: = absf(sin(phi))
	var cz: = absf(cos(phi))
	return 1.0 / maxf(maxf(sx / (box.x * 0.5), cz / (box.z * 0.5)), 0.0001)



func place_of(rec: Dictionary) -> Vector3:
	var l: = _at(float(rec.phi), float(rec.rho))
	var side: float = rec.side
	if side > 0.001:
		l += (rec.peek as Vector3) * side
		if round_on:
			l = _clear(l)
	var p: Vector3 = hull.global_transform * l
	p.y = hull.global_position.y
	return p




func _at(phi: float, rho: float) -> Vector3:
	var r: = maxf(rho, _skin(phi) + MIN_OFF)
	var l: = Vector3(sin(phi) * r, 0.0, cos(phi) * r)
	return _clear(l) if round_on else l





func _clear(l: Vector3) -> Vector3:
	var box: = _box()
	var hw: = box.x * 0.5
	var hl: = box.z * 0.5
	var dx: = absf(l.x) - hw
	var dz: = absf(l.z) - hl
	if dx >= CLEAR or dz >= CLEAR:
		return l
	var sx: = 1.0 if l.x >= 0.0 else -1.0
	var sz: = 1.0 if l.z >= 0.0 else -1.0
	if dx > 0.0 and dz > 0.0:
		var k: = CLEAR / maxf(dx, dz)
		return Vector3(sx * (hw + dx * k), l.y, sz * (hl + dz * k))
	if dx > dz:
		return Vector3(sx * (hw + CLEAR), l.y, l.z)
	return Vector3(l.x, l.y, sz * (hl + CLEAR))



func _lee_local() -> Vector3:
	var a: Vector3 = hull.global_transform.basis.inverse() * lee
	a.y = 0.0
	return a.normalized() if a.length_squared() > 0.0001 else Vector3(0.0, 0.0, 1.0)






func _take_due(now: float) -> void :
	for m in _due.keys():
		var e: Array = _due[m]
		if not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body) or m.body.dead or m.body.downed\
		or now > float(e[0]) or int(m.direct_serial) != int(e[1]) or int(m.get_meta(&"his_ms", 0)) > int(e[2]):
			_due.erase(m)
			continue
		var b: Soldier = m.body
		if b.carrier != null:
			if b.carrier != hull:
				_due.erase(m)
			continue
		if not can_walk(m):
			continue
		_due.erase(m)
		if m.hull_walk != null and m.hull_walk != self:
			m.hull_walk.drop(m, "another hull")
		_take(m, true)
		_count = -1
		if debug:
			print("[hullwalk] a man off the hull and into its walk, %d in it, %d still to come" % [men.size(), _due.size()])



func _squads() -> Array:
	var out: Array = []
	for m in men:
		if is_instance_valid(m) and m.squad != null and is_instance_valid(m.squad) and not out.has(m.squad):
			out.append(m.squad)
	return out



func _threat() -> Vector3:
	var hp: = hull.global_position
	var pts: Array = []
	for sq in _squads():
		for id in sq.known:
			var k: Dictionary = sq.known[id]
			var p: Vector3 = k.get("pos", Vector3.INF)
			if p == Vector3.INF:
				continue
			var d2: = Vector2(p.x - hp.x, p.z - hp.z).length_squared()
			if d2 < THREAT_R * THREAT_R and d2 > 9.0:
				pts.append([d2, p])
		for p: Vector3 in sq.armour_positions():
			var d2b: = Vector2(p.x - hp.x, p.z - hp.z).length_squared()
			if d2b < THREAT_R * THREAT_R and d2b > 9.0:
				pts.append([d2b, p])
	for m in men:
		if is_instance_valid(m) and m.has_target():
			var p2: Vector3 = m.target_point()
			var d2c: = Vector2(p2.x - hp.x, p2.z - hp.z).length_squared()
			if d2c < THREAT_R * THREAT_R and d2c > 9.0:
				pts.append([d2c, p2])
	if pts.is_empty():
		return Vector3.INF
	pts.sort_custom( func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
	var c: = Vector3.ZERO
	var n: = mini(pts.size(), 4)
	for i in n:
		c += pts[i][1] as Vector3
	return Vector3(c.x / float(n), 0.0, c.z / float(n))



func _lee_want(now: float) -> Vector3:
	var t: = _threat()
	var hp: = hull.global_position
	if t != Vector3.INF:
		threat_at = t if threat_at == Vector3.INF else threat_at.lerp(t, THREAT_EASE)
		_contact_at = now
		if not contact:
			_contact_first = now
		contact = true
	elif now - _contact_at > CONTACT_KEEP:
		contact = false
		threat_at = Vector3.INF
	if contact and threat_at != Vector3.INF:
		var away: = Vector3(hp.x - threat_at.x, 0.0, hp.z - threat_at.z)
		if away.length_squared() > 1.0:
			return away.normalized()




	var vel: = Vector3(hull.velocity.x, 0.0, hull.velocity.z)
	if vel.length_squared() > 0.09:
		return - vel.normalized()
	var tail: = hull.global_transform.basis.z
	tail.y = 0.0
	if hull.has_orders() or lee == Vector3.ZERO:
		return tail.normalized()
	return lee




func refresh() -> void :
	var now: = _now()
	if now - _plan_at < PLAN_DT:
		return

	var t: int = game._prof_begin() if game != null else 0
	_plan(now, false)
	if game != null:
		game._prof_end(&"hull_walk", t)


func _plan(now: float, first: bool) -> void :
	var dt: = clampf(now - _plan_at, 0.0, 0.5)
	_plan_at = now
	if hull == null or not is_instance_valid(hull) or hull.dead:
		end("the hull is lost")
		return


	if hull.pit_state == Vehicle.PitState.ENTERING or hull.pit_state == Vehicle.PitState.LEAVING:
		end("the hull is at its pit")
		return

	for m in men.duplicate():
		var why: = ""
		if not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body) or m.body.dead:
			why = "dead"
		elif m.body.downed:
			why = "down"
		elif m.body.surrendered:
			why = "gave up"
		elif m.body.carrier != null:
			why = "aboard"
		elif m.hull_walk != self:
			why = "elsewhere"
		elif _his_since(m):
			why = "another order"
		if why != "":
			drop(m, why)
	if not _due.is_empty():
		_take_due(now)
		if men.is_empty() and _due.is_empty():
			end("nobody came off it")
			return
	if men.is_empty():
		return
	_others.clear()
	if round_on and game != null:
		var hp: = hull.global_position

		for v2 in game.vehicles:
			if not is_instance_valid(v2) or v2 == hull or v2.heli != null:
				continue
			var d2: = Vector2(v2.global_position.x - hp.x, v2.global_position.z - hp.z).length_squared()
			if d2 < OTHERS_R * OTHERS_R:
				_others.append(v2)



	if not by_hand and _keep_until > 0.0 and now > _keep_until:
		end("the war let it go")
		return
	var want: = _lee_want(now)
	if first or lee == Vector3.ZERO:
		lee = want
	else:
		var ang: = lee.signed_angle_to(want, Vector3.UP)
		if absf(ang) > LEE_DEAD or _lee_turning:
			_lee_turning = absf(ang) > LEE_DONE
			lee = lee.rotated(Vector3.UP, clampf(ang, - LEE_SLEW * dt, LEE_SLEW * dt)).normalized()

	var a: = _lee_local()
	var total: = men.size()



	if _st_cache.is_empty() or total != _st_total or a.dot(_st_a) < 0.99985:
		_st_a = a
		_st_total = total
		_st_cache = _stations(a, Vector3(a.z, 0.0, - a.x), total)
		lay_outs += 1
	a = _st_a
	var b: = Vector3(a.z, 0.0, - a.x)
	var stations: Array = _st_cache
	var shape: Array = []
	for st in stations:
		if int(st.col) == 0:
			shape.append(int(st.n))
	if shape != _shape or total != _count:
		_assign(stations)
		_shape = shape
		_cols = int(shape[0]) if not shape.is_empty() else 1
		_count = total
		if debug:
			print("[hullwalk] plan: %d men in rows of %s, lee (%.2f, %.2f)%s" % [total, str(shape), lee.x, lee.z, 
				" contact" if contact else ""])

	var by_place: = {}
	for st in stations:
		by_place[Vector2i(int(st.col), int(st.row))] = st
	var far: = 3.0
	var box: = _box()
	var half: = (absf(b.x) * box.x + absf(b.z) * box.z) * 0.5
	for m in men:
		var rec: Dictionary = recs[m]
		var st = by_place.get(Vector2i(int(rec.col), int(rec.row)))
		if st == null:
			continue
		var p: Vector3 = _clear(st.p) if round_on else st.p
		rec.phi_w = atan2(p.x, p.z)
		rec.rho_w = Vector2(p.x, p.z).length()
		far = maxf(far, float(rec.rho_w))
		var edge: = 0
		var n0: = int(st.n)
		if int(rec.row) == 0:
			if n0 == 1:
				edge = 1 if (m.get_instance_id() & 1) == 1 else -1
			elif int(rec.col) == 0:
				edge = -1
			elif int(rec.col) == n0 - 1:
				edge = 1
		rec.edge = edge

		var u: float = st.u
		rec.peek = b * (float(edge) * (half + STEP_OUT_PAST) - u) + a * -0.15 if edge != 0 else Vector3.ZERO
	_far = far
	_hold(now)







func _stations(a: Vector3, b: Vector3, total: int) -> Array:
	var box: = _box()
	var half: = (absf(b.x) * box.x + absf(b.z) * box.z) * 0.5
	var nose: float = clampf( - a.z, 0.0, 1.0)

	var near: = OFF
	if skin != null:
		near = maxf(OFF - float(skin.inset_toward(a)), OFF_BOX)
	var off: = lerpf(near, OFF_NOSE, smoothstep(0.5, 0.9, nose))
	var a1: = a.rotated(Vector3.UP, ROBUST)
	var a2: = a.rotated(Vector3.UP, - ROBUST)
	var out: Array = []
	var left: = total
	var row: = 0
	var mid: = 0.0
	while left > 0 and row < 10:

		var best_lo: = 0.0
		var best_hi: = -1.0
		var run_lo: = INF
		var u: = - half
		while u <= half + 0.001:
			var ch: = _chord(a, b, u)
			var ok: = ch.y > ch.x + 0.01
			if ok:
				var q: = b * u + a * (ch.y + off + float(row) * ROW)
				ok = _shaded(q, a1) and _shaded(q, a2)
			if ok:
				if run_lo == INF:
					run_lo = u
				if u - run_lo > best_hi - best_lo:
					best_lo = run_lo
					best_hi = u
			else:
				run_lo = INF
			u += 0.1
		var n_r: = 1
		var lo: = mid
		var hi: = mid
		if best_hi >= best_lo:
			lo = best_lo + ROW_IN
			hi = best_hi - ROW_IN
			if hi < lo:
				lo = (best_lo + best_hi) * 0.5
				hi = lo

			var raw: = (hi - lo) / COL + 1.0
			var was: int = int(_shape[row]) if row < _shape.size() else 0
			if was > 0 and raw >= float(was) - 0.25 and raw < float(was) + 1.25:
				n_r = was
			else:
				n_r = int(floor(raw))
			n_r = clampi(n_r, 1, 6)
		n_r = mini(n_r, left)
		mid = (lo + hi) * 0.5
		for j in n_r:
			var uj: = mid if n_r == 1 else lerpf(lo, hi, float(j) / float(n_r - 1))
			var chj: = _chord(a, b, uj)
			var sj: = chj.y if chj.y > chj.x else _skin(atan2(a.x, a.z))
			out.append({"p": b * uj + a * (sj + off + float(row) * ROW), "col": j, "row": row, "n": n_r, "u": uj})
		left -= n_r
		row += 1
	return out




func _chord(a: Vector3, b: Vector3, u: float) -> Vector2:
	var box: = _box()
	var hw: = box.x * 0.5
	var hl: = box.z * 0.5
	var ox: = u * b.x
	var oz: = u * b.z
	var s0: = - INF
	var s1: = INF
	if absf(a.x) > 0.0001:
		var t1: = ( - hw - ox) / a.x
		var t2: = (hw - ox) / a.x
		s0 = maxf(s0, minf(t1, t2))
		s1 = minf(s1, maxf(t1, t2))
	elif absf(ox) > hw:
		return Vector2(0.0, -1.0)
	if absf(a.z) > 0.0001:
		var t3: = ( - hl - oz) / a.z
		var t4: = (hl - oz) / a.z
		s0 = maxf(s0, minf(t3, t4))
		s1 = minf(s1, maxf(t3, t4))
	elif absf(oz) > hl:
		return Vector2(0.0, -1.0)
	return Vector2(s0, s1)




func _shaded(p: Vector3, a2: Vector3) -> bool:
	var box: = _box()
	var hw: = box.x * 0.5
	var hl: = box.z * 0.5
	var t0: = 0.0
	var t1: = INF

	if absf(a2.x) > 0.0001:
		var x1: = (p.x - hw) / a2.x
		var x2: = (p.x + hw) / a2.x
		t0 = maxf(t0, minf(x1, x2))
		t1 = minf(t1, maxf(x1, x2))
	elif absf(p.x) > hw:
		return false
	if absf(a2.z) > 0.0001:
		var z1: = (p.z - hl) / a2.z
		var z2: = (p.z + hl) / a2.z
		t0 = maxf(t0, minf(z1, z2))
		t1 = minf(t1, maxf(z1, z2))
	elif absf(p.z) > hl:
		return false
	return t1 > t0



func _assign(stations: Array) -> void :
	var free: = men.duplicate()
	var inv: = hull.global_transform.affine_inverse()
	if round_on:






		var ways: Array = []
		for st in stations:
			var q: = Vector2(st.p.x, st.p.z)
			var row: = PackedFloat32Array()
			for m in free:
				var l0: Vector3 = inv * m.body.global_position
				row.append(float(_way(Vector2(l0.x, l0.z), q)[0]))
			ways.append(row)
		var open: Array = range(stations.size())
		var who: Array = range(free.size())
		while not open.is_empty() and not who.is_empty():
			var pick_s: = -1
			var pick_m: = -1
			var pick_d: = -1.0
			for si in open:
				var near: = -1
				var near_d: = INF
				var row2: PackedFloat32Array = ways[si]
				for mi in who:
					if row2[mi] < near_d:
						near_d = row2[mi]
						near = mi
				if near_d > pick_d:
					pick_d = near_d
					pick_s = si
					pick_m = near
			if pick_s < 0:
				break
			open.erase(pick_s)
			who.erase(pick_m)
			recs[free[pick_m]].col = int(stations[pick_s].col)
			recs[free[pick_m]].row = int(stations[pick_s].row)
		return
	for st in stations:
		var best = null
		var best_d: = INF
		for m in free:
			var l: Vector3 = inv * m.body.global_position
			var d: = Vector2(l.x - st.p.x, l.z - st.p.z).length_squared()
			if d < best_d:
				best_d = d
				best = m
		if best == null:
			break
		free.erase(best)
		recs[best].col = int(st.col)
		recs[best].row = int(st.row)



func _hold(now: float) -> void :
	var lag: = 0.0
	for m in men:
		var rec: Dictionary = recs[m]
		if m.state != SoldierBrain.State.HULL_WALK:
			continue
		var g: float = rec.gap



		if g < KEEP_R:
			rec.best = g
			rec.best_at = now
			rec.lost = false
		elif g < float(rec.best) - 0.3 and not (round_on and bool(rec.lost)):
			rec.best = g
			rec.best_at = now
			rec.lost = false
		elif now - float(rec.best_at) > STRAGGLE:
			rec.lost = true
		if not bool(rec.lost):
			lag = maxf(lag, g)
	var c: = PACE_FIRE if contact else PACE
	c *= 1.0 - clampf((lag - LAG_SLOW) / (LAG_STOP - LAG_SLOW), 0.0, 1.0)
	cap = c



func keep(now: float) -> void :
	_keep_until = now + KEEP_S



func pace(want: float) -> float:
	refresh()
	if men.is_empty():
		return want
	holding = cap < 0.05 and absf(want) > 0.05
	return clampf(want, - cap, cap)



func turn_cap(turn: float) -> float:
	if men.is_empty():
		return turn
	var lim: = TURN_V / maxf(_far, 3.0)
	return clampf(turn, - lim, lim)





static func holds(m) -> bool:
	var w = m.hull_walk
	if w == null:
		return false
	if not w.recs.has(m) or w.hull == null or not is_instance_valid(w.hull) or w.hull.dead:
		if w.hull == null or not is_instance_valid(w.hull) or w.hull.dead:
			w.end("the hull is lost")
		else:
			m.hull_walk = null
		return false
	return true



static func think(m) -> void :
	var w = m.hull_walk
	w.refresh()
	if not w.recs.has(m):
		return
	var rec: Dictionary = w.recs[m]
	var b: Soldier = m.body
	if bool(rec.joined):



		var at: Vector3 = w.place_of(rec)
		var off: = Vector2(b.global_position.x - at.x, b.global_position.z - at.z).length()
		if off > JOIN_R or (round_on and off > LIP_OFF and w._lip(m, at)):
			rec.joined = false
		elif round_on and not w._others.is_empty() and w._no_stand(m, w._wanted_world(rec))\
		and w._no_stand(m, w._tuck_world(rec)):

			rec.joined = false
	var want_at: Vector3 = w._wanted_world(rec)



	var goal: = want_at
	var nowhere: = false
	if round_on and not bool(rec.joined) and w._no_stand(m, want_at):
		goal = w._tuck_world(rec)
		nowhere = w._no_stand(m, goal)
	var gap: = Vector2(b.global_position.x - goal.x, b.global_position.z - goal.z).length()
	if not bool(rec.joined) and gap < KEEP_R and not nowhere and not (round_on and w._lip(m, goal)):

		w._seed(m, rec)
		rec.joined = true
		rec.prev = Vector3.INF
		if b.hull_body != null:
			b.hull_body.own_way = false
	if not bool(rec.joined):
		rec.gap = gap
		b.end_station()
		if nowhere:


			rec.lost = true
			rec.way = 0
			if b.hull_body != null:
				b.hull_body.own_way = false
			if b.is_moving():
				b.halt()
			return
		if not b.is_moving() or m._repath_t <= 0.0:
			m._repath_t = 0.45




			var own: bool = round_on and w._run_round(m, rec, goal)
			if b.hull_body != null:
				b.hull_body.own_way = own
			if not own:
				m._path_to(w._led(goal) if round_on else goal + w.hull.velocity * 0.9, Soldier.RUN_SPEED)
		return


	var now: float = w._now()
	if w._blocked(m, want_at):
		rec.tuck_until = now + TUCK_S
	rec.tuck = now < float(rec.tuck_until)

	var hb = b.hull_body
	if hb != null:
		var aim: Vector3 = w.aim_of(m)
		if int(rec.row) == 0 and int(rec.edge) == 0 and aim != Vector3.INF:
			hb.plan_over(b, aim)
		else:
			hb.over = 0

	w._smoke(m, rec)











func _run_round(m, rec: Dictionary, goal: Vector3) -> bool:
	var b: Soldier = m.body
	var xf: = hull.global_transform
	var inv: = xf.affine_inverse()
	var pl: Vector3 = inv * b.global_position
	var ql: Vector3 = inv * goal
	var p: = Vector2(pl.x, pl.z)
	if p.length() > ROUND_R:
		rec.way = 0
		return false
	var way: Array = _way(p, Vector2(ql.x, ql.z), int(rec.way))
	var corners: Array = way[1]

	var vel: = Vector3(hull.velocity.x, 0.0, hull.velocity.z)
	var to: Vector3 = _led(goal)
	var pts: = PackedVector3Array()
	var from: = b.global_position
	var map = m.map
	for c: Vector2 in corners:
		var wp: Vector3 = xf * Vector3(c.x, 0.0, c.y) + vel * 0.45
		wp.y = from.y
		if map != null and ( not map.covers(wp) or map.is_solid_world(wp) or not map.walk_clear(from, wp)):
			rec.way = 0
			return false
		pts.append(wp)
		from = wp
	if map != null and map.covers(to) and not map.walk_clear(from, to):
		rec.way = 0
		return false
	pts.append(Vector3(to.x, b.global_position.y, to.z))
	if debug and int(rec.way) == 0 and not corners.is_empty():
		print("[hullwalk] a man sent round the hull to his place, by %d of its corners" % corners.size())
	rec.way = int(way[2])
	b.follow(pts, Soldier.RUN_SPEED)
	m._path_goal = to
	m._path_issued_at = m._now()
	if not corners.is_empty():
		ways_round += 1
	return true






func _led(goal: Vector3) -> Vector3:
	var to: Vector3 = goal + Vector3(hull.velocity.x, 0.0, hull.velocity.z) * 0.9
	var box: = _box()
	var tl: Vector3 = hull.global_transform.affine_inverse() * to
	if absf(tl.x) - box.x * 0.5 < CLEAR and absf(tl.z) - box.z * 0.5 < CLEAR:
		return goal
	return to






func _way(p: Vector2, q: Vector2, keep: = 0) -> Array:
	var box: = _box()
	var hw: = box.x * 0.5
	var hl: = box.z * 0.5
	var hx: = hw + ROUND_HIT
	var hz: = hl + ROUND_HIT
	p = _off_box(p, hx, hz)
	if not _seg_hits(p, q, hx, hz):
		return [p.distance_to(q), [], 0]
	var cx: = hw + ROUND_OUT
	var cz: = hl + ROUND_OUT

	var cs: Array[Vector2] = [Vector2(cx, cz), Vector2(cx, - cz), Vector2( - cx, - cz), Vector2( - cx, cz)]
	var best_len: = INF
	var best: Array = []
	var best_dir: = 0
	var kept_len: = INF
	var kept: Array = []
	for i in 4:
		if _seg_hits(p, cs[i], hx, hz):
			continue
		var d0: = p.distance_to(cs[i])
		var dir: = 1 if p.x * cs[i].y - p.y * cs[i].x >= 0.0 else -1

		for step in [0, 1, 3]:
			var j: int = (i + int(step)) % 4
			if _seg_hits(cs[j], q, hx, hz):
				continue
			var d: = d0 + cs[j].distance_to(q) + (0.0 if int(step) == 0 else cs[i].distance_to(cs[j]))
			if d < best_len:
				best_len = d
				best = [cs[i]] if int(step) == 0 else [cs[i], cs[j]]
				best_dir = dir
			if dir == keep and d < kept_len:
				kept_len = d
				kept = [cs[i]] if int(step) == 0 else [cs[i], cs[j]]
	if best.is_empty():
		return [p.distance_to(q), [], 0]
	if not kept.is_empty() and kept_len < best_len + ROUND_KEEP:
		return [kept_len, kept, keep]
	return [best_len, best, best_dir]




func _round_station(from: Vector3, at: Vector3) -> Vector3:
	var xf: = hull.global_transform
	var inv: = xf.affine_inverse()
	var pl: Vector3 = inv * from
	var ql: Vector3 = inv * at
	var p: = Vector2(pl.x, pl.z)
	var q: = Vector2(ql.x, ql.z)
	var box: = _box()
	var hx: = box.x * 0.5 + ROUND_HIT
	var hz: = box.z * 0.5 + ROUND_HIT
	p = _off_box(p, hx, hz)
	if not _seg_hits(p, q, hx, hz):
		return at
	var cx: = box.x * 0.5 + CLEAR + 0.12
	var cz: = box.z * 0.5 + CLEAR + 0.12
	var best: = Vector2.ZERO
	var best_d: = INF
	for i in 4:
		var c: = Vector2(cx if i < 2 else - cx, cz if (i == 0 or i == 3) else - cz)
		if _seg_hits(p, c, hx, hz):
			continue
		var d: = p.distance_to(c) + c.distance_to(q)
		if d < best_d:
			best_d = d
			best = c
	if best_d == INF:
		return at
	var wp: Vector3 = xf * Vector3(best.x, 0.0, best.y)
	wp.y = at.y
	return wp





static func _off_box(p: Vector2, hx: float, hz: float) -> Vector2:
	var ox: = hx - absf(p.x)
	var oz: = hz - absf(p.y)
	if ox <= 0.0 or oz <= 0.0:
		return p
	if ox < oz:
		return Vector2((hx + 0.01) * (1.0 if p.x >= 0.0 else -1.0), p.y)
	return Vector2(p.x, (hz + 0.01) * (1.0 if p.y >= 0.0 else -1.0))




static func _seg_hits(p: Vector2, q: Vector2, hx: float, hz: float) -> bool:
	var t0: = 0.0
	var t1: = 1.0
	var dx: = q.x - p.x
	if absf(dx) < 1e-05:
		if absf(p.x) >= hx:
			return false
	else:
		var ta: = ( - hx - p.x) / dx
		var tb: = (hx - p.x) / dx
		t0 = maxf(t0, minf(ta, tb))
		t1 = minf(t1, maxf(ta, tb))
		if t0 > t1:
			return false
	var dz: = q.y - p.y
	if absf(dz) < 1e-05:
		if absf(p.y) >= hz:
			return false
	else:
		var tc: = ( - hz - p.y) / dz
		var td: = (hz - p.y) / dz
		t0 = maxf(t0, minf(tc, td))
		t1 = minf(t1, maxf(tc, td))
		if t0 > t1:
			return false
	return true





func _lip(m, at: Vector3) -> bool:
	var tr = game.get("trench") if game != null else null
	if tr == null or not tr.has_channels():
		return false
	var here: Vector3 = m.body.global_position
	var down: bool = tr.contains_point(here)
	if down != bool(tr.contains_point(at)):
		return true
	if down:
		return false
	var d: = Vector2(at.x - here.x, at.z - here.z).length()
	if d < 1.0:
		return false
	var n: = clampi(int(d / 0.8), 1, 6)
	for i in range(1, n + 1):
		if tr.contains_point(here.lerp(at, float(i) / float(n + 1))):
			return true
	return false



func _tuck_polar(rec: Dictionary) -> Vector2:
	var la: = _lee_local()
	var phi: = atan2(la.x, la.z)
	return Vector2(phi, _skin(phi) + OFF + (1.6 + float(rec.row) + float(rec.col) * 0.5) * ROW)



func _tuck_world(rec: Dictionary) -> Vector3:
	var tk: = _tuck_polar(rec)
	var p: Vector3 = hull.global_transform * _at(tk.x, tk.y)
	p.y = hull.global_position.y
	return p




func _no_stand(m, p: Vector3) -> bool:
	var map = m.map
	if map == null or not map.covers(p):
		return false
	if map.is_solid_world(p):
		return true
	var arena = game.get("arena") if game != null else null
	var water = arena.get("water") if arena != null else null
	if water != null and water.wet(Vector2(p.x, p.z), 0.5):
		return true
	if round_on:
		var tr = game.get("trench") if game != null else null
		if tr != null and tr.has_channels() and tr.contains_point(p) and not tr.contains_point(m.body.global_position):
			return true
		for v2 in _others:
			if not is_instance_valid(v2):
				continue
			var box2: Vector3 = Vehicle.HULL[v2.kind]
			var l2: Vector3 = (v2.global_transform as Transform3D).affine_inverse() * p
			if absf(l2.x) < box2.x * 0.5 + 0.42 and absf(l2.z) < box2.z * 0.5 + 0.42:
				return true
	return false



func _blocked(m, p: Vector3) -> bool:
	var map = m.map
	if map == null or not map.covers(p):
		return false
	if _no_stand(m, p):
		return true
	var here: Vector3 = m.body.global_position
	return map.covers(here) and Vector2(here.x - p.x, here.z - p.z).length() > 0.6 and not map.walk_clear(here, p)



func aim_of(m) -> Vector3:
	if m.has_target():
		if m.target_visible():
			return m._target.chest_position()
		return m.target_point() + Vector3.UP * 1.1
	if contact and threat_at != Vector3.INF:
		return threat_at + Vector3.UP * 1.0
	return Vector3.INF





func _smoke(m, rec: Dictionary) -> void :
	if not contact or threat_at == Vector3.INF:
		return
	var now: = _now()
	if now - _smoked_at < SMOKE_AGAIN or now - _contact_first < 1.2:
		return
	var b: Soldier = m.body
	if b.smokes <= 0 or b.throwing or b.reloading or b.firing_rpg or int(rec.edge) != 0 or b.suppression > 0.7:
		return

	if int(rec.row) == 0 and men.size() > _cols:
		return
	var hp: = hull.global_position
	var to: = Vector3(threat_at.x - hp.x, 0.0, threat_at.z - hp.z)
	var d: = to.length()
	if d < SMOKE_NEAR or d > SMOKE_FAR:
		return
	var at: Vector3 = b.global_position + to / d * minf(SMOKE_OUT, d * 0.5)
	at.y = hp.y
	var land: Vector3 = b.predict_throw(at, SmokeGrenade.cap())
	if land == Vector3.INF or land.distance_to(at) > 7.0:
		if debug and now - _smoke_said > 3.0:
			_smoke_said = now
			print("[hullwalk] no smoke yet: %s" % ("out of his arm's reach" if land == Vector3.INF
				else "it would land %.0f m off" % land.distance_to(at)))
		return
	if not b.start_throw(at, null, true):
		return
	b.face(to / d)
	_smoked_at = now
	smokes_thrown += 1
	if debug:
		print("[hullwalk] smoke out, %.0f m toward them" % minf(SMOKE_OUT, d * 0.5))



func _wanted_world(rec: Dictionary) -> Vector3:
	var p: Vector3 = hull.global_transform * _at(float(rec.phi_w), float(rec.rho_w))
	p.y = hull.global_position.y
	return p



static func act(m, delta: float) -> void :
	var w = m.hull_walk
	var b: Soldier = m.body
	if w == null or not w.recs.has(m):
		b.halt()
		return
	var rec: Dictionary = w.recs[m]
	if not bool(rec.joined):

		b.set_lean(Vector3.ZERO, 0.0)
		if b.hull_body != null:
			b.hull_body.idle()
		m._act_moving(delta)
		return
	var hull: Vehicle = w.hull
	var now: float = w._now()

	var phi: float = rec.phi
	var rho: float = rec.rho
	var phi_w: float = rec.phi_w
	var rho_w: float = rec.rho_w
	if bool(rec.tuck):

		var tk: Vector2 = w._tuck_polar(rec)
		phi_w = tk.x
		rho_w = tk.y
	var dphi: = wrapf(phi_w - phi, - PI, PI)
	var step_a: = SLIDE / maxf(rho, 1.0) * delta
	var phi1: = phi + clampf(dphi, - step_a, step_a)
	var rho1: = move_toward(rho, rho_w, SLIDE * delta)
	if round_on and (phi1 != phi or rho1 != rho):


		var p0: Vector3 = w._at(phi, rho)
		var p1: Vector3 = w._at(phi1, rho1)
		var went: = Vector2(p1.x - p0.x, p1.z - p0.z).length()
		var lim: = SLIDE * 1.25 * delta
		if went > lim:
			var k: = maxf(lim / went, 0.12)
			phi1 = phi + (phi1 - phi) * k
			rho1 = rho + (rho1 - rho) * k
	phi = phi1
	rho = rho1
	rec.phi = phi
	rec.rho = rho

	var edge: int = rec.edge
	var fights: bool = w.contact and w.threat_at != Vector3.INF
	var aim_at: = Vector3.INF
	if m.has_target():
		aim_at = m.target_point() + Vector3.UP * 1.1
		if m.target_visible():
			aim_at = m._target.chest_position()
	elif fights:
		aim_at = w.threat_at + Vector3.UP * 1.0



	if b.needs_reload():
		b.start_reload()
	var may_peek: bool = edge != 0 and aim_at != Vector3.INF and not b.reloading and b.ammo > 0\
	and not b.throwing and b.suppression < 0.72
	if may_peek:
		if now >= float(rec.beat):
			rec.out = not bool(rec.out)
			rec.beat = now + (randf_range(OUT_S.x, OUT_S.y) if bool(rec.out) else randf_range(IN_S.x, IN_S.y))
	elif bool(rec.out):
		rec.out = false
		rec.beat = now + randf_range(IN_S.x, IN_S.y)
	rec.side = move_toward(float(rec.side), 1.0 if bool(rec.out) else 0.0, delta * 2.6)
	var at: Vector3 = w.place_of(rec)

	var prev: Vector3 = rec.prev
	var vel: Vector3 = rec.vel
	if prev != Vector3.INF and delta > 0.0:
		var raw: = (at - prev) / delta
		raw.y = 0.0
		if raw.length() > 6.0:
			raw = raw.normalized() * 6.0
		vel = vel.lerp(raw, clampf(delta / 0.14, 0.0, 1.0))
	else:
		vel = Vector3(hull.velocity.x, 0.0, hull.velocity.z)
	rec.prev = at
	rec.vel = vel
	var base_gap: = Vector2(b.global_position.x - at.x, b.global_position.z - at.z).length()
	rec.gap = base_gap


	b.keep_station(w._round_station(b.global_position, at) if round_on and base_gap > 0.5 else at, vel)


	var moving: = vel.length() > 0.25
	var stance: = 0.0
	if fights:
		stance = 0.3 if moving else 0.62
	if b.suppression > 0.35:
		stance = maxf(stance, lerpf(0.35, 0.7, clampf((b.suppression - 0.35) / 0.5, 0.0, 1.0)))
	var hb = b.hull_body

	var fwd: = - hull.global_transform.basis.z
	fwd.y = 0.0
	var look: = fwd.normalized()
	if hull.velocity.length_squared() > 0.09:
		look = Vector3(hull.velocity.x, 0.0, hull.velocity.z).normalized()
		if absf(hull._speed) > 0.05 and hull._speed < 0.0:
			look = - look
	if aim_at != Vector3.INF:
		look = Vector3(aim_at.x - b.global_position.x, 0.0, aim_at.z - b.global_position.z).normalized()
	b.face(look)


	var side: float = rec.side
	if edge != 0 and side > 0.02 and aim_at != Vector3.INF:
		var across: = hull.global_transform.basis * (rec.peek as Vector3)
		across.y = 0.0
		b.set_lean(across.normalized(), side)
		b.set_stance(stance)
		if hb != null:
			hb.busy()
		if side > 0.7:
			b.aim(aim_at, delta)
			if w._burst(m, aim_at, delta, WALK_WILD, false):
				edge_rounds += 1
		else:
			b.stop_aiming()
		return
	b.set_lean(Vector3.ZERO, 0.0)



	if fights and hb != null and int(rec.row) == 0 and edge == 0 and int(hb.over) != 0 and aim_at != Vector3.INF:
		if now >= float(rec.ov_beat):
			rec.ov_on = not bool(rec.ov_on)
			rec.ov_beat = now + (randf_range(OVER_S.x, OVER_S.y) if bool(rec.ov_on)
				else randf_range(OVER_DOWN_S.x, OVER_DOWN_S.y))
		var crest: Vector3 = hb.crest_world()
		if bool(rec.ov_on) and not b.reloading and b.ammo > 0 and not b.throwing and crest != Vector3.INF:
			var high: float = crest.y - b.global_position.y
			if int(hb.over) == 1 and b.suppression < 0.5:

				b.set_stance(clampf((1.42 - high) * 0.9, 0.0, 0.35))
				hb.busy(true)
				if vel.length() < SLOW:
					b.set_brace(crest, true)
				b.aim(aim_at, delta, true)
				if w._burst(m, aim_at, delta, REST_WILD if vel.length() < SLOW else WALK_WILD, true):
					over_rounds += 1
				return



			if not (BLIND_BODY_SCRIPT.burst_fired_on and m.fire_saving()):
				var at2: Vector3 = hb.over_aim if hb.over_aim != Vector3.INF else aim_at

				if BLIND_TAKE_SCRIPT.enabled and BLIND_TAKE_SCRIPT.ready():
					b.set_stance(BLIND_BODY_SCRIPT.stance_for(high, true))
				else:
					b.set_stance(clampf((1.78 - high) * 0.95, 0.04, 0.6))
				b.set_brace(crest, false)
				b.stop_aiming()
				b.blind_aim = at2
				b.blind_fire = true
				hb.busy(true)
				if w._blind(m, at2, delta):
					over_rounds += 1
				return
		if b.needs_reload():
			b.start_reload()

		b.stop_aiming()
		b.set_stance(maxf(stance, 0.45))
		hb.busy()
		return

	if m.has_target() and m.target_visible() and b.suppression < 0.8:
		b.set_stance(stance)
		if hb != null:
			hb.busy()
		b.aim(aim_at, delta)
		if w._burst(m, aim_at, delta, WALK_WILD, false):
			walk_rounds += 1
		return
	b.stop_aiming()
	b.set_stance(stance)

	if hb != null:
		hb.walk(b, rec, fights, w.threat_at, delta)




func _burst(m, aim_at: Vector3, delta: float, wild: float, over: bool) -> bool:
	m._hipfire_cd -= delta
	if m._hipfire_cd > 0.0:
		return false
	var b: Soldier = m.body
	if b.reloading or b.ammo <= 0 or b.throwing:
		if b.needs_reload():
			b.start_reload()
		return false
	if m.fire_saving():
		m._hipfire_cd = 0.8
		return false
	if not b.can_fire() or not _line(m, aim_at, over):
		m._hipfire_cd = 0.12
		return false
	if m._burst_left <= 0:
		m._burst_left = m._afford_burst(b.cls.burst_hi + 1)
	var before: int = b._rounds_out
	b.fire_at(aim_at, wild)
	m._burst_left -= 1
	m._hipfire_cd = b.cls.fire_interval if m._burst_left > 0 else randf_range(0.35, 0.8)
	return b._rounds_out != before




func _blind(m, at: Vector3, delta: float) -> bool:



	var tb: Soldier = m.body
	if BLIND_BODY_SCRIPT.burst_fired_on and BLIND_TAKE_SCRIPT.enabled and BLIND_TAKE_SCRIPT.ready()\
	and BLIND_BODY_SCRIPT.owns(tb):
		if not tb.can_fire() or not BLIND_BODY_SCRIPT.in_burst(tb):
			return false
		var was: int = tb._rounds_out
		tb.fire_at(at, Soldier.BLIND_SPREAD)
		return tb._rounds_out != was
	m._hipfire_cd -= delta
	if m._hipfire_cd > 0.0:
		return false
	var b: Soldier = m.body
	if not b.can_fire() or m.fire_saving():
		m._hipfire_cd = 0.15
		return false
	if SimClock.ms() - b._blind_started_msec < SoldierBrain.BLIND_RAISE_MS:
		return false
	if m._burst_left <= 0:
		m._burst_left = m._afford_burst(b.cls.burst_hi + 2)
	var before: int = b._rounds_out
	b.fire_at(at, Soldier.BLIND_SPREAD)
	m._burst_left -= 1
	m._hipfire_cd = b.cls.fire_interval if m._burst_left > 0 else randf_range(0.45, 0.9)
	return b._rounds_out != before





func _line(m, aim_at: Vector3, over: bool) -> bool:
	if not over:
		return m._live_shot(aim_at)
	var b: Soldier = m.body
	var eye: = b.eye_position()
	if game != null and game.smoke_blocks(eye, aim_at):
		return false
	var q: = PhysicsRayQueryParameters3D.create(eye, aim_at, Soldier.LAYER_WORLD, [b.get_rid(), hull.get_rid()])
	q.collide_with_areas = false
	var hit: = b.get_world_3d().direct_space_state.intersect_ray(q)
	return hit.is_empty() or Vector3(hit.position).distance_to(aim_at) < 1.6



static func left(m) -> void :
	var b: Soldier = m.body
	if b == null or not is_instance_valid(b):
		return
	b.end_station()
	b.set_lean(Vector3.ZERO, 0.0)
	if b.hull_body != null:
		b.hull_body.own_way = false
		b.hull_body.idle()
