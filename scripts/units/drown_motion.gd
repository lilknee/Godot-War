class_name DrownMotion
extends RefCounted


































static var enabled: = not UserArgs.args.has("--nodrowning")






const DEEP: = 0.85


const SEED_SPAN: = 1000.0

const STRUGGLE: = Vector2(3.4, 5.8)

const SINK: = 1.7


const FLOAT: = 1.34

const SINK_DEPTH: = 1.3

const ONSET: = 0.18


const BOB: = 0.06
const BOB_HZ: = 1.15
const HEAVE: = 0.08
const DRIFT: = 0.45
const TURN: = 1.1
const TURN_HZ: = 0.16
const LEAN_BACK: = deg_to_rad(14.0)
const ROLL: = deg_to_rad(9.0)
const HEAD_BACK: = deg_to_rad(24.0)
const HEAD_LOOK: = deg_to_rad(20.0)
const KICK: = deg_to_rad(28.0)



const STROKE_HZ: = [1.08, 1.33]

const SLAP_AT: = 0.46



const PATH: = [
	[0.0, Vector3(0.27, -0.3, 0.16)], 
	[0.24, Vector3(0.38, 0.46, 0.32)], 
	[0.38, Vector3(0.46, 0.24, 0.46)], 
	[0.46, Vector3(0.5, -0.12, 0.44)], 
	[0.7, Vector3(0.36, -0.44, 0.14)], 
]

const REACH: = Vector3(0.16, 0.7, 0.12)

const ELBOW: = Vector3(0.85, -0.25, -0.25)



static func noise(x: float) -> float:
	return DazeMotion.noise(x)



static func under(t: float, len: float) -> float:
	if t <= len:
		return 0.0
	var x: = clampf((t - len) / SINK, 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)





static func depth(c: float, t: float, len: float) -> float:
	var u: = under(t, len)
	var bob: = BOB * sin(TAU * BOB_HZ * c) + BOB * 0.6 * noise(c * 0.9 + 7.3)
	var heave: = 0.0
	for side in 2:
		var s: = stroke(c, side)


		if s > SLAP_AT and s < 0.72:
			heave += sin(PI * (s - SLAP_AT) / (0.72 - SLAP_AT))
	return - FLOAT + (bob + HEAVE * heave * 0.6) * (1.0 - u) - SINK_DEPTH * u






static func drift(flow: Vector2, c: float, seed: float) -> Vector2:
	var off: = DRIFT_SPREAD * (2.0 * fposmod(seed * 0.618, 1.0) - 1.0)\
	+ 0.25 * noise(c * 0.13 + 41.0)
	var pace: = DRIFT * (0.65 + 0.7 * fposmod(seed * 0.381, 1.0))
	return flow.rotated(off) * pace



const DRIFT_SPREAD: = 0.6



static func turn(c: float) -> float:
	return TURN * noise(c * TURN_HZ + 3.1)



static func stroke(c: float, side: int) -> float:
	var ph: float = c * float(STROKE_HZ[side]) + 0.5 * float(side)\
	+ 0.32 * noise(c * 0.37 + 17.0 * float(side))
	return ph - floorf(ph)



static func slapped(c0: float, c1: float, side: int) -> bool:
	if c1 <= c0:
		return false
	var a: = stroke(c0, side)
	var b: = stroke(c1, side)
	return (a < SLAP_AT and b >= SLAP_AT) or (b < a and (a < SLAP_AT or b >= SLAP_AT))




static func hand(c: float, side: int, u: float) -> Vector3:
	var s: = stroke(c, side)
	var n: = PATH.size()
	var k: = n - 1
	for i in n:
		if float(PATH[i][0]) > s:
			k = i - 1
			break
	var p0: Vector3 = PATH[(k - 1 + n) % n][1]
	var p1: Vector3 = PATH[k][1]
	var p2: Vector3 = PATH[(k + 1) % n][1]
	var p3: Vector3 = PATH[(k + 2) % n][1]
	var t0: float = PATH[k][0]
	var t1: float = PATH[(k + 1) % n][0] if k + 1 < n else 1.0
	var x: = clampf((s - t0) / maxf(t1 - t0, 0.001), 0.0, 1.0)
	var at: = _catmull(p0, p1, p2, p3, x)

	at += Vector3(0.05 * noise(c * 1.7 + 31.0 * float(side)), 
		0.06 * noise(c * 2.1 + 11.0 + 5.0 * float(side)), 0.0)
	return at.lerp(REACH + Vector3(0.0, 0.05 * noise(c * 3.0 + float(side)), 0.0), 
		clampf(u * 1.6, 0.0, 1.0))


static func _catmull(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, x: float) -> Vector3:
	var x2: = x * x
	var x3: = x2 * x
	return 0.5 * ((2.0 * p1) + ( - p0 + p2) * x + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * x2
		+ ( - p0 + 3.0 * p1 - 3.0 * p2 + p3) * x3)



static func roll(c: float) -> float:
	var l: = stroke(c, 0)
	var r: = stroke(c, 1)
	var up_l: = sin(PI * clampf(l / SLAP_AT, 0.0, 1.0))
	var up_r: = sin(PI * clampf(r / SLAP_AT, 0.0, 1.0))
	return clampf(up_l - up_r, -1.0, 1.0)



static func look(c: float) -> float:
	return noise(c * 0.45 + 71.0)




static func kick(c: float, side: int) -> float:
	return sin(TAU * 1.6 * c + PI * float(side)) * 0.7 + 0.3 * noise(c * 2.0 + 9.0 * float(side))
