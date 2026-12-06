class_name PuffBatch
extends MultiMeshInstance3D
























const POOL: = 2600

const CLAIM_SCAN: = 48

const STRIDE: = 16

var age: Array[float] = []
var base_size: Array[float] = []
var life: Array[float] = []
var peak: Array[float] = []
var rise: Array[float] = []
var velocity: Array[Vector3] = []
var positions: Array[Vector3] = []
var tint: Array[Color] = []
var draw_scale: Array[float] = []
var active: = PackedByteArray()
var active_slots: Array[int] = []
var cursor: = 0

var _mm: MultiMesh
var _buffer: = PackedFloat32Array()
var _flush_queued: = false



var dim: = 1.0


func setup(texture: Texture2D) -> void :
	name = "Puffs"
	var quad: = QuadMesh.new()
	quad.size = Vector2.ONE




	var mat: = StandardMaterial3D.new()
	mat.albedo_texture = texture
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo = true
	mat.albedo_color = Color.WHITE
	material_override = mat

	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.mesh = quad
	_mm.instance_count = POOL
	_mm.visible_instance_count = 0
	multimesh = _mm
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF



	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	visible = false

	_buffer.resize(POOL * STRIDE)
	for i in POOL:
		age.append(0.0)
		base_size.append(1.0)
		life.append(0.9)
		peak.append(0.6)
		rise.append(0.12)
		velocity.append(Vector3.ZERO)
		positions.append(Vector3.ZERO)
		tint.append(Color(0.56, 0.54, 0.5, 0.0))
		draw_scale.append(0.0)
		active.append(0)



func claim(cap: int) -> int:
	var usable: = maxi(mini(cap, POOL), 1)
	var i: = cursor






	var k: = 0
	while active[i] != 0 and k < CLAIM_SCAN:
		i = (i + 1) % usable
		k += 1
	if active[i] != 0:
		i = cursor
		ExplosionFX._cut(&"puff_cut")
	cursor = (i + 1) % usable
	if active[i] == 0:
		active[i] = 1
		active_slots.append(i)
	return i



func configure(i: int, at: Vector3, size: float, span: float, opacity: float, 
		punch_in: float, vel: Vector3, colour: Color, initial_scale: float) -> void :
	positions[i] = at
	age[i] = 0.0
	base_size[i] = size
	life[i] = span
	peak[i] = opacity
	rise[i] = punch_in
	velocity[i] = vel
	tint[i] = colour if dim >= 1.0 else Color(colour.r * dim, colour.g * dim, colour.b * dim, colour.a)
	draw_scale[i] = initial_scale
	_queue_flush()




func advance(delta: float) -> void :
	var write: = 0
	var count: = active_slots.size()
	for read in count:
		var i: int = active_slots[read]
		age[i] += delta
		var a: float = age[i] / life[i]
		if a >= 1.0:
			active[i] = 0
			continue
		draw_scale[i] = base_size[i] * lerpf(0.3, 1.0, sqrt(a))
		positions[i] += velocity[i] * delta
		velocity[i] = velocity[i].lerp(Vector3.UP * 0.15, delta * 2.2)
		var c: = tint[i]
		c.a = (a / rise[i] if a < rise[i] else (1.0 - a) / (1.0 - rise[i]))\
		* peak[i]
		tint[i] = c
		active_slots[write] = i
		write += 1
	active_slots.resize(write)
	_flush()


func capacity() -> int:
	return POOL


func live_count() -> int:
	return active_slots.size()


func _queue_flush() -> void :
	if _flush_queued or not is_inside_tree():
		return
	_flush_queued = true
	call_deferred("_deferred_flush")


func _deferred_flush() -> void :
	if not _flush_queued:
		return
	_flush()
































func _flush() -> void :
	_flush_queued = false
	var n: = active_slots.size()
	visible = n > 0
	if n == 0:
		_mm.visible_instance_count = 0
		return

	var lo: = Vector3(INF, INF, INF)
	var hi: = Vector3( - INF, - INF, - INF)
	for row in n:
		var i: int = active_slots[row]
		var scale: = draw_scale[i]
		var at: = positions[i]
		_mm.set_instance_transform(row, Transform3D(
			Basis.IDENTITY.scaled(Vector3.ONE * scale), at))
		_mm.set_instance_color(row, tint[i])
		var extent: = Vector3.ONE * scale
		lo = lo.min(at - extent)
		hi = hi.max(at + extent)

	_mm.visible_instance_count = n

	var bounds: = AABB(lo, (hi - lo).max(Vector3.ONE * 0.01))
	_mm.custom_aabb = bounds
	custom_aabb = bounds


func _write(row: int, at: Vector3, scale: float, colour: Color) -> void :
	var o: = row * STRIDE
	_buffer[o] = scale
	_buffer[o + 1] = 0.0
	_buffer[o + 2] = 0.0
	_buffer[o + 3] = at.x
	_buffer[o + 4] = 0.0
	_buffer[o + 5] = scale
	_buffer[o + 6] = 0.0
	_buffer[o + 7] = at.y
	_buffer[o + 8] = 0.0
	_buffer[o + 9] = 0.0
	_buffer[o + 10] = scale
	_buffer[o + 11] = at.z
	_buffer[o + 12] = colour.r
	_buffer[o + 13] = colour.g
	_buffer[o + 14] = colour.b
	_buffer[o + 15] = colour.a



func seed_for_benchmark(at: Vector3, size: float, span: float, vel: Vector3, 
		colour: Color, initial_age: float) -> void :
	var i: = claim(POOL)
	configure(i, at, size, span, 0.72, 0.03, vel, colour, size)
	age[i] = initial_age


func flush_for_benchmark() -> void :
	_flush()
