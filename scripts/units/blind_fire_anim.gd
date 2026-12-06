class_name BlindFireAnim
extends RefCounted


const STANDING: Animation = preload("res://Assets/animations/blindfire/blindfire_standing.tres")
const KNEELING: Animation = preload("res://Assets/animations/blindfire/blindfire_kneeling.tres")
const RECOIL: Animation = preload("res://Assets/animations/blindfire/blindfire_recoil.tres")
const OLD_STANDING: Animation = preload("res://Assets/animations/blindfire/legacy/blindfire_standing.tres")
const OLD_KNEELING: Animation = preload("res://Assets/animations/blindfire/legacy/blindfire_kneeling.tres")
const OLD_RECOIL: Animation = preload("res://Assets/animations/blindfire/legacy/blindfire_recoil.tres")
static var body_recoil: = not UserArgs.args.has("--noblindbody")
const LENGTH: = 6.0
static var enabled: = not UserArgs.args.has("--noblindanim")

static func channel(track: int, time: float, low: float) -> Vector3:
	var t: = fposmod(time, LENGTH)
	var a: Vector3 = (STANDING if body_recoil else OLD_STANDING).value_track_interpolate(track, t)
	if low <= 0.001:
		return a
	var b: Vector3 = (KNEELING if body_recoil else OLD_KNEELING).value_track_interpolate(track, t)
	return a.lerp(b, low)

static func kick(track: int, age: float) -> Vector3:
	var clip: = RECOIL if body_recoil else OLD_RECOIL
	if age < 0.0 or age >= clip.length:
		return Vector3.ZERO
	return clip.value_track_interpolate(track, age)








const KICK_HZ: = 120.0
static var _kick_samples: Array = []
static var _kick_n: = 0


static func _bake_kick() -> void :
	_kick_samples.clear()
	_kick_n = int(ceil(RECOIL.length * KICK_HZ)) + 1
	for track in 6:
		var arr: = PackedVector3Array()
		arr.resize(_kick_n)
		for i in _kick_n:
			var t: = minf(float(i) / KICK_HZ, RECOIL.length)
			arr[i] = RECOIL.value_track_interpolate(track, t) if track < RECOIL.get_track_count()\
			else Vector3.ZERO
		_kick_samples.append(arr)



static func kick_fast(track: int, age: float) -> Vector3:
	if age < 0.0 or age >= RECOIL.length or track < 0 or track >= 6:
		return Vector3.ZERO
	if _kick_samples.is_empty():
		_bake_kick()
	var x: = age * KICK_HZ
	var i: = int(x)
	if i >= _kick_n - 1:
		return _kick_samples[track][_kick_n - 1]
	var arr: PackedVector3Array = _kick_samples[track]
	return arr[i].lerp(arr[i + 1], x - float(i))

static func yaw(time: float) -> float:
	var angles: Vector3 = STANDING.value_track_interpolate(1, fposmod(time, LENGTH))
	return angles.y



static func performance_time(time: float, style: float) -> float:
	return time if style < 0.0 else time * lerpf(0.82, 1.18, style) + style * 4.7

static func sweep(time: float, style: float) -> float:
	return yaw(performance_time(time, style)) * (1.0 if style < 0.0 else lerpf(0.56, 1.0, style))

static func recoil_gain(style: float) -> float:
	return 1.0 if style < 0.0 else lerpf(0.7, 1.32, style)
