class_name ParlMesh
extends RefCounted




























enum Kind{
	STONE, TRIM, RUSTIC, PAINT_PALE, PAINT_RED, PAINT_GREEN, PAINT_BLUE, DADO, FLOOR, CHECKER, PARQUET, ROOF, SLATE, 
	COPPER, GLASS, WOOD, IRON, RUBBLE, DEBRIS, CORE, CLOTH, PAVING, GILT, CEILING, 


	COBBLE, 


	PARKING, 
}

const SHELTERED: = 32
const ALWAYS: = 0.0
const WHOLE: = 0.5
const BROKEN: = 1.0


var cuts: = PackedFloat32Array()
var bands: Array = []

var pid: = 0
var mode: = WHOLE
var hinge: = Vector4.ZERO
var shelter: = false
var shade: = 1.0

var tris: = 0


var clip_lo: = - INF
var clip_hi: = INF


var clip_axis: = Vector3.ZERO
var clip_alo: = - INF
var clip_ahi: = INF


static var only: = 1 if UserArgs.args.has("--parlfaces=whole") else (2 if UserArgs.args.has("--parlfaces=down") else 0)


class Band:
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var t: = PackedFloat32Array()
	var uv: = PackedVector2Array()
	var uv2: = PackedVector2Array()
	var col: = PackedColorArray()
	var c0: = PackedFloat32Array()
	var c1: = PackedFloat32Array()
	var idx: = PackedInt32Array()




var rubble: = Band.new()
var shatter = null
var frag = null


func _init(cut_at: PackedFloat32Array = PackedFloat32Array()) -> void :
	cuts = cut_at
	for k in cuts.size() + 1:
		bands.append(Band.new())





var chunks: = 1
var chunk_x0: = 0.0
var chunk_w: = 1000000000.0


func set_chunks(x0: float, x1: float, n: int) -> void :
	chunks = maxi(n, 1)
	chunk_x0 = x0
	chunk_w = (x1 - x0) / float(chunks)
	bands.clear()
	for i in (cuts.size() + 1) * chunks:
		bands.append(Band.new())



func band_of(i: int) -> int:
	return i / chunks




func _emit_chunked(k: int, pts: Array, uvs: Array, n: Vector3, tan: Vector3, layer: int, kind: int) -> void :
	if chunks <= 1:
		_emit(bands[k], pts, uvs, n, tan, layer, kind)
		return
	var lo: = INF
	var hi: = - INF
	for p: Vector3 in pts:
		lo = minf(lo, p.x)
		hi = maxf(hi, p.x)
	var c0: = clampi(int(floor((lo + 0.0001 - chunk_x0) / chunk_w)), 0, chunks - 1)
	var c1: = clampi(int(floor((hi - 0.0001 - chunk_x0) / chunk_w)), 0, chunks - 1)
	if c0 >= c1:
		_emit(bands[k * chunks + c0], pts, uvs, n, tan, layer, kind)
		return
	for c in range(c0, c1 + 1):
		var cp: Array = pts
		var cu: Array = uvs
		var x_lo: = chunk_x0 + chunk_w * float(c)
		if c > c0:
			var r: = _clip_x(cp, cu, x_lo, true)
			cp = r[0]
			cu = r[1]
		if c < c1 and cp.size() >= 3:
			var r2: = _clip_x(cp, cu, x_lo + chunk_w, false)
			cp = r2[0]
			cu = r2[1]
		if cp.size() >= 3:
			_emit(bands[k * chunks + c], cp, cu, n, tan, layer, kind)



static func _clip_x(pts: Array, uvs: Array, x: float, keep_over: bool) -> Array:
	var out_p: Array = []
	var out_u: Array = []
	var m: = pts.size()
	for i in m:
		var p: Vector3 = pts[i]
		var q: Vector3 = pts[(i + 1) % m]
		var up: Vector2 = uvs[i]
		var uq: Vector2 = uvs[(i + 1) % m]
		var p_in: = p.x >= x if keep_over else p.x <= x
		var q_in: = q.x >= x if keep_over else q.x <= x
		if p_in:
			out_p.append(p)
			out_u.append(up)
		if p_in != q_in:
			var t: = (x - p.x) / (q.x - p.x)
			out_p.append(p.lerp(q, t))
			out_u.append(up.lerp(uq, t))
	return [out_p, out_u]




func piece(id: int, h: Vector4, m: = WHOLE) -> void :
	pid = id
	hinge = h
	mode = m

	frag = shatter.frag_for(id) if shatter != null and id > 0 else null
	if frag != null:
		hinge.w = - absf(h.w)


func band_lo(k: int) -> float:
	return - INF if k == 0 else cuts[k - 1]


func band_hi(k: int) -> float:
	return INF if k >= cuts.size() else cuts[k]


func _left_out() -> bool:
	if only == 0:
		return false
	return (only == 1 and mode > 0.75) or (only == 2 and mode > 0.25 and mode < 0.75)




func tri(a: Vector3, b: Vector3, c: Vector3, n: Vector3, ua: Vector2, ub: Vector2, uc: Vector2, tan: Vector3, 
		layer: int, kind: int) -> void :
	_lay([a, b, c], [ua, ub, uc], n, tan, layer, kind)




func _lay(pts: Array, uvs: Array, n: Vector3, tan: Vector3, layer: int, kind: int) -> void :
	if _left_out():
		return
	if clip_axis != Vector3.ZERO:
		var a_lo: = INF
		var a_hi: = - INF
		for p: Vector3 in pts:
			var d: = p.dot(clip_axis)
			a_lo = minf(a_lo, d)
			a_hi = maxf(a_hi, d)
		if a_hi - a_lo < 0.0001:
			if a_lo < clip_alo - 0.0001 or a_lo >= clip_ahi - 0.0001:
				return
		else:
			if a_hi <= clip_alo + 0.0001 or a_lo >= clip_ahi - 0.0001:
				return
			if a_lo < clip_alo - 0.0001:
				var r: = _clip_dir(pts, uvs, clip_axis, clip_alo, true)
				pts = r[0]
				uvs = r[1]
			if a_hi > clip_ahi + 0.0001 and pts.size() >= 3:
				var r2: = _clip_dir(pts, uvs, clip_axis, clip_ahi, false)
				pts = r2[0]
				uvs = r2[1]
			if pts.size() < 3:
				return
	var lo: = INF
	var hi: = - INF
	for p: Vector3 in pts:
		lo = minf(lo, p.y)
		hi = maxf(hi, p.y)
	if hi <= clip_lo + 0.0001 or lo >= clip_hi - 0.0001:
		return
	if frag != null and mode == WHOLE:
		_lay_rubble(pts, uvs, n, tan, layer, kind, lo, hi)
	for k in cuts.size() + 1:
		var blo: = maxf(band_lo(k), clip_lo)
		var bhi: = minf(band_hi(k), clip_hi)
		if bhi - blo < 0.0001:
			continue
		if hi <= blo + 0.0001 or lo >= bhi - 0.0001:
			continue
		if lo >= blo - 0.0001 and hi <= bhi + 0.0001:
			_emit_chunked(k, pts, uvs, n, tan, layer, kind)
			continue
		var cp: Array = pts
		var cu: Array = uvs
		if blo > - INF:
			var r: = _clip(cp, cu, blo, true)
			cp = r[0]
			cu = r[1]
		if bhi < INF and cp.size() >= 3:
			var r2: = _clip(cp, cu, bhi, false)
			cp = r2[0]
			cu = r2[1]
		if cp.size() >= 3:
			_emit_chunked(k, cp, cu, n, tan, layer, kind)




func _lay_rubble(pts: Array, uvs: Array, n: Vector3, tan: Vector3, layer: int, kind: int, lo: float, hi: float) -> void :
	var cp: Array = pts
	var cu: Array = uvs
	if clip_lo > - INF and lo < clip_lo - 0.0001:
		var r: = _clip(cp, cu, clip_lo, true)
		cp = r[0]
		cu = r[1]
	if clip_hi < INF and hi > clip_hi + 0.0001 and cp.size() >= 3:
		var r2: = _clip(cp, cu, clip_hi, false)
		cp = r2[0]
		cu = r2[1]
	if cp.size() >= 3:
		shatter.lay(frag, cp, cu, n, tan, layer, kind)



func _emit_rubble(pts: Array, uvs: Array, n: Vector3, tan: Vector3, layer: int, kind: int, code: float) -> void :
	var keep: = shelter
	if code < 0.0:
		shelter = false
	var c1_before: = rubble.c1.size()
	_emit(rubble, pts, uvs, n, tan, layer, kind)
	shelter = keep
	for i in range(c1_before, rubble.c1.size()):
		rubble.c1[i] = code



static func _clip_dir(pts: Array, uvs: Array, axis: Vector3, v: float, keep_over: bool) -> Array:
	var out_p: Array = []
	var out_u: Array = []
	var m: = pts.size()
	for i in m:
		var p: Vector3 = pts[i]
		var q: Vector3 = pts[(i + 1) % m]
		var up: Vector2 = uvs[i]
		var uq: Vector2 = uvs[(i + 1) % m]
		var dp: = p.dot(axis)
		var dq: = q.dot(axis)
		var p_in: = dp >= v if keep_over else dp <= v
		var q_in: = dq >= v if keep_over else dq <= v
		if p_in:
			out_p.append(p)
			out_u.append(up)
		if p_in != q_in:
			var t: = (v - dp) / (dq - dp)
			out_p.append(p.lerp(q, t))
			out_u.append(up.lerp(uq, t))
	return [out_p, out_u]



static func _clip(pts: Array, uvs: Array, y: float, keep_above: bool) -> Array:
	var out_p: Array = []
	var out_u: Array = []
	var m: = pts.size()
	for i in m:
		var p: Vector3 = pts[i]
		var q: Vector3 = pts[(i + 1) % m]
		var up: Vector2 = uvs[i]
		var uq: Vector2 = uvs[(i + 1) % m]
		var p_in: = p.y >= y if keep_above else p.y <= y
		var q_in: = q.y >= y if keep_above else q.y <= y
		if p_in:
			out_p.append(p)
			out_u.append(up)
		if p_in != q_in:
			var t: = (y - p.y) / (q.y - p.y)
			out_p.append(p.lerp(q, t))
			out_u.append(up.lerp(uq, t))
	return [out_p, out_u]


func _emit(bd: Band, pts: Array, uvs: Array, n: Vector3, tan: Vector3, layer: int, kind: int) -> void :
	var i0: = bd.v.size()
	var m: = pts.size()
	if shelter:
		kind += SHELTERED
	var col: = Color(float(pid & 255) / 255.0, float((pid >> 8) & 255) / 255.0, mode, shade)


	var w: = 1.0
	var d1: Vector3 = pts[1] - pts[0]
	var d2: Vector3 = pts[2] - pts[0]
	var e1: Vector2 = uvs[1] - uvs[0]
	var e2: Vector2 = uvs[2] - uvs[0]
	var det: = e1.x * e2.y - e2.x * e1.y
	if absf(det) > 1e-09:
		var r: = 1.0 / det
		var tt: = (d1 * e2.y - d2 * e1.y) * r
		var bb: = (d2 * e1.x - d1 * e2.x) * r
		tt = (tt - n * n.dot(tt))
		if tt.length() > 1e-06:
			tan = tt.normalized()
			w = 1.0 if n.cross(tan).dot(bb) >= 0.0 else -1.0
	for i in m:
		bd.v.append(pts[i])
		bd.n.append(n)
		bd.t.append(tan.x)
		bd.t.append(tan.y)
		bd.t.append(tan.z)
		bd.t.append(w)
		bd.uv.append(uvs[i])
		bd.uv2.append(Vector2(float(layer), float(kind)))
		bd.col.append(col)
		bd.c0.append(hinge.x)
		bd.c0.append(hinge.y)
		bd.c0.append(hinge.z)
		bd.c0.append(hinge.w)
		bd.c1.append(0.0)

	var p0: Vector3 = pts[0]
	for i in range(1, m - 1):
		var p1: Vector3 = pts[i]
		var p2: Vector3 = pts[i + 1]
		if (p2 - p0).cross(p1 - p0).dot(n) >= 0.0:
			bd.idx.append(i0)
			bd.idx.append(i0 + i)
			bd.idx.append(i0 + i + 1)
		else:
			bd.idx.append(i0)
			bd.idx.append(i0 + i + 1)
			bd.idx.append(i0 + i)
		tris += 1



func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, ua: Vector2, ub: Vector2, uc: Vector2, 
		ud: Vector2, tan: Vector3, layer: int, kind: int) -> void :
	_lay([a, b, c, d], [ua, ub, uc, ud], n, tan, layer, kind)




func poly(pts: Array, n: Vector3, tan: Vector3, bit: Vector3, layer: int, kind: int) -> void :
	if pts.size() < 3:
		return
	var uvs: Array = []
	for p: Vector3 in pts:
		uvs.append(Vector2(p.dot(tan), p.dot(bit)))
	_lay(pts, uvs, n, tan, layer, kind)





func wall(p0: Vector3, p1: Vector3, y0: float, y1: float, n: Vector3, layer: int, kind: int) -> void :
	if y1 - y0 < 0.0005:
		return
	var run: = p1 - p0
	run.y = 0.0
	if run.length() < 0.0005:
		return
	var tan: = run.normalized()
	var ua: = Vector2(Vector2(p0.x, p0.z).dot(Vector2(tan.x, tan.z)), y0)
	var ub: = Vector2(Vector2(p1.x, p1.z).dot(Vector2(tan.x, tan.z)), y0)
	quad(Vector3(p0.x, y0, p0.z), Vector3(p1.x, y0, p1.z), Vector3(p1.x, y1, p1.z), Vector3(p0.x, y1, p0.z), n, 
		ua, ub, Vector2(ub.x, y1), Vector2(ua.x, y1), tan, layer, kind)




func wall_slant(p0: Vector3, p1: Vector3, y0: float, ya: float, yb: float, n: Vector3, layer: int, kind: int) -> void :
	var run: = p1 - p0
	run.y = 0.0
	if run.length() < 0.0005:
		return
	var tan: = run.normalized()
	var ua: = Vector2(p0.x, p0.z).dot(Vector2(tan.x, tan.z))
	var ub: = Vector2(p1.x, p1.z).dot(Vector2(tan.x, tan.z))
	if ya - y0 < 0.0005 and yb - y0 < 0.0005:
		return
	if ya - y0 < 0.0005:
		tri(Vector3(p0.x, y0, p0.z), Vector3(p1.x, y0, p1.z), Vector3(p1.x, yb, p1.z), n, Vector2(ua, y0), 
			Vector2(ub, y0), Vector2(ub, yb), tan, layer, kind)
		return
	if yb - y0 < 0.0005:
		tri(Vector3(p0.x, y0, p0.z), Vector3(p1.x, y0, p1.z), Vector3(p0.x, ya, p0.z), n, Vector2(ua, y0), 
			Vector2(ub, y0), Vector2(ua, ya), tan, layer, kind)
		return
	quad(Vector3(p0.x, y0, p0.z), Vector3(p1.x, y0, p1.z), Vector3(p1.x, yb, p1.z), Vector3(p0.x, ya, p0.z), n, 
		Vector2(ua, y0), Vector2(ub, y0), Vector2(ub, yb), Vector2(ua, ya), tan, layer, kind)



func level(x0: float, z0: float, x1: float, z1: float, y: float, layer: int, kind: int, looks_down: = false) -> void :
	var n: = Vector3.DOWN if looks_down else Vector3.UP
	quad(Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1), n, 
		Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1), Vector3.RIGHT, layer, kind)



func box(lo: Vector3, hi: Vector3, layer: int, kind: int, faces: = 31) -> void :
	if faces & 1:
		wall(Vector3(hi.x, 0, hi.z), Vector3(hi.x, 0, lo.z), lo.y, hi.y, Vector3.RIGHT, layer, kind)
	if faces & 2:
		wall(Vector3(lo.x, 0, lo.z), Vector3(lo.x, 0, hi.z), lo.y, hi.y, Vector3.LEFT, layer, kind)
	if faces & 4:
		wall(Vector3(lo.x, 0, hi.z), Vector3(hi.x, 0, hi.z), lo.y, hi.y, Vector3.BACK, layer, kind)
	if faces & 8:
		wall(Vector3(hi.x, 0, lo.z), Vector3(lo.x, 0, lo.z), lo.y, hi.y, Vector3.FORWARD, layer, kind)
	if faces & 16:
		level(lo.x, lo.z, hi.x, hi.z, hi.y, layer, kind)
	if faces & 32:
		level(lo.x, lo.z, hi.x, hi.z, lo.y, layer, kind, true)




func box_turned(c: Vector3, size: Vector3, basis: Basis, layer: int, kind: int, faces: = 63) -> void :
	var h: = size * 0.5
	var ax: = basis.x.normalized()
	var ay: = basis.y.normalized()
	var az: = basis.z.normalized()
	var corners: Array = []
	for i in 8:
		var sx: = 1.0 if i & 1 else -1.0
		var sy: = 1.0 if i & 2 else -1.0
		var sz: = 1.0 if i & 4 else -1.0
		corners.append(c + ax * h.x * sx + ay * h.y * sy + az * h.z * sz)

	var fs: = [[[1, 3, 7, 5], ax, 1], [[0, 4, 6, 2], - ax, 2], [[4, 5, 7, 6], az, 4], [[0, 2, 3, 1], - az, 8], 
		[[2, 6, 7, 3], ay, 16], [[0, 1, 5, 4], - ay, 32]]
	for f: Array in fs:
		if not (faces & int(f[2])):
			continue
		var ids: Array = f[0]
		var nn: Vector3 = f[1]
		var tan: = ay.cross(nn) if absf(nn.dot(ay)) < 0.9 else ax
		if tan.length() < 0.01:
			tan = ax
		tan = tan.normalized()
		var bit: = nn.cross(tan).normalized()
		var pts: Array = [corners[ids[0]], corners[ids[1]], corners[ids[2]], corners[ids[3]]]
		poly(pts, nn, tan, bit, layer, kind)




func beam(a: Vector3, b: Vector3, w: float, d: float, layer: int, kind: int, ends: = false) -> void :
	var run: = b - a
	var len: = run.length()
	if len < 0.001:
		return
	var dir: = run / len
	var side: = dir.cross(Vector3.UP)
	if side.length() < 0.01:
		side = Vector3.RIGHT
	side = side.normalized()
	var up: = side.cross(dir).normalized()
	var basis: = Basis(side, up, dir)
	box_turned((a + b) * 0.5, Vector3(w, d, len), basis, layer, kind, 63 if ends else 15)




func prism(ring: Array, y0: float, y1: float, layer: int, kind: int, top: = true) -> void :
	var m: = ring.size()
	var c: = Vector3.ZERO
	for p: Vector3 in ring:
		c += p
	c /= float(m)
	for i in m:
		var a: Vector3 = ring[i]
		var b: Vector3 = ring[(i + 1) % m]
		var mid: = (a + b) * 0.5
		var nn: = Vector3(mid.x - c.x, 0.0, mid.z - c.z).normalized()
		wall(Vector3(a.x, 0, a.z), Vector3(b.x, 0, b.z), y0, y1, nn, layer, kind)
	if top:
		var pts: Array = []
		for p: Vector3 in ring:
			pts.append(Vector3(p.x, y1, p.z))
		poly(pts, Vector3.UP, Vector3.RIGHT, Vector3.BACK, layer, kind)



func pyramid(ring: Array, y0: float, apex: Vector3, layer: int, kind: int) -> void :
	var m: = ring.size()
	for i in m:
		var a: = Vector3((ring[i] as Vector3).x, y0, (ring[i] as Vector3).z)
		var b: = Vector3((ring[(i + 1) % m] as Vector3).x, y0, (ring[(i + 1) % m] as Vector3).z)
		var nn: = (b - a).cross(apex - a).normalized()
		var mid: = (a + b) * 0.5
		if nn.dot(Vector3(mid.x - apex.x, 0.0, mid.z - apex.z)) < 0.0:
			nn = - nn
		var tan: = (b - a).normalized()
		var bit: = nn.cross(tan).normalized()
		if bit.y < 0.0:
			bit = - bit
		var la: = Vector2(0.0, 0.0)
		var lb: = Vector2((b - a).length(), 0.0)
		var lc: = Vector2((apex - a).dot(tan), (apex - a).dot(bit))
		tri(a, b, apex, nn, la, lb, lc, tan, layer, kind)



static func ring_of(c: Vector3, r: float, n: int, a0: = 0.0) -> Array:
	var out: Array = []
	for i in n:
		var a: = a0 + TAU * float(i) / float(n)
		out.append(c + Vector3(cos(a) * r, 0.0, sin(a) * r))
	return out


func is_empty() -> bool:
	for bd: Band in bands:
		if not bd.idx.is_empty():
			return false
	return true


func vertex_count() -> int:
	var n: = 0
	for bd: Band in bands:
		n += bd.v.size()
	return n



func commit(k: int) -> ArrayMesh:
	return _mesh_of(bands[k])



func commit_rubble() -> ArrayMesh:
	if shatter == null:
		return null
	shatter.finish()
	piece(0, Vector4.ZERO, ALWAYS)
	return _mesh_of(rubble)


func rubble_count() -> int:
	return rubble.v.size()


func _mesh_of(bd: Band) -> ArrayMesh:
	if bd.idx.is_empty():
		return null
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = bd.v
	arr[Mesh.ARRAY_NORMAL] = bd.n
	arr[Mesh.ARRAY_TANGENT] = bd.t
	arr[Mesh.ARRAY_TEX_UV] = bd.uv
	arr[Mesh.ARRAY_TEX_UV2] = bd.uv2
	arr[Mesh.ARRAY_COLOR] = bd.col
	arr[Mesh.ARRAY_CUSTOM0] = bd.c0
	arr[Mesh.ARRAY_CUSTOM1] = bd.c1
	arr[Mesh.ARRAY_INDEX] = bd.idx
	var m: = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, 
		(Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		| (Mesh.ARRAY_CUSTOM_R_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	return m
