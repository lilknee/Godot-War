class_name AtgmSite
extends RefCounted


























enum Kind{OPEN, TRENCH, ROOF}

static var on: bool = not UserArgs.args.has("--oldatgmsite")

const TEAM: = preload("res://scripts/units/atgm_team.gd")
const LAUNCHER: = preload("res://scripts/units/atgm_launcher.gd")


const TRENCH_SNAP: = 0.9

const TRENCH_HALF: = 0.46

const SLIDE: = 2.4
const SLIDE_STEP: = 0.4

const AHEAD: = 2.6


const CLEAR: = 0.2


const RISE_STAND: = 0.65


const TUBE_UNDER: = 0.688




const LIP_CLEAR: = 0.08

const LEVEL: = 0.45

const UP_Y: = 1.0


const SEAT_STAND: = Vector3(-0.14, 0.0, 0.26)

const BODY: = 0.4

const PULL: = 2.4
const PULL_STEP: = 0.3









static func find(g: Node, team: int, at: Vector3, face: Vector3, toward: = Vector3.INF, here: = false) -> Dictionary:
	var out: = {"ok": false, "why": "NO GROUND HERE", "kind": Kind.OPEN, "base": Transform3D.IDENTITY, "rise": 0.0, 
		"stand": false, "seat": at, "no2": at, "walled": false, "at": at, "face": face}
	if g == null or at == Vector3.INF or not at.is_finite() or not g.is_inside_tree():
		return out
	var space: = _space(g)
	if space == null:
		return out
	var f: = Vector3(face.x, 0.0, face.z)
	if f.length_squared() < 0.0004 and toward != Vector3.INF:
		f = Vector3(toward.x - at.x, 0.0, toward.z - at.z)
	f = f.normalized() if f.length_squared() >= 0.0004 else Vector3.FORWARD
	out.face = f
	var yaw: = atan2( - f.x, - f.z)
	var basis: = Basis(Vector3.UP, yaw)
	var map = g.get("map")
	if map != null and map.has_method("covers") and not map.covers(Vector3(at.x, 0.0, at.z)):
		out.why = "OFF THE MAP"
		return out

	var runs = _runs(g)
	if runs != null and at.y < UP_Y - 0.2:
		var d: float = runs.sdf(at.x, at.z)

		if d < (0.0 if here else TRENCH_SNAP):
			return _in_trench(g, space, runs, out, at, basis)

	if at.y >= UP_Y:
		out.kind = Kind.ROOF
		var hub: = Vector3(at.x, at.y, at.z)
		var fits: = false
		if here:
			hub = at - basis * TEAM.SEAT
			fits = _level(space, hub, at.y)
		else:
			var back: = 0.0
			while back <= PULL and not fits:
				for side: float in [0.0, 0.6, -0.6, 1.2, -1.2]:
					var q: = at - f * back + basis.x * side
					if _roof_fits(space, q, basis, at.y):
						hub = q
						fits = true
						break
				back += PULL_STEP
		if not fits:
			if not here:
				out.why = "NO ROOM UP HERE"
				return out
			hub = at - basis * TEAM.SEAT
		var ry: = _floor_y(space, hub, at.y)
		hub.y = at.y if is_nan(ry) else ry
		return _stood(space, out, hub, basis, at if here else Vector3.INF)

	out.kind = Kind.OPEN
	var hub2: = at - basis * TEAM.SEAT if here else Vector3(at.x, at.y, at.z)
	var gy: = _floor_y(space, hub2, at.y)
	if is_nan(gy):
		out.why = "NO GROUND HERE"
		return out
	hub2.y = gy
	if not here:
		var arena = g.get("arena")
		if arena != null and arena.has_method("building_at") and arena.building_at(hub2, 0.2) != null:
			out.why = "INSIDE A HOUSE"
			return out
		if map != null and map.has_method("is_solid_world") and map.is_solid_world(hub2):
			out.why = "NO ROOM HERE"
			return out
		if arena != null and arena.get("water") != null and arena.water != null and arena.water.has_method("wet")\
		and arena.water.wet(Vector2(hub2.x, hub2.z), 0.5):
			out.why = "IN THE WATER"
			return out
		if absf(gy - at.y) > LEVEL + 0.4:
			out.why = "NO GROUND HERE"
			return out
	return _stood(space, out, hub2, basis, at if here else Vector3.INF)




static func _stood(space: PhysicsDirectSpaceState3D, out: Dictionary, hub: Vector3, basis: Basis, 
		seat_at: Vector3) -> Dictionary:
	var top: = _wall_ahead(space, hub, - basis.z)
	var rise: = 0.0
	if top + LIP_CLEAR > TUBE_UNDER + RISE_STAND:
		out.walled = true
	elif top > 0.0 and top + CLEAR > TUBE_UNDER:
		rise = RISE_STAND
	out.rise = rise
	out.stand = rise > 0.0
	out.base = Transform3D(basis, hub)
	var seat_l: Vector3 = SEAT_STAND if out.stand else TEAM.SEAT
	out.seat = out.base * seat_l if seat_at == Vector3.INF or out.stand else Vector3(seat_at.x, hub.y, seat_at.z)
	out.no2 = out.base * TEAM.NO2_AT
	out.ok = true
	out.why = ""
	return out




static func _in_trench(g: Node, space: PhysicsDirectSpaceState3D, runs, out: Dictionary, at: Vector3, 
		basis: Basis) -> Dictionary:
	out.kind = Kind.TRENCH
	var mid: Vector2 = runs.ridge_point(Vector2(at.x, at.z), TRENCH_SNAP + 0.05)
	if mid == Vector2.INF:
		out.why = "NO TRENCH HERE"
		return out
	var c: = mid
	if - float(runs.sdf(c.x, c.y)) < TRENCH_HALF:

		var tan: Vector2 = runs.tangent_at(mid) if runs.has_method("tangent_at") else Vector2.ZERO
		var found: = false
		if tan.length_squared() > 0.01:
			tan = tan.normalized()
			var s: = SLIDE_STEP
			while s <= SLIDE and not found:
				for sign_: float in [1.0, -1.0]:
					var q: Vector2 = runs.ridge_point(mid + tan * (s * sign_), 0.6)
					if q != Vector2.INF and - float(runs.sdf(q.x, q.y)) >= TRENCH_HALF:
						c = q
						found = true
						break
				s += SLIDE_STEP
		if not found:
			out.why = "TOO NARROW HERE"
			return out

	var q0: = PhysicsRayQueryParameters3D.create(Vector3(c.x, 2.2, c.y), Vector3(c.x, -3.0, c.y), 1)
	var hit: = space.intersect_ray(q0)
	if hit.is_empty():
		out.why = "NO FLOOR HERE"
		return out
	var fy: float = (hit.position as Vector3).y
	if fy > -0.6:
		out.why = "ROOFED OVER"
		return out
	var hub: = Vector3(c.x, fy, c.y)


	if - fy + LIP_CLEAR > TUBE_UNDER + RISE_STAND:
		out.why = "TOO DEEP HERE"
		return out
	out.rise = RISE_STAND
	out.stand = true
	out.base = Transform3D(basis, hub)
	out.seat = _into(runs, out.base * SEAT_STAND, fy)
	out.no2 = _into(runs, out.base * TEAM.NO2_AT, fy)
	out.ok = true
	out.why = ""
	return out



static func _into(runs, p: Vector3, fy: float) -> Vector3:
	var q: = Vector2(p.x, p.z)
	for _i in 4:
		var d: float = runs.sdf(q.x, q.y)
		if d <= - BODY:
			break
		var n: Vector2 = runs.normal_at(q.x, q.y)
		if n == Vector2.ZERO:
			break
		q -= n * (d + BODY + 0.02)
	return Vector3(q.x, fy, q.y)



static func _roof_fits(space: PhysicsDirectSpaceState3D, q: Vector3, basis: Basis, y: float) -> bool:
	if not _level(space, q, y) or not _level(space, q - basis.z * 0.35, y):
		return false
	var x: = Transform3D(basis, q)
	return _level(space, x * TEAM.SEAT, y) and _level(space, x * TEAM.NO2_AT, y)\
	and _level(space, x * (TEAM.SEAT + Vector3(0.0, 0.0, 0.35)), y)


static func _level(space: PhysicsDirectSpaceState3D, p: Vector3, y: float) -> bool:
	var fy: = _floor_y(space, p, y)
	return not is_nan(fy) and absf(fy - y) <= LEVEL




static func _floor_y(space: PhysicsDirectSpaceState3D, p: Vector3, y: float) -> float:
	var q: = PhysicsRayQueryParameters3D.create(Vector3(p.x, y + 1.3, p.z), Vector3(p.x, y - 3.0, p.z), 1)
	q.collide_with_areas = false
	var hit: = space.intersect_ray(q)
	if hit.is_empty():
		return NAN
	return (hit.position as Vector3).y





static func _wall_ahead(space: PhysicsDirectSpaceState3D, hub: Vector3, f: Vector3) -> float:
	var near: = INF
	var face_at: = Vector3.INF
	var from0: = hub - f * 0.1
	for h: float in [0.38, 0.8, 1.15]:
		var a: = from0 + Vector3.UP * h
		var q: = PhysicsRayQueryParameters3D.create(a, a + f * (AHEAD + 0.5), 1)
		q.collide_with_areas = false
		var hit: = space.intersect_ray(q)
		if hit.is_empty():
			continue
		var d: = Vector2((hit.position as Vector3).x - a.x, (hit.position as Vector3).z - a.z).length()
		if d < near:
			near = d
			face_at = hit.position
	if face_at == Vector3.INF:
		return 0.0
	var past: = face_at + f * 0.12
	var dq: = PhysicsRayQueryParameters3D.create(Vector3(past.x, hub.y + 3.2, past.z), Vector3(past.x, hub.y + 0.1, past.z), 1)
	dq.collide_with_areas = false
	var top: = space.intersect_ray(dq)
	if top.is_empty():

		return maxf(face_at.y - hub.y + 0.1, 0.5)
	var ty: float = (top.position as Vector3).y - hub.y
	return 9.0 if ty > 3.1 else ty








const FAN_REACH: = 300.0
const FAN_STEPS: Array[float] = [1.0, 0.5, 0.25, 0.117, 0.04]


static func fan(g: Node, site: Dictionary, n: = 9, reach: = FAN_REACH) -> PackedFloat32Array:
	var out: = PackedFloat32Array()
	out.resize(n)
	if g == null or not bool(site.get("ok", false)) or not g.is_inside_tree():
		return out
	var space: = _space(g)
	if space == null:
		return out
	var base: Transform3D = site.base
	var up: = Vector3.UP * float(site.rise)
	var eye: Vector3 = base * (LAUNCHER.mark("Eyepiece") + up) + Vector3.UP * 0.15
	var muzzle: Vector3 = base * (LAUNCHER.mark("Muzzle") + up)
	for i in n:
		var a: = lerpf( - LAUNCHER.TRAVERSE_ARC, LAUNCHER.TRAVERSE_ARC, float(i) / float(maxi(n - 1, 1)))
		var dir: = (base.basis * Basis(Vector3.UP, a)) * Vector3.FORWARD
		var seen: = 0.0
		for k: float in FAN_STEPS:
			var r: = reach * k
			var p: = base.origin + dir * r
			var gq: = PhysicsRayQueryParameters3D.create(Vector3(p.x, eye.y + 30.0, p.z), Vector3(p.x, eye.y - 60.0, p.z), 1)
			gq.collide_with_areas = false
			var gh: = space.intersect_ray(gq)
			var to: = Vector3(p.x, ((gh.position as Vector3).y if not gh.is_empty() else base.origin.y) + 1.5, p.z)
			if TEAM.line_open(space, eye, muzzle, to, null):
				seen = r
				break
		out[i] = seen
	return out


static func _runs(g: Node):
	var tn = g.get("trench")
	if tn == null or not is_instance_valid(tn):
		return null
	var r = tn.get("runs")
	return r if r != null and is_instance_valid(r) else null


static func _space(g: Node) -> PhysicsDirectSpaceState3D:
	var w: World3D = null
	if g is Node3D:
		w = (g as Node3D).get_world_3d()
	elif g.get_viewport() != null:
		w = g.get_viewport().find_world_3d()
	return w.direct_space_state if w != null else null



static func word(site: Dictionary) -> String:
	if not bool(site.get("ok", false)):
		return String(site.get("why", ""))
	match int(site.get("kind", Kind.OPEN)):
		Kind.TRENCH: return "SET UP IN THE TRENCH"
		Kind.ROOF: return "SET UP ON THE ROOF"
	return "SET UP HERE"
