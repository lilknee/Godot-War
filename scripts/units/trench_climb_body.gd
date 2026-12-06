class_name TrenchClimbBody
extends RefCounted



















const TAKE: = preload("res://scripts/units/trench_climb_take.gd")


const WAIT_MAX: = 1.5

const WAIT_STILL: = 0.25
const WAIT_SETTLE: = 0.2



static func on(s: Soldier) -> bool:
	return s.trench_traverse == Soldier.TrenchTraverse.CLIMB_OUT and TAKE.fits(s.trench_traverse_crest)



static func time(s: Soldier) -> float:
	return TAKE.length() if on(s) else Soldier.TRENCH_CLIMB_TIME






static func weight(s: Soldier) -> float:
	var t: = s.trench_traverse_phase * TAKE.length()
	if not s.climb_seen:
		s.climb_seen = true
		s.climb_t0 = t
	var w: = TAKE.weight(t)
	if s.climb_t0 > 0.02:
		w = minf(w, TAKE._smooth(s.climb_t0, s.climb_t0 + TAKE.BLEND_IN, t))
	return w



static func wait(s: Soldier, crossing: Dictionary) -> bool:
	var crest: Vector3 = crossing.get("crest", Vector3.INF)
	if not TAKE.fits(crest):
		return false
	var f: = Engine.get_physics_frames()
	if s.climb_wait_frame != f - 1 and s.climb_wait_frame != f:
		s.climb_wait_n = 0
	if s.climb_wait_frame != f:
		s.climb_wait_n += 1
	s.climb_wait_frame = f
	var to: = Vector2(crest.x - s.global_position.x, crest.z - s.global_position.z)
	var d: = to.length()
	if d <= TAKE.START_REACH:
		return false
	var waited: = float(s.climb_wait_n) / float(maxi(Engine.physics_ticks_per_second, 1))
	if waited >= WAIT_MAX:
		return false
	var closing: = Vector2(s._planar_velocity.x, s._planar_velocity.z).dot(to / maxf(d, 0.001))
	if waited >= WAIT_SETTLE and closing < WAIT_STILL:
		return false
	return true



static func begin(s: Soldier, crossing: Dictionary) -> void :
	s.climb_wait_n = 0
	if not on(s):
		return
	var crest: Vector3 = s.trench_traverse_crest
	var end: = TAKE.end_at(crest, s._trench_dir)
	end.y = (crossing.outside as Vector3).y
	s._trench_to = end
	s.climb_crest = crest
	s.climb_seen = true
	s.climb_t0 = 0.0
	s.climb_ground = _ground(s, crest, s._trench_dir)




static func capsule(s: Soldier, t: float) -> Vector3:
	var p: = TAKE.capsule_at(t, s.trench_traverse_crest, s._trench_dir, s._trench_from.y, s._trench_to.y)
	return s._trench_from.lerp(p, TAKE.weight(t) if t < TAKE.BLEND_IN else 1.0)




static func push(s: Soldier, pose: SoldierPose) -> void :
	var take: = on(s) and not s.downed and not s.dead
	pose.climb_take = take
	if not on(s):
		s.climb_seen = false
	if not take:
		return
	var crest: = s.trench_traverse_crest
	pose.climb_take_t = s.trench_traverse_phase * TAKE.length()
	if s.climb_crest != crest:

		s.climb_crest = crest
		var fwd: = - s.global_basis.z
		fwd.y = 0.0
		s.climb_ground = _ground(s, crest, fwd.normalized() if fwd.length_squared() > 0.0001 else Vector3.FORWARD)
	pose.climb_ground = s.climb_ground



static func _ground(s: Soldier, crest: Vector3, dir: Vector3) -> float:
	var end: = TAKE.end_at(crest, dir)

	if not FobHouse.all.is_empty():
		var fy: = FobHouse.floor_y_at(end)
		if fy != INF:
			return fy
	if s.game == null or s.game.get("trench") == null:
		return 0.0
	return float(s.game.trench.drawn_ground_y(end))
