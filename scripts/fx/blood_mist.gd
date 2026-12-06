class_name BloodMist
extends MultiMeshInstance3D


































static var enabled: = not UserArgs.args.has("--nobloodmist")

static var old: = UserArgs.args.has("--oldbloodmist")
static var log_on: = UserArgs.args.has("--mistlog")


static var taken: = 0
static var sprays: = 0
static var specks: = 0
static var unseen: = 0

static var by_kind: = PackedInt32Array([0, 0, 0])


static var process_us: = 0
static var process_n: = 0
static var live_max: = 0

const SHADER: = "res://shaders/blood_mist.gdshader"
const OLD_PATH: = "res://scripts/fx/blood_mist_old.gd"
const SELF_PATH: = "res://scripts/fx/blood_mist.gd"





const POOL: = 800
const DROP_SLOTS: = 300

const GROW_MAX: = 8.0
const DRAG_MAX: = 16.0
const FALL_LO: = -2.0
const FALL_HI: = 10.0
const LIFE_MAX: = 2.0
const SIZE_MAX: = 1.0

const MIST: = 0
const DUST: = 1
const DROP: = 2



const PUNCH_SIZE: = Vector2(0.16, 0.24)
const PUNCH_GROW: = 3.0
const PUNCH_LIFE: = Vector2(0.14, 0.24)
const PUNCH_ALPHA: = 0.85


const MIST_N: = Vector2i(7, 11)
const MIST_SIZE: = Vector2(0.16, 0.3)
const MIST_GROW: = Vector2(3.8, 5.6)
const MIST_LIFE: = Vector2(0.8, 1.5)
const MIST_ALPHA: = Vector2(0.3, 0.52)
const MIST_SPEED: = Vector2(1.2, 3.6)
const MIST_DRAG: = Vector2(3.0, 5.0)
const MIST_FALL: = 0.45


const HAZE_SIZE: = Vector2(0.35, 0.5)
const HAZE_GROW: = Vector2(2.6, 3.4)
const HAZE_LIFE: = Vector2(1.2, 1.9)
const HAZE_ALPHA: = Vector2(0.2, 0.3)
const HAZE_SPEED: = Vector2(0.6, 1.4)


const DROPS: = Vector2i(12, 26)
const DROP_SIZE: = Vector2(0.028, 0.06)
const DROP_LIFE: = Vector2(0.35, 0.75)
const DROP_SPEED: = Vector2(2.5, 7.0)
const DROP_CONE: = 0.55
const DROP_ALPHA: = Vector2(0.75, 1.0)
const DROP_DRAG: = 0.6
const GRAVITY: = 9.8


const DUST_N: = Vector2i(3, 5)
const DUST_SIZE: = Vector2(0.16, 0.28)
const DUST_GROW: = Vector2(3.4, 5.0)
const DUST_LIFE: = Vector2(1.1, 1.9)
const DUST_ALPHA: = Vector2(0.34, 0.55)
const DUST_SPEED: = Vector2(0.8, 2.0)
const DUST_DRAG: = Vector2(4.0, 5.5)
const DUST_FALL: = -0.8
const DUST_BACK: = 0.6


const DUST_LIT_K: = 0.62
const DUST_SHADE_K: = 0.8

const BACK: = 0.25


const SCALE: = Vector2(0.8, 1.3)
const FAINT: = 0.12


const HALF_DEPTH: = 0.17




const REACH: = 1.5

var _mm: MultiMesh
var _mat: ShaderMaterial

var _cur_d: = 0
var _cur_p: = DROP_SLOTS
var _now: = 0.0
var _live_until: = -1.0

var _dies: = PackedFloat32Array()
var _rng: = RandomNumberGenerator.new()
var _style: = -1
var _sun_dir: = Vector3.INF
var _wind: = Vector3.INF


var _box_a: = AABB()
var _box_b: = AABB()
var _has_a: = false
var _has_b: = false
var _window_end: = 0.0

var _warm: = false



var _burst = null
const BURST_PATH: = "res://scripts/fx/blood_burst_fx.gd"

static var bursts: = 0

var _burst_made: = false

var _dust = null

static var last_dust_at: = Vector3.INF
static var last_dust_bore: = Vector3.ZERO

static var last_burst_a: = 1.0



const OLD_SHARE: = 0.2



static var dust_hits: = _dust_share(0.3)



static func _dust_share(fallback: float) -> float:
	for a: String in UserArgs.args:
		if a.begins_with("--dusthits="):
			return clampf(float(a.substr(11)), 0.0, 1.0)
	return fallback








const DUST_PUFF: = Vector2(0.3, 0.6)

const DUST_TINT: = Color(0.32, 0.3, 0.27)


const DUST_OPACITY: = 3.2


const DUST_OUT: = 0.08

const DUST_HIT_BLOOD: = 0.5
const DUST_PATH: = "res://scripts/fx/rifle_blast_fx.gd"


const RED_LO: = Color(1.05, 0.36, 0.36)
const RED_HI: = Color(1.45, 0.6, 0.58)

static var dust_puffs: = 0
static var alpha_red_top: = 0.0
static var alpha_dust_top: = 0.0


const SHADE_TINT: = Color(0.5, 0.52, 0.6)
var _sun_ray: = PhysicsRayQueryParameters3D.new()

static var shaded: = 0




static func of(g: Node) -> MultiMeshInstance3D:
	if g == null or not is_instance_valid(g) or not g.is_inside_tree():
		return null
	var m: = g.get_node_or_null(^"BloodMist") as MultiMeshInstance3D
	if m == null:
		m = (load(OLD_PATH if old else SELF_PATH) as Script).new() as MultiMeshInstance3D
		m.name = "BloodMist"
		g.add_child(m)
	return m




static func drop(g: Node) -> void :
	if g == null or not is_instance_valid(g):
		return
	var m: = g.get_node_or_null(^"BloodMist")
	if m != null:
		g.remove_child(m)
		m.free()




static func spray(g: Node, at: Vector3, dir: Vector3, dmg: float, s: Node3D = null) -> void :
	if not enabled or not Blood.enabled:
		return
	taken += 1
	if not old:

		if (g is Game and not (g as Game)._combat_fx_visible(at)) or not BlackFog.fx_ok(at):
			unseen += 1
			return
	var m = of(g)
	if m != null:
		m._spray(at, dir, dmg, s)


func _init() -> void :


	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


func _ready() -> void :
	_rng.randomize()
	top_level = true
	global_transform = Transform3D.IDENTITY
	var shader: Shader = load(SHADER) if ResourceLoader.exists(SHADER) else null
	if shader == null:
		push_warning("BloodMist: no shader at %s -- a hit throws no mist." % SHADER)
		set_process(false)
		return
	_mat = ShaderMaterial.new()
	_mat.shader = shader
	_mat.set_shader_parameter(&"grow_max", GROW_MAX)
	_mat.set_shader_parameter(&"drag_max", DRAG_MAX)
	_mat.set_shader_parameter(&"fall_lo", FALL_LO)
	_mat.set_shader_parameter(&"fall_hi", FALL_HI)
	_mat.set_shader_parameter(&"life_max", LIFE_MAX)
	_mat.set_shader_parameter(&"size_max", SIZE_MAX)
	_share_noise()
	var quad: = QuadMesh.new()
	quad.size = Vector2.ONE
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.use_custom_data = true
	_mm.mesh = quad
	_mm.instance_count = POOL

	var buf: = PackedFloat32Array()
	buf.resize(POOL * 20)
	for i in POOL:
		var o: = i * 20
		buf[o] = 1.0
		buf[o + 5] = 1.0
		buf[o + 10] = 1.0
	_mm.buffer = buf
	multimesh = _mm
	material_override = _mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_dies.resize(POOL)
	_dies.fill(-1.0)
	_fit()
	visible = false
	set_process(false)
	_make_burst()








func _make_burst() -> void :
	if UserArgs.args.has("--nobloodburst") or not ResourceLoader.exists(BURST_PATH):
		return
	var sc: = load(BURST_PATH) as Script
	if sc == null:
		return
	_burst_made = true
	_burst = sc.new()
	_burst.name = "BloodBurst"
	_burst.setup()
	var g: = get_parent()
	var cfg = g.get("cfg") if g != null else null
	_burst.set_style(MuzzleBlastFX.style_name(int(cfg.style) if cfg != null else 0))
	var host = g.get("_fx") if g != null else null
	if not (host is Node3D) or not is_instance_valid(host):
		host = g

	(host as Node).add_child.call_deferred(_burst)
	_make_dust(host, int(cfg.style) if cfg != null else 0)




func _make_dust(host: Node, st: int) -> void :
	if UserArgs.args.has("--oldhitdust") or not ResourceLoader.exists(DUST_PATH):
		return

	if _dust != null and is_instance_valid(_dust):
		return
	var sc: = load(DUST_PATH) as Script
	if sc == null:
		return
	_dust = sc.new()
	_dust.name = "BloodDust"
	_dust.shader_path = "res://shaders/blood_burst.gdshader"
	_dust.pool = 96
	_dust.opacity = DUST_OPACITY
	_dust.setup()
	_dust.set_style(MuzzleBlastFX.style_name(st))
	(host as Node).add_child.call_deferred(_dust)


func _exit_tree() -> void :
	if log_on and process_n > 0:
		print("[mist] %d sprays (%d unseen), %d specks; %.2f us a frame over the %d frames it ran, at most %d alive at a hit" % [
			sprays, unseen, specks, float(process_us) / float(process_n), process_n, live_max])


func _notification(what: int) -> void :

	if what == NOTIFICATION_PREDELETE:
		if _burst != null and is_instance_valid(_burst):
			_burst.queue_free()
		if _dust != null and is_instance_valid(_dust):
			_dust.queue_free()




func _share_noise() -> void :
	var billow: Texture2D = null
	var detail: Texture2D = null
	var g: = get_parent()
	var bs = g.get("_barrel_smoke") if g != null else null
	if bs is BarrelSmoke and is_instance_valid(bs) and (bs as BarrelSmoke).material_override is ShaderMaterial:
		var sm: = (bs as BarrelSmoke).material_override as ShaderMaterial
		billow = sm.get_shader_parameter(&"billow_tex") as Texture2D
		detail = sm.get_shader_parameter(&"detail_tex") as Texture2D
	if billow == null:
		billow = BarrelSmoke._noise(FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 0.03, 3, 2832)
	if detail == null:
		detail = BarrelSmoke._noise(FastNoiseLite.TYPE_PERLIN, 0.085, 4, 3559)
	_mat.set_shader_parameter(&"billow_tex", billow)
	_mat.set_shader_parameter(&"detail_tex", detail)



func _look_up() -> void :
	var g: = get_parent()
	if g == null:
		return
	if _burst_made and not is_instance_valid(_burst):
		_burst = null
		_make_burst()
	var cfg = g.get("cfg")
	if cfg != null:
		var st: = int(cfg.style)

		if _burst != null and (st != _style or _burst.style == ""):
			_burst.set_style(MuzzleBlastFX.style_name(st))
		if _dust != null and is_instance_valid(_dust) and (st != _style or _dust.style == ""):
			_dust.set_style(MuzzleBlastFX.style_name(st))
		if st != _style:
			_style = st
			var look: Array = DiggerSoil.dust_look(st)
			_mat.set_shader_parameter(&"dust_lit", (look[0] as Vector3) * DUST_LIT_K)
			_mat.set_shader_parameter(&"dust_shade", (look[1] as Vector3) * DUST_SHADE_K)
	var sun = g.get("_sun")
	if sun is Node3D and is_instance_valid(sun):
		var sd: = (sun as Node3D).global_transform.basis.z
		if sd != _sun_dir and sd.length_squared() > 1e-06:
			_sun_dir = sd
			_mat.set_shader_parameter(&"sun_dir", sd.normalized())
	var w2: = Weather.dir() * Weather.strength
	var w: = Vector3(w2.x, 0.0, w2.y) * 0.5
	if w != _wind:
		_wind = w
		_mat.set_shader_parameter(&"wind", w)


func _spray(at: Vector3, dir: Vector3, dmg: float, s: Node3D = null) -> void :
	if _mat == null:
		return
	_look_up()
	var d: = dir.normalized() if dir.length_squared() > 1e-08 else Vector3.FORWARD




	var entry: = at
	var exit: = at + d * HALF_DEPTH * 2.0
	if s != null and is_instance_valid(s) and not bool(s.get("downed")) and not bool(s.get("dead")):
		var fl: = Vector3(d.x, 0.0, d.z)
		if fl.length_squared() > 0.0001:
			fl = fl.normalized()
			var mid: = Vector3(s.global_position.x, at.y, s.global_position.z)
			entry = mid - fl * HALF_DEPTH
			exit = mid + fl * HALF_DEPTH
	var k: = _rng.randf_range(SCALE.x, SCALE.y) * clampf(0.8 + dmg * 0.006, 0.8, 1.25)
	if _rng.randf() < FAINT:
		k *= 0.55

	var shade: = sqrt(_rng.randf())
	_warm = false
	alpha_red_top = 0.0
	alpha_dust_top = 0.0






	var red_k: = 1.0
	var dust_k: = 1.0
	var dusty: = false
	var how: = ""
	if _burst != null and is_instance_valid(_burst) and _burst.enabled:
		dusty = _rng.randf() < dust_hits
		var mid: = (entry + exit) * 0.5


		var tint: = Color(lerpf(RED_LO.r, RED_HI.r, shade), lerpf(RED_LO.g, RED_HI.g, shade), 
			lerpf(RED_LO.b, RED_HI.b, shade))


		var in_shade: = _in_shade(mid)
		if in_shade:
			tint = Color(tint.r * SHADE_TINT.r, tint.g * SHADE_TINT.g, tint.b * SHADE_TINT.b)

		if dusty:
			tint.a = DUST_HIT_BLOOD
		if _burst.fire(mid, d, k, tint):
			bursts += 1
			last_burst_a = tint.a
			red_k = OLD_SHARE

			dust_k = 0.0
			how = ", under the baked burst (take %d turned %.2f%s%s)" % [int(_burst.last_take), 
				float(_burst.last_turn), ", in the shade" if in_shade else "", 
				", at half" if dusty else ""]
		if dusty:
			dust_puffs += 1
			how += ", a dust hit"



			if _dust != null and is_instance_valid(_dust) and _dust.enabled:
				var bore: = - d
				var b: = _rng.randf_range(0.85, 1.05)
				var dt: = Color(DUST_TINT.r * b, DUST_TINT.g * b, DUST_TINT.b * b)
				if in_shade:
					dt = Color(dt.r * SHADE_TINT.r, dt.g * SHADE_TINT.g, dt.b * SHADE_TINT.b)
				var dk: = _rng.randf_range(DUST_PUFF.x, DUST_PUFF.y)
				var from: = entry + bore.normalized() * DUST_OUT
				if _dust.fire(from, bore, dk, dt):
					last_dust_at = from
					last_dust_bore = bore
					how += " (the rifle's puff at x%.2f)" % dk

	var np: = 2 if k > 1.1 else 1
	for i in np:
		var v: = (d + _jitter(0.5)).normalized() * _rng.randf_range(0.6, 1.6)
		_put(exit if i == 0 else entry, v, MIST, _rng.randf_range(PUNCH_SIZE.x, PUNCH_SIZE.y) * k, 
			PUNCH_GROW, _rng.randf_range(PUNCH_LIFE.x, PUNCH_LIFE.y), PUNCH_ALPHA * red_k, 9.0, 0.0, 
			clampf(shade + 0.15, 0.0, 1.0))

	var hang: = clampf(0.7 + 0.3 * k, 0.8, 1.15)

	var nh: = 2 if k > 1.15 else 1
	for i in nh:
		var v: = (d + _jitter(0.4)).normalized() * _rng.randf_range(HAZE_SPEED.x, HAZE_SPEED.y)
		_put(exit + d * 0.1, v, MIST, _rng.randf_range(HAZE_SIZE.x, HAZE_SIZE.y) * k, 
			_rng.randf_range(HAZE_GROW.x, HAZE_GROW.y), _rng.randf_range(HAZE_LIFE.x, HAZE_LIFE.y), 
			_rng.randf_range(HAZE_ALPHA.x, HAZE_ALPHA.y) * red_k, 3.0, 0.2, clampf(shade + 0.1, 0.0, 1.0))
	var nm: = _rng.randi_range(MIST_N.x, MIST_N.y)
	for i in nm:
		var back: = _rng.randf() < BACK
		var way: = - d if back else d
		var from: = entry if back else exit
		var v: = (way + _jitter(0.6)).normalized() * _rng.randf_range(MIST_SPEED.x, MIST_SPEED.y) * k
		var sz: = _rng.randf_range(MIST_SIZE.x, MIST_SIZE.y) * k
		_put(from + way * sz * 0.3, v, MIST, sz, _rng.randf_range(MIST_GROW.x, MIST_GROW.y), 
			_rng.randf_range(MIST_LIFE.x, MIST_LIFE.y) * hang, _rng.randf_range(MIST_ALPHA.x, MIST_ALPHA.y) * red_k, 
			_rng.randf_range(MIST_DRAG.x, MIST_DRAG.y), MIST_FALL, 
			clampf(shade + _rng.randf_range(-0.12, 0.12), 0.0, 1.0))

	var nd: = int(round(lerpf(float(DROPS.x), float(DROPS.y), _rng.randf()) * k))
	for i in nd:
		var back: = _rng.randf() < BACK
		var way: = - d if back else d
		var from: = entry if back else exit
		var v: = (way + _jitter(DROP_CONE)).normalized() * _rng.randf_range(DROP_SPEED.x, DROP_SPEED.y)
		_put(from + way * 0.02, v, DROP, _rng.randf_range(DROP_SIZE.x, DROP_SIZE.y) * lerpf(1.0, k, 0.5), 
			1.0, _rng.randf_range(DROP_LIFE.x, DROP_LIFE.y), _rng.randf_range(DROP_ALPHA.x, DROP_ALPHA.y) * red_k, 
			DROP_DRAG, GRAVITY, clampf(shade * 0.8 + _rng.randf_range(-0.15, 0.15), 0.0, 1.0))

	var nu: = _rng.randi_range(DUST_N.x, DUST_N.y) if dust_k > 0.0 else 0
	for i in nu:
		var back: = _rng.randf() < DUST_BACK
		var way: = - d if back else d
		var from: = entry if back else exit
		var v: = (way * 0.7 + _jitter(0.8)).normalized()\
		* _rng.randf_range(DUST_SPEED.x, DUST_SPEED.y) * lerpf(1.0, k, 0.5)
		_put(from, v, DUST, _rng.randf_range(DUST_SIZE.x, DUST_SIZE.y) * lerpf(1.0, k, 0.7), 
			_rng.randf_range(DUST_GROW.x, DUST_GROW.y), _rng.randf_range(DUST_LIFE.x, DUST_LIFE.y), 
			_rng.randf_range(DUST_ALPHA.x, DUST_ALPHA.y) * dust_k, _rng.randf_range(DUST_DRAG.x, DUST_DRAG.y), 
			DUST_FALL, _rng.randf())
	var reach: = REACH + _wind.length() * LIFE_MAX
	var box: = AABB(at - Vector3.ONE * reach, Vector3.ONE * reach * 2.0)
	_box_a = _box_a.merge(box) if _has_a else box
	_has_a = true
	_fit()
	sprays += 1
	if log_on:
		var alive: = live_count()
		live_max = maxi(live_max, alive)
		print("[mist] at %s: %d punch, %d haze, %d mist, %d drops, %d dust, scale %.2f, shade %.2f, %d alive%s%s" % [
			str(at.snapped(Vector3.ONE * 0.01)), np, nh, nm, nd, nu, k, shade, alive, 
			"" if red_k >= 1.0 else ", the red at x%.2f" % red_k, how])
	if not visible:
		_mat.set_shader_parameter(&"now", _now)
		visible = true
	if not is_processing():
		_window_end = _now + LIFE_MAX
		set_process(true)




func _in_shade(p: Vector3) -> bool:
	if _sun_dir == Vector3.INF or not is_inside_tree():
		return false
	var sd: = _sun_dir.normalized()
	if sd.y < 0.05:
		return false
	var space: = get_world_3d().direct_space_state
	if space == null:
		return false
	_sun_ray.from = p + sd * 0.45
	_sun_ray.to = p + sd * 45.0
	_sun_ray.collision_mask = Soldier.LAYER_WORLD
	if space.intersect_ray(_sun_ray).is_empty():
		return false
	shaded += 1
	return true


func _jitter(r: float) -> Vector3:
	return Vector3(_rng.randf_range( - r, r), _rng.randf_range( - r, r) * 0.7, _rng.randf_range( - r, r))






func _put(at: Vector3, vel: Vector3, kind: int, size: float, grow: float, life: float, alpha: float, 
		drag: float, fall: float, shade: float) -> void :
	var i: int
	if kind == DROP:
		i = _cur_d
		_cur_d = (_cur_d + 1) % DROP_SLOTS
	else:
		i = _cur_p
		_cur_p = DROP_SLOTS + (_cur_p + 1 - DROP_SLOTS) % (POOL - DROP_SLOTS)


	var v: = vel if vel.length_squared() > 0.0001 else Vector3(0.0, 0.01, 0.0)
	var vn: = v.normalized()
	var y: = vn.cross(Vector3.RIGHT if absf(vn.y) > 0.9 else Vector3.UP).normalized()
	var z: = vn.cross(y).normalized()
	var l: = clampf(life, 0.02, LIFE_MAX)
	_mm.set_instance_transform(i, Transform3D(Basis(v, y * (1.0 + float(kind)), z * (1.0 + _now)), at))
	_mm.set_instance_color(i, Color(clampf(alpha, 0.0, 1.0), clampf(grow / GROW_MAX, 0.0, 1.0), 
		clampf(drag / DRAG_MAX, 0.0, 1.0), clampf((fall - FALL_LO) / (FALL_HI - FALL_LO), 0.0, 1.0)))
	_mm.set_instance_custom_data(i, Color(l / LIFE_MAX, _rng.randf(), clampf(size / SIZE_MAX, 0.0, 1.0), 
		clampf(shade, 0.0, 1.0)))
	_dies[i] = _now + l
	_live_until = maxf(_live_until, _now + l)
	specks += 1
	by_kind[kind] += 1
	if kind == DUST:
		alpha_dust_top = maxf(alpha_dust_top, alpha)
	else:
		alpha_red_top = maxf(alpha_red_top, alpha)



func _fit() -> void :
	var box: AABB
	if _has_a and _has_b:
		box = _box_a.merge(_box_b)
	elif _has_a:
		box = _box_a
	elif _has_b:
		box = _box_b
	else:
		box = AABB(Vector3(0.0, -2000.0, 0.0), Vector3.ONE * 0.1)
	if _mm != null:
		_mm.custom_aabb = box
	custom_aabb = box


func _process(delta: float) -> void :
	var t0: = Time.get_ticks_usec()
	_now += delta
	_mat.set_shader_parameter(&"now", _now)
	if _now >= _window_end:
		_box_b = _box_a
		_has_b = _has_a
		_has_a = false
		_window_end = _now + LIFE_MAX
		_fit()
	if _now > _live_until and not _warm:
		visible = false
		_has_a = false
		_has_b = false
		_fit()
		set_process(false)
	process_us += Time.get_ticks_usec() - t0
	process_n += 1





func warm_speck(at: Vector3) -> void :
	if _mm == null or _now < _live_until:
		return

	if _burst != null and is_instance_valid(_burst) and _burst.is_inside_tree():
		_burst.warm_at(at)
	_warm = true
	var i: = _cur_p
	_mm.set_instance_transform(i, Transform3D(Basis(Vector3(0.0, 0.01, 0.0), Vector3.RIGHT, 
		Vector3.BACK * (1.0 + _now)), at))
	_mm.set_instance_color(i, Color(0.02, 1.0 / GROW_MAX, 1.0 / DRAG_MAX, - FALL_LO / (FALL_HI - FALL_LO)))
	_mm.set_instance_custom_data(i, Color(1.0, 0.5, 0.05 / SIZE_MAX, 0.5))
	var box: = AABB(at - Vector3.ONE * 0.1, Vector3.ONE * 0.2)
	_mm.custom_aabb = box
	custom_aabb = box
	_mat.set_shader_parameter(&"now", _now)
	visible = true


func warm_end() -> void :
	if _mm == null or not _warm:
		return
	_warm = false
	_mm.set_instance_color(_cur_p, Color(0.0, 0.0, 0.0, 0.0))
	if _now >= _live_until:
		visible = false
		_fit()



func live_count() -> int:
	var n: = 0
	for i in POOL:
		if _dies[i] > _now:
			n += 1
	return n
