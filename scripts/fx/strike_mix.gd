class_name StrikeMix
extends StrikeFX

























const MIX_SHADER: = "res://shaders/strike_mix.gdshader"
const MIX_SHADOW_SHADER: = "res://shaders/strike_mix_shadow.gdshader"
const TAKES: = 72

const NEUTRAL: = 0.62

const SIZE_K: = 1.5


const DEAL_LO: = 0.55
const DEAL_HI: = 0.8

const HEAVY_FAMS: = {"earth": 0.62, "skim": 0.3, "spurt": 0.08}

const TURN_MAX: = 0.3
const TURN_SHARE: = 0.7

const MIX_SHADOW: = 0.55

const RELIEF: = 8

const SNOWED: = 0.35


const INDOOR_K: = 0.75

const INDOOR_LIGHT: = Color(1.05, 1.0, 0.94)

const FLOOR_REACH: = 9.0
const WARM_FRAMES: = 12
const WARM_BOX: = AABB(Vector3(-2000.0, -200.0, -2000.0), Vector3(4000.0, 400.0, 4000.0))

const WALL_TURN: = 0.6


const SUN_SHARE: = 0.6


const HOUR_KEEP: = 0.5

static var off: = UserArgs.args.has("--oldimpacts")

static var last_family: = ""
static var last_tint: = Color.WHITE
static var last_shaded: = false
static var last_indoors: = false


var counts: Dictionary = {}


var mixed: = false

var sun_dir: = Vector3.INF
var lumps: StrikeLumps = null


var _fams: Dictionary = {}
var _walls: Dictionary = {}
var _walls_shade: Dictionary = {}
var _fam_of: PackedStringArray = PackedStringArray()
var _screen: = PackedFloat32Array()
var _neutral: = PackedByteArray()
var _shares: Dictionary = {}
var _clip_s: = 2.5
var _xf: Array[Array] = []
var _drift: = Vector3.INF
var _looked: = Vector3.INF
var _warming: = 0

var _hour: = INF
var _owner_game: Game = null
var _old_shaders: Array[Shader] = []
var _mix_shader: Shader = null
var _mix_shadow: Shader = null
var _sun_ray: = PhysicsRayQueryParameters3D.new()



static func make() -> StrikeFX:
	return StrikeFX.new() if off else StrikeMix.new()


func setup() -> void :
	super ()
	_old_shaders = [_mat.shader if _mat != null else null, _shadow_mat.shader if _shadow_mat != null else null]
	_mix_shader = load(MIX_SHADER) if ResourceLoader.exists(MIX_SHADER) else null
	_mix_shadow = load(MIX_SHADOW_SHADER) if ResourceLoader.exists(MIX_SHADOW_SHADER) else null

	var quad: = QuadMesh.new()
	quad.size = Vector2.ONE
	quad.subdivide_width = RELIEF - 1
	quad.subdivide_depth = RELIEF - 1

	for bi in _batches.size():
		var mm: = _batches[bi].multimesh
		mm.instance_count = 0
		mm.mesh = quad
		mm.use_colors = true
		mm.instance_count = _pool(bi)
		mm.visible_instance_count = _pool(bi)
		var xf: Array = []
		xf.resize(_pool(bi))
		xf.fill(Transform3D())
		_xf.append(xf)
		_idle_all(bi)
	if not StrikeLumps.off:
		lumps = StrikeLumps.new()
		lumps.name = "Lumps"
		add_child(lumps)
		lumps.setup()


func _idle_all(bi: int) -> void :
	var mm: = _batches[bi].multimesh
	for i in mm.instance_count:
		mm.set_instance_custom_data(i, Color(0.0, 1.0, 0.0, 0.0) if mixed else IDLE_SLOT)
		mm.set_instance_color(i, Color.WHITE)
		mm.set_instance_transform(i, _idle())



static func _idle() -> Transform3D:
	return Transform3D(Basis(Vector3(1.0, 0.0, -1000000.0), Vector3(0.0, 1.0, 1.0), Vector3(0.0, 0.0, 1.0)), Vector3(0.0, -60.0, 0.0))


func set_style(s: String) -> void :
	if off or _mix_shader == null or s == "":
		_unmix()
		super (s)
		return
	if s == style and mixed and enabled and _half == FxSheets.half:
		return
	var base: = DIR + "strikes_mix_%s" % s
	if not (FileAccess.file_exists(base + ".json") and ResourceLoader.exists(base + ".png")):
		_unmix()
		super (s)
		return
	_load_mix(s, base)



func _unmix() -> void :
	if not mixed:
		return
	mixed = false
	enabled = false
	shadows_on = false
	_sheet_ok = false
	_fams.clear()
	_walls.clear()
	_walls_shade.clear()
	_kinds.clear()
	for sh in _shadows:
		if sh != null:
			sh.visible = false
	for m: ShaderMaterial in [_mat, _mat_below]:
		if m != null:
			m.set_shader_parameter("sheet", null)
			m.set_shader_parameter("depth_sheet", null)
			m.shader = _old_shaders[0]
	if _shadow_mat != null:
		_shadow_mat.set_shader_parameter("shadow_sheet", null)
		_shadow_mat.shader = _old_shaders[1]
	style = ""
	for bi in _batches.size():
		_idle_all(bi)



func _unmix_to(s: String) -> void :
	mixed = true
	_unmix()
	super.set_style(s)


func _load_mix(s: String, base: String) -> void :
	_half = FxSheets.half
	style = s
	atlas_style = s
	enabled = false
	_kinds.clear()
	_spray.clear()
	_last.clear()
	_heavy.clear()
	_frag_kinds.clear()
	_last_frag.clear()
	_fams.clear()
	_walls.clear()
	_walls_shade.clear()
	_fountain = -1
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(base + ".json"))
	if not (parsed is Dictionary):
		push_warning("StrikeMix: %s.json does not parse" % base)
		return
	_meta = parsed
	var sheet: Texture2D = load(FxSheets.path(base + ".png"))
	var depth: Texture2D = load(FxSheets.path(base + "_depth.png"))
	if sheet == null or depth == null:
		return

	var cols: = int(_meta.get("cols", 42))
	var cell: = int(_meta.get("cell", 192))
	var want: = Vector2i(cols, int(_meta.get("rows", 1))) * cell
	var have: = Vector2i(sheet.get_width(), sheet.get_height())
	if have != want and have != want / 2:
		push_warning("StrikeMix: %s.png is %s, its sidecar says %s -- import it" % [base, have, want])
		_unmix_to(s)
		return
	var variants: Array = _meta.get("variants", [])
	var n: = mini(variants.size(), TAKES)
	var takes: Array[Vector4] = []
	_cell_m.resize(n)
	_clip.resize(n)
	_screen.resize(n)
	_neutral.resize(n)
	_fam_of.resize(n)
	var times: = PackedFloat32Array()
	for t: Variant in _meta.get("times", []):
		times.append(float(t))
	_clip_s = times[times.size() - 1] if times.size() > 0 else 2.5
	times.resize(32)
	for i in TAKES:
		if i >= n:
			takes.append(Vector4.ZERO)
			continue
		var v: Dictionary = variants[i]
		var huv: Array = v.get("hit_uv", [0.5, 0.5])
		_cell_m[i] = float(v.get("cell_m", 3.0))
		_clip[i] = _clip_s
		_screen[i] = float(v.get("screen", 0.0))
		_neutral[i] = 1 if v.get("neutral", false) else 0
		var fam: = str(v.get("fam", "earth"))
		_fam_of[i] = fam
		takes.append(Vector4(float(huv[0]), float(huv[1]), _cell_m[i], float(_neutral[i])))
		var kind: = "ground"
		if fam == "wall":
			kind = str(v.get("face", "+z"))
			var book: = _walls_shade if v.get("shade", false) else _walls
			if not book.has(kind):
				book[kind] = PackedInt32Array()
			var wl: PackedInt32Array = book[kind]
			wl.append(i)
			book[kind] = wl
		else:
			if not _fams.has(fam):
				_fams[fam] = PackedInt32Array()
			var fl: PackedInt32Array = _fams[fam]
			fl.append(i)
			_fams[fam] = fl

		if not _kinds.has(kind):
			_kinds[kind] = PackedInt32Array()
		var list: PackedInt32Array = _kinds[kind]
		list.append(i)
		_kinds[kind] = list
	_shares = _meta.get("shares", {})
	for m: ShaderMaterial in [_mat, _mat_below]:
		m.shader = _mix_shader
		m.set_shader_parameter("sheet", sheet)
		m.set_shader_parameter("depth_sheet", depth)
		m.set_shader_parameter("grid", Vector2(float(cols), float(_meta.get("rows", 1))))

		m.set_shader_parameter("cell_px", float(sheet.get_width()) / float(maxi(cols, 1)))
		m.set_shader_parameter("frames", float(_meta.get("frames", 32)))
		m.set_shader_parameter("times", times)
		m.set_shader_parameter("takes", takes)
		m.set_shader_parameter("clip_s", _clip_s)
		m.set_shader_parameter("depth_m", float(_meta.get("depth_m", 1.6)))
		m.set_shader_parameter("dim", BELOW_DIM if m == _mat_below else 1.0)
		m.set_shader_parameter("shade_tint", Vector3(0.6, 0.64, 0.72) if s == "snow" else Vector3(0.58, 0.59, 0.62))
	_drift = Vector3.INF
	mixed = true
	for bi in _batches.size():
		_idle_all(bi)
	_load_mix_shadows(base, variants, n, times)
	enabled = n > 0 and not _fams.is_empty()
	_warming = WARM_FRAMES

	_hour = INF


func _load_mix_shadows(base: String, variants: Array, n: int, times: PackedFloat32Array) -> void :
	shadows_on = false
	_sheet_ok = false
	for sh in _shadows:
		if sh != null:
			sh.visible = false
	var block: Variant = _meta.get("shadow")
	if _shadow_mat == null or _mix_shadow == null or not (block is Dictionary) or not ResourceLoader.exists(base + "_shadow.png"):
		return
	var sheet: Texture2D = load(FxSheets.path(base + "_shadow.png"))
	if sheet == null:
		return
	var rects: Array[Vector4] = []
	var heights: Array[Vector4] = []
	var drops: = PackedFloat32Array()
	var nf: = int(_meta.get("frames", 32))
	var boxes: = Image.create_empty(nf, TAKES * 2, false, Image.FORMAT_RGBAF)
	boxes.fill(Color(0.0, 0.0, -1.0, -1.0))
	for i in TAKES:
		var sv: Variant = (variants[i] as Dictionary).get("shadow") if i < n else null
		if not (sv is Dictionary):
			rects.append(Vector4(0.0, 0.0, 0.001, 0.001))
			heights.append(Vector4(-9.0, -8.9, -8.8, -8.7))
			drops.append(0.01)
			continue
		var fb: Array = sv.get("frames", [])
		for k in mini(fb.size(), nf):
			var f: Array = fb[k]
			if f.size() >= 6:
				boxes.set_pixel(k, i, Color(float(f[0]), float(f[1]), float(f[2]), float(f[3])))
				boxes.set_pixel(k, i + TAKES, Color(float(f[4]), float(f[5]), 0.0, 0.0))
		var r: Array = sv.get("rect", [0, 0, 0, 0])
		var h: Array = sv.get("heights", [0, 0, 0, 0])
		rects.append(Vector4(float(r[0]), float(r[1]), float(r[2]), float(r[3])))
		heights.append(Vector4(float(h[0]), float(h[1]), float(h[2]), float(h[3])))
		drops.append(SHADOW_DROP_WALL if _fam_of[i] == "wall" else SHADOW_DROP)
	var b: Dictionary = (block as Dictionary).get("basis", {})
	var m: = _shadow_mat
	m.shader = _mix_shadow
	m.set_shader_parameter("shadow_sheet", sheet)
	m.set_shader_parameter("grid", Vector2(float(block.get("cols", 32)), float(block.get("rows", 1))))
	m.set_shader_parameter("cell_px", float(block.get("cell", 32)))
	m.set_shader_parameter("t_max", float(block.get("t_max", 4.0)))
	m.set_shader_parameter("frames", float(nf))
	m.set_shader_parameter("times", times)
	m.set_shader_parameter("clip_s", _clip_s)
	m.set_shader_parameter("rects", rects)
	m.set_shader_parameter("heights", heights)
	m.set_shader_parameter("drops", drops)
	m.set_shader_parameter("frame_box", ImageTexture.create_from_image(boxes))
	m.set_shader_parameter("opacity", MIX_SHADOW)
	var sun: = _vec3(block.get("sun"), Vector3(-0.84, 0.48, 0.25))
	m.set_shader_parameter("baked_slide", Vector2(sun.x, sun.z) / maxf(sun.y, 0.05))
	m.set_shader_parameter("bake_basis", Basis(_vec3(b.get("right"), Vector3(0.70711, 0.0, -0.70711)), 
		_vec3(b.get("up"), Vector3(-0.40825, 0.8165, -0.40825)), _vec3(b.get("back"), Vector3(0.57735, 0.57735, 0.57735))))
	set_shadow_shade(_shade)
	_sheet_ok = true
	shadows_on = _preset_ok


func clear() -> void :
	super ()
	if mixed:
		for bi in _batches.size():
			_idle_all(bi)
	if lumps != null:
		lumps.clear()




func _process(delta: float) -> void :
	super (delta)
	if _hour != NightLight.hour_now:
		_light_hour()
	if _warming <= 0:
		return
	_warming -= 1
	var now: = _now()
	for bi in _batches.size():
		if now <= _live_until[bi]:
			continue
		_batches[bi].custom_aabb = WARM_BOX
		_batches[bi].visible = _warming > 0
		var sh: = _shadows[bi]
		if sh != null:
			sh.custom_aabb = WARM_BOX
			sh.visible = _warming > 0 and shadows_on
	if lumps != null and not lumps.busy():
		lumps.custom_aabb = WARM_BOX
		lumps.visible = _warming > 0






func _light_hour() -> void :
	_hour = NightLight.hour_now
	var l: = hour_light(_game())
	for m: ShaderMaterial in [_mat, lumps.material_override as ShaderMaterial if lumps != null else null]:
		if m != null:
			m.set_shader_parameter("hour_sun", l[0])
			m.set_shader_parameter("hour_shade", l[1])




static func hour_light(g: Game) -> Array[Vector3]:
	var out: Array[Vector3] = [Vector3.ONE, Vector3.ONE]
	var day: = NightLight._base
	if NightLight.dark_now <= 0.0 or g == null or g._sun == null or g._env == null or day.is_empty():
		return out
	var sun: = _left(_glow(g._sun.light_color, g._sun.light_energy), _glow(day.sun_c, day.sun_e))
	var sky: = _glow(g._env.ambient_light_color, g._env.ambient_light_energy)
	var was: = _glow(day.amb_c, day.amb_e)
	if g._fill != null:
		sky += _glow(g._fill.light_color, g._fill.light_energy) * 0.5
		was += _glow(day.fill_c, day.fill_e) * 0.5
	out[1] = _left(sky, was)
	out[0] = sun * SUN_SHARE + out[1] * (1.0 - SUN_SHARE)
	for k in 2:
		var mean: = (out[k].x + out[k].y + out[k].z) / 3.0
		out[k] = (out[k] * maxf(1.0, NightLight.NIGHT_SMOKE / maxf(mean, 0.001))).lerp(Vector3.ONE * NightLight.smoke_k, HOUR_KEEP)
	return out


static func _glow(c: Color, e: float) -> Vector3:
	var l: = c.srgb_to_linear()
	return Vector3(l.r, l.g, l.b) * e


static func _left(now: Vector3, was: Vector3) -> Vector3:
	return Vector3(now.x / maxf(was.x, 0.001), now.y / maxf(was.y, 0.001), now.z / maxf(was.z, 0.001)).clamp(Vector3.ZERO, Vector3.ONE * 1.1)




func _near(fam: String, ang: float) -> int:
	var list: PackedInt32Array = _fams.get(fam, PackedInt32Array())
	if list.is_empty():
		return -1
	if fam == "spurt" or fam == "light" or fam == "water":

		var at: = _rng.randi() % list.size()
		if list.size() > 1 and list[at] == int(_last.get(fam, -1)):
			at = (at + 1) % list.size()
		_last[fam] = list[at]
		return list[at]
	var best: = -1
	var best_d: = INF
	for t in list:
		var d: = absf(wrapf(ang - _screen[t], - PI, PI)) + _rng.randf() * 0.34
		if t == int(_last.get(fam, -1)):
			d += 0.65
		if d < best_d:
			best_d = d
			best = t
	_last[fam] = best
	return best




func look(game: Game, at: Vector3, normal: Vector3, along: Vector3) -> bool:
	var n: = normal.normalized() if normal.length_squared() > 1e-06 else Vector3.UP
	if _wet(at, n):
		StrikeSurface.set_to(StrikeSurface.WATER)
	else:
		StrikeSurface.read(game, at, n, along)
	_looked = at
	return _rng.randf() < StrikeSurface.sparks


func _wet(at: Vector3, n: Vector3) -> bool:
	return water != null and n.y > GROUND_Y and at.y < WaterNet.WATER_Y + 0.3 and water.wet(Vector2(at.x, at.z))\
	and _fams.has("water")


func _place(at: Vector3, normal: Vector3, along: Vector3, size: float, due: float, frag: bool) -> bool:
	if not mixed:
		return super (at, normal, along, size, due, frag)
	if not enabled or _batches.is_empty():
		return false
	var cam: = get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam == null:
		return false
	var right: = cam.global_transform.basis.x
	var up: = cam.global_transform.basis.y
	var n: = normal.normalized() if normal.length_squared() > 1e-06 else Vector3.UP
	var splash: = _wet(at, n)
	var game: = _game()
	var surf: = StrikeSurface.WATER
	if not frag and at == _looked:

		surf = StrikeSurface.kind
	elif splash:
		StrikeSurface.set_to(StrikeSurface.WATER)
	else:
		surf = StrikeSurface.read(game, at, n, along, frag)
	_looked = Vector3.INF
	if splash:
		at = Vector3(at.x, WaterNet.WATER_Y, at.z)
	var ti: = -1
	var roll: = 0.0
	var tint: = StrikeSurface.tint
	var fam: = ""
	var wall_kind: = ""
	if n.y > GROUND_Y:
		if splash:
			fam = "water"
		elif surf == StrikeSurface.SOFT:
			fam = _deal_family(size)
		elif StrikeSurface.snowy and _fams.has("light") and _rng.randf() < SNOWED:
			fam = "light"
		else:
			fam = "hard" if _fams.has("hard") else _deal_family(size)
		var flat: = along - n * along.dot(n)
		var ang: = _rng.randf_range( - PI, PI)
		if flat.length_squared() > 1e-06:
			ang = _screen_angle(flat.normalized(), right, up)
		ti = _near(fam, ang)
		if ti < 0:
			return false
		if fam != "spurt" and fam != "light" and fam != "water":
			roll = clampf(wrapf(ang - _screen[ti], - PI, PI) * TURN_SHARE, - TURN_MAX, TURN_MAX)
		roll += deg_to_rad(_rng.randf_range(-5.0, 5.0))
	else:
		fam = "wall"

		var seen: = _turned(Vector2(n.x, n.z), right)
		var h: = seen.normalized() if seen.length_squared() > 1e-06 else Vector2(0.0, 1.0)
		var kind: = ""
		var best: = -2.0
		for f: String in FACES:
			var d: = h.dot(FACES[f])
			if d > best and (_walls.has(f) or _walls_shade.has(f)):
				best = d
				kind = f
		if kind == "":
			return false
		var fv: Vector2 = FACES[kind]
		roll = clampf(wrapf(_angle_default(Vector3(h.x, 0.0, h.y)) - _angle_default(Vector3(fv.x, 0.0, fv.y)), - PI, PI), - WALL_TURN, WALL_TURN)
		roll += deg_to_rad(_rng.randf_range(-7.0, 7.0))
		wall_kind = kind
	var deal: = _rng.randf_range(0.92, 1.12)
	if not frag and not old_size and _rng.randf() >= FULL_SHARE:
		deal = _rng.randf_range(DEAL_LO, DEAL_HI)
	var s: = size * SIZE_K * deal * StrikeSurface.size_k() * (INDOOR_K if StrikeSurface.indoors and not splash else 1.0)
	if frag:

		s = size * 1.2
	var rate: = _rng.randf_range(0.94, 1.06) / sqrt(maxf(s, 0.2))
	var bright: = _rng.randf_range(0.93, 1.07)


	var indoors: = StrikeSurface.indoors and not splash
	var shaded: = indoors
	if not indoors and not frag and not splash and sun_dir != Vector3.INF and sun_dir.y > 0.05 and game != null:
		if n.y > GROUND_Y or n.dot(sun_dir) > 0.0:
			_sun_ray.from = at + n * 0.3 + sun_dir * 0.3
			_sun_ray.to = at + n * 0.3 + sun_dir * 45.0
			_sun_ray.collision_mask = Soldier.LAYER_WORLD | Soldier.LAYER_ROOF
			shaded = not get_world_3d().direct_space_state.intersect_ray(_sun_ray).is_empty()

	var drop: = 0.0
	var tint_shade: = shaded
	var by_sky: = false
	if wall_kind != "":
		var by_sun: = _walls.has(wall_kind) and n.dot(sun_dir if sun_dir != Vector3.INF else Vector3.UP) > 0.0
		var book: = _walls_shade if (shaded or not by_sun) and _walls_shade.has(wall_kind) else _walls
		if not book.has(wall_kind):
			book = _walls if _walls.has(wall_kind) else _walls_shade
		var wl: PackedInt32Array = book[wall_kind]
		ti = wl[_rng.randi() % wl.size()]

		tint_shade = shaded and book == _walls
		by_sky = book == _walls_shade
		drop = FLOOR_REACH
		if not frag and game != null:
			_sun_ray.from = at + n * 0.45
			_sun_ray.to = at + n * 0.45 + Vector3.DOWN * FLOOR_REACH
			_sun_ray.collision_mask = Soldier.LAYER_WORLD
			var fh: = get_world_3d().direct_space_state.intersect_ray(_sun_ray)
			if not fh.is_empty():
				drop = maxf(at.y - float((fh["position"] as Vector3).y), 0.0)
		elif frag:
			drop = maxf(at.y, 0.0)
	if indoors and _neutral[ti] != 0:

		tint = Color(tint.r * INDOOR_LIGHT.r, tint.g * INDOOR_LIGHT.g, tint.b * INDOOR_LIGHT.b)
	var bi: = BELOW if TunnelNet.fx_layer(at) == TunnelNet.LAYER else (FRAGS if frag else DECK)
	var mi: = _batches[bi]
	var mm: = mi.multimesh
	var ring: = clampi(frag_cap if bi == FRAGS else cap, 8, _pool(bi))
	var i: = _cursor[bi] %ring
	_cursor[bi] = (i + 1) % ring
	var now: = _now()
	var born: = maxf(due, now - EARLY_GRACE) if frag else now
	var life: = _clip_s / rate
	var c: = cos(roll) * s
	var sn: = sin(roll) * s
	var faint: = 1.0 - _shadow_whole(bi, at, _cell_m[ti] * s * 0.35, born) if shadows_on and _shadows[bi] != null else 0.0
	if not Weather.dir().is_zero_approx():
		_set_drift()
	var xf: = Transform3D(Basis(Vector3(c, sn, born), Vector3( - sn, c, rate), Vector3(faint, 0.0, s)), at)
	mm.set_instance_transform(i, xf)
	mm.set_instance_custom_data(i, Color(float(ti), bright, drop + (100.0 if frag else 0.0), 
		(1.0 if tint_shade else 0.0) + (2.0 if indoors or bi == BELOW else 0.0) + (4.0 if by_sky else 0.0)))
	var face: = 2.0
	if wall_kind != "":
		face = fposmod(atan2(n.z, n.x) / TAU, 1.0)
	mm.set_instance_color(i, Color(tint.r, tint.g, tint.b, face))
	_xf[bi][i] = xf
	var ends: = _ends[bi]
	ends[i] = born + life

	var ahead: = mini(FADE_AHEAD, ring / 4)
	var j: = (i + ahead) % ring
	if ahead > 0 and ends[j] > now:
		var xj: Transform3D = _xf[bi][j]
		if xj.basis.x.z > now + 0.001 and bi == FRAGS:

			_xf[bi][j] = _idle()
			ends[j] = -1.0
			mm.set_instance_transform(j, _xf[bi][j])
		elif xj.basis.z.y <= 0.0:
			xj.basis.z.y = now
			_xf[bi][j] = xj
			mm.set_instance_transform(j, xj)
	_ends[bi] = ends
	var r: = _cell_m[ti] * s * 0.9
	_lo[bi] = _lo[bi].min(at - Vector3.ONE * r)
	_hi[bi] = _hi[bi].max(at + Vector3.ONE * r)
	mi.custom_aabb = AABB(_lo[bi], _hi[bi] - _lo[bi])
	mi.visible = true
	var sh: = _shadows[bi]
	if shadows_on and sh != null:
		var g: = Vector3(SHADOW_REACH, SHADOW_DROP_WALL, SHADOW_REACH)
		sh.custom_aabb = AABB(_lo[bi] - g, _hi[bi] - _lo[bi] + g * 2.0)
		sh.visible = true
	_live_until[bi] = maxf(_live_until[bi], born + life)
	if frag:
		frags_drawn += 1
	else:
		drawn += 1

		if lumps != null and not splash:
			lumps.cap = clampi(cap * StrikeLumps.POOL / POOL, 12, StrikeLumps.POOL)
			lumps.throw(at, n, along, s, surf, fam, style, tint, shaded, now, drop)
	last_kind = fam if fam != "wall" else "wall"
	counts[fam] = int(counts.get(fam, 0)) + 1
	last_family = fam
	last_tint = tint
	last_shaded = shaded
	last_indoors = indoors
	last_take = ti
	last_size = s
	last_shadow = 1.0 - faint if shadows_on and _shadows[bi] != null else 0.0
	return true



func _deal_family(size: float) -> String:
	var shares: Dictionary = HEAVY_FAMS if size >= HEAVY_SIZE else _shares
	var total: = 0.0
	for f: String in shares:
		if _fams.has(f):
			total += float(shares[f])
	var p: = _rng.randf() * total
	var got: = ""
	for f: String in shares:
		if not _fams.has(f):
			continue
		got = f
		p -= float(shares[f])
		if p <= 0.0:
			break
	return got if got != "" else str(_fams.keys()[0])


func _set_drift() -> void :
	var w: = Weather.dir() * (Weather.strength * MuzzleBlastFX.WIND_MS)
	var dv: = Vector3(w.x, 0.0, w.y)
	if dv.is_equal_approx(_drift):
		return
	_drift = dv

	_mat.set_shader_parameter("drift", dv)
	if _shadow_mat != null:
		_shadow_mat.set_shader_parameter("drift", dv)




static func _turned(v: Vector2, right: Vector3) -> Vector2:
	var now: = atan2(right.z, right.x)
	return v.rotated( - PI / 4.0 - now)



static func _angle_default(v: Vector3) -> float:
	return atan2(v.dot(Vector3(-0.40825, 0.8165, -0.40825)), v.dot(Vector3(0.70711, 0.0, -0.70711)))


func _game() -> Game:
	if _owner_game == null or not is_instance_valid(_owner_game):
		_owner_game = null
		var n: Node = self
		while n != null:
			if n is Game:
				_owner_game = n
				break
			n = n.get_parent()
	return _owner_game


func summary() -> String:
	if not mixed:
		return super ()
	var parts: Array[String] = []
	for f: String in _fams:
		parts.append("%s %d" % [f, (_fams[f] as PackedInt32Array).size()])
	var walls: = 0
	for f: String in _walls:
		walls += (_walls[f] as PackedInt32Array).size()
	return "the mix %s: %s, wall %d; shadows %s" % [style, ", ".join(parts), walls, 
		"on" if shadows_on else ("off (--nostrikeshadows)" if no_shadows else ("off (the preset)" if _sheet_ok else "off (no sheet)"))]




static func test_line(game: Game) -> Array:
	var m: = game._strikes as StrikeMix if game != null else null
	if m == null or not m.mixed:
		return []
	var out: Array = [m.drawn, m.frags_drawn]
	for f: String in ["earth", "skim", "spurt", "light", "hard", "wall", "water"]:
		out.append(int(m.counts.get(f, 0)))
	return out
