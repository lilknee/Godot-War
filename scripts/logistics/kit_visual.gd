class_name KitVisual
extends RefCounted


















const SHADER = preload("res://shaders/kit_building.gdshader")
const ALBEDO = preload("res://Assets/Buildings/Kit/kit_albedo.png")
const NORMALS = preload("res://Assets/Buildings/Kit/kit_normal.png")
const LAYERS_PATH: = "res://Assets/Buildings/Kit/kit_layers.json"




const BAND: = {"Low": "low", "Mid": "mid", "Upper": "upper", "Roof": "roof", 
	"Stack": "roof", "Dish": "roof", "Dress": "low", "DressHigh": "roof", 
	"Net": "upper", "Scaffold": "low", "Shaft": "low", "Missile": "low"}

const STYLES: = ["grass", "desert", "snow"]


const CAMO: = preload("res://scripts/world/camo_net.gd")

const PIECE_TIME: = 0.07

static var _layers: = PackedVector4Array()
static var _layouts: = {}
static var _puff_tex: Texture2D = null

var f: Node3D
var lay: Dictionary
var parts: Array[Dictionary] = []
var material: ShaderMaterial
var net_material: ShaderMaterial = null
var style: = 1
var _last_progress: = -1.0
var _flag: Node3D
var _scaffold: MeshInstance3D
var _sparks: GPUParticles3D
var _late: Array[Node3D] = []
var _first: = {}
var _q: = PackedVector4Array()
var _t: = PackedVector4Array()
var _pivots: = {}

var _of: = {}
var _lamps: = 1.0
var _rng: = RandomNumberGenerator.new()


static func layout_of(path: String) -> Dictionary:
	if not _layouts.has(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		_layouts[path] = parsed if parsed is Dictionary else {}
	return _layouts[path]




static func layer_table() -> PackedVector4Array:
	if _layers.is_empty():
		var t: = layout_of(LAYERS_PATH)
		for L: Dictionary in t.get("layers", []):
			_layers.append(Vector4(float(L.rough), float(L.metal), float(L.emission), float(L.kind)))
		while _layers.size() < 64:
			_layers.append(Vector4(0.8, 0.0, 0.0, 0.0))
	return _layers




static func style_of(g: Node) -> int:
	if StructureMat.winter:
		return 2
	var cfg = g.get("cfg") if g != null else null
	var st = cfg.get("style") if cfg != null else null
	if st is int and st == MatchConfig.Style.GRASS:
		return 0
	if st is int and st == MatchConfig.Style.SNOW:
		return 2
	return 1


func _init(fac: Node3D, model: PackedScene, layout_path: String) -> void :
	f = fac
	lay = layout_of(layout_path)
	_rng.seed = hash(Vector2(fac.global_position.x, fac.global_position.z)) ^ fac.team
	style = style_of(fac.game)
	material = ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("albedo_array", ALBEDO)
	material.set_shader_parameter("normal_array", NORMALS)
	material.set_shader_parameter("layer_param", layer_table())
	material.set_shader_parameter("style", style)
	material.set_shader_parameter("piece_time", PIECE_TIME)

	material.set_shader_parameter("team_color", 
		DocksVisual.TEAM_PAINT[fac.team % DocksVisual.TEAM_PAINT.size()])
	_q.resize(16)
	_t.resize(16)
	var beacons: = 0
	for k in 16:
		_q[k] = Vector4(0.0, 0.0, 0.0, 1.0)
		_t[k] = Vector4.ZERO
	for k: String in lay.get("pivots", {}):
		var p: Array = lay.pivots[k]
		_pivots[int(k)] = Vector3(float(p[0]), float(p[1]), float(p[2]))
	for k: String in lay.get("groups", {}):
		var what: = String(lay.groups[k])
		if what == "beacon":
			beacons |= 1 << int(k)
		if not _of.has(what):
			_of[what] = PackedInt32Array()
		(_of[what] as PackedInt32Array).append(int(k))
	material.set_shader_parameter("beacon_mask", beacons)
	push_parts()

	var keep: Array = lay.get("style_stages", {}).get(STYLES[style], [])
	var firsts: Dictionary = lay.get("stage_first", {})
	var imported: = model.instantiate() as Node3D
	for child in imported.get_children():
		var mesh: = child as MeshInstance3D
		if mesh == null:
			continue
		var key: = String(mesh.name)
		var stem: = key.split("_")[0]
		imported.remove_child(mesh)
		mesh.owner = null

		if key.contains("_") and not keep.has(key):
			mesh.free()
			continue
		if not BAND.has(stem):
			push_error("Unmapped kit mesh: " + key)
			mesh.free()
			continue
		mesh.material_override = _net() if stem == "Net" else material

		if mesh.mesh != null:
			var box: = mesh.mesh.get_aabb()
			mesh.custom_aabb = box.grow(0.5).merge(AABB(box.position + Vector3(0.0, 6.0, 0.0), box.size))
		if stem == "Scaffold":
			mesh.name = "ConstructionScaffold"
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			fac.add_child(mesh)
			_scaffold = mesh
			continue
		fac._band_node(String(BAND[stem])).add_child(mesh)
		_first[mesh] = float(firsts.get(key, 0.0))
		_track(mesh, key)
	imported.free()


func _track(node: Node3D, key: String) -> void :
	parts.append({"node": node, "rest": node.transform, "key": key})




func set_part(gid: int, xf: Transform3D) -> void :
	var q: = xf.basis.get_rotation_quaternion()
	_q[gid] = Vector4(q.x, q.y, q.z, q.w)
	_t[gid] = Vector4(xf.origin.x, xf.origin.y, xf.origin.z, 0.0)



func move_part(gid: int, offset: Vector3) -> void :
	_q[gid] = Vector4(0.0, 0.0, 0.0, 1.0)
	_t[gid] = Vector4(offset.x, offset.y, offset.z, 0.0)





func spin_part(gid: int, angle: float) -> void :
	var p: Vector3 = _pivots.get(gid, Vector3.ZERO)
	var ca: = cos(angle)
	var sa: = sin(angle)
	_q[gid] = Vector4(0.0, sin(angle * 0.5), 0.0, cos(angle * 0.5))
	_t[gid] = Vector4(p.x - (p.x * ca + p.z * sa), 0.0, p.z - ( - p.x * sa + p.z * ca), 0.0)



func parts_of(what: String) -> PackedInt32Array:
	return _of.get(what, PackedInt32Array())


func push_parts() -> void :
	material.set_shader_parameter("grp_q", _q)
	material.set_shader_parameter("grp_t", _t)




func _net() -> ShaderMaterial:
	if net_material != null:
		return net_material


	var m: = CAMO.make(STYLES[style], Game.faction_of(int(f.get("team"))) if f != null else 0)
	m.set_shader_parameter("panel_metres", 1.3)
	m.set_shader_parameter("wind_amp", 0.12)
	m.set_shader_parameter("wind_metres", 1.5)
	m.set_shader_parameter("hem_height", 0.0)
	m.set_shader_parameter("bleach", 0.08)
	m.set_shader_parameter("camo", true)


	m.set_shader_parameter("camo_metres", 0.9 * CAMO.camo_scale(STYLES[style]))
	m.set_shader_parameter("net_open", 0.42)
	m.set_shader_parameter("net_metres", 0.2)
	net_material = m
	return m



func raise_flag(fac: Node3D) -> void :
	var fl: Array = lay.get("flag", [0.0, 0.0, 0.0])
	var fh: = float(lay.get("flag_h", 8.0))
	fac._box(fac._structure, Vector3(float(fl[0]), fh * 0.5, float(fl[2])), 
		Vector3(0.09, fh, 0.09), StructureMat.mat("steel"))
	fac._flag_at(Vector3(float(fl[0]) + 0.05, fh - 0.55, float(fl[2])), - PI * 0.5, 1.6, 1.0)
	_flag = fac._structure.find_child("Flag", true, false)


func finish_setup(fac: Node3D) -> void :


	for band: Node3D in fac._bands.values():
		for child in band.get_children():
			var n: = child as Node3D
			if n == null or n is GPUParticles3D or n is Light3D:
				continue
			var ours: = false
			for part in parts:
				if part.node == n:
					ours = true
					break
			if not ours and not _late.has(n):
				_late.append(n)
				_track(n, "Finishing")
	_last_progress = -1.0
	set_build_progress(1.0)




func set_build_progress(progress: float) -> void :
	var p: = clampf(progress, 0.0, 1.0)
	if is_equal_approx(p, _last_progress):
		return
	_last_progress = p
	var b: = 2.0 if p >= 1.0 else p * (1.0 + PIECE_TIME)
	material.set_shader_parameter("build", b)
	for part in parts:
		var held = part.node
		if not is_instance_valid(held) or not (held as Node3D).is_inside_tree():
			continue
		var node: Node3D = held
		node.transform = part.rest
		if part.key == "Finishing":
			node.visible = p >= 0.94
		elif node is MeshInstance3D and _first.has(node):

			node.visible = b > float(_first[node])
			if (node as MeshInstance3D).material_override == net_material:
				node.visible = p >= 0.88
		else:
			node.visible = p >= 0.5

	_lamps = smoothstep(0.93, 1.0, p)
	material.set_shader_parameter("lamps", _lamps)
	if is_instance_valid(_flag):
		_flag.visible = p >= 0.94
	if is_instance_valid(_scaffold):
		_scaffold.visible = p > 0.02 and p < 0.97
		_scaffold.scale.y = maxf(0.03, smoothstep(0.02, 0.18, p))
	if is_instance_valid(_sparks):
		_sparks.emitting = p > 0.08 and p < 0.95
		_sparks.position = _build_spot(p)




func _build_spot(p: float) -> Vector3:
	var best: = Vector3(0.0, 1.0, 5.0)
	for s: Array in lay.get("build_spots", []):
		if float(s[0]) <= p:
			best = Vector3(float(s[1]), float(s[2]), float(s[3]))
	return best




func process(_delta: float, _running: bool) -> void :
	pass



func make_construction(fac: Node3D) -> void :
	_sparks = spark_emitter("ConstructionWelding", 24, Vector3(0, 1, 1))
	fac.add_child(_sparks)

	for p: GPUParticles3D in fac._stacks:
		var smoke_mat: = p.draw_pass_1.material as StandardMaterial3D
		if smoke_mat != null:
			smoke_mat.albedo_texture = puff()


static func spark_emitter(nm: String, amount: int, dir: Vector3) -> GPUParticles3D:
	var p: = GPUParticles3D.new()
	p.name = nm
	p.amount = amount
	p.lifetime = 0.5
	p.visibility_aabb = AABB(Vector3(-3, -3, -3), Vector3(6, 6, 6))
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm: = ParticleProcessMaterial.new()
	pm.direction = dir
	pm.spread = 65
	pm.initial_velocity_min = 1.4
	pm.initial_velocity_max = 3.5
	pm.gravity = Vector3(0, -7, 0)
	pm.scale_min = 0.025
	pm.scale_max = 0.06
	p.process_material = pm
	var sphere: = SphereMesh.new()
	sphere.radial_segments = 4
	sphere.rings = 2
	var sm: = StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.albedo_color = Color(1, 0.7, 0.2)
	sm.emission_enabled = true
	sm.emission = Color(1, 0.4, 0.05)
	sm.emission_energy_multiplier = 3.0
	sphere.material = sm
	p.draw_pass_1 = sphere
	return p




static func steam_plume(fac: Node3D, at: Vector3) -> GPUParticles3D:
	var p: = GPUParticles3D.new()
	p.name = "Steam"
	p.position = at
	p.amount = 22
	p.lifetime = 4.5
	p.randomness = 0.5
	p.preprocess = 4.5
	p.draw_order = GPUParticles3D.DRAW_ORDER_VIEW_DEPTH
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_aabb = AABB(Vector3(-4.0, -1.0, -4.0), Vector3(8.0, 9.0, 8.0))
	var pm: = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.18
	pm.direction = Vector3.UP
	pm.spread = 10.0
	pm.initial_velocity_min = 0.6
	pm.initial_velocity_max = 1.1
	pm.gravity = Vector3(0.35, 0.22, 0.25)
	pm.damping_min = 0.3
	pm.damping_max = 0.6
	pm.scale_min = 0.6
	pm.scale_max = 1.2
	var curve: = CurveTexture.new()
	var c: = Curve.new()
	c.add_point(Vector2(0.0, 0.3))
	c.add_point(Vector2(1.0, 1.0))
	curve.curve = c
	pm.scale_curve = curve
	var ramp: = GradientTexture1D.new()
	var g: = Gradient.new()
	g.set_color(0, Color(0.95, 0.96, 0.98, 0.38))
	g.set_color(1, Color(0.95, 0.96, 0.98, 0.0))
	ramp.gradient = g
	pm.color_ramp = ramp
	p.process_material = pm
	var qm: = QuadMesh.new()
	qm.size = Vector2(0.9, 0.9)
	var sm: = StandardMaterial3D.new()
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	sm.vertex_color_use_as_albedo = true
	sm.disable_receive_shadows = true
	sm.proximity_fade_enabled = true
	sm.proximity_fade_distance = 0.6
	sm.albedo_texture = puff()
	qm.material = sm
	p.draw_pass_1 = qm
	p.emitting = true
	fac._structure.add_child(p)
	return p



static func puff() -> Texture2D:
	if _puff_tex != null:
		return _puff_tex
	var image: = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var r: = Vector2((x - 31.5) / 31.5, (y - 31.5) / 31.5).length()
			image.set_pixel(x, y, Color(1, 1, 1, pow(maxf(0.0, 1.0 - r), 1.7)))
	image.generate_mipmaps()
	_puff_tex = ImageTexture.create_from_image(image)
	return _puff_tex
