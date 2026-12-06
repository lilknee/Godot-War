class_name IndMesh
extends RefCounted

















enum Kind{WALL, INNER, ROOF, STEEL, GLASS, FLOOR, APRON, RUBBLE, PAINT, RED, WHITE, TRACK, FENCE, CHAR, MODEL, MODEL_FLAT, FRAME}
const ALWAYS: = 0.0
const WHOLE: = 0.5
const BROKEN: = 1.0

var verts: = PackedVector3Array()
var normals: = PackedVector3Array()
var tangents: = PackedFloat32Array()
var uvs: = PackedVector2Array()
var uv2s: = PackedVector2Array()
var colors: = PackedColorArray()
var index: = PackedInt32Array()

var xf: = Transform3D.IDENTITY
var _turned: = false

var shelter: = false
const SHELTERED: = 32

var dry: = false
var _frames: Array = []




static var only: = 1 if UserArgs.args.has("--indfaces=whole") else (2 if UserArgs.args.has("--indfaces=down") else 0)


func _left_out(mode: float) -> bool:
	return (only == 1 and mode > 0.75) or (only == 2 and mode > 0.25 and mode < 0.75)



func set_xf(t: Transform3D) -> void :
	xf = t
	_turned = true


func reset_xf() -> void :
	xf = Transform3D.IDENTITY
	_turned = false



func push(local: Transform3D) -> void :
	_frames.append([xf, _turned])
	xf = xf * local
	_turned = true


func pop() -> void :
	if _frames.is_empty():
		return
	var f: Array = _frames.pop_back()
	xf = f[0]
	_turned = f[1]






func model(arrays: Array, layer: int, kind: int, pid: = 0, mode: = ALWAYS, shade: = 1.0, inside: = 0.0) -> void :
	if dry or arrays.is_empty() or (only != 0 and _left_out(mode)):
		return
	if inside > 0.0:


		_model(arrays, layer, kind, pid, mode, shade * inside, true)
	_model(arrays, layer, kind, pid, mode, shade, false)


func _model(arrays: Array, layer: int, kind: int, pid: int, mode: float, shade: float, turned_in: bool) -> void :
	var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var nn: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var t: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var n: = v.size()
	if n == 0:
		return
	if shelter:
		kind += SHELTERED
	var i0: = verts.size()
	var col: = Color(float(pid & 255) / 255.0, float((pid >> 8) & 255) / 255.0, mode, shade)
	var lk: = Vector2(float(layer), float(kind))

	var nb: = xf.basis.inverse().transposed() if _turned else Basis.IDENTITY
	verts.resize(i0 + n)
	normals.resize(i0 + n)
	uvs.resize(i0 + n)
	uv2s.resize(i0 + n)
	colors.resize(i0 + n)
	tangents.resize((i0 + n) * 4)
	for i in n:
		var j: = i0 + i
		if _turned:
			verts[j] = xf * v[i]
			normals[j] = (nb * nn[i]).normalized()
		else:
			verts[j] = v[i]
			normals[j] = nn[i]
		if turned_in:
			normals[j] = - normals[j]
		uvs[j] = t[i]
		uv2s[j] = lk
		colors[j] = col
		tangents[j * 4] = 1.0
		tangents[j * 4 + 1] = 0.0
		tangents[j * 4 + 2] = 0.0
		tangents[j * 4 + 3] = 1.0
	var mirrored: = (_turned and xf.basis.determinant() < 0.0) != turned_in
	var ix: Variant = arrays[Mesh.ARRAY_INDEX]
	if ix is PackedInt32Array and not (ix as PackedInt32Array).is_empty():
		var src: PackedInt32Array = ix
		var k0: = index.size()
		index.resize(k0 + src.size())
		for k in range(0, src.size() - 2, 3):
			index[k0 + k] = i0 + src[k]
			index[k0 + k + 1] = i0 + (src[k + 2] if mirrored else src[k + 1])
			index[k0 + k + 2] = i0 + (src[k + 1] if mirrored else src[k + 2])
	else:
		var k0: = index.size()
		index.resize(k0 + n)
		for k in range(0, n - 2, 3):
			index[k0 + k] = i0 + k
			index[k0 + k + 1] = i0 + (k + 2 if mirrored else k + 1)
			index[k0 + k + 2] = i0 + (k + 1 if mirrored else k + 2)


func is_empty() -> bool:
	return index.is_empty()


func vertex_count() -> int:
	return verts.size()




func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, tan: Vector3, up: Vector3, layer: int, kind: int, 
		ta: Vector2, tb: Vector2, tc: Vector2, td: Vector2, pid: = 0, mode: = ALWAYS, shade: = 1.0) -> void :
	if only != 0 and _left_out(mode):
		return
	if _turned:
		a = xf * a
		b = xf * b
		c = xf * c
		d = xf * d
		n = (xf.basis * n).normalized()
		tan = (xf.basis * tan).normalized()
		up = (xf.basis * up).normalized()
	if shelter:
		kind += SHELTERED
	var i0: = verts.size()
	verts.append(a)
	verts.append(b)
	verts.append(c)
	verts.append(d)
	var w: = 1.0 if n.cross(tan).dot(up) >= 0.0 else -1.0
	var col: = Color(float(pid & 255) / 255.0, float((pid >> 8) & 255) / 255.0, mode, shade)
	for _k in 4:
		normals.append(n)
		tangents.append(tan.x)
		tangents.append(tan.y)
		tangents.append(tan.z)
		tangents.append(w)
		uv2s.append(Vector2(float(layer), float(kind)))
		colors.append(col)
	uvs.append(ta)
	uvs.append(tb)
	uvs.append(tc)
	uvs.append(td)



	var k1: = (c - a).cross(b - a)
	var k2: = (d - a).cross(c - a)
	if (k1 if k1.length_squared() >= k2.length_squared() else k2).dot(n) >= 0.0:
		index.append_array(PackedInt32Array([i0, i0 + 1, i0 + 2, i0, i0 + 2, i0 + 3]))
	else:
		index.append_array(PackedInt32Array([i0, i0 + 2, i0 + 1, i0, i0 + 3, i0 + 2]))



func tri(a: Vector3, b: Vector3, c: Vector3, n: Vector3, tan: Vector3, up: Vector3, layer: int, kind: int, 
		ta: Vector2, tb: Vector2, tc: Vector2, pid: = 0, mode: = ALWAYS, shade: = 1.0) -> void :
	if only != 0 and _left_out(mode):
		return
	if _turned:
		a = xf * a
		b = xf * b
		c = xf * c
		n = (xf.basis * n).normalized()
		tan = (xf.basis * tan).normalized()
		up = (xf.basis * up).normalized()
	if shelter:
		kind += SHELTERED
	var i0: = verts.size()
	verts.append(a)
	verts.append(b)
	verts.append(c)
	var w: = 1.0 if n.cross(tan).dot(up) >= 0.0 else -1.0
	var col: = Color(float(pid & 255) / 255.0, float((pid >> 8) & 255) / 255.0, mode, shade)
	for _k in 3:
		normals.append(n)
		tangents.append(tan.x)
		tangents.append(tan.y)
		tangents.append(tan.z)
		tangents.append(w)
		uv2s.append(Vector2(float(layer), float(kind)))
		colors.append(col)
	uvs.append(ta)
	uvs.append(tb)
	uvs.append(tc)
	if (c - a).cross(b - a).dot(n) >= 0.0:
		index.append_array(PackedInt32Array([i0, i0 + 1, i0 + 2]))
	else:
		index.append_array(PackedInt32Array([i0, i0 + 2, i0 + 1]))





func wall(p0: Vector3, p1: Vector3, h: float, n: Vector3, layer: int, kind: int, size: Vector2, run0: float, 
		pid: = 0, mode: = ALWAYS, shade: = 1.0) -> void :
	var run: = p1 - p0
	var len: = run.length()
	if len < 0.001 or h < 0.001:
		return
	var tan: = run / len
	var u0: = run0 / size.x
	var u1: = (run0 + len) / size.x

	var v0: = 1.0 - p0.y / size.y
	var v1: = 1.0 - (p0.y + h) / size.y
	var up: = Vector3.UP
	quad(p0, p1, p1 + up * h, p0 + up * h, n, tan, up, layer, kind, 
		Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1), pid, mode, shade)



func picture(p0: Vector3, p1: Vector3, h: float, n: Vector3, layer: int, kind: int, pid: = 0, mode: = ALWAYS, 
		shade: = 1.0, flip: = false) -> void :
	var run: = p1 - p0
	var len: = run.length()
	if len < 0.001 or h < 0.001:
		return
	var tan: = run / len
	var up: = Vector3.UP
	var ua: = 1.0 if flip else 0.0
	var ub: = 0.0 if flip else 1.0
	quad(p0, p1, p1 + up * h, p0 + up * h, n, tan * (-1.0 if flip else 1.0), up, layer, kind, 
		Vector2(ua, 0.999), Vector2(ub, 0.999), Vector2(ub, 0.001), Vector2(ua, 0.001), pid, mode, shade)




func level(lo: Vector2, hi: Vector2, y: float, layer: int, kind: int, size: Vector2, origin: = Vector2.ZERO, 
		pid: = 0, mode: = ALWAYS, shade: = 1.0, down: = false) -> void :
	if hi.x - lo.x < 0.001 or hi.y - lo.y < 0.001:
		return
	var a: = Vector3(lo.x, y, lo.y)
	var b: = Vector3(hi.x, y, lo.y)
	var c: = Vector3(hi.x, y, hi.y)
	var d: = Vector3(lo.x, y, hi.y)
	var ta: = (lo + origin) / size
	var tc: = (hi + origin) / size
	quad(a, b, c, d, Vector3.DOWN if down else Vector3.UP, Vector3.RIGHT, Vector3.FORWARD, layer, kind, 
		ta, Vector2(tc.x, ta.y), tc, Vector2(ta.x, tc.y), pid, mode, shade)




func slope(a: Vector3, b: Vector3, c: Vector3, d: Vector3, layer: int, kind: int, size: Vector2, run0: float, 
		pid: = 0, mode: = ALWAYS, shade: = 1.0) -> void :
	var along: = b - a
	var rise: = d - a
	if along.length() < 0.001 or rise.length() < 0.001:
		return
	var n: = along.cross(rise).normalized()
	if n.y < 0.0:
		n = - n
	var tan: = along.normalized()
	var up: = rise.normalized()
	var u0: = run0 / size.x
	var u1: = (run0 + along.length()) / size.x

	var v1: = 1.0 - rise.length() / size.y
	quad(a, b, c, d, n, tan, up, layer, kind, Vector2(u0, 1.0), Vector2(u1, 1.0), Vector2(u1, v1), Vector2(u0, v1), 
		pid, mode, shade)




func box(lo: Vector3, hi: Vector3, layer: int, kind: int, size: Vector2, faces: = 31, pid: = 0, mode: = ALWAYS, 
		shade: = 1.0) -> void :
	var h: = hi.y - lo.y
	if faces & 1:
		wall(Vector3(hi.x, lo.y, hi.z), Vector3(hi.x, lo.y, lo.z), h, Vector3.RIGHT, layer, kind, size, lo.z, pid, mode, shade)
	if faces & 2:
		wall(Vector3(lo.x, lo.y, lo.z), Vector3(lo.x, lo.y, hi.z), h, Vector3.LEFT, layer, kind, size, lo.z, pid, mode, shade * 0.94)
	if faces & 4:
		wall(Vector3(lo.x, lo.y, hi.z), Vector3(hi.x, lo.y, hi.z), h, Vector3.BACK, layer, kind, size, lo.x, pid, mode, shade * 0.97)
	if faces & 8:
		wall(Vector3(hi.x, lo.y, lo.z), Vector3(lo.x, lo.y, lo.z), h, Vector3.FORWARD, layer, kind, size, lo.x, pid, mode, shade * 0.91)
	if faces & 16:
		level(Vector2(lo.x, lo.z), Vector2(hi.x, hi.z), hi.y, layer, kind, size, Vector2.ZERO, pid, mode, shade)
	if faces & 32:
		level(Vector2(lo.x, lo.z), Vector2(hi.x, hi.z), lo.y, layer, kind, size, Vector2.ZERO, pid, mode, shade * 0.8, true)




func beam(a: Vector3, b: Vector3, w: float, d: float, layer: int, kind: int, size: Vector2, pid: = 0, mode: = ALWAYS, 
		shade: = 1.0) -> void :
	var run: = b - a
	var len: = run.length()
	if len < 0.001:
		return
	var t: = run / len

	var side: = t.cross(Vector3.UP)
	if side.length() < 0.01:
		side = Vector3.RIGHT
	side = side.normalized()
	var upv: = side.cross(t).normalized()
	var hs: = side * (w * 0.5)
	var hu: = upv * (d * 0.5)
	var u1: = len / size.x
	var vw: = w / size.y
	var vd: = d / size.y
	quad(a - hs + hu, b - hs + hu, b + hs + hu, a + hs + hu, upv, t, side, layer, kind, 
		Vector2(0.0, 0.0), Vector2(u1, 0.0), Vector2(u1, vw), Vector2(0.0, vw), pid, mode, shade)
	quad(a - hs - hu, b - hs - hu, b + hs - hu, a + hs - hu, - upv, t, side, layer, kind, 
		Vector2(0.0, 0.0), Vector2(u1, 0.0), Vector2(u1, vw), Vector2(0.0, vw), pid, mode, shade * 0.7)
	quad(a + hs - hu, b + hs - hu, b + hs + hu, a + hs + hu, side, t, upv, layer, kind, 
		Vector2(0.0, 0.0), Vector2(u1, 0.0), Vector2(u1, vd), Vector2(0.0, vd), pid, mode, shade * 0.9)
	quad(a - hs - hu, b - hs - hu, b - hs + hu, a - hs + hu, - side, t, upv, layer, kind, 
		Vector2(0.0, 0.0), Vector2(u1, 0.0), Vector2(u1, vd), Vector2(0.0, vd), pid, mode, shade * 0.85)





func shell(c: Vector3, r0: float, r1: float, h: float, seg: int, layer: int, kind: int, size: Vector2, pid: = 0, 
		mode: = ALWAYS, shade: = 1.0) -> void :
	var round_m: = TAU * maxf(r0, r1)
	var wraps: = maxf(1.0, roundf(round_m / size.x))
	var slant: = Vector2(h, r0 - r1).normalized()
	for k in seg:
		var a0: = TAU * float(k) / float(seg)
		var a1: = TAU * float(k + 1) / float(seg)
		var d0: = Vector3(cos(a0), 0.0, sin(a0))
		var d1: = Vector3(cos(a1), 0.0, sin(a1))
		var dm: = Vector3(cos((a0 + a1) * 0.5), 0.0, sin((a0 + a1) * 0.5))
		var n: = (dm * slant.x + Vector3.UP * slant.y).normalized()
		var p0: = c + d0 * r0
		var p1: = c + d1 * r0
		var q1: = c + d1 * r1 + Vector3.UP * h
		var q0: = c + d0 * r1 + Vector3.UP * h
		var u0: = wraps * float(k) / float(seg)
		var u1: = wraps * float(k + 1) / float(seg)
		var v0: = 1.0 - c.y / size.y
		var v1: = 1.0 - (c.y + h) / size.y
		quad(p0, p1, q1, q0, n, (p1 - p0).normalized(), Vector3.UP, layer, kind, 
			Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(u0, v1), pid, mode, 
			shade * (0.93 + 0.07 * float(k % 2)))




func ring(c: Vector3, r0: float, y0: float, r1: float, y1: float, seg: int, layer: int, kind: int, size: Vector2, 
		pid: = 0, mode: = ALWAYS, shade: = 1.0) -> void :
	for k in seg:
		var a0: = TAU * float(k) / float(seg)
		var a1: = TAU * float(k + 1) / float(seg)
		var d0: = Vector3(cos(a0), 0.0, sin(a0))
		var d1: = Vector3(cos(a1), 0.0, sin(a1))
		var p0: = c + d0 * r0 + Vector3.UP * y0
		var p1: = c + d1 * r0 + Vector3.UP * y0
		var q1: = c + d1 * r1 + Vector3.UP * y1
		var q0: = c + d0 * r1 + Vector3.UP * y1
		var n: = (p1 - p0).cross(q0 - p0).normalized()
		if n.y < 0.0:
			n = - n
		var ta: = Vector2(p0.x, p0.z) / size
		var tb: = Vector2(p1.x, p1.z) / size
		var tc: = Vector2(q1.x, q1.z) / size
		var td: = Vector2(q0.x, q0.z) / size
		if r1 <= 0.001:
			tri(p0, p1, q0, n, Vector3.RIGHT, Vector3.FORWARD, layer, kind, ta, tb, td, pid, mode, shade)
		else:
			quad(p0, p1, q1, q0, n, Vector3.RIGHT, Vector3.FORWARD, layer, kind, ta, tb, tc, td, pid, mode, shade)




func pipe(a: Vector3, b: Vector3, r: float, seg: int, layer: int, kind: int, size: Vector2, pid: = 0, mode: = ALWAYS, 
		shade: = 1.0) -> void :
	var run: = b - a
	var len: = run.length()
	if len < 0.001:
		return
	var t: = run / len
	var side: = t.cross(Vector3.UP)
	if side.length() < 0.01:
		side = Vector3.RIGHT
	side = side.normalized()
	var upv: = side.cross(t).normalized()
	var u1: = len / size.x
	for k in seg:
		var a0: = TAU * float(k) / float(seg)
		var a1: = TAU * float(k + 1) / float(seg)
		var d0: = side * cos(a0) + upv * sin(a0)
		var d1: = side * cos(a1) + upv * sin(a1)
		var nn: = (d0 + d1).normalized()
		var v0: = TAU * r * float(k) / float(seg) / size.y
		var v1: = TAU * r * float(k + 1) / float(seg) / size.y
		quad(a + d0 * r, b + d0 * r, b + d1 * r, a + d1 * r, nn, t, d1 - d0, layer, kind, 
			Vector2(0.0, v0), Vector2(u1, v0), Vector2(u1, v1), Vector2(0.0, v1), pid, mode, 
			shade * (0.72 + 0.28 * clampf(nn.y * 0.5 + 0.5, 0.0, 1.0)))




func heap(c: Vector3, r: float, h: float, layer: int, kind: int, size: Vector2, pid: int, mode: float, 
		rng: RandomNumberGenerator, n: = 6) -> void :
	var top: = c + Vector3(rng.randf_range(-0.2, 0.2) * r, h, rng.randf_range(-0.2, 0.2) * r)
	var ring_pts: Array[Vector3] = []
	var a0: = rng.randf() * TAU
	for k in n:
		var a: = a0 + TAU * float(k) / float(n)
		var rr: = r * rng.randf_range(0.65, 1.25)
		ring_pts.append(c + Vector3(cos(a) * rr, 0.0, sin(a) * rr))
	for k in n:
		var p0: = ring_pts[k]
		var p1: = ring_pts[(k + 1) % n]
		var nn: = (p1 - p0).cross(top - p0).normalized()
		if nn.y < 0.0:
			nn = - nn
		tri(p0, p1, top, nn, Vector3.RIGHT, Vector3.FORWARD, layer, kind, Vector2(p0.x, p0.z) / size, 
			Vector2(p1.x, p1.z) / size, Vector2(top.x, top.z) / size, pid, mode, rng.randf_range(0.7, 1.0))



func commit() -> ArrayMesh:
	if index.is_empty():
		return null
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = normals
	arr[Mesh.ARRAY_TANGENT] = tangents
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_TEX_UV2] = uv2s
	arr[Mesh.ARRAY_COLOR] = colors
	arr[Mesh.ARRAY_INDEX] = index
	var m: = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m
