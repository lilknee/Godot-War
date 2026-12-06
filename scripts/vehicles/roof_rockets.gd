extends RefCounted




















const RPG_LEAD: = preload("res://scripts/weapons/rpg_lead.gd")

static var on: = not UserArgs.args.has("--noroofrockets")


const BLAST_BACK: = 3.4
const BLAST_HALF: = deg_to_rad(34.0)

const MOVING_MISS: = 0.32

const SHARE: = 2.5


static var fired: = 0
static var held_blast: = 0




static func try_fire(s: Soldier, v: Vehicle, game: Node) -> bool:
	if not on or s == null or v == null or game == null or not s.has_rocket()\
	or s.firing_rpg or s.dead or s.downed:
		return false


	if s.manpads != null:
		return false
	var h: = target(s, v, game)
	if h == null:
		return false
	var eye: = s.eye_position()
	var at: Vector3 = h.global_position + Vector3.UP * 1.1
	if h.hull_down() and not TankPit.old_shelter:
		at = Vector3(at.x, h.pit.aim_y(h.kind), at.z)
	at = RPG_LEAD.lead(eye, h, at)

	var sp: = Vector3(v.velocity.x, 0.0, v.velocity.z).length()
	if sp > 0.5:
		var miss: = sp * MOVING_MISS
		at += Vector3(randfn(0.0, miss), randfn(0.0, miss * 0.4), randfn(0.0, miss))
	if not blast_clear(s, v, at, game):
		held_blast += 1
		return false
	var d: = at - s.global_position
	d.y = 0.0
	if d.length_squared() > 0.01:
		s.face(d.normalized(), true)
	if not s.start_rocket(at):
		return false
	h.set_meta(&"roof_shot_t", float(SimClock.ms()) * 0.001)
	fired += 1
	return true



static func target(s: Soldier, v: Vehicle, game: Node) -> Vehicle:
	var eye: = s.eye_position()
	var best: Vehicle = null
	var best_d: = SoldierBrain.ARMOUR_SHOT_RANGE
	var now: = float(SimClock.ms()) * 0.001
	var hulls = game.get("vehicles")
	if hulls == null:
		return null
	for h in hulls:
		if h == null or not is_instance_valid(h) or h.dead or h.team == s.team or h == v:
			continue
		if h.heli != null or h.is_soft_skin():
			continue
		var d: float = eye.distance_to(h.global_position)
		if d >= best_d or d < SoldierBrain.ROCKET_MIN_RANGE:
			continue
		if now - float(h.get_meta(&"roof_shot_t", -99.0)) < SHARE:
			continue
		if not _sees(s, v, h):
			continue
		best_d = d
		best = h
	return best


static func _sees(s: Soldier, v: Vehicle, h: Vehicle) -> bool:
	var from: = s.eye_position()
	var to: Vector3 = h.global_position + Vector3.UP * 1.2
	var ex: Array[RID] = [s.get_rid(), v.get_rid()]
	var q: = PhysicsRayQueryParameters3D.create(from, to, Soldier.LAYER_WORLD, ex)
	q.collide_with_areas = false
	var hit: = s.get_world_3d().direct_space_state.intersect_ray(q)
	return hit.is_empty() or hit.get("collider") == h



static func blast_clear(s: Soldier, v: Vehicle, at: Vector3, game: Node) -> bool:
	var here: = s.global_position
	var back: = here - at
	back.y = 0.0
	if back.length_squared() < 0.01:
		return false
	back = back.normalized()
	var pts: Array = []
	for o in v.bay.on_top:
		if is_instance_valid(o) and o != s and not o.dead:
			pts.append(o.global_position)
	for o in v.bay.crew_men:
		if is_instance_valid(o) and not o.dead:
			pts.append(o.global_position)

	if v.get("hatch") != null and VehicleCrew.HATCH.has(v.kind):
		var f: Vector3 = VehicleCrew.HATCH[v.kind][1]
		var box: Vector3 = Vehicle.HULL[v.kind]
		pts.append(v.ride_xf() * Vector3(f.x * box.x, f.y * box.y, f.z * box.z))
	if game.has_method("near"):
		for o in game.near(here, BLAST_BACK + 1.0):
			if o != s and is_instance_valid(o) and o.team == s.team and not o.dead:
				pts.append(o.global_position)
	for p: Vector3 in pts:
		var off: = p - here
		off.y = 0.0
		var dist: = off.length()
		if dist > BLAST_BACK or dist < 0.05:
			if dist < 0.05:
				return false
			continue
		if back.angle_to(off / dist) < BLAST_HALF:
			return false
	return true
