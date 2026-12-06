class_name FarFire
extends RefCounted










































static var enabled: = not UserArgs.args.has("--nofarfire")


const NEWS_R: = 20.0

const CRACK_R: = 6.0

const SECTION_R: = 55.0




const SMEAR: = 4.0
const SMEAR_PER_M: = 0.02
const SMEAR_MAX: = 14.0


const FIRM: = 0.5



const KEEP: = 20.0
const KEEP_DEAL: = 8.0



const PLAYER_HOLD: = 6.0


const RUN_MAX: = 18.0




const PROXY: = 80.0


const DUCK: = 0.35



const SEEN_SLOT: = 5.0




const AT_HIM: = 0.8




const DOUBT: = 10.0



const AGAIN_EVERY: = 1.5


static var rounds: = 0
static var told: = 0
static var ran: = 0
static var dropped: = 0






static func round_in(g, shooter: Soldier, from: Vector3, at: Vector3, victim) -> void :
	if not enabled or g == null or shooter == null or not is_instance_valid(shooter)\
	or Net.puppet():
		return
	var t0: int = g._prof_begin()
	if not TickCrew.phase or TickCrew.tally(&"FarFire.rounds"):
		rounds += 1
	var src: = shooter.global_position
	var now: = float(SimClock.ms()) * 0.001

	var reading: = {}
	var heard: Array = []
	for s in g.enemies_near_into(shooter.team, at, NEWS_R, []):
		if _listens(s, shooter) and (s as Soldier).global_position.distance_to(at) <= NEWS_R:
			heard.append(s)

	for s in g._soldiers_near_segment(from, at, CRACK_R):
		if (s as Soldier).team != shooter.team and not heard.has(s) and _listens(s, shooter)\
		and g._point_seg_distance((s as Soldier).chest_position(), from, at) < CRACK_R:
			heard.append(s)
	if victim is Soldier and (victim as Soldier).team != shooter.team\
	and not heard.has(victim) and _listens(victim, shooter):
		heard.append(victim)

	var sections: Array = []
	for s: Soldier in heard:
		var sq = s.brain.squad
		if sq != null and is_instance_valid(sq) and not sections.has(sq):
			sections.append(sq)
	for sq in sections:
		var from_pos: = Vector3.INF
		for s: Soldier in heard:
			if s.brain.squad == sq:
				from_pos = s.global_position
				break
		for m in sq.members:
			if not is_instance_valid(m) or m.body == null or heard.has(m.body):
				continue
			if m.body.global_position.distance_to(from_pos) <= SECTION_R and _listens(m.body, shooter):
				heard.append(m.body)
	for s: Soldier in heard:
		var sq = s.brain.squad
		var key: int = sq.get_instance_id() if sq != null and is_instance_valid(sq) else 0
		if not reading.has(key):
			var r: = src.distance_to(s.global_position)
			var cap: = minf(SMEAR + SMEAR_PER_M * r, SMEAR_MAX)
			reading[key] = deg_to_rad(randf_range( - cap, cap))
		var dir: = Vector3(src.x - s.global_position.x, 0.0, src.z - s.global_position.z)
		if dir.length_squared() < 0.01:
			continue
		dir = dir.normalized().rotated(Vector3.UP, float(reading[key]))
		var d_strike: = s.global_position.distance_to(at)
		_tell(s.brain, dir, now, d_strike)
		_unfix(s.brain, shooter, src)
		if sq != null and is_instance_valid(sq):
			sq.far_dir = dir
			sq.far_at = now
	g._prof_end(&"far_fire", t0)





static func _listens(s, shooter: Soldier) -> bool:
	if s == null or not is_instance_valid(s) or not (s is Soldier):
		return false
	var m: = s as Soldier
	if m.dead or m.downed or m.surrendered or m.carrier != null or m.below != shooter.below:
		return false
	var b = m.brain
	if b == null or not is_instance_valid(b) or b.net_stub or b.suspended:
		return false
	var c = b.contacts.get(shooter.get_instance_id())
	return c == null or not c.visible







static func _unfix(b, shooter: Soldier, src: Vector3) -> void :
	var c = b.contacts.get(shooter.get_instance_id())
	if c == null or c.visible:
		return
	var fuzz: = maxf(b.body.global_position.distance_to(src) * SoldierBrain.HEAR_FUZZ, 
		SoldierBrain.HEAR_FUZZ_MIN)
	if c.last_pos.distance_to(src) < fuzz * 0.5:
		var a: = randf() * TAU
		c.last_pos = src + Vector3(cos(a), 0.0, sin(a)) * randf_range(0.5, 1.0) * fuzz




static func _tell(b, dir: Vector3, now: float, d: float) -> void :
	if not TickCrew.phase or TickCrew.tally(&"FarFire.told"):
		told += 1
	if b.far_dir != Vector3.ZERO and now - b.far_at < keep_of(b):
		dir = b.far_dir.slerp(dir, FIRM).normalized()
	b.far_dir = dir
	b.far_at = now
	var s: Soldier = b.body
	if d < NEWS_R:
		s.add_suppression(DUCK * (1.0 - d / NEWS_R))


	if b._obeying():
		return
	match b.state:
		SoldierBrain.State.PRONE:

			if b.prone_ai != null:
				b.prone_ai.on_far_fire(keep_of(b))
		SoldierBrain.State.MOVE_TO_COVER:

			if b.cp != null and b._wrong_side(b.cp, b._live_threats()) > SoldierBrain.WRONG_SIDE:
				_take_cover(b, keep_of(b))
		SoldierBrain.State.ADVANCE, SoldierBrain.State.REPOSITION, \
		SoldierBrain.State.LAST_STAND:
			_take_cover(b, keep_of(b))
		SoldierBrain.State.ESCORT:



			if b.squad != null and is_instance_valid(b.squad):
				b.squad._drop_escort(b)
			_take_cover(b, keep_of(b))
		SoldierBrain.State.IN_COVER, SoldierBrain.State.PEEK:



			if b.cp != null and not b._is_dug(b.cp) and not hides(b, b.cp):
				_take_cover(b, keep_of(b))
		_:

			pass




static func _take_cover(b, hold: float) -> bool:





	var picked: CoverPoint = b._best_cover(b.has_target(), false, RUN_MAX)
	if picked != null and b._wrong_side(picked, b._live_threats()) <= SoldierBrain.WRONG_SIDE\
	and b._choose_cover(b.has_target(), false, true, RUN_MAX):
		if not TickCrew.phase or TickCrew.tally(&"FarFire.ran"):
			ran += 1
		return true
	if b.prone_ai != null and b.prone_ai.on_far_fire(hold):
		if not TickCrew.phase or TickCrew.tally(&"FarFire.dropped"):
			dropped += 1
		return true
	return false



static func keep_of(b) -> float:
	return KEEP + KEEP_DEAL * float(absi(hash(b.get_instance_id())) % 997) / 997.0



static func fresh(b) -> bool:
	return b.far_dir != Vector3.ZERO and b._now() - b.far_at < keep_of(b)



static func proxy(b) -> Vector3:
	if not fresh(b):
		return Vector3.INF
	return b.body.global_position + b.far_dir * PROXY




static func doubt_points(b) -> Array:
	if not fresh(b):
		return []
	var here: Vector3 = b.body.global_position + Vector3.UP * 1.5
	var a: = deg_to_rad(DOUBT)
	return [here + b.far_dir * PROXY, here + b.far_dir.rotated(Vector3.UP, a) * PROXY, 
		here + b.far_dir.rotated(Vector3.UP, - a) * PROXY]




static func hides(b, p: CoverPoint) -> bool:
	var space: PhysicsDirectSpaceState3D = b.body.get_world_3d().direct_space_state
	for fh: Vector3 in doubt_points(b):
		if b._clear(space, p.hidden_eye(), fh):
			return false
	return true





static func again(b) -> bool:
	if not enabled or b.has_target() or not fresh(b):
		return false


	var sq = b.squad
	if sq != null and is_instance_valid(sq) and sq.drill != null and sq.drill.walks(b):
		return false
	var now: float = b._now()
	if now - b.far_try < AGAIN_EVERY:
		return false
	b.far_try = now
	return _take_cover(b, maxf(keep_of(b) - (now - b.far_at), 1.0))




static func holds(b) -> bool:
	return enabled and fresh(b) and not b.has_target()



static func section_fresh(sq) -> bool:
	return enabled and sq != null and sq.far_dir != Vector3.ZERO\
	and float(SimClock.ms()) * 0.001 - sq.far_at < (PLAYER_HOLD if sq.player else KEEP)



static func report() -> String:
	return "rounds=%d told=%d ran=%d down=%d" % [rounds, told, ran, dropped]
