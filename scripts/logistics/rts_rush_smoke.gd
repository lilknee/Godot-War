class_name RtsRushSmoke
extends RefCounted







































const STRAT: = preload("res://scripts/logistics/general_strategy.gd")
const RUSH: = preload("res://scripts/logistics/rts_trench_rush.gd")


static var on: bool = UserArgs.args.has("--rushsmoke") and not UserArgs.args.has("--norushsmoke")







static var foundation: bool = not UserArgs.args.has("--oldcarriers") and not UserArgs.args.has("--norushsmoke")
const BRING_LONG: = 75.0
const TRIES_LONG: = 10


const KEEP_FOR_SCREEN: = 12




const SHORT: = 26.0


const POS_SHORT: = 9.0

const WIDTH_BASE: = 10.0
const WIDTH_EACH: = 4.0

const WIDTH_MOST: = 22.0


const UP: = 2
const WAIT: = 34.0

const SECOND_GAP: = 2.0

const MOST: = 3

const MOST_RUN: = 4

const TRIES: = 6
const TRY_GAP: = 6.0
const BRING: = 40.0

const RENEW: = 16.0
const RENEW_FAR: = 45.0

const NEAR_LINE: = 20.0

const HOLD_PASS: = 8.0

enum {ASK, LAID, OVER}




static func step(force, team: int, p: CommanderPersonality, g: Dictionary, tgt: Dictionary, pool: Array, now: float) -> bool:
	var hold: = _step(force, team, p, g, tgt, pool, now)


	g["smoke_hold_until"] = now + HOLD_PASS if hold else - INF
	return hold


static func _step(force, team: int, p: CommanderPersonality, g: Dictionary, tgt: Dictionary, pool: Array, now: float) -> bool:
	if not (on or foundation):
		return false
	var like: float = RUSH.smoke_like(p)
	if like <= 0.0 and not g.has("smoke"):
		return false
	var cmd = force.cmd
	if cmd == null or cmd.game == null:
		return false
	var at: Vector3 = tgt.at
	var st: Dictionary = g.get("smoke", {})
	if st.is_empty() or (st.at as Vector3).distance_to(at) > 5.0:
		st = {"at": at, "t0": now, "t": - INF, "n": 0, "stage": ASK, "dice": true, "laid": 0, "taken": false}

		if like < 1.0 and cmd.brain != null and (cmd.brain._rand(team) as RandomNumberGenerator).randf() > like:
			st.dice = false
			STRAT.note(cmd, team, "nosmoke_dice")
		g["smoke"] = st
	if not bool(st.dice) or int(st.stage) == OVER:
		return false
	if int(st.stage) == LAID:
		var up: = _clouds(cmd.game, team, st)



		var lines: int = mini(int(st.laid), 2)






		var rushing: bool = foundation and (RUSH.running(g) or g.has("rush"))
		var need_up: int = maxi(int(st.get("n1", UP)) - 1, UP) if rushing\
		else maxi(lines * (int(st.get("n1", UP)) - 1), UP)
		var first_down: bool = up >= need_up
		var late: bool = now - float(st.laid_t) > WAIT
		var gone: bool = bool(st.get("said", false))







		if now - float(st.get("try2", - INF)) >= SECOND_GAP and (( not gone and int(st.laid) < 2)\
		or (gone and int(st.laid) < MOST and not RUSH.running(g) and _short_of(force, g, st) > RENEW_FAR)\
		or (gone and foundation and int(st.laid) < MOST_RUN and RUSH.driving(g))):
			st["try2"] = now
			_lay(force, team, g, st, pool, now, int(st.laid) % 2 == 1)

		if first_down or late or gone:
			if not gone:
				st["said"] = true
				force._event(team, ("F%d the screen stands (%d clouds, %d line%s) -- going in behind it" % [int(g.id), up, int(st.laid), 
					"" if int(st.laid) == 1 else "s"]) if first_down
					else "F%d the screen did not stand in %ds (%d clouds) -- going in" % [int(g.id), int(WAIT), up])

			var run_on: bool = foundation and RUSH.driving(g) and int(st.laid) < MOST_RUN
			if not run_on and (int(st.laid) >= MOST or RUSH.running(g) or now - float(st.last_t) > RENEW + WAIT):
				st.stage = OVER
			return false
		return true

	if now - float(st.t) < TRY_GAP:
		return bool(st.taken)
	st.t = now
	st.n = int(st.n) + 1
	if RUSH._cells(force, team, at).is_empty() and not (foundation and RUSH.any_pos_on):

		if int(st.n) >= TRIES:
			st.stage = OVER
			STRAT.note(cmd, team, "nosmoke_trench")
		return false
	if _lay(force, team, g, st, pool, now):
		return true


	var coming: = _bring(force, team, g, st)
	st.taken = coming
	var tries: int = TRIES_LONG if foundation and coming else TRIES
	var bring: float = BRING_LONG if foundation and coming else BRING
	if not coming or int(st.n) >= tries or now - float(st.t0) > bring:
		st.stage = OVER
		st.taken = false
		STRAT.note(cmd, team, "nosmoke_pair")
		if foundation and st.has("spot"):
			force._event(team, "F%d no smoke before it: %s" % [int(g.id), _pairs_why(cmd.game, team, st.spot)])
		return false
	return true




static func keeps_rounds(g: Dictionary, mt) -> bool:
	if not foundation or mt == null or int(mt.rounds) > KEEP_FOR_SCREEN:
		return false
	var st: Dictionary = g.get("smoke", {})
	return st.is_empty() or int(st.stage) != OVER




static func _pairs_why(game: Node, team: int, spot: Vector3) -> String:
	var out: = PackedStringArray()
	var list = game.get("mortars") if game != null else null
	if list == null:
		return "no mortar list"
	for t in list:
		if out.size() >= 4:
			break
		if t == null or not is_instance_valid(t) or not (t is MortarTeam) or (t as MortarTeam).team != team:
			continue
		var mt: = t as MortarTeam
		var d: = MortarTeam._flat_dist(mt.gun_position(), spot)
		var why: String = mt.refusal(spot)
		out.append("%d m %s, %d rounds%s%s" % [roundi(d), "ready" if mt.ready_to_fire() else "not set up", mt.rounds, 
			", busy" if mt.busy() else "", (", " + why.to_lower()) if why != "" else ""])
	return "no pair of ours" if out.is_empty() else "; ".join(out)



static func holding(g: Dictionary, now: float) -> bool:
	return (on or foundation) and now < float(g.get("smoke_hold_until", - INF))



static func place(force, team: int, g: Dictionary, at: Vector3, pool: Array) -> Dictionary:
	var cells: Array = RUSH._cells(force, team, at)
	if cells.is_empty() and not (foundation and RUSH.any_pos_on):
		return {}

	var pos_short: = -1.0
	if cells.is_empty():
		cells = [Vector3(at.x, 0.0, at.z)]
		pos_short = RUSH._face_half(g.get("target", {})) + POS_SHORT
	var from: Vector3 = force._centre(g)
	var near: = Vector3.INF
	var near_d: = INF
	for q: Vector3 in cells:
		var d: = Vector2(q.x - from.x, q.z - from.z).length()
		if d < near_d:
			near_d = d
			near = q
	var back: = Vector3(from.x - near.x, 0.0, from.z - near.z)
	if back.length_squared() < 1.0:
		return {}
	back = back.normalized()
	var going: = 0
	for sq in pool:
		if sq != null and is_instance_valid(sq) and not (sq.alive() as Array).is_empty():
			going += 1
	for v in g.get("hulls", []):
		if is_instance_valid(v):
			going += 1
	var r: = clampf(WIDTH_BASE + WIDTH_EACH * float(going), MortarTeam.SHEAF_MIN, minf(MortarTeam.SHEAF_MAX, WIDTH_MOST))
	return {"spot": near + back * (pos_short if pos_short > 0.0 else SHORT), "axis": Vector3( - back.z, 0.0, back.x), "r": r, 
		"near": near, "back": back}




static func _lay(force, team: int, g: Dictionary, st: Dictionary, pool: Array, now: float, between: = false) -> bool:
	var cmd = force.cmd
	var first: bool = int(st.laid) == 0
	var spot: Vector3
	var axis: Vector3
	var r: float
	if first or not st.has("spot"):
		var pl: = place(force, team, g, st.at, pool)
		if pl.is_empty():
			return false
		st["spot"] = pl.spot
		st["axis"] = pl.axis
		st["r"] = pl.r
		st["near"] = pl.near
	spot = st.spot
	axis = st.axis
	r = float(st.r)
	if between:
		spot += axis * (MortarSmoke.SPACING * 0.5)
	var who: = 0
	for sq in g.secs:
		if sq != null and is_instance_valid(sq) and sq.leader != null and is_instance_valid(sq.leader)\
		and sq.leader.body != null and is_instance_valid(sq.leader.body):
			who = int(sq.leader.body.force)
			break
	if not MortarSmoke.answer(cmd.game, team, who, spot, axis, r):
		return false
	st.laid = int(st.laid) + 1
	st["last_t"] = now
	st.taken = true
	STRAT.note(cmd, team, "smokes")
	if first:
		st.stage = LAID
		st["laid_t"] = now
		st["said"] = false
		st["n1"] = MortarSmoke.rounds_for(r)
		var near: Vector3 = st.near

		var on_pos: bool = RUSH._cells(force, team, st.at).is_empty()
		force._event(team, "F%d SMOKE before %s: a screen %d m wide, %d m short of %s at (%d,%d)" % [int(g.id), 
			"the rush" if RUSH.running(g) or g.has("rush") else "the assault", roundi(r * 2.0), 
			roundi(Vector2(spot.x - near.x, spot.z - near.z).length()), "the position" if on_pos else "their trench", 
			roundi(near.x), roundi(near.z)])
	return true





static func _bring(force, team: int, g: Dictionary, st: Dictionary) -> bool:
	if not st.has("spot"):
		var pl: = place(force, team, g, st.at, [])
		if pl.is_empty():
			return false
		st["spot"] = pl.spot
		st["axis"] = pl.axis
		st["r"] = pl.r
		st["near"] = pl.near
	var spot: Vector3 = st.spot
	var any: = false
	var seen: = {}
	for sq in g.secs:
		if sq == null or not is_instance_valid(sq):
			continue
		for m in sq.alive():
			var body: Soldier = m.body
			if body == null or not is_instance_valid(body) or body.mortar_team == null:
				continue
			var mt: MortarTeam = body.mortar_team
			if seen.has(mt.get_instance_id()) or not is_instance_valid(mt):
				continue
			seen[mt.get_instance_id()] = true
			if mt.rounds < MortarSmoke.KEEP + 3 or mt.laying_smoke() or mt.standing():
				continue
			var d: float = MortarTeam._flat_dist(mt.gun_position(), spot)


			if not mt.ready_to_fire():
				if not foundation:
					continue
				if d <= MortarBomb.max_range() and d >= MortarBomb.MIN_RANGE:
					any = true
					continue
			if d <= MortarBomb.max_range() and d >= MortarBomb.MIN_RANGE:

				any = true
				continue
			if int(st.get("walked", 0)) == mt.get_instance_id():
				any = true
				continue
			var fp: Vector3 = mt._firing_point(spot)
			if mt.brain1 != null and is_instance_valid(mt.brain1):
				mt.brain1.take_order(fp, null, 6.0, true)
				st["walked"] = mt.get_instance_id()
				any = true
				force._event(team, "F%d its mortar is walked up %d m to lay the screen" % [int(g.id), 
					roundi(MortarTeam._flat_dist(mt.gun_position(), fp))])
	return any



static func _clouds(game: Node, team: int, st: Dictionary) -> int:
	if not st.has("spot"):
		return 0
	var spot: Vector3 = st.spot
	var reach: float = float(st.get("r", 16.0)) + NEAR_LINE
	var n: = 0
	for c in game.smokes:
		if c == null or not is_instance_valid(c) or not bool(c.live) or int(c.team) != team:
			continue
		if Vector2(c.seat.x - spot.x, c.seat.z - spot.z).length() <= reach:
			n += 1
	return n



static func _short_of(force, g: Dictionary, st: Dictionary) -> float:
	if not st.has("near"):
		return 0.0
	var near: Vector3 = st.near
	var best: = INF
	for sq in g.secs:
		if sq == null or not is_instance_valid(sq) or (sq.alive() as Array).is_empty():
			continue
		var c: Vector3 = sq.centre()
		best = minf(best, Vector2(c.x - near.x, c.z - near.z).length())
	return best if best < INF else 0.0
