class_name SignPose
extends RefCounted


















const RIDE: = 0.35


const AIMED: = 0.9

const YAW: = Vector2(-0.45, 1.95)
const PITCH: = Vector2(-0.6, 0.7)

const LOOK: = 1.05
const LOOK_SPINE: = 0.3

const FROM: = 0.38




const NEAR: = Vector2(0.46, 0.24)
const NEAR_MOST: = 0.26
const HEAD_MID: = Vector3(0.0, 0.09, 0.03)
static var head_on: bool = not UserArgs.args.has("--nosignhead")
const PALM: = 0.09

const LIFT_HAND: = 0.5
const SIDES: Array[String] = ["Left", "Right"]



class Man extends RefCounted:
	var bone: Array[int] = []

	var al_up: Array[Quaternion] = [Quaternion.IDENTITY, Quaternion.IDENTITY]
	var al_lo: Array[Quaternion] = [Quaternion.IDENTITY, Quaternion.IDENTITY]
	var rest: Array[Quaternion] = []
	var rest_chest: = Quaternion.IDENTITY

	var sh: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
	var l1: Array[float] = [0.28, 0.28]
	var l2: Array[float] = [0.26, 0.26]
	var head_mid: = Vector3.ZERO
	var head_rest: = Quaternion.IDENTITY

	var kind: = 0
	var t: = 0.0
	var arm: = 0
	var clock: = -1.0


	var seen: = 0.0

	var shown: Array[float] = [0.0, 0.0]
	var last: Array[Quaternion] = []

	var from: Array[Quaternion] = []
	var from_w: Array[float] = [0.0, 0.0]

	var line: Array[Vector3] = []
	var twist: Array[float] = []
	var twisted: Array[bool] = []


static func man(p: SoldierPose, skel: Skeleton3D) -> Man:
	if p.sign_man != null:
		return p.sign_man as Man
	var m: = Man.new()
	for i in 8:
		m.rest.append(Quaternion.IDENTITY)
		m.last.append(Quaternion.IDENTITY)
		m.from.append(Quaternion.IDENTITY)
		m.line.append(Vector3.UP)
	for i in 16:
		m.twist.append(0.0)
		m.twisted.append(false)
	for side in 2:
		m.bone.append_array([skel.find_bone(SIDES[side] + "Shoulder"), p._arm_up[side], p._arm_lo[side], p._hand[side]])
		for b in 4:
			if m.bone[side * 4 + b] >= 0:
				m.rest[side * 4 + b] = skel.get_bone_global_rest(m.bone[side * 4 + b]).basis.get_rotation_quaternion()
		if p._arm_up[side] >= 0 and p._arm_lo[side] >= 0 and p._hand[side] >= 0:
			var x: = Vector3.RIGHT if side == 0 else Vector3.LEFT
			var u: = skel.get_bone_global_rest(p._arm_up[side]).origin
			var e: = skel.get_bone_global_rest(p._arm_lo[side]).origin
			var h: = skel.get_bone_global_rest(p._hand[side]).origin
			m.sh[side] = u
			m.l1[side] = e.distance_to(u)
			m.l2[side] = h.distance_to(e)
			m.al_up[side] = Quaternion((e - u).normalized(), x)
			m.al_lo[side] = Quaternion((h - e).normalized(), x)
			m.line[side * 4 + 1] = m.rest[side * 4 + 1].inverse() * (e - u).normalized()
			m.line[side * 4 + 2] = m.rest[side * 4 + 2].inverse() * (h - e).normalized()
	if not p._spine.is_empty():
		m.rest_chest = skel.get_bone_global_rest(p._spine[p._spine.size() - 1]).basis.get_rotation_quaternion()
	if p._head >= 0:
		var hr: = skel.get_bone_global_rest(p._head)
		m.head_mid = hr.origin + HEAD_MID
		m.head_rest = hr.basis.get_rotation_quaternion()
	p.sign_man = m
	return m



static func choose(p: SoldierPose, skel: Skeleton3D, r: SignTake.Row) -> int:
	if r.two or p.sign_kind == SoldierPose.Sign.FLANK_LEFT:
		return 0
	if p.sign_kind == SoldierPose.Sign.FLANK_RIGHT:
		return 1
	if not p.sign_directed or p.aim_blend > 0.25 or p._spine.is_empty():
		return 0
	var chest: = skel.get_bone_global_pose(p._spine[p._spine.size() - 1]).origin
	var d: Vector3 = skel.global_transform.affine_inverse() * p.sign_at - chest
	d.y = 0.0
	if d.length_squared() < 0.01:
		return 0
	return 1 if d.normalized().x < -0.42 else 0



static func pick(p: SoldierPose, skel: Skeleton3D) -> int:
	if p.sign_kind == 0 and p.sign_man == null:
		return 0
	var m: = man(p, skel)
	var dt: = p._t - m.clock if m.clock >= 0.0 else 0.0
	m.clock = p._t
	var r: = SignTake.row(p.sign_kind)
	var fresh: bool = r != null and (p.sign_kind != m.kind or p.sign_t < m.t - 0.1)
	if fresh or (r == null and m.kind != 0):

		for side in 2:
			if m.shown[side] > 0.02:
				for b in 4:
					m.from[side * 4 + b] = m.last[side * 4 + b]
				m.from_w[side] = maxf(m.shown[side], m.from_w[side])
			m.shown[side] = 0.0
		m.kind = p.sign_kind if r != null else 0
		if r != null:
			m.arm = choose(p, skel, r)
		m.seen = minf(p.sign_t, 0.05)
		for i in 16:
			m.twisted[i] = false
	elif r != null:
		m.seen += maxf(dt, 0.0)
	m.t = p.sign_t
	for side in 2:
		if m.from_w[side] > 0.0:
			m.from_w[side] = maxf(0.0, m.from_w[side] - maxf(dt, 0.0) / FROM)
	return m.arm



static func weight(p: SoldierPose) -> float:
	if p.sign_kind == 0 or SignTake.row(p.sign_kind) == null:
		return 0.0
	var t: = p.sign_t
	var m: = p.sign_man as Man
	if m != null and m.kind == p.sign_kind:
		t = minf(t, m.seen)
	var w: = smoothstep(0.0, SignTake.IN, t) * smoothstep(0.0, SignTake.OUT, p.sign_len - p.sign_t)
	if w <= 0.002:
		return 0.0
	var h: = maxf(maxf(p.throw_blend, p.rpg_blend), maxf(p.drag, p.medic))
	h = maxf(h, maxf(maxf(p.dig, p.mortar_load), maxf(p.salvage, p.binos)))
	h = maxf(h, maxf(maxf(p.barrow_w, p.mortar_sight), maxf(p.escort_touch, p.carry)))
	h = maxf(h, maxf(maxf(p.rescue_take, p.lmg_reload_w), maxf(p.stretcher_w, p.crate_drill)))
	h = maxf(h, maxf(maxf(p.atgm_hands, p.gun_w), maxf(p.drag_take_w, p.jam_w)))
	return w * (1.0 - clampf(h, 0.0, 1.0)) * (1.0 - p._duck_yield())


static func showing(p: SoldierPose) -> bool:
	var m: = p.sign_man as Man
	return m != null and (m.kind != 0 or m.from_w[0] > 0.0 or m.from_w[1] > 0.0)



static func back(p: SoldierPose, skel: Skeleton3D) -> void :
	p.sign_sling = 0.0
	var w: = weight(p)
	if w <= 0.002:
		return
	var m: = man(p, skel)
	var r: = SignTake.row(p.sign_kind)
	if r.two:
		p.sign_sling = w

	var bw: = w * (1.0 - p.aim_blend) * (1.0 - 0.7 * p.gait)
	var x: = clampf((r.t0 + p.sign_t) * SignTake.FPS, 0.0, float(r.n - 1) - 0.001)
	var f: = int(x)
	var k: = x - float(f)
	var mir: bool = m.arm == 1 and not r.two
	if bw > 0.002:
		var chain: Array[int] = [-1, -1, -1, p._neck, p._head]
		for i in mini(3, p._spine.size()):
			chain[i] = p._spine[i]
		for b in 5:
			if chain[b] < 0:
				continue
			var q: = SignTake.turn(r, b, f, k)
			if mir:
				q = Quaternion(q.x, - q.y, - q.z, q.w)

			_turn(skel, chain[b], Quaternion.IDENTITY.slerp(q, bw if b < 3 or not p.sign_directed else bw * 0.35))

	if p.sign_directed and p._head >= 0:
		var hp: = skel.get_bone_global_pose(p._head).origin
		var d: Vector3 = skel.global_transform.affine_inverse() * p.sign_at - hp
		d.y = 0.0
		if d.length_squared() > 0.04:
			var yaw: = clampf(atan2(d.x, d.z), - LOOK, LOOK)

			var lw: = w * (1.0 - 0.6 * p.aim_blend) * smoothstep(-0.95, -0.55, cos(atan2(d.x, d.z)))
			for s in p._spine:
				_turn(skel, s, Quaternion(Vector3.UP, yaw * LOOK_SPINE * lw * (1.0 - p.aim_blend) / float(p._spine.size())))
			var rest: = yaw * (1.0 - LOOK_SPINE * (1.0 - p.aim_blend)) * lw
			if p._neck >= 0:
				_turn(skel, p._neck, Quaternion(Vector3.UP, rest * 0.45))
				_turn(skel, p._head, Quaternion(Vector3.UP, rest * 0.55))
			else:
				_turn(skel, p._head, Quaternion(Vector3.UP, rest))



static func arms(p: SoldierPose, skel: Skeleton3D) -> void :
	if p.sign_man == null and p.sign_kind == 0:
		return
	var m: = man(p, skel)
	var w: = weight(p)
	var r: = SignTake.row(p.sign_kind)
	if w > 0.002 and r != null and not p._spine.is_empty():
		var x: = clampf((r.t0 + p.sign_t) * SignTake.FPS, 0.0, float(r.n - 1) - 0.001)
		var f: = int(x)
		var k: = x - float(f)
		var chest_b: int = p._spine[p._spine.size() - 1]
		var dev: = skel.get_bone_global_pose(chest_b).basis.get_rotation_quaternion() * m.rest_chest.inverse()
		for side in 2:
			if r.two or side == m.arm:
				_arm(p, skel, m, r, side, f, k, dev, w)
				m.shown[side] = w
			else:
				m.shown[side] = 0.0
	else:
		m.shown[0] = 0.0
		m.shown[1] = 0.0

	for side in 2:
		if m.from_w[side] <= 0.0:
			continue
		var e: = m.from_w[side]
		e = e * e * (3.0 - 2.0 * e)
		for i: int in range(side * 4, side * 4 + 4):
			if m.bone[i] < 0:
				continue
			var gp: = skel.get_bone_global_pose(m.bone[i])
			var q: = _mix(gp.basis.get_rotation_quaternion(), m.from[i], e, m, i, 8)
			gp.basis = Basis(q)
			skel.set_bone_global_pose(m.bone[i], gp)
			m.last[i] = q


static func _arm(p: SoldierPose, skel: Skeleton3D, m: Man, r: SignTake.Row, side: int, f: int, k: float, dev: Quaternion, 
		w: float) -> void :
	var o: = side * 4
	if m.bone[o + 1] < 0 or m.bone[o + 2] < 0 or m.bone[o + 3] < 0:
		return
	var mir: bool = side == 1 and not r.two
	var base: = 10 if r.two and side == 1 else 6
	var pc: = SignTake.turn(r, 5, f, k)
	var q0: = SignTake.turn(r, base, f, k)
	var q1: = SignTake.turn(r, base + 1, f, k)
	var q2: = SignTake.turn(r, base + 2, f, k)
	var q3: = SignTake.turn(r, base + 3, f, k)
	if mir:
		pc = Quaternion(pc.x, - pc.y, - pc.z, pc.w)
		q0 = Quaternion(q0.x, - q0.y, - q0.z, q0.w)
		q1 = Quaternion(q1.x, - q1.y, - q1.z, q1.w)
		q2 = Quaternion(q2.x, - q2.y, - q2.z, q2.w)
		q3 = Quaternion(q3.x, - q3.y, - q3.z, q3.w)

	var ahead: = dev * Vector3.BACK
	var yaw: = atan2(ahead.x, ahead.z)
	var ride: = RIDE
	if p.aim_blend > 0.002:
		var bore: = p._rifle_x.basis.z
		yaw = lerp_angle(yaw, atan2(bore.x, bore.z), AIMED * p.aim_blend)
		ride *= 1.0 - AIMED * p.aim_blend
	var fr: = Quaternion(Vector3.UP, yaw).slerp(dev * pc.inverse(), ride)
	var s: = Quaternion.IDENTITY
	if r.points:
		s = _onto(p, skel, r, side, mir, fr, SignTake.out_at(r, f, k))
	var s_hand: = s
	if r.lift > 0.0:
		var out: = SignTake.out_at(r, f, k)
		var up: = - r.lift * out * out * (3.0 - 2.0 * out)
		s = Quaternion(Vector3.RIGHT, up) * s
		s_hand = Quaternion(Vector3.RIGHT, up * LIFT_HAND) * s_hand
	if m.bone[o] >= 0:
		_put(skel, m, o, dev * q0 * m.rest[o], w)
	var x: = Vector3.RIGHT if side == 0 else Vector3.LEFT
	var du: = s * (q1 * x)
	var dl: = s * (q2 * x)
	var gu: = fr * s * q1 * m.al_up[side] * m.rest[o + 1]
	var gl: = fr * s * q2 * m.al_lo[side] * m.rest[o + 2]
	if head_on and p._head >= 0:

		var hand: = m.sh[side] + du * m.l1[side] + dl * m.l2[side] + s_hand * (q3 * x) * PALM
		var near: = smoothstep(NEAR.x, NEAR.y, hand.distance_to(m.head_mid))
		if near > 0.001:


			var sp: = skel.get_bone_global_pose(m.bone[o + 1]).origin
			var hp: = skel.get_bone_global_pose(p._head)
			var mid: = hp.origin + (hp.basis.get_rotation_quaternion() * m.head_rest.inverse()) * HEAD_MID
			var off: = (mid - sp) - fr * (m.head_mid - m.sh[side])
			var u0: = fr * du
			var l0: = fr * dl
			var bent: = _bend(u0, l0, m.l1[side], m.l2[side], off.limit_length(NEAR_MOST) * near)
			gu = Quaternion(u0, bent[0]) * gu
			gl = Quaternion(l0, bent[1]) * gl
	_put(skel, m, o + 1, gu, w)
	_put(skel, m, o + 2, gl, w)
	_put(skel, m, o + 3, fr * s_hand * q3 * m.rest[o + 3], w)


static func _put(skel: Skeleton3D, m: Man, i: int, g: Quaternion, w: float) -> void :
	g = g.normalized()
	var gp: = skel.get_bone_global_pose(m.bone[i])
	if w < 0.998:
		g = _mix(gp.basis.get_rotation_quaternion(), g, w, m, i, 0)
	gp.basis = Basis(g)
	skel.set_bone_global_pose(m.bone[i], gp)
	m.last[i] = g



static func _bend(u: Vector3, l: Vector3, l1: float, l2: float, by: Vector3) -> Array[Vector3]:
	var v: = u * l1 + l * l2 + by
	var d: = clampf(v.length(), absf(l1 - l2) + 0.02, (l1 + l2) * 0.985)
	var dir: = v.normalized()
	var a: = (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	var h: = sqrt(maxf(l1 * l1 - a * a, 0.0))
	var pole: = u - dir * u.dot(dir)
	if pole.length_squared() < 0.0004:
		pole = Vector3.DOWN - dir * Vector3.DOWN.dot(dir)
	var e: = dir * a + pole.normalized() * h
	return [e.normalized(), (dir * d - e).normalized()]



static func _onto(p: SoldierPose, skel: Skeleton3D, r: SignTake.Row, side: int, mir: bool, fr: Quaternion, out: float) -> Quaternion:
	if out <= 0.002 and not r.whole:
		return Quaternion.IDENTITY
	var want: = Vector3.ZERO
	if p.sign_kind == SoldierPose.Sign.FLANK_LEFT or p.sign_kind == SoldierPose.Sign.FLANK_RIGHT:

		want = Vector3(0.88, -0.08, 0.46).normalized()
	elif not p.sign_directed and p.sign_kind == SoldierPose.Sign.ENEMY_AHEAD:
		want = Vector3.BACK
	elif p.sign_directed:
		var sh: = skel.get_bone_global_pose(p._arm_up[side]).origin
		var d: Vector3 = skel.global_transform.affine_inverse() * p.sign_at - sh
		if d.length_squared() < 0.04:
			return Quaternion.IDENTITY
		want = fr.inverse() * d.normalized()
		if mir:
			want.x = - want.x
	else:
		return Quaternion.IDENTITY
	var y: = clampf(atan2(want.x, want.z), YAW.x, YAW.y)
	var e: = clampf(asin(clampf(want.y, -1.0, 1.0)), PITCH.x, PITCH.y)


	var k: = out * out * (3.0 - 2.0 * out)
	var qy: = Quaternion(Vector3.UP, (y - atan2(r.aim.x, r.aim.z)) * (1.0 if r.whole else k))
	var d2: = qy * r.aim
	var flat: = Vector3(d2.x, 0.0, d2.z).normalized()
	var qp: = Quaternion(Vector3.UP.cross(flat), - (e - asin(clampf(r.aim.y, -1.0, 1.0))) * k)
	var q: = qp * qy
	return Quaternion(q.x, - q.y, - q.z, q.w) if mir else q





static func _mix(a: Quaternion, b: Quaternion, w: float, m: Man, bone: int, memory: int) -> Quaternion:
	if w <= 0.0:
		return a
	var line: = m.line[bone]
	var da: = a * line
	var db: = b * line
	var d: = db
	if da.dot(db) > -0.9999:
		d = da.slerp(db, w).normalized()
	var qa: = Quaternion(da, d) * a
	var qb: = Quaternion(db, d) * b
	var t: = qb * qa.inverse()
	var ang: = wrapf(2.0 * atan2(t.x * d.x + t.y * d.y + t.z * d.z, t.w), - PI, PI)
	var i: = memory + bone
	if m.twisted[i]:
		ang += TAU * roundf((m.twist[i] - ang) / TAU)
	m.twist[i] = ang
	m.twisted[i] = true
	return (Quaternion(d, ang * w) * qa).normalized()


static func _turn(skel: Skeleton3D, bone: int, q: Quaternion) -> void :
	var gp: = skel.get_bone_global_pose(bone)
	gp.basis = Basis(q) * gp.basis
	skel.set_bone_global_pose(bone, gp)
