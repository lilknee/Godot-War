class_name WireLine
extends RefCounted



































const FIELD_LINES: = preload("res://scripts/world/field_lines.gd")



const TURNS_PER_M: = 1.72

const ROLL_TURNS: = 3.0

const ROLL: = ROLL_TURNS / TURNS_PER_M

const SEGS_PER_TURN: = 7
const VARIANTS: = 4
const CHUNK: = 96.0

const SLOW_HALF: = 0.75
const MASK_CELL: = 0.5


const HAZARD_STEP: = 1.0
const HAZARD_R: = 0.9

const WIDTH: = 1.2
const CROWD: = 1.0


const STAND_OFF: = 1.15
const LANES: = [0.0, 1.05, -1.05]

var tn = null
var _rolls: Array[ArrayMesh] = []

var _mm: = {}

var _chunk_rolls: = {}
var _dirty: = {}

var _mask: = {}

var _laid_n: = 0

var _restamp: = false


func _init(trench) -> void :
	tn = trench


func width() -> float:
	return WIDTH



func any() -> bool:
	return _laid_n > 0



func slow_at(p: Vector3) -> bool:
	return _laid_n > 0 and _mask.has(Vector2i(floori(p.x / MASK_CELL), floori(p.z / MASK_CELL)))






func layout(raw: PackedVector2Array, team: int, opts: = {}) -> Dictionary:
	var front: Vector2 = opts.get("front", _front(team))
	return FIELD_LINES.lay_stroke(raw, tn, TrenchNet.JOB_WIRE, team, front, ROLL)






func check(dense: PackedVector2Array, team: int, opts: = {}) -> PackedByteArray:
	var sa: = 1.6 if opts.get("snap_a", Vector2.INF) != Vector2.INF else 0.0
	var sb: = 1.6 if opts.get("snap_b", Vector2.INF) != Vector2.INF else 0.0
	var flags: PackedByteArray = FIELD_LINES.check_ground(dense, 0.45, tn, "", CROWD, sa, sb)
	FIELD_LINES.check_self(dense, 1.2, flags)
	return flags




func preview(line: PackedVector2Array, _team: int, _opts: = {}) -> Dictionary:
	var items: Array = []
	var arc: = TrenchBrush.arc_of(line)
	var total: = arc[arc.size() - 1] if arc.size() > 0 else 0.0
	var n: = maxi(1, int(round(total / ROLL)))
	for i in n:
		items.append({"a": TrenchBrush.point_at(line, arc, total * float(i) / float(n), 0.0), 
			"b": TrenchBrush.point_at(line, arc, total * float(i + 1) / float(n), 0.0), 
			"ok": true})
	return {"items": items, "sections": TrenchBrush.sections(line).size(), "mult": 1}


func _front(team: int) -> Vector2:
	var ar = tn.game.arena if tn != null and tn.game != null else null
	return TrenchBrush.enemy_front(ar, team)





func on_plan(L) -> void :
	var total: float = L.arc[L.arc.size() - 1]
	var n: = maxi(1, int(round(total / ROLL)))
	var rolls: Array = []
	var by_k: = {}
	for i in n:
		var a: = TrenchBrush.point_at(L.line, L.arc, total * float(i) / float(n), 0.0)
		var b: = TrenchBrush.point_at(L.line, L.arc, total * float(i + 1) / float(n), 0.0)
		var k: = _section_at(L, total * (float(i) + 0.5) / float(n))
		var h: int = ((int(L.id) * 73856093) ^ (i * 19349663) ^ 1540483477) & 2147483647


		var variant: int = (0 if i % 2 == 0 else 2) + (h & 1)
		rolls.append([a, b, k, variant])
		if not by_k.has(k):
			by_k[k] = []
		(by_k[k] as Array).append(i)
		var ck: = _chunk_of((a + b) * 0.5)
		if not _chunk_rolls.has(ck):
			_chunk_rolls[ck] = []
		(_chunk_rolls[ck] as Array).append([L.id, i])
	L.data["rolls"] = rolls
	L.data["by_k"] = by_k

	L.data["cut"] = {}

	var hz: = {}
	for k in L.spans.size():
		var pts: = PackedVector2Array()
		var piece: PackedVector2Array = L.piece(k)
		var arc: = TrenchBrush.arc_of(piece)
		var len: = arc[arc.size() - 1]
		var m: = maxi(1, int(ceil(len / HAZARD_STEP)))
		for j in m + 1:
			pts.append(TrenchBrush.point_at(piece, arc, len * float(j) / float(m), 0.0))
		hz[k] = pts
	L.data["hz"] = hz


func _section_at(L, a: float) -> int:
	for k in L.spans.size():
		if a <= L.spans[k].y + 0.01:
			return k
	return L.spans.size() - 1


func _chunk_of(p: Vector2) -> Vector2i:
	return Vector2i(int(floor((p.x + tn.half) / CHUNK)), int(floor((p.y + tn.half) / CHUNK)))




func stand(L, k: int, i: int) -> Vector3:
	var q: = _beside(L, k, i, STAND_OFF * (1.0 + float(i / 3) * 0.7))
	return Vector3(q.x, 0.0, q.y)



func focus(L, k: int, i: = 0) -> Vector3:
	var q: = _beside(L, k, i, 0.25)
	return Vector3(q.x, 0.0, q.y)


func _beside(L, k: int, i: int, off: float) -> Vector2:
	var span: Vector2 = L.spans[k]
	var lane: float = LANES[i % LANES.size()]
	var d: = clampf((span.x + span.y) * 0.5 + lane, span.x + 0.2, span.y - 0.2)
	var p: = TrenchBrush.point_at(L.line, L.arc, d, 0.0)
	var t: = TrenchBrush.point_at(L.line, L.arc, d + 0.4, 0.0)\
	- TrenchBrush.point_at(L.line, L.arc, d - 0.4, 0.0)
	t = t.normalized() if t.length_squared() > 1e-08 else Vector2(1.0, 0.0)
	var nrm: = Vector2( - t.y, t.x)
	var own: Vector2 = - L.front
	if nrm.dot(own) < 0.0:
		nrm = - nrm
	return p + nrm * off




func lay(L, k: int) -> Dictionary:
	for i: int in L.data.get("by_k", {}).get(k, []):
		var r: Array = L.data.rolls[i]
		_dirty[_chunk_of(((r[0] as Vector2) + (r[1] as Vector2)) * 0.5)] = true
	var cells: = _mask_cells(_live_chords(L, k))
	for c: Vector2i in cells:
		_mask[c] = int(_mask.get(c, 0)) + 1
	if not L.data.has("mask"):
		L.data["mask"] = {}
	L.data.mask[k] = cells
	_laid_n += 1


	var map = tn.game.get("map") if tn.game != null else null
	if map != null:
		for p: Vector2 in L.data.hz.get(k, PackedVector2Array()):
			map.stamp_hazard(Vector3(p.x, 0.0, p.y), 1.0, HAZARD_R)
	return {"rect": _rect_of(L.piece(k)).grow(1.0), "solid": false, "ids": []}


func remove(L, k: int) -> Dictionary:
	for i: int in L.data.get("by_k", {}).get(k, []):
		var r: Array = L.data.rolls[i]
		_dirty[_chunk_of(((r[0] as Vector2) + (r[1] as Vector2)) * 0.5)] = true
	for c: Vector2i in (L.data.get("mask", {}) as Dictionary).get(k, []):
		var left: = int(_mask.get(c, 0)) - 1
		if left <= 0:
			_mask.erase(c)
		else:
			_mask[c] = left
	(L.data.get("mask", {}) as Dictionary).erase(k)
	_laid_n = maxi(_laid_n - 1, 0)
	_restamp = true
	return {"rect": _rect_of(L.piece(k)).grow(1.0), "solid": false, "ids": []}



func forget(L) -> void :
	for ck: Vector2i in _chunk_rolls.keys():
		var arr: Array = _chunk_rolls[ck]
		var before: = arr.size()
		for j in range(arr.size() - 1, -1, -1):
			if int(arr[j][0]) == L.id:
				arr.remove_at(j)
		if arr.size() != before:
			_dirty[ck] = true
		if arr.is_empty():
			_chunk_rolls.erase(ck)
	flush()




func stamp(map) -> void :
	for id: int in tn.lines:
		var L = tn.lines[id]
		if L.job != TrenchNet.JOB_WIRE:
			continue
		for k in L.laid.size():
			if L.laid[k] == 0:
				continue
			for p: Vector2 in L.data.hz.get(k, PackedVector2Array()):
				map.stamp_hazard(Vector3(p.x, 0.0, p.y), 1.0, HAZARD_R)



func _live_chords(L, k: int) -> PackedVector2Array:
	var out: = PackedVector2Array()
	var cut: Dictionary = L.data.get("cut", {})
	for i: int in L.data.get("by_k", {}).get(k, []):
		if cut.has(i):
			continue
		var r: Array = L.data.rolls[i]
		out.append(r[0])
		out.append(r[1])
	return out



func _mask_cells(chords: PackedVector2Array) -> Array:
	var out: Array = []
	var seen: = {}
	for i in range(0, chords.size() - 1, 2):
		var a: = chords[i]
		var b: = chords[i + 1]
		var lo: = Vector2(minf(a.x, b.x), minf(a.y, b.y)) - Vector2(SLOW_HALF, SLOW_HALF)
		var hi: = Vector2(maxf(a.x, b.x), maxf(a.y, b.y)) + Vector2(SLOW_HALF, SLOW_HALF)
		for cz in range(floori(lo.y / MASK_CELL), floori(hi.y / MASK_CELL) + 1):
			for cx in range(floori(lo.x / MASK_CELL), floori(hi.x / MASK_CELL) + 1):
				var c: = Vector2i(cx, cz)
				if seen.has(c):
					continue
				var q: = Vector2((float(cx) + 0.5) * MASK_CELL, (float(cz) + 0.5) * MASK_CELL)
				if Geometry2D.get_closest_point_to_segment(q, a, b).distance_to(q) <= SLOW_HALF:
					seen[c] = true
					out.append(c)
	return out


static func _rect_of(pts: PackedVector2Array) -> Rect2:
	var r: = Rect2(pts[0], Vector2.ZERO)
	for p in pts:
		r = r.expand(p)
	return r






func on_cut(rect: Rect2) -> void :
	var runs = tn.runs
	if runs == null:
		return
	var r: = rect.grow(1.0)
	for id: int in tn.lines:
		var L = tn.lines[id]
		if L.job != TrenchNet.JOB_WIRE:
			continue
		var cut: Dictionary = L.data.get("cut", {})
		var hit: = {}
		var rolls: Array = L.data.get("rolls", [])
		for i in rolls.size():
			if cut.has(i):
				continue
			var a: Vector2 = rolls[i][0]
			var b: Vector2 = rolls[i][1]
			if not r.intersects(Rect2(a, Vector2.ZERO).expand(b).grow(0.5)):
				continue
			var m: = (a + b) * 0.5
			if runs.sdf(m.x, m.y) < 0.5 or runs.sdf(a.x, a.y) < 0.2 or runs.sdf(b.x, b.y) < 0.2:
				cut[i] = true
				hit[int(rolls[i][2])] = true
				_dirty[_chunk_of(m)] = true
		L.data["cut"] = cut
		for k: int in hit:

			var keep: = PackedVector2Array()
			for p: Vector2 in L.data.hz.get(k, PackedVector2Array()):
				if runs.sdf(p.x, p.y) >= 0.5:
					keep.append(p)
			L.data.hz[k] = keep
			if L.laid[k] == 0:
				continue
			for c: Vector2i in (L.data.get("mask", {}) as Dictionary).get(k, []):
				var left: = int(_mask.get(c, 0)) - 1
				if left <= 0:
					_mask.erase(c)
				else:
					_mask[c] = left
			var cells: = _mask_cells(_live_chords(L, k))
			for c: Vector2i in cells:
				_mask[c] = int(_mask.get(c, 0)) + 1
			L.data.mask[k] = cells

	_restamp = false
	flush()






func flush() -> void :
	if _restamp:
		_restamp = false
		tn.stamp_fields()
	if _dirty.is_empty():
		return
	for ck: Vector2i in _dirty:
		var groups: Array = [[], [], [], []]
		for e: Array in _chunk_rolls.get(ck, []):
			var L = tn.lines.get(int(e[0]))
			if L == null:
				continue
			var r: Array = L.data.rolls[int(e[1])]
			if L.laid[int(r[2])] == 0 or (L.data.get("cut", {}) as Dictionary).has(int(e[1])):
				continue
			(groups[int(r[3])] as Array).append(_roll_xf(r[0], r[1]))
		for variant in VARIANTS:
			_publish(Vector3i(ck.x, ck.y, variant), groups[variant])
	_dirty.clear()



func _roll_xf(a: Vector2, b: Vector2) -> Transform3D:
	var d: = b - a
	var len: = maxf(d.length(), 0.01)
	var yaw: = atan2( - d.y, d.x)
	var m: = (a + b) * 0.5
	return Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(len / ROLL, 1.0, 1.0)), 
		Vector3(m.x, 0.0, m.y))





func _publish(key: Vector3i, xf: Array) -> void :
	var mmi: MultiMeshInstance3D = _mm.get(key)
	if xf.is_empty():
		if mmi != null:
			mmi.multimesh.visible_instance_count = 0
			mmi.visible = false
		return
	if mmi == null:
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _roll(key.z)
		mmi = MultiMeshInstance3D.new()
		mmi.name = "WireLine_%d_%d_%d" % [key.x, key.y, key.z]
		mmi.multimesh = mm
		mmi.material_override = tn.material()
		mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		tn.add_child(mmi)
		_mm[key] = mmi
	var mmr: = mmi.multimesh
	if mmr.instance_count < xf.size():
		mmr.instance_count = xf.size() + 16
	mmr.visible_instance_count = xf.size()
	var one: = mmr.mesh.get_aabb()
	var box: = (xf[0] as Transform3D) * one
	for i in xf.size():
		mmr.set_instance_transform(i, xf[i])
		box = box.merge((xf[i] as Transform3D) * one)
	mmr.custom_aabb = box
	mmi.custom_aabb = box
	mmi.visible = true





func _roll(variant: int) -> ArrayMesh:
	while _rolls.size() <= variant:
		var k: = _rolls.size()
		var v: = PackedVector3Array()
		var n: = PackedVector3Array()
		var cl: = PackedColorArray()
		_push_coil(v, n, cl, Vector3( - ROLL * 0.5, 0.0, 0.0), Vector3(ROLL * 0.5, 0.0, 0.0), 
			1.0, 17 + k * 131)
		if k < 2:
			var hp: float = tn._hash01(29 + k * 257, 41, 5)
			var top: float = TrenchNet.WIRE_H * (0.9 + hp * 0.26)
			var lay: = Basis(Vector3.UP, 0.06 + hp * 0.5)\
			* Basis(Vector3(0.0, 0.0, 1.0), 0.1 + hp * 0.07)
			tn._push_box(v, n, cl, Vector3( - ROLL * 0.5 + 0.1, top * 0.5 - 0.06, 0.0), 
				Vector3(0.06, top + 0.12, 0.06), TrenchNet.COL_WIRE.darkened(0.18), lay)
		var arr: = []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = n
		arr[Mesh.ARRAY_COLOR] = cl
		var am: = ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		_rolls.append(am)
	return _rolls[variant]






func _push_coil(v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray, 
		a: Vector3, b: Vector3, frac: float, seed: int) -> void :
	var ax: = b - a
	var len: = ax.length()
	if len < 0.01:
		return
	ax /= len
	var perp: = Vector3( - ax.z, 0.0, ax.x)
	var rad: float = TrenchNet.WIRE_H * 0.46
	var turns: = ROLL_TURNS * len / ROLL
	var steps: = maxi(int(round(turns * float(SEGS_PER_TURN))), 3)
	var last: = int(ceil(float(steps) * clampf(frac, 0.0, 1.0)))
	var prev: = Vector3.ZERO
	for i in range(last + 1):
		var f: = float(i) / float(steps)
		var ang: = f * turns * TAU
		var here: = a + ax * (len * f) + perp * (cos(ang) * rad * 1.25)\
		+ Vector3.UP * (rad + sin(ang) * rad * 0.86)
		if i == 0:
			prev = here
			continue
		var mid: = (prev + here) * 0.5
		var seg: = here - prev
		var sl: = seg.length()
		prev = here
		if sl < 0.001:
			continue
		var h: float = tn._hash01(seed * 977 + i, seed * 613, 5)
		var fwd: = seg / sl
		var up: = Vector3.UP if absf(fwd.y) < 0.95 else Vector3.FORWARD
		var right: = up.cross(fwd).normalized()
		var basis: = FaceFix.aimed(right, fwd)
		var g: = 0.03 + h * 0.012
		basis = basis * Basis(Vector3(0, 0, 1), h * 0.9 + float(i) * 0.31)
		tn._push_box(v, n, cl, mid, Vector3(g, g, sl * 1.02), 
			TrenchNet.COL_WIRE.lightened(h * 0.22), basis)






func draw_progress(L, k: int, done: float, v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray) -> void :
	var idx: Array = L.data.get("by_k", {}).get(k, [])
	if idx.is_empty() or done <= 0.0:
		return
	var out: = done * float(idx.size())
	var cut: Dictionary = L.data.get("cut", {})
	for j in idx.size():
		if float(j) >= out:
			break
		if cut.has(int(idx[j])):
			continue
		var r: Array = L.data.rolls[int(idx[j])]
		var a: Vector2 = r[0]
		var b: Vector2 = r[1]
		_push_coil(v, n, cl, Vector3(a.x, 0.0, a.y), Vector3(b.x, 0.0, b.y), 
			minf(out - float(j), 1.0), 17 + int(r[3]) * 131)
