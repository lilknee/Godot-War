class_name RtsPress
extends RefCounted


































const STRAT: = preload("res://scripts/logistics/general_strategy.gd")


const HELD_T: = 30.0
const SHORT: = 80.0

const NEAR: = 120.0
const ARMOUR_NEAR: = 160.0

const CLEAR_MAX: = 90.0

const GAIN: = 12.0

const WALK: = 60.0
const STILL_GAIN: = 6.0
const STILL_T: = 30.0


static var trace: = UserArgs.args.has("--presstrace")


static func step(force, team: int, p: CommanderPersonality, g: Dictionary, present: Array, now: float) -> void :
	if STRAT.w(p, &"press_on", 0.0) < 0.5:
		return
	var ph: int = int(g.phase)
	if ph != RtsForce.Phase.MOVE and ph != RtsForce.Phase.ATTACK:
		return
	var cmd = force.cmd
	if cmd == null:
		return
	var at: Vector3 = (g.target as Dictionary).at
	var st: Dictionary = g.get("press", {})
	if st.is_empty() or (st.at as Vector3).distance_to(at) > 5.0:
		st = {"at": at, "best": INF, "held": {}, "still": {}}
		g["press"] = st

	var sum: = 0.0
	var n: = 0
	for sq in present:
		if sq != null and is_instance_valid(sq) and not (sq.alive() as Array).is_empty():
			sum += (sq.centre() as Vector3).distance_to(at)
			n += 1
	if n > 0:
		var mean: float = sum / float(n)
		if is_inf(float(st.best)):
			st.best = mean
		elif mean < float(st.best) - GAIN:
			st.best = mean
			g.hp_t = now

	var riders: Dictionary = (g.rush as Dictionary).get("riders", {}) if g.has("rush") else {}
	var held: Dictionary = st.held
	var still: Dictionary = st.still
	for i in range(present.size() - 1, -1, -1):
		var sq = present[i]
		if sq == null or not is_instance_valid(sq):
			continue
		var id: int = sq.get_instance_id()
		var men: int = (sq.alive() as Array).size()
		var c: Vector3 = sq.centre()
		if men == 0 or bool(sq.ride_on) or riders.has(id) or c.distance_to(at) < SHORT:
			held.erase(id)
			still.erase(id)
			continue
		if not sq.in_contact():
			held.erase(id)
			_still(force, team, g, sq, still, id, c, now)
			continue
		still.erase(id)
		if not held.has(id):
			held[id] = {"t": now, "on": false}
			continue
		var rec: Dictionary = held[id]
		var since: float = now - float(rec.t)
		if since < HELD_T:
			continue
		if since > HELD_T + CLEAR_MAX:

			held[id] = {"t": now, "on": false}
			continue

		var best: = Vector3.INF
		var best_d: = NEAR
		var near_n: = 0
		for kid in sq.known:
			var k: Dictionary = sq.known[kid]
			var kp: Vector3 = k.pos
			var d: float = Vector2(kp.x - c.x, kp.z - c.z).length()
			if d < NEAR:
				near_n += 1
				if d < best_d:
					best_d = d
					best = kp
		if best == Vector3.INF or near_n > men:
			continue
		var armour: = false
		for ap: Vector3 in sq.armour_positions():
			if Vector2(ap.x - c.x, ap.z - c.z).length() < ARMOUR_NEAR:
				armour = true
				break
		if armour:
			continue
		if not bool(rec.on):
			rec.on = true
			STRAT.note(cmd, team, "pressed")
			force._event(team, "F%d %s: a section of %d held %d s, %d m short of %s, by %d of theirs it sees %d m off -- it clears them and goes on" % [
				int(g.id), RtsForce.PLAN_NAME[int(g.plan)], men, roundi(since), roundi(c.distance_to(at)), 
				force._tname(g.target), near_n, roundi(best_d)])

		if not (sq.cmd == Squad.Cmd.ASSAULT and (sq.cmd_at as Vector3).distance_to(best) < 12.0):
			cmd._assign(sq, {"at": best, "task": RtsCommander.Task.RAID, "score": 99.0, "ref": null})
		present.remove_at(i)



static func _still(force, team: int, g: Dictionary, sq, still: Dictionary, id: int, c: Vector3, now: float) -> void :
	var walk: bool = (sq.cmd == Squad.Cmd.MOVE or sq.cmd == Squad.Cmd.CAPTURE)\
	and Vector2(c.x - (sq.cmd_at as Vector3).x, c.z - (sq.cmd_at as Vector3).z).length() > WALK
	if not walk:
		still.erase(id)
		return
	if not still.has(id) or c.distance_to((still[id] as Dictionary).at) > STILL_GAIN:
		still[id] = {"t": now, "at": c}
		return
	if now - float((still[id] as Dictionary).t) < STILL_T:
		return
	still[id] = {"t": now, "at": c}

	var own: = 0
	var posted: = 0
	var digging: = 0
	var down: = 0
	for m in sq.alive():
		if m.body == null:
			continue
		if m.body.carrier != null or TroopBay.boarding(m.body):
			return
		if m.has_order():
			own += 1
		if SoldierBrain.posts(m.stance):
			posted += 1
		if m.dig_cell != SoldierBrain.NO_CELL:
			digging += 1
		if m.body.downed:
			down += 1
	STRAT.note(force.cmd, team, "shaken")
	if trace:
		var dr = sq.drill
		print("[press] %s F%d %s: a section of %d stood %d s, %d m short of %s, out of contact, its order %s %d m long: plan %s, garrison %s, drill %s; %d men with an order of their own, %d on a post, %d digging, %d down -- shaken loose" % [
			String(sq.name), int(g.id), RtsForce.PLAN_NAME[int(g.plan)], (sq.alive() as Array).size(), int(STILL_T), 
			roundi(c.distance_to((g.target as Dictionary).at)), force._tname(g.target), Squad.CMD_NAME[int(sq.cmd)], 
			roundi(c.distance_to(sq.cmd_at)), sq.plan_name(), str(sq.garrison), 
			"-" if dr == null else "march %s firm %s ride %d" % [str(dr.marching()), str(dr.firm), int(dr.ride)], 
			own, posted, digging, down])
	if force.war != null:
		force.war._unstick(sq)
