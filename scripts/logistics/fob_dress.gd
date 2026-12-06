class_name FobDress
extends RefCounted






































const SHADER: = preload("res://shaders/fob_dress.gdshader")



const LINER: = [Color(0.67, 0.56, 0.37), Color(0.63, 0.53, 0.35), Color(0.7, 0.59, 0.4)]
const LINER_GREEN: = Color(0.42, 0.43, 0.3)
const GREEN_SHARE: = 0.12
const TORN_SHARE: = 0.1


const SLUMP: = 0.035
const LEAN: = 0.022

const BAG_TAN: = [Color(0.6, 0.52, 0.38), Color(0.64, 0.56, 0.41), Color(0.57, 0.5, 0.36), 
	Color(0.67, 0.59, 0.44)]
const BAG_OLIVE: = [Color(0.41, 0.42, 0.29), Color(0.46, 0.46, 0.32)]
const BAG_GREY: = [Color(0.55, 0.55, 0.51), Color(0.6, 0.6, 0.56)]

const BAG_HESSIAN: = [Color(0.55, 0.45, 0.31), Color(0.6, 0.5, 0.34), Color(0.5, 0.41, 0.28)]
const BAG_WHITE: = Color(0.72, 0.7, 0.64)
const WHITE_SHARE: = 0.06


const PRINTED_SHARE: = 0.6

const BAG_TORN_SHARE: = 0.045

static var _cell: ArrayMesh = null
static var _bag: ArrayMesh = null
static var _lump: ArrayMesh = null
static var _mats: = {}



static func build(fob: Fob, lay: Dictionary) -> void :
	var dress: Dictionary = lay.get("dress", {})
	if dress.is_empty():
		return
	var rng: = RandomNumberGenerator.new()


	var at: = fob.global_position if fob.is_inside_tree() else fob.position
	rng.seed = hash(Vector2i(roundi(at.x * 10.0), roundi(at.z * 10.0)))
	var winter: = StructureMat.winter
	var per: = {}
	for run: Dictionary in dress.get("hesco", []):
		_cells(run, rng, per, winter)
	for b: Dictionary in dress.get("bags", []):
		_one_bag(b, rng, per, winter)
	var mat: = material(fob.style_key(), fob.earth_tint())
	for sec: String in per.keys():
		var holder: = fob.section_node(sec)
		var parts: Dictionary = per[sec]
		_flush(holder, "Cells", cell_mesh(), parts.get("cells", []), mat, true)
		_flush(holder, "Bags", bag_mesh(), parts.get("bags", []), mat, true)

		_flush(holder, "SnowLumps", lump_mesh(), parts.get("lumps", []), mat, false)
		_flush(holder, "Spills", lump_mesh(), parts.get("spills", []), mat, false)


static func _add(per: Dictionary, sec: String, kind: String, piece: Array) -> void :
	if not per.has(sec):
		per[sec] = {}
	var d: Dictionary = per[sec]
	if not d.has(kind):
		d[kind] = []
	d[kind].append(piece)



static func _cells(run: Dictionary, rng: RandomNumberGenerator, per: Dictionary, 
		winter: bool) -> void :
	var p0: = Vector2(float(run.p0[0]), float(run.p0[1]))
	var p1: = Vector2(float(run.p1[0]), float(run.p1[1]))
	var L: = p0.distance_to(p1)
	if L < 0.05:
		return
	var h: = float(run.h)
	var t: = float(run.t)
	var y0: = float(run.get("y0", 0.0))
	var cell: = float(run.get("cell", 1.0))
	var cap: = bool(run.get("cap", true))
	var sec: = String(run.sec)
	var dir: = (p1 - p0) / L
	var along: = Vector3(dir.x, 0.0, dir.y)
	var across: = Vector3( - dir.y, 0.0, dir.x)
	var n: = maxi(1, roundi(L / cell))
	var lc: = L / float(n)


	var sink: = 0.035 if y0 < 0.01 else 0.0
	for c in n:
		var mid: = p0 + dir * (float(c) + 0.5) * lc
		var slump: = rng.randf_range(0.0, SLUMP) * h
		var hh: = h - slump + sink
		var basis: = Basis(along * (lc + 0.012), Vector3.UP * hh, 
			across * t * rng.randf_range(0.985, 1.025))
		basis = Basis(along, rng.randf_range( - LEAN, LEAN)) * basis
		var origin: = Vector3(mid.x, y0 - sink, mid.y)
		var tone: Color = LINER_GREEN if rng.randf() < GREEN_SHARE\
		else LINER[rng.randi() % LINER.size()]
		tone = (tone * rng.randf_range(0.94, 1.06)).srgb_to_linear()
		tone.a = 1.0 if cap else 0.0
		var torn: = rng.randf_range(0.45, 1.0) if rng.randf() < TORN_SHARE else 0.0
		_add(per, sec, "cells", [Transform3D(basis, origin), tone, 
			Color(rng.randf(), 0.0, torn, 0.0)])
		if winter and cap:
			var lb: = Basis(along * (lc * rng.randf_range(0.98, 1.06)), 
				Vector3.UP * rng.randf_range(0.09, 0.16), across * (t * 1.07))
			_add(per, sec, "lumps", [Transform3D(lb, Vector3(mid.x, y0 + hh - sink - 0.035, mid.y)), 
				Color(1.0, 1.0, 1.0, 1.0), Color(rng.randf(), 1.0, 0.0, 0.0)])



static func _one_bag(b: Dictionary, rng: RandomNumberGenerator, per: Dictionary, 
		winter: bool) -> void :
	var pos: = Vector3(float(b.pos[0]), float(b.pos[1]), float(b.pos[2]))
	var size: = Vector3(float(b.size[0]), float(b.size[1]), float(b.size[2]))
	var turn: = Basis(Vector3.UP, float(b.ry)) * Basis(Vector3.RIGHT, float(b.get("tilt", 0.0)))

	var squash: = rng.randf_range(0.9, 1.04)
	var sz: = Vector3(size.x * rng.randf_range(0.97, 1.04), size.y * squash, size.z / sqrt(squash))
	var basis: = turn * Basis.from_scale(sz)


	var tone: Color
	var fabric: = 0.0
	var kind: = String(b.get("tone", "tan"))
	if rng.randf() < WHITE_SHARE:
		tone = BAG_WHITE
		fabric = 1.0 if rng.randf() < PRINTED_SHARE else 0.0
	elif kind == "olive":
		tone = BAG_OLIVE[rng.randi() % BAG_OLIVE.size()]
	elif kind == "grey":
		tone = BAG_GREY[rng.randi() % BAG_GREY.size()]
	elif kind == "hessian":
		tone = BAG_HESSIAN[rng.randi() % BAG_HESSIAN.size()]
		fabric = 0.5
	else:
		tone = BAG_TAN[rng.randi() % BAG_TAN.size()]
	tone = (tone * rng.randf_range(0.93, 1.07)).srgb_to_linear()
	var snow: = bool(b.get("snow", true))
	tone.a = 1.0 if snow else 0.0
	var sec: = String(b.sec)
	var torn: = 1.0 if rng.randf() < BAG_TORN_SHARE else 0.0
	_add(per, sec, "bags", [Transform3D(basis, pos), tone, Color(rng.randf(), 0.5, fabric, torn)])
	if torn > 0.0:


		var side: = turn * Vector3(0.0, 0.0, -1.0)
		side.y = 0.0
		var at: = pos + side.normalized() * (sz.z * 0.75 + 0.12)
		at.y = 0.0
		var hb: = Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_scale(Vector3(
			rng.randf_range(0.45, 0.7), rng.randf_range(0.08, 0.14), rng.randf_range(0.35, 0.55)))
		_add(per, sec, "spills", [Transform3D(hb, at), Color(1.0, 1.0, 1.0, 0.0), 
			Color(rng.randf(), 0.62, 0.0, 0.0)])
	if winter and snow:
		var lb: = turn * Basis.from_scale(Vector3(sz.x * rng.randf_range(0.8, 0.95), 
			rng.randf_range(0.05, 0.085), sz.z * rng.randf_range(0.85, 1.0)))
		_add(per, sec, "lumps", [Transform3D(lb, pos + turn * Vector3(0.0, sz.y * 0.5 - 0.03, 0.0)), 
			Color(1.0, 1.0, 1.0, 1.0), Color(rng.randf(), 1.0, 0.0, 0.0)])


static func _flush(holder: Node3D, name: String, mesh: ArrayMesh, pieces: Array, 
		mat: ShaderMaterial, shadows: bool) -> void :
	if pieces.is_empty():
		return
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = pieces.size()
	var box: = AABB()
	var local: = mesh.get_aabb()
	for i in pieces.size():
		var p: Array = pieces[i]
		var tr: Transform3D = p[0]
		mm.set_instance_transform(i, tr)
		mm.set_instance_color(i, p[1])
		mm.set_instance_custom_data(i, p[2])
		var a: AABB = tr * local
		box = a if i == 0 else box.merge(a)

	mm.custom_aabb = box.grow(0.2)
	var mmi: = MultiMeshInstance3D.new()
	mmi.name = name
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows\
	else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(mmi)




static func material(style: String, earth: Color) -> ShaderMaterial:
	var key: = "%s:%s" % [style, earth.to_html()]
	var have: ShaderMaterial = _mats.get(key)
	if have != null:
		return have
	var m: = ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("earth_tint", earth)
	match style:
		"snow":
			m.set_shader_parameter("catch_amount", 0.9)
			m.set_shader_parameter("catch_colour", Color(0.9, 0.92, 0.96))
			m.set_shader_parameter("snow_amount", 1.0)
		"desert":
			m.set_shader_parameter("catch_amount", 0.4)
			m.set_shader_parameter("catch_colour", Color(0.8, 0.68, 0.5))
		_:
			m.set_shader_parameter("catch_amount", 0.0)
	_mats[key] = m
	return m




static func _quad(st: SurfaceTool, a: int, b: int, c: int, d: int) -> void :
	st.add_index(a)
	st.add_index(c)
	st.add_index(b)
	st.add_index(a)
	st.add_index(d)
	st.add_index(c)








static func cell_mesh() -> ArrayMesh:
	if _cell != null:
		return _cell
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var idx: = 0
	const NA: = 4
	const NU: = 5
	const BULGE: = 0.055

	var faces: = [
		[Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(-0.5, 0, 0.5), 0.0], 
		[Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0.5, 0, -0.5), 0.0], 
		[Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0.5, 0, 0.5), 1.0], 
		[Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(-0.5, 0, -0.5), 1.0]]
	for f: Array in faces:
		var nrm: Vector3 = f[0]
		var u: Vector3 = f[1]
		var o: Vector3 = f[2]
		var base: = idx
		for j in NU + 1:
			var v: = float(j) / float(NU)
			for i in NA + 1:
				var a: = float(i) / float(NA)
				var b: = BULGE * sin(PI * a) * pow(sin(PI * v), 0.8)
				st.set_uv(Vector2(a, v))
				st.set_uv2(Vector2(0.0, float(f[3])))
				st.add_vertex(o + u * a + Vector3.UP * v + nrm * b)
				idx += 1
		for j in NU:
			for i in NA:
				var k: = base + j * (NA + 1) + i
				_quad(st, k, k + 1, k + NA + 2, k + NA + 1)


	var base: = idx
	const NT: = 4
	for j in NT + 1:
		var bv: = float(j) / float(NT)
		for i in NT + 1:
			var a: = float(i) / float(NT)
			var edge: = minf(minf(a, 1.0 - a), minf(bv, 1.0 - bv))
			var y: = 1.0 if edge < 0.001 else 0.96 + 0.08 * sin(PI * a) * sin(PI * bv)
			st.set_uv(Vector2(a, bv))
			st.set_uv2(Vector2(1.0, 0.0))
			st.add_vertex(Vector3(-0.5 + a, y, 0.5 - bv))
			idx += 1
	for j in NT:
		for i in NT:
			var k: = base + j * (NT + 1) + i
			_quad(st, k, k + 1, k + NT + 2, k + NT + 1)
	st.generate_normals()
	_cell = st.commit()
	return _cell












static func bag_mesh() -> ArrayMesh:
	if _bag != null:
		return _bag
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)



	const STATIONS: = [
		[-0.5, 1.07, 0.07, -0.1], 
		[-0.45, 1.01, 0.62, -0.03], 
		[-0.3, 1.02, 0.95, 0.0], 
		[0.05, 1.04, 1.0, 0.0], 
		[0.32, 0.96, 0.88, -0.01], 
		[0.45, 0.7, 0.55, -0.08], 
		[0.5, 0.42, 0.24, -0.14]]
	const ROUND: = 10
	for k in STATIONS.size():
		var s: Array = STATIONS[k]
		for i in ROUND + 1:
			var th: = TAU * float(i) / float(ROUND)
			var c: = cos(th)
			var sn: = sin(th)



			var e: = 3.6 if sn >= 0.0 else 5.5
			var z: = 0.5 * float(s[1]) * signf(c) * pow(absf(c), 2.0 / e)
			var y: = 0.5 * float(s[2]) * signf(sn) * pow(absf(sn), 2.0 / e)
			y = y * (0.86 if sn >= 0.0 else 0.84) + float(s[3])
			st.set_uv(Vector2(float(s[0]) + 0.5, float(i) / float(ROUND)))
			st.add_vertex(Vector3(float(s[0]), y, z))
	var row: = ROUND + 1
	for k in STATIONS.size() - 1:
		for i in ROUND:
			var a: = k * row + i


			_quad(st, a, a + row, a + row + 1, a + 1)

	for end: int in [0, STATIONS.size() - 1]:
		var s: Array = STATIONS[end]
		var mid: int = STATIONS.size() * row
		st.set_uv(Vector2(float(s[0]) + 0.5, 0.5))
		st.add_vertex(Vector3(float(s[0]) * 1.003, float(s[3]), 0.0))
		var base: = end * row
		var centre: = mid + (0 if end == 0 else 1)


		for i in ROUND:
			if end == 0:
				st.add_index(centre)
				st.add_index(base + i + 1)
				st.add_index(base + i)
			else:
				st.add_index(centre)
				st.add_index(base + i)
				st.add_index(base + i + 1)
	st.generate_normals()
	_bag = st.commit()
	return _bag




static func lump_mesh() -> ArrayMesh:
	if _lump != null:
		return _lump
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const NS: = 10
	const RINGS: = [0.5, 0.85, 1.04]
	const HEIGHT: = [0.86, 0.5, -0.35]
	st.set_uv(Vector2(0.5, 0.5))
	st.add_vertex(Vector3(0.0, 1.0, 0.0))
	for k in RINGS.size():
		for s in NS:
			var ang: = TAU * float(s) / float(NS)
			var d: = Vector2(cos(ang), sin(ang))
			var sq: = pow(pow(absf(d.x), 3.0) + pow(absf(d.y), 3.0), 1.0 / 3.0)
			var q: = d / maxf(sq, 0.0001) * 0.5 * float(RINGS[k])
			st.set_uv(Vector2(q.x + 0.5, q.y + 0.5))
			st.add_vertex(Vector3(q.x, float(HEIGHT[k]), q.y))

	for s in NS:
		var a: = 1 + s
		var b: = 1 + (s + 1) % NS
		st.add_index(0)
		st.add_index(a)
		st.add_index(b)
	for k in RINGS.size() - 1:
		for s in NS:
			var a: = 1 + k * NS + s
			var b: = 1 + k * NS + (s + 1) % NS
			var c: = 1 + (k + 1) * NS + (s + 1) % NS
			var d: = 1 + (k + 1) * NS + s
			st.add_index(a)
			st.add_index(c)
			st.add_index(b)
			st.add_index(a)
			st.add_index(d)
			st.add_index(c)
	st.generate_normals()
	_lump = st.commit()
	return _lump
