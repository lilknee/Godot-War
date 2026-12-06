class_name BlastDebris
extends Node3D





































































enum Shape{PLATE, SHARD, WHEEL, TRACK, HATCH, PIPE, FENDER, SCRAP, 
	CHUNK, BRICK, RUBBLE, SLAB, BEAM, PLANK, SPLINTER, SHEET}

enum Face{PAINT, STEEL, RUBBER, TRACK, MASON, BREAK, CONCRETE, RUST, WOOD, SPLIT, SHEET, CLOTH}
enum Trail{BURN, WHITE, DUST, EMBER, SPARK}
enum Family{METAL, MASONRY, TIMBER}

enum What{HULL, CAR, PLATE_BITS, HOUSE, WALL, THING, BLOCK, GROUND}

const SHADER: = "res://shaders/blast_debris.gdshader"
const TRAIL_SHADER: = "res://shaders/blast_debris_trail.gdshader"
const FAMILY_OF: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2]
const GRAVITY: = 9.8




const SHAPE_A: Array[Vector4] = [
	Vector4(0.1, 6.0, 0.22, 0.55), 
	Vector4(0.24, 8.0, 0.28, 0.55), 
	Vector4(0.05, 3.0, 0.42, 0.82), 
	Vector4(0.08, 7.0, 0.15, 0.45), 
	Vector4(0.09, 4.0, 0.34, 0.66), 
	Vector4(0.1, 5.0, 0.3, 0.6), 
	Vector4(0.45, 6.0, 0.26, 0.5), 
	Vector4(0.85, 12.0, 0.3, 0.5), 
	Vector4(0.05, 9.0, 0.14, 0.45), 
	Vector4(0.1, 10.0, 0.25, 0.5), 
	Vector4(0.22, 14.0, 0.22, 0.45), 
	Vector4(0.06, 9.0, 0.08, 0.35), 
	Vector4(0.12, 5.0, 0.25, 0.55), 
	Vector4(0.5, 6.0, 0.25, 0.5), 
	Vector4(1.3, 10.0, 0.2, 0.4), 
	Vector4(1.1, 5.0, 0.15, 0.4), 
]


const SHAPE_B: Array[Vector4] = [
	Vector4(5.0, 0.2, 0, 0), Vector4(6.0, 0.14, 0, 0), Vector4(1.6, 0.26, 0, 0), Vector4(6.0, 0.18, 0, 0), 
	Vector4(3.0, 0.22, 0, 0), Vector4(4.0, 0.22, 0, 0), Vector4(5.0, 0.18, 0, 0), Vector4(8.0, 0.05, 0, 0), 
	Vector4(7.0, 0.18, 0, 0), Vector4(7.0, 0.06, 0, 0), Vector4(9.0, 0.04, 0, 0), Vector4(8.0, 0.22, 0, 0), 
	Vector4(4.0, 0.26, 0, 0), Vector4(5.0, 0.18, 0, 0), Vector4(8.0, 0.05, 0, 0), Vector4(5.0, 0.18, 0, 0), 
]




const THROW: = [
	[9.0, 19.0, 0.9, 1.7, 0.85, 1], 
	[11.0, 24.0, 0.8, 1.6, 0.75, 1], 
	[8.0, 15.0, 1.0, 1.25, 0.65, 1], 
	[7.0, 13.0, 1.0, 1.4, 0.5, 1], 
	[10.0, 20.0, 1.0, 1.3, 0.75, 1], 
	[9.0, 18.0, 0.8, 1.5, 0.6, 1], 
	[8.0, 16.0, 0.9, 1.4, 0.65, 1], 
	[12.0, 30.0, 0.6, 1.8, 0.32, 0], 
	[7.0, 15.0, 0.5, 1.2, 0.7, 1], 
	[8.0, 19.0, 0.8, 1.3, 0.3, 0], 
	[8.0, 21.0, 0.6, 1.8, 0.12, 0], 
	[6.0, 12.0, 0.7, 1.3, 0.8, 1], 
	[7.0, 14.0, 0.6, 1.2, 0.6, 1], 
	[8.0, 17.0, 0.6, 1.25, 0.42, 0], 
	[9.0, 22.0, 0.6, 1.8, 0.15, 0], 
	[8.0, 16.0, 0.7, 1.2, 0.35, 1], 
]

const SPIN: = [5.0, 9.0, 7.0, 5.0, 9.0, 8.0, 6.0, 16.0, 4.5, 10.0, 12.0, 3.2, 5.5, 8.0, 14.0, 6.0]

const TWIRL_MAX: = 9.0

const LINGER: = 45.0
const FADE: = 4.0


const PAGE: = 160
const PAGES: = 5





const TRAIL_PAGE: = 30
const TRAIL_PAGES: = 40


const PUFFS: = 40


const FAR_BACK: = 2.6

const SPEED_K: = 0.85





const FAR_SHARE: = 0.17
const FAR_K: = Vector2(1.55, 2.3)
const NEAR_SHARE: = 0.34
const NEAR_K: = Vector2(0.45, 0.8)

const PAINT_BLUE: = Color(0.2, 0.24, 0.16)
const PAINT_RED: = Color(0.19, 0.21, 0.14)
const PAINT_CAR: = Color(0.3, 0.31, 0.31)
const BRICK: = Color(0.5, 0.29, 0.22)
const DESERT_STONE: = Color(0.7, 0.6, 0.44)
const PLASTER: = Color(0.78, 0.74, 0.66)


const MASS: = [70.0, 14.0, 140.0, 90.0, 55.0, 28.0, 18.0, 0.0, 70.0, 0.0, 0.0, 110.0, 45.0, 0.0, 0.0, 7.0]

const STRIKE_REACH: = 55.0


const STRIKE_HARM: = 9.0


const MAX_SIM_JOBS: = 40
const SELF_AID: = preload("res://scripts/units/self_aid.gd")
const PANEL: = Color(0.66, 0.66, 0.64)


const MASON_DUST: = Vector3(0.5, 0.47, 0.42)


const DUST_SNOW: = Vector3(0.33, 0.29, 0.25)

const REACH: = Vector3(230.0, 60.0, 6.0)

const DRAIN_US: = 700

const MAX_JOBS: = 10

const VIEW_MARGIN: = 30.0




const GROUND_H: = 1.3










static var ROGUE_SPEED: = Vector2(40.0, 68.0) if UserArgs.args.has("--olddebrisfar") else Vector2(48.0, 76.0)
const ROGUE_ODDS: = 0.42
const ROGUE_ODDS_HULL: = 0.7


const VARY_COUNT: = Vector2(0.6, 1.5)
const VARY_VIGOUR: = Vector2(0.78, 1.3)
const LEAN_ODDS: = 0.4

const EARTH_SNOW: = Color(0.21, 0.18, 0.15)
const FRAGMENT: = Color(0.17, 0.16, 0.15)





const SMOKE_MORE: = 2.0
const DUST_BODY: = 1.5

const MARCH: Array[float] = [0.1, 0.25, 0.45, 0.65, 0.85, 1.0, 1.2, 1.5]





static var on: = not UserArgs.args.has("--noblastdebris")

static var trails_on: = not UserArgs.args.has("--nodebristrails")

static var strikes_on: = not UserArgs.args.has("--nodebrisstrikes")



static var ground_on: = not UserArgs.args.has("--nodebrisground")
static var rogue_on: = not UserArgs.args.has("--nodebrisrogue")








static var reach_cap_on: = not UserArgs.args.has("--olddebrisreach")
const TOP_SPEED: = 46.0

static var capped: = 0


















static var tame_on: = not UserArgs.args.has("--olddebrisfar")
const AIR_K: Array[float] = [1.0, 1.5, 2.2, 3.2, 4.6, 6.6, 9.5, 13.5]

const AIR_MAX_K: = 2.4
const AIR_MAX_K_ROGUE: = 1.5


const FAR_CAP: = Vector2(38.0, 72.0)
const BIG_CAP: = 0.72

const ROGUE_REACH: = Vector2(50.0, 110.0)

const EDGE_KEEP: = 2.0


static var aired: = 0
static var slowed: = 0
static var turned: = 0
static var edged: = 0















static var fine_on: = not UserArgs.args.has("--olddebristrails")
const PUFFS_FINE: = 96













const EMERGE: = Vector2(1.0, 1.5)

const COL_SHARE: = 0.52
const WIN: = Vector2(0.62, 0.3)



static var net_probe: = UserArgs.args.has("--nettest-debris")
static var probe: = {}

static var log_bursts: = UserArgs.args.has("--debrislog")

static var count_k: = _arg_f("--debrisk=", 1.0)

static var live: BlastDebris = null


static var bursts: = 0
static var thrown: = 0
static var trailed: = 0
static var sparks: = 0
static var blocked: = 0
static var rays: = 0

static var strike_found: = 0
static var strikes: = 0



var record: = false
var recorded: = PackedFloat32Array()


var recorded_tag: = PackedByteArray()




func tag_of(i: int) -> int:
	var at: = recorded_tag.size() - recorded.size() / 16 + i
	return recorded_tag[at] if at >= 0 and at < recorded_tag.size() else 0



var dry: = false

static var _kits: Array[ArrayMesh] = []
static var _rest_h: = PackedFloat32Array()


static var _rest_top: = PackedFloat32Array()
static var _chain: ArrayMesh = null
static var _mat: ShaderMaterial = null
static var _scene_frame: = -1

var game: Node = null



var _tmat: ShaderMaterial = null


var _pages: Array = []
var _fill: Array[PackedInt32Array] = []
var _until: Array[PackedFloat64Array] = []
var _ringing: Array[PackedByteArray] = []
var _box: Array = []
var _page: = PackedInt32Array([0, 0, 0])
var _tpages: Array[MultiMeshInstance3D] = []
var _tfill: = PackedInt32Array()
var _tuntil: = PackedFloat64Array()
var _tringing: = PackedByteArray()
var _tpage: = -1
var _jobs: Array[Job] = []
var _rng: = RandomNumberGenerator.new()
var _ray: = PhysicsRayQueryParameters3D.new()

var _wall_cols: = {}



var _puffs: Array = []
var _puff_next: = INF
const PUFFS_OWED: = 48



var _s_tl: = 0.0
var _s_n: = Vector3.UP
var _s_live: = true
var _s_sink: = -1.0

var _t_vel: = Vector3.ZERO
var _t_air: = 0
var _t_tag: = 0

var _t_edge: = false



class Job:
	var at: = Vector3.ZERO
	var gy: = 0.0
	var n: = Vector3.UP
	var power: = 1.0
	var spray: = 0
	var t0: = 0.0

	var tnear: = -1
	var tfar: = -1
	var view: = Vector3(-0.577, -0.577, -0.577)

	var src: Array = []

	var shapes: = PackedInt32Array()
	var of_src: = PackedInt32Array()
	var spark_n: = 0
	var built: = false
	var c: = 0




	var houses: Array = []
	var hulls: Array = []
	var exclude: Array[RID] = []

	var seen: = true


	var men: Array = []
	var struck: = {}

	var what_sig: = ""
	var big_n: = 0
	var sig: = 0

	var log0: = PackedInt32Array()



	var rogues: = PackedInt32Array()
	var vary: = 1.0
	var vigour: = 1.0
	var lean: = -1.0
	var lean_share: = 0.0


	var half: = -1.0


static func _arg_f(key: String, fallback: float) -> float:
	for a in UserArgs.args:
		if (a as String).begins_with(key):
			return float((a as String).substr(key.length()))
	return fallback




static func now() -> float:
	return TreeBlast.clock_pin if TreeBlast.clock_pin >= 0.0 else Time.get_ticks_msec() * 0.001




static func of(g: Node) -> BlastDebris:
	if not on or g == null:
		return null
	if live != null and is_instance_valid(live) and live.game == g and live.is_inside_tree():
		return live
	var host = g.get("collapse_fx")
	if host == null or not is_instance_valid(host):
		return null
	var fx: = (host as Node).get_node_or_null(^"BlastDebris") as BlastDebris
	if fx == null:
		fx = BlastDebris.new()
		fx.name = "BlastDebris"
		fx.game = g
		(host as Node).add_child(fx)
	live = fx
	return fx







static func on_blast(g: Node, at: Vector3, gy: float, n: Vector3, size: float, kind: int, 
		shock: bool, spray: int, seat: = 0, room: = false) -> void :
	if not on:
		return
	var fx: = of(g)
	if fx != null:
		fx.burst(at, gy, n, size, kind, shock, spray, seat, room)


func _ready() -> void :
	name = "BlastDebris"
	kit()
	for f in 3:
		var pages: Array[MultiMeshInstance3D] = []
		var boxes: Array[AABB] = []
		for i in PAGES:
			var mmi: = MultiMeshInstance3D.new()
			var mm: = MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_custom_data = true
			mm.use_colors = true
			mm.mesh = _kits[f]
			mm.instance_count = PAGE
			mm.visible_instance_count = 0
			mmi.multimesh = mm
			mmi.material_override = material()
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			mmi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
			mmi.visible = false
			mmi.name = "Pieces%d_%d" % [f, i]
			add_child(mmi)
			pages.append(mmi)
			boxes.append(AABB())
		_pages.append(pages)
		_box.append(boxes)
		var fill: = PackedInt32Array()
		fill.resize(PAGES)
		fill.fill(0)
		_fill.append(fill)
		var until: = PackedFloat64Array()
		until.resize(PAGES)
		until.fill(-1.0)
		_until.append(until)
		var ringing: = PackedByteArray()
		ringing.resize(PAGES)
		ringing.fill(0)
		_ringing.append(ringing)
	_tmat = _trail_material()
	for i in TRAIL_PAGES:
		var tmi: = MultiMeshInstance3D.new()
		var tmm: = MultiMesh.new()
		tmm.transform_format = MultiMesh.TRANSFORM_3D
		tmm.use_custom_data = true
		tmm.mesh = chain()
		tmm.instance_count = TRAIL_PAGE
		tmm.visible_instance_count = 0
		tmi.multimesh = tmm
		tmi.material_override = _tmat
		tmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		tmi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		tmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		tmi.visible = false
		tmi.name = "Trails%d" % i
		add_child(tmi)
		_tpages.append(tmi)
	_tfill.resize(TRAIL_PAGES)
	_tfill.fill(0)
	_tuntil.resize(TRAIL_PAGES)
	_tuntil.fill(-1.0)
	_tringing.resize(TRAIL_PAGES)
	_tringing.fill(0)
	_ray.collision_mask = Soldier.LAYER_WORLD
	_ray.collide_with_areas = false


func _exit_tree() -> void :
	if live == self:
		live = null


static func material() -> ShaderMaterial:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = load(SHADER)
		_mat.set_shader_parameter("shape_a", PackedVector4Array(SHAPE_A))
		_mat.set_shader_parameter("shape_b", PackedVector4Array(SHAPE_B))
		_mat.set_shader_parameter("air_k", PackedFloat32Array(AIR_K))
		_mat.set_shader_parameter("linger", LINGER)
		_mat.set_shader_parameter("fade", FADE)
		_mat.set_shader_parameter("twirl_max", TWIRL_MAX)
	return _mat






func _trail_material() -> ShaderMaterial:
	HullDamageFX.prepare()
	var tex: Texture2D = HullDamageFX._sheet
	if tex == null and ResourceLoader.exists(HullDamageFX.SHEET):

		tex = load(FxSheets.path(HullDamageFX.SHEET)) as Texture2D
	if tex == null:
		push_warning("BlastDebris: no %s -- the pieces fly without smoke" % HullDamageFX.SHEET)
		return null
	var m: = ShaderMaterial.new()
	m.shader = load(TRAIL_SHADER)
	m.set_shader_parameter("sheet", tex)
	m.set_shader_parameter("grid", HullDamageFX._grid)
	m.set_shader_parameter("frames", HullDamageFX._frames)
	m.set_shader_parameter("cell_aspect", HullDamageFX._cell_aspect)
	m.set_shader_parameter("puffs", float(puffs()))
	m.set_shader_parameter("fine", 1.0 if fine_on else 0.0)
	m.set_shader_parameter("shape_a", PackedVector4Array(SHAPE_A))
	m.set_shader_parameter("shape_b", PackedVector4Array(SHAPE_B))
	m.set_shader_parameter("air_k", PackedFloat32Array(AIR_K))
	return m



static func puffs() -> int:
	return PUFFS_FINE if fine_on else PUFFS






func _set_scene(snow: bool, wind: Vector3, dust: Color) -> void :
	var d: = Vector3(dust.r, dust.g, dust.b)
	if _tmat != null:
		_tmat.set_shader_parameter("wind", wind)
		_tmat.set_shader_parameter("smoke_shade", PackedVector3Array([

			Vector3(0.022, 0.02, 0.019) if fine_on else Vector3(0.012, 0.011, 0.01), 
			Vector3(0.3, 0.32, 0.36) if snow else Vector3(0.4, 0.39, 0.38), 
			(DUST_SNOW if snow else MASON_DUST * (d if _desert() else Vector3.ONE)) * 0.5, 
			Vector3(0.1, 0.085, 0.07) if _desert() else Vector3(0.08, 0.08, 0.08)]))
		_tmat.set_shader_parameter("smoke_lit", PackedVector3Array([
			Vector3(0.23, 0.215, 0.2) if fine_on else Vector3(0.17, 0.16, 0.15), 
			Vector3(0.78, 0.79, 0.82) if snow else Vector3(0.9, 0.89, 0.86), 
			DUST_SNOW if snow else MASON_DUST * (d if _desert() else Vector3.ONE), 

			Vector3(0.4, 0.34, 0.27) if _desert() else Vector3(0.42, 0.41, 0.4)]))
	material().set_shader_parameter("dust_col", dust)



static func prewarm_resources() -> void :
	kit()
	chain()
	material()





func burst(at: Vector3, gy: float, n: Vector3, size: float, kind: int, shock: bool, 
		spray: int, seat: = 0, room: = false) -> void :

	if TunnelNet.fx_layer(at) != 1:
		return



	var seen: = net_probe or _in_view(Vector3(at.x, gy, at.z), VIEW_MARGIN)
	var sim: = strikes_on and not Net.puppet() and game != null
	if not seen and not sim and not log_bursts:
		return


	if room:
		return
	_in_room = room
	var src: = _scan(at, gy, n, size, kind, shock, seat)
	_in_room = false
	if log_bursts:
		var names: = PackedStringArray()
		for s: Dictionary in src:
			names.append(What.keys()[int(s.what)])
		print("[debris]%s burst seed %d %s size %.2f at (%.1f, %.1f): %s" % [_role(), spray, 
			ExplosionFX.Kind.keys()[kind], size, at.x, at.z, 
			", ".join(names) if not names.is_empty() else "nothing to throw"])
	if src.is_empty():
		return



	var heavy: = false
	for s0: Dictionary in src:
		if int(s0.what) != What.GROUND:
			heavy = true
	var men: Array = _men_near(at) if sim and heavy else []
	if ( not seen and men.is_empty()) or _jobs.size() >= (MAX_JOBS if men.is_empty() else MAX_SIM_JOBS):
		return
	var j: = Job.new()
	j.at = at
	j.gy = gy
	j.n = n.normalized() if n.length_squared() > 0.01 else Vector3.UP
	j.power = _power(kind, size, shock)
	j.spray = spray
	j.t0 = now()
	j.src = src
	j.seen = seen
	j.men = men
	if net_probe:
		var words: = PackedStringArray()
		for sd: Dictionary in src:
			words.append(What.keys()[int(sd.what)])
		j.what_sig = "+".join(words)
	if seen and trails_on and _tmat != null:
		var cam: = get_viewport().get_camera_3d()
		if cam != null:
			j.view = - cam.global_transform.basis.z.normalized()
		j.tnear = _claim_trails(Vector3(at.x, gy, at.z), j.view, false)
		j.tfar = _claim_trails(Vector3(at.x, gy, at.z), j.view, true)
	_jobs.append(j)
	bursts += 1
	_scene()


func _role() -> String:
	if Net.role == Net.Role.OFF:
		return ""
	return " host" if Net.role == Net.Role.HOST else " joiner"




static func _power(kind: int, size: float, shock: bool) -> float:
	var p: = 1.0
	match kind:
		ExplosionFX.Kind.GRENADE:
			p = 0.6
		ExplosionFX.Kind.ROCKET:
			p = 1.3 if shock else 1.0
		ExplosionFX.Kind.SHELL:
			p = 1.25
		ExplosionFX.Kind.VEHICLE:
			p = 1.2
		ExplosionFX.Kind.BOMB_SMALL:
			p = 1.4
		ExplosionFX.Kind.HEAVY_ARTILLERY:
			p = 1.8
		ExplosionFX.Kind.BOMB, ExplosionFX.Kind.AIR_BOMB:
			p = 2.2
	return p * clampf(size, 0.5, 1.6)



func _scene() -> void :
	var f: = Engine.get_process_frames()
	if f == _scene_frame:
		return
	_scene_frame = f
	var d: = Weather.dir()
	var dust: = Color(0.66, 0.58, 0.46)
	if game != null and game.has_method(&"ground_dust_tint"):
		dust = game.ground_dust_tint()
	_set_scene(Game.winter, Vector3(d.x, 0.0, d.y) * (0.3 + 0.8 * Weather.strength), dust)


func _in_view(c: Vector3, r: float) -> bool:
	if not is_inside_tree():
		return false
	var cam: = get_viewport().get_camera_3d()
	if cam == null:
		return false
	for pl: Plane in cam.get_frustum():
		if pl.distance_to(c) > r:
			return false
	return true






var _in_room: = false


func _scan(at: Vector3, gy: float, n: Vector3, size: float, kind: int, shock: bool, 
		seat: int) -> Array:
	var out: Array = []
	var arena = game.get("arena") if game != null else null
	var flat: = Vector3(at.x, gy, at.z)
	var reach: = 2.6 + 1.3 * _power(kind, size, shock)
	var side: = n
	side.y = 0.0
	var wall_hit: = absf(n.y) < 0.6 and side.length_squared() > 0.01

	var hulls = game.get("vehicles") if game != null else null
	if kind == ExplosionFX.Kind.VEHICLE:
		var own: Vehicle = null
		if hulls != null:
			for v: Vehicle in hulls:
				if is_instance_valid(v) and v.global_position.distance_squared_to(at) < 2.25:
					own = v
					break
		if own != null:
			var box: Vector3 = Vehicle.HULL[own.kind]
			out.append({"what": What.HULL, "from": flat + Vector3.UP * box.y * 0.5, "away": Vector3.ZERO, 
				"tint": PAINT_BLUE if own.team % 2 == 0 else PAINT_RED, 
				"k": clampf(box.z / 6.5, 0.55, 1.3), "style": own.team % 2, 
				"spread": Vector3(box.x * 0.4, box.y * 0.45, box.z * 0.4), "tracked": _tracked(own.kind)})
		elif absf(size - 0.62) < 0.01 or size >= 1.0:


			out.append({"what": What.CAR, "from": flat + Vector3.UP * 0.7, "away": Vector3.ZERO, "tint": PAINT_CAR, 
				"k": clampf(size / 0.62, 0.6, 1.4), "style": 3, "spread": Vector3(0.8, 0.5, 0.8), 
				"tracked": false})

		return out

	if hulls != null:
		for v: Vehicle in hulls:
			if not is_instance_valid(v) or v.heli != null:
				continue
			var box2: Vector3 = Vehicle.HULL[v.kind]
			var d: = v.global_position - flat
			d.y = 0.0
			var gap: = d.length() - box2.z * 0.45
			if gap > reach * 0.55:
				continue
			out.append({"what": What.PLATE_BITS, "from": at, "k": clampf(1.0 - gap / (reach * 0.55), 0.3, 1.0), 
				"tint": PAINT_BLUE if v.team % 2 == 0 else PAINT_RED, 
				"away": ( - d.normalized() if d.length_squared() > 0.04 else Vector3.ZERO) if not wall_hit
					else side.normalized(), 
				"style": v.team % 2, "spread": Vector3(0.4, 0.4, 0.4), "tracked": false})
			break


	if seat != 0:
		out.append({"what": What.BLOCK, "from": at, "away": side.normalized() if wall_hit else Vector3.ZERO, 
			"tint": PANEL, "k": 1.0, "style": 3, "spread": Vector3(0.5, 0.5, 0.5), "tracked": false})
		_ground(out, at, gy, kind, size, shock, 0.6)
		return out
	if arena == null:
		return out


	var house = arena.building_at(flat, reach * 0.5) if arena.has_method(&"building_at") else null
	var house_k: = 1.0
	if house == null and arena.has_method(&"building_at"):
		house = arena.building_at(flat, reach * 0.95)
		house_k = 0.5
	if house != null:
		var c: Vector3 = house.centre
		var aw: = flat - c
		aw.y = 0.0

		var inside: bool = house.contains(flat, 0.0)
		out.append({"what": What.HOUSE, "from": at, 
			"away": side.normalized() if wall_hit else (Vector3.ZERO if inside or aw.length_squared() < 0.04
				else aw.normalized()), 
			"tint": _wall_colour(house, flat), 
			"k": house_k, "style": 2 if _desert() else 0, "spread": Vector3(0.7, 0.6, 0.7), "tracked": false})
		_ground(out, at, gy, kind, size, shock, 0.6)
		return out

	var box_reach: = reach * 0.9
	var best: = -1
	var best_d: = box_reach
	for i: int in arena._near_boxes(flat, reach, arena.boxes.size()):
		var b: Dictionary = arena.boxes[i]
		if b.get("dead", false) or b.get("phantom", false):
			continue
		var sz: Vector3 = b["size"]
		if sz.y < 0.3 or sz.x < 0.05 or sz.z < 0.05:
			continue
		var bc: Vector3 = b["center"]
		var dx: = maxf(absf(flat.x - bc.x) - sz.x * 0.5, 0.0)
		var dz: = maxf(absf(flat.z - bc.z) - sz.z * 0.5, 0.0)
		var dd: = sqrt(dx * dx + dz * dz)
		if dd < best_d:
			best_d = dd
			best = i
	if best >= 0:
		var b2: Dictionary = arena.boxes[best]
		var bc2: Vector3 = b2["center"]
		var aw2: = flat - bc2
		aw2.y = 0.0
		out.append({"what": What.WALL if b2.get("dress", true) else What.THING, "from": at, 
			"away": side.normalized() if wall_hit else (aw2.normalized() if aw2.length_squared() > 0.04
				else Vector3.ZERO), 
			"tint": DESERT_STONE if _desert() else BRICK, 
			"k": clampf(1.0 - best_d / box_reach, 0.35, 1.0), "style": 2 if _desert() else 1, 

			"thin": maxf((b2["size"] as Vector3).x, (b2["size"] as Vector3).z) < 1.1 and (b2["size"] as Vector3).y > 2.0, 
			"spread": Vector3(0.5, 0.4, 0.5), "tracked": false})
	_ground(out, at, gy, kind, size, shock, 1.0 if out.is_empty() else 0.7)
	return out






func _ground(out: Array, at: Vector3, gy: float, kind: int, size: float, shock: bool, share: float) -> void :

	if not ground_on or at.y - gy > GROUND_H or _in_room:
		return
	var p: = _power(kind, size, shock)
	var earth: = EARTH_SNOW
	if not Game.winter:
		var d: = Color(0.66, 0.58, 0.46)
		if game != null and game.has_method(&"ground_dust_tint"):
			d = game.ground_dust_tint()

		earth = Color(d.r * 0.82, d.g * 0.8, d.b * 0.76) if _desert() else Color(d.r * 0.56, d.g * 0.52, d.b * 0.46)
	out.append({"what": What.GROUND, "from": Vector3(at.x, gy + 0.12, at.z), "away": Vector3.ZERO, "tint": earth, 
		"k": share, "style": 2, "spread": Vector3(0.45, 0.1, 0.45), "tracked": false, 


		"speed": clampf(0.45 + 0.3 * p, 0.6, 1.15), "size": 1.35})


static func _tracked(kind: int) -> bool:
	return kind in [Vehicle.Kind.TANK, Vehicle.Kind.APC, Vehicle.Kind.ARTILLERY, Vehicle.Kind.LEOPARD, 
		Vehicle.Kind.BMP, Vehicle.Kind.BRADLEY, Vehicle.Kind.T90, Vehicle.Kind.T72, Vehicle.Kind.SAM, 
		Vehicle.Kind.BRIDGE, 
		Vehicle.Kind.MTLB, Vehicle.Kind.TOS, Vehicle.Kind.EXCAVATOR]


func _desert() -> bool:
	var cfg = game.get("cfg") if game != null else null
	return cfg != null and int(cfg.style) == MatchConfig.Style.DESERT






func _wall_colour(house, at: Vector3) -> Color:
	var id: int = house.get_instance_id()
	if _wall_cols.has(id):
		return _wall_cols[id]
	var col: = DESERT_STONE if _desert() else PLASTER
	var arena = game.get("arena") if game != null else null
	if arena != null:
		for i: int in arena._near_boxes(at, 9.0, arena.boxes.size()):
			var b: Dictionary = arena.boxes[i]
			if b.get("dead", false) or not house.contains(b["center"], 0.6):
				continue
			var found: = false
			for sk in (b.get("skins", []) as Array):
				var mi = sk.get("mesh")
				if mi == null or not is_instance_valid(mi):
					continue
				var m: = (mi as MeshInstance3D).material_override as StandardMaterial3D

				if m != null and m.albedo_color.get_luminance() > 0.25:
					col = m.albedo_color
					found = true
					break
			if found:
				break
	_wall_cols[id] = col
	return col








func _claim_trails(ground: Vector3, view: Vector3, far: bool) -> int:
	_tpage = (_tpage + 1) % TRAIL_PAGES
	var mmi: = _tpages[_tpage]
	_tfill[_tpage] = 0
	_tuntil[_tpage] = -1.0
	mmi.multimesh.visible_instance_count = 0


	var out: = 125.0 if tame_on else REACH.x
	var bx: = AABB(ground - Vector3(out, REACH.z, out), Vector3(out * 2.0, REACH.y + REACH.z, out * 2.0))
	mmi.multimesh.custom_aabb = bx
	mmi.custom_aabb = bx
	var fx = game.get("_explosions") if game != null else null
	if far:
		mmi.sorting_use_aabb_center = false
		mmi.sorting_offset = ground.dot( - view) - FAR_BACK
	elif fx != null and is_instance_valid(fx) and fx.has_method(&"sort_with_blast"):
		fx.sort_with_blast(mmi, ground)
	return _tpage







func lay(shape: int, at: Vector3, yaw: float, size: float, tint: Color, style: = 0, heat: = 0.0, 
		flip: = false) -> void :
	var fam: int = FAMILY_OF[shape]
	var page: = _claim(fam)
	var mm: MultiMesh = (_pages[fam][page] as MultiMeshInstance3D).multimesh
	var slot: = _fill[fam][page]
	_fill[fam][page] = slot + 1
	mm.visible_instance_count = slot + 1
	var q: = Quaternion(Vector3.UP, yaw)
	if flip:
		q = q * Quaternion(Vector3.RIGHT, PI)
	if q.w < 0.0:
		q = - q
	var sb: Vector4 = SHAPE_B[shape]
	var p: = at + Vector3.UP * ((_rest_top[shape] if flip else _rest_h[shape]) + sb.y) * size
	mm.set_instance_transform(slot, Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3(q.x, q.y, q.z)), p))
	mm.set_instance_custom_data(slot, Color(now() - 30.0, -0.05, float(shape) * 4.0 + size, 
		float(style + 4 * (slot % 16) + 64 * (int(round(heat * 63.0)) + 64 * (32 + 64 * (slot * 7 % 64))))))
	mm.set_instance_color(slot, tint.srgb_to_linear())
	var bx: = AABB(p, Vector3.ZERO).grow(2.0 + size)
	_box[fam][page] = bx if slot == 0 else (_box[fam][page] as AABB).merge(bx)
	mm.custom_aabb = _box[fam][page]
	(_pages[fam][page] as MultiMeshInstance3D).custom_aabb = _box[fam][page]
	(_pages[fam][page] as MultiMeshInstance3D).visible = true





func owed() -> bool:
	return not _jobs.is_empty() or now() >= _puff_next




func drain(budget_us: int) -> int:
	var done: = 0
	if now() >= _puff_next:
		_land_puffs()
	if _jobs.is_empty() or not is_inside_tree():
		return done
	var end: = Time.get_ticks_usec() + budget_us
	var space: = get_viewport().world_3d.direct_space_state
	while not _jobs.is_empty():
		var j: = _jobs[0]
		if not j.built:
			_build(j)
		var total: = j.shapes.size() + j.spark_n
		while j.c < total:
			if done > 0 and Time.get_ticks_usec() >= end:
				return done
			if j.c < j.shapes.size():
				_deal(j, j.c, space)
			else:
				_spark(j, j.c)
			j.c += 1
			done += 1
		if net_probe:
			probe[j.spray] = [j.what_sig, j.big_n, j.sig]
		if log_bursts and j.log0.size() == 4:


			print("[debris]%s dealt seed %d: %d pieces asked, %d thrown, %d blocked, %d trails, %d sparks, %d rogue%s" % [_role(), 
				j.spray, j.shapes.size(), thrown - j.log0[0], blocked - j.log0[1], trailed - j.log0[2], 
				sparks - j.log0[3], j.rogues.size(), "" if j.seen else " (not on this screen: big pieces alone)"])
		_jobs.remove_at(0)
	return done





func _build(j: Job) -> void :
	j.built = true
	if log_bursts:
		j.log0 = PackedInt32Array([thrown, blocked, trailed, sparks])
	_rng.seed = hash(Vector2i(j.spray, 3563))
	var arena = game.get("arena") if game != null else null
	var here: = Vector2(j.at.x, j.at.z)



	if tame_on and arena != null and absf(here.x) <= float(arena.half) and absf(here.y) <= float(arena.half):
		j.half = float(arena.half) - EDGE_KEEP

	var far: = 125.0 if tame_on else REACH.x
	if arena != null:
		for b in arena.buildings:
			if not b.fallen and (b.rect as Rect2).grow(far).has_point(here):
				j.houses.append(b)
	var all_hulls = game.get("vehicles") if game != null else null
	if all_hulls != null:
		for v: Vehicle in all_hulls:
			if not is_instance_valid(v):
				continue
			var d2: = v.global_position.distance_squared_to(j.at)
			if d2 < far * far:
				j.hulls.append(v)
			if d2 < 2.25 and int(j.src[0].what) == What.HULL:
				j.exclude.append(v.get_rid())




	var q: float = game.quality.fx_smoke() if game != null and game.get("quality") != null else 1.0

	var own: = RandomNumberGenerator.new()
	own.seed = hash(Vector2i(j.spray, 31265))
	if rogue_on:
		j.vary = own.randf_range(VARY_COUNT.x, VARY_COUNT.y)
		j.vigour = own.randf_range(VARY_VIGOUR.x, VARY_VIGOUR.y)
		if own.randf() < LEAN_ODDS:
			j.lean = own.randf() * TAU
			j.lean_share = own.randf_range(0.5, 0.85)
	for big: bool in [true, false]:
		if not big and not j.seen:
			break
		for si in j.src.size():
			var s: Dictionary = j.src[si]
			var k: float = float(s.k) * count_k * (1.0 if big else q * j.vary)
			var plan: Array = []
			var sparks_n: = 0.0
			match int(s.what):
				What.HULL:
					plan = [[Shape.PLATE, 3.0, 5.0], [Shape.SHARD, 3.0, 5.0], [Shape.WHEEL, 1.0, 2.4], 
						[Shape.HATCH, 0.7, 1.4], [Shape.PIPE, 1.0, 2.0], [Shape.FENDER, 1.0, 2.0], 
						[Shape.SCRAP, 10.0, 16.0]]
					if s.tracked:
						plan.append([Shape.TRACK, 1.0, 2.2])
					sparks_n = _rng.randf_range(16.0, 24.0)
				What.CAR:
					plan = [[Shape.PLATE, 0.6, 1.6], [Shape.SHARD, 1.0, 3.0], [Shape.WHEEL, 0.8, 2.0], 
						[Shape.PIPE, 0.3, 1.2], [Shape.SCRAP, 5.0, 9.0], [Shape.FENDER, 1.0, 2.4]]
					sparks_n = _rng.randf_range(6.0, 12.0)




				What.PLATE_BITS:
					k *= clampf(j.power, 0.6, 1.6)
					plan = [[Shape.SCRAP, 6.0, 10.0], [Shape.SHARD, 0.3, 1.6], [Shape.PLATE, 0.0, 0.8]]
					sparks_n = _rng.randf_range(8.0, 14.0)
				What.HOUSE:
					k *= clampf(j.power, 0.6, 2.2)
					plan = [[Shape.CHUNK, 2.0, 4.0], [Shape.BRICK, 10.0, 16.0], [Shape.RUBBLE, 12.0, 20.0], 
						[Shape.SLAB, 0.2, 1.4], [Shape.BEAM, 0.6, 1.6], [Shape.PLANK, 3.0, 6.0], 
						[Shape.SPLINTER, 8.0, 14.0], [Shape.SHEET, 0.2, 1.3], [Shape.SCRAP, 3.0, 6.0]]
					sparks_n = _rng.randf_range(6.0, 11.0)
				What.WALL:
					k *= clampf(j.power, 0.6, 2.2)
					plan = [[Shape.CHUNK, 1.5, 3.2], [Shape.BRICK, 5.0, 9.0], [Shape.RUBBLE, 8.0, 14.0], 
						[Shape.SCRAP, 1.0, 3.0]]
					sparks_n = _rng.randf_range(3.0, 6.0)
				What.THING:
					k *= clampf(j.power, 0.6, 2.0)
					plan = [[Shape.PLANK, 3.0, 6.0], [Shape.SPLINTER, 7.0, 12.0], [Shape.BEAM, 0.2, 1.1], 
						[Shape.SCRAP, 2.0, 5.0], [Shape.RUBBLE, 2.0, 4.0]]
					if s.get("thin", false):
						plan = [[Shape.SPLINTER, 8.0, 14.0], [Shape.PLANK, 0.0, 1.2], [Shape.SCRAP, 1.0, 2.0]]
					sparks_n = _rng.randf_range(3.0, 6.0)
				What.BLOCK:
					k *= clampf(j.power, 0.6, 2.0)
					plan = [[Shape.CHUNK, 1.5, 3.0], [Shape.SLAB, 0.4, 1.4], [Shape.BRICK, 4.0, 7.0], 
						[Shape.RUBBLE, 4.0, 8.0]]
					sparks_n = _rng.randf_range(3.0, 6.0)
				What.GROUND:

					if not _ground_under(j):
						continue
					k *= clampf(j.power, 0.5, 2.2)
					plan = [[Shape.RUBBLE, 10.0, 16.0], [Shape.SCRAP, 5.0, 8.0]]
					sparks_n = _rng.randf_range(6.0, 12.0)
			if not big and q >= 0.7:
				j.spark_n += int(round(sparks_n * k))
			for e: Array in plan:
				if (int(THROW[int(e[0])][5]) == 1) != big:
					continue

				var want: = _rng.randf_range(float(e[1]), float(e[2])) * k
				var count: = int(floor(want))
				if _rng.randf() < want - float(count):
					count += 1
				for _i in count:
					j.shapes.append(int(e[0]))
					j.of_src.append(si)

	if rogue_on and j.seen and not j.src.is_empty() and q >= 0.4:
		var w0: = int(j.src[0].what)
		var odds: = ROGUE_ODDS_HULL if w0 == What.HULL else ROGUE_ODDS
		var roll: = own.randf()
		var n_rogue: = (2 if roll < odds * 0.2 else 1) if roll < odds else 0
		for _r in n_rogue:
			var shape_r: = Shape.SHARD
			var pick: = own.randf()
			match w0:
				What.HULL, What.CAR, What.PLATE_BITS:
					shape_r = Shape.SHARD if pick < 0.6 else Shape.PIPE
				What.HOUSE, What.WALL, What.BLOCK:
					shape_r = Shape.BRICK if pick < 0.6 else Shape.SHARD
				What.GROUND:
					shape_r = Shape.RUBBLE if pick < 0.5 else Shape.SHARD
			j.rogues.append(j.shapes.size())
			j.shapes.append(shape_r)
			j.of_src.append(0)




func _ground_under(j: Job) -> bool:
	if not is_inside_tree():
		return false
	var space: = get_viewport().world_3d.direct_space_state
	if space == null:
		return true
	_ray.from = Vector3(j.at.x, j.gy + 1.5, j.at.z)
	_ray.to = Vector3(j.at.x, j.gy - 2.5, j.at.z)
	_ray.exclude = j.exclude
	rays += 1
	return not space.intersect_ray(_ray).is_empty()




func _deal(j: Job, i: int, space: PhysicsDirectSpaceState3D) -> void :
	var shape: = j.shapes[i]
	var s: Dictionary = j.src[j.of_src[i]]
	var what: = int(s.what)
	_rng.seed = hash(Vector3i(j.spray, i, 727639))
	var th: Array = THROW[shape]
	var hero: = int(th[5]) == 1
	var rogue: = j.rogues.has(i)
	var scale: = _rng.randf_range(float(th[2]), float(th[3])) * (1.0 if hero else float(s.get("size", 1.0)))
	if rogue:


		scale = _rng.randf_range(0.9, 1.35) * (1.5 if not hero else 1.0)
		if hero and what != What.HULL and what != What.CAR and what != What.PLATE_BITS:
			scale *= 0.5
	var sa: Vector4 = SHAPE_A[shape]
	var sb: Vector4 = SHAPE_B[shape]

	var k0: = maxf(sa.x, 0.02)
	var k: = k0
	var air: = 0
	var tag: = 8 if rogue else 0


	var flip: = _rng.randf() < 0.5 and shape != Shape.WHEEL and shape != Shape.HATCH
	var clr: float = (sb.y + (_rest_top[shape] if flip else _rest_h[shape])) * scale
	var pw: = clampf(0.75 + 0.25 * j.power, 0.7, 1.5)
	var spread: Vector3 = s.spread
	var away: Vector3 = s.away
	var at: = Vector3.ZERO
	var vel: = Vector3.ZERO
	var ok: = false




	var edge_turned: = false
	for _try in 6:
		if _try >= 3 and ( not edge_turned or rogue):
			break
		at = (s.from as Vector3) + Vector3(_rng.randf_range(-1.0, 1.0) * spread.x, 
			_rng.randf_range(-0.6, 1.0) * spread.y, _rng.randf_range(-1.0, 1.0) * spread.z)
		at.y = maxf(at.y, j.gy + clr + 0.15)


		var r: = _rng.randf()
		var el: = 0.0
		if r < 0.15 and not (hero and _rng.randf() < 0.6):
			el = _rng.randf_range(8.0, 22.0)
		elif r < 0.86:
			el = _rng.randf_range(26.0, 60.0)
		else:
			el = _rng.randf_range(60.0, 82.0)


		var reach_k: = _rng.randf_range(0.8, 1.15)
		var fr: = _rng.randf()
		if fr < FAR_SHARE:

			reach_k = _rng.randf_range(FAR_K.x, FAR_K.y if hero else FAR_K.y * 1.3)
			el = _rng.randf_range(20.0, 46.0)
		elif fr < FAR_SHARE + NEAR_SHARE:
			reach_k = _rng.randf_range(NEAR_K.x, NEAR_K.y)
		var az: = _rng.randf() * TAU
		if away != Vector3.ZERO:

			az = atan2(away.z, away.x) + (_rng.randf() - 0.5) * PI * _rng.randf_range(0.5, 1.7)
		elif not hero and j.lean >= 0.0 and _rng.randf() < j.lean_share:

			az = j.lean + (_rng.randf() - 0.5) * PI * _rng.randf_range(0.35, 1.1)
		if rogue:
			el = _rng.randf_range(9.0, 30.0)
		if _try >= 3:
			el = _rng.randf_range(55.0, 80.0)
			reach_k = _rng.randf_range(0.45, 0.8)
		var ce: = cos(deg_to_rad(el))
		var dir: = Vector3(cos(az) * ce, sin(deg_to_rad(el)), sin(az) * ce)
		var speed: = _rng.randf_range(float(th[0]), float(th[1])) * pw * SPEED_K * reach_k * float(s.get("speed", 1.0))
		if not hero:
			speed *= j.vigour

		if reach_cap_on and speed > TOP_SPEED:
			speed = TOP_SPEED
			if not rogue:
				capped += 1
		if rogue:
			speed = _rng.randf_range(ROGUE_SPEED.x, ROGUE_SPEED.y)

		if shape == Shape.HATCH and _rng.randf() < 0.6:
			dir = (dir + Vector3.UP * 1.6).normalized()
		vel = dir * speed

		air = 0
		k = k0
		tag = 8 if rogue else 0
		if tame_on:
			_tame(j, i, at, vel, k0, clr, hero, rogue, sa, sb)
			vel = _t_vel
			air = _t_air
			tag |= _t_tag
			k = k0 * AIR_K[air]
			if _t_tag & 16:
				edge_turned = true
		if _solve(space, j, at, vel, k, clr, hero or rogue, sa, sb):

			if j.half > 0.0 and _t_edge and not _in_map(j, at, vel, k, sa, sb):
				edged += 1
				continue
			ok = true
			break
	if not ok:
		blocked += 1
		return



	if hero and space != null:
		var half: = 0.4 * scale * _size_of(shape)
		if half > 0.18:
			var rest: = _path(at, vel, k, _s_tl, sa.z if _s_live else 0.0, sa.w if _s_live else 0.0, 
				maxf(sb.x, 0.5), 60.0) + Vector3.UP * 0.12
			var push: = _push_off(space, rest, half)
			if push != Vector3.ZERO:


				if _push_off(space, rest + push, half).length() > 0.06:
					blocked += 1
					return
				at += push
	if hero and not rogue:
		j.big_n += 1
		j.sig = hash([j.sig, shape, roundi(vel.x * 100.0), roundi(vel.y * 100.0), roundi(vel.z * 100.0)])
	if dry:
		if record:
			var t_touch: = _fly(at, vel, k, _s_tl)
			recorded.append_array([float(shape), scale, at.x, at.y, at.z, vel.x, vel.y, vel.z, _s_tl, 
				t_touch.x, t_touch.y, t_touch.z, t_touch.x, t_touch.y, t_touch.z, -1.0])
			recorded_tag.append(air + tag)
		return

	if not j.men.is_empty() and float(MASS[shape]) > 0.0 and not rogue:
		_strike_test(j, shape, scale, at, vel, k, _s_tl)


	var base: float = float(SPIN[shape]) / sqrt(maxf(scale, 0.4))
	var mode: = _rng.randf()
	var rate: = 0.0
	var twirl: = 0.0
	if mode < 0.2:
		rate = base * _rng.randf_range(0.03, 0.14)
	elif mode < 0.55:
		rate = base * _rng.randf_range(0.7, 1.5)
	else:
		rate = base * _rng.randf_range(0.5, 1.2)
		twirl = _rng.randf_range(2.5, TWIRL_MAX) * (1.0 if _rng.randf() < 0.5 else -1.0)
	var settle: = maxf(sa.y, 0.5)
	rate = minf(rate, settle * 2.6)


	var q: = Quaternion(Vector3.UP, _rng.randf() * TAU)
	if flip:
		q = q * Quaternion(Vector3.RIGHT, PI)
	if _s_n.y < 0.999:
		var tilt: = Vector3.UP.cross(_s_n)
		if tilt.length_squared() > 1e-06:
			q = Quaternion(tilt.normalized(), Vector3.UP.angle_to(_s_n)) * q
	q = q.normalized()
	if q.w < 0.0:
		q = - q



	var local: = Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1), _rng.randf_range(-1, 1))
	match shape:
		Shape.WHEEL, Shape.HATCH:
			local = Vector3.UP
		Shape.PLATE, Shape.SLAB, Shape.SHEET, Shape.TRACK, Shape.FENDER:
			local = Vector3.UP if _rng.randf() < 0.4 else Vector3(_rng.randf_range(-1, 1), 0.0, _rng.randf_range(-1, 1))
		Shape.PIPE, Shape.BEAM, Shape.PLANK, Shape.SPLINTER, Shape.SHARD:
			local = Vector3(_rng.randf_range(-0.2, 0.2), _rng.randf_range(-1, 1), _rng.randf_range(-1, 1))
	if local.length_squared() < 0.01:
		local = Vector3.UP
	var spin: = (q * local.normalized()) * rate

	var metal: = FAMILY_OF[shape] == Family.METAL
	var heat: = 0.0
	if what == What.HULL or what == What.CAR:
		heat = _rng.randf_range(0.3, 1.0)
	elif what == What.PLATE_BITS:
		heat = _rng.randf_range(0.2, 0.7)
	elif metal:

		heat = _rng.randf_range(0.35, 0.95)
	else:
		heat = _rng.randf_range(0.0, 0.25) * clampf(j.power - 0.5, 0.0, 1.0)



	var trail: = -1
	var smoke: = 0.0
	var sm: = _rng.randf()
	var smokers: = float(th[4])


	var body: = 1.0
	if what == What.GROUND:
		smokers = 0.8 if metal else 0.66
		body = DUST_BODY
	elif what != What.HULL and what != What.CAR and not hero:
		smokers = minf(smokers * SMOKE_MORE, 0.9)
		body = DUST_BODY
	if rogue:

		heat = maxf(heat, 0.8 if metal else 0.3)
		smokers = 1.0
		sm = _rng.randf_range(0.85, 1.0)
		body = DUST_BODY
	if trails_on and j.seen and j.tnear >= 0 and sm < smokers:


		smoke = pow(sm / smokers, 1.1 if body <= 1.0 else 0.8)
		var tr: = _rng.randf()
		if what == What.HULL or what == What.CAR:
			trail = Trail.BURN if tr < 0.62 else (Trail.WHITE if tr < 0.9 else Trail.EMBER)
			if fine_on:


				trail = Trail.BURN if tr < 0.42 else (Trail.WHITE if tr < 0.8 else Trail.EMBER)
			if shape == Shape.WHEEL:
				trail = Trail.BURN
		elif what == What.PLATE_BITS:
			trail = Trail.EMBER if tr < 0.6 else Trail.WHITE
		elif metal:
			trail = Trail.EMBER
		elif what == What.GROUND:


			trail = Trail.DUST if tr < (0.8 if _desert() else 0.5) else Trail.EMBER
		elif FAMILY_OF[shape] == Family.MASONRY:
			trail = Trail.DUST if tr < 0.8 else Trail.EMBER
		elif what == What.HOUSE:

			trail = Trail.DUST if tr < 0.3 else (Trail.EMBER if tr < 0.7 else Trail.BURN)
		else:
			trail = Trail.DUST if tr < 0.55 else (Trail.EMBER if tr < 0.88 else Trail.BURN)
		if rogue and (what == What.HULL or what == What.CAR or what == What.PLATE_BITS):
			trail = Trail.BURN
		if trail == Trail.BURN or trail == Trail.WHITE:
			heat = maxf(heat, 0.7)
	var tone: = int(s.style) + 4 * (_rng.randi() % 16)
	var seed6: = _rng.randi() % 64
	var twirl6: = 32 + int(round(twirl / TWIRL_MAX * 31.0))
	var pack: = float(tone + 64 * (int(round(heat * 63.0)) + 64 * (twirl6 + 64 * seed6)))
	var fam: int = FAMILY_OF[shape]
	var page: = _claim(fam)
	var mm: MultiMesh = (_pages[fam][page] as MultiMeshInstance3D).multimesh
	var slot: = _fill[fam][page]
	_fill[fam][page] = slot + 1
	mm.visible_instance_count = slot + 1
	mm.set_instance_transform(slot, Transform3D(Basis(vel, spin, Vector3(q.x, q.y, q.z)), at))
	var tl: = _s_tl if _s_live else - _s_tl
	mm.set_instance_custom_data(slot, Color(j.t0, tl, float(shape + 16 * air) * 4.0 + scale, pack))


	var paint: Color = s.get("tint", PLASTER)
	if metal and what != What.HULL and what != What.CAR and what != What.PLATE_BITS:
		paint = FRAGMENT
	mm.set_instance_color(slot, paint.srgb_to_linear())


	var touch: = _fly(at, vel, k, _s_tl)
	var lies: = _path(at, vel, k, _s_tl, sa.z if _s_live else 0.0, sa.w if _s_live else 0.0, maxf(sb.x, 0.5), 60.0)
	var apex: = at.y + maxf(vel.y, 0.0) * maxf(vel.y, 0.0) / (2.0 * GRAVITY)
	var bx: = AABB(at, Vector3.ZERO).expand(touch).expand(lies).expand(Vector3(at.x, apex, at.z)).grow(1.0 + scale)
	_box[fam][page] = bx if slot == 0 else (_box[fam][page] as AABB).merge(bx)
	mm.custom_aabb = _box[fam][page]
	(_pages[fam][page] as MultiMeshInstance3D).custom_aabb = _box[fam][page]
	(_pages[fam][page] as MultiMeshInstance3D).visible = true
	var gone: = j.t0 + _s_tl + LINGER + FADE + 3.0
	if gone > _until[fam][page]:
		_until[fam][page] = gone
		if not _ringing[fam][page]:
			_ringing[fam][page] = 1
			get_tree().create_timer(maxf(gone - now(), 0.1), true, false, true).timeout.connect(
				_expire.bind(fam, page))
	thrown += 1
	if hero and scale * _size_of(shape) > 0.45 and _puffs.size() < PUFFS_OWED and _s_sink < 0.0:
		var down: = _vel_at(vel, k, _s_tl)
		_puffs.append([j.t0 + _s_tl, touch - Vector3.UP * clr, clampf(absf(down.y) / 14.0, 0.45, 1.3), 
			Vector3(down.x, 0.0, down.z)])
		_puff_next = minf(_puff_next, j.t0 + _s_tl)
	if trail >= 0:



		var fire: = scale
		if ( not hero or rogue) and what != What.HULL and what != What.CAR and what != What.PLATE_BITS:
			fire = clampf(_size_of(shape) * scale * 0.39, 0.04, 3.9)
		elif fine_on and not hero:

			fire = clampf(_size_of(shape) * scale * 0.6, 0.04, 3.9)
		_lay_trail(j, shape, scale, at, vel, tl, trail, heat, smoke, _s_sink, body, fire, air)
	if record:
		recorded.append_array([float(shape), scale, at.x, at.y, at.z, vel.x, vel.y, vel.z, _s_tl, 
			touch.x, touch.y, touch.z, lies.x, lies.y, lies.z, float(trail)])
		recorded_tag.append(air + tag)












func _tame(j: Job, i: int, at: Vector3, vel: Vector3, k0: float, clr: float, hero: bool, rogue: bool, 
		sa: Vector4, sb: Vector4) -> void :
	_t_vel = vel
	_t_air = 0
	_t_tag = 0
	var floor_h: = j.gy + clr
	var cap: = lerpf(FAR_CAP.x, FAR_CAP.y, clampf((j.power - 0.6) / 1.6, 0.0, 1.0))
	if rogue:
		cap = lerpf(ROGUE_REACH.x, ROGUE_REACH.y, _hash01(j.spray, i, 21185))
	elif hero:
		cap *= BIG_CAP
	var want: = cap
	var vh: = Vector2(vel.x, vel.z)

	var lies: = _lies_out(at, vel, k0, floor_h, sa, sb)
	_t_edge = false
	if j.half > 0.0 and vh.length_squared() > 0.01:
		var room: = _room(at, vh.normalized(), j.half)
		var lies0: = lies
		if lies0 > room and room < 0.45 * minf(lies0, cap):

			for _side in 2:
				var d: = vh.normalized()
				var tx: = INF
				var tz: = INF


				if absf(d.x) > 1e-05:
					tx = ((j.half if d.x > 0.0 else - j.half) - at.x) / d.x
				if absf(d.y) > 1e-05:
					tz = ((j.half if d.y > 0.0 else - j.half) - at.z) / d.y
				if tx <= tz:
					_t_vel.x = - _t_vel.x
				else:
					_t_vel.z = - _t_vel.z
				vh = Vector2(_t_vel.x, _t_vel.z)
				room = _room(at, vh.normalized(), j.half)
				if room >= 0.45 * minf(lies0, cap):
					break
			_t_tag |= 16
			turned += 1
			lies = _lies_out(at, _t_vel, k0, floor_h, sa, sb)
		want = minf(cap, room)


		_t_edge = room - minf(lies, want) < 8.0
	if lies <= want:
		return

	if not hero or rogue:
		var k_max: = AIR_MAX_K_ROGUE if rogue else AIR_MAX_K
		for a in range(1, AIR_K.size()):
			if k0 * AIR_K[a] > k_max:
				break
			_t_air = a
			lies = _lies_out(at, _t_vel, k0 * AIR_K[a], floor_h, sa, sb)
			if lies <= want:
				break
		if _t_air > 0:
			aired += 1
		if lies <= want:
			return

	var kk: = k0 * AIR_K[_t_air]
	var lo: = 0.0
	var hi: = 1.0
	for _b in 9:
		var mid: = (lo + hi) * 0.5
		if _lies_out(at, _t_vel * mid, kk, floor_h, sa, sb) > want:
			hi = mid
		else:
			lo = mid
	_t_vel *= lo
	_t_tag |= 32
	slowed += 1




static func _room(at: Vector3, d: Vector2, half: float) -> float:
	var t: = INF
	if d.x > 1e-05:
		t = minf(t, (half - at.x) / d.x)
	elif d.x < -1e-05:
		t = minf(t, ( - half - at.x) / d.x)
	if d.y > 1e-05:
		t = minf(t, (half - at.z) / d.y)
	elif d.y < -1e-05:
		t = minf(t, ( - half - at.z) / d.y)
	return maxf(t, 0.0)




static func _lies_out(at: Vector3, vel: Vector3, k: float, floor_h: float, sa: Vector4, sb: Vector4) -> float:
	var tl: = _land_time(at.y, vel.y, k, floor_h)
	var p: = _path(at, vel, k, tl, sa.z, sa.w, maxf(sb.x, 0.5), 60.0)
	return Vector2(p.x - at.x, p.z - at.z).length()




func _in_map(j: Job, at: Vector3, vel: Vector3, k: float, sa: Vector4, sb: Vector4) -> bool:
	var lim: = j.half + EDGE_KEEP - 0.5
	var touch: = _fly(at, vel, k, _s_sink if _s_sink >= 0.0 else _s_tl)
	if absf(touch.x) > lim or absf(touch.z) > lim:
		return false
	if _s_sink >= 0.0:
		return true
	var lies: = _path(at, vel, k, _s_tl, sa.z if _s_live else 0.0, sa.w if _s_live else 0.0, maxf(sb.x, 0.5), 60.0)
	return absf(lies.x) <= lim and absf(lies.z) <= lim



static func _hash01(a: int, b: int, c: int) -> float:
	return float(hash(Vector3i(a, b, c)) & 16777215) / 16777216.0



static func _size_of(shape: int) -> float:
	return [0.9, 0.7, 0.66, 0.55, 0.6, 1.1, 1.0, 0.2, 0.55, 0.24, 0.14, 0.8, 1.7, 1.1, 0.35, 1.0][shape]





func _lay_trail(j: Job, shape: int, scale: float, at: Vector3, vel: Vector3, tl: float, kind: int, 
		heat: float, amount: float, sink: = -1.0, body: = 1.0, fire: = -1.0, air: = 0) -> void :
	var page: = _trail_page(j, vel)
	if _tfill[page] >= TRAIL_PAGE:
		return


	var f: = fine_on
	var w0: = 0.1
	var grow: = 0.2
	var lin: = 0.03
	var hang: = 2.0
	var stop: = absf(tl)
	var dens: = 1.0
	var lift: = 0.3
	var decay: = 0.3
	match kind:
		Trail.BURN:
			w0 = (_rng.randf_range(0.11, 0.17) if f else _rng.randf_range(0.3, 0.46)) * sqrt(scale)
			grow = 0.23 if f else 0.42
			lin = 0.03 if f else 0.08
			hang = _rng.randf_range(2.8, 4.5)


			stop = absf(tl) + _rng.randf_range(1.0, 7.0) if amount > 0.6\
			else absf(tl) * lerpf(0.25, 1.0, amount / 0.6) * _rng.randf_range(0.8, 1.0)
			dens = _rng.randf_range(0.75, 1.0)
			lift = 0.55
			decay = _rng.randf_range(0.15, 0.5)
		Trail.WHITE:
			w0 = _rng.randf_range(0.09, 0.14) if f else _rng.randf_range(0.24, 0.36)
			grow = 0.2 if f else 0.36
			lin = 0.025 if f else 0.06
			hang = _rng.randf_range(3.0, 5.0)
			stop = minf(absf(tl), _rng.randf_range(1.0, 2.4)) * lerpf(0.4, 1.0, amount)
			lift = 0.2
			decay = 0.25
		Trail.DUST:
			w0 = (_rng.randf_range(0.13, 0.22) if f else _rng.randf_range(0.24, 0.42)) * scale
			grow = 0.28 if f else 0.5
			lin = 0.07 if f else 0.12
			hang = _rng.randf_range(1.2, 2.2)
			stop = absf(tl) + 0.1



			if body > 1.0:
				w0 = (_rng.randf_range(0.13, 0.22) if f else _rng.randf_range(0.24, 0.42)) * minf(scale, 1.4)
				grow = 0.24 if f else 0.4
			dens = minf((_rng.randf_range(0.42, 0.7) if f else _rng.randf_range(0.3, 0.55)) * body, 0.95 if f else 0.9)
			hang *= lerpf(1.0, 1.35, clampf(body - 1.0, 0.0, 1.0))
			lift = 0.03
			decay = _rng.randf_range(0.8, 1.6) / body
		Trail.EMBER:
			w0 = (_rng.randf_range(0.07, 0.11) if f else _rng.randf_range(0.18, 0.28))\
			* lerpf(1.0, 1.4, clampf(body - 1.0, 0.0, 1.0))
			grow = 0.17 if f else 0.3
			lin = 0.02 if f else 0.05
			hang = _rng.randf_range(1.6, 2.8) * lerpf(1.0, 1.3, clampf(body - 1.0, 0.0, 1.0))
			stop = absf(tl) + _rng.randf_range(0.0, 3.0) if amount > 0.5\
			else absf(tl) * lerpf(0.3, 1.0, amount * 2.0)
			dens = _rng.randf_range(0.6, 0.9) if f else _rng.randf_range(0.5, 0.8)
			lift = 0.4
			decay = 0.3

	if sink > 0.0:
		stop = minf(stop, sink)


	w0 *= lerpf(0.66, 1.1, amount) if f else lerpf(0.5, 1.15, amount)
	if f:



		grow *= lerpf(0.8, 1.25, amount)
	dens *= lerpf(0.6, 1.0, amount) if f else lerpf(0.5, 1.0, amount)
	hang *= lerpf(0.55, 1.1, amount)
	decay += (1.0 - amount) * 0.5
	var pack: = float(int(round(clampf(heat, 0.0, 1.0) * 63.0)) + 64 * (int(round(clampf(dens, 0.0, 1.0) * 63.0))
		+ 64 * (int(round(clampf(lift / 2.0, 0.0, 1.0) * 63.0)) + 64 * int(round(clampf(decay / 3.0, 0.0, 1.0) * 63.0)))))
	var k: = maxf(SHAPE_A[shape].x, 0.02) * AIR_K[air]


	var thin: = 0
	if f:

		thin = _slices(at, vel, k, minf(stop, absf(tl)), stop > absf(tl) + 0.05, w0, grow, lin, hang) / 4

	elif stop <= absf(tl) + 0.15:
		var need: = vel.length() * minf(stop, absf(tl)) * 0.75 / maxf((w0 + 0.6 * grow) / 0.52 * 0.45, 0.05)
		thin = 5 if need <= 9.0 else (4 if need <= 13.0 else (3 if need <= 18.0 else (2 if need <= 24.0 else (1 if need <= 32.0 else 0))))


	var emerge: = 0
	if f:
		var r_out: = (EMERGE.x + EMERGE.y * j.power) * lerpf(0.55, 1.2, _hash01(j.spray, roundi(vel.z * 61.0), roundi(vel.y * 53.0)))
		if page == j.tfar:
			r_out *= 0.5
		emerge = clampi(roundi(r_out * 4.0), 0, 31)
	_write_trail(j, page, at, vel, Vector3(w0, grow, hang), 
		Vector3(stop, float(kind + 8 * thin + 256 * emerge) + _rng.randf() * 0.99, lin), 
		Color(j.t0, tl, float(shape + 16 * air) * 4.0 + (scale if fire < 0.0 else fire), pack), stop + hang)
	trailed += 1








static func _slices(at: Vector3, vel: Vector3, k: float, fly: float, rests: bool, w0: float, grow: float, 
		lin: float, hang: float) -> int:

	var way: = 0.0
	var prev: = at
	for i in 4:
		var p: = _fly(at, vel, k, fly * float(i + 1) * 0.25)
		way += prev.distance_to(p)
		prev = p
	var age: = 0.35 * hang
	var w: = w0 + grow * sqrt(age) + lin * age

	var long: = w / COL_SHARE * (WIN.y / WIN.x) / maxf(HullDamageFX._cell_aspect, 0.1)
	var apart: = maxf(long / 1.7 * 1.35, 0.5)
	var n: = way / apart
	if rests:
		n /= 0.8
	return clampi(int(ceil(n / 4.0)) * 4, 8, PUFFS_FINE)





func _trail_page(j: Job, vel: Vector3) -> int:
	if fine_on:


		var way: = Vector3(vel.x, vel.y * 0.3, vel.z)
		var d: = way.normalized().dot(j.view) if way.length_squared() > 1e-06 else 0.0
		var coin: = _hash01(j.spray, roundi(vel.x * 97.0), roundi(vel.z * 89.0))
		return j.tfar if d + (coin - 0.5) * 1.1 > 0.0 else j.tnear
	return j.tfar if Vector3(vel.x, vel.y * 0.3, vel.z).dot(j.view) > 0.0 else j.tnear



func _spark(j: Job, i: int) -> void :
	if j.tnear < 0 or dry:
		return
	_rng.seed = hash(Vector3i(j.spray, i, 375372))
	var s: Dictionary = j.src[0]
	var spread: Vector3 = s.spread
	var at: = (s.from as Vector3) + Vector3(_rng.randf_range(-1.0, 1.0) * spread.x, 
		_rng.randf_range(-0.3, 1.0) * spread.y, _rng.randf_range(-1.0, 1.0) * spread.z)
	at.y = maxf(at.y, j.gy + 0.2)
	var el: = deg_to_rad(_rng.randf_range(10.0, 80.0))
	var az: = _rng.randf() * TAU
	var away: Vector3 = s.away
	if away != Vector3.ZERO:
		az = atan2(away.z, away.x) + (_rng.randf() - 0.5) * PI * _rng.randf_range(0.5, 1.7)
	var vel: = Vector3(cos(az) * cos(el), sin(el), sin(az) * cos(el)) * _rng.randf_range(10.0, 28.0)
	var k: float = SHAPE_A[Shape.SCRAP].x
	var tl: = _land_time(at.y, vel.y, k, j.gy + 0.03)
	var life: = _rng.randf_range(0.5, 1.5)

	if j.half > 0.0:
		var lim: = j.half + EDGE_KEEP - 0.5
		var sa: Vector4 = SHAPE_A[Shape.SCRAP]
		var end: = _path(at, vel, k, tl, sa.z, sa.w, maxf(SHAPE_B[Shape.SCRAP].x, 0.5), life)
		if absf(end.x) > lim:
			vel.x = - vel.x
		if absf(end.z) > lim:
			vel.z = - vel.z
	var pack: = float(63 + 64 * 63)
	var page: = _trail_page(j, vel)
	if _tfill[page] >= TRAIL_PAGE:
		return
	_write_trail(j, page, at, vel, Vector3(0.035, 0.0, _rng.randf_range(0.07, 0.14)), 
		Vector3(life, float(Trail.SPARK) + _rng.randf() * 0.99, 0.0), 
		Color(j.t0, tl, float(Shape.SCRAP) * 4.0 + 1.0, pack), life + 0.2)
	sparks += 1


func _write_trail(j: Job, p: int, at: Vector3, vel: Vector3, r1: Vector3, r2: Vector3, cd: Color, 
		lasts: float) -> void :
	var mmi: = _tpages[p]
	var slot: = _tfill[p]
	_tfill[p] = slot + 1
	mmi.multimesh.visible_instance_count = slot + 1
	mmi.multimesh.set_instance_transform(slot, Transform3D(Basis(vel, r1, r2), at))
	mmi.multimesh.set_instance_custom_data(slot, cd)
	mmi.visible = true
	var gone: = j.t0 + lasts + 0.5
	if gone > _tuntil[p]:
		_tuntil[p] = gone
		if not _tringing[p]:
			_tringing[p] = 1
			get_tree().create_timer(maxf(gone - now(), 0.1), true, false, true).timeout.connect(
				_expire_trails.bind(p))




func _claim(fam: int) -> int:
	var p: = _page[fam]
	if _fill[fam][p] >= PAGE:
		p = (p + 1) % PAGES
		_page[fam] = p
		_fill[fam][p] = 0
		_until[fam][p] = -1.0
		(_pages[fam][p] as MultiMeshInstance3D).multimesh.visible_instance_count = 0
	return p




func _expire(fam: int, page: int) -> void :
	if not is_instance_valid(self) or not is_inside_tree():
		return
	var left: float = _until[fam][page] - now()
	if left > 0.05:
		get_tree().create_timer(left, true, false, true).timeout.connect(_expire.bind(fam, page))
		return
	_ringing[fam][page] = 0
	(_pages[fam][page] as MultiMeshInstance3D).visible = false


func _expire_trails(page: int) -> void :
	if not is_instance_valid(self) or not is_inside_tree():
		return
	var left: float = _tuntil[page] - now()
	if left > 0.05:
		get_tree().create_timer(left, true, false, true).timeout.connect(_expire_trails.bind(page))
		return
	_tringing[page] = 0
	_tpages[page].visible = false




func _land_puffs() -> void :
	var t: = now()
	var i: = 0
	_puff_next = INF
	while i < _puffs.size():
		var p: Array = _puffs[i]
		if float(p[0]) > t:
			_puff_next = minf(_puff_next, float(p[0]))
			i += 1
			continue
		if game != null and game.has_method(&"spawn_dust") and t - float(p[0]) < 0.5:
			var tint: Color = game.ground_dust_tint() if game.has_method(&"ground_dust_tint")\
			else Color(0.66, 0.58, 0.46, 0.0)
			game.spawn_dust(p[1], p[3], 2 + int(float(p[2]) * 2.0), float(p[2]), 0.9, tint)
		_puffs.remove_at(i)






func _men_near(at: Vector3) -> Array:
	var out: Array = []
	if game == null or not game.has_method(&"near"):
		return out
	for s: Soldier in game.near(at, STRIKE_REACH):
		if not is_instance_valid(s) or s.dead or s.below or s.stowed():
			continue
		if s.global_position.distance_squared_to(at) <= STRIKE_REACH * STRIKE_REACH:
			out.append(s)
	return out








func _strike_test(j: Job, shape: int, scale: float, at: Vector3, vel: Vector3, k: float, tl: float) -> void :
	var vh: = Vector2(vel.x, vel.z)
	var speed_h: = vh.length()
	if speed_h < 1.0:
		return
	var dir: = vh / speed_h
	var half: = 0.5 * scale * _size_of(shape)
	var reach: = 0.38 + minf(half, 0.7)
	var trench = game.get("trench") if game != null else null
	for s_obj in j.men:
		if not is_instance_valid(s_obj):
			continue
		var s: = s_obj as Soldier
		if s.dead or j.struck.has(s.get_instance_id()):
			continue
		var m: = s.global_position
		var rel: = Vector2(m.x - at.x, m.z - at.z)
		var along: = rel.dot(dir)
		if along < 0.6 or absf(rel.x * dir.y - rel.y * dir.x) > reach:
			continue

		var u: = along * k / speed_h
		if u >= 0.98:
			continue
		var t: = - log(1.0 - u) / k
		if t >= tl:
			continue
		var y: = _fly(at, vel, k, t).y
		if y - half * 0.5 > m.y + s.eye_height() + 0.14 or y + half * 0.5 < m.y + 0.05:
			continue

		if trench != null and is_instance_valid(trench) and trench.sheltered(m):
			continue
		j.struck[s.get_instance_id()] = true
		strike_found += 1
		var v_imp: = _vel_at(vel, k, t)
		var weight: float = float(MASS[shape]) * scale * scale
		var delay: = j.t0 + t - now()
		if delay <= 0.03:
			_strike(s, Vector3(m.x, y, m.z), v_imp, weight, reach)
		else:

			get_tree().create_timer(delay, false, true).timeout.connect(
				_strike.bind(s, Vector3(m.x, y, m.z), v_imp, weight, reach))






func _strike(s_obj: Variant, at: Vector3, v_imp: Vector3, weight: float, reach: float) -> void :
	if not is_instance_valid(s_obj) or not (s_obj is Soldier):
		return
	var s: = s_obj as Soldier
	if s.dead or s.stowed():
		return
	var m: = s.global_position
	if Vector2(m.x - at.x, m.z - at.z).length() > reach + 0.45:
		return
	var carried: = weight * v_imp.length()
	var dmg: = clampf(carried / STRIKE_HARM, 6.0, 400.0)
	s.take_damage(dmg, null)
	if dmg > 0.5:
		Blood.blast(s, at, minf(dmg, 70.0))
		SELF_AID.blast(s, at)
	var along: = Vector3(v_imp.x, 0.0, v_imp.z)
	if along.length_squared() < 0.01:
		along = Vector3.FORWARD
	s.knock_back(m - along.normalized() * 1.5, clampf(1.6 + carried / 190.0, 2.2, 9.5) * s.knock_scale(), 
		false, clampf(0.8 + carried / 900.0, Soldier.FLING_GRENADE, Soldier.FLING_SHELL))
	s.add_suppression(0.6)
	strikes += 1
	if log_bursts:
		print("[debris]%s struck %s: %.0f kg at %.1f m/s, %.0f harm" % [_role(), s.name, weight, v_imp.length(), dmg])








func _solve(space: PhysicsDirectSpaceState3D, j: Job, at: Vector3, vel: Vector3, k: float, clr: float, 
		hero: bool, sa: Vector4, sb: Vector4) -> bool:
	var gy: = j.gy
	_s_n = Vector3.UP
	_s_live = true
	_s_sink = -1.0
	var t_est: = _land_time(at.y, vel.y, k, gy + clr)
	_s_tl = t_est
	if space == null:
		return true
	_ray.exclude = j.exclude
	var found: = false
	if hero:

		var prev: = at
		var prev_t: = 0.0
		for f: float in MARCH:
			var t: = t_est * f
			var p: = _fly(at, vel, k, t)
			_ray.from = prev
			_ray.to = p
			rays += 1
			var hit: = space.intersect_ray(_ray)
			if not hit.is_empty():
				var hn: Vector3 = hit.normal
				if hn.y < 0.45:
					return false
				var hp: Vector3 = hit.position

				if hp.y > gy + 0.3 and _on_thing(j, hp):
					return false
				var tl: = _land_time(at.y, vel.y, k, hp.y + clr)
				if tl < prev_t - 0.05 or tl > t + 0.3:
					tl = lerpf(prev_t, t, prev.distance_to(hp) / maxf(prev.distance_to(p), 0.001))
				_s_tl = maxf(tl, 0.05)
				_s_n = hn
				found = true
				break
			prev = p
			prev_t = t
		if not found:



			_s_live = false
			_s_sink = t_est
			_s_tl = t_est * 4.0
			return true
	else:

		var land: = _fly(at, vel, k, t_est)
		_ray.from = at
		_ray.to = land + Vector3.UP * 0.25
		rays += 1
		var wall: = space.intersect_ray(_ray)
		if not wall.is_empty() and (wall.normal as Vector3).y < 0.45:
			return false



		var apex: = at.y + 0.85 * maxf(vel.y, 0.0) * maxf(vel.y, 0.0) / (2.0 * GRAVITY)
		_ray.from = Vector3(land.x, maxf(apex, land.y) + 0.6, land.z)
		_ray.to = land + Vector3.DOWN * 6.0
		rays += 1
		var under: = space.intersect_ray(_ray)
		if not under.is_empty() and (under.position as Vector3).y + clr > apex:


			_ray.from = land + Vector3.UP * 1.2
			rays += 1
			under = space.intersect_ray(_ray)
		if not under.is_empty() and (under.normal as Vector3).y >= 0.45:
			var uy: float = (under.position as Vector3).y
			if absf(uy - gy) > 0.04:
				_s_tl = maxf(_land_time(at.y, vel.y, k, uy + clr), 0.05)
				if absf(uy - gy) > 0.3:

					if uy > gy and _on_thing(j, under.position):
						return false





					var on: = _fly(at, vel, k, _s_tl)
					_ray.from = on + Vector3.UP * 0.3
					_ray.to = on + Vector3.DOWN * (clr + 0.35)
					rays += 1
					var held: = space.intersect_ray(_ray)
					if held.is_empty() or (held.normal as Vector3).y < 0.45:
						return false
			_s_n = under.normal
		elif not under.is_empty():

			return false
		else:

			_s_live = false
			_s_sink = t_est
			_s_tl = t_est * 4.0
			return true

	var touch: = _fly(at, vel, k, _s_tl)
	var lies: = _path(at, vel, k, _s_tl, sa.z, sa.w, maxf(sb.x, 0.5), 60.0)
	var run: = lies - touch
	run.y = 0.0
	if run.length_squared() > 0.04:
		_ray.from = touch + Vector3.UP * 0.12
		_ray.to = touch + Vector3.UP * 0.12 + run + run.normalized() * 0.35
		rays += 1
		if not space.intersect_ray(_ray).is_empty():
			_s_live = false
		else:


			_ray.from = Vector3(lies.x, touch.y + 0.3, lies.z)
			_ray.to = Vector3(lies.x, touch.y - clr - 0.3, lies.z)
			rays += 1
			var floor_hit: = space.intersect_ray(_ray)
			if floor_hit.is_empty() or (floor_hit.normal as Vector3).y < 0.45\
			or absf((floor_hit.position as Vector3).y + clr - touch.y) > 0.2:
				_s_live = false
	return true







func _on_thing(j: Job, p: Vector3) -> bool:
	for b in j.houses:
		if b.contains(p, 0.1):
			return true
	for v: Vehicle in j.hulls:
		if is_instance_valid(v):
			var box: Vector3 = Vehicle.HULL[v.kind]
			var d: = v.global_position - p
			d.y = 0.0
			if d.length_squared() < box.z * box.z * 0.3:
				return true
	var arena = game.get("arena") if game != null else null
	if arena == null:
		return false
	for i: int in arena._near_boxes(p, 0.3, arena.boxes.size()):
		var b: Dictionary = arena.boxes[i]
		if b.get("dead", false):
			continue
		var c: Vector3 = b["center"]
		var sz: Vector3 = b["size"]
		if absf(p.x - c.x) <= sz.x * 0.5 + 0.1 and absf(p.z - c.z) <= sz.z * 0.5 + 0.1 and p.y > c.y + 0.2:
			return true
	return false





func _push_off(space: PhysicsDirectSpaceState3D, p: Vector3, half: float) -> Vector3:
	var push: = Vector3.ZERO
	for d: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]:
		_ray.from = p
		_ray.to = p + d * half
		rays += 1
		var hit: = space.intersect_ray(_ray)
		if not hit.is_empty() and absf((hit.normal as Vector3).y) < 0.6:
			push -= d * (half - p.distance_to(hit.position) + 0.04)
	return push





static func _land_time(y0: float, vy0: float, k: float, floor_h: float) -> float:
	var g: = GRAVITY
	var drop: = y0 - floor_h
	var t: = (vy0 + sqrt(maxf(vy0 * vy0 + 2.0 * g * drop, 0.0))) / g
	var vt: = - g / k
	for _i in 6:
		var e: = exp( - k * t)
		var y: = y0 + vt * t + (vy0 - vt) * (1.0 - e) / k
		var v: = vt + (vy0 - vt) * e
		if absf(v) < 0.001:
			break
		var nt: = t - (y - floor_h) / v
		if nt <= 0.0:
			break
		t = nt
	return clampf(t, 0.05, 30.0)




static func _fly(at: Vector3, vel: Vector3, k: float, t: float) -> Vector3:
	var vt: = Vector3(0.0, - GRAVITY / k, 0.0)
	return at + vt * t + (vel - vt) * ((1.0 - exp( - k * t)) / k)


static func _vel_at(vel: Vector3, k: float, t: float) -> Vector3:
	var vt: = Vector3(0.0, - GRAVITY / k, 0.0)
	return vt + (vel - vt) * exp( - k * t)



static func _path(p0: Vector3, v0: Vector3, k: float, tl: float, bnc: float, keep: float, skid: float, 
		t: float) -> Vector3:
	var tf: = clampf(t, 0.0, tl)
	var pos: = _fly(p0, v0, k, tf)
	if t <= tl:
		return pos
	var vel: = _vel_at(v0, k, tf)
	var vy1: = maxf( - vel.y, 0.0) * bnc
	var h1: = 2.0 * vy1 / GRAVITY
	if h1 <= 0.05:
		h1 = 0.0
		vy1 = 0.0
	var vy2: = vy1 * bnc
	var h2: = 2.0 * vy2 / GRAVITY
	if h2 <= 0.05:
		h2 = 0.0
		vy2 = 0.0
	var s: = t - tl
	var vh: = Vector2(vel.x, vel.z) * keep
	if s < h1:
		return pos + Vector3(vh.x * s, vy1 * s - 0.5 * GRAVITY * s * s, vh.y * s)
	pos += Vector3(vh.x, 0.0, vh.y) * h1
	s -= h1
	if h1 > 0.0:
		vh *= keep
	if s < h2:
		return pos + Vector3(vh.x * s, vy2 * s - 0.5 * GRAVITY * s * s, vh.y * s)
	pos += Vector3(vh.x, 0.0, vh.y) * h2
	s -= h2
	if h2 > 0.0:
		vh *= keep
	return pos + Vector3(vh.x, 0.0, vh.y) * ((1.0 - exp( - skid * s)) / skid)







static func chain() -> ArrayMesh:
	if _chain != null:
		return _chain
	var v: = PackedVector3Array()
	var uv: = PackedVector2Array()
	var uv2: = PackedVector2Array()
	var idx: = PackedInt32Array()
	for j in puffs() + 1:
		var a: = j * 4
		for c: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
			v.append(Vector3.ZERO)
			uv.append(c)
			uv2.append(Vector2(float(j), 0.0))
		idx.append_array([a, a + 1, a + 2, a, a + 2, a + 3])
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_TEX_UV2] = uv2
	arr[Mesh.ARRAY_INDEX] = idx
	_chain = ArrayMesh.new()
	_chain.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_chain.custom_aabb = AABB(Vector3(-1, -1, -1), Vector3(2, 2, 2))
	return _chain






static func kit() -> Array[ArrayMesh]:
	if not _kits.is_empty():
		return _kits
	_rest_h.resize(16)
	_rest_h.fill(0.0)
	var rng: = RandomNumberGenerator.new()
	rng.seed = 2980412907
	var b: = Kit.new()



	b.begin(Shape.PLATE)
	var poly: = b.torn(rng, 11, 0.47, 0.34, 0.3)
	b.slab(poly, -0.022, 0.022, Face.PAINT, Face.STEEL, Face.STEEL)
	b.box(Vector3(0.12, 0.034, 0.05), Vector3(0.09, 0.012, 0.03), Face.PAINT)
	b.box(Vector3(-0.2, 0.03, -0.1), Vector3(0.03, 0.01, 0.03), Face.STEEL)
	for i in 4:
		b.box(Vector3(-0.24 + 0.13 * float(i), 0.028, 0.16), Vector3(0.016, 0.008, 0.016), Face.STEEL)
	b.warp( func(p: Vector3) -> Vector3:
		return Vector3(p.x, p.y + 0.09 * sin(p.x * 2.6 + 0.4) + 0.05 * p.z * p.x * 4.0, p.z))
	b.end()

	b.begin(Shape.SHARD)
	b.slab(PackedVector2Array([Vector2(-0.4, -0.05), Vector2(-0.15, -0.085), Vector2(0.12, -0.06), 
		Vector2(0.4, -0.015), Vector2(0.3, 0.035), Vector2(0.05, 0.07), Vector2(-0.22, 0.09), 
		Vector2(-0.37, 0.04)]), -0.012, 0.012, Face.PAINT, Face.STEEL, Face.STEEL)
	b.warp( func(p: Vector3) -> Vector3:
		var a: = p.x * 1.5
		var y: = p.y + 0.3 * p.x * p.x
		return Vector3(p.x, y * cos(a) - p.z * sin(a), y * sin(a) + p.z * cos(a)))
	b.end()

	b.begin(Shape.WHEEL)
	b.ring(0.0, 0.25, 0.33, 0.085, 14, Face.RUBBER)
	b.tube(Vector3(0, -0.05, 0), Vector3(0, 0.05, 0), 0.255, 0.255, 14, Face.PAINT, Face.PAINT, true)
	b.tube(Vector3(0, 0.05, 0), Vector3(0, 0.075, 0), 0.2, 0.12, 12, Face.PAINT, Face.PAINT, true)
	b.tube(Vector3(0, -0.1, 0), Vector3(0, 0.11, 0), 0.06, 0.06, 8, Face.STEEL, Face.STEEL, true)
	for i in 6:
		var a: = TAU * float(i) / 6.0
		b.box(Vector3(cos(a) * 0.11, 0.085, sin(a) * 0.11), Vector3(0.014, 0.012, 0.014), Face.STEEL)
	b.end()

	b.begin(Shape.TRACK)
	for i in 3:
		var x: = (float(i) - 1.0) * 0.17
		var bend: = (float(i) - 1.0) * 0.22
		var mark: = b.v.size()
		b.box(Vector3(0, 0, 0), Vector3(0.075, 0.022, 0.27), Face.TRACK)
		b.box(Vector3(0, -0.035, 0.12), Vector3(0.055, 0.014, 0.1), Face.RUBBER)
		b.box(Vector3(0, -0.035, -0.12), Vector3(0.055, 0.014, 0.1), Face.RUBBER)
		b.wedge(Vector3(0, 0.022, 0), Vector3(0.03, 0.07, 0.03), Face.TRACK)
		b.tube(Vector3(0.082, 0, -0.28), Vector3(0.082, 0, 0.28), 0.014, 0.014, 5, Face.STEEL, Face.STEEL, true)
		b.move(mark, Transform3D(Basis(Vector3.BACK, bend), Vector3(x, absf(float(i) - 1.0) * 0.02, 0.0)))
	b.end()

	b.begin(Shape.HATCH)
	b.tube(Vector3(0, -0.02, 0), Vector3(0, 0.02, 0), 0.3, 0.29, 14, Face.PAINT, Face.PAINT, true)
	b.tube(Vector3(0, 0.02, 0), Vector3(0, 0.04, 0), 0.2, 0.17, 12, Face.PAINT, Face.PAINT, true)
	b.ring(-0.03, 0.24, 0.3, 0.012, 14, Face.STEEL)
	b.box(Vector3(-0.06, 0.06, 0), Vector3(0.01, 0.02, 0.01), Face.STEEL)
	b.box(Vector3(0.06, 0.06, 0), Vector3(0.01, 0.02, 0.01), Face.STEEL)
	b.box(Vector3(0, 0.085, 0), Vector3(0.075, 0.008, 0.01), Face.STEEL)
	b.box(Vector3(0.31, 0.0, 0.07), Vector3(0.035, 0.02, 0.02), Face.STEEL)
	b.box(Vector3(0.31, 0.0, -0.07), Vector3(0.035, 0.02, 0.02), Face.STEEL)
	b.end()

	b.begin(Shape.PIPE)
	var pts: = [Vector3(-0.55, 0.0, 0.04), Vector3(-0.15, 0.0, -0.03), Vector3(0.22, 0.0, 0.07), 
		Vector3(0.55, 0.0, -0.1)]
	for i in 3:
		b.tube(pts[i], pts[i + 1], 0.045, 0.045, 7, Face.PAINT if i != 1 else Face.RUST, Face.STEEL, true)
	b.box(Vector3(-0.15, 0.0, -0.03), Vector3(0.03, 0.055, 0.055), Face.STEEL)
	b.end()



	b.begin(Shape.FENDER)
	b.panel(rng, 1.0, 0.46, 9, 5, Face.PAINT, Face.STEEL, func(x: float, z: float) -> float:
		return 0.15 * (1.0 - (z / 0.23) * (z / 0.23)) + 0.05 * sin(x * 4.0 + 1.0) + 0.12 * maxf(x - 0.2, 0.0) * z * 4.0)
	b.box(Vector3(-0.25, 0.17, 0.0), Vector3(0.012, 0.03, 0.2), Face.STEEL)
	b.end()

	b.begin(Shape.SCRAP)
	b.slab(PackedVector2Array([Vector2(-0.1, -0.05), Vector2(0.05, -0.07), Vector2(0.11, 0.0), 
		Vector2(0.02, 0.06), Vector2(-0.08, 0.04)]), -0.006, 0.006, Face.STEEL, Face.PAINT, Face.STEEL)
	b.warp( func(p: Vector3) -> Vector3:
		return Vector3(p.x, p.y + 1.6 * p.x * p.x + 0.8 * p.z * p.x, p.z))
	b.end()
	_kits.append(b.commit())


	b = Kit.new()

	b.begin(Shape.CHUNK)
	b.rock(rng, Vector3(0.56, 0.32, 0.44), 0.42, 20, Face.BREAK, Face.MASON, 0.55)
	b.end()

	b.begin(Shape.BRICK)
	b.lump(rng, Vector3(0.24, 0.075, 0.115), 0.14, Face.BREAK, Face.MASON)
	b.end()

	b.begin(Shape.RUBBLE)
	b.rock(rng, Vector3(0.15, 0.1, 0.13), 0.32, 8, Face.BREAK, Face.BREAK, 2.0)
	b.end()

	b.begin(Shape.SLAB)
	var sp: = b.torn(rng, 8, 0.42, 0.3, 0.22)
	b.slab(sp, -0.055, 0.055, Face.MASON, Face.CONCRETE, Face.BREAK)
	b.bars_out(rng, sp, 3, 0.0, 0.22, 0.5, Face.RUST)
	b.end()
	_kits.append(b.commit())


	b = Kit.new()

	b.begin(Shape.BEAM)
	b.box(Vector3.ZERO, Vector3(0.74, 0.065, 0.075), Face.WOOD)
	b.split_end(rng, Vector3(0.74, 0, 0), 1.0, 0.065, 0.075, 0.28)
	b.split_end(rng, Vector3(-0.74, 0, 0), -1.0, 0.065, 0.075, 0.2)
	b.end()

	b.begin(Shape.PLANK)
	b.box(Vector3.ZERO, Vector3(0.5, 0.016, 0.075), Face.WOOD)
	b.split_end(rng, Vector3(0.5, 0, 0), 1.0, 0.016, 0.075, 0.16)
	b.split_end(rng, Vector3(-0.5, 0, 0), -1.0, 0.016, 0.075, 0.1)
	b.end()

	b.begin(Shape.SPLINTER)
	b.spike(Vector3(-0.17, 0, 0), Vector3(0.18, 0.01, 0.0), 0.022, 0.016, Face.SPLIT)
	b.end()

	b.begin(Shape.SHEET)
	b.sheet(rng, 1.0, 0.7, 20, 4, Face.SHEET)
	b.end()
	_kits.append(b.commit())
	_rest_h = b.rest_h
	_rest_top = b.rest_top
	return _kits



class Kit:
	static var rest_h: = PackedFloat32Array()
	static var rest_top: = PackedFloat32Array()
	var shape: = 0
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var uv: = PackedVector2Array()
	var uv2: = PackedVector2Array()
	var idx: = PackedInt32Array()


	var smooth: = PackedByteArray()
	var _v0: = 0
	var _i0: = 0

	func _init() -> void :
		if rest_h.size() != 16:
			rest_h.resize(16)
			rest_h.fill(0.0)
			rest_top.resize(16)
			rest_top.fill(0.0)

	func begin(s: int) -> void :
		shape = s
		_v0 = v.size()
		_i0 = idx.size()



	func end() -> void :
		var i: = _i0
		while i < idx.size():
			var a: = idx[i]
			var b: = idx[i + 1]
			var c: = idx[i + 2]
			if not smooth[a]:

				var nn: = (v[c] - v[a]).cross(v[b] - v[a])
				if nn.length_squared() > 1e-12:
					nn = nn.normalized()
					n[a] = nn
					n[b] = nn
					n[c] = nn
			i += 3
		var lo: = 0.0
		var hi: = 0.0
		for j in range(_v0, v.size()):
			lo = minf(lo, v[j].y)
			hi = maxf(hi, v[j].y)
			var p: = v[j]
			var nn2: = n[j]
			var ax: = absf(nn2.x)
			var ay: = absf(nn2.y)
			var az: = absf(nn2.z)
			if ay >= ax and ay >= az:
				uv[j] = Vector2(p.x, p.z) + Vector2(3.1, 1.7) * float(shape)
			elif ax >= az:
				uv[j] = Vector2(p.z, p.y) + Vector2(1.3, 2.9) * float(shape)
			else:
				uv[j] = Vector2(p.x, p.y) + Vector2(2.3, 0.7) * float(shape)
		rest_h[shape] = - lo
		rest_top[shape] = hi

	func _put(p: Vector3, nn: Vector3, kind: int, sm: = false) -> void :
		v.append(p)
		n.append(nn)
		uv.append(Vector2.ZERO)
		uv2.append(Vector2(float(kind), float(shape)))
		smooth.append(1 if sm else 0)



	func tri(a: Vector3, b: Vector3, c: Vector3, nn: Vector3, kind: int) -> void :
		var base: = v.size()
		_put(a, nn, kind)
		_put(b, nn, kind)
		_put(c, nn, kind)
		if (b - a).cross(c - a).dot(nn) > 0.0:
			idx.append_array([base, base + 2, base + 1])
		else:
			idx.append_array([base, base + 1, base + 2])



	func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, nn: Vector3, kind: int) -> void :
		var base: = v.size()
		_put(a, nn, kind)
		_put(b, nn, kind)
		_put(c, nn, kind)
		_put(d, nn, kind)
		if (b - a).cross(c - a).dot(nn) > 0.0:
			idx.append_array([base, base + 2, base + 1, base, base + 3, base + 2])
		else:
			idx.append_array([base, base + 1, base + 2, base, base + 2, base + 3])


	func move(from: int, xf: Transform3D) -> void :
		for j in range(from, v.size()):
			v[j] = xf * v[j]
			n[j] = xf.basis * n[j]


	func warp(f: Callable) -> void :
		for j in range(_v0, v.size()):
			v[j] = f.call(v[j])



	func torn(rng: RandomNumberGenerator, count: int, rx: float, rz: float, jag: float) -> PackedVector2Array:
		var out: = PackedVector2Array()
		var a0: = rng.randf() * TAU
		for i in count:
			var a: = a0 + TAU * (float(i) + rng.randf_range(-0.3, 0.3)) / float(count)
			var rr: = rng.randf_range(1.0 - jag, 1.0 + jag * 0.4)
			if i % 3 == 1:
				rr *= 0.78
			out.append(Vector2(cos(a) * rx, sin(a) * rz) * rr)
		return out



	func slab(poly: PackedVector2Array, y0: float, y1: float, top: int, bot: int, edge: int) -> void :
		var c: = Vector2.ZERO
		for p in poly:
			c += p
		c /= float(poly.size())
		var m: = poly.size()
		for i in m:
			var a: = poly[i]
			var b: = poly[(i + 1) % m]
			tri(Vector3(c.x, y1, c.y), Vector3(a.x, y1, a.y), Vector3(b.x, y1, b.y), Vector3.UP, top)
			tri(Vector3(c.x, y0, c.y), Vector3(b.x, y0, b.y), Vector3(a.x, y0, a.y), Vector3.DOWN, bot)
			var e: = b - a
			var nn: = Vector3(e.y, 0.0, - e.x).normalized()
			if Vector2(nn.x, nn.z).dot((a + b) * 0.5 - c) < 0.0:
				nn = - nn
			quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), 
				nn, edge)


	func box(c: Vector3, h: Vector3, kind: int) -> void :
		obox(c, Vector3(h.x, 0, 0), Vector3(0, h.y, 0), Vector3(0, 0, h.z), kind, kind)



	func obox(c: Vector3, ax: Vector3, ay: Vector3, az: Vector3, kind: int, end_kind: int) -> void :
		for s: float in [1.0, -1.0]:
			var nn: Vector3 = ay.normalized() * s
			var fc: Vector3 = c + ay * s
			quad(fc - ax - az, fc + ax - az, fc + ax + az, fc - ax + az, nn, kind)
			nn = az.normalized() * s
			fc = c + az * s
			quad(fc - ax - ay, fc + ax - ay, fc + ax + ay, fc - ax + ay, nn, kind)
			nn = ax.normalized() * s
			fc = c + ax * s
			quad(fc - ay - az, fc + ay - az, fc + ay + az, fc - ay + az, nn, end_kind)



	func wedge(c: Vector3, h: Vector3, kind: int) -> void :
		var top: = c + Vector3(0, h.y, 0)
		var p: = [c + Vector3( - h.x, 0, - h.z), c + Vector3(h.x, 0, - h.z), c + Vector3(h.x, 0, h.z), 
			c + Vector3( - h.x, 0, h.z)]
		for i in 4:
			var a: Vector3 = p[i]
			var b: Vector3 = p[(i + 1) % 4]
			var nn: = (b - a).cross(top - a).normalized()
			if nn.dot((a + b) * 0.5 - c) < 0.0:
				nn = - nn
			tri(a, b, top, nn, kind)



	func spike(a: Vector3, b: Vector3, w: float, t: float, kind: int) -> void :
		var ax: = (b - a).normalized()
		var side: = ax.cross(Vector3.UP)
		if side.length_squared() < 1e-06:
			side = ax.cross(Vector3.RIGHT)
		side = side.normalized()
		var up: = side.cross(ax).normalized()
		var p: = [a - side * w - up * t, a + side * w - up * t, a + side * w + up * t, a - side * w + up * t]
		var mid: = (a + b) * 0.5
		for i in 4:
			var p0: Vector3 = p[i]
			var p1: Vector3 = p[(i + 1) % 4]
			var nn: = (p1 - p0).cross(b - p0).normalized()
			if nn.dot((p0 + p1) * 0.5 - mid) < 0.0:
				nn = - nn
			tri(p0, p1, b, nn, kind)
		quad(p[0], p[1], p[2], p[3], - ax, kind)



	func split_end(rng: RandomNumberGenerator, c: Vector3, dir: float, hy: float, hz: float, reach: float) -> void :
		for i in 3:
			var z: = (float(i) - 1.0) * hz * 0.62
			var len: = reach * rng.randf_range(0.35, 1.0)
			spike(c + Vector3(-0.01 * dir, rng.randf_range(-0.3, 0.3) * hy, z), 
				c + Vector3(len * dir, rng.randf_range(-0.8, 0.8) * hy, z + rng.randf_range(-0.4, 0.4) * hz), 
				hz * 0.33, hy * 0.9, Face.SPLIT)



	func lump(rng: RandomNumberGenerator, size: Vector3, jag: float, kind: int, top_kind: int) -> void :
		var h: = size * 0.5
		var c: Array[Vector3] = []
		for i in 8:
			var s: = Vector3(-1.0 if i & 1 == 0 else 1.0, -1.0 if i & 2 == 0 else 1.0, 
				-1.0 if i & 4 == 0 else 1.0)
			c.append(s * h + Vector3(rng.randf_range( - jag, jag) * h.x, rng.randf_range( - jag, jag) * h.y, 
				rng.randf_range( - jag, jag) * h.z))
		var faces: = [[0, 1, 5, 4, Vector3.DOWN], [2, 3, 7, 6, Vector3.UP], [0, 1, 3, 2, Vector3.FORWARD], 
			[4, 5, 7, 6, Vector3.BACK], [0, 2, 6, 4, Vector3.LEFT], [1, 3, 7, 5, Vector3.RIGHT]]
		for f in faces:
			var want: Vector3 = f[4]
			var kd: = top_kind if want == Vector3.UP else kind
			for t in [[c[f[0]], c[f[1]], c[f[2]]], [c[f[0]], c[f[2]], c[f[3]]]]:
				var nn: Vector3 = ((t[1] as Vector3) - (t[0] as Vector3)).cross((t[2] as Vector3) - (t[0] as Vector3)).normalized()
				if nn.dot(want) < 0.0:
					nn = - nn
				tri(t[0], t[1], t[2], nn, kd)





	func rock(rng: RandomNumberGenerator, size: Vector3, jag: float, faces: int, kind: int, top_kind: int, 
			face_up: float) -> void :
		var pts: Array[Vector3] = []
		var tris: Array = []
		if faces == 8:
			pts = [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.DOWN, Vector3.BACK, Vector3.FORWARD]
			tris = [[0, 2, 4], [2, 1, 4], [1, 3, 4], [3, 0, 4], [2, 0, 5], [1, 2, 5], [3, 1, 5], [0, 3, 5]]
		else:
			var g: = (1.0 + sqrt(5.0)) * 0.5
			for a: float in [-1.0, 1.0]:
				for b2: float in [ - g, g]:
					pts.append(Vector3(0.0, a, b2).normalized())
					pts.append(Vector3(a, b2, 0.0).normalized())
					pts.append(Vector3(b2, 0.0, a).normalized())
			var side: = 0.0
			for i in pts.size():
				for j in range(i + 1, pts.size()):
					var d: = pts[i].distance_to(pts[j])
					side = d if side == 0.0 else minf(side, d)
			for i in pts.size():
				for j in range(i + 1, pts.size()):
					for k in range(j + 1, pts.size()):
						if absf(pts[i].distance_to(pts[j]) - side) < 0.01\
						and absf(pts[j].distance_to(pts[k]) - side) < 0.01\
						and absf(pts[i].distance_to(pts[k]) - side) < 0.01:
							tris.append([i, j, k])
		var h: = size * 0.5
		var c: Array[Vector3] = []
		for p in pts:

			var q: = Vector3(p.x * h.x, p.y * h.y, p.z * h.z) * rng.randf_range(1.0 - jag, 1.0 + jag * 0.4)
			if face_up < 1.0 and p.y > 0.3:
				q.y = h.y * 0.8
			c.append(q)
		for t: Array in tris:
			var a3: Vector3 = c[t[0]]
			var b3: Vector3 = c[t[1]]
			var c3: Vector3 = c[t[2]]
			var nn: = (b3 - a3).cross(c3 - a3).normalized()
			if nn.dot((a3 + b3 + c3) / 3.0) < 0.0:
				nn = - nn
			tri(a3, b3, c3, nn, top_kind if nn.y > face_up else kind)




	func tube(a: Vector3, b: Vector3, ra: float, rb: float, sides: int, kind: int, cap_kind: int, 
			caps: bool) -> void :
		var ax: = (b - a).normalized()
		var e1: = ax.cross(Vector3.RIGHT if absf(ax.x) < 0.9 else Vector3.UP).normalized()
		var e2: = ax.cross(e1).normalized()
		var base: = v.size()
		var slope: = (ra - rb) / maxf((b - a).length(), 0.0001)
		for i in sides + 1:
			var ang: = TAU * float(i) / float(sides)
			var r: = e1 * cos(ang) + e2 * sin(ang)
			var nn: = (r + ax * slope).normalized()
			_put(a + r * ra, nn, kind, true)
			_put(b + r * rb, nn, kind, true)
		for i in sides:
			var p: = base + i * 2

			_face(p, p + 1, p + 3, v[p] - a)
			_face(p, p + 3, p + 2, v[p] - a)
		if caps:
			for s: float in [-1.0, 1.0]:
				var cc: = a if s < 0.0 else b
				var rr: = ra if s < 0.0 else rb
				for i in sides:
					var a0: = TAU * float(i) / float(sides)
					var a1: = TAU * float(i + 1) / float(sides)
					tri(cc, cc + (e1 * cos(a0) + e2 * sin(a0)) * rr, cc + (e1 * cos(a1) + e2 * sin(a1)) * rr, 
						ax * s, cap_kind)


	func _face(a: int, b: int, c: int, out: Vector3) -> void :
		if (v[b] - v[a]).cross(v[c] - v[a]).dot(out) > 0.0:
			idx.append_array([a, c, b])
		else:
			idx.append_array([a, b, c])



	func ring(y: float, r0: float, r1: float, h: float, sides: int, kind: int) -> void :
		for i in sides:
			var a0: = TAU * float(i) / float(sides)
			var a1: = TAU * float(i + 1) / float(sides)
			var d0: = Vector3(cos(a0), 0, sin(a0))
			var d1: = Vector3(cos(a1), 0, sin(a1))
			var up: = Vector3(0, h, 0)
			var c: = Vector3(0, y, 0)
			var mid: = (d0 + d1).normalized()
			quad(c + d0 * r1 - up, c + d1 * r1 - up, c + d1 * r1 + up, c + d0 * r1 + up, mid, kind)
			quad(c + d0 * r0 - up, c + d1 * r0 - up, c + d1 * r0 + up, c + d0 * r0 + up, - mid, kind)
			quad(c + d0 * r0 + up, c + d1 * r0 + up, c + d1 * r1 + up, c + d0 * r1 + up, Vector3.UP, kind)
			quad(c + d0 * r0 - up, c + d1 * r0 - up, c + d1 * r1 - up, c + d0 * r1 - up, Vector3.DOWN, kind)



	func bars_out(rng: RandomNumberGenerator, poly: PackedVector2Array, count: int, y: float, 
			lo: float, hi: float, kind: int) -> void :
		var m: = poly.size()
		for _i in count:
			var e: = rng.randi() % m
			var at: = poly[e].lerp(poly[(e + 1) % m], rng.randf_range(0.25, 0.75))
			var out2: = at.normalized()
			var len: = rng.randf_range(lo, hi)
			var p0: = Vector3(at.x, y, at.y) - Vector3(out2.x, 0.0, out2.y) * 0.06
			var p1: = p0 + Vector3(out2.x, 0.0, out2.y) * len * 0.55 + Vector3(0, rng.randf_range(-0.03, 0.05), 0)
			var p2: = p1 + Vector3(out2.x + rng.randf_range(-0.4, 0.4), 0.0, out2.y + rng.randf_range(-0.4, 0.4)).normalized()\
			* len * 0.45 + Vector3(0, - rng.randf_range(0.02, 0.05), 0)
			tube(p0, p1, 0.011, 0.011, 4, kind, kind, false)
			tube(p1, p2, 0.011, 0.011, 4, kind, kind, true)




	func panel(rng: RandomNumberGenerator, lx: float, lz: float, nx: int, nz: int, top: int, bot: int, 
			f: Callable) -> void :
		var g: Array[Vector3] = []
		for iz in nz + 1:
			for ix in nx + 1:
				var x: = (float(ix) / float(nx) - 0.5) * lx
				var z: = (float(iz) / float(nz) - 0.5) * lz
				var y: float = f.call(x, z)
				if ix == 0 or ix == nx:
					x += rng.randf_range(-0.07, 0.07)
				g.append(Vector3(x, y, z))
		for iz in nz:
			for ix in nx:
				var a: = g[iz * (nx + 1) + ix]
				var b: = g[iz * (nx + 1) + ix + 1]
				var c: = g[(iz + 1) * (nx + 1) + ix + 1]
				var d: = g[(iz + 1) * (nx + 1) + ix]
				var nn: = (c - a).cross(b - a).normalized()
				if nn.y < 0.0:
					nn = - nn
				quad(a, b, c, d, nn, top)
				quad(a - nn * 0.012, b - nn * 0.012, c - nn * 0.012, d - nn * 0.012, - nn, bot)



	func sheet(rng: RandomNumberGenerator, lx: float, lz: float, nx: int, nz: int, kind: int) -> void :
		var ph: = rng.randf() * TAU
		var g: Array[Vector3] = []
		for iz in nz + 1:
			for ix in nx + 1:
				var x: = (float(ix) / float(nx) - 0.5) * lx
				var z: = (float(iz) / float(nz) - 0.5) * lz

				var y: = 0.014 * sin(float(ix) * PI) + 0.09 * sin(z * 3.1 + ph) * (x / lx + 0.3)\
				+ 0.35 * maxf(x - 0.25, 0.0) * maxf(z, 0.0)
				if ix == 0 or ix == nx:
					x += rng.randf_range(-0.03, 0.03)
				if iz == 0 or iz == nz:
					z += rng.randf_range(-0.04, 0.04)
				g.append(Vector3(x, y, z))
		for iz in nz:
			for ix in nx:
				var a: = g[iz * (nx + 1) + ix]
				var b: = g[iz * (nx + 1) + ix + 1]
				var c: = g[(iz + 1) * (nx + 1) + ix + 1]
				var d: = g[(iz + 1) * (nx + 1) + ix]
				var nn: = (c - a).cross(b - a).normalized()
				if nn.y < 0.0:
					nn = - nn
				quad(a, b, c, d, nn, kind)
				quad(a - nn * 0.004, b - nn * 0.004, c - nn * 0.004, d - nn * 0.004, - nn, kind)

	func commit() -> ArrayMesh:
		var arr: = []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = n
		arr[Mesh.ARRAY_TEX_UV] = uv
		arr[Mesh.ARRAY_TEX_UV2] = uv2
		arr[Mesh.ARRAY_INDEX] = idx
		var m: = ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		return m
