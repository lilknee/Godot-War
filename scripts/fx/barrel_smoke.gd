class_name BarrelSmoke
extends MultiMeshInstance3D























const SHADER: = "res://shaders/barrel_smoke.gdshader"


const POOL: = 640

const GROW_MAX: = 8.0
const DRAG_MAX: = 16.0
const RISE_MAX: = 2.0

const NOISE_SIZE: = 128


var spawned: = 0

var _mm: MultiMesh
var _mat: ShaderMaterial
var _cursor: = 0
var _now: = 0.0
var _live_until: = -1.0
var _rng: = RandomNumberGenerator.new()
var _wind: = Vector3.INF
var _sun: = Vector3.INF




func setup(share: BarrelSmoke = null) -> bool:
	var shader: Shader = load(SHADER) if ResourceLoader.exists(SHADER) else null
	if shader == null:
		push_warning("BarrelSmoke: no shader at %s -- small arms fire without smoke." % SHADER)
		return false
	name = "BarrelSmoke"
	_mat = ShaderMaterial.new()
	_mat.shader = shader
	_mat.set_shader_parameter("grow_max", GROW_MAX)
	_mat.set_shader_parameter("drag_max", DRAG_MAX)
	_mat.set_shader_parameter("rise_max", RISE_MAX)
	var billow: Texture2D = share._mat.get_shader_parameter("billow_tex") if share != null and share._mat != null else null
	var detail: Texture2D = share._mat.get_shader_parameter("detail_tex") if share != null and share._mat != null else null
	_mat.set_shader_parameter("billow_tex", billow if billow != null else _noise(FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 0.03, 3, 2832))
	_mat.set_shader_parameter("detail_tex", detail if detail != null else _noise(FastNoiseLite.TYPE_PERLIN, 0.085, 4, 3559))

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
		buf[o + 16] = -1000.0
		buf[o + 17] = 0.01
	_mm.buffer = buf
	multimesh = _mm
	material_override = _mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF



	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_mm.custom_aabb = AABB(Vector3(-6000.0, -200.0, -6000.0), Vector3(12000.0, 800.0, 12000.0))
	custom_aabb = _mm.custom_aabb
	visible = false
	_rng.seed = 181
	return true



static func _noise(kind: int, frequency: float, octaves: int, seed_value: int) -> ImageTexture:
	var fn: = FastNoiseLite.new()
	fn.noise_type = kind
	fn.frequency = frequency
	fn.fractal_type = FastNoiseLite.FRACTAL_FBM
	fn.fractal_octaves = octaves
	fn.seed = seed_value
	var img: = fn.get_seamless_image(NOISE_SIZE, NOISE_SIZE, false, false, 0.1, true)
	img.convert(Image.FORMAT_L8)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)



func set_light(toward_sun: Vector3) -> void :
	if _mat != null and toward_sun.length_squared() > 1e-06 and toward_sun != _sun:
		_sun = toward_sun.normalized()
		_mat.set_shader_parameter("sun_dir", _sun)




func set_style(style: int) -> void :
	if _mat == null:
		return
	var t: = Vector3.ONE
	match style:
		MatchConfig.Style.SNOW:
			t = Vector3(0.93, 0.96, 1.02)
		MatchConfig.Style.DESERT:
			t = Vector3(1.03, 0.99, 0.93)
		MatchConfig.Style.GRASS:
			t = Vector3(0.97, 0.98, 0.96)
	_mat.set_shader_parameter("tint", t)





func spawn(at: Vector3, vel: Vector3, size: float, grow: float, life: float, 
		alpha: float, drag: float, rise: float, wind: Vector3) -> void :
	if _mat == null:
		return
	if wind != _wind:
		_wind = wind
		_mat.set_shader_parameter("wind", wind)
	var i: = _cursor
	_cursor = (_cursor + 1) % POOL


	var v: = vel if vel.length_squared() > 0.0001 else Vector3(0.0, 0.01, 0.0)
	var ref: = Vector3.RIGHT if absf(v.normalized().y) > 0.9 else Vector3.UP
	var y: = v.cross(ref).normalized()
	var z: = v.normalized().cross(y).normalized()
	_mm.set_instance_transform(i, Transform3D(Basis(v, y, z), at))
	_mm.set_instance_color(i, Color(clampf(alpha, 0.0, 1.0), 
		clampf(grow / GROW_MAX, 0.0, 1.0), clampf(drag / DRAG_MAX, 0.0, 1.0), 
		clampf(rise / RISE_MAX, 0.0, 1.0)))
	_mm.set_instance_custom_data(i, Color(_now, life, _rng.randf(), size))
	_live_until = maxf(_live_until, _now + life)
	spawned += 1
	if not visible:
		_mat.set_shader_parameter("now", _now)
		visible = true


func clear() -> void :
	if _mm == null:
		return
	for i in POOL:
		_mm.set_instance_color(i, Color(0.0, 0.0, 0.0, 0.0))
	_live_until = -1.0
	visible = false


func _process(delta: float) -> void :
	if not visible:
		return
	_now += delta
	_mat.set_shader_parameter("now", _now)
	if _now > _live_until:
		visible = false
