class_name RearmRing
extends Node3D













const RADIUS: = 7.5


const TRACK_WIDTH: = 0.62
const WIDTH: = 0.3
const SEGMENTS: = 96
const LIFT: = 0.06
const REDRAW: = 0.25
const TRACK: = Color(0.02, 0.03, 0.04, 0.42)

const DONE: = Color(1.0, 0.82, 0.48, 0.95)
const WAIT: = Color(0.95, 0.47, 0.36, 0.95)
const TEXT: = Color(0.97, 0.97, 0.96, 1.0)

var _mesh: ImmediateMesh
var _ring: MeshInstance3D
var _label: Label3D
var _t: = 0.0
var _last: = -1.0


func _ready() -> void :
	_mesh = ImmediateMesh.new()
	_ring = MeshInstance3D.new()
	_ring.mesh = _mesh
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m: = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_ring.material_override = m
	add_child(_ring)
	_label = Label3D.new()
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.fixed_size = true
	_label.pixel_size = 0.0011
	_label.font = MenuStyle.font(600, 13, 2.0)
	_label.font_size = 26
	_label.outline_size = 12
	_label.outline_modulate = Color(0, 0, 0, 0.78)
	_label.modulate = TEXT

	_label.position = Vector3(0.0, 7.0, 0.0)
	_label.no_depth_test = false
	add_child(_label)
	visible = false




func show_state(frac: float, left: float, waiting: String, ground_y: float) -> void :
	visible = true
	global_position.y = ground_y + LIFT

	global_rotation = Vector3.ZERO
	_t -= get_process_delta_time()
	if _t > 0.0 and absf(frac - _last) < 0.004:
		return
	_t = REDRAW
	_last = frac
	_draw(frac, waiting != "")
	if waiting != "":
		_label.text = waiting
		_label.modulate = WAIT
	else:
		var s: = int(ceil(left))
		_label.text = "RE-ARMING   %d:%02d" % [s / 60, s % 60]
		_label.modulate = TEXT


func hide_ring() -> void :
	visible = false
	_last = -1.0


func _draw(frac: float, waiting: bool) -> void :
	_mesh.clear_surfaces()
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	_arc(0.0, 1.0, TRACK, 0.0, TRACK_WIDTH)
	if frac > 0.0:
		_arc(0.0, clampf(frac, 0.0, 1.0), WAIT if waiting else DONE, 0.01, WIDTH)
	elif waiting:
		_arc(0.0, 1.0, Color(WAIT, 0.5), 0.01, WIDTH * 0.5)
	_mesh.surface_end()



func _arc(a0: float, a1: float, c: Color, lift: = 0.0, w: = WIDTH) -> void :
	var n: = maxi(int(ceil(float(SEGMENTS) * (a1 - a0))), 1)
	var r0: = RADIUS - w * 0.5
	var r1: = RADIUS + w * 0.5
	for i in n:
		var t0: = TAU * (a0 + (a1 - a0) * float(i) / float(n))
		var t1: = TAU * (a0 + (a1 - a0) * float(i + 1) / float(n))
		var d0: = Vector3(sin(t0), 0.0, - cos(t0))
		var d1: = Vector3(sin(t1), 0.0, - cos(t1))
		var y: = Vector3(0.0, lift, 0.0)
		for p in [d0 * r0, d0 * r1, d1 * r1, d0 * r0, d1 * r1, d1 * r0]:
			_mesh.surface_set_color(c)
			_mesh.surface_add_vertex((p as Vector3) + y)
