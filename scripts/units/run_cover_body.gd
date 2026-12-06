class_name RunCoverBody
extends RefCounted


































const RT: = preload("res://scripts/units/run_cover_take.gd")
const CROUCH_TAKE: = preload("res://scripts/units/crouch_take.gd")

enum Act{NONE, RUN_IN, HOLD, TURN, LEAVE}



const FADE_IN: = 0.24
const ROW_FADE: = 0.3

const OUT_K: = 11.0
const LEAVE_TEMPO: = 0.45


const RATE: = Vector2(0.88, 1.1)


const ENTRY: = Vector2(0.0, 0.54)

const MATCH_SPAN: = 0.07

const ENTRY_TURN: = 0.7

const ENTRY_REACH: = 0.55

const CLAMP_SOFT: = 0.1

const MOMENTUM_T: = 0.12

const PELVIS_OUT: = 0.3

const HOLD_FOR: = Vector2(1.25, 2.7)
const HOLD_SCARED: = 0.35


const TURN_CUT: = 0.96
static var turn_cut: = _dial("--rc-cut", TURN_CUT)



static func _dial(name: String, fallback: float) -> float:
	for a in UserArgs.args:
		if a.begins_with(name + "="):
			return float(a.get_slice("=", 1))
	return fallback

const MAX_ROT: = 0.52





const HAND_BACK: = 0.5
static var handback_turn_row: = UserArgs.args.has("--rc-handback=turn")
static var handback_way: = int(_dial("--rc-turn", 1.0))

const SNAP_WAIT: = 0.25

const MAX_SPEED: = 6.5


const APPROACH: = 9.0
const START_AHEAD: = 0.9

const STRAY: = 0.3
const STRAY_T: = 0.25

const LEVEL_GAP: = 0.35
static var level_on: = not UserArgs.args.has("--oldruncoverlevel")

var body: Soldier = null
var act: = Act.NONE
var row: RT.Row = null
var phase: = 0.0
var rate: = 1.0

var w: = 0.0

var draw_off: = Vector3.ZERO

var yaw: = 0.0



var normal: = Vector3.FORWARD
var right_v: = Vector3.LEFT

var wall_n: = Vector3.FORWARD
var turn_off: = 0.0
var face_at: = Vector3.ZERO
var line_out: = 0.66
var end_at: = Vector3.ZERO
var slot: = Vector3.ZERO


var armed: = false
var planned: = false
var start: = Vector3.INF
var p_plan: = 0.0

var why: = ""

var handed_back: = false

var p0: = 0.0
var warp: = Vector3.ZERO
var warp_yaw: = 0.0
var cap_lag: = Vector3.ZERO
var _mom_v: = Vector3.ZERO
var _t: = 0.0
var _fade: = 0.0
var _fade_len: = FADE_IN
var _fade_from: = 0.0
var _wv: = 0.0
var _leave_off: = Vector3.ZERO
var _leave_w: = 1.0
var _ease_w0: = 0.0
var _ease_t: = 0.0
var _hold_t: = 0.0
var _hold_for: = 1.25

var _slot_row: Array = [null, null]
var _slot_p: = [0.0, 0.0]
var _ab: = 0.0
var _ab_to: = 0.0
var _ab_v: = 0.0
var _front: = 0

var _spliced: = false
var _node: Array = [null, null]
var _clip: Array = [&"", &""]
var _w_set: = -1.0
var _ab_set: = -1.0

static var stats: = {"spliced": 0, "begun": 0, "handed_back": 0, "left_early": 0}

static var log_on: = UserArgs.args.has("--rclog")


func _init(b: Soldier) -> void :
	body = b


func active() -> bool:
	return act != Act.NONE



func has_him() -> bool:
	return act == Act.RUN_IN or act == Act.HOLD or act == Act.TURN


func drawn_w() -> float:
	return maxf(w, _ease_w0 * (1.0 - smoothstep(0.0, LEAVE_TEMPO, _ease_t)))



static func yaw_of(d: Vector3) -> float:
	return atan2( - d.x, - d.z)




static func takes(point: CoverPoint) -> bool:
	return point != null and point.kind == CoverPoint.Kind.LOW and RT.ready()







func frame(n: Vector3, at: Vector3, out: float, rot: = 0.0) -> bool:
	var flat: = Vector3(n.x, 0.0, n.z)
	if flat.length_squared() < 1e-06:
		return false
	wall_n = flat.normalized()
	normal = wall_n.rotated(Vector3.UP, rot)
	right_v = normal.cross(Vector3.UP)
	turn_off = rot
	slot = at
	line_out = out
	face_at = at - wall_n * out
	end_at = face_at + wall_n * minf(PELVIS_OUT, out)
	end_at.y = at.y
	return true



func anchored(r: RT.Row, p: float) -> Vector3:
	var s: = Soldier.MODEL_SCALE
	var k: = r.pos_at(p)
	return end_at + (normal * k.y + right_v * k.x) * s



func take_yaw(r: RT.Row, p: float) -> float:
	return yaw_of(normal) + r.turn_at(p)



func _take_velocity(p: float) -> Vector3:
	var r: = RT.row("in")
	var dp: = 0.01
	var a: = anchored(r, clampf(p - dp, 0.0, 1.0))
	var b: = anchored(r, clampf(p + dp, 0.0, 1.0))
	var v: = (b - a) / (2.0 * dp * r.length / maxf(rate, 0.01))
	v.y = 0.0
	return v




func phase_for_speed(speed: float) -> float:
	var r: = RT.row("in")
	var best: = ENTRY.x
	var best_d: = INF
	var n: = 64
	for k in n + 1:
		var p: = lerpf(ENTRY.x, ENTRY.y, float(k) / float(n))
		var v: = r.speed_at(p) * Soldier.MODEL_SCALE
		if v < 0.5:
			continue
		var pace: = clampf(speed / v, RATE.x, RATE.y)
		var d: = absf(v * pace - speed)
		if d < best_d - 0.02:
			best_d = d
			best = p
	return best




func plan_entry(pos: Vector3, speed: float) -> Dictionary:
	var r: = RT.row("in")
	var p: = phase_for_speed(speed)
	var at: = anchored(r, p)

	var ahead: = anchored(r, minf(p + 0.04, 1.0)) - at
	ahead.y = 0.0
	var come: = at - pos
	come.y = 0.0
	var off: = 0.0
	if ahead.length() > 0.02 and come.length() > 0.25:
		off = absf(ahead.normalized().signed_angle_to(come.normalized(), Vector3.UP))
	return {"phase": p, "at": at, "off": off}


func _arc_progress(p: float) -> float:
	var r: = RT.row("in")
	var a0: = r.arc_at(p0)
	var a1: = r.arc_at(1.0)
	if a1 - a0 < 0.005:
		return clampf((p - p0) / maxf(1.0 - p0, 0.01), 0.0, 1.0)
	return clampf((r.arc_at(p) - a0) / (a1 - a0), 0.0, 1.0)


func _turn_progress(p: float) -> float:
	var r: = RT.row("in")
	var a0: = r.turn_arc_at(p0)
	var a1: = r.turn_arc_at(1.0)
	if a1 - a0 < 0.01:
		return clampf((p - p0) / maxf(1.0 - p0, 0.01), 0.0, 1.0)
	return clampf((r.turn_arc_at(p) - a0) / (a1 - a0), 0.0, 1.0)


func _momentum() -> Vector3:
	return _mom_v * (MOMENTUM_T * (1.0 - exp( - _t / MOMENTUM_T)))




func pelvis_now() -> Vector3:
	if row == null:
		return body.global_position
	if row.key == "in":
		return anchored(row, phase) + (warp + _momentum()) * (1.0 - _arc_progress(phase))
	return anchored(row, phase)


func yaw_now() -> float:
	if row == null:
		return body.rotation.y
	if row.key == "in":
		return take_yaw(row, phase) + warp_yaw * (1.0 - _turn_progress(phase))
	return take_yaw(row, phase)



func capsule_for(drawn: Vector3) -> Vector3:
	var inside: = line_out - (drawn - face_at).dot(wall_n)
	var k: = CLAMP_SOFT
	var push: = k * log(1.0 + exp(clampf(inside / k, -30.0, 30.0)))
	return drawn + wall_n * push


func capsule_now() -> Vector3:
	var c: = capsule_for(pelvis_now())
	if row != null and row.key == "in":
		c += cap_lag * (1.0 - _arc_progress(phase))
	return c





func arm(point: CoverPoint) -> void :
	armed = takes(point)
	planned = false
	start = Vector3.INF
	why = "" if armed else "not a low slot"
	if log_on and armed:
		print("[runcover] %s armed: a low slot %.1f m off" % [body.name, body._flat_distance(body.global_position, point.position)])


func disarm() -> void :
	armed = false
	planned = false
	start = Vector3.INF






func plan(point: CoverPoint, pos: Vector3, speed: float) -> bool:



	if level_on and absf(pos.y - point.position.y) > LEVEL_GAP:
		why = "not on its level"
		return false



	if level_on and CROUCH_TAKE.enabled and pos.y < - TrenchNet.DEPTH * 0.45:
		why = "on a trench's floor (the crouch set's)"
		return false
	if not frame(point.normal, point.position, CoverSystem.STANDOFF):
		why = "no frame"
		return false
	var r: = RT.row("in")
	var p: = phase_for_speed(maxf(speed, 2.2))


	for i in 2:
		var line: = end_at - anchored(r, p)
		line.y = 0.0
		var come: = end_at - pos
		come.y = 0.0
		if line.length() < 0.2 or come.length() < 0.2:
			break
		var ang: = line.normalized().signed_angle_to(come.normalized(), Vector3.UP)
		frame(point.normal, point.position, CoverSystem.STANDOFF, clampf(turn_off + ang, - MAX_ROT, MAX_ROT))
	var at: = Vector3.INF
	while p <= ENTRY.y + 0.0001:
		var a: = anchored(r, p)
		var to_start: = a - pos
		var to_slot: = point.position - pos
		to_start.y = 0.0
		to_slot.y = 0.0
		if to_start.dot(to_slot) > 0.0 and to_start.length() >= START_AHEAD and to_start.length() < to_slot.length():
			at = a
			break
		p += 0.02
	if at == Vector3.INF:
		why = "no run-up"
		return false

	var ahead: = anchored(r, minf(p + 0.04, 1.0)) - at
	ahead.y = 0.0
	var come: = at - pos
	come.y = 0.0
	if ahead.length() > 0.02 and come.length() > 0.25\
	and absf(ahead.normalized().signed_angle_to(come.normalized(), Vector3.UP)) > ENTRY_TURN:
		why = "the way he comes in"
		return false
	at.y = point.position.y
	if not body._wall_lane(pos, at, 0.0) or not body._wall_lane(at, point.position, 0.3):
		why = "no room"
		return false
	start = at
	p_plan = p
	planned = true
	why = "planned"
	return true





func begin(feat: PackedVector3Array, drawn: Vector3, capsule: Vector3, body_yaw: float, vel: Vector3) -> void :
	var r: = RT.row("in")
	var p: = p_plan
	if not feat.is_empty():
		var m: Array = r.best_phase(feat, maxf(ENTRY.x, p_plan - MATCH_SPAN), minf(ENTRY.y + MATCH_SPAN, p_plan + MATCH_SPAN))
		p = float(m[0])
	p0 = p
	phase = p
	row = r
	var take_v: = r.speed_at(p) * Soldier.MODEL_SCALE
	rate = clampf(Vector2(vel.x, vel.z).length() / take_v if take_v > 0.5 else 1.0, RATE.x, RATE.y)
	_t = 0.0
	var a: = anchored(r, p)
	warp = Vector3(drawn.x - a.x, 0.0, drawn.z - a.z)
	cap_lag = Vector3(capsule.x - drawn.x, 0.0, capsule.z - drawn.z)
	warp_yaw = wrapf(body_yaw - take_yaw(r, p), - PI, PI)
	var tv: = _take_velocity(p)
	_mom_v = Vector3(vel.x - tv.x, 0.0, vel.z - tv.z)
	act = Act.RUN_IN
	handed_back = false
	_hold_t = 0.0
	_snap_wait = 0.0
	_slot_row = [r, null]
	_slot_p = [p, 0.0]
	_front = 0
	_ab = 0.0
	_ab_to = 0.0
	_ab_v = 0.0
	_fade = 0.0
	_fade_len = FADE_IN
	_fade_from = w
	_wv = 0.0
	_ease_w0 = 0.0
	draw_off = Vector3.ZERO
	yaw = yaw_now()
	armed = false
	planned = false
	TickCrew.stat(stats, "begun")
	if log_on:
		print("[runcover] %s began at the take's %.2f s, rate %.2f, left over %.2f m / %+.0f deg, kneel %+.0f deg off square"
			%[body.name, r.src_of(p), rate, warp.length(), rad_to_deg(warp_yaw), rad_to_deg(turn_off)])



func _next_row(r: RT.Row, p: float) -> void :
	row = r
	phase = p
	_front = 1 - _front
	_slot_row[_front] = r
	_slot_p[_front] = p
	_ab_to = float(_front)


func _advance_fade(delta: float) -> void :
	_fade += delta
	var u: = clampf(_fade / maxf(_fade_len, 0.01), 0.0, 1.0)
	w = lerpf(_fade_from, 1.0, u * u * (3.0 - 2.0 * u))




func tick(delta: float, scared: float) -> bool:
	_ease_t += delta
	_t += delta
	if act == Act.RUN_IN or act == Act.HOLD or act == Act.TURN:
		_advance_fade(delta)

	var k: = 4.6 / ROW_FADE
	_ab_v += (k * k * (_ab_to - _ab) - 2.0 * k * _ab_v) * delta
	_ab = clampf(_ab + _ab_v * delta, 0.0, 1.0)

	match act:
		Act.RUN_IN:
			phase = minf(phase + delta * rate / row.length, 1.0)
			_slot_p[_front] = phase
			if phase >= 1.0:
				act = Act.HOLD
				_hold_for = HOLD_FOR.y if scared >= HOLD_SCARED else HOLD_FOR.x
				_hold_t = 0.0
				_snap_wait = 0.0

				row = RT.row("hold")
				phase = 0.0
				_slot_row[_front] = row
				_slot_p[_front] = 0.0
		Act.HOLD:
			_hold_t += delta
			if scared >= HOLD_SCARED:
				_hold_for = maxf(_hold_for, minf(_hold_t + 0.5, HOLD_FOR.y))
			phase = fposmod(phase + delta / row.length, 1.0)
			_slot_p[_front] = phase
			if _hold_t >= _hold_for:
				if handback_turn_row:
					act = Act.TURN
					_next_row(RT.row("turn"), 0.0)
				else:

					var pose: SoldierPose = body._pose
					if pose != null:
						pose.keep_snapshot_fresh()
					_snap_wait += delta
					if pose != null and pose.snap_fresh():
						_hand_back_turning(pose)
						return false
					if _snap_wait > SNAP_WAIT:

						begin_leave()
						handed_back = true
						TickCrew.stat(stats, "handed_back")
						return false
		Act.TURN:
			phase = minf(phase + delta / row.length, 1.0)
			_slot_p[_front] = phase
			if phase >= turn_cut:
				begin_leave()
				handed_back = true
				TickCrew.stat(stats, "handed_back")
				return false
		Act.LEAVE:
			_tick_leave(delta)
			return false
		_:
			return false
	yaw = yaw_now()
	return true



func begin_leave() -> void :
	if act == Act.NONE or act == Act.LEAVE:
		return
	if act != Act.TURN:
		TickCrew.stat(stats, "left_early")
	_ease_w0 = drawn_w()
	_ease_t = 0.0
	act = Act.LEAVE
	_leave_off = draw_off
	_leave_w = maxf(w, 0.001)
	_wv = 0.0



func _tick_leave(delta: float) -> void :
	_wv += (OUT_K * OUT_K * (0.0 - w) - 2.0 * OUT_K * _wv) * delta
	w = clampf(w + _wv * delta, 0.0, 1.0)
	var dw: = drawn_w()
	draw_off = _leave_off * (dw / _ease_w0 if _ease_w0 > 0.0 else w / _leave_w)
	if dw <= 0.002:
		cut()



func tick_after(delta: float) -> void :
	if act == Act.LEAVE:
		_ease_t += delta
		_tick_leave(delta)



func drop() -> void :
	begin_leave()
	_wv = - OUT_K * 2.0 * w
	_ease_w0 = 0.0



func cut() -> void :
	act = Act.NONE
	w = 0.0
	draw_off = Vector3.ZERO
	_wv = 0.0
	_ease_w0 = 0.0
	row = null






func push() -> void :
	var dw: = drawn_w() if act != Act.NONE else 0.0
	if dw <= 0.0 and not _spliced:
		return
	if not _spliced and not _splice():
		return
	var tree: = body._tree
	for i in 2:
		var r: RT.Row = _slot_row[i]
		if r == null:
			continue
		if _clip[i] != r.clip:
			(_node[i] as AnimationNodeAnimation).animation = StringName("robot/" + String(r.clip))
			_clip[i] = r.clip
		var p: float = _slot_p[i]
		var t: = (fposmod(p, 1.0) if r.loop else clampf(p, 0.0, 1.0)) * r.length
		tree.set(StringName("parameters/tcseek%d/seek_request" % i), t)
	if absf(_ab - _ab_set) > 0.001:
		_ab_set = _ab
		tree.set(&"parameters/tcab/blend_amount", _ab)
	if absf(dw - _w_set) > 0.001 or (dw == 0.0 and _w_set != 0.0):
		_w_set = dw
		tree.set(&"parameters/tcmix/blend_amount", dw)



	if act == Act.NONE and dw <= 0.0:
		_unsplice()




const ACT_SPLICE: = preload("res://scripts/units/act_splice.gd")






func _splice() -> bool:
	var tree: = body._tree
	if tree == null:
		return false
	var root: = tree.tree_root as AnimationNodeBlendTree
	if root == null:
		return false
	if root.has_node(&"tcmix"):
		for i in 2:
			_node[i] = root.get_node(StringName("tcact%d" % i))
			_clip[i] = &""
		_spliced = _node[0] != null and _node[1] != null
		return _spliced

	if not root.has_node(&"dmix"):
		return false
	var first: = RT.row("in")
	if first == null:
		return false
	for i in 2:
		var a: = AnimationNodeAnimation.new()
		a.animation = StringName("robot/" + String(first.clip))
		var hold: = AnimationNodeTimeScale.new()
		var seek: = AnimationNodeTimeSeek.new()
		seek.explicit_elapse = false
		root.add_node(StringName("tcact%d" % i), a)
		root.add_node(StringName("tchold%d" % i), hold)
		root.add_node(StringName("tcseek%d" % i), seek)
		root.connect_node(StringName("tchold%d" % i), 0, StringName("tcact%d" % i))
		root.connect_node(StringName("tcseek%d" % i), 0, StringName("tchold%d" % i))
		_node[i] = a
		_clip[i] = first.clip
	root.add_node(&"tcab", AnimationNodeBlend2.new())
	root.connect_node(&"tcab", 0, &"tcseek0")
	root.connect_node(&"tcab", 1, &"tcseek1")
	root.add_node(&"tcmix", AnimationNodeBlend2.new())
	root.connect_node(&"tcmix", 1, &"tcab")

	if not ACT_SPLICE.insert(root, &"tcmix", ACT_SPLICE.two_slots("tc", &"tcmix")):
		return false
	tree.set(&"parameters/tchold0/scale", 0.0)
	tree.set(&"parameters/tchold1/scale", 0.0)
	tree.set(&"parameters/tcab/blend_amount", 0.0)
	tree.set(&"parameters/tcmix/blend_amount", 0.0)
	_w_set = 0.0
	_ab_set = 0.0
	_spliced = true
	TickCrew.stat(stats, "spliced")
	return true









var loco0: = Vector2.ZERO


var _feat: = PackedVector3Array()
var _stray_t: = 0.0
var _snap_wait: = 0.0
var _handed_msec: = -100000





func approach(delta: float) -> bool:
	var s: = body
	var point: = s.cover_entry_point
	if point == null:
		return false
	if s.reloading or s.throwing or s.firing_rpg or s.salvaging or s.digging or s.mortar_loading\
	or s.crate_drill or s.carrier != null:
		return false
	var speed: = Vector2(s._planar_velocity.x, s._planar_velocity.z).length()
	if not planned:



		if s.path_index >= s.path.size() or _route_left(s) > APPROACH\
		or s._flat_distance(s.path[s.path.size() - 1], point.position) > 0.3:
			return false


		if s.crew_ticked and TickCrew.phase:
			s._entry_due = true
			return false
		if not plan(point, s.global_position, speed):
			armed = false
			if log_on:
				print("[runcover] %s refused: %s (%.1f m out at %.1f m/s)" % [s.name, why, 
					s._flat_distance(s.global_position, point.position), speed])
			return false
	if s.crew_ticked and TickCrew.phase:
		s._entry_due = true
		return false

	if level_on and (s.traversing_trench() or absf(s.global_position.y - point.position.y) > LEVEL_GAP):
		armed = false
		planned = false
		why = "not on its level"
		return false
	_route()

	var past: = (s.global_position - start).dot(point.position - start) > 0.0\
	and s._flat_distance(s.global_position, start) < 1.5
	if s._flat_distance(s.global_position, start) <= ENTRY_REACH or past:
		return _begin_on(delta)

	if s.path_index >= s.path.size():
		armed = false
		planned = false
		why = "stopped short"
	return false



static func _route_left(s: Soldier) -> float:
	var left: = 0.0
	var at: = s.global_position
	for i in range(s.path_index, s.path.size()):
		left += s._flat_distance(at, s.path[i])
		at = s.path[i]
	return left




func _route() -> void :
	var s: = body
	var n: = s.path.size()
	if n == 0 or s.path_index >= n or s.cover_entry_point == null:
		return
	if s._flat_distance(s.path[n - 1], s.cover_entry_point.position) > 0.3:
		return

	if n >= 2 and s._flat_distance(s.path[n - 2], start) < 0.05:
		return
	var slot_at: = s.path[n - 1]
	var straight: = PackedVector3Array()
	straight.append(start)
	straight.append(slot_at)
	s.path = straight
	s.path_index = 0



func _begin_on(delta: float) -> bool:
	var s: = body
	var vel: = Vector3(s._planar_velocity.x, 0.0, s._planar_velocity.z)
	begin(_feat, s._drawn_pelvis(), s.global_position, s.rotation.y, vel)
	loco0 = s._last_loco
	_stray_t = 0.0
	s.cover_entry = Soldier.CoverEntry.TAKE
	s._cover_entry_t = 0.0
	s._cover_entry_phase = 0.0


	var to_slot: = PackedVector3Array()
	to_slot.append(s.cover_entry_point.position)
	s.path = to_slot
	s.path_index = 0
	s.stop_aiming()
	s.blind_fire = false
	s.bracing = false
	s.brace_at = Vector3.INF
	s.mounting_weapon = false
	s.lean_target = 0.0


	s.crouch_target = 1.0
	s.style_blend = 0.0
	return advance(delta)




func advance(delta: float) -> bool:
	var s: = body
	if s.dead or s.downed or s.blast_state != Soldier.Blast.NONE:
		s.cancel_cover_entry()
		return false
	var going: = tick(delta, s.suppression)

	if not going and handed_back and act == Act.NONE:
		_finish()
		return true
	var want: = capsule_now()
	var to: = want - s.global_position
	to.y = 0.0
	var v: = to / maxf(delta, 0.0001)
	if v.length() > MAX_SPEED:
		v = v.normalized() * MAX_SPEED
	s._planar_velocity = v
	s.velocity.x = v.x
	s.velocity.z = v.z
	s.velocity.y = -1.0 if s.is_on_floor() else s.velocity.y - 18.0 * delta
	s.move_and_slide()
	s.rotation.y = yaw
	s.desired_facing = - s.global_transform.basis.z
	s._yaw_rate = 0.0
	var drawn: = pelvis_now()
	draw_off = Vector3(drawn.x - s.global_position.x, 0.0, drawn.z - s.global_position.z)
	if not going:
		if handed_back:
			_finish()
		return true

	if act == Act.RUN_IN and s._flat_distance(want, s.global_position) > STRAY:
		_stray_t += delta
		if _stray_t > STRAY_T:
			why = "held up"
			s.cancel_cover_entry()
			return false
	else:
		_stray_t = 0.0
	return true




func _finish() -> void :
	var s: = body
	var point: = s.cover_entry_point
	if log_on:
		print("[runcover] %s handed back at his slot (stats %s)" % [s.name, str(stats)])
	s.cover_entry = Soldier.CoverEntry.NONE
	s.cover_entry_point = null
	s._cover_entry_selected = false
	s._cover_entry_runup = 0.0
	s._cover_entry_last_pos = Vector3.INF
	s.path.clear()
	s.path_index = 0
	s._planar_velocity = Vector3.ZERO
	s.velocity.x = 0.0
	s.velocity.z = 0.0
	s._foot_acc = 0.0
	if point != null:
		s.cover_entry_finished.emit(point)



func push_soldier() -> void :
	var s: = body
	if armed and planned and s._skel != null:
		_feat = _drawn_features(s._skel)
	push()
	var dw: = drawn_w() if act != Act.NONE else 0.0
	if s._pose != null:
		s._pose.run_cover_w = dw
		s._pose.run_cover_target = s.global_position + draw_off if dw > 0.0 else Vector3.INF




static func _drawn_features(skel: Skeleton3D) -> PackedVector3Array:
	var hips: = skel.find_bone("Hips")
	if hips < 0:
		return PackedVector3Array()
	var hp: = skel.get_bone_global_pose(hips)
	var unturn: = Basis(Vector3.UP, - FluidTake.twist_y(hp.basis.orthonormalized()))
	var out: = PackedVector3Array()
	out.resize(FluidTake.FEATURE_BONES.size() + 1)
	for j in FluidTake.FEATURE_BONES.size():
		var b: = skel.find_bone(FluidTake.FEATURE_BONES[j])
		out[j] = Vector3.ZERO if b < 0 else unturn * (skel.get_bone_global_pose(b).origin - hp.origin)
	out[out.size() - 1] = Vector3(0.0, hp.origin.y, 0.0)
	return out





func _hand_back_turning(pose: SoldierPose) -> void :
	var s: = body
	s.rotation.y = yaw_of( - wall_n)
	s.desired_facing = - wall_n
	yaw = s.rotation.y



	s._kneel_yaw = s.rotation.y
	s._kneel_moving = false
	s._kneel_still_t = maxf(s._kneel_still_t, Soldier.KNEEL_SETTLE)
	s._kneel_lin = 1.0
	pose.start_snapshot_fade(HAND_BACK, true, true, false, SoldierPose.SNAP_SMOOTH, false, handback_way)
	act = Act.NONE
	w = 0.0
	_ease_w0 = 0.0
	_wv = 0.0
	draw_off = Vector3.ZERO
	row = null
	handed_back = true
	_handed_msec = SimClock.ms()
	TickCrew.stat(stats, "handed_back")




func handed_back_recently() -> bool:


	return SimClock.ms() - _handed_msec < 1500 and body._pose != null and body._pose.snapshot_fading()



func _unsplice() -> void :
	if not _spliced:
		return
	_spliced = false
	_node = [null, null]
	_clip = [&"", &""]
	_w_set = -1.0
	_ab_set = -1.0
	var tree: = body._tree
	if tree == null:
		return
	var root: = tree.tree_root as AnimationNodeBlendTree
	if root == null or not root.has_node(&"tcmix"):
		return

	ACT_SPLICE.remove(root, &"tcmix", ACT_SPLICE.two_slots("tc", &"tcmix"))
