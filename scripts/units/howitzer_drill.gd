class_name HowitzerDrill
extends RefCounted


















const EASE: = 0.3

const ROUND_LEN: = 0.76



const CARRY_AT: = Vector3(0.02, -0.3, 0.34)
const CARRY_TILT: = deg_to_rad(14.0)

var crew = null
var man: Soldier = null
var role: = 0
var _pose: SoldierPose = null
var w: = 0.0
var hands: = 0.0
var _usec: = 0
var _plan_frame: = -1
var _plan: Dictionary = {}
var _round: Node3D = null
var _our_clip: RideAnim.Clip = null

static var _round_meshes: Array = []


func _init(c, m: Soldier, r: int) -> void :
	crew = c
	man = m
	role = r
	attach()


func attach() -> void :
	if man == null or not is_instance_valid(man):
		return
	var p = man.get("_pose")
	if p is SoldierPose:
		_pose = p
		_pose.atgm_ref = self


func detach() -> void :
	if _pose != null and is_instance_valid(_pose) and _pose.atgm_ref == self:
		_pose.atgm_ref = null
		_pose.atgm_w = 0.0
		_pose.atgm_hands = 0.0
	if man != null and is_instance_valid(man):
		if _our_clip != null and man.ride_clip == _our_clip:
			man.ride_clip = null
			man.ride_weight = 0.0
		man.set_stance(0.0)
	_our_clip = null
	if _round != null and is_instance_valid(_round):
		_round.queue_free()
	_round = null
	_pose = null




static func _round_parts() -> Array:
	if not _round_meshes.is_empty():
		return _round_meshes
	var brass: = StandardMaterial3D.new()
	brass.albedo_color = Color(0.62, 0.45, 0.17)
	brass.metallic = 0.85
	brass.roughness = 0.34
	var olive: = StandardMaterial3D.new()
	olive.albedo_color = Color(0.2, 0.21, 0.13)
	olive.roughness = 0.62
	olive.metallic = 0.25
	var fuze: = StandardMaterial3D.new()
	fuze.albedo_color = Color(0.32, 0.3, 0.27)
	fuze.metallic = 0.6
	fuze.roughness = 0.4
	var case: = CylinderMesh.new()
	case.top_radius = 0.054
	case.bottom_radius = 0.058
	case.height = 0.37
	case.radial_segments = 12
	case.rings = 1
	case.material = brass
	var body: = CylinderMesh.new()
	body.top_radius = 0.052
	body.bottom_radius = 0.0525
	body.height = 0.22
	body.radial_segments = 12
	body.rings = 1
	body.material = olive
	var nose: = CylinderMesh.new()
	nose.top_radius = 0.016
	nose.bottom_radius = 0.052
	nose.height = 0.12
	nose.radial_segments = 12
	nose.rings = 2
	nose.material = olive
	var tip: = CylinderMesh.new()
	tip.top_radius = 0.006
	tip.bottom_radius = 0.017
	tip.height = 0.05
	tip.radial_segments = 8
	tip.rings = 1
	tip.material = fuze

	_round_meshes = [[case, 0.185], [body, 0.48], [nose, 0.65], [tip, 0.735]]
	return _round_meshes



static func make_round(case_only: = false) -> Node3D:
	var n: = Node3D.new()
	n.name = "Round"
	var parts: = _round_parts()
	for i in (1 if case_only else parts.size()):
		var mi: = MeshInstance3D.new()
		mi.mesh = parts[i][0]
		mi.position = Vector3(0.0, float(parts[i][1]), 0.0)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(mi)
	return n


func _round_node() -> Node3D:
	if _round != null and is_instance_valid(_round):
		return _round
	if man == null or not is_instance_valid(man):
		return null
	_round = make_round()
	_round.top_level = true
	_round.visible = false
	man.add_child(_round)
	return _round



static func round_xf(base: Vector3, axis: Vector3, roll: = Vector3.UP) -> Transform3D:
	var y: = axis.normalized()
	var x: = roll.cross(y)
	if x.length_squared() < 0.0001:
		x = Vector3.RIGHT.cross(y)
	x = x.normalized()
	var z: = x.cross(y).normalized()
	return Transform3D(Basis(x, y, z), base)





func _refresh() -> void :
	var f: = Engine.get_process_frames()
	if f == _plan_frame and not _plan.is_empty():
		return
	_plan_frame = f
	var now: = Time.get_ticks_usec()
	var dt: = clampf(float(now - _usec) * 1e-06, 0.0, 0.1) if _usec > 0 else 0.0
	_usec = now
	_plan = _body_plan()
	var want_w: float = _plan.w
	var want_h: float = _plan.hands
	w = move_toward(w, want_w, dt / EASE) if dt > 0.0 else want_w
	hands = move_toward(hands, want_h, dt / (EASE * 0.7)) if dt > 0.0 else want_h
	if _pose != null:
		_pose.atgm_w = w
		_pose.atgm_hands = hands
	_ride()



func _body_plan() -> Dictionary:
	var b: = {"w": 0.0, "hands": 0.0, "kneel": 0.0, "crouch": 0.0, "fold": 0.0, 
		"turn_to": Vector3.INF, "look": Vector3.INF, "l": null, "r": null, "round": null}
	if crew == null or man == null or not is_instance_valid(man) or man.dead:
		return b
	var rig: HowitzerRig = crew.rig
	if rig == null or not rig.valid():
		return b
	var ph: int = crew.ph
	var t: float = crew.t
	match ph:
		HowitzerCrew.Ph.TO_TRAIL, HowitzerCrew.Ph.PACK_TO_TRAIL, HowitzerCrew.Ph.SHIFT_LIFT:

			var side: int = crew._handle_side(role)
			var h: = rig.handle_w(side)
			var near: = clampf(1.0 - (man.global_position.distance_to(h) - 0.6) / 1.2, 0.0, 1.0)
			if ph == HowitzerCrew.Ph.SHIFT_LIFT and crew._arrived != INF:
				near = 1.0
			_trail_hands(b, rig, side, near)
			b.crouch = 0.55 * near
			b.fold = 30.0 * near
			if ph == HowitzerCrew.Ph.SHIFT_LIFT and crew._arrived != INF:
				var since: float = t - crew._arrived
				var k: = AtgmDrill.seg(since, 0.15, HowitzerCrew.T_LIFT)
				b.crouch = lerpf(0.75, 0.25, k)
				b.fold = lerpf(38.0, 20.0, k)
		HowitzerCrew.Ph.UNHITCH, HowitzerCrew.Ph.PACK_LIFT, HowitzerCrew.Ph.PACK_HITCH, HowitzerCrew.Ph.LOWER, HowitzerCrew.Ph.SHIFT_LOWER:
			var side: int = crew._handle_side(role)
			_trail_hands(b, rig, side, 1.0)
			var up: = 0.0
			match ph:
				HowitzerCrew.Ph.UNHITCH: up = AtgmDrill.seg(t, 0.15, HowitzerCrew.T_UNHITCH)
				HowitzerCrew.Ph.PACK_LIFT: up = AtgmDrill.seg(t, 0.1, HowitzerCrew.T_LIFT)
				HowitzerCrew.Ph.PACK_HITCH: up = 1.0 - AtgmDrill.seg(t, 0.2, HowitzerCrew.T_HITCH) * 0.4
				_: up = 1.0 - AtgmDrill.seg(t, 0.1, HowitzerCrew.T_LOWER)

			b.crouch = lerpf(0.78, 0.22, up)
			b.fold = lerpf(40.0, 18.0, up)
			if ph == HowitzerCrew.Ph.LOWER or ph == HowitzerCrew.Ph.SHIFT_LOWER:

				b.hands = 1.0 - AtgmDrill.seg(t, HowitzerCrew.T_LOWER * 0.85, HowitzerCrew.T_LOWER + 0.2)
		HowitzerCrew.Ph.PUSH, HowitzerCrew.Ph.PACK_PUSH, HowitzerCrew.Ph.SWING, HowitzerCrew.Ph.SHIFT_SWING, HowitzerCrew.Ph.PACK_SWING:
			var side: int = crew._handle_side(role)
			_trail_hands(b, rig, side, 1.0)

			b.crouch = 0.32
			b.fold = 24.0
		HowitzerCrew.Ph.PACK_LEVEL:

			if crew._who(0) == role:
				_gunner(b, rig, ph)
			else:
				var side2: int = crew._handle_side(role)
				var near2: = clampf(1.0 - (man.global_position.distance_to(rig.handle_w(side2)) - 0.6) / 1.2, 
					0.0, 1.0)
				_trail_hands(b, rig, side2, near2)
				b.crouch = 0.55 * near2
				b.fold = 30.0 * near2
		HowitzerCrew.Ph.TO_POSTS, HowitzerCrew.Ph.LAY, HowitzerCrew.Ph.SERVING:
			if role == 0 or crew._who(1) == role and crew._who(0) == role:
				_gunner(b, rig, ph)
			if role == 1 or crew._who(0) == role and crew._who(1) == role:
				if role == 1 or (crew.gn == HowitzerCrew.Gn.SIGHT and ph == HowitzerCrew.Ph.SERVING):
					_loader(b, rig)
		_:
			pass
	return b



func _trail_hands(b: Dictionary, rig: HowitzerRig, side: int, k: float) -> void :
	var h: = rig.handle_w(side)
	var along: = - rig.ahead()
	b.w = 1.0
	b.hands = k
	b.turn_to = h
	b.look = h
	var near: = h + along * 0.07
	var far: = h - along * 0.07
	b.l = [near + Vector3.UP * 0.02, Vector3.DOWN, along, Vector3(0.75, -0.45, 0.05), k]
	b.r = [far + Vector3.UP * 0.02, Vector3.DOWN, along, Vector3(-0.75, -0.45, 0.05), k]


func _gunner(b: Dictionary, rig: HowitzerRig, ph: int) -> void :
	b.w = 1.0
	var gn: int = crew.gn
	var gt: float = crew.gt
	if ph == HowitzerCrew.Ph.TO_POSTS:
		b.hands = 0.0
		b.w = 0.0
		return
	match gn:
		HowitzerCrew.Gn.SIGHT:


			var at_post: bool = man.global_position.distance_to(crew._post_gunner()) < 0.6
			b.kneel = 1.0 if at_post else 0.0
			b.fold = 14.0 if at_post else 0.0
			b.hands = 1.0 if at_post else 0.0
			b.turn_to = rig.sight_w() + rig.ahead() * 3.0
			b.look = rig.sight_w() + rig.ahead() * 6.0 + Vector3.UP * 0.4



			var side: = rig.left()
			b.r = [rig.knob_w(0), Vector3.DOWN.lerp( - side, 0.5), rig.ahead(), Vector3(-0.6, -0.6, -0.1), 1.0]
			b.l = [rig.knob_w(1), - side, Vector3.UP, Vector3(0.7, -0.4, 0.0), 1.0]
		HowitzerCrew.Gn.READY, HowitzerCrew.Gn.PULL:


			b.hands = 1.0
			b.crouch = 0.12
			b.turn_to = rig.breech_w()
			b.look = rig.muzzle_w() + Vector3.UP * 2.0
			var chest: = man.global_position + Vector3.UP * 1.45
			var away: = _flat(man.global_position - rig.breech_w())
			var up_hand: = chest + Vector3.UP * 0.32 + away * 0.18
			var down_hand: = man.global_position + Vector3.UP * 0.86 + away * 0.3
			var k: = 0.0
			if gn == HowitzerCrew.Gn.READY:
				k = 1.0 - AtgmDrill.seg(gt, 0.0, HowitzerCrew.T_READY * 0.7)
				var raise: = AtgmDrill.seg(gt, 0.0, HowitzerCrew.T_READY * 0.7)
				var hand: = chest.lerp(up_hand, raise)
				b.r = [hand, - away, Vector3.UP, Vector3(-0.5, -0.4, -0.5), 1.0]
				crew.rig.cord_to = hand
			else:
				k = AtgmDrill.seg(gt, 0.0, HowitzerCrew.T_PULL)
				var hand: = up_hand.lerp(down_hand, k * k)
				b.r = [hand, - away, Vector3.UP, Vector3(-0.5, -0.6, -0.3), 1.0]
				b.fold = -8.0 * k
				crew.rig.cord_to = hand

			b.l = [chest + away * 0.05 - _flat(rig.ahead()) * 0.25 + Vector3.UP * -0.25, 
				Vector3.DOWN, rig.ahead(), Vector3(0.6, -0.6, 0.0), 0.45]
		HowitzerCrew.Gn.RECOVER:
			b.hands = 1.0 - AtgmDrill.seg(gt, 0.0, 0.35)
			crew.rig.cord_to = Vector3.INF
			b.w = 1.0 - AtgmDrill.seg(gt, 0.2, HowitzerCrew.T_RECOVER)
			b.look = rig.muzzle_w() + Vector3.UP * 8.0
	if gn != HowitzerCrew.Gn.READY and gn != HowitzerCrew.Gn.PULL and role == 0:
		crew.rig.cord_to = Vector3.INF


func _loader(b: Dictionary, rig: HowitzerRig) -> void :
	var ld: int = crew.ld
	var lt: float = crew.lt
	b.w = 1.0
	var tail: Vector3 = crew.tailgate_w()
	var into: = _flat(tail - man.global_position)
	match ld:
		HowitzerCrew.Ld.FETCH:
			var T: = HowitzerCrew.T_FETCH
			b.turn_to = tail
			b.look = tail + into * 0.3
			b.fold = 22.0 * AtgmDrill.bump(lt, 0.0, 0.4, T * 0.62, T * 0.8)
			b.hands = AtgmDrill.seg(lt, 0.05, 0.45)


			var on_bed: = tail + into * 0.3 + Vector3.UP * 0.07
			var across: = Vector3.UP.cross(into).normalized()
			var bed_xf: = round_xf(on_bed - across * 0.32, across, into)
			var held: = _carry_xf()
			var lift: = AtgmDrill.seg(lt, T * 0.55, T * 0.85)
			var xf: = bed_xf.interpolate_with(held, lift)
			xf.origin += Vector3.UP * sin(lift * PI) * 0.12
			b.round = xf

			var fuze_k: = AtgmDrill.bump(lt, 0.4, 0.6, T * 0.45, T * 0.55)
			var tw: = float(SimClock.ms()) * 0.001 * TAU * 2.2
			var at_nose: = xf * Vector3(0.0, 0.7, 0.0) + Vector3(cos(tw), 0.0, sin(tw)) * 0.012
			_round_hands(b, xf, fuze_k, at_nose)
		HowitzerCrew.Ld.CARRY:
			b.hands = 1.0
			b.fold = 6.0
			var xf: = _carry_xf()
			b.round = xf
			b.look = rig.breech_w()
			_round_hands(b, xf, 0.0, Vector3.ZERO)
		HowitzerCrew.Ld.LOAD:
			var T: = HowitzerCrew.T_LOAD
			b.hands = 1.0
			b.turn_to = rig.breech_w()
			b.look = rig.breech_w()
			b.fold = 16.0
			b.crouch = 0.18
			var bore: = rig.bore_w()
			var held: = _carry_xf()
			var mouth: = rig.breech_w()

			var lined: = round_xf(mouth - bore * (ROUND_LEN + 0.18), bore, Vector3.UP)
			var home: = round_xf(mouth - bore * 0.02, bore, Vector3.UP)
			var a: = AtgmDrill.seg(lt, 0.0, T * 0.32)
			var r: = AtgmDrill.seg(lt, T * 0.32, T * 0.74)
			var xf: = held.interpolate_with(lined, a)
			xf = xf.interpolate_with(home, r)
			if lt < T * 0.78:
				b.round = xf
				_round_hands(b, xf, 0.0, Vector3.ZERO, r)
			else:

				var lev: = rig.lever_w() - rig.left() * 0.25
				b.r = [lev, Vector3.DOWN, rig.left(), Vector3(-0.6, -0.5, 0.2), 
					1.0 - AtgmDrill.seg(lt, T * 0.9, T)]
				b.hands = 1.0 - AtgmDrill.seg(lt, T * 0.85, T)
		HowitzerCrew.Ld.CLEAR, HowitzerCrew.Ld.IDLE:

			var shot_coming: bool = crew.loaded and (crew.gn == HowitzerCrew.Gn.READY
				or crew.gn == HowitzerCrew.Gn.PULL or rig.recoiling())
			var k: = 1.0 if shot_coming else 0.0
			b.hands = k
			b.crouch = 0.35 * k
			b.fold = 10.0 * k
			b.turn_to = rig.breech_w() - rig.ahead() * 4.0
			if k > 0.0:
				var head: = man.global_position + Vector3.UP * 1.62
				var side: = _flat(man.global_transform.basis.x)
				b.l = [head - side * 0.11, side, Vector3.UP, Vector3(0.8, -0.2, -0.1), 1.0]
				b.r = [head + side * 0.11, - side, Vector3.UP, Vector3(-0.8, -0.2, -0.1), 1.0]
		_:
			b.w = 0.0
			b.hands = 0.0




func _carry_xf() -> Transform3D:
	var fwd: = - man.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized() if fwd.length_squared() > 0.0001 else Vector3.FORWARD
	var right: = fwd.cross(Vector3.UP).normalized()
	var base: = man.global_position + Vector3.UP * (1.12 + CARRY_AT.y + 0.3) + fwd * (CARRY_AT.z - 0.12)\
	+ right * 0.06
	var axis: = (fwd * cos(CARRY_TILT) + Vector3.UP * sin(CARRY_TILT)).normalized()
	return round_xf(base, axis, Vector3.UP)




func _round_hands(b: Dictionary, xf: Transform3D, fuze: float, fuze_at: Vector3, push: = 0.0) -> void :
	var axis: = xf.basis.y.normalized()
	var under: = Vector3.DOWN
	var base: = xf * Vector3(0.0, 0.05, 0.0) + under * 0.055
	var body: = xf * Vector3(0.0, 0.46, 0.0) + under * 0.055
	var rr: = base.lerp(fuze_at, fuze) if fuze > 0.0 else base
	b.r = [rr, Vector3.UP, axis, Vector3(-0.7, -0.5, 0.1), 1.0]
	b.l = [body, Vector3.UP, axis, Vector3(0.7, -0.5, 0.2), 1.0 - push * 0.9]


static func _flat(v: Vector3) -> Vector3:
	v.y = 0.0
	return v.normalized() if v.length_squared() > 1e-06 else Vector3.FORWARD







func _ride() -> void :
	if man == null or not is_instance_valid(man):
		return
	var ph: int = crew.ph
	var t: float = crew.t
	var key: = ""
	var u: = 0.0
	if ph == HowitzerCrew.Ph.OUT:
		key = "drop_step" if role == 0 else "drop_land"
		u = clampf((t - HowitzerCrew.T_DOOR * 0.6) / (HowitzerCrew.T_OUT - HowitzerCrew.T_DOOR * 0.6), 0.0, 1.0)
	elif ph == HowitzerCrew.Ph.PACK_IN:
		key = "climb"
		u = clampf((t - HowitzerCrew.T_DOOR * 0.8) / (HowitzerCrew.T_IN - 0.35 - HowitzerCrew.T_DOOR * 0.8), 0.0, 1.0)
	if key == "" or u <= 0.0 or u >= 1.0:
		if _our_clip != null and man.ride_clip == _our_clip:
			man.ride_clip = null
			man.ride_weight = 0.0
		_our_clip = null
		return
	var c: = Soldier.ride_clips().get(key, null) as RideAnim.Clip
	if c == null:
		return
	_our_clip = c
	man.ride_clip = c
	man.ride_phase = u
	var e: = minf(u / 0.2, (1.0 - u) / 0.2)
	man.ride_weight = clampf(e * e * (3.0 - 2.0 * clampf(e, 0.0, 1.0)), 0.0, 1.0) if e < 1.0 else 1.0





func place(_p: SoldierPose, _skel: Skeleton3D) -> void :
	if crew == null:
		return
	_refresh()
	var r: Node3D = null
	if _plan.get("round") != null:
		r = _round_node()
		if r != null:
			r.global_transform = _plan["round"]
			r.visible = true
	elif _round != null and is_instance_valid(_round):
		_round.visible = false

	if man != null and is_instance_valid(man) and not crew._net:
		man.set_stance(float(_plan.get("crouch", 0.0)) * w)


func pose_body(p: SoldierPose, skel: Skeleton3D, _w_in: float) -> void :
	if crew == null:
		return
	_refresh()
	if w <= 0.002 or _plan.is_empty():
		return
	var kn: float = float(_plan.kneel) * w
	if kn > 0.002:
		p._center_body(skel, kn)
		p._kneel(skel, kn)
	var inv: = skel.global_transform.affine_inverse()
	var share: = 1.0 / float(maxi(p._spine.size(), 1))
	var turn_to: Vector3 = _plan.turn_to
	if turn_to != Vector3.INF and p._hips >= 0:
		var hips: = skel.get_bone_global_pose(p._hips).origin
		var to: = inv * turn_to - hips
		to.y = 0.0
		if to.length_squared() > 0.0001:
			var yaw: = clampf(atan2(to.x, to.z), -1.0, 1.0) * 0.5
			for bone in p._spine:
				p._rotate_global(skel, bone, Vector3.UP, yaw * w * share)
	var fold: float = deg_to_rad(float(_plan.fold)) * w
	if absf(fold) > 0.0005:
		for bone in p._spine:
			p._rotate_global(skel, bone, SoldierPose.PITCH_FWD_AXIS, fold * share)
	var look: Vector3 = _plan.look
	if look != Vector3.INF:
		_look(p, skel, look, w * 0.85)


func pose_arms(p: SoldierPose, skel: Skeleton3D, _w_in: float) -> void :
	if crew == null or hands <= 0.002 or _plan.is_empty():
		return
	var inv: = skel.global_transform.affine_inverse()
	var want: float = float(_plan.get("hands", 1.0))
	for i in 2:
		var h = _plan.l if i == SoldierPose.LEFT else _plan.r
		if h == null:
			continue
		var k: float = float(h[4]) * hands * clampf(want, 0.0, 1.0)
		if k <= 0.002:
			continue
		_grip(p, skel, i, inv * (h[0] as Vector3), (inv.basis * (h[1] as Vector3)).normalized(), 
			(inv.basis * (h[2] as Vector3)).normalized(), h[3], k)


func _look(p: SoldierPose, skel: Skeleton3D, at: Vector3, k: float) -> void :
	if p._head < 0 or p._neck < 0 or k <= 0.002:
		return
	var inv: = skel.global_transform.affine_inverse()
	var hp: = skel.get_bone_global_pose(p._head)
	var dev: = (hp.basis * skel.get_bone_global_rest(p._head).basis.inverse()).orthonormalized()
	var face: = dev * SoldierPose.FWD
	var want: = inv * at - hp.origin
	if want.length_squared() < 1e-06:
		return
	want = want.normalized()
	var axis: = face.cross(want)
	var s: = axis.length()
	if s < 0.0001:
		return
	var ang: = minf(atan2(s, face.dot(want)), deg_to_rad(60.0)) * k
	axis /= s
	p._rotate_global(skel, p._neck, axis, ang * 0.4)
	p._rotate_global(skel, p._head, axis, ang * 0.6)



func _grip(p: SoldierPose, skel: Skeleton3D, arm: int, at: Vector3, palm: Vector3, 
		round: Vector3, pole: Vector3, k: float) -> void :
	if arm < 0 or arm >= p._hand.size() or p._hand[arm] < 0:
		return
	var P: = palm.normalized() if palm.length_squared() > 1e-08 else Vector3.DOWN
	var T: = round - P * round.dot(P)
	if T.length_squared() < 1e-06:
		T = P.cross(Vector3.UP) if absf(P.y) < 0.9 else P.cross(Vector3.FORWARD)
	T = T.normalized()
	var L: = P.cross(T) if arm == SoldierPose.RIGHT else T.cross(P)
	var u: = 1.0 / Soldier.MODEL_SCALE
	var wrist: = at - L * SoldierPose.FIST.x * u - P * SoldierPose.FIST.y * u
	p._solve_arm_to(skel, arm, wrist, pole, k)
	var hb: int = p._hand[arm]
	var rest: = skel.get_bone_global_rest(hb).basis
	var fist: = SoldierPose.FIST_REST_R if arm == SoldierPose.RIGHT else SoldierPose.FIST_REST_L
	var want: = (Basis(L, P, T) * fist * rest).orthonormalized()
	var hp: = skel.get_bone_global_pose(hb)
	hp.basis = hp.basis.orthonormalized().slerp(want, clampf(k, 0.0, 1.0))
	skel.set_bone_global_pose(hb, hp)
