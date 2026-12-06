class_name HouseHitShadow
extends Node3D






































const SHADER: = "res://shaders/house_hit_shadow.gdshader"


const SHADER_UNLIT: = "res://shaders/house_hit_shadow_unlit.gdshader"

const POOL: = 18

const FADE_AHEAD: = 4

const REACH_UP: = 6.0


const DRIFT_K: = 1.85




const DEAL_FLOOR: = 0.3
const DEAL_K: = 0.75



const CORE_K: = 0.55



const PRIORITY: = -8

static var on: = UserArgs.args.has("--househitshadow") and not UserArgs.args.has("--oldhousehitshadow")


static var ab: = UserArgs.args.has("--hhshadowab")
static var _log: = UserArgs.args.has("--log")

static var cast_count: = 0


var _mats: = {}

var _has_out: = {}
var _yaws: = {}
var _rects: = {}
var _takes: = {}


var _blank: ShaderMaterial = null
var _boxes: Array[MeshInstance3D] = []
var _ends: = PackedFloat32Array()
var _misc: Array[Vector4] = []
var _rect: Array[Rect2] = []
var _next: = 0
var _recheck: = 0.0

var _set_key: = {}

var last: = {}


func _init() -> void :
	name = "HouseHitShadow"
	var sp: = SHADER_UNLIT if UserArgs.args.has("--hhshadowunlit") and ResourceLoader.exists(SHADER_UNLIT) else SHADER
	var shader: Shader = load(sp) if ResourceLoader.exists(sp) else null
	if shader == null:
		push_warning("HouseHitShadow: no %s" % SHADER)
		return
	_blank = ShaderMaterial.new()
	_blank.shader = shader
	_blank.render_priority = PRIORITY
	var box: = BoxMesh.new()
	box.size = Vector3.ONE
	_ends.resize(POOL)
	_ends.fill(-1.0)
	for i in POOL:
		var b: = MeshInstance3D.new()
		b.name = "Pair_%d" % i
		b.mesh = box
		b.material_override = _blank
		b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		b.visible = false
		add_child(b)
		_boxes.append(b)
		_misc.append(Vector4.ZERO)
		_rect.append(Rect2())




func part(n: int, family: StringName, json_path: String, sheet: Texture2D) -> bool:
	if _blank == null or sheet == null or not FileAccess.file_exists(json_path):
		return false
	var meta: Variant = JSON.parse_string(FileAccess.get_file_as_string(json_path))
	if not (meta is Dictionary) or (meta as Dictionary).get("shadow") == null:
		return false
	var m: ShaderMaterial = _mats.get(n)
	if m == null:
		m = ShaderMaterial.new()
		m.shader = _blank.shader
		m.render_priority = PRIORITY
		m.set_shader_parameter("reach_up", REACH_UP)
		m.set_shader_parameter("wind_vary", MuzzleBlastFX.wind_vary)
		m.set_shader_parameter("wind_onset", 0.25)
		_mats[n] = m
	var tag: = "in" if family == &"hit_in" else "out"
	var times: = PackedFloat32Array()
	for t: Variant in meta.get("times", []):
		times.append(float(t))
	var frames: = times.size()
	times.resize(64)
	var rects: Array[Vector4] = []
	var takes: Array[Vector4] = []
	var yaws: = PackedFloat32Array()
	var takes_in: Array = meta.get("takes", [])
	for i in 4:
		if i >= takes_in.size():
			rects.append(Vector4.ZERO)
			takes.append(Vector4(1.0, 0.0, 1.0, 0.0))
			continue
		var t: Dictionary = takes_in[i]
		var sr: Variant = t.get("shadow_rect")
		rects.append(Vector4(float(sr[0]), float(sr[1]), float(sr[2]), float(sr[3])) if sr is Array else Vector4.ZERO)
		var yaw: = deg_to_rad(float(t.get("yaw", 0.0)))
		takes.append(Vector4(cos(yaw), sin(yaw), float(t.get("clip", 18.0)), 0.0))
		yaws.append(float(t.get("yaw", 0.0)))
	m.set_shader_parameter("sheet_" + tag, sheet)
	m.set_shader_parameter("grid_" + tag, Vector2(float(meta.get("cols", 12)), float(meta.get("rows", 15))))
	m.set_shader_parameter("frames_" + tag, float(frames))
	m.set_shader_parameter("times_" + tag, times)
	m.set_shader_parameter("rect_" + tag, rects)
	m.set_shader_parameter("take_" + tag, takes)


	var fb: Variant = meta.get("shadow_frame_boxes")
	var img: = Image.create_empty(maxi(frames, 1), 4, false, Image.FORMAT_RGBAF)
	img.fill(Color(0.0, 0.0, 1.0, 1.0))
	if fb is Array:
		for ti in mini((fb as Array).size(), 4):
			var row: Array = fb[ti]
			for f in mini(row.size(), frames):
				var bx: Array = row[f]
				img.set_pixel(f, ti, Color(float(bx[0]), float(bx[1]), float(bx[2]), float(bx[3])))
	m.set_shader_parameter("fbox_" + tag, ImageTexture.create_from_image(img))
	_rects[[n, tag]] = rects
	_takes[[n, tag]] = takes
	if family == &"hit_in":
		_yaws[n] = yaws
	else:
		_has_out[n] = true
	return true



func ready_for(n: int) -> bool:
	return _mats.has(n) and _yaws.has(n)





func cast(game, n: int, travel: Vector3, fin: MuzzleBlastFX, at_in: Vector3, ground_in: float, fout: MuzzleBlastFX, 
		at_out: Vector3, ground_out: float) -> bool:
	var m: ShaderMaterial = _mats.get(n)
	if m == null or fin == null or not _yaws.has(n):
		return false
	var has_out: = fout != null and at_out != Vector3.INF and bool(_has_out.get(n, false))
	var sun: = _map_numbers(m, game)
	var ti: = _bearing(n, travel)
	var ci: Color = fin.last_custom
	var co: Color = fout.last_custom if has_out else Color(0.0, 0.0, 1.0, 0.0)
	var s_in: float = fin.last_scale
	var s_out: float = fout.last_scale if has_out else 0.0
	var now: = ci.r


	var r_in: Vector4 = _rects[[n, "in"]][ti]
	var t_in: Vector4 = _takes[[n, "in"]][ti]
	var life: = t_in.z / maxf(ci.b, 0.05)
	var area: = _region(r_in, t_in, at_in, s_in, ground_in, sun, life)

	var core: = _region(r_in, t_in, at_in, s_in, ground_in, sun, 0.0, false, CORE_K)
	var y0: = ground_in - 4.0
	var y1: = at_in.y + REACH_UP + 1.0
	if has_out:
		var r_out: Vector4 = _rects[[n, "out"]][ti]
		var t_out: Vector4 = _takes[[n, "out"]][ti]
		var life_out: = t_out.z / maxf(co.b, 0.05)
		area = area.merge(_region(r_out, t_out, at_out, s_out, ground_out, sun, life_out))
		core = core.merge(_region(r_out, t_out, at_out, s_out, ground_out, sun, 0.0, false, CORE_K))
		life = maxf(life, life_out)
		y0 = minf(y0, ground_out - 4.0)
		y1 = maxf(y1, at_out.y + REACH_UP + 1.0)
	var k: = _deal(core, now)
	var i: = _next
	_next = (_next + 1) % POOL

	var j: = (i + FADE_AHEAD) % POOL
	if _ends[j] > now and _misc[j].z <= 0.0:
		var mj: = _misc[j]
		mj.z = now
		_misc[j] = mj
		_boxes[j].set_instance_shader_parameter(&"hh_misc", mj)
	var b: = _boxes[i]
	b.material_override = m
	b.set_instance_shader_parameter(&"hh_in", Vector4(at_in.x, at_in.y, at_in.z, s_in))
	b.set_instance_shader_parameter(&"hh_clk_in", Vector4(ci.r, ci.b, ci.g, ground_in))
	if has_out:
		b.set_instance_shader_parameter(&"hh_out", Vector4(at_out.x, at_out.y, at_out.z, s_out))
		b.set_instance_shader_parameter(&"hh_clk_out", Vector4(co.r, co.b, co.g, ground_out))
	else:
		b.set_instance_shader_parameter(&"hh_out", Vector4.ZERO)
		b.set_instance_shader_parameter(&"hh_clk_out", Vector4(0.0, 1.0, 0.0, 0.0))
	_misc[i] = Vector4(float(ti), k, 0.0, 0.0)
	b.set_instance_shader_parameter(&"hh_misc", _misc[i])
	var size: = Vector3(maxf(area.size.x, 0.5), maxf(y1 - y0, 0.5), maxf(area.size.y, 0.5))
	b.global_transform = Transform3D(Basis.from_scale(size), Vector3(area.get_center().x, (y0 + y1) * 0.5, 
		area.get_center().y))
	b.visible = true
	_ends[i] = now + life + 0.5
	_rect[i] = core
	cast_count += 1
	last = {"take": n, "bearing": ti, "strength": k, "box": AABB(Vector3(area.position.x, y0, area.position.y), 
		size), "exit": has_out, "turn": sun.turn, "stretch": sun.stretch}
	if _log:
		print("[househitshadow] take %d bearing %d%s, strength %.2f, box %.0f x %.0f m, the map's sun %.0f degrees round and x%.2f long" % [
			n, ti, " with its exit" if has_out else " (no exit)", k, area.size.x, area.size.y, rad_to_deg(sun.turn), 
			sun.stretch])
	return true




func _map_numbers(m: ShaderMaterial, game) -> Dictionary:
	var fx = game.get("_explosions") if game != null else null
	var preset = fx.preset if fx != null else null
	var shade: = Color(0.552, 0.566, 0.622)
	if preset != null:
		shade = Color.WHITE.lerp(preset.ground_shadow_shade, preset.xg_shadow_opacity)
	var s1: Vector3 = fx.ground_sun if fx != null else Vector3.ZERO
	var s0: = ExplosionFX.style_sun("snow")
	var cd: = get_parent()
	if cd != null and String(cd.get("atlas_style")) != "":
		s0 = ExplosionFX.style_sun(String(cd.get("atlas_style")))
	var turn: = 0.0
	var stretch: = 1.0
	var axis: = Vector2.RIGHT
	var h0: = Vector2( - s0.x, - s0.z)
	var h1: = Vector2( - s1.x, - s1.z)
	if s0.y > 0.05 and s1.y > 0.05 and h0.length() > 0.001 and h1.length() > 0.001:
		turn = h0.angle_to(h1)
		stretch = (h1.length() / s1.y) / (h0.length() / s0.y)
		axis = h0.normalized()
	var w: = Weather.dir() * (Weather.strength * MuzzleBlastFX.WIND_MS)
	var drift: = Vector3(w.x, 0.0, w.y)
	var key: = [shade, turn, stretch, axis, drift]
	if _set_key.get(m) != key:
		_set_key[m] = key
		m.set_shader_parameter("shade", shade)
		m.set_shader_parameter("turn_cs", Vector2(cos( - turn), sin( - turn)))
		m.set_shader_parameter("axis", axis)
		m.set_shader_parameter("inv_stretch", 1.0 / maxf(stretch, 0.001))
		m.set_shader_parameter("drift", drift)
	return {"turn": turn, "stretch": stretch, "axis": axis, "drift": drift, "sun": s1}



func _bearing(n: int, travel: Vector3) -> int:
	var yaws: PackedFloat32Array = _yaws.get(n, PackedFloat32Array())
	var want: = rad_to_deg(atan2( - travel.z, travel.x))
	var best: = 0
	var d_best: = INF
	for i in yaws.size():
		var d: = absf(wrapf(want - yaws[i], -180.0, 180.0))
		if d < d_best:
			d_best = d
			best = i
	return best






func _region(r: Vector4, t: Vector4, at: Vector3, s: float, ground: float, sun: Dictionary, life: float, 
		pad: = true, shrink: = 1.0) -> Rect2:
	if shrink < 1.0:
		var mid: = Vector2((r.x + r.z) * 0.5, (r.y + r.w) * 0.5)
		var half: = Vector2(r.z - r.x, r.w - r.y) * (0.5 * shrink)
		r = Vector4(mid.x - half.x, mid.y - half.y, mid.x + half.x, mid.y + half.y)
	var x_ax: = Vector2(t.x, - t.y)
	var z_ax: = Vector2(t.y, t.x)
	var axis: Vector2 = sun.axis
	var lo: = Vector2(INF, INF)
	var hi: = - lo
	for c: Vector2 in [Vector2(r.x, r.y), Vector2(r.z, r.y), Vector2(r.x, r.w), Vector2(r.z, r.w)]:
		var v: = (x_ax * c.x + z_ax * c.y) * s
		v += axis * (maxf(v.dot(axis), 0.0) * (float(sun.stretch) - 1.0))
		v = v.rotated(float(sun.turn)) + Vector2(at.x, at.z)
		lo = lo.min(v)
		hi = hi.max(v)
	var area: = Rect2(lo, hi - lo)
	if not pad:
		return area
	var s1: Vector3 = sun.sun
	if s1.y > 0.05:
		var drop: = maxf(at.y - ground, 0.0) + 4.0
		area = area.merge(Rect2(lo - Vector2(s1.x, s1.z) * (drop / s1.y), hi - lo))
	var d: Vector3 = sun.drift
	var carry: = Vector2(d.x, d.z) * (life * DRIFT_K)
	area = area.merge(Rect2(area.position + carry, area.size))
	return area.grow(1.0 + carry.length() * 0.3)




func _deal(area: Rect2, now: float) -> float:
	var a: = maxf(area.get_area(), 1.0)
	var shaded: = 0.0
	for j in POOL:
		if _ends[j] <= now or _misc[j].z > 0.0:
			continue
		var o: = _rect[j].intersection(area)
		if o.has_area():
			shaded += o.get_area() / a * _misc[j].y * clampf((_ends[j] - now) / 6.0, 0.0, 1.0)
	return clampf(1.0 - DEAL_K * shaded, DEAL_FLOOR, 1.0)


func _now() -> float:
	return TreeBlast.clock_pin if TreeBlast.clock_pin >= 0.0 else Time.get_ticks_msec() * 0.001


func _process(delta: float) -> void :
	_recheck -= delta
	if _recheck > 0.0:
		return
	_recheck = 0.5
	var now: = _now()
	for i in POOL:
		if _boxes[i].visible and now > _ends[i]:
			_boxes[i].visible = false


func live_count() -> int:
	var now: = _now()
	var c: = 0
	for i in POOL:
		if _boxes[i].visible and _ends[i] > now:
			c += 1
	return c


func clear() -> void :
	for i in POOL:
		_boxes[i].visible = false
		_ends[i] = -1.0
		_misc[i] = Vector4.ZERO



func reset() -> void :
	clear()
	for b in _boxes:
		b.material_override = _blank
	_mats.clear()
	_has_out.clear()
	_yaws.clear()
	_rects.clear()
	_takes.clear()
	_set_key.clear()
