class_name WayField
extends RefCounted


































const PX_PER_M: = 2.0
const MAX_PX: = 512










const EDGE_KEEP: = 3.0

var texture: ImageTexture = null
var half: = 84.0



var segs: Array = []





const INDEX_M: = 8.0
var _cells: = {}
var _filed: = 0
















var keep: Array[Rect2] = []

var _px: = 256
var _img: Image = null
var _dirty: = false



var _mats: Array[ShaderMaterial] = []
var _live: = false


func setup(map_half: float) -> void :
	half = maxf(map_half, 1.0)
	_px = clampi(int(half * 2.0 * PX_PER_M), 128, MAX_PX)
	_img = Image.create(_px, _px, false, Image.FORMAT_R8)
	_img.fill(Color(0.0, 0.0, 0.0, 1.0))
	texture = ImageTexture.create_from_image(_img)
	segs.clear()
	_cells.clear()
	_filed = 0
	_live = false
	_dirty = false




func bind(mat: ShaderMaterial, cuts: = true) -> void :
	if mat == null or texture == null:
		return
	mat.set_shader_parameter("way_map", texture)
	mat.set_shader_parameter("way_half", half)
	mat.set_shader_parameter("way_cut", 1.0 if cuts else 0.0)
	mat.set_shader_parameter("way_active", 1.0 if _live else 0.0)
	_mats.append(mat)








func bind_inert(mat: ShaderMaterial) -> void :
	if mat == null or texture == null:
		return
	mat.set_shader_parameter("way_map", texture)
	mat.set_shader_parameter("way_half", half)
	mat.set_shader_parameter("way_cut", 0.0)
	mat.set_shader_parameter("way_active", 0.0)
















func add(pts: PackedVector2Array, w: float, skip: Array = [], stamp: = true) -> Rect2:
	var touched: = Rect2()
	var first: = true
	if pts.size() < 2 or _img == null:
		return touched
	var lim: = half - EDGE_KEEP
	for i in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		if a.distance_squared_to(b) < 0.01:
			continue
		segs.append({"a": a, "b": b, "w": w})
		if not stamp:
			continue
		var r: = _stamp(a, b, w, skip, lim)
		if r.size == Vector2.ZERO:
			continue
		touched = r if first else touched.merge(r)
		first = false
	_dirty = true
	return touched





func stamp_segs(from: int, to: int, skip: Array = []) -> Rect2:
	var touched: = Rect2()
	var first: = true
	if _img == null:
		return touched
	var lim: = half - EDGE_KEEP
	for i in range(from, mini(to, segs.size())):
		var sg: Dictionary = segs[i]
		var r: = _stamp(sg.a, sg.b, float(sg.w), skip, lim)
		if r.size == Vector2.ZERO:
			continue
		touched = r if first else touched.merge(r)
		first = false
	_dirty = true
	return touched

















func cut(foot: Rect2) -> void :
	if _img == null:
		return
	var m_per_px: = (half * 2.0) / float(_px)
	var inv: = 1.0 / m_per_px
	var lim: = half - EDGE_KEEP
	var ix0: = clampi(int(floor((foot.position.x + half) * inv)), 0, _px - 1)
	var ix1: = clampi(int(ceil((foot.end.x + half) * inv)), 0, _px - 1)
	var iz0: = clampi(int(floor((foot.position.y + half) * inv)), 0, _px - 1)
	var iz1: = clampi(int(ceil((foot.end.y + half) * inv)), 0, _px - 1)
	for iz in range(iz0, iz1 + 1):
		var wz: = - half + (iz + 0.5) * m_per_px
		if absf(wz) > lim:
			continue
		for ix in range(ix0, ix1 + 1):
			var wx: = - half + (ix + 0.5) * m_per_px
			if absf(wx) > lim:
				continue
			if kept(Vector2(wx, wz)):
				continue
			_img.set_pixel(ix, iz, Color(1.0, 0.0, 0.0, 1.0))
	_dirty = true








func _stamp(a: Vector2, b: Vector2, w: float, skip: Array, lim: float) -> Rect2:
	var m_per_px: = (half * 2.0) / float(_px)
	var inv: = 1.0 / m_per_px
	var reach: = w * 0.5
	var lo: = Vector2(minf(a.x, b.x), minf(a.y, b.y)) - Vector2(reach, reach)
	var hi: = Vector2(maxf(a.x, b.x), maxf(a.y, b.y)) + Vector2(reach, reach)

	var ix0: = clampi(int(floor((lo.x + half) * inv)), 0, _px - 1)
	var ix1: = clampi(int(ceil((hi.x + half) * inv)), 0, _px - 1)
	var iz0: = clampi(int(floor((lo.y + half) * inv)), 0, _px - 1)
	var iz1: = clampi(int(ceil((hi.y + half) * inv)), 0, _px - 1)

	var ab: = b - a
	var l2: = maxf(ab.length_squared(), 1e-06)
	var wrote: = false
	var min_p: = Vector2.ZERO
	var max_p: = Vector2.ZERO

	for iz in range(iz0, iz1 + 1):
		var wz: = - half + (iz + 0.5) * m_per_px
		for ix in range(ix0, ix1 + 1):
			var wx: = - half + (ix + 0.5) * m_per_px
			if absf(wx) > lim or absf(wz) > lim:
				continue
			var p: = Vector2(wx, wz)
			var t: = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
			if p.distance_to(a + ab * t) > reach:
				continue
			if excluded(p, skip):
				continue
			if kept(p):
				continue
			_img.set_pixel(ix, iz, Color(1.0, 0.0, 0.0, 1.0))
			if not wrote:
				min_p = p
				max_p = p
				wrote = true
			else:
				min_p = Vector2(minf(min_p.x, p.x), minf(min_p.y, p.y))
				max_p = Vector2(maxf(max_p.x, p.x), maxf(max_p.y, p.y))
	if not wrote:
		return Rect2()
	return Rect2(min_p - Vector2(m_per_px, m_per_px), 
		max_p - min_p + Vector2(m_per_px, m_per_px) * 2.0)













func masked(p: Vector2) -> bool:
	if _img == null:
		return false
	var m_per_px: = (half * 2.0) / float(_px)
	var ix: = int(floor((p.x + half) / m_per_px))
	var iz: = int(floor((p.y + half) / m_per_px))
	if ix < 0 or iz < 0 or ix >= _px or iz >= _px:
		return false
	return _img.get_pixel(ix, iz).r > 0.5



func kept(p: Vector2) -> bool:
	for r in keep:
		if r.has_point(p):
			return true
	return false


static func excluded(p: Vector2, skip: Array) -> bool:
	for s in skip:
		if p.distance_to(s.at as Vector2) < float(s.r):
			return true
	return false




func flush() -> void :
	if not _dirty or texture == null:
		return
	_dirty = false
	texture.update(_img)
	if _live:
		return
	_live = true
	for m in _mats:
		m.set_shader_parameter("way_active", 1.0)



















func covers(p: Vector2, pad: = 0.0) -> bool:
	if _filed != segs.size():
		_file_segs()
	var reach: = maxf(pad, 0.0)
	var c0: = int(floor((p.x - reach) / INDEX_M))
	var c1: = int(floor((p.x + reach) / INDEX_M))
	var d0: = int(floor((p.y - reach) / INDEX_M))
	var d1: = int(floor((p.y + reach) / INDEX_M))
	for cx in range(c0, c1 + 1):
		for cz in range(d0, d1 + 1):
			var bucket: PackedInt32Array = _cells.get(Vector2i(cx, cz), 
				PackedInt32Array())
			for i in bucket:
				var s: Dictionary = segs[i]
				var a: Vector2 = s.a
				var ab: Vector2 = (s.b as Vector2) - a
				var l2: = maxf(ab.length_squared(), 1e-06)
				var t: = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
				if p.distance_to(a + ab * t) < float(s.w) * 0.5 + pad:
					return true
	return false




func _file_segs() -> void :
	if _filed > segs.size():
		_cells.clear()
		_filed = 0
	for i in range(_filed, segs.size()):
		var s: Dictionary = segs[i]
		var a: Vector2 = s.a
		var b: Vector2 = s.b
		var r: = float(s.w) * 0.5
		var c0: = int(floor((minf(a.x, b.x) - r) / INDEX_M))
		var c1: = int(floor((maxf(a.x, b.x) + r) / INDEX_M))
		var d0: = int(floor((minf(a.y, b.y) - r) / INDEX_M))
		var d1: = int(floor((maxf(a.y, b.y) + r) / INDEX_M))
		for cx in range(c0, c1 + 1):
			for cz in range(d0, d1 + 1):
				var k: = Vector2i(cx, cz)
				var bucket: PackedInt32Array = _cells.get(k, PackedInt32Array())
				bucket.append(i)
				_cells[k] = bucket
	_filed = segs.size()





static func covers_among(p: Vector2, among: Array, pad: = 0.0) -> bool:
	for s in among:
		var a: Vector2 = s.a
		var ab: Vector2 = (s.b as Vector2) - a
		var l2: = maxf(ab.length_squared(), 1e-06)
		var t: = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
		if p.distance_to(a + ab * t) < float(s.w) * 0.5 + pad:
			return true
	return false




func live() -> bool:
	return _live or not segs.is_empty()
