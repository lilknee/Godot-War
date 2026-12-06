class_name TrenchPass
extends RefCounted






























































static var on: = not UserArgs.args.has("--notrenchpass")
static var log_on: = UserArgs.args.has("--passlog")

enum Role{YIELD, PASS}



const NARROW: = 2.0

const LOOK: = 6.5

const SCAN: = 0.2


const SCAN_SPEED: = 0.4



const LEAD: = 1.4
const LEAD_T: = 0.5


const CLOSING: = 0.4
const AWAY: = 0.3


const CHANNEL_STEP: = 0.6
const CHANNEL_IN: = 0.15


const WALL_OFF: = 0.4



const ROOM_BACK: = 0.9
const ROOM_ON: = 0.3
const ROOM_STEP: = 0.3


const STOP_MAX: = 1.2



const PASS_SPEED: = 1.4
const SQUEEZE: = 1.1
const SIDE_ON: = 0.45



const CLEAR: = 0.5
const SHORT: = 0.8
const SHORT_MAX: = 1.0

const LAT_GAIN: = 3.0



const PAST: = 0.45
const THROUGH: = SQUEEZE

const STEP_TOP: = 1.6
const STEP_GAIN: = 4.5

const HOLD_MIN: = 0.25




const ROUTE_PAST: = 0.6




const ROOM_FREE: = 0.65



const GAIN: = 0.08
const STILL_T: = 0.8



const STALL_T: = 0.8


const SPOT_GAIN: = 0.03
const SPOT_T: = 0.3


const MAX_T: = 4.5


const FAILED_TICKS: = 180
static var _failed: = {}

const STEP: = 0.08




const GRENADE_TICKS: = 30





static var files_on: = not UserArgs.args.has("--nofiles")
const FILE_GAP: = 1.15
const FILE_LOOK: = 2.6
const FILE_CONE: = 0.8
const FILE_GAIN: = 1.6

static var files: = 0










static var overtake_on: = not UserArgs.args.has("--nooverpass")
const OVER_UNDER: = 1.3
const OVER_AT: = 2.3
const OVER_SPEED: = 2.2
const OVER_MAX_T: = 8.0

static var overtakes: = 0



static var met: = 0
static var yields: = 0
static var passes: = 0
static var ends: = {}
static var looks: = 0
static var look_us: = 0

static var pass_ticks: = 0
static var pass_us: = 0



class Pass:
	extends RefCounted
	var role: = Role.PASS


	var other = null


	var waits: Array = []
	var still: = {}

	var side: = Vector2.ZERO

	var travel: = Vector2.ZERO

	var spot: = Vector3.INF


	var fixed: = false
	var turns: = true

	var over: = false



	var age: = 0.0
	var cap: = INF
	var short_t: = 0.0
	var backed_t: = 0.0
	var look: = 1.0

	var off_route: = false


	var best: = INF
	var stall_t: = 0.0


	var gap: = 0.66
	var gap_at: = Vector2.INF


	var muzzle: = 0.0






static func tick(s: Soldier, delta: float) -> void :
	var t0: = Time.get_ticks_usec()
	if not TickCrew.phase or TickCrew.tally(&"TrenchPass.pass_ticks"):
		pass_ticks += 1
	var tp: Pass = s.trench_pass
	var runs: = _runs(s)
	if runs == null or not _free(s, runs):
		_end(s, "taken")
	else:
		tp.age += delta
		if tp.age > (OVER_MAX_T if tp.over else MAX_T):
			_end(s, "timeout")
		elif tp.role == Role.YIELD:
			_tick_yield(s, tp, runs, delta)
		else:
			_tick_pass(s, tp, runs, delta)
	if not TickCrew.phase or TickCrew.tally(&"TrenchPass.pass_us", Time.get_ticks_usec() - t0):
		pass_us += Time.get_ticks_usec() - t0





static func look(s: Soldier) -> void :
	s._tp_scan = SCAN * (0.85 + 0.3 * float(s.get_instance_id() % 7) / 7.0)
	var v: = Vector2(s._planar_velocity.x, s._planar_velocity.z)
	var sp: = v.length()
	if sp < SCAN_SPEED or s.game == null:
		return
	var runs: = _runs(s)
	if runs == null or not _free(s, runs):
		return
	var t0: = Time.get_ticks_usec()
	if not TickCrew.phase or TickCrew.tally(&"TrenchPass.looks"):
		looks += 1
	var p: = s.global_position
	var me: = Vector2(p.x, p.z)
	var reach: = minf(LOOK, LEAD + (sp + Soldier.RUN_SPEED) * LEAD_T + 0.3)
	var best: Soldier = null
	var best_d: = INF
	var file_o: Soldier = null
	var file_d: = FILE_LOOK
	var ahead: = v / sp
	for o: Soldier in s.game.near(p, reach):
		if o == s or not is_instance_valid(o) or o.team != s.team or o.dead or o.downed\
		or o.surrendered or o.below or o.retired:
			continue
		var q: = o.global_position
		if absf(q.y - p.y) > 0.6:
			continue
		var d: = Vector2(q.x - p.x, q.z - p.z)
		var dist: = d.length()
		if dist > reach or dist < 0.05:
			continue
		var u: = d / dist
		var his: = - Vector2(o._planar_velocity.x, o._planar_velocity.z).dot(u)


		if files_on and his < - AWAY and dist < file_d and u.dot(ahead) > FILE_CONE:
			file_o = o
			file_d = dist
		if dist >= best_d:
			continue
		var mine: = v.dot(u)

		if mine < CLOSING or his < - AWAY:
			continue
		if dist > LEAD + (mine + maxf(his, 0.0)) * LEAD_T:
			continue
		if not _one_channel(runs, me, Vector2(q.x, q.z)):
			continue
		if not _goes_past(s, Vector2(q.x, q.z)):
			continue
		best = o
		best_d = dist

	if overtake_on and file_o != null and file_d < OVER_AT and s.trench_pass == null and _loaded_slow(file_o)\
	and _one_channel(runs, me, _p2(file_o)) and _goes_past(s, _p2(file_o))\
	and PlankDuck.want(s) <= 0.0 and PlankDuck.want(file_o) <= 0.0:
		if TickCrew.phase:
			TickCrew.note(_overtake_late.bind(s, file_o))
		elif _overtake(s, file_o, runs):
			file_o = null
	if file_o != null and _one_channel(runs, me, _p2(file_o)):
		if s.file_ahead != file_o:
			if not TickCrew.phase or TickCrew.tally(&"TrenchPass.files"):
				files += 1
		s.file_ahead = file_o
	elif s.file_ahead != null:
		s.file_ahead = null
	if best != null and _free(best, runs):




		if TickCrew.phase:
			TickCrew.note(_meet_late.bind(s, best))
		else:
			_meet(s, best, runs)
	if not TickCrew.phase or TickCrew.tally(&"TrenchPass.look_us", Time.get_ticks_usec() - t0):
		look_us += Time.get_ticks_usec() - t0











static func file_cap(s: Soldier) -> float:
	var o = s.file_ahead
	if not is_instance_valid(o) or o.dead or o.downed or s.trench_pass != null:
		s.file_ahead = null
		return INF
	var d: = _p2(o) - _p2(s)
	var dist: = d.length()
	if dist > FILE_LOOK + 0.6 or dist < 0.01:
		s.file_ahead = null
		return INF
	var u: = d / dist
	var away: = Vector2(o._planar_velocity.x, o._planar_velocity.z).dot(u)
	if away < AWAY:
		s.file_ahead = null
		return INF
	return maxf(away + FILE_GAIN * (dist - FILE_GAP), 0.0)



static func _loaded_slow(o: Soldier) -> bool:
	return ( not _can_turn(o) or o.carried_crate != null)\
	and Vector2(o._planar_velocity.x, o._planar_velocity.z).length() < OVER_UNDER


static func _overtake_late(a: Soldier, b: Soldier) -> void :
	if not is_instance_valid(a) or not is_instance_valid(b) or a.trench_pass != null:
		return
	var runs: = _runs(a)
	if runs == null or not _free(a, runs):
		return
	_overtake(a, b, runs)




static func _overtake(a: Soldier, b: Soldier, runs: TrenchRuns) -> bool:
	if a.trench_pass != null or b.trench_pass != null:
		return false
	if Engine.get_physics_frames() - int(_failed.get(_pair_key(a, b), - FAILED_TICKS)) < FAILED_TICKS:
		return false
	var f: = _frame(runs, _p2(a), _p2(b))
	if f.is_empty():
		return false
	a.file_ahead = null
	if float(f.width) > NARROW:
		return true
	var n: Vector2 = f.n
	_go_by(a, b, - n * _sign(float(f.lb) - float(f.la), float(f.lb), b), true)
	var tp: Pass = a.trench_pass
	if tp == null:
		return false
	tp.over = true
	if not TickCrew.phase or TickCrew.tally(&"TrenchPass.overtakes"):
		overtakes += 1
	return true




static func _meet_late(a: Soldier, b: Soldier) -> void :
	if not is_instance_valid(a) or not is_instance_valid(b) or a.trench_pass != null:
		return
	var runs: = _runs(a)
	if runs == null or not _free(a, runs) or not _free(b, runs):
		return
	_meet(a, b, runs)



static func _meet(a: Soldier, b: Soldier, runs: TrenchRuns) -> void :
	if Engine.get_physics_frames() - int(_failed.get(_pair_key(a, b), - FAILED_TICKS)) < FAILED_TICKS:
		return
	var tb: Pass = b.trench_pass
	var pa: = _p2(a)
	if tb != null and tb.role == Role.YIELD:


		for w in tb.waits:
			if is_instance_valid(w) and w != a and _coming(w, pa):
				if _can_yield(a):
					_yield_to(a, w, tb.side, runs)
				return
		_go_by(a, b, - tb.side, false)
		return
	if tb != null:

		if _can_yield(a):
			_yield_to(a, b, - tb.side, runs)
		return
	var f: = _frame(runs, pa, _p2(b))
	if f.is_empty() or float(f.width) > NARROW:
		return
	if _standing(b) and _clearance(a, _p2(b)) >= ROOM_FREE:
		return
	var n: Vector2 = f.n
	if _standing(b) and not _can_yield(b):


		_go_by(a, b, - n * _sign(float(f.lb) - float(f.la), float(f.lb), b), true)
		if not TickCrew.phase or TickCrew.tally(&"TrenchPass.met"):
			met += 1
		return
	var y: = _first_to_yield(a, b, float(f.la), float(f.lb))
	if y == null:
		return
	var other: = b if y == a else a
	var ly: float = f.la if y == a else f.lb
	var lo: float = f.lb if y == a else f.la
	var side: = n * _sign(ly - lo, ly, y)
	_yield_to(y, other, side, runs)
	_go_by(other, y, - side, false)
	if not TickCrew.phase or TickCrew.tally(&"TrenchPass.met"):
		met += 1





static func _sign(apart: float, own: float, s: Soldier) -> float:
	if absf(apart) > 0.1:
		return signf(apart)
	if absf(own) > 0.06:
		return signf(own)
	return 1.0 if (s.get_instance_id() >> 3) & 1 == 0 else -1.0



static func _first_to_yield(a: Soldier, b: Soldier, la: float, lb: float) -> Soldier:
	var ya: = _can_yield(a)
	var yb: = _can_yield(b)
	if not ya and not yb:
		return null
	if not ya:
		return b
	if not yb:
		return a

	var sa: = _standing(a)
	var sb: = _standing(b)
	if sa != sb:
		return a if sa else b

	var fa: = _file(a)
	var fb: = _file(b)
	if fa != fb:
		return a if fa < fb else b

	if absf(absf(la) - absf(lb)) > 0.08:
		return a if absf(la) > absf(lb) else b
	return a if a.get_instance_id() < b.get_instance_id() else b




static func _yield_to(y: Soldier, w: Soldier, side: Vector2, runs: TrenchRuns) -> void :
	var tp: Pass = y.trench_pass
	if tp != null and tp.role == Role.YIELD:
		if not tp.waits.has(w):
			tp.waits.append(w)
			tp.age = 0.0
		return
	tp = Pass.new()
	tp.role = Role.YIELD
	tp.side = side
	tp.waits.append(w)
	var p: = y.global_position
	var me: = Vector2(p.x, p.z)
	var v: = Vector2(y._planar_velocity.x, y._planar_velocity.z)
	var sp: = v.length()

	var stop: = me
	if sp > 0.05:
		var on: = me + v / sp * minf(sp * sp / (2.0 * HumanMotion.BRAKE), STOP_MAX)
		if runs.sdf(on.x, on.y) < -0.3 and _one_channel(runs, me, on):
			stop = on
	stop = _roomiest(runs, stop, side, _p2(w) - me)
	var at: = stop + side * maxf(_wall(runs, stop, side, 1.8) - WALL_OFF, 0.0)
	tp.spot = Vector3(at.x, p.y, at.y)
	y.trench_pass = tp
	if not TickCrew.phase or TickCrew.tally(&"TrenchPass.yields"):
		yields += 1
	if log_on:
		print("[pass] %s makes room for %s at (%.1f,%.1f)" % [y.name, w.name, at.x, at.y])



static func _go_by(s: Soldier, by: Soldier, side: Vector2, fixed: bool) -> void :
	if s.trench_pass != null:
		return
	var tp: = Pass.new()
	tp.role = Role.PASS
	tp.other = by
	tp.side = side
	tp.fixed = fixed
	tp.turns = _can_turn(s)
	var d: = _p2(by) - _p2(s)
	tp.travel = d.normalized() if d.length_squared() > 0.0001 else Vector2( - side.y, side.x)
	s.trench_pass = tp
	if not TickCrew.phase or TickCrew.tally(&"TrenchPass.passes"):
		passes += 1
	var ty: Pass = by.trench_pass
	if ty != null and ty.role == Role.YIELD and not ty.waits.has(s):
		ty.waits.append(s)
		ty.age = 0.0
	if log_on:
		print("[pass] %s goes by %s%s" % [s.name, by.name, " at his post" if fixed else ""])



static func _tick_yield(s: Soldier, tp: Pass, runs: TrenchRuns, delta: float) -> void :
	var me: = _p2(s)

	var ds: = Vector2(tp.spot.x - me.x, tp.spot.z - me.y).length()
	if ds > 0.05:
		if ds < tp.best - SPOT_GAIN:
			tp.best = ds
			tp.stall_t = 0.0
		else:
			tp.stall_t += delta
			if tp.stall_t > SPOT_T:
				tp.spot = Vector3(me.x, tp.spot.y, me.y)
	var first: Soldier = null
	for i in range(tp.waits.size() - 1, -1, -1):


		var w = tp.waits[i]
		if is_instance_valid(w) and _still_to_come(s, tp, w, me, runs, delta):
			first = w
		else:
			tp.waits.remove_at(i)
			tp.still.erase(w)
	if s.wall_back > 0.85:
		tp.backed_t += delta
	if tp.waits.is_empty() and (tp.backed_t >= HOLD_MIN or s.wall_back < 0.3):
		_end(s, "clear")
		return
	var out: = Vector3( - tp.side.x, 0.0, - tp.side.y)
	if first != null:
		var right: = out.cross(Vector3.UP)
		var to: = first.global_position - s.global_position
		tp.look = 1.0 if right.dot(to) >= 0.0 else -1.0
	if tp.gap_at.distance_squared_to(me) > 0.0004:
		tp.gap = _wall(runs, me, tp.side, 1.6)
		tp.gap_at = me
	s.set_wall_back(true, tp.look, tp.gap, out)






static func _still_to_come(s: Soldier, tp: Pass, w: Soldier, me: Vector2, 
		runs: TrenchRuns, delta: float) -> bool:
	if not is_instance_valid(w) or w.dead or w.downed or not _in_channel(w, runs):
		return false
	var d: = me - _p2(w)
	var dist: = d.length()
	if dist > LOOK + 1.0:
		return false
	var rec: Array = tp.still.get(w, [])
	if rec.is_empty():
		var u: = d / maxf(dist, 0.01)
		rec = [INF, 0.0, u.x, u.y]
	var along: = d.dot(Vector2(float(rec[2]), float(rec[3])))

	if along < - PAST:
		return false
	if along < float(rec[0]) - GAIN:
		rec[0] = along
		rec[1] = 0.0
	else:
		rec[1] = float(rec[1]) + delta
	tp.still[w] = rec

	var wp: Pass = w.trench_pass
	if wp != null and wp.role == Role.PASS and wp.other == s\
	and wp.short_t > 0.0 and wp.short_t < SHORT_MAX:
		return true
	return float(rec[1]) < STILL_T




static func _tick_pass(s: Soldier, tp: Pass, runs: TrenchRuns, delta: float) -> void :
	var o = tp.other
	if not is_instance_valid(o) or o.dead or o.downed or not _in_channel(o, runs):
		_end(s, "gone")
		return
	if tp.off_route:
		_end(s, "turned off")
		return
	var a: = (_p2(o) - _p2(s)).dot(tp.travel)
	if a < - THROUGH:
		_end(s, "through")
		return
	if a < tp.best - GAIN:
		tp.best = a
		tp.stall_t = 0.0
	elif not (tp.short_t > 0.0 and tp.short_t < SHORT_MAX):
		tp.stall_t += delta
		if tp.stall_t > STALL_T:
			_end(s, "stuck")
			return
	if s.path_index >= s.path.size()\
	and Vector2(s._planar_velocity.x, s._planar_velocity.z).length() < 0.2:
		_end(s, "arrived")
		return






static func steer(s: Soldier, want: Vector3, delta: float) -> Vector3:
	var t0: = Time.get_ticks_usec()
	var out: = _steer(s, want, delta)
	if not TickCrew.phase or TickCrew.tally(&"TrenchPass.pass_us", Time.get_ticks_usec() - t0):
		pass_us += Time.get_ticks_usec() - t0
	return out


static func _steer(s: Soldier, want: Vector3, delta: float) -> Vector3:
	var tp: Pass = s.trench_pass
	var runs: = _runs(s)
	if runs == null:
		return want
	var p: = s.global_position
	var me: = Vector2(p.x, p.z)
	if tp.role == Role.YIELD:
		var to: = Vector2(tp.spot.x - p.x, tp.spot.z - p.z)
		var d: = to.length()
		tp.cap = minf(STEP_TOP, d * STEP_GAIN)
		tp.muzzle = 1.0
		s.desired_facing = Vector3( - tp.side.x, 0.0, - tp.side.y)
		s._travel_face_frame = -1000000
		if d < 0.05:
			return Vector3.ZERO
		return Vector3(to.x / d, 0.0, to.y / d)
	var o = tp.other
	if not is_instance_valid(o):
		return want
	var nl: = _normal(runs, me, tp.side)
	var t: = Vector2( - nl.y, nl.x)
	if t.dot(tp.travel) < 0.0:
		t = - t
	tp.travel = t
	var rel: = Vector2(o.global_position.x - p.x, o.global_position.z - p.z)
	var a: = rel.dot(t)


	var wr: = Vector2(want.x, want.z)
	if a > SIDE_ON and wr.length_squared() > 0.01 and wr.normalized().dot(t) < 0.2:
		tp.off_route = true
		tp.cap = INF
		return want
	var lat: = 0.0
	if a > - PAST:
		lat = clampf((_wall(runs, me, nl, 1.6) - WALL_OFF) * LAT_GAIN, -0.9, 0.9)
	var ps: = OVER_SPEED if tp.over else PASS_SPEED
	if a > SQUEEZE:
		tp.cap = sqrt(ps * ps\
		+ 2.0 * HumanMotion.ARRIVE_DECEL * (a - SQUEEZE))
	elif a > - PAST:
		tp.cap = ps
		var oy: Pass = o.trench_pass
		if oy != null and oy.role == Role.YIELD and oy.waits.has(s) and a > 0.0\
		and absf(rel.dot(nl)) < CLEAR and o.wall_back < 0.6 and tp.short_t < SHORT_MAX:
			tp.cap = PASS_SPEED * clampf((a - SHORT) / 0.4, 0.0, 1.0)
			if a < SHORT + 0.15:
				tp.short_t += delta
	else:
		tp.cap = INF
	tp.muzzle = 0.0
	if tp.turns:
		var w: = 1.0 - smoothstep(SIDE_ON, SQUEEZE, absf(a))
		tp.muzzle = w
		if w > 0.0:
			var f: = t * (1.0 - w) - nl * w
			s.desired_facing = Vector3(f.x, 0.0, f.y).normalized()
			s._travel_face_frame = -1000000
	var dir: = t + nl * lat
	return Vector3(dir.x, 0.0, dir.y).normalized()





static func beside(s: Soldier, tgt: Vector3) -> bool:
	var tp: Pass = s.trench_pass
	if tp.role != Role.PASS:
		return false
	var d: = Vector2(tgt.x - s.global_position.x, tgt.z - s.global_position.z)
	return d.dot(tp.travel) < 0.25 and d.length() < 1.4


static func _end(s: Soldier, why: String) -> void :
	var tp: Pass = s.trench_pass
	s.trench_pass = null

	s._tp_scan = 0.0
	if tp != null and (why == "stuck" or why == "timeout"):
		var now: = Engine.get_physics_frames()
		if _failed.size() > 64:
			for k in _failed.keys():
				if now - int(_failed[k]) >= FAILED_TICKS:
					_failed.erase(k)


		for o in ([tp.other] if tp.role == Role.PASS else tp.waits):
			if is_instance_valid(o):
				_failed[_pair_key(s, o)] = now
	TickCrew.count(ends, why)
	if log_on and tp != null:
		print("[pass] %s %s: %s after %.2f s" % [s.name, 
			"made room" if tp.role == Role.YIELD else "went by", why, tp.age])





static func _free(s: Soldier, runs: TrenchRuns) -> bool:
	if s.dead or s.downed or s.net_puppet or s.below or s.carrier != null or s.in_melee\
	or s.surrendered or s.retired or s.blast_helpless() or s.is_prone() or s.crawling\
	or s.traversing_trench() or s.traversing_ladder() or s.vault_state != Soldier.Vault.NONE\
	or s.diving() or s.cover_entry_active() or s.keeping_station()\
	or s.ghost_at.x < INF or s._pull_to.x < INF\
	or Engine.get_physics_frames() - s.grenade_near_frame < GRENADE_TICKS:
		return false
	return _in_channel(s, runs)


static func _in_channel(s: Soldier, runs: TrenchRuns) -> bool:
	var p: = s.global_position
	return p.y < -0.5 and not s.below and runs.sdf(p.x, p.z) < -0.05



static func _can_yield(s: Soldier) -> bool:
	return _can_turn(s) and s.carried_crate == null and not _busy(s)



static func _can_turn(s: Soldier) -> bool:
	return s.drag_target == null and s.stretcher_role == Soldier.StretcherRole.NONE\
	and s.barrow == null and s.escort_touch == null and not s.carrying\
	and s.carry2 == null\
	and not s.being_dragged



static func _busy(s: Soldier) -> bool:
	if s.digging or s.salvaging or s.throwing or s.firing_rpg or s.seated\
	or s.crate_drill or s.mount_progress > 0.05:
		return true




	if s.on_gun != null or s.gun_act != 0:
		return true
	if s.path_index < s.path.size():
		return false
	if s.aiming:
		return true
	var b = s.brain
	return b != null and b.cp != null and int(b.state) in SoldierBrain.HOLD_STATES



static func _standing(s: Soldier) -> bool:
	return s.path_index >= s.path.size()\
	and Vector2(s._planar_velocity.x, s._planar_velocity.z).length() < SCAN_SPEED



static func _file(s: Soldier) -> int:
	var v: = Vector2(s._planar_velocity.x, s._planar_velocity.z)
	if v.length() < SCAN_SPEED or s.game == null:
		return 0
	var dir: = v.normalized()
	var me: = _p2(s)
	var n: = 0
	for o: Soldier in s.game.near(s.global_position, 3.2):
		if o == s or not is_instance_valid(o) or o.team != s.team or o.dead or o.downed:
			continue
		var d: = _p2(o) - me
		var behind: = - d.dot(dir)
		if behind < 0.3 or behind > 3.2 or absf(d.cross(dir)) > 1.0:
			continue
		if Vector2(o._planar_velocity.x, o._planar_velocity.z).dot(dir) > CLOSING:
			n += 1
	return n



static func _goes_past(s: Soldier, at: Vector2) -> bool:
	var p: = _p2(s)
	var d: = at - p
	var dist: = d.length()
	if dist < 0.01:
		return true
	var u: = d / dist
	for i in range(s.path_index, s.path.size()):
		var w: Vector3 = s.path[i]
		if (Vector2(w.x, w.z) - p).dot(u) > dist + ROUTE_PAST:
			return true
	return false




static func _clearance(s: Soldier, at: Vector2) -> float:
	var p: = _p2(s)
	var u: = (at - p).normalized()
	var reach: = (at - p).length() + 1.0
	var best: = INF
	var from: = p
	for i in range(s.path_index, s.path.size()):
		var w: Vector3 = s.path[i]
		var to: = Vector2(w.x, w.z)
		var seg: = to - from
		var l2: = seg.length_squared()
		var k: = clampf((at - from).dot(seg) / l2, 0.0, 1.0) if l2 > 1e-06 else 0.0
		best = minf(best, at.distance_to(from + seg * k))
		if (to - p).dot(u) > reach:
			break
		from = to
	return best



static func _coming(w: Soldier, at: Vector2) -> bool:
	var d: = at - _p2(w)
	var l: = d.length()
	return l > 0.05 and Vector2(w._planar_velocity.x, w._planar_velocity.z).dot(d / l) > CLOSING


static func _pair_key(a: Soldier, b: Soldier) -> String:
	var i: = a.get_instance_id()
	var j: = b.get_instance_id()
	return "%d:%d" % [mini(i, j), maxi(i, j)]


static func _p2(s: Soldier) -> Vector2:
	return Vector2(s.global_position.x, s.global_position.z)




static func _runs(s: Soldier) -> TrenchRuns:
	if s.game == null:
		return null
	var tr = s.game.get("trench")
	return tr.runs if tr != null else null



static func _one_channel(runs: TrenchRuns, a: Vector2, b: Vector2) -> bool:
	var n: = int(ceil(a.distance_to(b) / CHANNEL_STEP))
	for k in range(1, n):
		var m: = a.lerp(b, float(k) / float(n))
		if runs.sdf(m.x, m.y) > - CHANNEL_IN:
			return false
	return true





static func _frame(runs: TrenchRuns, pa: Vector2, pb: Vector2) -> Dictionary:
	var d: = pb - pa
	var l: = d.length()
	if l < 0.05:
		return {}
	var n: = Vector2( - d.y / l, d.x / l)
	var m: = (pa + pb) * 0.5
	var wp: = _wall(runs, m, n, 2.6)
	var wm: = _wall(runs, m, - n, 2.6)
	var c: = m + n * (wp - wm) * 0.5
	return {"n": n, "width": wp + wm, "la": (pa - c).dot(n), "lb": (pb - c).dot(n)}





static func _roomiest(runs: TrenchRuns, stop: Vector2, side: Vector2, toward: Vector2) -> Vector2:
	var along: = Vector2( - side.y, side.x)
	if along.dot(toward) < 0.0:
		along = - along
	var best: = stop
	var best_w: = _wall(runs, stop, side, 1.8) + _wall(runs, stop, - side, 1.8)
	var k: = - ROOM_BACK
	while k <= ROOM_ON + 0.001:
		if absf(k) > 0.01:
			var q: = stop + along * k
			if runs.sdf(q.x, q.y) < -0.3 and _one_channel(runs, stop, q):
				var wq: = _wall(runs, q, side, 1.8) + _wall(runs, q, - side, 1.8)
				if wq > best_w + 0.03:
					best_w = wq
					best = q
		k += ROOM_STEP
	return best



static func _wall(runs: TrenchRuns, p: Vector2, dir: Vector2, reach: float) -> float:
	var prev: = runs.sdf(p.x, p.y)
	if prev >= 0.0:
		return 0.0
	var t: = 0.0
	while t < reach:
		var q: = p + dir * (t + STEP)
		var v: = runs.sdf(q.x, q.y)
		if v >= 0.0:
			return t + STEP * ( - prev) / maxf(v - prev, 0.0001)
		prev = v
		t += STEP
	return reach




static func _normal(runs: TrenchRuns, me: Vector2, side: Vector2) -> Vector2:
	var g: = runs.normal_at(me.x, me.y)
	if g.length_squared() > 0.25 and g.dot(side) > 0.6:
		return g
	return side
