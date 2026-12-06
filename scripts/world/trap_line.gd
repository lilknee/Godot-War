class_name TrapLine
extends RefCounted












































const FIELD_LINES: = preload("res://scripts/world/field_lines.gd")


const CORE: = 1.2

const PITCH: = 3.28
const JIT_ALONG: = 0.12
const JIT_ACROSS: = 0.3


const YAW_JIT: = 0.15


const GAP_MIN: = 1.65
const GAP_MAX: = 2.4

const CORE_REACH: = 1.37

const ROW_GAP: = 2.9

const STAND_OFF: = 1.9
const LANES: = [0.0, 1.05, -1.05]

const WIDTH: = 1.8


const SNAP: = 2.5

var tn = null


var _body: StaticBody3D = null
var _blocks: Array = []
var _blocks_dirty: = true


func _init(trench) -> void :
	tn = trench
	_body = StaticBody3D.new()
	_body.name = "TrapLines"
	_body.collision_layer = Soldier.LAYER_WORLD
	_body.collision_mask = 0
	trench.add_child(_body)


func width() -> float:
	return WIDTH


func width_of(L) -> float:
	return WIDTH + (ROW_GAP if int(L.meta.get("rows", 1)) >= 2 else 0.0)






func layout(raw: PackedVector2Array, team: int, opts: = {}) -> Dictionary:
	var front: Vector2 = opts.get("front", _front(team))
	var out: Dictionary = FIELD_LINES.lay_stroke(raw, tn, TrenchNet.JOB_TRAPS, team, front, 0.2)
	out.snap_a = Vector2.INF
	out.snap_b = Vector2.INF
	if (out.line as PackedVector2Array).size() >= 2 and not bool(out.get("click", false)):
		var sn: = snap_ends(out.line)
		out.line = sn.line
		out.snap_a = sn.snap_a
		out.snap_b = sn.snap_b
		out.dense = TrenchBrush.dense(out.line)
	out["rows"] = int(opts.get("rows", 1))
	return out






func snap_ends(line: PackedVector2Array) -> Dictionary:
	var out: = {"line": line, "snap_a": Vector2.INF, "snap_b": Vector2.INF}
	if line.size() < 2:
		return out
	var l2: = line.duplicate()
	var sa: = _spot_near(l2[0], SNAP)
	var sb: = _spot_near(l2[l2.size() - 1], SNAP)
	if sa != Vector2.INF:
		l2[0] = sa
		out.snap_a = sa
	if sb != Vector2.INF and sb != sa:
		l2[l2.size() - 1] = sb
		out.snap_b = sb
	out.line = TrenchBrush.resample(l2, TrenchBrush.STEP)
	return out




func check(dense: PackedVector2Array, _team: int, _opts: = {}) -> PackedByteArray:
	var out: = PackedByteArray()
	out.resize(dense.size())
	var half: float = tn.half
	for i in dense.size():
		var p: = dense[i]
		if absf(p.x) > half - FIELD_LINES.EDGE or absf(p.y) > half - FIELD_LINES.EDGE:
			out[i] = FIELD_LINES.Bad.EDGE
	return out




func preview(line: PackedVector2Array, team: int, opts: = {}) -> Dictionary:
	var plan: = _plan(line, team, opts)
	var items: Array = []
	var secs: = {}
	var spots: PackedVector3Array = plan.spots
	for i in spots.size():
		var ok: bool = plan.ok[i] == 1
		items.append({"at": Vector2(spots[i].x, spots[i].y), "yaw": spots[i].z, "ok": ok})
		if ok:
			secs[plan.secs[i]] = true
	return {"items": items, "sections": secs.size(), "mult": int(opts.get("rows", 1))}


func _front(team: int) -> Vector2:
	var ar = tn.game.arena if tn != null and tn.game != null else null
	return TrenchBrush.enemy_front(ar, team)









func _spot_near(p: Vector2, r: float) -> Vector2:
	var best: = Vector2.INF
	var best_d: = r
	for id: int in tn.lines:
		var L = tn.lines[id]
		if L.job != TrenchNet.JOB_TRAPS:
			continue
		var spots: PackedVector3Array = L.data.get("spots", PackedVector3Array())
		var cut: Dictionary = L.data.get("cut", {})
		var by_k: Dictionary = L.data.get("by_k", {})
		for k: int in by_k:
			if k < 0 or k >= L.laid.size():
				continue
			if L.laid[k] == 0 and not tn.works.has(TrenchNet.line_key(L.id, k)):
				continue
			for j: int in by_k[k]:
				if cut.has(j):
					continue
				var s: = spots[j]
				var d: = Vector2(s.x, s.y).distance_to(p)
				if d < best_d:
					best_d = d
					best = Vector2(s.x, s.y)
	return best










func _plan(line: PackedVector2Array, team: int, opts: Dictionary) -> Dictionary:
	var out: = {"spots": PackedVector3Array(), "ok": PackedByteArray(), 
		"secs": PackedInt32Array(), "base": PackedVector2Array()}
	if line.size() < 2:
		return out
	var arc: = TrenchBrush.arc_of(line)
	var total: = arc[arc.size() - 1]
	var spans: = TrenchBrush.sections(line)
	var front: Vector2 = opts.get("front", _front(team))
	var rows: = clampi(int(opts.get("rows", 1)), 1, 2)
	var snap_a: Vector2 = opts.get("snap_a", Vector2.INF)
	var snap_b: Vector2 = opts.get("snap_b", Vector2.INF)

	var chord: = line[line.size() - 1] - line[0]
	if chord.length_squared() < 0.01:
		chord = line[1] - line[0]
	chord = chord.normalized() if chord.length_squared() > 1e-08 else Vector2(1.0, 0.0)
	var own_sgn: = -1.0 if Vector2( - chord.y, chord.x).dot(front) >= 0.0 else 1.0
	for row in rows:
		var lat: = own_sgn * ROW_GAP * float(row)
		var base: Array = []
		var d: = PITCH * 0.5 * float(row)
		if total < 0.5:
			base.append([total * 0.5, TrenchBrush.point_at(line, arc, total * 0.5, lat)])
		else:
			var prev: = TrenchBrush.point_at(line, arc, d, lat)
			base.append([d, prev])
			var want: = PITCH + _jit(prev, 3) * JIT_ALONG * 2.0
			while d < total:
				d += 0.1
				if d > total:
					break
				var p: = TrenchBrush.point_at(line, arc, d, lat)
				if p.distance_to(prev) >= want:
					base.append([d, p])
					prev = p
					want = PITCH + _jit(p, 3) * JIT_ALONG * 2.0
		for b: Array in base:
			var a: float = b[0]
			var p: Vector2 = b[1]
			var t: = TrenchBrush.point_at(line, arc, a + 0.4, lat) - TrenchBrush.point_at(line, arc, a - 0.4, lat)
			t = t.normalized() if t.length_squared() > 1e-08 else chord
			var nrm: = Vector2( - t.y, t.x)
			out.base.append(p)
			p += nrm * (_jit(p, 7) * JIT_ACROSS)
			var quarter: = float(posmod(int(floor((_jit(p, 11) + 1.0) * 2.0)), 4))
			var yaw: = atan2( - t.y, t.x) + quarter * PI * 0.5 + _jit(p, 13) * YAW_JIT
			out.spots.append(Vector3(p.x, p.y, yaw))
			out.ok.append(1)
			out.secs.append(_section_at(spans, a))
	_hold_gaps(out)


	var spots: PackedVector3Array = out.spots
	for i in spots.size():
		var p: = Vector2(spots[i].x, spots[i].y)
		if snap_a != Vector2.INF and p.distance_to(snap_a) < PITCH - 0.4:
			out.ok[i] = 0
		elif snap_b != Vector2.INF and p.distance_to(snap_b) < PITCH - 0.4:
			out.ok[i] = 0
		elif not _ground_ok(p, spots, i, out.ok):
			out.ok[i] = 0
	return out





func _hold_gaps(plan: Dictionary) -> void :
	var spots: PackedVector3Array = plan.spots
	var base: PackedVector2Array = plan.base
	var need: = GAP_MIN + CORE_REACH - 0.05
	for i in spots.size():
		for attempt in 2:
			var crowded: = false
			for j in i:
				if plan.ok[j] == 0:
					continue
				var d: = Vector2(spots[i].x - spots[j].x, spots[i].y - spots[j].y).length()
				if d < need:
					crowded = true
					break
			if not crowded:
				break
			if attempt == 0:


				spots[i] = Vector3(base[i].x, base[i].y, spots[i].z)
			else:
				plan.ok[i] = 0
	plan.spots = spots




func _ground_ok(p: Vector2, spots: PackedVector3Array, i: int, ok: PackedByteArray) -> bool:
	var half: float = tn.half
	if absf(p.x) > half - FIELD_LINES.EDGE or absf(p.y) > half - FIELD_LINES.EDGE:
		return false
	var at: = Vector3(p.x, 0.0, p.y)
	if tn.blocked_at(at, CORE * 0.5 + 0.35):
		return false
	if FIELD_LINES._in_channel(tn, tn.runs, p, CORE * 0.5):
		return false
	if tn.line_crowds(p, CORE * 0.5 + 1.0, TrenchNet.JOB_WIRE):
		return false
	if _spot_near(p, GAP_MIN + CORE_REACH - 0.05) != Vector2.INF:
		return false
	return true


static func _section_at(spans: PackedVector2Array, a: float) -> int:
	for k in spans.size():
		if a <= spans[k].y + 0.01:
			return k
	return spans.size() - 1




static func _jit(p: Vector2, salt: int) -> float:
	var h: = hash(Vector3i(roundi(p.x * 8.0), roundi(p.y * 8.0), salt))
	return float(h & 65535) / 32767.5 - 1.0




func prepare(line: PackedVector2Array, team: int, meta: Dictionary) -> Dictionary:
	var plan: = _plan(line, team, meta)
	var spots: = PackedVector3Array()
	var secs: = PackedInt32Array()
	for i in plan.spots.size():
		if plan.ok[i] == 1:
			spots.append(plan.spots[i])
			secs.append(plan.secs[i])
	var m: = meta.duplicate(true)
	m["spots"] = spots
	m["secs"] = secs
	return m


func on_plan(L) -> void :
	var spots: PackedVector3Array = L.meta.get("spots", PackedVector3Array())
	var secs: PackedInt32Array = L.meta.get("secs", PackedInt32Array())
	var by_k: = {}
	for i in spots.size():
		var k: = clampi(secs[i] if i < secs.size() else 0, 0, L.spans.size() - 1)
		if not by_k.has(k):
			by_k[k] = []
		(by_k[k] as Array).append(i)
	L.data["spots"] = spots
	L.data["by_k"] = by_k
	L.data["boxes"] = {}
	L.data["shapes"] = {}


	L.data["box_of"] = {}
	L.data["shape_of"] = {}
	L.data["cut"] = {}



static func _live(L, k: int) -> Array:
	var idx: Array = L.data.get("by_k", {}).get(k, [])
	var cut: Dictionary = L.data.get("cut", {})
	if cut.is_empty():
		return idx
	var out: Array = []
	for j in idx:
		if not cut.has(int(j)):
			out.append(j)
	return out



func stakes(L, k: int) -> bool:
	return not (L.data.get("by_k", {}).get(k, []) as Array).is_empty()







func stand(L, k: int, i: int) -> Vector3:
	var span: Vector2 = L.spans[k]
	var lane: float = LANES[i % LANES.size()]
	var d: = clampf((span.x + span.y) * 0.5 + lane, span.x + 0.1, span.y - 0.1)
	var p: = TrenchBrush.point_at(L.line, L.arc, d, 0.0)
	var nrm: = _own_normal(L, d)
	var off: = STAND_OFF + (ROW_GAP if int(L.meta.get("rows", 1)) >= 2 else 0.0)
	off *= 1.0 + float(i / 3) * 0.45
	var q: = p + nrm * off
	for _try in 4:
		if _clear_of_spots(L, q, CORE * 0.5 + 0.7):
			break
		q += nrm * 0.8
	return Vector3(q.x, 0.0, q.y)



func focus(L, k: int, i: = 0) -> Vector3:
	var st: = stand(L, k, i)
	var best: = Vector2(st.x, st.z)
	var best_d: = INF
	var spots: PackedVector3Array = L.data.get("spots", PackedVector3Array())
	for j: int in _live(L, k):
		var s: = Vector2(spots[j].x, spots[j].y)
		var dd: = s.distance_squared_to(Vector2(st.x, st.z))
		if dd < best_d:
			best_d = dd
			best = s
	return Vector3(best.x, 0.0, best.y)


func _own_normal(L, d: float) -> Vector2:
	var t: = TrenchBrush.point_at(L.line, L.arc, d + 0.4, 0.0)\
	- TrenchBrush.point_at(L.line, L.arc, d - 0.4, 0.0)
	t = t.normalized() if t.length_squared() > 1e-08 else Vector2(1.0, 0.0)
	var nrm: = Vector2( - t.y, t.x)
	if nrm.dot( - L.front) < 0.0:
		nrm = - nrm
	return nrm


func _clear_of_spots(L, q: Vector2, r: float) -> bool:
	for s: Vector3 in L.data.get("spots", PackedVector3Array()):
		if Vector2(s.x, s.y).distance_to(q) < r:
			return false
	return true







func lay(L, k: int) -> Dictionary:
	var ids: Array = []
	var shapes: Array = []
	var rect: = Rect2()
	var arena = tn.game.arena if tn.game != null else null
	var spots: PackedVector3Array = L.data.spots
	var mat: Material = StructureMat.mat("field_concrete")
	if not L.data.has("box_of"):
		L.data["box_of"] = {}
		L.data["shape_of"] = {}



	for j: int in _live(L, k):
		var s: = spots[j]
		var at: = Vector3(s.x, 0.0, s.y)
		var e: = CORE * (absf(cos(s.z)) + absf(sin(s.z)))
		if arena != null:
			var id: int = arena.add_box(at, Vector3(e, TrenchNet.TRAP_H, e), mat, {
				"dress": false, 
				"walk": false, 
				"body": false, 
				"slots": true, 
				"sight": false, 
				"fixed": true, 
				"dry": Vector3.UP, 
			})
			if id >= 0:
				arena.boxes[id]["trap"] = true
				ids.append(id)
				L.data.box_of[j] = id
		var cs: = CollisionShape3D.new()
		var bs: = BoxShape3D.new()
		bs.size = Vector3(CORE, TrenchNet.TRAP_H, CORE)
		cs.shape = bs
		cs.transform = Transform3D(Basis(Vector3.UP, s.z), at + Vector3.UP * (TrenchNet.TRAP_H * 0.5))
		_body.add_child(cs)
		shapes.append(cs)
		L.data.shape_of[j] = cs
		var r: = Rect2(s.x - e * 0.5, s.y - e * 0.5, e, e)
		rect = r if rect.size.x <= 0.0 else rect.merge(r)
		_evict(at)
	L.data.boxes[k] = ids
	L.data.shapes[k] = shapes
	_blocks_dirty = true
	tn._trap_sig = -1
	return {"rect": rect.grow(1.0), "solid": not ids.is_empty() or not shapes.is_empty(), 
		"ids": ids}


func remove(L, k: int) -> Dictionary:
	var ids: Array = L.data.get("boxes", {}).get(k, [])
	var rect: = Rect2()
	var arena = tn.game.arena if tn.game != null else null
	for id in ids:
		if arena != null:
			var r: Rect2 = arena.remove_box(int(id))
			if r.size.x > 0.0:
				rect = r if rect.size.x <= 0.0 else rect.merge(r)
	for cs in L.data.get("shapes", {}).get(k, []):
		if is_instance_valid(cs):
			cs.queue_free()
	(L.data.boxes as Dictionary).erase(k)
	(L.data.shapes as Dictionary).erase(k)
	for j in L.data.get("by_k", {}).get(k, []):
		(L.data.get("box_of", {}) as Dictionary).erase(int(j))
		(L.data.get("shape_of", {}) as Dictionary).erase(int(j))
	_blocks_dirty = true
	tn._trap_sig = -1
	if rect.size.x <= 0.0:
		var spots: PackedVector3Array = L.data.spots
		for j: int in L.data.get("by_k", {}).get(k, []):
			var r: = Rect2(spots[j].x - CORE, spots[j].y - CORE, CORE * 2.0, CORE * 2.0)
			rect = r if rect.size.x <= 0.0 else rect.merge(r)
	return {"rect": rect.grow(1.0), "solid": true, "ids": ids}


func forget(_L) -> void :
	_blocks_dirty = true
	tn._trap_sig = -1


func flush() -> void :
	tn._flush_traps()




const CUT_CLEAR: = CORE * 0.5 + 0.3











func on_cut(rect: Rect2) -> void :
	var runs = tn.runs
	if runs == null:
		return
	var r: = rect.grow(CORE + 0.5)
	var arena = tn.game.arena if tn.game != null else null
	var dead: = PackedInt32Array()
	var any: = false
	for id: int in tn.lines:
		var L = tn.lines[id]
		if L.job != TrenchNet.JOB_TRAPS:
			continue
		var spots: PackedVector3Array = L.data.get("spots", PackedVector3Array())
		if not L.data.has("cut"):
			L.data["cut"] = {}
		var cut: Dictionary = L.data.cut
		var by_k: Dictionary = L.data.get("by_k", {})
		for k: int in by_k:
			for j: int in by_k[k]:
				if cut.has(j):
					continue
				var p: = Vector2(spots[j].x, spots[j].y)
				if not r.has_point(p) or runs.sdf(p.x, p.y) >= CUT_CLEAR:
					continue
				cut[j] = true
				any = true
				if k >= L.laid.size() or L.laid[k] == 0:
					continue
				var bid: = int((L.data.get("box_of", {}) as Dictionary).get(j, -1))
				if bid >= 0:
					if arena != null and arena.remove_box(bid).size.x > 0.0:
						dead.append(bid)
					(L.data.get("boxes", {}).get(k, []) as Array).erase(bid)
					(L.data.box_of as Dictionary).erase(j)
				var cs = (L.data.get("shape_of", {}) as Dictionary).get(j)
				if cs != null:
					if is_instance_valid(cs):
						cs.queue_free()
					(L.data.get("shapes", {}).get(k, []) as Array).erase(cs)
					(L.data.shape_of as Dictionary).erase(j)
	if not any:
		return
	_blocks_dirty = true
	tn._trap_sig = -1


	var gm = tn.game
	if not dead.is_empty() and gm != null and gm.has_method("_after_geometry_change")\
	and gm.get("map") != null and gm.map.solid.size() > 0:
		gm._after_geometry_change(dead, [])
	flush()





func _evict(at: Vector3) -> void :
	if tn.game == null or not ("soldiers" in tn.game) or Net.puppet():
		return
	var need: = CORE * 0.5 + TacticalMap.SOLDIER_RADIUS + 0.05
	for s in tn.game.soldiers:
		if not is_instance_valid(s) or s.dead:
			continue
		var p: Vector3 = s.global_position
		var d: = Vector2(p.x - at.x, p.z - at.z)
		if d.length() >= need or p.y < -0.5:
			continue
		var away: = d.normalized() if d.length_squared() > 1e-06 else Vector2(1.0, 0.0)
		s.global_position = Vector3(at.x + away.x * need * 1.05, p.y, at.z + away.y * need * 1.05)



func nav_blocks() -> Array:
	if not _blocks_dirty:
		return _blocks
	_blocks_dirty = false
	_blocks = []
	var size: = Vector3(CORE, TrenchNet.TRAP_H, CORE)
	for id: int in tn.lines:
		var L = tn.lines[id]
		if L.job != TrenchNet.JOB_TRAPS:
			continue
		var spots: PackedVector3Array = L.data.get("spots", PackedVector3Array())
		for k in L.laid.size():
			if L.laid[k] == 0:
				continue
			for j: int in _live(L, k):
				_blocks.append({"at": Vector3(spots[j].x, 0.0, spots[j].y), 
					"basis": Basis(Vector3.UP, spots[j].z), "size": size})
	return _blocks







func append_xforms(xf: Array[Transform3D]) -> void :
	for id: int in tn.lines:
		var L = tn.lines[id]
		if L.job != TrenchNet.JOB_TRAPS:
			continue
		var spots: PackedVector3Array = L.data.get("spots", PackedVector3Array())
		for k in L.laid.size():
			var idx: Array = _live(L, k)
			var show: = idx.size()
			if L.laid[k] == 0:
				var key: = TrenchNet.line_key(L.id, k)
				if not tn.works.has(key):
					continue
				show = _shown(idx.size(), float(tn.works[key].done))
			for j in mini(show, idx.size()):
				xf.append(_xf(spots[int(idx[j])]))



static func _shown(n: int, done: float) -> int:
	return clampi(int(float(n) * done + 0.5), 0, n)



func draw_sig() -> int:
	var sig: = 17
	for id: int in tn.lines:
		var L = tn.lines[id]
		if L.job != TrenchNet.JOB_TRAPS:
			continue
		for k in L.laid.size():
			var v: = 0
			if L.laid[k] == 1:
				v = 1000
			else:
				var key: = TrenchNet.line_key(L.id, k)
				if tn.works.has(key):
					var n: int = _live(L, k).size()
					v = 1 + _shown(n, float(tn.works[key].done))
			if v != 0:
				sig = (sig * 31 + id * 7907 + k * 131 + v) & 2147483647

		sig = (sig * 31 + (L.data.get("cut", {}) as Dictionary).size()) & 2147483647
	return sig


static func _xf(s: Vector3) -> Transform3D:
	var h: = float(hash(Vector2i(roundi(s.x * 16.0), roundi(s.y * 16.0))) & 255) / 255.0
	return Transform3D(Basis(Vector3.UP, s.z).scaled(Vector3.ONE * (0.96 + h * 0.08)), 
		Vector3(s.x, - TrenchNet.TRAP_BURY, s.y))




func draw_progress(L, k: int, done: float, v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray) -> void :
	var idx: Array = _live(L, k)
	var spots: PackedVector3Array = L.data.get("spots", PackedVector3Array())
	var shown: = _shown(idx.size(), done)
	for j in range(shown, idx.size()):
		var s: = spots[int(idx[j])]
		tn._push_box(v, n, cl, Vector3(s.x, TrenchNet.CUT_LIFT, s.y), 
			Vector3(CORE, 0.02, CORE), TrenchNet.COL_CUT.darkened(0.15), 
			Basis(Vector3.UP, s.z), TrenchNet.KIND_EARTH)
