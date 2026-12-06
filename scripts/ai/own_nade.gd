class_name OwnNade
extends RefCounted


















































static var on: bool = not UserArgs.args.has("--oldownfeet")

const CQB_DIALS: = preload("res://scripts/ai/cqb_dials.gd")


const FEET: = 2.5

const FEET_ALWAYS: = 1.2

const STEP_RINGS: Array[float] = [0.6, 0.9, 1.3, 1.8, 2.4]
const STEP_BEARINGS: = 12

const NEARER_SLACK: = 0.25

const MATE_R: = 0.6

const STEP_SPEED: = 2.6


const ARRIVE: = 0.2
const STEP_GIVE_UP: = 1.6

const OPENING: = 1.2

const CROUCH: = 0.55

const RESEARCH: = 2




static var all_on: bool = on and not UserArgs.args.has("--oldownstep")
const RELOOKS: = 6
const RELOOK_S: = 0.3
const ROLLS: Array[float] = [0.7, 1.8]
const ROLL_BEARINGS: = 8
const ROLL_MAX: = 24
const STEP_RINGS_ALL: Array[float] = [0.6, 0.9, 1.3, 1.8, 2.4, 3.0, 3.6]
const ROLL_ASKED: = 10
const FUSE_SLACK: = 0.2



const OLD: = -1
const NONE: = 0
const HELD: = 1

const META: = &"own_nade"

const H_ID: = 0
const H_SPOT: = 1
const H_AIM: = 2
const H_TRIES: = 3
const H_FRAME: = 4
const H_SENT: = 5
const H_T0: = 6
const H_N: = 7

const H_LOOK: = 7


static var stepped: = 0
static var ran: = 0
static var stayed: = 0
static var hugged: = 0
static var at_feet: = 0
static var flat: = 0


static func _now() -> float:
	return float(SimClock.ms()) * 0.001





static func answer(br: SoldierBrain, near: Grenade, near_d: float) -> int:
	if not on or br == null or near == null:
		return OLD
	var s: Soldier = br.body
	if s == null or near.team != s.team:
		return OLD
	if br.in_trench():
		return OLD
	var at: Vector3 = near.global_position
	var frame: int = Engine.get_physics_frames()
	var ats: Array[Vector3] = _of_ours(br, near)

	if near_d <= FEET_ALWAYS:
		_forget(br)
		_count_once(br, near.get_instance_id(), &"OwnNade.at_feet")
		return OLD
	var hold: Array = _live_hold(br, near)
	if not hold.is_empty() and all_on and hold.size() > H_LOOK:

		var now2: float = _now()
		if int(hold[H_TRIES]) < RELOOKS and now2 - float(hold[H_LOOK]) >= RELOOK_S:
			hold[H_LOOK] = now2
			if not _spot_safe(br, ats, hold[H_SPOT]):
				hold[H_TRIES] = int(hold[H_TRIES]) + 1
				var better: Vector3 = _step_all(br, ats, near.fuse)
				if better != Vector3.INF:
					hold[H_SPOT] = better
					hold[H_AIM] = _opening(s.global_position, at)
					hold[H_SENT] = false
					hold[H_T0] = now2
		hold[H_FRAME] = frame
		br.set_meta(META, hold)
		return HELD
	if not hold.is_empty():
		var spot: Vector3 = hold[H_SPOT]
		var here: Vector3 = s.global_position
		var arrived: bool = Vector2(here.x - spot.x, here.z - spot.z).length() <= ARRIVE * 2.0

		if arrived and int(hold[H_TRIES]) < RESEARCH and br._blast_reaches(at):
			hold[H_TRIES] = int(hold[H_TRIES]) + 1
			var again: Vector3 = _step_spot(br, at)
			if again != Vector3.INF:
				hold[H_SPOT] = again
				hold[H_AIM] = _opening(here, at)
				hold[H_SENT] = false
				hold[H_T0] = _now()
		hold[H_FRAME] = frame
		br.set_meta(META, hold)
		return HELD
	var reach: bool = false
	for a0: Vector3 in ats:
		if br._blast_reaches(a0):
			reach = true
			break
	if not reach:

		if br.peek_through != Vector3.INF:
			var here2: Vector3 = s.global_position
			var aim2: = Vector3(br.peek_through.x, here2.y + 1.2, br.peek_through.z)


			var hug: Array = [near.get_instance_id(), here2, aim2, RESEARCH, frame, true, _now()]
			if all_on:
				hug[H_TRIES] = 0
				hug.append(_now())
			br.set_meta(META, hug)
			_count_once(br, near.get_instance_id(), &"OwnNade.hugged")
			return HELD
		_count_once(br, near.get_instance_id(), &"OwnNade.stayed")
		return NONE
	if near_d <= CQB_DIALS.own_feet:
		_forget(br)
		_count_once(br, near.get_instance_id(), &"OwnNade.at_feet")
		return OLD

	if s.is_prone():
		_count_once(br, near.get_instance_id(), &"OwnNade.flat")
		return HELD
	var step: Vector3 = _step_all(br, ats, near.fuse) if all_on else _step_spot(br, at)
	if step == Vector3.INF:
		_run_clear(br, at)
		return HELD
	var made: Array = [near.get_instance_id(), step, _opening(s.global_position, at), 0, frame, false, _now()]
	if all_on:
		made.append(_now())
	br.set_meta(META, made)
	_count(&"OwnNade.stepped")
	return HELD




static func _of_ours(br: SoldierBrain, near: Grenade) -> Array[Vector3]:
	var out: Array[Vector3] = [near.global_position]
	var gm: Game = br.game as Game
	if not all_on or gm == null:
		return out
	var s: Soldier = br.body
	var here: Vector3 = s.global_position
	for gv: Variant in gm.grenades:
		var o: Grenade = gv as Grenade
		if o == null or not is_instance_valid(o) or o == near or not o.live or not o.lethal or o.team != s.team or o.hatch != null:
			continue
		if not TunnelNet.same_storey(here, o.global_position) or br._own_nade_flying(o):
			continue
		if here.distance_to(o.global_position) <= Grenade.BLAST + 1.0:
			out.append(o.global_position)
	return out




static func _live_hold(br: SoldierBrain, near: Grenade = null) -> Array:
	if not br.has_meta(META):
		return []
	var hold: Array = br.get_meta(META) as Array
	if hold.size() < H_N:
		_forget(br)
		return []
	var o: Object = instance_from_id(int(hold[H_ID]))
	if o == null or not is_instance_valid(o) or not (o is Grenade) or not (o as Grenade).live:

		if all_on and near != null and near.live and hold.size() > H_LOOK:
			hold[H_ID] = near.get_instance_id()
			hold[H_LOOK] = - INF
			return hold
		_forget(br)
		return []
	return hold




static func act(br: SoldierBrain, delta: float) -> bool:
	if not on or br == null or not br.has_meta(META):
		return false
	var hold: Array = br.get_meta(META) as Array
	if hold.size() < H_N or int(hold[H_FRAME]) != Engine.get_physics_frames():
		return false
	var s: Soldier = br.body
	if s == null or s.dead or s.downed:
		return false
	var spot: Vector3 = hold[H_SPOT]
	var aim_pt: Vector3 = hold[H_AIM]
	var here: Vector3 = s.global_position
	var off: float = Vector2(spot.x - here.x, spot.z - here.z).length()
	var late: bool = _now() - float(hold[H_T0]) > STEP_GIVE_UP
	if off > ARRIVE and not late:
		if not bool(hold[H_SENT]) or not s.is_moving():
			var way: = PackedVector3Array()
			way.append(spot)
			s.follow(way, STEP_SPEED)
			hold[H_SENT] = true
			br.set_meta(META, hold)
	elif s.is_moving():
		s.halt()
	s.set_lean(Vector3.ZERO, 0.0)
	s.set_stance(CROUCH)


	if br.target_visible() and br._target != null and is_instance_valid(br._target) and not br._target.dead:
		var tp: Vector3 = br._target.chest_position()
		var ft: = Vector3(tp.x - here.x, 0.0, tp.z - here.z)
		if ft.length() > 0.2:
			s.face(ft.normalized(), true)
			s.aim(tp, delta)
			br._try_hipfire(delta, tp)
			return true
	var f: = Vector3(aim_pt.x - here.x, 0.0, aim_pt.z - here.z)
	if f.length() > 0.2:
		s.face(f.normalized(), true)
		s.aim(aim_pt, delta)
	return true



static func holding(br: SoldierBrain) -> bool:
	if not on or br == null or not br.has_meta(META):
		return false
	var hold: Array = br.get_meta(META) as Array
	return hold.size() >= H_N and int(hold[H_FRAME]) == Engine.get_physics_frames()


static func _forget(br: SoldierBrain) -> void :
	if br.has_meta(META):
		br.remove_meta(META)



static func _count_once(br: SoldierBrain, gid: int, what: StringName) -> void :
	var key: String = "%d:%s" % [gid, what]
	if String(br.get_meta(&"own_nade_n", "")) == key:
		return
	br.set_meta(&"own_nade_n", key)
	_count(what)


static func _count(what: StringName) -> void :
	if TickCrew.phase and not TickCrew.tally(what):
		return
	if what == &"OwnNade.stepped":
		stepped += 1
	elif what == &"OwnNade.ran":
		ran += 1
	elif what == &"OwnNade.stayed":
		stayed += 1
	elif what == &"OwnNade.hugged":
		hugged += 1
	elif what == &"OwnNade.at_feet":
		at_feet += 1
	elif what == &"OwnNade.flat":
		flat += 1




static func _opening(from: Vector3, at: Vector3) -> Vector3:
	var d: = Vector3(at.x - from.x, 0.0, at.z - from.z)
	var l: float = d.length()
	if l < 0.05:
		return Vector3(at.x, from.y + 1.3, at.z)
	var k: float = minf(OPENING, l * 0.5)
	return Vector3(from.x + d.x / l * k, from.y + 1.3, from.z + d.z / l * k)





static func _step_spot(br: SoldierBrain, at: Vector3) -> Vector3:
	var s: Soldier = br.body
	if s == null or s._cap == null or not s.is_inside_tree():
		return Vector3.INF
	var gm: Game = br.game as Game
	var here: Vector3 = s.global_position
	var dss: PhysicsDirectSpaceState3D = s.get_world_3d().direct_space_state
	var q: = PhysicsShapeQueryParameters3D.new()
	q.shape = s._cap.shape
	q.collision_mask = Soldier.BODY_MASK
	var d0: float = Vector2(here.x - at.x, here.z - at.z).length()
	var others: Array = gm.near(here, STEP_RINGS[STEP_RINGS.size() - 1] + MATE_R + 0.5) if gm != null else []
	var best: = Vector3.INF
	var best_k: float = INF
	for r: float in STEP_RINGS:
		for k: int in STEP_BEARINGS:
			var a: float = TAU * float(k) / float(STEP_BEARINGS)
			var p: = Vector3(here.x + cos(a) * r, here.y, here.z + sin(a) * r)
			var dp: float = Vector2(p.x - at.x, p.z - at.z).length()
			if dp < d0 - NEARER_SLACK or dp <= CQB_DIALS.own_feet:
				continue
			if _taken(others, s, p):
				continue
			if not _shielded(dss, at, p):
				continue
			var g: Vector3 = SpotFree._ground(dss, q, br.map, here, p, true)
			if g == Vector3.INF:
				continue
			var score: float = r - 0.15 * (dp - d0)
			if score < best_k:
				best_k = score
				best = g
		if best != Vector3.INF:
			break
	return best



static func _spot_safe(br: SoldierBrain, ats: Array[Vector3], p: Vector3) -> bool:
	var s: Soldier = br.body
	if s == null or not s.is_inside_tree():
		return true
	var dss: PhysicsDirectSpaceState3D = s.get_world_3d().direct_space_state
	for a: Vector3 in ats:
		if not _shielded(dss, a, p):
			return false
	return true






static func _step_all(br: SoldierBrain, ats: Array[Vector3], fuse: float) -> Vector3:
	var s: Soldier = br.body
	if s == null or s._cap == null or not s.is_inside_tree() or ats.is_empty():
		return Vector3.INF
	var gm: Game = br.game as Game
	var here: Vector3 = s.global_position
	var dss: PhysicsDirectSpaceState3D = s.get_world_3d().direct_space_state
	var q: = PhysicsShapeQueryParameters3D.new()
	q.shape = s._cap.shape
	q.collision_mask = Soldier.BODY_MASK

	var rolled: Array[Vector3] = []
	for a: Vector3 in ats:
		for rr: float in ROLLS:
			for kb: int in ROLL_BEARINGS:
				if rolled.size() >= ROLL_MAX:
					break
				var ab: float = TAU * float(kb) / float(ROLL_BEARINGS)
				var d: = Vector3(cos(ab) * rr, 0.0, sin(ab) * rr)
				var rq: = PhysicsRayQueryParameters3D.create(a + Vector3.UP * 0.3, a + d + Vector3.UP * 0.3, Soldier.LAYER_WORLD)
				rq.collide_with_areas = false
				if dss.intersect_ray(rq).is_empty():
					rolled.append(a + d)
	var at: Vector3 = ats[0]
	var d0: float = Vector2(here.x - at.x, here.z - at.z).length()
	var others: Array = gm.near(here, STEP_RINGS_ALL[STEP_RINGS_ALL.size() - 1] + MATE_R + 0.5) if gm != null else []
	var best: = Vector3.INF
	var best_open: = 9999
	var asked: = 0
	for r: float in STEP_RINGS_ALL:
		if r / STEP_SPEED + FUSE_SLACK > fuse:
			break
		var ring: Array = []
		for k: int in STEP_BEARINGS:
			var a2: float = TAU * float(k) / float(STEP_BEARINGS)
			var p: = Vector3(here.x + cos(a2) * r, here.y, here.z + sin(a2) * r)
			var dp: float = Vector2(p.x - at.x, p.z - at.z).length()
			if dp < d0 - NEARER_SLACK:
				continue
			var feet: = false
			for a3: Vector3 in ats:
				if Vector2(p.x - a3.x, p.z - a3.z).length() <= CQB_DIALS.own_feet:
					feet = true
					break
			if feet or _taken(others, s, p):
				continue
			var shut: = true
			for a4: Vector3 in ats:
				if not _shielded(dss, a4, p):
					shut = false
					break
			if not shut:
				continue
			var g: Vector3 = SpotFree._ground(dss, q, br.map, here, p, true)
			if g == Vector3.INF:
				continue
			ring.append([r - 0.15 * (dp - d0), g])
		ring.sort_custom( func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
		for c: Array in ring:
			var gp: Vector3 = c[1]
			if asked >= ROLL_ASKED:
				return best
			asked += 1
			var open_n: = 0
			for a5: Vector3 in rolled:
				if not _shielded(dss, a5, gp):
					open_n += 1
					if open_n >= best_open:
						break
			if open_n == 0:
				return gp
			if open_n < best_open:
				best_open = open_n
				best = gp
	return best



static func _taken(others: Array, me: Soldier, p: Vector3) -> bool:
	for o: Variant in others:
		var m: Soldier = o as Soldier
		if m == null or m == me or not is_instance_valid(m) or m.dead:
			continue
		var mp: Vector3 = m.global_position
		if absf(mp.y - p.y) < 1.5 and Vector2(mp.x - p.x, mp.z - p.z).length() < MATE_R:
			return true
	return false



static func _shielded(dss: PhysicsDirectSpaceState3D, at: Vector3, p: Vector3) -> bool:
	var from: Vector3 = at + Vector3.UP * 0.3
	for h: float in [1.3, 0.7]:
		var rq: = PhysicsRayQueryParameters3D.create(from, Vector3(p.x, p.y + h, p.z), Soldier.LAYER_WORLD | Soldier.LAYER_ROOF)
		rq.collide_with_areas = false
		if dss.intersect_ray(rq).is_empty():
			return false
	return true



static func _run_clear(br: SoldierBrain, at: Vector3) -> void :
	var s: Soldier = br.body
	s.add_suppression(0.5)
	s.snatch_gun()
	var away: = Vector3(s.global_position.x - at.x, 0.0, s.global_position.z - at.z)
	if away.length_squared() < 0.04:
		away = - s.global_transform.basis.z
		away.y = 0.0
	var run_to: Vector3 = s.global_position + away.normalized() * (Grenade.BLAST + 2.5)
	_forget(br)
	if not s.is_moving() or br._repath_t <= 0.0:
		br._repath_t = 0.5
		br.cover.release_all_for(s)
		br.cp = null
		br._path_to(run_to, Soldier.RUN_SPEED)
		br._goto(SoldierBrain.State.ADVANCE)
		_count(&"OwnNade.ran")
