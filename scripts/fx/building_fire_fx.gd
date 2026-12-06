class_name BuildingFireFX
extends Node3D

















































const DIR: = "res://Assets/Explosions/fire/"
const HALF_DIR: = "res://Assets/FX half/Explosions/fire/"
const SHADER: = preload("res://shaders/building_fire.gdshader")
const FAMILY: = {"WN": "fire_window", "RF": "fire_roof", "BN": "fire_barn"}

const COPIES: = 32

const HAND_OVER: = 1.2

const DOUSE: = 0.7

const WINDOW_PARTS: = ["WN4", "WN5"]

const RICH: = ["WN5"]

const CATCH_REACH: = 4.0

const WALL_PAD: = 1.5

const CHANCE_DIRECT: = 0.5
const CHANCE_SHELL: = 0.35

const BURN_MIN: = 60.0
const BURN_MAX: = 180.0

const MAX_BURNING: = 24

static var on: bool = not UserArgs.args.has("--nobuildingfire")
static var chance_pin: float = _arg_f("--bfchance=", -1.0)
static var log_on: bool = UserArgs.args.has("--log")
static var flow_on: bool = not UserArgs.args.has("--noplateflow")


static var lit: = 0
static var keep: = false
static var kept: Array = []

static var doused: Array = []


class Part:
	var meta: Dictionary
	var mm: MultiMesh
	var mmi: MultiMeshInstance3D
	var free: Array[int] = []
	var live: = 0
	var loop0: = 0.0
	var loop1: = 8.0
	var out_s: = 60.0



var style: = "snow"

var map_style: = ""
var half: = false


var threaded: = false

var enabled: = false


var raw_dir: = ""

var _deal = null

var _parts: = {}

var _want: = {}

var _tex: = {}

var _bad: = {}

var _fires: Array[Dictionary] = []
var _next_id: = 1

var _metas: = {}

var _warm: MultiMeshInstance3D = null


func _init() -> void :
	name = "BuildingFire"


func _ready() -> void :
	set_process(false)
	if on and _warm == null:
		_warm = MultiMeshInstance3D.new()
		_warm.name = "BuildingFire_warm"
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		var quad: = QuadMesh.new()
		quad.size = Vector2.ONE
		mm.mesh = quad
		mm.instance_count = 1
		mm.set_instance_custom_data(0, Color(0.0, 0.0, 0.0, 0.0))
		_warm.multimesh = mm
		var mat: = ShaderMaterial.new()
		mat.shader = SHADER
		_warm.material_override = mat
		_warm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_warm.visible = false
		add_child(_warm)


static func _arg_f(prefix: String, fallback: float) -> float:
	for a: String in UserArgs.args:
		if a.begins_with(prefix):
			return clampf(float(a.substr(prefix.length())), 0.0, 1.0)
	return fallback




func set_style(s: String) -> bool:
	release()
	map_style = s
	threaded = true
	if not on or s == "":
		return false
	half = FxSheets.half
	style = s
	if not _has_style(s):
		var from: = ExplosionFX.lender(s)
		if from == "" or not _has_style(from):
			return false
		style = from
	_metas.clear()
	var deal: Array[String] = []
	for wp: String in WINDOW_PARTS:
		if half and RICH.has(wp):
			continue
		if not meta_of(wp).is_empty():
			deal.append(wp)
	_deal = deal
	enabled = not deal.is_empty()
	return enabled


func _has_style(s: String) -> bool:
	for wp: String in WINDOW_PARTS:
		if FileAccess.file_exists(DIR + "%s_%s_%s.json" % [FAMILY.get(wp.substr(0, 2), "fire"), wp.substr(2), s]):
			return true
	return false



func release() -> void :
	clear()

	for path: String in _tex:
		if _tex[path] == null and ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_LOADED:
			ResourceLoader.load_threaded_get(path)
	for k: String in _parts:
		var p: Part = _parts[k]
		if is_instance_valid(p.mmi):
			p.mmi.queue_free()
	_parts.clear()
	_want.clear()
	_tex.clear()
	_bad.clear()
	_metas.clear()
	_deal = null
	enabled = false



func clear() -> void :
	for f: Dictionary in _fires:
		_free_copies(f)
	_fires.clear()
	kept.clear()
	set_process(false)


func atlas_name(part: String) -> String:
	return "%s_%s_%s" % [FAMILY.get(part.substr(0, 2), "fire"), part.substr(2), style]


func meta_of(part: String) -> Dictionary:
	if _metas.has(part):
		return _metas[part]
	var path: = _dir() + atlas_name(part) + ".json"
	if not FileAccess.file_exists(path):
		_metas[part] = {}
		return {}
	var meta = JSON.parse_string(FileAccess.get_file_as_string(path))
	_metas[part] = meta if meta is Dictionary else {}
	return _metas[part]


func _dir() -> String:
	return raw_dir.path_join("") if raw_dir != "" else (HALF_DIR if half else DIR)




func _has_tex(path: String) -> bool:
	return FileAccess.file_exists(path) if raw_dir != "" else ResourceLoader.exists(path)



func _side_paths(part: String, ti: int) -> PackedStringArray:
	var meta: = meta_of(part)
	var out: = PackedStringArray()
	if meta.is_empty() or ti >= (meta.get("takes", []) as Array).size():
		return out
	var base: = _dir() + String(meta.takes[ti].atlas)
	out.append(base + ".png")
	if _has_tex(base + "_depth.png"):
		out.append(base + "_depth.png")
	if flow_on and meta.has("flow_m") and _has_tex(base + "_flow.png"):
		out.append(base + "_flow.png")
	return out



func _request(part: String, ti: int) -> bool:
	var key: = "%s:%d" % [part, ti]
	if _parts.has(key) or _want.has(key):
		return true
	var paths: = _side_paths(part, ti)
	if paths.is_empty():
		return false
	for p: String in paths:
		if not _tex.has(p):
			ResourceLoader.load_threaded_request(p)
			_tex[p] = null
	_want[key] = [part, ti, paths]
	return true



func _arrived(key: String) -> bool:
	if _bad.has(key):
		return false
	for p: String in _want[key][2]:
		if _tex.get(p) != null:
			continue
		var st: = ResourceLoader.load_threaded_get_status(p)
		if st == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return false
		if st != ResourceLoader.THREAD_LOAD_LOADED:
			_bad[key] = true
			push_warning("BuildingFireFX: %s did not load" % p)
			return false
		_tex[p] = ResourceLoader.load_threaded_get(p)
	return true




func warm_one() -> bool:
	if _want.is_empty():
		return false
	for key: String in _want.keys():
		if _bad.has(key):
			_want.erase(key)
			_drop_pending(key)
			continue
		if not _arrived(key):
			continue
		var w: Array = _want[key]
		_want.erase(key)
		if not load_side(String(w[0]), int(w[1])):
			_drop_pending(key)
			return true
		var p: Part = _parts[key]
		var full: Array[Dictionary] = []
		for f: Dictionary in _fires:
			if f.pending and f.part == key:
				if p.free.size() < 2:
					full.append(f)
					continue
				_take_copies(f, p)
		for f: Dictionary in full:
			_fires.erase(f)
		return true
	return false


func _drop_pending(key: String) -> void :
	for k in range(_fires.size() - 1, -1, -1):
		if _fires[k].pending and _fires[k].part == key:
			_fires.remove_at(k)




func load_side(part: String, ti: int) -> bool:
	var key: = "%s:%d" % [part, ti]
	if _parts.has(key):
		return true
	var meta: = meta_of(part)
	if meta.is_empty() or ti >= (meta.get("takes", []) as Array).size():
		return false
	var tk: Dictionary = meta.takes[ti]
	var base: = _dir() + String(tk.atlas)
	var sheet: = _tex_of(base + ".png", true)
	if sheet == null:
		return false
	var mat: = ShaderMaterial.new()
	mat.shader = SHADER
	mat.set_shader_parameter("sheet", sheet)
	var depth: = _tex_of(base + "_depth.png", false) if _has_tex(base + "_depth.png") else null
	if depth != null:
		mat.set_shader_parameter("depth_sheet", depth)
	mat.set_shader_parameter("grid", Vector2(float(meta.cols), float(meta.rows)))
	mat.set_shader_parameter("cell_px", float(meta.cell))
	mat.set_shader_parameter("frames", float(meta.frames))
	var times: = PackedFloat32Array()
	for t: Variant in meta.times:
		times.append(float(t))
	times.resize(256)
	mat.set_shader_parameter("times", times)

	if flow_on and meta.has("flow_m") and _has_tex(base + "_flow.png"):
		var flow: = _tex_of(base + "_flow.png", false)
		if flow != null:
			mat.set_shader_parameter("flow_sheet", flow)
			mat.set_shader_parameter("flow_m", float(tk.get("flow_m", meta.flow_m)))
			mat.set_shader_parameter("flow_on", true)
	var takes: = PackedVector4Array()
	takes.append(Vector4(float(tk.anchor_uv[0]), float(tk.anchor_uv[1]), float(tk.cell_m), 
		1.0 if bool(tk.get("depth", false)) and depth != null else 0.0))
	takes.resize(8)
	mat.set_shader_parameter("takes", takes)
	mat.set_shader_parameter("depth_m", float(meta.get("depth_m", 8.0)))
	var quad: = QuadMesh.new()
	quad.size = Vector2.ONE
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = quad
	mm.instance_count = COPIES
	mm.visible_instance_count = COPIES
	var p: = Part.new()
	p.meta = meta
	p.mm = mm
	for i in COPIES:
		mm.set_instance_custom_data(i, Color(0.0, 0.0, 0.0, 0.0))
		p.free.append(i)
	var st: Dictionary = meta.stages
	p.loop0 = float(st.loop_s[0])
	p.loop1 = float(st.loop_s[1])
	p.out_s = float(st.out_s)
	var mmi: = MultiMeshInstance3D.new()
	mmi.name = "BuildingFire_%s_%d" % [part, ti]
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.extra_cull_margin = 16384.0

	mmi.visible = false
	p.mmi = mmi
	add_child(mmi)
	_parts[key] = p
	return true


func _tex_of(path: String, mips: bool) -> Texture2D:
	if threaded and raw_dir == "":
		var got = _tex.get(path)
		return got as Texture2D if got is Texture2D else null
	if raw_dir == "":
		return load(path) as Texture2D
	var im: = Image.load_from_file(path)
	if im == null:
		return null
	if mips:
		im.generate_mipmaps()
	return ImageTexture.create_from_image(im)




func take_for(part: String, yaw_deg: float) -> int:
	var meta: = meta_of(part)
	var span: = 90.0 if part.begins_with("RF") else 180.0
	var best: = 0
	var bd: = INF
	for i in (meta.get("takes", []) as Array).size():
		var d: = absf(wrapf(float(meta.takes[i].yaw) - yaw_deg, - span, span))
		if d < bd:
			bd = d
			best = i
	return best



static func yaw_of(dir: Vector3) -> float:
	return rad_to_deg(atan2( - dir.z, dir.x))





func ignite(part: String, at: Vector3, dir: Vector3, burn_s: = 60.0, delay: = 0.0) -> int:
	if meta_of(part).is_empty():
		return -1
	var ti: = take_for(part, yaw_of(dir))
	var key: = "%s:%d" % [part, ti]
	var p: Part = null
	if _parts.has(key):
		p = _parts[key]
		if p.free.size() < 2:
			return -1
	elif threaded and raw_dir == "":
		if not _request(part, ti):
			return -1
	elif not load_side(part, ti):
		return -1
	else:
		p = _parts[key]
	var f: = {"id": _next_id, "part": key, "take": 0, "at": at, "age": - delay, "burn": burn_s, "a": -1, "b": -1, 
		"out_age": -1.0, "keep": -1, "t_keep": 0.0, "bld": null, "sec": -1, "sto": -1, "win": "", "douse": -1.0, 
		"pending": true}
	_next_id += 1
	if p != null:
		_take_copies(f, p)
	_fires.append(f)
	set_process(true)
	return int(f.id)


func _take_copies(f: Dictionary, p: Part) -> void :
	f.a = p.free.pop_back()
	f.b = p.free.pop_back()
	for i: int in [f.a, f.b]:
		p.mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, f.at))
	f.pending = false
	p.live += 1
	p.mmi.visible = true


func _free_copies(f: Dictionary) -> void :
	if f.pending or not _parts.has(f.part):
		return
	var p: Part = _parts[f.part]
	for i: int in [f.a, f.b]:
		p.mm.set_instance_custom_data(i, Color(0.0, 0.0, 0.0, 0.0))
		p.free.append(i)
	p.live -= 1
	if p.live <= 0:
		p.live = 0
		p.mmi.visible = false


func _find(id: int) -> Dictionary:
	for f: Dictionary in _fires:
		if int(f.id) == id:
			return f
	return {}



func put_out(id: int) -> void :
	var f: = _find(id)
	if f.is_empty() or f.out_age >= 0.0:
		return
	if f.pending:
		_fires.erase(f)
		return
	f.burn = maxf(f.age - (_parts[f.part] as Part).loop0, 0.0)



func douse(id: int) -> void :
	var f: = _find(id)
	if not f.is_empty() and f.douse < 0.0:
		f.douse = 0.0





func bind(id: int, b, win: = "") -> void :
	var f: = _find(id)
	if f.is_empty() or b == null:
		return
	f.bld = b
	f.win = win
	var blk = b.get("block")
	if blk != null:
		var mid: Vector3 = f.at + Vector3(0.0, 1.6, 0.0)
		f.sec = blk.section_of(mid)
		f.sto = blk.storey_of(mid)


func _fallen(f: Dictionary) -> bool:
	var b = f.bld
	if b == null:
		return false
	if b is Object and not is_instance_valid(b):
		return true
	if bool(b.get("fallen")):
		return true
	var blk = b.get("block")
	if blk != null and is_instance_valid(blk) and int(f.sec) >= 0 and int(f.sto) >= 0:
		var c: int = blk.chunk_index(int(f.sec), int(f.sto))
		return c >= 0 and c < (blk.cell as PackedByteArray).size() and int(blk.cell[c]) == 0
	return false






func on_blast(game, at: Vector3, normal: Vector3, kind: int, struck: = false, in_room: = false) -> int:
	if not enabled or struck or in_room:
		return -1
	var chance: = 0.0
	if kind == ExplosionFX.Kind.SHELL or kind == ExplosionFX.Kind.ROCKET:
		chance = CHANCE_DIRECT
	elif kind == ExplosionFX.Kind.HEAVY_ARTILLERY:
		chance = CHANCE_SHELL
	else:
		return -1
	if absf(normal.y) > 0.6 or normal.length_squared() < 0.25:
		return -1
	var ar = game.get("arena")
	if ar == null:
		return -1
	var n: = Vector3(normal.x, 0.0, normal.z).normalized()
	var b = ar.building_at(at - n * 0.6, WALL_PAD)
	if b == null or (b.windows as Array).is_empty():
		return -1
	if chance_pin >= 0.0:
		chance = chance_pin
	if _roll(at) >= chance:
		return -1

	var gy: float = game._deck_under(at + n * 1.2)
	return catch_at(b, at, n, gy, -1.0)



static func _roll(at: Vector3) -> float:
	var h: = hash(Vector3i(roundi(at.x * 4.0), roundi(at.y * 4.0), roundi(at.z * 4.0)))
	return float(absi(h) % 10000) / 10000.0



static func burn_of(win: String) -> float:
	return BURN_MIN + (BURN_MAX - BURN_MIN) * float(absi(hash(win + "/burn")) % 1000) / 999.0







func catch_at(b, hit: Vector3, normal: Vector3, ground_y: float, burn_s: = -1.0) -> int:
	if b == null or bool(b.get("fallen")):
		return -1
	var n: = Vector3(normal.x, 0.0, normal.z).normalized()
	var blk = b.get("block")
	var k: = 0
	if blk != null:


		k = clampi(int(blk.layout.storey_of_y(hit.y)), 0, int(blk.storeys) - 1)
	var best = null
	var bd: = CATCH_REACH
	var bi: = -1
	for i in (b.windows as Array).size():
		var o = b.windows[i]
		if o.is_door or o.normal.dot(n) < 0.7:
			continue
		var d: = Vector2(o.pos.x - hit.x, o.pos.z - hit.z).length()
		if d < bd:
			bd = d
			best = o
			bi = i
	if best == null:
		return -1


	var floor_y: = ground_y
	if blk != null:
		floor_y = float(blk.layout.floor_y(k))
	elif bool(b.get("has_upper")) and hit.y - ground_y >= float(b.get("upper_y")):
		floor_y += float(b.get("upper_y"))
		k = 1

	var win: = "%d:%d:%d" % [hash(b.rect), bi, k]
	for f: Dictionary in _fires:
		if f.win == win and f.douse < 0.0:
			return -1

	var have: Array[String] = []
	for wp: String in (_deal if _deal != null else WINDOW_PARTS):
		if not meta_of(wp).is_empty():
			have.append(wp)
	if have.is_empty():
		return -1
	var part: String = have[absi(hash(win)) % have.size()]
	var burn: = burn_s if burn_s >= 0.0 else burn_of(win)
	_cap()
	var at: = Vector3(best.pos.x, floor_y, best.pos.z)
	var id: = ignite(part, at, best.normal, burn)
	if id < 0:
		return -1
	bind(id, b, win)
	lit += 1
	var side: int = take_for(part, yaw_of(best.normal))
	if keep and kept.size() < 64:
		kept.append([win, part, at, burn, side])
	if log_on:
		print("[buildingfire] %s lit at (%.1f, %.1f, %.1f) storey %d facing (%.0f, %.0f), side %d, burns %.0f s; %d alight" % [
			part, at.x, at.y, at.z, k, best.normal.x, best.normal.z, side, burn, burning()])
	return id



func burning() -> int:
	var c: = 0
	for f: Dictionary in _fires:
		if f.out_age < 0.0 and f.douse < 0.0:
			c += 1
	return c



func _cap() -> void :
	while burning() >= MAX_BURNING:
		var oldest: = {}
		for f: Dictionary in _fires:
			if f.out_age < 0.0 and f.douse < 0.0 and (oldest.is_empty() or int(f.id) < int(oldest.id)):
				oldest = f
		if oldest.is_empty():
			return
		if oldest.pending:
			_fires.erase(oldest)
		elif float(oldest.age) < (_parts[oldest.part] as Part).loop0:

			oldest.douse = 0.0
		else:
			put_out(int(oldest.id))

			oldest.out_age = oldest.age
			_hand_over(oldest)



func _hand_over(f: Dictionary) -> void :
	var p: Part = _parts[f.part]
	var L: = p.loop1 - p.loop0
	var u2: float = f.age - p.loop0
	var a_t: = p.loop0 + fmod(maxf(u2, 0.0), L)
	var b_t: = p.loop0 + fmod(maxf(u2, 0.0) + 0.5 * L, L)
	var a_w: = 1.0 if u2 < 0.5 * L else pow(sin(PI * u2 / L), 2.0)
	f.keep = 0 if a_w >= 0.5 else 1
	f.t_keep = a_t if f.keep == 0 else b_t


func live_count() -> int:
	return _fires.size()



func summary() -> String:
	if not on:
		return "window fires off (--nobuildingfire)"
	if not enabled:
		return "window fires off (%s)" % (map_style if map_style != "" else "no style")
	var lent: = " (the %s's)" % style if style != map_style else ""
	return "window fires %s%s: %s at %s size, a side's sheets read on a worker thread when a window first burns on it" % [
		map_style, lent, ", ".join(PackedStringArray(_deal)), "half" if half else "full"]


func _process(delta: float) -> void :
	var done: Array[int] = []
	for k in _fires.size():
		var f: Dictionary = _fires[k]
		if f.pending:

			if f.bld != null and _fallen(f):
				done.append(k)
			continue
		var p: Part = _parts[f.part]
		f.age += delta
		var wa: = 0.0
		var wb: = 0.0
		var ta: = 0.0
		var tb: = 0.0
		var L: = p.loop1 - p.loop0
		if f.age < 0.0:
			pass
		elif f.age < p.loop0:

			ta = f.age
			wa = 1.0
		elif f.out_age < 0.0 and f.age < p.loop0 + float(f.burn):

			var u: float = f.age - p.loop0
			ta = p.loop0 + fmod(u, L)
			tb = p.loop0 + fmod(u + 0.5 * L, L)
			if u < 0.5 * L:
				wa = 1.0
			else:
				wa = pow(sin(PI * u / L), 2.0)
				wb = 1.0 - wa
		else:
			if f.out_age < 0.0:

				f.out_age = f.age
				_hand_over(f)
			var since: float = f.age - f.out_age
			var t_on: float = f.t_keep + since
			var w_other: = clampf(1.0 - since / HAND_OVER, 0.0, 1.0) * 0.5
			if f.keep == 0:
				ta = t_on
				wa = 1.0 - w_other
				tb = p.loop0 + fmod(f.t_keep - p.loop0 + 0.5 * L + since, L)
				wb = w_other
			else:
				tb = t_on
				wb = 1.0 - w_other
				ta = p.loop0 + fmod(f.t_keep - p.loop0 + 0.5 * L + since, L)
				wa = w_other
			if t_on >= p.out_s:
				done.append(k)
				wa = 0.0
				wb = 0.0

		if f.douse < 0.0 and f.bld != null and _fallen(f):
			f.douse = 0.0
			if keep and doused.size() < 64:
				doused.append(f.win)
		if f.douse >= 0.0:
			f.douse += delta
			var keep_w: = clampf(1.0 - float(f.douse) / DOUSE, 0.0, 1.0)
			wa *= keep_w
			wb *= keep_w
			if keep_w <= 0.0 and not done.has(k):
				done.append(k)
		p.mm.set_instance_custom_data(f.a, Color(ta, float(f.take), wa, 0.0))
		p.mm.set_instance_custom_data(f.b, Color(tb, float(f.take), wb, 0.0))
	for k in range(done.size() - 1, -1, -1):
		var f: Dictionary = _fires[done[k]]
		_free_copies(f)
		_fires.remove_at(done[k])
	if _fires.is_empty():
		set_process(false)
