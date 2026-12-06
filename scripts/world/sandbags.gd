class_name Sandbags
extends Node3D















































const BAG: = Vector3(0.5, 0.19, 0.31)






const JITTER_XZ: = 0.045
const JITTER_Y: = 0.022
const JITTER_YAW: = 0.1





const BAG_CHAMFER: = 0.085





const HEIGHT: = 1.06




const THICK: = BAG.z * 2.0




const BURY: = 0.06



const BODY_R: = 0.38



const EVICT: = BODY_R + 0.1




var game: Node = null
var team: = 0

var boxes: Array = []



var _arena: Node = null
static var own_map_on: bool = not UserArgs.args.has("--oldbagsmap")

static var stale_dropped: = 0
var _holder: Node3D = null


var spans: Array = []
var height: = HEIGHT



var progress: = 1.0
var _registered: = false





static var _no_nav: = -1


static func on_grid() -> bool:
	if _no_nav < 0:
		_no_nav = 1 if UserArgs.args.has("--nosangarnav") else 0
	return _no_nav == 0






static func run(g: Node, from: Vector3, to: Vector3, h: = HEIGHT) -> Sandbags:
	var s: = Sandbags.new()
	s.game = g
	s.height = h
	s.spans.append([from, to])
	return s





func raise(under: Node, owner_team: = 0) -> void :
	team = owner_team
	if Net.role != Net.Role.OFF or ReplayRec.solo:
		NetWorks.bags_born(game, self, under)
	if on_grid():
		_keep_off_holes()
	under.add_child(self)
	_redraw()
	if progress >= 1.0:
		_register()













func set_progress(f: float, tell: = true) -> void :
	var was: = progress
	progress = clampf(f, 0.0, 1.0)
	if is_equal_approx(was, progress):
		return
	_redraw()
	if progress >= 1.0 and not _registered:
		_register(tell)


		if Net.tells() and not (get_parent() is Fortification):
			NetWorks.note(game, [NetWorks.Ev.BAGS_DONE, self])


func _own_map() -> bool:
	if not own_map_on:
		return true
	var a = game.get("arena") if game != null and is_instance_valid(game) else null
	return a != null and _arena != null and is_instance_valid(_arena) and a == _arena












func remove(tell: = true) -> void :
	if NetWorks.outer(game) and not (get_parent() is Fortification):
		NetWorks.root(game, remove.bind(tell), [NetWorks.Ev.BAGS_OFF, self, tell])
		return
	_deregister(tell)
	if is_inside_tree():
		get_parent().remove_child(self)
	queue_free()




func _redraw() -> void :
	if _holder != null and is_instance_valid(_holder):



		_holder.get_parent().remove_child(_holder)
		_holder.queue_free()
	_holder = Node3D.new()
	_holder.name = "bags"
	add_child(_holder)

	var batch: = BoxBatch.new()



	var mats: = [StructureMat.mat("sandbag"), StructureMat.mat("sandbag_2")]
	var rng: = RandomNumberGenerator.new()



	var anchor: Vector3 = spans[0][0] if not spans.is_empty() else Vector3.ZERO
	rng.seed = hash(int(anchor.x * 97.0) + int(anchor.z * 193.0) * 7919)

	var courses: int = maxi(1, int(round(height / BAG.y)))




	var lift: float = float(courses) * progress
	var n: = 0
	for si in spans.size():
		var a: Vector3 = spans[si][0]
		var b: Vector3 = spans[si][1]
		var d: = b - a
		d.y = 0.0
		var length: = d.length()
		if length < 0.05:
			continue
		var dir: = d / length
		var yaw: = atan2(dir.x, dir.z)
		var per: int = maxi(1, int(round(length / BAG.x)))
		var step: = length / float(per)
		for c in courses:
			var have: float = clampf(lift - float(c), 0.0, 1.0)
			if have <= 0.0:
				break



			var lap: float = 0.0 if c % 2 == 0 else step * 0.5
			for i in per:
				var along: float = lap + step * (float(i) + 0.5)
				if along > length:
					continue
				var at: = a + dir * along
				at += Vector3(rng.randf_range( - JITTER_XZ, JITTER_XZ), 0.0, 
					rng.randf_range( - JITTER_XZ, JITTER_XZ))




				if have < 1.0 and rng.randf() > have:
					continue
				at.y = BAG.y * (float(c) + 0.5) - BURY\
				+ rng.randf_range( - JITTER_Y, JITTER_Y)
				var basis: = Basis(Vector3.UP, yaw + rng.randf_range(
					- JITTER_YAW, JITTER_YAW))
				batch.add(to_local(a) + (at - a), Vector3(BAG.x * 1.04, 
					BAG.y, THICK), mats[(i + c) % 2], basis, true, BAG_CHAMFER)
				n += 1
	batch.flush(_holder)
	SnowCap.apply(_holder, StructureMat.winter)
























func _register(tell: = true) -> void :
	if _registered or game == null or game.get("arena") == null:
		return
	_registered = true
	_arena = game.arena
	var nav: = on_grid()
	var mat: = StructureMat.mat("sandbag")
	var patch: = Rect2()
	for s in spans:
		var a: Vector3 = s[0]
		var b: Vector3 = s[1]
		var d: = b - a
		d.y = 0.0
		var length: = d.length()
		if length < 0.05:
			continue
		var mid: = (a + b) * 0.5
		mid.y = 0.0
		var yaw: = atan2(d.x, d.z)







		var size: = Vector3(
			absf(sin(yaw)) * length + absf(cos(yaw)) * THICK, 
			height, absf(cos(yaw)) * length + absf(sin(yaw)) * THICK)
		var id: int = game.arena.add_box(mid, size, mat, {
			"dress": false, 
			"walk": nav, 







			"slots": not nav, 



			"fixed": false, 
			"frail": true, 
			"rammable": true, 
		})
		if id >= 0:
			boxes.append(id)
			var r: = Rect2(mid.x - size.x * 0.5, mid.z - size.z * 0.5, size.x, size.z)
			patch = r if patch.size.x <= 0.0 else patch.merge(r)
	if nav and not boxes.is_empty():
		_evict()
		if tell:
			announce(game, patch, touched_ids())


func _deregister(tell: = true) -> void :
	if game == null or game.get("arena") == null or not _own_map():

		if not boxes.is_empty() and game != null and game.get("arena") != null:
			stale_dropped += 1
		boxes.clear()
		_registered = false
		return

	var patch: = footprint()
	var ids: = touched_ids()
	for id in boxes:
		game.arena.remove_box(int(id))
	boxes.clear()
	_registered = false



	if tell:
		announce(game, patch, ids)





















static func announce(g: Node, patch: Rect2, ids: PackedInt32Array) -> void :
	if not on_grid() or g == null or not is_instance_valid(g):
		return
	if g.get("trench") == null or g.get("map") == null:
		return
	if patch.size.x > 0.0 and g.has_method("rebuild_terrain_near"):
		g.rebuild_terrain_near(patch, false)
	if not ids.is_empty() and g.has_method("_after_geometry_change"):
		g._after_geometry_change(ids, [])





func footprint() -> Rect2:
	var out: = Rect2()
	if game == null or game.get("arena") == null or not _own_map():
		return out
	for id in boxes:
		var b: Dictionary = game.arena.boxes[int(id)]
		if b.get("dead", false):
			continue
		var r: = _rect(b)
		out = r if out.size.x <= 0.0 else out.merge(r)
	return out









func touched_ids() -> PackedInt32Array:
	var out: = PackedInt32Array()
	if game == null or game.get("arena") == null or boxes.is_empty() or not _own_map():
		return out
	var arena = game.arena
	var reach: = CoverSystem.STANDOFF + CoverSystem.SOLDIER_RADIUS
	var seen: = {}
	var rects: Array[Rect2] = []
	for id in boxes:
		seen[int(id)] = true
		out.append(int(id))
		var b: Dictionary = arena.boxes[int(id)]
		if not b.get("dead", false):
			rects.append(_rect(b).grow(reach))
	if rects.is_empty():
		return out
	var all: Rect2 = rects[0]
	for r in rects:
		all = all.merge(r)
	var mid: = Vector3(all.get_center().x, 0.0, all.get_center().y)
	for i: int in arena._near_boxes(mid, all.size.length() * 0.5, arena.boxes.size()):
		if seen.has(i):
			continue
		seen[i] = true
		var b: Dictionary = arena.boxes[i]
		if b.get("dead", false):
			continue
		var q: = _rect(b)
		for r in rects:
			if r.intersects(q):
				out.append(i)
				break
	return out


static func _rect(b: Dictionary) -> Rect2:
	var c: Vector3 = b.center
	var s: Vector3 = b.size
	return Rect2(c.x - s.x * 0.5, c.z - s.z * 0.5, s.x, s.z)











func _evict() -> void :
	var men = game.get("soldiers")

	if men == null or Net.puppet():
		return
	var rects: Array[Rect2] = []
	for id in boxes:
		var b: Dictionary = game.arena.boxes[int(id)]
		var c: Vector3 = b.center
		var z: Vector3 = b.size
		rects.append(Rect2(c.x - z.x * 0.5, c.z - z.z * 0.5, z.x, z.z))
	for s in men:
		if not is_instance_valid(s) or s.dead or s.stowed():
			continue
		var p: Vector3 = s.global_position


		if p.y < -0.6 or p.y > height:
			continue
		var here: = Vector2(p.x, p.z)
		var best: = here
		var best_d: = INF
		for q in rects:
			if not q.grow(BODY_R).has_point(here):
				continue
			for cand: Vector2 in [
					Vector2(q.position.x - EVICT, p.z), Vector2(q.end.x + EVICT, p.z), 
					Vector2(p.x, q.position.y - EVICT), Vector2(p.x, q.end.y + EVICT)]:
				var clear: = true
				for o in rects:
					if o.grow(BODY_R).has_point(cand):
						clear = false
						break
				if not clear:
					continue
				var d: = cand.distance_to(here)
				if d < best_d:
					best_d = d
					best = cand
		if best_d < INF:
			s.global_position = Vector3(best.x, p.y, best.y)
			s.halt()












func _keep_off_holes() -> void :
	var net = game.get("trench") if game != null else null
	if net == null:
		return
	var kept: Array = []
	for sp in spans:
		if not _over_hole(net, sp[0], sp[1]):
			kept.append(sp)
	spans = kept




static func _over_hole(net, a: Vector3, b: Vector3) -> bool:
	var d: = Vector3(b.x - a.x, 0.0, b.z - a.z)
	var across: = Vector3.ZERO
	if d.length_squared() > 0.0001:
		across = Vector3( - d.z, 0.0, d.x).normalized() * (THICK * 0.5)
	for t: float in [0.0, 0.5, 1.0]:
		var m: Vector3 = a.lerp(b, t)
		for p: Vector3 in [m, m + across, m - across]:
			if net.contains_point(p):
				return true
			for r: Rect2 in net.carves:
				if r.has_point(Vector2(p.x, p.z)):
					return true
	return false
