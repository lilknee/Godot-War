class_name DuckAnim
extends RefCounted

























































































const TAKE: = "mixamo_com"
const SOURCE: = "res://Assets/bomb shock/flinch/Ducking.fbx"




const SAMPLES: = 41


const AUTHORED: = 0
const MIRROR: = 1



const SPINE: Array[String] = ["Spine", "Chest", "UpperChest", "Neck", "Head"]


const ARM: Array[String] = ["LeftShoulder", "LeftUpperArm", "LeftLowerArm", "LeftHand"]


const FEET: Array[String] = ["LeftFoot", "RightFoot"]





const OPEN_BEFORE: = 0.03


const ONSET_DEG: = 1.2


const BOTTOM_SHARE: = 0.94



class Clip extends RefCounted:
	var anim: Animation = null


	var open_t: = 0.0
	var onset_t: = 0.0
	var bottom_t: = 0.0
	var end_t: = 0.0



	var drop: = 0.0
	var head_drop: = 0.0

	var turn: = 0.0

	var step: = 0.0

	var step_foot: = 1

	var fold: = 0.0

	var shield_peak_t: = 0.0




	var lean0: = 0.0


	var reach0: = 0.0

	var stance0: = 0.0


	var hips_move: Array = [PackedVector3Array(), PackedVector3Array()]
	var hips_yaw: Array = [PackedFloat32Array(), PackedFloat32Array()]
	var hips_swing: Array = [[], []]


	var hips_pitch: Array = [PackedFloat32Array(), PackedFloat32Array()]
	var foot_move: Array = [[PackedVector3Array(), PackedVector3Array()], 
		[PackedVector3Array(), PackedVector3Array()]]
	var foot_turn: Array = [[[], []], [[], []]]
	var spine: Array = [[[], [], [], [], []], [[], [], [], [], []]]
	var arm: Array = [[[], [], [], []], [[], [], [], []]]
	var lift: Array = [PackedFloat32Array(), PackedFloat32Array()]


	var sink: = PackedFloat32Array()


	func coord(t: float) -> float:
		var span: = maxf(end_t - open_t, 0.001)
		return clampf((t - open_t) / span, 0.0, 1.0) * float(sink.size() - 1)



	func time_at(clock: float, delay: float, rate: float) -> float:
		return clampf(open_t + maxf(clock - delay, 0.0) * rate, open_t, end_t)

	func spent_after(delay: float, rate: float) -> float:
		return delay + (end_t - open_t) / maxf(rate, 0.01)

	func hips_move_at(side: int, x: float) -> Vector3:
		return _v(hips_move[side], x)

	func hips_yaw_at(side: int, x: float) -> float:
		return _f(hips_yaw[side], x)

	func hips_swing_at(side: int, x: float) -> Quaternion:
		return _q(hips_swing[side], x)

	func hips_pitch_at(side: int, x: float) -> float:
		return _f(hips_pitch[side], x)

	func foot_move_at(side: int, foot: int, x: float) -> Vector3:
		return _v(foot_move[side][foot], x)

	func foot_turn_at(side: int, foot: int, x: float) -> Quaternion:
		return _q(foot_turn[side][foot], x)

	func spine_at(side: int, bone: int, x: float) -> Quaternion:
		return _q(spine[side][bone], x)

	func arm_at(side: int, bone: int, x: float) -> Quaternion:
		return _q(arm[side][bone], x)

	func lift_at(side: int, x: float) -> float:
		return _f(lift[side], x)

	func sink_at(x: float) -> float:
		return _f(sink, x)

	static func _f(a: PackedFloat32Array, x: float) -> float:
		var i: = int(x)
		if i >= a.size() - 1:
			return a[a.size() - 1]
		return lerpf(a[i], a[i + 1], x - float(i))

	static func _v(a: PackedVector3Array, x: float) -> Vector3:
		var i: = int(x)
		if i >= a.size() - 1:
			return a[a.size() - 1]
		return a[i].lerp(a[i + 1], x - float(i))

	static func _q(a: Array, x: float) -> Quaternion:
		var i: = int(x)
		if i >= a.size() - 1:
			return a[a.size() - 1]
		var q0: Quaternion = a[i]
		return q0.slerp(a[i + 1], x - float(i))


static var _summary: = "no duck"




static func summary() -> String:
	return _summary


static func build() -> Clip:
	var c: = _prepare()
	if c == null:
		_summary = "no duck"
	else:
		_summary = "duck %.2f s, drop %.2f, turn %.0f deg" % [
			c.end_t - c.open_t, c.drop, rad_to_deg(c.turn)]
	return c


static func _prepare() -> Clip:
	var lib: = load(SOURCE) as AnimationLibrary
	if lib == null:
		push_error("duck: cannot load " + SOURCE)
		return null
	if not lib.has_animation(TAKE):
		push_error("duck: '%s' has no take '%s'" % [SOURCE, TAKE])
		return null
	var skel: = VaultAnim._rig()
	if skel == null:
		return null
	var c: = Clip.new()
	c.anim = lib.get_animation(TAKE)
	var rig: = _Rig.new(skel, c.anim)
	for name in ["Hips", "LeftUpperLeg", "RightUpperLeg"] + SPINE + ARM + FEET:
		if skel.find_bone(name) < 0:
			push_error("duck: the rig has no bone '%s'" % name)
			return null


	var coarse: = 61
	var hips: = skel.find_bone("Hips")
	var first: Array = rig.pose(0.0)
	var drops: = PackedFloat32Array()
	drops.resize(coarse)
	var deepest: = 0.0
	c.onset_t = -1.0
	for k in coarse:
		var t: = c.anim.length * float(k) / float(coarse - 1)
		var g: Array = rig.pose(t)
		var d: float = (first[hips] as Transform3D).origin.y - (g[hips] as Transform3D).origin.y
		drops[k] = d
		deepest = maxf(deepest, d)
		if c.onset_t < 0.0 and rig.moved_deg(first, g) >= ONSET_DEG:
			c.onset_t = t
	if c.onset_t < 0.0 or deepest < 0.05:
		push_error("duck: '%s' never goes down (drop %.3f)" % [SOURCE, deepest])
		return null
	c.open_t = maxf(c.onset_t - OPEN_BEFORE, 0.0)
	c.end_t = c.anim.length
	c.bottom_t = c.end_t
	for k in coarse:
		if drops[k] >= deepest * BOTTOM_SHARE:
			c.bottom_t = c.anim.length * float(k) / float(coarse - 1)
			break


	var fwd: = []
	for k in SAMPLES:
		fwd.append(rig.pose(lerpf(c.open_t, c.end_t, float(k) / float(SAMPLES - 1))))
	var align: = Transform3D(Basis(Vector3.UP, - rig.facing(fwd[0])), Vector3.ZERO)
	for k in SAMPLES:
		var g: Array = fwd[k]
		for i in g.size():
			g[i] = align * g[i]
	var sides: = [fwd, rig.mirror(fwd)]
	for s in 2:
		_bake(c, rig, s, sides[s])
	_measure(c, rig, fwd)
	return c






static func _bake(c: Clip, rig: _Rig, side: int, g: Array) -> void :
	var hips: = rig.bone("Hips")
	var chest: = rig.bone("UpperChest")
	var hand: = rig.bone("LeftHand")
	var feet: = [rig.bone(FEET[0]), rig.bone(FEET[1])]
	var g0: Array = g[0]
	var h0: Transform3D = g0[hips]
	var hips_inv: = h0.basis.orthonormalized().inverse()
	var spine0: Array[Quaternion] = []
	for name in SPINE:
		spine0.append(rig.local_q(g0, rig.bone(name)).inverse())
	var feet0: Array[Transform3D] = [g0[feet[0]], g0[feet[1]]]
	var reach0: = _hand_in_chest(g0, chest, hand)

	var move: = PackedVector3Array()
	var yaws: = PackedFloat32Array()
	var swings: Array[Quaternion] = []
	var pitches: = PackedFloat32Array()
	var fmove: = [PackedVector3Array(), PackedVector3Array()]
	var fturn: = [[], []]
	var sp: = [[], [], [], [], []]
	var ar: = [[], [], [], []]
	var reach: = PackedFloat32Array()
	var sink: = PackedFloat32Array()
	for k in SAMPLES:
		var gk: Array = g[k]
		var hk: Transform3D = gk[hips]
		move.append(hk.origin - h0.origin)
		var turn: = (hk.basis.orthonormalized() * hips_inv).get_rotation_quaternion()
		var yaw: = wrapf(2.0 * atan2(turn.y, turn.w), - PI, PI)
		yaws.append(yaw)


		var swing: = (Quaternion(Vector3.UP, yaw).inverse() * turn).normalized()
		swings.append(swing)

		pitches.append(2.0 * atan2(swing.x, swing.w))
		for f in 2:
			var fk: Transform3D = gk[feet[f]]
			var fm: PackedVector3Array = fmove[f]
			fm.append(fk.origin - feet0[f].origin)
			fmove[f] = fm
			fturn[f].append((fk.basis.orthonormalized()
				* feet0[f].basis.orthonormalized().inverse()).get_rotation_quaternion())
		for b in SPINE.size():
			sp[b].append((spine0[b] * rig.local_q(gk, rig.bone(SPINE[b]))).normalized())
		for b in ARM.size():
			ar[b].append(rig.local_q(gk, rig.bone(ARM[b])))
		reach.append(_hand_in_chest(gk, chest, hand).distance_to(reach0))
		sink.append(h0.origin.y - hk.origin.y)






	var far: = 0.0
	for k in SAMPLES:
		far = maxf(far, reach[k])
	var lift: = PackedFloat32Array()
	var run: = 0.0
	for k in SAMPLES:
		run = maxf(run, reach[k])
		lift.append(clampf(run / maxf(far * 0.9, 0.001), 0.0, 1.0))

	c.hips_move[side] = move
	c.hips_yaw[side] = yaws
	c.hips_swing[side] = swings
	c.hips_pitch[side] = pitches
	c.foot_move[side] = fmove
	c.foot_turn[side] = fturn
	c.spine[side] = sp
	c.arm[side] = ar
	c.lift[side] = lift
	if side == AUTHORED:
		var deep: = 0.0
		for k in SAMPLES:
			deep = maxf(deep, sink[k])
		c.drop = deep
		var run2: = 0.0
		for k in SAMPLES:
			run2 = maxf(run2, sink[k])
			sink[k] = run2 / maxf(deep, 0.001)
		c.sink = sink


static func _hand_in_chest(g: Array, chest: int, hand: int) -> Vector3:
	var ch: Transform3D = g[chest]
	return ch.basis.orthonormalized().inverse() * ((g[hand] as Transform3D).origin - ch.origin)


static func _measure(c: Clip, rig: _Rig, g: Array) -> void :
	var head: = rig.bone("Head")
	var hips: = rig.bone("Hips")
	var chest: = rig.bone("UpperChest")
	var last: Array = g[SAMPLES - 1]
	var first: Array = g[0]
	c.head_drop = (first[head] as Transform3D).origin.y - (last[head] as Transform3D).origin.y
	c.turn = (c.hips_yaw[AUTHORED] as PackedFloat32Array)[SAMPLES - 1]
	var best: = 0.0
	for f in 2:
		var moves: PackedVector3Array = c.foot_move[AUTHORED][f]
		for k in SAMPLES:
			var flat: = Vector2(moves[k].x, moves[k].z).length()
			if flat > best:
				best = flat
				c.step_foot = f
	c.step = best
	var up: = ((last[head] as Transform3D).origin - (last[hips] as Transform3D).origin).normalized()
	c.fold = acos(clampf(up.y, -1.0, 1.0))
	var h0: Vector3 = (first[hips] as Transform3D).origin
	var c0: Vector3 = (first[chest] as Transform3D).origin
	var lf: Vector3 = (first[rig.bone(FEET[0])] as Transform3D).origin
	var rf: Vector3 = (first[rig.bone(FEET[1])] as Transform3D).origin
	c.lean0 = atan2(c0.z - h0.z, c0.y - h0.y)
	c.reach0 = h0.y - minf(lf.y, rf.y)
	c.stance0 = Vector2(lf.x - rf.x, lf.z - rf.z).length()
	var hand: = rig.bone("LeftHand")
	var top: = - INF
	for k in SAMPLES:
		var gk: Array = g[k]
		var above: float = (gk[hand] as Transform3D).origin.y - (gk[chest] as Transform3D).origin.y
		if above > top:
			top = above
			c.shield_peak_t = lerpf(c.open_t, c.end_t, float(k) / float(SAMPLES - 1))









class _Rig extends RefCounted:
	var n: = 0
	var parent: = PackedInt32Array()
	var rest: Array[Transform3D] = []
	var rot: = PackedInt32Array()
	var pos: = PackedInt32Array()
	var partner: = PackedInt32Array()
	var names: = {}
	var anim: Animation = null
	var ms: = 1.0

	func _init(skel: Skeleton3D, a: Animation) -> void :
		anim = a
		ms = skel.motion_scale
		n = skel.get_bone_count()
		parent.resize(n)
		rot.resize(n)
		pos.resize(n)
		partner.resize(n)
		rest.resize(n)
		for i in n:
			parent[i] = skel.get_bone_parent(i)
			rest[i] = skel.get_bone_rest(i)
			rot[i] = -1
			pos[i] = -1
			names[skel.get_bone_name(i)] = i
		for i in n:
			var name: = skel.get_bone_name(i)
			var other: = name
			if name.contains("Left"):
				other = name.replace("Left", "Right")
			elif name.contains("Right"):
				other = name.replace("Right", "Left")
			partner[i] = int(names.get(other, i))
		for tr in a.get_track_count():
			var i: int = names.get(str(a.track_get_path(tr)).get_slice(":", 1), -1)
			if i < 0:
				continue
			match a.track_get_type(tr):
				Animation.TYPE_ROTATION_3D:
					rot[i] = tr
				Animation.TYPE_POSITION_3D:
					pos[i] = tr

	func bone(name: String) -> int:
		return int(names.get(name, -1))

	func pose(t: float) -> Array:
		var out: Array = []
		out.resize(n)
		for i in n:
			var lt: = rest[i]
			if rot[i] >= 0:
				lt.basis = Basis(anim.rotation_track_interpolate(rot[i], t).normalized())
			if pos[i] >= 0:
				lt.origin = anim.position_track_interpolate(pos[i], t) * ms
			var p: = parent[i]
			out[i] = (out[p] * lt) if p >= 0 else lt
		return out


	func local_q(g: Array, i: int) -> Quaternion:
		var b: Basis = (g[i] as Transform3D).basis.orthonormalized()
		var p: = parent[i]
		if p >= 0:
			b = (g[p] as Transform3D).basis.orthonormalized().inverse() * b
		return b.get_rotation_quaternion()



	func facing(g: Array) -> float:
		var l: Vector3 = (g[bone("LeftUpperLeg")] as Transform3D).origin
		var r: Vector3 = (g[bone("RightUpperLeg")] as Transform3D).origin
		var ahead: = (l - r).cross(Vector3.UP)
		return atan2(ahead.x, ahead.z)


	func moved_deg(a: Array, b: Array) -> float:
		var acc: = 0.0
		var cnt: = 0
		for i in n:
			if rot[i] < 0:
				continue
			var qa: = local_q(a, i)
			var qb: = local_q(b, i)
			acc += rad_to_deg(qa.angle_to(qb))
			cnt += 1
		return acc / maxf(float(cnt), 1.0)








	func mirror(g: Array) -> Array:
		var m: = Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1))
		var g0: Array = g[0]
		var out: = []
		for k in g.size():
			var gk: Array = g[k]
			var mk: Array = []
			mk.resize(n)
			for i in n:
				var j: = partner[i]
				var a0: Transform3D = g0[i]
				var j0: Transform3D = g0[j]
				var jk: Transform3D = gk[j]
				var dev: = jk.basis.orthonormalized() * j0.basis.orthonormalized().inverse()
				var b: = (m * dev * m).orthonormalized() * a0.basis
				mk[i] = Transform3D(b, a0.origin + m * (jk.origin - j0.origin))
			out.append(mk)
		return out
