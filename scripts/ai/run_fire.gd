class_name RunFire
extends RefCounted

























static var on: bool = not UserArgs.args.has("--oldrunfire")
static var log_on: = UserArgs.args.has("--runfirelog")
static var bursts: = 0
static var rounds: = 0
static var at_men: = 0
static var at_marks: = 0

const AT_WALL: = 2.2
const FAR: = 45.0

const BURST: = Vector2i(2, 4)
const GAP: = Vector2(0.3, 0.75)

const SPREAD: = 3.0


const MARK_S: = 0.9
const MARK_R: = 48.0
const OFF_DEG: = 70.0



static func act(b: SoldierBrain, delta: float) -> bool:
	if not on or b == null or b.body == null or b.direct_on:
		return false
	var s: Soldier = b.body
	var to: Vector3 = b.stack_at if b.stack_at != Vector3.INF else b.peek_post
	if to == Vector3.INF or not s.is_moving() or s.is_prone() or s.throwing or s.dk_act != null:
		return false
	var sq: Squad = b.squad
	if sq == null or not is_instance_valid(sq) or sq.breach_at == Vector3.INF or sq.block_clear != null:
		return false
	var here: Vector3 = s.global_position
	var off: float = Vector2(here.x - to.x, here.z - to.z).length()
	if off < AT_WALL or off > FAR:
		return false
	var now: float = b._now()
	var seen: bool = b.has_target() and b.target_visible() and b._target != null and is_instance_valid(b._target)
	var mark: Vector3 = Vector3.INF
	if seen:
		mark = b._target.chest_position()
	else:
		if now - b.run_mark_t >= MARK_S:
			b.run_mark_t = now
			b.run_mark = _mark(b, sq, s, to)
		mark = b.run_mark
	if mark == Vector3.INF:
		return false
	s.face_travel()
	s.aim(mark, delta)
	b.run_cd -= delta
	if b.run_cd > 0.0:
		return true
	if b.fire_saving():
		return true
	if s.reloading or s.ammo <= 0:
		if s.needs_reload():
			s.start_reload()
		return true
	if not s.can_fire():
		return true
	if not b._live_shot(mark) or not b._lane_spares_friends(s.muzzle_origin(mark), mark):
		b.run_cd = 0.2
		return true
	if b.run_left <= 0:
		b.run_left = randi_range(BURST.x, BURST.y)
		if not TickCrew.phase:
			bursts += 1
			if seen:
				at_men += 1
			else:
				at_marks += 1
			if log_on:
				print("[runfire] %s: a burst on the run at %s, %.0f m from his place on the wall" % [s.name, 
					"the man he sees" if seen else "his mark", off])
	s.fire_at(mark, SPREAD)
	if not TickCrew.phase:
		rounds += 1
	b.run_left -= 1
	b.run_cd = float(s.cls.fire_interval) if b.run_left > 0 else randf_range(GAP.x, GAP.y)
	return true



static func _mark(b: SoldierBrain, sq: Squad, s: Soldier, to: Vector3) -> Vector3:
	var eye: Vector3 = s.eye_position()
	var here: Vector3 = s.global_position
	var travel: = Vector3(to.x - here.x, 0.0, to.z - here.z)
	if travel.length() < 0.5:
		return Vector3.INF
	travel = travel.normalized()
	var space: PhysicsDirectSpaceState3D = s.get_world_3d().direct_space_state
	var into: Vector3 = sq.breach_into if sq.breach_into != Vector3.INF else sq.cmd_at
	var cos_off: float = cos(deg_to_rad(OFF_DEG))
	var cands: Array[Vector3] = []

	var known: Array = sq._cross_marks(into)
	var door_mark: = Vector3.INF
	for i in known.size():
		var k: Vector3 = known[i]
		if i == known.size() - 1 and sq.breach_at != Vector3.INF:
			door_mark = k
		else:
			cands.append(k)
	var bld = sq.game.arena.building_at(into, 0.6) if sq.game != null and sq.game.get("arena") != null\
	and sq.game.arena != null else null
	var opens: Array[Vector3] = []
	if bld != null:
		for o in bld.windows:
			var op: Vector3 = o.pos
			if absf(op.y - here.y) < 2.6:
				opens.append(Vector3(op.x, here.y + 1.35, op.z))
		for o in bld.doors:
			var dp: Vector3 = o.pos
			if Vector2(dp.x - sq.breach_at.x, dp.z - sq.breach_at.z).length() > 2.0:
				opens.append(Vector3(dp.x, here.y + 1.2, dp.z))
	opens.sort_custom( func(x: Vector3, y: Vector3) -> bool: return here.distance_squared_to(x) < here.distance_squared_to(y))
	cands.append_array(opens)
	if door_mark != Vector3.INF:
		cands.append(door_mark)
	for c: Vector3 in cands:
		var d: = Vector3(c.x - here.x, 0.0, c.z - here.z)
		var far: float = d.length()
		if far < 3.0 or far > MARK_R:
			continue
		if (d / far).dot(travel) < cos_off:
			continue
		if b._clear(space, eye, c):
			return c
	return Vector3.INF
