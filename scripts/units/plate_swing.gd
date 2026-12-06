class_name PlateSwing
extends SkeletonModifier3D




























static var on: bool = not UserArgs.args.has("--noplateswing")

const FRONT: = "PlateFront"
const BACK: = "PlateBack"



const STIFF: = 62.0
const DAMP: = 3.8


const OUT_MAX: = 1.75
const OUT_MAX_BACK: = 1.05
const ROLL_MAX: = 0.3


const THIGH_SLACK: = 0.14
const THIGH_PUSH: = 0.95
const BACK_SLACK: = 0.1
const BACK_PUSH: = 0.65


const SEAT_FROM: = 0.7
const SEAT_PUSH: = 0.4






const INERTIA: = 0.22
const ACCEL_MAX: = 0.9
const ACCEL_SMOOTH: = 0.06


const STEP: = 1.0 / 120.0
const GAP_MAX: = 0.12

var _skel: Skeleton3D = null
var _ready_bones: = false
var _hips: = -1
var _thigh: = PackedInt32Array()
var _knee: = PackedInt32Array()
var _plates: = PackedInt32Array()


var _local: Array[Transform3D] = []
var _hang: Array[Vector3] = []
var _out: Array[Vector3] = []
var _axis: Array[Vector3] = []
var _front: Array[bool] = []
var _hips_rest_inv: = Basis()
var _pitch: = PackedFloat32Array()
var _pitch_v: = PackedFloat32Array()
var _roll: = PackedFloat32Array()
var _roll_v: = PackedFloat32Array()
var _push_was: = PackedFloat32Array()
var _p_prev: = Vector3.ZERO
var _v_prev: = Vector3.ZERO
var _accel: = Vector3.ZERO
var _primed: = false




static func attach(skel: Skeleton3D) -> PlateSwing:
	if not on or skel == null:
		return null
	if skel.find_bone(FRONT) < 0 and skel.find_bone(BACK) < 0:
		return null
	var s: = PlateSwing.new()
	s.name = "PlateSwing"
	skel.add_child(s)
	return s


func _prepare(skel: Skeleton3D) -> bool:
	_skel = skel
	_hips = skel.find_bone("Hips")
	if _hips < 0:
		return false
	_thigh.clear()
	_knee.clear()


	for side: String in ["Left", "Right"]:
		var t: = skel.find_bone(side + "UpperLeg")
		var k: = skel.find_bone(side + "LowerLeg")
		if t >= 0 and k >= 0:
			_thigh.append(t)
			_knee.append(k)
	var hips_rest: Transform3D = skel.get_bone_global_rest(_hips)
	_hips_rest_inv = hips_rest.basis.inverse()
	for name: String in [FRONT, BACK]:
		var b: = skel.find_bone(name)
		if b < 0:
			continue
		_plates.append(b)
		_local.append(hips_rest.affine_inverse() * skel.get_bone_global_rest(b))
		var out: = Vector3(0.0, 0.0, 1.0) if name == FRONT else Vector3(0.0, 0.0, -1.0)
		var hang: = Vector3(0.0, -1.0, 0.0)

		_hang.append(_hips_rest_inv * hang)
		_out.append(_hips_rest_inv * out)
		_axis.append(_hips_rest_inv * hang.cross(out).normalized())
		_front.append(name == FRONT)
		_pitch.append(0.0)
		_pitch_v.append(0.0)
		_roll.append(0.0)
		_roll_v.append(0.0)
		_push_was.append(0.0)
	return not _plates.is_empty()



static var measure: = false
static var usec: = 0
static var calls: = 0


func _process_modification_with_delta(delta: float) -> void :
	var skel: Skeleton3D = get_skeleton()
	if skel == null:
		return
	if measure:
		var t0: = Time.get_ticks_usec()
		swing(skel, delta)
		usec += Time.get_ticks_usec() - t0
		calls += 1
		return
	swing(skel, delta)




func swing(skel: Skeleton3D, delta: float) -> void :
	if not _ready_bones:
		if not _prepare(skel):
			active = false
			return
		_ready_bones = true
	var hips: Transform3D = skel.get_bone_global_pose(_hips)
	var turn: Basis = hips.basis

	var accel: = Vector3.ZERO
	var dt: float = minf(delta, GAP_MAX)
	if not _primed or delta <= 0.0 or delta > GAP_MAX * 2.0:
		_p_prev = hips.origin
		_v_prev = Vector3.ZERO
		_accel = Vector3.ZERO
		_primed = true
	elif dt > 0.0:
		var v: Vector3 = (hips.origin - _p_prev) / dt
		var raw: Vector3 = (v - _v_prev) / dt * (Soldier.MODEL_SCALE / 9.81) * INERTIA
		if raw.length() > ACCEL_MAX:
			raw = raw.normalized() * ACCEL_MAX
		_accel = _accel.lerp(raw, 1.0 - exp( - dt / ACCEL_SMOOTH))
		accel = _accel
		_p_prev = hips.origin
		_v_prev = v

	var pull: Vector3 = Vector3(0.0, -1.0, 0.0) - accel
	var g: float = clampf(pull.length(), 0.2, 2.5)
	var down: = Vector3(0.0, -1.0, 0.0)

	var thighs: Array[Vector3] = []
	for i: int in _thigh.size():
		var a: Vector3 = skel.get_bone_global_pose(_thigh[i]).origin
		var k: Vector3 = skel.get_bone_global_pose(_knee[i]).origin
		var d: Vector3 = k - a
		if d.length_squared() > 1e-08:
			thighs.append(d.normalized())
	for p: int in _plates.size():
		var hang: Vector3 = (turn * _hang[p]).normalized()
		var out: Vector3 = (turn * _out[p]).normalized()
		var axis: Vector3 = (turn * _axis[p]).normalized()
		var front: bool = _front[p]

		var target: float = _angle_about(hang, pull, axis)
		var roll_target: float = clampf(_angle_about(hang, pull, out), - ROLL_MAX, ROLL_MAX)

		var least: = 0.0
		for t: Vector3 in thighs:
			var lift: float = _angle_about(hang, t, axis)
			if front:
				least = maxf(least, (lift - THIGH_SLACK) * THIGH_PUSH)
			else:
				least = maxf(least, (lift - BACK_SLACK) * BACK_PUSH)


				least = maxf(least, ( - lift - SEAT_FROM) * SEAT_PUSH)
		var out_max: float = OUT_MAX if front else OUT_MAX_BACK
		least = clampf(least, 0.0, out_max)

		var most: float = lerpf(out_max, 0.04, _smooth(0.2, 0.7, out.dot(down)))
		least = minf(least, most)
		var push_rate: float = (least - _push_was[p]) / dt if dt > 0.0 else 0.0
		_push_was[p] = least
		var a_ang: float = _pitch[p]
		var a_vel: float = _pitch_v[p]
		var r_ang: float = _roll[p]
		var r_vel: float = _roll_v[p]
		var left: float = dt
		while left > 1e-06:
			var h: float = minf(STEP, left)
			left -= h
			a_vel += ( - (a_ang - target) * STIFF * g - a_vel * DAMP) * h
			a_ang += a_vel * h
			r_vel += ( - (r_ang - roll_target) * STIFF * g - r_vel * DAMP) * h
			r_ang += r_vel * h
			if a_ang < least:
				a_ang = least
				a_vel = maxf(a_vel, push_rate)
			elif a_ang > most:
				a_ang = most
				a_vel = minf(a_vel, 0.0)
		r_ang = clampf(r_ang, - ROLL_MAX, ROLL_MAX)
		_pitch[p] = a_ang
		_pitch_v[p] = a_vel
		_roll[p] = r_ang
		_roll_v[p] = r_vel

		var base: Transform3D = hips * _local[p]
		var swing: = Basis(axis, a_ang) * Basis(out, r_ang)
		skel.set_bone_global_pose(_plates[p], Transform3D(swing * base.basis, base.origin))




static func _angle_about(from: Vector3, to: Vector3, axis: Vector3) -> float:
	var f: Vector3 = from - axis * axis.dot(from)
	var t: Vector3 = to - axis * axis.dot(to)
	if f.length_squared() < 1e-10 or t.length_squared() < 1e-10:
		return 0.0
	return atan2(axis.dot(f.cross(t)), f.dot(t))


static func _smooth(e0: float, e1: float, x: float) -> float:
	var t: float = clampf((x - e0) / (e1 - e0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)
