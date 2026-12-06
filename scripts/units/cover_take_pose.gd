class_name CoverTakePose
extends RefCounted





































const LEFT: = SoldierPose.LEFT
const RIGHT: = SoldierPose.RIGHT

const AIM_MAX: = 0.7


const UPRIGHT: = Vector2(0.7, 0.9)


const SIGHT_UNDER: = 0.06
const FORE_OVER: = 0.04



const SIGHT_LEFT: = 0.9

const SHARE: = [0.22, 0.3, 0.48]





static func held(p: SoldierPose, skel: Skeleton3D) -> Transform3D:
	if p.cover_take_rifle_ok:
		var ch: = _chest(p, skel)
		if ch >= 0:
			return _in_reach(p, skel, _under_head(p, skel, skel.get_bone_global_pose(ch) * p.cover_take_rifle))
	var hr: = skel.get_bone_global_pose(p._hand[RIGHT])
	var hl: = skel.get_bone_global_pose(p._hand[LEFT]).origin
	if not p._k_sock_ok:
		p._k_sock = _game_grip(p, skel)
		p._k_sock_ok = true
	var x: = hr * p._k_sock
	var lw: = clampf(p.cover_take_left, 0.0, 1.0)
	if lw > 0.002:
		var two: = p._rifle_from_hands(skel, hr.origin, hl)
		var bore: = two.basis.z.normalized()
		var tw: = lw * (1.0 - smoothstep(UPRIGHT.x, UPRIGHT.y, absf(bore.dot(Vector3.UP))))
		if tw > 0.002:
			x = x.interpolate_with(two, tw)
		if tw > 0.98:
			p._k_sock = hr.affine_inverse() * two
	var aw: = clampf(p.cover_take_aim, 0.0, 1.0)
	if aw > 0.002 and p._head >= 0:
		var head: = skel.get_bone_global_pose(p._head)



		if p.cover_take_left_raw > SIGHT_LEFT and (p._k_sight_live or not p._k_sight_ok):
			var sighted: = _sighted(p, skel, hl)
			if sighted != Transform3D.IDENTITY:
				p._k_sight = head.affine_inverse() * sighted
				p._k_sight_ok = true
				if aw >= 0.98:
					p._k_sight_live = false
		if p._k_sight_ok:
			x = x.interpolate_with(head * p._k_sight, aw * p._k_sight_w)
	elif aw <= 0.002:


		p._k_sight_live = true
		p._k_sight_ok = false
	return x












const MUZZLE_Z: = 0.7
const HEAD_CLEAR: = 0.18
const OVER_HEAD: = Vector2(0.6, 0.9)


static func _under_head(p: SoldierPose, skel: Skeleton3D, x: Transform3D) -> Transform3D:
	if p._head < 0:
		return x
	var head: = skel.get_bone_global_pose(p._head).origin
	var grip: = x * p.grip_r
	var muzzle: = x * Vector3(0.0, 0.0, MUZZLE_Z)
	var top: = head.y + HEAD_CLEAR
	if muzzle.y <= top:
		return x
	var near: = (1.0 - smoothstep(OVER_HEAD.x, OVER_HEAD.y, Vector2(muzzle.x - head.x, muzzle.z - head.z).length()))\
	* (1.0 - clampf(p.cover_take_aim, 0.0, 1.0))
	if near <= 0.002:
		return x
	var v: = muzzle - grip
	var length: = v.length()
	if length < 0.1:
		return x
	var elev: = atan2(v.y, Vector2(v.x, v.z).length())
	var want: = asin(clampf((top - grip.y) / length, -1.0, 1.0))
	if want >= elev:
		return x
	var axis: = v.cross(Vector3.UP)
	if axis.length_squared() < 1e-06:
		axis = x.basis.x
	var rot: = Basis(axis.normalized(), - (elev - want) * near)
	return Transform3D(rot * x.basis, grip + rot * (x.origin - grip))









const REACH: = 0.97


const REACH_KNEE: = 0.06


static func _in_reach(p: SoldierPose, skel: Skeleton3D, x: Transform3D) -> Transform3D:
	var lw: = clampf(p.cover_take_left_raw, 0.0, 1.0)
	if lw <= 0.002 or p._arm_up.size() <= LEFT or p._arm_up[LEFT] < 0\
	or p._arm_lo[LEFT] < 0 or p._hand[LEFT] < 0:
		return x
	var sh: = skel.get_bone_global_pose(p._arm_up[LEFT]).origin
	var el: = skel.get_bone_global_pose(p._arm_lo[LEFT]).origin
	var wr: = skel.get_bone_global_pose(p._hand[LEFT]).origin
	var reach: = (sh.distance_to(el) + el.distance_to(wr)) * REACH
	var grip: = x * p.grip_r
	var fore: = x * p.grip_l
	var d: = fore.distance_to(sh)
	var r0: = reach - REACH_KNEE
	if d <= r0:
		return x


	var keep: = r0 + REACH_KNEE * (1.0 - exp( - (d - r0) / REACH_KNEE))
	var a: = fore - grip
	var b: = sh - grip
	var la: = a.length()
	var lb: = b.length()
	if la < 0.05 or lb < 0.05:
		return x
	var now: = a.angle_to(b)
	var want: = acos(clampf((la * la + lb * lb - keep * keep) / (2.0 * la * lb), -1.0, 1.0))
	var axis: = a.cross(b)
	if want >= now or axis.length_squared() < 1e-08:
		return x
	var rot: = Basis(axis.normalized(), (now - want) * lw)
	return Transform3D(rot * x.basis, grip + rot * (x.origin - grip))






static func _soft_reach(shoulder: Vector3, elbow: Vector3, wrist: Vector3, target: Vector3) -> Vector3:
	var reach: = (shoulder.distance_to(elbow) + elbow.distance_to(wrist)) * REACH
	var v: = target - shoulder
	var d: = v.length()
	var r0: = reach - REACH_KNEE
	if d <= r0 or d < 0.001:
		return target
	return shoulder + v / d * (r0 + REACH_KNEE * (1.0 - exp( - (d - r0) / REACH_KNEE)))


static func _chest(p: SoldierPose, skel: Skeleton3D) -> int:
	if p._k_chest == -2:


		p._k_chest = skel.find_bone("UpperChest")
		if p._k_chest < 0:
			p._k_chest = skel.find_bone("Chest")
	return p._k_chest




static func _sighted(p: SoldierPose, skel: Skeleton3D, hl: Vector3) -> Transform3D:
	if p._head < 0:
		return Transform3D.IDENTITY
	var eye: = skel.get_bone_global_pose(p._head).origin - Vector3.UP * SIGHT_UNDER
	var b: = hl + Vector3.UP * FORE_OVER - eye
	if b.length_squared() < 0.01:
		return Transform3D.IDENTITY
	var basis: = Basis.looking_at( - b.normalized(), Vector3.UP)
	return Transform3D(basis, hl - basis * p.grip_l)




static func _game_grip(p: SoldierPose, skel: Skeleton3D) -> Transform3D:
	var turned: = p._turned_r
	if not p._turned_ok:
		var rest_r: = skel.get_bone_global_rest(p._hand[RIGHT]).basis
		turned = (p.grip_r_turn * rest_r).orthonormalized()
	var inv: = turned.inverse()
	return Transform3D(inv, - (inv * p.grip_r))



static func aim(p: SoldierPose, skel: Skeleton3D) -> void :
	if p._spine.is_empty() or p.rifle_node == null or p.aim_target == Vector3.ZERO:
		return
	var x: = held(p, skel)
	var bore: = x.basis.z.normalized()
	var muzzle: = x.origin + bore * 0.6
	var want: Vector3 = skel.global_transform.affine_inverse() * p.aim_target - muzzle
	if want.length_squared() < 0.25:
		return
	want = want.normalized()
	var axis: = bore.cross(want)
	var s: = axis.length()
	if s < 1e-05:
		return
	var angle: = atan2(s, bore.dot(want))
	angle = minf(angle, AIM_MAX) * clampf(p.cover_take_aim, 0.0, 1.0)
	axis /= s
	var turn: = Quaternion(axis, angle)



	var fire: = clampf(p.cover_take_fire, 0.0, 1.0)
	if fire > 0.002 and p._k_aim_ok:
		turn = turn.slerp(p._k_aim_q, fire)
	elif fire <= 0.002:
		p._k_aim_q = turn
		p._k_aim_ok = true
	var a: = turn.get_angle()
	if a < 1e-05:
		return
	var ax: = turn.get_axis().normalized()
	for k in p._spine.size():
		var share: float = SHARE[k] if k < SHARE.size() else 0.3
		p._rotate_global(skel, p._spine[k], ax, a * share)




static func rifle(p: SoldierPose, skel: Skeleton3D) -> void :
	if p.rifle_node == null or p._hand.size() <= RIGHT or p._hand[RIGHT] < 0\
	or p._hand[LEFT] < 0:
		return
	var x: = held(p, skel)
	var w: = clampf(p.cover_take_w, 0.0, 1.0)


	var out: = _keep_out(p, skel, x if w >= 0.998 else p._rifle_x.interpolate_with(x, w))
	p.uncleared_x = out
	p.cleared_x = out
	p._rifle_x = out
	p.rifle_node.transform = out



























const PUSH_SAMPLES: = 5

static var clear_on: = not UserArgs.args.has("--nocoverclear")
const PUSH_MARGIN: = 0.025
const PUSH_MAX: = 0.3
const PUSH_FOLLOW: = 3.0
const PUSH_W: = 25.0
const PUSH_HAND_OVER: = 0.01


static func _keep_out(p: SoldierPose, skel: Skeleton3D, x: Transform3D) -> Transform3D:
	if not clear_on:
		return x
	var gt: = skel.global_transform
	var want: = _push_need(p, skel, x)
	var dt: = p._t - p.cover_take_push_t
	p.cover_take_push_t = p._t
	var push: = p.cover_take_push
	if dt < 0.0 or dt > 0.25:

		push = want
		p.cover_take_push_v = Vector3.ZERO
		p.cover_take_push_want = want
	elif dt > 0.0 and (want != Vector3.ZERO or push != Vector3.ZERO\
	or p.cover_take_push_v != Vector3.ZERO):


		var to: = want
		var held: = 0
		var coming: = false
		for a in 3:
			if absf(want[a]) > absf(push[a]) + PUSH_HAND_OVER:
				coming = true
		if coming:
			for a in 3:
				if absf(want[a]) < absf(push[a]):
					to[a] = push[a]
					held |= 1 << a

		var u: = ((to - p.cover_take_push_want) / dt).limit_length(PUSH_FOLLOW)
		for a in 3:
			if held & (1 << a):
				u[a] = 0.0

		var y: = push - (to - u * dt)
		var yv: = p.cover_take_push_v - u
		var e: = exp( - PUSH_W * dt)
		var c: = yv + PUSH_W * y
		push = to + (y + c * dt) * e
		p.cover_take_push_v = u + (yv - PUSH_W * c * dt) * e
		p.cover_take_push_want = to
		if to == Vector3.ZERO and push.length() < 0.0005\
		and p.cover_take_push_v.length() < 0.01:
			push = Vector3.ZERO
			p.cover_take_push_v = Vector3.ZERO
	p.cover_take_push = push
	if push == Vector3.ZERO:
		return x
	return Transform3D(x.basis, x.origin + gt.basis.inverse() * push)





static func _push_need(p: SoldierPose, skel: Skeleton3D, x: Transform3D) -> Vector3:
	if p.mass_boxes.is_empty():
		return Vector3.ZERO
	var gt: = skel.global_transform
	var a: Vector3 = gt * (x * p.grip_r)
	var b: Vector3 = gt * (x * p.muzzle_local)


	var reach: = AABB(a, Vector3.ZERO).expand(b).grow(PUSH_MARGIN)
	var near: = false
	for box in p.mass_boxes:
		if (box as AABB).intersects(reach):
			near = true
			break
	if not near:
		return Vector3.ZERO
	var bore: = (b - a).normalized()
	var push: = Vector3.ZERO
	for _pass in 3:
		var worst: = Vector3.ZERO
		for k in PUSH_SAMPLES:
			var wq: Vector3 = a.lerp(b, float(k + 1) / float(PUSH_SAMPLES)) + push
			for box in p.mass_boxes:
				var out: = _exit_of((box as AABB).grow(PUSH_MARGIN), wq, bore)
				if out.length_squared() > worst.length_squared():
					worst = out
		if worst == Vector3.ZERO:
			break
		push += worst
	return push.limit_length(PUSH_MAX)





static func _exit_of(box: AABB, q: Vector3, bore: Vector3) -> Vector3:
	if not box.has_point(q):
		return Vector3.ZERO
	var e: = box.end
	var best: = Vector3(0.0, e.y - q.y, 0.0)
	for c: Vector3 in [Vector3(box.position.x - q.x, 0.0, 0.0), Vector3(e.x - q.x, 0.0, 0.0), 
			Vector3(0.0, 0.0, box.position.z - q.z), Vector3(0.0, 0.0, e.z - q.z)]:
		if c.normalized().dot(bore) > 0.3:
			continue
		if c.length_squared() < best.length_squared():
			best = c
	return best






static func hands(p: SoldierPose, skel: Skeleton3D) -> void :
	var w: = clampf(p.cover_take_w, 0.0, 1.0)


	var lw: = smoothstep(0.0, 1.0, clampf(p.cover_take_left, 0.0, 1.0)) * w



	var rw: = clampf(p.cover_take_aim, 0.0, 1.0) * p._k_sight_w if p._k_sight_ok else 0.0
	var rpos: = 1.0 if rw > 0.002 else 0.0
	if p.cover_take_rifle_ok:


		rw = w
		rpos = w
	if p._arm_up.size() <= RIGHT:
		return
	for side: int in [LEFT, RIGHT]:
		var sw: = lw if side == LEFT else rpos
		var target: = p._rifle_x * (p.grip_l if side == LEFT else p.grip_r)
		if side == LEFT and p.cover_take_rifle_ok:




			var ch: = _chest(p, skel)
			if ch >= 0:
				var off: = skel.get_bone_global_pose(ch) * p.cover_take_left_at
				target = off.lerp(target, lw / maxf(w, 0.001))
				sw = w
		if sw <= 0.002 or p._arm_up[side] < 0 or p._arm_lo[side] < 0:
			continue
		var shoulder: = skel.get_bone_global_pose(p._arm_up[side]).origin
		var elbow: = skel.get_bone_global_pose(p._arm_lo[side]).origin
		if p.cover_take_rifle_ok and p._hand[side] >= 0:
			target = _soft_reach(shoulder, elbow, skel.get_bone_global_pose(p._hand[side]).origin, target)
		p._solve_arm_to(skel, side, target, elbow - (shoulder + target) * 0.5, sw)
	if lw > 0.002 or rw > 0.002:
		p._close_hands(skel, p._rifle_x, rw, lw)






static func turn(p: SoldierPose, skel: Skeleton3D) -> void :
	if p._hips < 0:
		return
	var k: = clampf(p.cover_take_w, 0.0, 1.0)



	if p.cover_take_hips_ok and k > 0.98 and p.cover_take_cb != null:
		var q: Quaternion = p.cover_take_cb.hips_drawn()
		if q.is_normalized():
			skel.set_bone_pose_rotation(p._hips, q)
	var r: = Basis(Vector3.UP, p.cover_take_yaw * k)
	var hp: = skel.get_bone_global_pose(p._hips)
	hp.basis = r * hp.basis



	hp.origin = Basis(Vector3.UP, wrapf(p.cover_take_yaw, - PI, PI) * k) * hp.origin

	if p.cover_take_draw != Vector3.ZERO:
		hp.origin += skel.global_transform.basis.inverse() * (p.cover_take_draw * k)
	skel.set_bone_global_pose(p._hips, hp)
