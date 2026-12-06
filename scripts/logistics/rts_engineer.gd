class_name RtsEngineer
extends RefCounted






















































const BELT_R: = 16.4












const FIRE_R: = BELT_R + TrenchNet.CELL * 3.1










const SAP_EVERY: = 8


const WIRE_R: = FIRE_R + TrenchNet.CELL * 1.7
const MINE_R: = FIRE_R + TrenchNet.CELL * 3.1






const BAY_EVERY: = 5









const LINK_MAX: = 90.0
const LINK_BUDGET: = 900



const REFACE_DOT: = 0.866



const AMBUSH_CELLS: = 7



const OPEN_BASE: = 5
const OPEN_PER_SQUAD: = 4

var game: Node = null
var net: SupplyNet = null
var trench: TrenchNet = null



var pictures: = {}
var ground: RtsGround = null



var _sited: = {}




var _dug: = {}

var _laid: = {}

var _ambushed: = {}










var _designs: = {}


var _linked: = {}






var fronts: = {}


var _front_keys: = {}




const FRONT_BOW: = 6.0



const FRONT_LINK_MAX: = 2.6


const FRONT_WIRE: = 2.6


func setup(g: Node, n: SupplyNet) -> void :
	game = g
	net = n
	trench = g.trench












func plan(team: int, p: CommanderPersonality, toward: Vector3, 
		fund: = 0.0, allowance: = 0.0) -> float:
	if trench == null or net == null or p == null or p.dig_budget <= 0.0:
		return 0.0



	var t0: = Time.get_ticks_usec()
	if ground != null:
		ground.service()
	_lap(&"ground", t0)



	RtsOutposts.plan(self, team)
	var budget: = _budget(team, p, fund, allowance)
	if budget <= 0.0:
		return 0.0



	var renet: = _renet_pits(team, budget)
	budget -= renet


	return renet + _plan_positions(team, p, toward, budget)




var _laps: = {}


func _lap(what: StringName, t0: int) -> void :
	_laps[what] = Time.get_ticks_usec() - t0







func laps() -> String:
	var order: = [&"net", &"belt", &"front", &"ground"]
	var parts: PackedStringArray = []
	for k in order:
		parts.append("%.1f" % (float(_laps.get(k, 0)) * 0.001))
	return "[" + "/".join(parts) + "]"





















































func _budget(team: int, p: CommanderPersonality, fund: = 0.0, allowance: = 0.0) -> float:
	if net.facility_count(team, Facility.Kind.BARRACKS) <= 0:
		return 0.0
	var bal: = net.balance(team)
	var overflow: = minf(bal * p.dig_budget, maxf(bal - p.reserve - fund, 0.0))

	var share: = minf(allowance, maxf(bal - p.reserve, 0.0))
	return maxf(overflow, share)



func _open(team: int) -> int:
	var n: = 0
	for c in trench.works:
		if trench.works[c].get("team", 0) == team:
			n += 1
	return n


func _open_cap(team: int) -> int:
	var squads: = 0
	for sq in game.squads:
		if sq.team == team and not sq.alive().is_empty():
			squads += 1
	return OPEN_BASE + OPEN_PER_SQUAD * squads






































enum Part{FIRE, GUNS, WIRE, OBSTACLES, DEPTH, EXTRAS, DONE}
const PART_NAME: = ["fire", "guns", "wire", "obst", "depth", "extras", "done"]

const STAKE_AHEAD: = 8


const OBST_NEAR: = WIRE_R + TrenchNet.CELL * 0.8
const OBST_FAR: = WIRE_R + 22.0

const OBST_SLACK: = 0.35





const PART_STALL: = 120.0
const PART_REST: = 75.0



var _positions: = {}

var _current: = {}





func fortified(team: int) -> Array:
	var out: Array = []
	var fr: Dictionary = fronts.get(team, {})
	for f in fr.get("bases", []):
		if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0\
		and not out.has(f):
			out.append(f)


	if out.size() > 1:
		var near: = {}
		for f in out:
			var e: = _nearest_enemy_ground(team, (f as Fob).global_position)
			near[f] = (f as Fob).global_position.distance_to(e) if e != Vector3.INF else 0.0
		out.sort_custom( func(a, b) -> bool: return float(near[a]) < float(near[b]))
	if out.is_empty():
		var best: Fob = null
		var best_d: = INF
		for f: Fob in net.fobs:
			if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0:
				continue
			var e: = _nearest_enemy_ground(team, f.global_position)
			var d: float = f.global_position.distance_to(e) if e != Vector3.INF else 0.0
			if d < best_d:
				best_d = d
				best = f
		if best != null:
			out.append(best)
	var pic: RtsPicture = pictures.get(team)
	if pic != null:
		for f: Fob in net.fobs:
			if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0\
			and not out.has(f) and pic.hit_bearing(f) != Vector3.INF:
				out.append(f)
	return out








func _plan_positions(team: int, p: CommanderPersonality, toward: Vector3, 
		budget: float) -> float:
	var spent: = 0.0
	var t0: = Time.get_ticks_usec()
	var pic: RtsPicture = pictures.get(team)
	var bases: Array = []
	for f: Fob in fortified(team):


		if p.belts_after_factory and net.facility_count(team, Facility.Kind.FACTORY) <= 0\
		and (pic == null or pic.hit_bearing(f) == Vector3.INF):
			continue
		bases.append(f)
	var prev = _current.get(team)
	var cur = null




	if prev != null and is_instance_valid(prev) and bases.has(prev):
		bases.erase(prev)
		bases.push_front(prev)

	for f: Fob in bases:
		var rec: = _position(team, f, toward)
		if int(rec.part) >= Part.OBSTACLES:
			continue
		cur = f
		if _open_works(team) < STAKE_AHEAD and _now() >= float(rec.get("rest", 0.0)):
			spent += _work_position(team, p, f, rec, budget - spent, Part.OBSTACLES)
		break
	_current[team] = cur
	_lap(&"belt", t0)

	t0 = Time.get_ticks_usec()
	var front_done: = true
	if cur == null:
		var resting: bool = _now() < float(_line_rest.get(team, 0.0))
		if not resting and _open_works(team) < STAKE_AHEAD and spent < budget:
			spent += _stake_front(team, budget - spent)
		if not resting and _open_works(team) < STAKE_AHEAD and spent < budget:
			spent += _wire_front(team, p, budget - spent)
		front_done = _front_done(team)



		_line_stall(team, spent > 0.0)
	_lap(&"front", t0)

	t0 = Time.get_ticks_usec()
	if cur == null and front_done:
		for f: Fob in bases:
			var rec2: = _position(team, f, toward)
			if int(rec2.part) >= Part.DONE:
				continue
			cur = f
			if _open_works(team) < STAKE_AHEAD and _now() >= float(rec2.get("rest", 0.0)):
				spent += _work_position(team, p, f, rec2, budget - spent, Part.DONE)
			break
		_current[team] = cur
		if cur == null and _open_works(team) < STAKE_AHEAD and spent < budget\
		and _now() >= float(_line_rest.get(team, 0.0)):
			spent += _stake_outpost(team, p, budget - spent)
			_line_stall(team, false)
		if cur == null and _open_works(team) < STAKE_AHEAD and spent < budget:
			spent += _upgrade_sandbags(team, budget - spent)
			spent += _upgrade_netting(team, p, budget - spent)
	_lap(&"net", t0)






	if prev != null and is_instance_valid(prev) and prev != _current.get(team):
		var prec: Dictionary = (_positions.get(team, {}) as Dictionary).get(
			(prev as Fob).get_instance_id(), {})
		if not prec.is_empty() and int(prec.part) < Part.DONE:
			_call_off_position(team, prev as Fob, prec)
			prec["freed"] = true
	return spent






func _call_off_position(team: int, f: Fob, rec: Dictionary) -> void :
	var id: = f.get_instance_id()
	var mine: Dictionary = _designs.get(team, {})
	var cells: Array = []
	for key in ["p%d_fire" % id, "p%d_depth" % id, "p%d_wire" % id, "p%d_traps" % id]:
		var d: Dictionary = mine.get(key, {})
		if d.has("lines"):
			_free_sdesign(team, d)
		elif not d.is_empty():
			cells.append_array(d.cells)
	cells.append_array((rec.get("jobs", {}) as Dictionary).keys())
	for c in cells:
		if not trench.works.has(c):
			continue
		var w: Dictionary = trench.works[c]
		if int(w.get("team", 0)) != team or float(w.get("done", 0.0)) > 0.0\
		or not (w.get("crew", []) as Array).is_empty():
			continue
		var meta: Dictionary = w.get("meta", {})
		if meta.has("fob") or meta.has("facility") or meta.has("repair")\
		or meta.has("tower") or meta.has("dump"):
			continue
		var job: = String(meta.get("job", ""))
		if trench.unplan(c):
			net.credit(team, RtsSettings.cost(_tool_of_job(job)))
			(_dug.get(team, {}) as Dictionary).erase(c)
			(rec.get("jobs", {}) as Dictionary).erase(c)



static func _tool_of_job(job: String) -> int:
	match job:
		TrenchNet.JOB_WIRE: return CommandLayer.Tool.WIRE
		TrenchNet.JOB_MINE: return CommandLayer.Tool.MINE
		TrenchNet.JOB_HMG: return CommandLayer.Tool.HMG
		TrenchNet.JOB_TRAPS: return CommandLayer.Tool.TANKTRAP
		TrenchNet.JOB_WALL: return CommandLayer.Tool.CWALL
		TrenchNet.JOB_NET: return CommandLayer.Tool.NETTING
	return CommandLayer.Tool.TRENCH




var _line_t: = {}
var _line_prog: = {}
var _line_rest: = {}




var _misc: = {}


func _note_misc(team: int, c: Vector2i) -> void :
	var m: Dictionary = _misc.get(team, {})
	m[c] = true
	_misc[team] = m




func _line_cells(team: int) -> Array:
	var out: Array = []
	var mine: Dictionary = _designs.get(team, {})
	for key in mine:
		var k: = String(key)
		if k.begins_with("f") or k.begins_with("a"):
			out.append_array((mine[key] as Dictionary).get("cells", []))
	return out






func _line_stall(team: int, staked: bool) -> void :
	var prog: = 0.0
	var open: = 0
	var watch: = _line_cells(team)
	watch.append_array((_misc.get(team, {}) as Dictionary).keys())
	for c in watch:
		if trench.works.has(c):
			var w: Dictionary = trench.works[c]
			open += 1
			prog += float(w.get("done", 0.0))\
			+ (0.0 if RtsWar.pressure else float((w.get("crew", []) as Array).size()))
	var now: = _now()
	if open == 0 or staked or absf(prog - float(_line_prog.get(team, -1.0))) > 0.01:
		_line_prog[team] = prog
		_line_t[team] = now
		return
	if now - float(_line_t.get(team, now)) <= PART_STALL:
		return


	var misc: Dictionary = _misc.get(team, {})
	for c in misc.keys():
		if not trench.works.has(c):
			misc.erase(c)
			continue
		var wm: Dictionary = trench.works[c]
		if float(wm.get("done", 0.0)) > 0.0 or not (wm.get("crew", []) as Array).is_empty():
			continue
		var job: = String((wm.get("meta", {}) as Dictionary).get("job", ""))
		if trench.unplan(c):
			net.credit(team, RtsSettings.cost(_tool_of_job(job)))
			misc.erase(c)
	var mine: Dictionary = _designs.get(team, {})
	for key in mine:
		var k: = String(key)
		if not (k.begins_with("f") or k.begins_with("a")):
			continue
		var d: Dictionary = mine[key]
		if d.has("lines"):
			_free_sdesign(team, d)
			continue
		var first: = -1
		var cells: Array = d.get("cells", [])
		for i in cells.size():
			var c: Vector2i = cells[i]
			if not trench.works.has(c):
				continue
			var w2: Dictionary = trench.works[c]
			if float(w2.get("done", 0.0)) > 0.0 or not (w2.get("crew", []) as Array).is_empty():
				continue
			if trench.unplan(c):
				net.credit(team, RtsSettings.cost(CommandLayer.Tool.TRENCH))
				(_dug.get(team, {}) as Dictionary).erase(c)
				if first < 0:
					first = i
		if first >= 0:
			d.next = mini(int(d.next), first)
	_line_rest[team] = now + PART_REST
	_line_t[team] = now + PART_REST




func _key_dug(c: Vector2i) -> bool:

	if TrenchNet.is_line_key(c):
		var L = trench.line_of(c)
		return L != null and c.y < L.laid.size() and L.laid[c.y] == 1
	if TrenchNet.is_section(c):
		var st: TrenchNet.Stroke = trench.stroke_of(c)
		return st != null and c.y < st.dug.size() and st.dug[c.y] == 1
	return trench.cells.has(c)




func _front_done(team: int) -> bool:
	var mine: Dictionary = _designs.get(team, {})
	for key in _front_keys.get(team, []):
		var d: Dictionary = mine.get(key, {})
		if d.is_empty():
			continue
		if not _finished(d):
			return false
		for c in d.cells:
			if trench.works.has(c):
				return false
	return true







const FRONT_WP_KEEP: = 20.0
var _front_wp: = {}


func _front_work_point(team: int) -> Vector3:
	var mine: Dictionary = _designs.get(team, {})
	var open: Array = []
	for key in _front_keys.get(team, []):
		var d: Dictionary = mine.get(key, {})
		if d.is_empty():
			continue
		for c in d.cells:
			if trench.works.has(c):
				open.append(trench.centre_of(c))
	if open.is_empty():
		_front_wp.erase(team)
		return Vector3.INF
	var last: Vector3 = _front_wp.get(team, Vector3.INF)
	if last != Vector3.INF:
		for w: Vector3 in open:
			if Vector2(w.x - last.x, w.z - last.z).length() <= FRONT_WP_KEEP:
				return last
	var best: Vector3 = open[0]
	if last != Vector3.INF:
		var best_d: = INF
		for w: Vector3 in open:
			var dd: = Vector2(w.x - last.x, w.z - last.z).length()
			if dd < best_d:
				best_d = dd
				best = w
	best.y = 0.0
	_front_wp[team] = best
	return best






func _position(team: int, f: Fob, toward: Vector3) -> Dictionary:
	var mine: Dictionary = _positions.get(team, {})
	var id: = f.get_instance_id()
	var out: = _facing(team, f, toward)
	var rec: Dictionary = mine.get(id, {})
	if rec.is_empty() or out.dot(rec.get("out", out)) < REFACE_DOT:
		rec = {"part": Part.FIRE, "out": out, "fire": [], "t": _now(), 
			"guns": 0, "wire": 0, "mines": 0, "traps": 0, "walls": 0, "jobs": {}}
		mine[id] = rec
		_positions[team] = mine
		_designs.get(team, {}).erase("p%d_fire" % id)
		_designs.get(team, {}).erase("p%d_depth" % id)
	return rec







func _work_position(team: int, p: CommanderPersonality, f: Fob, rec: Dictionary, 
		budget: float, stop: = Part.DONE) -> float:
	var spent: = 0.0
	var guard: = 0
	while int(rec.part) < stop and guard < 3 and spent < budget\
	and _open_works(team) < STAKE_AHEAD:
		guard += 1
		var part: int = int(rec.part)
		var r: = {}
		match part:
			Part.FIRE:
				r = _stake_fire(team, p, f, rec, budget - spent)
			Part.GUNS:
				r = _stake_guns(team, p, f, rec, budget - spent)
			Part.WIRE:
				r = _stake_wire(team, p, f, rec, budget - spent)
			Part.OBSTACLES:
				r = _stake_obstacles(team, p, f, rec, budget - spent)
			Part.DEPTH:
				r = _stake_depth(team, p, f, rec, budget - spent)
			Part.EXTRAS:
				r = _stake_extras(team, p, f, rec, budget - spent)
		var got: float = float(r.get("spent", 0.0))
		var finished: bool = bool(r.get("done", true))
		spent += got


		var prog: = _progress_near(team, f.global_position, OBST_FAR + 12.0)
		if got > 0.0 or absf(prog - float(rec.get("prog", -1.0))) > 0.01:
			rec["prog"] = prog
			rec.t = _now()


		if finished and _open_works_near(team, f.global_position, OBST_FAR + 12.0) == 0:
			rec.part = part + 1
			rec.t = _now()
		elif _now() - float(rec.t) > PART_STALL:


			_call_off_position(team, f, rec)
			rec["freed"] = true
			rec["rest"] = _now() + PART_REST
			rec.t = _now() + PART_REST
			break
		else:
			break
	return spent




func _stake_fire(team: int, p: CommanderPersonality, f: Fob, rec: Dictionary, 
		budget: float) -> Dictionary:
	var id: = f.get_instance_id()
	var at: = f.global_position
	var out: Vector3 = rec.out
	var fire_cells: Array = rec.fire



	var have: Dictionary = _designs.get(team, {}).get("p%d_fire" % id, {})
	if _finished(have) and not bool(rec.get("freed", false)):
		return {"spent": 0.0, "done": true}
	rec["freed"] = false
	if _hand_dug():
		var key: = "p%d_fire" % id
		var sd: = _sdesign(team, key, 
			func() -> Array: return _draw_fire_line(team, p, f, rec, key))
		var got: = _stake_sdesign(team, sd, budget, STAKE_AHEAD)
		_count(team, "fire", int(round(got / _tally())))
		return {"spent": got, "done": _finished(sd)}
	var d: = _design(team, "p%d_fire" % id, func() -> Array:
		var seen: = {}
		var run: Array[Vector2i] = []
		var arc: = _arc_run(_arc_cells(at, FIRE_R, out, maxf(p.belt_arc, 0.18)), seen, run)
		fire_cells.clear()
		fire_cells.append_array(arc)
		_bays(out, seen, run)
		_warn_if_split(team, run, "the fire trench of %v" % at)
		return run)
	var spent: = _stake_design(team, d, budget, STAKE_AHEAD)
	_count(team, "fire", int(round(spent / _tally())))
	return {"spent": spent, "done": int(d.next) >= (d.cells as Array).size()}











func _stake_guns(team: int, p: CommanderPersonality, f: Fob, rec: Dictionary, 
		budget: float) -> Dictionary:
	var fire: Array = rec.fire
	var want: int = mini(p.nests, 3)
	if want <= 0 or fire.size() < 2:
		return {"spent": 0.0, "done": true}
	var cost: = RtsSettings.cost(CommandLayer.Tool.HMG)
	var spent: = 0.0
	var line: PackedVector2Array = rec.get("fire_line", PackedVector2Array())
	if _hand_dug() and MgNest.lip_on and line.size() >= 2:
		var have_l: int = int(rec.guns)
		var lips: = _lip_gun_sites(team, rec, line, want)
		for site: Dictionary in lips:

			if bool(site.get("have", false)):
				continue
			if have_l >= want or spent + cost > budget or _open_works(team) >= STAKE_AHEAD:
				break
			if not net.spend(team, cost):
				break
			if not trench.plan_lip_nest(site, team, float(site.yaw)):
				net.credit(team, cost)
				continue
			(rec.jobs as Dictionary)[site.cell] = true
			spent += cost
			have_l += 1
			_count(team, "nest", 1)
			_count(team, "lip", 1)
		if not lips.is_empty():
			rec.guns = have_l
			return {"spent": spent, "done": have_l >= mini(want, lips.size())}
	var ends: Array = [[fire[0], fire[1]], [fire[fire.size() - 1], fire[fire.size() - 2]]]
	var spots: Array = []
	for e in ends:
		var end: Vector2i = e[0]
		var inner: Vector2i = e[1]
		var along: Vector2i = end - inner

		var back: = _toward_cell(end, f.global_position)
		for c: Vector2i in [end + along, end + back, end + along + back, end - along + back]:
			if trench.can_place_job(c, TrenchNet.JOB_HMG):
				spots.append(c)
				break
	if want >= 3:
		var mid: Vector2i = fire[fire.size() / 2]
		var back2: = _toward_cell(mid, f.global_position)
		for c2: Vector2i in [mid + back2, mid + back2 * 2]:
			if trench.can_place_job(c2, TrenchNet.JOB_HMG):
				spots.append(c2)
				break
	var have: int = int(rec.guns)
	for c3: Vector2i in spots:
		if have >= want or spent + cost > budget or _open_works(team) >= STAKE_AHEAD:
			break
		if not net.spend(team, cost):
			break
		if not trench.plan_job(c3, TrenchNet.JOB_HMG, team):
			net.credit(team, cost)
			continue
		(rec.jobs as Dictionary)[c3] = true
		spent += cost
		have += 1
		_count(team, "nest", 1)
	rec.guns = have
	return {"spent": spent, "done": have >= mini(want, spots.size())}














const LIP_CROSS: = deg_to_rad(25.0)
const LIP_IN: = [4.0, 5.5, 3.0, 7.0, 8.5]


const LIP_HAVE_R: = 7.5
static var lip_have_on: = not UserArgs.args.has("--oldlipsites")


func _lip_gun_sites(team: int, rec: Dictionary, line: PackedVector2Array, want: int) -> Array:
	var out_v: Vector3 = rec.get("out", Vector3.ZERO)
	var arc: = TrenchBrush.arc_of(line)
	if arc.is_empty():
		return []
	var total: float = arc[arc.size() - 1]
	var m2: = TrenchBrush.point_at(line, arc, total * 0.5, 0.0)
	var picked: Array = []
	var asks: Array = [[0.0, 1.0], [total, -1.0]]
	if want >= 3:
		asks.append([total * 0.5, 0.0])


	var held: = {}
	if lip_have_on:
		for g_at: Vector3 in _lip_guns_on(team, rec, line):
			var s: = _along_line(line, arc, Vector2(g_at.x, g_at.z))
			var best: = -1
			var best_d: = LIP_HAVE_R
			for i in asks.size():
				var a0: Array = asks[i]
				var anchor: float = float(a0[0]) + float(LIP_IN[0]) * float(a0[1])
				var dd: = absf(s - anchor)
				if dd <= best_d and not held.has(i):
					best = i
					best_d = dd
			if best >= 0:
				held[best] = g_at
	for ai in asks.size():
		var a: Array = asks[ai]
		if held.has(ai):
			picked.append({"have": true, "ok": true, "at": held[ai]})
			continue
		for d: float in (LIP_IN if float(a[1]) != 0.0 else [0.0, 2.0, -2.0, 4.0, -4.0]):
			var at_d: = clampf(float(a[0]) + d * float(a[1]) if float(a[1]) != 0.0
				else float(a[0]) + d, 0.0, total)
			var q: = TrenchBrush.point_at(line, arc, at_d, 0.0)
			var site: = trench.nest_lip(Vector3(q.x, 0.0, q.y), team, out_v)
			if site.is_empty() or not bool(site.get("ok", false)):
				continue
			var clash: = false
			for o: Dictionary in picked:
				if (o.at as Vector3).distance_to(site.at) < TrenchNet.NEST_LIP_APART:
					clash = true
			if clash:
				continue
			var out: Vector3 = site.out
			var yaw: = atan2(out.x, out.z)
			if float(a[1]) != 0.0:
				var to_mid: = Vector3(m2.x, 0.0, m2.y) - (site.at as Vector3)
				var turn: = signf(angle_difference(yaw, atan2(to_mid.x, to_mid.z)))
				yaw += turn * LIP_CROSS
			site["yaw"] = yaw
			picked.append(site)
			break
	return picked





func _lip_guns_on(team: int, rec: Dictionary, line: PackedVector2Array) -> Array:
	var got: Array = []
	if trench == null:
		return got
	for c in (rec.get("jobs", {}) as Dictionary):
		if not trench.works.has(c):
			continue
		var w: Dictionary = trench.works[c]
		if int(w.get("team", -1)) != team:
			continue
		var meta: Dictionary = w.get("meta", {})
		if String(meta.get("job", "")) != TrenchNet.JOB_HMG or not bool(meta.get("lip", false)):
			continue
		got.append(meta.get("at", trench.centre_of(c)))
	if game != null:
		for n in game.get("nests"):
			if is_instance_valid(n) and n.lip and n.team == team:
				got.append(n.global_position)
	var near: Array = []
	for p: Vector3 in got:
		if _line_dist(line, Vector2(p.x, p.z)) < 4.0:
			near.append(p)
	return near



static func _line_dist(line: PackedVector2Array, p: Vector2) -> float:
	var best: = INF
	for i in line.size() - 1:
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, 
			line[i], line[i + 1])))
	return best



static func _along_line(line: PackedVector2Array, arc: PackedFloat32Array, p: Vector2) -> float:
	var best: = INF
	var at: = 0.0
	for i in line.size() - 1:
		var q: = Geometry2D.get_closest_point_to_segment(p, line[i], line[i + 1])
		var d: = p.distance_to(q)
		if d < best:
			best = d
			at = float(arc[i]) + line[i].distance_to(q)
	return at



func _toward_cell(c: Vector2i, at: Vector3) -> Vector2i:
	var w: Vector3 = trench.centre_of(c)
	var d: = Vector2(at.x - w.x, at.z - w.z)
	var best: Vector2i = TrenchNet.DIRS[0]
	var best_dot: = - INF
	for s: Vector2i in TrenchNet.DIRS:
		var dot: = d.x * float(s.x) + d.y * float(s.y)
		if dot > best_dot:
			best_dot = dot
			best = s
	return best




func _stake_wire(team: int, p: CommanderPersonality, f: Fob, rec: Dictionary, 
		budget: float) -> Dictionary:


	if _drawn_lines() and p.wire_ratio > 0.0:
		var wkey: = "p%d_wire" % f.get_instance_id()
		var wd: = _ldesign(team, wkey, TrenchNet.JOB_WIRE, 
			func() -> Array: return _draw_wire_line(p, f, rec, wkey))
		var wspent: = _stake_ldesign(team, wd, budget)
		rec.wire = (wd.cells as Array).size()
		for c in wd.cells:
			(rec.jobs as Dictionary)[c] = true
		return {"spent": wspent, "done": _finished(wd) or (wd.lines as Array).is_empty()}
	var fire: Array = rec.fire
	var want: int = int(ceil(float(fire.size()) * p.wire_ratio))
	if want <= 0:
		return {"spent": 0.0, "done": true}
	var cost: = RtsSettings.cost(CommandLayer.Tool.WIRE)
	var spent: = 0.0
	var have: int = int(rec.wire)
	var cells: = _arc_cells(f.global_position, WIRE_R, rec.out, maxf(p.belt_arc, 0.18) * 0.9)
	var placeable: = 0
	for c: Vector2i in cells:
		if trench.can_place_job(c, TrenchNet.JOB_WIRE):
			placeable += 1
	for c: Vector2i in cells:
		if have >= want or spent + cost > budget or _open_works(team) >= STAKE_AHEAD:
			break
		if not trench.can_place_job(c, TrenchNet.JOB_WIRE) or not net.spend(team, cost):
			continue
		if not trench.plan_job(c, TrenchNet.JOB_WIRE, team):
			net.credit(team, cost)
			continue
		(rec.jobs as Dictionary)[c] = true
		spent += cost
		have += 1
		_count(team, "wire", 1)
	rec.wire = have
	return {"spent": spent, "done": have >= want or placeable == 0\
	or (spent <= 0.0 and budget >= cost and _open_works(team) < STAKE_AHEAD)}





func _stake_obstacles(team: int, p: CommanderPersonality, f: Fob, rec: Dictionary, 
		budget: float) -> Dictionary:
	var home: = f.global_position
	var out: Vector3 = rec.out
	var half: float = clampf(maxf(p.belt_arc, 0.18), 0.05, 1.0) * PI + OBST_SLACK
	var pic: RtsPicture = pictures.get(team)
	var corr: Dictionary = ground.corridors(team, f, pic) if ground != null else {}
	var cells: Dictionary = corr.get("cells", {})
	var hull: Dictionary = corr.get("hull", {})

	var band: Array = []
	for c in cells:
		var w: Vector3 = ground._centre(c)
		var v: = Vector3(w.x - home.x, 0.0, w.z - home.z)
		var d: = v.length()
		if d < OBST_NEAR or d > OBST_FAR or d < 0.1:
			continue
		if absf(v.normalized().angle_to(out)) > half:
			continue
		band.append({"at": w, "n": int(cells[c]), "hull": hull.has(c)})
	band.sort_custom( func(a, b): return int(a.n) > int(b.n))
	var spent: = 0.0
	var mine_cost: = RtsSettings.cost(CommandLayer.Tool.MINE)
	var trap_cost: = RtsSettings.cost(CommandLayer.Tool.TANKTRAP)
	var want_m: int = p.mines_defile
	var want_t: int = p.trap_cells

	var mcells: Array = []
	for e in band:
		mcells.append(trench.cell_of(e.at))
	if mcells.is_empty():
		mcells = _arc_cells(home, MINE_R, out, maxf(p.belt_arc, 0.18) * 0.8)
	for c: Vector2i in mcells:
		if int(rec.mines) >= want_m or spent + mine_cost > budget\
		or _open_works(team) >= STAKE_AHEAD:
			break
		if not trench.can_place_job(c, TrenchNet.JOB_MINE) or not net.spend(team, mine_cost):
			continue
		if not trench.plan_job(c, TrenchNet.JOB_MINE, team):
			net.credit(team, mine_cost)
			continue
		(rec.jobs as Dictionary)[c] = true
		spent += mine_cost
		rec.mines = int(rec.mines) + 1
		_count(team, "mine", 1)

	var trap_done: = true
	if want_t > int(rec.traps) and _drawn_lines():


		var tkey: = "p%d_traps" % f.get_instance_id()
		var td: = _ldesign(team, tkey, TrenchNet.JOB_TRAPS, 
			func() -> Array: return _draw_trap_line(team, p, f, want_t, OBST_NEAR, OBST_FAR))
		spent += _stake_ldesign(team, td, budget - spent)
		rec.traps = (td.cells as Array).size()
		for c in td.cells:
			(rec.jobs as Dictionary)[c] = true



		trap_done = _finished(td) and not (td.lines as Array).is_empty()\
		or ((td.lines as Array).is_empty() and (ground == null
			or ground.trap_line_known(team, f, want_t, pic, OBST_NEAR)))
	elif want_t > int(rec.traps):
		var at: = Vector3.INF
		for e in band:
			if bool(e.hull):
				at = e.at
				break
		if at != Vector3.INF:
			var axis: = at - home
			axis.y = 0.0
			axis = axis.normalized()
			var perp: = Vector3( - axis.z, 0.0, axis.x)
			var reach: float = float(want_t) * 0.5 * TrenchNet.CELL
			for c2: Vector2i in trench.line(trench.cell_of(at - perp * reach), 
					trench.cell_of(at + perp * reach)):
				if int(rec.traps) >= want_t or spent + trap_cost > budget\
				or _open_works(team) >= STAKE_AHEAD:
					trap_done = false
					break
				if not trench.can_place_job(c2, TrenchNet.JOB_TRAPS)\
				or not net.spend(team, trap_cost):
					continue
				if not trench.plan_job(c2, TrenchNet.JOB_TRAPS, team):
					net.credit(team, trap_cost)
					continue
				(rec.jobs as Dictionary)[c2] = true
				spent += trap_cost
				rec.traps = int(rec.traps) + 1
				_count(team, "trap", 1)
	var mines_done: bool = int(rec.mines) >= want_m or spent + mine_cost <= budget
	return {"spent": spent, "done": mines_done and trap_done
		and _open_works(team) < STAKE_AHEAD}




func _stake_depth(team: int, p: CommanderPersonality, f: Fob, rec: Dictionary, 
		budget: float) -> Dictionary:
	var id: = f.get_instance_id()
	var at: = f.global_position
	var out: Vector3 = rec.out
	var fire: Array = rec.fire
	var have: Dictionary = _designs.get(team, {}).get("p%d_depth" % id, {})
	if _finished(have) and not bool(rec.get("freed", false)):
		return {"spent": 0.0, "done": true}
	rec["freed"] = false
	if _hand_dug():
		var key: = "p%d_depth" % id
		var sd: = _sdesign(team, key, 
			func() -> Array: return _draw_depth(team, p, f, rec, key))
		var got: = _stake_sdesign(team, sd, budget, STAKE_AHEAD)
		return {"spent": got, "done": _finished(sd)}
	var d: = _design(team, "p%d_depth" % id, func() -> Array:
		var seen: = {}
		for c: Vector2i in fire:
			seen[c] = true
		var run: Array[Vector2i] = []
		var back: = _arc_run(_arc_cells(at, BELT_R, out, maxf(p.belt_arc, 0.18) * 0.75), 
			seen, run)
		if not back.is_empty():
			for i in fire.size():
				if (i + 2) % SAP_EVERY != 0:
					continue
				_append_route(fire[i], _nearest_of(back, fire[i]), seen, run, 260)
		_link_to_neighbour(team, id, fire, seen, run)
		return run)
	var spent: = _stake_design(team, d, budget, STAKE_AHEAD)
	return {"spent": spent, "done": int(d.next) >= (d.cells as Array).size()}





func _stake_extras(team: int, p: CommanderPersonality, f: Fob, rec: Dictionary, 
		budget: float) -> Dictionary:
	var spent: = 0.0
	var fid: = f.get_instance_id()
	var by_base: Dictionary = _sited.get(team, {})
	var have: Dictionary = by_base.get(fid, {"nest": 0, "tower": 0, "trap": 0, 
		"pit": 0, "mine": 0, "dump": 0})
	var pic: RtsPicture = pictures.get(team)
	var out: Vector3 = rec.out
	var tower_cost: = RtsSettings.cost(CommandLayer.Tool.TOWER)
	if p.towers > int(have.tower) and ground != null and spent + tower_cost <= budget:
		var t_at: = ground.tower_site(team, f, out, pic)
		if t_at != Vector3.INF and net.spend(team, tower_cost):
			if game.build_tower(t_at, team) != null:
				spent += tower_cost
				have.tower = int(have.tower) + 1
				_count(team, "tower", 1)
			else:
				net.credit(team, tower_cost)
	var dump_cost: = RtsSettings.cost(CommandLayer.Tool.DUMP)
	if p.dumps > int(have.get("dump", 0)) and spent + dump_cost <= budget:
		var dw: = Vector3.INF
		if _hand_dug():
			dw = _dump_point(team, f, out)
		else:
			var dc: = _dump_cell(team, f, out)
			if dc != TrenchNet.NONE:
				dw = trench.centre_of(dc)
		if dw != Vector3.INF and net.spend(team, dump_cost):
			if trench.plan_dump(Vector3(dw.x, - TrenchNet.DEPTH, dw.z), team, 
					TunnelDump.BUILD_WORK, TunnelDump.BUILD_CREW) != null:
				spent += dump_cost
				have["dump"] = int(have.get("dump", 0)) + 1
				_count(team, "dump", 1)
			else:
				net.credit(team, dump_cost)




	var bunker_cost: = RtsSettings.cost(CommandLayer.Tool.BUNKER)
	if _bunkers_wanted(p) > int(have.get("bunker", 0)) and spent + bunker_cost <= budget\
	and _hand_dug() and BUNKER_SCRIPT.enabled:
		var bf: = _bunker_fit(team, f, rec)
		if bool(bf.get("ok", false)) and net.spend(team, bunker_cost):
			if game.build_bunker(bf, team) != null:
				spent += bunker_cost
				have["bunker"] = int(have.get("bunker", 0)) + 1
				_count(team, "bunker", 1)
			else:
				net.credit(team, bunker_cost)




	var fort_cost: = RtsSettings.cost(CommandLayer.Tool.BUNKER_FORT)
	if HescoFob.on and FobBunker.enabled and not f.og and int(have.get("fort", 0)) < 1\
	and net.balance(team) >= fort_cost * 3.0:
		var fa: = _fort_site(team, f, out)
		if fa != Vector3.INF and net.build_post(fa, team) != null:
			have["fort"] = 1
			_count(team, "fort", 1)
	var pit_cost: = RtsSettings.cost(CommandLayer.Tool.TANKPIT)
	if p.pits > int(have.pit) and ground != null and spent + pit_cost <= budget\
	and _has_tank(team):
		var pa: = ground.pit_site(team, f, out, pic)
		if pa != Vector3.INF and net.spend(team, pit_cost):
			if game.build_tank_pit(pa, team, ground.pit_yaw(team, f, pic)) != null:
				spent += pit_cost
				have.pit = int(have.pit) + 1
				_count(team, "pit", 1)
			else:
				net.credit(team, pit_cost)



	var wall_cost: = RtsSettings.cost(CommandLayer.Tool.CWALL)
	var walls_want: int = mini(p.wall_cells, 8)
	if walls_want > int(rec.walls) and game.walls != null:
		var half: float = clampf(maxf(p.belt_arc, 0.18), 0.05, 1.0) * PI
		var base_a: = atan2(out.z, out.x)
		var runs: Array = []
		for s: float in [-1.0, 1.0]:
			var a: = base_a + half * s
			var dir: = Vector3(cos(a), 0.0, sin(a))
			runs.append(_wall_run(trench.cell_of(f.global_position + dir * (FIRE_R + TrenchNet.CELL * 0.6)), 
				trench.cell_of(f.global_position + dir * (WIRE_R + TrenchNet.CELL * 1.6))))
		var longest: = maxi((runs[0] as Array).size(), (runs[1] as Array).size())
		for i in longest:
			for r: Array in runs:
				if i >= r.size() or int(rec.walls) >= walls_want\
				or spent + wall_cost > budget or _open_works(team) >= STAKE_AHEAD:
					continue
				var c: Vector2i = r[i]
				if not _keep_clear(f, null, trench.centre_of(c))\
				or not trench.can_place_job(c, TrenchNet.JOB_WALL)\
				or not net.spend(team, wall_cost):
					continue
				if not trench.plan_job(c, TrenchNet.JOB_WALL, team):
					net.credit(team, wall_cost)
					continue
				(rec.jobs as Dictionary)[c] = true
				spent += wall_cost
				rec.walls = int(rec.walls) + 1
				_count(team, "wall", 1)
	by_base[fid] = have
	_sited[team] = by_base


	rec["xt"] = int(rec.get("xt", 0)) + 1
	return {"spent": spent, "done": int(rec.xt) >= 3}




func _fort_site(team: int, f: Fob, out: Vector3) -> Vector3:
	var o: = Vector3(out.x, 0.0, out.z)
	if o.length_squared() < 0.01:
		return Vector3.INF
	o = o.normalized()
	for d: float in [26.0, 32.0, 38.0]:
		for a: float in [0.0, 0.35, -0.35, 0.7, -0.7]:
			var p: = f.global_position + o.rotated(Vector3.UP, a) * (f.pad() * 0.5 + d)
			p.y = 0.0
			if net.post_error(p, team) == "":
				return p
	return Vector3.INF





func _wire_front(team: int, p: CommanderPersonality, budget: float) -> float:
	var cost: = RtsSettings.cost(CommandLayer.Tool.WIRE)
	var spent: = 0.0
	var mine: Dictionary = _designs.get(team, {})
	for key in _front_keys.get(team, []):
		var d: Dictionary = mine.get(key, {})
		if d.is_empty():
			continue
		var fwd: Vector3 = d.get("fwd", Vector3.ZERO)
		if fwd.length_squared() < 0.5:
			continue
		var cells: Array = d.cells
		var want: int = int(ceil(float(cells.size()) * p.wire_ratio))
		var wired: int = int(d.get("wired", 0))
		var k: = 0
		for c: Vector2i in cells:
			if wired >= want or spent + cost > budget or _open_works(team) >= STAKE_AHEAD:
				break
			k += 1
			if not _key_dug(c) or k % 2 == 0:
				continue
			var w: = trench.cell_of(trench.centre_of(c) + fwd * TrenchNet.CELL * FRONT_WIRE)
			if not trench.can_place_job(w, TrenchNet.JOB_WIRE) or not net.spend(team, cost):
				continue
			if not trench.plan_job(w, TrenchNet.JOB_WIRE, team):
				net.credit(team, cost)
				continue
			_note_misc(team, w)
			spent += cost
			wired += 1
			_count(team, "wire", 1)
		d["wired"] = wired
	return spent






func _stake_outpost(team: int, p: CommanderPersonality, budget: float) -> float:
	if p.ambush_lines <= 0 or ground == null:
		return 0.0
	var done: Array = _ambushed.get(team, [])
	for i in done.size():
		var d: Dictionary = _designs.get(team, {}).get("a%d" % i, {})
		if not d.is_empty() and not _finished(d):
			if d.has("lines"):
				return _stake_sdesign(team, d, budget, STAKE_AHEAD)
			return _stake_design(team, d, budget, STAKE_AHEAD)
	if done.size() >= mini(p.ambush_lines, 1):
		return 0.0
	var bases: = fortified(team)
	if bases.is_empty():
		return 0.0
	var f: Fob = bases[0]
	var corr: Dictionary = ground.corridors(team, f, pictures.get(team))
	var defile: Vector3 = corr.get("defile", Vector3.INF)
	var axis: Vector3 = corr.get("axis", Vector3.INF)
	if defile == Vector3.INF or axis == Vector3.INF:
		return 0.0


	var along: = axis
	var side: = Vector3( - along.z, 0.0, along.x)
	done = done.duplicate()
	done.append(defile)
	_ambushed[team] = done
	var n: int = done.size() - 1
	if _hand_dug():
		var key: = "a%d_%d" % [team, n]
		var sd: = _sdesign(team, "a%d" % n, 
			func() -> Array: return _draw_outpost_line(defile, side, along, key))
		return _stake_sdesign(team, sd, budget, STAKE_AHEAD)
	var design: = _design(team, "a%d" % n, 
		func() -> Array: return _draw_ambush(team, defile, side, along))
	return _stake_design(team, design, budget, STAKE_AHEAD)







func _draw_outpost_line(centre: Vector3, side: Vector3, along: Vector3, 
		key: String) -> Array:
	var reach: float = float(AMBUSH_CELLS - 1) * 0.5 * TrenchNet.CELL
	var front: = Vector2(along.x, along.z).normalized()
	var s2: = Vector2(side.x, side.z).normalized()
	var c: = Vector2(centre.x, centre.z)
	var raw: = PackedVector2Array()
	var steps: = maxi(int(reach * 2.0 / 1.5), 2)
	for i in steps + 1:
		var t: = float(i) / float(steps)

		raw.append(c + s2 * lerpf( - reach, reach, t) + front * (1.4 * sin(PI * t)))
	var line: = TrenchBrush.lay_planned(raw, TrenchBrush.style_for(key), front, key)
	var out: Array = TrenchBrush.cut_pieces(line, FrontWorks.Kind.FIRE, front, 1, PIECE_SECTIONS)
	if line.size() >= 2:
		var arc: = TrenchBrush.arc_of(line)
		var start: = TrenchBrush.point_at(line, arc, arc[arc.size() - 1] * 0.5, 0.0)
		var pit: = start + front * PIT_OUT
		var sap: = TrenchBrush.lay_planned(PackedVector2Array([start, pit]), FrontWorks.Style.DRAWN, 
			front, key + "s", true, true)
		out.append_array(TrenchBrush.cut_pieces(sap, FrontWorks.Kind.SAP, front, 0, PIECE_SECTIONS))
		out.append({"pts": TrenchBrush.pit_ring(pit), "kind": FrontWorks.Kind.PIT, 
			"front": front, "ids": []})
	return out




func _open_works(team: int) -> int:
	var n: = 0
	for c in trench.works:
		var w: Dictionary = trench.works[c]
		if int(w.get("team", 0)) != team:
			continue
		var meta: Dictionary = w.get("meta", {})
		if meta.has("fob") or meta.has("facility") or meta.has("repair"):
			continue
		n += 1
	return n



func _open_works_near(team: int, at: Vector3, r: float) -> int:
	var n: = 0
	for c in trench.works:
		var w: Dictionary = trench.works[c]
		if int(w.get("team", 0)) != team:
			continue
		var meta: Dictionary = w.get("meta", {})
		if meta.has("fob") or meta.has("facility") or meta.has("repair"):
			continue
		var p: = trench.centre_of(c)
		if Vector2(p.x - at.x, p.z - at.z).length() <= r:
			n += 1
	return n









func _progress_near(team: int, at: Vector3, r: float) -> float:
	var s: = 0.0
	for c in trench.works:
		var w: Dictionary = trench.works[c]
		if int(w.get("team", 0)) != team:
			continue
		var p: = trench.centre_of(c)
		if Vector2(p.x - at.x, p.z - at.z).length() <= r:
			s += float(w.get("done", 0.0))\
			+ (0.0 if RtsWar.pressure else float((w.get("crew", []) as Array).size()))
	return s








func work_point(team: int) -> Vector3:
	if trench == null:
		return Vector3.INF
	var at: = Vector3.INF
	var f = _current.get(team)
	if f != null and is_instance_valid(f):
		var rec: Dictionary = (_positions.get(team, {}) as Dictionary).get(f.get_instance_id(), {})
		if not rec.is_empty():
			at = (f as Fob).global_position + (rec.out as Vector3) * FIRE_R
	else:
		at = _front_work_point(team)
		if at == Vector3.INF:
			var pts: Array = _ambushed.get(team, [])
			if not pts.is_empty():
				at = pts[pts.size() - 1]
	if at == Vector3.INF:
		return Vector3.INF
	at.y = 0.0
	if _open_works_near(team, at, OBST_FAR + 12.0) <= 0:
		return Vector3.INF
	return at





func work_manned(team: int, at: Vector3, but = null) -> bool:
	var cells: Array = []
	for c in trench.works:
		var w: Dictionary = trench.works[c]
		if int(w.get("team", 0)) != team:
			continue
		var meta: Dictionary = w.get("meta", {})
		if meta.has("fob") or meta.has("facility") or meta.has("repair"):
			continue
		var p: = trench.centre_of(c)
		if Vector2(p.x - at.x, p.z - at.z).length() <= OBST_FAR + 12.0:
			cells.append(p)
	if cells.is_empty():
		return true
	for s in game.soldiers:
		if s.team != team or s.dead:
			continue
		if but != null and s.brain != null and s.brain.get("squad") == but:
			continue
		for p: Vector3 in cells:
			if Vector2(s.global_position.x - p.x, s.global_position.z - p.z).length()\
			< TrenchNet.DIG_CALL:
				return true
	return false





func facing_of(team: int, f: Fob) -> Vector3:
	var rec: Dictionary = (_positions.get(team, {}) as Dictionary).get(f.get_instance_id(), {})
	if not rec.is_empty():
		return rec.out
	var e: = _nearest_enemy_ground(team, f.global_position)
	var d: = e - f.global_position
	d.y = 0.0
	return _facing(team, f, d.normalized() if d.length_squared() > 1.0 else Vector3.FORWARD)



func position_summary(team: int) -> String:
	var f = _current.get(team)
	if f == null or not is_instance_valid(f):
		return " pos=done" if not (_positions.get(team, {}) as Dictionary).is_empty() else ""
	var rec: Dictionary = (_positions.get(team, {}) as Dictionary).get(f.get_instance_id(), {})
	if rec.is_empty():
		return ""
	return " pos=%s@%d,%d open=%d" % [PART_NAME[int(rec.part)], roundi(f.global_position.x), 
		roundi(f.global_position.z), _open_works(team)]






const TRENCH_TALLY: = 3.0


func _tally() -> float:
	return maxf(RtsSettings.cost(CommandLayer.Tool.TRENCH), TRENCH_TALLY)


func _count(team: int, what: String, n: int) -> void :
	if n <= 0:
		return
	var counts: Dictionary = _laid.get(team, {})
	counts[what] = int(counts.get(what, 0)) + n
	_laid[team] = counts


func _now() -> float:
	return SimClock.ms() * 0.001











func _arc_run(anchors: Array, seen: Dictionary, run: Array[Vector2i]) -> Array[Vector2i]:
	var mine: Array[Vector2i] = []
	if anchors.is_empty():
		return mine
	var mid: int = anchors.size() / 2
	var start: Vector2i = _diggable_near(anchors[mid])
	if start == TrenchNet.NONE:
		return mine
	var arms: Array = [[start], [start]]
	for a in 2:
		var cur: = start
		var i: int = mid
		while true:
			i += 1 if a == 0 else -1
			if i < 0 or i >= anchors.size():
				break
			var want: Vector2i = _diggable_near(anchors[i])
			if want == TrenchNet.NONE:
				continue
			var leg: Array = trench.route(cur, want)
			if leg.is_empty():
				break
			for c: Vector2i in leg:
				(arms[a] as Array).append(c)
			cur = leg[leg.size() - 1]


	var k: = 0
	while k < (arms[0] as Array).size() or k < (arms[1] as Array).size():
		for a in 2:
			if k < (arms[a] as Array).size():
				var c: Vector2i = (arms[a] as Array)[k]
				if not seen.has(c):
					seen[c] = true
					run.append(c)
		k += 1
	var left: Array = (arms[1] as Array).duplicate()
	left.reverse()
	for c: Vector2i in left:
		if not mine.has(c):
			mine.append(c)
	for c: Vector2i in (arms[0] as Array):
		if not mine.has(c):
			mine.append(c)
	return mine








func _link_to_neighbour(team: int, id: int, fire: Array, seen: Dictionary, 
		run: Array[Vector2i]) -> void :
	if fire.is_empty():
		return



	if _on_front(team, id):
		return
	var done: Dictionary = _linked.get(team, {})
	if done.has(id):
		return
	var mine: Dictionary = _dug.get(team, {})
	if mine.is_empty():
		return
	var from: Vector2i = fire[fire.size() / 2]
	var here: Vector3 = trench.centre_of(from)
	var best: = TrenchNet.NONE
	var best_d: = LINK_MAX
	for c: Vector2i in mine:
		var d: float = trench.centre_of(c).distance_to(here)


		if d < FIRE_R * 2.0 or d > best_d:
			continue
		best_d = d
		best = c
	if best == TrenchNet.NONE:
		return
	done[id] = true
	_linked[team] = done
	_append_route(from, best, seen, run, LINK_BUDGET)











func _bays(out: Vector3, seen: Dictionary, run: Array[Vector2i]) -> void :
	if BAY_EVERY <= 0:
		return
	var step: Vector2i = TrenchNet.DIRS[0]
	var best: = -1000000000.0
	for d: Vector2i in TrenchNet.DIRS:
		var dot: float = out.x * float(d.x) + out.z * float(d.y)
		if dot > best:
			best = dot
			step = d
	var along: = 0
	for c: Vector2i in run.duplicate():
		along += 1
		if along % BAY_EVERY != 0:
			continue
		var bay: Vector2i = c + step
		if seen.has(bay) or not trench.can_place(bay):
			continue
		seen[bay] = true
		run.append(bay)


func _append_route(from: Vector2i, to: Vector2i, seen: Dictionary, 
		run: Array[Vector2i], budget: int) -> void :
	if from == to:
		return
	for c: Vector2i in trench.route(from, to, budget):
		if not seen.has(c):
			seen[c] = true
			run.append(c)


func _nearest_of(pool: Array, to: Vector2i) -> Vector2i:
	var best: = TrenchNet.NONE
	var best_d: = 1 << 30
	for c: Vector2i in pool:
		var d: int = absi(c.x - to.x) + absi(c.y - to.y)
		if d < best_d:
			best_d = d
			best = c
	return best





func _diggable_near(c: Vector2i) -> Vector2i:
	if trench.passable(c):
		return c
	for r in range(1, 3):
		for dx in range( - r, r + 1):
			for dy in range( - r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var n: Vector2i = c + Vector2i(dx, dy)
				if trench.passable(n):
					return n
	return TrenchNet.NONE

















func _warn_if_split(team: int, run: Array, what: String) -> void :
	if run.is_empty():
		return
	var n: int = trench.pieces(run)
	if n != 1:
		push_warning("[engineer] team %d designed %d sections of %s in %d pieces"
			%[team, run.size(), what, n]
			+ " -- a design must be one connected run")




























const PIECE_SECTIONS: = 4



const COMMS_EVERY_M: = 26.0
const PITS_PER_LINE: = 2
const PIT_OUT: = 7.0


var _strokes: = {}





func _hand_dug() -> bool:
	return TrenchBrush.enabled and trench != null and trench.runs != null




static func _finished(d: Dictionary) -> bool:
	if d.is_empty():
		return false
	if d.has("lines"):
		return int(d.next) >= (d.lines as Array).size()
	return int(d.next) >= (d.cells as Array).size()







func _arc_line(at: Vector3, r: float, out: Vector3, frac: float, bow: float, 
		key: String) -> PackedVector2Array:
	var span: float = clampf(frac, 0.05, 1.0) * TAU
	var steps: int = maxi(int(span * r / 1.5), 2)
	var base: = atan2(out.z, out.x)
	var sd: = absi(hash(key)) % 9973
	var pts: = PackedVector2Array()
	for i in steps + 1:
		var t: = float(i) / float(steps)
		var a: float = base - span * 0.5 + span * t
		var rr: = r + bow * sin(PI * t) + 1.6 * (FrontWorks._vn(t * 3.2, 0.5, sd) - 0.5)
		pts.append(Vector2(at.x + cos(a) * rr, at.z + sin(a) * rr))
	return pts







func _sdesign(team: int, key: String, draw: Callable) -> Dictionary:
	var mine: Dictionary = _designs.get(team, {})
	var d: Dictionary = mine.get(key, {})
	if not d.is_empty() and d.has("lines") and not _finished(d):
		return d
	d = {"lines": draw.call(), "next": 0, "ids": [], "cells": [], "key": key}
	mine[key] = d
	_designs[team] = mine
	return d





func _stake_sdesign(team: int, d: Dictionary, budget: float, ahead: = STAKE_AHEAD) -> float:
	if d.has("job"):
		return _stake_ldesign(team, d, budget, ahead)
	var lines: Array = d.lines
	var cost: = _tally()
	var spent: = 0.0
	while int(d.next) < lines.size():
		var ln: Dictionary = lines[int(d.next)]

		if not (ln.ids as Array).is_empty():
			d.next = int(d.next) + 1
			continue
		if _open_works(team) >= ahead:
			break
		var want: = 1 if not TrenchBrush.is_line(int(ln.kind))\
		else TrenchBrush.sections(ln.pts as PackedVector2Array).size()
		if float(want) * cost > budget - spent:
			break
		d.next = int(d.next) + 1
		spent += _stake_piece(team, d, ln, budget - spent)
	return spent








func _stake_piece(team: int, d: Dictionary, ln: Dictionary, budget: float) -> float:
	var pts: PackedVector2Array = ln.pts
	var kind: = int(ln.kind)
	var front: Vector2 = ln.front
	var cost: = _tally()
	var paid: = RtsSettings.cost(CommandLayer.Tool.TRENCH)
	var meta: = {"ai": String(d.get("key", ""))}
	if not TrenchBrush.is_line(kind):
		var c: = TrenchRuns._centroid(pts)


		if cost > budget or trench.blocked_at(Vector3(c.x, 0.0, c.y), FrontWorks.PIT_R)\
		or absf(c.x) > trench.runs.half - TrenchBrush.EDGE\
		or absf(c.y) > trench.runs.half - TrenchBrush.EDGE\
		or not net.spend(team, paid):
			return 0.0
		var pid: = trench.plan_stroke(pts, kind, front, team, meta)
		if pid == 0:
			net.credit(team, paid)
			return 0.0
		_note_stroke(team, d, ln, pid, 1)
		return cost
	var spent: = 0.0
	for sub: PackedVector2Array in TrenchBrush.ok_stretches(pts, kind, trench, 
			trench.runs, trench.runs.half):
		var n: = TrenchBrush.sections(sub).size()
		var price: = float(n) * cost
		if spent + price > budget or not net.spend(team, float(n) * paid):
			break
		var id: = trench.plan_stroke(sub, kind, front, team, meta)
		if id == 0:
			net.credit(team, float(n) * paid)
			continue
		spent += price
		_note_stroke(team, d, ln, id, n)
	return spent


func _note_stroke(team: int, d: Dictionary, ln: Dictionary, id: int, n: int) -> void :
	(ln.ids as Array).append(id)
	(d.ids as Array).append(id)
	for k in n:
		(d.cells as Array).append(TrenchNet.section_key(id, k))
	var mine: Array = _strokes.get(team, [])
	mine.append(id)
	_strokes[team] = mine










func _free_sdesign(team: int, d: Dictionary) -> int:
	if d.has("job"):
		return _free_ldesign(team, d)
	var back: = 0
	var keep: Array = []
	var again: Array = []
	var cost: = RtsSettings.cost(CommandLayer.Tool.TRENCH)
	for id in d.ids:
		var st: TrenchNet.Stroke = trench.strokes.get(int(id))
		if st == null:
			continue
		var freed: = PackedByteArray()
		freed.resize(st.spans.size())
		freed.fill(0)
		var any_freed: = false
		for k in st.spans.size():
			var key: = TrenchNet.section_key(int(id), k)
			var w: Dictionary = trench.works.get(key, {})
			if w.is_empty() or float(w.get("done", 0.0)) > 0.0\
			or not (w.get("crew", []) as Array).is_empty():
				continue
			if trench.unplan(key):
				net.credit(team, cost)
				back += 1
				freed[k] = 1
				any_freed = true
		var left: = st.dug_count()
		for k in st.spans.size():
			if trench.works.has(TrenchNet.section_key(int(id), k)):
				left += 1
		if left == 0:
			trench.unplan_stroke(int(id))
			continue
		keep.append(id)
		if not any_freed or not TrenchBrush.is_line(st.kind):
			continue

		var k0: = -1
		for k in st.spans.size() + 1:
			var on: = k < st.spans.size() and freed[k] == 1
			if on and k0 < 0:
				k0 = k
			elif not on and k0 >= 0:
				var pts: = TrenchBrush.piece(st.line, st.arc, st.spans[k0].x, st.spans[k - 1].y)
				if TrenchBrush.length_of(pts) >= TrenchBrush.RUN_MIN:
					again.append({"pts": pts, "kind": st.kind, "front": st.front, "ids": []})
				k0 = -1
	if back > 0:
		d.ids = keep
		var cells: Array = []
		for id in keep:
			var st2: TrenchNet.Stroke = trench.strokes.get(int(id))
			if st2 != null:
				for k in st2.spans.size():
					cells.append(TrenchNet.section_key(int(id), k))
		d.cells = cells



		var first: = -1
		var lines: Array = d.lines
		for i in lines.size():
			var live: Array = []
			for id in (lines[i] as Dictionary).ids:
				if keep.has(id):
					live.append(id)
			(lines[i] as Dictionary).ids = live
			if live.is_empty() and first < 0:
				first = i
		if not again.is_empty():
			if first < 0:
				first = lines.size()
			lines.append_array(again)
		if first >= 0:
			d.next = mini(int(d.next), first)
	return back













const FIELD_LINES: = preload("res://scripts/world/field_lines.gd")


const WIRE_LANE: = 5.0




func _drawn_lines() -> bool:
	return _hand_dug() and not FIELD_LINES.old()\
	and trench.line_handler(TrenchNet.JOB_WIRE) != null








func _ldesign(team: int, key: String, job: String, draw: Callable) -> Dictionary:
	var mine: Dictionary = _designs.get(team, {})
	var d: Dictionary = mine.get(key, {})
	if not d.is_empty() and d.has("job"):
		if (d.lines as Array).is_empty() and (d.ids as Array).is_empty():
			d.lines = draw.call()
			d.next = 0
		return d
	d = {"lines": draw.call(), "next": 0, "ids": [], "cells": [], "key": key, "job": job}
	mine[key] = d
	_designs[team] = mine
	return d



static func _lprice(job: String, rows: = 1) -> float:
	return RtsSettings.cost(_tool_of_job(job)) * float(maxi(rows, 1))




func _stake_ldesign(team: int, d: Dictionary, budget: float, ahead: = STAKE_AHEAD) -> float:
	var lines: Array = d.lines
	var spent: = 0.0
	while int(d.next) < lines.size():
		var ln: Dictionary = lines[int(d.next)]
		if not (ln.ids as Array).is_empty():
			d.next = int(d.next) + 1
			continue
		if _open_works(team) >= ahead:
			break
		var want: = TrenchBrush.sections(ln.pts as PackedVector2Array).size()
		if float(want) * _lprice(String(d.job), int(ln.get("rows", 1))) > budget - spent:
			break
		d.next = int(d.next) + 1
		spent += _stake_lpiece(team, d, ln, budget - spent)
	return spent





func _stake_lpiece(team: int, d: Dictionary, ln: Dictionary, budget: float) -> float:
	var job: = String(d.job)
	var h = trench.line_handler(job)
	if h == null:
		return 0.0
	var pts: PackedVector2Array = ln.pts
	var rows: = int(ln.get("rows", 1))
	var meta: = {"ai": String(d.get("key", "")), "front": ln.front, "rows": rows}




	if bool(ln.get("again", false)) and h.has_method("snap_ends"):
		var sn: Dictionary = h.snap_ends(pts)
		pts = sn.line
		if sn.snap_a != Vector2.INF:
			meta["snap_a"] = sn.snap_a
		if sn.snap_b != Vector2.INF:
			meta["snap_b"] = sn.snap_b
	var dense: = TrenchBrush.dense(pts)
	if dense.size() < 2:
		return 0.0
	var flags: PackedByteArray = h.check(dense, team, meta)
	var spent: = 0.0
	for r: Vector2i in TrenchBrush.ok_runs(flags, dense, FIELD_LINES.RUN_MIN):
		var sub: = TrenchBrush.resample(dense.slice(r.x, r.y + 1), TrenchBrush.STEP)
		var n: = TrenchBrush.sections(sub).size()
		if h.has_method("preview"):
			n = int((h.preview(sub, team, meta) as Dictionary).get("sections", n))
		if n <= 0:
			continue
		var price: = float(n) * _lprice(job, rows)
		if spent + price > budget or not net.spend(team, price):
			break
		var id: = trench.plan_line(sub, job, team, meta)
		if id == 0:
			net.credit(team, price)
			continue
		spent += price
		_note_line(team, d, ln, id)
		_count(team, "wire" if job == TrenchNet.JOB_WIRE else "trap", n)
	return spent


func _note_line(_team: int, d: Dictionary, ln: Dictionary, id: int) -> void :
	(ln.ids as Array).append(id)
	(d.ids as Array).append(id)
	var L = trench.lines.get(id)
	if L == null:
		return
	for k in L.spans.size():
		if trench.works.has(TrenchNet.line_key(id, k)):
			(d.cells as Array).append(TrenchNet.line_key(id, k))









func _free_ldesign(team: int, d: Dictionary) -> int:
	var back: = 0
	var keep: Array = []
	var again: Array = []
	for id in d.ids:
		var L = trench.lines.get(int(id))
		if L == null:
			continue
		var price: = _lprice(L.job, int(L.meta.get("rows", 1)))
		var left: int = L.laid_count()
		var freed: = PackedByteArray()
		freed.resize(L.spans.size())
		freed.fill(0)
		for k in L.spans.size():
			var key: = TrenchNet.line_key(int(id), k)
			var w: Dictionary = trench.works.get(key, {})
			if w.is_empty():
				continue
			if float(w.get("done", 0.0)) > 0.0 or not (w.get("crew", []) as Array).is_empty():
				left += 1
				continue
			if trench.unplan(key):
				net.credit(team, price)
				back += 1
				freed[k] = 1
		if left == 0:
			trench.unplan_line(int(id))
			continue
		keep.append(id)

		var k0: = -1
		for k in L.spans.size() + 1:
			var on: bool = k < L.spans.size() and freed[k] == 1
			if on and k0 < 0:
				k0 = k
			elif not on and k0 >= 0:
				var pts: PackedVector2Array = TrenchBrush.piece(L.line, L.arc, L.spans[k0].x, 
					L.spans[k - 1].y)
				if TrenchBrush.length_of(pts) >= FIELD_LINES.RUN_MIN:
					again.append({"pts": pts, "kind": FrontWorks.Kind.FIRE, "front": L.front, 
						"ids": [], "job": String(d.job), "rows": int(L.meta.get("rows", 1)), 
						"again": true})
				k0 = -1
	if back > 0:
		d.ids = keep
		var cells: Array = []
		for id in keep:
			var L2 = trench.lines.get(int(id))
			if L2 == null:
				continue
			for k in L2.spans.size():
				if L2.laid[k] == 1 or trench.works.has(TrenchNet.line_key(int(id), k)):
					cells.append(TrenchNet.line_key(int(id), k))
		d.cells = cells
		var first: = -1
		var lines: Array = d.lines
		for i in lines.size():
			var live: Array = []
			for id in (lines[i] as Dictionary).ids:
				if keep.has(id):
					live.append(id)
			(lines[i] as Dictionary).ids = live
			if live.is_empty() and first < 0:
				first = i
		if not again.is_empty():
			if first < 0:
				first = lines.size()
			lines.append_array(again)
		if first >= 0:
			d.next = mini(int(d.next), first)
	return back








func _draw_wire_line(p: CommanderPersonality, f: Fob, rec: Dictionary, 
		key: String) -> Array:
	var out: Vector3 = rec.out
	var front: = Vector2(out.x, out.z).normalized()
	var fire: PackedVector2Array = rec.get("fire_line", PackedVector2Array())
	var fire_len: = TrenchBrush.length_of(fire) if fire.size() >= 2\
	else FIRE_R * TAU * maxf(p.belt_arc, 0.18)
	var want: = fire_len * p.wire_ratio
	var frac: = minf(maxf(p.belt_arc, 0.18) * 0.9, want / (WIRE_R * TAU))
	if frac <= 0.01:
		return []
	var line: = _arc_line(f.global_position, WIRE_R, out, frac, 1.2, key)
	var arc: = TrenchBrush.arc_of(line)
	var total: = arc[arc.size() - 1] if not arc.is_empty() else 0.0
	var out_pieces: Array = []
	for half in 2:
		var a: = 0.0 if half == 0 else total * 0.5 + WIRE_LANE * 0.5
		var b: = total * 0.5 - WIRE_LANE * 0.5 if half == 0 else total
		if b - a < FIELD_LINES.RUN_MIN:
			continue
		var stretch: = TrenchBrush.piece(line, arc, a, b)
		for pc: Dictionary in TrenchBrush.cut_pieces(stretch, FrontWorks.Kind.FIRE, front, 
				2 if half == 0 else 0, PIECE_SECTIONS):
			pc["job"] = TrenchNet.JOB_WIRE
			out_pieces.append(pc)
	return out_pieces






func _draw_trap_line(team: int, p: CommanderPersonality, f: Fob, sections: int, 
		near: float, far: float) -> Array:
	if ground == null:
		return []
	var line: PackedVector2Array = ground.trap_line(team, f, sections, pictures.get(team), 
		near, far)
	if line.size() < 2:
		return []
	var mid: = (line[0] + line[line.size() - 1]) * 0.5
	var away: = mid - Vector2(f.global_position.x, f.global_position.z)
	var front: = away.normalized() if away.length_squared() > 1.0 else Vector2(0.0, 1.0)
	return [{"pts": line, "kind": FrontWorks.Kind.FIRE, "front": front, "ids": [], 
		"job": TrenchNet.JOB_TRAPS, "rows": 2 if p.trap_cells >= 10 else 1}]






func held_points(team: int) -> Array:
	var out: Array = []
	for c: Vector2i in _dug.get(team, {}):
		if trench.cells.has(c):
			out.append(trench.centre_of(c))
	for id in _strokes.get(team, []):
		var st: TrenchNet.Stroke = trench.strokes.get(int(id))
		if st == null or not TrenchBrush.is_line(st.kind):
			continue
		for k in st.spans.size():
			if st.dug[k] == 1:
				var m: = st.mid(k)
				out.append(Vector3(m.x, 0.0, m.y))
	return out





func _dump_point(team: int, f: Fob, out: Vector3) -> Vector3:
	var want: Vector3 = f.global_position + out * FIRE_R
	var reach: = FIRE_R + TrenchNet.CELL * 2.5
	var best: = Vector3.INF
	var best_d: = INF
	for w: Vector3 in held_points(team):
		if Vector2(w.x - f.global_position.x, w.z - f.global_position.z).length() > reach:
			continue
		var d: = Vector2(w.x - want.x, w.z - want.z).length_squared()
		if d >= best_d:
			continue
		if trench.dump_error(Vector3(w.x, - TrenchNet.DEPTH, w.z), -1) != "":
			continue
		best_d = d
		best = w
	return best



const BUNKER_SCRIPT: = preload("res://scripts/world/bunker.gd")


const BUNKER_TRIES: = 8

const BUNKER_APART: = 10.0



static func _bunkers_wanted(p: CommanderPersonality) -> int:
	return clampi(roundi(float(p.bunkers) * RtsSettings.i().ai_bunkers), 0, 4)






func _bunker_fit(team: int, f: Fob, rec: Dictionary) -> Dictionary:
	var line: PackedVector2Array = rec.get("fire_line", PackedVector2Array())
	if line.size() < 2 or game == null:
		return {}
	var arc: = TrenchBrush.arc_of(line)
	var total: float = arc[arc.size() - 1]
	var out: Vector3 = rec.out
	var want: = Vector2(f.global_position.x + out.x * FIRE_R, f.global_position.z + out.z * FIRE_R)
	var s0: = 0.0
	var bd: = INF
	var d: = 0.0
	while d <= total:
		var q: = TrenchBrush.point_at(line, arc, d, 0.0)
		if q.distance_to(want) < bd:
			bd = q.distance_to(want)
			s0 = d
		d += 1.0
	var mine: Array = []
	for b in game.bunkers:
		if is_instance_valid(b) and int(b.team) == team and not b.fallen:
			mine.append(b.centre)
	var k0: int = int(rec.get("bunker_k", 0))
	for k in range(k0, k0 + BUNKER_TRIES):
		var off: = float((k + 1) / 2) * 0.75 * (1.0 if k % 2 == 0 else -1.0)
		if absf(off) > total * 0.5:
			rec["bunker_k"] = 0
			return {}
		var s: = clampf(s0 + off, 1.5, total - 1.5)
		var q2: = TrenchBrush.point_at(line, arc, s, 0.0)
		var at: = Vector3(q2.x, 0.0, q2.y)
		var near: = false
		for c: Vector3 in mine:
			if Vector2(c.x - at.x, c.z - at.z).length() < BUNKER_APART:
				near = true
				break
		if near:
			continue
		var fit: = BUNKER_SCRIPT.fit(game, at, team)
		if bool(fit.get("ok", false)):
			rec["bunker_k"] = 0
			return fit
	rec["bunker_k"] = k0 + BUNKER_TRIES
	return {}







func _draw_fire_line(team: int, p: CommanderPersonality, f: Fob, rec: Dictionary, 
		key: String) -> Array:
	var at: = f.global_position
	var out: Vector3 = rec.out
	var front: = Vector2(out.x, out.z).normalized()
	var raw: = _arc_line(at, FIRE_R, out, maxf(p.belt_arc, 0.18), 2.2, key)
	var line: = TrenchBrush.lay_planned(raw, TrenchBrush.style_for(key), front, key)
	rec["fire_line"] = line
	var cells: Array = []
	var seen: = {}
	var arc: = TrenchBrush.arc_of(line)
	var total: = arc[arc.size() - 1] if not arc.is_empty() else 0.0
	var d: = 0.0
	while d <= total:
		var q: = TrenchBrush.point_at(line, arc, d, 0.0)
		var c: = trench.cell_of(Vector3(q.x, 0.0, q.y))
		if not seen.has(c):
			seen[c] = true
			cells.append(c)
		d += 1.0
	var fire_cells: Array = rec.fire
	fire_cells.clear()
	fire_cells.append_array(cells)
	return TrenchBrush.cut_pieces(line, FrontWorks.Kind.FIRE, front, 1, PIECE_SECTIONS)








func _draw_depth(team: int, p: CommanderPersonality, f: Fob, rec: Dictionary, 
		key: String) -> Array:
	var at: = f.global_position
	var out: Vector3 = rec.out
	var front: = Vector2(out.x, out.z).normalized()
	var fire: PackedVector2Array = rec.get("fire_line", PackedVector2Array())
	var out_pieces: Array = []
	var back_raw: = _arc_line(at, BELT_R, out, maxf(p.belt_arc, 0.18) * 0.75, 0.6, key + "b")
	var back: = TrenchBrush.lay_planned(back_raw, FrontWorks.Style.DRAWN, front, key + "b")
	out_pieces.append_array(TrenchBrush.cut_pieces(back, FrontWorks.Kind.FIRE, front, 1, PIECE_SECTIONS))
	if fire.size() >= 2 and back.size() >= 2:
		var arc: = TrenchBrush.arc_of(fire)
		var total: = arc[arc.size() - 1]
		var n: = maxi(1, int(round(total / COMMS_EVERY_M)))
		for i in n:
			var from: = TrenchBrush.point_at(fire, arc, total * (float(i) + 0.5) / float(n), 0.0)
			var to: = TrenchBrush.nearest_on(back, from)
			if from.distance_to(to) < 4.0:
				continue
			var mid: = (from + to) * 0.5 + Vector2( - front.y, front.x)\
			* (1.2 * (FrontWorks._vn(float(i) * 1.7, 2.5, absi(hash(key)) % 997) - 0.5))
			var comms: = TrenchBrush.lay_planned(PackedVector2Array([from, mid, to]), 
				FrontWorks.Style.DRAWN, front, key + "c%d" % i, true, true)
			out_pieces.append_array(TrenchBrush.cut_pieces(comms, FrontWorks.Kind.COMMS, front, 0, PIECE_SECTIONS))


		for i in PITS_PER_LINE:
			var start: = TrenchBrush.point_at(fire, arc, total * (0.25 + 0.5 * float(i)), 0.0)
			var pit: = start + front * PIT_OUT\
			+ Vector2( - front.y, front.x) * (1.5 * (FrontWorks._vn(float(i) * 2.3, 7.5, 
				absi(hash(key)) % 991) - 0.5))
			var sap: = TrenchBrush.lay_planned(PackedVector2Array([start, pit]), FrontWorks.Style.DRAWN, 
				front, key + "s%d" % i, true, true)
			out_pieces.append_array(TrenchBrush.cut_pieces(sap, FrontWorks.Kind.SAP, front, 0, PIECE_SECTIONS))
			out_pieces.append({"pts": TrenchBrush.pit_ring(pit), "kind": FrontWorks.Kind.PIT, 
				"front": front, "ids": []})
	_link_line(team, f.get_instance_id(), fire, front, key, out_pieces)
	return out_pieces






func _link_line(team: int, id: int, fire: PackedVector2Array, front: Vector2, 
		key: String, out_pieces: Array) -> void :
	if fire.size() < 2 or _on_front(team, id):
		return
	var done: Dictionary = _linked.get(team, {})
	if done.has(id):
		return
	var arc: = TrenchBrush.arc_of(fire)
	var from: = TrenchBrush.point_at(fire, arc, arc[arc.size() - 1] * 0.5, 0.0)
	var best: = Vector2.INF
	var best_d: = LINK_MAX
	for w: Vector3 in held_points(team):
		var q: = Vector2(w.x, w.z)
		var dd: = q.distance_to(from)
		if dd < FIRE_R * 2.0 or dd > best_d:
			continue
		best_d = dd
		best = q
	if best == Vector2.INF:
		return
	done[id] = true
	_linked[team] = done
	var side: = Vector2( - (best - from).y, (best - from).x).normalized()
	var link: = TrenchBrush.lay_planned(PackedVector2Array([from, (from + best) * 0.5 + side * 3.0, best]), 
		FrontWorks.Style.SNAKE, front, key + "l", true, true)
	out_pieces.append_array(TrenchBrush.cut_pieces(link, FrontWorks.Kind.COMMS, front, 0, PIECE_SECTIONS))






func _design(team: int, key: String, draw: Callable) -> Dictionary:
	var mine: Dictionary = _designs.get(team, {})
	var d: Dictionary = mine.get(key, {})
	if not d.is_empty() and int(d.next) < (d.cells as Array).size():
		return d
	var cells: Array = draw.call()
	d = {"cells": cells, "next": 0}
	mine[key] = d
	_designs[team] = mine
	return d









func _stake_design(team: int, d: Dictionary, budget: float, ahead: = -1) -> float:
	var cells: Array = d.cells
	var cost: = _tally()
	var paid: = RtsSettings.cost(CommandLayer.Tool.TRENCH)
	var spent: = 0.0
	var cap: = _open_cap(team)
	while int(d.next) < cells.size():
		if spent + cost > budget:
			break


		if (_open_works(team) >= ahead) if ahead >= 0 else (_open(team) >= cap):
			break
		var c: Vector2i = cells[int(d.next)]
		d.next = int(d.next) + 1
		if not trench.can_place(c):
			continue
		if not net.spend(team, paid):
			break
		if not trench.plan(c, team):



			net.credit(team, paid)
			continue
		spent += cost
		_remember(team, c)
	return spent








func _arc_cells(at: Vector3, r: float, out: Vector3, frac: float) -> Array:
	var span: float = clampf(frac, 0.05, 1.0) * TAU
	var steps: int = maxi(int(span * r / TrenchNet.CELL), 2)
	var base: = atan2(out.z, out.x)
	var seen: = {}
	var cells: Array = []
	for i in steps + 1:
		var a: float = base - span * 0.5 + span * float(i) / float(steps)
		var w: = at + Vector3(cos(a), 0.0, sin(a)) * r
		var c: = trench.cell_of(w)
		if seen.has(c):
			continue
		seen[c] = true
		cells.append(c)
	return cells













func _stake_front(team: int, budget: float) -> float:
	var fr: Dictionary = fronts.get(team, {})
	var line: Array = fr.get("bases", [])
	if line.size() < 2 or budget <= 0.0:
		return 0.0
	var fwd: Vector3 = fr.get("fwd", Vector3.ZERO)
	if fwd.length_squared() < 0.5:
		return 0.0
	var reach: float = net.min_spacing() * FRONT_LINK_MAX
	var cost: = _tally()
	var mine: Dictionary = _designs.get(team, {})
	var keys: Array = _front_keys.get(team, [])
	var counts: Dictionary = _laid.get(team, {})
	var spent: = 0.0
	for i in line.size() - 1:


		var a = line[i]
		var b = line[i + 1]
		if not is_instance_valid(a) or not is_instance_valid(b):
			continue
		var fa: Fob = a
		var fb: Fob = b
		if not fa.built or fa.hp <= 0.0 or not fb.built or fb.hp <= 0.0:
			continue
		if spent >= budget or _open_works(team) >= STAKE_AHEAD:
			break
		var ia: = fa.get_instance_id()
		var ib: = fb.get_instance_id()







		var pa: = fa.global_position
		var pb: = fb.global_position
		if pa.distance_to(pb) > reach:
			continue
		var key: = "f%d_%d" % [mini(ia, ib), maxi(ia, ib)]


		var have: Dictionary = mine.get(key, {})
		if _finished(have):
			continue
		var d: Dictionary
		if _hand_dug():
			d = _sdesign(team, key, 
				func() -> Array: return _draw_front_line(team, pa, ia, pb, ib, fwd, key))
		else:
			d = _design(team, key, 
				func() -> Array: return _draw_front(team, pa, ia, pb, ib, fwd))
		d["fwd"] = fwd
		if not keys.has(key):
			keys.append(key)
		var got: = _stake_sdesign(team, d, budget - spent, STAKE_AHEAD) if d.has("lines")\
		else _stake_design(team, d, budget - spent, STAKE_AHEAD)
		spent += got
		counts["front"] = int(counts.get("front", 0)) + int(round(got / maxf(cost, 0.01)))
	_front_keys[team] = keys
	_laid[team] = counts
	return spent










func _draw_front(team: int, pa: Vector3, ia: int, pb: Vector3, ib: int, 
		fwd: Vector3) -> Array:
	var run: Array[Vector2i] = []
	var along: = pb - pa
	along.y = 0.0
	if along.length_squared() < 1.0:
		return run
	along = along.normalized()


	var ea: = _belt_cell_near(team, ia, pa + (fwd + along * 0.6).normalized() * FIRE_R)
	var eb: = _belt_cell_near(team, ib, pb + (fwd - along * 0.6).normalized() * FIRE_R)
	if ea == TrenchNet.NONE or eb == TrenchNet.NONE or ea == eb:
		return run
	var legs: Array[Vector2i] = []
	var lseen: = {}
	var mid: = _diggable_near(trench.cell_of(
		(trench.centre_of(ea) + trench.centre_of(eb)) * 0.5 + fwd * FRONT_BOW))
	if mid != TrenchNet.NONE:
		_append_route(ea, mid, lseen, legs, _leg_budget(ea, mid))
		if lseen.has(mid):
			_append_route(mid, eb, lseen, legs, _leg_budget(mid, eb))
	if not lseen.has(eb):



		var direct: Array[Vector2i] = []
		var dseen: = {}
		_append_route(ea, eb, dseen, direct, _leg_budget(ea, eb))
		if not direct.is_empty():
			legs = direct

	var seen: = {}
	var i: = 0
	var j: = legs.size() - 1
	while i <= j:
		for c: Vector2i in ([legs[i]] if i == j else [legs[i], legs[j]]):
			if not seen.has(c):
				seen[c] = true
				run.append(c)
		i += 1
		j -= 1
	_bays(fwd, seen, run)
	_warn_if_split(team, run, "the front between %v and %v" % [pa, pb])
	return run







func _draw_front_line(team: int, pa: Vector3, ia: int, pb: Vector3, ib: int, 
		fwd: Vector3, key: String) -> Array:
	var along: = pb - pa
	along.y = 0.0
	if along.length_squared() < 1.0:
		return []
	along = along.normalized()
	var ca: = pa + (fwd + along * 0.6).normalized() * FIRE_R
	var cb: = pb + (fwd - along * 0.6).normalized() * FIRE_R
	var ea: = _fire_point_near(team, ia, Vector2(ca.x, ca.z))
	var eb: = _fire_point_near(team, ib, Vector2(cb.x, cb.z))
	if ea.distance_to(eb) < 8.0:
		return []
	var front: = Vector2(fwd.x, fwd.z).normalized()
	var mid: = (ea + eb) * 0.5 + front * FRONT_BOW
	var line: = TrenchBrush.lay_planned(PackedVector2Array([ea, (ea + mid) * 0.5 + front * 1.2, mid, 
		(mid + eb) * 0.5 + front * 1.2, eb]), TrenchBrush.style_for(key), front, key, true, true)
	return TrenchBrush.cut_pieces(line, FrontWorks.Kind.FIRE, front, 2, PIECE_SECTIONS)





func _fire_point_near(team: int, id: int, p: Vector2) -> Vector2:
	var rec: Dictionary = (_positions.get(team, {}) as Dictionary).get(id, {})
	var line: PackedVector2Array = rec.get("fire_line", PackedVector2Array())
	if line.size() < 2:
		return p
	return TrenchBrush.nearest_on(line, p)













func _leg_budget(a: Vector2i, b: Vector2i) -> int:
	return mini(LINK_BUDGET, 3 * (absi(a.x - b.x) + absi(a.y - b.y)) + 80)




func _belt_cell_near(team: int, id: int, pt: Vector3) -> Vector2i:
	var d: Dictionary = _designs.get(team, {}).get("b%d" % id, {})
	var cells: Array = d.get("cells", [])
	if not cells.is_empty():
		return _nearest_of(cells, trench.cell_of(pt))
	return _diggable_near(trench.cell_of(pt))





func _on_front(team: int, id: int) -> bool:
	var line: Array = (fronts.get(team, {}) as Dictionary).get("bases", [])
	if line.size() < 2:
		return false
	for f in line:
		if is_instance_valid(f) and (f as Fob).get_instance_id() == id:
			return true
	return false
















func _draw_ambush(team: int, centre: Vector3, side: Vector3, 
		along: Vector3) -> Array:
	var seen: = {}
	var run: Array[Vector2i] = []
	var reach: float = float(AMBUSH_CELLS - 1) * 0.5 * TrenchNet.CELL
	var mid: = _diggable_near(trench.cell_of(centre))
	if mid == TrenchNet.NONE:
		return run
	seen[mid] = true
	run.append(mid)


	for s in [1.0, -1.0]:
		var end: = _diggable_near(trench.cell_of(centre + side * (reach * s)))
		if end != TrenchNet.NONE:
			_append_route(mid, end, seen, run, 260)


	_bays(along, seen, run)
	_warn_if_split(team, run, "the ambush at %v" % centre)
	return run




func ambush_points(team: int) -> Array:
	return _ambushed.get(team, [])









func _wall_run(a: Vector2i, b: Vector2i) -> Array:
	var out: Array = [a]
	var c: = a
	var guard: = 0
	while c != b and guard < 64:
		guard += 1
		var d: = b - c
		if absi(d.x) >= absi(d.y):
			c.x += signi(d.x)
		else:
			c.y += signi(d.y)
		out.append(c)
	return out





func _keep_clear(f: Fob, fac: Facility, p: Vector3) -> bool:
	var doors: Array = [f.delivery_point()]
	if fac != null:
		doors.append(fac.spawn_point())
		doors.append(fac.vehicle_exit_point())
	for door: Vector3 in doors:
		if Vector2(p.x - door.x, p.z - door.z).length() < 9.0:
			return false
	return true
















const SANDBAG_EVERY: = 14.0
const SANDBAG_END: = 6.0


func _upgrade_sandbags(team: int, budget: float) -> float:
	if not TrenchNet.PARAPET_SCRIPT.enabled or trench == null or budget <= 0.0:
		return 0.0
	var cost: = RtsSettings.cost(CommandLayer.Tool.SANDBAGS)
	if budget < cost:
		return 0.0
	var spent: = 0.0
	var cap: = _open_cap(team)
	for id in _strokes.get(team, []):
		var st: TrenchNet.Stroke = trench.strokes.get(int(id))
		if st == null or st.kind != FrontWorks.Kind.FIRE or st.dug_count() < st.spans.size()\
		or st.arc.size() < 2:
			continue
		var total: float = st.arc[st.arc.size() - 1]
		var d: = SANDBAG_END
		while d <= total - SANDBAG_END:
			var q: = TrenchBrush.point_at(st.line, st.arc, d, 0.0)
			d += SANDBAG_EVERY
			var at: = Vector3(q.x, 0.0, q.y)
			if not bool(TrenchNet.PARAPET_SCRIPT.fit(game, at).get("ok", false)):
				continue
			if spent + cost > budget or _open(team) >= cap:
				return spent
			if not net.spend(team, cost):
				return spent
			var c: = trench.stake_sandbags(at, team)
			if c == TrenchNet.NONE:
				net.credit(team, cost)
				continue
			_note_misc(team, c)
			spent += cost
			var counts: Dictionary = _laid.get(team, {})
			counts["sandbags"] = int(counts.get("sandbags", 0)) + 1
			_laid[team] = counts
	return spent


func _upgrade_netting(team: int, p: CommanderPersonality, budget: float) -> float:
	if p.net_every <= 0 or budget <= 0.0:
		return 0.0
	var cost: = RtsSettings.cost(CommandLayer.Tool.NETTING)
	if budget < cost:
		return 0.0
	var spent: = 0.0


	if _hand_dug():
		spent += _net_strokes(team, p, budget, cost)
	var mine: Dictionary = _dug.get(team, {})
	if mine.is_empty():
		return spent
	var n: = 0
	var cap: = _open_cap(team)
	for c: Vector2i in mine:
		n += 1
		if n % p.net_every != 0:
			continue
		if spent + cost > budget or _open(team) >= cap:
			break
		if not trench.can_place_job(c, TrenchNet.JOB_NET):
			continue
		if not net.spend(team, cost):
			break
		if not trench.plan_job(c, TrenchNet.JOB_NET, team):
			net.credit(team, cost)
			continue
		_note_misc(team, c)
		spent += cost
		var counts: Dictionary = _laid.get(team, {})
		counts["net"] = int(counts.get("net", 0)) + 1
		_laid[team] = counts




	return spent
















func _net_strokes(team: int, p: CommanderPersonality, budget: float, cost: float) -> float:
	var h = trench.line_handler(TrenchNet.JOB_NET) if trench != null else null
	if h == null or not h.has_method("stake_run"):
		return 0.0
	var spent: = 0.0
	var n: = 0
	var cap: = _open_cap(team)
	var mine: Array = _strokes.get(team, [])
	for id in mine:
		var st: TrenchNet.Stroke = trench.strokes.get(int(id))
		if st == null or st.ri < 0:
			continue
		if st.kind == FrontWorks.Kind.PIT:
			if p.net_every > 3 or st.dug.is_empty() or st.dug[0] == 0 or h.owned(st.ri, 0):
				continue
			if spent + cost > budget or _open(team) >= cap:
				return spent
			if not net.spend(team, cost):
				return spent
			var pid: int = h.stake_run(st.ri, 0.0, 0.0, team)
			if pid == 0 or not trench.works.has(TrenchNet.line_key(pid, 0)):
				net.credit(team, cost)
				continue
			_note_misc(team, TrenchNet.line_key(pid, 0))
			spent += cost
			_count_net(team, 1)
			continue
		if st.kind != FrontWorks.Kind.FIRE:
			continue
		var m: = st.spans.size()





		if h.has_method("torn_here"):
			for kt in range(1, m - 1):
				if st.dug[kt] == 0 or h.owned(st.ri, kt) or not h.torn_here(st.ri, kt):
					continue
				if spent + cost > budget or _open(team) + 1 > cap:
					return spent
				if not net.spend(team, cost):
					return spent
				var tid: int = h.stake_run(st.ri, st.spans[kt].x, st.spans[kt].y, team)
				if tid != 0 and trench.works.has(TrenchNet.line_key(tid, 0)):
					_note_misc(team, TrenchNet.line_key(tid, 0))
					spent += cost
					_count_net(team, 1)
				else:
					net.credit(team, cost)
		var k: = 1
		while k + 1 <= m - 2:
			if st.dug[k] == 0 or st.dug[k + 1] == 0 or h.owned(st.ri, k - 1)\
			or h.owned(st.ri, k) or h.owned(st.ri, k + 1) or h.owned(st.ri, k + 2)\
			or _joined_at(team, st, k) or _joined_at(team, st, k + 1):
				k += 1
				continue
			n += 1
			if n % p.net_every != 0:
				k += 1
				continue
			var price: = cost * 2.0
			if spent + price > budget or _open(team) + 2 > cap:
				return spent
			if not net.spend(team, price):
				return spent
			var lid: int = h.stake_run(st.ri, st.spans[k].x, st.spans[k + 1].y, team)
			var got: = 0
			if lid != 0:
				for kk in 2:
					var key: = TrenchNet.line_key(lid, kk)
					if trench.works.has(key):
						_note_misc(team, key)
						got += 1
			if got < 2:
				net.credit(team, cost * float(2 - got))
			spent += cost * float(got)
			_count_net(team, got)
			k += 3
	return spent


func _count_net(team: int, n: int) -> void :
	if n <= 0:
		return
	var counts: Dictionary = _laid.get(team, {})
	counts["net"] = int(counts.get("net", 0)) + n
	_laid[team] = counts





func _joined_at(team: int, st: TrenchNet.Stroke, k: int) -> bool:
	var piece: PackedVector2Array = TrenchBrush.piece(st.line, st.arc, st.spans[k].x, st.spans[k].y)
	for id in _strokes.get(team, []):
		var o: TrenchNet.Stroke = trench.strokes.get(int(id))
		if o == null or o == st or o.line.size() < 2:
			continue
		for end: Vector2 in [o.line[0], o.line[o.line.size() - 1]]:
			if TrenchBrush.nearest_on(piece, end).distance_to(end) < 2.5:
				return true
	return false





func _renet_pits(team: int, budget: float) -> float:
	if game == null or not ("pits" in game) or (game.pits as Array).is_empty():
		return 0.0
	var cost: = RtsSettings.cost(CommandLayer.Tool.NETTING)
	if budget < cost:
		return 0.0
	for t in game.pits:
		if not is_instance_valid(t) or t.team != team or not t.needs_net():
			continue
		if not net.spend(team, cost):
			return 0.0
		if not t.renet():
			net.credit(team, cost)
			continue
		var counts: Dictionary = _laid.get(team, {})
		counts["pitnet"] = int(counts.get("pitnet", 0)) + 1
		_laid[team] = counts
		return cost
	return 0.0




func _remember(team: int, c: Vector2i) -> void :
	var mine: Dictionary = _dug.get(team, {})
	mine[c] = true
	_dug[team] = mine



func dug_cells(team: int) -> Dictionary:
	return _dug.get(team, {})




func _nearest_enemy_ground(team: int, from: Vector3) -> Vector3:





	var pic: RtsPicture = pictures.get(team)
	if pic != null:
		return pic.nearest_enemy_ground(from)
	return _enemy_ground(team)





func _facing(team: int, f: Fob, toward: Vector3) -> Vector3:
	var pic: RtsPicture = pictures.get(team)
	if pic != null:
		var hb: = pic.hit_bearing(f)
		if hb != Vector3.INF:
			return hb
	var out: = toward
	var e: = _nearest_enemy_ground(team, f.global_position)
	if e != Vector3.INF:
		var d: = e - f.global_position
		d.y = 0.0
		if d.length_squared() > 1.0:
			out = d.normalized()
	return out










func _dump_cell(team: int, f: Fob, out: Vector3) -> Vector2i:
	if trench == null:
		return TrenchNet.NONE
	var want: Vector3 = f.global_position + out * FIRE_R
	var reach: = FIRE_R + TrenchNet.CELL * 2.5
	var best: = TrenchNet.NONE
	var best_d: = INF
	for c: Vector2i in dug_cells(team):
		if not trench.has(c):
			continue
		var w: Vector3 = trench.centre_of(c)
		if Vector2(w.x - f.global_position.x, w.z - f.global_position.z).length() > reach:
			continue
		var d: = Vector2(w.x - want.x, w.z - want.z).length_squared()
		if d >= best_d:
			continue
		if trench.dump_error(Vector3(w.x, - TrenchNet.DEPTH, w.z), -1) != "":
			continue
		best_d = d
		best = c
	return best


func _has_tank(team: int) -> bool:
	for v: Vehicle in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and v.is_tank():
			return true
	return false


func _gate_of(team: int) -> Vector3:
	if net != null and team < net.gates.size() and net.gates[team] != Vector3.INF:
		return net.gates[team]
	if game.arena != null and team < game.arena.spawns.size():
		return game.arena.spawns[team]
	return Vector3.ZERO


func _enemy_ground(team: int) -> Vector3:
	var c: = Vector3.ZERO
	var n: = 0
	for t in game.cfg.teams:

		if t == team or ThreeSides.is_out(t):
			continue
		c += _gate_of(t)
		n += 1
	return c / maxf(float(n), 1.0) if n > 0 else Vector3.ZERO





func summary(team: int) -> String:
	var counts: Dictionary = _laid.get(team, {})
	var dug: int = (_dug.get(team, {}) as Dictionary).size()
	if dug == 0 and counts.is_empty():
		return ""
	var s: = " dug=%d wire=%d mine=%d net=%d amb=%d wall=%d" % [dug, 
		int(counts.get("wire", 0)), int(counts.get("mine", 0)), 
		int(counts.get("net", 0)), (_ambushed.get(team, []) as Array).size(), 
		int(counts.get("wall", 0))]



	if int(counts.get("front", 0)) > 0:
		s += " ftr=%d" % int(counts.get("front", 0))
	if int(counts.get("nest", 0)) + int(counts.get("trap", 0))\
	+ int(counts.get("pit", 0)) + int(counts.get("tower", 0)) > 0:
		s += " nest=%d lip=%d trap=%d pit=%d tower=%d" % [int(counts.get("nest", 0)), 
			int(counts.get("lip", 0)), int(counts.get("trap", 0)), int(counts.get("pit", 0)), 
			int(counts.get("tower", 0))]


	if int(counts.get("bunker", 0)) > 0:
		var up: = 0
		var manned: = 0
		for b in game.get("bunkers") if game != null and game.get("bunkers") != null else []:
			if not is_instance_valid(b) or int(b.team) != team or not b.built or b.fallen:
				continue
			up += 1
			for cp: CoverPoint in b.embrasures():
				if cp.reserved_by != null and is_instance_valid(cp.reserved_by):
					manned += 1
		s += " bunker=%d(%d up, %d posted)" % [int(counts.get("bunker", 0)), up, manned]
	if ground != null:
		s += ground.summary(team)
	return s
