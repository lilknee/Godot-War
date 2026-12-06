class_name SmokeRibbon
extends MeshInstance3D



























enum Kind{MISSILE, FLARE, EXHAUST, BURN, LAUNCH, BOOSTER}

const SHADER: = preload("res://shaders/smoke_ribbon.gdshader")




const MIN_STEP: = 0.5



const MAX_POINTS: = 720

static var _mat: ShaderMaterial = null
static var _scene_frame: = -1

static var clock: = 0.0
static var _clock_frame: = -1

static var live: Array[SmokeRibbon] = []


static var _top: = 0.0
static var _top_frame: = -1

var kind: = Kind.MISSILE


var open: = true


var life: = 12.0

var _w0: = 0.2
var _grow: = 0.5
var _fade: = 6.0
var _v: = PackedVector3Array()
var _nrm: = PackedVector3Array()
var _c0: = PackedFloat32Array()
var _c1: = PackedFloat32Array()
var _n: = 0
var _u: = 0.0
var _last: = Vector3.INF
var _last_birth: = 0.0
var _lo: = Vector3(INF, INF, INF)
var _hi: = Vector3( - INF, - INF, - INF)
var _am: = ArrayMesh.new()
var _dirty: = false






static func make(parent: Node, k: int, w0: float, grow: float, fade: float, 
		hang: float) -> SmokeRibbon:
	if _scene_frame != Engine.get_process_frames():


		_scene_frame = Engine.get_process_frames()
		var d: = Weather.dir()
		set_scene(Game.winter, Vector3(d.x, 0.0, d.y) * (0.35 + 0.9 * Weather.strength))
	var r: = SmokeRibbon.new()
	r.kind = k
	r._w0 = w0
	r._grow = grow
	r._fade = fade
	r.life = hang
	parent.add_child(r)
	return r


static func shared_material() -> ShaderMaterial:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = SHADER
	return _mat




static func set_scene(snow: bool, wind: Vector3) -> void :
	var m: = shared_material()
	m.set_shader_parameter("tint", 
		Color(0.7, 0.71, 0.74) if snow else Color(0.93, 0.93, 0.94))
	m.set_shader_parameter("wind", wind)


static func prewarm_resources() -> void :
	shared_material()




static func sky_top() -> float:
	var f: = Engine.get_process_frames()
	if f == _top_frame:
		return _top
	_top_frame = f
	_top = 0.0
	for r in live:
		if is_instance_valid(r) and r._n > 0:
			_top = maxf(_top, r._hi.y + 3.0)
	return _top


func _ready() -> void :
	mesh = _am
	material_override = shared_material()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

	top_level = true
	global_transform = Transform3D.IDENTITY
	live.append(self)


func _exit_tree() -> void :
	live.erase(self)





func add(p: Vector3, dens: = 1.0) -> void :
	if not open:
		return
	if _last != Vector3.INF and p.distance_squared_to(_last) < MIN_STEP * MIN_STEP\
	and _n >= 2:
		head(p)
		return
	if _n >= MAX_POINTS:
		close()
		return
	var t: = Vector3.FORWARD
	if _last != Vector3.INF:
		var d: = p - _last
		if d.length_squared() > 1e-08:
			t = d.normalized()
		_u += d.length()


		if _n >= 2:
			var prev: = _v[(_n - 2) * 2]
			var mid: = p - prev
			if mid.length_squared() > 1e-08:
				var mt: = mid.normalized()
				_nrm[(_n - 1) * 2] = mt
				_nrm[(_n - 1) * 2 + 1] = mt
	elif _n == 0:
		t = Vector3.FORWARD
	var born: = clock
	for side in [-1.0, 1.0]:
		_v.append(p)
		_nrm.append(t)
		_c0.append(born)
		_c0.append(side)
		_c0.append(_u)
		_c0.append(dens)
		_c1.append(_w0)
		_c1.append(_grow)
		_c1.append(_fade)
		_c1.append(float(kind))

	if _n == 1:
		_nrm[0] = t
		_nrm[1] = t
	_n += 1
	_last = p
	_last_birth = born
	_lo = _lo.min(p)
	_hi = _hi.max(p)
	_dirty = true




func head(p: Vector3) -> void :
	if _n == 0 or not open:
		return
	var i: = (_n - 1) * 2
	_v[i] = p
	_v[i + 1] = p
	if _n >= 2:
		var d: = p - _v[i - 2]
		if d.length_squared() > 1e-08:
			_nrm[i] = d.normalized()
			_nrm[i + 1] = _nrm[i]
	_lo = _lo.min(p)
	_hi = _hi.max(p)
	_dirty = true



func close() -> void :
	open = false





static var tick_usec: = 0


func _process(delta: float) -> void :
	if Game.prof_statics:
		var t0: = Time.get_ticks_usec()
		_frame(delta)
		tick_usec += Time.get_ticks_usec() - t0
		return
	_frame(delta)


func _frame(delta: float) -> void :
	var f: = Engine.get_process_frames()
	if f != _clock_frame:
		_clock_frame = f
		clock += delta
		shared_material().set_shader_parameter("clock", clock)
	if _dirty:
		_commit()
	if not open and clock > _last_birth + life:
		queue_free()


func _commit() -> void :
	_dirty = false
	_am.clear_surfaces()
	if _n < 2:
		return
	var arrays: = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _v
	arrays[Mesh.ARRAY_NORMAL] = _nrm
	arrays[Mesh.ARRAY_CUSTOM0] = _c0
	arrays[Mesh.ARRAY_CUSTOM1] = _c1
	var fmt: = (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)\
	| (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
	_am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLE_STRIP, arrays, [], {}, fmt)


	var reach: = _w0 + _grow * sqrt(life) + 0.3 * life + 1.5 + 0.6 * life
	custom_aabb = AABB(_lo - Vector3.ONE * reach, (_hi - _lo) + Vector3.ONE * reach * 2.0)
