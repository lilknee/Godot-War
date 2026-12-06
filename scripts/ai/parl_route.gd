class_name ParlRoute
extends RefCounted

















const CELL: = 0.5

const GROW: = 0.42

const UP_Y: = 3.4


static var on: = not UserArgs.args.has("--oldparlroute")
static var routes: = 0
static var rebuilt: = 0

var P = null
var grid: AStarGrid2D = null
var x0: = -48.0
var z0: = -30.0
var w: = 0
var h: = 0
var dirty: = true
var _y2: = 5.6


static func of(pl) -> ParlRoute:
	if pl.route == null:
		var r: = ParlRoute.new()
		r.P = pl
		r._y2 = Parliament.Y2
		pl.route = r
	return pl.route


func _cell(q: Vector3) -> Vector2i:
	return Vector2i(clampi(int(floor((q.x - x0) / CELL)), 0, w - 1), clampi(int(floor((q.z - z0) / CELL)), 0, h - 1))


func _centre(c: Vector2i) -> Vector3:
	return Vector3(x0 + (float(c.x) + 0.5) * CELL, _y2, z0 + (float(c.y) + 0.5) * CELL)




func _rect_cells(lo_x: float, lo_z: float, hi_x: float, hi_z: float) -> Rect2i:
	var a: = Vector2i(clampi(int(ceil((lo_x - x0) / CELL - 0.5)), 0, w), clampi(int(ceil((lo_z - z0) / CELL - 0.5)), 0, h))
	var b: = Vector2i(clampi(int(floor((hi_x - x0) / CELL - 0.5)) + 1, 0, w), clampi(int(floor((hi_z - z0) / CELL - 0.5)) + 1, 0, h))
	return Rect2i(a, (b - a).max(Vector2i.ZERO))



func build() -> void :
	w = int(ceil(96.0 / CELL))
	h = int(ceil(35.5 / CELL))
	if grid == null:
		grid = AStarGrid2D.new()
		grid.region = Rect2i(0, 0, w, h)
		grid.cell_size = Vector2(CELL, CELL)
		grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
		grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
		grid.update()
	grid.fill_solid_region(Rect2i(0, 0, w, h), true)




	for p in P.pieces:
		if p.role == Parliament.Role.FLOOR and p.alive:
			grid.fill_solid_region(_rect_cells(p.aabb.position.x - 0.4, p.aabb.position.z - 0.4, p.aabb.end.x + 0.4, 
				p.aabb.end.z + 0.4), false)
	var lg: AABB = P.get_meta("loggia", AABB())
	if lg.size.x > 0.0:
		grid.fill_solid_region(_rect_cells(lg.position.x, lg.position.z, lg.end.x, lg.end.z), false)
	grid.fill_solid_region(_rect_cells(-11.2, -1.2, 11.2, 0.4), false)

	for p in P.pieces:
		if not p.alive or p.id <= 1 or p.role == Parliament.Role.FLOOR or p.role == Parliament.Role.ROOF:
			continue
		var a: AABB = p.aabb
		if a.position.y > _y2 + 1.7 or a.end.y < _y2 + 0.25:
			continue
		if a.end.x < -47.5 or a.position.x > 47.5 or a.end.z < -30.0 or a.position.z > 5.0:
			continue
		grid.fill_solid_region(_rect_cells(a.position.x - GROW, a.position.z - GROW, a.end.x + GROW, a.end.z + GROW), true)


	for d: Rect2 in P.get_meta("upper_doors", []):
		grid.fill_solid_region(_rect_cells(d.position.x + GROW, d.position.y - 0.6, d.end.x - GROW, d.end.y + 0.6), false)
	dirty = false
	rebuilt += 1



func _open_near(c: Vector2i) -> Vector2i:
	if not grid.is_point_solid(c):
		return c
	for r in range(1, 8):
		for dx in range( - r, r + 1):
			for dz in range( - r, r + 1):
				if absi(dx) != r and absi(dz) != r:
					continue
				var q: = c + Vector2i(dx, dz)
				if grid.is_in_boundsv(q) and not grid.is_point_solid(q):
					return q
	return Vector2i(-1, -1)



func _clear(a: Vector2i, b: Vector2i) -> bool:
	var pa: = Vector2(a) + Vector2(0.5, 0.5)
	var pb: = Vector2(b) + Vector2(0.5, 0.5)
	var n: = int(ceil(pa.distance_to(pb) * 3.0))
	for i in range(1, n):
		var q: = pa.lerp(pb, float(i) / float(n))
		if grid.is_point_solid(Vector2i(int(floor(q.x)), int(floor(q.y)))):
			return false
	return true




func walk(a: Vector3, b: Vector3) -> PackedVector3Array:
	var out: = PackedVector3Array()
	if dirty or grid == null:
		build()
	var ca: = _open_near(_cell(a))
	var cb: = _open_near(_cell(b))
	if ca.x < 0 or cb.x < 0:
		return out
	var ids: Array[Vector2i] = grid.get_id_path(ca, cb, true)
	if ids.is_empty():
		return out
	var anchor: = ids[0]
	for i in range(1, ids.size()):
		if not _clear(anchor, ids[i]):
			anchor = ids[i - 1]
			out.append(_centre(anchor))
	var last: = ids[ids.size() - 1]



	var end: = _centre(last)
	var want: = Vector3(b.x, _y2, b.z)
	out.append(want if last == cb and Vector2(end.x - want.x, end.z - want.z).length() < 1.7 else end)
	routes += 1
	return out


static func _len(pts: PackedVector3Array, from: Vector3) -> float:
	var d: = 0.0
	var prev: = from
	for q in pts:
		d += Vector2(q.x - prev.x, q.z - prev.z).length()
		prev = q
	return d





static func upper(pl, p: Vector3) -> bool:
	var q: Vector3 = pl.lp(p)
	if q.y < UP_Y:
		return false
	if q.x > -47.2 and q.x < 47.2 and q.z > -29.2 and q.z < 0.25:
		return true
	return q.x > -11.6 and q.x < 11.6 and q.z >= 0.25 and q.z < 4.8



static func on_tower(pl, p: Vector3):
	for t in pl.towers:
		if t.fallen:
			continue
		if t.contains(p, 0.2) and p.y > t.upper_y - 1.2:
			return t
	return null







static func stair_leg(game: Node, p: Vector3, tgt: Vector3) -> PackedVector3Array:
	var out: = PackedVector3Array()
	if not on or Parliament.all.is_empty():
		return out
	for pl in Parliament.all:
		if not is_instance_valid(pl) or game == null or pl.arena != game.get("arena"):
			continue
		for f: Dictionary in pl.flights:

			if grand_ground_on and bool(f.get("grand", false)):
				var gl: = _grand_leg(pl, p, tgt, f)
				if not gl.is_empty():
					return gl
				continue
			for lane: Array in f.lanes:
				var foot: Vector3 = lane[0]
				var bot: Vector3 = lane[1]
				var top: Vector3 = lane[2]
				var head: Vector3 = lane[3]
				var up: = tgt.y > p.y
				if up and head.distance_to(tgt) < 0.7:
					if Vector2(p.x - foot.x, p.z - foot.z).length() < 2.2 and absf(p.y - foot.y) < 1.0:
						out.append(bot)
						out.append(top)
						out.append(head)
						return out
					var t: = _on_lane(p, bot, top)
					if t >= 0.0:
						out.append(top)
						out.append(head)
						return out
				elif not up and foot.distance_to(tgt) < 0.7:
					if Vector2(p.x - head.x, p.z - head.z).length() < 2.2 and absf(p.y - head.y) < 1.0:
						out.append(top)
						out.append(bot)
						out.append(foot)
						return out
					var t2: = _on_lane(p, bot, top)
					if t2 >= 0.0:
						out.append(bot)
						out.append(foot)
						return out
	return out











static var grand_ground_on: = not UserArgs.args.has("--oldgrandstair")













static var front_on: = not UserArgs.args.has("--oldparlfront")











static func floor_of(game: Node, at: Vector3):
	if not front_on or Parliament.all.is_empty() or game == null or at == Vector3.INF:
		return null
	for pl in Parliament.all:
		if is_instance_valid(pl) and pl.arena == game.get("arena") and upper(pl, at):
			return pl
	return null






static func floor_spot(pl, at: Vector3, spot: Vector3, taken: Array[Vector3]) -> Vector3:
	var r: = of(pl)
	if r.dirty or r.grid == null:
		r.build()
	var ca: = r._open_near(r._cell(pl.lp(at)))
	if ca.x < 0:
		return at
	var y: float = pl.wp(Vector3(0.0, Parliament.Y2, 0.0)).y
	var run: = Vector2(spot.x - at.x, spot.z - at.z).length()
	var n: = maxi(1, int(ceil(run / (CELL * 0.5))))
	for k in n + 1:
		var q: = spot.lerp(at, float(k) / float(n))
		var c: = r._cell(pl.lp(q))
		if not r.grid.is_in_boundsv(c) or r.grid.is_point_solid(c) or not r._clear(ca, c):
			continue
		var w: = Vector3(q.x, y, q.z)
		if _free_of(w, taken):
			return w
	for rad in range(1, 9):
		for dx in range( - rad, rad + 1):
			for dz in range( - rad, rad + 1):
				if absi(dx) != rad and absi(dz) != rad:
					continue
				var c2: = ca + Vector2i(dx, dz)
				if not r.grid.is_in_boundsv(c2) or r.grid.is_point_solid(c2) or not r._clear(ca, c2):
					continue
				var w2: Vector3 = pl.wp(r._centre(c2))
				if _free_of(w2, taken):
					return w2
	return Vector3(at.x, y, at.z)


static func _free_of(p: Vector3, taken: Array[Vector3]) -> bool:
	for t in taken:
		if Vector2(t.x - p.x, t.z - p.z).length() < 0.9 and absf(t.y - p.y) < 1.5:
			return false
	return true





static func floor_slot(pl, spot: Vector3, face: Vector3, taken: Array[Vector3], body, reach: float) -> CoverPoint:
	var r: = of(pl)
	if r.dirty or r.grid == null:
		r.build()
	var cs: = r._open_near(r._cell(pl.lp(spot)))
	var best: CoverPoint = null
	var best_s: = - INF
	for cp: CoverPoint in pl.slots:
		if cp == null or not cp.is_valid():
			continue
		if cp.reserved_by != null and is_instance_valid(cp.reserved_by) and cp.reserved_by != body:
			continue
		var d: = cp.position.distance_to(spot)
		if d > reach or absf(cp.position.y - spot.y) > 1.0:
			continue
		if cs.x >= 0:
			var cc: = r._open_near(r._cell(pl.lp(cp.position)))
			if cc.x < 0 or not r._clear(cs, cc):
				continue
		var s: = - d
		var nn: = Vector3( - cp.normal.x, 0.0, - cp.normal.z)
		if nn.length_squared() > 0.01:
			s += nn.normalized().dot(face) * 1.4
		if cp.reserved_by == body:
			s += 1.5
		for t in taken:
			var dd: = t.distance_to(cp.position)
			if dd < 2.2:
				s -= (2.2 - dd) * 2.0
		if s > best_s:
			best_s = s
			best = cp
	return best




static func open_walk_hw(pl) -> float:
	return float(pl.get_meta("loggia_open_hw", 3.05)) - 0.85



static func arch_front(pl, x: float) -> Vector3:
	var g = pl.get_meta("grand_stair", null)
	var top_z: float = float(g.top_z) if g != null else 5.0
	var w: = open_walk_hw(pl)
	return pl.wp(Vector3(clampf(x, - w, w), Parliament.Y2, top_z + 0.15))



static func on_grand(pl, p: Vector3) -> bool:
	var g = pl.get_meta("grand_stair", null)
	if g == null:
		return false
	var q: Vector3 = pl.lp(p)
	return absf(q.x) <= float(g.hw) - 0.3 and q.z >= float(g.top_z) - 0.3 and q.z <= float(g.foot_z) + 0.4\
	and q.y > -0.6 and q.y < Parliament.Y2 + 0.9



static func grand_at(game: Node, p: Vector3):
	if not grand_ground_on or Parliament.all.is_empty() or game == null:
		return null
	for pl in Parliament.all:
		if is_instance_valid(pl) and pl.arena == game.get("arena") and on_grand(pl, p):
			return pl
	return null






static func grand_fall(pl, from: Vector3, to: Vector3) -> float:
	var g = pl.get_meta("grand_stair", null)
	if g == null:
		return 0.0
	return _stair_ground(pl, g, from) - _stair_ground(pl, g, to)


static func _stair_ground(pl, g: Dictionary, p: Vector3) -> float:
	var q: Vector3 = pl.lp(p)
	if q.z >= float(g.foot_z):
		return 0.0
	if q.z <= float(g.top_z):
		return Parliament.Y2
	return _grand_y(g, q.z)





static func lying_tilt(s) -> float:
	if not grand_ground_on or Parliament.all.is_empty():
		return 0.0

	if s.prone == null or not s.prone.lying() or s.downed:
		return 0.0
	var pl = grand_at(s.game, s.global_position)
	if pl == null:
		return 0.0
	var g = pl.get_meta("grand_stair", null)
	if g == null:
		return 0.0
	var f: Vector3 = - s.global_transform.basis.z
	f.y = 0.0
	if f.length_squared() < 0.0001:
		return 0.0
	var up: Vector3 = pl.wdir(Vector3(0.0, 0.0, -1.0))
	var slope: float = float(g.rise) / float(g.going)
	return - atan(slope * f.normalized().dot(up))




static func lying_drop(s) -> float:
	if not grand_ground_on or Parliament.all.is_empty() or s.prone == null or not s.prone.lying() or s.downed:
		return 0.0
	var pl = grand_at(s.game, s.global_position)
	if pl == null:
		return 0.0
	var g = pl.get_meta("grand_stair", null)
	if g == null:
		return 0.0
	return minf(_stair_ground(pl, g, s.global_position) - s.global_position.y, 0.0)



static func is_grand_leg(game: Node, leg: PackedVector3Array) -> bool:
	if leg.is_empty():
		return false
	for pl in Parliament.all:
		if is_instance_valid(pl) and game != null and pl.arena == game.get("arena") and on_grand(pl, leg[0]):
			return true
	return false



static func _grand_y(g: Dictionary, z: float) -> float:
	var steps: = clampf((float(g.foot_z) - z) / float(g.going), 0.0, (Parliament.Y2 / float(g.rise)))
	return minf(steps * float(g.rise) + float(g.lift), Parliament.Y2)





static func _grand_leg(pl, p: Vector3, tgt: Vector3, f: Dictionary) -> PackedVector3Array:
	var out: = PackedVector3Array()
	var g = pl.get_meta("grand_stair", null)
	if g == null:
		return out
	var q: Vector3 = pl.lp(p)
	var hw: float = float(g.hw) - 0.6
	var foot_z: float = g.foot_z
	var top_z: float = g.top_z
	var x: = clampf(q.x, - hw, hw)

	var xo: = clampf(x, - open_walk_hw(pl), open_walk_hw(pl)) if front_on else x
	var up: = tgt.y > p.y + 0.5
	var at_lane_end: = false
	for lane: Array in f.lanes:
		if ((lane[3] as Vector3) if up else (lane[0] as Vector3)).distance_to(tgt) < 0.7:
			at_lane_end = true
	if not at_lane_end:
		return out
	var on_it: = on_grand(pl, p)
	var at_foot: bool = absf(q.x) <= float(g.hw) - 0.3 and q.z > foot_z - 0.2 and q.z < foot_z + 2.4 and q.y < 1.0
	var at_head: bool = absf(q.x) <= float(g.hw) - 0.3 and q.z < top_z + 0.4 and q.z > top_z - 2.4\
	and absf(q.y - Parliament.Y2) < 1.0
	if up:
		if not (on_it or at_foot):
			return out
		if q.z > foot_z - 0.1:
			out.append(pl.wp(Vector3(x, _grand_y(g, foot_z - 0.1), foot_z - 0.1)))
		out.append(pl.wp(Vector3(xo, Parliament.Y2, top_z + 0.15)))
		out.append(pl.wp(Vector3(xo, Parliament.Y2, top_z - 1.6)))
		out.append(tgt)
		return out
	if not (on_it or at_head):
		return out
	if q.z < top_z + 0.15:


		if front_on and absf(q.x) > open_walk_hw(pl):
			var zb: = minf(q.z, top_z - 2.0)
			out.append(pl.wp(Vector3(x, Parliament.Y2, zb)))
			out.append(pl.wp(Vector3(xo, Parliament.Y2, zb)))
		out.append(pl.wp(Vector3(xo, Parliament.Y2, top_z + 0.15)))
	out.append(pl.wp(Vector3(x, _grand_y(g, foot_z - 0.1), foot_z - 0.1)))
	out.append(pl.wp(Vector3(x, 0.0, foot_z + 1.2)))
	out.append(tgt)
	return out



static func _on_lane(p: Vector3, bot: Vector3, top: Vector3) -> float:
	var a: = Vector2(bot.x, bot.z)
	var b: = Vector2(top.x, top.z)
	var q: = Vector2(p.x, p.z)
	var ab: = b - a
	var t: = clampf((q - a).dot(ab) / maxf(ab.length_squared(), 0.001), 0.0, 1.0)
	var on: = a + ab * t
	if on.distance_to(q) > 1.4:
		return -1.0
	var y: = lerpf(bot.y, top.y, t)
	if absf(p.y - y) > 1.3:
		return -1.0
	return t



static func _lanes(pl) -> Array:
	var out: Array = []
	for f: Dictionary in pl.flights:
		for lane: Array in f.lanes:
			out.append(lane)
	return out






static func splice(brain, from: Vector3, dest: Vector3, speed: float) -> bool:
	if not on or Parliament.all.is_empty():
		return false
	var game = brain.game
	for pl in Parliament.all:
		if not is_instance_valid(pl) or game == null or pl.arena != game.get("arena"):
			continue
		var fu: = upper(pl, from)
		var tu: = upper(pl, dest)
		if not fu and not tu:

			if gate_on and _gate_splice(brain, pl, from, dest, speed):
				return true
			continue
		return _route(brain, pl, from, dest, fu, tu, speed)
	return false


static func _route(brain, pl, from: Vector3, dest: Vector3, fu: bool, tu: bool, speed: float) -> bool:
	var r: = of(pl)
	var body = brain.body
	if fu and tu:
		var pts: = r.walk(pl.lp(from), pl.lp(dest))
		if pts.is_empty():
			brain._path_fail_streak += 1
			return true
		body.follow(_world(pl, pts), speed)
		return true
	var lanes: = _lanes(pl)
	if lanes.is_empty():
		return false
	if tu:

		var ground_from: = from
		var pre: = PackedVector3Array()
		var tw = on_tower(pl, from)
		if tw != null:
			pre.append(tw.stair_head)
			pre.append(tw.stair_foot)
			ground_from = tw.stair_foot
		var best: Array = []
		var best_c: = INF
		var best_up: = PackedVector3Array()
		var ranked: Array = []
		for lane: Array in lanes:
			var foot: Vector3 = lane[0]
			var head: Vector3 = lane[3]
			ranked.append([Vector2(ground_from.x - foot.x, ground_from.z - foot.z).length() + head.distance_to(dest), lane])
		ranked.sort_custom( func(x, y): return float(x[0]) < float(y[0]))
		for k in mini(3, ranked.size()):
			var lane: Array = ranked[k][1]
			var foot: Vector3 = lane[0]
			var head: Vector3 = lane[3]
			var up: = r.walk(pl.lp(head), pl.lp(dest))
			if up.is_empty():
				continue
			var c: = Vector2(ground_from.x - foot.x, ground_from.z - foot.z).length() + 9.0 + _len(up, pl.lp(head))
			if c < best_c:
				best_c = c
				best = lane
				best_up = up
		if best.is_empty():
			brain._path_fail_streak += 1
			return true


		if grand_ground_on and tw == null and on_grand(pl, from):
			var on_out: = PackedVector3Array()


			var qf: Vector3 = pl.lp(from)
			var gs = pl.get_meta("grand_stair", null)
			if front_on and gs != null and qf.z > float(gs.top_z) + 0.3 and Parliament.Y2 - qf.y < 2.0:
				on_out.append(arch_front(pl, qf.x))
			on_out.append(best[3])
			on_out.append_array(_world(pl, best_up))
			body.follow(on_out, speed)
			return true
		var out: = pre
		var ground: = _ground_via(brain, pl, ground_from, best[0])
		if ground.is_empty():
			brain._path_fail_streak += 1
			if not out.is_empty():
				body.follow(out, speed)
			return true
		out.append_array(ground)
		if ground[ground.size() - 1].distance_to(best[0]) > 0.8:


			body.follow(out, speed)
			return true
		out.append(best[3])
		out.append_array(_world(pl, best_up))
		body.follow(out, speed)
		return true

	var ground_to: = dest
	var post: = PackedVector3Array()
	var tw2 = on_tower(pl, dest)
	if tw2 != null:
		ground_to = tw2.stair_foot
		post.append(tw2.stair_head)
		post.append(dest)
	var ranked2: Array = []
	for lane: Array in lanes:
		var foot: Vector3 = lane[0]
		var head: Vector3 = lane[3]
		ranked2.append([from.distance_to(head) + Vector2(ground_to.x - foot.x, ground_to.z - foot.z).length(), lane])
	ranked2.sort_custom( func(x, y): return float(x[0]) < float(y[0]))
	var best2: Array = []
	var best2_c: = INF
	var best_down: = PackedVector3Array()
	for k in mini(3, ranked2.size()):
		var lane: Array = ranked2[k][1]
		var foot: Vector3 = lane[0]
		var head: Vector3 = lane[3]
		var dn: = r.walk(pl.lp(from), pl.lp(head))
		if dn.is_empty():
			continue
		var c: = _len(dn, pl.lp(from)) + 9.0 + Vector2(ground_to.x - foot.x, ground_to.z - foot.z).length()
		if c < best2_c:
			best2_c = c
			best2 = lane
			best_down = dn
	if best2.is_empty():
		brain._path_fail_streak += 1
		return true
	var out2: = _world(pl, best_down)

	out2.append(best2[3])
	out2.append(best2[0])
	var ground2: = _ground_via(brain, pl, best2[0], ground_to)
	if ground2.is_empty():
		body.follow(out2, speed)
		return true
	out2.append_array(ground2)
	out2.append_array(post)
	body.follow(out2, speed)
	return true














static var gate_on: = not UserArgs.args.has("--oldparlgate")

static var gate_routes: = 0
static var gate_partial: = 0




static func in_compound(pl, p: Vector3) -> bool:
	var q: Vector3 = pl.lp(p)
	if q.x > -48.0 and q.x < 48.0 and q.z > -30.3 and q.z < 66.0:
		return true
	for t in pl.towers:
		if not t.fallen and t.contains(p, 0.3):
			return true
	return false



static func gate_mouths(pl) -> Array:
	return [pl.wp(Vector3(0.0, 0.0, 71.5)), pl.wp(Vector3(0.0, 0.0, 60.0))]




static func _ground_via(brain, pl, a: Vector3, b: Vector3) -> PackedVector3Array:
	var direct: = _ground(brain, a, b)
	var map = brain.map
	if not gate_on or map == null or in_compound(pl, a) == in_compound(pl, b):
		return direct
	if not direct.is_empty() and not map.last_path_partial:
		return direct



	return _by_gate(brain, pl, a, b)




static func _by_gate(brain, pl, a: Vector3, b: Vector3) -> PackedVector3Array:
	var map = brain.map
	var m: Array = gate_mouths(pl)
	var stops: Array = []
	if in_compound(pl, a):
		stops = [m[1], m[0]]
		var back: = _round_to_gate(pl, b)
		back.reverse()
		stops.append_array(back)
		stops.append(b)
	else:
		stops = _round_to_gate(pl, a)
		stops.append_array([m[0], m[1], b])
	var out: = PackedVector3Array()
	var prev: = a
	for q: Vector3 in stops:
		var g: = _ground(brain, prev, q)
		if g.is_empty():
			if not out.is_empty():
				gate_partial += 1
			return out
		out.append_array(g)
		if map.last_path_partial:
			gate_partial += 1
			return out
		prev = q
	gate_routes += 1
	return out






static func _round_to_gate(pl, p: Vector3) -> Array:
	var q: Vector3 = pl.lp(p)
	var side: = -1.0 if q.x < 0.0 else 1.0
	var out: Array = []
	if q.z < -27.0 and absf(q.x) < 52.0:
		out.append(pl.wp(Vector3(side * 53.5, 0.0, -34.5)))
	if q.z < 70.0 and (absf(q.x) > 47.0 or q.z < -27.0):
		out.append(pl.wp(Vector3(side * 56.5, 0.0, 74.5)))
	return out




static func _gate_splice(brain, pl, from: Vector3, dest: Vector3, speed: float) -> bool:
	if brain.map == null or in_compound(pl, from) == in_compound(pl, dest):
		return false
	var a: = from
	var b: = dest
	var pre: = PackedVector3Array()
	var post: = PackedVector3Array()
	var tw_a = on_tower(pl, from)
	if tw_a != null:
		pre.append(tw_a.stair_head)
		pre.append(tw_a.stair_foot)
		a = tw_a.stair_foot
	var tw_b = on_tower(pl, dest)
	if tw_b != null:
		b = tw_b.stair_foot
		post.append(tw_b.stair_head)
		post.append(dest)

	if (tw_a == null and pl.lp(a).y > 1.2) or (tw_b == null and pl.lp(b).y > 1.2):
		return false
	var direct: = _ground(brain, a, b)
	if pre.is_empty() and post.is_empty() and not direct.is_empty() and not brain.map.last_path_partial:
		return false
	var g: = direct if not direct.is_empty() and not brain.map.last_path_partial else _by_gate(brain, pl, a, b)
	if g.is_empty():


		brain._path_fail_streak += 1
		return true
	var whole: bool = g[g.size() - 1].distance_to(b) < 0.8
	var out: = pre
	out.append_array(g)
	if whole:
		out.append_array(post)
	brain.body.follow(out, speed)
	return true




static func _ground(brain, a: Vector3, b: Vector3) -> PackedVector3Array:
	var map = brain.map
	var out: = PackedVector3Array()
	if map == null:
		out.append(b)
		return out
	map.apply_weights(brain.body.team)
	var mid: PackedVector3Array = map.find_path(a, b)
	if mid.is_empty():
		if brain._straight_ok(a, b):
			out.append(b)
		return out
	if map.last_path_partial:
		return mid
	mid[mid.size() - 1] = b
	return mid


static func _world(pl, pts: PackedVector3Array) -> PackedVector3Array:
	var out: = PackedVector3Array()
	for q in pts:
		out.append(pl.wp(q))
	return out
