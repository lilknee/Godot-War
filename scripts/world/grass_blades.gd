class_name GrassBlades
extends Node3D


















































const S0: = 0.085

const ROWS: = 48


const Z0: = 8.0







const ZK: = 40.0






const AUTUMN_ZK: = 40.0

const FADE: = Vector2(100.0, 140.0)

const TOP: = 9

const BLADES: = 3

const BLADE_ROWS: = [0.0, 0.5]



const MARGIN_BOTTOM: = 3.6
const MARGIN_SIDE: = 0.7
const MARGIN_TOP: = 0.3

const RETIRE_FRAMES: = 5


const PARK: = Vector3(0.0, -10000.0, 0.0)

const KEEP_M: = 1.0

const REAL_AUTUMN: = preload("res://scripts/world/real_autumn.gd")
const REAL_EAST: = preload("res://scripts/world/real_east.gd")





const SNOW_S0: = 0.16
const SNOW_BLADES: = 6






const SNOW_Z0: = 15.0

const SNOW_Z0_OLD: = 10.0


static var off: bool = UserArgs.args.has("--nograssblades")

static var snow_off: bool = UserArgs.args.has("--nosnowgrass")


static var old_keep: bool = UserArgs.args.has("--oldgrasskeep")

static var old_trench: bool = UserArgs.args.has("--oldgrasstrench")


static var old_water: bool = UserArgs.args.has("--oldgrasswater")

static var snow_old_patches: bool = UserArgs.args.has("--oldsnowpatches")

static var _debug: bool = UserArgs.args.has("--grassbladesdebug") or UserArgs.args.has("--grassbladesdebug=2")

static var _tuft: ArrayMesh = null
static var _snow_tuft: ArrayMesh = null

var _proc: ShaderMaterial = null
var _draw: ShaderMaterial = null

var _cells: Array[GPUParticles3D] = []
var _free: Array[GPUParticles3D] = []
var _live: = {}
var _retire: Array = []


var _pending: Array[GPUParticles3D] = []
var _level: = -1
var _key: = PackedFloat32Array()
var _peak: = 0


var _s0: = S0
var _mesh: ArrayMesh = null
var _z0: = Z0

var _zk: = ZK


const COPY: = ["canopy_albedo", "canopy_metres", "canopy_lush_tint", "canopy_dry_tint", "canopy_dry", "canopy_dry_scale", 
	"canopy_dry_soft", "canopy_short", "canopy_short_scale", "canopy_short_soft", "canopy_shock", "canopy_rank", 
	"canopy_rank_half", "canopy_rank_band", "deck_tint", "deck_brightness", "deck_warmth", "deck_saturation", 
	"deck_contrast", "deck_pivot", "deck_gamma", "map_half", "road_range", "road_half_w", "trench_range", 
	"farm_fallow_cover", "farm_headland", "farm_plough_cover", "farm_stubble_cover", "farm_shoots_cover", 
	"farm_sunflower_cover", "farm_scorch_cover", "canopy_aerial_on", "canopy_aerial", "canopy_aerial_metres", 
	"canopy_aerial_offset", "canopy_aerial_dry", "canopy_aerial_near", 

	"trench_reach", "trench_soft", "trench_wobble", "trench_wobble_scale", "trench_hold"]



static func wanted(skin: GroundStyle) -> bool:
	return not off and skin != null and (REAL_AUTUMN.ground_on(skin.style) or snow_wanted(skin))





static func snow_wanted(skin: GroundStyle) -> bool:
	return not snow_off and skin != null and REAL_EAST.on and skin._east()\
	and RenderingServer.get_current_rendering_method() != "gl_compatibility"


static var _snow_place: Shader = null
static var _snow_place_towns: Shader = null



static func snow_place_shader() -> Shader:


	if EastTowns.active():
		if _snow_place_towns == null:
			var tc: = (load("res://shaders/grass_tuft_place.gdshader") as Shader).code
			var tl: = tc.find("\n", tc.find(";", tc.find("render_mode")))
			_snow_place_towns = Shader.new()
			_snow_place_towns.code = tc.substr(0, tl + 1) + "#define SNOW_TUFTS\n#define EAST_TOWNS\n" + tc.substr(tl + 1)
		return _snow_place_towns
	if _snow_place == null:
		var code: = (load("res://shaders/grass_tuft_place.gdshader") as Shader).code
		var nl: = code.find("\n", code.find(";", code.find("render_mode")))
		_snow_place = Shader.new()
		_snow_place.code = code.substr(0, nl + 1) + "#define SNOW_TUFTS\n" + code.substr(nl + 1)
	return _snow_place




const SNOW_COPY: = ["sand_albedo", "ground_albedo", "sand_metres", "sand_turn", "ground_metres", "slabs", "sand_cover", 
	"sand_softness", "east_cov_lo", "east_cov_hi", "east_cov_far", "east_cov_lod", "east_cov_fine", "east_even", 
	"east_even_scale", "east_town_c", "east_town_r", "east_towns", "east_towns_n", "east_smooth", "east_smooth_lo", 
	"east_smooth_soft", 
	"east_smooth_cover", "east_plain", "east_plain_from", "east_plain_to", "east_alt", "east_alt_turn", "east_alt_size", 
	"east_alt_scale", "east_alt_soft", "east_path_sdf", "east_path_on", "east_path_range", "east_path_w", 
	"east_fence_drift", "east_fence_reach"]



const SNOW_PLACE: = {"tuft_height": Vector3(0.55, 0.9, 1.25), "tuft_height_over": 1.5, "tuft_over_cut": 0.72, 
	"tuft_height_cap": 1.8, "tuft_area_m": 38.0, "tuft_clump_m": 1.2, "tuft_clump_thin": 0.2, "tuft_bare": 0.06, 
	"tuft_width": 0.013, "snow_tuft_keep": Vector3(0.8, 0.25, 0.55)}

const SNOW_DRAW: = {"blade_lush_root": Color(0.42, 0.35, 0.22), "blade_lush_tip": Color(0.76, 0.68, 0.52), 
	"blade_dry_root": Color(0.48, 0.38, 0.22), "blade_dry_tip": Color(0.93, 0.82, 0.58), 
	"blade_tip_tint": Color(1.06, 1.02, 0.9), "blade_own": 0.86, "blade_vary": 0.28, "blade_root_dark": 0.7, 
	"blade_tip_light": 1.35, "blade_lean": 0.42, "blade_breeze": 0.26, "blade_gust_m": 14.0, "blade_gust_speed": 4.5, 
	"tuft_spread": 0.18, "blade_px_min": 1.5}



func setup(arena: Arena, skin: GroundStyle) -> void :
	var half: float = maxf(float(skin.mat_ground.get_shader_parameter("map_half")), 100.0) + 60.0
	var keep: = _build_keep(arena, half)

	var snow: = not REAL_AUTUMN.ground_on(skin.style) and snow_wanted(skin)
	_s0 = SNOW_S0 if snow else S0
	_z0 = (SNOW_Z0_OLD if snow_old_patches else SNOW_Z0) if snow else Z0
	_zk = ZK if snow else autumn_zk()
	if not snow and _zk != AUTUMN_ZK:
		print("[grassblades] tuft_zk %.1f (--tuftzk)" % _zk)
	_proc = ShaderMaterial.new()
	_proc.shader = snow_place_shader() if snow else load("res://shaders/grass_tuft_place.gdshader")
	_draw = ShaderMaterial.new()
	_draw.shader = load("res://shaders/grass_blades.gdshader")
	for m: ShaderMaterial in [_proc, _draw]:
		for k: String in COPY:
			var v: Variant = skin.mat_ground.get_shader_parameter(k)
			if v != null:
				m.set_shader_parameter(k, v)
		if _debug:
			m.set_shader_parameter("blade_debug", 2.0 if UserArgs.args.has("--grassbladesdebug=2") else 1.0)
	if snow:
		for k: String in SNOW_COPY:
			var v: Variant = skin.mat_ground.get_shader_parameter(k)
			if v != null:
				_proc.set_shader_parameter(k, v)
		for k: String in SNOW_PLACE:
			_proc.set_shader_parameter(k, SNOW_PLACE[k])
		for k: String in SNOW_DRAW:
			_draw.set_shader_parameter(k, SNOW_DRAW[k])
		_proc.set_shader_parameter("snow_tuft_sections", 0.0 if snow_old_patches else 1.0)
	_proc.set_shader_parameter("tuft_runs", 0.0 if old_trench else 1.0)
	_proc.set_shader_parameter("tuft_rows", ROWS)
	_proc.set_shader_parameter("tuft_s0", _s0)
	_proc.set_shader_parameter("tuft_top", TOP)
	_proc.set_shader_parameter("blade_keep", keep)
	_proc.set_shader_parameter("blade_keep_half", half)


	var low: = _build_low(arena, half) if not old_water else null
	_proc.set_shader_parameter("blade_low_on", 1.0 if low != null else 0.0)
	if low != null:
		_proc.set_shader_parameter("blade_low", low)
		_proc.set_shader_parameter("blade_low_range", LOW_RANGE)
		_proc.set_shader_parameter("blade_wet", - WaterNet.WATER_Y)

		if snow:
			_proc.set_shader_parameter("tuft_marsh", Vector3(0.92, 1.3, 0.0))
	_draw.set_shader_parameter("tuft_z0", _z0)
	_draw.set_shader_parameter("tuft_zk", _zk)
	_draw.set_shader_parameter("tuft_fade", FADE)
	if snow:


		_draw.set_shader_parameter("wind_dir", Weather.dir())
		_draw.set_shader_parameter("wind_amount", 0.0)
	else:
		Weather.bind(_draw)
	arena.bind_deck_fields(_proc)
	_mesh = snow_tuft_mesh() if snow else tuft_mesh()
	var paths: Variant = skin.mat_ground.get_shader_parameter("east_path_on")
	print("[grassblades] tufts of %d blades, %.3f m apart at the closest zoom, %d a cell, levels 0-%d, gone by zoom %.0f%s"
		%[SNOW_BLADES if snow else BLADES, _s0, ROWS * ROWS, TOP, FADE.y, (" -- REALISTIC EAST SNOW's dead grass (footpaths %s)"
		%("on" if paths != null and float(paths) > 0.5 else "off")) if snow else ""])




func snow_sections(on: bool) -> void :
	if _proc == null or _draw == null:
		return
	_z0 = SNOW_Z0 if on else SNOW_Z0_OLD
	_draw.set_shader_parameter("tuft_z0", _z0)
	_proc.set_shader_parameter("snow_tuft_sections", 1.0 if on else 0.0)
	_put_all_away(false)
	_level = -1
	_key = PackedFloat32Array()



func blade_materials() -> Array[ShaderMaterial]:
	var out: Array[ShaderMaterial] = []
	if _proc != null:
		out.append(_proc)
		out.append(_draw)
	return out



func set_zoom(_zoom: float) -> void :
	pass




func follow(_pivot: Vector3, _zoom: float) -> void :
	if _proc == null or not is_inside_tree():
		return
	_age_retired()
	if not _pending.is_empty():
		for n: GPUParticles3D in _pending:
			n.restart(true)
		_pending.clear()
	var cam: = get_viewport().get_camera_3d()
	if cam == null:
		return
	var vp: = get_viewport().get_visible_rect().size
	if vp.x < 2.0 or vp.y < 2.0:
		return
	var xf: = cam.global_transform

	var key: = PackedFloat32Array([snappedf(xf.origin.x, 0.5), snappedf(xf.origin.y, 0.5), snappedf(xf.origin.z, 0.5), 
		snappedf(cam.size, cam.size * 0.01), snappedf(xf.basis.z.x, 0.0005), snappedf(xf.basis.z.z, 0.0005), vp.x, vp.y, 
		1.0 if visible else 0.0])
	if key == _key:
		return
	_key = key
	var zoom: = cam.size
	if zoom >= FADE.y or not visible or cam.projection != Camera3D.PROJECTION_ORTHOGONAL:
		_put_all_away(false)
		_level = -1
		return
	var level: = _level_for(zoom)
	if level != _level:
		_put_all_away(true)
		_level = level
		_proc.set_shader_parameter("tuft_level", level)
		if _debug:
			print("[grassblades] zoom %.1f -> level %d" % [zoom, level])
	var cx: = float(ROWS * (1 << ((level + 1) >> 1))) * _s0
	var cz: = float(ROWS * (1 << (level >> 1))) * _s0

	var fp: = _footprint(cam, vp)
	if fp.is_empty():
		return
	var c: Vector2 = fp[0]
	var ra: Vector2 = fp[1]
	var ub: Vector2 = fp[2]
	var u: = ra.normalized()
	var v: = ub.normalized()

	c -= v * (MARGIN_BOTTOM - MARGIN_TOP) * 0.5
	var a: = ra.length() + MARGIN_SIDE
	var b: = ub.length() + (MARGIN_BOTTOM + MARGIN_TOP) * 0.5
	var ex: = a * absf(u.x) + b * absf(v.x)
	var ez: = a * absf(u.y) + b * absf(v.y)
	var i0: = floori((c.x - ex) / cx)
	var i1: = floori((c.x + ex) / cx)
	var j0: = floori((c.y - ez) / cz)
	var j1: = floori((c.y + ez) / cz)
	if (i1 - i0 + 1) * (j1 - j0 + 1) > 900:
		return
	var hx: = cx * 0.5
	var hz: = cz * 0.5
	var want: = {}
	for i in range(i0, i1 + 1):
		for j in range(j0, j1 + 1):
			var rc: = Vector2((float(i) + 0.5) * cx, (float(j) + 0.5) * cz) - c
			if absf(rc.dot(u)) > a + hx * absf(u.x) + hz * absf(u.y):
				continue
			if absf(rc.dot(v)) > b + hx * absf(v.x) + hz * absf(v.y):
				continue
			want[Vector2i(i, j)] = true
	for kk: Vector2i in _live.keys():
		if not want.has(kk):
			_put_away(_live[kk])
			_live.erase(kk)
	for kk: Vector2i in want:
		if _live.has(kk):
			continue
		var n: = _take()
		n.global_position = Vector3(float(kk.x) * cx, 0.0, float(kk.y) * cz)

		n.visibility_aabb = AABB(Vector3(-1.5, -2.9, -1.5), Vector3(cx + 3.0, 5.4, cz + 3.0))
		_pending.append(n)
		_live[kk] = n
	if _live.size() > _peak:
		_peak = _live.size()
		if _debug:
			print("[grassblades] %d cells laid (level %d, %.1f x %.1f m), %d made" % [_peak, level, cx, cz, _cells.size()])





func _level_for(zoom: float) -> int:
	var share: = share_at(zoom, _z0, _zk)
	var want: = clampi(int(floor( - log(share) / log(2.0) + 0.0001)), 0, TOP)
	if _level >= 0 and want != _level:
		var lo: = pow(2.0, - float(_level + 1)) * 0.97
		var hi: = pow(2.0, - float(_level)) * 1.03
		if share > lo and share < hi:
			return _level
	return want




static func share_at(zoom: float, z0: = Z0, zk: = ZK) -> float:
	var z: = maxf(zoom, 0.001)
	if z >= zk:
		return minf(1.0, (z0 * z0) / (z * z))
	return minf(1.0, (z0 * z0) / (zk * zk) * (zk / z))



static func autumn_zk() -> float:
	for a: String in UserArgs.args:
		if a.begins_with("--tuftzk="):
			var v: = a.substr(9).to_float()
			if v > 1.0:
				return v
	return AUTUMN_ZK




func _footprint(cam: Camera3D, vp: Vector2) -> Array:
	var out: = []
	for s: Vector2 in [vp * 0.5, Vector2(vp.x, vp.y * 0.5), Vector2(vp.x * 0.5, 0.0)]:
		var o: = cam.project_ray_origin(s)
		var d: = cam.project_ray_normal(s)
		if absf(d.y) < 0.0001:
			return []
		var t: = - o.y / d.y
		out.append(Vector2(o.x + d.x * t, o.z + d.z * t))
	return [out[0], (out[1] as Vector2) - (out[0] as Vector2), (out[2] as Vector2) - (out[0] as Vector2)]


func _take() -> GPUParticles3D:
	if not _free.is_empty():
		return _free.pop_back()
	var n: = GPUParticles3D.new()
	n.name = "Cell%d" % _cells.size()
	n.amount = ROWS * ROWS

	n.lifetime = 3600.0
	n.explosiveness = 1.0
	n.one_shot = false

	n.fixed_fps = 10
	n.interpolate = false
	n.fract_delta = false
	n.preprocess = 0.1
	n.local_coords = false
	n.draw_order = GPUParticles3D.DRAW_ORDER_INDEX
	n.use_fixed_seed = true
	n.seed = 1
	n.process_material = _proc
	n.draw_pass_1 = _mesh if _mesh != null else tuft_mesh()
	n.material_override = _draw
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	n.position = PARK
	add_child(n)
	n.emitting = true
	_cells.append(n)
	return n


func _put_away(n: GPUParticles3D) -> void :
	n.global_position = PARK
	_free.append(n)



func _put_all_away(later: bool) -> void :
	for kk: Vector2i in _live.keys():
		var n: GPUParticles3D = _live[kk]
		if later:
			_retire.append([n, RETIRE_FRAMES])
		else:
			_put_away(n)
	_live.clear()
	if not later:
		for r: Array in _retire:
			_put_away(r[0])
		_retire.clear()


func _age_retired() -> void :
	if _retire.is_empty():
		return
	var keep: Array = []
	for r: Array in _retire:
		r[1] = int(r[1]) - 1
		if int(r[1]) <= 0:
			_put_away(r[0])
		else:
			keep.append(r)
	_retire = keep




func _build_keep(arena: Arena, half: float) -> ImageTexture:
	var px: = clampi(int(ceil(half * 2.0 / KEEP_M)), 16, 4096)
	var img: = Image.create(px, px, false, Image.FORMAT_L8)
	var to_px: = float(px) / (half * 2.0)
	var n: = 0
	var rects: Array = []
	for b in arena.buildings:
		if typeof(b) == TYPE_DICTIONARY and (b as Dictionary).has("center") and (b as Dictionary).has("size"):
			rects.append([b["center"], b["size"], 0.6])
		elif not old_keep and b is BuildingGen.Building:



			var bw: Array = (b as BuildingGen.Building).wings
			if bw.is_empty():
				bw = [(b as BuildingGen.Building).rect]
			for w: Rect2 in bw:
				if w.size.x > 0.0 and w.size.y > 0.0:
					rects.append([Vector3(w.get_center().x, 0.0, w.get_center().y), Vector3(w.size.x, 0.0, w.size.y), 0.35])
	for b: Dictionary in arena.boxes:
		var s: Vector3 = b.get("size", Vector3.ZERO)
		var c0: Vector3 = b.get("center", Vector3.ZERO)



		if s.y >= 0.45 and s.x * s.z >= 0.5 and c0.y < 1.5 and c0.y + s.y > 0.3 and maxf(s.x, s.z) < 60.0:
			rects.append([c0, s, 0.25])
	for r: Array in rects:
		var c: Vector3 = r[0]
		var s: Vector3 = r[1]
		var pad: float = r[2]
		var x0: = clampi(int(floor((c.x - s.x * 0.5 - pad + half) * to_px)), 0, px - 1)
		var z0: = clampi(int(floor((c.z - s.z * 0.5 - pad + half) * to_px)), 0, px - 1)
		var x1: = clampi(int(ceil((c.x + s.x * 0.5 + pad + half) * to_px)), 0, px)
		var z1: = clampi(int(ceil((c.z + s.z * 0.5 + pad + half) * to_px)), 0, px)
		if x1 > x0 and z1 > z0:
			img.fill_rect(Rect2i(x0, z0, x1 - x0, z1 - z0), Color(1, 1, 1))
			n += 1


	if not old_water:
		n += _bridge_keep(arena, img, half, to_px)

	var lit: = 0
	var data: = img.get_data()
	for i in range(0, data.size(), 61):
		if data[i] > 127:
			lit += 1
	var share: = float(lit) / maxf(float(data.size()) / 61.0, 1.0)
	print("[grassblades] %d footprints kept clear (%d px map, %.1f%% of it)" % [n, px, share * 100.0])
	if share > 0.2:
		push_warning("GrassBlades: the building map covers %.0f%% of the map" % (share * 100.0))
	_keep_img = img
	_keep_half = half
	_keep_tex = ImageTexture.create_from_image(img)
	return _keep_tex



var _keep_img: Image = null
var _keep_tex: ImageTexture = null
var _keep_half: = 0.0






func keep_bridge(b) -> void :
	if old_water or _keep_img == null or _keep_tex == null or b == null or not bool(b.get("built")):
		return
	var to_px: = float(_keep_img.get_width()) / (_keep_half * 2.0)
	if _span_keep(b, _keep_img, _keep_half, to_px):
		_keep_tex.update(_keep_img)
		_put_all_away(false)






const BRIDGE_PAST: = 1.6
const BRIDGE_SIDE: = 1.1


func _bridge_keep(arena: Arena, img: Image, half: float, to_px: float) -> int:
	var n: = 0
	for b in arena.bridges:
		if _span_keep(b, img, half, to_px):
			n += 1
	return n



func _span_keep(b, img: Image, half: float, to_px: float) -> bool:
	if b == null or not bool(b.get("built")):
		return false
	var px: = img.get_width()
	var o: Vector3 = b.origin
	var ax: = Vector2(b.ax.x, b.ax.z).normalized()
	var sd: = Vector2( - ax.y, ax.x)
	var along: float = float(b.ramp_end()) + BRIDGE_PAST
	var across: float = float(b.deck_w) * 0.5 + BRIDGE_SIDE
	var c: = Vector2(o.x, o.z)
	var reach: = along * absf(ax.x) + across * absf(sd.x)
	var reach_z: = along * absf(ax.y) + across * absf(sd.y)
	var x0: = clampi(int(floor((c.x - reach + half) * to_px)), 0, px - 1)
	var x1: = clampi(int(ceil((c.x + reach + half) * to_px)), 0, px - 1)
	var z0: = clampi(int(floor((c.y - reach_z + half) * to_px)), 0, px - 1)
	var z1: = clampi(int(ceil((c.y + reach_z + half) * to_px)), 0, px - 1)
	for iz in range(z0, z1 + 1):
		for ix in range(x0, x1 + 1):
			var d: = Vector2((float(ix) + 0.5) / to_px - half, (float(iz) + 0.5) / to_px - half) - c
			if absf(d.dot(ax)) <= along and absf(d.dot(sd)) <= across:
				img.set_pixel(ix, iz, Color(1, 1, 1))
	return true






const LOW_RANGE: = 3.0


func _build_low(arena: Arena, half: float) -> ImageTexture:
	var water = arena.get("water")
	if water == null or not (water as WaterNet).has_water():
		return null
	var wn: = water as WaterNet
	var px: = clampi(int(ceil(half * 2.0 / KEEP_M)), 16, 4096)
	var data: = PackedByteArray()
	data.resize(px * px)
	var to_px: = float(px) / (half * 2.0)
	var lit: = 0

	var pad: = WaterNet.BANK_RUN + WaterNet.LIP + 2.0
	for hole: Rect2 in wn.deck_holes():
		var r: = hole.grow(pad)
		var x0: = clampi(int(floor((r.position.x + half) * to_px)), 0, px - 1)
		var x1: = clampi(int(ceil((r.end.x + half) * to_px)), 0, px - 1)
		var z0: = clampi(int(floor((r.position.y + half) * to_px)), 0, px - 1)
		var z1: = clampi(int(ceil((r.end.y + half) * to_px)), 0, px - 1)
		for iz in range(z0, z1 + 1):
			var row: = iz * px
			for ix in range(x0, x1 + 1):
				if data[row + ix] != 0:
					continue
				var p: = Vector2((float(ix) + 0.5) / to_px - half, (float(iz) + 0.5) / to_px - half)
				var e: = wn.edge_at(p)
				if e > pad:
					continue
				var y: = wn.ground_y(p)
				if y >= 0.0:
					continue
				data[row + ix] = clampi(int(round( - y / LOW_RANGE * 255.0)), 1, 255)
				lit += 1
	print("[grassblades] the river's ground under the deck: %d px of %d" % [lit, px * px])
	if lit == 0:
		return null
	return ImageTexture.create_from_image(Image.create_from_data(px, px, false, Image.FORMAT_L8, data))





static func tuft_mesh() -> ArrayMesh:
	if _tuft == null:
		_tuft = _blades_mesh(BLADES)
	return _tuft




static func snow_tuft_mesh() -> ArrayMesh:
	if _snow_tuft == null:
		_snow_tuft = _blades_mesh(SNOW_BLADES)
	return _snow_tuft


static func _blades_mesh(blades: int) -> ArrayMesh:
	var verts: = PackedVector3Array()
	var norms: = PackedVector3Array()
	var cols: = PackedColorArray()
	var idx: = PackedInt32Array()
	for bl in blades:
		var base: = verts.size()
		for t: float in BLADE_ROWS:
			for sx: float in [-0.5, 0.5]:
				verts.append(Vector3(sx, t, float(bl)))
				norms.append(Vector3(0.0, 0.0, 1.0))
				cols.append(Color.WHITE)
		verts.append(Vector3(0.0, 1.0, float(bl)))
		norms.append(Vector3(0.0, 0.0, 1.0))
		cols.append(Color.WHITE)
		for k in BLADE_ROWS.size() - 1:
			var i0: = base + k * 2
			idx.append_array(PackedInt32Array([i0, i0 + 1, i0 + 2, i0 + 1, i0 + 3, i0 + 2]))
		var top: = base + (BLADE_ROWS.size() - 1) * 2
		idx.append_array(PackedInt32Array([top, top + 1, base + BLADE_ROWS.size() * 2]))
	var arrays: = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = idx
	var mesh: = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.custom_aabb = AABB(Vector3(-2.0, -0.5, -2.0), Vector3(4.0, 3.0, 4.0))
	return mesh
