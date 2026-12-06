class_name BoxBatch
extends RefCounted


























































class Bucket extends RefCounted:
	var verts: = PackedVector3Array()
	var norms: = PackedVector3Array()
	var uvs: = PackedVector2Array()
	var idx: = PackedInt32Array()
	var mat: Material = null
	var shadow: = true

var _buckets: = {}








func add(at: Vector3, size: Vector3, mat: Material, basis: = Basis.IDENTITY, 
		shadow: = true, chamfer: = 0.0) -> void :
	if mat == null:
		return
	var key: = "%d|%d" % [mat.get_instance_id(), 1 if shadow else 0]
	var b: Bucket = _buckets.get(key)
	if b == null:
		b = Bucket.new()
		b.mat = mat
		b.shadow = shadow
		_buckets[key] = b




	var c: float = minf(chamfer, size[size.min_axis_index()] * 0.42)
	if c > 0.002:
		_emit_chamfered(b, Transform3D(basis, at), size, c)
	else:
		_emit(b, Transform3D(basis, at), size)























const FACES: = [
	[Vector3(-1, -1, 1), Vector3(1, -1, 1), Vector3(1, 1, 1), Vector3(-1, 1, 1), 
		Vector3(0, 0, 1)], 
	[Vector3(1, -1, -1), Vector3(-1, -1, -1), Vector3(-1, 1, -1), Vector3(1, 1, -1), 
		Vector3(0, 0, -1)], 
	[Vector3(1, -1, 1), Vector3(1, -1, -1), Vector3(1, 1, -1), Vector3(1, 1, 1), 
		Vector3(1, 0, 0)], 
	[Vector3(-1, -1, -1), Vector3(-1, -1, 1), Vector3(-1, 1, 1), Vector3(-1, 1, -1), 
		Vector3(-1, 0, 0)], 
	[Vector3(-1, 1, 1), Vector3(1, 1, 1), Vector3(1, 1, -1), Vector3(-1, 1, -1), 
		Vector3(0, 1, 0)], 
	[Vector3(-1, -1, -1), Vector3(1, -1, -1), Vector3(1, -1, 1), Vector3(-1, -1, 1), 
		Vector3(0, -1, 0)], 
]

const WIND: = [0, 2, 1, 0, 3, 2]


func _emit(b: Bucket, xf: Transform3D, size: Vector3) -> void :
	var h: = size * 0.5

	var uv_span: = [
		Vector2(size.x, size.y), Vector2(size.x, size.y), 
		Vector2(size.z, size.y), Vector2(size.z, size.y), 
		Vector2(size.x, size.z), Vector2(size.x, size.z), 
	]
	for f in 6:
		var face: Array = FACES[f]
		var base: = b.verts.size()
		var n: Vector3 = (xf.basis * (face[4] as Vector3)).normalized()
		var uv: Vector2 = uv_span[f]
		for k in 4:
			var c: Vector3 = face[k]
			b.verts.append(xf * Vector3(c.x * h.x, c.y * h.y, c.z * h.z))
			b.norms.append(n)
		b.uvs.append(Vector2(0.0, 0.0))
		b.uvs.append(Vector2(uv.x, 0.0))
		b.uvs.append(Vector2(uv.x, uv.y))
		b.uvs.append(Vector2(0.0, uv.y))
		for w in WIND:
			b.idx.append(base + w)




































func _emit_chamfered(b: Bucket, xf: Transform3D, size: Vector3, 
		c: float) -> void :
	var h: = size * 0.5


	var i: = Vector3(h.x - c, h.y - c, h.z - c)


	for ax in 3:
		for sg in [-1.0, 1.0]:
			var n: = Vector3.ZERO
			n[ax] = sg
			var u: = (ax + 1) % 3
			var v: = (ax + 2) % 3
			var quad: Array[Vector3] = []
			for corner in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), 
					Vector2(-1, 1)]:
				var p: = Vector3.ZERO
				p[ax] = h[ax] * sg
				p[u] = i[u] * corner.x
				p[v] = i[v] * corner.y
				quad.append(p)
			_poly(b, xf, quad, n, Vector2(size[u], size[v]))





	for ax in 3:
		var u: = (ax + 1) % 3
		for sa in [-1.0, 1.0]:
			for sb in [-1.0, 1.0]:
				var v: = (ax + 2) % 3
				var n: = Vector3.ZERO
				n[ax] = sa
				n[u] = sb
				var quad: Array[Vector3] = []
				for sc in [-1.0, 1.0]:
					var p1: = Vector3.ZERO
					p1[ax] = h[ax] * sa
					p1[u] = i[u] * sb
					p1[v] = i[v] * sc
					quad.append(p1)
				for sc2 in [1.0, -1.0]:
					var p2: = Vector3.ZERO
					p2[ax] = i[ax] * sa
					p2[u] = h[u] * sb
					p2[v] = i[v] * sc2
					quad.append(p2)
				_poly(b, xf, quad, n.normalized(), Vector2(c, size[v]))


	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				var n: = Vector3(sx, sy, sz).normalized()
				var tri: Array[Vector3] = [
					Vector3(h.x * sx, i.y * sy, i.z * sz), 
					Vector3(i.x * sx, h.y * sy, i.z * sz), 
					Vector3(i.x * sx, i.y * sy, h.z * sz)]
				_poly(b, xf, tri, n, Vector2(c, c))








func _poly(b: Bucket, xf: Transform3D, pts: Array[Vector3], n: Vector3, 
		uv: Vector2) -> void :
	var wn: = (pts[1] - pts[0]).cross(pts[2] - pts[0])
	var order: Array[Vector3] = pts
	if wn.dot(n) > 0.0:
		order = pts.duplicate()
		order.reverse()
	var base: = b.verts.size()
	var wn3: Vector3 = (xf.basis * n).normalized()
	for k in order.size():
		b.verts.append(xf * order[k])
		b.norms.append(wn3)


		b.uvs.append(Vector2(uv.x * float(k % 2), uv.y * float(k / 2)))
	for k in range(1, order.size() - 1):
		b.idx.append(base)
		b.idx.append(base + k)
		b.idx.append(base + k + 1)







func flush(under: Node3D) -> int:
	var made: = 0
	for key in _buckets:
		var b: Bucket = _buckets[key]
		if b.idx.is_empty():
			continue
		var arrays: = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = b.verts
		arrays[Mesh.ARRAY_NORMAL] = b.norms
		arrays[Mesh.ARRAY_TEX_UV] = b.uvs
		arrays[Mesh.ARRAY_INDEX] = b.idx
		var mesh: = ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)









		if _wants_tangents(b.mat):
			var st: = SurfaceTool.new()
			st.create_from(mesh, 0)
			st.generate_tangents()
			mesh = st.commit()
		var mi: = MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = b.mat
		if not b.shadow:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		under.add_child(mi)
		made += 1
	_buckets.clear()
	return made



static func _wants_tangents(mat: Material) -> bool:










	if mat.get_meta("no_tangents", false):
		return false
	if mat is BaseMaterial3D:
		var bm: = mat as BaseMaterial3D
		return bm.normal_enabled or bm.heightmap_enabled\
		or bm.get_texture(BaseMaterial3D.TEXTURE_NORMAL) != null

	return true
