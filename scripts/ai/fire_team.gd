class_name FireTeam
extends RefCounted





































static var on: bool = UserArgs.args.has("--fireteam") and not UserArgs.args.has("--oldfireteam")
static var open_on: bool = not UserArgs.args.has("--oldopeningfire")
static var log_on: = UserArgs.args.has("--fireteamlog")
static var stats: = {"teams": 0, "lays": 0, "lay_asks": 0, "joined_door": 0, "released": 0, "marks_open": 0}
const META: = &"fire_team"




const MIN_MEN: = 5
const BIG_MEN: = 8

const DOOR_MIN: = 2

const LAY_EVERY: = 1.6
const LAY_SECS: = 2.4
const LAY_R: = 1.6

const LIFT_M: = 4.0



const LANE_M: = 2.0

const OPEN_R: = 26.0


static func _now() -> float:
	return float(SimClock.ms()) * 0.001


static func _up(m) -> bool:
	return m != null and is_instance_valid(m) and m.body != null and not m.body.dead and not m.body.downed




static func openings(b, door_at: Vector3, feet_y: float) -> Array[Vector3]:
	var out: Array[Vector3] = []
	if b == null:
		return out
	var wins: Array[Vector3] = []
	for o in b.windows:
		var p: Vector3 = o.pos
		if absf(p.y - feet_y) > 2.6:
			continue
		var m: = Vector3(p.x, feet_y + 1.35, p.z)
		if Vector2(m.x - door_at.x, m.z - door_at.z).length() <= OPEN_R:
			wins.append(m)
	wins.sort_custom( func(x: Vector3, y: Vector3) -> bool: return door_at.distance_squared_to(x) < door_at.distance_squared_to(y))
	out.append_array(wins)
	var drs: Array[Vector3] = []
	for o in b.doors:
		var p: Vector3 = o.pos
		if Vector2(p.x - door_at.x, p.z - door_at.z).length() < 2.0:
			continue
		drs.append(Vector3(p.x, feet_y + 1.2, p.z))
	drs.sort_custom( func(x: Vector3, y: Vector3) -> bool: return door_at.distance_squared_to(x) < door_at.distance_squared_to(y))
	out.append_array(drs)
	return out




static func marks(sq: Squad, into: Vector3, known: Array, ours: Array) -> Array:
	if not open_on or sq == null or sq.game == null or sq.game.get("arena") == null or sq.game.arena == null:
		return known
	var b = sq.game.arena.building_at(into, 0.6)
	if b == null:
		return known
	var door_at: Vector3 = sq.breach_at if sq.breach_at != Vector3.INF else into
	var out: Array = known.duplicate()
	var added: = 0
	for o: Vector3 in openings(b, door_at, into.y):
		var dup: = false
		for q in out:
			if (q as Vector3).distance_to(o) < 1.5:
				dup = true
				break
		if dup:
			continue
		out.append(o)
		added += 1
	if added > 0 and not TickCrew.phase:
		stats["marks_open"] = int(stats["marks_open"]) + added
	if ours.is_empty():
		return out
	var keep: Array = []
	for q in out:
		var near: = false
		for m in ours:
			if _up(m) and (m.body.global_position as Vector3).distance_to(Vector3((q as Vector3).x, m.body.global_position.y, (q as Vector3).z)) < LIFT_M:
				near = true
				break
		if not near:
			keep.append(q)
	return keep



static func _pick(sq: Squad, live: Array, n: int) -> Array:
	var ranked: Array = live.duplicate()
	ranked.sort_custom( func(x, y):
		var gx: bool = x.body.cls != null and bool(x.body.cls.has_bipod)
		var gy: bool = y.body.cls != null and bool(y.body.cls.has_bipod)
		if gx != gy:
			return gx
		return x.body.global_position.distance_squared_to(sq.breach_at) > y.body.global_position.distance_squared_to(sq.breach_at))
	return ranked.slice(0, n)




static func split(sq: Squad, live: Array, into: Vector3) -> Array:
	if not on or sq == null:
		return live
	var b: = int(sq.breach)
	var outside: bool = sq.block_clear == null and sq.breach_at != Vector3.INF\
	and (b == Squad.Breach.APPROACH or b == Squad.Breach.STACK or b == Squad.Breach.PEEK or b == Squad.Breach.FRAG)
	if not outside or (sq.assault != null and sq.assault.active()) or not sq._cross_held(into):
		if sq.has_meta(META):
			_release(sq)
		return live
	var st: Dictionary = sq.get_meta(META, {})
	if st.is_empty() or (st.door as Vector3).distance_to(sq.breach_at) > 1.0:
		if live.size() < MIN_MEN:
			return live
		var n: int = 3 if live.size() >= BIG_MEN else 2
		st = {"door": sq.breach_at, "men": _pick(sq, live, n), "lay_t": - INF, "i": 0}
		stats["teams"] = int(stats["teams"]) + 1
		PlayLog.note("CLEAR", "%s: %d hold and fire on the building, %d go for the door" % [sq.name, n, live.size() - n])
		if log_on:
			var names: = PackedStringArray()
			for m in st.men:
				names.append(String(m.body.name))
			print("[fireteam] %s: the fire team is %s; %d go for the door" % [sq.name, ", ".join(names), live.size() - n])

	var ft: Array = []
	for m in st.men:
		if _up(m) and live.has(m):
			ft.append(m)
	var door_team: Array = []
	for m in live:
		if not ft.has(m):
			door_team.append(m)
	while door_team.size() < DOOR_MIN and not ft.is_empty():
		var nearest = null
		var nd: = INF
		for m in ft:
			var d: float = m.body.global_position.distance_to(sq.breach_at)
			if d < nd:
				nd = d
				nearest = m
		ft.erase(nearest)
		door_team.append(nearest)
		stats["joined_door"] = int(stats["joined_door"]) + 1
	st.men = ft
	sq.set_meta(META, st)
	if ft.is_empty():
		return live
	var now0: = _now()
	for m in ft:
		sq.orders[m] = Squad.Order.BASE_OF_FIRE


		m.fire_team_t = now0

		m.stack_at = Vector3.INF
		m.peek_post = Vector3.INF
		m.peek_through = Vector3.INF
	_lay(sq, st, ft, door_team, into)
	return door_team




static func _lane_ok(sq: Squad, m, aim: Vector3) -> bool:
	var s: Soldier = m.body
	var from: Vector3 = s.muzzle_origin(aim)
	if not m._lane_spares_friends(from, aim):
		return false
	for o in sq.members:
		if o == null or o == m or not _up(o):
			continue
		var chest: Vector3 = o.body.chest_position()
		if Geometry3D.get_closest_point_to_segment(chest, from, aim).distance_to(chest) < LANE_M:
			return false
	return true



static func _lay(sq: Squad, st: Dictionary, ft: Array, door_team: Array, into: Vector3) -> void :
	var now: = _now()

	for m in ft:
		if m.direct_job != null and m.direct_job.kind == SoldierBrain.DIRECT.Kind.SUPPRESS:
			var ja: Vector3 = m.direct_job.at
			if not _lane_ok(sq, m, Vector3(ja.x, ja.y + 1.1, ja.z)):
				SoldierBrain.DIRECT.cease([m])
				stats["ceased"] = int(stats.get("ceased", 0)) + 1
	if now - float(st.lay_t) < LAY_EVERY or not SoldierBrain.DIRECT.on:
		return
	st.lay_t = now
	var ms: Array = marks(sq, into, sq._cross_marks(into), door_team)
	if ms.is_empty():
		return
	stats["lay_asks"] = int(stats["lay_asks"]) + 1
	var probe = SoldierBrain.DIRECT.Job.new()
	var i: int = int(st.i)
	var laid: = 0
	for m in ft:
		i += 1
		var s: Soldier = m.body
		if m.direct_on or s.carrier != null or s.is_moving() or s.dry() or m.fire_saving() or s.reloading or s.throwing:
			continue
		if m.has_target() and m.target_visible():
			continue
		if m.direct_job != null and m.direct_job.kind != SoldierBrain.DIRECT.Kind.SUPPRESS:
			continue


		var mine: Array = ms.duplicate()
		var here: Vector3 = s.global_position
		mine.sort_custom( func(x: Vector3, y: Vector3) -> bool: return here.distance_squared_to(x) < here.distance_squared_to(y))
		var first_n: int = mini(3, mine.size())
		for j in mine.size():
			var at: Vector3 = mine[(i + j) % first_n] if j < first_n else mine[j]
			probe.at = Vector3(at.x, at.y - 1.1, at.z)
			if not _lane_ok(sq, m, at) or not SoldierBrain.DIRECT._has_line(m, probe):
				continue
			if SoldierBrain.DIRECT.lay_fire([m], Vector3(at.x, at.y - 1.1, at.z), LAY_R, LAY_SECS) > 0:
				laid += 1
				if log_on:
					print("[fireteam] %s %s lays on a mark %.0f m off, %.1f m up" % [sq.name, s.name, 
						s.global_position.distance_to(at), at.y - s.global_position.y])
			break
	st.i = i
	if laid > 0:
		stats["lays"] = int(stats["lays"]) + laid



static func _release(sq: Squad) -> void :
	var st: Dictionary = sq.get_meta(META, {})
	var men: Array = st.get("men", [])
	var mine: Array = []
	for m in men:
		if _up(m):
			mine.append(m)
	if not mine.is_empty():
		SoldierBrain.DIRECT.cease(mine)
		stats["released"] = int(stats["released"]) + 1
		if log_on:
			print("[fireteam] %s: the entry: the fire team follows in" % sq.name)
	sq.remove_meta(META)





static func play_marks(ap, sq: Squad, live: Array, targets: Array) -> Array:
	if not open_on or ap == null or sq == null or int(ap.play) != int(AssaultPlay.Play.BREACH):
		return targets
	var b = ap.get("_house")
	if b == null or not is_instance_valid(b) or targets.size() >= live.size():
		return targets
	var door = ap.get("_door")
	var door_at: Vector3 = door.pos if door != null else (b.centre as Vector3)
	var feet_y: float = float(door_at.y) if door != null else 0.0
	var out: Array = targets.duplicate()
	for o: Vector3 in openings(b, door_at, feet_y):
		var near: = false
		for m in live:
			if _up(m) and Vector2(m.body.global_position.x - o.x, m.body.global_position.z - o.z).length() < LIFT_M:
				near = true
				break
		if not near:
			out.append(Vector3(o.x, o.y - 1.1, o.z))
	return out
