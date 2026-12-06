class_name OutpostPlan
extends RefCounted




























const HW: Array[float] = FrontWorks.POST_HW
const ENDS: Array[Vector2] = [
	Vector2(-1.75, -0.15), Vector2(1.75, -0.05), 
	Vector2(-1.15, 0.55), Vector2(1.25, 0.45), 
	Vector2(-2.0, 0.25), Vector2(-0.9, -0.45), 
	Vector2(2.05, 0.1), Vector2(0.8, -0.55)]
const NUDGE: = 0.17

const PIT_MAX: = 5.3
const REACH: = 8.7

const GUN_AT: = 50.0

const WIRE_OUT: = 3.0
const WIRE_OUT_2: = 4.15

const WIRE_ARC: = 118.0
const BAG_ARC: = 112.0

const MOUTH_FROM: = 100.0

var centre: = Vector3.ZERO
var front: = Vector2(0.0, 1.0)
var right: = Vector2(-1.0, 0.0)

var ends: = PackedVector2Array()
var seed: = 0

var stack: = Vector2(-0.75, 0.0)
var stack_yaw: = 0.0
var antenna: = Vector2(1.0, -0.6)
var mirror: = false


static func make(at: Vector3, facing: Vector2) -> OutpostPlan:
	var p: = OutpostPlan.new()
	p.centre = Vector3(at.x, 0.0, at.z)
	p.front = facing.normalized() if facing.length_squared() > 1e-06 else Vector2(0.0, 1.0)
	p.right = Vector2( - p.front.y, p.front.x)
	p.seed = hash(Vector2i(roundi(at.x * 10.0), roundi(at.z * 10.0))) ^ 2910
	var rng: = RandomNumberGenerator.new()
	rng.seed = p.seed
	p.mirror = rng.randf() < 0.5
	var mx: = -1.0 if p.mirror else 1.0
	for e in ENDS:
		p.ends.append(Vector2(e.x * mx + rng.randf_range( - NUDGE, NUDGE), e.y + rng.randf_range( - NUDGE, NUDGE)))
	p.stack = Vector2(-0.72 * mx + rng.randf_range(-0.08, 0.08), 0.06 + rng.randf_range(-0.08, 0.08))
	p.stack_yaw = rng.randf_range(-0.16, 0.16)
	p.antenna = Vector2(1.02 * mx + rng.randf_range(-0.06, 0.06), -0.52 + rng.randf_range(-0.08, 0.08))
	return p





func w2(l: Vector2) -> Vector2:
	return Vector2(centre.x, centre.z) + right * l.x + front * l.y


func w3(l: Vector2, y: = 0.0) -> Vector3:
	var q: = w2(l)
	return Vector3(q.x, y, q.y)


func local_of(p: Vector3) -> Vector2:
	var d: = Vector2(p.x - centre.x, p.z - centre.z)
	return Vector2(d.dot(right), d.dot(front))



static func dir_at(deg: float) -> Vector2:
	var a: = deg_to_rad(deg)
	return Vector2(sin(a), cos(a))



static func angle_of(l: Vector2) -> float:
	return rad_to_deg(atan2(l.x, l.y))



func basis() -> Basis:
	return Basis(Vector3(right.x, 0.0, right.y), Vector3.UP, Vector3( - front.x, 0.0, - front.y))




func line() -> PackedVector2Array:
	var out: = PackedVector2Array()
	for e in ends:
		out.append(w2(e))
	return out





func sdf(l: Vector2) -> float:
	var best: = INF
	for k in HW.size():
		var a: = ends[k * 2]
		var ab: = ends[k * 2 + 1] - a
		var t: = clampf((l - a).dot(ab) / maxf(ab.length_squared(), 1e-06), 0.0, 1.0)
		best = minf(best, l.distance_to(a + ab * t) - HW[k])
	return best



func radius(deg: float) -> float:
	var d: = dir_at(deg)
	var t: = 1.0
	for _i in 40:
		var s: = sdf(d * t)
		if s > -0.004:
			break
		t += maxf( - s, 0.01)
	return t



func outline(n: int, out: = 0.0) -> PackedVector2Array:
	var pts: = PackedVector2Array()
	for i in n:
		var deg: = 360.0 * float(i) / float(n)
		pts.append(dir_at(deg) * (radius(deg) + out))
	return pts



func covers(p: Vector3, pad: = 0.0) -> bool:
	var l: = local_of(p)
	if l.length_squared() > (PIT_MAX + pad) * (PIT_MAX + pad):
		return false
	return sdf(l) <= pad




func keeps_off(p: Vector2) -> bool:
	var d: = p - Vector2(centre.x, centre.z)
	if d.length_squared() > (REACH + 1.0) * (REACH + 1.0):
		return false
	var l: = Vector2(d.dot(right), d.dot(front))
	var s: = sdf(l)
	if s < 1.3:
		return true
	return s < WIRE_OUT + 1.1 and absf(angle_of(l)) < WIRE_ARC + 5.0



func rect() -> Rect2:
	return Rect2(centre.x - REACH, centre.z - REACH, REACH * 2.0, REACH * 2.0)
