class_name ShapedMesh
extends RefCounted






















































static func tent(length: float, width: float, ridge_h: float, eave_h: float, 
		poles: = 3, sag: = 0.13, scallop: = 0.1, segs_l: = 24, 
		segs_w: = 14) -> ArrayMesh:
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var uv: = PackedVector2Array()
	var col: = PackedColorArray()
	var idx: = PackedInt32Array()

	var half: = width * 0.5

	var ring: = func(t: float) -> Array:
		var z: = (t - 0.5) * length


		var bays: = maxi(poles - 1, 1)





		var bay: = fposmod(t * float(bays) - 0.0001, 1.0)
		var s: = sin(PI * bay) if t > 0.0 and t < 1.0 else 0.0
		var pts: Array[Vector3] = []
		var slack: Array[float] = []
		for i in range(segs_w + 1):
			var u: = float(i) / float(segs_w)

			var d: = absf(u - 0.5) * 2.0
			var side: = signf(u - 0.5)




			var x: float
			var y: float
			if d < 0.72:
				var k: = d / 0.72
				x = side * half * k
				y = ridge_h + (eave_h - ridge_h) * k
				x += side * 0.032 * width * sin(PI * k)
				y += 0.022 * ridge_h * sin(PI * k)
			else:
				var k2: = (d - 0.72) / 0.28
				x = side * half
				y = eave_h * (1.0 - k2)


			y -= sag * s * (1.0 - d * 0.55)


			if d > 0.72:
				var hemk: = (d - 0.72) / 0.28
				y += scallop * s * hemk
			pts.append(Vector3(x, y, z))


			slack.append(s * sin(PI * clampf(d, 0.0, 1.0)))
		return [pts, slack]

	var cols: Array = []
	for j in range(segs_l + 1):
		cols.append(ring.call(float(j) / float(segs_l)))




	var arc: = PackedFloat32Array()
	arc.resize(segs_w + 1)
	arc[0] = 0.0
	var mid: Array = cols[segs_l / 2]
	for i in range(1, segs_w + 1):
		arc[i] = arc[i - 1] + (mid[0][i] as Vector3).distance_to(mid[0][i - 1] as Vector3)

	for j in range(segs_l + 1):
		var pts: Array = cols[j][0]
		var slack: Array = cols[j][1]
		var zt: = float(j) / float(segs_l) * length
		for i in range(segs_w + 1):
			var p: Vector3 = pts[i]



			var du: Vector3 = (pts[mini(i + 1, segs_w)] as Vector3)\
			- (pts[maxi(i - 1, 0)] as Vector3)
			var jp: Array = cols[mini(j + 1, segs_l)][0]
			var jm: Array = cols[maxi(j - 1, 0)][0]
			var dv: Vector3 = (jp[i] as Vector3) - (jm[i] as Vector3)
			var nrm: = du.cross(dv).normalized()





			if nrm.dot(p - Vector3(0.0, ridge_h * 0.45, p.z)) < 0.0:
				nrm = - nrm
			v.append(p)
			n.append(nrm)
			uv.append(Vector2(arc[i], zt))
			col.append(Color(clampf(slack[i], 0.0, 1.0), 0.0, 0.0, 1.0))

	var w: = segs_w + 1
	for j in segs_l:
		for i in segs_w:
			var a: = j * w + i
			var b: = j * w + i + 1
			var c: = (j + 1) * w + i + 1
			var d: = (j + 1) * w + i
			for k in [a, c, b, a, d, c]:
				idx.append(k)

	_gables(v, n, uv, col, idx, cols, segs_w, segs_l)
	return _commit(v, n, uv, col, idx)







static func _gables(v: PackedVector3Array, n: PackedVector3Array, 
		uv: PackedVector2Array, col: PackedColorArray, idx: PackedInt32Array, 
		cols: Array, segs_w: int, segs_l: int) -> void :
	for e in 2:
		var pts: Array = cols[0 if e == 0 else segs_l][0]
		var nrm: = Vector3(0.0, 0.0, -1.0 if e == 0 else 1.0)
		var z: float = (pts[0] as Vector3).z



		var hub: = Vector3(0.0, 0.02, z)






		var base: = v.size()
		v.append(hub)
		n.append(nrm)
		uv.append(Vector2(hub.y, hub.x))
		col.append(Color(0.0, 0.0, 0.0, 1.0))
		for i in range(segs_w + 1):
			var p: Vector3 = pts[i]
			v.append(p)
			n.append(nrm)
			uv.append(Vector2(p.y, p.x))


			col.append(Color(0.0, 0.0, 0.0, 1.0))
		for i in segs_w:
			if e == 0:
				idx.append(base)
				idx.append(base + 1 + i)
				idx.append(base + 2 + i)
			else:
				idx.append(base)
				idx.append(base + 2 + i)
				idx.append(base + 1 + i)












static func dish(radius: float, depth: float, rings: = 7, segs: = 24) -> ArrayMesh:
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var uv: = PackedVector2Array()
	var col: = PackedColorArray()
	var idx: = PackedInt32Array()


	var surf: = func(face: int) -> void :
		var sgn: = 1.0 if face == 0 else -1.0
		var off: = 0.0 if face == 0 else -0.035 * radius
		var base: = v.size()
		for ri in range(rings + 1):
			var t: = float(ri) / float(rings)
			var r: = radius * t
			var z: = depth * t * t + off
			for si in range(segs + 1):
				var a: = TAU * float(si) / float(segs)
				var p: = Vector3(cos(a) * r, sin(a) * r, z)

				var slope: = 2.0 * depth * t / maxf(radius, 0.001)
				var nr: = Vector3( - cos(a) * slope, - sin(a) * slope, 1.0).normalized()
				v.append(p)
				n.append(nr * sgn)
				uv.append(Vector2(float(si) / float(segs) * radius * TAU, r))
				col.append(Color(1.0, 1.0, 1.0, 1.0))
		var w: = segs + 1
		for ri in rings:
			for si in segs:
				var a0: = base + ri * w + si
				var b0: = base + ri * w + si + 1
				var c0: = base + (ri + 1) * w + si + 1
				var d0: = base + (ri + 1) * w + si
				if face == 0:
					for k in [a0, c0, b0, a0, d0, c0]:
						idx.append(k)
				else:
					for k in [a0, b0, c0, a0, c0, d0]:
						idx.append(k)
	surf.call(0)
	surf.call(1)
	return _commit(v, n, uv, col, idx)










static func fan_blades(radius: float, blades: = 5, pitch: = 0.42, 
		hub_r: = 0.14) -> ArrayMesh:
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var uv: = PackedVector2Array()
	var col: = PackedColorArray()
	var idx: = PackedInt32Array()
	var steps: = 4

	for b in blades:
		var a0: = TAU * float(b) / float(blades)
		var base: = v.size()


		for s in range(steps + 1):
			var t: = float(s) / float(steps)
			var r: = lerpf(hub_r, radius, t)
			var tw: = pitch * t


			var chord: = 0.3 * radius * (0.55 + 0.75 * sin(PI * clampf(t, 0.0, 1.0) * 0.85))
			var a: = a0 + t * 0.35
			var dir: = Vector3(cos(a), sin(a), 0.0)
			var tan: = Vector3( - sin(a), cos(a), 0.0)
			var up: = Vector3(0.0, 0.0, 1.0)
			var edge: = tan * cos(tw) + up * sin(tw)
			var nrm: = ( - tan * sin(tw) + up * cos(tw)).normalized()
			v.append(dir * r - edge * chord * 0.5)
			v.append(dir * r + edge * chord * 0.5)
			n.append(nrm)
			n.append(nrm)
			uv.append(Vector2(0.0, r))
			uv.append(Vector2(chord, r))
			col.append(Color(1, 1, 1, 1))
			col.append(Color(1, 1, 1, 1))
		for s in steps:
			var a1: = base + s * 2
			var b1: = base + s * 2 + 1
			var c1: = base + s * 2 + 3
			var d1: = base + s * 2 + 2
			for k in [a1, c1, b1, a1, d1, c1]:
				idx.append(k)


			for k in [a1, b1, c1, a1, c1, d1]:
				idx.append(k)
	return _commit(v, n, uv, col, idx)













static func flag_cloth(nx: = 20, ny: = 8) -> ArrayMesh:
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var uv: = PackedVector2Array()
	var col: = PackedColorArray()
	var idx: = PackedInt32Array()
	for j in range(ny + 1):
		for i in range(nx + 1):
			var u: = float(i) / float(nx)
			var w: = float(j) / float(ny)
			v.append(Vector3(u, w, 0.0))
			n.append(Vector3(0.0, 0.0, 1.0))
			uv.append(Vector2(u, w))
			col.append(Color(1, 1, 1, 1))
	for j in ny:
		for i in nx:
			var a: = j * (nx + 1) + i
			var b: = a + 1
			var c: = (j + 1) * (nx + 1) + i + 1
			var d: = (j + 1) * (nx + 1) + i
			for k in [a, c, b, a, d, c]:
				idx.append(k)
	return _commit(v, n, uv, col, idx)









static func turbine(radius: float, height: float, vanes: = 12) -> ArrayMesh:
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var uv: = PackedVector2Array()
	var col: = PackedColorArray()
	var idx: = PackedInt32Array()
	var steps: = 3
	for b in vanes:
		var a0: = TAU * float(b) / float(vanes)
		var base: = v.size()
		for s in range(steps + 1):
			var t: = float(s) / float(steps)


			var y: = height * t
			var r: = radius * (0.62 + 0.38 * sin(PI * t))
			var a: = a0 + t * 0.55
			var lead: = 0.42 / maxf(radius, 0.01)
			for e in 2:
				var ae: = a + (lead if e == 1 else 0.0) * 0.5
				v.append(Vector3(cos(ae) * r, y, sin(ae) * r))
				n.append(Vector3( - sin(a), 0.25, cos(a)).normalized())
				uv.append(Vector2(float(e) * 0.4, y))
				col.append(Color(1, 1, 1, 1))
		for s in steps:
			var a1: = base + s * 2
			var b1: = base + s * 2 + 1
			var c1: = base + s * 2 + 3
			var d1: = base + s * 2 + 2
			for k in [a1, c1, b1, a1, d1, c1]:
				idx.append(k)
			for k in [a1, b1, c1, a1, c1, d1]:
				idx.append(k)
	return _commit(v, n, uv, col, idx)

















































static func revolve(profile: PackedVector2Array, segs: = 20) -> ArrayMesh:
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var uv: = PackedVector2Array()
	var col: = PackedColorArray()
	var idx: = PackedInt32Array()
	var rings: = profile.size()
	if rings < 2:
		return ArrayMesh.new()

	for r in rings:
		var p: = profile[r]



		var a: = profile[maxi(r - 1, 0)]
		var b: = profile[mini(r + 1, rings - 1)]
		var d: = b - a
		if d.length() < 0.0001:
			d = Vector2(0.0, 1.0)
		var nr: = Vector2(d.y, - d.x).normalized()
		for s in range(segs + 1):
			var ang: = TAU * float(s) / float(segs)
			var c: = cos(ang)
			var si: = sin(ang)
			v.append(Vector3(c * p.x, p.y, si * p.x))
			n.append(Vector3(c * nr.x, nr.y, si * nr.x).normalized())

			uv.append(Vector2(ang * p.x, p.y))
			col.append(Color(1, 1, 1, 1))

	var w: = segs + 1
	for r in rings - 1:
		for s in segs:
			var a0: = r * w + s
			var b0: = r * w + s + 1
			var c0: = (r + 1) * w + s + 1
			var d0: = (r + 1) * w + s


			for k in [a0, b0, c0, a0, c0, d0]:
				idx.append(k)
	return _commit(v, n, uv, col, idx)


static func _commit(v: PackedVector3Array, n: PackedVector3Array, 
		uv: PackedVector2Array, col: PackedColorArray, 
		idx: PackedInt32Array) -> ArrayMesh:
	var arrays: = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_NORMAL] = n
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_COLOR] = col
	arrays[Mesh.ARRAY_INDEX] = idx
	var m: = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return m
