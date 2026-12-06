class_name MeshKit
extends RefCounted




























var _v: Array[PackedVector3Array] = []
var _n: Array[PackedVector3Array] = []
var _i: Array[PackedInt32Array] = []
var _c: Array[PackedColorArray] = []


var _tinted: Array[bool] = []
var _mats: Array[Material] = []
var _slot: = {}


var _dark: Array[PackedInt32Array] = []


var _dark_v: Array[int] = []
var _casting: = true












func box(mat: Material, at: Vector3, size: Vector3, 
		basis: = Basis.IDENTITY, col: = Color.WHITE, faces: = 63) -> void :
	var s: = _surface(mat, col)



	var hx: = basis.x * (size.x * 0.5)
	var hy: = basis.y * (size.y * 0.5)
	var hz: = basis.z * (size.z * 0.5)
	if faces & 1:
		_face(s, at + hz, hx, hy, basis.z, col)
	if faces & 2:
		_face(s, at - hz, - hx, hy, - basis.z, col)
	if faces & 4:
		_face(s, at + hx, - hz, hy, basis.x, col)
	if faces & 8:
		_face(s, at - hx, hz, hy, - basis.x, col)
	if faces & 16:
		_face(s, at + hy, hx, - hz, basis.y, col)
	if faces & 32:
		_face(s, at - hy, hx, hz, - basis.y, col)



func _face(s: int, c: Vector3, eu: Vector3, ev: Vector3, n: Vector3, 
		col: Color) -> void :
	var vs: = _v[s]
	var base: = vs.size()
	vs.append(c - eu - ev)
	vs.append(c + eu - ev)
	vs.append(c + eu + ev)
	vs.append(c - eu + ev)
	var ns: = _n[s]
	ns.append(n)
	ns.append(n)
	ns.append(n)
	ns.append(n)
	if _tinted[s]:
		var cs: = _c[s]
		cs.append(col)
		cs.append(col)
		cs.append(col)
		cs.append(col)




	var ids: = _i[s]
	ids.append(base)
	ids.append(base + 2)
	ids.append(base + 1)
	ids.append(base)
	ids.append(base + 3)
	ids.append(base + 2)











func tri(mat: Material, a: Vector3, b: Vector3, c: Vector3, 
		normal: Vector3, col: = Color.WHITE) -> void :
	var s: = _surface(mat, col)
	var base: = _put(s, a, normal, col)
	_put(s, b, normal, col)
	_put(s, c, normal, col)
	_wind(s, base, base + 1, base + 2, a, b, c, normal)





func quad(mat: Material, a: Vector3, b: Vector3, c: Vector3, d: Vector3, 
		normal: Vector3, col: = Color.WHITE) -> void :
	var s: = _surface(mat, col)
	var vs: = _v[s]
	var base: = vs.size()
	vs.append(a)
	vs.append(b)
	vs.append(c)
	vs.append(d)
	var ns: = _n[s]
	for k in 4:
		ns.append(normal)
	if _tinted[s]:
		var cs: = _c[s]
		for k in 4:
			cs.append(col)
	var ids: = _i[s]
	ids.append(base)
	if (b - a).cross(c - a).dot(normal) > 0.0:
		ids.append(base + 2)
		ids.append(base + 1)
	else:
		ids.append(base + 1)
		ids.append(base + 2)
	ids.append(base)
	if (c - a).cross(d - a).dot(normal) > 0.0:
		ids.append(base + 3)
		ids.append(base + 2)
	else:
		ids.append(base + 2)
		ids.append(base + 3)




func poly(mat: Material, pts: PackedVector3Array, normal: Vector3, 
		col: = Color.WHITE) -> void :
	if pts.size() < 3:
		return
	var s: = _surface(mat, col)
	var base: = _v[s].size()
	for p in pts:
		_put(s, p, normal, col)
	for k in range(1, pts.size() - 1):
		_wind(s, base, base + k, base + k + 1, pts[0], pts[k], pts[k + 1], 
			normal)






func band(mat: Material, ring_a: PackedVector3Array, ring_b: PackedVector3Array, 
		normals: PackedVector3Array, col: = Color.WHITE) -> void :
	var n: = ring_a.size()
	if n < 2 or ring_b.size() != n or normals.is_empty():
		return
	var s: = _surface(mat, col)
	var vs: = _v[s]
	var ns: = _n[s]
	var ids: = _i[s]
	var tinted: = _tinted[s]
	for q in n:
		var j: = (q + 1) % n
		var nrm: Vector3 = normals[q] if normals.size() == n else normals[0]
		var a: = ring_a[q]
		var b: = ring_a[j]
		var c: = ring_b[j]
		var d: = ring_b[q]
		var base: = vs.size()
		vs.append(a)
		vs.append(b)
		vs.append(c)
		vs.append(d)
		for k in 4:
			ns.append(nrm)
		if tinted:
			for k in 4:
				_c[s].append(col)
		ids.append(base)
		if (b - a).cross(c - a).dot(nrm) > 0.0:
			ids.append(base + 2)
			ids.append(base + 1)
		else:
			ids.append(base + 1)
			ids.append(base + 2)
		ids.append(base)
		if (c - a).cross(d - a).dot(nrm) > 0.0:
			ids.append(base + 3)
			ids.append(base + 2)
		else:
			ids.append(base + 2)
			ids.append(base + 3)





func reserve(mat: Material) -> void :
	_surface(mat)





func is_empty() -> bool:
	return _mats.is_empty()


func commit() -> ArrayMesh:
	var mesh: = ArrayMesh.new()
	for s in _mats.size():
		if _v[s].is_empty():
			continue
		var arr: = []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = _v[s]
		arr[Mesh.ARRAY_NORMAL] = _n[s]
		if _tinted[s]:
			arr[Mesh.ARRAY_COLOR] = _c[s]
		arr[Mesh.ARRAY_INDEX] = _i[s]
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		mesh.surface_set_material(mesh.get_surface_count() - 1, _mats[s])
		MeshRead.keep(mesh, mesh.get_surface_count() - 1, arr)
	return mesh






func shadow_off() -> void :
	_casting = false


func shadow_on() -> void :
	_casting = true
	for s in _dark.size():
		if _dark[s].size() % 2 == 1:
			_dark[s].append(_i[s].size())









func commit_merged(skip: Array = []) -> ArrayMesh:
	shadow_on()
	var vs: = PackedVector3Array()
	var ns: = PackedVector3Array()
	var ids: = PackedInt32Array()
	for s in _mats.size():
		if _v[s].is_empty() or skip.has(_mats[s]):
			continue
		var base: = vs.size()
		var dark: = _dark[s]
		var keep_v: = _v[s].size()
		if dark.size() >= 2 and dark[dark.size() - 1] == _i[s].size():

			keep_v = _dark_v[s]
		if keep_v == _v[s].size():
			vs.append_array(_v[s])
			ns.append_array(_n[s])
		else:
			vs.append_array(_v[s].slice(0, keep_v))
			ns.append_array(_n[s].slice(0, keep_v))
		var from: = 0
		var spans: = PackedInt32Array()
		for q in range(0, dark.size(), 2):
			spans.append(from)
			spans.append(dark[q])
			from = dark[q + 1]
		spans.append(from)
		spans.append(_i[s].size())
		for q in range(0, spans.size(), 2):
			if spans[q + 1] <= spans[q]:
				continue
			var part: = _i[s].slice(spans[q], spans[q + 1])
			if base == 0:
				ids.append_array(part)
			else:
				for k in part:
					ids.append(k + base)
	var mesh: = ArrayMesh.new()
	if vs.is_empty():
		return mesh
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = vs
	arr[Mesh.ARRAY_NORMAL] = ns
	arr[Mesh.ARRAY_INDEX] = ids
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	MeshRead.keep(mesh, 0, arr)
	return mesh


func _surface(mat: Material, col: = Color.WHITE) -> int:
	var key: = mat.get_instance_id() if mat != null else 0
	var s: int
	if _slot.has(key):
		s = _slot[key]
	else:
		s = _mats.size()
		_slot[key] = s
		_mats.append(mat)
		_v.append(PackedVector3Array())
		_n.append(PackedVector3Array())
		_i.append(PackedInt32Array())
		_c.append(PackedColorArray())
		_tinted.append(false)
		_dark.append(PackedInt32Array())
		_dark_v.append(0)
	if not _casting and _dark[s].size() % 2 == 0:
		_dark[s].append(_i[s].size())
		_dark_v[s] = _v[s].size()
	if not _tinted[s] and col != Color.WHITE:
		_tinted[s] = true
		var fill: = PackedColorArray()
		fill.resize(_v[s].size())
		fill.fill(Color.WHITE)
		_c[s] = fill
	return s


func _put(s: int, p: Vector3, normal: Vector3, col: Color) -> int:
	var at: = _v[s].size()
	_v[s].append(p)
	_n[s].append(normal)
	if _tinted[s]:
		_c[s].append(col)
	return at




func _wind(s: int, ia: int, ib: int, ic: int, a: Vector3, b: Vector3, 
		c: Vector3, normal: Vector3) -> void :
	_i[s].append(ia)
	if (b - a).cross(c - a).dot(normal) > 0.0:
		_i[s].append(ic)
		_i[s].append(ib)
	else:
		_i[s].append(ib)
		_i[s].append(ic)



const FACES: = [
	[Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0)], 
	[Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)], 
	[Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)], 
	[Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)], 
	[Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1)], 
	[Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)], 
]
