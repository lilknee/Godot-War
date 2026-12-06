class_name MenMask
extends Node






















const SCALE: = 4.0

const STRENGTH: = 0.8


const HALF_W: = 0.32
const TALL: = 1.85
const LOW: = 1.15
const LYING: = 1.0

const FOOT: = 0.2


const FEATHER_M: = 0.3
const FEATHER: = 0.45


static var enabled: = true

var game: Node = null

var stamped: = 0
var cost_us: = 0

var walk_us: = 0
var paint_us: = 0
var upload_us: = 0

var _img: Image = null
var _tex: ImageTexture = null
var _size: = Vector2i.ZERO
var _on: = false



var _core: = PackedInt32Array()
var _ring: = PackedInt32Array()
var _depth: = PackedFloat32Array()


func _ready() -> void :
	process_priority = 1000


func _exit_tree() -> void :
	RenderingServer.global_shader_parameter_set(&"men_mask_on", 0.0)


func _process(_delta: float) -> void :
	var t0: = Time.get_ticks_usec()
	var cam: Camera3D = game.get("camera") if game != null else null
	if not enabled or cam == null or not is_instance_valid(cam)\
	or cam.projection != Camera3D.PROJECTION_ORTHOGONAL\
	or get_viewport().get_camera_3d() != cam:
		if _on:
			RenderingServer.global_shader_parameter_set(&"men_mask_on", 0.0)
			_on = false
		return
	var vp: = get_viewport().get_visible_rect().size
	if vp.x < 1.0 or vp.y < 1.0:
		return
	var sz: = Vector2i(maxi(1, ceili(vp.x / SCALE)), maxi(1, ceili(vp.y / SCALE)))
	if sz != _size:
		_size = sz
		_img = Image.create_empty(sz.x, sz.y, false, Image.FORMAT_RGH)
		if _tex == null:
			_tex = ImageTexture.create_from_image(_img)
			RenderingServer.global_shader_parameter_set(&"men_mask", _tex)
		else:
			_tex.set_image(_img)
	var tw: = Time.get_ticks_usec()
	var xf: = cam.global_transform
	var o: = xf.origin
	var bx: = xf.basis.x
	var by: = xf.basis.y
	var bz: = xf.basis.z
	var kx: = float(sz.x) / (cam.size * vp.x / vp.y)
	var ky: = float(sz.y) / cam.size
	var cx: = float(sz.x) * 0.5
	var cy: = float(sz.y) * 0.5
	var up_y: = by.y
	var up_z: = bz.y
	var pivot: Node3D = game.get("_cam_pivot")
	var ref: = - (pivot.global_position - o).dot(bz) if pivot != null else 0.0
	_core.clear()
	_ring.clear()
	_depth.clear()
	var f: = FEATHER_M
	for s: Soldier in game.soldiers:
		if s == null or s.dead or s.below or not s.is_visible_in_tree():
			continue


		if s.net_outline_on:
			continue
		var p: = s.global_position - o
		var vx: = p.dot(bx)
		var vy: = p.dot(by)
		var lying: = s.downed or s.crawling
		var hw: = LYING if lying else HALF_W
		var top: = (0.9 if lying else lerpf(TALL, LOW, s.crouch_amount)) * up_y
		var below: = LYING * 0.6 if lying else FOOT



		var cx0: = roundi((vx - hw) * kx + cx)
		var cx1: = maxi(roundi((vx + hw) * kx + cx), cx0 + 1)
		var cy0: = roundi(cy - (vy + top) * ky)
		var cy1: = maxi(roundi(cy - (vy - below) * ky), cy0 + 1)
		var rx0: = mini(roundi((vx - hw - f) * kx + cx), cx0)
		var rx1: = maxi(roundi((vx + hw + f) * kx + cx), cx1)
		var ry0: = mini(roundi(cy - (vy + top + f) * ky), cy0)
		var ry1: = maxi(roundi(cy - (vy - below - f) * ky), cy1)
		if rx1 < 0 or ry1 < 0 or rx0 >= sz.x or ry0 >= sz.y:
			continue
		_ring.append_array([rx0, ry0, rx1, ry1])
		_core.append_array([cx0, cy0, cx1, cy1])

		_depth.append( - (p.dot(bz) + top * 0.5 * up_z / maxf(up_y, 0.1)) - ref)
	var n: = _depth.size()
	var tp: = Time.get_ticks_usec()
	_img.fill(Color(0, 0, 0, 0))
	for pass_ in 2:
		var rects: = _ring if pass_ == 0 else _core
		var g: = FEATHER if pass_ == 0 else 1.0
		for i in n:
			var x0: = maxi(rects[i * 4], 0)
			var y0: = maxi(rects[i * 4 + 1], 0)
			var x1: = mini(rects[i * 4 + 2], sz.x)
			var y1: = mini(rects[i * 4 + 3], sz.y)
			if x1 > x0 and y1 > y0:
				_img.fill_rect(Rect2i(x0, y0, x1 - x0, y1 - y0), Color(_depth[i], g, 0.0, 0.0))
	var tu: = Time.get_ticks_usec()
	_tex.update(_img)
	RenderingServer.global_shader_parameter_set(&"men_mask_ref", ref)
	if not _on:
		RenderingServer.global_shader_parameter_set(&"men_mask_on", STRENGTH)
		_on = true
	stamped = n
	var te: = Time.get_ticks_usec()
	walk_us = tp - tw
	paint_us = tu - tp
	upload_us = te - tu
	cost_us = te - t0
