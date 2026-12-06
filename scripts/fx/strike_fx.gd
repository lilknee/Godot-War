class_name StrikeFX
extends Node3D






































































const DIR: = "res://Assets/Bullet impacts/xg/"
const SHADER: = "res://shaders/bullet_strike.gdshader"
const SHADOW_SHADER: = "res://shaders/bullet_strike_shadow.gdshader"



const SHADOW_OPACITY: = 0.7






const SHADOW_DROP: = 0.5
const SHADOW_DROP_WALL: = 1.5


const SHADOW_PRIORITY: = -8


const SHADOW_REACH: = 12.0







const SHADOW_RECENT: = 48
const SHADOW_HOLD: = 3.0
const SHADOW_STACK: = 1.1




const SHADOW_MIN: = 0.3





const SHADOW_RATE: = 20.0
const SHADOW_BURST: = 12.0
static var no_shadows: = UserArgs.args.has("--nostrikeshadows")


const POOL: = 256

const FADE_AHEAD: = 16

const GROUND_Y: = 0.55


const GLANCE: = 0.8

const GLANCE_TURN: = 0.87

const FACES: = {"+z": Vector2(0.0, 1.0), "+x": Vector2(1.0, 0.0), 
	"-x": Vector2(-1.0, 0.0), "-z": Vector2(0.0, -1.0)}

const BELOW_DIM: = 0.5




const HEAVY_SIZE: = 1.2
const HEAVY_SHARE: = 0.7


const END_TO: = 0.8







const FULL_SHARE: = 0.1
const SMALL_MIN: = 0.5
const SMALL_MAX: = 0.7
static var old_size: = UserArgs.args.has("--oldstrikesize")



const FRAG_POOL: = 320

const DECK: = 0
const BELOW: = 1
const FRAGS: = 2


const EARLY_GRACE: = 0.012

const IDLE_SLOT: = Color(-1000000.0, 0.5, 1.0, 0.0)

var enabled: = false

var cap: = POOL

var frag_cap: = FRAG_POOL

var frags_drawn: = 0
var style: = ""

var _half: = false


var atlas_style: = ""

var drawn: = 0

var last_kind: = ""
var last_take: = -1
var last_size: = 0.0

var last_shadow: = 0.0



var clock: = -1.0


var water: WaterNet = null


var shadows_on: = false

var _meta: Dictionary = {}


var _shadow_mat: ShaderMaterial
var _shadows: Array[MultiMeshInstance3D] = [null, null, null]

var _shade: = Color(0.27, 0.25, 0.25)

var _sheet_ok: = false
var _preset_ok: = true


var _tokens: = PackedFloat32Array([SHADOW_BURST, SHADOW_BURST, SHADOW_BURST])
var _token_t: = PackedFloat32Array([0.0, 0.0, 0.0])
var _rate_k: = 1.0


var _recent: Array[PackedVector4Array] = []
var _recent_k: Array[PackedFloat32Array] = []
var _recent_i: = PackedInt32Array([0, 0, 0])
var _kinds: Dictionary = {}
var _spray: Dictionary = {}
var _fountain: = -1
var _heavy: Dictionary = {}

var _frag_kinds: Dictionary = {}
var _last_frag: Dictionary = {}
var _clip: = PackedFloat32Array()
var _cell_m: = PackedFloat32Array()
var _last: Dictionary = {}
var _batches: Array[MultiMeshInstance3D] = []
var _mat: ShaderMaterial
var _mat_below: ShaderMaterial
var _cursor: = PackedInt32Array([0, 0, 0])
var _ends: Array[PackedFloat32Array] = []


var _custom: Array[PackedColorArray] = []
var _lo: Array[Vector3] = [Vector3.INF, Vector3.INF, Vector3.INF]
var _hi: Array[Vector3] = [ - Vector3.INF, - Vector3.INF, - Vector3.INF]
var _live_until: = PackedFloat32Array([0.0, 0.0, 0.0])
var _recheck: = 0.0
var _rng: = RandomNumberGenerator.new()


func setup() -> void :
	_rng.randomize()
	var shader: Shader = load(SHADER) if ResourceLoader.exists(SHADER) else null
	if shader == null:
		push_warning("StrikeFX: no %s -- the old strikes play" % SHADER)
		return
	_mat = ShaderMaterial.new()
	_mat.shader = shader
	_mat_below = ShaderMaterial.new()
	_mat_below.shader = shader
	_mat_below.set_shader_parameter("dim", BELOW_DIM)
	var quad: = QuadMesh.new()
	quad.size = Vector2.ONE
	for bi in 3:
		var pool: = _pool(bi)
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = quad
		mm.instance_count = pool
		mm.visible_instance_count = pool
		for i in pool:
			mm.set_instance_custom_data(i, IDLE_SLOT)
		var mi: = MultiMeshInstance3D.new()
		mi.name = ["Strikes", "StrikesBelow", "Fragments"][bi]
		mi.multimesh = mm
		mi.material_override = _mat_below if bi == BELOW else _mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

		mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		if bi == BELOW:
			mi.layers = TunnelNet.LAYER
		mi.visible = false
		add_child(mi)
		_batches.append(mi)
		var ends: = PackedFloat32Array()
		ends.resize(pool)
		ends.fill(-1.0)
		_ends.append(ends)
		var cust: = PackedColorArray()
		cust.resize(pool)
		cust.fill(IDLE_SLOT)
		_custom.append(cust)


	var sshader: Shader = load(SHADOW_SHADER) if not no_shadows and ResourceLoader.exists(SHADOW_SHADER) else null
	if sshader == null:
		return
	_shadow_mat = ShaderMaterial.new()
	_shadow_mat.shader = sshader
	_shadow_mat.render_priority = SHADOW_PRIORITY
	for bi in 3:
		var ring: = PackedVector4Array()
		ring.resize(SHADOW_RECENT)
		ring.fill(Vector4(0.0, 0.0, 0.0, -1000000.0))
		_recent.append(ring)
		var ks: = PackedFloat32Array()
		ks.resize(SHADOW_RECENT)
		_recent_k.append(ks)
	for bi in [DECK, FRAGS]:
		var sh: = MultiMeshInstance3D.new()
		sh.name = ["StrikeShadows", "", "FragmentShadows"][bi]
		sh.multimesh = _batches[bi].multimesh
		sh.material_override = _shadow_mat
		sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sh.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		sh.visible = false
		add_child(sh)
		_shadows[bi] = sh






func set_preset_shadows(on: bool, rate_share: = 1.0) -> void :
	_preset_ok = on
	_rate_k = clampf(rate_share, 0.05, 1.0)
	shadows_on = _sheet_ok and _preset_ok
	if not shadows_on:
		for sh in _shadows:
			if sh != null:
				sh.visible = false





func set_shadow_shade(c: Color) -> void :
	_shade = c
	if _shadow_mat != null:


		_shadow_mat.set_shader_parameter("shade", Color.WHITE.lerp(c, SHADOW_OPACITY))









func release() -> void :
	set_style("")
	for m: ShaderMaterial in [_mat, _mat_below]:
		if m != null:
			m.set_shader_parameter("sheet", null)
			m.set_shader_parameter("depth_sheet", null)
	if _shadow_mat != null:
		_shadow_mat.set_shader_parameter("shadow_sheet", null)


func set_style(s: String) -> void :

	if s == style and (enabled or s == "") and _half == FxSheets.half:
		return
	_half = FxSheets.half
	style = s
	atlas_style = s
	enabled = false
	_kinds.clear()
	_spray.clear()
	_last.clear()
	_fountain = -1
	_heavy.clear()
	_frag_kinds.clear()
	_last_frag.clear()
	if _mat == null or s == "":
		return
	var base: = DIR + "strikes_%s" % s
	var rg: = 0.0
	var from: = ExplosionFX.lender(s)
	if from != "" and not (FileAccess.file_exists(base + ".json") and ResourceLoader.exists(base + ".png")):
		atlas_style = from
		base = DIR + "strikes_%s" % from
		rg = ExplosionFX.regrade_amount
	if not FileAccess.file_exists(base + ".json") or not ResourceLoader.exists(base + ".png"):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(base + ".json"))
	if not (parsed is Dictionary):
		push_warning("StrikeFX: %s.json does not parse" % base)
		return
	_meta = parsed
	var sheet: Texture2D = load(FxSheets.path(base + ".png"))
	var depth: Texture2D = load(FxSheets.path(base + "_depth.png")) if ResourceLoader.exists(base + "_depth.png") else null
	var variants: Array = _meta.get("variants", [])
	var n: = mini(variants.size(), 32)
	var takes: Array[Vector4] = []
	var takes_b: Array[Vector4] = []
	_clip.resize(n)
	_cell_m.resize(n)
	for i in 32:
		if i >= n:
			takes.append(Vector4.ZERO)
			takes_b.append(Vector4.ZERO)
			continue
		var v: Dictionary = variants[i]
		var huv: Array = v.get("hit_uv", [0.5, 0.5])
		_clip[i] = float(v.get("clip", 6.0))
		_cell_m[i] = float(v.get("cell_m", 2.6))
		takes.append(Vector4(float(huv[0]), float(huv[1]), _cell_m[i], _clip[i]))
		var kind: = str(v.get("kind", "ground"))



		var water: = str(v.get("name", "")).to_lower().contains("fountain")
		takes_b.append(Vector4(1.0 if v.get("depth", false) and depth != null else 0.0, 
			0.0 if water else 1.0, 0.0, 0.0))
		if not _kinds.has(kind):
			_kinds[kind] = PackedInt32Array()
		var list: PackedInt32Array = _kinds[kind]
		list.append(i)
		_kinds[kind] = list
		if v.has("spray_angle"):
			_spray[i] = float(v["spray_angle"])
		var lname: = str(v.get("name", "")).to_lower()
		if lname.contains("hmg") or lname.contains("heavy") or lname.contains("api"):
			_heavy[i] = true
		if kind == "ground" and str(v.get("name", "")).to_lower().contains("fountain"):
			_fountain = i


	for kind: String in _kinds:
		var fl: = PackedInt32Array()
		for t in (_kinds[kind] as PackedInt32Array):
			var tname: = str((variants[t] as Dictionary).get("name", "")).to_lower()
			if t != _fountain and not tname.contains("api") and not tname.contains("spark"):
				fl.append(t)
		_frag_kinds[kind] = fl if not fl.is_empty() else _kinds[kind]
	var times: = PackedFloat32Array()
	for t: Variant in _meta.get("times", []):
		times.append(float(t))
	times.resize(48)
	for m: ShaderMaterial in [_mat, _mat_below]:
		m.set_shader_parameter("sheet", sheet)
		if depth != null:
			m.set_shader_parameter("depth_sheet", depth)
		m.set_shader_parameter("grid", Vector2(float(_meta.get("cols", 25)), float(_meta.get("rows", 1))))
		m.set_shader_parameter("cell_px", float(_meta.get("cell", 320)))
		m.set_shader_parameter("frames", float(_meta.get("frames", 48)))
		m.set_shader_parameter("times", times)
		m.set_shader_parameter("takes", takes)
		m.set_shader_parameter("takes_b", takes_b)
		m.set_shader_parameter("depth_m", float(_meta.get("depth_m", 1.6)))
		ExplosionFX.set_regrade(m, &"strike", rg)
	_load_shadows(base, variants, n, takes, times)
	enabled = n > 0 and _kinds.has("ground")






func _load_shadows(base: String, variants: Array, n: int, takes: Array[Vector4], 
		times: PackedFloat32Array) -> void :
	shadows_on = false
	_sheet_ok = false
	for sh in _shadows:
		if sh != null:
			sh.visible = false
	var block: Variant = _meta.get("shadow")
	if _shadow_mat == null or not (block is Dictionary) or not ResourceLoader.exists(base + "_shadow.png"):
		return
	var sheet: Texture2D = load(FxSheets.path(base + "_shadow.png"))
	if sheet == null:
		return
	var rects: Array[Vector4] = []
	var heights: Array[Vector4] = []
	var drops: = PackedFloat32Array()


	var nf: = int(_meta.get("frames", 48))
	var boxes: = Image.create_empty(nf, 64, false, Image.FORMAT_RGBAF)
	boxes.fill(Color(0.0, 0.0, -1.0, -1.0))
	for i in 32:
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
				boxes.set_pixel(k, i + 32, Color(float(f[4]), float(f[5]), 0.0, 0.0))
		var r: Array = sv.get("rect", [0, 0, 0, 0])
		var h: Array = sv.get("heights", [0, 0, 0, 0])
		rects.append(Vector4(float(r[0]), float(r[1]), float(r[2]), float(r[3])))
		heights.append(Vector4(float(h[0]), float(h[1]), float(h[2]), float(h[3])))
		drops.append(SHADOW_DROP_WALL if sv.get("face") != null else SHADOW_DROP)
	var b: Dictionary = (block as Dictionary).get("basis", {})
	var basis: = Basis(_vec3(b.get("right"), Vector3(0.70711, 0.0, -0.70711)), 
		_vec3(b.get("up"), Vector3(-0.40825, 0.8165, -0.40825)), 
		_vec3(b.get("back"), Vector3(0.57735, 0.57735, 0.57735)))
	var m: = _shadow_mat
	m.set_shader_parameter("shadow_sheet", sheet)
	m.set_shader_parameter("grid", Vector2(float(block.get("cols", 32)), float(block.get("rows", 24))))
	m.set_shader_parameter("cell_px", float(block.get("cell", 40)))
	m.set_shader_parameter("t_max", float(block.get("t_max", 6.0)))
	m.set_shader_parameter("frames", float(_meta.get("frames", 48)))
	m.set_shader_parameter("times", times)
	m.set_shader_parameter("takes", takes)
	m.set_shader_parameter("rects", rects)
	m.set_shader_parameter("heights", heights)
	m.set_shader_parameter("drops", drops)
	m.set_shader_parameter("frame_box", ImageTexture.create_from_image(boxes))
	m.set_shader_parameter("bake_basis", basis)
	set_shadow_shade(_shade)
	_sheet_ok = true
	shadows_on = _preset_ok


static func _vec3(v: Variant, fallback: Vector3) -> Vector3:
	if v is Array and (v as Array).size() == 3:
		return Vector3(float(v[0]), float(v[1]), float(v[2]))
	return fallback






func strike(at: Vector3, normal: Vector3, along: Vector3, size: float) -> bool:
	return _place(at, normal, along, size, -1.0, false)







func fragment(at: Vector3, normal: Vector3, along: Vector3, size: float, due: float) -> bool:
	return _place(at, normal, along, size, due, true)




func now() -> float:
	return _now()


func _place(at: Vector3, normal: Vector3, along: Vector3, size: float, due: float, 
		frag: bool) -> bool:
	if not enabled or _batches.is_empty():
		return false
	var cam: = get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam == null:
		return false
	var right: = cam.global_transform.basis.x
	var up: = cam.global_transform.basis.y
	var n: = normal.normalized() if normal.length_squared() > 1e-06 else Vector3.UP
	var kind: = ""
	var roll: = 0.0


	var splash: = _fountain >= 0 and water != null and n.y > GROUND_Y\
	and at.y < WaterNet.WATER_Y + 0.3 and water.wet(Vector2(at.x, at.z))
	if splash:
		at = Vector3(at.x, WaterNet.WATER_Y, at.z)
		kind = "ground"
		roll = deg_to_rad(_rng.randf_range(-6.0, 6.0))
	elif n.y > GROUND_Y:
		var graze: = 0.0
		if along.length_squared() > 1e-06:
			graze = 1.0 - clampf(absf(along.normalized().dot(n)), 0.0, 1.0)
		kind = "glance" if graze > GLANCE and _kinds.has("glance") else "ground"
		roll = deg_to_rad(_rng.randf_range(-10.0, 10.0))
	else:
		var h: = Vector2(n.x, n.z)
		h = h.normalized() if h.length_squared() > 1e-06 else Vector2(0.0, 1.0)
		var best: = -2.0
		for f: String in FACES:
			var d: = h.dot(FACES[f])
			if d > best and _kinds.has(f):
				best = d
				kind = f
		if kind == "":
			return false

		var fv: Vector2 = FACES[kind]
		roll = clampf(_screen_angle(Vector3(h.x, 0.0, h.y), right, up)
			- _screen_angle(Vector3(fv.x, 0.0, fv.y), right, up), -0.6, 0.6)
		roll += deg_to_rad(_rng.randf_range(-6.0, 6.0))
	var ti: = _fountain if splash else _pick(kind, size, frag)
	if ti < 0:
		return false
	if kind == "glance":




		var flat: = along - n * along.dot(n)
		var turn: = INF
		if _spray.has(ti) and flat.length_squared() > 1e-06:
			turn = wrapf(_screen_angle(flat.normalized(), right, up) - float(_spray[ti]), - PI, PI)
		if absf(turn) <= GLANCE_TURN:
			roll = turn + deg_to_rad(_rng.randf_range(-8.0, 8.0))
		else:
			kind = "ground"
			ti = _pick(kind, size, frag)
			if ti < 0:
				return false
	var deal: = _rng.randf_range(0.88, 1.12)
	if not frag and not old_size and _rng.randf() >= FULL_SHARE:
		deal = _rng.randf_range(SMALL_MIN, SMALL_MAX)
	var s: = size * deal * (0.9 if splash else 1.0)

	var rate: = _rng.randf_range(0.93, 1.07) / sqrt(maxf(s, 0.2)) * (1.7 if splash else 1.0)
	var bright: = _rng.randf_range(0.92, 1.08)
	var bi: = BELOW if TunnelNet.fx_layer(at) == TunnelNet.LAYER else (FRAGS if frag else DECK)
	var mi: = _batches[bi]
	var mm: = mi.multimesh
	var ring: = clampi(frag_cap if bi == FRAGS else cap, 8, _pool(bi))
	var i: = _cursor[bi] %ring
	_cursor[bi] = (i + 1) % ring
	var now: = _now()


	var born: = maxf(due, now - EARLY_GRACE) if frag else now
	var life: = _clip[ti] * END_TO / rate
	var c: = cos(roll) * s
	var sn: = sin(roll) * s

	var faint: = 1.0 - _shadow_whole(bi, at, _cell_m[ti] * s * 0.35, born)\
	if shadows_on and _shadows[bi] != null else 0.0
	mm.set_instance_transform(i, Transform3D(Basis(Vector3(c, sn, 0.0), Vector3( - sn, c, 0.0), 
		Vector3(faint, 0.0, s)), at))
	var ci: = Color(born, float(ti) + bright * 0.5, rate, -1.0 if frag else 0.0)
	mm.set_instance_custom_data(i, ci)
	var ends: = _ends[bi]
	var cust: = _custom[bi]
	ends[i] = born + life
	cust[i] = ci




	var ahead: = mini(FADE_AHEAD, ring / 4)
	var j: = (i + ahead) % ring
	if ahead > 0 and ends[j] > now:
		var cj: = cust[j]




		if cj.a < 0.0 and cj.r > now + 0.001:
			cust[j] = IDLE_SLOT
			ends[j] = -1.0
			mm.set_instance_custom_data(j, IDLE_SLOT)
		elif cj.a <= 0.0:
			cj.a = now
			cust[j] = cj
			mm.set_instance_custom_data(j, cj)
	_ends[bi] = ends
	_custom[bi] = cust
	var r: = _cell_m[ti] * s * 0.75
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
	last_kind = kind
	last_take = ti
	last_size = s
	last_shadow = 1.0 - faint if shadows_on and _shadows[bi] != null else 0.0
	return true





func _shadow_whole(bi: int, at: Vector3, reach: float, born: float) -> float:
	var ring: = _recent[bi]
	var ks: = _recent_k[bi]
	var cover: = 0.0
	for j in SHADOW_RECENT:
		var e: = ring[j]
		if born - e.w > SHADOW_HOLD:
			continue
		var d: = Vector2(at.x - e.x, at.z - e.y).length()
		cover += ks[j] * clampf(1.0 - d / maxf(reach + e.z, 0.01), 0.0, 1.0)
	var whole: = 1.0 / (1.0 + SHADOW_STACK * cover)
	if whole < SHADOW_MIN:
		whole = 0.0
	else:

		var tok: = minf(_tokens[bi] + maxf(born - _token_t[bi], 0.0) * SHADOW_RATE * _rate_k, SHADOW_BURST)
		_token_t[bi] = born
		if tok >= 1.0:
			tok -= 1.0
		else:
			whole = 0.0
		_tokens[bi] = tok
	var j: = _recent_i[bi]
	ring[j] = Vector4(at.x, at.z, reach, born)
	ks[j] = whole
	_recent_i[bi] = (j + 1) % SHADOW_RECENT

	_recent[bi] = ring
	_recent_k[bi] = ks
	return whole






static func weapon_size(cls: SoldierClass) -> float:
	if cls == null:
		return 0.8
	var s: = 0.72 * pow(maxf(cls.muzzle_scale, 0.5) / 0.8, 0.72)
	s *= 1.0 + 0.006 * maxf(cls.damage - 15.0, 0.0)
	return clampf(s, 0.55, 1.9)


func summary() -> String:
	if not enabled:
		return "xg strikes off (%s)" % (style if style != "" else "no style")
	var parts: Array[String] = []
	for k: String in _kinds:
		parts.append("%s %d" % [k, (_kinds[k] as PackedInt32Array).size()])
	var lent: = " (the %s's, graded)" % atlas_style if atlas_style != style else ""
	return "xg strikes %s%s: %s; shadows %s" % [style, lent, ", ".join(parts), 
		"on" if shadows_on else ("off (--nostrikeshadows)" if no_shadows
			else ("off (the preset)" if _sheet_ok else "off (no sheet)"))]


func live_count() -> int:
	var now: = _now()
	var n: = 0
	for ends in _ends:
		for e in ends:
			if e > now:
				n += 1
	return n


func clear() -> void :
	for bi in _batches.size():
		var mm: = _batches[bi].multimesh
		for i in mm.instance_count:
			mm.set_instance_custom_data(i, IDLE_SLOT)

		var ends: = _ends[bi]
		ends.fill(-1.0)
		_ends[bi] = ends
		var cust: = _custom[bi]
		cust.fill(IDLE_SLOT)
		_custom[bi] = cust
		_batches[bi].visible = false
		if _shadows[bi] != null:
			_shadows[bi].visible = false
		_lo[bi] = Vector3.INF
		_hi[bi] = - Vector3.INF
		_live_until[bi] = 0.0
		_cursor[bi] = 0


	for bi in _recent.size():
		var ring: = _recent[bi]
		ring.fill(Vector4(0.0, 0.0, 0.0, -1000000.0))
		_recent[bi] = ring
		var ks: = _recent_k[bi]
		ks.fill(0.0)
		_recent_k[bi] = ks
	_recent_i.fill(0)
	_tokens.fill(SHADOW_BURST)
	_token_t.fill(0.0)


func _process(delta: float) -> void :


	_recheck -= delta
	if _recheck > 0.0:
		return
	_recheck = 0.5
	var now: = _now()
	for bi in _batches.size():
		if _batches[bi].visible and now > _live_until[bi]:
			_batches[bi].visible = false
			if _shadows[bi] != null:
				_shadows[bi].visible = false
			_lo[bi] = Vector3.INF
			_hi[bi] = - Vector3.INF


func _pick(kind: String, size: = 1.0, frag: = false) -> int:
	var kinds: Dictionary = _frag_kinds if frag else _kinds
	if not kinds.has(kind):
		return -1
	var list: PackedInt32Array = kinds[kind]
	if list.is_empty():
		return -1

	var light: = PackedInt32Array()
	var heavy: = PackedInt32Array()
	for t in list:
		if _heavy.has(t):
			heavy.append(t)
		else:
			light.append(t)
	if size >= HEAVY_SIZE and not heavy.is_empty() and _rng.randf() < HEAVY_SHARE:
		list = heavy
	elif not light.is_empty():
		list = light
	var lasts: Dictionary = _last_frag if frag else _last
	var last: int = lasts.get(kind, -1)
	var ti: = list[_rng.randi() % list.size()]
	if list.size() > 1 and ti == last:
		ti = list[(list.find(ti) + 1 + _rng.randi() % (list.size() - 1)) % list.size()]
	lasts[kind] = ti
	return ti


func _pool(bi: int) -> int:
	return FRAG_POOL if bi == FRAGS else POOL


func _now() -> float:
	return clock if clock >= 0.0 else Time.get_ticks_msec() * 0.001


static func _screen_angle(v: Vector3, right: Vector3, up: Vector3) -> float:
	return atan2(v.dot(up), v.dot(right))
