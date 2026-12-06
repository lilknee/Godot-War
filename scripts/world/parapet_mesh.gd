class_name ParapetMesh
extends RefCounted


















const SHOULDER_M: = 0.08
const INSET_M: = 0.085
const NOMINAL: = Vector2(0.544, 1.2)

const COLUMNS: = 16

static var off: = UserArgs.args.has("--oldparapetshape")
static var _mesh: ArrayMesh = null



static func unit() -> ArrayMesh:
	if off:
		return null
	if _mesh == null:
		_mesh = _build()
	return _mesh



static func _profile() -> Array:
	var dz: = INSET_M / NOMINAL.x
	var dy: = SHOULDER_M / NOMINAL.y
	var out: Array = [[-0.5, -0.5, -1.0, 0.0, 1.0, 0.0]]

	for k in 3:
		var a: = float(k) * PI * 0.25
		var nz: = - dy * cos(a)
		var ny: = dz * sin(a)
		var nl: = sqrt(nz * nz + ny * ny)
		out.append([-0.5 + dz * (1.0 - cos(a)), 0.5 - dy * (1.0 - sin(a)), nz / nl, ny / nl, 0.0, [0.0, 0.05, 0.25][k]])
	for k in 3:
		var a: = float(2 - k) * PI * 0.25
		var nz: = dy * cos(a)
		var ny: = dz * sin(a)
		var nl: = sqrt(nz * nz + ny * ny)
		out.append([0.5 - dz * (1.0 - cos(a)), 0.5 - dy * (1.0 - sin(a)), nz / nl, ny / nl, 0.0, [0.75, 0.95, 1.0][k]])
	out.append([0.5, -0.5, 1.0, 0.0, 1.0, 1.0])
	return out


static func _build() -> ArrayMesh:
	var prof: = _profile()
	var np: = prof.size()
	var verts: = PackedVector3Array()
	var norms: = PackedVector3Array()
	var cols: = PackedColorArray()
	var idx: = PackedInt32Array()


	for c in COLUMNS + 1:
		var x: = -0.5 + float(c) / float(COLUMNS)
		for p: Array in prof:
			verts.append(Vector3(x, p[1], p[0]))
			norms.append(Vector3(0.0, p[3], p[2]))
			cols.append(Color(p[4], p[5], 0.0, 1.0))
	for c in COLUMNS:
		for i in np - 1:
			var a: = c * np + i
			var b: = (c + 1) * np + i
			_quad(idx, verts, a, b, b + 1, a + 1, (norms[a] + norms[a + 1]).normalized())



	var foot: = verts.size()
	for c in COLUMNS + 1:
		var x: = -0.5 + float(c) / float(COLUMNS)
		for z in [-0.5, 0.5]:
			verts.append(Vector3(x, -0.5, z))
			norms.append(Vector3.DOWN)
			cols.append(Color.WHITE)
	for c in COLUMNS:
		var a: = foot + c * 2
		_quad(idx, verts, a, a + 2, a + 3, a + 1, Vector3.DOWN)

	for e in 2:
		var x: = -0.5 if e == 0 else 0.5
		var nx: = Vector3(-1.0 if e == 0 else 1.0, 0.0, 0.0)
		var base: = verts.size()
		for p: Array in prof:
			verts.append(Vector3(x, p[1], p[0]))
			norms.append(nx)
			cols.append(Color(p[4], p[5], 0.0, 1.0))
		var mid: = verts.size()
		verts.append(Vector3(x, 0.0, 0.0))
		norms.append(nx)
		cols.append(Color(1.0, 0.5, 0.0, 1.0))
		for i in np - 1:
			_tri(idx, verts, mid, base + i, base + i + 1, nx)
		_tri(idx, verts, mid, base + np - 1, base, nx)
	var arrays: = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = idx
	var m: = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

	m.custom_aabb = AABB(Vector3(-0.51, -0.51, -0.51), Vector3(1.02, 1.02, 1.02))
	return m




static func _quad(idx: PackedInt32Array, v: PackedVector3Array, a: int, b: int, c: int, d: int, outward: Vector3) -> void :
	_tri(idx, v, a, b, c, outward)
	_tri(idx, v, a, c, d, outward)


static func _tri(idx: PackedInt32Array, v: PackedVector3Array, a: int, b: int, c: int, outward: Vector3) -> void :
	if (v[b] - v[a]).cross(v[c] - v[a]).dot(outward) > 0.0:
		idx.append_array([a, c, b])
	else:
		idx.append_array([a, b, c])
