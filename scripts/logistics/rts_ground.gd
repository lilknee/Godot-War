class_name RtsGround
extends RefCounted










































const CELL: = 4.0


const ROOF_REACH: = preload("res://scripts/ai/roof_reach.gd")
const BLOCK_TAKE: = preload("res://scripts/ai/block_take.gd")

const ORIGINS: = 7

const REFRESH: = 45.0

const REACH: = 130.0

const RING: = 40.0

const DEFILE_NEAR: = 24.0
const DEFILE_FAR: = 78.0




const LOS_SAMPLES: = 16

const HULL_ROOM: = 3.2

const SHOULDER_ANGLES: Array[float] = [0.45, -0.45, 0.85, -0.85, 1.3, -1.3]

const NEST_SPACING: = 12.0

var game: Node = null
var net: SupplyNet = null

var _corr: = {}








var _designs: = {}
var _samples: = 0




var _pending: = {}


var _slots: = 1


func setup(g: Node, n: SupplyNet) -> void :
	game = g
	net = n









func corridors(team: int, f: Fob, pic: RtsPicture) -> Dictionary:
	if f == null or not is_instance_valid(f) or game == null or game.map == null:
		return {}
	var id: = f.get_instance_id()
	var have: Dictionary = _corr.get(id, {})
	if not have.is_empty() and _now() - float(have. when ) < REFRESH:
		return have


	if not _pending.has(id):
		var origins: = _origins(team, f, pic)
		_pending[id] = {"team": team, "origins": origins, "i": 0, "cells": {}, 
			"entries": [], "n": 0, "home": f.global_position}
	return have





func service() -> bool:
	_slots = 1
	if _pending.is_empty() or game == null or game.map == null:
		return false
	var id: int = _pending.keys()[0]
	var job: Dictionary = _pending[id]
	var f = instance_from_id(id)
	if f == null or not is_instance_valid(f):
		_pending.erase(id)
		return true
	var origins: Array = job.origins
	if int(job.i) < origins.size():
		var o: Vector3 = origins[int(job.i)]
		job.i = int(job.i) + 1
		var route: PackedVector3Array = game.map.coarse_route(o, job.home, int(job.team))
		_samples += 1
		if not route.is_empty():
			job.n = int(job.n) + 1
			_raster(job, o, route)
		_pending[id] = job
		return true


	var rec: = _finish(job)
	_corr[id] = rec
	_designs.erase(id)
	_pending.erase(id)
	return true


func _raster(job: Dictionary, o: Vector3, route: PackedVector3Array) -> void :
	var home: Vector3 = job.home
	var cells: Dictionary = job.cells
	var prev: Vector3 = o
	var entered: = false
	for w in route:
		var seg: = Vector3(w.x, 0.0, w.z) - Vector3(prev.x, 0.0, prev.z)
		var len: = seg.length()
		var steps: = maxi(int(ceil(len / (CELL * 0.5))), 1)
		for k in steps + 1:
			var pt: Vector3 = Vector3(prev.x, 0.0, prev.z) + seg * (float(k) / float(steps))
			var d: = Vector2(pt.x - home.x, pt.z - home.z).length()
			if d > REACH:
				continue
			var c: = _cell(pt)
			cells[c] = int(cells.get(c, 0)) + 1
			if not entered and d <= RING:
				(job.entries as Array).append(pt)
				entered = true
		prev = w
	job.cells = cells


func _finish(job: Dictionary) -> Dictionary:
	var home: Vector3 = job.home
	var cells: Dictionary = job.cells
	var entries: Array = job.entries
	if int(job.n) == 0 or cells.is_empty():
		return {"when": _now(), "cells": {}, "hull": {}, "n": 0, "peak": 0, 
			"defile": Vector3.INF, "axis": Vector3.INF, "entries": []}
	var peak: = 0
	var defile: = Vector3.INF
	var best: = 0.0
	var hull: = {}
	for c in cells:
		var at: = _centre(c)
		var count: int = cells[c]
		peak = maxi(peak, count)
		if game.map.room_at(at) >= HULL_ROOM:
			hull[c] = true
		var d: = Vector2(at.x - home.x, at.z - home.z).length()
		if d < DEFILE_NEAR or d > DEFILE_FAR:
			continue
		var score: = float(count) - d / DEFILE_FAR * 0.5
		if score > best:
			best = score
			defile = at
	var axis: = Vector3.INF
	if not entries.is_empty():
		var sum: = Vector3.ZERO
		for e in entries:
			sum += e
		var mean: Vector3 = sum / float(entries.size())
		var d2: = mean - home
		d2.y = 0.0
		if d2.length_squared() > 1.0:
			axis = d2.normalized()
	return {"when": _now(), "cells": cells, "hull": hull, "n": int(job.n), 
		"peak": peak, "defile": defile, "axis": axis, "entries": entries}



func _design(team: int, f: Fob, pic: RtsPicture) -> Dictionary:
	var corr: = corridors(team, f, pic)
	var id: = f.get_instance_id()
	var d: Dictionary = _designs.get(id, {})
	if not d.is_empty() and float(d. when ) == float(corr.get("when", -1.0)):
		return d
	d = {"when": float(corr.get("when", -1.0))}
	_designs[id] = d
	return d






func _origins(team: int, f: Fob, pic: RtsPicture) -> Array:
	var out: Array = []
	var home: Vector3 = f.global_position
	if pic != null:
		for id in pic.bases:
			out.append(pic.bases[id].at)
		for id in pic.sheds:
			out.append(pic.sheds[id].at)
		var peak: = pic.heat_peak()
		if peak != Vector3.INF:
			out.append(peak)
	var foe: = _enemy_of(team)
	var gate: = _gate_of(foe)
	if gate != Vector3.INF:
		out.append(gate)
		var across: = gate - home
		across.y = 0.0
		if across.length_squared() > 1.0:
			var side: = across.normalized().cross(Vector3.UP)
			var half: float = game.arena.half - 12.0 if game.arena != null else 100.0
			for k in [1.0, -1.0]:
				var jit: Vector3 = gate + side * (60.0 * k) - across.normalized() * 30.0
				jit.x = clampf(jit.x, - half, half)
				jit.z = clampf(jit.z, - half, half)
				out.append(jit)

	out.sort_custom( func(a, b): return a.distance_to(home) > b.distance_to(home))
	if out.size() > ORIGINS:
		out.resize(ORIGINS)
	return out






func nest_sites(team: int, f: Fob, out: Vector3, want: int, pic: RtsPicture) -> Array:
	if want <= 0 or game == null or game.trench == null:
		return []
	var d: = _design(team, f, pic)
	if d.has("nests"):
		var cached: Array = d.nests


		if cached.is_empty():
			d.erase("nests")
		else:
			return cached.slice(0, mini(want, cached.size()))
	if not _take_slot():
		return []
	var sites: = _nest_sites(team, f, out, 8, pic)
	d["nests"] = sites
	return sites.slice(0, mini(want, sites.size()))


func _nest_sites(team: int, f: Fob, out: Vector3, want: int, pic: RtsPicture) -> Array:
	var corr: = corridors(team, f, pic)
	var axis: Vector3 = corr.get("axis", Vector3.INF)
	if axis == Vector3.INF:
		axis = out
	var home: Vector3 = f.global_position





	var ring: float = RtsEngineer.BELT_R + TrenchNet.CELL * 1.5
	var cands: Array = []
	var base_a: = atan2(axis.z, axis.x)
	var tn: TrenchNet = game.trench
	for off in SHOULDER_ANGLES:
		var a: float = base_a + off
		var at: = home + Vector3(cos(a), 0.0, sin(a)) * ring



		var lip_at: = _lip_near(tn, team, at, axis)
		if lip_at != Vector3.INF:
			cands.append({"at": lip_at, "score": _coverage(lip_at, corr, 70.0) + LIP_BONUS})
			continue
		var c: Vector2i = tn.cell_of(at)
		if not tn.can_place_nest(c):
			continue
		var score: = _coverage(at, corr, 70.0)

		var defile: Vector3 = corr.get("defile", Vector3.INF)
		if defile != Vector3.INF:
			var to: = defile - at
			to.y = 0.0
			if to.length_squared() > 1.0 and game.map.sight_clear(at, defile):
				var ang: = absf(to.normalized().angle_to(axis))
				if ang > 0.5 and ang < 1.35:
					score += 0.3
				score += 0.2
		cands.append({"at": tn.centre_of(c), "score": score})
	cands.sort_custom( func(a, b): return a.score > b.score)
	var picked: Array = []
	for cnd in cands:
		if picked.size() >= want:
			break
		var clash: = false
		for p in picked:
			if (p as Vector3).distance_to(cnd.at) < NEST_SPACING:
				clash = true
				break
		if not clash:
			picked.append(cnd.at)
	return picked




const LIP_NEAR: = 6.0
const LIP_BONUS: = 0.35





func _lip_near(tn: TrenchNet, team: int, at: Vector3, axis: Vector3) -> Vector3:
	if not MgNest.lip_on or tn.runs == null:
		return Vector3.INF
	for r: float in [0.0, 3.0, LIP_NEAR]:
		var n: = 1 if r == 0.0 else 8
		for k in n:
			var q: = at + Vector3(cos(TAU * float(k) / float(n)), 0.0, 
				sin(TAU * float(k) / float(n))) * r
			if tn.runs.sdf(q.x, q.z) > TrenchRuns.GUN_LIP_REACH:
				continue
			var site: = tn.nest_lip(q, team, axis)
			if bool(site.get("ok", false)):
				return site.at
	return Vector3.INF



func tower_site(team: int, f: Fob, out: Vector3, pic: RtsPicture) -> Vector3:
	if game == null or game.trench == null:
		return Vector3.INF
	var d: = _design(team, f, pic)
	if d.has("tower"):
		return d.tower
	if not _take_slot():
		return Vector3.INF
	var at: = _tower_site(team, f, out, pic)
	d["tower"] = at
	return at


func _tower_site(team: int, f: Fob, out: Vector3, pic: RtsPicture) -> Vector3:
	var corr: = corridors(team, f, pic)
	var axis: Vector3 = corr.get("axis", Vector3.INF)
	if axis == Vector3.INF:
		axis = out
	var home: Vector3 = f.global_position
	var ring: float = RtsEngineer.BELT_R + 5.0
	var best: = Vector3.INF
	var best_s: = -1.0
	var base_a: = atan2(axis.z, axis.x)
	for off in [0.7, -0.7, 1.05, -1.05, 1.4, -1.4, 2.0, -2.0]:
		var a: float = base_a + off
		var at: = home + Vector3(cos(a), 0.0, sin(a)) * ring
		if Tower.placement_error(game, at, team) != "":
			continue
		var s: = _coverage(at, corr, 110.0)
		if s > best_s:
			best_s = s
			best = at
	return best




func trap_cells(team: int, f: Fob, want: int, pic: RtsPicture) -> Array:
	if want <= 0 or game == null or game.trench == null:
		return []
	var d: = _design(team, f, pic)
	if d.has("traps"):
		var cached: Array = d.traps
		return cached.slice(0, mini(want, cached.size()))
	if not _take_slot():
		return []
	var cells: = _trap_cells(team, f, 16, pic)
	d["traps"] = cells
	return cells.slice(0, mini(want, cells.size()))


func _trap_cells(team: int, f: Fob, want: int, pic: RtsPicture) -> Array:
	var corr: = corridors(team, f, pic)
	var hull: Dictionary = corr.get("hull", {})
	if hull.is_empty():
		return []
	var home: Vector3 = f.global_position
	var axis: Vector3 = corr.get("axis", Vector3.INF)
	if axis == Vector3.INF:
		return []

	var cells: Dictionary = corr.cells
	var at: = Vector3.INF
	var best: = 0.0
	for c in hull:
		var p: = _centre(c)
		var d: = Vector2(p.x - home.x, p.z - home.z).length()
		if d < DEFILE_NEAR + 8.0 or d > DEFILE_FAR:
			continue
		var score: = float(cells.get(c, 0)) - d / DEFILE_FAR * 0.5
		if score > best:
			best = score
			at = p
	if at == Vector3.INF:
		return []
	var perp: = Vector3( - axis.z, 0.0, axis.x)
	var reach: float = float(want) * 0.5 * TrenchNet.CELL
	var tn: TrenchNet = game.trench
	var line: Array = tn.line(tn.cell_of(at - perp * reach), tn.cell_of(at + perp * reach))
	var out: Array = []
	for c: Vector2i in line:
		if out.size() >= want:
			break
		if tn.can_place_job(c, TrenchNet.JOB_TRAPS):
			out.append(c)
	return out











func trap_line(team: int, f: Fob, sections: int, pic: RtsPicture, 
		near: = DEFILE_NEAR + 8.0, far: = DEFILE_FAR) -> PackedVector2Array:
	if sections <= 0 or game == null or game.trench == null or game.get("map") == null:
		return PackedVector2Array()
	var d: = _design(team, f, pic)
	var ck: = _trap_key(near, sections)
	if d.has(ck):
		return d[ck]




	if float(d.get("when", -1.0)) < 0.0:
		return PackedVector2Array()
	if not _take_slot():
		return PackedVector2Array()
	var line: = _trap_line(team, f, sections, pic, near, far)
	d[ck] = line
	return line





func trap_line_known(team: int, f: Fob, sections: int, pic: RtsPicture, 
		near: = DEFILE_NEAR + 8.0) -> bool:
	if sections <= 0 or game == null or game.trench == null or game.get("map") == null\
	or f == null or not is_instance_valid(f):
		return true
	return _design(team, f, pic).has(_trap_key(near, sections))


static func _trap_key(near: float, sections: int) -> String:
	return "trap_line_%d_%d" % [int(near), sections]


func _trap_line(team: int, f: Fob, sections: int, pic: RtsPicture, near: float, 
		far: float) -> PackedVector2Array:
	var corr: = corridors(team, f, pic)
	var hull: Dictionary = corr.get("hull", {})
	var axis: Vector3 = corr.get("axis", Vector3.INF)
	if hull.is_empty() or axis == Vector3.INF:
		return PackedVector2Array()
	var home: Vector3 = f.global_position
	var cells: Dictionary = corr.cells
	var at: = Vector3.INF
	var best: = 0.0
	for c in hull:
		var p: = _centre(c)
		var dd: = Vector2(p.x - home.x, p.z - home.z).length()
		if dd < near or dd > far:
			continue
		var score: = float(cells.get(c, 0)) - dd / far * 0.5
		if score > best:
			best = score
			at = p
	if at == Vector3.INF:
		return PackedVector2Array()
	var perp: = Vector3( - axis.z, 0.0, axis.x)
	var cap: = float(sections) * TrenchNet.CELL
	var map = game.map
	var e1: float = float(map.drive_reach(at, perp, cap)) + 1.5
	var e2: float = float(map.drive_reach(at, - perp, cap)) + 1.5
	var a1: = cap * 0.5
	var a2: = cap * 0.5
	if e1 + e2 <= cap:
		a1 = e1
		a2 = e2
	elif e1 < cap * 0.5:
		a1 = e1
		a2 = cap - e1
	elif e2 < cap * 0.5:
		a2 = e2
		a1 = cap - e2
	var p1: = at + perp * a1
	var p2: = at - perp * a2
	return TrenchBrush.resample(PackedVector2Array([Vector2(p2.x, p2.z), Vector2(p1.x, p1.z)]), 
		TrenchBrush.STEP)



func pit_site(team: int, f: Fob, out: Vector3, pic: RtsPicture) -> Vector3:
	if game == null or game.trench == null:
		return Vector3.INF
	var d: = _design(team, f, pic)
	if d.has("pit"):
		return d.pit
	if not _take_slot():
		return Vector3.INF
	var at: = _pit_site(team, f, out, pic)
	d["pit"] = at
	return at


func _pit_site(team: int, f: Fob, out: Vector3, pic: RtsPicture) -> Vector3:
	var corr: = corridors(team, f, pic)
	var axis: Vector3 = corr.get("axis", Vector3.INF)
	if axis == Vector3.INF:
		axis = out
	var home: Vector3 = f.global_position
	var base_a: = atan2(axis.z, axis.x)



	var yaw: = TankPit.yaw_of(Vector3(axis.x, 0.0, axis.z))
	var d: = _design(team, f, pic)
	for off in [0.9, -0.9, 1.25, -1.25, 0.55, -0.55]:
		var a: float = base_a + off
		var at: = home + Vector3(cos(a), 0.0, sin(a)) * (RtsEngineer.FIRE_R + 7.0)
		if TankPit.placement_error(game, at, team, yaw) == "":
			d["pit_yaw"] = yaw
			return at
	return Vector3.INF




func pit_yaw(team: int, f: Fob, pic: RtsPicture) -> float:
	var d: = _design(team, f, pic)
	return float(d.get("pit_yaw", INF))





func funnel_cells(team: int, f: Fob, pic: RtsPicture) -> Array:
	if game == null or game.trench == null:
		return []
	var d: = _design(team, f, pic)
	if d.has("funnel"):
		return d.funnel
	if not _take_slot():
		return []
	var cells: = _funnel_cells(team, f, pic)
	d["funnel"] = cells
	return cells


func _funnel_cells(team: int, f: Fob, pic: RtsPicture) -> Array:
	var corr: = corridors(team, f, pic)
	var cells: Dictionary = corr.get("cells", {})
	var defile: Vector3 = corr.get("defile", Vector3.INF)
	var axis: Vector3 = corr.get("axis", Vector3.INF)
	if cells.is_empty() or defile == Vector3.INF or axis == Vector3.INF:
		return []
	var home: Vector3 = f.global_position
	var peak: int = int(corr.get("peak", 1))
	var gaps: Array = []
	for c in cells:
		var count: int = cells[c]
		if count > maxi(1, int(float(peak) * 0.35)):
			continue
		var p: = _centre(c)
		var d: = Vector2(p.x - home.x, p.z - home.z).length()
		if d < 30.0 or d > 70.0:
			continue
		if p.distance_to(defile) < 16.0:
			continue
		var clash: = false
		for g in gaps:
			if (g as Vector3).distance_to(p) < 20.0:
				clash = true
				break
		if not clash:
			gaps.append(p)
		if gaps.size() >= 2:
			break
	var tn: TrenchNet = game.trench
	var perp: = Vector3( - axis.z, 0.0, axis.x)
	var out: Array = []
	for g in gaps:
		var line: Array = tn.line(tn.cell_of(g - perp * TrenchNet.CELL * 1.2), 
			tn.cell_of(g + perp * TrenchNet.CELL * 1.2))
		for c: Vector2i in line:
			if tn.can_place_job(c, TrenchNet.JOB_WALL):
				out.append(c)
	return out




func house_for(team: int, f: Fob, pic: RtsPicture) -> Variant:
	if game == null or game.arena == null:
		return null
	var d: = _design(team, f, pic)
	if d.has("house"):
		var b = d.house
		if b == null or b.fallen or _garrisoned(b, team):
			return null
		return b
	if not _take_slot():
		return null
	var found = _house_for(team, f, pic)
	d["house"] = found
	return found


func _house_for(team: int, f: Fob, pic: RtsPicture) -> Variant:
	var corr: = corridors(team, f, pic)
	var cells: Dictionary = corr.get("cells", {})
	if cells.is_empty():
		return null
	var home: Vector3 = f.global_position
	var best = null
	var best_s: = 0.0
	for b in game.arena.buildings:
		if b == null or b.fallen or b.windows.is_empty():
			continue
		var d: = Vector2(b.centre.x - home.x, b.centre.z - home.z).length()
		if d < 22.0 or d > 72.0:
			continue
		if _garrisoned(b, team):
			continue

		var r: Rect2 = b.rect.grow(6.0)




		if b.get("block") != null and not BLOCK_TAKE.old and ROOF_REACH.on:
			r = b.rect.grow(12.0)
		var s: = 0.0
		for c in cells:
			var p: = _centre(c)
			if r.has_point(Vector2(p.x, p.z)):
				s += float(cells[c])
		if s > best_s:
			best_s = s
			best = b
	return best


func _garrisoned(b, team: int) -> bool:
	for s in game.soldiers:
		if s.team != team or s.dead:
			continue
		var br = s.brain
		if br != null and is_instance_valid(br) and br.get("order_house") == b:
			return true
	return false




func road_ambush(a: Vector3, b: Vector3, off: = 16.0) -> Dictionary:
	if game == null or game.map == null:
		return {}
	var along: = b - a
	along.y = 0.0
	if along.length_squared() < 1.0:
		return {}
	var dir: = along.normalized()
	var perp: = Vector3( - dir.z, 0.0, dir.x)
	for t in [0.5, 0.4, 0.6, 0.35, 0.65]:
		var watch: Vector3 = a + along * t
		for side in [1.0, -1.0]:
			var post: Vector3 = watch + perp * (off * side)
			if game.map.covers(post) and game.map.is_solid_world(post):
				continue
			if not game.map.sight_clear(post, watch):
				continue
			return {"post": post, "watch": watch}
	return {}









func road_guard_post(path: PackedVector3Array, at: Vector3, toward: Vector3, 
		team: int, off: = 14.0) -> Dictionary:
	if game == null or game.map == null or path.size() < 2:
		return {}
	var q: = Vector2(at.x, at.z)
	var best_d: = INF
	var watch: = Vector3.INF
	var dir: = Vector3.ZERO
	for i in path.size() - 1:
		var a: = Vector2(path[i].x, path[i].z)
		var b: = Vector2(path[i + 1].x, path[i + 1].z)
		var ab: = b - a
		if ab.length_squared() < 0.01:
			continue
		var t: = clampf((q - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		var p: = a + ab * t
		var d: = q.distance_to(p)
		if d < best_d:
			best_d = d
			watch = Vector3(p.x, 0.0, p.y)
			dir = Vector3(ab.x, 0.0, ab.y).normalized()
	if watch == Vector3.INF:
		return {}
	var perp: = Vector3( - dir.z, 0.0, dir.x)
	var first: = 1.0
	if toward != Vector3.INF and (toward - watch).dot(perp) < 0.0:
		first = -1.0
	var best: = {}
	var best_sc: = - INF
	for side in [first, - first]:
		for along in [0.0, 10.0, -10.0]:
			for o in [off, off * 0.6]:
				var w2: Vector3 = watch + dir * float(along)
				var post: Vector3 = w2 + perp * (float(o) * float(side))
				if not game.map.covers(post) or game.map.is_solid_world(post):
					continue
				if not game.map.sight_clear(post, w2):
					continue
				var cover: = 0
				if game.get("cover") != null and game.cover != null:
					for c: CoverPoint in game.cover.near(post, SoldierBrain.DEFEND_RADIUS, team):
						if c.carrier == null and c.is_valid() and Vector2(c.position.x - post.x, 
								c.position.z - post.z).length() <= SoldierBrain.DEFEND_RADIUS:
							cover += 1
				var sc: float = minf(float(cover), 4.0) + (0.6 if float(side) == first else 0.0)\
				- absf(float(along)) * 0.02
				if sc > best_sc:
					best_sc = sc
					best = {"post": post, "watch": w2}
	return best





func _coverage(from: Vector3, corr: Dictionary, r: float) -> float:
	var cells: Dictionary = corr.get("cells", {})
	if cells.is_empty() or game.map == null:
		return 0.0
	var near: Array = []
	for c in cells:
		var p: = _centre(c)
		if Vector2(p.x - from.x, p.z - from.z).length() <= r:
			near.append(p)
	if near.is_empty():
		return 0.0
	var stride: = maxi(int(ceil(float(near.size()) / float(LOS_SAMPLES))), 1)
	var seen: = 0
	var asked: = 0
	var i: = 0
	while i < near.size():
		asked += 1
		if game.map.sight_clear(from, near[i]):
			seen += 1
		i += stride
	return float(seen) / float(maxi(asked, 1))





func redraw(f: Fob, what: String) -> void :
	if f == null or not is_instance_valid(f):
		return
	var d: Dictionary = _designs.get(f.get_instance_id(), {})
	d.erase(what)



func _take_slot() -> bool:
	if _slots <= 0:
		return false
	_slots -= 1
	return true


func _cell(p: Vector3) -> Vector2i:
	return Vector2i(int(floor(p.x / CELL)), int(floor(p.z / CELL)))


func _centre(c: Vector2i) -> Vector3:
	return Vector3((float(c.x) + 0.5) * CELL, 0.0, (float(c.y) + 0.5) * CELL)


func _gate_of(t: int) -> Vector3:
	if net != null and t >= 0 and t < net.gates.size() and net.gates[t] != Vector3.INF:
		return net.gates[t]
	if game != null and game.arena != null and t >= 0 and t < game.arena.spawns.size():
		return game.arena.spawns[t]
	return Vector3.INF



func _enemy_of(t: int) -> int:
	return RtsFoe.pick(game, t)


func _now() -> float:
	return float(SimClock.ms()) * 0.001



func summary(team: int) -> String:
	if _corr.is_empty():
		return ""
	var with: = 0
	var routes: = 0
	for id in _corr:
		var f = instance_from_id(id)
		if f == null or not is_instance_valid(f) or f.team != team:
			continue
		if int(_corr[id].get("n", 0)) > 0:
			with += 1
			routes += int(_corr[id].n)
	return " corr=%d/%dr%s" % [with, routes, "" if _pending.is_empty() else "+"]
