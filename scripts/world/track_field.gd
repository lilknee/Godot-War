class_name TrackField
extends RefCounted
















































const FIELD_N: = 512






const HUMAN_FIELD_N: = 1024





const STAMP_STEP: = 0.35
































const FOOT_STEP: = 0.72














const FOOT_R: = 0.115
const FOOT_GAUGE: = 0.15





























const FOOT_CHURN: = 0.3
const FOOT_MAX: = 0.85



















const BODY_STEP: = 0.28

const BODY_R: = 0.3







const BODY_CHURN: = 0.42




const BODY_LAND_R: = 0.46
const BODY_LAND_CHURN: = 0.62






const SLIDE_STEP: = 0.24
const SLIDE_R: = 0.27
const SLIDE_CHURN: = 0.25
const SLIDE_KNEE_R: = 0.18
const SLIDE_KNEE_CHURN: = 0.34
const SLIDE_KNEE_OFF: = 0.16
const SLIDE_BOOT_R: = 0.13
const SLIDE_BOOT_CHURN: = 0.3
const SLIDE_BOOT_OFF: = 0.23
const SLIDE_BOOT_BACK: = 0.24


const SLIDE_MAX: = 0.72








const FLUSH_INTERVAL: = 1.0 / 6.0






















static var fine_enabled: = not UserArgs.args.has("--nofinetracks")

















static var pits_enabled: = not UserArgs.args.has("--nobulletpits")



const PIT_ADD: = 0.6


const PIT_R: = 0.05



const FINE_N: = 256
const FINE_IMG: = FINE_N + 2
const FINE_TEXEL_MIN: = 0.04
const FINE_TEXEL_MAX: = 0.125



const FINE_LAYERS_MAX: = 240



const FINE_RUT_W: = 0.42


const FINE_SOLE_LEN: = 0.24
const FINE_SOLE_R: = 0.06


const FINE_VIEW_MARGIN: = 24.0
const FINE_VIEW_REACH: = 260.0

const FINE_BUDGET_US: = 1500

var texture: ImageTexture
var human_texture: ImageTexture
var half: = 21.0

var _img: Image
var _cell: = 1.0
var _human_img: Image
var _human_cell: = 1.0
var _dirty: = false
var _human_dirty: = false
var _flush_t: = 0.0



var _mats: Array[ShaderMaterial] = []
var _live: = false


var fine_texture: Texture2DArray = null


var page_texture: ImageTexture = null


var pit_texture: Texture2DArray = null
var _fine: = false
var _ftexel: = FINE_TEXEL_MAX
var _ftile: = FINE_TEXEL_MAX * FINE_N
var _fgrid: = 1
var _layers: = 0


var _ft: = {}


var _fp: = {}
var _fp_dirty: = {}

var pits: = 0
var _ft_layer: = {}

var _layer_key: Array = []
var _free: Array[int] = []

var _ft_dirty: = {}
var _page: = PackedByteArray()
var _page_img: Image = null
var _page_dirty: = false
var _fine_touched: = false
var _tiles_made: = 0
var _last_made: = -1
var _last_view: = Rect2i()
var _next_upload_ms: = 0


var _idle_frame: = -1


func setup(half_extent: float) -> void :
	half = maxf(half_extent, 1.0)
	_cell = half * 2.0 / float(FIELD_N)
	_img = Image.create(FIELD_N, FIELD_N, false, Image.FORMAT_RGBA8)


	_img.fill(Color(0.0, 0.5, 0.5, 0.0))
	texture = ImageTexture.create_from_image(_img)
	_human_cell = half * 2.0 / float(HUMAN_FIELD_N)
	_human_img = Image.create(HUMAN_FIELD_N, HUMAN_FIELD_N, false, Image.FORMAT_R8)
	_human_img.fill(Color.BLACK)
	human_texture = ImageTexture.create_from_image(_human_img)
	_live = false
	_dirty = false
	_human_dirty = false
	_flush_t = 0.0
	_setup_fine()


func _setup_fine() -> void :
	_fine = fine_enabled
	_ft.clear()
	_ft_layer.clear()
	_ft_dirty.clear()
	_layer_key.clear()
	_free.clear()
	fine_texture = null
	page_texture = null
	_page_dirty = false
	_fine_touched = false
	_tiles_made = 0
	_last_made = -1
	_last_view = Rect2i()
	_next_upload_ms = 0
	_idle_frame = -1
	_fp.clear()
	_fp_dirty.clear()
	pit_texture = null
	pits = 0
	if not _fine:
		return
	_ftexel = clampf(half * 2.0 / float(HUMAN_FIELD_N), FINE_TEXEL_MIN, 
		FINE_TEXEL_MAX)
	_ftile = _ftexel * float(FINE_N)
	_fgrid = maxi(int(ceil(half * 2.0 / _ftile)), 1)
	_layers = mini(FINE_LAYERS_MAX, _fgrid * _fgrid)
	_layer_key.resize(_layers)
	for l in range(_layers - 1, -1, -1):
		_free.append(l)


	var blank: = Image.create(FINE_IMG, FINE_IMG, false, Image.FORMAT_RG8)
	var layers: Array[Image] = []
	layers.resize(_layers)
	layers.fill(blank)
	fine_texture = Texture2DArray.new()
	fine_texture.create_from_images(layers)



	if pits_enabled:
		var pblank: = Image.create(FINE_IMG, FINE_IMG, false, Image.FORMAT_R8)
		var players: Array[Image] = []
		players.resize(_layers)
		players.fill(pblank)
		pit_texture = Texture2DArray.new()
		pit_texture.create_from_images(players)
	_page = PackedByteArray()
	_page.resize(_fgrid * _fgrid * 2)
	_page.fill(0)
	_page_img = Image.create_from_data(_fgrid, _fgrid, false, Image.FORMAT_RG8, _page)
	page_texture = ImageTexture.create_from_image(_page_img)





func apply_to(mat: ShaderMaterial) -> void :
	if mat == null or texture == null:
		return
	mat.set_shader_parameter("track_map", texture)
	mat.set_shader_parameter("human_track_map", human_texture)
	mat.set_shader_parameter("track_half", half)
	mat.set_shader_parameter("track_active", 1.0 if _live else 0.0)
	mat.set_shader_parameter("track_fine_on", 1.0 if _fine else 0.0)
	if _fine:
		mat.set_shader_parameter("track_fine", fine_texture)
		mat.set_shader_parameter("track_page", page_texture)
		if pit_texture != null:
			mat.set_shader_parameter("track_pits", pit_texture)
		mat.set_shader_parameter("pit_detail", _pit_detail)
		mat.set_shader_parameter("track_fine_tile", _ftile)
		mat.set_shader_parameter("track_fine_n", float(FINE_N))
		mat.set_shader_parameter("track_fine_grid", float(_fgrid))
	_mats.append(mat)









func apply_to_trench(mat: ShaderMaterial) -> void :
	if mat == null or not _fine or fine_texture == null:
		return
	mat.set_shader_parameter("track_fine_on", 1.0)
	mat.set_shader_parameter("track_fine", fine_texture)
	mat.set_shader_parameter("track_page", page_texture)
	mat.set_shader_parameter("track_half", half)
	mat.set_shader_parameter("track_fine_tile", _ftile)
	mat.set_shader_parameter("track_fine_n", float(FINE_N))
	mat.set_shader_parameter("track_fine_grid", float(_fgrid))









func lay(at: Vector3, forward: Vector3, gauge: float, width: float, 
		strength: = 1.0) -> void :
	if _img == null or (TunnelNet.wall and at.y < TunnelNet.BELOW_Y):
		return
	var f: = Vector3(forward.x, 0.0, forward.z)
	if f.length_squared() < 0.0001:
		return
	f = f.normalized()
	var right: = Vector3( - f.z, 0.0, f.x)
	var half_g: = gauge * 0.5
	_stamp(at + right * half_g, f, width, strength)
	_stamp(at - right * half_g, f, width, strength)
	_dirty = true
	if _fine:



		var r: = maxf(width * FINE_RUT_W, _ftexel * 1.42) * 0.5
		var back: = f * STAMP_STEP
		for s: float in [1.0, -1.0]:
			var c: = at + right * (half_g * s)
			_fine_capsule(c - back, c, r, strength, 0, 0.0)










func print_boot(at: Vector3, forward: Vector3, side: float) -> void :

	if TickCrew.phase:
		TickCrew.note(print_boot.bind(at, forward, side))
		return




	if _img == null or (TunnelNet.wall and at.y < TunnelNet.BELOW_Y):
		return
	var f: = Vector3(forward.x, 0.0, forward.z)
	if f.length_squared() < 0.0001:
		return
	f = f.normalized()
	var right: = Vector3( - f.z, 0.0, f.x)
	var foot: = at + right * (FOOT_GAUGE * 0.5 * signf(side))
	_stamp(foot, f, FOOT_R * 2.0, FOOT_CHURN, FOOT_MAX, false)
	if _fine:

		_fine_capsule(foot - f * (FINE_SOLE_LEN * 0.5), 
			foot + f * (FINE_SOLE_LEN * 0.5), FINE_SOLE_R, FOOT_CHURN, 1, FOOT_MAX)
		return
	_stamp_human(foot, FOOT_R * 2.0, FOOT_CHURN, FOOT_MAX)
	_human_dirty = true












func print_body(at: Vector3, forward: Vector3, land: = false) -> void :

	if TickCrew.phase:
		TickCrew.note(print_body.bind(at, forward, land))
		return
	if _img == null or (TunnelNet.wall and at.y < TunnelNet.BELOW_Y):
		return
	var f: = Vector3(forward.x, 0.0, forward.z)
	if f.length_squared() < 0.0001:




		f = Vector3.FORWARD
	f = f.normalized()
	_stamp(at, f, (BODY_LAND_R if land else BODY_R) * 2.0, 
		BODY_LAND_CHURN if land else BODY_CHURN, FOOT_MAX, false)
	if _fine:
		_fine_capsule(at, at, BODY_LAND_R if land else BODY_R, 
			BODY_LAND_CHURN if land else BODY_CHURN, 1, FOOT_MAX)
		return
	_stamp_human(at, (BODY_LAND_R if land else BODY_R) * 2.0, 
		BODY_LAND_CHURN if land else BODY_CHURN, FOOT_MAX)
	_human_dirty = true






func print_slide(at: Vector3, forward: Vector3, contact_side: = 1.0, 
		impact: = false) -> void :

	if TickCrew.phase:
		TickCrew.note(print_slide.bind(at, forward, contact_side, impact))
		return
	if _img == null or (TunnelNet.wall and at.y < TunnelNet.BELOW_Y):
		return
	var f: = Vector3(forward.x, 0.0, forward.z)
	if f.length_squared() < 0.0001:
		return
	f = f.normalized()
	var right: = Vector3( - f.z, 0.0, f.x)
	var side: = 1.0 if contact_side >= 0.0 else -1.0
	var bite: = 1.18 if impact else 1.0



	var hip: = at - f * 0.08
	var knee: = at + right * side * SLIDE_KNEE_OFF
	var boot: = at - right * side * SLIDE_BOOT_OFF - f * SLIDE_BOOT_BACK
	_stamp(hip, f, SLIDE_R * 2.0, SLIDE_CHURN * bite, SLIDE_MAX, false)
	_stamp(knee, f, SLIDE_KNEE_R * 2.0, SLIDE_KNEE_CHURN * bite, SLIDE_MAX, false)
	_stamp(boot, f, SLIDE_BOOT_R * 2.0, SLIDE_BOOT_CHURN * bite, SLIDE_MAX, false)
	if _fine:
		_fine_capsule(hip, hip, SLIDE_R, SLIDE_CHURN * bite, 1, SLIDE_MAX)
		_fine_capsule(knee, knee, SLIDE_KNEE_R, SLIDE_KNEE_CHURN * bite, 1, SLIDE_MAX)
		_fine_capsule(boot, boot, SLIDE_BOOT_R, SLIDE_BOOT_CHURN * bite, 1, SLIDE_MAX)
		return
	_stamp_human(hip, SLIDE_R * 2.0, SLIDE_CHURN * bite, SLIDE_MAX)
	_stamp_human(knee, SLIDE_KNEE_R * 2.0, SLIDE_KNEE_CHURN * bite, SLIDE_MAX)
	_stamp_human(boot, SLIDE_BOOT_R * 2.0, SLIDE_BOOT_CHURN * bite, SLIDE_MAX)
	_human_dirty = true









var _pit_detail: = 1.0


func set_pit_detail(v: float) -> void :
	_pit_detail = v
	for m in _mats:
		m.set_shader_parameter("pit_detail", v)





func pit(at: Vector3) -> void :

	if TickCrew.phase:
		TickCrew.note(pit.bind(at))
		return
	if pit_texture == null:
		return
	if TunnelNet.wall and at.y < TunnelNet.BELOW_Y:
		return
	_fine_capsule(at, at, PIT_R, PIT_ADD, 2, 1.0)
	pits += 1


func _stamp_human(at: Vector3, width: float, strength: float, cap: float) -> void :
	if _human_img == null:
		return
	var r: = maxf(width * 0.5, _human_cell * 0.71)
	var i0: = _clampi_human(int(floor((at.x - r + half) / _human_cell)))
	var i1: = _clampi_human(int(ceil((at.x + r + half) / _human_cell)))
	var j0: = _clampi_human(int(floor((at.z - r + half) / _human_cell)))
	var j1: = _clampi_human(int(ceil((at.z + r + half) / _human_cell)))
	var bi: = _clampi_human(int((at.x + half) / _human_cell))
	var bj: = _clampi_human(int((at.z + half) / _human_cell))

	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			var wx: = - half + (float(i) + 0.5) * _human_cell
			var wz: = - half + (float(j) + 0.5) * _human_cell
			var dx: = wx - at.x
			var dz: = wz - at.z
			var d: = sqrt(dx * dx + dz * dz)
			if d > r:
				continue
			var t: = 1.0 - d / r
			var s: = clampf(strength * t * t * 1.35, 0.0, 1.0)
			if i == bi and j == bj:
				s = maxf(s, strength)
			var old: = _human_img.get_pixel(i, j).r
			if old >= cap:
				continue
			_human_img.set_pixel(i, j, Color(minf(old + s, cap), 0.0, 0.0, 1.0))

















func _stamp(at: Vector3, dir: Vector3, width: float, strength: float, 
		cap: = 0.0, cleated: = true) -> void :















	var r: = maxf(width * 0.5, _cell * 0.71)
	var i0: = _clampi_cell(int(floor((at.x - r + half) / _cell)))
	var i1: = _clampi_cell(int(ceil((at.x + r + half) / _cell)))
	var j0: = _clampi_cell(int(floor((at.z - r + half) / _cell)))
	var j1: = _clampi_cell(int(ceil((at.z + r + half) / _cell)))
	var gx: = dir.x * 0.5 + 0.5
	var gy: = dir.z * 0.5 + 0.5
	var tread: = 1.0 if cleated else 0.0

	var bi: = _clampi_cell(int((at.x + half) / _cell))
	var bj: = _clampi_cell(int((at.z + half) / _cell))

	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			var wx: = - half + (float(i) + 0.5) * _cell
			var wz: = - half + (float(j) + 0.5) * _cell
			var dx: = wx - at.x
			var dz: = wz - at.z
			var d: = sqrt(dx * dx + dz * dz)
			if d > r:
				continue






			var t: = 1.0 - d / r
			var s: = clampf(strength * t * t * 1.35, 0.0, 1.0)











			if i == bi and j == bj:
				s = maxf(s, strength)
			var old: = _img.get_pixel(i, j)
			if cap > 0.0:




				if old.r >= cap:
					continue



				var write_gx: = old.g if not cleated and old.a > 0.2 else gx
				var write_gy: = old.b if not cleated and old.a > 0.2 else gy
				_img.set_pixel(i, j, Color(minf(old.r + s, cap), write_gx, write_gy, 
					maxf(old.a, tread)))
				continue
			if s <= old.r:




				if s > old.r * 0.55:
					_img.set_pixel(i, j, Color(old.r, gx, gy, 
						maxf(old.a, tread)))
				continue
			_img.set_pixel(i, j, Color(s, gx, gy, maxf(old.a, tread)))




func flush(delta: float) -> void :
	_flush_t -= delta
	if _flush_t > 0.0:
		return
	_flush_t = FLUSH_INTERVAL


	if _fine and _idle_frame < 0 and fine_texture != null:
		_next_upload_ms = 0
		_sync_fine(Rect2i(0, 0, _fgrid, _fgrid), 1 << 30)
	if ( not _dirty and not _human_dirty and not _fine_touched) or texture == null\
	or human_texture == null:
		return
	_fine_touched = false
	if _dirty:
		_dirty = false
		texture.update(_img)
	if _human_dirty:
		_human_dirty = false
		human_texture.update(_human_img)
	if _live:
		return



	_live = true
	for m in _mats:
		m.set_shader_parameter("track_active", 1.0)


func live() -> bool:
	return _live











func sample(at: Vector3) -> Color:
	if _img == null:
		return Color(0, 0.5, 0.5, 0)
	var i: = _clampi_cell(int((at.x + half) / _cell))
	var j: = _clampi_cell(int((at.z + half) / _cell))
	return _img.get_pixel(i, j)


func _clampi_cell(v: int) -> int:
	return clampi(v, 0, FIELD_N - 1)


func _clampi_human(v: int) -> int:
	return clampi(v, 0, HUMAN_FIELD_N - 1)












func _fine_capsule(a: Vector3, b: Vector3, r: float, strength: float, ch: int, 
		cap: float) -> void :
	if not _fine:
		return


	r = maxf(r, _ftexel * 0.71)
	var ax: = a.x + half
	var az: = a.z + half
	var bx: = b.x + half
	var bz: = b.z + half
	var lo_x: = minf(ax, bx) - r
	var hi_x: = maxf(ax, bx) + r
	var lo_z: = minf(az, bz) - r
	var hi_z: = maxf(az, bz) + r
	var tx0: = clampi(floori((lo_x - _ftexel) / _ftile), 0, _fgrid - 1)
	var tx1: = clampi(floori((hi_x + _ftexel) / _ftile), 0, _fgrid - 1)
	var tz0: = clampi(floori((lo_z - _ftexel) / _ftile), 0, _fgrid - 1)
	var tz1: = clampi(floori((hi_z + _ftexel) / _ftile), 0, _fgrid - 1)
	var abx: = bx - ax
	var abz: = bz - az
	var l2: = abx * abx + abz * abz
	var inv_l2: = 1.0 / l2 if l2 > 1e-10 else 0.0
	var capv: = clampf(cap, 0.0, 1.0)
	var mx: = (ax + bx) * 0.5
	var mz: = (az + bz) * 0.5
	for tz in range(tz0, tz1 + 1):
		for tx in range(tx0, tx1 + 1):
			var ox: = float(tx) * _ftile
			var oz: = float(tz) * _ftile

			var i0: = maxi(ceili((lo_x - ox) / _ftexel + 0.5), 0)
			var i1: = mini(floori((hi_x - ox) / _ftexel + 0.5), FINE_IMG - 1)
			var j0: = maxi(ceili((lo_z - oz) / _ftexel + 0.5), 0)
			var j1: = mini(floori((hi_z - oz) / _ftexel + 0.5), FINE_IMG - 1)
			if i0 > i1 or j0 > j1:
				continue
			var key: = Vector2i(tx, tz)
			var img: Image = (_fp if ch == 2 else _ft).get(key)
			if img == null:
				if ch == 2:
					img = Image.create(FINE_IMG, FINE_IMG, false, Image.FORMAT_R8)
					_fp[key] = img


					if not _ft.has(key):
						_ft[key] = Image.create(FINE_IMG, FINE_IMG, false, Image.FORMAT_RG8)
				else:
					img = Image.create(FINE_IMG, FINE_IMG, false, Image.FORMAT_RG8)
					_ft[key] = img
				_tiles_made += 1


			var ci: = roundi((mx - ox) / _ftexel + 0.5)
			var cj: = roundi((mz - oz) / _ftexel + 0.5)
			var wrote: = false
			for j in range(j0, j1 + 1):
				var pz: = oz + (float(j) - 0.5) * _ftexel
				for i in range(i0, i1 + 1):
					var px: = ox + (float(i) - 0.5) * _ftexel
					var qx: = px - ax
					var qz: = pz - az
					var t: = clampf((qx * abx + qz * abz) * inv_l2, 0.0, 1.0)
					var dx: = qx - abx * t
					var dz: = qz - abz * t
					var d: = sqrt(dx * dx + dz * dz)
					if d > r:
						continue


					var s: = strength * clampf((1.0 - d / r) * 1.6, 0.0, 1.0)
					if i == ci and j == cj:
						s = maxf(s, strength)
					var old: = img.get_pixel(i, j)

					var cur: = old.g if ch == 1 else old.r
					var v: = 0.0
					if capv > 0.0:
						if cur >= capv:
							continue
						v = minf(cur + s, capv)
					else:
						if s <= cur:
							continue
						v = s
					if ch == 1:
						img.set_pixel(i, j, Color(old.r, v, 0.0))
					else:
						img.set_pixel(i, j, Color(v, old.g, 0.0))
					wrote = true
			if wrote:
				if ch == 2:
					_fp_dirty[key] = true
				else:
					_ft_dirty[key] = true
				_fine_touched = true






func idle_step(cam: Camera3D) -> bool:
	if not _fine or fine_texture == null:
		return false
	_idle_frame = Engine.get_process_frames()
	return _sync_fine(_view_tiles(cam), FINE_BUDGET_US)



func _view_tiles(cam: Camera3D) -> Rect2i:
	var whole: = Rect2i(0, 0, _fgrid, _fgrid)
	if cam == null or not is_instance_valid(cam) or not cam.is_inside_tree():
		return whole
	var sz: Vector2 = cam.get_viewport().get_visible_rect().size
	var persp: = cam.projection == Camera3D.PROJECTION_PERSPECTIVE
	var lo: = Vector2(INF, INF)
	var hi: = Vector2( - INF, - INF)
	for s: Vector2 in [Vector2.ZERO, Vector2(sz.x, 0.0), sz, Vector2(0.0, sz.y), 
			sz * 0.5]:
		var o: = cam.project_ray_origin(s)
		var d: = cam.project_ray_normal(s)
		var p: = Vector3(o.x, 0.0, o.z)
		if d.y < -0.02:
			var t: = - o.y / d.y
			if persp:
				t = minf(t, FINE_VIEW_REACH)
			p = o + d * t
		else:

			var g: = Vector3(d.x, 0.0, d.z)
			if g.length_squared() > 1e-06:
				p += g.normalized() * FINE_VIEW_REACH
		lo = lo.min(Vector2(p.x, p.z))
		hi = hi.max(Vector2(p.x, p.z))
	lo -= Vector2.ONE * FINE_VIEW_MARGIN
	hi += Vector2.ONE * FINE_VIEW_MARGIN
	var t0: = Vector2i(clampi(floori((lo.x + half) / _ftile), 0, _fgrid - 1), 
		clampi(floori((lo.y + half) / _ftile), 0, _fgrid - 1))
	var t1: = Vector2i(clampi(floori((hi.x + half) / _ftile), 0, _fgrid - 1), 
		clampi(floori((hi.y + half) / _ftile), 0, _fgrid - 1))
	return Rect2i(t0, t1 - t0 + Vector2i.ONE)






func _sync_fine(view: Rect2i, budget_us: int) -> bool:
	var now: = SimClock.ms()
	var upload_due: = now >= _next_upload_ms\
	and ( not _ft_dirty.is_empty() or not _fp_dirty.is_empty())
	var fresh: = view != _last_view or _tiles_made != _last_made
	if not fresh and not upload_due:
		return false
	var t0: = Time.get_ticks_usec()
	var did: = false
	if fresh:
		var stalled: = false
		for tz in range(view.position.y, view.end.y):
			for tx in range(view.position.x, view.end.x):
				var key: = Vector2i(tx, tz)
				if _ft_layer.has(key) or not _ft.has(key):
					continue
				if Time.get_ticks_usec() - t0 > budget_us:
					stalled = true
					break
				var layer: = _take_layer(view)
				if layer < 0:
					break
				fine_texture.update_layer(_ft[key], layer)
				_ft_dirty.erase(key)


				var pitted: = _fp.has(key)
				if pitted:
					pit_texture.update_layer(_fp[key], layer)
					_fp_dirty.erase(key)
				_ft_layer[key] = layer
				_layer_key[layer] = key
				_page[(tz * _fgrid + tx) * 2] = layer + 1

				_page[(tz * _fgrid + tx) * 2 + 1] = 255 if pitted else 0
				_page_dirty = true
				did = true
			if stalled:
				break

		if not stalled:
			_last_view = view
			_last_made = _tiles_made


	if upload_due:
		_next_upload_ms = now + int(FLUSH_INTERVAL * 1000.0)
		for key: Vector2i in _ft_dirty.keys():
			if not _ft_layer.has(key):
				continue
			if Time.get_ticks_usec() - t0 > budget_us:
				break
			fine_texture.update_layer(_ft[key], _ft_layer[key])
			_ft_dirty.erase(key)
			did = true


		for key: Vector2i in _fp_dirty.keys():
			if not _ft_layer.has(key):
				continue
			if Time.get_ticks_usec() - t0 > budget_us:
				break
			pit_texture.update_layer(_fp[key], _ft_layer[key])
			_fp_dirty.erase(key)
			var pg: = (key.y * _fgrid + key.x) * 2 + 1
			if _page[pg] == 0:
				_page[pg] = 255
				_page_dirty = true
			did = true
	if _page_dirty:
		_page_dirty = false
		_page_img.set_data(_fgrid, _fgrid, false, Image.FORMAT_RG8, _page)
		page_texture.update(_page_img)
		did = true
	return did




func _take_layer(view: Rect2i) -> int:
	if not _free.is_empty():
		return _free.pop_back()
	var centre: = Vector2(view.get_center())
	var worst: = -1
	var worst_d: = -1.0
	for l in _layers:
		var k = _layer_key[l]
		if k == null or view.has_point(k):
			continue
		var d: = Vector2(k).distance_squared_to(centre)
		if d > worst_d:
			worst_d = d
			worst = l
	if worst < 0:
		return -1
	var gone: Vector2i = _layer_key[worst]
	_ft_layer.erase(gone)
	_page[(gone.y * _fgrid + gone.x) * 2] = 0
	_page[(gone.y * _fgrid + gone.x) * 2 + 1] = 0
	_page_dirty = true

	_ft_dirty[gone] = true
	if _fp.has(gone):
		_fp_dirty[gone] = true
	_layer_key[worst] = null
	return worst





func sample_fine(at: Vector3) -> Vector2:
	if not _fine:
		return Vector2.ZERO
	var mx: = at.x + half
	var mz: = at.z + half
	var tx: = floori(mx / _ftile)
	var tz: = floori(mz / _ftile)
	if tx < 0 or tz < 0 or tx >= _fgrid or tz >= _fgrid:
		return Vector2.ZERO
	var img: Image = _ft.get(Vector2i(tx, tz))
	if img == null:
		return Vector2.ZERO
	var i: = clampi(floori((mx - float(tx) * _ftile) / _ftexel) + 1, 0, FINE_IMG - 1)
	var j: = clampi(floori((mz - float(tz) * _ftile) / _ftexel) + 1, 0, FINE_IMG - 1)
	var c: = img.get_pixel(i, j)
	return Vector2(c.r, c.g)




func sample_pit(at: Vector3) -> float:
	if not _fine:
		return 0.0
	var mx: = at.x + half
	var mz: = at.z + half
	var tx: = floori(mx / _ftile)
	var tz: = floori(mz / _ftile)
	if tx < 0 or tz < 0 or tx >= _fgrid or tz >= _fgrid:
		return 0.0
	var img: Image = _fp.get(Vector2i(tx, tz))
	if img == null:
		return 0.0
	var i: = clampi(floori((mx - float(tx) * _ftile) / _ftexel) + 1, 0, FINE_IMG - 1)
	var j: = clampi(floori((mz - float(tz) * _ftile) / _ftexel) + 1, 0, FINE_IMG - 1)
	return img.get_pixel(i, j).r




func pit_paged(at: Vector3) -> bool:
	if not _fine:
		return false
	var tx: = floori((at.x + half) / _ftile)
	var tz: = floori((at.z + half) / _ftile)
	if tx < 0 or tz < 0 or tx >= _fgrid or tz >= _fgrid:
		return false
	return _page[(tz * _fgrid + tx) * 2 + 1] != 0


func pit_tiles() -> int:
	return _fp.size()



func fine_on() -> bool:
	return _fine


func fine_texel() -> float:
	return _ftexel


func fine_tile_m() -> float:
	return _ftile


func fine_tiles() -> int:
	return _ft.size()


func fine_paged() -> int:
	return _ft_layer.size()




func fine_page_of(at: Vector3) -> int:
	if not _fine:
		return -1
	var tx: = floori((at.x + half) / _ftile)
	var tz: = floori((at.z + half) / _ftile)
	if tx < 0 or tz < 0 or tx >= _fgrid or tz >= _fgrid:
		return -1
	return int(_page[(tz * _fgrid + tx) * 2]) - 1
