class_name BloodMistOld
extends MultiMeshInstance3D





























static var log_on: = UserArgs.args.has("--mistlog")
static var sprays: = 0


static var process_us: = 0
static var process_n: = 0
static var live_max: = 0



const POOL: = 600


const MIST: = Vector2i(5, 9)
const MIST_SIZE: = Vector2(0.04, 0.12)
const MIST_GROW: = 2.6
const MIST_LIFE: = Vector2(0.25, 0.6)
const MIST_ALPHA: = Vector2(0.14, 0.32)

const MIST_SPEED: = Vector2(0.9, 2.6)
const MIST_DRAG: = 4.5


const DROPS: = Vector2i(6, 16)
const DROP_SIZE: = Vector2(0.014, 0.036)
const DROP_LIFE: = Vector2(0.2, 0.5)
const DROP_SPEED: = Vector2(1.6, 4.8)
const DROP_CONE: = 0.45
const DROP_ALPHA: = Vector2(0.7, 1.0)

const BACK: = 0.25


const SCALE: = Vector2(0.8, 1.3)


const DARK: = Color(0.24, 0.016, 0.014)
const BRIGHT: = Color(0.56, 0.04, 0.034)
const GRAVITY: = 9.8

var _pos: = PackedVector3Array()
var _vel: = PackedVector3Array()
var _size0: = PackedFloat32Array()
var _size1: = PackedFloat32Array()
var _age: = PackedFloat32Array()
var _life: = PackedFloat32Array()
var _alpha: = PackedFloat32Array()
var _drag: = PackedFloat32Array()
var _grav: = PackedFloat32Array()
var _col: Array[Color] = []
var _live: Array[int] = []
var _free: Array[int] = []
var _mm: MultiMesh
var _rng: = RandomNumberGenerator.new()


func _ready() -> void :
	_rng.randomize()


	var n: = 32
	var img: = Image.create(n, n, false, Image.FORMAT_RGBA8)
	var c: = (n - 1) * 0.5
	for y in n:
		for x in n:
			var a: = clampf(1.0 - Vector2(x - c, y - c).length() / c, 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, a * a * (3.0 - 2.0 * a)))
	var tex: = ImageTexture.create_from_image(img)
	var mat: = StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo = true
	mat.albedo_color = Color.WHITE
	mat.no_depth_test = false
	material_override = mat
	var quad: = QuadMesh.new()
	quad.size = Vector2.ONE
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.mesh = quad
	_mm.instance_count = POOL
	_mm.visible_instance_count = 0
	multimesh = _mm
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_pos.resize(POOL)
	_vel.resize(POOL)
	_size0.resize(POOL)
	_size1.resize(POOL)
	_age.resize(POOL)
	_life.resize(POOL)
	_alpha.resize(POOL)
	_drag.resize(POOL)
	_grav.resize(POOL)
	_col.resize(POOL)
	for i in range(POOL - 1, -1, -1):
		_free.append(i)
	set_process(false)




const HALF_DEPTH: = 0.17

func _spray(at: Vector3, dir: Vector3, dmg: float, s: Node3D = null) -> void :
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
	var shade: = _rng.randf()

	if _rng.randf() < 0.18:
		k *= 0.55
	var base: = DARK.lerp(BRIGHT, shade)
	var nm: = _rng.randi_range(MIST.x, MIST.y)
	var nd: = int(round(lerpf(float(DROPS.x), float(DROPS.y), _rng.randf()) * k))
	for i in nm:
		var back: = i == 0 and _rng.randf() < BACK * 2.0
		var way: = ( - d if back else d)
		var from: = entry if back else exit
		var v: = (way + _jitter(0.7)).normalized() * _rng.randf_range(MIST_SPEED.x, MIST_SPEED.y) * k
		var s0: = _rng.randf_range(MIST_SIZE.x, MIST_SIZE.y) * k
		_add(from + way * s0 * 0.4, v, s0, s0 * MIST_GROW, _rng.randf_range(MIST_LIFE.x, MIST_LIFE.y), 
			_rng.randf_range(MIST_ALPHA.x, MIST_ALPHA.y), MIST_DRAG, 0.5, _tint(base, 0.12))
	for i in nd:
		var back: = _rng.randf() < BACK
		var way: = ( - d if back else d)
		var from: = entry if back else exit
		var v: = (way + _jitter(DROP_CONE)).normalized() * _rng.randf_range(DROP_SPEED.x, DROP_SPEED.y)
		var sz: = _rng.randf_range(DROP_SIZE.x, DROP_SIZE.y) * lerpf(1.0, k, 0.5)
		_add(from + way * 0.02, v, sz, sz * 0.8, _rng.randf_range(DROP_LIFE.x, DROP_LIFE.y), 
			_rng.randf_range(DROP_ALPHA.x, DROP_ALPHA.y), 0.6, GRAVITY, _tint(base * 0.85, 0.18))
	sprays += 1
	if log_on:
		print("[mist] at %s: %d puffs, %d drops, scale %.2f, shade %.2f" % [
			str(at.snapped(Vector3.ONE * 0.01)), nm, nd, k, shade])
	set_process(true)


func _jitter(r: float) -> Vector3:
	return Vector3(_rng.randf_range( - r, r), _rng.randf_range( - r, r) * 0.7, _rng.randf_range( - r, r))


func _tint(c: Color, spread: float) -> Color:
	var f: = 1.0 + _rng.randf_range( - spread, spread)
	return Color(clampf(c.r * f, 0.0, 1.0), clampf(c.g * f, 0.0, 1.0), clampf(c.b * f, 0.0, 1.0), 1.0)


func _add(at: Vector3, v: Vector3, s0: float, s1: float, life: float, alpha: float, 
		drag: float, grav: float, c: Color) -> void :
	var i: = -1
	if not _free.is_empty():
		i = _free.pop_back()
	elif not _live.is_empty():

		i = _live.pop_front()
	else:
		return
	_pos[i] = at
	_vel[i] = v
	_size0[i] = s0
	_size1[i] = s1
	_age[i] = 0.0
	_life[i] = life
	_alpha[i] = alpha
	_drag[i] = drag
	_grav[i] = grav
	_col[i] = c
	_live.append(i)


func _process(delta: float) -> void :
	var t0: = Time.get_ticks_usec()
	_step(delta)
	process_us += Time.get_ticks_usec() - t0
	process_n += 1
	live_max = maxi(live_max, _live.size())


func _exit_tree() -> void :
	if log_on and process_n > 0:
		print("[mist] %d sprays; %.1f us a frame over the %d frames it ran, at most %d alive" % [
			sprays, float(process_us) / float(process_n), process_n, live_max])


func _step(delta: float) -> void :
	var write: = 0
	var n: = _live.size()
	var lo: = Vector3(INF, INF, INF)
	var hi: = Vector3( - INF, - INF, - INF)
	for r in n:
		var i: int = _live[r]
		_age[i] += delta
		var a: = _age[i] / _life[i]
		if a >= 1.0:
			_free.append(i)
			continue
		var v: = _vel[i]
		v.y -= _grav[i] * delta
		v *= exp( - _drag[i] * delta)
		_vel[i] = v
		_pos[i] += v * delta
		var sz: = lerpf(_size0[i], _size1[i], sqrt(a))

		var fade: = clampf(a / 0.12, 0.0, 1.0) * (1.0 - a * a)
		var c: = _col[i]
		var at: = _pos[i]


		_mm.set_instance_transform(write, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * sz), at))
		_mm.set_instance_color(write, Color(c.r, c.g, c.b, _alpha[i] * fade))
		lo = lo.min(at - Vector3.ONE * sz)
		hi = hi.max(at + Vector3.ONE * sz)
		_live[write] = i
		write += 1
	_live.resize(write)
	if log_on and write > 0 and Engine.get_process_frames() % 3 == 0:
		var i0: int = _live[0]
		print("[mist] live %d visible %s layers %d at %s size %.3f alpha %.2f inside %s path %s" % [write, 
			str(is_visible_in_tree()), layers, str(_pos[i0].snapped(Vector3.ONE * 0.01)), 
			lerpf(_size0[i0], _size1[i0], sqrt(_age[i0] / _life[i0])), _alpha[i0], str(is_inside_tree()), 
			str(get_path())])
	_mm.visible_instance_count = write
	visible = write > 0
	if write > 0:
		var box: = AABB(lo, (hi - lo).max(Vector3.ONE * 0.01))
		_mm.custom_aabb = box
		custom_aabb = box
	else:
		set_process(false)





func warm_speck(at: Vector3) -> void :
	if _mm == null or not _live.is_empty():
		return
	_mm.set_instance_transform(0, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.05), at))
	_mm.set_instance_color(0, Color(DARK.r, DARK.g, DARK.b, 0.02))
	_mm.visible_instance_count = 1
	var box: = AABB(at - Vector3.ONE * 0.05, Vector3.ONE * 0.1)
	_mm.custom_aabb = box
	custom_aabb = box
	visible = true


func warm_end() -> void :
	if _mm == null or not _live.is_empty():
		return
	_mm.visible_instance_count = 0
	visible = false



func live_count() -> int:
	return _live.size()
