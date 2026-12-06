class_name HeavyMuzzlePressureFX
extends Node3D










const SHADER: = "res://shaders/heavy_muzzle_pressure.gdshader"
const LIFE: = 0.52
const END_RADIUS: = 4.8
const END_REACH: = 9.6
const RADIAL_SEGMENTS: = 48
const AXIAL_RINGS: = 7
const CAP_RINGS: = 5

static var _shared_envelope: ArrayMesh = null

var _surface: MeshInstance3D = null
var _material: ShaderMaterial = null
var _age: = 0.0






func fire(at: Vector3, bore: Vector3, visual_seed: = 1.0) -> void :
	var direction: = bore.normalized()
	if direction.length_squared() < 0.5:
		direction = Vector3.UP
	_build()
	global_position = at + direction * 0.12
	global_transform.basis = Basis(Quaternion(Vector3.UP, direction))
	_age = 0.0
	_material.set_shader_parameter("seed", visual_seed)
	_set_progress(0.0)


func _build() -> void :
	if _surface != null:
		return
	if _shared_envelope == null:
		_shared_envelope = _make_envelope()
	_material = ShaderMaterial.new()
	_material.shader = load(SHADER)
	_material.render_priority = 22
	_material.set_shader_parameter("progress", 1.0)
	_material.set_shader_parameter("lens_strength", 1.0)

	_surface = MeshInstance3D.new()
	_surface.name = "CompressionEnvelope"
	_surface.mesh = _shared_envelope
	_surface.material_override = _material
	_surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


	_surface.custom_aabb = AABB(Vector3(-1.1, -0.05, -1.1), 
		Vector3(2.2, 1.2, 2.2))
	add_child(_surface)


func _process(delta: float) -> void :
	_age += delta
	var t: = _age / LIFE
	if t >= 1.0:
		queue_free()
		return
	_set_progress(t)





func _set_progress(value: float) -> void :
	var t: = clampf(value, 0.0, 1.0)
	var radial_travel: = 1.0 - pow(1.0 - t, 2.45)
	var axial_travel: = 1.0 - pow(1.0 - t, 2.15)
	_surface.scale = Vector3(
		lerpf(0.24, END_RADIUS, radial_travel), 
		lerpf(0.32, END_REACH, axial_travel), 
		lerpf(0.24, END_RADIUS, radial_travel))
	_material.set_shader_parameter("progress", t)






static func _make_envelope() -> ArrayMesh:
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	for ring in AXIAL_RINGS:
		var a0: = float(ring) / float(AXIAL_RINGS)
		var a1: = float(ring + 1) / float(AXIAL_RINGS)
		for side in RADIAL_SEGMENTS:
			var u0: = float(side) / float(RADIAL_SEGMENTS)
			var u1: = float(side + 1) / float(RADIAL_SEGMENTS)
			_add_side_triangle(st, a0, u0, a1, u0, a1, u1)
			_add_side_triangle(st, a0, u0, a1, u1, a0, u1)

	for ring in CAP_RINGS:
		var r0: = float(ring) / float(CAP_RINGS)
		var r1: = float(ring + 1) / float(CAP_RINGS)
		for side in RADIAL_SEGMENTS:
			var u0: = float(side) / float(RADIAL_SEGMENTS)
			var u1: = float(side + 1) / float(RADIAL_SEGMENTS)
			_add_cap_triangle(st, r0, u0, r1, u1, r1, u0)
			_add_cap_triangle(st, r0, u0, r0, u1, r1, u1)

	return st.commit()


static func _add_side_triangle(st: SurfaceTool, 
		a0: float, u0: float, a1: float, u1: float, 
		a2: float, u2: float) -> void :
	_side_vertex(st, a0, u0)
	_side_vertex(st, a1, u1)
	_side_vertex(st, a2, u2)


static func _side_vertex(st: SurfaceTool, axial: float, around: float) -> void :
	var angle: = around * TAU
	var uneven: = 1.0 + sin(angle * 3.0 + axial * 4.2) * 0.032\
	+ sin(angle * 7.0 - axial * 2.7) * 0.016
	var radius: = (0.12 + 0.88 * pow(axial, 0.72)) * uneven
	var slope: = 0.6336 * pow(maxf(axial, 0.012), -0.28)
	var radial: = Vector3(cos(angle), 0.0, sin(angle))
	var normal: = (radial - Vector3.UP * slope).normalized()
	st.set_color(Color(0.0, 0.0, 0.0, 1.0))
	st.set_uv(Vector2(around, axial))
	st.set_normal(normal)
	st.add_vertex(Vector3(radial.x * radius, axial, radial.z * radius))


static func _add_cap_triangle(st: SurfaceTool, 
		r0: float, u0: float, r1: float, u1: float, 
		r2: float, u2: float) -> void :
	_cap_vertex(st, r0, u0)
	_cap_vertex(st, r1, u1)
	_cap_vertex(st, r2, u2)


static func _cap_vertex(st: SurfaceTool, radius: float, around: float) -> void :
	var angle: = around * TAU
	var uneven: = 1.0 + sin(angle * 3.0 + 4.2) * 0.032\
	+ sin(angle * 7.0 - 2.7) * 0.016
	radius *= uneven
	var radial: = Vector3(cos(angle), 0.0, sin(angle))
	var bow: = 0.1 * (1.0 - radius * radius)
	var normal: = (Vector3.UP + radial * (radius * 0.2)).normalized()
	st.set_color(Color(1.0, 0.0, 0.0, 1.0))
	st.set_uv(Vector2(around, 0.82 + radius * 0.18))
	st.set_normal(normal)
	st.add_vertex(Vector3(radial.x * radius, 1.0 + bow, radial.z * radius))
