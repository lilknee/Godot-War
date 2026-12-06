class_name AerialSway
extends RefCounted


















const HZ: = [2.1, 2.45, 1.85]

const ZETA: = 0.12

const LEAN: = 0.014



const ACC_MAX: = 30.0
const SMOOTH: = 0.05

const MAX: = 0.3

static var on: = not UserArgs.args.has("--noaerialsway")

var vehicle: Vehicle
var whips: Array[Node3D] = []
var _th: Array[Vector2] = []
var _w: Array[Vector2] = []
var _acc: Array[Vector2] = []
var _feet: Array[Vector3] = []
var _vel: Array[Vector3] = []
var _primed: = false
var _asleep: = false



static func make(v: Vehicle, turret: Node3D) -> AerialSway:
	if not on or turret == null:
		return null
	var ws: Array[Node3D] = []
	for n in ["AerialL", "AerialR", "AerialC"]:
		var w: = turret.get_node_or_null(n) as Node3D
		if w != null:
			ws.append(w)
	if ws.is_empty():
		return null
	var s: = AerialSway.new()
	s.vehicle = v
	s.whips = ws
	for i in ws.size():
		s._th.append(Vector2.ZERO)
		s._w.append(Vector2.ZERO)
		s._acc.append(Vector2.ZERO)
		s._feet.append(Vector3.ZERO)
		s._vel.append(Vector3.ZERO)
	return s



func tick(delta: float) -> void :
	if delta <= 0.0 or not whips[0].is_inside_tree():
		return
	if not _primed:
		for i in whips.size():
			_feet[i] = whips[i].global_position
			_vel[i] = Vector3.ZERO
		_primed = true
		return
	var still: = true
	for i in whips.size():
		var wn: = whips[i]
		var foot: = wn.global_position
		var vel: = (foot - _feet[i]) / delta
		_feet[i] = foot
		var acc: = (vel - _vel[i]) / delta
		_vel[i] = vel
		if vel.length_squared() > 0.0001 or acc.length_squared() > 0.01:
			still = false
		if acc.length() > ACC_MAX:
			acc = acc.normalized() * ACC_MAX

		var a: Vector3 = wn.get_parent().global_transform.basis.inverse() * acc
		_acc[i] = _acc[i].lerp(Vector2(a.x, a.z), clampf(delta / SMOOTH, 0.0, 1.0))
	if still and _asleep:
		return
	var settled: = true
	for i in whips.size():
		var om: float = TAU * float(HZ[i])


		var eq: = Vector2( - LEAN * _acc[i].y, LEAN * _acc[i].x)
		var th: = _th[i]
		var w: = _w[i]
		w += (om * om * (eq - th) - 2.0 * ZETA * om * w) * delta
		th = (th + w * delta).limit_length(MAX)
		_th[i] = th
		_w[i] = w
		whips[i].rotation = Vector3(th.x, 0.0, th.y)
		if th.length_squared() > 1e-06 or w.length_squared() > 1e-05:
			settled = false
	_asleep = still and settled
	if _asleep:
		for i in whips.size():
			_th[i] = Vector2.ZERO
			_w[i] = Vector2.ZERO
			whips[i].rotation = Vector3.ZERO
