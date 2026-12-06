class_name DiggerSoil
extends Node3D


























const CLODS: = 260
const HEAPS: = 48

const CLOD_LIFE: = 2.6

const HEAP_MAX: = 2.6
const HEAP_FIRST: = 1.05
const HEAP_GROW: = 0.3

const HEAP_NEAR: = 1.9
const STAND_S: = 40.0
const SINK_S: = 22.0

static var enabled: bool = not UserArgs.args.has("--nodiggersoil")

static var dust_on: bool = not UserArgs.args.has("--nodiggerdust")

static var dust_spawned: = 0

var game = null
var _dust_fx: BarrelSmoke = null
var _clods: MultiMesh = null
var _clod_i: = 0
var _clods_mi: MultiMeshInstance3D = null
var _clods_until: = 0.0
var _heaps: MultiMesh = null
var _heaps_mi: MultiMeshInstance3D = null

var _heap_at: = PackedVector3Array()
var _heap_size: = PackedFloat32Array()
var _heap_born: = PackedFloat32Array()
var _heap_i: = 0
var _heap_tick: = 0.0
var _load_mesh: Mesh = null
var _load_mat: Material = null
var _cols: Array = []
var _style: = 0



static func of(g) -> DiggerSoil:
	if g == null or not enabled:
		return null
	var s = g.get_meta(&"digger_soil", null) if g.has_meta(&"digger_soil") else null
	if s != null and is_instance_valid(s):
		return s
	var n: = DiggerSoil.new()
	n.name = "DiggerSoil"
	n._make(g)
	g.add_child(n)
	g.set_meta(&"digger_soil", n)
	return n



static func colours_of(style: int) -> Array:
	if style == MatchConfig.Style.SNOW:
		return [Color(0.2, 0.16, 0.12), Color(0.3, 0.24, 0.18), Color(0.86, 0.89, 0.94), Color(0.4, 0.34, 0.27)]
	if style == MatchConfig.Style.DESERT:
		return [Color(0.6, 0.48, 0.32), Color(0.5, 0.39, 0.25), Color(0.7, 0.59, 0.41), Color(0.56, 0.45, 0.29)]
	return [Color(0.2, 0.15, 0.1), Color(0.28, 0.21, 0.14), Color(0.17, 0.14, 0.08), Color(0.33, 0.27, 0.15)]


func _make(g) -> void :
	game = g
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_style = int(g.cfg.style) if g.get("cfg") != null else 0
	_cols = colours_of(_style)
	var cm: = MultiMesh.new()
	cm.transform_format = MultiMesh.TRANSFORM_3D
	cm.use_colors = true
	cm.use_custom_data = true
	cm.mesh = _clod_mesh()
	cm.instance_count = CLODS
	cm.visible_instance_count = CLODS
	cm.custom_aabb = AABB(Vector3(-4000.0, -50.0, -4000.0), Vector3(8000.0, 200.0, 8000.0))
	_clods = cm
	for i in CLODS:
		cm.set_instance_transform(i, Transform3D(Basis.IDENTITY * 0.001, Vector3(0.0, -500.0, 0.0)))
		cm.set_instance_custom_data(i, Color(0.0, 0.0, 0.0, -100.0))
		cm.set_instance_color(i, Color.BLACK)
	var cmi: = MultiMeshInstance3D.new()
	cmi.name = "Clods"
	cmi.multimesh = cm
	var csm: = ShaderMaterial.new()
	csm.shader = load("res://shaders/soil_clods.gdshader")
	cmi.material_override = csm
	cmi.visible = false
	cmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cmi.custom_aabb = cm.custom_aabb
	add_child(cmi)
	_clods_mi = cmi
	var hm: = MultiMesh.new()
	hm.transform_format = MultiMesh.TRANSFORM_3D
	hm.use_colors = true
	hm.mesh = _heap_mesh()
	hm.instance_count = HEAPS
	hm.visible_instance_count = HEAPS
	hm.custom_aabb = cm.custom_aabb
	_heaps = hm
	_heap_at.resize(HEAPS)
	_heap_size.resize(HEAPS)
	_heap_born.resize(HEAPS)
	for i in HEAPS:
		hm.set_instance_transform(i, Transform3D(Basis.IDENTITY * 0.001, Vector3(0.0, -500.0, 0.0)))
		hm.set_instance_color(i, Color.WHITE)
		_heap_at[i] = Vector3(0.0, -500.0, 0.0)
	var hmi: = MultiMeshInstance3D.new()
	hmi.name = "Heaps"
	hmi.multimesh = hm
	var sm: = ShaderMaterial.new()
	sm.shader = load("res://shaders/soil_heap.gdshader")
	sm.set_shader_parameter(&"col_a", _cols[0])
	sm.set_shader_parameter(&"col_b", _cols[1])
	sm.set_shader_parameter(&"col_c", _cols[3])
	sm.set_shader_parameter(&"snow", 1.0 if _style == MatchConfig.Style.SNOW else 0.0)

	var foot: Color = _cols[3]
	if (_style == MatchConfig.Style.SNOW or _style == MatchConfig.Style.DESERT) and g.has_method("ground_dust_tint"):
		foot = g.ground_dust_tint()
	sm.set_shader_parameter(&"ground", foot)
	hmi.material_override = sm
	hmi.visible = false
	hmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	hmi.custom_aabb = cm.custom_aabb
	add_child(hmi)
	_heaps_mi = hmi
	_load_mesh = hm.mesh

	_load_mat = sm.duplicate() as ShaderMaterial
	_load_mat.set_shader_parameter(&"ground", _cols[1])
	_load_mat.set_shader_parameter(&"snow", 0.0)

	if dust_on:
		var d: = BarrelSmoke.new()

		var share = g.get("_barrel_smoke")
		if d.setup(share as BarrelSmoke if share is BarrelSmoke else null):
			d.name = "DiggerDust"
			add_child(d)
			var mat: ShaderMaterial = d.material_override as ShaderMaterial
			for k: String in DUST_LOOK:
				mat.set_shader_parameter(k, DUST_LOOK[k])
			var look: Array = dust_look(_style)
			mat.set_shader_parameter("lit_col", look[0])
			mat.set_shader_parameter("shade_col", look[1])
			_dust_fx = d
		else:
			d.free()
	set_process(false)




const DUST_LOOK: = {"tint": Vector3.ONE, "density": 1.45, "flash_warmth": 0.0, "erode_end": 0.62, "edge": 0.5, 
	"lump": 0.72, "tear": 0.5, "lobe_spread": 0.3, "soft_dist": 0.6}






static func dust_look(style: int) -> Array:
	if style == MatchConfig.Style.SNOW:
		return [Vector3(0.74, 0.71, 0.66), Vector3(0.4, 0.37, 0.33)]
	if style == MatchConfig.Style.DESERT:
		return [Vector3(0.8, 0.67, 0.48), Vector3(0.46, 0.38, 0.27)]
	return [Vector3(0.6, 0.52, 0.4), Vector3(0.29, 0.25, 0.19)]





func dust(at: Vector3, vel: Vector3, size: float, grow: float, life: float, alpha: float, drag: float, rise: float) -> bool:
	if _dust_fx == null:
		return false
	if game != null and game.get("_sun") != null and is_instance_valid(game._sun):
		_dust_fx.set_light((game._sun as Node3D).global_transform.basis.z)
	var w2: = Weather.dir() * Weather.strength
	_dust_fx.spawn(at, vel, size, grow, life, alpha, drag, rise, Vector3(w2.x, 0.0, w2.y) * 0.5)
	dust_spawned += 1
	return true



func has_dust() -> bool:
	return _dust_fx != null


func _clod_mesh() -> Mesh:
	var s: = SphereMesh.new()
	s.radius = 0.5
	s.height = 0.86
	s.radial_segments = 6
	s.rings = 3
	return s



func _heap_mesh() -> Mesh:
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const RINGS: = 6
	const SEGS: = 14
	var seed_noise: = FastNoiseLite.new()
	seed_noise.seed = 7
	seed_noise.frequency = 0.9
	var verts: = []
	for r in RINGS + 1:
		var row: = []
		var k: = float(r) / float(RINGS)
		for a in SEGS:
			var ang: = float(a) / float(SEGS) * TAU
			var rad: = 1.0 - k * k
			rad = sqrt(maxf(1.0 - k, 0.0)) if r < RINGS else 0.0
			var p: = Vector3(cos(ang) * rad, 0.62 * k, sin(ang) * rad)

			var n: = seed_noise.get_noise_3d(p.x * 2.0, p.y * 2.0, p.z * 2.0)
			p += Vector3(cos(ang), 0.8, sin(ang)) * n * (0.05 + 0.22 * k)
			if r == 0:
				p.y = -0.02
			row.append(p)
		verts.append(row)
	for r in RINGS:
		for a in SEGS:
			var b: = (a + 1) % SEGS
			var p0: Vector3 = verts[r][a]
			var p1: Vector3 = verts[r][b]
			var p2: Vector3 = verts[r + 1][a]
			var p3: Vector3 = verts[r + 1][b]

			for tri in [[p0, p2, p1], [p1, p2, p3]]:
				for q: Vector3 in tri:
					st.set_uv(Vector2(q.x, q.z))
					st.add_vertex(q)
	st.generate_normals()
	return st.commit()



func _now() -> float:
	return Time.get_ticks_msec() * 0.001



func clod(at: Vector3, vel: Vector3, size: float, gy: float, tone: = -1) -> void :
	if _clods == null:
		return
	var i: = _clod_i
	_clod_i = (_clod_i + 1) % CLODS
	var b: = Basis(Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5).normalized(), randf() * TAU)
	var s: = size * randf_range(0.65, 1.3)
	b = b.scaled(Vector3(s, s * randf_range(0.6, 1.0), s * randf_range(0.75, 1.1)))
	_clods.set_instance_transform(i, Transform3D(b, at))
	var c: Color = _cols[tone if tone >= 0 else randi() % _cols.size()]

	c.a = clampf((gy + 16.0) / 128.0, 0.0, 1.0)
	_clods.set_instance_color(i, c)
	_clods.set_instance_custom_data(i, Color(vel.x, vel.y, vel.z, _now()))
	if not _clods_mi.visible:
		_clods_mi.visible = true
	_clods_until = _now() + CLOD_LIFE + 0.2
	set_process(true)



func spray(at: Vector3, dir: Vector3, n: int, speed: float, size: float, gy: float) -> void :
	for _k in n:
		var v: = dir * speed * randf_range(0.5, 1.15)\
		+ Vector3(randf_range(-1.0, 1.0), randf_range(1.2, 3.4), randf_range(-1.0, 1.0)) * (0.45 + speed * 0.28)
		clod(at + Vector3(randf_range(-0.4, 0.4), randf_range(0.0, 0.25), randf_range(-0.4, 0.4)), v, size, gy)



func land(at: Vector3, gy: float, amount: = 1.0) -> void :
	if _heaps == null:
		return
	var best: = -1
	var best_d: = HEAP_NEAR * HEAP_NEAR
	for i in HEAPS:
		var d: = Vector2(_heap_at[i].x - at.x, _heap_at[i].z - at.z).length_squared()
		if d < best_d and _heap_size[i] > 0.0:
			best_d = d
			best = i
	var now: = _now()
	if best < 0:
		best = _heap_i
		_heap_i = (_heap_i + 1) % HEAPS
		_heap_at[best] = Vector3(at.x + randf_range(-0.2, 0.2), gy, at.z + randf_range(-0.2, 0.2))
		_heap_size[best] = HEAP_FIRST * randf_range(0.85, 1.15) * amount
		_heap_yaw(best)
	else:
		_heap_size[best] = minf(_heap_size[best] + HEAP_GROW * amount, HEAP_MAX)
	_heap_born[best] = now
	_write_heap(best, _heap_size[best], 0.0)
	if not _heaps_mi.visible:
		_heaps_mi.visible = true
	set_process(true)


var _yaws: = {}


func _heap_yaw(i: int) -> void :
	_yaws[i] = randf() * TAU


func _write_heap(i: int, size: float, sink: float) -> void :
	var at: = _heap_at[i]
	var b: = Basis(Vector3.UP, float(_yaws.get(i, 0.0))).scaled(Vector3(size, size * lerpf(0.9, 0.35, sink), size))
	at.y -= sink * 0.4 * size
	_heaps.set_instance_transform(i, Transform3D(b, at))


func _process(delta: float) -> void :
	var now: = _now()
	if _clods_mi.visible and now > _clods_until:
		_clods_mi.visible = false
	_heap_tick -= delta
	var sinking: = false
	if _heap_tick <= 0.0:
		_heap_tick = 1.0
		var any: = false
		for i in HEAPS:
			if _heap_size[i] <= 0.0:
				continue
			any = true
			var age: = now - _heap_born[i]
			if age <= STAND_S:
				continue
			var k: = (age - STAND_S) / SINK_S
			if k >= 1.0:
				_heap_size[i] = 0.0
				_heap_at[i] = Vector3(0.0, -500.0, 0.0)
				_heaps.set_instance_transform(i, Transform3D(Basis.IDENTITY * 0.001, _heap_at[i]))
				continue
			sinking = true
			_write_heap(i, _heap_size[i], k)
		if not any:
			_heaps_mi.visible = false
	if not _clods_mi.visible and not _heaps_mi.visible:
		set_process(false)



func load_mesh() -> Mesh:
	return _load_mesh


func load_material() -> Material:
	return _load_mat
