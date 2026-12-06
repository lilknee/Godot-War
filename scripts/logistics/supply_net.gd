class_name SupplyNet
extends Node













































const LORRY_RIDE: = preload("res://scripts/logistics/lorry_ride.gd")
const LORRY_BACK: = preload("res://scripts/logistics/lorry_back.gd")


const LOAD: = 70.0






const AMMO_LOAD: = 1.12

































































static var _rules: = {}



static func rule_on(flag: String) -> bool:
	if not _rules.has(flag):
		var args: = UserArgs.args
		_rules[flag] = not args.has(flag)
	return bool(_rules[flag])








const VALUE_NEAR: = 1.85
const VALUE_FAR: = 0.75

const VALUE_RANGE: = 60.0


const ROAD_W: = 5.2



const ROAD_BOW: = 0.11








const GRADE_W: = ROAD_W + 3.6








const HOUSE_CLEAR: = GRADE_W * 0.5 + 2.0















const BASE_CLEAR: = GRADE_W * 0.5 + 4.5




const ROAD_CLEAR: = 3.2

















const GATE_INSET: = 7.0



const ROAD_OVERRUN: = 24.0

const GATE_WIDTH: = 9.0

signal supply_changed(team: int, amount: float)


signal bought(team: int, what: String, kind: int, unit: int, price: float)
signal fob_built(fob: Fob)
signal fob_lost(fob: Fob)

signal fob_captured(fob: Fob, from_team: int)
signal delivered(fob: Fob, amount: float)


signal ammo_truck_delivered(fob: Fob, truck: Vehicle)


signal radar_called(team: int, truck: Vehicle)
signal tank_called(team: int, tank: Vehicle)

var game: Node = null
var cfg: MatchConfig = null


var supply: Array[float] = []

var gates: Array[Vector3] = []


var fobs: Array[Fob] = []


var posts: Array[Fob] = []



var facilities: Array[Facility] = []

var links: = {}

var _live: = {}







var _runs: = {}

var _going_home: Array = []









var extra_trucks: = PackedInt32Array()












var _lost_own: = {}
static var lorries_die: = not UserArgs.args.has("--lorryrespawn")
















const MAIN_LORRY_T: = 30.0
static var main_lorry_on: = not UserArgs.args.has("--nomainlorry")





var _main_fob: = {}
var _main_lorry_due: = {}

var link_to_gate: = false
var main_lorries_made: = 0
signal main_lorry_made(f: Fob)

enum Run{WAITING, INBOUND, UNLOADING, RETURNING, LOST}





const UNLOAD_TIME: = 3.2


const FOB_DOORS: = preload("res://scripts/logistics/fob_doors.gd")
const ARRIVE: = Vehicle.ARRIVE + 0.15













const WRECK_LINGER: = 40.0

var _t: = 0.0
const TICK: = 0.25





var _base_roads: = 0


var _gate_roads: Array = []


var _cut_sections: = 0

var _wrecks: Array = []



var _tally: DeliveryTally = null



var _had_base: = {}


var river: RiverRoads = null



var rock_roads: RiverRoads = null


var _cross_sig: = ""
var _cross_t: = 0.0
const CROSS_POLL: = 0.5


var rerouted: = 0
var cut_by_water: = 0
signal crossings_changed



func had_base(team: int) -> bool:
	return bool(_had_base.get(team, false))




func since_tick() -> float:
	return _t







func _hud_text() -> bool:
	if game == null or game.hud == null:
		return true
	return bool(game.hud.ui_on)





func _ours() -> int:
	var v = game.get("player_team") if game != null else null
	return v if v is int else 0






func announce(at: Vector3, rows: Array) -> void :
	if _tally != null and is_instance_valid(_tally) and _hud_text():
		_tally.add(at, rows)


func setup(g: Node) -> void :
	game = g
	cfg = g.cfg

	_rg_built = false





	var rs: = RtsSettings.i()
	rs.delivery_interval = cfg.rts_delivery
	rs.start_supply = cfg.rts_supply
	supply.clear()
	fsupply.clear()
	fmen.clear()
	camp_purses.clear()
	camp_men.clear()
	camp_spent.clear()
	camp_men_spent.clear()
	gates.clear()
	extra_trucks.resize(cfg.teams)
	for t in cfg.teams:
		supply.append(float(cfg.rts_supply))
		gates.append(Vector3.INF)
		extra_trucks[t] = 0


	manpower.clear()
	men_lost.clear()
	men_bought.clear()
	men_back.clear()
	for t in cfg.teams:
		var men0: float = maxf(rs.mp_start, 0.0) * Faction.manpower(Game.faction_of(t)).x


		manpower.append(men0 * SkirmishBalance.men_start_k() if SkirmishBalance.list_on() else minf(men0, men_max(t)))


	for a: String in UserArgs.args:
		if a.begins_with("--menpool=") and not manpower.is_empty():
			manpower[clampi(_ours(), 0, manpower.size() - 1)] = maxf(float(a.substr(10)), 0.0)






	if not UserArgs.args.has("--oldforcestart"):
		for t in cfg.teams:
			if split(t):
				supply[t] *= float(forces_of(t))
				manpower[t] *= float(forces_of(t))



	if not cfg.spectator:
		_tally = DeliveryTally.new()
		_tally.game = game
		add_child(_tally)


	river = null
	rock_roads = null
	if game.arena != null and game.arena.water != null:
		var rr: = RiverRoads.new()
		if rr.setup(game.arena):
			river = rr
			_cross_sig = rr.signature()
			if game.get("_log"):
				print("[supply] river roads: grid %d x %d at %.1f m in %.0f ms; %d crossings (%s); %d cells of rock closed"
					%[rr.n, rr.n, RiverRoads.CELL, rr.build_ms, game.arena.bridges.size(), 
					_cross_sig, rr.rock_cells])
	if river == null and Terraces.on and game.arena != null:
		var rk: = RiverRoads.new()
		if rk.setup_rock(game.arena):
			rock_roads = rk
			if game.get("_log"):
				print("[supply] rock roads: grid %d x %d at %.1f m in %.0f ms; %d cells of rock closed"
					%[rk.n, rk.n, RiverRoads.CELL, rk.build_ms, rk.rock_cells])

	if not hunt_rules():
		await _lay_gate_roads()

	await OneRebuild.settle(game)




	if not survival_rules() and not campaign_rules() and not hunt_rules():
		_build_towns()


	if points != null and is_instance_valid(points):
		points.queue_free()
	points = null



	if CapturePoints.enabled() and not survival_rules() and not hunt_rules()\
	and ( not campaign_rules() or not CapturePoints.campaign_sites.is_empty()
				or OneMapFlags.wanted(game)):
		points = CapturePoints.new()
		points.name = "CapturePoints"
		add_child(points)
		if not await points.setup(self):
			points.queue_free()
			points = null
		else:
			_one_flag_a_square()


	if rts_conquest != null and is_instance_valid(rts_conquest):
		rts_conquest.queue_free()
	rts_conquest = null

	if (points != null and RtsConquest.on(cfg)) or RtsConquest.front_on(cfg):
		rts_conquest = RtsConquest.new()
		rts_conquest.name = "RtsConquest"
		add_child(rts_conquest)
		rts_conquest.setup(self)






func survival_rules() -> bool:
	return cfg != null and cfg.mode == MatchConfig.Mode.SURVIVAL






func campaign_rules() -> bool:
	return cfg != null and cfg.mode == MatchConfig.Mode.CAMPAIGN





func hunt_rules() -> bool:
	if RoyaleRules.on:
		return true
	return Hunt.on






const GATE_WATER_KEEP: = 20.0
const GATE_SLIDE_MOST: = 320.0





func _dry_gate(gate: Vector3, out: Vector3) -> Vector3:
	var w: WaterNet = game.arena.water
	if w == null or w.edge_at(Vector2(gate.x, gate.z)) >= GATE_WATER_KEEP:
		return Vector3.ZERO
	var along: = Vector3(1, 0, 0) if absf(out.z) >= absf(out.x) else Vector3(0, 0, 1)
	var half: float = game.arena.half
	var step: = 8.0
	for k in range(1, int(GATE_SLIDE_MOST / step) + 1):
		for sgn: float in [1.0, -1.0]:
			var off: = along * (float(k) * step * sgn)
			var q: = gate + off
			if absf(q.dot(along)) > half - 60.0:
				continue
			if w.edge_at(Vector2(q.x, q.z)) >= GATE_WATER_KEEP:
				return off
	return Vector3.ZERO

















static var front_gates: bool = not UserArgs.args.has("--oldfrontgates")


func _campaign_rear(t: int) -> Vector3:
	if not front_gates or game == null:
		return Vector3.INF
	var c = game.get("campaign")
	if c == null or not is_instance_valid(c):
		return Vector3.INF
	var f = c.get("front")
	if f == null:
		return Vector3.INF
	var sec: int = int(c.get("_next")) if c.get("_next") != null else -1
	if sec < 0:
		sec = int(c.get("built")) if c.get("built") != null else -1
	var deps = f.get("depots")
	if sec < 0 or deps == null or t < 0 or t >= (deps as Array).size():
		return Vector3.INF
	var p: Vector3 = f.local_of(sec, deps[t])
	return p if Vector2(p.x, p.z).length() > 1.0 else Vector3.INF


func _lay_gate_roads() -> void :
	if game.arena == null or game.arena.plan == null:
		return


	_base_roads = game.arena.plan.roads.size()
	var added: Array = []
	var half: float = game.arena.half
	for t in cfg.teams:
		if t >= game.arena.spawns.size():
			continue
		var spawn: Vector3 = game.arena.spawns[t]

		var rear: = _campaign_rear(t)
		if rear != Vector3.INF:
			spawn = rear
		var out: = Vector3(spawn.x, 0.0, spawn.z).normalized()
		if out.length_squared() < 0.01:
			out = Vector3.FORWARD










		var reach: = half / maxf(maxf(absf(out.x), absf(out.z)), 0.001)
		var wall: = out * reach

		var gate: = out * maxf(reach - GATE_INSET, 1.0)


		var slide: = _dry_gate(gate, out)
		wall += slide
		gate += slide
		gates[t] = gate
		_cut_sections += game.arena.open_perimeter(wall, GATE_WIDTH)






		if not game.arena.perimeter_clear(wall, GATE_WIDTH):
			push_warning("[supply] team %d gate is still walled at (%.0f, %.0f)"
				%[t, wall.x, wall.z])



		var beyond: = out * (reach + ROAD_OVERRUN) + slide
		if river != null:



			added.append_array(_road_between(Vector2(beyond.x, beyond.z), 
				Vector2(gate.x, gate.z), TownPlan.HIGHWAY_W))

			if CampaignBuild.timing:
				await CampaignBuild.point(&"gate_route")
			added.append_array(_road_between(Vector2(gate.x, gate.z), 
				Vector2(spawn.x, spawn.z), TownPlan.HIGHWAY_W))
			if CampaignBuild.timing:
				await CampaignBuild.point(&"gate_route")
		else:
			added.append_array(_road_between(Vector2(beyond.x, beyond.z), 
				Vector2(spawn.x, spawn.z), TownPlan.HIGHWAY_W))
	_gate_roads = added
	if CampaignBuild.timing:
		await CampaignBuild.point(&"gate_route")
	_publish_roads(added)
	if CampaignBuild.timing:
		await CampaignBuild.point(&"gate_publish")




	for run: Array in (_land_runs(added) if game.arena != null else []):
		var pts: = PackedVector2Array()
		pts.append(run[0].a)
		for r in run:
			pts.append(r.b)
		game.arena.clear_way(pts, GRADE_W)
		if CampaignBuild.timing:
			await CampaignBuild.point(&"gate_clear")







	if game.has_method("rebuild_terrain"):
		await game.rebuild_terrain()
	if game.get("_log"):




		var where: = ""
		for t in gates.size():
			if gates[t] != Vector3.INF:
				where += " t%d=(%.0f,%.0f)" % [t, gates[t].x, gates[t].z]
		print("[supply] %d gate road segments, %d perimeter sections cut, "
			%[added.size(), _cut_sections]
			+ "%d teams; spacing %.0f m; map half %.0f; gates%s"
			%[cfg.teams, min_spacing(), half, where])






















func _road_between(from: Vector2, to: Vector2, width: float) -> Array:
	var out: Array = []



	if not from.is_finite() or not to.is_finite():
		return out
	if from.distance_to(to) < 2.0:
		return out








	var obs: = _obstacles(from, to)



	if river != null and river.covers(from) and river.covers(to):
		return _river_road(from, to, width, obs)

	if rock_roads != null and rock_roads.covers(from) and rock_roads.covers(to):
		return _grid_road(rock_roads, from, to, width, obs)
	var pts: = _route(from, to, 0, obs)
	var prev: = from
	for p: Vector2 in pts:

		out.append_array(_bowed(prev, p, width, obs, Callable(), _route_flat.has(p)))
		prev = p


	for r in out:
		if _first_hit(r.a, r.b, obs) != null:
			push_warning("[supply] Rejected obstructed entrance route")
			return []
	return out














func _bowed(from: Vector2, to: Vector2, width: float, houses: Array, 
		dry: = Callable(), flat: = false) -> Array:
	var out: Array = []
	var d: = to - from
	var span: = d.length()
	if span < 2.0:
		return out
	var n: = Vector2( - d.y, d.x) / span
	var steps: = maxi(3, int(span / 22.0))



	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(int(from.x * 8.0), int(to.y * 8.0)))
	var sway: = 0.0 if flat else rng.randf_range(-1.0, 1.0) * minf(span * ROAD_BOW, 14.0)

	for attempt in 4:
		var pts: = PackedVector2Array()
		for k in range(1, steps + 1):
			var t: = float(k) / float(steps)
			pts.append(from + d * t + n * (sin(t * PI) * sway))







		var prev: = from
		var ok: = true
		for p: Vector2 in pts:


			if _first_hit(prev, p, houses) != null\
			or (dry.is_valid() and not bool(dry.call(prev, p))):
				ok = false
				break
			prev = p
		if ok:
			prev = from
			for p: Vector2 in pts:
				out.append(TownPlan.Road.new(prev, p, width, false, -1))
				prev = p
			return out
		sway *= 0.5

	out.append(TownPlan.Road.new(from, to, width, false, -1))
	return out























static var keep_to_roads: = not UserArgs.args.has("--oldsupplyroads")
const ROAD_JOIN: = 70.0
const ROAD_K: = 0.6
const ROAD_MIN_W: = 3.0

static var roads_kept: = 0




static var road_search_fast: bool = not UserArgs.args.has("--oldroadsearch")
const ROAD_SEARCH: = preload("res://scripts/logistics/road_search.gd")
var _rg_pts: = PackedVector2Array()
var _rg_adj: Array = []
var _rg_built: = false
var _road_cost: = INF
var _route_flat: = {}


func _route(from: Vector2, to: Vector2, depth: int, houses: Array) -> PackedVector2Array:
	var across: = _route_across(from, to, depth, houses)
	_route_flat = {}
	if not keep_to_roads or game == null or game.arena == null or across.is_empty():
		return across
	var bx: = _unpack(houses)
	var chain: = _road_way(from, to, bx)
	if chain.size() < 2:
		return across
	var across_len: = 0.0
	var prev: = from
	for p: Vector2 in across:
		across_len += prev.distance_to(p)
		prev = p
	if _road_cost >= across_len:
		return across
	var out: = PackedVector2Array()
	for k in chain.size():
		out.append(chain[k])
		if k > 0:
			_route_flat[chain[k]] = true
	out.append(to)
	roads_kept += 1
	return out



func _road_graph() -> void :
	if _rg_built:
		return
	_rg_built = true
	_rg_pts = PackedVector2Array()
	_rg_adj = []
	var plan = game.arena.plan if game != null and game.arena != null else null
	if plan == null or plan.get("roads") == null:
		return
	var index: = {}
	for r in plan.roads:
		if r == null:
			continue
		var w = r.get("width")
		if w != null and float(w) < ROAD_MIN_W:
			continue
		var a: Vector2 = r.a
		var b: Vector2 = r.b
		var ia: = _rg_vertex(index, a)
		var ib: = _rg_vertex(index, b)
		if ia == ib:
			continue
		var l: = a.distance_to(b)
		(_rg_adj[ia] as Array).append([ib, l])
		(_rg_adj[ib] as Array).append([ia, l])


func _rg_vertex(index: Dictionary, p: Vector2) -> int:
	var k: = Vector2i(roundi(p.x / 1.5), roundi(p.y / 1.5))
	if index.has(k):
		return int(index[k])
	_rg_pts.append(p)
	_rg_adj.append([])
	index[k] = _rg_pts.size() - 1
	return _rg_pts.size() - 1



func _rg_near(p: Vector2, bx: PackedFloat64Array) -> Array:
	var near: Array = []
	for i in _rg_pts.size():
		var d: = p.distance_to(_rg_pts[i])
		if d <= ROAD_JOIN:
			near.append([i, d])
	near.sort_custom( func(x: Array, y: Array) -> bool: return float(x[1]) < float(y[1]))
	var out: Array = []
	for e in near:
		if out.size() >= 6:
			break
		if not _hits(p, _rg_pts[int(e[0])], bx):
			out.append(e)
	return out




func _road_way(from: Vector2, to: Vector2, bx: PackedFloat64Array) -> PackedVector2Array:
	_road_cost = INF
	_road_graph()
	if _rg_pts.size() < 2:
		return PackedVector2Array()
	var starts: = _rg_near(from, bx)
	var ends: = _rg_near(to, bx)
	if starts.is_empty() or ends.is_empty():
		return PackedVector2Array()
	if road_search_fast:
		var fr: Array = ROAD_SEARCH.way(_rg_pts, _rg_adj, starts, ends, from, to, bx, ROAD_SEARCH.grid_of(bx), 
			ROAD_JOIN, ROAD_K)
		_road_cost = float(fr[1])
		return fr[0]
	var box: = Rect2(from, Vector2.ZERO).expand(to).grow(ROAD_JOIN)
	var cost: = {}
	var prev: = {}
	var done: = {}
	var open: Array = []
	for s in starts:
		cost[int(s[0])] = float(s[1])
		prev[int(s[0])] = -1
		open.append(int(s[0]))
	var end_cost: = {}
	for e in ends:
		end_cost[int(e[0])] = float(e[1])
	var best_total: = INF
	var best_end: = -1
	var guard: = 0
	while not open.is_empty() and guard < 6000:
		guard += 1
		var bi: = 0
		for k in range(1, open.size()):
			if float(cost[open[k]]) < float(cost[open[bi]]):
				bi = k
		var v: int = open[bi]
		open.remove_at(bi)
		if done.has(v):
			continue
		done[v] = true
		var cv: float = cost[v]
		if cv >= best_total:
			break
		if end_cost.has(v) and cv + float(end_cost[v]) < best_total:
			best_total = cv + float(end_cost[v])
			best_end = v
		for e in _rg_adj[v]:
			var j: int = e[0]
			if done.has(j) or not box.has_point(_rg_pts[j]):
				continue
			var c: = cv + float(e[1]) * ROAD_K
			if c >= float(cost.get(j, INF)):
				continue
			if _hits(_rg_pts[v], _rg_pts[j], bx):
				continue
			cost[j] = c
			prev[j] = v
			open.append(j)
	if best_end < 0:
		return PackedVector2Array()
	var chain: = PackedVector2Array()
	var at: = best_end
	while at >= 0:
		chain.append(_rg_pts[at])
		at = int(prev[at])
	chain.reverse()
	_road_cost = best_total
	return chain


func _route_across(from: Vector2, to: Vector2, _depth: int, houses: Array) -> PackedVector2Array:


	var bx: = _unpack(houses)
	if road_search_fast:
		var fa: Array = ROAD_SEARCH.across(from, to, houses, bx)
		if bool(fa[0]):
			return fa[1]
		return _no_route(from, to, houses)
	if not _hits(from, to, bx):
		return PackedVector2Array([to])
	var nodes: = PackedVector2Array([from, to])
	for rect: Rect2 in houses:
		var r: = rect.grow(0.35)
		for p: Vector2 in [r.position, Vector2(r.end.x, r.position.y), 
				r.end, Vector2(r.position.x, r.end.y)]:
			var clear: = true
			for other: Rect2 in houses:
				if other.has_point(p):
					clear = false
					break
			if clear:
				nodes.append(p)
	var costs: = PackedFloat32Array()
	var previous: = PackedInt32Array()
	var done: = PackedByteArray()
	costs.resize(nodes.size())
	costs.fill(INF)
	previous.resize(nodes.size())
	previous.fill(-1)
	done.resize(nodes.size())
	costs[0] = 0.0
	for _step in nodes.size():
		var best: = -1
		var distance: = INF
		for i in nodes.size():
			if done[i] == 0 and costs[i] < distance:
				best = i
				distance = costs[i]
		if best < 0 or best == 1:
			break
		done[best] = 1
		for i in nodes.size():
			if done[i] != 0 or i == best:
				continue
			var cost: = distance + nodes[best].distance_to(nodes[i])
			if cost >= costs[i] or _hits(nodes[best], nodes[i], bx):
				continue
			costs[i] = cost
			previous[i] = best
	var out: = PackedVector2Array()
	if previous[1] < 0:
		return _no_route(from, to, houses)
	var at: = 1
	while at > 0:
		out.append(nodes[at])
		at = previous[at]
	out.reverse()
	return out



func _no_route(from: Vector2, to: Vector2, houses: Array) -> PackedVector2Array:
	push_warning("[supply] No clear route to entrance; delivery deferred")


	if game != null and game.get("_log"):
		for end in [["from", from], ["to", to]]:
			for rect: Rect2 in houses:
				if rect.has_point(end[1]):
					print("[supply] route: the %s end (%.0f,%.0f) is inside %s" % [end[0], 
						(end[1] as Vector2).x, (end[1] as Vector2).y, str(rect)])
	return PackedVector2Array()



func _obstacles(from: = Vector2.INF, to: = Vector2.INF) -> Array:
	var out: Array = []
	if game == null or game.arena == null:
		return out
	for b in game.arena.buildings:
		if b.fallen or b.fob_owner != null:
			continue
		var rect: Rect2 = b.rect.grow(HOUSE_CLEAR)

		if not rect.has_point(from) and not rect.has_point(to):
			out.append(rect)
	for f: Fob in fobs:
		if is_instance_valid(f):




			out.append(f.road_rect().grow(GRADE_W * 0.5))
	for fac: Facility in facilities:
		if is_instance_valid(fac):
			out.append(fac.footprint_rect().grow(BASE_CLEAR))



	if flag_roads_on and points != null:
		for cp in points.points:
			if float(cp.bags_r) <= 0.0:
				continue
			var fr: = _square(cp.at, 2.0 * (float(cp.bags_r) + ROAD_W * 0.5 + 0.6))
			if not fr.has_point(from) and not fr.has_point(to):
				out.append(fr)


	if Terraces.on and RiverRoads.rock_on:
		for st: HillSites.Site in Terraces.cur.sites:
			var rr: Rect2 = st.rect().grow(HOUSE_CLEAR)
			if not rr.has_point(from) and not rr.has_point(to):
				out.append(rr)


	return out



static func _square(at: Vector3, side: float) -> Rect2:
	return Rect2(at.x - side * 0.5, at.z - side * 0.5, side, side)










static func _hits(from: Vector2, to: Vector2, bx: PackedFloat64Array) -> bool:
	var d: = to - from
	var dx: float = d.x
	var dy: float = d.y
	var fx: float = from.x
	var fy: float = from.y
	var flat_x: = absf(dx) < 1e-06
	var flat_y: = absf(dy) < 1e-06
	var k: = 0
	var n: = bx.size()
	while k < n:
		var x0: = bx[k]
		var x1: = bx[k + 1]
		var y0: = bx[k + 2]
		var y1: = bx[k + 3]
		k += 4
		var enter: = 0.0
		var leave: = 1.0
		if flat_x:
			if fx < x0 or fx > x1:
				continue
		else:
			var a: = (x0 - fx) / dx
			var b: = (x1 - fx) / dx
			enter = maxf(enter, minf(a, b))
			leave = minf(leave, maxf(a, b))
			if enter > leave:
				continue
		if flat_y:
			if fy < y0 or fy > y1:
				continue
		else:
			var a: = (y0 - fy) / dy
			var b: = (y1 - fy) / dy
			enter = maxf(enter, minf(a, b))
			leave = minf(leave, maxf(a, b))
			if enter > leave:
				continue
		return true
	return false




static func _unpack(houses: Array) -> PackedFloat64Array:
	var out: = PackedFloat64Array()
	out.resize(houses.size() * 4)
	var k: = 0
	for rect: Rect2 in houses:
		var e: = rect.end
		out[k] = rect.position.x
		out[k + 1] = e.x
		out[k + 2] = rect.position.y
		out[k + 3] = e.y
		k += 4
	return out



static func _first_hit(from: Vector2, to: Vector2, houses: Array) -> Variant:
	var direction: = to - from
	var nearest: = INF
	var hit: Variant = null
	for rect: Rect2 in houses:
		var enter: = 0.0
		var leave: = 1.0
		var blocked: = true
		for axis in 2:
			if absf(direction[axis]) < 1e-06:
				if from[axis] < rect.position[axis] or from[axis] > rect.end[axis]:
					blocked = false
					break
			else:
				var a: = (rect.position[axis] - from[axis]) / direction[axis]
				var b: = (rect.end[axis] - from[axis]) / direction[axis]
				enter = maxf(enter, minf(a, b))
				leave = minf(leave, maxf(a, b))
				if enter > leave:
					blocked = false
					break
		if blocked and enter < nearest:
			nearest = enter
			hit = rect
	return hit


static func _in_any(p: Vector2, houses: Array) -> bool:
	for r: Rect2 in houses:
		if r.has_point(p):
			return true
	return false





























func _grade(roads: Array, skip: Array, owe: RaiseOwed = null) -> void :
	if roads.is_empty() or game.arena == null:
		return


	if river != null:
		for run: Array in _land_runs(roads):
			_grade_run(run, skip, owe)
		return
	_grade_run(roads, skip, owe)


func _grade_run(roads: Array, skip: Array, owe: RaiseOwed = null) -> void :
	var pts: = PackedVector2Array()
	pts.append(roads[0].a)
	for r in roads:
		pts.append(r.b)
	var prof: bool = game.has_method("_prof_begin")
	var t: int = game._prof_begin() if prof else 0
	var touched: Rect2 = game.arena.clear_way(pts, GRADE_W, skip, 
		owe if grade_patches else null)
	if prof:
		game._prof_end(&"road_clear", t)
		t = game._prof_begin()
	if touched.size == Vector2.ZERO:
		return
	if not grade_patches:
		if game.has_method("rebuild_terrain_near"):
			game.rebuild_terrain_near(touched)
	elif owe != null:
		_owe_regrade(game.arena.cleared, owe)
	else:
		_regrade(game.arena.cleared)
	if prof:
		game._prof_end(&"road_regrade", t)




func _regrade(cleared: Array[Dictionary]) -> void :
	var ids: = PackedInt32Array()
	var feet: Array[Rect2] = []
	for k: Dictionary in cleared:
		feet.append(k.rect)
		if int(k.id) >= 0:
			ids.append(int(k.id))
	if feet.is_empty():
		return
	if game.has_method("_renav"):
		for patch: Rect2 in _patches(feet):
			game._renav(patch)
	if game.has_method("_after_geometry_change"):
		game._after_geometry_change(ids, [])







func _owe_regrade(cleared: Array[Dictionary], owe: RaiseOwed) -> void :
	var ids: = PackedInt32Array()
	var feet: Array[Rect2] = []
	for k: Dictionary in cleared:
		feet.append(k.rect)
		if int(k.id) >= 0:
			ids.append(int(k.id))
	if feet.is_empty():
		return
	if game.has_method("_renav_near"):
		for patch: Rect2 in _patches(feet):
			owe.owe(&"owe_regrade", Callable(game, "_renav_near").bind(patch))
	if game.has_method("_after_geometry_change"):
		owe.owe(&"owe_regrade_cover", 
			Callable(game, "_after_geometry_change").bind(ids, []))





const PATCH_JOIN: = 4.0


static var grade_patches: = true



static func _patches(feet: Array[Rect2]) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for f: Rect2 in feet:
		var m: = f
		var i: = 0
		while i < out.size():
			if out[i].grow(PATCH_JOIN).intersects(m):
				m = m.merge(out[i])
				out.remove_at(i)
				i = 0
			else:
				i += 1
		out.append(m)
	return out








func _publish_roads(roads: Array, owe: RaiseOwed = null) -> void :


	if river != null:
		roads = _painted(roads)

	roads = HillSites.off_rock(roads)
	if roads.is_empty() or game.arena == null:
		return
	if game.arena.plan != null:
		game.arena.plan.roads.append_array(roads)
	if game.arena.field != null and owe != null:
		game.arena.field.append_owed(roads)
	elif game.arena.field != null:



		game.arena.field.append(roads)
		game.arena.field.apply_to(game.arena.ground_material())




func _pay_road() -> bool:
	if game == null or game.arena == null or game.arena.field == null:
		return true
	var field: RoadField = game.arena.field
	if field.raster_owed() and not field.pay_raster(RaiseOwed.until_us):
		return false
	field.apply_to(game.arena.ground_material())
	return true






func off_road(p: Vector3, pad: = ROAD_CLEAR) -> bool:
	if game.arena == null or game.arena.plan == null:
		return true
	return game.arena.plan.off_road(Vector2(p.x, p.z), pad)





func off_supply_road(p: Vector3, pad: = ROAD_CLEAR) -> bool:
	if game.arena == null or game.arena.plan == null:
		return true
	return game.arena.plan.off_road(Vector2(p.x, p.z), pad, _base_roads)




func rect_clear_of_supply_roads(rect: Rect2, pad: float) -> bool:
	if game.arena == null or game.arena.plan == null:
		return true
	return game.arena.plan.rect_clear_of_roads(rect, pad, _base_roads)



static func road_words() -> String:
	return "ON THE SUPPLY ROAD"




















func haul_path(f: Fob) -> PackedVector3Array:
	var out: = PackedVector3Array()
	if not is_instance_valid(f) or f.team >= gates.size():
		return out


	var seen: = {}
	var walk: Fob = f
	while walk != null and is_instance_valid(walk):
		var wid: = walk.get_instance_id()
		if seen.has(wid):
			break
		seen[wid] = true
		var link: Dictionary = links.get(wid, {})
		var roads: Array = link.get("roads", [])
		if roads.is_empty():
			return PackedVector3Array()

		if river != null and _wet_cut(link):
			return PackedVector3Array()
		_append_road_points(out, roads)
		var next = link.get("to", null)
		if next == null or not is_instance_valid(next):
			break
		walk = next


	if out.size() < 2:
		return PackedVector3Array()
	out.reverse()
	return out



func _haul_home(f: Fob) -> PackedVector3Array:
	var out: = haul_path(f)
	out.reverse()
	return out




func _append_road_points(into: PackedVector3Array, roads: Array) -> void :
	for i in roads.size():
		var r = roads[i]
		if into.is_empty() and i == 0:
			into.append(Vector3(r.a.x, 0.0, r.a.y))
		elif i == 0:



			var last: Vector3 = into[into.size() - 1]
			if last.distance_to(Vector3(r.a.x, 0.0, r.a.y)) > 1.0:
				into.append(Vector3(r.a.x, 0.0, r.a.y))
		into.append(Vector3(r.b.x, 0.0, r.b.y))





















func min_spacing() -> float:
	var s: = spacing_raw()
	if ai_spacing_cap:
		var c = game.get("campaign")
		if c == null or not is_instance_valid(c):
			return minf(s, AI_SPACING_MAX)
	return s




func spacing_raw() -> float:
	return maxf(game.arena.town_half * cfg.rts_spacing, 12.0)













static var ai_spacing_cap: bool = not UserArgs.args.has("--oldaispacing")
const AI_SPACING_MAX: = 230.0









const ENEMY_CLOSE: = 100.0
static var fob_close_on: = not UserArgs.args.has("--oldfobapart")


func enemy_spacing() -> float:
	return minf(min_spacing(), ENEMY_CLOSE) if fob_close_on else min_spacing()





const OWN_BASE_GAP: = 6.0




static func own_depot_clear() -> float:
	return Fob.PAD + OWN_BASE_GAP

























func own_spacing() -> float:
	return minf(min_spacing(), Facility.NEAR_BASE * 2.0 * SkirmishBalance.fob_apart_k())




func start_lane() -> float:
	return minf(min_spacing(), Facility.NEAR_BASE * 2.0)


























func placement_error(at: Vector3, team: int, own_rule: = false, 
		ignore_cap: = false) -> String:
	if game.arena == null:
		return "no map"
	var half: float = game.arena.half



	var main_k: = HescoFob.main_now() or hq_due_now(team)
	var fh: = Fob.foot_half(main_k)
	var door_z: = Fob.door_off(main_k)
	if absf(at.x) + fh + 4.4 > half or at.z - fh - 4.4 < - half or at.z + door_z + 3.0 > half:
		return "OFF MAP"

	var house_site = FobHouse.site_of(game, at)
	if house_site != null:
		return FobHouse.placement_error(self, house_site, team, own_rule, ignore_cap)

	if not ignore_cap and at_base_cap(team):
		return cap_words(team)

	if zone_check.is_valid() and campaign_rules():
		var zone_why: String = zone_check.call(team, at)
		if zone_why != "":
			return zone_why


	var point_why: = CapturePoints.ground_error(game, at, fh)
	if point_why != "":
		return point_why



	if river != null:
		var wn: WaterNet = game.arena.water
		var foot_w: = Rect2(Vector2(at.x, at.z) - Vector2.ONE * fh, Vector2.ONE * fh * 2.0)
		if not wn.rect_dry(foot_w, 0.0):
			return "IN THE RIVER"
		var apron: = _apron_at(at, team)
		if not wn.rect_dry(foot_w, WaterNet.HULL_KEEP)\
		or wn.edge_at(Vector2(apron.x, apron.z)) < RiverRoads.KEEP:
			return "ON THE RIVERBANK"


	if Terraces.on:
		var rock_why: = rock_error(at, base_ground(at, team))
		if rock_why == "":
			rock_why = _road_up_error(at, team)
		if rock_why != "":
			return rock_why
	var spaced: = own_rule and rule_on("--nofobspacing")
	if spaced:
		var own: = own_spacing()
		for f in fobs:
			if is_instance_valid(f) and f.team == team and f.hp > 0.0\
			and at.distance_to(f.global_position) < own:
				return "TOO NEAR OUR BASE" if f.built else "TOO NEAR OUR BASE SITE"
	var footprint: = Rect2(Vector2(at.x, at.z) - Vector2.ONE * fh, Vector2.ONE * fh * 2.0)
	var entrance: = Vector2(at.x, at.z + door_z)

	var shut_south: = false
	for building in game.arena.buildings:
		if building.fallen:
			continue
		if building.rect.grow(1.0).intersects(footprint):
			return "ON A BUILDING"
		if building.rect.grow(HOUSE_CLEAR).has_point(entrance):
			if not FOB_DOORS.on:
				return "ENTRANCE BLOCKED"
			shut_south = true
	for fac: Facility in facilities:
		if not is_instance_valid(fac):
			continue
		var occupied: Rect2 = fac.footprint_rect()
		if occupied.grow(1.0).intersects(footprint):
			return "ON A FACILITY"
		if occupied.grow(BASE_CLEAR).has_point(entrance):
			if not FOB_DOORS.on:
				return "ENTRANCE BLOCKED"
			shut_south = true
	for gate: Vector3 in gates:
		if gate != Vector3.INF and footprint.grow(GRADE_W * 0.5).has_point(Vector2(gate.x, gate.z)):
			return "BLOCKS THE DEPOT"




	if trench_rule_on and _on_trench(footprint):
		return "ON A TRENCH"
	if not off_supply_road(at, ROAD_CLEAR + Fob.pad_for(main_k) * 0.5):
		return road_words()
	var spacing: = min_spacing()
	for f in fobs:
		if not is_instance_valid(f):
			continue
		var d: = at.distance_to(f.global_position)
		if f.road_rect().grow(GRADE_W * 0.5).has_point(entrance):
			if not FOB_DOORS.on:
				return "ENTRANCE BLOCKED"
			shut_south = true
		if spaced and f.team == team:
			continue
		if own_rule and f.team == team:
			if f.traffic_rect().grow(OWN_BASE_GAP).intersects(footprint):
				return "TOO NEAR OUR BASE"


			var door: = f.door()
			if footprint.grow(GRADE_W * 0.5).has_point(door):
				return "ENTRANCE BLOCKED"
			continue
		if d < (spacing if f.team == team else enemy_spacing()):



			if f.team != team and not f.built:
				if f.traffic_rect().grow(OWN_BASE_GAP).intersects(footprint):
					return "ON AN ENEMY BASE SITE"
				continue
			return "TOO NEAR %s BASE%s" % ["OUR" if f.team == team else "AN ENEMY", 
				"" if f.built else " SITE"]
	if shut_south and not FOB_DOORS.any_open_at(self, at, main_k):
		return "ENTRANCE BLOCKED"











	if _has_base(team) and team < gates.size() and gates[team] != Vector3.INF:
		var depot: = spacing
		if own_rule:
			depot = own_spacing() if spaced else own_depot_clear()
		if at.distance_to(gates[team]) < depot:
			return "TOO NEAR THE DEPOT"
	if game.arena.plan != null:
		var pf: = Fob.pad_for(main_k)
		var rect: = Rect2(at.x - pf * 0.5, at.z - pf * 0.5, pf, pf)
		if not rect_clear_of_supply_roads(rect, 2.0):
			return road_words()
	return ""



static var trench_rule_on: bool = not UserArgs.args.has("--oldfobtrench")







func _on_trench(rect: Rect2) -> bool:
	var t = game.get("trench") if game != null else null
	if t == null or not is_instance_valid(t):
		return false
	if not (t.cells as Dictionary).is_empty():
		var a: Vector2i = t.cell_of(Vector3(rect.position.x, 0.0, rect.position.y))
		var b: Vector2i = t.cell_of(Vector3(rect.end.x, 0.0, rect.end.y))
		for x in range(mini(a.x, b.x), maxi(a.x, b.x) + 1):
			for y in range(mini(a.y, b.y), maxi(a.y, b.y) + 1):
				if (t.cells as Dictionary).has(Vector2i(x, y)):
					return true
	var runs = t.get("runs")
	if run_rule_on and runs != null and is_instance_valid(runs):
		var c: = rect.get_center()
		if float(runs.tile_d(Vector3(c.x, 0.0, c.y), rect.size.length() * 0.5 + RUN_STEP)) < INF:
			var z: = rect.position.y
			while z <= rect.end.y + 0.01:
				var x: = rect.position.x
				while x <= rect.end.x + 0.01:
					if float(runs.sdf(x, z)) < RUN_STEP * 0.75:
						return true
					x += RUN_STEP
				z += RUN_STEP
	return false



static var run_rule_on: bool = not UserArgs.args.has("--oldrunground")
const RUN_STEP: = 2.5









static var rock_rule_on: = not UserArgs.args.has("--oldfobrock")


static func rock_error(at: Vector3, ground: Rect2) -> String:
	if not Terraces.on or not rock_rule_on or Terraces.cur == null:
		return ""
	var ts: TerraceSet = Terraces.cur
	var t: = ts.terrace_at(Vector2(at.x, at.z))
	if t == null:
		return "AGAINST THE CLIFF" if Terraces.rect_on_rock(ground, 0.5) else ""
	if not ts.reachable(t):
		return "NO ROAD UP THIS HILL"
	var nx: = maxi(2, int(ceil(ground.size.x / 3.0)) + 1)
	var ny: = maxi(2, int(ceil(ground.size.y / 3.0)) + 1)
	for j in ny:
		for i in nx:
			var p: = ground.position + Vector2(ground.size.x * float(i) / float(nx - 1), 
				ground.size.y * float(j) / float(ny - 1))

			if ts.byte_at(p) & TerraceSet.B_LEVEL != t.level or not ts.top_roomy(p):
				return "TOO NEAR THE CLIFF EDGE"

			for ri: int in t.ramps:
				if RiverRoads.road_lane(ts.ramps[ri], p):
					return "BLOCKS THE WAY UP"
	for st: HillSites.Site in ts.sites:
		if st.terrace == t.id and st.rect().grow(2.0).intersects(ground):
			return "ON THE RUINS"
	return ""





func _forget_tops() -> void :
	if river != null:
		river.forget_tops()
	if rock_roads != null:
		rock_roads.forget_tops()


func _road_up_error(at: Vector3, team: int) -> String:
	if not Terraces.on or not rock_rule_on or Terraces.cur == null:
		return ""
	var t: = Terraces.cur.terrace_at(Vector2(at.x, at.z))
	if t == null:
		return ""
	var rr: RiverRoads = river if river != null else rock_roads
	if rr == null:
		return ""
	var ap: = _apron_at(at, team)
	return "" if rr.top_reaches(t, Vector2(ap.x, ap.z), _obstacles) else "NO ROAD UP HERE"




static func ground_y(at: Vector3) -> float:
	if not Terraces.on or not rock_rule_on or Terraces.cur == null:
		return 0.0
	var t: = Terraces.cur.terrace_at(Vector2(at.x, at.z))
	return t.top_y() if t != null else 0.0




func base_ground(at: Vector3, team: int) -> Rect2:
	var r: = Rect2(Vector2(at.x, at.z) - Vector2.ONE * 8.8, Vector2.ONE * 17.6)
	var ap: = _apron_at(at, team)
	return r.merge(Rect2(Vector2(ap.x, ap.z) - Vector2.ONE * 6.0, Vector2.ONE * 12.0))




func _has_base(team: int) -> bool:
	for f in fobs:
		if is_instance_valid(f) and f.team == team and f.hp > 0.0:
			return true
	return false


func can_place(at: Vector3, team: int, own_rule: = false) -> bool:
	return placement_error(at, team, own_rule) == ""









const BASE_CAP_HALF: = [280.0, 360.0]






func base_cap() -> int:
	if not rule_on("--nofobcap"):
		return 1 << 20

	var zl: = _zone_limit()
	if zl > 0:
		return zl + 1
	var s: = RtsSettings.i()
	var half: float = game.arena.half if game != null and game.arena != null else 0.0
	if half <= float(BASE_CAP_HALF[0]):
		return s.base_cap_standard
	if half <= float(BASE_CAP_HALF[1]):
		return s.base_cap_large
	return s.base_cap_huge



func _zone_limit() -> int:
	if not zone_limit.is_valid() or not campaign_rules():
		return 0
	return int(zone_limit.call())



func at_base_cap(team: int) -> bool:
	return bases_counted(team) >= base_cap()



func cap_words(team: int) -> String:
	return "BASE LIMIT %d OF %d" % [bases_counted(team), base_cap()]







static var bases_apart_on: bool = not UserArgs.args.has("--oldfobcount")






static var ai_seat_bases_on: bool = not UserArgs.args.has("--oldaiseatbases")


func bases_counted(team: int) -> int:

	if ai_seat_bases_on and bases_apart_on and split(team) and _side_owns(team) and _zone_limit() <= 0:
		return int(floor(float(fobs_owned(team)) / float(maxi(forces_of(team), 1))))

	if not bases_apart_on or not split(team) or _side_owns(team) or _zone_limit() > 0:
		return fobs_owned(team)
	var me: = force_of(team)
	var n: = 0
	for f in fobs:
		if is_instance_valid(f) and f.team == team and f.hp > 0.0 and f.force == me:
			n += 1
	return n





const STAKE_R: = 46.0





func men_near(at: Vector3, team: int, r: = STAKE_R) -> bool:
	return nearest_man(at, team, r) <= r





func nearest_man(at: Vector3, team: int, enough: = 0.0) -> float:
	var men = game.get("soldiers") if game != null else null
	if men == null:
		return INF
	var best: = INF
	for s in men:
		if not can_stake(s, team):
			continue
		var p: Vector3 = s.global_position
		var dx: = p.x - at.x
		var dz: = p.z - at.z
		best = minf(best, dx * dx + dz * dz)
		if best <= enough * enough:
			break
	if best > enough * enough:
		for v in digger_stakes(team):
			var q: Vector3 = v.global_position
			best = minf(best, (q.x - at.x) * (q.x - at.x) + (q.z - at.z) * (q.z - at.z))
	return sqrt(best) if best < INF else INF






static var digger_stakes_on: bool = not UserArgs.args.has("--olddiggerstake")



func digger_stakes(team: int) -> Array:
	var out: Array = []
	if not digger_stakes_on or game == null:
		return out
	var hulls = game.get("vehicles")
	if hulls == null:
		return out
	for v in hulls:
		if is_instance_valid(v) and not v.dead and int(v.team) == team and int(v.kind) == Vehicle.Kind.EXCAVATOR\
		and v.pit == null:
			out.append(v)
	return out





static func can_stake(s, team: int) -> bool:
	return s.team == team and not (s.dead or s.downed or s.surrendered or s.below
		or s.stowed())





func stakers(team: int) -> PackedVector2Array:
	var out: = PackedVector2Array()
	var men = game.get("soldiers") if game != null else null
	if men == null:
		return out
	for s in men:
		if can_stake(s, team):
			out.append(Vector2(s.global_position.x, s.global_position.z))

	for v in digger_stakes(team):
		out.append(Vector2(v.global_position.x, v.global_position.z))
	return out






func stake_error(at: Vector3, team: int) -> String:
	if men_near(at, team):
		return ""
	return "NO MEN NEAR"



func area_value(at: Vector3) -> float:
	if game.arena == null or game.arena.flags.is_empty():
		return 1.0
	var best: = INF
	for f in game.arena.flags:
		best = minf(best, at.distance_to(f))
	return lerpf(VALUE_NEAR, VALUE_FAR, clampf(best / VALUE_RANGE, 0.0, 1.0))



const AI_SUPPLY: = preload("res://scripts/logistics/ai_supply.gd")




func delivery_base(f: Fob) -> float:


	return delivery_game(f) * AI_SUPPLY.k(game, f.team)



func delivery_game(f: Fob) -> float:
	return RtsSettings.i().truck_load * area_value(f.global_position) * haul_k(f) * SkirmishBalance.supply_k()







const HAUL_NEAR: = 250.0
const HAUL_FAR: = 650.0
const HAUL_MAX: = 1.5
static var old_haul: = UserArgs.args.has("--oldhaul")









const HAUL_TOP: = 3.5
const HAUL_TOP_AT: = 1450.0
static var far_haul_on: = not UserArgs.args.has("--oldfarhaul")

var _haul_len: = {}
const HAUL_STALE_MS: = 2000



func haul_length(f: Fob) -> float:
	if f == null or not is_instance_valid(f):
		return 0.0
	var id: = f.get_instance_id()
	var now: = SimClock.ms()
	var c: Array = _haul_len.get(id, [])
	if c.size() == 2 and now - int(c[1]) < HAUL_STALE_MS:
		return float(c[0])
	var path: = haul_path(f)
	var L: = 0.0
	for i in range(1, path.size()):
		L += path[i - 1].distance_to(path[i])
	_haul_len[id] = [L, now]
	return L



static func haul_k_at(metres: float) -> float:
	if old_haul:
		return 1.0

	if far_haul_on and metres > HAUL_FAR and SkirmishBalance.list_on():
		return lerpf(HAUL_MAX, HAUL_TOP, clampf((metres - HAUL_FAR) / (HAUL_TOP_AT - HAUL_FAR), 0.0, 1.0))
	return haul_near_k_at(metres)



static func haul_near_k_at(metres: float) -> float:
	return lerpf(1.0, HAUL_MAX, clampf((metres - HAUL_NEAR) / (HAUL_FAR - HAUL_NEAR), 0.0, 1.0))



func haul_k(f: Fob) -> float:
	return 1.0 if old_haul else haul_k_at(haul_length(f))











const HAUL_PACE: = 0.85
const HAUL_WIGGLE: = 1.15






static var ghost_guess: = not UserArgs.args.has("--oldghostworth")


func rate_at(at: Vector3, team: int, guess: = false) -> Dictionary:
	var out: = {"per_min": 0.0, "load": 0.0, "haul": 0.0, "lorries": 1 + extra_lorries()}
	if team < 0 or team >= gates.size():
		return out
	var parent: = _nearest_live(at, team, null, guess)
	var L: = 0.0
	if parent != null:
		L = haul_length(parent) + at.distance_to(parent.global_position) * HAUL_WIGGLE
	elif gates[team] != Vector3.INF:
		L = at.distance_to(gates[team]) * HAUL_WIGGLE
	var cargo: = roundf(RtsSettings.i().truck_load * area_value(at) * haul_k_at(L) * SkirmishBalance.supply_k())
	var load: = cargo + roundf(cargo * (town_mul(team) - 1.0))
	var v: = maxf(float(Vehicle.BASE_TOP_SPEED[Vehicle.Kind.TRUCK]) * HAUL_PACE, 0.5)
	var leg: = L / v
	var cycle: = maxf(RtsSettings.i().delivery_interval, leg) + leg + UNLOAD_TIME
	out["load"] = load
	out["haul"] = L
	out["per_min"] = load * 60.0 / maxf(cycle, 1.0)
	return out








func delivery_value(f: Fob) -> float:
	var cargo: = delivery_load(f)
	return cargo + roundf(cargo * (town_mul(f.team) - 1.0))



func delivery_load(f: Fob) -> float:
	return roundf(delivery_base(f))





static func ammo_load() -> float:
	return RtsSettings.i().truck_ammo_load if rule_on("--oldfobammo") else 7.0












static var ammo_haul_on: = not UserArgs.args.has("--oldammohaul")




static func run_secs(metres: float) -> float:
	var v: = maxf(float(Vehicle.BASE_TOP_SPEED[Vehicle.Kind.TRUCK]) * HAUL_PACE, 0.5)
	var leg: = maxf(metres, 0.0) / v
	return maxf(RtsSettings.i().delivery_interval, leg) + leg + UNLOAD_TIME



static func ammo_haul_k_at(metres: float) -> float:
	if not ammo_haul_on or metres <= HAUL_NEAR:
		return 1.0
	return run_secs(metres) / run_secs(HAUL_NEAR) * haul_near_k_at(metres)



func ammo_for(f: Fob) -> float:
	return ammo_load() * ammo_haul_k_at(haul_length(f))








const FOB_COST: = 175.0


static func fob_cost() -> float:
	return RtsSettings.i().fob_cost









const FOB_PRICE_STEP: = 0.2



func fob_price_at(team: int, at: Vector3) -> float:
	var hs = FobHouse.site_of(game, at)
	return FobHouse.price_for(hs, fob_price(team)) if hs != null else fob_price(team)


func fob_price(team: int) -> float:
	var base: = fob_cost()
	if not rule_on("--nofobprice"):
		return base
	return roundf(base * (1.0 + maxf(RtsSettings.i().fob_price_step, 0.0)
		* float(bases_counted(team))))



func fobs_owned(team: int) -> int:
	var n: = 0
	for f in fobs:
		if is_instance_valid(f) and f.team == team and f.hp > 0.0:
			n += 1
	return n




func build_facility(at: Vector3, team: int, kind: int) -> Facility:

	if NetWorks.outer(game):
		return NetWorks.root(game, build_facility.bind(at, team, kind), 
			[NetWorks.Ev.FAC, at, team, kind]) as Facility
	if Facility.placement_error(game, at, team, kind) != "":
		return null
	var cost: float = Facility.cost(kind)
	if balance(team) < cost:
		return null


	var owner: = force_of(team) if not _side_owns(team) else -1
	spend(team, cost)
	bought.emit(team, "shed", kind, -1, cost)
	var f: = Facility.new()
	f.name = "%s%d" % [Facility.KIND_NAME[kind], facilities.size()]
	f.force = owner
	add_child(f)



	f.host = Facility.host_for(game, at, team, Facility.NEAR_BASE, ally_force(team))
	f.setup(game, self, team, kind, at)
	f.produced.connect(_on_produced)
	facilities.append(f)
	_forget_tops()
	return f


func on_facility_lost(f: Facility) -> void :
	if NetWorks.outer(game):
		NetWorks.root(game, on_facility_lost.bind(f), [NetWorks.Ev.LOST, f, false])
		return
	f.release()
	facilities.erase(f)
	_forget_tops()
	f.queue_free()





func _on_produced(who: Node, kind: int, unit: int) -> void :



	var was_f: = ordering_force
	var lf = who.get("last_force")
	if lf != null and int(lf) >= 0:
		ordering_force = int(lf)
	_produce(who, kind, unit)
	ordering_force = was_f


func _produce(who: Node, kind: int, unit: int) -> void :
	if game == null:
		return


	var at: Vector3 = who.spawn_point()
	var made: Object = null
	match kind:
		Facility.Kind.BARRACKS:


			if SQUAD_CARDS.is_unit(unit):
				if game.has_method("spawn_squad_card"):
					var squad_out = game.spawn_squad_card(who.team, at, SQUAD_CARDS.tool_of_unit(unit), 
						who.rally if who is Facility else Vector3.INF)


					if squad_out == null:
						SQUAD_CARDS.came_empty(self, who, unit)
				return
			if game.has_method("spawn_rts_infantry"):
				made = game.spawn_rts_infantry(who.team, at, unit)
		Facility.Kind.FACTORY:


			if unit == MECH_UNIT:
				var crew: = int(VehicleCrew.MEN_OF[Vehicle.Kind.BMP])
				var paid: Vector2 = who.get("last_paid") if who.get("last_paid") != null\
				else Vector2(-1.0, -1.0)
				var n: = MECH_SQUAD.SIZE
				if manpower_enabled() and paid.y >= 0.0:
					n = clampi(int(paid.y) - crew, 1, MECH_SQUAD.SIZE)
				made = MECH_SQUAD.spawn(game, who.team, at, who, n)
				if made is Vehicle and manpower_enabled():
					(made as Vehicle).men_paid = crew
			elif game.has_method("spawn_rts_vehicle"):
				made = game.spawn_rts_vehicle(who.team, at, unit, who)

			if made is Vehicle and manpower_enabled() and unit != MECH_UNIT:
				(made as Vehicle).men_paid = men_for(kind, unit)
		Facility.Kind.HELIPAD:



			if unit == AIRSTRIKE_UNIT:
				stock_strike(who.team)
				if game.has_method("on_sound"):
					game.on_sound(null, at, Game.Sfx.RADIO, false)
				return


			if unit == NUKE_UNIT:
				stock_nuke(who.team)
				if game.has_method("on_sound"):
					game.on_sound(null, at, Game.Sfx.RADIO, false)
				return







			if game.has_method("spawn_helicopter"):
				game.spawn_helicopter(who.team, at, Vector3.INF, 
					-1 if unit == Vehicle.Kind.HIND else unit)
		Facility.Kind.SILO:


			if unit == NUKE_UNIT and who.get("silo") != null:
				who.silo.arm()
				if game.has_method("on_sound"):
					game.on_sound(null, at, Game.Sfx.RADIO, false)
			return
		Facility.Kind.MEDIC_TENT:



			if game.has_method("spawn_medevac"):
				game.spawn_medevac(who, at)

	if made != null and who.rally != Vector3.INF and game.has_method("send_to_rally"):
		game.send_to_rally(made, who, unit)
























const AIRSTRIKE_UNIT: = 200
var strikes: = {}


func strikes_ready(team: int) -> int:
	return int(strikes.get(team, 0))


func stock_strike(team: int, n: = 1) -> void :
	strikes[team] = int(strikes.get(team, 0)) + n



func take_strike(team: int) -> bool:
	if int(strikes.get(team, 0)) <= 0:
		return false
	strikes[team] = int(strikes[team]) - 1
	return true










const NUKE_UNIT: = 201




const MECH_UNIT: = 210
const MECH_SQUAD: = preload("res://scripts/ai/mech_squad.gd")



const SQUAD_CARDS: = preload("res://scripts/logistics/squad_cards.gd")
var nukes: = {}


const NUKE_SILO: = preload("res://scripts/logistics/nuke_silo.gd")


func nukes_ready(team: int) -> int:
	return int(nukes.get(team, 0))


func stock_nuke(team: int, n: = 1) -> void :
	nukes[team] = int(nukes.get(team, 0)) + n


func take_nuke(team: int) -> bool:
	if int(nukes.get(team, 0)) <= 0:
		return false
	nukes[team] = int(nukes[team]) - 1
	return true





func nuke_pending(team: int) -> bool:
	if nukes_ready(team) > 0:
		return true
	if NUKE_SILO.busy(team):
		return true
	for f in facilities:
		if not is_instance_valid(f) or f.team != team or f.kind != Facility.Kind.HELIPAD:
			continue
		for u in (f.queue as Array):
			if int(u) == NUKE_UNIT:
				return true
	return false






const SCUD_MAX: = 1
static var scud_cap_on: bool = not UserArgs.args.has("--noscudcap")

static var flat_prices_on: bool = not UserArgs.args.has("--oldflatprices")


func scud_over_cap(team: int) -> bool:
	if not scud_cap_on:
		return false
	var n: = maxi(pending_calls_of(team, Vehicle.Kind.SCUD), 0)
	for v in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and v.kind == Vehicle.Kind.SCUD:
			n += 1
	for f in facilities:
		if is_instance_valid(f) and f.team == team and f.kind == Facility.Kind.FACTORY:
			n += (f.queue as Array).count(Vehicle.Kind.SCUD)
	return n >= SCUD_MAX






func hinds_over_pads(team: int, force: = -1) -> bool:
	var pads: = 0
	var hinds: = 0

	var mine: = ally_force(team, force)
	for f in facilities:
		if not is_instance_valid(f) or f.team != team or f.kind != Facility.Kind.HELIPAD:
			continue
		if not counts_for(int(f.force), mine):
			continue
		if f.built and f.hp > 0.0:
			pads += 1


		for u in (f.queue as Array):
			if aircraft_unit(int(u)):
				hinds += 1

	for v in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team\
		and v.kind >= 0 and v.kind < Vehicle.ROLE.size()\
		and Vehicle.ROLE[v.kind] == Vehicle.Kind.HIND and counts_for(int(v.force), mine):
			hinds += 1
	return hinds >= pads




static func aircraft_unit(u: int) -> bool:
	return u >= 0 and u < Vehicle.ROLE.size() and Vehicle.ROLE[u] == Vehicle.Kind.HIND





func train_at(team: int, at: Facility, unit: int, cost: float) -> bool:
	if at == null or not is_instance_valid(at) or at.team != team or not at.built or at.hp <= 0.0:
		return false

	if own_shed_on and own_only_on:
		var buyer: = force_of(team)
		if buyer >= 0 and int(at.force) >= 0 and int(at.force) != buyer:
			return false
	if at.kind == Facility.Kind.MEDIC_TENT and at.medic_room() <= 0:
		return false
	if balance(team) < cost:
		return false

	if MenCap.on() and not MenCap.room(self, team, MenCap.soldiers_of(int(at.kind), unit), true):
		return false
	var m: = men_for(at.kind, unit)
	if not has_men(team, m):
		return false
	var pay: = _unit_payer(team, cost)
	if not spend(team, cost, pay.x):
		return false
	spend_men(team, m)
	at.order(unit, cost, m if manpower_enabled() else 0, pay.y)
	bought.emit(team, "unit", int(at.kind), unit, cost)
	return true


func train(team: int, kind: int, unit: int, cost: float, below: = false, want: Node = null) -> Node:


	if kind == Facility.Kind.BARRACKS and unit == SoldierClass.Kind.MEDIC\
	and MedicTent.medics_tent_only():
		return null


	if kind == Facility.Kind.HELIPAD and campaign_rules():
		return null


	if kind == Facility.Kind.HELIPAD and aircraft_unit(unit) and hinds_over_pads(team):
		return null

	if kind == Facility.Kind.FACTORY and unit == Vehicle.Kind.SCUD and scud_over_cap(team):
		return null
	if kind == Facility.Kind.HELIPAD and unit == AIRSTRIKE_UNIT and not tech_open(team):
		return null

	if kind == Facility.Kind.HELIPAD and unit == NUKE_UNIT\
	and ( not tech_open(team) or nuke_pending(team) or NukeStrike.any_live() or not NukeStrike.offered()):
		return null


	if kind == Facility.Kind.SILO and (unit != NUKE_UNIT or not tech_open(team)
			or nuke_pending(team) or not NukeStrike.offered()):
		return null


	var squad: bool = kind == Facility.Kind.BARRACKS and SQUAD_CARDS.is_unit(unit)











	var buyer: int = force_of(team) if own_shed_on else -1
	var at: Node = producer(team, kind, true, below and not squad, buyer, buyer >= 0 and own_only_on, want)
	if squad and not (at is Facility):
		return null
	if at == null or balance(team) < cost:
		return null


	if MenCap.on() and not MenCap.room(self, team, MenCap.soldiers_of(kind, unit), true):
		return null


	var m: = men_for(kind, unit)
	if not has_men(team, m):
		return null


	if kind == Facility.Kind.FACTORY and unit == MECH_UNIT and manpower_enabled():
		m = clampi(int(floor(men(team))), m, 
			int(VehicleCrew.MEN_OF[Vehicle.Kind.BMP]) + MECH_SQUAD.SIZE)


	var pay: = _unit_payer(team, cost)


	var mfo: = -1
	if split(team) and manpower_enabled() and m > 0:
		mfo = pay.y if pay.y >= 0 else pay.x
		if not has_men(team, m, mfo):
			if pay.x == SIDE and has_men(team, m, SIDE):
				mfo = SIDE
			else:
				return null
	if not spend(team, cost, pay.x):
		return null
	spend_men(team, m, mfo)


	at.order(unit, cost, m if manpower_enabled() else 0, pay.y)
	bought.emit(team, "unit", kind, unit, cost)
	return at


















func cancel_unit(team: int, t: int) -> Vector2:
	var none: = Vector2(-1.0, -1.0)
	if t < 0 or t >= CommandLayer.TOOL_TRAINER.size():
		return none
	if t == CommandLayer.Tool.AMMO_TRUCK:
		return _cancel_ammo_truck(team)

	if t == CommandLayer.Tool.EXCAVATOR:
		var dig_back: = DiggerBook.cancel(self, team)
		if dig_back.x >= 0.0:
			return dig_back
	var trainer: = int(CommandLayer.TOOL_TRAINER[t])
	var unit: = int(CommandLayer.TOOL_UNIT[t])
	if trainer < 0:
		return none
	if trainer == Facility.Kind.FACTORY and Faction.calls_in(Game.faction_of(team), unit):
		return _cancel_call(team, unit, t)
	var producers: Array = []
	for f in facilities:
		if is_instance_valid(f) and f.team == team and f.kind == trainer:
			producers.append(f)
	if trainer == Facility.Kind.BARRACKS:
		producers.append_array(quarters(team))
	var best: Node = null
	var best_i: = -1
	var best_p: = INF


	var mine: = force_of(team)
	for p in producers:
		var q: Array = p.queue
		var i: = _rfind_mine(p, unit, mine)
		if i < 0:
			continue
		if i > 0:

			if best_i <= 0 or i > best_i:
				best = p
				best_i = i
		elif best_i <= 0:


			var done: = float(p.progress())
			if best == null or done < best_p:
				best = p
				best_i = 0
				best_p = done
	if best == null:
		return none
	var paid: Vector2 = best.cancel_at(best_i)
	var back: = Vector2(paid.x if paid.x >= 0.0 else unit_price(team, t), 
		paid.y if paid.y >= 0.0 else float(men_for(trainer, unit)))
	var cf = best.get("cancel_force")
	credit(team, back.x, int(cf) if cf != null and int(cf) >= 0 else -1)
	credit_men(team, back.y)
	return back




static func _rfind_mine(p: Node, unit: int, mine: int) -> int:
	var q: Array = p.queue
	var qf = p.get("queue_force")
	for i in range(q.size() - 1, -1, -1):
		if int(q[i]) != unit:
			continue
		if mine < 0 or qf == null or i >= (qf as PackedInt32Array).size()\
		or int(qf[i]) < 0 or int(qf[i]) == mine:
			return i
	return -1




func _cancel_call(team: int, kind: int, t: int) -> Vector2:
	var q: Array = _calls.get(team, [])

	var mine: = ally_force(team)
	for i in range(q.size() - 1, -1, -1):
		if int(q[i].kind) != kind or not counts_for(int(q[i].get("force", -1)), mine):
			continue
		var e: Dictionary = q[i]
		q.remove_at(i)
		var r: = radar_of(team)
		if r != null and r.radar != null:
			r.radar.pending = q.size()
			r.radar.calls = maxi(int(r.radar.calls) - 1, 0)
		var back: = Vector2(float(e.get("paid", unit_price(team, t))), 
			float(e.get("men", men_for(Facility.Kind.FACTORY, kind))))
		credit(team, back.x, int(e.get("force", -1)))
		credit_men(team, back.y)
		return back
	return Vector2(-1.0, -1.0)



func _cancel_ammo_truck(team: int) -> Vector2:
	var best: Fob = null

	var mine: = ally_force(team)
	for f: Fob in fobs:
		if not is_instance_valid(f) or f.team != team or not f.training_ammo_truck():
			continue
		if not counts_for(int(_ammo_force.get(f.get_instance_id(), -1)), mine):
			continue
		if best == null or f.ammo_train_progress() < best.ammo_train_progress():
			best = f
	if best == null:
		return Vector2(-1.0, -1.0)
	best.ammo_train_t = -1.0
	var id: = best.get_instance_id()
	var paid: = float(_ammo_paid.get(id, RtsSettings.cost(CommandLayer.Tool.AMMO_TRUCK)))
	_ammo_paid.erase(id)
	credit(team, paid, int(_ammo_force.get(id, -1)))
	_ammo_force.erase(id)
	return Vector2(paid, 0.0)


















func producer(team: int, kind: int, need_room: = true, below: = false, prefer_force: = -1, 
		own_only: = false, want: Node = null) -> Node:
	var best: Node = null
	var best_d: = INF

	var own: Node = null
	var own_d: = INF
	for f: Facility in facilities:
		if not is_instance_valid(f) or f.team != team or f.kind != kind:
			continue

		if own_only and prefer_force >= 0 and int(f.force) >= 0 and int(f.force) != prefer_force:
			continue
		if not f.built or f.hp <= 0.0 or not f.supplied():
			continue
		if need_room and f.medic_room() <= 0:
			continue


		if kind == Facility.Kind.SILO and f.silo != null and int(f.silo.state) != 0:
			continue
		var d: float = f.global_position.length_squared()


		if share_book_on:
			d += float(f.queued()) * BOOK_W
			if want != null and f == want:
				d = -1.0


		if rally_pick_on and kind != Facility.Kind.MEDIC_TENT and f.rally != Vector3.INF and f.rally_seq > 0\
		and not (share_book_on and want != null and f == want):
			d = -1.0 + 1.0 / (2.0 + float(f.rally_seq))

		if kind == Facility.Kind.HELIPAD and free_pad_on and _pad_taken(f):
			d += 1000000000.0
		if d < best_d:
			best_d = d
			best = f
		if prefer_force >= 0 and int(f.force) == prefer_force and d < own_d:
			own_d = d
			own = f
	if own != null:
		best = own





	if kind == Facility.Kind.BARRACKS and (below or best == null):
		for q in quarters(team):
			if not q.supplied() or (need_room and q.has_method(&"room_below") and not q.room_below()):
				continue
			best = q
			break
	return best










static var free_pad_on: = not UserArgs.args.has("--oldpadpick")






static var share_book_on: = not UserArgs.args.has("--oldshedpick")






static var rally_pick_on: = not UserArgs.args.has("--oldrallypick")
const BOOK_W: = 10000000.0
const PAD_TAKEN_R: = 7.0


func _pad_taken(f: Facility) -> bool:
	if game == null:
		return false
	for v in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.heli != null and not v.heli.airborne()\
		and Vector2(v.global_position.x - f.global_position.x, v.global_position.z - f.global_position.z).length() < PAD_TAKEN_R:
			return true
	return false



static var own_shed_on: = not UserArgs.args.has("--oldownshed")

static var own_only_on: = not UserArgs.args.has("--oldshedfallback")




func shed_force(team: int, layer_force: int) -> int:
	if not own_shed_on or not own_only_on or layer_force < 0 or not split(team):
		return -1
	return mini(layer_force, forces_of(team) - 1)













static var allies_apart_on: = not UserArgs.args.has("--oldalliesshare")





func ally_force(team: int, force: = -1) -> int:
	if not allies_apart_on or force == SIDE or not split(team):
		return -1
	if game == null or not game.has_method(&"human_team") or not bool(game.human_team(team)):
		return -1
	return force_of(team, force)



func allies_apart(team: int) -> bool:
	return allies_apart_on and split(team) and game != null and game.has_method(&"human_team")\
	and bool(game.human_team(team))




static func counts_for(bf: int, mine: int) -> bool:
	return mine < 0 or bf < 0 or bf == mine



func own_base_error(team: int, f: Fob, force: = -1) -> String:
	if f == null or not is_instance_valid(f):
		return ""
	return "" if counts_for(int(f.force), ally_force(team, force)) else "NOT YOUR BASE"



func quarters(team: int) -> Array:
	var tn = game.get("tunnels") if game != null else null
	if tn == null or not is_instance_valid(tn):
		return []
	return tn.quarters_of(team)




func adopt_quarters(q: Node) -> void :
	if q != null and not q.produced.is_connected(_on_produced):
		q.produced.connect(_on_produced)







func researched(team: int, force: = -1) -> bool:








	var mine: = ally_force(team, force)
	for f in facilities:
		if is_instance_valid(f) and f.team == team\
		and f.kind == Facility.Kind.RESEARCH and f.built and not f.orphaned()\
		and counts_for(int(f.force), mine):
			return true
	return false







func tech_open(team: int, force: = -1) -> bool:


	if campaign_rules():
		return true
	if not Faction.builds(Game.faction_of(team), Facility.Kind.RESEARCH):
		return true
	return researched(team, force)






func radar_feed(team: int, force: = -1) -> bool:
	if researched(team, force):
		return true
	var r: = radar_of(team)
	return r != null and r.radar != null and r.radar.deployed()



func facility_count(team: int, kind: int, force: = -1) -> int:
	var n: = 0
	for f in facilities:
		if is_instance_valid(f) and f.team == team and f.kind == kind and f.built:

			if force >= 0 and int(f.force) >= 0 and int(f.force) != force:
				continue
			n += 1

	if kind == Facility.Kind.BARRACKS:
		n += quarters(team).size()
	return n







const PROD_DISCOUNT_MAX: = 0.2
const PROD_SPEED_MAX: = 2.0


static var prod_bonus_on: = not UserArgs.args.has("--noprodbonus")




var _prod_frame: = -1
var _prod_counts: = {}



func prod_sheds(team: int) -> Array:
	var frame: = Engine.get_process_frames()
	if frame != _prod_frame:
		_prod_frame = frame
		_prod_counts.clear()
	var have = _prod_counts.get(team)
	if have == null:
		have = [facility_count(team, Facility.Kind.BARRACKS), 
			facility_count(team, Facility.Kind.FACTORY)]
		_prod_counts[team] = have
	return have









func price_factor(team: int) -> float:
	if not prod_bonus_on:
		return 1.0
	var n: Array = prod_sheds(team)
	var off: = float(int(n[0]) + int(n[1])) * maxf(RtsSettings.i().prod_discount, 0.0)
	return 1.0 - minf(off, PROD_DISCOUNT_MAX)










func unit_price(team: int, tool: int) -> float:
	if tool == CommandLayer.Tool.FOB:
		return fob_price(team)
	var base: = RtsSettings.cost(tool)

	if tool < 0 or tool >= CommandLayer.TOOL_TRAINER.size()\
	or int(CommandLayer.TOOL_TRAINER[tool]) < 0 or tool == CommandLayer.Tool.TRUCK\
	or tool == CommandLayer.Tool.NUKE:
		return base


	if flat_prices_on and (tool == CommandLayer.Tool.SCUD or tool == CommandLayer.Tool.ATGM
			or tool == CommandLayer.Tool.SQ_ATGM):
		return base
	var k: = price_factor(team)


	if int(CommandLayer.TOOL_TRAINER[tool]) == Facility.Kind.BARRACKS\
	and tool != CommandLayer.Tool.ATGM:
		k *= Faction.infantry_price(Game.faction_of(team))
	return roundf(base * k)





func speed_factor(team: int, kind: int) -> float:
	if not prod_bonus_on:
		return 1.0
	var n: = 0
	match kind:
		Facility.Kind.BARRACKS:
			n = int(prod_sheds(team)[0])
		Facility.Kind.FACTORY:
			n = int(prod_sheds(team)[1])
		_:
			return 1.0
	return minf(1.0 + float(maxi(n - 1, 0)) * maxf(RtsSettings.i().prod_speed, 0.0), 
		PROD_SPEED_MAX)




func cycle_of(team: int, kind: int) -> float:
	var base: float = Facility.CYCLE[kind]
	if base <= 0.0:
		return base

	if kind == Facility.Kind.FACTORY:
		base *= SkirmishBalance.hull_build_k()
	base *= maxf(RtsSettings.i().train_time, 0.05)
	return base / speed_factor(team, kind)



func prod_note(team: int) -> String:
	var off: = roundi((1.0 - price_factor(team)) * 100.0)
	var fast: = maxf(speed_factor(team, Facility.Kind.BARRACKS), 
		speed_factor(team, Facility.Kind.FACTORY))
	if off <= 0 and fast <= 1.001:
		return ""
	var s: = "UNITS -%d%%" % off
	if fast > 1.001:
		s += "   BUILD x%s" % ("%.2f" % fast).rstrip("0").rstrip(".")
	return s



func build_fob(at: Vector3, team: int, own_rule: = false) -> Fob:

	if NetWorks.outer(game):
		return NetWorks.root(game, build_fob.bind(at, team, own_rule), 
			[NetWorks.Ev.FOB, at, team]) as Fob

	FobHouse.forget_at(game, at)
	if not can_place(at, team, own_rule):
		return null

	var house_site = FobHouse.site_of(game, at)
	var price: = fob_price(team)
	if house_site != null:
		price = FobHouse.price_for(house_site, price)
	if balance(team) < price:
		return null


	var owner: = force_of(team) if not _side_owns(team) else -1
	spend(team, price)
	bought.emit(team, "base", -1, -1, price)

	var f: = Fob.new()
	f.name = "FOB%d" % fobs.size()
	f.force = owner

	var camp_owner: = camp_who(team) if fob_owner_on else -1
	if camp_owner >= 0:
		f.set_meta(&"camp_owner", camp_owner)


	f.set_meta("paid", price)



	f.og = OgHq.raising or (OgHq.on and hq_due(team, owner))
	add_child(f)
































	var to_node: Fob = null if link_to_gate else _nearest_node(at, team, f)
	links[f.get_instance_id()] = {"to": to_node, "roads": []}
	fobs.append(f)


	if house_site != null:
		f.house_b = house_site
		at = Vector3(house_site.rect.get_center().x, 0.0, house_site.rect.get_center().y)
	_forget_tops()
	f.setup(game, self, team, at)
	return f













func dug_hosts() -> Array:
	var out: Array = []
	out.append_array(fobs)
	out.append_array(posts)
	return out






func build_post(at: Vector3, team: int) -> Fob:
	if NetWorks.outer(game):
		return NetWorks.root(game, build_post.bind(at, team), [NetWorks.Ev.FOB, at, team]) as Fob
	if post_error(at, team) != "":
		return null
	var price: float = RtsSettings.cost(CommandLayer.Tool.BUNKER_FORT)
	if balance(team) < price:
		return null
	spend(team, price)
	bought.emit(team, "bunker", -1, -1, price)
	var f: = Fob.new()
	f.name = "POST%d" % posts.size()
	f.post = true
	f.set_meta("paid", price)
	add_child(f)
	posts.append(f)
	f.setup(game, self, team, at)
	return f






func build_outpost(at: Vector3, team: int, front: Vector2, base: Fob = null, found = null) -> Fob:
	if NetWorks.outer(game):
		var made = NetWorks.root(game, build_outpost.bind(at, team, front, base), 
			[NetWorks.Ev.FOB, at, team]) as Fob

		if made != null and made.outpost != null and not Net.puppet():
			OutpostLink.lay(made.outpost, base, found)
		return made
	if outpost_error(at, team) != "":
		return null
	var price: float = RtsSettings.cost(CommandLayer.Tool.OUTPOST)
	if balance(team) < price:
		return null

	var ru: = Outpost.ruin_at(game, at, team)
	if ru != null and ru.centre.distance_to(at) <= Outpost.RUIN_SNAP:
		at = Vector3(ru.centre.x, 0.0, ru.centre.z)
		front = ru.plan.front
	spend(team, price)
	bought.emit(team, "outpost", -1, -1, price)
	var f: = Fob.new()
	f.name = "OUTPOST%d" % posts.size()
	f.post = true
	f.force = force_of(team) if not _side_owns(team) else -1
	f.facing = front.normalized() if front.length_squared() > 1e-06 else Vector2(0.0, 1.0)
	f.set_meta("paid", price)
	add_child(f)
	posts.append(f)
	f.setup(game, self, team, at)

	if (Net.role == Net.Role.OFF and not ReplayRec.solo) or NetWorks.of(game) == null:
		OutpostLink.lay(f.outpost, base, found)
	return f





func outpost_error(at: Vector3, team: int) -> String:
	if not Outpost.on:
		return "NOT HERE"
	if game == null or game.arena == null:
		return "no map"
	var half: float = game.arena.half
	var r: = OutpostPlan.PIT_MAX + 1.4

	var in_ruin: Outpost = Outpost.ruin_at(game, at, team)
	if in_ruin != null and in_ruin.centre.distance_to(at) > Outpost.RUIN_SNAP:
		in_ruin = null
	if absf(at.x) + r + 3.0 > half or absf(at.z) + r + 3.0 > half:
		return "OFF MAP"
	if ground_y(at) > 0.1:
		return "NOT ON HIGH GROUND"
	var foot: = Rect2(at.x - r, at.z - r, r * 2.0, r * 2.0)
	for building in game.arena.buildings:
		if building != null and not building.fallen and building.rect.grow(0.8).intersects(foot):
			return "ON A BUILDING"
	for fac: Facility in facilities:
		if is_instance_valid(fac) and fac.footprint_rect().grow(1.0).intersects(foot):
			return "ON A FACILITY"
	for f in dug_hosts():
		if is_instance_valid(f) and f.hp > 0.0 and f.traffic_rect().grow(1.0).intersects(foot):
			return "ON A BASE" if not f.post else ("ON AN OUTPOST" if f.outpost != null else "ON A BUNKER")
	for gate: Vector3 in gates:
		if gate != Vector3.INF and foot.grow(GRADE_W * 0.5).has_point(Vector2(gate.x, gate.z)):
			return "BLOCKS THE DEPOT"
	if river != null and not (game.arena.water as WaterNet).rect_dry(foot, 0.0):
		return "IN THE RIVER"
	if game.trench != null and in_ruin == null:

		for p: Vector2 in _ring_points(at, OutpostPlan.PIT_MAX - 0.6):
			var w: = Vector3(p.x, 0.0, p.y)
			if game.trench.runs != null and game.trench.runs.sdf(p.x, p.y) < 0.6:
				return "ON A TRENCH"
			if game.trench.blocked_at(w, 0.6):
				return road_words() if not off_supply_road(w, 1.0) else "NO ROOM HERE"


		if OutpostLink.pit_blocked(game, at):
			return "NO ROOM HERE"
	if trench_rule_on and in_ruin == null and _on_trench(foot):
		return "ON A TRENCH"
	if not off_supply_road(at, ROAD_CLEAR + r * 0.75):
		return road_words()
	for f in fobs:
		if is_instance_valid(f) and f.team != team and f.hp > 0.0 and f.global_position.distance_to(at) < OutpostLink.ENEMY_M:
			return "TOO CLOSE TO AN ENEMY BASE"
	for f in posts:
		if not is_instance_valid(f) or f.outpost == null or f.hp <= 0.0:
			continue
		var gap: = f.global_position.distance_to(at)
		if f.team != team and gap < OutpostLink.ENEMY_M:
			return "TOO CLOSE TO AN ENEMY OUTPOST"
		if f.team == team and gap < OutpostLink.POST_MIN_M:
			return "TOO CLOSE TO YOUR OUTPOST  %d M, %d AT LEAST" % [roundi(gap), roundi(OutpostLink.POST_MIN_M)]
	return ""



static func _ring_points(at: Vector3, r: float) -> PackedVector2Array:
	var out: = PackedVector2Array([Vector2(at.x, at.z)])
	for k in 8:
		var d: = Vector2.from_angle(TAU * float(k) / 8.0)
		out.append(Vector2(at.x, at.z) + d * r * 0.5)
		out.append(Vector2(at.x, at.z) + d * r)
	return out





func post_error(at: Vector3, team: int) -> String:
	if game == null or game.arena == null:
		return "no map"
	var half: float = game.arena.half
	var r: = FobBunker.REACH + 0.4
	if absf(at.x) + r + 2.0 > half or absf(at.z) + r + 2.0 > half:
		return "OFF MAP"
	if ground_y(at) > 0.1:
		return "NOT ON HIGH GROUND"
	var foot: = Rect2(at.x - r, at.z - r, r * 2.0, r * 2.0)
	for building in game.arena.buildings:
		if building != null and not building.fallen and building.rect.grow(1.0).intersects(foot):
			return "ON A BUILDING"
	for fac: Facility in facilities:
		if is_instance_valid(fac) and fac.footprint_rect().grow(1.0).intersects(foot):
			return "ON A FACILITY"
	for f in dug_hosts():
		if is_instance_valid(f) and f.hp > 0.0 and f.traffic_rect().grow(2.0).intersects(foot):
			return "ON A BASE" if not f.post else "ON A BUNKER"
	for gate: Vector3 in gates:
		if gate != Vector3.INF and foot.grow(GRADE_W * 0.5).has_point(Vector2(gate.x, gate.z)):
			return "BLOCKS THE DEPOT"
	if river != null and not (game.arena.water as WaterNet).rect_dry(foot, 0.0):
		return "IN THE RIVER"
	if trench_rule_on and _on_trench(foot):
		return "ON A TRENCH"
	if not off_supply_road(at, ROAD_CLEAR + r):
		return road_words()
	return ""


func _nearest_node(at: Vector3, team: int, skip: Fob = null) -> Fob:



	if river != null or rock_roads != null:
		var by_road: = _nearest_by_road(at, team, skip, false)
		if bool(by_road[0]):
			return by_road[1]
	var best: Fob = null
	var best_d: = INF
	for f in fobs:
		if f == skip:
			continue
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0:
			continue
		var d: = at.distance_to(f.global_position)
		if d < best_d:
			best_d = d
			best = f
	if best == null:
		return null

	if team < gates.size() and gates[team] != Vector3.INF\
	and at.distance_to(gates[team]) < best_d:
		return null
	return best

















static var old_link: = UserArgs.args.has("--oldfoblink")
const SPUR_SAVES: = 90.0
const SPUR_SHARE: = 0.8

const SPUR_OFF_END: = 30.0

var spurs: = 0




func _haul_now(f) -> float:
	if typeof(f) == TYPE_NIL or not is_instance_valid(f):
		return 0.0
	var path: = haul_path(f as Fob)
	var L: = 0.0
	for i in range(1, path.size()):
		L += path[i - 1].distance_to(path[i])
	return L





func _spur_for(f: Fob, entrance: Vector3, parent) -> Dictionary:
	if old_link or river != null or rock_roads != null:
		return {}
	if typeof(parent) == TYPE_NIL or not is_instance_valid(parent):
		return {}
	var e2: = Vector2(entrance.x, entrance.z)
	var pd: Vector3 = (parent as Fob).delivery_point()
	var parent_haul: = _haul_now(parent)
	if parent_haul <= 0.0:
		return {}
	var was: = parent_haul + e2.distance_to(Vector2(pd.x, pd.z))

	var best: = {}
	var best_via: = INF
	var seen: = {}
	var walk: Object = parent
	while walk != null and is_instance_valid(walk) and not seen.has(walk.get_instance_id()):
		seen[walk.get_instance_id()] = true
		var lk: Dictionary = links.get(walk.get_instance_id(), {})
		var rs: Array = lk.get("roads", [])
		if rs.is_empty():
			break
		var up = lk.get("to", null)
		if typeof(up) != TYPE_NIL and not is_instance_valid(up):
			break
		var up_haul: = _haul_now(up)

		var after: = PackedFloat32Array()
		after.resize(rs.size())
		var run: = 0.0
		for k in range(rs.size() - 1, -1, -1):
			after[k] = run
			run += (rs[k].a as Vector2).distance_to(rs[k].b)
		var head: = 0.0
		for k in rs.size():
			var a2: Vector2 = rs[k].a
			var b2: Vector2 = rs[k].b
			var ab: = b2 - a2
			var len2: = ab.length_squared()
			var u: = clampf((e2 - a2).dot(ab) / len2, 0.0, 1.0) if len2 > 0.0001 else 0.0
			var q: = a2 + ab * u
			var along: = head + a2.distance_to(q)
			head += sqrt(len2)

			if along < SPUR_OFF_END:
				continue
			var via: = e2.distance_to(q) + q.distance_to(b2) + after[k] + up_haul
			if via < best_via:
				best_via = via
				best = {"q": q, "k": k, "roads": rs, "to": up if typeof(up) != TYPE_NIL else null, 
					"tail": q.distance_to(b2) + after[k] + up_haul}
		if typeof(up) == TYPE_NIL:
			break
		walk = up
	if best.is_empty() or best_via > was - SPUR_SAVES or best_via > was * SPUR_SHARE:
		return {}
	var q: Vector2 = best.q
	var sp: = _road_between(e2, q, ROAD_W)
	if sp.is_empty():
		return {}

	var via_laid: = _length_of(sp) + float(best.tail)
	if via_laid > was - SPUR_SAVES or via_laid > was * SPUR_SHARE:
		return {}
	var out: Array = sp.duplicate()
	var rs: Array = best.roads
	var k: int = best.k
	if q.distance_to(rs[k].b) > 1.0:
		out.append(TownPlan.Road.new(q, rs[k].b, ROAD_W, false, -1))
	for i in range(k + 1, rs.size()):
		out.append(TownPlan.Road.new(rs[i].a, rs[i].b, float(rs[i].width), false, -1))
	return {"roads": out, "fresh": sp, "to": best.to, "at": q, "via": via_laid, "was": was}





func _road_fallbacks(f: Fob, parent) -> Array:
	var out: Array = []
	for o in fobs:
		if not is_instance_valid(o) or o == f or (typeof(parent) != TYPE_NIL and o == parent):
			continue
		if o.team != f.team or not o.built or o.hp <= 0.0 or not is_live(o):
			continue
		out.append([o, (o as Fob).delivery_point()])
	if river != null or rock_roads != null:


		var apron: = f.delivery_point()
		for row: Array in out:
			row.append(_way(apron, row[1]))
		out = out.filter( func(row): return float(row[2]) < INF)
		out.sort_custom( func(a, b): return float(a[2]) < float(b[2]))
	else:
		out.sort_custom( func(a, b): return f.global_position.distance_to(a[1])\
		< f.global_position.distance_to(b[1]))
	if f.team < gates.size() and gates[f.team] != Vector3.INF:
		out.append([null, gates[f.team]])
	return out








func on_fob_built(f: Fob, owe: = false) -> void :
	_had_base[f.team] = true
	var mk: Variant = _main_key(f)
	if not _main_fob.has(mk):
		_main_fob[mk] = f



	elif hq_rebuild_on and not _main_alive(mk) and (f.og or not OgHq.on):
		_main_fob[mk] = f
	var id: = f.get_instance_id()
	var link: Dictionary = links.get(id, {"to": null, "roads": []})
	var to: Vector3 = gates[f.team]



	if typeof(link.to) != TYPE_NIL and not is_instance_valid(link.to):
		link.to = null
	if link.to != null:
		to = (link.to as Fob).delivery_point()




	if link.to == f:
		to = gates[f.team]
		link.to = null



	if rule_on("--nofobrelink") and link.to != null and not is_live(link.to):
		link.to = _nearest_live(f.global_position, f.team, f)
		to = gates[f.team] if link.to == null else (link.to as Fob).delivery_point()


	var entrance: Vector3 = FOB_DOORS.pick(self, f, to) if river == null and rock_roads == null else f.delivery_point()

	var prof: bool = game != null and game.has_method("_prof_begin")
	var t: int = game._prof_begin() if prof else 0


	var spur: Dictionary = _spur_for(f, entrance, link.to) if link.to != null else {}

	if not spur.is_empty() and FOB_DOORS.on:
		var j: Vector2 = spur.at
		var was_off: = entrance - f.global_position
		var by: Vector3 = FOB_DOORS.pick(self, f, Vector3(j.x, 0.0, j.y))
		if by.distance_to(entrance) > 0.5:
			var sp2: Dictionary = _spur_for(f, by, link.to)
			if not sp2.is_empty() and float(sp2.via) < float(spur.via):
				spur = sp2
				entrance = by
			else:
				f.set_door(was_off)
	var roads: Array = []

	var fresh: Array = []
	var far_keep: = Fob.PAD * 0.5 + 2.0
	if not spur.is_empty():
		roads = spur.roads
		fresh = spur.fresh
		link.to = spur.to
		link["spur"] = spur.at
		to = Vector3((spur.at as Vector2).x, 0.0, (spur.at as Vector2).y)
		far_keep = ROAD_W
		spurs += 1
		if game != null and game.get("_log"):
			print("[supply] base %s at (%.0f,%.0f) joins the road at (%.0f,%.0f): %.0f m from the depot, %.0f m had it gone by its base" % [
				Game.TEAM_NAME[f.team % Game.TEAM_NAME.size()], f.global_position.x, f.global_position.z, 
				to.x, to.z, float(spur.via), float(spur.was)])
	else:
		roads = FOB_DOORS.best_road(self, f, to)
		fresh = roads




	if roads.is_empty():
		for alt in _road_fallbacks(f, link.to):
			var at2: Vector3 = alt[1]
			var r2: Array = FOB_DOORS.best_road(self, f, at2)
			if not r2.is_empty():
				roads = r2
				fresh = r2
				link.to = alt[0]
				to = at2
				break

	if roads.is_empty() and f.house != null and FobHouse.stand_fix:
		var hr: = _house_road(f, link.to)
		if not hr.is_empty():
			roads = hr.roads
			fresh = hr.roads
			link.to = hr.to
			to = hr.at
	if prof:
		game._prof_end(&"road_route", t)
		t = game._prof_begin()
	link.roads = roads



	if river != null:
		link["cross"] = _crossings_of(roads)
		link["wet"] = roads.is_empty()
		if roads.is_empty():
			cut_by_water += 1
	links[id] = link
	if roads.is_empty() and game != null and game.get("_log"):
		print("[supply] base %s at (%.0f,%.0f) laid no road to (%.0f,%.0f)%s" % [
			Game.TEAM_NAME[f.team % Game.TEAM_NAME.size()], f.global_position.x, 
			f.global_position.z, to.x, to.z, "" if link.to == null else " (its parent base)"])



	if roads.is_empty() and road_retry_on and to.is_finite():
		_road_owed[id] = {"t": ROAD_RETRY_S, "n": 0}
	var owing: RaiseOwed = game.raise_owed if owe and RaiseOwed.on(game) else null
	_publish_roads(fresh, owing)
	if prof:
		game._prof_end(&"road_field", t)




	var keep: = Fob.PAD * 0.5 + 2.0
	_grade(fresh, [
		{"at": Vector2(f.global_position.x, f.global_position.z), "r": keep}, 
		{"at": Vector2(to.x, to.z), "r": far_keep}, 
	], owing)
	_recompute_live()
	relink_orphans(f)



	_mend_near(f, owing)


	if owing != null and game.arena != null and game.arena.field != null\
	and game.arena.field.raster_owed():
		owing.owe(&"owe_road", _pay_road)



	_runs[id] = [_new_run(0)]
	fob_built.emit(f)


	if not Net.puppet():
		_claim_ground.call_deferred(f)















var _road_owed: = {}

static var flag_roads_on: bool = not UserArgs.args.has("--oldflagroads")

const ROAD_RETRY_S: = 8.0
const ROAD_RETRY_MAX: = 64.0
static var road_retry_on: bool = not UserArgs.args.has("--noroadretry")

var roads_retried: = 0





func has_road(f: Fob) -> bool:
	if not is_instance_valid(f) or f.team < 0 or f.team >= gates.size():
		return false
	var seen: = {}
	var walk: Fob = f
	var legs: = 0
	while walk != null and is_instance_valid(walk):
		var wid: = walk.get_instance_id()
		if seen.has(wid):
			break
		seen[wid] = true
		var link: Dictionary = links.get(wid, {})
		if (link.get("roads", []) as Array).is_empty():
			return false
		if river != null and _wet_cut(link):
			return false
		legs += 1
		var next = link.get("to", null)
		if next == null or not is_instance_valid(next):
			break
		walk = next
	return legs > 0




func no_road(f: Fob) -> bool:
	if f == null or not is_instance_valid(f) or not f.built or f.hp <= 0.0:
		return false
	if survival_rules() or campaign_rules() or hunt_rules():
		return false
	return is_live(f) and not has_road(f)





func _house_road(f: Fob, parent) -> Dictionary:
	var h: FobHouse = f.house
	if h == null:
		return {}
	var was: = Vector2(h.stand.x, h.stand.z)
	var was_side: = h.stand_side
	var ends: Array = []
	if typeof(parent) != TYPE_NIL and is_instance_valid(parent):
		ends.append([parent, (parent as Fob).delivery_point()])
	if f.team < gates.size() and gates[f.team] != Vector3.INF:
		ends.append([null, gates[f.team]])
	for st: Array in h.stands():
		var p: Vector2 = st[0]
		if int(st[1]) == was_side and p.distance_to(was) < 0.05:
			continue
		h.set_stand(p, int(st[1]))
		for e: Array in ends:
			var at: Vector3 = e[1]
			var r: = _road_between(p, Vector2(at.x, at.z), ROAD_W)
			if not r.is_empty():
				if game != null and game.get("_log"):
					print("[supply] house base %s at (%.0f,%.0f): its lorry stands at (%.0f,%.0f) on wall %d, the first stand (%.0f,%.0f) took no road" % [
						Game.TEAM_NAME[f.team % Game.TEAM_NAME.size()], f.global_position.x, f.global_position.z, 
						p.x, p.y, int(st[1]), was.x, was.y])
				return {"roads": r, "to": e[0], "at": at}
	h.set_stand(was, was_side)
	return {}





func _tick_road_retry(step: float) -> void :
	if _road_owed.is_empty():
		return
	var due: = 0
	for id: int in _road_owed.keys():
		var o = instance_from_id(id)
		var link: Dictionary = links.get(id, {})
		if o == null or not is_instance_valid(o) or not (o is Fob) or not fobs.has(o)\
		or not (link.get("roads", []) as Array).is_empty():
			_road_owed.erase(id)
			continue
		var row: Dictionary = _road_owed[id]
		row["t"] = float(row["t"]) - step
		if float(row["t"]) <= 0.0 and due == 0:
			due = id
	if due == 0:
		return
	var f: Fob = instance_from_id(due)
	var e: Dictionary = _road_owed[due]
	e["n"] = int(e["n"]) + 1
	e["t"] = minf(ROAD_RETRY_S * pow(2.0, float(mini(int(e["n"]), 3))), ROAD_RETRY_MAX)
	if not f.built or f.hp <= 0.0 or (river != null and bool((links.get(due, {}) as Dictionary).get("wet", false))):
		return
	var prof: bool = game != null and game.has_method("_prof_begin")
	var t: int = game._prof_begin() if prof else 0
	var laid: = false
	var h: FobHouse = f.house
	if h != null and FobHouse.stand_fix:

		var list: Array = h.stands()
		if list.is_empty():
			laid = _relink_base(f)
		else:
			var st: Array = list[(int(e["n"]) - 1) % list.size()]
			var was: = Vector2(h.stand.x, h.stand.z)
			var was_side: = h.stand_side
			h.set_stand(st[0], int(st[1]))
			laid = _relink_base(f)
			if not laid:
				h.set_stand(was, was_side)
	else:
		laid = _relink_base(f)
	if prof:
		game._prof_end(&"road_retry", t)
	if laid:
		_road_owed.erase(due)
		roads_retried += 1
		_recompute_live()
		if game != null and game.get("_log"):
			print("[supply] base %s at (%.0f,%.0f): its road laid on try %d" % [
				Game.TEAM_NAME[f.team % Game.TEAM_NAME.size()], f.global_position.x, f.global_position.z, int(e["n"])])






func relink_orphans(f: Fob) -> void :

	var apart: = allies_apart(f.team)
	for fac: Facility in facilities:
		if is_instance_valid(fac) and fac.team == f.team and fac.orphaned()\
		and fac.global_position.distance_to(f.global_position)\
		<= Facility.NEAR_BASE\
		and ( not apart or counts_for(int(f.force), int(fac.force))):
			fac.host = f














var relinked: = 0
var sites_called_off: = 0
signal base_relinked(f: Fob)
signal site_called_off(f: Fob, back: float)














const RELINK_OVER: = 24.0


func relink_reach() -> float:

	var over: float = RELINK_OVER if SkirmishBalance.fob_apart_k() > 1.0 else 0.0
	return maxf(own_spacing() * 2.0 + over, spacing_raw() + own_spacing() * 0.75)







func _nearest_live(at: Vector3, team: int, skip: Fob = null, guess: = false) -> Fob:
	if river != null:
		var by_road: = _nearest_by_road(at, team, skip, true, guess)
		if bool(by_road[0]):
			return by_road[1]
	var best: Fob = null
	var best_d: = INF
	for f in fobs:
		if f == skip or not is_instance_valid(f) or f.team != team or not f.built\
		or f.hp <= 0.0 or not is_live(f):
			continue
		var d: = at.distance_to(f.global_position)
		if d < best_d:
			best_d = d
			best = f
	if best != null and team < gates.size() and gates[team] != Vector3.INF\
	and at.distance_to(gates[team]) < best_d:
		return null
	return best










func _relink_base(f: Fob, publish: = true, owe: RaiseOwed = null) -> bool:
	if not is_instance_valid(f) or not f.built or f.hp <= 0.0\
	or f.team < 0 or f.team >= gates.size():
		return false
	var to_node: = _nearest_live(f.global_position, f.team, f)
	var to: Vector3 = gates[f.team] if to_node == null else to_node.delivery_point()
	if to == Vector3.INF:
		return false
	var prof: bool = game != null and game.has_method("_prof_begin")
	var t: int = game._prof_begin() if prof else 0

	var roads: Array = FOB_DOORS.best_road(self, f, to)
	if prof:
		game._prof_end(&"road_relink", t)
	if roads.is_empty():
		return false
	links[f.get_instance_id()] = {"to": to_node, "roads": roads}
	if river != null:
		links[f.get_instance_id()]["cross"] = _crossings_of(roads)
		links[f.get_instance_id()]["wet"] = false
	if publish:
		_publish_roads(roads, owe)
	var keep: = Fob.PAD * 0.5 + 2.0
	_grade(roads, [
		{"at": Vector2(f.global_position.x, f.global_position.z), "r": keep}, 
		{"at": Vector2(to.x, to.z), "r": keep}, 
	], owe)
	relinked += 1
	base_relinked.emit(f)
	return true







func _mend_near(f: Fob, owe: RaiseOwed = null) -> void :
	if not rule_on("--nofobrelink") or not is_instance_valid(f):
		return
	var reach: = relink_reach()
	var dark: Array = []
	for o in fobs:
		if o == f or not is_instance_valid(o) or o.team != f.team or not o.built\
		or o.hp <= 0.0 or is_live(o):
			continue
		var d: = o.global_position.distance_to(f.global_position)
		if d <= reach:
			dark.append([d, o])
	dark.sort_custom( func(a, b): return float(a[0]) < float(b[0]))
	for pair in dark:
		var o: Fob = pair[1]
		if not is_live(o) and _relink_base(o, true, owe):
			_recompute_live()















func _river_road(from: Vector2, to: Vector2, width: float, obs: Array) -> Array:
	return _grid_road(river, from, to, width, obs)



func _grid_road(rr: RiverRoads, from: Vector2, to: Vector2, width: float, obs: Array) -> Array:
	var out: Array = []
	var legs: = rr.route(from, to, obs)
	if legs.is_empty():
		if game != null and game.get("_log"):
			print("[supply] %s road: no way a lorry can drive from (%.0f,%.0f) to (%.0f,%.0f)"
				%["river" if rr == river else "rock", from.x, from.y, to.x, to.y])
		return out
	var clear: = func(a: Vector2, b: Vector2) -> bool:
		return _first_hit(a, b, obs) == null and rr.dry_line(a, b)

	var pclear: = func(a: Vector2, b: Vector2) -> bool:
		return clear.call(a, b) and rr.road_line(a, b)
	var on_roads: = false
	for leg: Dictionary in legs:
		if leg.has("deck"):
			var d: PackedVector2Array = leg["deck"]
			for k in range(1, d.size()):
				out.append(TownPlan.Road.new(d[k - 1], d[k], width, false, 
					RiverRoads.DECK_LINK))
			continue
		var pts: = RiverRoads.pull(leg["land"], pclear if keep_to_roads else clear)


		if keep_to_roads and pts.size() < 2:
			pts = RiverRoads.pull(leg["land"], clear)
		if pts.size() < 2:
			var lp: PackedVector2Array = leg["land"]
			push_warning("[supply] A river road's leg could not be pulled straight (%.0f,%.0f) to (%.0f,%.0f), %d points"
				%[from.x, from.y, to.x, to.y, lp.size()])
			return []
		for k in range(1, pts.size()):

			var flat: = keep_to_roads and rr.on_road(pts[k - 1]) and rr.on_road(pts[k])
			on_roads = on_roads or flat
			out.append_array(_bowed(pts[k - 1], pts[k], width, obs, rr.dry_line, flat))

	for r in out:
		if r.link != RiverRoads.DECK_LINK and not clear.call(r.a, r.b):
			push_warning("[supply] Rejected a river road through the water or a house")
			return []
	if on_roads:
		roads_kept += 1
	return out




static func _painted(roads: Array) -> Array:
	var out: Array = []
	for r in roads:
		if r.link != RiverRoads.DECK_LINK:
			out.append(r)
	return out














static var _old_corridor: bool = UserArgs.args.has("--oldgatecorridor")
const RUN_BREAK: = 1.0


static func _land_runs(roads: Array) -> Array:
	var out: Array = []
	var run: Array = []
	for r in roads:
		if r.link == RiverRoads.DECK_LINK:
			if not run.is_empty():
				out.append(run)
				run = []
			continue
		if not _old_corridor and not run.is_empty()\
		and (run[run.size() - 1].b as Vector2).distance_to(r.a as Vector2) > RUN_BREAK:
			out.append(run)
			run = []
		run.append(r)
	if not run.is_empty():
		out.append(run)
	return out



func _crossings_of(roads: Array) -> Array:
	var out: Array = []
	if river == null:
		return out
	for r in roads:
		if r.link != RiverRoads.DECK_LINK:
			continue
		var b = river.bridge_at((r.a + r.b) * 0.5)
		if b != null and not out.has(b):
			out.append(b)
	return out



static func _crossings_ok(link: Dictionary) -> bool:
	for b in link.get("cross", []):
		if not is_instance_valid(b) or not RiverRoads.lorry_ok(b):
			return false
	return true





static func _wet_cut(link: Dictionary) -> bool:
	return bool(link.get("wet", false)) or not _crossings_ok(link)




func _apron_at(at: Vector3, team: int) -> Vector3:

	if HescoFob.on:
		return at + HescoFob.door_vec(HescoFob.main_now() or hq_due_now(team))
	var lay: = Fob.layout_for(Game.faction_of(team))
	return at + Fob._v(lay.get("dropoff", [0.0, 0.0, 13.0]))






func _way(from: Vector3, to: Vector3) -> float:
	var straight: = from.distance_to(to)

	if river == null and rock_roads != null:
		var ra: = Vector2(from.x, from.z)
		var rb: = Vector2(to.x, to.z)
		if not rock_roads.covers(ra) or not rock_roads.covers(rb) or rock_roads.dry_line(ra, rb):
			return straight
		return rock_roads.way_length(ra, rb, _obstacles(ra, rb))
	if river == null:
		return straight
	var a: = Vector2(from.x, from.z)
	var b: = Vector2(to.x, to.z)
	if not river.covers(a) or not river.covers(b):
		return straight
	var w: WaterNet = game.arena.water
	var la: = w.land_at(a)
	if la >= 0 and la == w.land_at(b) and river.dry_line(a, b):
		return straight
	return river.way_length(a, b, _obstacles(a, b))




func _way_guess(from: Vector3, to: Vector3, tips: Array) -> float:
	var a: = Vector2(from.x, from.z)
	var b: = Vector2(to.x, to.z)
	if river == null or not river.covers(a) or not river.covers(b):
		return from.distance_to(to)
	return river.way_guess(a, b, tips)








func _nearest_by_road(at: Vector3, team: int, skip: Fob, live_only: bool, guess: = false) -> Array:
	var apron: = _apron_at(at, team)
	var tips: Array = river.crossing_tips() if guess and river != null else []
	var best: Fob = null
	var best_d: = INF
	for f in fobs:
		if f == skip or not is_instance_valid(f) or f.team != team or not f.built\
		or f.hp <= 0.0:
			continue
		if live_only and not is_live(f):
			continue
		var d: = _way_guess(apron, f.delivery_point(), tips) if guess else _way(apron, f.delivery_point())
		if d < best_d:
			best_d = d
			best = f
	var dg: = INF
	if team < gates.size() and gates[team] != Vector3.INF:
		dg = _way_guess(apron, gates[team], tips) if guess else _way(apron, gates[team])
	if dg == INF and best_d == INF:
		return [false, null]
	return [true, null if dg < best_d else best]





func _chain_order() -> Array:
	var rows: Array = []
	for i in fobs.size():
		var f: Fob = fobs[i]
		if not is_instance_valid(f) or not f.built or f.hp <= 0.0:
			continue
		var depth: = 0
		var seen: = {}
		var walk: Object = f
		while walk != null and is_instance_valid(walk)\
		and not seen.has(walk.get_instance_id()):
			seen[walk.get_instance_id()] = true
			var nxt = (links.get(walk.get_instance_id(), {}) as Dictionary).get("to")
			if typeof(nxt) == TYPE_NIL or not is_instance_valid(nxt):
				break
			walk = nxt
			depth += 1
		rows.append([depth, i, f])
	rows.sort_custom( func(a, b): return int(a[0]) < int(b[0])\
	or (int(a[0]) == int(b[0]) and int(a[1]) < int(b[1])))
	var out: Array = []
	for r in rows:
		out.append(r[2])
	return out










func on_crossings_changed() -> void :
	if river == null:
		return
	if NetWorks.outer(game):
		NetWorks.root(game, on_crossings_changed, [NetWorks.Ev.CROSSINGS])
		return
	var was: = _cross_sig
	river.sync()
	_cross_sig = river.signature()
	var fresh: = _crossing_opened(was, _cross_sig)
	_recompute_live()
	var moved: = 0
	for f: Fob in _chain_order():
		var link: Dictionary = links.get(f.get_instance_id(), {})
		var roads: Array = link.get("roads", [])
		if roads.is_empty() or _wet_cut(link):
			if _reroute(f):
				moved += 1
		elif fresh and not (link.get("cross", []) as Array).is_empty():
			if _reroute(f, true):
				moved += 1
		_recompute_live()
	if not Net.puppet():
		_divert_lorries()
	if game != null and game.get("_log"):
		var live: = 0
		var built: = 0
		for f in fobs:
			if is_instance_valid(f) and f.built:
				built += 1
				live += 1 if is_live(f) else 0
		print("[supply] crossings changed (%s): %d roads laid again, %d of %d bases live"
			%[_cross_sig, moved, live, built])
	crossings_changed.emit()






func water_cut_bases(team: int) -> Array:
	var out: Array = []
	if river == null:
		return out
	for f: Fob in _chain_order():
		if f.team == team and _wet_cut(links.get(f.get_instance_id(), {})):
			out.append(f)
	return out






func lay_tank_bridge(at: Vector3, axis: Vector3, team: int, army: int) -> TankBridge:
	if NetWorks.outer(game):
		return NetWorks.root(game, lay_tank_bridge.bind(at, axis, team, army), 
			[NetWorks.Ev.TANK_BRIDGE, at, axis, team, army]) as TankBridge


	var meshes: Array = []
	for v in game.vehicles:
		if is_instance_valid(v) and v.bridger != null and v.team == team:
			meshes = v.bridger.hand_over(at)
			if not meshes.is_empty():
				break
	var tb: = TankBridge.place(game, at, axis, team, army, meshes)
	if river != null:
		on_crossings_changed()
	return tb




static func _crossing_opened(was: String, now: String) -> bool:
	var a: = was.split(",", false)
	var b: = now.split(",", false)
	for i in b.size():
		var hw_now: = int(b[i].get_slice(":", 1))
		var hw_was: = int(a[i].get_slice(":", 1)) if i < a.size() else -1
		if hw_now > 0 and hw_was <= 0:
			return true
	return false




const REROUTE_GAIN: = 0.75







func _reroute(f: Fob, shorter_only: = false) -> bool:
	var id: = f.get_instance_id()
	var link: Dictionary = links.get(id, {"to": null, "roads": []})
	var parent = link.get("to")
	if typeof(parent) != TYPE_NIL and not is_instance_valid(parent):
		parent = null
	var tries: Array = []
	if typeof(parent) == TYPE_NIL:
		if f.team < gates.size() and gates[f.team] != Vector3.INF:
			tries.append([null, gates[f.team]])
	elif (parent as Fob).built and (parent as Fob).hp > 0.0\
	and (parent as Fob).team == f.team and is_live(parent):
		tries.append([parent, (parent as Fob).delivery_point()])
	if not shorter_only:
		for alt in _road_fallbacks(f, parent):
			var dup: = false
			for t0: Array in tries:
				if (t0[1] as Vector3).distance_to(alt[1]) < 0.5:
					dup = true
			if not dup:
				tries.append(alt)
	var old_len: = _length_of(link.get("roads", []))
	var door_was: = f.delivery_point() - f.global_position
	var prof: bool = game != null and game.has_method("_prof_begin")
	var t: int = game._prof_begin() if prof else 0
	for tr: Array in tries:
		var at: Vector3 = tr[1]
		var roads: Array = FOB_DOORS.best_road(self, f, at)
		if roads.is_empty():
			continue
		if shorter_only and _length_of(roads) > old_len * REROUTE_GAIN:
			if f.house == null:
				f.set_door(door_was)
			if prof:
				game._prof_end(&"road_reroute", t)
			return false
		if prof:
			game._prof_end(&"road_reroute", t)
		links[id] = {"to": tr[0], "roads": roads, "cross": _crossings_of(roads), 
			"wet": false}
		_publish_roads(roads)
		var keep: = Fob.PAD * 0.5 + 2.0
		_grade(roads, [
			{"at": Vector2(f.global_position.x, f.global_position.z), "r": keep}, 
			{"at": Vector2(at.x, at.z), "r": keep}, 
		])
		rerouted += 1
		if game != null and game.get("_log"):
			var over: Array = []
			for b in links[id].cross:
				over.append(str(b.name))
			print("[supply] base %s at (%.0f,%.0f): road laid again to %s over %s (%.0f m)" % [
				Game.TEAM_NAME[f.team % Game.TEAM_NAME.size()], f.global_position.x, 
				f.global_position.z, "the depot" if tr[0] == null else "its base", 
				", ".join(over) if not over.is_empty() else "no crossing", 
				_length_of(roads)])
		return true
	if prof:
		game._prof_end(&"road_reroute", t)
	if shorter_only:
		return false


	if not bool(link.get("wet", false)):
		cut_by_water += 1
	link["wet"] = true
	links[id] = link
	if game != null and game.get("_log"):
		print("[supply] base %s at (%.0f,%.0f): no crossing a lorry can drive; dark until one is down"
			%[Game.TEAM_NAME[f.team % Game.TEAM_NAME.size()], f.global_position.x, 
			f.global_position.z])
	return false


static func _length_of(roads: Array) -> float:
	var d: = 0.0
	for r in roads:
		d += (r.a as Vector2).distance_to(r.b)
	return d








func _divert_lorries() -> void :
	for f in fobs:
		if not is_instance_valid(f):
			continue
		for run: Dictionary in _runs.get(f.get_instance_id(), []):
			var truck = run.get("truck")
			if typeof(truck) == TYPE_NIL or not is_instance_valid(truck)\
			or (truck as Vehicle).dead:
				continue
			if run.state != Run.INBOUND and run.state != Run.RETURNING:
				continue
			var v: = truck as Vehicle

			var on = river.bridge_at(Vector2(v.global_position.x, v.global_position.z))
			var ahead: = PackedVector3Array([v.global_position])
			for k in range(v._leg, v._route.size()):
				ahead.append(v._route[k])
			if not _route_cut(ahead, on):
				continue
			var back: = _way_back(v, f, run.state == Run.INBOUND)
			if _route_cut(back, on):


				v.stop()
				run["stranded"] = true
				continue
			if run.state == Run.INBOUND:
				v.follow_path(back, true)
				run.state = Run.RETURNING
				run.t = RtsSettings.i().delivery_interval
				continue
			var home: = _haul_home(f)
			if home.size() >= 2:
				back.append_array(FOB_DOORS.home_by(self, f, back[back.size() - 1], home))
			else:
				run["stranded"] = true
			v.follow_path(back, true)






func _drives_on(f: Fob, truck) -> bool:
	if river == null or not is_instance_valid(truck):
		return false
	var at: Vector3 = (truck as Vehicle).global_position
	return _route_cut(_way_back(truck as Vehicle, f, true), river.bridge_at(Vector2(at.x, at.z)))




func _way_back(v: Vehicle, f: Fob, inbound: bool) -> PackedVector3Array:
	var out: = PackedVector3Array([v.global_position])
	for k in range(mini(v._leg, v._route.size()) - 1, -1, -1):
		out.append(v._route[k])
	if out.size() < 2:
		out.append(gates[f.team] if inbound and f.team < gates.size()\
		else f.delivery_point())
	return out




func _route_cut(pts: PackedVector3Array, skip = null) -> bool:
	if river == null or game == null or game.arena == null:
		return false
	var broken: Array = []
	for b in game.arena.bridges:
		if is_instance_valid(b) and b != skip and not RiverRoads.lorry_ok(b):
			broken.append(b)
	if broken.is_empty():
		return false
	for k in range(1, pts.size()):
		var a3: = pts[k - 1]
		var b3: = pts[k]
		var steps: = maxi(1, int(ceil(a3.distance_to(b3) / 2.0)))
		for s in steps + 1:
			var p: = a3.lerp(b3, float(s) / float(steps))
			for b in broken:
				if b.on_bridge(p):
					return true
	return false







func _claim_ground(f: Fob) -> void :
	if not is_instance_valid(f) or not f.built or f.hp <= 0.0 or Net.puppet():
		return
	var spacing: = enemy_spacing()
	for o in fobs.duplicate():
		if not is_instance_valid(o) or o.team == f.team or o.built or o.hp <= 0.0:
			continue
		if o.global_position.distance_to(f.global_position) < spacing:
			call_off_site(o)





func call_off_site(o: Fob) -> void :
	if not is_instance_valid(o) or o.built:
		return
	var back: = float(o.get_meta("paid", fob_cost()))
	var team: int = o.team
	var at: Vector3 = o.global_position
	_stand_down(o)
	on_fob_lost(o, true)
	credit(team, back)
	sites_called_off += 1
	site_called_off.emit(o, back)

	if _tally != null and team == _ours() and _hud_text():
		_tally.add(at, [["+%d" % int(round(back)), "SUPPLY BACK", DeliveryTally.COL_SUPPLY]])





func _stand_down(o: Fob) -> void :
	var men = game.get("soldiers") if game != null else null
	if men == null:
		return
	var half: = Fob.PAD * 0.5 + 8.0
	var foot: = Rect2(Vector2(o.global_position.x, o.global_position.z) - Vector2.ONE * half, 
		Vector2.ONE * half * 2.0)
	for s in men:
		if s.team != o.team or s.dead or s.brain == null or not is_instance_valid(s.brain):
			continue
		var br = s.brain
		if not br.build_ordered or br.order_at == Vector3.INF:
			continue
		if foot.has_point(Vector2(br.order_at.x, br.order_at.z)):
			br.clear_order()









func _new_run(slot: int) -> Dictionary:
	return {
		"t": RtsSettings.i().delivery_interval * 0.5 * float(slot), 
		"truck": null, 
		"state": Run.WAITING, 
	}




func fob_count(team: int, force: = -1) -> int:
	var n: = 0
	for f in fobs:
		if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0:

			if not counts_for(int(f.force), force):
				continue
			n += 1
	return n


















func force_used(team: int) -> float:

	if MenCap.on():
		return float(MenCap.used(self, team))
	if game == null:
		return 0.0
	var n: = 0.0
	for s in game.soldiers:
		if s.team == team and not s.dead:
			n += 1.0
	var w: float = RtsSettings.i().hull_cap_weight
	if w > 0.0:
		for v: Vehicle in game.vehicles:






			if is_instance_valid(v) and not v.dead and v.team == team\
			and not v.is_soft_skin() and v.kind != Vehicle.Kind.RADAR:
				n += w
	return n



func force_cap(team: int) -> float:

	if MenCap.on():
		return float(MenCap.limit())
	if not RtsSettings.i().unit_cap_on:
		return INF
	return float(RtsSettings.unit_cap(fob_count(team)))






func has_force_room(team: int, weight: = 1.0) -> bool:

	if MenCap.on():
		return MenCap.room_for(self, team, weight)
	if not RtsSettings.i().unit_cap_on:
		return true
	return force_used(team) + weight <= force_cap(team)



func truck_cap(team: int) -> int:
	return fob_count(team) * extra_lorries()









const LORRIES_MAX: = 3





static func extra_lorries() -> int:
	var per: = maxi(RtsSettings.i().trucks_per_fob, 0)
	return mini(per, LORRIES_MAX - 1) if rule_on("--notruckcap") else per











var _fob_trucks: = {}


func trucks_bought(team: int) -> int:
	if team < 0 or team >= extra_trucks.size():
		return 0
	return extra_trucks[team]



func fob_trucks(f: Fob) -> int:
	if f == null or not is_instance_valid(f):
		return 0
	return int(_fob_trucks.get(f.get_instance_id(), 0))




func lorries_of(f: Fob) -> int:
	if f == null or not is_instance_valid(f):
		return 0
	return (0 if _lost_own.has(f.get_instance_id()) else 1) + fob_trucks(f)



func own_lorry_lost(f: Fob) -> bool:
	return f != null and is_instance_valid(f) and _lost_own.has(f.get_instance_id())




func lorries_lost(team: int) -> int:
	var n: = 0
	for f in fobs:
		if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0\
		and _lost_own.has(f.get_instance_id()):
			n += 1
	return n




func lorry_wanted(team: int) -> bool:
	return truck_base(team) != null


static var front_lorry_off: bool = not UserArgs.args.has("--oldfrontlorry")


static var zone_check: = Callable()



static var zone_limit: = Callable()







func truck_error(team: int, f: Fob) -> String:




	if campaign_rules() and front_lorry_off:
		return "NOT IN FRONTLINES"
	if f == null or not is_instance_valid(f) or f.hp <= 0.0:
		return "NEEDS A BASE"
	if f.team != team:
		return "NOT OUR BASE"

	var not_yours: = own_base_error(team, f)
	if not_yours != "":
		return not_yours
	if not f.built:
		return "BASE NOT FINISHED"


	if road_retry_on and no_road(f):
		return "NO ROAD TO THIS BASE"
	var per: int = extra_lorries()
	if fob_trucks(f) >= per and not _lost_own.has(f.get_instance_id()):


		return "BASE HAS ITS LORRY" if per == 1\
		else "BASE HAS ALL %d LORRIES" % (per + 1)
	if balance(team) < RtsSettings.i().truck_cost:
		return "NOT ENOUGH SUPPLY"
	return ""












var _fob_ammo: = {}



func ammo_truck_error(team: int, f: Fob) -> String:
	if not AmmoTruck.enabled:
		return "NOT IN THIS BUILD"
	if f == null or not is_instance_valid(f) or f.hp <= 0.0:
		return "NEEDS A BASE"
	if f.team != team:
		return "NOT OUR BASE"

	var not_yours: = own_base_error(team, f)
	if not_yours != "":
		return not_yours
	if not f.built:
		return "BASE NOT FINISHED"
	if f.training_ammo_truck():
		return "AMMO TRUCK TRAINING  %ds" % int(ceil(f.ammo_train_left()))
	var have = _fob_ammo.get(f.get_instance_id())
	if have != null and is_instance_valid(have) and not (have as Vehicle).dead:
		return "BASE HAS ITS AMMO TRUCK"
	if balance(team) < RtsSettings.cost(CommandLayer.Tool.AMMO_TRUCK):
		return "NOT ENOUGH SUPPLY"
	return ""




func ammo_truck_base(team: int) -> Fob:
	var f: = truck_base(team)
	if f != null:
		return f

	var mine: = ally_force(team)
	for c in fobs:
		if is_instance_valid(c) and c.team == team and c.built and c.hp > 0.0 and counts_for(int(c.force), mine):
			return c
	return null







func buy_ammo_truck(team: int, f: Fob = null) -> Fob:
	if f == null:
		f = ammo_truck_base(team)
	if ammo_truck_error(team, f) != "":
		return null
	var price: = RtsSettings.cost(CommandLayer.Tool.AMMO_TRUCK)

	_ammo_force[f.get_instance_id()] = force_of(team)
	spend(team, price)
	bought.emit(team, "ammo truck", -1, -1, price)
	if instant_ammo_truck():
		return f if _deliver_ammo_truck(f) != null else null
	f.ammo_train_t = 0.0

	_ammo_paid[f.get_instance_id()] = price
	return f



var _digger_paid: = {}
var _digger_force: = {}


var _ammo_paid: = {}

var _ammo_force: = {}




func _deliver_ammo_truck(f: Fob) -> Vehicle:
	var toward: Vector3 = f.global_position - Vector3(f.global_position.x, 0.0, f.global_position.z).normalized() * 30.0
	var at: Vector3 = f.approach_point(toward, Fob.HULL_CLEAR)
	var was_f: = ordering_force
	var bf: = int(_ammo_force.get(f.get_instance_id(), -1))
	if bf >= 0:
		ordering_force = bf
	var v: Vehicle = game.spawn_rts_vehicle(f.team, at, Vehicle.Kind.AMMO)
	ordering_force = was_f
	if v == null:
		return null
	if v.ammo != null:
		v.ammo.home = f
	_fob_ammo[f.get_instance_id()] = v
	ammo_truck_delivered.emit(f, v)
	return v




func _tick_ammo_trucks() -> void :
	for f: Fob in fobs:
		if not is_instance_valid(f) or not f.training_ammo_truck() or f.hp <= 0.0:
			continue
		if f.ammo_train_t < f.ammo_train_cycle():
			continue
		f.ammo_train_t = -1.0
		_deliver_ammo_truck(f)




static var _iat: = -1
static func instant_ammo_truck() -> bool:
	if _iat < 0:
		_iat = 1 if UserArgs.args.has("--instantammotruck") else 0
	return _iat == 1















const CALL_LEAD: = 9.0




static func call_lead() -> float:
	return CALL_LEAD * SkirmishBalance.hull_build_k()

const CALLS_MAX: = 3

const GATE_CLEAR: = 13.0

var _calls: = {}
var _arriving: = {}



func radar_of(team: int) -> Vehicle:
	if game == null:
		return null
	for v in game.vehicles:
		if is_instance_valid(v) and v.kind == Vehicle.Kind.RADAR and v.team == team\
		and not v.dead:
			return v
	return null



func radar_error(team: int, at: Vector3) -> String:
	if not Faction.has_radar(Game.faction_of(team)):
		return "NOT THIS SIDE'S"
	var why: = RadarTruck.placement_error(game, at, team)
	if why == "":
		why = CapturePoints.ground_error(game, at, RadarTruck.PAD * 0.5)
	if why != "":
		return why
	if balance(team) < RtsSettings.cost(CommandLayer.Tool.RADAR):
		return "NOT ENOUGH SUPPLY"
	return ""




func call_radar(at: Vector3, team: int) -> Vehicle:
	if radar_error(team, at) != "":
		return null
	var from: Vector3 = gates[team]
	if from == Vector3.INF:
		return null
	spend(team, RtsSettings.cost(CommandLayer.Tool.RADAR))
	var v: Vehicle = game.spawn_rts_vehicle(team, from, Vehicle.Kind.RADAR)
	if v == null:
		return null
	if v.radar != null:
		v.radar.send_to(at)
	radar_called.emit(team, v)
	return v




func tank_call_error(team: int, kind: int) -> String:
	if not RadarTruck.enabled:
		return "NOT IN THIS BUILD"
	if not Faction.calls_in(Game.faction_of(team), kind):
		return "NOT CALLED IN"
	var r: = radar_of(team)
	if r == null or r.radar == null:
		return "NEEDS THE RADAR"
	if r.radar.state == RadarTruck.State.ARRIVING:
		return "RADAR ON ITS WAY"
	if r.radar.state == RadarTruck.State.PACKING or r.radar.state == RadarTruck.State.MOVING:
		return "RADAR ON THE MOVE"
	if r.radar.state == RadarTruck.State.SETTING_UP:
		return "RADAR SETTING UP  %d%%" % int(r.radar.setup_fraction() * 100.0)

	if kind == Vehicle.Kind.SCUD and scud_over_cap(team):
		return "ONE AT A TIME"
	if pending_calls(team) >= CALLS_MAX:
		return "%d ON THE WAY ALREADY" % CALLS_MAX
	if not has_force_room(team, RtsSettings.i().hull_cap_weight):
		return "UNIT CAP REACHED"


	var crew: = men_for(Facility.Kind.FACTORY, Vehicle.tank_of(kind, team))
	if not has_men(team, crew):
		return no_men_words(team, crew)
	if balance(team) < unit_price(team, _tool_of(kind)):
		return "NOT ENOUGH SUPPLY"
	return ""




func no_men_words(team: int, n: int) -> String:
	var eta: = men_eta(team, n)
	if eta == INF:
		return "NO MEN"
	var s: = int(ceil(eta))
	return "NO MEN  %d:%02d" % [s / 60, s % 60]



static func _tool_of(kind: int) -> int:
	for t in CommandLayer.TOOL_UNIT.size():
		if CommandLayer.TOOL_TRAINER[t] == Facility.Kind.FACTORY\
		and int(CommandLayer.TOOL_UNIT[t]) == kind:
			return t
	return CommandLayer.Tool.TANK




func call_tank(team: int, kind: int, cost: float) -> bool:
	if tank_call_error(team, kind) != "":
		return false
	var pay: = _unit_payer(team, cost)
	if not spend(team, cost, pay.x):
		return false
	var crew: = men_for(Facility.Kind.FACTORY, Vehicle.tank_of(kind, team))
	spend_men(team, crew)
	bought.emit(team, "hull", Facility.Kind.FACTORY, kind, cost)
	var q: Array = _calls.get(team, [])


	q.append({"kind": kind, "t": 0.0, "paid": cost, 
		"men": crew if manpower_enabled() else 0, "force": pay.y})
	_calls[team] = q
	var r: = radar_of(team)
	if r != null and r.radar != null:
		r.radar.calls += 1
		r.radar.pending = q.size()
	return true




func pending_calls(team: int) -> int:
	var n: = (_calls.get(team, []) as Array).size()
	if n == 0 and Net.puppet():
		var r: = radar_of(team)
		if r != null and r.radar != null:
			return r.radar.pending
	return n











static var joiner_calls_on: bool = not UserArgs.args.has("--oldjoinercalls")
var _joiner_calls: = {}



func joiner_called(team: int, kind: int) -> void :
	if not joiner_calls_on or not Net.puppet():
		return
	var a: Array = _joiner_calls.get(team, [])
	a.append(kind)
	_joiner_calls[team] = a



func _joiner_out(team: int) -> Array:
	var a: Array = _joiner_calls.get(team, [])
	var total: = pending_calls(team)
	while a.size() > total:
		a.pop_front()
	return a


func pending_calls_of(team: int, kind: int) -> int:
	var q: Array = _calls.get(team, [])
	if q.is_empty():
		if Net.puppet() and pending_calls(team) > 0:
			if joiner_calls_on:
				var n0: = 0
				for k in _joiner_out(team):
					if int(k) == kind:
						n0 += 1
				return n0
			return -1
		return 0
	var n: = 0
	for c in q:
		if int(c.kind) == kind:
			n += 1
	return n



func call_head_kind(team: int) -> int:
	var q: Array = _calls.get(team, [])
	if q.is_empty() and joiner_calls_on and Net.puppet():
		var mine: = _joiner_out(team)
		return -1 if mine.is_empty() else int(mine[0])
	return -1 if q.is_empty() else int(q[0].kind)



func call_progress(team: int) -> float:
	var q: Array = _calls.get(team, [])
	if q.is_empty():
		return 0.0
	return clampf(float(q[0].t) / call_lead(), 0.0, 1.0)





func _tick_calls(step: float) -> void :
	for team in _calls.keys():
		var q: Array = _calls[team]
		if q.is_empty():
			continue
		var head: Dictionary = q[0]
		head.t = float(head.t) + step
		var r: = radar_of(team)
		if r != null and r.radar != null:
			r.radar.pending = q.size()
		if float(head.t) < call_lead():
			continue
		if r == null or r.radar == null:


			pass
		var gate: Vector3 = gates[team] if team < gates.size() else Vector3.INF
		if gate == Vector3.INF:
			q.remove_at(0)
			continue
		if not _gate_clear(gate):
			continue

		var was_f: = ordering_force
		if int(head.get("force", -1)) >= 0:
			ordering_force = int(head.force)
		var v: Vehicle = game.spawn_rts_vehicle(team, gate, int(head.kind))
		ordering_force = was_f
		q.remove_at(0)
		if r != null and r.radar != null:
			r.radar.pending = q.size()
		if v == null:
			continue
		v.men_paid = men_for(Facility.Kind.FACTORY, v.kind) if manpower_enabled() else 0
		var to: = Vector3.INF
		if r != null and r.radar != null:
			to = r.radar.rally_point(r.radar.calls - q.size() - 1)
		elif _last_radar_spot.has(team):
			to = _last_radar_spot[team]
		if to != Vector3.INF:
			var none: Array[Vector3] = []
			v.order_to(game._free_vehicle_spot(to, none) if game.has_method("_free_vehicle_spot") else to)
		var a: Array = _arriving.get(team, [])
		a.append(v)
		_arriving[team] = a
		tank_called.emit(team, v)
		if game.has_method("on_sound"):
			game.on_sound(null, gate, Game.Sfx.RADIO, false)
	for team in _arriving.keys():
		var a: Array = _arriving[team]
		for i in range(a.size() - 1, -1, -1):
			var v = a[i]
			if not is_instance_valid(v) or (v as Vehicle).dead:
				a.remove_at(i)
				continue
			if not (v as Vehicle).has_orders():
				a.remove_at(i)
				var r: = radar_of(team)
				if r != null and r.radar != null:
					r.radar.arrived += 1

	for v in game.vehicles:
		if is_instance_valid(v) and v.kind == Vehicle.Kind.RADAR and not v.dead\
		and v.radar != null and v.radar.spot != Vector3.INF:
			_last_radar_spot[v.team] = v.radar.spot


var _last_radar_spot: = {}



func _gate_clear(gate: Vector3) -> bool:
	for v in game.vehicles:
		if is_instance_valid(v) and not (v as Vehicle).dead\
		and (v as Vehicle).global_position.distance_to(gate) < GATE_CLEAR:
			return false
	return true






func ammo_points(team: int) -> Array:
	return ammo_points_of(game, team)




static func ammo_points_of(g: Node, team: int, below: = false) -> Array:
	var out: Array = []
	if g == null:
		return out



	if below:
		if g.get("tunnels") != null and g.tunnels != null:
			for d in g.tunnels.dumps_of(team):
				if d.can_issue():
					out.append(d)
		return out


	if g.get("trench") != null and g.trench != null:
		for d in g.trench.dumps_of(team):
			if d.can_issue():
				out.append(d)


	if g.get("supply") != null and g.supply != null:
		for op_f in g.supply.posts:
			if is_instance_valid(op_f) and op_f.outpost != null and op_f.team == team and op_f.can_issue():
				out.append(op_f)
	for v in g.vehicles:
		if not is_instance_valid(v) or v.team != team or v.dead:
			continue
		if v.ammo != null and v.ammo.can_issue():
			out.append(v.ammo)
		elif v.crates != null and v.crates.can_issue():
			out.append(v.crates)
	return out



func ammo_trucks(team: int) -> Array:
	var out: Array = []
	for v in game.vehicles:
		if is_instance_valid(v) and v.team == team and not v.dead and v.ammo != null:
			out.append(v)
	return out






func truck_base(team: int) -> Fob:
	var best: Fob = null
	var best_key: = INF
	var per: int = extra_lorries()
	var gate: Vector3 = gates[team] if team < gates.size() and gates[team] != Vector3.INF\
	else Vector3.ZERO

	var mine: = ally_force(team)
	for f in fobs:
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0:
			continue
		if not counts_for(int(f.force), mine):
			continue

		if road_retry_on and no_road(f):
			continue
		var n: = fob_trucks(f)


		if _lost_own.has(f.get_instance_id()):
			n = -1
		elif n >= per:
			continue
		var key: = float(n) * 100000.0 + f.global_position.distance_to(gate)
		if key < best_key:
			best_key = key
			best = f
	return best









func buy_truck(team: int, f: Fob = null) -> bool:
	if team < 0 or team >= extra_trucks.size():
		return false
	if f == null:
		f = truck_base(team)
	if truck_error(team, f) != "":
		return false
	spend(team, RtsSettings.i().truck_cost)
	bought.emit(team, "lorry", -1, -1, RtsSettings.i().truck_cost)
	var id: = f.get_instance_id()
	if _lost_own.has(id):

		_lost_own.erase(id)
		_own_free.erase(id)
		return true
	_fob_trucks[id] = int(_fob_trucks.get(id, 0)) + 1
	extra_trucks[team] += 1
	return true





func on_fob_lost(f: Fob, quiet: = false) -> void :
	if NetWorks.outer(game):
		NetWorks.root(game, on_fob_lost.bind(f, quiet), [NetWorks.Ev.LOST, f, quiet])
		return


	if f.post:


		if f.outpost != null and not quiet:
			f.outpost.destroyed = true
			load("res://scripts/fx/ammo_cookoff.gd").base_lost(f)
		f.release()
		posts.erase(f)
		f.queue_free()
		return


	if not quiet:
		HighCommand.base_lost(self, f)
	var id: = f.get_instance_id()

	var laid: = not ((links.get(id, {}) as Dictionary).get("roads", []) as Array).is_empty()


	if not quiet:
		load("res://scripts/fx/ammo_cookoff.gd").base_lost(f)
	f.release()
	fobs.erase(f)
	_forget_tops()
	links.erase(id)
	_live.erase(id)
	var its_runs: Array = _runs.get(id, [])
	if not LorryRehome.on:
		for run in its_runs:
			if is_instance_valid(run.get("truck")):
				(run.truck as Vehicle).stop()
	_runs.erase(id)



	if f.team >= 0 and f.team < extra_trucks.size():
		extra_trucks[f.team] = maxi(extra_trucks[f.team] - fob_trucks(f), 0)
	_fob_trucks.erase(id)
	_lost_own.erase(id)

	LorryRehome.hand_on(self, f, its_runs, f.team, f.force)

	_fob_ammo.erase(id)




	for fac: Facility in facilities:
		if is_instance_valid(fac) and fac.host == f:
			fac.host = null






	if quiet and rule_on("--nofobrelink"):
		var orphans: Array = []
		for o in fobs:
			if is_instance_valid(o) and o.built\
			and (links.get(o.get_instance_id(), {}) as Dictionary).get("to") == f:
				orphans.append(o)
		if not orphans.is_empty():
			_recompute_live()
			for o: Fob in orphans:
				if not is_live(o) and _relink_base(o, not laid):
					_recompute_live()








	if laid:
		_rebake_roads()
	_recompute_live()
	if not quiet:
		fob_lost.emit(f)
	f.queue_free()












func _rebake_roads() -> void :
	if game.arena == null or game.arena.plan == null or game.arena.field == null:
		return
	var plan: TownPlan = game.arena.plan

	plan.roads.resize(_base_roads)


	var mine: Array = []
	mine.append_array(_gate_roads)
	for f in fobs:
		if not is_instance_valid(f):
			continue
		var link: Dictionary = links.get(f.get_instance_id(), {})
		var roads: Array = link.get("roads", [])
		mine.append_array(roads)
	if river != null:
		mine = _painted(mine)
	mine = HillSites.off_rock(mine)
	plan.roads.append_array(mine)





	if RoadField.rebake_off_frame:
		game.arena.field.rebake_owed(plan.roads)
		return
	game.arena.field.bake(plan.roads, game.arena.half)
	game.arena.field.apply_to(game.arena.ground_material())





func _recompute_live() -> void :
	_live.clear()





	for f in fobs:
		if not is_instance_valid(f) or not f.built:
			continue
		var seen: = {}
		var walk: Fob = f
		var ok: = false
		while walk != null and is_instance_valid(walk):
			var wid: = walk.get_instance_id()
			if seen.has(wid):
				break
			seen[wid] = true
			if walk.hp <= 0.0:
				break
			var link: Dictionary = links.get(wid, {})



			if river != null and _wet_cut(link):
				break
			var next = link.get("to", null)







			if typeof(next) == TYPE_NIL:
				ok = true
				break







			if not is_instance_valid(next) or not (next as Fob).built\
			or (next as Fob).team != f.team or not fobs.has(next):
				break
			walk = next
		_live[f.get_instance_id()] = ok


func is_live(f: Fob) -> bool:
	return _live.get(f.get_instance_id(), false)




func articulation_points(team: int) -> Array:
	var out: Array = []
	var carries: = {}
	for f in fobs:
		if not is_instance_valid(f) or f.team != team:
			continue
		var link: Dictionary = links.get(f.get_instance_id(), {})
		var next = link.get("to", null)
		if next != null and is_instance_valid(next):
			carries[(next as Fob).get_instance_id()] = true
	for f in fobs:
		if is_instance_valid(f) and f.team == team\
		and carries.has(f.get_instance_id()):
			out.append(f)
	return out
























const MP_MAX_FORCES: = 100.0

const SIDE: = -2


static var ordering_force: = -1

var fsupply: = {}



var fmen: = {}













static var own_purse_on: bool = not UserArgs.args.has("--oldfrontpurse")







static var fob_owner_on: bool = not UserArgs.args.has("--oldfobshare") and not UserArgs.args.has("--oldfrontpurse")

var camp_purses: = {}
var camp_men: = {}

var camp_spent: = {}
var camp_men_spent: = {}



func camp_who(team: int, force: = -1) -> int:
	if not own_purse_on or force == SIDE or not campaign_rules():
		return -1
	var p: Array = camp_purses.get(team, [])
	if p.size() < 2:
		return -1
	if force >= 0:
		return mini(force, p.size() - 1)
	if ordering_force >= 0:
		return mini(ordering_force, p.size() - 1)
	var cl = game.get("command") if game != null else null
	if cl != null and is_instance_valid(cl) and int(cl.team) == team and not bool(cl.spectating):
		return clampi(int(cl.force), 0, p.size() - 1)
	return -1




func camp_balance(team: int, f: int, men: = false) -> float:
	var p: Array = (camp_men if men else camp_purses).get(team, [])
	if f < 0 or f >= p.size():
		return 0.0
	var by: Dictionary = (camp_men_spent if men else camp_spent).get(team, {})
	return maxf(float(p[f]) - float(by.get(f, 0.0)), 0.0)


func _camp_note(team: int, f: int, amount: float, men: = false) -> void :

	if Net.puppet():
		return
	var book: Dictionary = camp_men_spent if men else camp_spent
	var by: Dictionary = book.get(team, {})
	by[f] = float(by.get(f, 0.0)) + amount
	book[team] = by



func side_balance(team: int) -> float:
	return supply[team] if team >= 0 and team < supply.size() else 0.0








func forces_of(team: int) -> int:
	if campaign_rules() or hunt_rules() or Hunt.on:
		return 1
	if Net.session == null or Net.role == Net.Role.OFF:
		if Net.session != null and team >= 0 and team < Net.session.side_forces.size()\
		and int(Net.session.side_forces[team]) > 1:
			return int(Net.session.side_forces[team])
		if not _stand_in_read:
			_stand_in_read = true
			_stand_in = _parse_stand_in()
		if team >= 0 and team < _stand_in.size():
			return maxi(1, int(_stand_in[team]))
		return 1
	return maxi(1, CampaignUnit.forces_of(team))


static var _stand_in: Array = []
static var _stand_in_read: = false


static func _parse_stand_in() -> Array:
	for a: String in UserArgs.args:
		if a.begins_with("--netforces="):
			var spec: = a.get_slice("=", 1)
			var n: = maxi(1, int(spec.get_slice(",", 0)))
			if n < 2:
				return []
			var m: = n
			if spec.get_slice_count(",") > 1:
				m = maxi(1, int(spec.get_slice(",", 1)))
			return [n, m]
	return []



func split(team: int) -> bool:
	return team >= 0 and team < supply.size() and forces_of(team) > 1



func two_forces() -> bool:
	for t in supply.size():
		if split(t):
			return true
	return false





func purses_of(team: int) -> Array:
	if not split(team):
		return []
	var n: = forces_of(team)
	var p: Array = fsupply.get(team, [])
	if p.size() != n:
		p = []
		for f in n:
			p.append(supply[team] / float(n))
		fsupply[team] = p
	return p





func force_of(team: int, force: = -1) -> int:
	if not split(team):
		return -1
	if force == SIDE:
		return -1
	var n: = forces_of(team)
	if force >= 0:
		return mini(force, n - 1)
	if ordering_force >= 0:
		return mini(ordering_force, n - 1)
	var cl = game.get("command") if game != null else null
	if cl != null and is_instance_valid(cl) and int(cl.team) == team and not bool(cl.spectating):
		return clampi(int(cl.force), 0, n - 1)
	return -1




func _spread(team: int, delta: float) -> void :
	var p: = purses_of(team)
	if p.is_empty():
		return
	if delta >= 0.0:
		for f in p.size():
			p[f] = float(p[f]) + delta / float(p.size())
		return
	var total: = 0.0
	for v in p:
		total += maxf(float(v), 0.0)
	for f in p.size():
		var share: float = (maxf(float(p[f]), 0.0) / total) if total > 0.0 else 1.0 / float(p.size())
		p[f] = maxf(float(p[f]) + delta * share, 0.0)





func mine_now(o) -> bool:
	if ordering_force < 0 or o == null or not is_instance_valid(o):
		return true
	var t = o.get("team")
	if t == null or not split(int(t)):
		return true
	var f = o.get("force")
	return f == null or int(f) == ordering_force



static func mine(game: Node, o) -> bool:
	var sup = game.get("supply") if game != null else null
	return sup == null or not is_instance_valid(sup) or sup.mine_now(o)



static func squad_force(sq) -> int:
	if sq == null or not is_instance_valid(sq):
		return 0
	var lead = sq.get("leader")
	if lead != null and is_instance_valid(lead) and lead.get("body") != null and is_instance_valid(lead.body):
		return int(lead.body.force)
	for m in sq.alive():
		var b = m.body if m is SoldierBrain else m
		if b != null and is_instance_valid(b):
			return int(b.get("force"))
	return 0



func purse_words(team: int) -> String:
	if not split(team):
		return ""
	var parts: = PackedStringArray()
	for v in purses_of(team):
		parts.append("%.0f" % float(v))
	var own: = ""
	if int(unit_buys.get(team, 0)) > 0:
		own = " own=%d/%d" % [int(unit_buys[team]) - int(shared_buys.get(team, 0)), int(unit_buys[team])]
	return " purses=[%s]%s" % [" ".join(parts), own]


func spend(team: int, amount: float, force: = -1) -> bool:
	if team >= supply.size():
		return false

	if ThreeSides.is_out(team):
		return false

	var cf: = camp_who(team, force)
	if cf >= 0:
		if camp_balance(team, cf) + 0.0005 < amount or supply[team] + 0.0005 < amount:
			return false
		_camp_note(team, cf, amount)
		supply[team] = maxf(supply[team] - amount, 0.0)
		supply_changed.emit(team, supply[team])
		return true
	var f: = force_of(team, force)
	if f >= 0:
		var p: = purses_of(team)
		if float(p[f]) < amount:
			return false
		p[f] = float(p[f]) - amount
	else:
		if supply[team] < amount:
			return false
		if split(team):
			_spread(team, - amount)
	supply[team] -= amount
	supply_changed.emit(team, supply[team])
	return true


func credit(team: int, amount: float, force: = -1) -> void :
	if team >= supply.size():
		return

	if ThreeSides.is_out(team):
		return


	if force >= 0 or (force != SIDE and ordering_force >= 0):
		var cf: = camp_who(team, force)
		if cf >= 0:
			_camp_note(team, cf, - amount)
			supply[team] += amount
			supply_changed.emit(team, supply[team])
			return
	var f: = force_of(team, force)
	if f >= 0:
		var p: = purses_of(team)
		p[f] = float(p[f]) + amount
	elif split(team):
		_spread(team, amount)
	supply[team] += amount
	supply_changed.emit(team, supply[team])








var earned: = {}



func earned_total(team: int) -> float:
	return float(earned.get(team, 0.0))




func balance(team: int, force: = -1) -> float:
	if team < 0 or team >= supply.size():
		return 0.0

	var cf: = camp_who(team, force)
	if cf >= 0:
		return camp_balance(team, cf)
	var f: = force_of(team, force)
	if f >= 0:
		return float(purses_of(team)[f])
	return supply[team]














signal manpower_changed(team: int, men: float)


var manpower: Array[float] = []

var men_lost: = {}

var men_bought: = {}

var men_back: = {}

var points: CapturePoints = null

var rts_conquest: RtsConquest = null
static var _mp_off: = -1




static func manpower_enabled() -> bool:
	if _mp_off < 0:
		_mp_off = 1 if UserArgs.args.has("--nomanpower") else 0
	return _mp_off == 0










static func men_for(trainer: int, unit: int) -> int:
	match trainer:
		Facility.Kind.BARRACKS:

			if SQUAD_CARDS.is_unit(unit):
				return SQUAD_CARDS.men_of_unit(unit)
			return 2 if unit == SoldierClass.Kind.MORTAR or unit == SoldierClass.Kind.ATGM\
			or unit == SoldierClass.Kind.SNIPER else 1
		Facility.Kind.MEDIC_TENT:
			return 1
		Facility.Kind.FACTORY:
			if unit == Vehicle.Kind.TRUCK or unit == Vehicle.Kind.AMMO\
			or unit == Vehicle.Kind.RADAR:
				return 0


			if unit == MECH_UNIT:
				return int(VehicleCrew.MEN_OF[Vehicle.Kind.BMP]) + MECH_SQUAD.MIN_MEN

			if unit == Vehicle.Kind.JEEP:
				return int(VehicleCrew.MEN_OF[unit]) + Vehicle.JEEP.TEAM.size()
			if unit < 0 or unit >= VehicleCrew.MEN_OF.size():
				return 0
			return int(VehicleCrew.MEN_OF[unit])
		Facility.Kind.HELIPAD:
			if not aircraft_unit(unit):
				return 0
			return int(VehicleCrew.MEN_OF[unit])
	return 0



static func men_for_tool(t: int) -> int:
	if t < 0 or t >= CommandLayer.TOOL_TRAINER.size():
		return 0
	var trainer: = int(CommandLayer.TOOL_TRAINER[t])
	if trainer < 0:
		return 0
	return men_for(trainer, int(CommandLayer.TOOL_UNIT[t]))


func men(team: int, force: = -1) -> float:
	if team < 0 or team >= manpower.size():
		return 0.0

	var cf: = camp_who(team, force)
	if cf >= 0 and (camp_men.get(team, []) as Array).size() > cf:
		return camp_balance(team, cf, true)


	var f: = force_of(team, force)
	if f >= 0:
		var p: = men_pools_of(team)
		if f < p.size():
			return float(p[f])
	return manpower[team]




func men_pools_of(team: int) -> Array:
	if not split(team) or team >= manpower.size():
		return []
	var n: = forces_of(team)
	var p: Array = fmen.get(team, [])
	if p.size() != n:
		p = []
		for f in n:
			p.append(manpower[team] / float(n))
		fmen[team] = p
	return p



func _men_cap_force(team: int) -> float:
	return MP_MAX_FORCES / float(maxi(forces_of(team), 1))




func _spread_men(team: int, delta: float) -> void :
	var p: = men_pools_of(team)
	if p.is_empty():
		return
	var cap: = _men_cap_force(team)
	if delta >= 0.0:
		for f in p.size():
			p[f] = maxf(float(p[f]), minf(float(p[f]) + delta / float(p.size()), cap))
	else:
		var total: = 0.0
		for v in p:
			total += maxf(float(v), 0.0)
		for f in p.size():
			var share: float = (maxf(float(p[f]), 0.0) / total) if total > 0.0 else 1.0 / float(p.size())
			p[f] = maxf(float(p[f]) + delta * share, 0.0)
	var sum: = 0.0
	for v in p:
		sum += float(v)
	manpower[team] = sum





func men_max(team: int, force: = -1) -> float:
	if two_forces():

		if force_of(team, force) >= 0:
			return _men_cap_force(team)
		return MP_MAX_FORCES
	return maxf(RtsSettings.i().mp_max * Faction.manpower(Game.faction_of(team)).z, 1.0)




func men_base_rate(team: int) -> float:
	var share: = Faction.manpower(Game.faction_of(team)).y
	var match_s: = float(game.get("_round_t")) if game != null and is_instance_valid(game) else 0.0
	return SkirmishBalance.men_rate(maxf(RtsSettings.i().mp_refill, 0.0) * share, share, match_s)



func point_rate(team: int) -> float:



	if points == null or campaign_rules():
		return 0.0

	return points.held_worth(team) * point_bonus_each()










func village_share() -> float:
	if game == null or game.arena == null or not bool(game.arena.get("is_villages"))\
	or towns.is_empty():
		return 1.0
	return clampf(3.0 / float(towns.size()), 0.0, 1.0)






func towns_posted() -> bool:
	if points == null or game == null or game.arena == null or towns.is_empty():
		return false
	if bool(game.arena.get("is_villages")):
		return true

	var n: = 0
	for p in points.points:
		if p.town >= 0:
			n += 1
	return n >= towns.size()





func posted_towns() -> Dictionary:

	var f: = Engine.get_physics_frames()
	if f == _posted_f:
		return _posted
	_posted_f = f
	_posted = {}
	if points == null or towns.is_empty():
		return _posted
	if towns_posted():
		for i in towns.size():
			_posted[i] = true
		return _posted
	for p in points.points:
		if p.town >= 0:
			_posted[int(p.town)] = true
	return _posted


var _posted: = {}
var _posted_f: = -1



func town_posted(i: int) -> bool:
	return posted_towns().has(i)




func town_bonus_each() -> float:
	return maxf(RtsSettings.i().town_bonus, 0.0) * village_share()







const TOWN_STEPS: = [1.0, 2.0 / 3.0, 1.0 / 3.0]
static var old_town_bonus: = UserArgs.args.has("--oldtownbonus")



func towns_bonus(n: float) -> float:
	var b: = maxf(RtsSettings.i().town_bonus, 0.0)
	var x: = maxf(n, 0.0) * village_share()
	if old_town_bonus:
		return b * x
	var out: = 0.0
	var k: = 0
	while x > 0.0001:
		var part: = minf(x, 1.0)
		out += b * float(TOWN_STEPS[mini(k, TOWN_STEPS.size() - 1)]) * part
		x -= part
		k += 1
	return out




func town_step(k: int) -> float:
	if k <= 0:
		return 0.0
	return towns_bonus(float(k)) - towns_bonus(float(k - 1))




func point_bonus_each() -> float:
	return maxf(RtsSettings.i().mp_point_bonus, 0.0) * village_share()




func point_bonus_text() -> String:
	var v: = point_bonus_each()
	if absf(v - roundf(v)) < 0.05:
		return "%d" % roundi(v)
	return "%.1f" % v






func _mirror_towns(step: float) -> void :
	var by: = {}
	for p in points.points:
		if p.town < 0 or p.town >= towns.size():
			continue
		if not by.has(p.town):
			by[p.town] = []
		(by[p.town] as Array).append(p)
	for ti in by:
		var t: Town = towns[ti]
		var was: = t.holder
		var ps: Array = by[ti]
		if ps.size() == 1:
			var p = ps[0]
			t.holder = p.holder
			t.capture_team = p.capture_team
			t.capture_t = p.capture_t
			t.present = p.present
			t.seen = p.seen
		else:
			_mirror_many(t, ps)
		if t.holder >= 0:
			town_seconds[t.holder] = float(town_seconds.get(t.holder, 0.0)) + step
		if t.holder != was:
			_on_town_taken(t, was)
		_refresh_town_label(t)






func _mirror_many(t: Town, ps: Array) -> void :
	var holder: int = ps[0].holder
	var present: = {}
	var seen: = {}
	var taker: = -1
	var clock: = 0.0
	for p in ps:
		if int(p.holder) != holder:
			holder = -1
		for team in p.present:
			present[team] = int(present.get(team, 0)) + int(p.present[team])
		for team in p.seen:
			if bool(p.seen[team]):
				seen[team] = true
	for p in ps:
		if int(p.capture_team) >= 0 and int(p.capture_team) != holder and float(p.capture_t) > clock:
			taker = int(p.capture_team)
			clock = float(p.capture_t)
	t.holder = holder
	t.capture_team = taker
	t.capture_t = clock
	t.present = present
	t.seen = seen


func men_rate(team: int) -> float:
	return men_base_rate(team) + point_rate(team)


func has_men(team: int, n: int, force: = -1) -> bool:
	if n <= 0 or not manpower_enabled():
		return true
	return men(team, force) + 0.0001 >= float(n)


func spend_men(team: int, n: int, force: = -1) -> bool:
	if n <= 0 or not manpower_enabled():
		return true
	if team < 0 or team >= manpower.size():
		return false

	var cfm: = camp_who(team, force)
	if cfm >= 0 and (camp_men.get(team, []) as Array).size() > cfm:
		if camp_balance(team, cfm, true) + 0.0001 < float(n) or manpower[team] + 0.0001 < float(n):
			return false
		_camp_note(team, cfm, float(n), true)
		manpower[team] = maxf(manpower[team] - float(n), 0.0)
		men_bought[team] = int(men_bought.get(team, 0)) + n
		manpower_changed.emit(team, manpower[team])
		return true

	var f: = force_of(team, force)
	if f >= 0:
		var p: = men_pools_of(team)
		if f >= p.size() or float(p[f]) + 0.0001 < float(n):
			return false
		p[f] = maxf(float(p[f]) - float(n), 0.0)
		manpower[team] = maxf(manpower[team] - float(n), 0.0)
	else:
		if manpower[team] + 0.0001 < float(n):
			return false
		if split(team) and not campaign_rules():
			_spread_men(team, - float(n))
		else:
			manpower[team] = maxf(manpower[team] - float(n), 0.0)
	men_bought[team] = int(men_bought.get(team, 0)) + n
	manpower_changed.emit(team, manpower[team])
	return true




func credit_men(team: int, n: float, force: = -1) -> void :
	if n <= 0.0 or not manpower_enabled() or team < 0 or team >= manpower.size():
		return



	var cap: float = INF if campaign_rules() else men_max(team)

	if split(team) and not campaign_rules():
		var f: = force_of(team, force)
		if f >= 0:
			var p: = men_pools_of(team)
			var before: = float(p[f])
			p[f] = maxf(before, minf(before + n, _men_cap_force(team)))
			manpower[team] += float(p[f]) - before
		else:
			_spread_men(team, n)
		manpower_changed.emit(team, manpower[team])
		return
	manpower[team] = maxf(manpower[team], minf(manpower[team] + n, cap))
	manpower_changed.emit(team, manpower[team])




func men_eta(team: int, n: int) -> float:
	var short: = float(n) - men(team)
	if short <= 0.0:
		return 0.0
	var r: = men_rate(team)
	if r <= 0.0:
		return INF
	return short / r * 60.0



func note_man_lost(team: int) -> void :
	men_lost[team] = int(men_lost.get(team, 0)) + 1




func men_summary(team: int) -> String:
	if not manpower_enabled() or team < 0 or team >= manpower.size():
		return ""
	return " pool=%d/%d+%.1f lost=%d back=%d%s" % [int(men(team)), int(men_max(team)), 
		men_rate(team), int(men_lost.get(team, 0)), int(men_back.get(team, 0)), 
		(" pts=%d" % points.held(team)) if points != null else ""]





func _tick_manpower(step: float) -> void :
	if not manpower_enabled():
		return



	if campaign_rules():
		return
	for team in manpower.size():

		if split(team):
			var p: = men_pools_of(team)
			var cap_f: = _men_cap_force(team)
			var rate: = men_rate(team) * step / 60.0
			var was_s: = manpower[team]
			var sum: = 0.0
			for f in p.size():
				var v: = float(p[f])
				if v < cap_f:
					v = minf(v + rate, cap_f)
				p[f] = v
				sum += v
			manpower[team] = sum
			if int(sum) != int(was_s):
				manpower_changed.emit(team, sum)
			continue
		var cap: = men_max(team)
		var was: = manpower[team]

		var now: = minf(was + men_rate(team) * step / 60.0, cap) if was < cap\
		else (was if SkirmishBalance.list_on() else cap)
		if not is_equal_approx(now, was):
			manpower[team] = now
			if int(now) != int(was):
				manpower_changed.emit(team, now)




func _physics_process(delta: float) -> void :
	if game == null or game.match_over:
		return

	if not Outpost.live.is_empty() and not Net.puppet():
		Outpost.tick_all(game, delta)
	_t += delta
	if _t < TICK:
		return
	var step: = _t
	_t = 0.0

	for i in range(fobs.size() - 1, -1, -1):
		if not is_instance_valid(fobs[i]):
			fobs.remove_at(i)
	for f in fobs:
		f.tick(step, is_live(f))
	_tick_ammo_trucks()
	DiggerBook.tick(self)
	_tick_calls(step)
	for i in range(facilities.size() - 1, -1, -1):
		if not is_instance_valid(facilities[i]):
			facilities.remove_at(i)
	for fac in facilities:
		fac.tick(step)

	for t in cfg.teams:
		for q in quarters(t):
			q.tick(step)
	var ct: int = game._prof_begin() if game.has_method("_prof_begin") else 0
	_tick_capture(step)
	if game.has_method("_prof_end"):
		game._prof_end(&"fob_capture", ct)
	var tt: int = game._prof_begin() if game.has_method("_prof_begin") else 0
	_tick_towns(step)
	if game.has_method("_prof_end"):
		game._prof_end(&"town_hold", tt)



	var pt: int = game._prof_begin() if game.has_method("_prof_begin") else 0
	if points != null:
		points.tick(step)


		if towns_posted() or not posted_towns().is_empty():
			_mirror_towns(step)


	if rts_conquest != null:
		rts_conquest.tick(step)
	_tick_manpower(step)

	preload("res://scripts/ai/squad_refill.gd").tick(game, self, step)
	if game.has_method("_prof_end"):
		game._prof_end(&"point_hold", pt)
	if not survival_rules() and not campaign_rules() and not hunt_rules():

		if not _road_owed.is_empty():
			_tick_road_retry(step)
		_tick_runs(step)


	if river != null:
		_cross_t += step
		if _cross_t >= CROSS_POLL:
			_cross_t = 0.0
			var rt: int = game._prof_begin() if game.has_method("_prof_begin") else 0
			if river.signature() != _cross_sig:
				on_crossings_changed()
			if game.has_method("_prof_end"):
				game._prof_end(&"river_roads", rt)
































const CAPTURE_DRAIN: = 2.0





static func base_capture_time() -> float:
	var s: = RtsSettings.i()
	return maxf(s.fob_capture_time if rule_on("--nofobdefend") else s.capture_time, 1.0)


func _tick_capture(step: float) -> void :
	var men = game.get("soldiers")
	if men == null:
		return



	var defend: = rule_on("--nofobdefend")
	var halting: = Fob.crew_on()
	var live: Array[Fob] = []
	var cx: = PackedFloat32Array()
	var cz: = PackedFloat32Array()
	var sites: Array[Fob] = []
	var sx: = PackedFloat32Array()
	var sz: = PackedFloat32Array()
	for f in fobs:
		if not is_instance_valid(f) or f.hp <= 0.0:
			continue
		if f.built:
			live.append(f)
			cx.append(f.global_position.x)
			cz.append(f.global_position.z)
		elif f.site_cell.x > -9000:
			sites.append(f)
			sx.append(f.global_position.x)
			sz.append(f.global_position.z)
	for f in sites:
		f.builders = f.count_builders()
	if live.is_empty() and (sites.is_empty() or not halting):
		for f in sites:
			f.set_halted(false)
		return
	var r: = Fob.CAPTURE_REACH
	var dr2: = Fob.DEFEND_R * Fob.DEFEND_R
	var hr2: = Fob.HALT_R * Fob.HALT_R
	var inside: Array[Dictionary] = []
	for i in live.size():
		inside.append({})
	var near: = PackedInt32Array()
	near.resize(live.size())
	var threat: = PackedByteArray()
	threat.resize(sites.size())
	for s in men:
		if s.dead or s.downed or s.surrendered or s.stowed():
			continue
		var p: Vector3 = s.global_position
		var counted: = false
		for i in live.size():
			var dx: = absf(p.x - cx[i])
			var dz: = absf(p.z - cz[i])



			if not counted and dx <= r and dz <= r\
			and (live[i].dug == null or not live[i].dug.built or live[i].dug.contains(p, 0.3))\
			and (live[i].hesco == null or not live[i].hesco.built or live[i].hesco.contains(p, 0.3)):
				var by: Dictionary = inside[i]
				by[s.team] = int(by.get(s.team, 0)) + 1
				counted = true
			if s.team == live[i].team and dx * dx + dz * dz <= dr2:
				near[i] += 1
		if halting:
			for j in sites.size():
				if s.team != sites[j].team and threat[j] == 0:
					var ex: = p.x - sx[j]
					var ez: = p.z - sz[j]
					if ex * ex + ez * ez <= hr2:
						threat[j] = 1
	if halting and not sites.is_empty():

		for v: Vehicle in game.vehicles:
			if not is_instance_valid(v) or v.dead or v.is_soft_skin():
				continue
			var q: = v.global_position
			for j in sites.size():
				if v.team != sites[j].team and threat[j] == 0:
					var ex: = q.x - sx[j]
					var ez: = q.z - sz[j]
					if ex * ex + ez * ez <= hr2:
						threat[j] = 1
	for j in sites.size():
		sites[j].set_halted(halting and threat[j] != 0)
	var need: = base_capture_time()
	for i in live.size():
		var f: Fob = live[i]

		if f.invulnerable:
			f.capture_team = -1
			f.capture_t = 0.0
			f.contested = false
			f.defenders = near[i]
			continue
		var by: Dictionary = inside[i]
		f.defenders = near[i]


		var owners: = near[i] if defend else int(by.get(f.team, 0))
		var taker: = -1
		var most: = 0
		for t in by:
			if int(t) != f.team and int(by[t]) > most:
				most = int(by[t])
				taker = int(t)
		f.contested = taker >= 0 and owners > 0
		if taker >= 0 and owners == 0:
			if f.capture_team != taker:


				f.capture_team = taker
				f.capture_t = 0.0
			f.capture_t += step
			if f.capture_t >= need:
				capture_fob(f, taker)
		elif taker < 0 and f.capture_t > 0.0:
			f.capture_t = maxf(f.capture_t - step * CAPTURE_DRAIN, 0.0)
			if f.capture_t <= 0.0:
				f.capture_team = -1


















func capture_fob(f: Fob, team: int) -> void :
	if UserArgs.args.has("--nettest-posttake") and is_instance_valid(f) and f.post:
		print("[nettest] capture_fob asked: built %s hp %.0f side %d for %d, puppet %s" % [str(f.built), f.hp, f.team, team, str(Net.puppet())])
	if not is_instance_valid(f) or not f.built or f.hp <= 0.0 or f.team == team:
		return
	if NetWorks.outer(game):
		NetWorks.root(game, capture_fob.bind(f, team), [NetWorks.Ev.CAPTURE, f, team])
		return



	if f.post:
		if UserArgs.args.has("--nettest-posttake"):
			print("[nettest] capture_fob: a post, its body %s, its side %d, for %d" % [str(f.outpost != null), f.team, team])
		if f.outpost != null:
			var post_force: int = _force_in(f, team) if not _side_owns(team) else -1
			OutpostFight.took(f.outpost, team)
			if f.team == team:
				f.force = post_force
		return
	var old: = f.team
	var id: = f.get_instance_id()
	var its_runs: Array = _runs.get(id, [])
	if not LorryRehome.on:
		for run in its_runs:
			if is_instance_valid(run.get("truck")):
				(run.truck as Vehicle).stop()
	_runs.erase(id)
	if old >= 0 and old < extra_trucks.size():
		extra_trucks[old] = maxi(extra_trucks[old] - fob_trucks(f), 0)
	_fob_trucks.erase(id)

	LorryRehome.hand_on(self, f, its_runs, old, f.force)
	for fac: Facility in facilities:
		if is_instance_valid(fac) and fac.host == f:
			fac.host = null
	f.change_team(team)



	f.force = _force_in(f, team) if not _side_owns(team) else -1

	if fob_owner_on:
		var takers: = _camp_force_in(f, team)
		if takers >= 0:
			f.set_meta(&"camp_owner", takers)
		elif f.has_meta(&"camp_owner"):
			f.remove_meta(&"camp_owner")




	links[id] = {"to": _nearest_node(f.global_position, team, f), "roads": []}
	_rebake_roads()
	on_fob_built(f)
	print("[rts] %s took %s's base at (%d,%d)" % [Game.TEAM_NAME[team], 
		Game.TEAM_NAME[old], roundi(f.global_position.x), roundi(f.global_position.z)])
	fob_captured.emit(f, old)
	if game.has_method("on_fob_captured"):
		game.on_fob_captured(f, old)









func _side_owns(team: int) -> bool:
	if not split(team) or game == null or not game.has_method("human_team"):
		return false
	return not bool(game.human_team(team))









var unit_buys: = {}
var shared_buys: = {}
var _unit_turn: = {}


func _unit_payer(team: int, cost: float) -> Vector2i:
	var f: = force_of(team)
	if f >= 0 or ordering_force >= 0 or not _side_owns(team):
		return Vector2i(f, f)
	var n: = forces_of(team)
	var men: Array = []
	men.resize(n)
	men.fill(0)
	for s in game.soldiers:
		if is_instance_valid(s) and not s.dead and int(s.team) == team:
			men[clampi(int(s.force), 0, n - 1)] += 1
	for fac in facilities:
		if not is_instance_valid(fac) or fac.team != team:
			continue
		for i in mini(fac.queue.size(), fac.queue_force.size()):
			if int(fac.queue_force[i]) >= 0:
				men[clampi(int(fac.queue_force[i]), 0, n - 1)] += men_for(fac.kind, int(fac.queue[i]))
	var turn: = int(_unit_turn.get(team, 0)) % n
	var want: = turn
	for k in n:
		var kk: = (turn + k) % n
		if int(men[kk]) < int(men[want]):
			want = kk
	_unit_turn[team] = (want + 1) % n
	unit_buys[team] = int(unit_buys.get(team, 0)) + 1
	var p: = purses_of(team)
	if float(p[want]) >= cost:
		return Vector2i(want, want)
	for k in n:
		if k != want and float(p[k]) >= cost:
			return Vector2i(k, k)
	shared_buys[team] = int(shared_buys.get(team, 0)) + 1
	return Vector2i(SIDE, want)





func _camp_force_in(f: Fob, team: int) -> int:
	if game == null or (camp_purses.get(team, []) as Array).size() < 2:
		return -1
	var count: = {}
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead or s.retired or int(s.team) != team\
		or not f.in_capture_zone(s.global_position):
			continue
		count[int(s.force)] = int(count.get(int(s.force), 0)) + 1
	var best: = -1
	var best_n: = 0
	for k in count:
		if int(count[k]) > best_n:
			best_n = int(count[k])
			best = int(k)
	return best


func _force_in(f: Fob, team: int) -> int:
	if not split(team) or game == null:
		return -1
	var count: = {}
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead or s.retired or int(s.team) != team\
		or not f.in_capture_zone(s.global_position):
			continue
		count[int(s.force)] = int(count.get(int(s.force), 0)) + 1
	var best: = -1
	var best_n: = 0
	for k in count:
		if int(count[k]) > best_n:
			best_n = int(count[k])
			best = int(k)
	return best















const TOWN_BONUS: = 0.3












const TOWN_REACH: = 14.0



const TOWN_SIGHT: = 46.0


const WORLD_TAGS: = preload("res://scripts/ui/world_tags.gd")


const TOWN_LABEL_LIFT: = 9.0








class Town:
	var index: = 0

	var at: = Vector3.ZERO

	var centre: = Vector3.ZERO
	var radius: = 0.0


	var holder: = -1

	var capture_team: = -1
	var capture_t: = 0.0

	var present: = {}



	var seen: = {}

	var tag: Array = []
	var tag_bar: = Color(0.0, 0.0, 0.0, 0.0)
	var label: Label3D = null

	var flag: TownFlag = null

	var flag_box: = -1

	func sees(team: int) -> bool:
		return bool(seen.get(team, false))


	func being_taken() -> bool:
		return capture_team >= 0 and capture_team != holder and capture_t > 0.0


	func capture_left() -> float:
		return maxf(RtsSettings.i().capture_time - capture_t, 0.0)




var towns: Array = []



var town_seconds: = {}


signal town_taken(index: int, team: int, from_team: int)





func _build_towns() -> void :
	for t in towns:
		if t.label != null and is_instance_valid(t.label):
			t.label.queue_free()
		if t.flag != null and is_instance_valid(t.flag):
			t.flag.queue_free()
	towns.clear()
	town_seconds.clear()
	if game == null or game.arena == null or game.arena.plan == null:
		return



	if UserArgs.args.has("--notowns"):
		return
	var plan = game.arena.plan
	var n: int = mini(plan.towns.size(), plan.squares.size())
	for i in n:
		var t: = Town.new()
		t.index = i
		var sq: Vector3 = plan.squares[i]
		t.at = Vector3(sq.x, 0.0, sq.z)
		t.centre = plan.towns[i]
		t.radius = float(plan.radius[i]) if i < plan.radius.size() else 0.0
		towns.append(t)
		_refresh_town_label(t)
		_raise_flag(t)




	var farm = plan.get("farm")
	if farm is OneMapPlan and SandboxGround.rts_front(cfg):
		for st: Array in (farm as OneMapPlan).stamps:
			var v: VillagePlan = st[0]
			var o: Vector2 = st[1]
			var t: = Town.new()
			t.index = towns.size()
			var sq: Vector2 = v.square_at + o
			t.at = Vector3(sq.x, 0.0, sq.y)
			t.centre = Vector3(v.centre.x + o.x, 0.0, v.centre.y + o.y)
			t.radius = v.radius
			towns.append(t)
			_refresh_town_label(t)
			_raise_flag(t)





func _town_unflagged(t: Town) -> bool:
	if game == null or not OneMapFlags.rts_posts(game):
		return false
	var p: = OneMapFlags.plan_of(game)
	if p == null:
		return false
	for site in p.flag_sites:
		if int(site.town) == t.index:
			return false
	return true









static var one_flag_on: = not UserArgs.args.has("--olddoubleflag")
const DOUBLE_FLAG_R: = 26.0

static var doubled_flags: = 0


func _one_flag_a_square() -> void :
	if not one_flag_on or points == null or not is_instance_valid(points) or game == null or game.arena == null:
		return
	for t: Town in towns:
		if t.flag == null or not is_instance_valid(t.flag):
			continue
		var fp: Vector3 = t.flag.position
		for p in points.points:
			if p == null or p.post == null or not is_instance_valid(p.post):
				continue
			if int(p.town) >= 0 and int(p.town) != t.index:
				continue
			var pp: Vector3 = p.post.global_position
			if Vector2(pp.x - fp.x, pp.z - fp.z).length() > DOUBLE_FLAG_R:
				continue
			p.town = t.index
			t.flag.queue_free()
			t.flag = null
			if t.flag_box >= 0:
				var r: Rect2 = game.arena.remove_box(t.flag_box)
				Sandbags.announce(game, r.grow(1.0), PackedInt32Array([t.flag_box]))
				t.flag_box = -1
			doubled_flags += 1
			print("[flags] town %d: its pole stood %.0f m from a post's flag; the post flies for it" % [t.index, 
				Vector2(pp.x - fp.x, pp.z - fp.z).length()])
			break
	_posted_f = -1




const FLAG_OFF: = 7.0







func _raise_flag(t: Town) -> void :
	if not TownFlag.enabled or game == null or game.arena == null:
		return




	if CapturePoints.posts_take_towns(game) and not _town_unflagged(t):
		return
	var at: = _flag_spot(t)
	var f: = TownFlag.new()
	add_child(f)

	f.position = at
	var snowy: bool = game.cfg != null and game.cfg.style == MatchConfig.Style.SNOW
	f.build(Weather.dir(), snowy)
	t.flag = f
	var side: = TownFlag.PLINTH
	var id: int = game.arena.add_box(at, Vector3(side, TownFlag.PLINTH_H, side), null, 
		{"dress": false, "slots": false, "sight": false})
	t.flag_box = id
	if id >= 0:
		var foot: = Rect2(at.x - side * 0.5, at.z - side * 0.5, side, side)
		Sandbags.announce(game, foot.grow(1.0), PackedInt32Array([id]))




func _flag_spot(t: Town) -> Vector3:
	for d: Vector3 in [Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(0, 0, 1), 
			Vector3(-1, 0, 0)]:
		for off: float in [FLAG_OFF, FLAG_OFF - 2.5]:
			var p: Vector3 = t.at + d * off
			if game.arena.solids_near(p + Vector3(0, 0.5, 0), 1.8, 0.1).is_empty():
				return p
	return t.at



func _sync_flags() -> void :
	var need: float = maxf(RtsSettings.i().capture_time, 1.0)
	for t: Town in towns:
		if t.flag == null or not is_instance_valid(t.flag):
			continue
		var st: = flag_state(t.holder, t.capture_team, t.capture_t, need)
		t.flag.set_state(int(st[0]), float(st[1]))






static func flag_state(holder: int, taker: int, clock: float, need: float) -> Array:
	var f: = clampf(clock / maxf(need, 0.001), 0.0, 1.0)
	if holder >= 0:
		if taker >= 0 and taker != holder and clock > 0.0:
			return [holder, 1.0 - f]
		return [holder, 1.0]
	if taker >= 0 and clock > 0.0:
		return [taker, f]
	return [-1, 0.0]




func town_word() -> String:
	if game != null and game.arena != null and game.arena.plan != null\
	and (game.arena.plan.farm is VillagePlan or bool(game.arena.get("is_villages"))):

		return "TOWN" if game.arena.plan.farm is OneMapPlan else "VILLAGE"
	return "TOWN"



func towns_held(team: int) -> int:
	var n: = 0
	for t in towns:
		if t.holder == team:
			n += 1
	return n





func town_mul(team: int) -> float:
	return 1.0 + towns_bonus(float(towns_held(team)))




func town_note(team: int) -> String:
	var n: = towns_held(team)
	if n <= 0:
		return ""
	var pct: = roundi((town_mul(team) - 1.0) * 100.0)
	if n == 1:
		return "+%d%% %s" % [pct, town_word()]
	return "+%d%% %d %sS" % [pct, n, town_word()]














func town_state(team: int) -> Dictionary:
	var out: = {"towns": towns.size(), "held": 0, "theirs": 0, "word": town_word(), 
		"pct": roundi(town_step(towns_held(team) + 1) * 100.0), 
		"event": "", "left": 0}
	var best: = 0
	for t in towns:
		if t.holder == team:
			out["held"] = int(out["held"]) + 1
		elif t.holder >= 0:
			out["theirs"] = int(out["theirs"]) + 1
		if not t.sees(team) or t.capture_team < 0 or t.capture_t <= 0.0:
			continue
		var what: = "TAKING"
		var rank: = 1
		if t.present.size() >= 2:
			what = "CONTESTED"
			rank = 2
		elif t.capture_team == team:
			pass
		elif t.holder == team:
			what = "BEING TAKEN"
			rank = 4
		else:
			what = "ENEMY TAKING"
			rank = 3
		if rank > best:
			best = rank
			out["event"] = what
			out["left"] = int(ceil(t.capture_left()))

	out["total"] = roundi(towns_bonus(float(out["held"])) * 100.0)
	return out



func town_held_s(team: int) -> float:
	return float(town_seconds.get(team, 0.0))



func town_summary(team: int) -> String:
	if towns.is_empty():
		return ""
	return " towns=%d/%d@%.0fs" % [towns_held(team), towns.size(), town_held_s(team)]



func town_on(at: Vector2):
	for t in towns:
		if absf(t.at.x - at.x) < 0.5 and absf(t.at.z - at.y) < 0.5:
			return t
	return null








func _tick_towns(step: float) -> void :
	if towns.is_empty():
		return

	if towns_posted():
		return
	var men = game.get("soldiers")
	if men == null:
		return
	var n: = towns.size()

	var by_post: = posted_towns()
	var present: Array[Dictionary] = []
	var seen: Array[Dictionary] = []
	for i in n:
		present.append({})
		seen.append({})
	var r: = TOWN_REACH
	for s in men:
		if s.dead or s.downed or s.surrendered or s.stowed():
			continue
		var p: Vector3 = s.global_position
		var sight: = TOWN_SIGHT
		if s.cls != null:
			sight = float(s.cls.sight_range)
		for i in n:
			var t: Town = towns[i]
			var dx: float = p.x - t.at.x
			var dz: float = p.z - t.at.z
			if absf(dx) <= r and absf(dz) <= r:
				var by: Dictionary = present[i]
				by[s.team] = int(by.get(s.team, 0)) + 1
			if dx * dx + dz * dz <= sight * sight:
				var eyes: Dictionary = seen[i]
				eyes[s.team] = true
	var need: float = maxf(RtsSettings.i().capture_time, 1.0)
	for i in n:
		if by_post.has(i):
			continue
		var t: Town = towns[i]
		t.present = present[i]
		t.seen = seen[i]
		var was: = t.holder
		var res: = town_rule(t.holder, t.capture_team, t.capture_t, t.present, 
			step, need)
		t.holder = int(res[0])
		t.capture_team = int(res[1])
		t.capture_t = float(res[2])
		if t.holder >= 0:
			town_seconds[t.holder] = float(town_seconds.get(t.holder, 0.0)) + step
		if t.holder != was:
			_on_town_taken(t, was)
		_refresh_town_label(t)
	_sync_flags()
















static func town_rule(holder: int, taking: int, clock: float, by: Dictionary, 
		step: float, need: float) -> Array:
	var sides: = 0
	var taker: = -1
	for team in by:
		if int(by[team]) <= 0:
			continue
		sides += 1
		if int(team) != holder:
			taker = int(team)
	if sides == 1 and taker >= 0:
		if taking != taker:
			taking = taker
			clock = 0.0
		clock += step
		if clock >= need:
			return [taker, -1, 0.0]
		return [holder, taking, clock]
	if sides >= 2:
		return [holder, taking, clock]
	if clock > 0.0:
		clock = maxf(clock - step * CAPTURE_DRAIN, 0.0)
	if clock <= 0.0:
		taking = -1
		clock = 0.0
	return [holder, taking, clock]





func _on_town_taken(t: Town, old: int) -> void :
	var word: = town_word()

	if t.holder < 0:
		print("[rts] the %s at (%d,%d) is nobody's%s" % [word.to_lower(), roundi(t.at.x), roundi(t.at.z), 
			(" (was %s)" % Game.TEAM_NAME[old % Game.TEAM_NAME.size()]) if old >= 0 else ""])
	else:
		print("[rts] %s took the %s at (%d,%d)%s" % [
			Game.TEAM_NAME[t.holder % Game.TEAM_NAME.size()], word.to_lower(), 
			roundi(t.at.x), roundi(t.at.z), 
			(" from %s" % Game.TEAM_NAME[old % Game.TEAM_NAME.size()]) if old >= 0 else ""])
	if game != null and game.has_method("on_sound"):
		game.on_sound(null, t.at, Game.Sfx.RESUPPLY, false)
	var me: = _ours()

	var pct: = roundi(town_step(towns_held(me) if t.holder == me else towns_held(me) + 1) * 100.0)


	if towns_posted() or town_posted(t.index):
		me = -99
	if t.holder == me:
		announce(t.at, [["+%d%%" % pct, "%s TAKEN" % word, Color(0.35, 0.92, 0.4)]])
	elif old == me:
		announce(t.at, [["-%d%%" % pct, "%s LOST" % word, Color(1.0, 0.34, 0.26)]])
	town_taken.emit(t.index, t.holder, old)












func _refresh_town_label(t: Town) -> void :
	if not _hud_text():
		if t.label != null and is_instance_valid(t.label):
			t.label.visible = false
		return

	if WORLD_TAGS.on:
		_tag_town(t)
		return
	if t.label == null or not is_instance_valid(t.label):
		var l: = Label3D.new()
		l.name = "Town%d" % t.index
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.pixel_size = 0.008
		l.font_size = 64
		l.outline_size = 16
		l.outline_modulate = Color(0.0, 0.0, 0.0, 0.85)
		l.position = t.at + Vector3.UP * TOWN_LABEL_LIFT
		add_child(l)
		t.label = l
	var word: = town_word()
	var text: = word
	var col: = Color(0.86, 0.87, 0.88)
	if t.holder >= 0:
		text = "%s  %s  +%d%%" % [word, Game.TEAM_NAME[t.holder % Game.TEAM_NAME.size()], 
			roundi(town_step(towns_held(t.holder)) * 100.0)]
		col = Game.TEAM_ACCENT[t.holder % Game.TEAM_ACCENT.size()]
	var me: = _ours()
	var watch: bool = (cfg != null and cfg.spectator) or t.sees(me)
	if watch and t.capture_team >= 0 and t.capture_t > 0.0:
		var what: = "TAKING"
		if t.present.size() >= 2:
			what = "CONTESTED"
		elif t.holder == me and t.capture_team != me:
			what = "BEING TAKEN"

		var left: = t.capture_left()
		if towns_posted() or town_posted(t.index):
			left = maxf(RtsSettings.i().point_capture_time - t.capture_t, 0.0)
		text += "\n%s  %ds" % [what, int(ceil(left))]
		col = Game.TEAM_ACCENT[t.capture_team % Game.TEAM_ACCENT.size()]
	if t.label.text != text:
		t.label.text = text
	t.label.modulate = col
	t.label.visible = true






func _tag_town(t: Town) -> void :
	if t.label != null and is_instance_valid(t.label):
		t.label.visible = false
	var dot: = [" · ", Dossier.MUTE]
	var line: Array = [[town_word(), Dossier.INK]]
	t.tag_bar = Color(0.0, 0.0, 0.0, 0.0)
	if t.holder >= 0:
		var acc: Color = Game.TEAM_ACCENT[t.holder % Game.TEAM_ACCENT.size()]
		line.append(dot)
		line.append([Game.TEAM_NAME[t.holder % Game.TEAM_NAME.size()], WORLD_TAGS.side_ink(acc)])
		line.append(dot)
		line.append(["+%d%%" % roundi(town_step(towns_held(t.holder)) * 100.0), Dossier.INK])
		t.tag_bar = Color(acc, 0.95)
	var lines: Array = [line]
	var me: = _ours()
	var watch: bool = (cfg != null and cfg.spectator) or t.sees(me)
	if watch and t.capture_team >= 0 and t.capture_t > 0.0:
		var what: = "TAKING"
		var col: Color = WORLD_TAGS.side_ink(Game.TEAM_ACCENT[t.capture_team % Game.TEAM_ACCENT.size()])
		if t.present.size() >= 2:
			what = "CONTESTED"
			col = Dossier.WARN
		elif t.holder == me and t.capture_team != me:
			what = "BEING TAKEN"
			col = Dossier.BAD

		var left: = t.capture_left()
		if towns_posted() or town_posted(t.index):
			left = maxf(RtsSettings.i().point_capture_time - t.capture_t, 0.0)
		lines.append([[what, col], dot, ["%d S" % int(ceil(left)), col]])
	t.tag = lines
























func _tick_runs(delta: float) -> void :
	if not _main_lorry_due.is_empty():
		_tick_main_lorry(delta)
	for f in fobs:
		var id: = f.get_instance_id()
		if not _runs.has(id):
			continue

		if ThreeSides.is_out(f.team):
			continue
		var runs: Array = _runs[id]
		_size_runs(f, runs)
		for run: Dictionary in runs:
			_tick_run(f, run, delta)
	if not _going_home.is_empty():
		LorryRehome.tick(self)
	_tick_wrecks(delta)





func on_side_out(team: int) -> void :
	for f in fobs:
		if not is_instance_valid(f) or f.team != team:
			continue
		for run in _runs.get(f.get_instance_id(), []):
			var truck = (run as Dictionary).get("truck")
			if truck != null and is_instance_valid(truck):
				(truck as Vehicle).stop()













func _size_runs(f: Fob, runs: Array) -> void :

	for i in range(runs.size() - 1, -1, -1):
		if (runs[i] as Dictionary).state == Run.LOST:
			runs.remove_at(i)
	var want: = 0 if _lost_own.has(f.get_instance_id()) else 1
	if f.built:
		want += fob_trucks(f)
	while runs.size() < want:
		runs.append(_new_run(runs.size()))
	while runs.size() > want:
		var last: Dictionary = runs[runs.size() - 1]
		if last.state != Run.WAITING:
			break
		runs.remove_at(runs.size() - 1)


func _tick_run(f: Fob, run: Dictionary, delta: float) -> void :
	var truck = run.get("truck")

	LORRY_BACK.tick(self, f, run, delta)
	match run.state:
		Run.WAITING:




			if not is_live(f):
				return

			if BenchBattles.holding:
				return
			run.t -= delta
			if run.t <= 0.0:
				run.truck = _spawn_truck(f)
				run.state = Run.INBOUND if run.truck != null else Run.WAITING
				run.t = RtsSettings.i().delivery_interval
		Run.INBOUND:
			if not is_instance_valid(truck) or (truck as Vehicle).dead:










				if is_instance_valid(truck) and game != null\
				and game.get("rts_commander") != null:
					game.rts_commander.note_lorry_lost(f.team, 
						(truck as Vehicle).global_position, truck)
				_retire_wreck(truck)
				_lose_run(f, run)
			elif not is_live(f) and not _drives_on(f, truck):







				(truck as Vehicle).follow_path(FOB_DOORS.home_by(self, f, (truck as Vehicle).global_position, _haul_home(f)) if river == null
					else _way_back(truck, f, true), true)
				run.state = Run.RETURNING
				run.t = RtsSettings.i().delivery_interval
			elif _at_base(f, run, truck as Vehicle, delta):
				(truck as Vehicle).stop()
				run.state = Run.UNLOADING
				run.t = UNLOAD_TIME
		Run.UNLOADING:


			if is_instance_valid(truck) and LORRY_RIDE.keeps(truck, f.global_position):
				run.t = maxf(float(run.t), 0.25)
			run.t -= delta
			if run.t <= 0.0:
				_deliver(f)
				if is_instance_valid(truck):






					var home: = _haul_home(f)
					if river != null and home.size() < 2:


						run["stranded"] = true
					else:

						(truck as Vehicle).follow_path(FOB_DOORS.home_by(self, f, (truck as Vehicle).global_position, home), true)
				run.state = Run.RETURNING

				run.t = RtsSettings.i().delivery_interval
		Run.RETURNING:


			run.t -= delta
			if not is_instance_valid(truck) or (truck as Vehicle).dead:
				_retire_wreck(truck)
				_lose_run(f, run)
			elif bool(run.get("stranded", false)):



				if is_live(f):
					var home: = _haul_home(f)
					if home.size() >= 2:
						(truck as Vehicle).follow_path(FOB_DOORS.home_by(self, f, (truck as Vehicle).global_position, home), true)
						run.erase("stranded")
			elif (truck as Vehicle).global_position.distance_to(
					gates[f.team]) < ARRIVE * 1.6:
				_despawn(truck)
				run.truck = null
				run.state = Run.WAITING




func _at_base(f: Fob, run: Dictionary, truck: Vehicle, delta: float) -> bool:
	var p: = truck.global_position
	if not FOB_DOORS.on:
		return p.distance_to(f.delivery_point()) < ARRIVE

	if not f.road_rect().grow(BASE_NEAR).has_point(Vector2(p.x, p.z)):
		return false
	if FOB_DOORS.gap(f, p) < ARRIVE:
		return true
	if FOB_DOORS.by_side(f, p) and absf(truck._speed) < STAND_V:
		run["by_t"] = float(run.get("by_t", 0.0)) + delta
		return float(run.by_t) >= STAND_S
	run["by_t"] = 0.0
	return false



const BASE_NEAR: = 60.0
const STAND_V: = 0.5
const STAND_S: = 0.8







func _lose_run(f: Fob, run: Dictionary) -> void :
	run.truck = null
	if not lorries_die:
		run.state = Run.WAITING
		run.t = RtsSettings.i().delivery_interval
		return
	run.state = Run.LOST
	var id: = f.get_instance_id()
	var bought: = int(_fob_trucks.get(id, 0))
	if bought > 0:
		_fob_trucks[id] = bought - 1
		if f.team >= 0 and f.team < extra_trucks.size():
			extra_trucks[f.team] = maxi(extra_trucks[f.team] - 1, 0)
	else:
		_lost_own[id] = true
	lorries_lost_total += 1
	_refund_lorry(f, bought > 0)
	lorry_lost.emit(f)
	_check_main_lorry(f)






const REFUND_SHARE: = 0.5
static var refund_on: = not UserArgs.args.has("--nolorryrefund")

var _own_free: = {}

var lorry_refunds: = 0
var lorry_refunded: = 0.0


func _refund_lorry(f: Fob, bought: bool) -> void :
	if not refund_on or Net.puppet() or f == null or not is_instance_valid(f):
		return
	var id: = f.get_instance_id()
	if not bought and _own_free.has(id):
		_own_free.erase(id)
		return
	var amount: = floorf(RtsSettings.i().truck_cost * REFUND_SHARE)
	if amount <= 0.0:
		return
	credit(f.team, amount, f.force if f.force >= 0 else SIDE)
	lorry_refunds += 1
	lorry_refunded += amount
	if f.team == _ours():
		announce(f.global_position + Vector3(0.0, 2.0, 0.0), [["+%d" % int(amount), "LORRY LOST, HALF BACK", 
			Color(0.95, 0.78, 0.36)]])
	if PlayLog.on:
		PlayLog.note("REFUND", "%s +%d for the lorry of the base at %s" % [PlayLog.side(f.team), int(amount), 
			PlayLog.at(f)])



func main_bases() -> Dictionary:
	return _main_fob










static var hq_rebuild_on: = not UserArgs.args.has("--oldhqrebuild")



func hq_due(team: int, force: = -1) -> bool:
	if not hq_rebuild_on:
		return false
	var key: Variant = team if force < 0 else Vector2i(team, force)

	if not _main_fob.has(key):
		key = team
		if not _main_fob.has(key):
			return false
	if _main_alive(key):
		return false
	for f in fobs:
		if is_instance_valid(f) and f.og and f.hp > 0.0 and _same_key(_main_key(f), key):
			return false
	return true



func hq_due_now(team: int) -> bool:
	if not hq_rebuild_on or team < 0:
		return false
	return hq_due(team, force_of(team) if not _side_owns(team) else -1)



func _main_alive(key: Variant) -> bool:
	var m = _main_fob.get(key)
	if not is_instance_valid(m):
		return false
	var mf: = m as Fob
	return mf != null and mf.hp > 0.0 and _same_key(_main_key(mf), key)



static func _same_key(a: Variant, b: Variant) -> bool:
	return typeof(a) == typeof(b) and a == b



func is_main_fob(f: Fob) -> bool:
	return f != null and is_instance_valid(f) and _main_fob.get(_main_key(f)) == f




func _main_key(f: Fob) -> Variant:
	return f.team if f.force < 0 else Vector2i(f.team, f.force)




func main_lorry_due(f: Fob) -> float:
	if f == null or not is_instance_valid(f):
		return -1.0
	return float(_main_lorry_due.get(f.get_instance_id(), -1.0))




func _check_main_lorry(f: Fob) -> void :
	if not main_lorry_on or not lorries_die or not is_main_fob(f):
		return
	var id: = f.get_instance_id()
	if not _lost_own.has(id) or fob_trucks(f) > 0 or _main_lorry_due.has(id):
		return
	_main_lorry_due[id] = MAIN_LORRY_T


func _tick_main_lorry(delta: float) -> void :
	for id in _main_lorry_due.keys():
		var f: Fob = null
		for c in fobs:
			if is_instance_valid(c) and c.get_instance_id() == id:
				f = c
				break

		if f == null or not f.built or f.hp <= 0.0 or not is_main_fob(f)\
		or not _lost_own.has(id):
			_main_lorry_due.erase(id)
			continue
		var left: = float(_main_lorry_due[id]) - delta
		if left > 0.0:
			_main_lorry_due[id] = left
			continue
		_main_lorry_due.erase(id)

		_lost_own.erase(id)

		_own_free[id] = true
		main_lorries_made += 1
		if game != null and game.get("_log") == true:
			print("[supply] %s's main base made its own lorry at (%.0f,%.0f)" % [
				Game.TEAM_NAME[f.team % Game.TEAM_NAME.size()], f.global_position.x, 
				f.global_position.z])
		if PlayLog.on:
			PlayLog.note("MADE", "%s supply lorry, free, out of the main base at %s" % [
				PlayLog.side(f.team), PlayLog.at(f)])
		main_lorry_made.emit(f)





func net_set_lorries(f: Fob, bought: int, own_lost: bool) -> void :
	var id: = f.get_instance_id()
	_fob_trucks[id] = bought
	if own_lost:
		_lost_own[id] = true
	else:
		_lost_own.erase(id)
	if f.team >= 0 and f.team < extra_trucks.size():
		var n: = 0
		for o in fobs:
			if is_instance_valid(o) and o.team == f.team:
				n += int(_fob_trucks.get(o.get_instance_id(), 0))
		extra_trucks[f.team] = n



var lorries_lost_total: = 0
signal lorry_lost(f: Fob)


func _deliver(f: Fob) -> void :



	var plain: = delivery_load(f)
	var gained: = delivery_value(f)


	credit(f.team, gained, f.force if f.force >= 0 else SIDE)
	earned[f.team] = float(earned.get(f.team, 0.0)) + gained



	var before: float = f.ammo
	f.deliver(ammo_for(f))
	if game != null:
		game.on_sound(null, f.global_position, Game.Sfx.RESUPPLY, false)







	if _tally != null and f.team == _ours() and _hud_text():


		var total: = int(round(gained))
		var base_n: = int(round(plain))
		var rows: Array = [["+%d" % base_n, "SUPPLY", DeliveryTally.COL_SUPPLY]]
		if total > base_n:
			rows.append(["+%d" % (total - base_n), town_word(), 
				DeliveryTally.COL_TOWN])


		var crates: = f.crates() - int(floor(before + 0.001))
		if crates > 0:
			rows.append(["+%d" % crates, "AMMO", DeliveryTally.COL_AMMO])
		_tally.add(f.global_position, rows)
	delivered.emit(f, gained)








func _retire_wreck(truck) -> void :
	if truck == null or not is_instance_valid(truck):
		return
	_wrecks.append({"v": truck, "t": WRECK_LINGER})




func _despawn(truck) -> void :
	if truck == null or not is_instance_valid(truck):
		return

	if (truck as Vehicle).bay != null and (truck as Vehicle).bay.aboard() > 0:
		(truck as Vehicle).bay.release_everyone()
	game.vehicles.erase(truck)
	(truck as Vehicle).queue_free()


func _tick_wrecks(delta: float) -> void :
	for i in range(_wrecks.size() - 1, -1, -1):
		var w: Dictionary = _wrecks[i]
		var v = w.v
		if not is_instance_valid(v):
			_wrecks.remove_at(i)
			continue
		w.t -= delta
		if w.t > 0.0:
			continue




		game.expire_wreck(v)
		_wrecks.remove_at(i)


func _spawn_truck(f: Fob) -> Vehicle:
	if game == null:
		return null
	var from: Vector3 = gates[f.team]
	if from == Vector3.INF:
		return null
	var path: = haul_path(f)
	if path.size() < 2:
		return null
	var v: = Vehicle.new()
	v.name = "Truck%d" % f.get_instance_id()
	game.add_child(v)



	var facing: = (path[1] - from).normalized()
	v.setup(game, Vehicle.Kind.TRUCK, f.team, from, facing)

	v.force = maxi(int(f.force), 0)


	v.player = false
	game.vehicles.append(v)


	v.follow_path(path)
	return v
