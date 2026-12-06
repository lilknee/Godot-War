extends RefCounted



















const SPEC: = {

	Vehicle.Kind.BTR: {"x": 1.32, "y": 1.33, "z": 0.18, "stand": 1.05, "in": 0.7, "land": 1.25}, 
}

const GAP: = 1.15
const OUT_GAP: = 0.85


static func climbs(v: Vehicle) -> bool:
	return v != null and v.heli == null and SPEC.has(v.kind) and TroopBay.walk_in_on



static func side_of(v: Vehicle, at: Vector3) -> int:
	return -1 if v.to_local(at).x < 0.0 else 1



static func lip(v: Vehicle, side: int) -> Vector3:
	var s: Dictionary = SPEC[v.kind]
	return v.ride_xf() * Vector3(float(side) * float(s["x"]), float(s["y"]), float(s["z"]))



static func outward(v: Vehicle, side: int) -> Vector3:
	var b: = v.global_transform.basis
	var d: Vector3 = b.x * float(side)
	d.y = 0.0
	return d.normalized()



static func inward(v: Vehicle, side: int) -> Vector3:
	return - outward(v, side)



static func stand(v: Vehicle, side: int) -> Vector3:
	var p: = lip(v, side) + outward(v, side) * float(SPEC[v.kind]["stand"])
	p.y = v.global_position.y
	return p



static func queue(v: Vehicle, side: int, n: int) -> Vector3:
	var out: = outward(v, side)
	var across: = Vector3( - out.z, 0.0, out.x)
	var p: = stand(v, side) + out * (0.55 + 0.95 * float(n))
	if n > 0:
		p += across * (0.4 if n % 2 == 1 else -0.4)
	return p



static func land(v: Vehicle, side: int, n: int) -> Vector3:
	var out: = outward(v, side)
	var across: = Vector3( - out.z, 0.0, out.x)
	var k: = float(n % 3) - 1.0
	var rank: = float((n / 3) % 3)
	var p: = lip(v, side) + out * (float(SPEC[v.kind]["land"]) + rank * 0.85) + across * (k * 0.8)
	p.y = v.global_position.y
	return p
