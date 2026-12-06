class_name UgvFire
extends RefCounted




























static var on: bool = not UserArgs.args.has("--nougvfire")


const RANGE: = 85.0
const REACH: = 92.0


const LOOK: = 0.4
const BURST: = Vector2i(4, 9)
const WILD: = 1.1
const INTERVAL: = 0.55
const BURST_MAX_S: = 1.8

const GROUND_FIRST: = 22.0

const THREAT_R: = 45.0
const CLOSING: = 1.0

const POINT_BLANK: = 30.0

const RIFLE_DAMAGE: = 15.0
const WORTH_MAX: = 3.0
const TRIPOD_WORTH: = 2.0



static var men_rounds: = 0
static var hull_rounds: = 0
static var bursts: = 0
static var crew_bursts: = 0



static func worth(damage: float) -> float:
	return clampf(damage / RIFLE_DAMAGE, 1.0, WORTH_MAX)



static func tick(b, delta: float) -> void :
	if not on:
		return
	var live: Array = Vehicle.UGV_HULL.live
	if live.is_empty():
		if b.ugv_target != null:
			b.ugv_target = null
			b.ugv_burst = 0
		return
	var body: Soldier = b.body
	if body == null or body.dead or body.downed or body.surrendered or body.stowed() or body.below\
	or b.direct_on:
		return
	b.ugv_cd = maxf(0.0, b.ugv_cd - delta)
	b.ugv_look -= delta
	if b.ugv_look <= 0.0:
		b.ugv_look = LOOK * randf_range(0.8, 1.25)
		var was = b.ugv_target
		b.ugv_target = _pick(b, live)
		if b.ugv_target != was:
			b.ugv_burst = 0
	var v = b.ugv_target
	if v == null:
		return
	if not is_instance_valid(v) or v.dead:
		b.ugv_target = null
		b.ugv_burst = 0
		return



	if body.throwing or body.firing_rpg or body.digging or body.salvaging\
	or body.crawling or body.diving() or body.cover_entry_active() or b._hunts_armour():
		b.ugv_burst = 0
		return
	var at: Vector3 = (v as Vehicle).global_position + Vector3.UP * Vehicle.UGV_HULL.AIM_Y
	var d: = body.global_position.distance_to(at)



	if b.attack_hull != v and b.has_target() and b._target != null and is_instance_valid(b._target)\
	and not b._target.dead and b.target_visible():
		var dt: float = body.global_position.distance_to(b._target.global_position)
		if (dt < GROUND_FIRST and dt < d) or (d > THREAT_R and not _closing(v, body)):
			b.ugv_burst = 0
			return






	body.face(b._flat_dir(body.global_position, at), true)



	b._burst_pause = maxf(b._burst_pause, 0.12)
	if body.reloading:
		return
	if body.needs_reload():
		body.start_reload()
		return
	body.hold_aim(at, delta)
	if b.ugv_burst > 0:


		b.ugv_burst_t += delta
		if body.can_fire():
			var had: int = body.ammo
			body.fire_at(at, WILD, REACH)
			if body.ammo < had:
				b.ugv_burst -= 1


				if not TickCrew.phase or TickCrew.tally(&"res://scripts/ai/ugv_fire.gd:men_rounds"):
					men_rounds += 1
		if b.ugv_burst <= 0 or b.ugv_burst_t > BURST_MAX_S:
			b.ugv_burst = 0
			b.ugv_cd = INTERVAL * randf_range(0.6, 1.3)
		return
	if b.ugv_cd > 0.0 or not body.can_fire():
		return
	b.ugv_burst = randi_range(BURST.x, BURST.y)
	b.ugv_burst_t = 0.0
	if TickCrew.phase:
		TickCrew.tally(&"res://scripts/ai/ugv_fire.gd:crew_bursts")
	else:
		bursts += 1



static func _closing(v, body: Soldier) -> bool:
	var to: Vector3 = body.global_position - (v as Vehicle).global_position
	to.y = 0.0
	if to.length_squared() < 0.01:
		return true
	var vel: Vector3 = - (v as Vehicle).global_transform.basis.z * float(v._speed)
	vel.y = 0.0
	return vel.dot(to.normalized()) > CLOSING





static func _pick(b, live: Array) -> Vehicle:
	var body: Soldier = b.body
	var eye: Vector3 = body.eye_position()
	var ordered = b.attack_hull
	if ordered != null and is_instance_valid(ordered) and not ordered.dead and ordered.kind == Vehicle.Kind.UGV\
	and ordered.team != body.team and body.global_position.distance_to(ordered.global_position) <= REACH\
	and b._sees_hull(eye, ordered):
		return ordered
	var best: Vehicle = null
	var best_d: = RANGE * RANGE
	for v in live:
		if not is_instance_valid(v) or v.dead or v.team == body.team or not v.visible:
			continue
		var d2: float = body.global_position.distance_squared_to(v.global_position)
		if d2 < best_d:
			best_d = d2
			best = v
	if best == null:
		return null
	if b._waiting() and best_d > POINT_BLANK * POINT_BLANK:
		return null
	if not b._sees_hull(eye, best):
		return null
	return best





static func mg_target(v: Vehicle, sight: Vector3, delta: float) -> Vehicle:
	if not on:
		return null
	var live: Array = Vehicle.UGV_HULL.live
	if live.is_empty():
		v.mg_ugv = null
		return null
	if v.attacking() and not (v.attack_hull != null and is_instance_valid(v.attack_hull)
			and v.attack_hull.kind == Vehicle.Kind.UGV):
		v.mg_ugv = null
		return null

	if v.hull_direct != null and v.hull_direct.shell_at != Vector3.INF:
		v.mg_ugv = null
		return null
	var reach: float = v._mg_range()
	var cur = v.mg_ugv
	if cur != null and ( not is_instance_valid(cur) or cur.dead
			or v.global_position.distance_to(cur.global_position) > reach):
		cur = null
	v.mg_ugv_look -= delta
	if v.mg_ugv_look <= 0.0 or cur == null:
		v.mg_ugv_look = LOOK * randf_range(0.8, 1.25)
		var best: Vehicle = null
		var best_d: = reach * reach
		for u in live:
			if not is_instance_valid(u) or u.dead or u.team == v.team or not u.visible:
				continue
			var d2: float = v.global_position.distance_squared_to(u.global_position)
			if d2 < best_d and d2 >= v._min_range() * v._min_range():
				best_d = d2
				best = u
		if best != null and not v._sees_hull(sight, best):
			best = null
		cur = best
	v.mg_ugv = cur
	return cur
