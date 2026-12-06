class_name SandbagMesh
extends RefCounted




























const SIZE: = Vector3(0.56, 0.2, 0.34)

static var _cache: = {}





static func get_mesh(variant: = 0, burst: = false) -> ArrayMesh:
	var key: = variant * 2 + (1 if burst else 0)
	if _cache.has(key):
		return _cache[key]
	var m: = _build(variant, burst)
	_cache[key] = m
	return m


static func _build(variant: int, burst: bool) -> ArrayMesh:
	var a: = SIZE.x * 0.5
	var b: = SIZE.y * 0.5
	var c: = SIZE.z * 0.5
	if burst:

		a *= 1.08
		b *= 0.46
		c *= 1.22
	const N_LAT: = 8
	const N_LON: = 16



	const E_LAT: = 0.42
	const E_LON: = 0.36
	var ph: = float(variant) * 1.7 + (0.9 if burst else 0.0)
	var verts: = PackedVector3Array()
	for i in N_LAT + 1:
		var th: = lerpf( - PI * 0.5, PI * 0.5, float(i) / float(N_LAT))
		var ct: = cos(th)
		var st: = sin(th)
		for j in N_LON + 1:
			var fi: = lerpf( - PI, PI, float(j) / float(N_LON))
			var cf: = cos(fi)
			var sf: = sin(fi)
			var x: = a * _sgp(ct, E_LAT) * _sgp(cf, E_LON)
			var y: = b * _sgp(st, E_LAT)
			var z: = c * _sgp(ct, E_LAT) * _sgp(sf, E_LON)
			var u: = x / a
			var w: = z / c

			var end4: = pow(absf(u), 4.0)
			y *= 1.0 - 0.3 * end4
			z *= 1.0 - 0.1 * end4
			if y < 0.0:

				y *= 0.5
				z *= 1.0 + 0.05 * (1.0 - end4)
			else:

				y += b * 0.3 * (1.0 - u * u) * (1.0 - w * w * 0.7)



			var lump: = 0.006 * sin(u * 5.1 + ph) * cos(w * 3.3 - ph * 0.7)\
			+ 0.004 * sin(u * 11.0 + w * 7.0 + ph * 2.3)
			if burst:
				lump += 0.01 * sin(u * 7.0 + ph) * sin(w * 5.0)
			var outward: = Vector3(x / a, y / b * 0.6, z / c).normalized()
			var p: = Vector3(x, y, z) + outward * lump
			verts.append(p)
	var st_: = SurfaceTool.new()
	st_.begin(Mesh.PRIMITIVE_TRIANGLES)
	st_.set_smooth_group(0)
	for i in N_LAT:
		for j in N_LON:
			var i0: = i * (N_LON + 1) + j
			var i1: = i0 + 1
			var i2: = i0 + (N_LON + 1)
			var i3: = i2 + 1



			for k: int in [i0, i1, i2, i1, i3, i2]:
				st_.add_vertex(verts[k])
	st_.index()
	st_.generate_normals()
	var mesh: = st_.commit()
	mesh.resource_name = "sandbag%d%s" % [variant, "_burst" if burst else ""]
	return mesh



static func _sgp(v: float, e: float) -> float:
	return signf(v) * pow(absf(v), e)
