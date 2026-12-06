class_name FarGround
extends Node3D














































































const REACH: = 2400.0

const BAND: = 40.0





const TUCK: = 0.15
const LIFT: = 0.001




const WAR_IN: = 60.0
const WAR: = 0.45






const CALM: = 0.3
const CALM_IN: = 180.0


const FILL_DROP: = 0.02

var _fill_y: = - INF

var _sea: = false







const WATER: = {
	MatchConfig.Style.GRASS: Color(0.191, 0.243, 0.232), 
	MatchConfig.Style.DESERT: Color(0.313, 0.511, 0.536), 
	MatchConfig.Style.SNOW: Color(0.372, 0.437, 0.458), 
}

var material: ShaderMaterial = null


var tris: = 0
var surface_sides: = 0


var inner: = 0.0

var _half: = 0.0


var _deck: = false


var _water_y: = - INF


func build(arena: Arena) -> void :
	_half = arena.half
	inner = TrenchNet.deck_reach(_half) - TUCK
	_water_y = WaterNet.WATER_Y if arena.water != null else - INF



	var sea_map: bool = arena.water != null and not arena.water.coast.is_empty()
	_sea = sea_map
	_fill_y = (WaterNet.SHORE_Y - WaterNet.SEA_DEEP - WaterNet.ABYSS_UNDER - 2.0) if sea_map else _water_y - FILL_DROP
	material = _make_material(arena)
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var uv: = PackedVector2Array()
	var idx: = PackedInt32Array()
	for side in 4:
		var prof: = _profile(arena, side)
		var faces: = _strip(side, prof, v, n, uv, idx)
		_collide(side, prof, faces)


	var sea: bool = arena.water != null and not arena.water.coast.is_empty()
	var cy: = _fill_y if sea else LIFT
	var cd: = WaterNet.SEA_DEEP if sea else 0.0
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_quad(v, n, uv, idx, 
				Vector3(sx * _half, cy, sz * _half), 
				Vector3(sx * (_half + REACH), cy, sz * _half), 
				Vector3(sx * (_half + REACH), cy, sz * (_half + REACH)), 
				Vector3(sx * _half, cy, sz * (_half + REACH)), 
				Vector3.UP, Vector3.UP, Vector3.UP, cd, cd)
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = idx
	var mesh: = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	tris = int(idx.size() / 3.0)
	var mi: = MeshInstance3D.new()
	mi.name = "Ground"
	mi.mesh = mesh
	mi.material_override = material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)




func set_haze(c: Color) -> void :
	if material != null:
		material.set_shader_parameter("far_haze", c)


func summary() -> String:
	return "far ground: %d triangles, %d of 4 sides colliding as a surface, %s"\
	%[tris, surface_sides, "the deck's own material" if _deck else "the plain floor"]


func _make_material(arena: Arena) -> ShaderMaterial:
	var m: ShaderMaterial = arena.skin.far_material() if arena.skin != null else null
	_deck = m != null
	if m == null:
		m = ShaderMaterial.new()
		m.shader = load("res://shaders/far_ground.gdshader")
		m.set_shader_parameter("tint", Arena.COL_FLOOR)


	m.set_shader_parameter("map_half", _half)


	m.set_shader_parameter("far_war", CALM)
	m.set_shader_parameter("far_war_in", CALM_IN)
	var water: WaterNet = arena.water
	if water != null:
		var col: Color = WATER.get(arena.style, WATER[MatchConfig.Style.DESERT])
		m.set_shader_parameter("far_water_on", 1.0)
		m.set_shader_parameter("far_water_level", _water_y - FILL_DROP)


		m.set_shader_parameter("far_water_shallow", col.lightened(0.12))
		m.set_shader_parameter("far_water_deep", col)
	return m












func _profile(arena: Arena, side: int) -> PackedVector3Array:
	var o_dry: = inner - _half
	var dry: = PackedVector3Array([Vector3( - _half, o_dry, 0.0), 
		Vector3(_half, o_dry, 0.0)])
	var water: WaterNet = arena.water
	if water == null:
		return dry
	var span: = water.grid_span()
	var o_edge: = (span.y - _half) if side % 2 == 0 else ( - span.x - _half)
	var wet_e: = WaterNet.HOLE_PAD + WaterNet.CELL
	var ts: = PackedFloat32Array([ - _half])
	var t: = span.x + WaterNet.CELL * ceilf(( - _half - span.x) / WaterNet.CELL)
	while t < _half:
		if t > - _half:
			ts.append(t)
		t += WaterNet.CELL
	ts.append(_half)
	var raw: = PackedVector3Array()
	var any_wet: = false
	for tt in ts:
		var q: = water.held(_flat(side, o_edge, tt))
		if water.edge_at(q) < wet_e:
			raw.append(Vector3(tt, o_edge, water.ground_y(q)))
			any_wet = true
		else:
			raw.append(Vector3(tt, o_dry, 0.0))
	if not any_wet:
		return dry
	var out: = PackedVector3Array([raw[0]])
	for i in range(1, raw.size() - 1):
		if raw[i - 1].y == o_dry and raw[i].y == o_dry and raw[i + 1].y == o_dry:
			continue
		out.append(raw[i])
	out.append(raw[raw.size() - 1])
	return out






func _strip(side: int, prof: PackedVector3Array, v: PackedVector3Array, 
		n: PackedVector3Array, uv: PackedVector2Array, 
		idx: PackedInt32Array) -> PackedVector3Array:
	var faces: = PackedVector3Array()
	var along: = _along(side)




	var vis: = PackedVector3Array()




	var deep_y: = WaterNet.SHORE_Y - WaterNet.SEA_DEEP + 0.05
	for s: Vector3 in prof:
		var z: = maxf(s.z, _fill_y)
		if _sea and s.z <= deep_y:
			z = _fill_y
		vis.append(Vector3(s.x, s.y, z))
	for i in prof.size() - 1:
		var a: Vector3 = prof[i]
		var b: Vector3 = prof[i + 1]
		var rows_a: = _rows(a)
		var rows_b: = _rows(b)
		var draw_a: = _rows(vis[i])
		var draw_b: = _rows(vis[i + 1])
		var d_a: = maxf(_water_y - a.z, 0.0)
		var d_b: = maxf(_water_y - b.z, 0.0)
		for r in rows_a.size() - 1:
			_quad(v, n, uv, idx, _at(side, draw_a[r].x, a.x, draw_a[r].y), 
				_at(side, draw_b[r].x, b.x, draw_b[r].y), 
				_at(side, draw_b[r + 1].x, b.x, draw_b[r + 1].y), 
				_at(side, draw_a[r + 1].x, a.x, draw_a[r + 1].y), 
				_normal(vis, i, along), _normal(vis, i + 1, along), 
				Vector3.UP + _out(side), d_a, d_b)
			if rows_a[r + 1].x <= BAND:
				var p0: = _at(side, rows_a[r].x, a.x, rows_a[r].y)
				var p1: = _at(side, rows_b[r].x, b.x, rows_b[r].y)
				var p2: = _at(side, rows_b[r + 1].x, b.x, rows_b[r + 1].y)
				var p3: = _at(side, rows_a[r + 1].x, a.x, rows_a[r + 1].y)
				faces.append_array([p0, p1, p2, p0, p2, p3])
	return faces








func _rows(s: Vector3) -> Array[Vector2]:
	if s.y < 0.0:
		return [Vector2(s.y, s.z + LIFT), Vector2(BAND, s.z + LIFT), Vector2(REACH, s.z + LIFT)]
	return [Vector2(s.y, s.z), Vector2(BAND, s.z), Vector2(REACH, s.z)]





func _collide(side: int, prof: PackedVector3Array, faces: PackedVector3Array) -> void :
	var body: = StaticBody3D.new()
	body.name = "Band%d" % side
	body.collision_layer = Soldier.LAYER_WORLD
	body.collision_mask = 0
	add_child(body)
	var out: = _out(side)
	var along: = _along(side)
	var over: = BAND if side < 2 else 0.0


	var tuck: = _half - inner
	if prof.size() == 2:
		_slab(body, out * (_half + (BAND - tuck) * 0.5), 
			out.abs() * (BAND + tuck) + along.abs() * (_half * 2.0 + over * 2.0))
		return
	surface_sides += 1
	var shape: = ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(faces)
	var cs: = CollisionShape3D.new()
	cs.shape = shape
	body.add_child(cs)
	if over > 0.0:
		for s in [-1.0, 1.0]:
			_slab(body, out * (_half + (BAND - tuck) * 0.5) + along * s * (_half + BAND * 0.5), 
				out.abs() * (BAND + tuck) + along.abs() * BAND)



func _slab(body: StaticBody3D, centre: Vector3, extent: Vector3) -> void :
	var bs: = BoxShape3D.new()
	bs.size = Vector3(extent.x, Arena.DECK_T, extent.z)
	var cs: = CollisionShape3D.new()
	cs.shape = bs
	cs.position = centre + Vector3(0.0, - Arena.DECK_T * 0.5, 0.0)
	body.add_child(cs)









func _quad(v: PackedVector3Array, n: PackedVector3Array, uv: PackedVector2Array, 
		idx: PackedInt32Array, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, 
		n_a: = Vector3.UP, n_b: = Vector3.UP, face: = Vector3.UP, 
		d_a: = 0.0, d_b: = 0.0) -> void :
	var base: = v.size()
	v.append_array([p0, p1, p2, p3])
	n.append_array([n_a, n_b, n_b, n_a])
	uv.append_array([Vector2(d_a, 0.0), Vector2(d_b, 0.0), Vector2(d_b, 0.0), Vector2(d_a, 0.0)])
	if (p1 - p0).cross(p2 - p0).dot(face) > 0.0:
		idx.append_array([base, base + 2, base + 1, base, base + 3, base + 2])
	else:
		idx.append_array([base, base + 1, base + 2, base, base + 2, base + 3])




func _normal(prof: PackedVector3Array, i: int, along: Vector3) -> Vector3:
	var a: Vector3 = prof[maxi(i - 1, 0)]
	var b: Vector3 = prof[mini(i + 1, prof.size() - 1)]
	var run: = b.x - a.x
	if run <= 0.001:
		return Vector3.UP
	return (Vector3.UP - along * ((b.z - a.z) / run)).normalized()



func _out(side: int) -> Vector3:
	return [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD][side]


func _along(side: int) -> Vector3:
	return Vector3.BACK if side < 2 else Vector3.RIGHT




func _at(side: int, o: float, t: float, y: float) -> Vector3:
	return _out(side) * (_half + o) + _along(side) * t + Vector3(0.0, y, 0.0)


func _flat(side: int, o: float, t: float) -> Vector2:
	var p: = _at(side, o, t, 0.0)
	return Vector2(p.x, p.z)
