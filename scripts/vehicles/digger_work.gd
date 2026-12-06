class_name DiggerWork
extends RefCounted































































enum Job{NONE, LINE, SPOT, SITE, LAY}
enum State{IDLE, GOING, WORK}


const DIGGER_DANGER: = preload("res://scripts/logistics/digger_danger.gd")

const CALL: = 60.0
const CALL_AI: = 420.0







static var sites_first: bool = not UserArgs.args.has("--olddiggersite")

const STAND_OFF: = 5.8
const STAND_FAR: = 7.8

const CHANNEL_KEEP: = 3.1

const BITE_LEN: = 14.8

const REACH: = 9.3

const ROLL_BACK: = 30.0

const CARRY_R: = 7.0

const END_FAR: = 34.0

const DEPTH: = 0.85
const SPOIL_OUT: = 2.7

const SITE_STAND: = 5.0

const T_SWING_IN: = 0.72
const T_LOWER: = 0.3
const T_RAKE: = 2.15
const T_LIFT: = 0.55
const T_SWING_OUT: = 0.72
const T_DUMP: = 0.72
const T_SET_DOWN: = 0.8
const T_TAMP: = 0.42
const T_SCOOP: = 1.05


const PIT_PASSES: = 3
const T_PIT_PULL: = 1.45
const PIT_STAND: = 7.4
const PIT_PULL_FAR: = 1.6
const PIT_PULL_NEAR: = 2.2
const PIT_SPOIL_OUT: = 0.9

const TOOL_BITE: = deg_to_rad(-62.0)
const TOOL_CURL: = deg_to_rad(-165.0)
const TOOL_CARRY: = deg_to_rad(-218.0)
const TOOL_DUMP: = deg_to_rad(-28.0)

const AFTER_MOVE: = 8.0

const SHY_S: = 25.0

const REFUSE_S: = 10.0

const GOING_SLACK: = 12.0

static var enabled: bool = not UserArgs.args.has("--nodigger")

const LAYS: = [TrenchNet.JOB_WIRE, TrenchNet.JOB_TRAPS, TrenchNet.JOB_WALL, TrenchNet.JOB_SANDBAG, TrenchNet.JOB_HMG, 
	TrenchNet.JOB_NET, TrenchNet.JOB_DUMP]
static var lays_on: bool = not UserArgs.args.has("--olddiggerkinds")
static var auto_on: bool = not UserArgs.args.has("--olddiggerauto")

const T_TAKE: = 0.5
const T_LAY_DOWN: = 0.85
const T_KNOCK: = 0.42

const LAY_TOP: = {TrenchNet.JOB_WIRE: 0.95, TrenchNet.JOB_TRAPS: 1.25, TrenchNet.JOB_WALL: 1.7, 
	TrenchNet.JOB_SANDBAG: 0.75, TrenchNet.JOB_HMG: 0.9, TrenchNet.JOB_NET: 1.3, TrenchNet.JOB_DUMP: 0.5}

var laid: = 0

static var pit_fast: bool = not UserArgs.args.has("--oldpitdig") and not UserArgs.args.has("--oldpit")

var v: Vehicle = null
var g = null
var state: = State.IDLE
var job: = Job.NONE

var order_key: = TrenchNet.NONE
var order_stroke_id: = 0

var key: = TrenchNet.NONE
var stand: = Vector3.INF


var _chain: Array[Vector2i] = []
var _spans: = PackedVector2Array()
var _given: = PackedFloat32Array()
var _st: TrenchNet.Stroke = null
var _a0: = 0.0
var _a1: = 0.0

var _hole: TankPit = null

var _spot_from: = Vector3.ZERO
var _spot_to: = Vector3.ZERO
var _spot_work: = 1.0

var _dir: = 1
var _side: = 0.0


var _spoil: = Vector3.ZERO
var _far: = Vector3.ZERO
var _spoil_off: = 0.0

var _rolling_to: = Vector3.INF
var _roll_due: = false

var _start: = Vector3.ZERO


var _site_at: = Vector3.ZERO
var _site_half: = 8.0
var _site_top: = 3.0
var _feed: = Vector3.ZERO
var _scoop: = Vector3.ZERO
var _scoop_side: = 1.0
var _taps: = 0

var _t: = 0.0
var _think_t: = 0.0
var _rest_t: = 0.0
var _going_t: = 0.0
var _going_from: = Vector3.ZERO
var _issuing: = false
var _shy_t: = 0.0
var _hp_seen: = 1000000000000.0
var _refused: = {}

var _refused_n: = {}

var cut_sections: = 0
var bites: = 0


func setup(veh: Vehicle, game) -> void :
	v = veh
	g = game


func _trench() -> TrenchNet:
	return g.trench if g != null and g.get("trench") != null else null



static func rate() -> float:
	return maxf(RtsSettings.i().digger_speed, 0.1)


func _rig() -> DiggerRig:
	return v.digger_rig



func can_take(c: Vector2i) -> bool:
	var t: = _trench()
	if t == null or not t.works.has(c):
		return false
	var w: Dictionary = t.works[c]
	if int(w.get("team", -1)) != v.team or w.has("halt") or w.has("owed"):
		return false
	return takes_kind(t, c)



static func takes_kind(t: TrenchNet, c: Vector2i) -> bool:
	if t == null or not t.works.has(c) or c.x >= TunnelNet.KEY_X:
		return false
	var meta: Dictionary = t.works[c].get("meta", {})
	if meta.has("stroke"):
		return true
	if meta.has("line"):
		var L = t.lines.get(int(meta.get("line", 0)))
		return L != null and (String(L.job) == DitchLine.JOB or lays_on and LAYS.has(String(L.job)))


	if meta.has("salvage"):
		return Salvage.on

	if meta.has("job"):
		return lays_on and LAYS.has(String(meta.get("job", "")))

	if meta.has("tunnel") or meta.has("shaft") or meta.has("repair"):
		return false
	return true



static func lay_job(t: TrenchNet, c: Vector2i) -> String:
	if not lays_on or t == null or not t.works.has(c):
		return ""
	var meta: Dictionary = t.works[c].get("meta", {})
	var job: = String(meta.get("job", ""))
	if meta.has("line"):
		var L = t.lines.get(int(meta.get("line", 0)))
		job = String(L.job) if L != null else ""
	return job if LAYS.has(job) else ""



static func auto_of(veh) -> bool:
	return auto_on and veh != null and is_instance_valid(veh) and bool(veh.get_meta(&"digger_auto", false))




static func set_auto(veh, on: bool, held: = false) -> void :
	if veh == null or not is_instance_valid(veh):
		return
	veh.set_meta(&"digger_auto", on)
	if held:
		veh.set_meta(&"digger_auto_held", SimClock.ms())
	var w = veh.get("digger")
	if w != null:
		w._think_t = 0.0
		w._hp_seen = 1000000000000.0



const HOLD_MS: = 1500
static func net_auto(veh, on: bool) -> void :
	if veh == null or not is_instance_valid(veh):
		return
	if SimClock.ms() - int(veh.get_meta(&"digger_auto_held", -100000)) < HOLD_MS:
		return
	veh.set_meta(&"digger_auto", on)



func order_work(c: Vector2i) -> void :
	if not can_take(c):
		return
	order_key = c
	order_stroke_id = 0
	if TrenchNet.is_section(c):
		var s: = _trench().stroke_of(c)
		if s != null:
			order_stroke_id = s.id
	_refused.erase(c)
	_rest_t = 0.0
	_begin(c)



func order_stroke(id: int) -> void :
	var t: = _trench()
	if t == null or not t.strokes.has(id):
		return
	order_stroke_id = id
	order_key = TrenchNet.NONE
	_rest_t = 0.0
	var c: = _nearest_of_stroke(id)
	if c != TrenchNet.NONE:
		_begin(c)



func on_order(_dest: Vector3) -> void :
	if _issuing:
		return
	order_key = TrenchNet.NONE
	order_stroke_id = 0
	key = TrenchNet.NONE
	job = Job.NONE
	state = State.IDLE
	_rest_t = AFTER_MOVE
	var r: = _rig()
	if r != null:
		r.set_phase(DiggerRig.Ph.REST)
		r.travel_pose()



static func status_of(veh: Vehicle) -> String:
	if veh.digger != null:
		return veh.digger.status_words()
	if veh.digger_rig != null and veh.digger_rig.phase != DiggerRig.Ph.REST:
		return "WORKING"
	return "IDLE"



func status_words() -> String:
	match state:
		State.GOING:
			return "GOING TO THE WORK"
		State.WORK:
			if job == Job.LAY:
				return String(LAY_WORDS.get(_lay_job, "LAYING DEFENCES"))
			return "BUILDING" if job == Job.SITE else "DIGGING"

	return "LOOKING FOR WORK" if auto_of(v) else "IDLE"


func tick(delta: float) -> void :
	if v.dead or not enabled:
		return
	var r: = _rig()
	var t: = _trench()
	if r == null or t == null:
		return
	_rest_t = maxf(_rest_t - delta, 0.0)


	if v.way_back != null:
		return
	if _tick_shy(delta, r):
		return
	match state:
		State.IDLE:
			_think_t -= delta
			if _think_t <= 0.0:
				_think_t = 0.5 + randf() * 0.1
				var c: = _pick()
				if c != TrenchNet.NONE:
					_begin(c)
		State.GOING:
			_tick_going(delta, r)
		State.WORK:
			if job == Job.SITE:
				_tick_site(delta, r, t)
			elif job == Job.LAY:
				_tick_lay(delta, r, t)
			else:
				_tick_bite(delta, r, t)




func _tick_shy(delta: float, r: DiggerRig) -> bool:

	if (v.player or (g.has_method("human_team") and g.human_team(v.team))) and not auto_of(v):
		return false
	if _hp_seen > 100000000000.0:
		_hp_seen = v.hp
	if v.hp < _hp_seen - 0.5:
		_shy_t = SHY_S
		if state != State.IDLE or job != Job.NONE:
			key = TrenchNet.NONE
			job = Job.NONE
			state = State.IDLE
			r.set_phase(DiggerRig.Ph.REST)
			r.travel_pose()
		var home: = _nearest_base()
		if home != Vector3.INF:
			_issuing = true
			v.order_to(home)
			_issuing = false
	_hp_seen = v.hp
	if _shy_t <= 0.0:
		return false
	_shy_t -= delta
	return true


func _nearest_base() -> Vector3:
	var net = g.get("supply") if g != null else null
	if net == null:
		return Vector3.INF
	var best: = Vector3.INF
	var best_d: = INF
	for f in net.fobs:
		if not is_instance_valid(f) or f.team != v.team or f.hp <= 0.0:
			continue
		var d: float = f.global_position.distance_squared_to(v.global_position)
		if d < best_d:
			best_d = d
			best = f.approach_point(v.global_position, Fob.HULL_CLEAR)
	return best





func _pick() -> Vector2i:
	var t: = _trench()
	var now: = SimClock.ms()

	if order_key != TrenchNet.NONE:
		if can_take(order_key):
			return order_key if int(_refused.get(order_key, 0)) <= now else TrenchNet.NONE
		order_key = TrenchNet.NONE
	if order_stroke_id != 0:
		var c: = _nearest_of_stroke(order_stroke_id)
		if c != TrenchNet.NONE:
			return c
		if not _stroke_waits(order_stroke_id):
			order_stroke_id = 0
		else:
			return TrenchNet.NONE
	if _rest_t > 0.0:
		return TrenchNet.NONE
	var call: = CALL_AI if not v.player and not (g.has_method("human_team") and g.human_team(v.team)) else CALL

	var ai_dig: bool = call == CALL_AI

	var auto: = auto_of(v)
	if auto:
		call = INF
	var taken: = _taken_by_others()
	var best: = TrenchNet.NONE
	var best_d: = INF
	var best_rank: = -1
	var pos: = v.global_position
	for c: Vector2i in t.works:
		if not can_take(c):
			continue
		if int(_refused.get(c, 0)) > now:
			continue


		if t._chosen(c) and not auto:
			continue

		if taken.has(c) and not t._is_site(c):
			continue
		var at: = t.centre_of(c)
		var d: = Vector2(at.x - pos.x, at.z - pos.z).length()
		if d > call:
			continue
		if ai_dig and DIGGER_DANGER.unsafe(g, v.team, at):
			continue

		var site: bool = t._is_site(c)
		if site:
			d *= 0.35


		if sites_first and call == CALL_AI:
			var rank: = 0
			if site:
				var meta: Dictionary = t.works[c].get("meta", {})
				rank = 2 if meta.has("fob") or meta.has("facility") else 1
			if rank < best_rank:
				continue
			if rank > best_rank:
				best_rank = rank
				best_d = INF
		if d < best_d:
			best_d = d
			best = c
	return best


func _nearest_of_stroke(id: int) -> Vector2i:
	var t: = _trench()
	var s: TrenchNet.Stroke = t.strokes.get(id)
	if s == null:
		return TrenchNet.NONE
	var pos: = Vector2(v.global_position.x, v.global_position.z)
	var best: = TrenchNet.NONE
	var best_d: = INF
	var now: = SimClock.ms()
	for k in s.spans.size():
		var c: = TrenchNet.section_key(id, k)
		if not can_take(c) or int(_refused.get(c, 0)) > now:
			continue
		var d: = s.mid(k).distance_squared_to(pos)
		if d < best_d:
			best_d = d
			best = c
	return best



func _stroke_waits(id: int) -> bool:
	var st: TrenchNet.Stroke = _trench().strokes.get(id)
	if st == null:
		return false
	for k in st.spans.size():
		if can_take(TrenchNet.section_key(id, k)):
			return true
	return false



func _begin(c: Vector2i) -> void :
	key = c
	_side = 0.0
	var t: = _trench()
	if lay_job(t, c) != "":
		job = Job.LAY
		if not _plan_lay(c):
			_refuse(c)
			return
	elif t._is_site(c) and not t.is_section(c) and not _is_pit_cell(c):
		job = Job.SITE
		if not _plan_site(c):
			_refuse(c)
			return
	elif not _plan_bite(c):
		_refuse(c)
		return
	_go(stand)


func _is_pit_cell(c: Vector2i) -> bool:
	var meta: Dictionary = _trench().works[c].get("meta", {})
	return meta.has("pit") or meta.has("tankpit") or meta.has("speed") and not (meta.has("fob") or meta.has("facility")
		or meta.has("tower") or meta.has("bunker"))


func _refuse(c: Vector2i) -> void :

	var n: = int(_refused_n.get(c, 0)) + 1
	_refused_n[c] = n
	_refused[c] = SimClock.ms() + int(REFUSE_S * 1000.0 * minf(float(n), 6.0))
	key = TrenchNet.NONE
	job = Job.NONE
	state = State.IDLE




func _drive(at: Vector3) -> void :
	_issuing = true
	v.order_to(at)
	_issuing = false
	v.reverse_reach = ROLL_BACK


func _go(at: Vector3) -> void :
	var r: = _rig()
	if v.global_position.distance_to(at) < 1.2:
		v.stop()
		_arrive()
		return
	_drive(at)
	state = State.GOING
	_going_t = GOING_SLACK
	_going_from = v.global_position
	if r != null:
		r.set_phase(DiggerRig.Ph.REST)
		r.travel_pose()


func _tick_going(delta: float, r: DiggerRig) -> void :

	if v.global_position.distance_to(_going_from) > 1.5:
		_going_from = v.global_position
		_going_t = GOING_SLACK
	_going_t -= delta
	if _going_t <= 0.0:
		if key != TrenchNet.NONE:
			_refuse(key)
		v.stop()
		return
	if key == TrenchNet.NONE or not can_take(key):
		state = State.IDLE
		key = TrenchNet.NONE
		job = Job.NONE
		v.stop()
		return
	r.travel_pose()
	if not v.has_orders() or v.global_position.distance_to(stand) < 1.3:
		v.stop()
		_arrive()


func _arrive() -> void :
	_refused_n.erase(key)
	state = State.WORK
	_t = 0.0
	_rig().set_phase(DiggerRig.Ph.SWING_IN)





func _plan_bite(c: Vector2i) -> bool:
	_chain.clear()
	_spans.clear()
	_given.clear()
	_st = null
	_hole = null
	var t: = _trench()
	if TrenchNet.is_section(c):
		var s: = t.stroke_of(c)
		if s != null and TrenchBrush.is_line(s.kind):
			return _plan_line(s, c.y)
	return _plan_spot(c)


func _plan_line(s: TrenchNet.Stroke, k: int) -> bool:
	job = Job.LINE
	_st = s


	if _side == 0.0:
		k = _first_of_run(s, k)
	elif not can_take(TrenchNet.section_key(s.id, k + _dir)):
		if can_take(TrenchNet.section_key(s.id, k - _dir)):
			_dir = - _dir
	var total: = 0.0
	var i: = k
	while i >= 0 and i < s.spans.size():
		var c: = TrenchNet.section_key(s.id, i)
		if not can_take(c):
			break
		var sp: = s.spans[i]
		var ln: = sp.y - sp.x
		if not _chain.is_empty() and total + ln > BITE_LEN:
			break
		_chain.append(c)
		_spans.append(sp)
		_given.append(0.0)
		total += ln
		i += _dir
	if _chain.is_empty():
		return false
	key = _chain[0]
	var first: = _spans[0]
	var last: = _spans[_spans.size() - 1]
	_a0 = first.x if _dir > 0 else first.y
	_a1 = last.y if _dir > 0 else last.x
	var a: = TrenchBrush.point_at(s.line, s.arc, _a0, 0.0)
	var b: = TrenchBrush.point_at(s.line, s.arc, _a1, 0.0)
	var mid: = TrenchBrush.point_at(s.line, s.arc, (_a0 + _a1) * 0.5, 0.0)
	var along: = b - a
	if along.length_squared() < 0.04:
		along = Vector2(1.0, 0.0)
	var n: = along.normalized().orthogonal()

	var pos: = Vector2(v.global_position.x, v.global_position.z)
	if _side == 0.0:
		var here: = (pos - mid).dot(n)
		if absf(here) > 22.0 and s.front.length_squared() > 0.01:
			_side = -1.0 if n.dot(s.front) > 0.0 else 1.0
		else:
			_side = 1.0 if here >= 0.0 else -1.0
	var ok: = false
	for try: Array in [[_side, STAND_OFF], [_side, STAND_OFF + 1.0], [_side, STAND_FAR], [ - _side, STAND_OFF], 
			[ - _side, STAND_FAR]]:
		var p: = mid + n * float(try[0]) * float(try[1])
		var at: = Vector3(p.x, v.global_position.y, p.y)
		if _hull_ok(at):
			stand = at
			_side = float(try[0])
			ok = true
			break
	if not ok:

		if _chain.size() > 1:
			var c0: = _chain[0]
			_chain = [c0]
			_spans = PackedVector2Array([first])
			_given = PackedFloat32Array([0.0])
			_a1 = first.y if _dir > 0 else first.x
			var m0: = s.mid(c0.y)
			for ang: float in [0.0, 1.2, -1.2, 2.2, -2.2, PI]:
				var q: = m0 + (n * _side).rotated(ang) * STAND_OFF
				var at0: = Vector3(q.x, v.global_position.y, q.y)
				if _hull_ok(at0):
					stand = at0
					ok = true
					break
		if not ok:
			return false
	var sp2: = mid - n * _side * SPOIL_OUT + along.normalized() * randf_range(-1.6, 1.6)
	_next_spoil = Vector3(sp2.x, 0.0, sp2.y)
	_far = Vector3( - n.x * _side, 0.0, - n.y * _side)
	_spoil_off = randf_range(-1.4, 1.4)
	_start = Vector3(a.x, 0.0, a.y)
	return true



func _stand_after() -> Vector3:
	if _st == null or _chain.is_empty():
		return Vector3.INF
	var s: = _st
	var i: = _chain[_chain.size() - 1].y + _dir
	var total: = 0.0
	var a0: = INF
	var a1: = 0.0
	while i >= 0 and i < s.spans.size() and can_take(TrenchNet.section_key(s.id, i)):
		var sp: = s.spans[i]
		var ln: = sp.y - sp.x
		if a0 != INF and total + ln > BITE_LEN:
			break
		if a0 == INF:
			a0 = sp.x if _dir > 0 else sp.y
		a1 = sp.y if _dir > 0 else sp.x
		total += ln
		i += _dir
	if a0 == INF:
		return Vector3.INF
	var a: = TrenchBrush.point_at(s.line, s.arc, a0, 0.0)
	var b: = TrenchBrush.point_at(s.line, s.arc, a1, 0.0)
	var mid: = TrenchBrush.point_at(s.line, s.arc, (a0 + a1) * 0.5, 0.0)
	var along: = b - a
	if along.length_squared() < 0.04:
		return Vector3.INF
	var p: = mid + along.normalized().orthogonal() * _side * STAND_OFF
	var at: = Vector3(p.x, v.global_position.y, p.y)
	return at if _hull_ok(at) else Vector3.INF




func _roll_on() -> void :
	if job != Job.LINE and _hole == null:
		return
	var at: = _pit_stand_after() if _hole != null else _stand_after()
	if at == Vector3.INF:
		return
	_rolling_to = at
	_drive(at)



func _spoil_now() -> Vector3:
	if job != Job.LINE:
		return _spoil
	var ahead: = - v.global_transform.basis.z * v._speed * 0.45
	var along: = Vector3( - _far.z, 0.0, _far.x)
	var at: = v.global_position + ahead + _far * (STAND_OFF + SPOIL_OUT) + along * _spoil_off
	at.y = 0.0
	return at




func _out_of_reach(at: Vector3) -> bool:
	if not v.has_orders():
		return false
	var to: = Vector3(at.x - v.global_position.x, 0.0, at.z - v.global_position.z)
	if Vector2(to.x, to.z).length() <= REACH:
		return false
	return ( - v.global_transform.basis.z * v._speed).dot(to) >= 0.0





func _first_of_run(s: TrenchNet.Stroke, k: int) -> int:
	var lo: = k - _run_of(s, k, -1)
	var hi: = k + _run_of(s, k, 1)
	if lo == hi:
		return k
	var pos: = Vector2(v.global_position.x, v.global_position.z)
	var to_lo: = s.mid(lo).distance_to(pos)
	var to_hi: = s.mid(hi).distance_to(pos)
	var go_lo: = to_lo <= to_hi
	if minf(to_lo, to_hi) > END_FAR:
		_dir = -1 if go_lo else 1
		return k
	_dir = 1 if go_lo else -1
	return lo if go_lo else hi



func _run_of(s: TrenchNet.Stroke, k: int, d: int) -> int:
	var n: = 0
	var i: = k + d
	while i >= 0 and i < s.spans.size() and can_take(TrenchNet.section_key(s.id, i)):
		n += 1
		i += d
	return n



func _plan_spot(c: Vector2i) -> bool:
	job = Job.SPOT
	var t: = _trench()

	var pit: = _pit_of(c)
	if pit != null and pit_fast and _plan_pit(pit):
		return true
	var at: = t.centre_of(c)
	at.y = 0.0
	_chain.append(c)
	_spans.append(Vector2.ZERO)
	_given.append(0.0)
	_spot_work = 1.0
	var meta: Dictionary = t.works[c].get("meta", {})
	if meta.has("stroke"):

		_spot_work = 0.34
	else:
		for dx in [-1, 0, 1]:
			for dz in [-1, 0, 1]:
				if dx == 0 and dz == 0:
					continue
				var o: = Vector2i(c.x + dx, c.y + dz)
				if _chain.size() < 3 and t.works.has(o) and can_take(o) and not t._is_site(o)\
				and (t.works[o].get("meta", {}) as Dictionary).is_empty() == meta.is_empty():
					_chain.append(o)
					_spans.append(Vector2.ZERO)
					_given.append(0.0)
	var from: = v.global_position - at
	from.y = 0.0
	from = from.normalized() if from.length_squared() > 0.01 else Vector3.FORWARD
	var ok: = false
	for ang: float in [0.0, 0.7, -0.7, 1.5, -1.5, 2.4, -2.4, PI]:
		for off: float in [STAND_OFF, STAND_FAR]:
			var p: Vector3 = at + from.rotated(Vector3.UP, ang) * off
			p.y = v.global_position.y
			if _hull_ok(p):
				stand = p
				from = from.rotated(Vector3.UP, ang)
				ok = true
				break
		if ok:
			break
	if not ok:
		return false
	_spot_from = at - from * 1.5
	_spot_to = at + from * 0.9
	_start = _spot_from
	var side: = from.rotated(Vector3.UP, 1.2 if randf() < 0.5 else -1.2)
	_next_spoil = at + side * 3.0
	_next_spoil.y = 0.0
	return true



var _next_spoil: = Vector3.ZERO



func _pit_of(c: Vector2i) -> TankPit:
	var meta: Dictionary = _trench().works[c].get("meta", {})
	if not meta.has("pit"):
		return null
	var o = instance_from_id(int(meta["pit"]))
	return o as TankPit if o != null and is_instance_valid(o) else null



func _pit_pass(p: TankPit) -> int:
	var t: = _trench()
	var sum: = 0.0
	for c: Vector2i in p.site_cells:
		sum += float(t.works[c].done) if t.works.has(c) else 1.0
	var f: = sum / float(maxi(p.site_cells.size(), 1))
	return clampi(int(f * float(PIT_PASSES) + 0.02), 0, PIT_PASSES - 1)




func _pit_z(p: TankPit, i: int) -> float:
	var hl: = p.bay_len * 0.5
	match i:
		0: return hl * 0.35
		1: return - hl * 0.45
	return - hl - p.ramp_len * 0.5



func _plan_pit(p: TankPit) -> bool:
	for c: Vector2i in p.site_cells:
		if can_take(c):
			_chain.append(c)
			_spans.append(Vector2.ZERO)
			_given.append(0.0)
	if _chain.is_empty():
		return false
	var bx: = p.global_transform.basis.x.normalized()
	if _side == 0.0:
		_side = 1.0 if p.to_pit(Vector3(v.global_position.x, 0.0, v.global_position.z)).x >= 0.0 else -1.0
	var i: = _pit_pass(p)
	var mid: = p.axis_point(_pit_z(p, i))
	var ok: = false
	for s: float in [_side, - _side]:
		for off: float in [PIT_STAND, PIT_STAND + 1.5]:
			var at: = mid + bx * s * off
			at.y = v.global_position.y
			if _hull_ok(at):
				stand = at
				_side = s
				ok = true
				break
		if ok:
			break
	if not ok:
		_chain.clear()
		_spans.clear()
		_given.clear()
		return false
	_hole = p
	_spot_work = 1.0 / float(PIT_PASSES) + 0.002
	_spot_from = mid - bx * _side * PIT_PULL_FAR
	_spot_to = mid + bx * _side * PIT_PULL_NEAR
	_spot_from.y = 0.0
	_spot_to.y = 0.0
	_start = _spot_from

	var along: = p.axis() * (3.4 if i % 2 == 0 else -3.4)
	_next_spoil = mid + along + bx * _side * (TankPit.BAY_WIDE * 0.5 + PIT_SPOIL_OUT)
	_next_spoil.y = 0.0
	return true



func _pit_stand_after() -> Vector3:
	if _hole == null or not is_instance_valid(_hole):
		return Vector3.INF
	var i: = _pit_pass(_hole) + 1
	if i >= PIT_PASSES:
		return Vector3.INF
	var at: = _hole.axis_point(_pit_z(_hole, i)) + _hole.global_transform.basis.x.normalized() * _side * PIT_STAND
	at.y = v.global_position.y
	return at if _hull_ok(at) else Vector3.INF



func _hull_ok(p: Vector3) -> bool:
	var m = g.map if g != null else null
	if m == null or not m.covers(p):
		return false

	if m.is_vehicle_blocked(p) and not DiggerTrees.spot_ok(v, p):
		return false
	var t: = _trench()
	if t.runs != null and t.runs.sdf(p.x, p.z) < CHANNEL_KEEP:
		return false
	if Terraces.on and absf(Terraces.y_at(p) - v.global_position.y) > 0.8:
		return false
	return true





func _aim(r: DiggerRig, at: Vector3, tool: float, most: = 10.2) -> void :
	var l: Vector3 = v.global_transform.affine_inverse() * at
	var q: = atan2( - l.x, - l.z)
	var d: = clampf(Vector2(l.x, l.z).length(), 3.6, most)
	r.goal(q, d, l.y, tool)


func _ground_y() -> float:
	return v.global_position.y


func _phase_end(r: DiggerRig, length: float, delta: float) -> bool:
	_t += delta * rate()
	r.strain = 0.0
	return _t >= length


func _next_phase(r: DiggerRig, p: int) -> void :
	_t = 0.0
	r.set_phase(p)



func _tick_bite(delta: float, r: DiggerRig, t: TrenchNet) -> void :
	var gy: = _ground_y()
	match r.phase:
		DiggerRig.Ph.SWING_IN:
			if _chain.is_empty() or not _chain_alive():
				_finish_bite(r)
				return
			var over: = _start + Vector3.UP * (gy + 1.6)
			_aim(r, over, TOOL_BITE)

			if _phase_end(r, T_SWING_IN, delta) and not _out_of_reach(_start):
				_next_phase(r, DiggerRig.Ph.LOWER)
		DiggerRig.Ph.LOWER:
			_aim(r, _start + Vector3.UP * gy, TOOL_BITE)
			if _phase_end(r, T_LOWER, delta):
				_next_phase(r, DiggerRig.Ph.RAKE)
				v.digger_kick(Vector3(-0.012, -0.01, 0.0))
				_roll_due = true
		DiggerRig.Ph.RAKE:
			var long: = _rake_seconds()

			var done: = false
			if not _out_of_reach(_rake_point(_rake_curve(clampf(_t / long, 0.0, 1.0)))):
				done = _phase_end(r, long, delta)
			var s: = _rake_curve(clampf(_t / long, 0.0, 1.0))
			var at: = _rake_point(s)

			if _roll_due and Vector2(at.x - v.global_position.x, at.z - v.global_position.z).length() <= REACH - 0.8:
				_roll_due = false
				_roll_on()

			var bump: = minf(s / 0.14, 1.0) * minf((1.0 - s) / 0.12, 1.0)
			at.y = gy - DEPTH * bump
			_aim(r, at, lerp_angle(TOOL_BITE, TOOL_CURL, s))
			r.strain = 0.75 * bump
			_rake_work(s, t)
			if done:
				_rake_work(1.0, t)
				bites += 1
				_spoil = _next_spoil
				_after_rake(r)
				_next_phase(r, DiggerRig.Ph.LIFT)
				v.digger_kick(Vector3(0.008, 0.012, 0.0))
		DiggerRig.Ph.LIFT:
			var tip: = r.teeth_world()
			var toward: = v.global_position - tip
			toward.y = 0.0
			var near: = tip + toward.normalized() * 1.1 if toward.length() > 5.6 else tip
			near.y = gy + 2.4
			_aim(r, near, TOOL_CARRY, CARRY_R)
			if _phase_end(r, T_LIFT, delta):
				_next_phase(r, DiggerRig.Ph.SWING_OUT)
		DiggerRig.Ph.SWING_OUT:
			_aim(r, _spoil_now() + Vector3.UP * (gy + 2.9), TOOL_CARRY, CARRY_R)
			if _phase_end(r, T_SWING_OUT, delta):
				_next_phase(r, DiggerRig.Ph.DUMP)
		DiggerRig.Ph.DUMP:
			var e: = clampf(_t / T_DUMP, 0.0, 1.0)

			var shake: = sin(_t * 34.0) * deg_to_rad(9.0) * smoothstep(0.72, 0.85, e) * (1.0 - smoothstep(0.92, 1.0, e))
			_aim(r, _spoil_now() + Vector3.UP * (gy + 2.8 + e * 0.4), lerp_angle(TOOL_CARRY, TOOL_DUMP, smoothstep(0.0, 0.7, e)) + shake, 
				lerpf(CARRY_R, 9.4, smoothstep(0.0, 0.6, e)))
			if _phase_end(r, T_DUMP, delta):
				_finish_bite(r)




func _rake_curve(k: float) -> float:
	const E: = 0.16
	var top: = 1.0 / (E * (1.0 - E))
	if k < E:
		return 0.5 * top * k * k
	if k > 1.0 - E:
		var m: = 1.0 - k
		return 1.0 - 0.5 * top * m * m
	return (k - E * 0.5) / (1.0 - E)


func _rake_seconds() -> float:
	if job == Job.SPOT:
		return T_PIT_PULL if _hole != null else T_SCOOP

	return T_RAKE * clampf(absf(_a1 - _a0) / BITE_LEN, 0.55, 1.0)


func _rake_point(s: float) -> Vector3:
	if job == Job.SPOT or _st == null:
		return _spot_from.lerp(_spot_to, s)
	var p: = TrenchBrush.point_at(_st.line, _st.arc, lerpf(_a0, _a1, s), 0.0)
	return Vector3(p.x, 0.0, p.y)



func _rake_work(s: float, t: TrenchNet) -> void :
	for i in _chain.size():
		var f: = s
		if job == Job.LINE:
			var sp: = _spans[i]
			var along: = lerpf(_a0, _a1, s)
			f = clampf((along - sp.x) / maxf(sp.y - sp.x, 0.01), 0.0, 1.0)
			if _dir < 0:
				f = clampf((sp.y - along) / maxf(sp.y - sp.x, 0.01), 0.0, 1.0)
		else:
			f = s * _spot_work
		var more: = f - _given[i]
		if more > 0.0 and t.works.has(_chain[i]):
			var was_done: = float(t.works[_chain[i]].done)


			if job == Job.LINE and f >= 1.0:
				more = maxf(more, 1.001 - was_done)
			if t.machine_work(_chain[i], more) and was_done + more >= 1.0:
				cut_sections += 1
			_given[i] = f


func _chain_alive() -> bool:
	for c in _chain:
		if can_take(c):
			return true
	return false



func _after_rake(r: DiggerRig) -> void :
	var c: = _next_key()
	if c == TrenchNet.NONE:
		_chain.clear()
		key = TrenchNet.NONE
		return
	key = c
	var was: = stand
	if not _plan_bite(c):
		_refuse_quiet(c)
		_chain.clear()
		key = TrenchNet.NONE
		stand = was
		return

	var sent: = _rolling_to != Vector3.INF and stand.distance_to(_rolling_to) < 0.6 and v.has_orders()
	if not sent and stand.distance_to(was) > 0.8 and v.global_position.distance_to(stand) < 16.0:
		_drive(stand)
	_rolling_to = Vector3.INF
	r.strain = 0.0


func _refuse_quiet(c: Vector2i) -> void :
	_refused[c] = SimClock.ms() + int(REFUSE_S * 1000.0)



func _next_key() -> Vector2i:
	if _st != null and _st.dug.size() > 0:
		var id: = _st.id

		var last: = _chain[_chain.size() - 1]
		var c: = TrenchNet.section_key(id, last.y + _dir)
		if can_take(c):
			return c
		c = _nearest_of_stroke(id)
		if c != TrenchNet.NONE and not c in _chain:
			return c
	if job == Job.SPOT and can_take(_chain[0]) and float(_trench().works[_chain[0]].done) < 1.0:
		return _chain[0]

	if _hole != null:
		for c: Vector2i in _chain:
			if can_take(c):
				return c
	return _pick_excluding()


func _pick_excluding() -> Vector2i:
	var c: = _pick()
	return TrenchNet.NONE if c in _chain else c



func _finish_bite(r: DiggerRig) -> void :
	if key == TrenchNet.NONE or _chain.is_empty() or not can_take(key):
		key = TrenchNet.NONE
		job = Job.NONE
		state = State.IDLE
		r.set_phase(DiggerRig.Ph.REST)
		r.travel_pose()
		_think_t = 0.2
		return
	if v.global_position.distance_to(stand) > 16.0:
		_go(stand)
		return
	_next_phase(r, DiggerRig.Ph.SWING_IN)




func _plan_site(c: Vector2i) -> bool:
	var t: = _trench()
	var o = _site_node(c)
	_site_at = t.centre_of(c)
	_site_at.y = 0.0
	_site_half = 5.0
	_site_top = 2.6
	if o != null:
		_site_at = (o as Node3D).global_position
		_site_at.y = 0.0
		_site_half = WorkFootprint._site_size(o) * 0.5
		if o is Facility:
			_site_top = 4.2
		elif o is Tower:
			_site_top = 5.2
	var from: = v.global_position - _site_at
	from.y = 0.0
	from = from.normalized() if from.length_squared() > 0.01 else Vector3.FORWARD
	var ok: = false


	var square: = Rect2(_site_at.x - _site_half, _site_at.z - _site_half, _site_half * 2.0, _site_half * 2.0)
	var shut_in: = Vector3.INF
	for ang: float in [0.0, 0.35, -0.35, 0.7, -0.7, 1.1, -1.1, 1.6, -1.6, 2.2, -2.2, PI]:
		var d: Vector3 = from.rotated(Vector3.UP, ang)

		var edge: = _site_half / maxf(maxf(absf(d.x), absf(d.z)), 0.3)
		for off: float in [SITE_STAND, SITE_STAND + 2.0]:
			var p: Vector3 = _site_at + d * (edge + off)
			p.y = v.global_position.y
			if _hull_ok(p):
				if DiggerWayOut.on and not DiggerWayOut.free_after(g.map, p, square):
					if shut_in == Vector3.INF:
						shut_in = p
					continue
				stand = p
				ok = true
				break
		if ok:
			break
	if not ok and shut_in != Vector3.INF:
		stand = shut_in
		ok = true
		DiggerWayOut.walled += 1
	if not ok:
		return false
	_choose_feed()
	return true


func _site_node(c: Vector2i):
	var meta: Dictionary = _trench().works[c].get("meta", {})
	for k in ["fob", "facility", "tower"]:
		if meta.has(k):
			var o = instance_from_id(int(meta[k]))
			if o != null and is_instance_valid(o) and o is Node3D:
				return o
	return null



func _choose_feed() -> void :
	var to: = _site_at - stand
	to.y = 0.0
	var d: = to.length()
	to = to.normalized() if d > 0.01 else Vector3.FORWARD
	var side: = Vector3( - to.z, 0.0, to.x)
	var reach: = clampf(d - _site_half * 0.2, 5.2, 8.4)
	_feed = stand + to * reach + side * randf_range(-3.2, 3.2)
	_feed.y = 0.0
	_scoop_side = - _scoop_side
	_scoop = stand + to * 5.4 + side * _scoop_side * 5.4
	_scoop.y = 0.0


func _tick_site(delta: float, r: DiggerRig, t: TrenchNet) -> void :
	if key == TrenchNet.NONE or not can_take(key):
		key = TrenchNet.NONE
		job = Job.NONE
		state = State.IDLE
		r.set_phase(DiggerRig.Ph.REST)
		r.travel_pose()
		_think_t = 0.2
		return

	t.machine_site(key, RtsSettings.i().digger_build_hands, delta)
	if not t.works.has(key):
		return
	var gy: = _ground_y()
	var prog: = clampf(float(t.works[key].get("done", 0.0)), 0.0, 1.0)
	var top: = gy + lerpf(0.6, _site_top, prog)
	var over: = _feed + Vector3.UP * (top + 1.5)
	match r.phase:
		DiggerRig.Ph.SWING_IN:
			_aim(r, _scoop + Vector3.UP * (gy + 1.5), TOOL_BITE)
			if _phase_end(r, T_SWING_IN, delta):
				_next_phase(r, DiggerRig.Ph.LOWER)
		DiggerRig.Ph.LOWER:
			_aim(r, _scoop + Vector3.UP * gy, TOOL_BITE)
			if _phase_end(r, T_LOWER, delta):
				_next_phase(r, DiggerRig.Ph.RAKE)
				v.digger_kick(Vector3(-0.01, -0.008, 0.0))
		DiggerRig.Ph.RAKE:
			var k: = clampf(_t / T_SCOOP, 0.0, 1.0)
			var s: = k * k * (3.0 - 2.0 * k)
			var to: = v.global_position - _scoop
			to.y = 0.0
			var at: = _scoop + to.normalized() * s * 1.4
			at.y = gy - 0.55 * minf(s / 0.2, 1.0) * minf((1.0 - s) / 0.2, 1.0)
			_aim(r, at, lerp_angle(TOOL_BITE, TOOL_CURL, s))
			r.strain = 0.7
			if _phase_end(r, T_SCOOP, delta):
				bites += 1
				_next_phase(r, DiggerRig.Ph.LIFT)
				v.digger_kick(Vector3(0.006, 0.01, 0.0))
		DiggerRig.Ph.LIFT:
			var tip: = r.teeth_world()
			tip.y = gy + 2.9
			_aim(r, tip, TOOL_CARRY)
			if _phase_end(r, T_LIFT, delta):
				_next_phase(r, DiggerRig.Ph.SWING_OUT)
		DiggerRig.Ph.SWING_OUT:
			_aim(r, over, TOOL_CARRY)
			if _phase_end(r, T_SWING_OUT, delta):
				_next_phase(r, DiggerRig.Ph.SET_DOWN)
		DiggerRig.Ph.SET_DOWN:
			var e: = clampf(_t / T_SET_DOWN, 0.0, 1.0)
			var at: = _feed + Vector3.UP * (top + lerpf(1.5, 0.35, e))
			_aim(r, at, lerp_angle(TOOL_CARRY, deg_to_rad(-70.0), smoothstep(0.1, 0.8, e)))
			if _phase_end(r, T_SET_DOWN, delta):
				_taps = 2
				_next_phase(r, DiggerRig.Ph.TAMP)
		DiggerRig.Ph.TAMP:
			var e: = clampf(_t / T_TAMP, 0.0, 1.0)

			var lift: = sin(e * PI) * 0.75
			_aim(r, _feed + Vector3.UP * (top + 0.12 + lift), deg_to_rad(-150.0))
			if _phase_end(r, T_TAMP, delta):
				_taps -= 1
				r.tapped()
				v.digger_kick(Vector3(-0.005, -0.006, 0.0))
				if _taps > 0:
					_t = 0.0
				else:
					_choose_feed()
					_next_phase(r, DiggerRig.Ph.SWING_IN)
		_:
			_next_phase(r, DiggerRig.Ph.SWING_IN)





const LAY_WORDS: = {TrenchNet.JOB_WIRE: "LAYING WIRE", TrenchNet.JOB_TRAPS: "SETTING TANK TRAPS", 
	TrenchNet.JOB_WALL: "BUILDING A WALL", TrenchNet.JOB_SANDBAG: "LAYING SANDBAGS", TrenchNet.JOB_HMG: "BUILDING A NEST", 
	TrenchNet.JOB_NET: "SPREADING A NET", TrenchNet.JOB_DUMP: "BUILDING THE DUMP"}
var _lay_job: = ""
var _lay_tries: = 0



func _taken_by_others() -> Dictionary:
	var out: = {}
	if g == null or g.get("vehicles") == null:
		return out
	for o in g.vehicles:
		if o == v or not is_instance_valid(o) or o.dead or o.team != v.team or o.digger == null:
			continue
		var w: DiggerWork = o.digger
		if w.key != TrenchNet.NONE:
			out[w.key] = true
		for c in w._chain:
			out[c] = true
	return out




func _plan_lay(c: Vector2i) -> bool:
	var t: = _trench()
	_lay_job = lay_job(t, c)
	_site_at = t.centre_of(c)
	_site_at.y = 0.0
	var from: = v.global_position - _site_at
	from.y = 0.0
	var L = t.line_of(c) if TrenchNet.is_line_key(c) else null
	if L != null and c.y >= 0 and c.y < L.spans.size():
		var tg: Vector2 = L.tangent(c.y)
		var n: = Vector3( - tg.y, 0.0, tg.x)
		from = n if n.dot(from) >= 0.0 else - n
	else:
		from = from.normalized() if from.length_squared() > 0.01 else Vector3.FORWARD
	var ok: = false
	for ang: float in [0.0, 0.35, -0.35, 0.7, -0.7, PI, PI + 0.35, PI - 0.35, 1.5, -1.5]:
		for off: float in [STAND_OFF, STAND_FAR]:
			var p: Vector3 = _site_at + from.rotated(Vector3.UP, ang) * off
			p.y = v.global_position.y
			if _hull_ok(p):
				stand = p
				ok = true
				break
		if ok:
			break
	if not ok:
		return false
	_choose_take()
	return true



func _choose_take() -> void :
	var to: = _site_at - stand
	to.y = 0.0
	to = to.normalized() if to.length_squared() > 0.01 else Vector3.FORWARD
	var side: = Vector3( - to.z, 0.0, to.x)
	_feed = _site_at
	_scoop_side = - _scoop_side
	_scoop = stand + to * 2.6 + side * _scoop_side * 4.6
	_scoop.y = 0.0



static func lay_seconds() -> float:
	return (T_SWING_IN + T_LOWER + T_TAKE + T_SWING_OUT + T_LAY_DOWN + T_KNOCK) / rate()




func _tick_lay(delta: float, r: DiggerRig, t: TrenchNet) -> void :
	if key == TrenchNet.NONE or not can_take(key):
		_lay_next(r)
		return
	var gy: = _ground_y()
	var top: = gy + float(LAY_TOP.get(_lay_job, 1.0))
	match r.phase:
		DiggerRig.Ph.SWING_IN:

			if _t == 0.0 and Vector2(_feed.x - v.global_position.x, _feed.z - v.global_position.z).length() > REACH + 0.5:
				_lay_tries += 1
				if _lay_tries > 2:
					_lay_tries = 0
					_refuse(key)
					r.set_phase(DiggerRig.Ph.REST)
					r.travel_pose()
				else:
					_begin(key)
				return
			_aim(r, _scoop + Vector3.UP * (gy + 1.4), TOOL_BITE)
			if _phase_end(r, T_SWING_IN, delta):
				_next_phase(r, DiggerRig.Ph.LOWER)
		DiggerRig.Ph.LOWER:
			_aim(r, _scoop + Vector3.UP * (gy + 0.25), TOOL_BITE)
			if _phase_end(r, T_LOWER, delta):

				_next_phase(r, DiggerRig.Ph.LIFT)
				v.digger_kick(Vector3(-0.006, -0.006, 0.0))
		DiggerRig.Ph.LIFT:
			var e: = clampf(_t / T_TAKE, 0.0, 1.0)
			_aim(r, _scoop + Vector3.UP * (gy + 0.25 + 2.2 * smoothstep(0.15, 1.0, e)), lerp_angle(TOOL_BITE, TOOL_CARRY, 
				smoothstep(0.0, 0.7, e)), CARRY_R + 1.0)
			r.strain = 0.35
			if _phase_end(r, T_TAKE, delta):
				_next_phase(r, DiggerRig.Ph.SWING_OUT)
		DiggerRig.Ph.SWING_OUT:
			_aim(r, _feed + Vector3.UP * (top + 1.4), TOOL_CARRY)
			if _phase_end(r, T_SWING_OUT, delta):
				_next_phase(r, DiggerRig.Ph.SET_DOWN)
		DiggerRig.Ph.SET_DOWN:
			var e: = clampf(_t / T_LAY_DOWN, 0.0, 1.0)
			_aim(r, _feed + Vector3.UP * (top + lerpf(1.4, 0.25, smoothstep(0.0, 0.85, e))), 
				lerp_angle(TOOL_CARRY, deg_to_rad(-80.0), smoothstep(0.35, 1.0, e)))
			if _phase_end(r, T_LAY_DOWN, delta):
				_next_phase(r, DiggerRig.Ph.TAMP)
		DiggerRig.Ph.TAMP:
			var e: = clampf(_t / T_KNOCK, 0.0, 1.0)
			_aim(r, _feed + Vector3.UP * (top + 0.15 + sin(e * PI) * 0.6), deg_to_rad(-150.0))
			if _phase_end(r, T_KNOCK, delta):
				r.tapped()
				v.digger_kick(Vector3(-0.005, -0.006, 0.0))
				bites += 1
				t.machine_site(key, RtsSettings.i().digger_build_hands, lay_seconds())
				_lay_tries = 0
				if not can_take(key):
					laid += 1
				_lay_next(r)
		_:
			_next_phase(r, DiggerRig.Ph.SWING_IN)




func _lay_next(r: DiggerRig) -> void :
	var t: = _trench()
	if key != TrenchNet.NONE and can_take(key):
		_choose_take()
		_next_phase(r, DiggerRig.Ph.SWING_IN)
		return
	var was: = key
	var nxt: = TrenchNet.NONE
	if TrenchNet.is_line_key(was) and t != null:
		var best_d: = INF
		var L = t.line_of(was)
		if L != null:
			var now: = SimClock.ms()
			for k in L.spans.size():
				var c: = TrenchNet.line_key(L.id, k)
				if not can_take(c) or int(_refused.get(c, 0)) > now:
					continue
				var d: = t.centre_of(c).distance_to(v.global_position)
				if d < best_d:
					best_d = d
					nxt = c

	if was != TrenchNet.NONE and was == order_key:
		order_key = nxt
	if nxt != TrenchNet.NONE:
		var at: = t.centre_of(nxt)
		at.y = 0.0
		var flat: = Vector2(at.x - stand.x, at.z - stand.z).length()
		if flat >= STAND_OFF - 1.2 and flat <= STAND_FAR + 0.6 and absf(Vector2(v.global_position.x - stand.x, 
				v.global_position.z - stand.z).length()) < 2.0:
			key = nxt
			_lay_job = lay_job(t, nxt)
			_site_at = at
			_choose_take()
			_next_phase(r, DiggerRig.Ph.SWING_IN)
			return
		_begin(nxt)
		return
	key = TrenchNet.NONE
	job = Job.NONE
	state = State.IDLE
	_lay_job = ""
	r.set_phase(DiggerRig.Ph.REST)
	r.travel_pose()
	_think_t = 0.2
