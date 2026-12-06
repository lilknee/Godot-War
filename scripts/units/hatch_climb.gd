class_name HatchClimb
extends RefCounted





























































static var on: = not UserArgs.args.has("--oldhatchclimb")


static var passages: = 0
static var puppet_ticks: = 0

enum Stage{NONE, TURN, OPEN, MOUNT, RUNGS, OFF, ON, PEEK, MANTLE, SHUT, TOSS, BACK}



const F_OPEN: = 1
const F_SHUT: = 2
const F_BREACH: = 4



const T_OPEN: = 1.0

const TURN_MIN: = 0.4
const TURN_MAX: = 1.2



const LIP_OUT: = 1.4
const LIP_IN: = 1.5


const LIP_DROP: = 1.08


const T_TOSS: = 0.95
const TOSS_AT: = 0.52



const BACK_STEP: = 0.9
const BACK_M: = 1.7
const T_BACK: = Grenade.FUSE - (T_TOSS - TOSS_AT) + 0.45
const T_OFF: = 0.35
const T_ON: = 0.35



const PEEK_LEAD: = 0.32
const PEEK_LOOK: = 0.75

const T_SHUT: = 1.2



const RIM_PAST: = 0.6
const MOUNT_BEHIND: = 0.3
const LEAN_M: = 0.6


const CREST_PAST: = 0.1

const PEEK_EYES: = 1.38




const SHUT_ASK: = 1.25
const CLAIM_GAP: = 0.7


const WAIT_APART: = 1.0
const WAIT_OFF_HOLE: = 1.9
const WAIT_BREACH: = 2.7

const LID_CRACK: = deg_to_rad(30.0)


const HANDLE_R: = 1.14
const HINGE_BACK: = 1.12
const HINGE_UP: = 0.13



static func drop() -> float:
	return LIP_DROP







static func lip_phase(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	if x < 0.25:
		return x / 0.25 * 0.42
	if x < 0.76:
		return 0.42 + (x - 0.25) / 0.51 * 0.3
	return 0.72 + (x - 0.76) / 0.24 * 0.28







static func lip_point(mount: Vector3, crest: Vector3, rim: Vector3, toward: Vector3, u: float) -> Vector3:
	var deck: = rim.y
	var near: = crest - toward * 0.18
	var over: = crest + toward * 0.16
	var p: Vector3
	if u < 0.42:
		p = mount.lerp(near, u / 0.42)
		p.y = mount.y
	elif u < 0.72:
		var q: = (u - 0.42) / 0.3
		p = near.lerp(over, q)
		p.y = lerpf(mount.y, deck + 0.18, _smooth(q))
	else:
		var q2: = (u - 0.72) / 0.28
		p = over.lerp(rim, q2)
		p.y = lerpf(deck + 0.18, deck, q2)
	return p



static func is_on(s: Soldier) -> bool:
	return s.ladder != Soldier.Ladder.NONE and not s.ladder_line.is_empty()\
	and int(s.ladder_line.get("k", 0)) == 1


static func flags_of(line: Dictionary) -> int:
	return int(line.get("f", 0))






static func plan(up: bool, line: Dictionary) -> PackedFloat32Array:
	var f: = flags_of(line)
	var deck: = float(line.get("rim", 0.0))
	var floor_y: float = (line.get("at", Vector3.ZERO) as Vector3).y
	var top: = maxf(deck - drop() - floor_y, 0.1)
	var out: = PackedFloat32Array()
	var t: = 0.0
	if not up:
		t += clampf(float(line.get("a", TURN_MIN)), TURN_MIN, TURN_MAX)
		out.append(t)
		t += T_OPEN if (f & F_OPEN) != 0 else 0.0
		out.append(t)
		if (f & F_BREACH) != 0:

			t += T_TOSS
			out.append(t)
			t += T_BACK
			out.append(t)
			out.append(t)
			return out
		t += LIP_IN
		out.append(t)
		t += top / Soldier.LADDER_RATE
		out.append(t)
		t += T_OFF
		out.append(t)
		return out
	t += T_ON
	out.append(t)
	var peek: = clampf(deck - PEEK_EYES - floor_y, 0.0, top)
	if (f & F_OPEN) != 0:
		t += peek / Soldier.LADDER_RATE
		out.append(t)
		t += PEEK_LOOK
		out.append(t)
		t += (top - peek) / Soldier.LADDER_RATE
		out.append(t)
	else:
		t += top / Soldier.LADDER_RATE
		out.append(t)
		out.append(t)
		out.append(t)
	t += LIP_OUT
	out.append(t)
	t += T_SHUT if (f & F_SHUT) != 0 else 0.0
	out.append(t)
	return out


static func duration(up: bool, line: Dictionary) -> float:
	var p: = plan(up, line)
	return p[p.size() - 1]


static func _smooth(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)




static func handle_at(line: Dictionary, a: float) -> Vector3:
	var at: Vector3 = line.get("at", Vector3.ZERO)
	var toward: Vector3 = line.get("toward", Vector3.FORWARD)
	var deck: = float(line.get("rim", 0.0))
	var hinge: = Vector3(at.x, deck + HINGE_UP, at.z) - toward * HINGE_BACK
	return hinge + toward * (cos(a) * HANDLE_R) + Vector3.UP * (sin(a) * HANDLE_R)





static func _lid_open_curve(t: float) -> float:
	var full: = TunnelEntrance.LID_OPEN
	var up: = deg_to_rad(58.0)
	if t < 0.3:
		return 0.0
	if t < 0.72:
		return up * _smooth((t - 0.3) / 0.42)
	if t < 1.2:
		var q: = (t - 0.72) / 0.48
		return lerpf(up, full, q * q)
	if t < 1.4:
		return full - deg_to_rad(5.0) * sin((t - 1.2) / 0.2 * PI)
	return full



static func _lid_fling_curve(t: float) -> float:
	var full: = TunnelEntrance.LID_OPEN
	var over: = deg_to_rad(96.0)
	if t < 0.26:
		return lerpf(LID_CRACK, over, _smooth(t / 0.26))
	if t < 0.54:
		var q: = (t - 0.26) / 0.28
		return lerpf(over, full, q * q)
	if t < 0.72:
		return full - deg_to_rad(5.0) * sin((t - 0.54) / 0.18 * PI)
	return full



static func _lid_shut_curve(t: float) -> float:
	var full: = TunnelEntrance.LID_OPEN
	var over: = deg_to_rad(84.0)
	if t <= 0.0:
		return full
	if t < 0.5:
		return lerpf(full, over, _smooth(t / 0.5))
	if t < 0.78:
		var q: = (t - 0.5) / 0.28
		return lerpf(over, 0.0, q * q)
	if t < 0.9:
		return deg_to_rad(2.5) * sin((t - 0.78) / 0.12 * PI)
	return 0.0



const LID_OPEN_LEN: = 1.4
const LID_FLING_LEN: = 0.72
const LID_SHUT_LEN: = 0.9





static func lid_of(s: Soldier) -> float:
	if not is_on(s) or s.ladder == Soldier.Ladder.WAIT:
		return -1.0
	var line: = s.ladder_line
	var f: = flags_of(line)
	if f == 0:
		return -1.0
	var up: = s.ladder == Soldier.Ladder.UP
	var p: = plan(up, line)
	var t: = s._lad_t
	if not up:
		if (f & F_OPEN) != 0:
			var to: = t - p[0]
			if to >= 0.0 and to < LID_OPEN_LEN:
				return _lid_open_curve(to)
		if (f & F_SHUT) != 0 and line.has("c"):
			var ts: = t - float(line.c)
			if ts >= 0.0 and ts < LID_SHUT_LEN:
				return _lid_shut_curve(ts)
		return -1.0
	if (f & F_OPEN) != 0:
		var tp: = t - p[1]
		if tp >= - PEEK_LEAD and tp < PEEK_LOOK:
			return LID_CRACK * _smooth((tp + PEEK_LEAD) / PEEK_LEAD)
		var tf: = t - p[2]
		if tf >= 0.0 and tf < LID_FLING_LEN:
			return _lid_fling_curve(tf)
	if (f & F_SHUT) != 0:
		var tc: = t - p[4] - 0.3
		if tc >= 0.0 and tc < LID_SHUT_LEN:
			return _lid_shut_curve(tc)
	return -1.0











static func sample(up: bool, line: Dictionary, from: Vector3, t: float) -> Dictionary:
	var p: = plan(up, line)
	var f: = flags_of(line)
	var at: Vector3 = line.get("at", Vector3.ZERO)
	var toward: Vector3 = line.get("toward", Vector3.FORWARD)
	var deck: = float(line.get("rim", 0.0))
	var floor_y: = at.y
	var rung_xz: = Vector3(at.x, 0.0, at.z)
	var rim: = rung_xz + toward * RIM_PAST
	rim.y = deck
	var mount: = rung_xz - toward * MOUNT_BEHIND
	mount.y = deck - drop()
	var foot: = rung_xz - toward * TunnelEntrance.LADDER_STAND
	foot.y = floor_y
	var crest: = rung_xz + toward * CREST_PAST
	crest.y = deck + TunnelEntrance.FRAME_H
	var out: = {"stage": Stage.NONE, "u": 0.0, "pos": from, "face": toward, "rung": 0.0, 
		"lad": 0.0, "lip": 0.0, "lip_u": 0.0, "crest": crest, "crouch": 0.0, "reach": 0.0, 
		"reach_at": Vector3.ZERO, "reach_arm": 1, "look": 0.0, "done": false}
	if not up:
		if t < p[0]:


			var u: = t / maxf(p[0], 0.01)
			out.stage = Stage.TURN
			out.u = u
			out.pos = from.lerp(rim, _smooth(u))
			var facing_in: = (f & (F_OPEN | F_BREACH)) != 0
			out.face = ( - toward) if facing_in else (toward if u > 0.35 else _flat(rim - from, toward))
			if facing_in:
				out.crouch = _smooth((u - 0.6) / 0.4)
			return out
		if t < p[1]:

			var to: = t - p[0]
			var u1: = to / T_OPEN
			out.stage = Stage.OPEN
			out.u = u1
			out.pos = rim
			var breach: = (f & F_BREACH) != 0
			out.face = ( - toward) if (u1 < 0.74 or breach) else toward
			out.crouch = 1.0 if breach else 1.0 - _smooth((to - 0.62) / 0.3)
			var a: = _lid_open_curve(to)
			out.reach = _smooth(to / 0.24) * (1.0 - _smooth((to - 0.66) / 0.16))
			out.reach_at = handle_at(line, a)
			out.reach_arm = 1
			return out
		if (f & F_BREACH) != 0:
			if t < p[2]:


				var tt: = t - p[1]
				out.stage = Stage.TOSS
				out.u = tt / T_TOSS
				out.pos = rim
				out.face = - toward
				out.crouch = 1.0
				var hold: = rim - toward * 0.72 + Vector3.UP * 0.62
				var chest: = rim + Vector3.UP * 0.8 - toward * 0.25
				var k: = _smooth(tt / 0.3) * (1.0 - _smooth((tt - TOSS_AT - 0.1) / 0.22))
				out.reach = _smooth(tt / 0.16) * (1.0 - _smooth((tt - 0.72) / 0.2))
				out.reach_at = chest.lerp(hold, k)
				out.reach_arm = 1
				return out

			var tb: = t - p[2]
			var ub: = clampf(tb / BACK_STEP, 0.0, 1.0)
			out.stage = Stage.BACK
			out.u = clampf(tb / T_BACK, 0.0, 1.0)
			out.pos = rim.lerp(rim + toward * BACK_M, _smooth(ub))
			out.face = ( - toward) if ub < 0.2 else toward

			out.crouch = (1.0 - 0.55 * sin(ub * PI)) * (1.0 - _smooth((tb - T_BACK + 0.35) / 0.35))
			out.done = t >= p[3]
			return out
		if t < p[2]:


			var u2: = (t - p[1]) / maxf(p[2] - p[1], 0.01)
			var lu: = lip_phase(1.0 - u2)
			out.stage = Stage.MOUNT
			out.u = u2
			var q: = lip_point(mount, crest, rim, toward, lu)
			out.pos = q
			out.lip_u = lu
			out.lip = _smooth(u2 / 0.1) * (1.0 - _smooth((u2 - 0.88) / 0.12))
			out.lad = 1.0
			out.rung = (q.y - floor_y) / 0.3
			return out
		if t < p[3]:

			var tr: = t - p[2]
			var y: = maxf(mount.y - tr * Soldier.LADDER_RATE, floor_y)
			var lean: = _smooth((mount.y - y) / LEAN_M)
			var q2: = mount.lerp(foot, lean)
			q2.y = y
			out.stage = Stage.RUNGS
			out.u = tr / maxf(p[3] - p[2], 0.01)
			out.pos = q2
			out.lad = 1.0
			out.rung = (y - floor_y) / 0.3
			out.look = - deg_to_rad(18.0)
			if (f & F_SHUT) != 0 and line.has("c"):
				var ts: = t - float(line.c)
				if ts >= 0.0 and ts < LID_SHUT_LEN:
					var a2: = _lid_shut_curve(ts)
					out.reach = _smooth(ts / 0.12) * (1.0 - _smooth((ts - 0.6) / 0.2))

					out.reach_at = handle_at(line, a2) if a2 < deg_to_rad(70.0)\
					else Vector3(q2.x, deck + 0.3, q2.z) - toward * 0.25
					out.reach_arm = 1
					out.look = deg_to_rad(20.0) * (1.0 - _smooth((ts - 0.5) / 0.3))
			return out
		var u4: = clampf((t - p[3]) / T_OFF, 0.0, 1.0)
		out.stage = Stage.OFF
		out.u = u4
		out.pos = foot.lerp(foot - toward * 0.35, u4)
		out.lad = 1.0 - _smooth(u4)
		out.done = t >= p[4]
		return out

	if t < p[0]:
		var u5: = t / T_ON
		out.stage = Stage.ON
		out.u = u5
		out.pos = from.lerp(foot, u5)
		out.lad = _smooth(u5)
		return out
	if t < p[3]:


		var peek_y: = minf(floor_y + (p[1] - p[0]) * Soldier.LADDER_RATE, mount.y)
		var y2: float
		if t < p[1]:
			y2 = floor_y + (t - p[0]) * Soldier.LADDER_RATE
			out.stage = Stage.RUNGS
		elif t < p[2]:
			y2 = peek_y
			out.stage = Stage.PEEK
		else:
			y2 = peek_y + (t - p[2]) * Soldier.LADDER_RATE
			out.stage = Stage.RUNGS
		y2 = minf(y2, mount.y)
		var lean2: = _smooth((mount.y - y2) / LEAN_M)
		var q3: = mount.lerp(foot, lean2)
		q3.y = y2
		out.u = (t - p[0]) / maxf(p[3] - p[0], 0.01)
		out.pos = q3
		out.lad = 1.0
		out.rung = (y2 - floor_y) / 0.3
		out.look = deg_to_rad(16.0)
		if (f & F_OPEN) != 0:
			var tp: = t - p[1]
			var tf: = t - p[2]
			if tp >= - PEEK_LEAD - 0.2 and tf < 0.34:


				var a3: = LID_CRACK * _smooth((tp + PEEK_LEAD) / PEEK_LEAD) if tf < 0.0 else _lid_fling_curve(tf)
				out.reach = _smooth((tp + PEEK_LEAD + 0.2) / 0.2) * (1.0 - _smooth((tf - 0.16) / 0.18))
				out.reach_at = handle_at(line, a3) - Vector3.UP * 0.06
				out.reach_arm = 0
				out.look = deg_to_rad(6.0)
		return out
	if t < p[4]:

		var u6: = (t - p[3]) / maxf(p[4] - p[3], 0.01)
		out.stage = Stage.MANTLE
		out.u = u6
		var lu6: = lip_phase(u6)
		var q4: = lip_point(mount, crest, rim, toward, lu6)
		out.pos = q4
		out.lip_u = lu6
		out.lip = _smooth(u6 / 0.1) * (1.0 - _smooth((u6 - 0.9) / 0.1))
		out.lad = 1.0 - _smooth((u6 - 0.1) / 0.15)
		out.rung = (q4.y - floor_y) / 0.3
		out.done = (f & F_SHUT) == 0 and t >= p[4]
		return out

	var ts2: = t - p[4]
	var u7: = clampf(ts2 / T_SHUT, 0.0, 1.0)
	out.stage = Stage.SHUT
	out.u = u7
	out.pos = rim
	out.face = - toward
	out.crouch = _smooth(ts2 / 0.25) * (1.0 - _smooth((ts2 - 0.95) / 0.25))
	var a4: = _lid_shut_curve(ts2 - 0.3)
	out.reach = _smooth((ts2 - 0.1) / 0.2) * (1.0 - _smooth((ts2 - 0.95) / 0.2))


	out.reach_at = handle_at(line, a4) if a4 < deg_to_rad(60.0)\
	else rim - toward * 0.45 + Vector3.UP * (0.55 + 0.12 * sin(ts2 * 14.0))
	out.reach_arm = 1
	out.done = t >= p[5]
	return out


static func _flat(v: Vector3, fallback: Vector3) -> Vector3:
	v.y = 0.0
	return v.normalized() if v.length_squared() > 0.0004 else fallback




static func begin(s: Soldier, e: TunnelEntrance, breach: = false) -> void :
	var line: Dictionary = e.ladder_line()
	var flags: = 0
	if e.lid_wants_opening(s):
		flags |= F_OPEN
	if breach:
		flags |= F_BREACH
		e.breach_at(8.0)
	line["k"] = 1
	line["f"] = flags
	if not s._lad_up:
		var rim: Vector3 = (line.at as Vector3) + (line.toward as Vector3) * RIM_PAST
		var d: = Vector2(rim.x - s.global_position.x, rim.z - s.global_position.z).length()
		line["a"] = clampf(d / Soldier.WALK_SPEED, TURN_MIN, TURN_MAX)
	s.ladder_line = line
	s.ladder = Soldier.Ladder.UP if s._lad_up else Soldier.Ladder.DOWN
	s._lad_from = s.global_position
	s._lad_t = 0.0
	s._lad_dur = duration(s._lad_up, line)
	s._hatch_shut_asked = false
	s._hatch_tossed = false
	s._hatch_mask = TunnelNet.LAYER if s.below else 1
	passages += 1
	if (flags & F_OPEN) != 0:
		e.lid_taken_by(s)




static func advance(s: Soldier, e: TunnelEntrance, delta: float) -> bool:
	if s.ladder == Soldier.Ladder.WAIT:
		if e == null or not is_instance_valid(e) or not e.built or e.fallen:
			s._end_ladder()
			return false
		if s._rungs_free(e) and e.claim_ladder(s):
			begin(s, e)
		else:



			var push: = Vector3.ZERO
			if s.game != null:
				for o in s.game.near(s.global_position, 1.3):
					if o == null or o == s or not is_instance_valid(o) or o.dead or o.below != s.below:
						continue
					var d: Vector3 = s.global_position - o.global_position
					d.y = 0.0
					var l: = d.length()
					if l < WAIT_APART:
						push += (d / l if l > 0.02 else Vector3(sin(float(s.get_instance_id())), 0.0, 
							cos(float(s.get_instance_id())))) * (WAIT_APART - l)
			if not s._lad_up:
				var hd: Vector3 = s.global_position - e.global_position
				hd.y = 0.0
				var keep: float = WAIT_BREACH if e.breach_live() else WAIT_OFF_HOLE
				if hd.length() < keep and hd.length() > 0.02:
					push += hd.normalized() * (keep - hd.length())
			s.velocity.x = clampf(push.x * 5.0, -1.8, 1.8)
			s.velocity.z = clampf(push.z * 5.0, -1.8, 1.8)
			if not s.is_on_floor():
				s.velocity.y -= 18.0 * delta
			s.move_and_slide()
			s.ladder_phase = 0.0
			s.desired_facing = _flat(e.global_position - s.global_position, s._lad_dir)
			return true
	var line: = s.ladder_line
	var up: = s.ladder == Soldier.Ladder.UP


	var ahead_y: = s._ladder_ahead_y()
	if ahead_y != INF:
		var gap: float = (s.global_position.y - ahead_y) if not up else (ahead_y - s.global_position.y)
		if gap < TunnelEntrance.LADDER_GAP:
			delta = 0.0
	s._lad_t = minf(s._lad_t + delta, s._lad_dur)
	var m: = sample(up, line, s._lad_from, s._lad_t)

	if int(m.stage) == Stage.TOSS and not s._hatch_tossed and float(m.u) * T_TOSS >= TOSS_AT:
		s._hatch_tossed = true
		s.hatch_toss(e, m.reach_at)



	if not s._hatch_shut_asked and s.team == e.team:
		var deck: = float(line.rim)
		var ask: = false
		if not up:
			ask = int(m.stage) == Stage.RUNGS and s.global_position.y < deck - SHUT_ASK
		else:
			ask = int(m.stage) == Stage.MANTLE and float(m.u) > 0.97
		if ask:
			s._hatch_shut_asked = true
			if e.last_through(s):
				line["f"] = flags_of(line) | F_SHUT
				if not up:
					line["c"] = s._lad_t
				s.ladder_line = line.duplicate()
				s._lad_dur = duration(up, s.ladder_line)
				e.lid_taken_by(s)
				m = sample(up, s.ladder_line, s._lad_from, s._lad_t)



	var st: = int(m.stage)
	if delta > 0.0 and (st == Stage.TURN or st == Stage.BACK or st == Stage.OFF or st == Stage.ON):
		var v: Vector3 = ((m.pos as Vector3) - s.global_position) / delta
		v.y = 0.0
		s._planar_velocity = v.limit_length(Soldier.RUN_SPEED)
	s.global_position = m.pos
	s.desired_facing = m.face
	s.ladder_phase = float(m.rung)
	s.crouch_target = float(m.crouch)
	sync_layers(s)
	if s._lad_t < s._lad_dur and not bool(m.done):
		return true
	s._end_ladder()
	return true









static func sync_layers(s: Soldier) -> void :
	if not is_on(s):
		return
	if Net.puppet():
		puppet_ticks += 1
	var deck: = float(s.ladder_line.get("rim", 0.0))
	var want: int = 1
	if s.global_position.y < deck - TunnelEntrance.TRUNK:
		want = 1 | TunnelNet.LAYER
	if want == s._hatch_mask:
		return
	s._hatch_mask = want
	Soldier._apply_layer(s, want)
	if s.carried_crate != null and is_instance_valid(s.carried_crate):
		Soldier._apply_layer(s.carried_crate, want)
