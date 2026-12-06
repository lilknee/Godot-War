class_name TunnelMap
extends TacticalMap











































var net: TunnelNet = null
var _surface: TacticalMap = null



const TRAP_STOP_CELLS: = 2



var last_trap_stop: = false

var trap_stops: = 0

var path_refused: = 0
var _route_team: = -1


func setup(n: TunnelNet, surface: TacticalMap) -> void :
	net = n
	_surface = surface
	_sync()




func _sync() -> void :
	if _surface == null or not is_instance_valid(_surface):
		return
	if N != _surface.N or ORIGIN != _surface.ORIGIN:
		N = _surface.N
		CN = _surface.CN
		HN = _surface.HN
		ORIGIN = _surface.ORIGIN
		_bounds = _surface._bounds








func find_path_team(from: Vector3, to: Vector3, team: int) -> PackedVector3Array:
	_route_team = team
	var out: = find_path(from, to)
	_route_team = -1
	return out









































static var old_paths: = UserArgs.args.has("--oldtunnelpaths")










static var end_reach_on: bool = not UserArgs.args.has("--oldtunnelend")

const END_R: = 0.18


const LINE_STEP: = 0.25
const LINE_COARSE: = 1.2








func floor_clear(p: Vector3, r: float) -> bool:
	if net == null:
		return false
	var c: Vector2i = net.cell_of(p)
	var cells: Dictionary = net.cells
	if not cells.has(c):
		return false
	var w: Vector3 = net.centre_of(c)
	var dx: = p.x - w.x
	var dz: = p.z - w.z
	var ax: = absf(dx)
	var az: = absf(dz)
	var face: = TunnelNet.CHANNEL * 0.5
	var hw: = face - r
	if ax <= hw and az <= hw:
		return true
	var sx: = 1 if dx > 0.0 else -1
	var sz: = 1 if dz > 0.0 else -1
	var open_x: bool = cells.has(c + Vector2i(sx, 0))
	var open_z: bool = cells.has(c + Vector2i(0, sz))
	if (ax > hw and not open_x) or (az > hw and not open_z):
		return false
	if open_x and open_z and not cells.has(c + Vector2i(sx, sz)):
		var half: = TunnelNet.CELL * 0.5
		var ex: = maxf(half - ax, 0.0)
		var ez: = maxf(face - az, 0.0)
		if ex * ex + ez * ez < r * r:
			return false
		ex = maxf(face - ax, 0.0)
		ez = maxf(half - az, 0.0)
		if ex * ex + ez * ez < r * r:
			return false
	return true





func line_clear(a: Vector3, b: Vector3, r: float, legs: = false) -> bool:
	var len: = Vector2(b.x - a.x, b.z - a.z).length()
	var coarse: = int(ceil(len / LINE_COARSE))
	for s in range(1, coarse):
		var q: = a.lerp(b, float(s) / float(coarse))
		if not (leg_floor(q, r) if legs else floor_clear(q, r)):
			return false
	var steps: = maxi(int(ceil(len / LINE_STEP)), 1)
	for s in range(0, steps + 1):
		var q2: = a.lerp(b, float(s) / float(steps))
		if not (leg_floor(q2, r) if legs else floor_clear(q2, r)):
			return false
	return true














const LEG_CORNER: = 0.15


func leg_floor(p: Vector3, r: float) -> bool:
	if net == null:
		return false
	var c: Vector2i = net.cell_of(p)
	var cells: Dictionary = net.cells
	if not cells.has(c):
		return false
	var w: Vector3 = net.centre_of(c)
	var dx: = p.x - w.x
	var dz: = p.z - w.z
	var hw: = TunnelNet.CHANNEL * 0.5 - r
	var out_x: = absf(dx) > hw
	var out_z: = absf(dz) > hw
	if not out_x and not out_z:
		return true
	var sx: = 1 if dx > 0.0 else -1
	var sz: = 1 if dz > 0.0 else -1
	if out_x and not cells.has(c + Vector2i(sx, 0)):
		return false
	if out_z and not cells.has(c + Vector2i(0, sz)):
		return false
	if not (out_x and out_z) or cells.has(c + Vector2i(sx, sz)):
		return true
	var face: = TunnelNet.CHANNEL * 0.5
	var half: = TunnelNet.CELL * 0.5
	var rr: = (r + LEG_CORNER) * (r + LEG_CORNER)
	var ex: = maxf(half - absf(dx), 0.0)
	var ez: = maxf(face - absf(dz), 0.0)
	if ex * ex + ez * ez < rr:
		return false
	ex = maxf(face - absf(dx), 0.0)
	ez = maxf(half - absf(dz), 0.0)
	return ex * ex + ez * ez >= rr





func cell_for(p: Vector3) -> Vector2i:
	if net == null:
		return TrenchNet.NONE
	var c: Vector2i = net.cell_near(p)
	if c != TrenchNet.NONE or old_paths:
		return c
	var q: = Vector3(p.x, TunnelNet.FLOOR, p.z)
	var best: = TrenchNet.NONE
	var best_d: = INF
	for k: Vector2i in net.cells:
		var d: float = net.centre_of(k).distance_squared_to(q)
		if d < best_d:
			best_d = d
			best = k
	return best













func floor_near(p: Vector3, c: Vector2i, toward: = Vector3.INF) -> Vector3:
	var q: = Vector3(p.x, TunnelNet.FLOOR, p.z)
	var on: = toward != Vector3.INF
	if net == null or (leg_floor(q, SOLDIER_RADIUS) if on else floor_clear(q, SOLDIER_RADIUS)):
		return q
	var w: Vector3 = net.centre_of(c)
	var hw: = TunnelNet.CHANNEL * 0.5 - SOLDIER_RADIUS
	var half: = TunnelNet.CELL * 0.5
	var best: = Vector3(clampf(q.x, w.x - hw, w.x + hw), TunnelNet.FLOOR, clampf(q.z, w.z - hw, w.z + hw))
	var best_d: = best.distance_to(q) + (best.distance_to(toward) if on else 0.0)
	for d: Vector2i in TrenchNet.DIRS:
		if not net.cells.has(c + d):
			continue
		var cand: = best
		if d.x != 0:
			cand = Vector3(clampf(q.x, w.x if d.x > 0 else w.x - half, w.x + half if d.x > 0 else w.x), 
				TunnelNet.FLOOR, clampf(q.z, w.z - hw, w.z + hw))
		else:
			cand = Vector3(clampf(q.x, w.x - hw, w.x + hw), TunnelNet.FLOOR, 
				clampf(q.z, w.z if d.y > 0 else w.z - half, w.z + half if d.y > 0 else w.z))
		var dd: = cand.distance_to(q) + (cand.distance_to(toward) if on else 0.0)
		if dd < best_d:
			best_d = dd
			best = cand
	return best





func off_walls(p: Vector3, r: float, c: Vector2i) -> Vector3:
	if net == null:
		return p
	var cell: Vector2i = net.cell_of(p)
	if not net.cells.has(cell):
		return floor_near(p, c)
	var w: Vector3 = net.centre_of(cell)
	var hw: = TunnelNet.CHANNEL * 0.5 - r
	var q: = Vector3(p.x, TunnelNet.FLOOR, p.z)
	var dx: = q.x - w.x
	var dz: = q.z - w.z
	if absf(dx) > hw and not net.cells.has(cell + Vector2i(1 if dx > 0.0 else -1, 0)):
		q.x = w.x + signf(dx) * hw
	if absf(dz) > hw and not net.cells.has(cell + Vector2i(0, 1 if dz > 0.0 else -1)):
		q.z = w.z + signf(dz) * hw
	if floor_clear(q, r):
		return q
	return floor_near(p, cell)


func _refuse(out: PackedVector3Array) -> PackedVector3Array:
	last_path_ok = false
	last_path_failed = true
	path_refused += 1
	return out


func find_path(from: Vector3, to: Vector3) -> PackedVector3Array:
	if old_paths:
		return _find_path_old(from, to)
	_sync()
	last_path_deferred = false
	last_trap_stop = false
	var out: = PackedVector3Array()
	if net == null:
		return _refuse(out)
	var a: Vector2i = net.cell_near(from)
	var b: = cell_for(to)
	if a == TrenchNet.NONE or b == TrenchNet.NONE:
		return _refuse(out)
	var cells: Array = net.cell_route(a, b)
	if cells.is_empty():
		path_disconnected += 1
		return _refuse(out)
	if _route_team >= 0:
		var trap: Vector2i = net.first_spotted_trap_on(cells, _route_team)
		if trap != TrenchNet.NONE:
			var ti: int = cells.find(trap)
			var keep: int = ti - TRAP_STOP_CELLS
			last_trap_stop = true
			trap_stops += 1
			if keep < 1:


				return _refuse(out)
			cells = cells.slice(0, keep + 1)
			b = cells[cells.size() - 1]
			to = net.centre_of(b)





	var start: = Vector3(from.x, TunnelNet.FLOOR, from.z)



	var end: = Vector3(to.x, TunnelNet.FLOOR, to.z)
	if not floor_clear(end, 0.0):
		end = floor_near(to, b)
	elif end_reach_on and not floor_clear(end, END_R):
		end = off_walls(end, END_R, b)
	var raw: = PackedVector3Array()
	raw.append(start)
	var first: = 0
	if not leg_floor(start, SOLDIER_RADIUS):

		raw.append(floor_near(start, a, net.centre_of(cells[1]) if cells.size() > 1 else end))
		first = 1
	for c in cells:
		raw.append(net.centre_of(c))
	raw.append(end)
	var at: = start
	var i: = 0
	while i < raw.size() - 1:
		var j: = raw.size() - 1

		if i < first:
			j = i + 1
		while j > i + 1 and not line_clear(raw[i], raw[j], SOLDIER_RADIUS, true):
			j -= 1
		if raw[j].distance_squared_to(at) > 0.0004:
			out.append(raw[j])
			at = raw[j]
		i = j
	if out.is_empty():
		out.append(raw[raw.size() - 1])
	last_path_ok = true
	last_path_failed = false
	path_fine += 1
	return out



func _find_path_old(from: Vector3, to: Vector3) -> PackedVector3Array:
	_sync()
	last_path_deferred = false
	last_trap_stop = false
	var out: = PackedVector3Array()
	if net == null:
		last_path_ok = false
		last_path_failed = true
		path_refused += 1
		return out
	var a: = net.cell_near(from)
	var b: = net.cell_near(to)
	if a == TrenchNet.NONE or b == TrenchNet.NONE:
		last_path_ok = false
		last_path_failed = true
		path_refused += 1
		return out
	var cells: Array = net.cell_route(a, b)
	if cells.is_empty():
		last_path_ok = false
		last_path_failed = true
		path_refused += 1
		path_disconnected += 1
		return out
	if _route_team >= 0:
		var trap: Vector2i = net.first_spotted_trap_on(cells, _route_team)
		if trap != TrenchNet.NONE:
			var i: int = cells.find(trap)
			var keep: int = i - TRAP_STOP_CELLS
			last_trap_stop = true
			trap_stops += 1
			if keep < 1:


				last_path_ok = false
				last_path_failed = true
				path_refused += 1
				return out
			cells = cells.slice(0, keep + 1)
			to = net.centre_of(cells[cells.size() - 1])


	var raw: = PackedVector3Array()
	raw.append(Vector3(from.x, TunnelNet.FLOOR, from.z))
	for i in range(1, cells.size() - 1):
		raw.append(net.centre_of(cells[i]))
	raw.append(Vector3(to.x, TunnelNet.FLOOR, to.z))
	var i: = 0
	while i < raw.size() - 1:
		var j: = raw.size() - 1
		while j > i + 1 and not net.line_in_channel(raw[i], raw[j], SOLDIER_RADIUS):
			j -= 1
		out.append(raw[j])
		i = j
	last_path_ok = true
	last_path_failed = false
	path_fine += 1
	return out


func walk_clear(a: Vector3, b: Vector3) -> bool:
	if net == null:
		return false
	if old_paths:
		return net.line_in_channel(a, b, SOLDIER_RADIUS)

	return line_clear(a, b, SOLDIER_RADIUS, true)


func sight_clear(a: Vector3, b: Vector3) -> bool:
	return net != null and net.line_in_channel(a, b, 0.0)


func is_solid_world(p: Vector3) -> bool:
	return net == null or not net.in_channel(p, 0.0)


func nearest_free(p: Vector3) -> Vector2i:
	_sync()
	if net == null:
		return world_to_fine(p)
	return world_to_fine(net.nearest_channel_point(p, SOLDIER_RADIUS))


func covers(p: Vector3) -> bool:
	return absf(p.x) <= _bounds and absf(p.z) <= _bounds


func exposure_at(_team: int, _p: Vector3) -> float:
	return 0.0


func route_risk(_team: int, _a: Vector3, _b: Vector3) -> float:
	return 0.0


func fire_at_point(_team: int, _p: Vector3) -> float:
	return 0.0


func apply_weights(_team: int) -> void :
	pass


func update_danger(_team: int, _threats: Array, _focus: = Vector3.ZERO) -> void :
	pass


func queue_danger_update(_team: int, _threats: Array, _focus: = Vector3.ZERO) -> void :
	pass


func stamp_fire(_team: int, _at: Vector3, _weight: = 1.0) -> void :
	pass


func stamp_hazard(_p: Vector3, _w: float, _radius: = 1.2) -> void :
	pass


func clear_hazard(_owner: int) -> void :
	pass
