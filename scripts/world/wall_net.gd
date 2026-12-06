class_name WallNet
extends Node3D




































































const CELL: = TrenchNet.CELL












const HEIGHT: = 4.2




const THICK: = 0.6



const PIER_T: = 0.84




const COPE_H: = 0.16
const COPE_OUT: = 0.07




const CREST_STEPS: = 3











const WIRE_R: = 0.26



const WIRE_TURNS_PER_M: = 1.72
const WIRE_SEGS: = 7


const WIRE_G: = 0.034


const POST_STUB: = 0.22
const POST_ARM: = 0.56
const POST_LEAN: = 0.46
const POST_T: = 0.05




const CHAMFER: = 0.035




const FOOT_H: = 0.34
const FOOT_OUT: = 0.16


const BURY: = 0.12





const HITS: = 3









const HIT_MIN: = 1.8



const HIT_HEAVY: = 4.0




const HIT_GAP: = 0.35



const STAGE_H: = [1.0, 0.88, 0.74]


const STAGE_BITE: = [0.0, 0.34, 0.62]













const LANE: = 1.0



const EVICT: = 0.52




var game: Node = null
var trench: TrenchNet = null


var segs: Dictionary = {}


var _dirty: = false

const DIRS: = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]








class Target:
	extends RefCounted
	var walls: WallNet = null
	var cell: = Vector2i.ZERO

	func _init(w: WallNet, c: Vector2i) -> void :
		walls = w
		cell = c

	func standing() -> bool:
		return walls != null and is_instance_valid(walls) and walls.has(cell)

	func team() -> int:
		return walls.team_of(cell) if standing() else -1

	func centre() -> Vector3:
		return walls._centre(cell)





	func aim_point(from: Vector3) -> Vector3:
		var mid: = centre()
		var n: = walls.face_normal(cell)
		var side: = signf(n.dot(from - mid))
		if side == 0.0:
			side = 1.0
		return mid + n * side * (THICK * 0.5 + 0.04) + Vector3.UP * 1.3


func setup(g: Node, t: TrenchNet) -> void :
	game = g
	trench = t





func has(c: Vector2i) -> bool:
	return segs.has(c)



func team_of(c: Vector2i) -> int:
	return int(segs[c].team) if segs.has(c) else -1



func target_at(c: Vector2i) -> Target:
	return Target.new(self, c) if segs.has(c) else null





func cell_of_body(body: Object) -> Vector2i:
	if body != null and is_instance_valid(body) and body.has_meta("wall_cell"):
		var c: Vector2i = body.get_meta("wall_cell")
		if segs.has(c):
			return c
	return Vector2i(-9999, -9999)





func face_normal(c: Vector2i) -> Vector3:
	var arms: = _arms(c)
	var d: Vector2i = arms[0] if not arms.is_empty() else _lone_axis(c)
	return Vector3(float( - d.y), 0.0, float(d.x)).abs()








func can_place(c: Vector2i) -> bool:
	if segs.has(c) or trench == null:
		return false







	return trench.can_place_surface(c, true) and not trench.cells.has(c)





func raise_wall(c: Vector2i, team: = 0) -> bool:
	if NetWorks.outer(game):
		return bool(NetWorks.root(game, raise_wall.bind(c, team), 
			[NetWorks.Ev.WALL, c, team]))
	if segs.has(c):
		return false
	segs[c] = {"team": team, "hits": 0, "boxes": [], "holder": null, 
		"body": null, "hit_at": -99.0}




	_rebuild_around(c)
	_evict(c)
	return true



func _rebuild_around(c: Vector2i) -> void :
	_rebuild(c)
	for d in DIRS:
		if segs.has(c + d):
			_rebuild(c + d)
	_dirty = true









func _arms(c: Vector2i) -> Array:
	var out: Array = []
	for d in DIRS:
		if segs.has(c + d) or (trench != null
				and trench.staked_wall(c + d)):
			out.append(d)
	return out











func _drawn_arms(c: Vector2i) -> Array:
	var arms: = _arms(c)
	if arms.is_empty():
		var ax: = _lone_axis(c)
		return [ax, - ax]
	if arms.size() == 1:
		return [arms[0], - arms[0]]
	return arms



func _rebuild(c: Vector2i) -> void :



	if not segs.has(c):
		return
	var s: Dictionary = segs[c]
	_drop_boxes(s)
	if s.holder != null and is_instance_valid(s.holder):



		s.holder.get_parent().remove_child(s.holder)
		s.holder.queue_free()
		s.holder = null

	var stage: int = clampi(int(s.hits), 0, HITS - 1)
	var h: float = HEIGHT * STAGE_H[stage]
	var bite: float = STAGE_BITE[stage]
	var mid: = _centre(c)

	var holder: = Node3D.new()
	holder.name = "wall_%d_%d" % [c.x, c.y]
	add_child(holder)
	s.holder = holder

	var batch: = BoxBatch.new()
	var mat: = StructureMat.mat("field_concrete")
	var steel: = StructureMat.mat("steel")


	_slab(batch, mat, mid, Vector3(PIER_T, 0.0, PIER_T), h, CHAMFER)
	_slab(batch, mat, mid, Vector3(PIER_T + COPE_OUT * 2.0, 0.0, 
		PIER_T + COPE_OUT * 2.0), h + COPE_H, CHAMFER, h - 0.02)

	var arms: = _drawn_arms(c)
	var rng: = RandomNumberGenerator.new()


	rng.seed = hash(c.x * 7919 + c.y * 104729)

	for d in arms:
		var dir: = Vector3(float(d.x), 0.0, float(d.y))
		var along: = CELL * 0.5












		var steps: int = 1 if stage == 0 else CREST_STEPS
		var seg: float = along / float(steps)
		var notch: int = rng.randi() % steps if stage > 0 else -1
		for i in steps:
			var f: float = 1.0
			if stage > 0:
				f = rng.randf_range(1.0 - bite * 0.34, 1.0)
				if i == notch:
					f = 1.0 - bite * 0.78
			var sh: float = h * f
			var a0: = seg * float(i)
			var span: = Vector3(
				THICK if d.x == 0 else seg, 0.0, 
				THICK if d.y == 0 else seg)
			var at: = mid + dir * (a0 + seg * 0.5)
			_slab(batch, mat, at, span, sh, CHAMFER)




			if f > 0.9:
				var cope: = Vector3(
					(THICK + COPE_OUT * 2.0) if d.x == 0 else seg, 0.0, 
					(THICK + COPE_OUT * 2.0) if d.y == 0 else seg)
				_slab(batch, mat, at, cope, sh + COPE_H, CHAMFER, sh - 0.02)
				_wire_run(batch, steel, mid + dir * a0, dir, seg, sh + COPE_H, c)




		var foot: = Vector3(
			(THICK + FOOT_OUT * 2.0) if d.x == 0 else along, 0.0, 
			(THICK + FOOT_OUT * 2.0) if d.y == 0 else along)
		_slab(batch, mat, mid + dir * (along * 0.5), foot, FOOT_H - BURY, 
			CHAMFER * 0.6)


	if stage < HITS - 1 or bite < 0.5:
		_bracket(batch, steel, mid, arms[0], h + COPE_H)


	if bite > 0.0:
		_spall(batch, mid, arms, h, bite, steel)

	batch.flush(holder)
	_register(c, s, arms, h)
	SnowCap.apply(holder, StructureMat.winter)







func _slab(batch: BoxBatch, mat: Material, at: Vector3, size: Vector3, 
		top: float, chamfer: float, from: = - BURY) -> void :
	var hgt: = maxf(top - from, 0.02)
	batch.add(Vector3(at.x, from + hgt * 0.5, at.z), 
		Vector3(size.x, hgt, size.z), mat, Basis.IDENTITY, true, chamfer)









func _wire_run(batch: BoxBatch, mat: Material, start: Vector3, dir: Vector3, 
		length: float, top: float, _c: Vector2i) -> void :
	var perp: = Vector3( - dir.z, 0.0, dir.x)


	var s0: float = start.x * dir.x + start.z * dir.z
	var turns: = maxf(length * WIRE_TURNS_PER_M, 0.5)
	var n: = maxi(int(turns * float(WIRE_SEGS)), 3)
	var cy: = top + WIRE_R * 0.92
	var prev: = Vector3.ZERO
	for i in range(n + 1):


		var f: = -0.02 + 1.04 * float(i) / float(n)
		var along: = length * f
		var a: = (s0 + along) * WIRE_TURNS_PER_M * TAU
		var here: = start + dir * along + perp * (cos(a) * WIRE_R * 1.2)\
		+ Vector3(0.0, cy + sin(a) * WIRE_R * 0.85, 0.0)
		if i == 0:
			prev = here
			continue
		var seg: = here - prev
		var len: = seg.length()
		var mid: = (prev + here) * 0.5
		prev = here
		if len < 0.001:
			continue

		var fwd: = seg / len
		var up: = Vector3.UP if absf(fwd.y) < 0.95 else Vector3.FORWARD
		var right: = up.cross(fwd).normalized()
		var b: = FaceFix.aimed(right, fwd)\
		* Basis(Vector3(0, 0, 1), float(i) * 0.31)
		batch.add(mid, Vector3(WIRE_G, WIRE_G, len * 1.02), mat, b, false)

	var tip_up: = POST_STUB + POST_ARM * cos(POST_LEAN)
	var tip_out: = POST_ARM * sin(POST_LEAN)
	for e: float in [-1.0, 1.0]:
		var at: = start + dir * (length * 0.5) + perp * (tip_out * e)\
		+ Vector3(0.0, top + tip_up, 0.0)
		var sz: = Vector3(WIRE_G, WIRE_G, length * 1.03)
		var b: = Basis.looking_at(dir, Vector3.UP)
		batch.add(at, sz, mat, b, false)



func _bracket(batch: BoxBatch, mat: Material, mid: Vector3, d: Vector2i, 
		top: float) -> void :
	var dir: = Vector3(float(d.x), 0.0, float(d.y))
	var perp: = Vector3( - dir.z, 0.0, dir.x)
	batch.add(mid + Vector3(0.0, top + POST_STUB * 0.5, 0.0), 
		Vector3(POST_T, POST_STUB, POST_T), mat, Basis.IDENTITY, true)
	for e: float in [-1.0, 1.0]:
		var lean: = Basis(dir, POST_LEAN * e)
		var arm_mid: = Vector3(0.0, top + POST_STUB, 0.0)\
		+ lean * Vector3(0.0, POST_ARM * 0.5, 0.0)
		batch.add(mid + arm_mid, Vector3(POST_T, POST_ARM, POST_T), mat, lean, true)








func _spall(batch: BoxBatch, mid: Vector3, arms: Array, h: float, bite: float, 
		trim: Material) -> void :
	var mat: = StructureMat.mat("field_concrete")
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(int(mid.x * 71.0) + int(mid.z * 131.0))
	for d in arms:
		var dir: = Vector3(float(d.x), 0.0, float(d.y))
		var side: = dir.cross(Vector3.UP)
		for i in 3:
			var t: float = 0.25 + 0.28 * float(i)
			var w: float = rng.randf_range(0.42, 0.78) * maxf(bite, 0.4)


			var off: float = (THICK * 0.5 + w * 0.5 + 0.05)\
			* (1.0 if rng.randf() < 0.5 else -1.0)
			batch.add(mid + dir * (CELL * 0.5 * t) + side * off
				+ Vector3(0.0, 0.11, 0.0), 
				Vector3(w, 0.3, w * 0.8), mat, Basis(Vector3.UP, 
					rng.randf() * TAU), false)
		if bite > 0.5:



			for i in 3:
				var t2: float = 0.22 + 0.26 * float(i)
				var bar: = mid + dir * (CELL * 0.5 * t2)\
				+ side * rng.randf_range(-0.16, 0.16)
				batch.add(bar + Vector3(0.0, h * (1.0 - bite * 0.78) + 0.26, 
					0.0), Vector3(0.075, 0.52, 0.075), trim, 
					Basis(Vector3.FORWARD, rng.randf_range(-0.34, 0.34)), false)



func _lone_axis(c: Vector2i) -> Vector2i:
	for d in [Vector2i(1, 0), Vector2i(0, 1)]:
		if trench != null and (trench.staked_wall(c + d)
				or trench.staked_wall(c - d)):
			return d
	return Vector2i(1, 0)


func _centre(c: Vector2i) -> Vector3:
	return trench.centre_of(c) if trench != null\
	else Vector3(float(c.x) * CELL, 0.0, float(c.y) * CELL)










func _volumes(arms: Array, h: float) -> Array:
	var vols: Array = [[Vector3.ZERO, Vector3(PIER_T, h, PIER_T)]]
	var along: = CELL * 0.5
	for d in arms:
		var dir: = Vector3(float(d.x), 0.0, float(d.y))
		vols.append([dir * (along * 0.5), Vector3(
			THICK if d.x == 0 else along, h, 
			THICK if d.y == 0 else along)])
	return vols



func _register(c: Vector2i, s: Dictionary, arms: Array, h: float) -> void :
	var mid: = _centre(c)
	var vols: = _volumes(arms, h)













	var body: = StaticBody3D.new()
	body.name = "wall_body_%d_%d" % [c.x, c.y]
	body.collision_layer = 1
	body.collision_mask = 0
	body.set_meta("wall_cell", c)
	add_child(body)
	s.body = body

	for v in vols:
		var size: Vector3 = v[1]
		var shape: = CollisionShape3D.new()
		var bs: = BoxShape3D.new()
		bs.size = size
		shape.shape = bs
		shape.position = mid + v[0] + Vector3(0.0, size.y * 0.5, 0.0)
		body.add_child(shape)



		if game == null or game.arena == null:
			continue
		var b: = {
			"id": game.arena.boxes.size(), 


			"center": mid + v[0], 
			"size": size, 

			"high": size.y > 1.7, 




			"walk": true, 
			"slots": true, 


			"dress": false, 
			"dead": false, 

			"fixed": true, 
			"hp": 1.0, 
			"wall": true, 
			"cell": c, 
		}
		game.arena.boxes.append(b)
		s.boxes.append(b)


func _drop_boxes(s: Dictionary) -> void :




	var body = s.get("body")
	if body != null and is_instance_valid(body):
		body.get_parent().remove_child(body)
		body.queue_free()
	s.body = null
	if game == null or game.arena == null:
		return
	for b in s.boxes:
		game.arena.remove_box(int(b.id))
	s.boxes.clear()













func _evict(c: Vector2i) -> void :

	if game == null or not ("soldiers" in game) or Net.puppet():
		return
	var rects: = _rects_near(c)
	if rects.is_empty():
		return
	var r: = TacticalMap.SOLDIER_RADIUS
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead:
			continue
		var p: Vector3 = s.global_position
		var inside: = false
		for q: Rect2 in rects:
			if q.grow(r).has_point(Vector2(p.x, p.z)):
				inside = true
				break
		if not inside:
			continue
		var best: = p
		var best_d: = INF


		for q: Rect2 in rects:
			if not q.grow(r).has_point(Vector2(p.x, p.z)):
				continue
			for cand: Vector2 in [
					Vector2(q.position.x - EVICT, p.z), Vector2(q.end.x + EVICT, p.z), 
					Vector2(p.x, q.position.y - EVICT), Vector2(p.x, q.end.y + EVICT)]:
				var clear: = true
				for o: Rect2 in rects:
					if o.grow(r * 0.9).has_point(cand):
						clear = false
						break
				if not clear:
					continue
				var d: = cand.distance_to(Vector2(p.x, p.z))
				if d < best_d:
					best_d = d
					best = Vector3(cand.x, p.y, cand.y)
		if best_d < INF:
			s.global_position = best
			if s.has_method("halt"):
				s.halt()




func _rects_near(c: Vector2i) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for cc: Vector2i in [c, c + DIRS[0], c + DIRS[1], c + DIRS[2], c + DIRS[3]]:
		if not segs.has(cc):
			continue
		var stage: int = clampi(int(segs[cc].hits), 0, HITS - 1)
		var mid: = _centre(cc)
		for v in _volumes(_drawn_arms(cc), HEIGHT * STAGE_H[stage]):
			var at: Vector3 = mid + (v[0] as Vector3)
			var sz: Vector3 = v[1]
			out.append(Rect2(at.x - sz.x * 0.5, at.z - sz.z * 0.5, sz.x, sz.z))
	return out













func take_blast(at: Vector3, radius: float, power: float) -> Rect2:
	if segs.is_empty() or radius <= 0.0 or power <= 0.0:
		return Rect2()
	var now: float = float(SimClock.ms()) * 0.001
	var lo: = Vector2(INF, INF)
	var hi: = Vector2( - INF, - INF)
	for c in segs.keys():
		if not segs.has(c):
			continue
		var s: Dictionary = segs[c]
		var mid: = _centre(c)
		var d: float = Vector2(at.x - mid.x, at.z - mid.z).length()\
		- CELL * 0.5
		if d > radius:
			continue
		if now - float(s.hit_at) < HIT_GAP:
			continue


		var got: float = power * (1.0 - clampf(d, 0.0, radius) / radius)
		if got < HIT_MIN:
			continue
		s.hit_at = now
		s.hits = int(s.hits) + (2 if got >= HIT_HEAVY else 1)


		if Net.tells():
			NetWorks.note(game, [NetWorks.Ev.WALL_HIT, c, int(s.hits)])


		lo = Vector2(minf(lo.x, mid.x - CELL * 1.5), 
			minf(lo.y, mid.z - CELL * 1.5))
		hi = Vector2(maxf(hi.x, mid.x + CELL * 1.5), 
			maxf(hi.y, mid.z + CELL * 1.5))
		if int(s.hits) >= HITS:
			_crumble(c)
		else:
			_rebuild(c)
	if lo.x == INF:
		return Rect2()
	_dirty = true
	return Rect2(lo, hi - lo)










func _crumble(c: Vector2i) -> void :
	if not segs.has(c):
		return
	var s: Dictionary = segs[c]
	var mid: = _centre(c)
	var arms: = _drawn_arms(c)
	_drop_boxes(s)
	if s.holder != null and is_instance_valid(s.holder):
		s.holder.get_parent().remove_child(s.holder)
		s.holder.queue_free()
	segs.erase(c)

	var holder: = Node3D.new()
	holder.name = "rubble_%d_%d" % [c.x, c.y]
	add_child(holder)
	var batch: = BoxBatch.new()
	var mat: = StructureMat.mat("field_concrete")
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(c.x * 7919 + c.y * 104729)
	var vols: Array = []
	for d in arms:
		var dir: = Vector3(float(d.x), 0.0, float(d.y))
		var side: = dir.cross(Vector3.UP)
		for i in 3:
			var len: = rng.randf_range(0.5, 0.78)
			var wid: = rng.randf_range(0.55, 1.0)
			var hh: float = rng.randf_range(0.55, 0.98)

			var a0: = LANE + len * 0.5
			var a1: = CELL * 0.5 - len * 0.25
			var a: = lerpf(a0, a1, (float(i) + rng.randf() * 0.7) / 3.0)
			var at: = mid + dir * a + side * rng.randf_range(-0.75, 0.75)
			var size: = Vector3(
				wid if d.x == 0 else len, hh, 
				wid if d.y == 0 else len)
			batch.add(at + Vector3(0.0, hh * 0.5 - 0.08, 0.0), size, mat, 
				Basis(Vector3.UP, rng.randf_range(-0.3, 0.3)))
			vols.append([at, size])



	for i in 7:
		var chip: = rng.randf_range(0.18, 0.42)
		var off: = Vector3(rng.randf_range( - LANE, LANE), 0.0, 
			rng.randf_range( - LANE, LANE))
		batch.add(mid + off + Vector3(0.0, 0.03, 0.0), Vector3(chip, 0.07, 
			chip * 0.8), mat, Basis(Vector3.UP, rng.randf() * TAU), false)
	batch.flush(holder)
	SnowCap.apply(holder, StructureMat.winter)







	var rbody: = StaticBody3D.new()
	rbody.name = "rubble_body_%d_%d" % [c.x, c.y]
	rbody.collision_layer = 1
	rbody.collision_mask = 0
	holder.add_child(rbody)
	for v in vols:
		var size: Vector3 = v[1]
		var rs: = CollisionShape3D.new()
		var rbs: = BoxShape3D.new()
		rbs.size = size
		rs.shape = rbs
		rs.position = (v[0] as Vector3) + Vector3(0.0, size.y * 0.5, 0.0)
		rbody.add_child(rs)
		if game == null or game.arena == null:
			continue
		game.arena.boxes.append({
			"id": game.arena.boxes.size(), 
			"center": v[0] as Vector3, 
			"size": size, "high": false, "walk": true, "slots": true, 
			"dress": false, "dead": false, "fixed": true, "hp": 1.0, 
			"wall_rubble": true, 
		})



	for d in DIRS:
		if segs.has(c + d):
			_rebuild(c + d)
	_dirty = true




func hits_on(c: Vector2i) -> int:
	return int(segs[c].hits) if segs.has(c) else 0






func demolish(c: Vector2i) -> bool:
	if NetWorks.outer(game):
		return bool(NetWorks.root(game, demolish.bind(c), [NetWorks.Ev.WALL_OFF, c]))
	if not segs.has(c):
		return false
	var s: Dictionary = segs[c]
	_drop_boxes(s)
	if s.holder != null and is_instance_valid(s.holder):
		s.holder.get_parent().remove_child(s.holder)
		s.holder.queue_free()
	segs.erase(c)
	for d in DIRS:
		if segs.has(c + d):
			_rebuild(c + d)
	_dirty = true
	if game != null and game.has_method("rebuild_terrain_near"):
		var mid: = _centre(c)


		game.rebuild_terrain_near(Rect2(
			Vector2(mid.x - CELL * 1.5, mid.z - CELL * 1.5), 
			Vector2(CELL * 3.0, CELL * 3.0)), false)
	return true



func tally() -> Vector2i:
	var hurt: = 0
	for c in segs:
		if int(segs[c].hits) > 0:
			hurt += 1
	return Vector2i(segs.size(), hurt)
