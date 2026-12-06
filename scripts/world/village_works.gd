class_name VillageWorks
extends FrontWorks























const REAL_EAST: = preload("res://scripts/world/real_east.gd")

const POS_LEN: = Vector2(36.0, 70.0)
const SECOND_POS: = 0.62

const POS_SAP_EVERY: = Vector2(15.0, 26.0)

const FIELD_POS: = 0.7
const FIELD_LEN: = Vector2(20.0, 34.0)
const FOXHOLES: = Vector2i(2, 4)
const FOXHOLE_R: = 1.35

const V_WRECKS: = Vector2i(2, 4)

const BLOCK_OFF: = 6.2

var positions: = 0
var foxholes: = 0


var dropped_nests: Array = []

var nets_dealt: = 0

var _net_teams: = {}
var _v: VillagePlan = null

var _spans: Array = []


func generate(farm: FarmPlan, map_seed: int) -> void :
	_farm = farm
	_v = farm as VillagePlan
	_rng.seed = map_seed ^ 32275
	_fs = clampf(farm.half / MatchConfig.FARM_HALF, 0.35, 1.0)
	runs.clear()
	_grid.clear()
	_spans.clear()
	wire_pts = PackedVector2Array()
	mine_pts = PackedVector2Array()
	trap_pts = PackedVector2Array()
	wire_lines.clear()
	trap_lines.clear()
	net_lines.clear()
	nest_sites.clear()
	dropped_nests = []
	nets_dealt = 0
	_net_teams = {}
	wreck_sites.clear()
	rock_sites.clear()
	positions = 0
	foxholes = 0
	if _v == null:
		return
	for team in 2:
		_dig_side(team)
	_grid.clear()
	_village_wrecks()
	_plan_rocks()
	_grid.clear()




	if REAL_EAST.no_front_guns():
		dropped_nests = nest_sites.duplicate()
		nest_sites.clear()

	if REAL_EAST.position_nets():
		_net_positions(map_seed)


func summary() -> String:
	return "%d positions, %d foxholes: %s; %d wire, %d mines, %d traps, %d guns, %d wrecks, %d rocks, %d nets"\
	%[positions, foxholes, super.summary(), wire_pts.size(), mine_pts.size(), 
		trap_pts.size(), nest_sites.size(), wreck_sites.size(), rock_sites.size(), net_lines.size()]







const NET_SHARE: = 0.85
const NET_LEN: = Vector2(7.0, 12.0)


func _net_positions(map_seed: int) -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = map_seed ^ 20023
	for r: FrontWorks.Run in runs:
		if r.kind != Kind.FIRE or r.closed or r.pts.size() < 3:
			continue
		if rng.randf() > NET_SHARE:
			continue
		var total: = 0.0
		for k in r.pts.size() - 1:
			total += r.pts[k].distance_to(r.pts[k + 1])
		var span: = rng.randf_range(NET_LEN.x, NET_LEN.y)
		if total < span + 5.0:
			continue
		var from: = rng.randf_range(2.5, total - span - 2.5)
		var line: = _stretch_of(r.pts, from, from + span)
		if line.size() >= 2:
			net_lines.append(line)
			_net_teams[net_lines.size() - 1] = r.team
			nets_dealt += 1



func net_team(i: int) -> int:
	return int(_net_teams.get(i, -1))



static func _stretch_of(pts: PackedVector2Array, a: float, b: float) -> PackedVector2Array:
	var out: = PackedVector2Array()
	var d: = 0.0
	for k in pts.size() - 1:
		var p: = pts[k]
		var q: = pts[k + 1]
		var l: = p.distance_to(q)
		if l < 0.0001:
			continue
		if d + l >= a and d <= b:
			if out.is_empty():
				out.append(p.lerp(q, clampf((a - d) / l, 0.0, 1.0)))
			if d + l <= b:
				out.append(q)
			else:
				out.append(p.lerp(q, clampf((b - d) / l, 0.0, 1.0)))
				break
		d += l
	return out


func _dig_side(team: int) -> void :
	var side: = -1.0 if team == 0 else 1.0


	var front: = _farm.n if team == 0 else - _farm.n
	var lns: Array = _v.side_lines(side)
	if lns.is_empty():
		return
	var ln: FarmPlan.Line = lns[0]
	var sgn: = _lat_sign(ln, front)
	var edge: = ln.width * 0.5
	var cross_d: = _v.out_along(ln)
	var want: = 2 if _rng.randf() < SECOND_POS else 1
	var first_dir: = 1.0 if _rng.randf() < 0.5 else -1.0
	var dirs: Array[float] = [first_dir, - first_dir]
	var gun: = true
	var dug: = 0
	for i in want:
		var len: = _rng.randf_range(POS_LEN.x, POS_LEN.y) * (1.0 if i == 0 else 0.72)
		var d0: = 0.0
		var d1: = 0.0
		var placed: = false
		for attempt in 12:
			if cross_d >= 0.0 and attempt < 7:


				var off: = GAP_CLEAR + 8.0 + _rng.randf_range(0.0, 26.0) + float(attempt) * 7.0
				if dirs[i] > 0.0:
					d0 = cross_d + off
					d1 = d0 + len
				else:
					d1 = cross_d - off
					d0 = d1 - len
			else:
				d0 = _rng.randf_range(20.0, maxf(ln.length - len - 20.0, 21.0))
				d1 = d0 + len
			if d0 < 14.0 or d1 > ln.length - 14.0:
				continue
			if _gap_between(ln, d0 - GAP_CLEAR, d1 + GAP_CLEAR):
				continue
			if _taken(ln, d0 - 10.0, d1 + 10.0):
				continue
			placed = true
			break
		if not placed:
			continue
		if not _dig_position(ln, d0, d1, team, front, sgn, gun):
			continue
		gun = false
		dug += 1
		positions += 1
		_spans.append([ln, d0, d1])
		if _rng.randf() < 0.55:
			_wire_short(ln, sgn, edge + _rng.randf_range(WIRE_OUT.x, WIRE_OUT.y), 
				d0 - 4.0, d1 + 4.0)
	if dug > 0:
		_roadblock(ln, front)
	if _rng.randf() < FIELD_POS:
		_dig_field(team, front, ln)


func _taken(ln: FarmPlan.Line, a: float, b: float) -> bool:
	for s: Array in _spans:
		if s[0] == ln and a < float(s[2]) and b > float(s[1]):
			return true
	return false




func _dig_position(ln: FarmPlan.Line, d0: float, d1: float, team: int, 
		front: Vector2, sgn: float, gun: bool) -> bool:
	var base: = sgn * (ln.width * 0.5 - FIRE_SET)
	var rear: = - sgn * (ln.width * 0.5 - 2.4)
	var fire: = _new_run(Kind.FIRE, FIRE_W, team, front)
	_stretch(fire, ln, d0, d1, base, sgn)
	_close(fire)
	if not runs.has(fire):
		return false
	var fires: Array = [fire]
	var mid: = (d0 + d1) * 0.5
	_comms(ln, mid + _rng.randf_range(-6.0, 6.0), base, rear, sgn, team, front, fires)
	var s: = d0 + _rng.randf_range(5.0, 11.0)
	while s < d1 - 5.0:
		_sap(ln, s, base, sgn, team, front, fires)
		s += _rng.randf_range(POS_SAP_EVERY.x, POS_SAP_EVERY.y)
	_grid.clear()
	if gun:
		var edge: = ln.width * 0.5
		for lat: float in [edge + 2.4, edge + 3.6, edge - 1.0]:
			var p: = _farm.line_point(ln, mid + _rng.randf_range(-8.0, 8.0), sgn * lat)
			var back: = p - front * 0.62
			if _inside(p) and not near(p, 2.0) and not near(back, 1.0):
				nest_sites.append([p, front])
				break
	return true



func _wire_short(ln: FarmPlan.Line, sgn: float, out: float, from: float, 
		to: float) -> void :
	var x: = maxf(from, 2.0)
	var stop: = minf(to, ln.length - 2.0)
	var run: = PackedVector2Array()
	while x < stop:
		var at: = _farm.line_point(ln, x, sgn * (out + sin(x * 0.07) * 1.2))
		if _inside(at) and not _farm.gap_at(ln, _farm.line_point(ln, x, 0.0)):
			wire_pts.append(at)
			run.append(at)
		else:
			_close_run(run, wire_lines)
			run = PackedVector2Array()
		x += PITCH
	_close_run(run, wire_lines)





func _roadblock(ln: FarmPlan.Line, front: Vector2) -> void :
	for hit in _v.out_cross:
		var d: = _v.along(ln, hit)
		if hit.distance_to(_farm.line_point(ln, d, 0.0)) > ln.width:
			continue
		var o: Array = _v.nearest_out(hit)
		var od: Vector2 = o[1]
		if od == Vector2.ZERO:
			continue
		var across: = Vector2( - od.y, od.x)
		var ahead: = front * (ln.width * 0.5 + 2.5)
		for k: float in [-1.0, 1.0]:
			var at: Vector2 = hit + ahead + across * (k * BLOCK_OFF)
			if _inside(at):
				trap_pts.append(at)


				var a2: Vector2 = at - across * (k * 1.0)
				var b2: Vector2 = at + across * (k * 5.6)
				if _inside(b2):
					trap_lines.append(PackedVector2Array([a2, b2]))





func _dig_field(team: int, front: Vector2, ln: FarmPlan.Line) -> void :
	var side: = -1.0 if team == 0 else 1.0
	var s_line: = absf(ln.pts[ln.pts.size() / 2].dot(_farm.n)) - ln.width * 0.5 - 22.0
	var s_in: = _v.reach_along(_farm.n * side) + 26.0
	if s_line - s_in < 24.0:
		return
	var along: = _farm.u
	for _attempt in 30:
		var s: = lerpf(s_in, s_line, _rng.randf_range(0.25, 0.85))
		var t: = _rng.randf_range( - _farm.half * 0.7, _farm.half * 0.7)
		var o: = _farm.n * (s * side) + along * t
		var len: = _rng.randf_range(FIELD_LEN.x, FIELD_LEN.y)
		var ok: = true
		for k in 5:
			var q: = o + along * (len * (float(k) / 4.0 - 0.5))
			if not _inside(q) or not _v.field_clear(q, 5.0) or _v.road_distance(q) < 10.0:
				ok = false
				break
		if not ok:
			continue
		var r: = _new_run(Kind.FIRE, FIRE_W, team, front)
		var st: int = Style.SNAKE if _rng.randf() < 0.5 else Style.ZIGZAG
		var put: = func(d: float, lat: float) -> void :
			var q: Vector2 = o + along * (d - len * 0.5) + front * lat
			if not _inside(q):
				return
			if not r.pts.is_empty() and r.pts[r.pts.size() - 1].distance_to(q) < 0.3:
				return
			r.pts.append(q)
		FrontWorks.lay(st, _rng, put, 0.0, len, 0.0, 1.0)
		_close(r)
		if not runs.has(r):
			continue
		for k in 2:
			var d: = len * (0.28 + 0.44 * float(k))
			var start: = o + along * (d - len * 0.5)
			_pit_on(start, start + front * (PIT_R + FIRE_W * 0.5 + 3.2), team, front)
		_grid.clear()
		for _k in _rng.randi_range(FOXHOLES.x, FOXHOLES.y):
			for _tries in 10:
				var q: = o + along * _rng.randf_range( - len * 1.2, len * 1.2)\
				+ front * _rng.randf_range(-16.0, 20.0)
				if _inside(q) and _v.field_clear(q, 3.0) and not near(q, 5.0)\
				and _v.road_distance(q) > 8.0:
					_hole(q, team, front, FOXHOLE_R)
					foxholes += 1
					_grid.clear()
					break
		positions += 1
		return



func _pit_on(start: Vector2, pit: Vector2, team: int, front: Vector2) -> void :
	if not _inside(pit):
		return
	var sp: = _new_run(Kind.SAP, SAP_W, team, front)
	sp.pts = PackedVector2Array([start, pit])
	_settle(sp)
	runs.append(sp)
	_hole(pit, team, front, PIT_R)



func _hole(at: Vector2, team: int, front: Vector2, rad: float) -> void :
	var ring: = _new_run(Kind.PIT, 0.0, team, front)
	ring.closed = true
	var pts: = PackedVector2Array()
	for k in 18:
		var a: = TAU * float(k) / 18.0
		pts.append(at + Vector2(cos(a), sin(a)) * rad)
	ring.pts = pts
	_settle(ring)
	runs.append(ring)





func _village_wrecks() -> void :
	var want: = _rng.randi_range(V_WRECKS.x, V_WRECKS.y)
	var kinds: = [Vehicle.Kind.TANK, Vehicle.Kind.APC, Vehicle.Kind.BMP, Vehicle.Kind.TANK]
	var tries: = 0
	while wreck_sites.size() < want and tries < 240:
		tries += 1
		var side: = -1.0 if _rng.randf() < 0.5 else 1.0
		var lns: Array = _v.side_lines(side)
		var s_out: = _farm.half * 0.8
		if not lns.is_empty():
			var l0: FarmPlan.Line = lns[0]
			s_out = absf(l0.pts[l0.pts.size() / 2].dot(_farm.n)) - l0.width * 0.5 - 14.0
		var s_in: = _v.reach_along(_farm.n * side) + 18.0
		if s_out <= s_in:
			continue
		var p: = _farm.n * (side * _rng.randf_range(s_in, s_out))\
		+ _farm.u * _rng.randf_range( - _farm.half * 0.75, _farm.half * 0.75)
		if not _inside(p) or near(p, 8.0) or not _clear_of(wreck_sites, p, 30.0):
			continue
		if not _v.field_clear(p, 3.0) and _v.road_distance(p) > 2.0:
			continue

		if StreetProps.clear_roads() and _v.road_distance(p) < StreetProps.OFF_ROAD + 2.0:
			continue
		var to_c: = (_v.centre - p).normalized()
		var r: = _rng.randf()
		var yaw: = atan2(to_c.x, to_c.y)\
		+ (PI + (r - 0.07) * 3.0 if r < 0.14 else (r - 0.57) * 1.2)
		wreck_sites.append([p, yaw, kinds[_rng.randi() % kinds.size()]])


func release() -> void :
	super.release()
	_v = null
