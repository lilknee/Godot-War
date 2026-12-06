class_name RtsTrenchRush
extends RefCounted


























































const STRAT: = preload("res://scripts/logistics/general_strategy.gd")
const CARRIER_DRIVE: = preload("res://scripts/vehicles/carrier_drive.gd")



static var foundation_on: bool = not UserArgs.args.has("--oldcarriers")

static var mounted_on: bool = not UserArgs.args.has("--oldmounted")

const RIDE_NEAR: = 55.0













const POS_OFF: = 16.0


const FILL_NEAR: = 45.0
static var any_pos_on: bool = not UserArgs.args.has("--oldanyposition")









static var mounted_go_on: bool = not UserArgs.args.has("--oldmountedgo")
static var carrier_need_on: bool = not UserArgs.args.has("--oldcarrierneed")

const RUN_SPEED: = 4.0
const RUN_SLACK: = 25.0







static var walk_on: bool = not UserArgs.args.has("--nowalkbehind")
const WALK_OUT: = 35.0
const WALK_MAX: = 50.0
const HULL_WALK_PATH: = "res://scripts/ai/hull_walk.gd"


static func mounted_go(force, team: int, g: Dictionary, defended: bool) -> bool:
	if not (mounted_go_on and foundation_on and any_pos_on) or not defended\
	or int(g.plan) == RtsForce.Plan.PROBE or int(g.plan) == RtsForce.Plan.AIRBORNE:
		return false
	var cars: = 0
	for v in g.hulls:
		if not is_instance_valid(v):
			continue
		var hv: Vehicle = v
		if not hv.dead and not hv.tracks_dead and hv.bay != null and hv.is_transport():
			cars += 1
	if cars == 0:
		return false
	var men: = 0
	for sq in g.secs:
		if sq != null and is_instance_valid(sq) and _men(sq) >= 2 and not _engaged(sq) and (sq.hulls as Array).is_empty():
			men += _men(sq)
	return men >= RtsForce.SECTION_MIN_MEN



static func rush_like(p: CommanderPersonality) -> float:
	var w: float = STRAT.w(p, &"plan_rush", 0.0)
	return maxf(w, 1.0) if foundation_on else w



static func smoke_like(p: CommanderPersonality) -> float:
	var w: float = STRAT.w(p, &"plan_smoke", 0.0)
	return maxf(w, 1.0) if foundation_on else w




static func holding_carriers(g: Dictionary, at: Vector3) -> bool:
	if not foundation_on or g.has("rush"):
		return false
	var no: Dictionary = g.get("rush_no", {})
	if no.is_empty() or (no.at as Vector3).distance_to(at) >= 5.0:
		return false
	return bool(no.dice) and int(no.n) < TRIES




static func _engaged(sq) -> bool:
	if not sq.in_contact():
		return false
	var c: Vector3 = sq.centre()
	for k in sq.known:
		var e: Dictionary = sq.known[k]
		if e.has("pos") and c.distance_to(e.pos as Vector3) <= RIDE_NEAR:
			return true
	for m in sq.alive():
		if m.body != null and is_instance_valid(m.body) and float(m.body.suppression) >= Squad.CALM_SUPPRESSION:
			return true
	return false


const NEAR: = 110.0
const SPAN: = 46.0

const GAP: = 11.0
const LIP: = 5.5


const PICKUP: = 26.0
const ENOUGH: = 0.6
const LOAD_SOME: = 16.0
const LOAD_MAX: = 40.0


const STOP_R: = 3.5
const STOP_FAR: = 12.0
const RUN_MAX: = 75.0
const HURT_OUT: = 0.35


const COVER_T: = 7.0
const OUT_MAX: = 14.0
const BACK: = 42.0
const STORM_HOLD: = 50.0

const HOT_FROM: = 0.5

const TRIES: = 6
const TRY_GAP: = 9.0

enum {LOAD, RUN, COVER, DONE, WALK}



static func driving(g: Dictionary) -> bool:


	if not running(g):
		return false
	for row: Dictionary in (g.rush as Dictionary).cars:
		if int(row.stage) == LOAD or int(row.stage) == RUN or int(row.stage) == WALK:
			return true
	return false


static func running(g: Dictionary) -> bool:
	return g.has("rush") and not bool((g.rush as Dictionary).get("over", false))



static func drives(g: Dictionary, hv: Vehicle) -> bool:
	if not running(g) or hv == null:
		return false
	for row: Dictionary in (g.rush as Dictionary).cars:
		if row.v == hv and int(row.stage) != DONE:
			return true
	return false







static func shape(force, team: int, p: CommanderPersonality, plan: int, target: Dictionary, comp: Dictionary) -> void :


	if mounted_on:
		return
	var like: float = rush_like(p)
	if like <= 0.0 or plan == RtsForce.Plan.PROBE or plan == RtsForce.Plan.AIRBORNE:
		return
	if float(target.get("d", 0.0)) < RtsForce.WEAK_THREAT:
		return
	var want: Dictionary = comp.want
	var secs: int = int(want.get("sec", 1))
	want["carrier"] = maxi(int(want.get("carrier", 0)), clampi(int(ceil(float(secs) * 0.6 * minf(like, 1.0))), 1, 3))




	if carrier_need_on and foundation_on and comp.has("need"):
		var need: Dictionary = comp.need
		need["carrier"] = maxi(int(need.get("carrier", 0)), 1)




static func riders_out(force, team: int, p: CommanderPersonality, g: Dictionary, pool: Array, tgt: Dictionary, 
		now: float) -> Array:
	var like: float = rush_like(p)
	if like <= 0.0 and not g.has("rush"):
		return pool
	var at: Vector3 = tgt.at
	if not g.has("rush"):


		var no: Dictionary = g.get("rush_no", {})
		if no.is_empty() or (no.at as Vector3).distance_to(at) >= 5.0:
			no = {"at": at, "n": 0, "t": - INF, "dice": true}
			if like < 1.0 and force.cmd.brain != null\
			and (force.cmd.brain._rand(team) as RandomNumberGenerator).randf() > like:
				no.dice = false
				STRAT.note(force.cmd, team, "norush_dice")
			g["rush_no"] = no
		if not bool(no.dice) or int(no.n) >= TRIES or now - float(no.t) < TRY_GAP:
			return pool
		no.n = int(no.n) + 1
		no.t = now
		var made: = _begin(force, team, g, pool, at, now, int(no.n) >= TRIES, tgt)
		if made.is_empty():
			return pool
		g["rush"] = made
	var st: Dictionary = g.rush

	st["asked"] = now

	if (st.at as Vector3).distance_to(at) > 5.0:
		_stop(st)
		g.erase("rush")
		return pool
	var riders: Dictionary = st.riders
	if riders.is_empty():
		return pool
	var out: Array = []
	for sq in pool:
		if not riders.has(sq.get_instance_id()):
			out.append(sq)
	return out






static func carry_on(force, team: int, g: Dictionary, now: float) -> void :
	if not g.has("rush"):
		return
	var st: Dictionary = g.rush
	if bool(st.get("over", false)):
		return
	if st.has("seen") and float(st.get("asked", - INF)) < float(st.seen):
		_stop(st)
		return
	st["seen"] = now
	_advance(force, team, g, st, now)



static func ended(g: Dictionary) -> void :
	if g.has("rush") and not bool((g.rush as Dictionary).get("over", false)):
		_stop(g.rush)







static func _cells(force, team: int, at: Vector3) -> Array:
	var out: Array = []
	var cmd = force.cmd
	if cmd == null or cmd.game == null or cmd.game.trench == null:
		return out
	var tn: TrenchNet = cmd.game.trench
	var known: Dictionary = cmd._pic(team).trench
	for c in known:
		if not tn.is_dug_key(c):
			continue
		var q: Vector3 = tn.centre_of(c)
		if Vector2(q.x - at.x, q.z - at.z).length() <= NEAR:
			out.append(Vector3(q.x, 0.0, q.z))
	return out



static func _face_half(tgt: Dictionary) -> float:
	var r = tgt.get("ref")
	if r != null and is_instance_valid(r):
		if r is Fob:
			var tr: Rect2 = (r as Fob).traffic_rect()
			return maxf(tr.size.x, tr.size.y) * 0.5
		if r is Facility:
			return float(Facility.PAD[(r as Facility).kind]) * 0.5
	return 4.0





static func _pos_places(force, at: Vector3, from: Vector3, n: int, half: float) -> Array:
	var back: = Vector3(from.x - at.x, 0.0, from.z - at.z)
	if back.length_squared() < 1.0:
		return []
	back = back.normalized()
	var perp: = Vector3( - back.z, 0.0, back.x)
	var map = force.cmd.game.map
	var tn: TrenchNet = force.cmd.game.trench
	var out: Array = []
	var offs: Array = [0.0]
	for k in range(1, 4):
		offs.append(GAP * float(k))
		offs.append( - GAP * float(k))
	for s in offs:
		if out.size() >= n:
			break
		var p: Vector3 = at + back * (half + POS_OFF) + perp * float(s)
		if map != null and (map.is_vehicle_blocked(p) or map.is_solid_world(p)):
			var free: Vector3 = map.nearest_free_vehicle(p)
			if Vector2(free.x - p.x, free.z - p.z).length() > 9.0:
				continue
			p = free
		if tn != null and tn.contains_point(p):
			continue
		var walk: = Vector3.INF
		if walk_on:
			var wq: Vector3 = p + back * WALK_OUT
			if map != null and (map.is_vehicle_blocked(wq) or map.is_solid_world(wq)):
				var wf: Vector3 = map.nearest_free_vehicle(wq)
				wq = wf if Vector2(wf.x - wq.x, wf.z - wq.z).length() <= 9.0 else Vector3.INF
			if wq != Vector3.INF and not (tn != null and tn.contains_point(wq)):
				walk = Vector3(wq.x, 0.0, wq.z)
		out.append({"cell": Vector3(at.x, 0.0, at.z), "drop": Vector3(p.x, 0.0, p.z), "back": back, "pos": true, 
			"walk": walk})
	return out





static func _places(force, team: int, at: Vector3, from: Vector3, n: int, half: = 4.0) -> Array:
	var cells: = _cells(force, team, at)
	if n <= 0:
		return []

	if cells.is_empty():
		return _pos_places(force, at, from, n, half) if foundation_on and any_pos_on else []
	var near: = Vector3.INF
	var near_d: = INF
	for q: Vector3 in cells:
		var d: = Vector2(q.x - from.x, q.z - from.z).length()
		if d < near_d:
			near_d = d
			near = q
	var back: = Vector3(from.x - near.x, 0.0, from.z - near.z)
	if back.length_squared() < 1.0:
		return []
	back = back.normalized()
	var perp: = Vector3( - back.z, 0.0, back.x)

	var along: Array = []
	for q: Vector3 in cells:
		if Vector2(q.x - near.x, q.z - near.z).length() <= SPAN:
			along.append([(q - near).dot(perp), q])
	along.sort_custom( func(a, b) -> bool: return absf(float(a[0])) < absf(float(b[0])))
	var tn: TrenchNet = force.cmd.game.trench
	var map = force.cmd.game.map
	var out: Array = []
	var taken: Array = []
	for row: Array in along:
		if out.size() >= n:
			break
		var s: = float(row[0])
		var clash: = false
		for t in taken:
			if absf(float(t) - s) < GAP:
				clash = true
				break
		if clash:
			continue
		var q: Vector3 = row[1]

		var drop: = Vector3.INF
		for k in 4:
			var p: = q + back * (LIP + float(k) * TrenchNet.CELL)
			if tn.contains_point(p):
				continue
			if map != null and (map.is_vehicle_blocked(p) or map.is_solid_world(p)):
				var free: Vector3 = map.nearest_free_vehicle(p)
				if Vector2(free.x - q.x, free.z - q.z).length() > LIP + 9.0 or tn.contains_point(free):
					continue
				p = Vector3(free.x, 0.0, free.z)
			drop = p
			break
		if drop == Vector3.INF:
			continue
		taken.append(s)
		out.append({"cell": q, "drop": drop, "back": back})
	return out






static func _men(sq) -> int:
	return (sq.alive() as Array).size() if sq != null and is_instance_valid(sq) else 0



static func _begin(force, team: int, g: Dictionary, pool: Array, at: Vector3, now: float, last: bool, 
		tgt: = {}) -> Dictionary:
	var cmd = force.cmd
	if cmd == null or cmd.armour == null:
		return {}

	var cars: Array = []
	for v in g.hulls:

		if not is_instance_valid(v):
			continue
		var hv: Vehicle = v
		if hv.dead or hv.tracks_dead or hv.bay == null or not hv.is_transport():
			continue
		if cmd.armour.busy(hv) or hv.bay.aboard() > 0:
			continue
		cars.append(hv)

	if cars.is_empty():
		if last:
			STRAT.note(cmd, team, "norush_hulls")
		return {}
	var from: Vector3 = force._centre(g)
	var places: = _places(force, team, at, from, cars.size(), _face_half(tgt))
	if places.is_empty():
		if last:
			STRAT.note(cmd, team, "norush_trench")
		return {}

	var secs: Array = []
	for sq in pool:

		if sq != null and is_instance_valid(sq) and _men(sq) >= 2 and not (_engaged(sq) if foundation_on else sq.in_contact())\
		and (sq.hulls as Array).is_empty():
			secs.append(sq)
	secs.sort_custom( func(a, b) -> bool: return _men(a) > _men(b))


	cars.sort_custom( func(a, b) -> bool: return (a as Vehicle).bay.inside_capacity() > (b as Vehicle).bay.inside_capacity())
	var used: = {}
	var rows: Array = []
	var riders: = {}
	for hv: Vehicle in cars:
		if rows.size() >= places.size():
			break
		var seats: int = hv.bay.inside_capacity()
		var mine: Array = []
		for sq in secs:
			var n: = _men(sq)
			if used.has(sq.get_instance_id()) or n > seats or n < RtsForce.SECTION_MIN_MEN:
				continue
			mine.append(sq)
			used[sq.get_instance_id()] = true
			seats -= n
			break
		if mine.is_empty():
			continue

		for sq in secs:
			var n: = _men(sq)
			if used.has(sq.get_instance_id()) or n > seats or n > RtsForce.SECTION_MIN_MEN:
				continue
			mine.append(sq)
			used[sq.get_instance_id()] = true
			seats -= n
			break

		if foundation_on and any_pos_on:
			var first_c: Vector3 = mine[0].centre()
			for sq in secs:
				var n2: = _men(sq)
				if used.has(sq.get_instance_id()) or n2 > seats or n2 < 1\
				or (sq.centre() as Vector3).distance_to(first_c) > FILL_NEAR:
					continue
				mine.append(sq)
				used[sq.get_instance_id()] = true
				seats -= n2
		var pl: Dictionary = places[rows.size()]
		rows.append({"v": hv, "secs": mine, "cell": pl.cell, "drop": pl.drop, "back": pl.back, "stage": LOAD, 
			"t": now, "out_t": - INF, "pos": bool(pl.get("pos", false)), "walk": pl.get("walk", Vector3.INF)})
		for sq in mine:
			riders[sq.get_instance_id()] = true
	if rows.is_empty():
		if last:
			STRAT.note(cmd, team, "norush_men")
		return {}

	var hot: = false
	if cmd.brain != null:
		var def: Dictionary = cmd.brain.defence(team, (rows[0] as Dictionary).cell, 60.0)
		hot = float((def.mix as Dictionary).get(RtsEstimator.Role.AT, 0.0)) >= HOT_FROM
	var men: = 0
	for row: Dictionary in rows:
		for sq in row.secs:
			men += _men(sq)

			cmd._assign(sq, {"at": sq.centre(), "task": RtsCommander.Task.MUSTER, "score": 99.0, "ref": null})
	STRAT.note(cmd, team, "rushes")
	var on_pos: bool = bool((rows[0] as Dictionary).get("pos", false))
	if on_pos:
		STRAT.note(cmd, team, "rushes_pos")
	force._event(team, "F%d %s: %d hulls, %d men aboard them, to %s at (%d,%d)%s" % [
		int(g.id), "THE MOUNTED ASSAULT" if on_pos else "THE TRENCH RUSH", rows.size(), men, 
		"the position" if on_pos else "the lip of their trench", roundi(((rows[0] as Dictionary).cell as Vector3).x), 
		roundi(((rows[0] as Dictionary).cell as Vector3).z), ", rockets believed there: weaving in" if hot else ""])
	return {"stage": LOAD, "since": now, "at": at, "hot": hot, "cars": rows, "riders": riders, "over": false}


static func _advance(force, team: int, g: Dictionary, st: Dictionary, now: float) -> void :
	var cmd = force.cmd
	var riders: Dictionary = st.riders
	var all_in: = true
	var live: = 0
	for row: Dictionary in st.cars:
		var hv: Vehicle = row.v if row.v != null and is_instance_valid(row.v) else null
		var gone: bool = hv == null or hv.dead or hv.bay == null
		match int(row.stage):
			LOAD:
				if gone or hv.tracks_dead:
					_free_row(row, riders)
					continue
				live += 1
				var mid: = Vector3.ZERO
				var n: = 0
				var men: = 0
				for sq in row.secs:
					if sq != null and is_instance_valid(sq) and _men(sq) > 0:
						mid += sq.centre() as Vector3
						n += 1
						men += _men(sq)
				if n == 0:
					_free_row(row, riders)
					live -= 1
					continue
				mid /= float(n)
				if hv.global_position.distance_to(mid) > PICKUP:
					_go(cmd, hv, mid)
					all_in = false
					continue
				_hold(cmd, hv, mid)
				if not row.has("open_t"):
					row["open_t"] = now
				for sq in row.secs:
					if sq == null or not is_instance_valid(sq):
						continue
					for m in sq.alive():
						hv.bay.order_aboard(m.body)

				var inb: int = hv.bay.aboard()
				if inb < men and not (now - float(row.open_t) > LOAD_SOME and inb >= maxi(1, int(float(men) * ENOUGH))
						and hv.bay.walking_in() == 0):
					all_in = false
			RUN:
				live += 1
				if gone:
					_out(cmd, team, row, now)
					continue
				var drive = CARRIER_DRIVE.of(hv)
				if drive != null:
					drive.rush_hot = bool(st.hot)
				var to: Vector3 = _run_to(row)
				var gap: = Vector2(hv.global_position.x - to.x, hv.global_position.z - to.z).length()

				var there: bool = gap <= STOP_R or (gap <= STOP_FAR and not hv.has_orders())
				if there or now - float(row.t) > float(row.get("run_max", RUN_MAX)) or hv.tracks_dead or hv.bay.aboard() == 0\
				or hv.hp < hv.max_hp() * HURT_OUT:
					_out(cmd, team, row, now)
				else:
					_go(cmd, hv, to)
			WALK:
				live += 1
				_walk_step(cmd, team, row, hv, gone, now)
			COVER:
				live += 1
				if not gone:
					_hold(cmd, hv, hv.global_position)

				var empty: bool = gone or hv.bay.aboard() == 0
				if empty:
					_ride(row, false)
				var stood: float = now - float(row.out_t)
				var cover: float = 0.0 if bool(st.hot) else COVER_T
				if gone or (empty and stood > cover) or stood > cover + OUT_MAX:
					_ride(row, false)
					if not gone and not hv.tracks_dead:
						var post: Vector3 = (row.drop as Vector3) + (row.back as Vector3) * BACK
						var map = cmd.game.map
						if map != null and (map.is_vehicle_blocked(post) or map.is_solid_world(post)):
							post = map.nearest_free_vehicle(post)
						_go(cmd, hv, Vector3(post.x, 0.0, post.z))
					row.stage = DONE
				_keep_storming(cmd, row)
			DONE:

				if now - float(row.out_t) > STORM_HOLD:
					for sq in row.secs:
						if sq != null and is_instance_valid(sq):
							riders.erase(sq.get_instance_id())
				else:
					live += 1
					_keep_storming(cmd, row)


	var smoke_wait: bool = now < float(g.get("smoke_hold_until", - INF))
	if int(st.stage) == LOAD and not smoke_wait and (all_in or now - float(st.since) > LOAD_MAX):
		var going: = 0
		for row: Dictionary in st.cars:
			if int(row.stage) != LOAD:
				continue
			var hv: Vehicle = row.v
			if hv.bay.aboard() <= 0:
				hv.bay.release_claims()
				_free_row(row, riders)
				continue
			hv.bay.release_claims()
			row.stage = RUN
			row.t = now

			row["run_max"] = maxf(RUN_MAX, Vector2(hv.global_position.x - (row.drop as Vector3).x, 
				hv.global_position.z - (row.drop as Vector3).z).length() / RUN_SPEED + RUN_SLACK)
			var drive = CARRIER_DRIVE.of(hv)
			if drive != null:


				drive.sq = row.secs[0]
				drive.active = true
				drive._for = _run_to(row)
				drive.rush_hot = bool(st.hot)

			_ride(row, true)
			_go(cmd, hv, _run_to(row))
			going += 1
		st.stage = RUN
		st.since = now
		if going > 0:
			STRAT.note(cmd, team, "rush_hulls", going)
	if live == 0:
		st.over = true
		riders.clear()




static func _out(cmd, team: int, row: Dictionary, now: float) -> void :
	var hv: Vehicle = row.v if row.v != null and is_instance_valid(row.v) else null
	if hv != null:
		var drive = CARRIER_DRIVE.of(hv)
		if drive != null:
			drive.rush_hot = false
		CARRIER_DRIVE.release(hv)
		if not hv.dead and hv.bay != null and hv.bay.aboard() > 0:
			hv.bay.unload(row.cell)
			STRAT.note(cmd, team, "rush_out")

		if walk_on and not hv.dead and not hv.tracks_dead and hv.bay != null\
		and (row.get("walk", Vector3.INF) as Vector3) != Vector3.INF:
			row.stage = WALK
			row["walk_t"] = now
			return

	if hv == null or hv.dead or hv.bay == null or hv.bay.aboard() == 0:
		_ride(row, false)
	row.stage = COVER
	row.out_t = now
	_keep_storming(cmd, row)



static func _run_to(row: Dictionary) -> Vector3:
	var w: Vector3 = row.get("walk", Vector3.INF)
	return w if walk_on and w != Vector3.INF else row.drop





static func _walk_step(cmd, team: int, row: Dictionary, hv: Vehicle, gone: bool, now: float) -> void :
	var over: bool = gone or hv.tracks_dead
	if not over and hv.bay.aboard() > 0 and now - float(row.walk_t) < 12.0:
		_hold(cmd, hv, hv.global_position)
		return
	if not over:
		_ride(row, false)
		if not row.has("walking"):
			var brains: Array = []
			for sq in row.secs:
				if sq != null and is_instance_valid(sq):
					for m in sq.alive():
						brains.append(m)
			var w = load(HULL_WALK_PATH).attach(cmd.game, hv, brains, false)
			row["walking"] = w != null
			row["walk_t"] = now
			if w != null:
				STRAT.note(cmd, team, "walk_behind")
				walks += 1
		var gap: = Vector2(hv.global_position.x - (row.drop as Vector3).x, hv.global_position.z - (row.drop as Vector3).z).length()
		over = not bool(row.walking) or hv.hull_walk == null or gap <= STOP_FAR or now - float(row.walk_t) > WALK_MAX\
		or hv.hp < hv.max_hp() * HURT_OUT
		if not over:
			_go(cmd, hv, row.drop)
			return
	_walk_end(hv)
	_ride(row, false)
	row.stage = COVER
	row.out_t = now
	_keep_storming(cmd, row)


static func _walk_end(hv) -> void :
	if hv != null and is_instance_valid(hv) and hv.hull_walk != null:
		hv.hull_walk.end("the rush's walk over")



static var walks: = 0



static func _keep_storming(cmd, row: Dictionary) -> void :
	var cell: Vector3 = row.cell
	for sq in row.secs:
		if sq == null or not is_instance_valid(sq) or _men(sq) == 0:
			continue
		if sq.cmd == Squad.Cmd.ASSAULT and (sq.cmd_at as Vector3).distance_to(cell) < 1.0:
			continue
		cmd._assign(sq, {"at": cell, "task": RtsCommander.Task.STORM, "score": 99.0, "ref": null})



static func _ride(row: Dictionary, on: bool) -> void :
	for sq in row.secs:
		if sq != null and is_instance_valid(sq):
			sq.ride_on = on


static func _free_row(row: Dictionary, riders: Dictionary) -> void :
	_ride(row, false)
	row.stage = DONE
	row.out_t = - INF
	for sq in row.secs:
		if sq != null and is_instance_valid(sq):
			riders.erase(sq.get_instance_id())



static func _go(cmd, hv: Vehicle, at: Vector3) -> void :
	if hv.pit != null:
		hv.leave_pit(at)
	elif hv.dest == Vector3.INF or (hv.dest as Vector3).distance_to(at) > 4.0:
		if hv.global_position.distance_to(at) > 3.0:
			hv.order_to(at)
	cmd.armour.note_order(hv)










static var hold_on: bool = not UserArgs.args.has("--oldrushhold")


static func _hold(cmd, hv: Vehicle, at: Vector3) -> void :
	if not hold_on or hv == null or not is_instance_valid(hv) or hv.dead:
		return
	if hv.has_orders() and hv.dest != Vector3.INF and Vector2((hv.dest as Vector3).x - at.x, (hv.dest as Vector3).z - at.z).length() > PICKUP:
		hv.stop()
	cmd.armour.note_order(hv)



static func _stop(st: Dictionary) -> void :
	for row: Dictionary in st.cars:
		_ride(row, false)
		var hv: Vehicle = row.v if row.v != null and is_instance_valid(row.v) else null
		if hv == null:
			continue
		var drive = hv.carrier_drive
		if drive != null:
			drive.rush_hot = false
		CARRIER_DRIVE.release(hv)
		if int(row.stage) == WALK:
			_walk_end(hv)
		if hv.bay != null and not hv.dead:
			if hv.bay.aboard() > 0:
				hv.bay.unload(row.cell)
			else:
				hv.bay.release_claims()
	(st.riders as Dictionary).clear()
	st.over = true
