class_name FarmProps
extends VillagePark


































const FLAG_KEEP: = 4.8


const DOOR_KEEP: = 2.3
const DOOR_OUT: = 4.0
const DOOR_SIDE: = 1.6

const TRACK_KEEP: = PointSites.TRACK_W * 0.5 + 0.4

var _site: PointSites.Site = null
var _doors: Array = []

var _down: Array = []

var placed: = {}



func build_farm(arena: Arena, s: PointSites.Site, map_seed: int) -> void :
	_arena = arena
	_site = s
	_rng.seed = hash([map_seed, roundi(s.at.x * 10.0), roundi(s.at.y * 10.0), 64155])
	_winter = arena.style == MatchConfig.Style.SNOW
	if not ResourceLoader.exists(FARM_MODEL):
		return
	var why: = {}
	_why = why
	var hc: = s.house.get_center()
	var b = arena.building_at(Vector3(hc.x, 0.0, hc.y), 2.0)
	if b != null:
		for d in b.doors:
			_doors.append([Vector2(d.pos.x, d.pos.z), Vector2(d.normal.x, d.normal.z)])

	if s.barn_raised:
		var bc: = s.barn.get_center()
		var bb = arena.building_at(Vector3(bc.x, 0.0, bc.y), 1.0)
		if bb != null:
			for d in bb.doors:
				_doors.append([Vector2(d.pos.x, d.pos.z), Vector2(d.normal.x, d.normal.z)])
	var c: = s.at



	var hf: = s.house_front
	var h_along: = hf.orthogonal()
	var h_reach: = (s.house.size.x if absf(hf.x) < 0.5 else s.house.size.y) * 0.5
	var h_front: = hc + hf * ((s.house.size.y if absf(hf.x) < 0.5 else s.house.size.x) * 0.5)
	var yard_in: = s.yard.grow(-1.8)

	var well: = Vector2.INF
	for k in 64:
		var at: Vector2
		var in_yard: = true
		if k < 16:
			var toward: = (hc - c).normalized().rotated(_rng.randf_range(-1.2, 1.2))
			at = c + toward * _rng.randf_range(5.8, 8.6)
		elif k < 44:
			at = yard_in.position + Vector2(_rng.randf() * yard_in.size.x, _rng.randf() * yard_in.size.y)
		else:
			at = _beside(s.house, 3.2)
			in_yard = false
		if _free(at, 1.35, in_yard):
			well = at
			break
	if well != Vector2.INF:
		_place_kind("well", well, _rng.randf() * TAU, 1.35)
		var side: = Vector2.from_angle(_rng.randf() * TAU)
		for j in 6:
			var dir: = side.rotated(float(j) * 1.05)
			var t: = well + dir * _rng.randf_range(2.6, 3.0)
			if _free(t, 0.95, false):
				_place_kind("trough", t, atan2(dir.x, dir.y) + PI * 0.5, 1.0)
				break


	if _winter:
		var man: = Vector2.INF
		for k in 64:
			var at: Vector2
			var in_yard: = true
			if k < 14:
				at = h_front + hf * _rng.randf_range(3.2, 6.0) + h_along * _rng.randf_range( - h_reach, h_reach)
			elif k < 40:
				at = yard_in.position + Vector2(_rng.randf() * yard_in.size.x, _rng.randf() * yard_in.size.y)
			elif s.garden.size.x > 0.0 and k < 52:
				var g: = s.garden.grow(-1.4)
				at = g.position + Vector2(_rng.randf() * g.size.x, _rng.randf() * g.size.y)
				in_yard = false
			else:
				at = _beside(s.house, 3.0)
				in_yard = false
			if _free(at, 0.75, in_yard):
				man = at
				break
		if man != Vector2.INF:
			_snowman("snowman_a" if _rng.randf() < 0.6 else "snowman_b", man, 
				atan2((c - man).x, (c - man).y) + _rng.randf_range(-0.6, 0.6))
			if _rng.randf() < 0.55:
				var at2: = man + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(1.4, 2.0)
				if _free(at2, 0.45, false):
					_snowman("snowman_c", at2, atan2((c - at2).x, (c - at2).y) + _rng.randf_range(-0.4, 0.4))
			for j in 6:
				var sl: = man + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(1.3, 1.9)
				if _free(sl, 0.8, false):
					_place_kind("sledge", sl, _rng.randf() * TAU, 0.8)
					break


	if s.barn.size.x > 0.0:
		var bf: = s.barn_front
		var along: = bf.orthogonal()
		var reach: = (s.barn.size.y if absf(bf.x) > 0.5 else s.barn.size.x) * 0.5
		var deep: = (s.barn.size.x if absf(bf.x) > 0.5 else s.barn.size.y) * 0.5
		var front_c: = s.barn.get_center() + bf * deep

		var spread: = 0.95 if s.barn_raised else 0.6
		for k in 10:
			var at: = front_c + bf * _rng.randf_range(3.0, 4.6)\
			+ along * _rng.randf_range( - reach * spread, reach * spread)

			if _free(at, 2.15, true, -1.0, true):
				_place_kind("cart", at, atan2(along.x, along.y) + _rng.randf_range(-0.7, 0.7)
					+ (PI if _rng.randf() < 0.5 else 0.0), 2.15)
				break

		var barrels: = false
		for k in 4:
			var sgn: = 1.0 if (k + _rng.randi()) % 2 == 0 else -1.0
			var g0: = front_c + along * (reach - 1.3) * sgn + bf * 1.1
			if not _free(g0, 0.95, false, 0.6):
				continue
			var n: = 2 + _rng.randi() % 2
			var offs: Array[Vector2] = [Vector2(0.0, 0.0), Vector2(0.66, 0.04), Vector2(0.32, 0.58)]
			for i in n:
				var o: Vector2 = offs[i]
				var at: = g0 + along * (o.x - 0.33) * - sgn + bf * (o.y - 0.25)
				_place_bare("barrel", at, _rng.randf() * TAU)
			_down.append([g0, 0.95])
			barrels = true
			break

		for k in 6:
			if barrels:
				break
			var hfx: = s.house_front
			var ga: = hfx.orthogonal() * (1.0 if k % 2 == 0 else -1.0)
			var hre: = (s.house.size.x if absf(hfx.x) < 0.5 else s.house.size.y) * 0.5
			var g1: = s.house.get_center() + ga * (hre + 1.0) + hfx * _rng.randf_range(0.5, 2.5)
			if _free(g1, 0.95, false, 0.6):
				for i in 2:
					_place_bare("barrel", g1 + hfx * (float(i) * 0.66 - 0.33), _rng.randf() * TAU)
				_down.append([g1, 0.95])
				barrels = true

	var benched: = false
	for k in 14:
		var at: = h_front + hf * 0.62 + h_along * _rng.randf_range( - h_reach + 1.0, h_reach - 1.0)
		if _free(at, 0.82, false, 0.35):
			_place_kind("farm_bench", at, atan2(hf.x, hf.y), 0.82)
			benched = true
			break

	for k in 10:
		if benched:
			break
		var g: = h_along * (1.0 if k % 2 == 0 else -1.0)
		var at: = hc + g * (h_reach + 0.62) + hf * _rng.randf_range(-1.5, 1.5)
		if _free(at, 0.82, false, 0.35):
			_place_kind("farm_bench", at, atan2(g.x, g.y), 0.82)
			benched = true

	var gate: = _gate()
	for k in 10:
		var at: Vector2
		if gate != Vector2.INF:
			var inn: = (c - gate).normalized()
			at = gate + inn * 1.1 + inn.orthogonal() * (2.9 + _rng.randf_range(0.0, 0.7))\
			* (1.0 if k % 2 == 0 else -1.0)
		else:
			at = h_front + hf * 1.6 + h_along * _rng.randf_range( - h_reach, h_reach)
		if _free(at, 0.4, false):
			_place_kind("lantern", at, atan2((c - at).x, (c - at).y), 0.4)
			break

	if s.garden.size.x > 0.0:
		var g: = s.garden.grow(-1.2)
		var long_x: = g.size.x >= g.size.y
		var rows: = maxi(1, int((g.size.y if long_x else g.size.x) / 1.6))
		var cnt: = maxi(1, int((g.size.x if long_x else g.size.y) / 4.1))
		for r in rows:
			var off: = (float(r) + 0.5) / float(rows)
			for k in cnt:
				var f: = (float(k) + 0.5) / float(cnt)
				var at: = Vector2(g.position.x + g.size.x * (f if long_x else off), 
					g.position.y + g.size.y * (off if long_x else f))
				if _free(at, 0.45, false):
					_place_kind("garden_bed_w" if _winter else "garden_bed", at, 
						(PI * 0.5 if long_x else 0.0) + _rng.randf_range(-0.04, 0.04), 0.45)
	_draw()




func _beside(r: Rect2, off: float) -> Vector2:
	var side: = _rng.randi() % 4
	var t: = _rng.randf()
	match side:
		0: return Vector2(r.position.x - off, r.position.y + r.size.y * t)
		1: return Vector2(r.position.x + r.size.x * t, r.position.y - off)
		2: return Vector2(r.end.x + off, r.position.y + r.size.y * t)
	return Vector2(r.position.x + r.size.x * t, r.end.y + off)



func _gate() -> Vector2:
	var w: Array = _site.walls
	for i in w.size() - 1:
		var e0: Array = w[i]
		var e1: Array = w[i + 1]
		if bool(e0[4]) and bool(e1[3]):
			return ((e0[1] as Vector2) + (e1[0] as Vector2)) * 0.5
	return Vector2.INF






func _free(p: Vector2, r: float, in_yard: bool, wall: = -1.0, on_track: = false) -> bool:
	var w: = _why_not(p, r, in_yard, wall, on_track)
	_why[w] = int(_why.get(w, 0)) + 1
	return w == ""



var _why: = {}


func _why_not(p: Vector2, r: float, in_yard: bool, wall: float, on_track: = false) -> String:
	var s: = _site
	var off: = wall if wall >= 0.0 else r + 0.25
	if in_yard and not s.yard.grow( - r - 0.4).has_point(p):
		return "yard"
	if p.distance_to(s.at) < FLAG_KEEP + minf(r, 1.0):
		return "flag"
	if s.house.grow(off).has_point(p) or (s.barn.size.x > 0.0 and s.barn.grow(off).has_point(p)):
		return "house"
	for e: Array in s.walls:
		if FrontWorks._seg_dist(p, e[0], e[1]) < r + 0.75:
			return "wall"
	for i in range(maxi(s.track.size() - 1, 0)):
		if not on_track and FrontWorks._seg_dist(p, s.track[i], s.track[i + 1]) < r + TRACK_KEEP:
			return "track"
	for d: Array in _doors:
		var dp: Vector2 = d[0]
		var dn: Vector2 = d[1]
		if p.distance_to(dp) < DOOR_KEEP + r:
			return "door"
		var rel: = p - dp
		if rel.dot(dn) > 0.0 and rel.dot(dn) < DOOR_OUT + r and absf(rel.dot(dn.orthogonal())) < DOOR_SIDE + r:
			return "door"
	for q: Array in _down:
		if (q[0] as Vector2).distance_to(p) < float(q[1]) + r + 0.3:
			return "down"



	var foot: = minf(r, 0.6)
	var rect: = Rect2(p - Vector2(foot, foot), Vector2(foot, foot) * 2.0)
	if _arena.plan != null and not _arena.plan.rect_clear_of_roads(rect, 0.1):
		return "road"
	if _arena.water != null and not _arena.water.rect_dry(rect.grow(0.1), Arena.WATER_MARGIN):
		return "water"
	if not _arena.solids_near(Vector3(p.x, 0.4, p.y), foot + 0.15, 0.25).is_empty():
		return "solid"
	return ""




func _place_bare(kind: String, at: Vector2, yaw: float) -> void :
	_put(kind, at, yaw)
	placed[kind] = int(placed.get(kind, 0)) + 1


func _place_kind(kind: String, at: Vector2, yaw: float, r: float) -> void :
	if kind.begins_with("garden_bed"):

		if not _place.has(kind):
			_place[kind] = []
		(_place[kind] as Array).append(Transform3D(Basis(Vector3.UP, yaw), Vector3(at.x, 0.0, at.y)))
		pieces += 1
	else:
		_put(kind, at, yaw)
	_down.append([at, r])
	placed[kind] = int(placed.get(kind, 0)) + 1


func _snowman(kind: String, at: Vector2, face: float) -> void :
	var node: = _single(kind, at, face)
	if node == null:
		return
	var f: Vector3 = FOOT[kind]
	var box: = _arena.add_box(Vector3(at.x, 0.0, at.y), f, null, 
		{"dress": false, "slots": false, "sight": false})
	snowmen.append({"node": node, "box": box, "at": Vector3(at.x, 0.0, at.y), 
		"r": f.x * 0.5, "down": false})
	_down.append([at, f.x * 0.5])
	placed[kind] = int(placed.get(kind, 0)) + 1


func summary() -> String:
	var parts: PackedStringArray = []
	for k in placed:
		parts.append("%s %d" % [k, int(placed[k])])
	return "farm yard: %s (refused: %s)" % [", ".join(parts), str(_why)]
