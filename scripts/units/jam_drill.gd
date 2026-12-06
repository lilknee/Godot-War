class_name JamDrill
extends RefCounted
















































enum State{NONE, STUCK, DOWN, DRILL}
enum Family{M4, AK}



enum Key{PASS, STOP, HIT}

enum Ev{SLAP, RACK, HOME}

static var enabled: = not UserArgs.args.has("--nojams")
static var test_every: = _flag_int("--jamtest", 12)
static var rate_mul: = _flag_float("--jamrate", 1.0)


static var jams: = 0
static var drills: = 0
static var cleared: = 0




static func count(s: Soldier, what: int) -> void :
	if s != null and s.crew_ticked and TickCrew.phase:
		TickCrew.note(count.bind(null, what))
		return
	if what == 0:
		if not TickCrew.phase or TickCrew.tally(&"JamDrill.jams"):
			jams += 1
	elif what == 1:
		if not TickCrew.phase or TickCrew.tally(&"JamDrill.drills"):
			drills += 1
	else:
		if not TickCrew.phase or TickCrew.tally(&"JamDrill.cleared"):
			cleared += 1






const CHANCE: = 1.0 / 500.0



const UNDER_FIRE_MS: = 2500
const UNDER_FIRE_SUPP: = 0.12



const DOWN_SETTLE: = 0.08
const DOWN_MAX: = 1.1



const MOVE_MAX: = 2.6

const BLIND_DOWN: = 0.15


const FADE_IN: = 0.1
const FADE_OUT: = 0.16


const TEMPO: = Vector2(0.92, 1.3)
const STUCK: = Vector2(0.18, 0.42)
const CANT: = Vector2(0.34, 0.6)
const CANT_RACK: = Vector2(0.08, 0.16)
const DIP: = Vector2(0.2, 0.38)
const YAW: = Vector2(0.3, 0.48)
const LOOK: = Vector2(0.65, 1.0)
const SLAP: = Vector2(0.016, 0.026)
const GLANCE: = Vector2(0.0, 0.14)
const TWICE: = 0.12




const INSPECT_POS: = Vector3(-0.04, -0.12, 0.21)


const AK_SEAT: = Vector3(0.0, 0.015, -0.05)






const M4_FLOOR: = Vector3(0.0, -0.178, 0.164)
const M4_GRAB: = Vector3(0.012, 0.118, -0.004)
const M4_TRAVEL: = 0.075

const M4_PORT: = Vector3(-0.016, 0.055, 0.09)



const AK_FLOOR: = Vector3(0.0, -0.14, 0.205)
const AK_MAG_AXIS: = Vector3(0.0, 0.86, -0.51)
const AK_GRAB: = Vector3(-0.026, 0.118, 0.186)
const AK_TRAVEL: = 0.115
const AK_PORT: = Vector3(-0.024, 0.072, 0.13)

const PALM: = 0.03


const SLAP_POLE: = Vector3(0.6, -1.0, -0.1)
const RACK_POLE: = Vector3(0.9, -0.3, -0.25)





class Deal:
	var fam: = Family.AK
	var n: = 0
	var stuck: = 0.3
	var length: = 1.3


	var kt: = PackedFloat32Array()
	var kp: = PackedVector3Array()
	var kk: = PackedInt32Array()


	var rt: = PackedFloat32Array()
	var rq: Array[Basis] = []
	var pt: = PackedFloat32Array()
	var pp: = PackedVector3Array()

	var seat: = INSPECT_POS
	var yaw: = 0.4
	var pitch: = 0.3
	var cant: = 0.45
	var cant_rack: = 0.1
	var rack_win: = Vector4.ZERO
	var hold_in: = 0.26
	var hold_out: = Vector2(1.0, 1.3)
	var look: = 1.0
	var look_in: = Vector2(0.03, 0.24)
	var look_out: = Vector2(1.0, 1.2)
	var port: = AK_PORT
	var mag_up: = Vector3.UP
	var slap_t: = 0.0
	var slap_amp: = 0.02



	var plate_i: = -1
	var grab_i: = -1


	var tap_keys: = PackedInt32Array()
	var rack_keys: = PackedInt32Array()
	var tap_win: = Vector4.ZERO
	var reach_win: = Vector4.ZERO
	var pulls: = PackedVector2Array()
	var homes: = PackedFloat32Array()

	var ev_t: = PackedFloat32Array()
	var ev_k: = PackedInt32Array()




class Sample:
	var hold: = 0.0
	var yaw: = 0.0
	var pitch: = 0.0
	var cant: = 0.0
	var seat: = Vector3.ZERO


	var jolt: = Vector3.ZERO
	var jolt_turn: = Vector2.ZERO
	var look: = 0.0
	var port: = Vector3.ZERO


	var tap: = 0.0
	var rack: = 0.0
	var tap_pts: = PackedVector3Array()
	var rack_pts: = PackedVector3Array()
	var wrist: = Vector3.ZERO
	var turn: = Basis.IDENTITY
	var pole: = Vector3.ZERO




static func _flag_int(flag: String, plain: int) -> int:
	for a in UserArgs.args:
		if a == flag:
			return plain
		if a.begins_with(flag + "="):
			return maxi(a.get_slice("=", 1).to_int(), 1)
	return 0


static func _flag_float(flag: String, plain: float) -> float:
	for a in UserArgs.args:
		if a.begins_with(flag + "="):
			return maxf(a.get_slice("=", 1).to_float(), 0.0)
	return plain








static func rolls(s: Soldier) -> bool:
	if not enabled or s.cls == null or s.cls.has_bipod or s.net_puppet:
		return false
	var p: = 1.0 / float(test_every) if test_every > 0\
	else CHANCE * s.jam_rate * rate_mul


	return float(absi(hash(s.jam_seed() + s._rounds_out * 1000003 + s.jam_n * 7919))\
	%100003) / 100003.0 < p




static func family_of(f: int) -> int:
	return Family.M4 if Faction.RIFLE_SIDE[clampi(f, 0, Faction.RIFLE_SIDE.size() - 1)]\
	== "blue" else Family.AK


static func _u(seed: int, n: int, k: int) -> float:
	return float(absi(hash([seed, n, k])) % 100003) / 100003.0





static func tick(s: Soldier, delta: float) -> void :
	if s.jam_state == State.NONE or s.dead or s.downed:
		return
	var d: Deal = s.jam_deal()
	match s.jam_state:
		State.STUCK:
			s.jam_t += delta
			if s.jam_t < d.stuck:
				return
			if s.jam_down:
				s.jam_state = State.DOWN
				s.jam_t = 0.0
			elif may_drill(s):
				s.jam_state = State.DRILL
				s.jam_t = 0.0
				count(s, 1)
		State.DOWN:
			s.jam_t += delta
			if (settled(s) or s.jam_t >= DOWN_MAX) and may_drill(s):
				s.jam_state = State.DRILL
				s.jam_t = 0.0
				count(s, 1)
		State.DRILL:
			if not may_drill(s):


				s.jam_state = State.STUCK
				s.jam_t = d.stuck
				return
			var t0: = s.jam_t
			s.jam_t += delta
			for i in d.ev_t.size():
				if d.ev_t[i] > t0 and d.ev_t[i] <= s.jam_t:
					s._jam_event(d.ev_k[i])
			if s.jam_t >= d.length:
				s.jam_state = State.NONE
				s.jam_t = 0.0
				s.jam_down = false
				count(s, 2)




static func may_drill(s: Soldier) -> bool:
	if s.in_melee or s.surrendered or s.throwing or s.firing_rpg or s.reloading\
	or s.digging or s.salvaging or s.mortar_loading or s.crate_drill\
	or s.glassing or s.seated or s.drag_target != null or s.heal_target != null\
	or s.carried_crate != null or s.stretcher != null or s.revive_due\
	or s.drown_t >= 0.0 or s.blast_state != Soldier.Blast.NONE\
	or s.vault_state != Soldier.Vault.NONE or s.dive_clip != null\
	or s.cover_entry_active() or s.traversing_trench() or s.traversing_ladder()\
	or s.signalling() or s.blind_blend > BLIND_DOWN:
		return false


	if s.get("aiding") == true:
		return false
	if s.prone != null and s.prone.active() and not s.prone.settled():
		return false
	return s._planar_velocity.length_squared() < MOVE_MAX * MOVE_MAX



static func settled(s: Soldier) -> bool:
	return absf(s.crouch_amount - s.crouch_target) < DOWN_SETTLE\
	and absf(s.lean_amount - s.lean_target) < 0.1





static func deal(seed: int, n: int, fam: int) -> Deal:
	var d: = Deal.new()
	d.fam = fam
	d.n = n
	var k: = lerpf(TEMPO.x, TEMPO.y, _u(seed, n, 1))
	d.stuck = lerpf(STUCK.x, STUCK.y, _u(seed, n, 2))
	d.cant = lerpf(CANT.x, CANT.y, _u(seed, n, 3))
	d.cant_rack = lerpf(CANT_RACK.x, CANT_RACK.y, _u(seed, n, 4))
	d.pitch = lerpf(DIP.x, DIP.y, _u(seed, n, 5))
	d.yaw = lerpf(YAW.x, YAW.y, _u(seed, n, 6))
	d.look = lerpf(LOOK.x, LOOK.y, _u(seed, n, 7))
	d.slap_amp = lerpf(SLAP.x, SLAP.y, _u(seed, n, 8)) / Soldier.MODEL_SCALE
	var glance: = lerpf(GLANCE.x, GLANCE.y, _u(seed, n, 9))
	var twice: = _u(seed, n, 10) < TWICE
	d.seat = INSPECT_POS + Vector3(lerpf(-0.015, 0.015, _u(seed, n, 11)), 
		lerpf(-0.012, 0.012, _u(seed, n, 12)), lerpf(-0.015, 0.015, _u(seed, n, 13)))
	var arc: = lerpf(0.0, 0.03, _u(seed, n, 14))

	var m4: = fam == Family.M4
	if not m4:
		d.seat += AK_SEAT
	var up: Vector3 = Vector3.UP if m4 else AK_MAG_AXIS
	d.mag_up = up
	d.port = M4_PORT if m4 else AK_PORT
	var plate: Vector3 = (M4_FLOOR if m4 else AK_FLOOR) - up * PALM
	var grab: Vector3 = M4_GRAB if m4 else AK_GRAB
	var back: = grab + Vector3(0.0, 0.0, - (M4_TRAVEL if m4 else AK_TRAVEL))



	var slap_f: = _frame(up, Vector3.BACK)
	var rack_f: = _frame(Vector3.DOWN, Vector3.LEFT)

	var t: = 0.0
	_key(d, t, Vector3.ZERO, Key.STOP, slap_f)
	t += 0.15 * k
	_key(d, t, Vector3(0.035, -0.05, 0.24), Key.PASS, slap_f)
	t += 0.1 * k
	var t_wind: = t
	_key(d, t, plate - up * 0.065 + Vector3(0.012, 0.0, 0.0), Key.PASS, slap_f)
	d.tap_keys.append(d.kt.size() - 1)
	t += 0.07 * k
	_key(d, t, plate, Key.HIT, slap_f)
	d.plate_i = d.kt.size() - 1
	d.tap_keys.append(d.plate_i)
	d.slap_t = t
	_ev(d, t, Ev.SLAP)
	var t_slap: = t
	t += 0.1 * k
	var t_off: = t
	_key(d, t, plate - up * 0.035 + Vector3(0.025, 0.0, -0.02), Key.PASS, slap_f)
	d.tap_keys.append(d.kt.size() - 1)
	t += 0.14 * k + glance
	var t_top: = t
	_key(d, t, Vector3(0.035, 0.15 + arc, 0.04 if m4 else 0.1), Key.PASS, rack_f)
	t += 0.09 * k
	var t_grab: = t
	_key(d, t, grab, Key.STOP, rack_f)
	d.grab_i = d.kt.size() - 1
	d.rack_keys.append(d.grab_i)
	var t_go: = t
	for r in (2 if twice else 1):
		t += 0.05 * k
		_key(d, t, grab, Key.STOP, rack_f)
		var t0: = t
		t += 0.085 * k
		_key(d, t, back, Key.HIT, rack_f)
		if r == 0:
			d.rack_keys.append(d.kt.size() - 1)
		d.pulls.append(Vector2(t0, t))
		_ev(d, t, Ev.RACK)
		t += 0.035 * k
		_key(d, t, back, Key.STOP, rack_f)
		var home: = t + 0.012
		d.homes.append(home)
		_ev(d, home, Ev.HOME)


		t += 0.08 * k
		_key(d, t, back + Vector3(0.03, 0.05, 0.0), Key.PASS, rack_f)
		t_go = t
		if r == 0 and twice:
			t += 0.13 * k
			_key(d, t, grab, Key.STOP, rack_f)
	t += 0.2 * k
	_key(d, t, Vector3(0.04, 0.0, 0.18), Key.PASS, slap_f)
	t += 0.11 * k
	var t_home: = t
	_key(d, t, Vector3.ZERO, Key.STOP, slap_f)
	d.length = t + 0.1 * k


	_turn(d, 0.0, Basis())
	_turn(d, t_wind - 0.04 * k, slap_f * SoldierPose.FIST_REST_L)
	_turn(d, t_slap + 0.04 * k, slap_f * SoldierPose.FIST_REST_L)
	_turn(d, t_grab, rack_f * SoldierPose.FIST_REST_L)
	_turn(d, t_go, rack_f * SoldierPose.FIST_REST_L)
	_turn(d, t_home, Basis())
	_pole(d, 0.0, Vector3.ZERO)
	_pole(d, t_wind, SLAP_POLE)
	_pole(d, t_off, SLAP_POLE)
	_pole(d, t_top, RACK_POLE)
	_pole(d, t_go, RACK_POLE)
	_pole(d, t_home, Vector3.ZERO)



	d.hold_in = 0.26 * k
	d.hold_out = Vector2(t_go + 0.04 * k, d.length)
	d.look_in = Vector2(0.03 * k, 0.24 * k)
	d.look_out = Vector2(t_go, t_home)
	d.rack_win = Vector4(t_top, t_grab, t_go, t_go + 0.12 * k)
	d.tap_win = Vector4(0.1 * k, t_wind, t_slap + 0.04 * k, t_top)
	d.reach_win = Vector4(t_top - 0.06 * k, t_grab, t_go, t_go + 0.1 * k)
	return d




static func _frame(p: Vector3, l: Vector3) -> Basis:
	var pn: = p.normalized()
	var ln: = (l - pn * l.dot(pn)).normalized()
	return Basis(ln, pn, pn.cross(ln))




static func _key(d: Deal, t: float, c: Vector3, kind: int, f: Basis) -> void :
	d.kt.append(t)
	d.kp.append(c / Soldier.MODEL_SCALE - f * SoldierPose.FIST)
	d.kk.append(kind)


static func _turn(d: Deal, t: float, q: Basis) -> void :
	d.rt.append(t)
	d.rq.append(q)


static func _pole(d: Deal, t: float, p: Vector3) -> void :
	d.pt.append(t)
	d.pp.append(p)


static func _ev(d: Deal, t: float, kind: int) -> void :
	d.ev_t.append(t)
	d.ev_k.append(kind)





static func body(d: Deal, t: float, o: Sample) -> void :
	o.hold = _smoother(clampf(t / maxf(d.hold_in, 0.01), 0.0, 1.0))\
	* (1.0 - _smoother(_span(t, d.hold_out.x, d.hold_out.y)))
	o.yaw = d.yaw
	o.pitch = d.pitch
	o.seat = d.seat
	o.cant = d.cant + d.cant_rack * smoothstep(d.rack_win.x, d.rack_win.y, t)\
	* (1.0 - smoothstep(d.rack_win.z, d.rack_win.w, t))
	o.look = d.look * smoothstep(d.look_in.x, d.look_in.y, t)\
	* (1.0 - smoothstep(d.look_out.x, d.look_out.y, t))
	o.port = d.port / Soldier.MODEL_SCALE
	o.tap = _env(t, d.tap_win)
	o.rack = _env(t, d.reach_win)
	if o.tap_pts.size() != d.tap_keys.size():
		o.tap_pts.resize(d.tap_keys.size())
	for i in d.tap_keys.size():
		o.tap_pts[i] = d.kp[d.tap_keys[i]]
	if o.rack_pts.size() != d.rack_keys.size():
		o.rack_pts.resize(d.rack_keys.size())
	for i in d.rack_keys.size():
		o.rack_pts[i] = d.kp[d.rack_keys[i]]



	var jolt: = Vector3.ZERO
	var turn: = Vector2.ZERO
	var s: = t - d.slap_t
	if s >= 0.0:
		var r: = _kick(s, 0.045)
		jolt += d.mag_up * (d.slap_amp * r)
		turn.x -= 0.03 * r
		turn.y += 0.02 * r
	for p in d.pulls:
		if t >= p.x and t <= p.y + 0.12:
			jolt.z += 0.006 / Soldier.MODEL_SCALE\
			* sin(PI * clampf((t - p.x) / (p.y - p.x + 0.12), 0.0, 1.0))
	for h in d.homes:
		var u: = t - h
		if u >= 0.0:
			var r2: = _kick(u, 0.035)
			jolt.z += 0.005 / Soldier.MODEL_SCALE * r2
			turn.x += 0.018 * r2
	o.jolt = jolt
	o.jolt_turn = turn






static func hand(d: Deal, t: float, grip: Vector3, grip_turn: Basis, 
		grip_pole: Vector3, o: Sample) -> void :
	var last: = d.kt.size() - 1
	if last < 1:
		o.wrist = grip
		o.turn = grip_turn
		o.pole = grip_pole
		return
	var i: = 0
	while i < last - 1 and t >= d.kt[i + 1]:
		i += 1
	var t0: float = d.kt[i]
	var t1: float = d.kt[i + 1]
	var h: = maxf(t1 - t0, 0.001)
	var sp: = clampf((t - t0) / h, 0.0, 1.0)
	var p0: = grip if i == 0 else d.kp[i]
	var p1: = grip if i + 1 == last else d.kp[i + 1]
	var m0: = _tan_out(d, i, grip)
	var m1: = _tan_in(d, i + 1, grip)
	var s2: = sp * sp
	var s3: = s2 * sp
	o.wrist = p0 * (2.0 * s3 - 3.0 * s2 + 1.0) + m0 * (h * (s3 - 2.0 * s2 + sp))\
	+ p1 * (-2.0 * s3 + 3.0 * s2) + m1 * (h * (s3 - s2))

	var j: = 0
	var rl: = d.rt.size() - 1
	while j < rl - 1 and t >= d.rt[j + 1]:
		j += 1
	var qa: Basis = grip_turn if j == 0 else d.rq[j]
	var qb: Basis = grip_turn if j + 1 == rl else d.rq[j + 1]
	var ru: = smoothstep(d.rt[j], d.rt[j + 1], t)
	o.turn = qa.slerp(qb, ru)
	var q: = 0
	var pl: = d.pt.size() - 1
	while q < pl - 1 and t >= d.pt[q + 1]:
		q += 1
	var pa: = grip_pole if q == 0 else d.pp[q]
	var pb: = grip_pole if q + 1 == pl else d.pp[q + 1]
	o.pole = pa.lerp(pb, smoothstep(d.pt[q], d.pt[q + 1], t))


static func _kp(d: Deal, i: int, grip: Vector3) -> Vector3:
	return grip if i == 0 or i == d.kp.size() - 1 else d.kp[i]




static func _tan_out(d: Deal, i: int, grip: Vector3) -> Vector3:
	if d.kk[i] != Key.PASS:
		return Vector3.ZERO
	return _auto(d, i, grip)




static func _tan_in(d: Deal, i: int, grip: Vector3) -> Vector3:
	match d.kk[i]:
		Key.STOP:
			return Vector3.ZERO
		Key.HIT:
			return (_kp(d, i, grip) - _kp(d, i - 1, grip))\
			* (2.0 / maxf(d.kt[i] - d.kt[i - 1], 0.001))
	return _auto(d, i, grip)


static func _auto(d: Deal, i: int, grip: Vector3) -> Vector3:
	if i <= 0 or i >= d.kp.size() - 1:
		return Vector3.ZERO
	return (_kp(d, i + 1, grip) - _kp(d, i - 1, grip))\
	/ maxf(d.kt[i + 1] - d.kt[i - 1], 0.001)




static func _kick(u: float, tau: float) -> float:
	var x: = u / tau
	return x * exp(1.0 - x) if x < 12.0 else 0.0



static func _env(t: float, w: Vector4) -> float:
	if w.y <= w.x:
		return 0.0
	return _smoother(_span(t, w.x, w.y)) * (1.0 - _smoother(_span(t, w.z, w.w)))


static func _smoother(x: float) -> float:
	return x * x * x * (x * (x * 6.0 - 15.0) + 10.0)


static func _span(t: float, a: float, b: float) -> float:
	return clampf((t - a) / maxf(b - a, 0.001), 0.0, 1.0)
