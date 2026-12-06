class_name VillagePark
extends Node3D





























const MODEL: = "res://Assets/Park/park_props.glb"


const FARM_MODEL: = "res://Assets/Village/farm_props.glb"









const MEMORIAL_MODEL: = "res://Assets/Park/memorial_props.glb"
static var old_memorial: bool = UserArgs.args.has("--oldmemorial")

const STELE_SIZE: = Vector3(1.38, 2.45, 0.42)
const STELE_STEP: = Vector3(2.0, 0.2, 1.1)
const TEX: = "res://Assets/Park/textures/"
const SHADER: = "res://shaders/park_prop.gdshader"



const DRESS: = {
	"paint_green": ["green_metal_rust", Color(1.0, 1.0, 1.0), 1.4, 0.15, 0.7, 0.9, 0.0], 
	"paint_blue": ["blue_metal_plate", Color(1.0, 1.0, 1.0), 1.2, 0.15, 0.7, 0.9, 0.0], 
	"paint_red": ["rusty_painted_metal", Color(0.95, 0.95, 0.95), 1.2, 0.15, 0.7, 0.9, 0.0], 
	"paint_dark": ["green_metal_rust", Color(0.42, 0.46, 0.44), 1.6, 0.2, 0.65, 0.8, 0.0], 
	"iron": ["green_metal_rust", Color(0.26, 0.28, 0.27), 2.0, 0.25, 0.6, 0.6, 0.0], 
	"steel": ["painted_metal_shutter", Color(0.62, 0.62, 0.62), 2.2, 0.55, 0.55, 0.7, 0.0], 
	"chain": ["", Color(0.2, 0.2, 0.21), 1.0, 0.8, 0.5, 0.2, 0.0], 
	"wood": ["weathered_planks", Color(1.05, 1.0, 0.95), 1.1, 0.0, 0.85, 1.0, 0.0], 

	"granite": ["granite_tile_04", Color(0.8, 0.84, 0.92), 0.45, 0.0, 0.75, 1.0, 0.0], 
	"granite_dark": ["granite_tile_04", Color(0.3, 0.31, 0.35), 0.32, 0.05, 0.4, 0.9, 0.0], 

	"wreath": ["", Color(0.08, 0.14, 0.07), 1.0, 0.0, 0.85, 0.8, 0.0], 
	"bronze": ["", Color(0.3, 0.22, 0.12), 1.0, 0.85, 0.42, 0.7, 0.0], 
	"glass": ["", Color(0.86, 0.88, 0.86), 1.0, 0.0, 0.2, 0.5, 0.12], 
	"snow": ["snow_02", Color(1.0, 1.0, 1.0), 0.9, 0.0, 0.85, 0.0, 0.0], 
	"coal": ["", Color(0.035, 0.035, 0.035), 1.0, 0.0, 0.9, 0.0, 0.0], 
	"carrot": ["", Color(0.72, 0.28, 0.07), 1.0, 0.0, 0.7, 0.0, 0.0], 
	"twig": ["weathered_planks", Color(0.55, 0.45, 0.38), 3.0, 0.0, 0.9, 0.3, 0.0], 
	"scarf": ["", Color(0.48, 0.07, 0.07), 1.0, 0.0, 0.95, 0.4, 0.0], 



	"stone": ["granite_tile_04", Color(0.92, 0.88, 0.82), 0.5, 0.0, 0.85, 1.0, 0.0], 
	"stone_cap": ["granite_tile_04", Color(0.78, 0.76, 0.72), 0.45, 0.0, 0.8, 1.0, 0.0], 
	"wood_dark": ["weathered_planks", Color(0.55, 0.48, 0.42), 1.1, 0.0, 0.88, 1.0, 0.0], 
	"water": ["", Color(0.02, 0.025, 0.03), 1.0, 0.0, 0.15, 0.0, 0.0], 
	"ice": ["", Color(0.7, 0.78, 0.84), 1.0, 0.0, 0.12, 0.6, 0.0], 
	"rope": ["", Color(0.42, 0.35, 0.24), 1.0, 0.0, 0.95, 0.3, 0.0], 
	"glow": ["", Color(1.0, 0.74, 0.4), 1.0, 0.0, 0.3, 0.0, 0.8], 
	"barrel": ["weathered_planks", Color(0.72, 0.55, 0.4), 0.9, 0.0, 0.85, 0.9, 0.0], 
	"soil": ["", Color(0.12, 0.09, 0.07), 1.0, 0.0, 0.95, 1.0, 0.0], 
	"straw": ["", Color(0.55, 0.43, 0.24), 1.0, 0.0, 0.9, 0.5, 0.0], 
}


const FOOT: = {
	"swing": Vector3(3.5, 2.4, 1.9), "slide": Vector3(5.0, 2.0, 1.1), 
	"seesaw": Vector3(3.2, 0.9, 0.7), "bench": Vector3(1.85, 0.9, 0.7), 
	"lamp": Vector3(0.35, 3.0, 0.35), "memorial": Vector3(3.4, 1.3, 2.4), 

	"memorial_block": Vector3(3.4, 1.1, 2.4), 
	"snowman_a": Vector3(0.9, 1.6, 0.9), "snowman_b": Vector3(0.75, 1.2, 0.75), 
	"snowman_c": Vector3(0.55, 0.85, 0.55), 


	"well": Vector3(1.75, 0.93, 1.75), "trough": Vector3(0.75, 0.56, 1.9), 
	"cart": Vector3(1.7, 1.2, 4.2), "barrel": Vector3(0.62, 0.92, 0.62), 
	"lantern": Vector3(0.3, 2.6, 0.3), "farm_bench": Vector3(1.64, 0.47, 0.34), 
	"sledge": Vector3(0.52, 0.3, 1.6), 
}


const SOLID: = ["memorial", "memorial_block", "well"]


const SNOWMAN_REACH: = 1.3




var market: MarketSquare = null

var footprints: Array[Rect2] = []
var _arena: Arena = null
var _rng: = RandomNumberGenerator.new()


var _winter: = true

var _place: = {}

var snowmen: Array[Dictionary] = []
var pieces: = 0
static var _meshes: = {}
static var _mats: = {}


func build(arena: Arena, v: VillagePlan, map_seed: int) -> void :
	_arena = arena
	_rng.seed = map_seed ^ 39500
	_winter = arena.style == MatchConfig.Style.SNOW
	var r: = v.park
	if r.size.x <= 0.0 or not ResourceLoader.exists(MODEL):
		return
	var c: = r.get_center()
	var ring: = VillagePlan.PARK_RING_R
	var half_w: = VillagePlan.PARK_PATH_W * 0.5

	var quads: Array[Rect2] = []
	for sx: float in [1.0, -1.0]:
		for sz: float in [1.0, -1.0]:
			var x0: = c.x + sx * (half_w + 1.4)
			var x1: = (r.end.x if sx > 0.0 else r.position.x) - sx * 3.4
			var z0: = c.y + sz * (half_w + 1.4)
			var z1: = (r.end.y if sz > 0.0 else r.position.y) - sz * 3.4
			quads.append(Rect2(minf(x0, x1), minf(z0, z1), absf(x1 - x0), absf(z1 - z0)))

	var order: = [0, 1, 2, 3]
	for i in range(3, 0, -1):
		var j: = _rng.randi_range(0, i)
		var t: int = order[i]
		order[i] = order[j]
		order[j] = t

	if market == null:
		_playground(quads[order[0]], c)
		if _winter:
			_snowmen(quads[order[1]], c)
		else:
			_quiet(quads[order[1]], c)
	_memorial(quads[order[2]], c)
	if market == null:
		_quiet(quads[order[3]], c)

	for k in 4:
		var dir: = [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)][k] as Vector2
		var edge: = (r.size.x * 0.5) if absf(dir.x) > 0.0 else (r.size.y * 0.5)
		var mid: = c + dir * (ring + (edge - ring) * 0.5)
		var side: = Vector2( - dir.y, dir.x) * (1.0 if _rng.randf() < 0.5 else -1.0)
		var bench_at: = mid + side * (half_w + 0.75)
		if market == null:
			_put("bench", bench_at, _yaw_to(bench_at, mid))
		_put("lamp", mid - side * (half_w + 0.5) + dir * 3.0, _rng.randf() * TAU)

	for qi in [order[2], order[3]]:
		var qc: Vector2 = quads[qi].get_center()
		var dir: = (qc - c).normalized()
		_put("lamp", c + dir * (ring + half_w + 0.6), 0.0)
	if market != null:
		market.lay(arena, r, c, quads, [order[0], order[1], order[3]], footprints, map_seed)
	_draw()
	if UserArgs.args.has("--parklog"):
		for kind: String in _place:
			for t: Transform3D in _place[kind]:
				print("[park] %s at %.1f, %.1f" % [kind, t.origin.x, t.origin.z])
		for sm: Dictionary in snowmen:
			print("[park] snowman at %.1f, %.1f" % [sm.at.x, sm.at.z])
		print("[park] rect %s" % str(r))




func _playground(q: Rect2, c: Vector2) -> void :


	var fx: = 1.0 if q.get_center().x > c.x else -1.0
	var fz: = 1.0 if q.get_center().y > c.y else -1.0
	var at: = func(sx: float, sz: float) -> Vector2:
		return q.get_center() + Vector2(fx * (sx - 0.5) * q.size.x, fz * (sz - 0.5) * q.size.y)
	var long_x: = q.size.x >= q.size.y
	_put("swing", at.call(0.7, 0.72), 0.0 if long_x else PI * 0.5)
	_put("slide", at.call(0.36, 0.78), (PI * 0.5 if long_x else 0.0) + (PI if _rng.randf() < 0.5 else 0.0))
	_put("seesaw", at.call(0.72, 0.3), PI * 0.5 if long_x else 0.0)
	var b: Vector2 = at.call(0.3, 0.34)
	_put("bench", b, _yaw_to(b, at.call(0.55, 0.62)))




func _snowmen(q: Rect2, c: Vector2) -> void :
	var m: = q.get_center() + Vector2(_rng.randf_range(-2.0, 2.0), _rng.randf_range(-2.0, 2.0))
	var kinds: = ["snowman_a", "snowman_b", "snowman_c"]
	for i in kinds.size():
		var at: = m + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(1.4, 3.2) * float(i)
		var face: = _yaw_to(at, c) + _rng.randf_range(-0.6, 0.6)
		var node: = _single(kinds[i], at, face)
		if node == null:
			continue
		var f: Vector3 = FOOT[kinds[i]]
		var box: = _arena.add_box(Vector3(at.x, 0.0, at.y), f, null, 
			{"dress": false, "slots": false, "sight": false})
		snowmen.append({"node": node, "box": box, "at": Vector3(at.x, 0.0, at.y), 
			"r": f.x * 0.5, "down": false})




func _memorial(q: Rect2, c: Vector2) -> void :
	var m: = q.get_center()
	var yaw: = _yaw_to(m, c)
	var fwd: = (c - m).normalized()


	if not old_memorial and ResourceLoader.exists(MEMORIAL_MODEL):
		yaw = snappedf(yaw, PI * 0.5)
		fwd = Vector2(sin(yaw), cos(yaw))
		_put("memorial_block", m, yaw)
		var b: = Basis(Vector3.UP, yaw)
		var top: float = (FOOT["memorial_block"] as Vector3).y
		_arena.add_collider(Vector3(m.x, top + STELE_STEP.y * 0.5, m.y), STELE_STEP, b)
		_arena.add_collider(Vector3(m.x, top + STELE_STEP.y + STELE_SIZE.y * 0.5, m.y), STELE_SIZE, b)
	else:
		_put("memorial", m, yaw)
	var side: = Vector2( - fwd.y, fwd.x)
	for s: float in [-1.0, 1.0]:
		var b: = m + fwd * 4.6 + side * s * 1.4
		_put("bench", b, _yaw_to(b, m))



func _quiet(q: Rect2, c: Vector2) -> void :
	var m: = q.get_center()
	for s: float in [-1.0, 1.0]:
		var b: = m + Vector2(s * 2.6, _rng.randf_range(-1.5, 1.5))
		_put("bench", b, _yaw_to(b, c))




func _yaw_to(at: Vector2, to: Vector2) -> float:
	var d: = to - at
	return atan2(d.x, d.y)




const FRONT: = {"bench": PI}


func _put(kind: String, at: Vector2, yaw: float) -> void :
	yaw += float(FRONT.get(kind, 0.0))
	if not _place.has(kind):
		_place[kind] = []
	(_place[kind] as Array).append(Transform3D(Basis(Vector3.UP, yaw), Vector3(at.x, 0.0, at.y)))
	var f: Vector3 = FOOT.get(kind, Vector3.ONE)


	var b: = Basis(Vector3.UP, yaw)
	var ex: = absf(b.x.x) * f.x * 0.5 + absf(b.z.x) * f.z * 0.5
	var ez: = absf(b.x.z) * f.x * 0.5 + absf(b.z.z) * f.z * 0.5





	var opts: = {"dress": false, "slots": false, "sight": false, "body": false}
	if kind in SOLID:
		opts = {"dress": false}
	_arena.add_box(Vector3(at.x, 0.0, at.y), Vector3(ex * 2.0, f.y, ez * 2.0), null, opts)
	footprints.append(Rect2(at.x - ex, at.y - ez, ex * 2.0, ez * 2.0))
	pieces += 1



func _single(kind: String, at: Vector2, yaw: float) -> Node3D:
	var mesh: = _mesh(kind, _winter)
	if mesh == null:
		return null
	var mi: = MeshInstance3D.new()
	mi.name = kind
	mi.mesh = mesh
	mi.transform = Transform3D(Basis(Vector3.UP, yaw), Vector3(at.x, 0.0, at.y))
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mi)
	pieces += 1
	return mi



func _draw() -> void :
	for kind: String in _place:
		var rows: Array = _place[kind]
		var mesh: = _mesh(kind, _winter)
		if mesh == null or rows.is_empty():
			continue
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = rows.size()
		var box: = AABB()
		for i in rows.size():
			var t: Transform3D = rows[i]
			mm.set_instance_transform(i, t)
			box = (t * mesh.get_aabb()) if i == 0 else box.merge(t * mesh.get_aabb())
		mm.custom_aabb = box.grow(0.5)
		var mmi: = MultiMeshInstance3D.new()
		mmi.name = "Park_" + kind
		mmi.multimesh = mm
		mmi.custom_aabb = mm.custom_aabb
		mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(mmi)






static func warm(winter: = true) -> int:
	if not ResourceLoader.exists(MODEL):
		return 0
	var ps: = load(MODEL) as PackedScene
	if ps == null:
		return 0
	var root: = ps.instantiate()
	var names: Array[String] = []
	for n in root.find_children("*", "MeshInstance3D", true, false):
		names.append(String(n.name))
	root.free()

	if not old_memorial and ResourceLoader.exists(MEMORIAL_MODEL):
		names.append("memorial_block")
	var made: = 0
	for nm in names:
		if not _meshes.has("%s|%s" % [nm, winter]):
			_mesh(nm, winter)
			made += 1
	return made




static func _mesh(kind: String, winter: = true) -> Mesh:
	var key: = "%s|%s" % [kind, winter]
	if _meshes.has(key):
		return _meshes[key]
	var out: ArrayMesh = null
	var ps: = load(MODEL) as PackedScene

	if kind == "memorial_block" and ResourceLoader.exists(MEMORIAL_MODEL):
		ps = load(MEMORIAL_MODEL) as PackedScene
	elif ps != null and ResourceLoader.exists(FARM_MODEL):
		var probe: = ps.instantiate()
		var has: = probe.find_child(kind, true, false) != null
		probe.free()
		if not has:
			ps = load(FARM_MODEL) as PackedScene
	if ps != null:
		var root: = ps.instantiate()
		var node: = root.find_child(kind, true, false) as MeshInstance3D
		if node != null and node.mesh is ArrayMesh:
			var src: = node.mesh as ArrayMesh
			out = ArrayMesh.new()
			for si in src.get_surface_count():
				out.add_surface_from_arrays(src.surface_get_primitive_type(si), MeshRead.arrays(src, si), 
					[], {}, TerrainProps._custom_flags(src, si))
				var nm: = String(src.surface_get_material(si).resource_name) if src.surface_get_material(si) != null else ""
				out.surface_set_material(si, _mat(nm, winter))
		root.free()
	_meshes[key] = out
	return out


static func _mat(name: String, winter: = true) -> ShaderMaterial:
	var key: = "%s|%s" % [name, winter]
	if _mats.has(key):
		return _mats[key]
	var d: Array = DRESS.get(name, ["", Color(0.5, 0.5, 0.5), 1.0, 0.0, 0.7, 0.8, 0.0])
	var m: = ShaderMaterial.new()
	m.shader = load(SHADER)
	var plate: = str(d[0])
	if plate != "":
		m.set_shader_parameter("tex_albedo", load(TEX + plate + "_diff_1k.jpg"))
		m.set_shader_parameter("tex_rough", load(TEX + plate + "_rough_1k.jpg"))
		m.set_shader_parameter("has_tex", 1.0)
	else:
		m.set_shader_parameter("has_tex", 0.0)
	m.set_shader_parameter("tex_snow", load(TEX + "snow_02_diff_1k.jpg"))
	m.set_shader_parameter("tint", d[1])
	m.set_shader_parameter("flat_col", d[1])
	m.set_shader_parameter("tex_scale", 1.0 / maxf(float(d[2]), 0.05))
	m.set_shader_parameter("metal", d[3])
	m.set_shader_parameter("rough", d[4])
	m.set_shader_parameter("snow_lie", float(d[5]) if winter else 0.0)
	m.set_shader_parameter("glow", d[6])
	_mats[key] = m
	return m






func blast(at: Vector3, radius: float, power: float, ramming: bool, out: Array) -> void :

	if market != null:
		market.blast(at, radius, power, ramming, out)
	if snowmen.is_empty() or power < 0.05:
		return
	for s: Dictionary in snowmen:
		if s.down:
			continue
		var d: = Vector2(at.x - s.at.x, at.z - s.at.z).length()
		if d > radius * SNOWMAN_REACH + float(s.r) and not (ramming and d < float(s.r) + radius):
			continue
		s.down = true
		var node: Node3D = s.node
		if is_instance_valid(node):


			var away: = Vector3(s.at.x - at.x, 0.0, s.at.z - at.z)
			var yaw: = atan2(away.x, away.z) if away.length() > 0.1 else 0.0
			var h: = absi(hash(Vector2i(roundi(s.at.x * 10.0), roundi(s.at.z * 10.0))))
			node.transform = Transform3D(Basis(Vector3.UP, yaw + float(h % 100) * 0.01)
				.scaled(Vector3(1.45, 0.2, 1.25)), (s.at as Vector3) + away.normalized() * 0.3)
		_puff(s.at as Vector3, float(s.r))
		if UserArgs.args.has("--parklog"):
			print("[park] snowman down at %.1f, %.1f (box %d)" % [s.at.x, s.at.z, int(s.box)])
		if int(s.box) >= 0:
			var rect: Rect2 = _arena.remove_box(int(s.box))
			out.append({"box": int(s.box), "rect": rect})



func _puff(at: Vector3, r: float) -> void :
	var p: = puff_node(r)
	p.position = at + Vector3(0.0, r * 1.2, 0.0)
	add_child(p)
	p.emitting = true
	get_tree().create_timer(2.5).timeout.connect(p.queue_free)





static func puff_node(r: float) -> CPUParticles3D:
	var p: = CPUParticles3D.new()
	p.one_shot = true
	p.emitting = false
	p.amount = 48
	p.lifetime = 1.6
	p.explosiveness = 0.95
	p.direction = Vector3.UP
	p.spread = 70.0
	p.initial_velocity_min = 2.0
	p.initial_velocity_max = 5.5
	p.gravity = Vector3(0.0, -7.0, 0.0)
	p.damping_min = 1.5
	p.damping_max = 3.0
	p.scale_amount_min = 0.06
	p.scale_amount_max = 0.22
	var q: = QuadMesh.new()
	q.size = Vector2(1.0, 1.0)
	var m: = StandardMaterial3D.new()
	m.albedo_color = Color(0.93, 0.94, 0.97)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	m.roughness = 0.9
	q.material = m
	p.mesh = q
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = r
	return p


func summary() -> String:
	var n: = 0
	for k in _place:
		n += (_place[k] as Array).size()
	return "park: %d pieces, %d snowmen%s" % [n + snowmen.size(), snowmen.size(), 
		("; " + market.summary()) if market != null else ""]
