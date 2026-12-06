class_name RopeLine
extends Node3D



























const ROPE_TAKE: = preload("res://scripts/units/rope_take.gd")
const ROPE_BODY: = preload("res://scripts/units/rope_body.gd")
const ROPE_RESCUE: = preload("res://scripts/ai/rope_rescue.gd")
const SHADER: = preload("res://shaders/rescue_rope.gdshader")


const WIDTH: = 0.042
const N_MAIN: = 44
const N_LINK: = 5
const N_DROP: = 6
const N_HAND: = 6
const RELAX: = 8
const G: = 9.81
const DAMP: = 0.985

const FRICTION: = 0.55

const LIFT: = 0.016




const LIP_SLIDE: = 0.25

const LINGER: = 45.0

const COIL_R: = 0.16
const COIL_TURNS: = 5

const PILE_PER_LOOP: = 0.95
const PILE_MAX: = 14

const LIE_SLACK: = 0.06











const TAKE_UP: = 2.4
const TAUT_SAG: = 0.006
const TAUT_RATE: = 5.0

var lead: Soldier = null
var _cas: Soldier = null

var _main: = Chain.new()
var _tail: = Chain.new()
var _drop: = Chain.new()
var _hand: = Chain.new()
var _links: Array = []

enum Phase{GROUND, HAND, FLIGHT, LYING, HELD, LOOSE}
var _phase: = Phase.GROUND
var _release_at: = Vector3.INF
var _release_t: = 0.0
var _flight: = 1.0
var _aim: = Vector3.INF
var _t: = 0.0
var _linger: = -1.0
var _crew: Array = []
var _crew_t: = 0.0
var _recoils: = 0
var _recoil: = -1.0
var _pulled_at_hold: = 0.0
var _hold_len: = 0.0
var _seeded: = false
var _name_hash: = 0


var _span_len: = -1.0
var _pulled_last: = 0.0
var _pulled_at_haul: = -1.0

var _main_taut: = 0.0
var _link_taut: = 0.0







var _deck_y: = 0.0
var _game = null
var _pile_spot: = Vector3.INF
var _pile_amount: = 0.0
var _flow: = 0.0

var _mesh: ArrayMesh = null
var _mi: MeshInstance3D = null
var _mat: ShaderMaterial = null
var _v: = PackedVector3Array()
var _n: = PackedVector3Array()
var _uv: = PackedVector2Array()
var _ix: = PackedInt32Array()



class Chain extends RefCounted:
	var p: = PackedVector3Array()
	var q: = PackedVector3Array()
	var seg: = 0.3
	var a: = Vector3.INF
	var b: = Vector3.INF

	func live() -> bool:
		return p.size() >= 2

	func reset(from: Vector3, to: Vector3, n: int, length: float) -> void :
		p.resize(n)
		q.resize(n)
		seg = length / float(maxi(n - 1, 1))
		for k in n:
			var v: = from.lerp(to, float(k) / float(maxi(n - 1, 1)))
			p[k] = v
			q[k] = v

	func clear() -> void :
		p.clear()
		q.clear()
		a = Vector3.INF
		b = Vector3.INF

	func length() -> float:
		return seg * float(maxi(p.size() - 1, 0))

	func set_length(l: float) -> void :
		seg = maxf(l, 0.02) / float(maxi(p.size() - 1, 1))

	func step(delta: float, line: RopeLine, relax: int) -> void :
		var n: = p.size()
		if n < 2:
			return
		var dt2: = delta * delta
		for k in n:
			var cur: = p[k]
			var gy: = line.ground_y(cur)
			var vel: = (cur - q[k]) * RopeLine.DAMP
			if cur.y <= gy + 0.01:
				vel.x *= RopeLine.FRICTION
				vel.z *= RopeLine.FRICTION
			q[k] = cur
			var nxt: = cur + vel
			nxt.y -= RopeLine.G * dt2
			p[k] = nxt
		var pa: = a.is_finite()
		var pb: = b.is_finite()
		for _r in relax:
			if pa:
				p[0] = a
			if pb:
				p[n - 1] = b
			for k in n - 1:
				var d: = p[k + 1] - p[k]
				var l: = d.length()
				if l < 1e-05:
					continue
				var corr: = d * ((l - seg) / l) * 0.5
				var fa: = k == 0 and pa
				var fb: = k + 1 == n - 1 and pb
				if fa and fb:
					continue
				if fa:
					p[k + 1] = p[k + 1] - corr * 2.0
				elif fb:
					p[k] = p[k] + corr * 2.0
				else:
					p[k] = p[k] + corr
					p[k + 1] = p[k + 1] - corr
		for k in n:
			var gy: = line.ground_y(p[k])
			if p[k].y < gy:
				p[k] = Vector3(p[k].x, gy, p[k].z)
		if pa:
			p[0] = a
		if pb:
			p[n - 1] = b




	func lay_taut(w: float, sag_share: float, line: RopeLine) -> void :
		var n: = p.size()
		if n < 2 or w <= 0.0 or not a.is_finite() or not b.is_finite():
			return
		var sag: = maxf(a.distance_to(b) * sag_share, 0.012)
		for k in n:
			var u: = float(k) / float(n - 1)
			var t: = a.lerp(b, u)
			t.y -= sag * 4.0 * u * (1.0 - u)
			var gy: = line.ground_y(t)
			if t.y < gy:
				t.y = gy
			var v: = p[k].lerp(t, w)
			p[k] = v
			q[k] = v if w >= 0.999 else q[k].lerp(v, w)


	func split(at: Vector3) -> Chain:
		var n: = p.size()
		var best: = 1
		var best_d: = INF
		for k in range(1, n - 1):
			var d: = Vector2(p[k].x - at.x, p[k].z - at.z).length_squared()
			if d < best_d:
				best_d = d
				best = k
		var rest: = Chain.new()
		rest.p = p.slice(best)
		rest.q = q.slice(best)
		rest.seg = seg
		p = p.slice(0, best + 1)
		q = q.slice(0, best + 1)
		return rest


func _ready() -> void :
	_mesh = ArrayMesh.new()
	_mi = MeshInstance3D.new()
	_mi.mesh = _mesh
	_mat = ShaderMaterial.new()
	_mat.shader = SHADER
	_mi.material_override = _mat
	_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON


	_mi.custom_aabb = AABB(Vector3(-600.0, -40.0, -600.0), Vector3(1200.0, 120.0, 1200.0))
	add_child(_mi)
	if lead != null:
		_name_hash = absi(hash(String(lead.name)))
		_recoils = lead.rope_recoils
		_game = lead.game

		_deck_y = 0.0
		_deck_y = _men_deck()







static var measure: = false
static var tick_usec: = 0


func _process(delta: float) -> void :
	if measure:
		var t0: = Time.get_ticks_usec()
		_tick(delta)
		tick_usec += Time.get_ticks_usec() - t0
	else:
		_tick(delta)


func _tick(delta: float) -> void :
	_t += delta
	if _linger >= 0.0:
		_linger += delta
		if _linger > LINGER:
			queue_free()
			return
	elif lead == null or not is_instance_valid(lead) or lead.dead\
	or (lead.downed and ROPE_RESCUE.end_fix):
		_let_lie()
	elif lead.rope_act == 0 and lead.rope_to == null and _phase != Phase.GROUND:
		_let_lie()
	else:
		_deck_y = _men_deck()
	var drawn: = _drawn()
	if not drawn:
		_seeded = false
		return
	if _linger < 0.0:
		_follow(delta)


	if _at_rest:
		var eye: = _eye()
		if not eye.is_finite() or not _drawn_eye.is_finite()\
		or eye.distance_squared_to(_drawn_eye) > EYE_MOVE * EYE_MOVE:
			_draw_all()
		return
	_step(delta)
	if rest_on and _linger >= 0.0:
		_rest_t += delta
		if _rest_t >= REST_WINDOW:
			_rest_t = 0.0
			_at_rest = not _rest_snap.is_empty() and _drift() < REST_DRIFT
			_rest_snap = _snap()
	_draw_all()

















static var rest_on: = not UserArgs.args.has("--oldropelie")
const REST_WINDOW: = 0.5
const REST_DRIFT: = 0.002
const EYE_MOVE: = 0.01
var _at_rest: = false
var _rest_t: = 0.0
var _rest_snap: Array = []
var _drawn_eye: = Vector3.INF



func _snap() -> Array:
	var out: Array = []
	for c in [_main, _tail, _drop, _hand] + _links:
		out.append(c.p.duplicate())
	return out



func _drift() -> float:
	var m: = 0.0
	var cs: Array = [_main, _tail, _drop, _hand] + _links
	if cs.size() != _rest_snap.size():
		return INF
	for i in cs.size():
		var was: PackedVector3Array = _rest_snap[i]
		var now: PackedVector3Array = cs[i].p
		if was.size() != now.size():
			return INF
		for k in now.size():
			m = maxf(m, now[k].distance_to(was[k]))
	return m



func _eye() -> Vector3:
	var vp: = get_viewport()
	if vp != null and vp.get_camera_3d() != null:
		return vp.get_camera_3d().global_position
	return Vector3.INF



func _drawn() -> bool:
	if lead != null and is_instance_valid(lead) and lead._anim_on:
		return true
	if _cas != null and is_instance_valid(_cas) and _cas._anim_on:
		return true
	if _linger >= 0.0:
		return true
	return false




func _let_lie() -> void :
	if _linger >= 0.0:
		return
	if _phase == Phase.HELD and lead != null and is_instance_valid(lead):

		_pile_amount = maxf(_pile_amount, lead.rope_pulled - _pulled_at_hold)
		if not _pile_spot.is_finite():
			_pile_spot = _pile_at(lead)
	_linger = 0.0
	_phase = Phase.LOOSE
	_main_taut = 0.0
	_link_taut = 0.0
	for c in [_main, _tail, _drop, _hand] + _links:
		c.a = Vector3.INF
		c.b = Vector3.INF
	if lead != null and is_instance_valid(lead) and lead.rope_line == self:
		lead.rope_line = null







func ground_y(p: Vector3) -> float:
	var y: = _deck_y
	var runs = _runs()
	if runs != null:
		var d: float = runs.sdf(p.x, p.z)
		if d < 0.0:
			y = lerpf(y, minf(y, - TrenchRuns.DEPTH), smoothstep(0.0, LIP_SLIDE, - d))
	return y + LIFT



func _runs():
	var g = _game
	if g != null and g.get("trench") != null:
		return g.trench.runs
	return null






func _men_deck() -> float:
	var runs = _runs()
	var y: = - INF
	for s in [lead, _cas]:
		if not is_instance_valid(s):
			continue
		var p: Vector3 = s.global_position
		if runs != null and runs.sdf(p.x, p.z) < 0.0:
			continue
		y = maxf(y, p.y)
	return y if y > - INF else _deck_y



func _hand_of(s: Soldier, side: int, front: bool) -> Vector3:
	if s._anim_on and s._pose != null:
		var h: Array = s._pose.hand_grip
		var a: Vector3 = h[0]
		var b: Vector3 = h[1]
		if a != Vector3.ZERO and b != Vector3.ZERO:
			if side >= 0:
				return a if side == 0 else b

			var to: = (s.rope_to.global_position if s.rope_to != null and is_instance_valid(s.rope_to)
				else s.global_position - s.global_transform.basis.z)
			var na: = a.distance_squared_to(to) <= b.distance_squared_to(to)
			return (a if na else b) if front else (b if na else a)
	if side >= 0:
		return s.global_transform * FluidTake.to_body(Vector3(0.26 if side == 0 else -0.26, 0.84, 0.04))
	return s.rope_grip() if front else s.rope_tail()



func _cas_grip() -> Vector3:
	if _cas._anim_on and _cas._pose != null:
		var h: Array = _cas._pose.hand_grip
		var a: Vector3 = h[0]
		var b: Vector3 = h[1]
		if a != Vector3.ZERO and b != Vector3.ZERO and _cas._pose.rope_grab_w > 0.5:
			return (a + b) * 0.5
	return _cas.rope_hands_at()


func _throw_phase() -> float:
	for i in 2:
		if ROPE_TAKE.key_at(lead.rope_k0 if i == 0 else lead.rope_k1) == "throw":
			return lead.rope_p0 if i == 0 else lead.rope_p1
	return -1.0


func _men_on_line() -> Array:
	_crew_t -= get_process_delta_time()
	if _crew_t <= 0.0 and lead.game != null and lead.game.has_method("near"):
		_crew_t = 0.4
		_crew.clear()
		for o in lead.game.near(lead.global_position, 8.0):
			var s: = o as Soldier
			if s != null and s != lead and s.rope_lead == lead and not s.dead\
			and s.rope_w > 0.3:
				_crew.append(s)
		_crew.sort_custom( func(x, y): return x.global_position.distance_squared_to(lead.global_position)\
		< y.global_position.distance_squared_to(lead.global_position))
	var out: = []
	for s in _crew:
		if is_instance_valid(s) and s.rope_lead == lead:
			out.append(s)
	return out






func _follow(delta: float) -> void :
	if lead.rope_to != null and is_instance_valid(lead.rope_to):
		_cas = lead.rope_to
	if lead.rope_recoils != _recoils:
		_recoils = lead.rope_recoils
		_recoil = 0.0
	var tp: = _throw_phase()
	match _phase:
		Phase.GROUND:
			if tp >= ROPE_TAKE.pickup_p:
				_phase = Phase.HAND
		Phase.HAND:
			if tp >= ROPE_TAKE.release_p or (tp < 0.0 and lead.rope_act != 0):
				_phase = Phase.FLIGHT
				_release_at = _hand_of(lead, 1, false)
				_release_t = _t
				_aim = lead.rope_aim if lead.rope_aim.is_finite() else _release_at
				_flight = ROPE_RESCUE.flight_time(Vector2(_aim.x - _release_at.x, 
					_aim.z - _release_at.z).length())
				var lh: = _hand_of(lead, 0, false)
				_main.reset(lh, _release_at, N_MAIN, lh.distance_to(_release_at) + 0.3)
		Phase.FLIGHT:
			if _t - _release_t >= _flight:
				_phase = Phase.LYING
				_main.set_length(_main.length() * (1.0 + LIE_SLACK))
		Phase.LYING:
			if _recoil >= 0.0:
				_haul_back(delta)
				return
			if _cas != null and _cas.rope_grab_t >= 0.0 and _cas.rope_by == lead:
				_phase = Phase.HELD
				_tail = _main.split(_cas.rope_grab_at)
				_pulled_at_hold = lead.rope_pulled
				_hold_len = _main.length()
				_span_len = -1.0
				_pulled_last = lead.rope_pulled
				_pulled_at_haul = -1.0
		Phase.HELD:
			if _cas == null or not is_instance_valid(_cas) or _cas.rope_by != lead:

				_main.b = Vector3.INF
				_tail.a = Vector3.INF
			if _recoil >= 0.0:
				_recoil = -1.0
	_pin(delta)





func _haul_back(delta: float) -> void :
	_recoil += delta
	var feet: = lead.global_transform * FluidTake.to_body(ROPE_TAKE.coil_spot)
	var k: = clampf(_recoil / 1.8, 0.0, 1.0)
	_main.a = _hand_of(lead, 0, false)
	_main.b = _aim.lerp(feet, k * k * (3.0 - 2.0 * k))
	_main.set_length(maxf(_main.a.distance_to(_main.b) * 1.05, 0.4))
	if k >= 1.0:
		_recoil = -1.0
		_phase = Phase.GROUND
		_main.clear()
		_tail.clear()


func _pin(delta: float) -> void :
	match _phase:
		Phase.GROUND, Phase.HAND:
			_main.clear()
			if _phase == Phase.HAND:
				var tp: = _throw_phase()
				if tp >= ROPE_TAKE.meet_p:
					var l: = _hand_of(lead, 0, false)
					var r: = _hand_of(lead, 1, false)
					if not _hand.live():
						_hand.reset(l, r, N_HAND, 0.75)
					_hand.a = l
					_hand.b = r
				else:
					_hand.clear()
			else:
				_hand.clear()
		Phase.FLIGHT:
			_hand.clear()
			var s: = _t - _release_t
			var coil: = ROPE_RESCUE.coil_at(_release_at, _aim, s, _flight)
			_main.a = _hand_of(lead, 0, false)
			_main.b = coil

			_main.set_length(maxf(_main.length(), _main.a.distance_to(coil) * 1.03 + 0.25))
		Phase.LYING:
			_main.a = _lead_end()
			_main.b = Vector3.INF
		Phase.HELD:
			var lead_end: = _lead_end()
			_main.a = lead_end
			var taut: = false
			var hauling: = lead.rope_hauling()
			if _cas != null and is_instance_valid(_cas) and _cas.rope_by == lead:
				var g: = _cas_grip()
				_main.b = g
				_tail.a = g



				var straight: = lead_end.distance_to(g)
				if _span_len < 0.0:
					_span_len = _main.length()
				_span_len -= maxf(lead.rope_pulled - _pulled_last, 0.0)
				_pulled_last = lead.rope_pulled
				if hauling:
					if _pulled_at_haul < 0.0:
						_pulled_at_haul = lead.rope_pulled
					var cap: = straight + maxf(ROPE_RESCUE.SLACK
						- (lead.rope_pulled - _pulled_at_haul), 0.0)
					if _span_len > cap:
						_span_len = maxf(cap, _span_len - TAKE_UP * delta)
				else:
					_pulled_at_haul = -1.0
				_span_len = maxf(_span_len, straight * 1.002)
				_main.set_length(_span_len)
				taut = hauling and _span_len <= straight * 1.02
			_main_taut = move_toward(_main_taut, 1.0 if taut else 0.0, TAUT_RATE * delta)
			_link_taut = move_toward(_link_taut, 1.0 if hauling else 0.0, TAUT_RATE * delta)
			_tail.b = Vector3.INF
			_pin_crew()




func _lead_end() -> Vector3:
	if lead.rope_w <= 0.05 or not lead.rope_hauling():
		return _hand_of(lead, 0, false)
	return _hand_of(lead, -1, true)




func _pin_crew() -> void :
	var men: = [lead] + _men_on_line()
	while _links.size() < men.size() - 1:
		_links.append(Chain.new())
	while _links.size() > men.size() - 1:
		_links.pop_back()
	for i in range(1, men.size()):
		var c: Chain = _links[i - 1]
		var from: = _hand_of(men[i - 1], -1, false) if men[i - 1].rope_hauling()\
		else _hand_of(men[i - 1], 0, false)
		var to: = _hand_of(men[i], -1, true)
		if not c.live():
			c.reset(from, to, N_LINK, from.distance_to(to) * 1.08 + 0.1)
		c.a = from
		c.b = to

		c.set_length(from.distance_to(to) * lerpf(1.06, 1.004, _link_taut) + 0.08 * (1.0 - _link_taut))
	var last: Soldier = men[men.size() - 1]
	if lead.rope_pulled - _pulled_at_hold > 0.15 and last.rope_hauling():
		var from: = _hand_of(last, -1, false)
		var pile: = _pile_at(last)
		if not _drop.live():
			_drop.reset(from, pile, N_DROP, from.distance_to(pile) * 1.1)
		_drop.a = from
		_drop.b = pile
		_drop.set_length(from.distance_to(pile) * 1.12)
	elif _drop.live() and not last.rope_hauling():
		_drop.a = Vector3.INF



func _pile_at(s: Soldier) -> Vector3:
	var x: = 0.5 if s.rope_side >= 0.0 else -0.5
	var at: = s.global_transform * FluidTake.to_body(Vector3(x, 0.0, 0.3))
	at.y = ground_y(at)
	return at


func _step(delta: float) -> void :
	var d: = minf(delta, 1.0 / 30.0)
	for c in [_main, _tail, _drop, _hand] + _links:
		if c.live():
			c.step(d, self, RELAX if c == _main else 4)

	if _main.live():
		_main.lay_taut(_main_taut, TAUT_SAG, self)
	for c in _links:
		if c.live():
			c.lay_taut(_link_taut, TAUT_SAG, self)




func _draw_all() -> void :
	_v.clear()
	_n.clear()
	_uv.clear()
	_ix.clear()
	var cam: = Vector3.INF
	var vp: = get_viewport()
	if vp != null and vp.get_camera_3d() != null:
		cam = vp.get_camera_3d().global_position
	_drawn_eye = cam

	if _linger < 0.0 and lead != null and is_instance_valid(lead):
		_flow = lead.rope_pulled
	var flow: = _flow
	if _main.live():
		_ribbon(_main.p, flow, cam, false)
	if _tail.live():
		_ribbon(_tail.p, flow - 0.1, cam, true)
	for c in _links:
		if c.live():
			_ribbon(c.p, flow + 3.0, cam, false)
	if _drop.live():
		_ribbon(_drop.p, flow + 5.0, cam, false)
	if _hand.live():
		_ribbon(_hand.p, 0.0, cam, false)
	_coils(cam)
	_mesh.clear_surfaces()
	if _ix.is_empty():
		return
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = _v
	arr[Mesh.ARRAY_NORMAL] = _n
	arr[Mesh.ARRAY_TEX_UV] = _uv
	arr[Mesh.ARRAY_INDEX] = _ix
	_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)




func _coils(cam: Vector3) -> void :
	var lead_ok: = lead != null and is_instance_valid(lead)
	match _phase:
		Phase.GROUND:
			if lead_ok and lead.rope_act != 0:
				var at: = lead.global_transform * FluidTake.to_body(ROPE_TAKE.coil_spot)
				at.y = ground_y(at)
				_coil(at, Vector3.UP, 1.0, cam)
		Phase.HAND:
			if lead_ok:
				var r: = _hand_of(lead, 1, false)
				var side: = lead.global_transform.basis.x
				_coil(r + Vector3.DOWN * COIL_R * 0.9, side, 1.0, cam)
		Phase.FLIGHT:
			var s: = _t - _release_t
			var at: = ROPE_RESCUE.coil_at(_release_at, _aim, s, _flight)
			var spin: = Vector3(cos(s * 9.0), 0.4, sin(s * 9.0)).normalized()
			_coil(at, spin, 0.75, cam)
		Phase.LYING, Phase.HELD, Phase.LOOSE:


			if _tail.live():
				_coil(_tail.p[_tail.p.size() - 1], Vector3.UP, 0.6, cam)
			elif _main.live():
				_coil(_main.p[_main.p.size() - 1], Vector3.UP, 0.6, cam)



	var follow: bool = not ROPE_RESCUE.end_fix
	if lead_ok and (_phase == Phase.HELD or (follow and _phase == Phase.LOOSE)):
		var men: = [lead] + _men_on_line()
		var last: Soldier = men[men.size() - 1]
		if follow or last.rope_hauling() or not _pile_spot.is_finite():
			_pile_spot = _pile_at(last)
		_pile_amount = maxf(_pile_amount, lead.rope_pulled - _pulled_at_hold)
	if (_phase == Phase.HELD or _phase == Phase.LOOSE) and _pile_amount > 0.15\
	and _pile_spot.is_finite():
		_pile(_pile_spot, _pile_amount, cam)



func _coil(at: Vector3, axis: Vector3, share: float, cam: Vector3) -> void :
	var ax: = axis.normalized() if axis.length_squared() > 1e-06 else Vector3.UP
	var e1: = ax.cross(Vector3.FORWARD if absf(ax.dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT).normalized()
	var e2: = ax.cross(e1).normalized()
	var turns: = maxi(2, int(round(float(COIL_TURNS) * share)))
	for t in turns:
		var h: = float((_name_hash >> (t * 3)) & 7) / 7.0
		var r: = COIL_R * (0.86 + 0.22 * h)
		var off: = ax * (float(t) - float(turns - 1) * 0.5) * 0.022\
		+ e1 * (h - 0.5) * 0.03
		var pts: = PackedVector3Array()
		for k in 13:
			var a: = TAU * float(k) / 12.0
			pts.append(at + off + (e1 * cos(a) + e2 * sin(a)) * r)
		_ribbon(pts, float(t) * 1.3, cam, false)



func _pile(at: Vector3, amount: float, cam: Vector3) -> void :
	var loops: = clampi(int(amount / PILE_PER_LOOP) + 1, 1, PILE_MAX)
	for t in loops:
		var h: = absi(hash(_name_hash + t * 7919))
		var a0: = float(h % 628) / 100.0
		var r: = 0.13 + float((h / 628) % 100) / 100.0 * 0.12
		var c: = at + Vector3(cos(a0), 0.0, sin(a0)) * (0.05 + 0.07 * float(t % 3))
		var tilt: = Vector3(float((h / 7) % 21 - 10) * 0.012, 1.0, float((h / 13) % 21 - 10) * 0.012).normalized()
		var e1: = tilt.cross(Vector3.FORWARD).normalized()
		var e2: = tilt.cross(e1).normalized()
		var pts: = PackedVector3Array()
		var lift: = float(t) * 0.012
		for k in 11:
			var a: = a0 + TAU * float(k) / 10.0
			var w: = 1.0 + 0.18 * sin(a * 2.0 + float(t))
			var p: = c + (e1 * cos(a) + e2 * sin(a)) * r * w
			p.y = maxf(p.y, at.y) + lift
			pts.append(p)
		_ribbon(pts, float(t) * 0.9, cam, false)




func _ribbon(pts: PackedVector3Array, u0: float, cam: Vector3, _rev: bool) -> void :
	var n: = pts.size()
	if n < 2:
		return
	var base: = _v.size()
	var u: = u0
	for k in n:
		var a: = pts[maxi(k - 1, 0)]
		var b: = pts[mini(k + 1, n - 1)]
		var axis: = b - a
		if axis.length_squared() < 1e-10:
			axis = Vector3.RIGHT
		axis = axis.normalized()
		var toward: = (cam - pts[k]) if cam.is_finite() else Vector3.UP
		var side: = axis.cross(toward)
		if side.length_squared() < 1e-08:
			side = axis.cross(Vector3.UP)
		if side.length_squared() < 1e-08:
			side = Vector3.RIGHT
		side = side.normalized() * (WIDTH * 0.5)
		var nrm: = side.cross(axis).normalized()
		if k > 0:
			u += pts[k].distance_to(pts[k - 1])
		_v.append(pts[k] - side)
		_v.append(pts[k] + side)
		_n.append(nrm)
		_n.append(nrm)
		_uv.append(Vector2(u, 0.0))
		_uv.append(Vector2(u, 1.0))
	for k in n - 1:
		var i: = base + k * 2
		_ix.append(i)
		_ix.append(i + 2)
		_ix.append(i + 1)
		_ix.append(i + 1)
		_ix.append(i + 2)
		_ix.append(i + 3)
