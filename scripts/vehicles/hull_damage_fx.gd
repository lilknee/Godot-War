class_name HullDamageFX
extends Node3D





























































enum Kind{PUFF, PUFF_HOT, PUFF_HIGH, FLAME, COLUMN, BLAZE}

const SHEET: = "res://Assets/Explosions/baked/exp_ue_cookoff_2.png"
const SHEET_JSON: = "res://Assets/Explosions/baked/exp_ue_cookoff_2.json"
const SHADER: = "res://shaders/hull_smoke.gdshader"
const HOLE_SHADER: = "res://shaders/hull_hole.gdshader"
const BURNT_SHADER: = "res://shaders/hull_burnt.gdshader"


static var enabled: = not UserArgs.args.has("--oldhullsmoke")






static var old_ring_deck: = UserArgs.args.has("--oldringdeck")



const LOOPS: = 6
const PUFFS: = 96

const SOURCES: = 4





const SMOKE_HP: = 0.62
const BURN_HP: = 0.36


const SMOULDER_T: = 30.0
const ENGINE_T: = 28.0

const TIER_EVERY: = 0.4


const SPACING: = 1.1

const MAX_EMIT: = 3







const K_A: Array[Vector4] = [
	Vector4(0.0, 5.0, 0.0, 0.0), 
	Vector4(0.0, 6.0, 0.0, 0.35), 
	Vector4(0.0, 4.0, 0.0, 0.0), 
	Vector4(16.0, 13.0, 0.0, 1.0), 
	Vector4(18.0, 12.0, 20.0, 1.0), 
	Vector4(18.0, 12.0, 20.0, 1.0), 
]
const K_B: Array[Vector4] = [
	Vector4(1.0, 0.35, 1.5, 0.75), 
	Vector4(1.0, 0.25, 1.5, 0.6), 
	Vector4(1.0, 1.2, 2.0, 0.72), 
	Vector4(1.0, 1.5, 2.5, 0.55), 
	Vector4(120.0, 5.0, 6.0, 0.62), 
	Vector4(120.0, 3.0, 6.0, 0.55), 
]
const K_C: Array[Vector4] = [
	Vector4(1.0, 0.3, 0.55, 0.0), 
	Vector4(1.0, 0.3, 0.5, 0.0), 
	Vector4(1.0, 0.3, 0.6, 0.0), 
	Vector4(0.42, 0.0, 0.0, 0.0), 
	Vector4(1.0, 0.0, 0.0, 0.11), 
	Vector4(0.5, 0.0, 0.0, 0.0), 
]



const PUFF_CELLS: = Vector2i(100, 112)
const HIGH_CELLS: = Vector2i(104, 114)
const FLAME_CELLS: = Vector2i(86, 94)
const COLUMN_CELLS: = Vector2i(96, 102)



const TAIL_FROM: = Vector2(0.55, 0.62)
const TAIL_SPAN: = 0.085
const TAIL_LATER: = 0.07


const FLAME_SCALE: = 0.27
const BLAZE_SCALE: = 0.36



const PUFF_WIN: = Vector2(0.15, 0.5)
const HOT_WIN: = Vector2(0.3, 0.55)
const HIGH_WIN: = Vector2(0.02, 0.25)




const PUFF_SIZE: = Vector2(1.1, 4.2)
const PUFF_LIFE: = Vector2(5.5, 7.0)
const PUFF_RISE: = 0.8
const PUFF_RATE: = 2.6
const HOT_SIZE: = Vector2(1.6, 6.0)
const HOT_LIFE: = Vector2(6.5, 8.5)
const HOT_RISE: = 1.6
const HOT_RATE: = 3.6
const HIGH_SIZE: = Vector2(3.5, 8.5)
const HIGH_LIFE: = Vector2(9.0, 12.0)
const HIGH_RISE: = 0.8
const HIGH_RATE: = 1.1
const BURST: = 3
const BURST_SIZE: = Vector2(1.0, 3.6)
const BURST_LIFE: = Vector2(3.5, 4.5)
const BURST_THROW: = 3.5
const EJECT: = 1.1

const INHERIT: = 0.6




const FLAME_H: = 8.0
const COLUMN_H: = {"tank": 14.0, "ifv": 11.0, "other": 9.0}

var _aspect: = 0.42969


const WIND_LEAN: = 0.22
const MOTION_LEAN: = 0.12
const LEAN_MAX: = 1.6



const RING_SHARE: = 0.68
const HOLE_DEPTH: = 1.3
const HOLE_HALO: = 0.9






const RING_DECK: = {
	"leopard.scn": 0.042, 
	"kub.scn": 0.062, 
}

const GRIT_DECK: = 7
const GRIT_GROUND: = 16


static var _sheet: Texture2D = null
static var _sheet_half: = false
static var _grid: = Vector2(15.0, 10.0)
static var _frames: = 150.0
static var _deck: = 0.0848
static var _cell_aspect: = 0.42969
static var _shader: Shader = null
static var _hole_shader: Shader = null
static var _burnt_shader: Shader = null
static var _quad: QuadMesh = null
static var _grit_mesh: BoxMesh = null
static var _grit_mat: StandardMaterial3D = null

static var puffs_let_go: = 0
static var holes_made: = 0
static var burning_hulls: = 0

var v: Vehicle = null
var _mmi: MultiMeshInstance3D = null
var _mm: MultiMesh = null
var _mat: ShaderMaterial = null


var _fmmi: MultiMeshInstance3D = null
var _fmm: MultiMesh = null
var _fmat: ShaderMaterial = null
var _plate: Dictionary = {}
var _cursor: = 0
var _rng: = RandomNumberGenerator.new()

var _sources: Array[Dictionary] = []

var _loops: Array[Dictionary] = []
var _burn_src: = -1
var burning: = false
var wrecked: = false
var _tier_t: = 0.0
var _last_pos: = Vector3.INF
var _vel: = Vector3.ZERO
var _lean: = Vector3.ZERO
var _wind: = Vector3.ZERO
var hole: MeshInstance3D = null
var grit: MultiMeshInstance3D = null

var _rear_hit: = false

var _seen_until: = -1.0


static func now() -> float:
	return SimClock.ms() * 0.001




static func prepare() -> void :
	if not enabled:
		return
	if _shader == null:
		_shader = load(SHADER)
		_hole_shader = load(HOLE_SHADER)
		_burnt_shader = load(BURNT_SHADER)


		if old_ring_deck:
			var old: = Shader.new()
			old.code = _hole_shader.code.replace("render_mode blend_mix, depth_prepass_alpha, cull_back;", 
				"render_mode blend_mix, depth_draw_never, cull_back;")
			_hole_shader = old
	if _sheet != null and _sheet_half == FxSheets.half:
		return
	_sheet = null
	if not ResourceLoader.exists(SHEET):
		push_warning("HullDamageFX: no %s -- hulls smoke as before" % SHEET)
		return
	_sheet = load(FxSheets.path(SHEET)) as Texture2D
	_sheet_half = FxSheets.half
	if FileAccess.file_exists(SHEET_JSON):
		var meta: Variant = JSON.parse_string(FileAccess.get_file_as_string(SHEET_JSON))
		if meta is Dictionary:
			_grid = Vector2(float(meta.get("cols", 15)), float(meta.get("rows", 10)))
			_frames = float(meta.get("frames", _grid.x * _grid.y))
			_deck = float(meta.get("deck", 0.0848))
			_cell_aspect = maxf(float(meta.get("cell_aspect", 0.42969)), 0.05)




static func release() -> void :
	_sheet = null











static func warm(holder: Node3D, hulls: Array) -> int:
	if not ready_to_draw() or holder == null:
		return 0
	var made: = 0
	if _quad == null:
		_quad = QuadMesh.new()
		_quad.size = Vector2.ONE
		_quad.subdivide_depth = 4
	var sm: = ShaderMaterial.new()
	sm.shader = _shader
	sm.set_shader_parameter(&"sheet", _sheet)
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = _quad
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D(Basis().scaled(Vector3.ONE * 0.3), Vector3.ZERO))
	mm.set_instance_custom_data(0, Color(0.0, 0.0, 0.0, 0.0))
	var smoke: = MultiMeshInstance3D.new()
	smoke.multimesh = mm
	smoke.material_override = sm
	smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	smoke.custom_aabb = AABB(Vector3(-2.0, -2.0, -2.0), Vector3(4.0, 4.0, 4.0))
	holder.add_child(smoke)
	made += 1
	if _hole_shader != null:
		var pm: = PlaneMesh.new()
		pm.size = Vector2.ONE * 0.4
		var hm: = ShaderMaterial.new()
		hm.shader = _hole_shader
		hm.render_priority = -1
		var hole_w: = MeshInstance3D.new()
		hole_w.mesh = pm
		hole_w.material_override = hm
		hole_w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hole_w.position = Vector3(0.6, 0.0, 0.0)
		holder.add_child(hole_w)
		made += 1
	if _grit_mesh == null:
		_grit_mesh = BoxMesh.new()
		_grit_mesh.size = Vector3.ONE
		_grit_mat = StandardMaterial3D.new()
		_grit_mat.vertex_color_use_as_albedo = true
		_grit_mat.roughness = 0.9
		_grit_mat.metallic = 0.2
	var gm: = MultiMesh.new()
	gm.transform_format = MultiMesh.TRANSFORM_3D
	gm.use_colors = true
	gm.mesh = _grit_mesh
	gm.instance_count = 1
	gm.set_instance_transform(0, Transform3D(Basis().scaled(Vector3.ONE * 0.2), Vector3(-0.6, 0.0, 0.0)))
	gm.set_instance_color(0, Color(0.05, 0.05, 0.05))
	var grit_w: = MultiMeshInstance3D.new()
	grit_w.multimesh = gm
	grit_w.material_override = _grit_mat
	grit_w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(grit_w)
	made += 1

	var shown: = {}
	for v in hulls:
		if not is_instance_valid(v) or not (v is Vehicle) or (v as Vehicle).heli != null:
			continue
		var burnt: = burnt_material(v as Vehicle)
		if burnt == null:
			continue
		var stack: Array[Node] = [v as Node]
		while not stack.is_empty():
			var n: Node = stack.pop_back()
			for c in n.get_children():
				stack.append(c)
			if not (n is MeshInstance3D) or n.has_meta(&"foliage"):
				continue
			var src: = n as MeshInstance3D
			if src.mesh == null or shown.has(src.mesh.get_instance_id()):
				continue
			shown[src.mesh.get_instance_id()] = true
			var copy: = MeshInstance3D.new()
			copy.mesh = src.mesh
			copy.skeleton = NodePath()
			for si in src.get_surface_override_material_count():
				copy.set_surface_override_material(si, src.get_surface_override_material(si))
			copy.material_override = src.material_override
			copy.material_overlay = burnt
			copy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			copy.scale = Vector3.ONE * 0.05
			copy.position = Vector3(float(made % 6) * 0.3 - 0.75, -0.3, 0.9)
			holder.add_child(copy)
			made += 1
	return made


static func ready_to_draw() -> bool:
	return enabled and _sheet != null and _shader != null



static func of(veh: Vehicle) -> HullDamageFX:
	if veh == null or not ready_to_draw() or veh.heli != null:
		return null
	if veh.damage_fx != null and is_instance_valid(veh.damage_fx):
		return veh.damage_fx
	var fx: = HullDamageFX.new()
	fx.name = "DamageFX"
	fx.v = veh
	veh.add_child(fx)
	fx._build()
	veh.damage_fx = fx
	return fx






static func on_hit(veh: Vehicle, world: Vector3, out: Vector3, through: float, zone: int) -> void :
	var fx: = of(veh)
	if fx == null or veh.dead:
		return
	fx._hit(world, out, through, zone)




static func on_glance(veh: Vehicle, at: Vector3) -> void :
	if not enabled or veh == null or veh.dead or veh.heli != null:
		return
	var pressed: = press(veh, at)
	var world: Vector3 = veh.to_global(pressed[0])
	var out: Vector3 = (veh.global_basis * (pressed[1] as Vector3)).normalized()
	VehicleSkin.gouge(veh, world, 0.42)
	var fx: = of(veh)
	if fx == null:
		return
	fx._glance(world, out)




static func on_wreck(veh: Vehicle) -> void :
	var fx: = of(veh)
	if fx == null:
		return
	fx._wreck()





static func on_dressing(veh: Vehicle, ring: Dictionary) -> void :
	if ring.is_empty() or veh._turret == null or veh._turret.get_parent() != veh:
		return
	var fx: = of(veh)
	if fx == null:
		return
	fx.wrecked = true
	fx._make_hole(ring, false)
	fx._make_grit(ring, false)






static func tick_hull(veh: Vehicle, delta: float) -> void :
	var fx: = veh.damage_fx
	if fx == null:
		if veh.dead or not enabled or veh.hp >= veh.max_hp() * SMOKE_HP:
			return
		fx = of(veh)
		if fx == null:
			return
	fx.tick(delta)






static func net_state(veh: Vehicle) -> int:
	var fx: = veh.damage_fx
	if fx == null or not is_instance_valid(fx):
		return 0
	var smoking: = veh.dead or veh.hp < veh.max_hp() * SMOKE_HP
	return (1 if smoking else 0) | (2 if fx.burning else 0) | (4 if fx.wrecked else 0)\
	| (8 if fx.hole != null else 0)



static func on_burn_out(veh: Vehicle) -> void :
	if veh.damage_fx != null and is_instance_valid(veh.damage_fx):
		veh.damage_fx._sources.clear()




static func press(veh: Vehicle, at: Vector3) -> Array:
	var box: Vector3 = Vehicle.HULL[veh.kind]
	var half: = box * 0.5
	var local: = veh.to_local(at)
	var surf: = Vector3(clampf(local.x, - half.x, half.x), 
		clampf(local.y, 0.0, box.y), clampf(local.z, - half.z, half.z))
	var dx: = half.x - absf(surf.x)
	var dz: = half.z - absf(surf.z)
	var dy: = box.y - surf.y
	var n: = Vector3.UP
	if dy <= minf(dx, dz):
		surf.y = box.y
	elif dx <= dz:
		n = Vector3(signf(surf.x) if absf(surf.x) > 0.01 else 1.0, 0.0, 0.0)
		surf.x = n.x * half.x
	else:
		n = Vector3(0.0, 0.0, signf(surf.z) if absf(surf.z) > 0.01 else -1.0)
		surf.z = n.z * half.z
	return [surf, n]




static func ring_of(veh: Vehicle) -> Dictionary:
	var t: Node3D = veh._turret
	if t == null or not is_instance_valid(t):
		return {}
	var box: AABB = veh._mesh_bounds(t)
	if box.size == Vector3.ZERO:
		return {}
	var sc: = t.global_basis.get_scale()
	var foot: = minf(box.size.x * sc.x, box.size.z * sc.z)
	var under: = t.global_position + Vector3.UP * box.position.y * sc.y

	if not old_ring_deck:
		under += Vector3.UP * deck_rise(veh) * sc.y
	return {"centre": veh.to_local(under), "radius": clampf(foot * 0.5 * RING_SHARE, 0.8, 1.6)}



static func deck_rise(veh: Vehicle) -> float:
	var model: = veh.get_node_or_null("Model")
	if model == null:
		return 0.0
	return float(RING_DECK.get(model.scene_file_path.get_file(), 0.0))




static func burnt_material(veh: Vehicle) -> Material:
	if not ready_to_draw() or _burnt_shader == null:
		return null
	var m: = ShaderMaterial.new()
	m.shader = _burnt_shader
	var seat: = veh.to_global(Vector3(0.0, Vehicle.HULL[veh.kind].y * 0.8, 0.0))
	if veh._turret != null and is_instance_valid(veh._turret):
		seat = veh._turret.global_position
	m.set_shader_parameter(&"seat", seat)
	m.set_shader_parameter(&"seat_reach", Vehicle.HULL[veh.kind].z * 0.48)
	m.set_shader_parameter(&"born", now())
	m.set_shader_parameter(&"burn_time", _burn_s())
	return m


static func _burn_s() -> float:
	return Vehicle.burn_time if Vehicle.burn_time < 1000000.0 else 1000000.0




func _build() -> void :
	_rng.seed = hash(Vector2i(roundi(v.global_position.x * 8.0), roundi(v.global_position.z * 8.0)))\
	^ v.get_instance_id()
	_aspect = _cell_aspect




func _ensure_mm() -> void :
	if _mm != null:
		return
	if _quad == null:
		_quad = QuadMesh.new()
		_quad.size = Vector2.ONE

		_quad.subdivide_depth = 4
	_mat = ShaderMaterial.new()
	_mat.shader = _shader
	_mat.set_shader_parameter(&"sheet", _sheet)
	_mat.set_shader_parameter(&"grid", _grid)
	_mat.set_shader_parameter(&"frames", _frames)
	_mat.set_shader_parameter(&"deck", _deck)
	_mat.set_shader_parameter(&"cell_aspect", _cell_aspect)



	var kb: = PackedVector4Array(K_B)
	kb[Kind.COLUMN] = Vector4(_burn_s() * 0.85, kb[Kind.COLUMN].y, kb[Kind.COLUMN].z, kb[Kind.COLUMN].w)
	_mat.set_shader_parameter(&"kinds", PackedVector4Array(K_A))
	_mat.set_shader_parameter(&"kinds_b", kb)
	_mat.set_shader_parameter(&"kinds_c", PackedVector4Array(K_C))
	var w2: = Weather.dir() * (Weather.strength * MuzzleBlastFX.WIND_MS)
	_wind = Vector3(w2.x, 0.0, w2.y)
	_mat.set_shader_parameter(&"wind", _wind)
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	_mm.mesh = _quad
	_mm.instance_count = LOOPS + PUFFS


	_mm.custom_aabb = AABB(Vector3(-45.0, -4.0, -45.0), Vector3(90.0, 40.0, 90.0))
	for i in _mm.instance_count:
		_mm.set_instance_transform(i, Transform3D(Basis(), Vector3.ZERO))
		_mm.set_instance_custom_data(i, Color(-1000000.0, -1000000.0, 0.0, 0.0))
	_mmi = MultiMeshInstance3D.new()
	_mmi.name = "Smoke"
	_mmi.multimesh = _mm
	_mmi.material_override = _mat
	_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	_mmi.top_level = true
	_mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


	_mmi.sorting_use_aabb_center = false
	_mmi.sorting_offset = -1.5
	add_child(_mmi)
	_last_pos = v.global_position
	_anchor(v.global_position)
	_set_lean()




func _wake() -> void :
	_ensure_mm()
	if _last_pos == Vector3.INF:
		_last_pos = v.global_position
		_anchor(v.global_position)
		_set_lean()


func _anchor(at: Vector3) -> void :
	_mmi.global_transform = Transform3D(Basis(), at)
	_mat.set_shader_parameter(&"anchor", at)
	if _fmmi != null:
		_fmmi.global_transform = Transform3D(Basis(), at)
		_fmat.set_shader_parameter(&"anchor", at)


func _set_lean() -> void :
	var l: = _wind * WIND_LEAN - Vector3(_vel.x, 0.0, _vel.z) * MOTION_LEAN
	if l.length() > LEAN_MAX:
		l = l.normalized() * LEAN_MAX
	_lean = l
	_mat.set_shader_parameter(&"lean", l)
	if _fmat != null:
		_fmat.set_shader_parameter(&"lean", l)






func _ensure_fire() -> bool:
	if _fmm != null:
		return true
	var plates: Array = []
	if v.game != null and v.game.has_method("cookoff_plates"):
		for p: Dictionary in v.game.cookoff_plates():



			var tex: Texture2D = p.get("tex")
			var path: = tex.resource_path if tex != null else ""
			if not (path.contains("geyser") or path.contains("fountain")):
				plates.append(p)
	if plates.is_empty():
		return false
	_ensure_mm()
	var pick: = posmod(hash(Vector2i(roundi(v.global_position.x), roundi(v.global_position.z))), 
		plates.size())
	_plate = plates[pick]
	_fmat = ShaderMaterial.new()
	_fmat.shader = _shader
	var grid: Vector2 = _plate.get("grid", Vector2(12, 8))
	var frames: = grid.x * grid.y
	var life: float = clampf(float(_plate.get("life", 6.5)), 3.0, 12.0)
	_fmat.set_shader_parameter(&"sheet", _plate["tex"])
	_fmat.set_shader_parameter(&"grid", grid)
	_fmat.set_shader_parameter(&"frames", frames)
	_fmat.set_shader_parameter(&"deck", float(_plate.get("deck", 0.08)))
	_fmat.set_shader_parameter(&"cell_aspect", float(_plate.get("aspect", 0.42)))
	_fmat.set_shader_parameter(&"pm_srgb", 1.0 if float(_plate.get("metres", 0.0)) > 0.0 else 0.0)
	_fmat.set_shader_parameter(&"fire_energy", CookoffFX.XG_FIRE_ENERGY
		if float(_plate.get("metres", 0.0)) > 0.0 else CookoffFX.FIRE_ENERGY)
	ExplosionFX.set_regrade(_fmat, &"blast", float(_plate.get("regrade", 0.0)))
	_fmat.set_shader_parameter(&"wind", _wind)
	_fmat.set_shader_parameter(&"lean", _lean)
	var rows: = _fire_rows(frames, life)
	_fmat.set_shader_parameter(&"kinds", rows[0])
	_fmat.set_shader_parameter(&"kinds_b", rows[1])
	_fmat.set_shader_parameter(&"kinds_c", rows[2])
	_fmm = MultiMesh.new()
	_fmm.transform_format = MultiMesh.TRANSFORM_3D
	_fmm.use_custom_data = true
	_fmm.mesh = _quad
	_fmm.instance_count = LOOPS
	_fmm.custom_aabb = _mm.custom_aabb
	for i in LOOPS:
		_fmm.set_instance_transform(i, Transform3D(Basis(), Vector3.ZERO))
		_fmm.set_instance_custom_data(i, Color(-1000000.0, -1000000.0, 0.0, 0.0))
	_fmmi = MultiMeshInstance3D.new()
	_fmmi.name = "Fire"
	_fmmi.multimesh = _fmm
	_fmmi.material_override = _fmat
	_fmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_fmmi.top_level = true
	_fmmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

	_fmmi.sorting_use_aabb_center = false
	_fmmi.sorting_offset = -1.55
	add_child(_fmmi)
	_fmmi.global_transform = _mmi.global_transform
	_fmat.set_shader_parameter(&"anchor", _mmi.global_position)
	return true






func _fire_rows(frames: float, life: float) -> Array:
	var a: = PackedVector4Array(K_A)
	var b: = PackedVector4Array(K_B)
	var c: = PackedVector4Array(K_C)
	var span: = TAIL_SPAN * frames
	var rate: = frames / life
	a[Kind.FLAME] = Vector4(span, rate, 0.0, 1.0)
	a[Kind.BLAZE] = Vector4(span, rate * 0.9, TAIL_LATER * frames, 1.0)
	b[Kind.FLAME] = Vector4(1.0, 2.5, 2.5, 0.6)
	b[Kind.BLAZE] = Vector4(_burn_s() * 0.85, 3.5, 6.0, 0.6)
	c[Kind.FLAME] = Vector4(1.0, 0.0, 0.0, 0.0)
	c[Kind.BLAZE] = Vector4(1.0, 0.0, 0.0, 0.0)
	return [a, b, c]





func _flame_size(scale: float) -> Vector2:
	var metres: float = float(_plate.get("metres", 0.0))
	var aspect: float = float(_plate.get("aspect", 0.42))
	if metres <= 0.0:
		var h0: = (CookoffFX.SIZE_MIN + CookoffFX.SIZE_MAX) * 0.5 * scale
		return Vector2(h0 * aspect, h0)
	var h: = metres * scale / Game.PITCH_COS
	return Vector2(h * aspect * Game.PITCH_COS, h)




func _hit(world: Vector3, out: Vector3, through: float, zone: int) -> void :
	var local: = v.to_local(world)
	var out_l: = (v.global_basis.inverse() * out).normalized()
	if zone == Vehicle.Zone.REAR:
		_rear_hit = true


		var box: Vector3 = Vehicle.HULL[v.kind]
		_add_source(Vector3(0.0, box.y * 0.62, box.z * 0.34), Vector3.UP, Kind.PUFF, 
			now() + ENGINE_T, PUFF_RATE * 1.2)
	else:
		_add_source(local + out_l * 0.05, out_l, Kind.PUFF, now() + SMOULDER_T, PUFF_RATE)

	var k: = clampf(through / Vehicle.ROCKET_ARMOUR, 0.6, 1.5)
	for i in BURST:
		var dir: = (out + Vector3.UP * 0.35 + Vector3(_rng.randf_range(-0.3, 0.3), 
			_rng.randf_range(0.0, 0.3), _rng.randf_range(-0.3, 0.3))).normalized()
		_emit(Kind.PUFF, world + out * 0.15, dir * BURST_THROW * k * _rng.randf_range(0.6, 1.1)
			+ _vel * INHERIT, Vector2(BURST_SIZE.x, BURST_SIZE.y * k), 
			_rng.randf_range(BURST_LIFE.x, BURST_LIFE.y), 0.9, PUFF_RISE * 0.6, PUFF_WIN)
	_tier()


func _glance(world: Vector3, out: Vector3) -> void :

	_emit(Kind.PUFF, world + out * 0.1, out * 1.8 + _vel * INHERIT + Vector3.UP * 0.4, 
		Vector2(0.3, 1.3), _rng.randf_range(2.2, 3.0), 0.55, PUFF_RISE * 0.5, PUFF_WIN)


	if v.hp < v.max_hp() * SMOKE_HP:
		_add_source(v.to_local(world) + (v.global_basis.inverse() * out).normalized() * 0.05, 
			(v.global_basis.inverse() * out).normalized(), Kind.PUFF, INF, PUFF_RATE)
	_tier()


func _add_source(local: Vector3, out_l: Vector3, kind: int, until: float, rate: float) -> int:
	if _sources.size() >= SOURCES:

		for i in _sources.size():
			if i != _burn_src:
				_sources.remove_at(i)
				if _burn_src > i:
					_burn_src -= 1
				break
	_sources.append({"local": local, "out": out_l, "kind": kind, "until": until, 
		"rate": rate, "acc": 0.6, "dist": 0.0})
	return _sources.size() - 1



func _tier() -> void :
	if wrecked or v.dead:
		return
	var f: = v.hp / maxf(v.max_hp(), 1.0)
	var t: = now()
	for s in _sources:
		if int(s.kind) != Kind.PUFF:
			continue
		if f < SMOKE_HP:
			s.until = INF
		elif s.until == INF:

			s.until = t + 8.0
	if f < BURN_HP and not burning:
		_ignite()
	elif f >= BURN_HP and burning:
		_douse()






func _ignite() -> void :
	burning = true
	burning_hulls += 1
	var box: Vector3 = Vehicle.HULL[v.kind]
	var seat: = Vector3(0.0, box.y * 0.62, box.z * 0.3)
	if not _rear_hit:
		for s in _sources:
			if int(s.kind) == Kind.PUFF:
				var l: Vector3 = s.local
				seat.x = clampf(l.x, - box.x * 0.28, box.x * 0.28)
	_burn_src = _add_source(seat, Vector3.UP, Kind.PUFF_HOT, INF, HOT_RATE)
	var scale: = FLAME_SCALE * (1.0 if v.is_tank() else 0.85)
	if _ensure_fire():
		var fs: = _flame_size(scale)
		var n: float = (_plate.grid as Vector2).x * (_plate.grid as Vector2).y
		_start_loop(Kind.FLAME, seat, fs.x, fs.y, int(n * _rng.randf_range(TAIL_FROM.x, TAIL_FROM.y)), 
			now() + 0.3, 1000000000.0, 1.0, true)
	else:
		var h: = FLAME_H * (1.0 if v.is_tank() else 0.85)
		_start_loop(Kind.FLAME, seat, h * _aspect, h, _rng.randi_range(FLAME_CELLS.x, FLAME_CELLS.y), 
			now() + 0.3, 1000000000.0, 0.95)


func _douse() -> void :
	burning = false
	burning_hulls = maxi(burning_hulls - 1, 0)
	if _burn_src >= 0 and _burn_src < _sources.size():
		_sources.remove_at(_burn_src)
	_burn_src = -1
	var t: = now()
	for l in _loops:
		if int(l.kind) == Kind.FLAME:
			l.until = t + 2.0
			_write_loop(l)

	_seen_until = t + HOT_LIFE.y + 1.0




func _wreck() -> void :
	if wrecked:
		return
	wrecked = true
	if burning:
		burning_hulls = maxi(burning_hulls - 1, 0)
	burning = false
	var t: = now()
	for l in _loops:
		l.until = t + 1.5
		_write_loop(l)
	_sources.clear()
	_burn_src = -1
	var box: Vector3 = Vehicle.HULL[v.kind]
	var ring: = {}
	var seat: = Vector3(0.0, box.y * 0.62, box.z * 0.3)
	if v._turret_flying:
		ring = ring_of(v)
		if not ring.is_empty():
			seat = ring.centre
	elif v.cooked and v._cook_seat != Vector3.ZERO:
		seat = v._cook_seat
	var h: float = COLUMN_H.tank if v.is_tank() else (COLUMN_H.ifv if v.is_ifv() or v.is_transport() else COLUMN_H.other)


	var born: = t + (2.5 if v.cooked else 1.2)
	var until: = born + _burn_s() + Vehicle.BURN_FADE if Vehicle.burn_time < 1000000.0 else 1000000000.0

	_start_loop(Kind.COLUMN, seat, h * _aspect, h, _rng.randi_range(COLUMN_CELLS.x, COLUMN_CELLS.y), 
		born, until, 1.0)


	var blaze: = BLAZE_SCALE * (h / COLUMN_H.tank)
	if _ensure_fire():
		var fs: = _flame_size(blaze)
		var n: float = (_plate.grid as Vector2).x * (_plate.grid as Vector2).y
		_start_loop(Kind.BLAZE, seat, fs.x, fs.y, int(n * _rng.randf_range(TAIL_FROM.x, TAIL_FROM.y)), 
			born - 1.0, until, 1.0, true)

	_sources.append({"local": seat + Vector3.UP * h * 0.72, "out": Vector3.UP, 
		"kind": Kind.PUFF_HIGH, "until": until - Vehicle.BURN_FADE, "rate": HIGH_RATE, 
		"acc": - (born - t) * HIGH_RATE, "dist": 0.0})
	if not ring.is_empty():
		_make_hole(ring, true)
		_make_grit(ring, true)




func tick(delta: float) -> void :


	if wrecked and _sources.is_empty():
		return
	_tier_t -= delta
	if _tier_t <= 0.0:
		_tier_t = TIER_EVERY
		_tier()
	var t: = now()


	if _sources.is_empty() and t > _seen_until:
		_last_pos = Vector3.INF
		_vel = Vector3.ZERO
		return
	var pos: = v.global_position
	var moved: = Vector3.ZERO if _last_pos == Vector3.INF else pos - _last_pos
	_last_pos = pos
	moved.y = 0.0
	var d: = moved.length()
	if delta > 0.0:
		_vel = _vel.lerp(moved / delta, clampf(delta * 5.0, 0.0, 1.0))

	if _mm != null and (d > 0.0005 or _vel.length_squared() > 0.0004):
		_anchor(pos)
		_set_lean()
		for l in _loops:
			if int(l.kind) == Kind.FLAME:
				_write_loop(l)
	if _sources.is_empty():
		return
	var i: = 0
	while i < _sources.size():
		var s: Dictionary = _sources[i]
		if t > float(s.until):
			_sources.remove_at(i)
			if _burn_src == i:
				_burn_src = -1
			elif _burn_src > i:
				_burn_src -= 1
			continue
		s.acc = float(s.acc) + delta * float(s.rate)
		s.dist = float(s.dist) + d
		var n: = 0
		while (float(s.acc) >= 1.0 or float(s.dist) >= SPACING) and n < MAX_EMIT:
			if float(s.acc) >= 1.0:
				s.acc = float(s.acc) - 1.0
			else:
				s.dist = 0.0
			_let_go(s)
			n += 1
		if n >= MAX_EMIT:
			s.dist = 0.0
			s.acc = minf(float(s.acc), 1.0)
		i += 1



func _let_go(s: Dictionary) -> void :
	var local: Vector3 = s.local
	var at: = v.to_global(local)
	var out: = (v.global_basis * (s.out as Vector3)).normalized()
	var jitter: = Vector3(_rng.randf_range(-0.12, 0.12), 0.0, _rng.randf_range(-0.12, 0.12))
	match int(s.kind):
		Kind.PUFF_HOT:
			_emit(Kind.PUFF_HOT, at + jitter, out * EJECT * 0.6 + _vel * INHERIT, HOT_SIZE, 
				_rng.randf_range(HOT_LIFE.x, HOT_LIFE.y), 0.95, HOT_RISE, HOT_WIN)
		Kind.PUFF_HIGH:
			_emit(Kind.PUFF_HIGH, at + jitter * 6.0, _wind * 0.5, HIGH_SIZE, 
				_rng.randf_range(HIGH_LIFE.x, HIGH_LIFE.y), 0.75, HIGH_RISE, HIGH_WIN)
		_:
			var heavy: = 1.0 if float(s.until) == INF else 0.8
			_emit(Kind.PUFF, at + jitter, out * EJECT + _vel * INHERIT, PUFF_SIZE * Vector2(1.0, heavy * 1.1), 
				_rng.randf_range(PUFF_LIFE.x, PUFF_LIFE.y), 0.65 + 0.25 * heavy, PUFF_RISE, PUFF_WIN)


func _emit(kind: int, at: Vector3, vel: Vector3, size: Vector2, life: float, opacity: float, 
		rise: float, win: Vector2) -> void :
	_wake()
	_seen_until = maxf(_seen_until, now() + life + 0.5)
	var i: = LOOPS + _cursor
	_cursor = (_cursor + 1) % PUFFS
	var seed: = _rng.randf()


	if vel.length_squared() < 1e-06:
		vel = Vector3(0.0, 0.001, 0.0)
	var b: = Basis(vel, Vector3(size.x, size.y, life), 
		Vector3(_rng.randf_range(win.x, win.y), seed, rise))
	_mm.set_instance_transform(i, Transform3D(b, at))
	var born: = now()
	var cells: = HIGH_CELLS if kind == Kind.PUFF_HIGH else PUFF_CELLS
	_mm.set_instance_custom_data(i, Color(born, born + life + 0.5, 
		float(_rng.randi_range(cells.x, cells.y)), float(kind) + clampf(opacity, 0.0, 1.0) * 0.5))
	puffs_let_go += 1




func _start_loop(kind: int, local: Vector3, w: float, h: float, start: int, born: float, 
		until: float, opacity: float, fire: = false) -> void :
	var slot: = -1
	for k in range(0, LOOPS, 2):
		var used: = false
		for l in _loops:
			if int(l.slot) == k and bool(l.fire) == fire and float(l.until) > now():
				used = true
		if not used:
			slot = k
			break
	if slot < 0:
		slot = 0
	for l in _loops.duplicate():
		if int(l.slot) == slot and bool(l.fire) == fire:
			_loops.erase(l)
	var l: = {"slot": slot, "kind": kind, "local": local, "w": w, "h": h, "start": start, 
		"born": born, "until": until, "opacity": opacity, "seed": _rng.randf(), "fire": fire}
	_loops.append(l)
	_write_loop(l)


func _write_loop(l: Dictionary) -> void :
	_wake()
	_seen_until = maxf(_seen_until, minf(float(l.until), 1000000000.0))
	var mm: = _fmm if bool(l.fire) and _fmm != null else _mm
	var at: = v.to_global(l.local as Vector3)
	var b: = Basis(Vector3(1.0, 0.0, 0.0), Vector3(float(l.w), float(l.h), float(l.seed)), 
		Vector3(0.0, 0.0, 1.0))
	for half in 2:
		var i: = int(l.slot) + half
		mm.set_instance_transform(i, Transform3D(b, at))
		mm.set_instance_custom_data(i, Color(float(l.born), float(l.until), 
			float(l.start) + 0.5 * float(half), float(l.kind) + clampf(float(l.opacity), 0.0, 1.0) * 0.5))






func _make_hole(ring: Dictionary, hot: bool) -> void :
	if hole != null or _hole_shader == null:
		return
	var r: float = ring.radius
	var pm: = PlaneMesh.new()
	pm.size = Vector2.ONE * (r + HOLE_HALO) * 2.3
	var m: = ShaderMaterial.new()
	m.shader = _hole_shader
	m.set_shader_parameter(&"radius", r)
	m.set_shader_parameter(&"depth", HOLE_DEPTH)
	m.set_shader_parameter(&"halo", HOLE_HALO)
	m.set_shader_parameter(&"hot", 1.0 if hot else 0.0)
	m.set_shader_parameter(&"born", now())
	m.set_shader_parameter(&"burn_time", _burn_s())
	m.set_shader_parameter(&"seed", _rng.randf())
	m.set_shader_parameter(&"snow", 1.0 if Game.winter else 0.0)

	m.render_priority = -1
	hole = MeshInstance3D.new()
	hole.name = "Hole"
	hole.mesh = pm
	hole.material_override = m
	hole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(hole)
	hole.position = (ring.centre as Vector3) + Vector3.UP * 0.035
	holes_made += 1




func _make_grit(ring: Dictionary, hot: bool) -> void :
	if grit != null:
		return
	if _grit_mesh == null:
		_grit_mesh = BoxMesh.new()
		_grit_mesh.size = Vector3.ONE
		_grit_mat = StandardMaterial3D.new()
		_grit_mat.vertex_color_use_as_albedo = true
		_grit_mat.roughness = 0.9
		_grit_mat.metallic = 0.2
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = _grit_mesh
	mm.instance_count = GRIT_DECK + GRIT_GROUND
	var box: Vector3 = Vehicle.HULL[v.kind]
	var centre: Vector3 = ring.centre
	var r: float = ring.radius
	var away: = Vector3.ZERO
	if v._turret != null and is_instance_valid(v._turret) and hot:
		away = Vector3(v._turret_vel.x, 0.0, v._turret_vel.z)
		away = (v.global_basis.inverse() * away)
		away = away.normalized() if away.length_squared() > 0.01 else Vector3.ZERO
	var paint: = Color(0.27, 0.31, 0.22) if v.team % 2 == 0 else Color(0.25, 0.27, 0.19)
	for i in mm.instance_count:
		var on_deck: = i < GRIT_DECK


		var kind: = _rng.randi() % 3
		var sz: Vector3
		match kind:
			0:
				sz = Vector3(_rng.randf_range(0.22, 0.55), _rng.randf_range(0.015, 0.03), _rng.randf_range(0.15, 0.4))
			1:
				var l: = _rng.randf_range(0.07, 0.18)
				sz = Vector3(l, l * _rng.randf_range(0.2, 0.4), l * _rng.randf_range(0.6, 1.0))
			_:
				sz = Vector3(_rng.randf_range(0.45, 1.0), 0.04, 0.04)
		var p: Vector3
		if on_deck:
			var a: = _rng.randf() * TAU
			var dd: = r + _rng.randf_range(0.1, 0.9)
			p = centre + Vector3(cos(a) * dd, sz.y * 0.5 + 0.01, sin(a) * dd)
			p.x = clampf(p.x, - box.x * 0.46, box.x * 0.46)
			p.z = clampf(p.z, - box.z * 0.46, box.z * 0.46)
		else:
			var a: = _rng.randf() * TAU
			var dir: = Vector3(cos(a), 0.0, sin(a))
			if away != Vector3.ZERO and _rng.randf() < 0.55:
				dir = (away + dir * 0.6).normalized()

			var hx: = box.x * 0.5
			var hz: = box.z * 0.5
			var edge: = 1.0 / sqrt(pow(dir.x / hx, 2.0) + pow(dir.z / hz, 2.0))
			p = dir * (edge + _rng.randf_range(0.4, 5.5))

			p.y = sz.y * 0.2 - 0.01
		var b: = Basis(Vector3.UP, _rng.randf() * TAU)\
		* Basis(Vector3.RIGHT, _rng.randf_range(-0.25, 0.25) if kind != 1 else _rng.randf() * TAU)\
		* Basis(Vector3.BACK, _rng.randf_range(-0.2, 0.2))
		mm.set_instance_transform(i, Transform3D(b.scaled_local(sz), p))
		var c: Color
		var roll: = _rng.randf()
		if roll < 0.62:
			c = Color(0.035, 0.032, 0.03).lightened(_rng.randf() * 0.05)
		elif roll < 0.82:
			c = Color(0.07, 0.068, 0.065)
		elif roll < 0.93:
			c = paint.darkened(0.55)
		else:
			c = Color(0.16, 0.09, 0.05)
		mm.set_instance_color(i, c)
	grit = MultiMeshInstance3D.new()
	grit.name = "Grit"
	grit.multimesh = mm
	grit.material_override = _grit_mat
	grit.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(grit)
