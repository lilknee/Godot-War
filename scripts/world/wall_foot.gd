class_name WallFoot
extends Node3D




















const REACH: = 3.7

const ROWS: Array[float] = [0.0, 0.4, 0.9, 1.5, 2.2, 3.0, REACH]

const SEG: = 3.0

const LIFT: = 0.02




const LAYER_STEP: = 0.002

const CHUNK: = 64.0

const CELL: = 16.0

const PATH_REACH: = 2.0

const PATH_RANGE: = SettleField.PATH_RANGE

const OFF_HOUSE: = 0.3

const HOUSE_SETTLE: = 0.85
const HOUSE_DIRT: = 0.62


static var off: = UserArgs.args.has("--nowallfoot")

var cells: = 0
var buildings: = 0
var build_ms: = 0.0

var _arena: Arena = null
var _mat: ShaderMaterial = null
var _rects: Array[Rect2] = []

var _marks: = PackedVector2Array()

var _rect_at: = {}
var _path_at: = {}

var _segs: = PackedVector4Array()

var _verts: = {}
var _uvs: = {}
var _uv2s: = {}
var _cols: = {}
var _nodes: = {}

var _laid: = {}

var _layers: Array = []




func build(arena: Arena, mat: ShaderMaterial) -> void :
	var t0: = Time.get_ticks_usec()
	_arena = arena
	_mat = mat
	var todo: Array = []
	for bd in arena.buildings:
		if bd != null and not bd.fallen and not _laid.has(bd):
			_register(bd)
			todo.append(bd)
	for bd in todo:
		_lay(bd)
		if CampaignBuild.timing:
			build_ms += (Time.get_ticks_usec() - t0) / 1000.0
			await CampaignBuild.point(&"wall_foot")
			t0 = Time.get_ticks_usec()
	for key: Vector2i in _verts:
		_flush(key)
	build_ms += (Time.get_ticks_usec() - t0) / 1000.0



func add_building(bd: Variant) -> void :
	if _arena == null or bd == null or _laid.has(bd):
		return
	_register(bd)
	for key: Vector2i in _lay(bd):
		_flush(key)


func summary() -> String:
	return "wall foot: %d buildings, %d cells in %d meshes, built in %.1f ms" % [buildings, cells, _nodes.size(), build_ms]




func distance_at(p: Vector3) -> float:
	return _sd(Vector2(p.x, p.z))


func _register(bd: Variant) -> void :
	_laid[bd] = _rects_of(bd)
	var block: Variant = bd.block
	var mark: = Vector2(HOUSE_SETTLE, HOUSE_DIRT)
	if block != null:
		mark = Vector2(BlockGround.SETTLE, clampf(BlockGround.DIRT + BlockGround.DIRT_WAR\
		* float(block.layout.war) / 3.0, 0.0, 1.0))
	for r: Rect2 in _laid[bd]:
		var i: = _rects.size()
		_rects.append(r)
		_marks.append(mark)
		_file(_rect_at, r.grow(REACH + 1.0), i)
	if block != null:
		for rd: TownPlan.Road in (block.get_meta(&"foot_paths", []) as Array):
			var i: = _segs.size()
			_segs.append(Vector4(rd.a.x, rd.a.y, rd.b.x, rd.b.y))
			_file(_path_at, Rect2(rd.a, Vector2.ZERO).expand(rd.b).grow(PATH_REACH + 1.0), i)



func _rects_of(bd: Variant) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var grow: = 0.0 if bd.block != null else OFF_HOUSE
	if bd.wings.is_empty():
		out.append((bd.rect as Rect2).grow(grow))
	else:
		for w: Rect2 in bd.wings:
			out.append(w.grow(grow))
	return out


func _file(into: Dictionary, r: Rect2, i: int) -> void :
	var a: = _bucket(r.position)
	var b: = _bucket(r.end)
	for x in range(a.x, b.x + 1):
		for z in range(a.y, b.y + 1):
			var key: = Vector2i(x, z)
			if not into.has(key):
				into[key] = PackedInt32Array()
			var list: PackedInt32Array = into[key]
			list.append(i)
			into[key] = list


func _bucket(p: Vector2) -> Vector2i:
	return Vector2i(int(floor(p.x / CELL)), int(floor(p.y / CELL)))



func _sd(p: Vector2) -> float:
	var best: = REACH + 1.0
	for i: int in _rect_at.get(_bucket(p), PackedInt32Array()):
		best = minf(best, _rect_sd(_rects[i], p))
	return best


static func _rect_sd(r: Rect2, p: Vector2) -> float:
	var qx: = maxf(r.position.x - p.x, p.x - r.end.x)
	var qz: = maxf(r.position.y - p.y, p.y - r.end.y)
	return Vector2(maxf(qx, 0.0), maxf(qz, 0.0)).length() + minf(maxf(qx, qz), 0.0)



func _mark(p: Vector2) -> Vector2:
	var best: = INF
	var out: = Vector2(HOUSE_SETTLE, HOUSE_DIRT)
	for i: int in _rect_at.get(_bucket(p), PackedInt32Array()):
		var d: = _rect_sd(_rects[i], p)
		if d < best:
			best = d
			out = _marks[i]
	return out



func _pd(p: Vector2) -> float:
	var best: = PATH_RANGE
	for i: int in _path_at.get(_bucket(p), PackedInt32Array()):
		var s: = _segs[i]
		var a: = Vector2(s.x, s.y)
		var ab: = Vector2(s.z, s.w) - a
		var t: = clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
		best = minf(best, p.distance_to(a + ab * t))
	return best



func _out(p: Vector2, raw: float) -> Vector2:
	const E: = 0.3
	var g: Vector2
	if raw < REACH:
		g = Vector2(_sd(p + Vector2(E, 0.0)) - _sd(p - Vector2(E, 0.0)), 
			_sd(p + Vector2(0.0, E)) - _sd(p - Vector2(0.0, E)))
	else:
		g = Vector2(_pd(p + Vector2(E, 0.0)) - _pd(p - Vector2(E, 0.0)), 
			_pd(p + Vector2(0.0, E)) - _pd(p - Vector2(0.0, E)))
	return g.normalized() if g.length() > 1e-05 else Vector2(1.0, 0.0)




static func _lines(lo: float, hi: float, extra: Array[float]) -> PackedFloat32Array:
	var all: Array[float] = []
	for d: float in ROWS:
		all.append(lo - d)
		all.append(hi + d)
	var n: = maxi(1, ceili((hi - lo) / SEG))
	for k in n + 1:
		all.append(lerpf(lo, hi, float(k) / float(n)))
	all.append_array(extra)
	all.sort()
	var out: = PackedFloat32Array()
	for v: float in all:
		if out.is_empty() or v - out[out.size() - 1] > 0.05:
			out.append(v)
	return out



func _lay(bd: Variant) -> Array[Vector2i]:
	var touched: Array[Vector2i] = []
	var ex: Array[float] = []
	var ez: Array[float] = []
	if bd.block != null:
		for rd: TownPlan.Road in (bd.block.get_meta(&"foot_paths", []) as Array):
			var lo: = Vector2(minf(rd.a.x, rd.b.x), minf(rd.a.y, rd.b.y))
			var hi: = Vector2(maxf(rd.a.x, rd.b.x), maxf(rd.a.y, rd.b.y))
			if hi.y - lo.y < hi.x - lo.x:
				ez.append_array([lo.y - PATH_REACH, lo.y, lo.y + PATH_REACH])
				ex.append_array([lo.x - PATH_REACH, lo.x, hi.x, hi.x + PATH_REACH])
			else:
				ex.append_array([lo.x - PATH_REACH, lo.x, lo.x + PATH_REACH])
				ez.append_array([lo.y - PATH_REACH, lo.y, hi.y, hi.y + PATH_REACH])
	for r: Rect2 in _laid[bd]:

		var laid: Array = []
		var bounds: = Rect2()
		var xs: = _lines(r.position.x, r.end.x, ex)
		var zs: = _lines(r.position.y, r.end.y, ez)
		var nx: = xs.size()
		var raw: = PackedFloat32Array()
		var pat: = PackedFloat32Array()
		raw.resize(nx * zs.size())
		pat.resize(nx * zs.size())
		for j in zs.size():
			for i in nx:
				var p: = Vector2(xs[i], zs[j])
				raw[j * nx + i] = _sd(p)
				pat[j * nx + i] = _pd(p)
		for j in zs.size() - 1:
			for i in nx - 1:
				var ids: = PackedInt32Array([j * nx + i, j * nx + i + 1, (j + 1) * nx + i + 1, (j + 1) * nx + i])
				var lo_raw: = INF
				var hi_raw: = - INF
				var lo_pat: = INF
				for k: int in ids:
					lo_raw = minf(lo_raw, raw[k])
					hi_raw = maxf(hi_raw, raw[k])
					lo_pat = minf(lo_pat, pat[k])

				if hi_raw <= 0.0 or (lo_raw >= SettleField.D_OUT and lo_pat >= PATH_REACH):
					continue
				var ps: Array[Vector2] = []
				for k: int in ids:
					ps.append(Vector2(xs[k % nx], zs[k / nx]))
				if _off_ground((ps[0] + ps[2]) * 0.5):
					continue
				bounds = Rect2(ps[0], Vector2.ZERO) if laid.is_empty() else bounds.expand(ps[0])
				bounds = bounds.expand(ps[2])
				laid.append([ps, ids])
		if laid.is_empty():
			continue
		var step: = _free_step(bounds)
		_layers.append([bounds, step])
		var lift: = LIFT + (0.0 if FaceFix.old else LAYER_STEP * float(step))
		for c: Array in laid:
			var ps: Array[Vector2] = c[0]
			var key: = Vector2i(int(floor(ps[0].x / CHUNK)), int(floor(ps[0].y / CHUNK)))
			if not touched.has(key):
				touched.append(key)
			_cell(key, ps, c[1], raw, pat, lift)
			cells += 1
	buildings += 1
	return touched



func _free_step(bounds: Rect2) -> int:
	var used: = {}
	var near: = bounds.grow(0.01)
	for l: Array in _layers:
		if (l[0] as Rect2).intersects(near):
			used[l[1]] = true
	var step: = 0
	while used.has(step):
		step += 1
	return step



func _off_ground(p: Vector2) -> bool:
	if _arena.water != null and _arena.water.depth_at(p) > 0.0:
		return true
	return absf(p.x) > _arena.half or absf(p.y) > _arena.half


func _cell(key: Vector2i, ps: Array[Vector2], ids: PackedInt32Array, raw: PackedFloat32Array, 
		pat: PackedFloat32Array, lift: = LIFT) -> void :
	if not _verts.has(key):
		_verts[key] = PackedVector3Array()
		_uvs[key] = PackedVector2Array()
		_uv2s[key] = PackedVector2Array()
		_cols[key] = PackedColorArray()
	var v: PackedVector3Array = _verts[key]
	var uv: PackedVector2Array = _uvs[key]
	var uv2: PackedVector2Array = _uv2s[key]
	var col: PackedColorArray = _cols[key]


	for c: int in [0, 1, 2, 0, 2, 3]:
		var p: = ps[c]
		var r: = raw[ids[c]]
		var m: = _mark(p)
		v.append(Vector3(p.x, lift, p.y))
		uv.append(Vector2(r, minf(pat[ids[c]] / PATH_RANGE, 1.0)))
		uv2.append(_out(p, r))
		col.append(Color(m.x, m.y, 0.0, 1.0))
	_verts[key] = v
	_uvs[key] = uv
	_uv2s[key] = uv2
	_cols[key] = col


func _flush(key: Vector2i) -> void :
	var v: PackedVector3Array = _verts.get(key, PackedVector3Array())
	if v.is_empty():
		return
	var nrm: = PackedVector3Array()
	nrm.resize(v.size())
	nrm.fill(Vector3.UP)
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = nrm
	arr[Mesh.ARRAY_TEX_UV] = _uvs[key]
	arr[Mesh.ARRAY_TEX_UV2] = _uv2s[key]
	arr[Mesh.ARRAY_COLOR] = _cols[key]
	var am: = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi: MeshInstance3D = _nodes.get(key)
	if mi == null:
		mi = MeshInstance3D.new()
		mi.name = "Foot_%d_%d" % [key.x, key.y]
		mi.material_override = _mat

		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		add_child(mi)
		_nodes[key] = mi
	mi.mesh = am
