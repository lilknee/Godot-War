class_name ExplosionFX
extends Node3D






















const DECAL_LAYER: = 1 << 19





const SMOKE_SMALL: = 0.52
const SMOKE_LARGE: = 2.05






const SMOKE_BIRTH: = 0.282

const SMOKE_SPREAD: = 0.22

var preset: ExplosionPreset




















enum Kind{GRENADE, ROCKET, SHELL, VEHICLE, BOMB, BOMB_SMALL, HEAVY_ARTILLERY, AIR_BOMB}

var _bursts: Array[MeshInstance3D] = []



var _seat_wall: = false
const WALL_FEATHER: = 0.14



var _layer: = 1

const BELOW_SMOKE_DIM: = 0.32
var _burst_mats: Array[ShaderMaterial] = []
var _burst_age: PackedFloat32Array = PackedFloat32Array()

var _burst_dur: PackedFloat32Array = PackedFloat32Array()



var _burst_punch: PackedFloat32Array = PackedFloat32Array()
var _burst_tail: PackedFloat32Array = PackedFloat32Array()




var _burst_curve: Array[PackedFloat32Array] = []


var _burst_norm: PackedFloat32Array = PackedFloat32Array()






var _burst_base: Array[PackedFloat32Array] = []




var _burst_cells: Array[PackedFloat32Array] = []
var _burst_seat: PackedVector3Array = PackedVector3Array()
var _burst_big: PackedFloat32Array = PackedFloat32Array()


var _burst_follow: PackedFloat32Array = PackedFloat32Array()













var _burst_ground: = PackedVector3Array()
var _burst_rise: = PackedFloat32Array()
var _burst_side: = PackedFloat32Array()
var _burst_pull: = PackedFloat32Array()
var _burst_below: = PackedFloat32Array()
var _burst_sort: = PackedFloat32Array()
var _burst_viewed: = PackedByteArray()
var _burst_vx: = PackedVector3Array()
var _burst_vz: = PackedVector3Array()








var _burst_body: = PackedInt32Array()
var _burst_body_m: = PackedFloat32Array()
var _burst_shift: = PackedVector3Array()
var _burst_i: = 0











var _sets: Array[SheetSet] = []





class SheetSet:
	var tex: Array[Texture2D] = []






	var data: Array[Texture2D] = []
	var flow: Array[Texture2D] = []
	var flow_scale: PackedFloat32Array = PackedFloat32Array()
	var grid: Array[Vector2] = []
	var ease: PackedFloat32Array = PackedFloat32Array()
	var dur: PackedFloat32Array = PackedFloat32Array()













	var deck: PackedFloat32Array = PackedFloat32Array()







	var curve: Array[PackedFloat32Array] = []




















	var letterboxed: Array[bool] = []


	var late: Array[Color] = []


	var fill: PackedFloat32Array = PackedFloat32Array()








	var anchor: PackedFloat32Array = PackedFloat32Array()










	var base: Array[PackedFloat32Array] = []
















	var upright: Array[bool] = []















	var seat_follow: PackedFloat32Array = PackedFloat32Array()



	var ortho: PackedFloat32Array = PackedFloat32Array()






	var aspect: PackedFloat32Array = PackedFloat32Array()






	var cells: Array[PackedFloat32Array] = []





	var shadow: Array[Texture2D] = []
	var shadow_rect: Array[Vector4] = []


	var shadow_sun: Array[Vector3] = []



	var depth: Array[Texture2D] = []
	var depth_range: PackedVector2Array = PackedVector2Array()


	var ground_rgb: PackedByteArray = PackedByteArray()


	var foot: PackedColorArray = PackedColorArray()



	var origin: PackedVector2Array = PackedVector2Array()



	var soft: Array[Texture2D] = []



	var layered: = false
	var _bag: PackedInt32Array = PackedInt32Array()
	var _bag_i: = 0
	var _last: = -1

	func is_empty() -> bool:
		return tex.is_empty()

	func add(t: Texture2D, g: Vector2, e: float, d: float, 
			dt: Texture2D = null, ft: Texture2D = null, fs: = 0.03, 
			dk: = -1.0, cv: = PackedFloat32Array(), st: = false, 
			lc: = Color.BLACK, fl: = -1.0, 
			bs: = PackedFloat32Array(), an: = -1.0, up: = true, 
			sf: = -1.0, ow: = -1.0, ca: = 1.0, 
			ct: = PackedFloat32Array(), sh: Texture2D = null, sr: = Vector4.ZERO, 
			org: = Vector2(-1.0, -1.0), ss: = Vector3.ZERO, dp: Texture2D = null, 
			dr: = Vector2(0.0, 1.0), gl: = false, fc: = Color(-1.0, -1.0, -1.0), 
			so: Texture2D = null) -> void :
		tex.append(t)
		grid.append(g)
		ease.append(e)
		dur.append(d)
		data.append(dt)
		flow.append(ft)
		flow_scale.append(fs)
		deck.append(dk)
		curve.append(cv)
		letterboxed.append(st)
		late.append(lc)
		fill.append(fl)
		base.append(bs)
		anchor.append(an)
		upright.append(up)
		seat_follow.append(sf)
		ortho.append(ow)
		aspect.append(ca)
		cells.append(ct)
		shadow.append(sh)
		shadow_rect.append(sr)
		shadow_sun.append(ss)
		depth.append(dp)
		depth_range.append(dr)
		ground_rgb.append(1 if gl else 0)
		foot.append(fc)
		origin.append(org)
		soft.append(so)






	var rng: RandomNumberGenerator = null

	func _reshuffle() -> void :
		var order: Array[int] = []
		for i in tex.size():
			order.append(i)
		if rng != null:

			for i in range(order.size() - 1, 0, -1):
				var j: = rng.randi_range(0, i)
				var swap: = order[i]
				order[i] = order[j]
				order[j] = swap
		else:
			order.shuffle()


		if order.size() > 1 and order[0] == _last:
			order.append(order.pop_front())
		_bag = PackedInt32Array(order)
		_bag_i = 0

	func next() -> int:
		if _bag_i >= _bag.size():
			_reshuffle()
		var k: = _bag[_bag_i]
		_bag_i += 1
		_last = k
		return k











	func next_fitting(limit: float, tries: = 3) -> int:
		var pick: = -1
		var best: = INF
		for n in maxi(tries, 1):
			var k: = next()
			var f: float = fill[k] if fill[k] > 0.0 else 1.0
			if f <= limit:
				return k
			if f < best:
				best = f
				pick = k
		_last = pick
		return pick







	func twin(gen: RandomNumberGenerator) -> SheetSet:
		var s: = SheetSet.new()
		s.tex = tex
		s.data = data
		s.flow = flow
		s.flow_scale = flow_scale
		s.grid = grid
		s.ease = ease
		s.dur = dur
		s.deck = deck
		s.curve = curve
		s.letterboxed = letterboxed
		s.late = late
		s.fill = fill
		s.anchor = anchor
		s.base = base
		s.upright = upright
		s.seat_follow = seat_follow
		s.ortho = ortho
		s.aspect = aspect
		s.cells = cells
		s.shadow = shadow
		s.shadow_rect = shadow_rect
		s.shadow_sun = shadow_sun
		s.depth = depth
		s.depth_range = depth_range
		s.ground_rgb = ground_rgb
		s.foot = foot
		s.origin = origin
		s.soft = soft
		s.layered = layered
		s.rng = gen
		return s













static var only_sheet: = ""


















enum PlateMode{OLD, MIXED, BLEND, SOLO}
static var plate_mode: int = PlateMode.MIXED
const PLATE_MODE_NAMES: = ["old", "mixed", "blend", "solo"]







static var xg_compress: = ""
static var _compressed: = {}










static var plate_style: = ""



const FIRE_OOMPH: = 1.18
const FIRE_OOMPH_SNOW: = 1.35



static func fire_oomph() -> float:
	if not BlastFlashFX.oomph:
		return 1.0
	return FIRE_OOMPH_SNOW if plate_style == "snow" else FIRE_OOMPH






















const BORROW: = {"desert": "snow", "grass": "snow"}
static var no_borrow: = UserArgs.args.has("--noborrow")
static var regrade_amount: = _arg_float("--regrade=", 1.0)











































const REGRADE: = {
	&"blast": [Vector3(0.759, 0.673, 0.565), Vector3.ZERO, 0.3], 
	&"strike": [Vector3(0.614, 0.43, 0.214), Vector3(0.039, 0.0, 0.0), 0.3], 
	&"dust": [Vector3(0.782, 0.674, 0.55), Vector3(0.0495, 0.03, 0.03), 1.0], 
	&"smoke": [Vector3(0.92, 0.86, 0.79), Vector3.ZERO, 1.0], 
}






const STYLE_SUN: = {"default": Vector2(-38.0, -73.4), "desert": Vector2(-23.2, -123.5), 
	"snow": Vector2(-28.6, -73.4), "grass": Vector2(-24.0, -73.4)}

























const REGRADE_GRASS: = {
	&"blast": [Vector3(0.651, 0.613, 0.553), Vector3.ZERO, 0.3], 
	&"strike": [Vector3(0.21, 0.145, 0.058), Vector3.ZERO, 0.3], 
	&"dust": [Vector3(0.5725, 0.5385, 0.4855), Vector3(0.0044, 0.0057, 0.0104), 1.0], 
	&"smoke": [Vector3(0.84, 0.78, 0.72), Vector3.ZERO, 1.0], 
}



static func _regrade_rows(family: StringName) -> Array:
	if family == &"smoke" and smoke_grade_arg != Vector3.ZERO:
		return [smoke_grade_arg, Vector3.ZERO, 1.0]
	if plate_style == "grass":
		return REGRADE_GRASS[family]
	return REGRADE[family]





static var smoke_grade_arg: = _arg_vec3("--smokegrade=")


static func _arg_vec3(prefix: String) -> Vector3:
	for a: String in UserArgs.args:
		if a.begins_with(prefix):
			var p: = a.substr(prefix.length()).split(",")
			if p.size() == 3:
				return Vector3(maxf(float(p[0]), 0.0), maxf(float(p[1]), 0.0), 
					maxf(float(p[2]), 0.0))
	return Vector3.ZERO


static func _arg_float(prefix: String, fallback: float) -> float:
	for a: String in UserArgs.args:
		if a.begins_with(prefix):
			return maxf(float(a.substr(prefix.length())), 0.0)
	return fallback




static func lender(style: String) -> String:
	return "" if no_borrow else str(BORROW.get(style, ""))





static func snow_look(style: String) -> bool:
	return style == "snow" or lender(style) == "snow"






static func regrade_for(take: String, style: String) -> float:
	var from: = lender(style)
	return regrade_amount if from != "" and take.ends_with("_" + from) else 0.0





static func set_regrade(mat: ShaderMaterial, family: StringName, amount: float) -> void :
	var r: Array = _regrade_rows(family)
	_set_param(mat, "regrade", amount)
	_set_param(mat, "regrade_gain", r[0])
	_set_param(mat, "regrade_lift", r[1])
	_set_param(mat, "regrade_keep", r[2])




static func regrade_color(c: Color, family: StringName, amount: float) -> Color:
	if amount <= 0.0:
		return c
	var r: Array = _regrade_rows(family)
	var g: Vector3 = r[0]
	var l: Vector3 = r[1]
	var lin: = c.srgb_to_linear()
	var out: = Color(minf(lin.r * g.x + l.x, 1.0), minf(lin.g * g.y + l.y, 1.0), 
		minf(lin.b * g.z + l.z, 1.0), c.a)
	return lin.lerp(out, minf(amount, 1.0)).linear_to_srgb()




static func style_sun(style: String) -> Vector3:
	var a: Vector2 = STYLE_SUN.get(style, STYLE_SUN["default"])
	return - (Basis.from_euler(Vector3(deg_to_rad(a.x), deg_to_rad(a.y), 0.0)) * Vector3.FORWARD)





static func sun_turn(from: Vector3, to: Vector3) -> float:
	var h0: = Vector2( - from.x, - from.z)
	var h1: = Vector2( - to.x, - to.z)
	if from.y <= 0.05 or to.y <= 0.05 or h0.length() < 0.001 or h1.length() < 0.001:
		return 0.0
	return h0.angle_to(h1)






static func style_path(path: String, style: String, borrow: = false) -> String:
	if style == "":
		return path
	var v: = path.get_basename() + "_" + style + "." + path.get_extension()
	if ResourceLoader.exists(v):
		return v
	var from: = lender(style) if borrow else ""
	if from != "" and not ResourceLoader.exists(path):
		var b: = path.get_basename() + "_" + from + "." + path.get_extension()
		if ResourceLoader.exists(b):
			return b
	return path



static func style_paths(paths: PackedStringArray, style: String, 
		borrow: = false) -> PackedStringArray:
	if style == "":
		return paths
	var out: = PackedStringArray()
	for p in paths:
		out.append(style_path(p, style, borrow))
	return out





enum Role{SOLO, UNDER, HERO, MIX}



static func plate_mode_named(n: String) -> int:
	return PLATE_MODE_NAMES.find(n.strip_edges().to_lower())























static func plate_hash(kind: int, at: Vector3) -> int:
	var h: = _mix32(kind * 668265261 + 374761393)
	h = _mix32(h ^ (floori(at.x) & 4294967295))
	h = _mix32(h ^ (floori(at.y) & 4294967295))
	return _mix32(h ^ (floori(at.z) & 4294967295))


static func _mix32(v: int) -> int:
	var h: = v & 4294967295
	h = ((h ^ (h >> 16)) * 73244475) & 4294967295
	h = ((h ^ (h >> 16)) * 73244475) & 4294967295
	return h ^ (h >> 16)





static func plate_pick(kind: int, at: Vector3, count: int, solo_share: float) -> Vector2i:
	var h: = plate_hash(kind, at)
	var alone: = float(h & 65535) / 65536.0 < solo_share
	return Vector2i((h >> 16) % maxi(count, 1), 1 if alone else 0)





static func plate_jitter(kind: int, at: Vector3, spread: float) -> float:
	var h: = _mix32(plate_hash(kind, at) ^ 1759714724)
	return 1.0 + spread * (float(h & 65535) / 65535.0 * 2.0 - 1.0)







static func mix_pick(kind: int, at: Vector3, count: int, share: float) -> Vector2i:
	var h: = _mix32(plate_hash(kind, at) ^ 1013904242)
	var on: = float(h & 65535) / 65536.0 < share
	return Vector2i((h >> 16) % maxi(count, 1), 1 if on else 0)










const GRAD_KIND: = Kind.BOMB_SMALL









const TOS_OVER_FROM: = 1.75


const TOS_FLASH_OVER: = 2.2





var _xg_sets: Array[SheetSet] = []



var _xg_hind: SheetSet = null
var _xg_hind_own: = false
var _xg_grad_own: = false



var _xg_room: SheetSet = null
var _room: Dictionary = {}
var _bind_room: Dictionary = {}




var _partner_sets: Array[SheetSet] = []




var _smoke_set: SheetSet = null
var _smoke_tracks: Array[Dictionary] = []



var _smoke_mid: Array[PackedVector2Array] = []
var _smoke_mid_dt: = PackedFloat32Array()


var _half_loaded: = false




var _burst_smoke: PackedByteArray = PackedByteArray()



var _smoke_open: = {}
const SMOKE_OPEN_METRES: = ["depth_scale", "contact_h", "soft_dist", "occlude_dist", 
	"contact_noise"]


static var current: ExplosionFX = null

static var no_smoke_plates: = UserArgs.args.has("--nosmokeplates")




static var no_smoke_borrow: = UserArgs.args.has("--nosmokeborrow")



static var no_deck_veil: = UserArgs.args.has("--nodeckveil")


static var no_smoke_open: = UserArgs.args.has("--nosmokeopen")



static var no_view_seat: = UserArgs.args.has("--noviewseat")










static var no_body_seat: = not UserArgs.args.has("--oldbodyseat")



static var old_part_sort: = UserArgs.args.has("--oldpartsort")



const PARTS_LEAD: = 0.5











static var wind_glide: = _wind_glide_arg()


const GLIDE_ONSET: = 1.0
const GLIDE_RAMP: = 2.0

const GLIDE_STILL: = 0.25
const GLIDE_SLOW: = 0.35
const GLIDE_FAST: = 1.3

const GLIDE_HASH_KIND: = 131
static var _glide_log: = UserArgs.args.has("--log")

var _burst_glide_k: = PackedFloat32Array()

var _gs_pos0: = PackedVector3Array()
var _gs_rect0: Array[Vector4] = []
var _gs_pivot0: = PackedVector2Array()


var _smoke_glide_t: = PackedFloat32Array()
var _smoke_pos0: = PackedVector3Array()
var _smoke_glide_k: = PackedFloat32Array()
var _smoke_glide_a0: = PackedFloat32Array()


static func _wind_glide_arg() -> float:
	for a: String in UserArgs.args:
		if a == "--nowindglide":
			return 0.0
		if a.begins_with("--windglide="):
			return maxf(float(a.substr(12)), 0.0)
	return 1.0






static func glide_k(at: Vector3) -> float:
	var u: = float(plate_hash(GLIDE_HASH_KIND, Vector3(at.x, 0.0, at.z)) & 65535) / 65536.0
	if u < GLIDE_STILL:
		return 0.0
	return lerpf(GLIDE_SLOW, GLIDE_FAST, (u - GLIDE_STILL) / (1.0 - GLIDE_STILL))





static func _glide_e(t: float) -> float:
	if t <= GLIDE_ONSET:
		return 0.0
	var x: = (t - GLIDE_ONSET) / GLIDE_RAMP
	if x < 1.0:
		return GLIDE_RAMP * (x * x * x - 0.5 * x * x * x * x)
	return GLIDE_RAMP * 0.5 + (t - GLIDE_ONSET - GLIDE_RAMP)




func _glide_smoke(s: int, k: float, a0: float) -> void :
	if _smoke_glide_t.size() != _smoke.size():
		_smoke_glide_t.resize(_smoke.size())
		_smoke_glide_t.fill(-1.0)
		_smoke_pos0.resize(_smoke.size())
		_smoke_glide_k.resize(_smoke.size())
		_smoke_glide_a0.resize(_smoke.size())
	_smoke_glide_t[s] = 0.0
	_smoke_pos0[s] = _smoke[s].global_position
	_smoke_glide_k[s] = k
	_smoke_glide_a0[s] = a0




func _plate_near(p: Vector3) -> int:
	var best: = -1
	var near: = 64.0
	for i in _bursts.size():
		if _burst_age[i] < 0.0 or _burst_smoke[i] != 0:
			continue
		var d: = Vector2(_burst_seat[i].x - p.x, _burst_seat[i].z - p.z).length_squared()
		if d < near:
			near = d
			best = i
	return best



static func _wind_glide_rate() -> Vector3:
	var w: = Weather.dir() * (Weather.strength * MuzzleBlastFX.WIND_MS * wind_glide)
	return Vector3(w.x, 0.0, w.y)




static func _turn_to_wind(v: Vector3) -> Vector3:
	var d: = Weather.dir() * Vector2(v.x, v.z).length()
	return Vector3(d.x, v.y, d.y)








var _xg_rng: RandomNumberGenerator = null
const XG_SEED: = 20260923





var _mix_set: SheetSet = null
var _mix_rng: RandomNumberGenerator = null
const MIX_SEED: = 20261104


var last_mix: = -1




const MIX_SORT_BACK: = 1.0


var _pinned_now: = false

var _burst_role: PackedInt32Array = PackedInt32Array()


var last_slots: = PackedInt32Array()




var _burst_eff: = 1.0
var _burst_realtime: = false



var _burst_blend: = false


var _smoke_rng: RandomNumberGenerator = null
const SMOKE_SEED: = 4271
var _last_grad: = false

var _burst_retire: PackedFloat32Array = PackedFloat32Array()

var _burst_pos: PackedFloat32Array = PackedFloat32Array()

var _smoke: Array[GPUParticles3D] = []
var _smoke_i: = 0




var _smoke_queue: Array = []


var _linger: Array[GPUParticles3D] = []
var _linger_i: = 0
var _linger_queue: Array = []
var _linger_ramps: = {}
var _linger_rng: RandomNumberGenerator = null



var _linger_heavy: Array[GPUParticles3D] = []
var _linger_heavy_fired: = PackedFloat32Array()
var _linger_clock: = 0.0
var _dust: Array[GPUParticles3D] = []
var _dust_i: = 0
var _chunks: Array[GPUParticles3D] = []
var _chunk_i: = 0


var _blast_smoke: Array[BlastSmoke] = []
var _blast_smoke_i: = 0
var _craters: Array[Decal] = []
var _crater_age: PackedFloat32Array = PackedFloat32Array()
var _crater_i: = 0


var _burst_tint: = Color.BLACK


var _burst_fill: = -1.0


var _burst_anchor: = -1.0

































const SMOKE_TINT_LIT: = 0.33


const SMOKE_TINT_MIN: = 0.45
const SMOKE_TINT_MAX: = 1.6





static func _lum(c: Color) -> float:
	return c.r * 0.2126 + c.g * 0.7152 + c.b * 0.0722












































const BURST_POOL: = 64




static var cuts: = {}
var _fired_ms: = {}
static func _cut(key: StringName) -> void :
	cuts[key] = int(cuts.get(key, 0)) + 1




func _note_reuse(p: Object, life: float, key: StringName) -> void :
	var now: = Time.get_ticks_msec()
	var id: = p.get_instance_id()
	_cut(StringName(String(key) + "_fired"))
	if _fired_ms.has(id) and float(now - int(_fired_ms[id])) < life * 1000.0:
		_cut(key)
	_fired_ms[id] = now


const BURST_RESERVE: = 16


const BURST_RETIRE: = 1.0



























const EMITTER_POOL: = 36



const HEAVY_TAIL_EMITTERS: = 1





const PUFF_FRAMES: = 2



const BURST_SHADER: = "res://shaders/explosion_fireball.gdshader"



const PLATE_SHADER: = "res://shaders/explosion_flipbook.gdshader"
const HAZE_SHADER: = "res://shaders/explosion_heat.gdshader"
const HeavyImpactFX: = preload("res://scripts/fx/heavy_artillery_impact_fx.gd")





var sun_dir: = Vector3(0.35, -1.0, 0.25)






var ground_sun: = Vector3.ZERO

var _shock: PlatePool = null
var _ring: PlatePool = null
var _debris: PlatePool = null
var _shadow: PlatePool = null
var _smoke_shadow: PlatePool = null


var _impact_shock: Node3D = null






const SKIRT_POOL: = 12
const GLOW_POOL: = 4
var _skirts: Array[GPUParticles3D] = []
var _skirt_i: = 0
var _glows: Array[OmniLight3D] = []
var _glow_age: PackedFloat32Array = PackedFloat32Array()
var _glow_e0: PackedFloat32Array = PackedFloat32Array()
var _glow_i: = 0


var _lit_own_fire: = false



var _burst_hero_big: = 0.0
var _burst_clear_t: = 0.0












const GSHADOW_POOL: = 24






const GSHADOW_RESERVE: = 8
const GSHADOW_RETIRE: = 1.0
var _gs_retire: = PackedFloat32Array()
var _gs_seq: = PackedInt64Array()
var _gs_n: = 0
const GSHADOW_SHADER: = "res://shaders/explosion_ground_shadow.gdshader"

const GCONTACT_SHADER: = "res://shaders/explosion_ground_contact.gdshader"

const GSHADOW_REACH: = 6.0
var _gshadows: Array[MeshInstance3D] = []
var _gshadow_i: = 0
var _burst_gshadow: PackedInt32Array = PackedInt32Array()












static var old_shadow_stack: = UserArgs.args.has("--oldshadowstack")
const GSHADOW_MERGE_SHADER: = "res://shaders/explosion_ground_shadow_merge.gdshader"


const GS_SLOTS: = 24
const GS_ROWS: = 6
var _gs_merge: ShaderMaterial = null


var _gs_mats: Array[ShaderMaterial] = []
var _gs_data: = PackedVector4Array()
var _gs_sheets: Array[Texture2D] = []

var _gs_live: = 0


var _gs_near: = PackedInt32Array()
var _gs_near_ms: = 0
var _gs_near_view: = Vector3.ZERO



const GS_NEAR_MS: = 250
const GS_NEAR_MARGIN: = 3.0


var _burst_layered: PackedByteArray = PackedByteArray()


var _burst_hero_slot: = -1
var _burst_hero_bag: SheetSet = null
var _burst_hero_k: = -1


var _dome: ShockDomeFX = null



var _cloud: ShockCloudFX = null



var _wdome: CondensationDomeFX = null



var _flash: BlastFlashFX = null



var _last_dome: = -1.0
var _last_flash: = 0.0






const PLATE_POOL: = 8










func _shadow_reach() -> float:
	var flat: = Vector2(sun_dir.x, sun_dir.z).length()
	return clampf(flat / maxf(absf(sun_dir.y), 0.001), 0.0, 2.4)




















func _shadow_spin() -> float:
	var b: = _shadow_bearing()
	if b == Vector3.ZERO:
		return 0.0













	return atan2(b.x, - b.z) + PI * 0.5 + deg_to_rad(preset.shadow_spin)\
	if preset != null else atan2(b.x, - b.z) + PI * 0.5








func _shadow_stretch() -> float:
	if preset == null:
		return 1.0
	if preset.shadow_stretch >= 0.0:
		return preset.shadow_stretch
	var up: = absf(sun_dir.y)
	return clampf(1.0 / maxf(up, 0.001), 1.0, 3.0)













func _shadow_bearing() -> Vector3:
	var flat: = Vector3(sun_dir.x, 0.0, sun_dir.z)
	if flat.length_squared() <= 0.001:
		return Vector3.ZERO
	var b: = flat.normalized()



	if preset != null and absf(preset.shadow_turn) > 0.001:
		b = b.rotated(Vector3.UP, deg_to_rad(preset.shadow_turn))
	return b









class PlatePool:
	var mesh: Array[MeshInstance3D] = []
	var mats: Array[ShaderMaterial] = []
	var age: PackedFloat32Array = PackedFloat32Array()



	var born: PackedFloat32Array = PackedFloat32Array()






	var stretch_of: PackedFloat32Array = PackedFloat32Array()




	var glide: = Vector3.ZERO
	var glide_from: = 0.0
	var vel: PackedVector3Array = PackedVector3Array()
	var from: PackedFloat32Array = PackedFloat32Array()
	var pos0: PackedVector3Array = PackedVector3Array()
	var next: = 0
	var dur: = 1.0
	var size: = 10.0
	var lift: = 0.0
	var roll: = 0.0




	var grow: = 1.0


	var rise: = 0.0


	var wane: = 0.8















	func fire(at: Vector3, scale: float, offset: = Vector3.ZERO, 
			metres: = Vector3.ZERO, spin: = INF, stretch: = 1.0, layer: = 1) -> void :
		if mesh.is_empty():
			return
		var i: = _claim()

		TunnelNet.relayer(mesh[i], layer)
		var big: = size * scale
		mesh[i].global_position = at + Vector3.UP * (big * lift)\
		+ offset * big + metres






		mesh[i].scale = Vector3(big, big * stretch, big)
		stretch_of[i] = stretch
		if i < vel.size():
			vel[i] = glide
			from[i] = glide_from
			pos0[i] = mesh[i].global_position
		glide = Vector3.ZERO
		glide_from = 0.0
		mesh[i].visible = true
		age[i] = 0.0
		born[i] = big
		mats[i].set_shader_parameter("progress", 0.0)
		mats[i].set_shader_parameter("fade", 1.0 if rise <= 0.0 else 0.0)
		mats[i].set_shader_parameter("roll", 
			spin if is_finite(spin) else randf_range( - roll, roll))
















	func _claim() -> int:
		var n: = mesh.size()
		for k in n:
			var i: = (next + k) % n
			if age[i] < 0.0:
				next = (i + 1) % n
				return i
		var worst: = 0
		var most: = -1.0
		for i in n:
			if age[i] > most:
				most = age[i]
				worst = i
		next = (worst + 1) % n
		ExplosionFX._cut(&"platepool_stolen")
		return worst

	func tick(delta: float) -> void :
		for i in mesh.size():
			if age[i] < 0.0:
				continue
			age[i] += delta
			var t: float = age[i] / maxf(dur, 0.01)
			if t >= 1.0:
				age[i] = -1.0
				mesh[i].visible = false
				continue
			mats[i].set_shader_parameter("progress", t)
			if i < vel.size() and vel[i] != Vector3.ZERO:
				mesh[i].global_position = pos0[i] + vel[i] * (ExplosionFX._glide_e(from[i]
					+ age[i]) - ExplosionFX._glide_e(from[i]))
			var k: = 1.0 - smoothstep(wane, 1.0, t)
			if rise > 0.0:
				k *= smoothstep(0.0, rise, t)
			mats[i].set_shader_parameter("fade", k)
			if grow != 1.0:
				var g: float = born[i] * lerpf(1.0, grow, t)
				var st: float = stretch_of[i] if i < stretch_of.size() else 1.0
				mesh[i].scale = Vector3(g, g * st, g)

	func clear() -> void :
		for i in mesh.size():
			age[i] = -1.0
			mesh[i].visible = false





	func dispose() -> void :
		for m in mesh:
			if is_instance_valid(m):
				if m.get_parent() != null:
					m.get_parent().remove_child(m)
				m.queue_free()
		mesh.clear()
		age = PackedFloat32Array()
		born = PackedFloat32Array()
		vel = PackedVector3Array()
		from = PackedFloat32Array()
		pos0 = PackedVector3Array()
		mats.clear()
		next = 0


















func _teardown() -> void :
	for c in get_children():
		remove_child(c)
		c.queue_free()
	_bursts.clear()
	_burst_mats.clear()
	_burst_age = PackedFloat32Array()
	_burst_dur = PackedFloat32Array()
	_burst_punch = PackedFloat32Array()
	_burst_tail = PackedFloat32Array()
	_burst_curve.clear()
	_burst_norm = PackedFloat32Array()
	_burst_base.clear()
	_burst_cells.clear()
	_burst_seat = PackedVector3Array()
	_burst_big = PackedFloat32Array()
	_burst_follow = PackedFloat32Array()
	_burst_ground = PackedVector3Array()
	_burst_rise = PackedFloat32Array()
	_burst_side = PackedFloat32Array()
	_burst_pull = PackedFloat32Array()
	_burst_below = PackedFloat32Array()
	_burst_sort = PackedFloat32Array()
	_burst_viewed = PackedByteArray()
	_burst_vx = PackedVector3Array()
	_burst_vz = PackedVector3Array()
	_burst_body = PackedInt32Array()
	_burst_body_m = PackedFloat32Array()
	_burst_shift = PackedVector3Array()
	_burst_role = PackedInt32Array()
	_burst_retire = PackedFloat32Array()
	_burst_pos = PackedFloat32Array()
	last_slots = PackedInt32Array()
	_burst_i = 0
	_sets.clear()
	_xg_sets.clear()
	_partner_sets.clear()
	_xg_rng = null
	_pinned_now = false
	_smoke.clear()
	_smoke_i = 0
	_smoke_queue.clear()
	_linger.clear()
	_linger_i = 0
	_linger_queue.clear()
	_linger_heavy.clear()
	_linger_heavy_fired = PackedFloat32Array()
	_dust.clear()
	_dust_i = 0
	_chunks.clear()
	_chunk_i = 0
	_blast_smoke.clear()
	_blast_smoke_i = 0
	_craters.clear()
	_crater_age = PackedFloat32Array()
	_crater_i = 0
	_burning_spare = null
	_shock = null
	_ring = null
	_debris = null
	_shadow = null
	_smoke_shadow = null
	_impact_shock = null
	_cloud = null
	_skirts.clear()
	_skirt_i = 0
	_glows.clear()
	_glow_age = PackedFloat32Array()
	_glow_e0 = PackedFloat32Array()
	_glow_i = 0
	_gshadows.clear()
	_gs_mats.clear()
	_gshadow_i = 0
	_burst_gshadow = PackedInt32Array()
	_gs_merge = null
	_gs_live = 0
	_burst_layered = PackedByteArray()
	_smoke_set = null
	_smoke_tracks.clear()
	_smoke_mid.clear()
	_smoke_mid_dt = PackedFloat32Array()
	_burst_smoke = PackedByteArray()
	_smoke_open.clear()


func setup(p: ExplosionPreset) -> void :

	FxPin.pin(self)
	preset = p
	current = self
	_teardown()





	_prewarm_burning_column()
	_build_bursts()
	if preset.smoke_enabled:
		_build_smoke()
	_build_ground_layers()
	_build_linger()
	if preset.dust_enabled:
		_build_dust()
	if preset.chunk_enabled:
		_build_chunks()
	if preset.crater_enabled:
		_build_craters()

	if preset.blast_smoke_enabled:
		_build_blast_smoke()
	_build_plates()
	if preset.heavy_shock_enabled or preset.armour_shock_enabled\
	or preset.rocket_shock_enabled or preset.air_bomb_shock_enabled:
		_impact_shock = HeavyImpactFX.new()
		_impact_shock.name = "ArmouredImpactPressure"
		add_child(_impact_shock)
		_impact_shock.build()
	if preset.air_bomb_dome_enabled and ShockDomeFX.enabled:
		_dome = ShockDomeFX.new()
		_dome.name = "BombPressureDome"
		add_child(_dome)
		_dome.build()
	if ShockCloudFX.enabled:
		_cloud = ShockCloudFX.new()
		_cloud.name = "CondensationShell"
		add_child(_cloud)
		_cloud.build()
	if CondensationDomeFX.enabled:
		_wdome = CondensationDomeFX.new()
		_wdome.name = "WhiteShockwave"
		add_child(_wdome)
		_wdome.build()
	if BlastFlashFX.enabled:
		_flash = BlastFlashFX.new()
		_flash.name = "BlastFlash"
		add_child(_flash)
		_flash.build()




func _build_bursts() -> void :
	if not _load_bags():
		return



	if not _bursts.is_empty():
		return

	var shader: Shader = load(BURST_SHADER if preset.lit else PLATE_SHADER)
	var haze: Shader = load(HAZE_SHADER) if preset.haze_enabled else null
	var quad: = QuadMesh.new()
	quad.size = Vector2.ONE

	quad.subdivide_depth = BURST_ROWS

	for i in BURST_POOL:
		var mat: = ShaderMaterial.new()
		mat.shader = shader


		mat.set_shader_parameter("fire_energy", preset.fire_energy * fire_oomph())
		mat.set_shader_parameter("smoke_tint", preset.smoke_tint)
		mat.set_shader_parameter("density", preset.smoke_density)
		mat.set_shader_parameter("soft_dist", preset.soft_dist)
		mat.set_shader_parameter("progress", 1.0)
		mat.set_shader_parameter("fade", 0.0)
		if preset.lit:
			mat.set_shader_parameter("normal_strength", preset.normal_strength)
			mat.set_shader_parameter("light_wrap", preset.light_wrap)
			mat.set_shader_parameter("scatter_gain", preset.scatter_gain)
			mat.set_shader_parameter("scatter_sharp", preset.scatter_sharp)
			mat.set_shader_parameter("blackbody_mix", preset.blackbody_mix)
			mat.set_shader_parameter("temp_cool", preset.temp_cool)
			mat.set_shader_parameter("temp_hot", preset.temp_hot)
			mat.set_shader_parameter("fire_gamma", preset.fire_gamma)
			mat.set_shader_parameter("cool_to", preset.cool_to)
			mat.set_shader_parameter("cool_bias", preset.cool_bias)
			mat.set_shader_parameter("alpha_lift", preset.alpha_lift)
			mat.set_shader_parameter("dissolve_soft", preset.dissolve_soft)
			mat.set_shader_parameter("dissolve_noise", preset.dissolve_noise)
			mat.set_shader_parameter("dissolve_scale", preset.dissolve_scale)
			mat.set_shader_parameter("edge_noise", preset.edge_noise)
			mat.set_shader_parameter("edge_scale", preset.edge_scale)
			mat.set_shader_parameter("shade_noise", preset.shade_noise)
			mat.set_shader_parameter("shade_scale", preset.shade_scale)
		if haze != null:




			var hm: = ShaderMaterial.new()
			hm.shader = haze
			hm.set_shader_parameter("swell", preset.haze_swell)
			hm.set_shader_parameter("strength", preset.haze_strength)
			hm.set_shader_parameter("strength_falloff", preset.haze_falloff)
			hm.set_shader_parameter("churn", preset.haze_churn)
			hm.set_shader_parameter("opacity", preset.haze_opacity)
			hm.set_shader_parameter("soft_dist", preset.soft_dist)
			hm.set_shader_parameter("progress", 1.0)
			hm.set_shader_parameter("fade", 0.0)
			mat.next_pass = hm

		var mi: = MeshInstance3D.new()
		mi.mesh = quad
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF



		mi.custom_aabb = AABB(Vector3.ONE * -1.5, Vector3.ONE * 3.0)







		mi.sorting_use_aabb_center = false
		mi.visible = false
		add_child(mi)
		_bursts.append(mi)
		_burst_mats.append(mat)
		_burst_age.append(-1.0)
		_burst_base.append(PackedFloat32Array())
		_burst_cells.append(PackedFloat32Array())
		_burst_gshadow.append(-1)
		_burst_layered.append(0)
		_burst_seat.append(Vector3.ZERO)
		_burst_big.append(1.0)
		_burst_follow.append(1.0)
		_burst_ground.append(Vector3.ZERO)
		_burst_rise.append(0.0)
		_burst_side.append(0.0)
		_burst_pull.append(0.0)
		_burst_below.append(-1.0)
		_burst_sort.append(0.0)
		_burst_viewed.append(0)
		_burst_vx.append(Vector3.ZERO)
		_burst_vz.append(Vector3.ZERO)
		_burst_body.append(-1)
		_burst_body_m.append(1.0)
		_burst_shift.append(Vector3.ZERO)
		_burst_dur.append(preset.burst_time)
		_burst_punch.append(1.0)
		_burst_tail.append(0.8)
		_burst_curve.append(preset.curve(Kind.GRENADE))
		_burst_norm.append(-1.0)
		_burst_role.append(Role.SOLO)
		_burst_retire.append(-1.0)
		_burst_pos.append(0.0)
		_burst_smoke.append(0)
		_burst_glide_k.append(0.0)











const SMALL_PLATES: = 2
static var small_plates_on: bool = not UserArgs.args.has("--oldsmallplates")


func _load_bags(full: = false) -> bool:
	_sets.clear()
	_xg_sets.clear()
	_partner_sets.clear()
	_pinned_now = false
	_half_loaded = FxSheets.half









	var hollow: = not full and plate_mode == PlateMode.SOLO and only_sheet == ""
	var air: = _load_set(_pinned(preset.sheet_paths), hollow)
	var ground: = _load_set(_pinned(preset.vehicle_sheet_paths), hollow)
	var bomb: = _load_set(_pinned(preset.bomb_sheet_paths), hollow)





	if only_sheet != "":
		var pin: = air
		if pin.is_empty():
			pin = ground
		if pin.is_empty():
			pin = bomb


		for list: PackedStringArray in preset.xg_lists():
			if not pin.is_empty():
				break
			pin = _load_set(_pinned(style_paths(list, plate_style, true)))
			pin.layered = true
			_compress_set(pin)
		if pin.is_empty():


			push_warning("ExplosionFX: --sheet=%s matched no baked plate -- "
				%only_sheet + "falling back to the full bags. Check the "
				+ "filenames in Assets/Explosions/baked/.")
			air = _load_set(preset.sheet_paths)
			ground = _load_set(preset.vehicle_sheet_paths)
			bomb = _load_set(preset.bomb_sheet_paths)
		else:
			air = pin
			ground = pin
			bomb = pin
			_pinned_now = true
			print("[explosions] pinned to --sheet=%s (%d plate(s), every kind)"
				%[only_sheet, pin.tex.size()])
	if air.is_empty():
		push_warning("ExplosionFX: no burst sheets loaded -- fireball disabled.")
		return false




	if ground.is_empty():
		push_warning("ExplosionFX: no grounded sheets -- shells and wrecks will "
			+ "use the airburst footage. Bake rows 6-7 with "
			+ "tools/bake_flipbook_grid.py --anchor bottom.")
		ground = air



	if bomb.is_empty():
		push_warning("ExplosionFX: no bomb sheets -- BOMB and BOMB_SMALL will "
			+ "use the airburst footage. Bake one with "
			+ "tools/bake_greenscreen.py --key black.")
		bomb = air
	_sets.resize(Kind.size())
	_sets[Kind.GRENADE] = air
	_sets[Kind.ROCKET] = air
	_sets[Kind.SHELL] = ground
	_sets[Kind.VEHICLE] = ground
	_sets[Kind.BOMB] = bomb
	_sets[Kind.BOMB_SMALL] = bomb
	_sets[Kind.HEAVY_ARTILLERY] = bomb
	_sets[Kind.AIR_BOMB] = bomb







	var none: = SheetSet.new()
	_xg_sets.resize(Kind.size())
	for k in Kind.size():
		_xg_sets[k] = none
	_xg_hind = none
	_xg_room = none
	_xg_hind_own = false
	_xg_grad_own = false
	_mix_set = null
	if plate_mode != PlateMode.OLD and not _pinned_now:
		var lists: Array = preset.xg_lists()


		for i in lists.size():
			lists[i] = style_paths(lists[i], plate_style, true)




		if FxSheets.tank_small and small_plates_on:
			var kept: = 0
			var was: = 0
			for i in lists.size():
				var l: PackedStringArray = lists[i]
				was += l.size()
				if l.size() > SMALL_PLATES:
					lists[i] = l.slice(0, SMALL_PLATES)
				kept += (lists[i] as PackedStringArray).size()
			print("[explosions] a small machine: %d of %d layered plates loaded (%d a list)" % [kept, was, SMALL_PLATES])
		var xgren: = _load_set(lists[0])
		var xrock: = _load_set(lists[1])
		var xshell: = _load_set(lists[2])
		var xwreck: = _load_set(lists[3])
		var xbomb: = _load_set(lists[4])


		var xgrad: = _load_set(lists[5])
		var xhind: = _load_set(lists[6])


		var xtank: = xshell
		if xgren.is_empty():
			xgren = xrock
		if xrock.is_empty():
			xrock = xgren
		if xshell.is_empty():
			xshell = xwreck


		_xg_grad_own = not xgrad.is_empty()
		if not _xg_grad_own:
			xgrad = xbomb
		_xg_hind_own = not xhind.is_empty()
		if not _xg_hind_own:
			xhind = xrock
		if _xg_rng == null:
			_xg_rng = RandomNumberGenerator.new()
			_xg_rng.seed = XG_SEED
		var compressed: = {}
		for x: SheetSet in [xgren, xrock, xshell, xwreck, xbomb, xgrad, xhind]:
			x.rng = _xg_rng
			x.layered = true

			if not compressed.has(x):
				compressed[x] = true
				_compress_set(x)
		_xg_sets[Kind.GRENADE] = xgren
		_xg_sets[Kind.ROCKET] = xrock
		_xg_sets[Kind.SHELL] = xshell
		_xg_sets[Kind.VEHICLE] = xwreck
		_xg_sets[Kind.BOMB] = xbomb
		_xg_sets[Kind.BOMB_SMALL] = xgrad
		_xg_hind = xhind
		_xg_sets[Kind.HEAVY_ARTILLERY] = xbomb
		_xg_sets[Kind.AIR_BOMB] = xbomb

		if RoomBlast.on and not preset.xg_room_sheet_paths.is_empty():
			_xg_room = _load_set(style_paths(preset.xg_room_sheet_paths, plate_style, true))
			if not _xg_room.is_empty():
				_xg_room.rng = _xg_rng
				_xg_room.layered = true
				_compress_set(_xg_room)
		if not xtank.is_empty():
			if _mix_rng == null:
				_mix_rng = RandomNumberGenerator.new()
				_mix_rng.seed = MIX_SEED
			_mix_set = xtank.twin(_mix_rng)


		if hollow:
			for k in Kind.size():
				if _xg_sets[k].is_empty():
					hollow = false
			if not hollow:
				return _load_bags(true)


		var twins: = {}
		_partner_sets.resize(Kind.size())
		for k in Kind.size():
			if not twins.has(_sets[k]):
				twins[_sets[k]] = _sets[k].twin(_xg_rng)
			_partner_sets[k] = twins[_sets[k]]
	_load_smoke()
	return true







func _load_smoke() -> void :
	_smoke_set = null
	_smoke_tracks.clear()
	_smoke_mid.clear()
	_smoke_mid_dt = PackedFloat32Array()
	if preset == null or not preset.smoke_plates or no_smoke_plates or _pinned_now:
		return
	var paths: = smoke_paths(preset.smoke_sheet_paths, plate_style)
	var s: = _load_set(paths, false, &"smoke")
	if s.is_empty() or s.tex.size() != paths.size():
		return
	s.layered = true
	_compress_set(s)
	for p in paths:


		var track_path: String = p.get_basename() + "_conceal.json"
		if SmokeCloud.seen_on and FileAccess.file_exists(p.get_basename() + "_conceal_seen.json"):
			track_path = p.get_basename() + "_conceal_seen.json"
		var track: = _read_track(track_path)
		_smoke_tracks.append(track)


		var times: PackedFloat32Array = track.get("times", PackedFloat32Array())
		var dt: = maxf(times[1] - times[0], 0.05) if times.size() >= 2 else 0.5
		var mid: = PackedVector2Array()
		if track.has("cyl"):
			var cyl: Array[PackedFloat32Array] = track.cyl
			mid = body_path(cyl, dt)
		_smoke_mid.append(mid)
		_smoke_mid_dt.append(dt)
	_smoke_set = s





















static func smoke_paths(paths: PackedStringArray, style: String) -> PackedStringArray:
	var own: = PackedStringArray()
	var lent: = PackedStringArray()
	var fallback: = PackedStringArray()
	var from: = "" if no_smoke_borrow else lender(style)
	for p in paths:
		var sp: = style_path(p, style)
		if sp != p:
			own.append(sp)
		elif ResourceLoader.exists(p):
			fallback.append(p)
		if from != "":
			var lp: = style_path(p, from)
			if lp != p and jet_take(lp):
				lent.append(lp)
	var own_jets: = PackedStringArray()
	for p in own:
		if jet_take(p):
			own_jets.append(p)
	if not own_jets.is_empty():
		return own_jets
	if not lent.is_empty():
		return lent
	return own if not own.is_empty() else fallback






static func jet_take(path: String) -> bool:
	if _jet_cache.has(path):
		return _jet_cache[path]
	var jet: = false
	var track: = path.get_basename() + "_conceal.json"
	if FileAccess.file_exists(track):
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(track))
		jet = v is Dictionary and not bool((v as Dictionary).get("opening", true))
	_jet_cache[path] = jet
	return jet
static var _jet_cache: = {}




func smoke_summary() -> String:
	if _smoke_set == null or _smoke_set.is_empty():
		return "smoke plates off on %s: the particle cloud"\
		%(plate_style if plate_style != "" else "the default style")
	var names: = PackedStringArray()
	for t in _smoke_set.tex:
		names.append(_plate_name(t).trim_prefix("exp_xg_hq_smoke_"))
	var rg: = regrade_for(_plate_name(_smoke_set.tex[0]), plate_style)
	var lent: = " (the %s's jets, graded x%.2f)" % [lender(plate_style), rg] if rg > 0.0 else ""
	return "smoke plates %s%s: %s" % [plate_style if plate_style != "" else "default", 
		lent, ", ".join(names)]






static func _read_track(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_warning("ExplosionFX: no concealment track at %s" % path)
		return {}
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not v is Dictionary:
		return {}
	var d: Dictionary = v
	var times: Array = d.get("times_s", [])
	var discs: Array = d.get("discs", [])
	var reach: Array = d.get("reach_m", [])
	if times.size() < 2 or discs.size() != times.size() or reach.size() != times.size():
		return {}
	var t: = PackedFloat32Array()
	for i in times.size():
		t.append(float(times[i]))


	var r: = PackedFloat32Array()
	var cyl: Array[PackedFloat32Array] = []
	for ds: Array in discs:
		var flat: = PackedFloat32Array()
		var far: = 0.0
		for c: Array in ds:
			if c.size() == 5:
				for v2 in c:
					flat.append(float(v2))
				var h: = Vector2(float(c[0]), float(c[1])).length() + float(c[2])
				far = maxf(far, sqrt(h * h + float(c[4]) * float(c[4])))
		cyl.append(flat)
		r.append(far)



	return {"times": t, "cyl": cyl, "reach": r, "open": bool(d.get("opening", true))}



func has_smoke_plates() -> bool:
	return _smoke_set != null and not _smoke_set.is_empty() and not _bursts.is_empty()






static func smoke_pick(at: Vector3, count: int) -> int:
	if count <= 0:
		return -1
	return posmod(plate_hash(SMOKE_HASH_KIND, at), count)

const SMOKE_HASH_KIND: = 97







func smoke_vary(at: Vector3) -> Vector2:
	var u: = float(plate_hash(SMOKE_HASH_KIND + 1, at) & 65535) / 65535.0
	var v: = float(plate_hash(SMOKE_HASH_KIND + 2, at) & 65535) / 65535.0
	return Vector2(1.0 + (u * 2.0 - 1.0) * preset.smoke_vary_size, 
		1.0 + (v * 2.0 - 1.0) * preset.smoke_vary_bright)











func smoke_plate(at: Vector3, ground_y: float, k: int, size_k: = 1.0, room: Dictionary = {}, dur_k: = 1.0, 
		keep: = PackedFloat32Array()) -> int:
	if not has_smoke_plates() or k < 0 or k >= _smoke_set.tex.size():
		return -1
	var i: = _claim_burst()
	if i < 0:
		return -1
	var held: = not room.is_empty()


	_layer = TunnelNet.fx_layer(at)
	var s: = _smoke_set

	var vary: = smoke_vary(at)

	var big: float = s.ortho[k] * preset.smoke_plate_scale * vary.x * size_k


	_bind_room = room
	_bind(i, s, k, at, ground_y, Kind.GRENADE, big, Role.SOLO, s.dur[k] * dur_k, 
		preset.smoke_plate_tail, 0.0, Vector2.ZERO, 0.0, 0.0)
	_bind_room = {}

	_burst_smoke[i] = 4 if held else 1
	if not held and not keep.is_empty():
		_bind_keep_out(_burst_mats[i], keep)


	set_regrade(_burst_mats[i], &"smoke", regrade_for(_plate_name(s.tex[k]), plate_style))


	_set_param(_burst_mats[i], "ground_tint_mix", 0.0)








	_set_param(_burst_mats[i], "deck_veil", 0.0 if no_deck_veil else 1.0)
	_set_param(_burst_mats[i], "deck_veil_h", preset.smoke_deck_veil_h)











	var cam: = get_viewport().get_camera_3d() if is_inside_tree() else null
	var back: = Vector3(0.57735, 0.57735, 0.57735)
	var up_y: = 0.8165
	if cam != null:
		back = cam.global_transform.basis.z.normalized()
		up_y = clampf(cam.global_transform.basis.y.y, 0.2, 1.0)
	var below: float = maxf(s.origin[k].y - maxf(s.deck[k], 0.0), 0.0) * big

	var slide: = 0.0 if held else smoke_slide(below, up_y, back.y)
	_bursts[i].global_position += back * slide



	_bursts[i].sorting_offset -= slide



	_burst_below[i] = below
	if _burst_viewed[i] == 0:
		_burst_viewed[i] = 2



	_burst_body[i] = k if k < _smoke_mid.size() and not _smoke_mid[k].is_empty() else -1
	_burst_body_m[i] = big / s.ortho[k] if s.ortho[k] > 0.0 else 1.0
	if held:
		_bind_room_smoke(_burst_mats[i])

		_burst_viewed[i] = 0
		if room.has("to"):
			_room_spots[i] = [room["from"], room["to"], ground_y, maxf(dur_k, 0.05)]





	if float(_burst_mats[i].get_shader_parameter("contact_h")) > 0.0:
		_set_param(_burst_mats[i], "contact_h", preset.smoke_contact_height)

	if not held:
		_fire_ground_shadow(i, Vector3(at.x, ground_y, at.z), big, s, k)
	if _burst_gshadow[i] >= 0:
		_set_param(_gs_mats[_burst_gshadow[i]], 
			"contact_opacity", preset.smoke_contact_smoke)





	_set_param(_burst_mats[i], "pm_srgb", preset.xg_pm_srgb)
	_set_param(_burst_mats[i], "sheet_aa", preset.xg_sheet_aa)



	_set_param(_burst_mats[i], "heat_scale", 0.0)


	_set_param(_burst_mats[i], "smoke_tint", preset.smoke_plate_tint * (vary.y * (ROOM_SMOKE.ROOM_TINT if held else 1.0)))



	if preset.smoke_grow_time > 0.0 and not no_smoke_open and bool(smoke_track(k).get("open", true)):
		var m: = _burst_mats[i]
		var base: = {}
		for key: String in SMOKE_OPEN_METRES:
			base[key] = float(m.get_shader_parameter(key))
		_smoke_open[i] = {"base": base, "rect": m.get_shader_parameter("gs_rect"), 
			"pivot": Vector2(at.x, at.z), "wrap": float(m.get_shader_parameter("edge_wrap"))}
		_set_param(m, "grow_at", s.origin[k])
		_grow_smoke(i, 0.0)
	_keep_reserve()
	return i













const NUKE_SHEET: = "res://Assets/Explosions/baked/exp_xg_nuke_3.png"









const NUKE_SCALE: = 1.125 * NukeStrike.SIZE / 0.45









const NUKE_BALL_LEAD: = 3.2 * sqrt(NUKE_SCALE / 1.125)






const NUKE_GROUND_FEATHER: = 14.0 * NukeStrike.SIZE
const NUKE_CONTACT: = 10.0 * NukeStrike.SIZE
const NUKE_CONTACT_NOISE: = 16.0 * NukeStrike.SIZE
const NUKE_CONTACT_RAGGED: = 0.6




const NUKE_NEAR: = 60.0 * NukeStrike.SIZE






const NUKE_TAIL: = 0.8





static var CLOTH_PULL: = 1.6

var _on_cloth: = false




const NUKE_DEPTH_BIAS: = 30.0 * NukeStrike.SIZE






const NUKE_SORT_LEAD: = 60.0 * NukeStrike.SIZE


const NUKE_FOOT_MARGIN: = 6.0 * NukeStrike.SIZE




static var nuke_depth: = not UserArgs.args.has("--nonukedepth")


const NUKE_SORT_TIE: = 2.0
var _nuke_depth_mat: ShaderMaterial = null
var _nuke_set: SheetSet = null
var _nuke_path: = ""









var _nuke_slide: = 0.0


var _nuke_held: = {}



var _cook_slide: = {}




static func nuke_path(style: String) -> String:
	var own: = style_path(NUKE_SHEET, style)
	if own != NUKE_SHEET:
		return own
	if not no_borrow and style != "snow":
		var snow: = style_path(NUKE_SHEET, "snow")
		if snow != NUKE_SHEET:
			return snow
	return NUKE_SHEET if ResourceLoader.exists(NUKE_SHEET) else ""






func prefetch_nuke() -> Array:
	var path: = nuke_path(plate_style)
	if path == "":
		return []
	FxSheets.judge_nuke()
	var names: Array[String] = [path]
	var meta: = _sheet_meta(path)
	var dir: = path.get_base_dir() + "/"
	for key in ["data_sheet", "flow_sheet", "depth_sheet", "ground_sheet", "soft_sheet"]:
		var f: = str(meta.get(key, ""))
		if f != "":
			names.append(dir + f)
	var out: Array = []
	for n in names:

		var p: = FxSheets.path(n)
		if ResourceLoader.exists(p) and ResourceLoader.load_threaded_request(p) == OK:
			out.append(p)
	return out



func release_nuke(paths: Array) -> void :
	for n in paths:
		if ResourceLoader.load_threaded_get_status(n) == ResourceLoader.THREAD_LOAD_LOADED:
			ResourceLoader.load_threaded_get(n)
	_nuke_set = null
	_nuke_path = ""



func nuke_duration() -> float:
	return _nuke_set.dur[0] * sqrt(NUKE_SCALE) if _nuke_set != null and not _nuke_set.is_empty() else 0.0











func nuke_seek(i: int, age: float, show: float) -> bool:
	if i < 0 or i >= _bursts.size() or _burst_age[i] < 0.0 or _burst_smoke[i] != 2:
		_nuke_held.erase(i)
		return false
	var a: = clampf(age, 0.0, _burst_dur[i] * 0.999)
	_burst_age[i] = a
	_burst_pos[i] = clampf(_integrate(a, _burst_punch[i], SPEED_STEPS, _burst_curve[i])
		/ _burst_norm[i], 0.0, 1.0)
	_nuke_held[i] = clampf(show, 0.0, 1.0)
	var m: = _burst_mats[i]
	_set_param(m, "progress", _burst_pos[i])
	if not _burst_cells[i].is_empty():
		_set_param(m, "cell_pos", _cell_at(_burst_cells[i], _burst_pos[i]))
	_set_param(m, "fade", _nuke_held[i])
	return true







func nuke_plate(at: Vector3, ground_y: float, lead: = 0.0) -> int:
	var path: = nuke_path(plate_style)
	if path == "" or _bursts.is_empty():
		return -1
	if _nuke_set == null or _nuke_path != path:
		var s0: = _load_set(PackedStringArray([path]), false, &"blast")
		if s0.is_empty():
			return -1
		s0.layered = true
		_compress_set(s0)
		_nuke_set = s0
		_nuke_path = path
	var i: = _claim_burst()
	if i < 0:
		return -1
	var s: = _nuke_set
	var big: float = s.ortho[0] * NUKE_SCALE
	var dur: float = s.dur[0] * sqrt(NUKE_SCALE)
	_layer = 1
	_bind(i, s, 0, at, ground_y, Kind.AIR_BOMB, big, Role.SOLO, dur, NUKE_TAIL, 0.0, 
		Vector2.ZERO, 0.0, 0.0)
	_burst_smoke[i] = 2

	_burst_punch[i] = 1.0
	_burst_norm[i] = maxf(_integrate(dur, 1.0, SPEED_STEPS, _burst_curve[i]), 0.0001)
	var m: = _burst_mats[i]

	var soft: Texture2D = s.soft[0] if not s.soft.is_empty() else null
	_set_param(m, "pm_srgb", preset.xg_pm_srgb)
	_set_param(m, "opacity", preset.xg_opacity)
	_set_param(m, "border_feather", preset.xg_border_feather)
	_set_param(m, "soft_sheet", soft)
	_set_param(m, "has_soft", soft != null)
	_set_param(m, "soft_feather", preset.xg_feather if soft != null else 0.0)
	_set_param(m, "soft_body", preset.xg_feather_body)
	_set_param(m, "sheet_aa", preset.xg_sheet_aa)
	_set_param(m, "sheet_sharpen", preset.xg_sharpen if soft != null else 0.0)
	_set_param(m, "contact_h", NUKE_CONTACT)
	_set_param(m, "contact_noise", NUKE_CONTACT_NOISE)
	_set_param(m, "contact_ragged", NUKE_CONTACT_RAGGED)
	_set_param(m, "ground_feather", NUKE_GROUND_FEATHER)
	_set_param(m, "depth_bias", NUKE_DEPTH_BIAS)


	if lead > 0.0:
		var ahead: = minf(lead, dur * 0.98)
		_burst_age[i] = ahead
		_burst_pos[i] = clampf(_integrate(ahead, _burst_punch[i], SPEED_STEPS, _burst_curve[i])
			/ _burst_norm[i], 0.0, 1.0)
		_set_param(m, "progress", _burst_pos[i])


	if preset.shadow_enabled and preset.xg_ground_shadow:
		_fire_ground_shadow(i, Vector3(at.x, ground_y, at.z), big, s, 0)



	var below: float = maxf(s.origin[0].y - maxf(s.deck[0], 0.0), 0.0) * big
	_nuke_slide = (below + NUKE_FOOT_MARGIN) / tan(deg_to_rad(Game.DEFAULT_CAM_PITCH))
	if nuke_depth:




		var dr = m.get_shader_parameter("depth_range")
		var ds = m.get_shader_parameter("depth_scale")
		if bool(m.get_shader_parameter("has_depth")) and dr is Vector2 and ds != null:
			_nuke_slide = maxf(_nuke_slide, - (dr as Vector2).x * float(ds) + NUKE_DEPTH_BIAS
				+ NUKE_FOOT_MARGIN)
	_bursts[i].global_position = _nuke_flat(_burst_seat[i])
	if nuke_depth:




		_bursts[i].sorting_offset = - _nuke_slide + NUKE_SORT_TIE
		_hang_nuke_depth(i)
	else:
		_bursts[i].sorting_offset = NUKE_SORT_LEAD
	_keep_reserve()
	return i











func cookoff_plate(at: Vector3, ground_y: float, take_scale: float, speed: float) -> int:
	var path: = nuke_path(plate_style)
	if path == "" or _bursts.is_empty() or take_scale <= 0.0:
		return -1
	if _nuke_set == null or _nuke_path != path:
		var s0: = _load_set(PackedStringArray([path]), false, &"blast")
		if s0.is_empty():
			return -1
		s0.layered = true
		_compress_set(s0)
		_nuke_set = s0
		_nuke_path = path
	var i: = _claim_burst()
	if i < 0:
		return -1
	var s: = _nuke_set

	var k: = take_scale / NUKE_SCALE
	var big: float = s.ortho[0] * take_scale
	var dur: float = s.dur[0] * sqrt(take_scale) / maxf(speed, 0.01)
	_layer = 1
	_bind(i, s, 0, at, ground_y, Kind.AIR_BOMB, big, Role.SOLO, dur, NUKE_TAIL, 0.0, 
		Vector2.ZERO, 0.0, 0.0)
	_burst_smoke[i] = 3
	_burst_punch[i] = 1.0
	_burst_norm[i] = maxf(_integrate(dur, 1.0, SPEED_STEPS, _burst_curve[i]), 0.0001)
	var m: = _burst_mats[i]
	var soft: Texture2D = s.soft[0] if not s.soft.is_empty() else null
	_set_param(m, "pm_srgb", preset.xg_pm_srgb)
	_set_param(m, "opacity", preset.xg_opacity)
	_set_param(m, "border_feather", preset.xg_border_feather)
	_set_param(m, "soft_sheet", soft)
	_set_param(m, "has_soft", soft != null)
	_set_param(m, "soft_feather", preset.xg_feather if soft != null else 0.0)
	_set_param(m, "soft_body", preset.xg_feather_body)
	_set_param(m, "sheet_aa", preset.xg_sheet_aa)
	_set_param(m, "sheet_sharpen", preset.xg_sharpen if soft != null else 0.0)
	_set_param(m, "contact_h", NUKE_CONTACT * k)
	_set_param(m, "contact_noise", NUKE_CONTACT_NOISE * k)
	_set_param(m, "contact_ragged", NUKE_CONTACT_RAGGED)
	_set_param(m, "ground_feather", NUKE_GROUND_FEATHER * k)
	_set_param(m, "depth_bias", NUKE_DEPTH_BIAS * k)
	if preset.shadow_enabled and preset.xg_ground_shadow:
		_fire_ground_shadow(i, Vector3(at.x, ground_y, at.z), big, s, 0)

	var below: float = maxf(s.origin[0].y - maxf(s.deck[0], 0.0), 0.0) * big
	var slide: = (below + NUKE_FOOT_MARGIN * k) / tan(deg_to_rad(Game.DEFAULT_CAM_PITCH))
	_cook_slide[i] = slide
	_bursts[i].global_position = _cook_flat(i)


	_bursts[i].sorting_offset = NUKE_SORT_LEAD * k
	_keep_reserve()
	return i












func cookoff_smoke(at: Vector3, ground_y: float, kind: int, prefer: PackedStringArray, 
		used: PackedStringArray, size: float, sort: float) -> String:
	if _bursts.is_empty() or kind < 0 or kind >= _xg_sets.size() or not draws_layered(kind):
		return ""
	var xg: SheetSet = _xg_sets[kind]
	var k: = -1
	for want in prefer:
		for j in xg.tex.size():
			var name: = _take_name(xg.tex[j])
			if name.contains(want) and not used.has(name):
				k = j
				break
		if k >= 0:
			break
	if k < 0:
		for j in xg.tex.size():
			if not used.has(_take_name(xg.tex[j])):
				k = j
				break
	if k < 0:
		return ""
	var i: = _claim_burst()
	if i < 0:
		return ""
	var t: = preset.tier(kind)
	var tiered: = size * preset.tier_size(kind)
	var big: float = xg.ortho[k] * preset.xg_scale(kind) * tiered if xg.ortho[k] > 0.0\
	else preset.plate_frame(kind).x * tiered
	var dur: float = xg.dur[k] if xg.curve[k].size() == 5 else xg.dur[k] / maxf(t.y, 0.05)
	var seed_v: = Vector2(randf_range(-40.0, 40.0), randf_range(-40.0, 40.0))\
	if ExplosionPreset.heavy(kind) else Vector2.ZERO
	_layer = TunnelNet.fx_layer(at)
	_bind(i, xg, k, at, ground_y, kind, big, Role.SOLO, dur, clampf(t.w, 0.0, 0.99), 0.0, 
		seed_v, preset.xg_dark_lift, sort)
	_keep_reserve()
	return _take_name(xg.tex[k])



static func _take_name(t: Texture2D) -> String:
	if t == null:
		return ""
	return t.resource_path.get_file() if t.resource_path != "" else t.resource_name




func _cook_flat(i: int) -> Vector3:
	var seat: = _burst_seat[i]
	var cam: = get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam == null:
		return seat
	var fwd: = - cam.global_transform.basis.z.normalized()
	var eye: = cam.global_transform.origin
	var g = _burst_mats[i].get_shader_parameter("burst_ground")
	var gp: Vector3 = g if g is Vector3 else seat
	var slide: = float(_cook_slide.get(i, 0.0))
	var depth: = maxf((gp - eye).dot(fwd) - slide, cam.near + NUKE_NEAR * 0.25)
	return seat + fwd * (depth - (seat - eye).dot(fwd))







func _hang_nuke_depth(i: int) -> void :
	if _nuke_depth_mat == null:
		_nuke_depth_mat = ShaderMaterial.new()
		_nuke_depth_mat.shader = load("res://shaders/nuke_depth.gdshader")
	_drop_nuke_depth(i)
	var main: = _burst_mats[i]
	for u in _nuke_depth_mat.shader.get_shader_uniform_list():
		var v = main.get_shader_parameter(u.name)
		if v != null:
			_nuke_depth_mat.set_shader_parameter(u.name, v)
	var last: ShaderMaterial = main
	while last.next_pass != null:
		last = last.next_pass as ShaderMaterial
	last.next_pass = _nuke_depth_mat


func _drop_nuke_depth(i: int) -> void :
	if _nuke_depth_mat == null or i < 0 or i >= _burst_mats.size():
		return
	var m: ShaderMaterial = _burst_mats[i]
	while m != null:
		if m.next_pass == _nuke_depth_mat:
			m.next_pass = null
			return
		m = m.next_pass as ShaderMaterial







func _nuke_flat(seat: Vector3) -> Vector3:
	var cam: = get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam == null:
		return seat
	var fwd: = - cam.global_transform.basis.z.normalized()
	var eye: = cam.global_transform.origin
	var g: Vector3 = seat
	for i in _bursts.size():
		if _burst_smoke[i] == 2 and _burst_seat[i] == seat:
			g = _burst_mats[i].get_shader_parameter("burst_ground")
			break
	var depth: = maxf((g - eye).dot(fwd) - _nuke_slide, cam.near + NUKE_NEAR)
	return seat + fwd * (depth - (seat - eye).dot(fwd))









static func plate_seat(ground: Vector3, rise: float, side: float, pull: float, 
		by_point: bool, right: Vector3, back: Vector3, up_y: float) -> Vector3:
	var seat: = ground + Vector3.UP * (rise / up_y if by_point else rise)
	if by_point:
		seat += right * side
	if pull != 0.0:
		seat += back * pull
	return seat






static func smoke_slide(below: float, up_y: float, back_y: float) -> float:
	return (below * up_y + 1.5) / maxf(back_y, 0.2) + 2.0







func _playing_camera() -> Camera3D:
	if no_view_seat or not is_inside_tree():
		return null
	var cam: = get_viewport().get_camera_3d()
	if cam == null or cam.projection != Camera3D.PROJECTION_ORTHOGONAL:
		return null
	return cam
































func _view_seat(i: int, cb: Basis) -> void :
	var right: = Vector3(cb.x.x, 0.0, cb.x.z).normalized()
	var back: = cb.z.normalized()
	var up_y: = clampf(cb.y.y, 0.2, 1.0)

	var shift: = _body_shift(i, right) if _burst_body[i] >= 0 else Vector3.ZERO
	var ground: = _burst_ground[i] + shift
	var seat: = plate_seat(ground, _burst_rise[i], _burst_side[i], _burst_pull[i], 
		_burst_viewed[i] == 1, right, back, up_y)
	_burst_seat[i] = seat
	_burst_vx[i] = cb.x
	_burst_vz[i] = cb.z
	var mi: = _bursts[i]
	var lead: = (seat - ground).dot(back)
	if _burst_smoke[i] == 1:

		var slide: = smoke_slide(_burst_below[i], up_y, back.y)
		mi.global_position = seat + back * slide


		var so: = _burst_sort[i] - lead - slide
		if absf(mi.sorting_offset - so) > 0.001:
			mi.sorting_offset = so
	elif _burst_smoke[i] == 0 or _burst_smoke[i] == 4:



		mi.global_position = seat
		mi.sorting_offset = _burst_sort[i] - lead




	if shift != _burst_shift[i]:
		_burst_shift[i] = shift
		_set_param(_burst_mats[i], "burst_ground", ground)



























func _body_shift(i: int, right: Vector3) -> Vector3:
	if no_body_seat:
		return Vector3.ZERO
	var t: = view_turn(right)
	if t.x > 0.0 and absf(t.y) < HOME_TURN:
		return Vector3.ZERO
	var m: = _burst_body_m[i]


	if _smoke_open.has(i):
		m *= smoke_grow(_burst_age[i], preset.smoke_grow_time, preset.smoke_grow_from)
	var p: = smoke_body(_burst_body[i], _burst_age[i]) * m


	return Vector3(p.x - (p.x * t.x - p.y * t.y), 0.0, p.y - (p.x * t.y + p.y * t.x))




const HOME_RIGHT: = Vector2(0.70710678, -0.70710678)

const HOME_TURN: = 0.0001





static func view_turn(right: Vector3) -> Vector2:
	return Vector2(HOME_RIGHT.x * right.x + HOME_RIGHT.y * right.z, 
		HOME_RIGHT.x * right.z - HOME_RIGHT.y * right.x)




static func view_is_turned(x: Vector3) -> bool:
	var t: = view_turn(Vector3(x.x, 0.0, x.z).normalized())
	return not (t.x > 0.0 and absf(t.y) < HOME_TURN)




const BODY_SMOOTH: = 1.25

const BODY_LEAD: = 3.0
















static func body_path(cyl: Array[PackedFloat32Array], dt: float) -> PackedVector2Array:
	var n: = cyl.size()
	var raw: = PackedVector2Array()
	raw.resize(n)
	var first: = -1
	var last: = Vector2.ZERO
	for i in n:
		var f: = cyl[i]
		var w: = 0.0
		var p: = Vector2.ZERO
		for j in range(0, f.size() - 4, 5):
			var v: = f[j + 2] * f[j + 2] * maxf(f[j + 4] - f[j + 3], 0.1)
			p += Vector2(f[j], f[j + 1]) * v
			w += v
		if w > 0.0:
			last = p / w
			if first < 0:
				first = i
		raw[i] = last
	if first < 0:
		return PackedVector2Array()
	for i in first:
		raw[i] = raw[first]
	var out: = PackedVector2Array()
	out.resize(n)
	var step: = maxf(dt, 0.05)
	var reach: = int(ceil(3.0 * BODY_SMOOTH / step))
	for i in n:
		var acc: = Vector2.ZERO
		var ws: = 0.0
		for j in range(i - reach, i + reach + 1):
			var d: = float(j - i) * step / BODY_SMOOTH
			var g: = exp(-0.5 * d * d)
			acc += raw[clampi(j, 0, n - 1)] * g
			ws += g
		out[i] = acc / ws
	var lead: = maxf(BODY_LEAD, float(first) * step)
	for i in n:
		var t: = float(i) * step
		if t >= lead:
			break
		out[i] *= smoothstep(0.0, lead, t)
	return out





func smoke_body(k: int, age: float) -> Vector2:
	if k < 0 or k >= _smoke_mid.size():
		return Vector2.ZERO
	var mid: = _smoke_mid[k]
	var n: = mid.size()
	if n == 0:
		return Vector2.ZERO
	var f: = maxf(age, 0.0) / _smoke_mid_dt[k]
	var lo: = mini(int(f), n - 1)
	var hi: = mini(lo + 1, n - 1)
	return mid[lo].lerp(mid[hi], clampf(f - float(lo), 0.0, 1.0))











func _ground_lead(seat: Vector3, ground: Vector3) -> float:
	var back: = Vector3(0.57735, 0.57735, 0.57735)
	var cam: = get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam != null:
		back = cam.global_transform.basis.z.normalized()
	return (seat - ground).dot(back)









const SMOKE_SORT_BACK: = 2.0





const SHADOW_PRIORITY: = -1
















func _sort_on_ground(p: GeometryInstance3D, ground: Vector3) -> void :
	p.sorting_use_aabb_center = false
	p.sorting_offset = - _ground_lead(p.global_position, ground) - SMOKE_SORT_BACK















func sort_with_blast(p: GeometryInstance3D, ground: Vector3) -> void :
	_sort_with_blast(p, ground)


func _sort_with_blast(p: GeometryInstance3D, ground: Vector3) -> void :
	if old_part_sort:
		return
	var lead: = PARTS_LEAD
	if _burst_hero_slot >= 0 and _burst_hero_slot < _bursts.size():
		var hero: = _bursts[_burst_hero_slot]
		lead += maxf(hero.sorting_offset + _ground_lead(hero.global_position, ground), 0.0)
	p.sorting_use_aabb_center = false
	p.sorting_offset = - _ground_lead(p.global_position, ground) + lead








static func smoke_grow(age: float, time: float, from: float) -> float:
	if time <= 0.0 or age >= time:
		return 1.0
	return lerpf(from, 1.0, smoothstep(0.0, 1.0, maxf(age, 0.0) / time))








func _grow_smoke(i: int, age: float) -> void :
	var o: Dictionary = _smoke_open[i]
	var t: = preset.smoke_grow_time
	var done: = age >= t
	var g: = smoke_grow(age, t, preset.smoke_grow_from)
	var m: = _burst_mats[i]
	_set_param(m, "grow", g)
	var f: = preset.smoke_feather
	_set_param(m, "grow_r", 0.0 if done or f <= 0.0
		else preset.smoke_feather_r0 + preset.smoke_feather_rate * age)
	_set_param(m, "grow_edge", maxf(f, 0.05))


	var mask: = (1.0 - smoothstep(t * 0.67, t, age)) if f > 0.0 else 0.0
	_set_param(m, "grow_mask", mask)





	_set_param(m, "edge_wrap", float(o["wrap"]) * (1.0 - mask))
	var base: Dictionary = o["base"]
	for key: String in base:
		_set_param(m, key, float(base[key]) * g)
	if o["rect"] is Vector4:
		var p: Vector2 = o["pivot"]
		var r: Vector4 = o["rect"]
		var rg: = Vector4(p.x + (r.x - p.x) * g, p.y + (r.y - p.y) * g, 
			p.x + (r.z - p.x) * g, p.y + (r.w - p.y) * g)
		_set_param(m, "gs_rect", rg)
		if _burst_gshadow[i] >= 0:
			var gsm: = _gs_mats[_burst_gshadow[i]]
			_set_param(gsm, "rect", rg)



			if f > 0.0:
				_set_param(gsm, "fade", g)
			if _gs_merge != null:
				var go: = _burst_gshadow[i] * GS_ROWS
				_gs_data[go + 1] = _gs_rect_row(rg)
				if f > 0.0:
					var cf: = _gs_data[go + 4]
					_gs_data[go + 4] = Vector4(cf.x, g, cf.z, cf.w)
	if done:
		_smoke_open.erase(i)



func smoke_track(k: int) -> Dictionary:
	return _smoke_tracks[k] if k >= 0 and k < _smoke_tracks.size() else {}



func smoke_duration(k: int) -> float:
	if _smoke_set == null or k < 0 or k >= _smoke_set.dur.size():
		return 0.0
	return _smoke_set.dur[k]




func smoke_found(slot: int) -> void :
	if slot < 0 or slot >= _bursts.size() or (_burst_smoke[slot] != 1 and _burst_smoke[slot] != 4):
		return
	if _bursts[slot].layers == BlackFog.LAYER:
		TunnelNet.relayer(_bursts[slot], 1)




func smoke_look(slot: int, keep: PackedFloat32Array, open: PackedFloat32Array) -> void :
	if slot < 0 or slot >= _burst_mats.size() or _burst_smoke[slot] != 1:
		return
	var ys: = PackedVector4Array()
	ys.resize(ROOM_SMOKE.KEEP_MAX)
	for j in mini(mini(open.size(), keep.size() / 6), ROOM_SMOKE.KEEP_MAX):
		ys[j] = Vector4(keep[j * 6 + 4], keep[j * 6 + 5], open[j], 0.0)
	_set_param(_burst_mats[slot], "keep_y", ys)




func tint_smoke(slot: int, tint: Color) -> void :
	if slot < 0 or slot >= _burst_mats.size():
		return
	_set_param(_burst_mats[slot], "smoke_tint", Vector3(tint.r, tint.g, tint.b))



	if slot < _burst_gshadow.size() and _burst_gshadow[slot] >= 0:
		var gm: = _gs_mats[_burst_gshadow[slot]]
		var pass_m: = gm
		while pass_m != null:
			var fc: Variant = pass_m.get_shader_parameter("foot_color")
			if fc is Color:
				var c: = fc as Color
				pass_m.set_shader_parameter("foot_color", Color(c.r * tint.r, c.g * tint.g, c.b * tint.b))
			pass_m = pass_m.next_pass as ShaderMaterial



func smoke_count() -> int:
	return _smoke_set.tex.size() if _smoke_set != null else 0



func smoke_name(k: int) -> String:
	return _plate_name(_smoke_set.tex[k]) if k >= 0 and k < smoke_count() else ""






func _sheet_meta(sheet_path: String) -> Dictionary:
	var path: = sheet_path.get_basename() + ".json"
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}

















func apply_plate_settings() -> void :
	if preset == null:
		return
	if _shadow != null:
		_shadow.size = preset.burst_size * preset.shadow_size
		_shadow.lift = preset.shadow_lift
		for m in _shadow.mats:
			m.set_shader_parameter("density", preset.shadow_opacity)
	if _smoke_shadow != null:
		_smoke_shadow.lift = preset.smoke_shadow_lift
		_smoke_shadow.grow = preset.smoke_shadow_grow
		_smoke_shadow.rise = preset.smoke_shadow_rise
		_smoke_shadow.wane = preset.smoke_shadow_wane
		_smoke_shadow.dur = preset.smoke_life * preset.smoke_shadow_life
		for m in _smoke_shadow.mats:
			m.set_shader_parameter("density", preset.smoke_shadow_opacity)
	if _shock != null:
		_shock.size = preset.shock_size
		_shock.lift = preset.shock_lift
		for m in _shock.mats:
			m.set_shader_parameter("density", preset.shock_opacity)
			m.set_shader_parameter("fire_energy", maxf(preset.shock_energy, 1.0))
	if _ring != null:
		_ring.size = preset.shock_size
		_ring.lift = preset.shock_lift
		for m in _ring.mats:
			m.set_shader_parameter("density", preset.shock_opacity)
			m.set_shader_parameter("fire_energy", maxf(preset.shock_energy * 0.8, 1.0))
	if _debris != null:
		_debris.size = preset.debris_size
		_debris.lift = preset.debris_lift
		_debris.roll = preset.debris_roll
		for m in _debris.mats:
			m.set_shader_parameter("density", preset.debris_opacity)
			m.set_shader_parameter("fire_energy", maxf(preset.debris_energy, 1.0))


















func set_plate_style(style: String) -> void :

	if style == plate_style and _half_loaded == FxSheets.half:
		return
	var tier_change: = _half_loaded != FxSheets.half
	plate_style = style
	if preset == null or _bursts.is_empty():
		return

	for b in _bursts:
		var bm: = (b as MeshInstance3D).material_override as ShaderMaterial if b is MeshInstance3D else null
		if bm != null:
			bm.set_shader_parameter("fire_energy", preset.fire_energy * fire_oomph())





	var keep: Array = []
	if not tier_change:
		keep = [_sets.duplicate(), _xg_sets.duplicate(), _partner_sets.duplicate(), 
			_xg_hind, _smoke_set]
	_drop_plate_refs()
	_load_bags()
	rebuild_plates()
	keep.clear()






func release_sheets() -> void :
	_drop_plate_refs()
	_sets.clear()
	_xg_sets.clear()
	_partner_sets.clear()
	_xg_hind = null
	_smoke_set = null
	plate_style = ""





func _drop_plate_refs() -> void :
	for i in _bursts.size():
		if _burst_age[i] >= 0.0:
			continue
		for p: String in ["sheet", "data_tex", "flow_tex", "gs_sheet"]:
			_set_param(_burst_mats[i], p, null)
	for g in _gshadows.size():
		if not _gshadows[g].visible:
			_set_param(_gs_mats[g], "shadow_sheet", null)
			if _gs_merge != null:
				_gs_sheets[g] = null
	if _gs_merge != null:
		_gs_merge.set_shader_parameter("sheets", _gs_sheets)


func rebuild_plates() -> void :
	if preset == null:
		return
	for pool in [_shock, _ring, _debris, _shadow, _smoke_shadow]:
		if pool != null:
			pool.dispose()
	_shock = null
	_ring = null
	_debris = null
	_shadow = null
	_smoke_shadow = null
	_build_plates()


func _build_plates() -> void :
	if preset.shock_enabled:




		_shock = _make_pool(preset.shock_sheet, preset.shock_size, preset.shock_lift, 
			preset.shock_energy, preset.shock_opacity, 0.0, true, 0.05)
		_ring = _make_pool(preset.shock_ring_sheet, preset.shock_size, preset.shock_lift, 
			preset.shock_energy * 0.8, preset.shock_opacity, 0.0, true, 0.05)
	if preset.debris_enabled:
		_debris = _make_pool(preset.debris_sheet, preset.debris_size, preset.debris_lift, 
			preset.debris_energy, preset.debris_opacity, preset.debris_roll, 
			false, preset.soft_dist)








	if not _sets.is_empty() and not _sets[Kind.GRENADE].is_empty():









		var cast: SheetSet = _sets[Kind.GRENADE]
		if plate_mode != PlateMode.OLD and _xg_sets.size() > Kind.GRENADE\
		and not _xg_sets[Kind.GRENADE].is_empty():
			cast = _xg_sets[Kind.GRENADE]
		_shadow = _make_pool("", preset.burst_size * preset.shadow_size, 
			preset.shadow_lift, 0.0, preset.shadow_opacity, 0.0, true, 0.05, 
			cast, 1.0)
	if preset.smoke_enabled:










		_smoke_shadow = _make_pool("", 1.0, preset.smoke_shadow_lift, 0.0, 
			preset.smoke_shadow_opacity, PI, true, 0.05, null, 1.0, 
			puff_atlas(192, 5309, 1, 0.48, 0.26), 
			preset.smoke_life * preset.smoke_shadow_life, EMITTER_POOL)
		_smoke_shadow.grow = preset.smoke_shadow_grow
		_smoke_shadow.rise = preset.smoke_shadow_rise
		_smoke_shadow.wane = preset.smoke_shadow_wane





func _make_pool(path: String, size: float, lift: float, energy: float, 
		opacity: float, roll: float, flat: bool, soft: float, 
		from_set: SheetSet = null, shade: = 0.0, 
		from_tex: Texture2D = null, tex_dur: = 1.0, 
		depth: = PLATE_POOL) -> PlatePool:
	var tex: Texture2D = null
	var data: Texture2D = null
	var flow: Texture2D = null
	var flow_scale: = 0.03
	var grid: = Vector2(preset.sheet_cols, preset.sheet_rows)
	var ease: = preset.sheet_ease
	var dur: = preset.burst_time
	if from_tex != null:




		tex = from_tex
		grid = Vector2.ONE
		ease = 1.0
		dur = tex_dur
	elif from_set != null:
		tex = from_set.tex[0]
		grid = from_set.grid[0]
		ease = from_set.ease[0]
		dur = from_set.dur[0]
		data = from_set.data[0]
		flow = from_set.flow[0]
		flow_scale = from_set.flow_scale[0]
	else:
		tex = ExplosionPreset.tex(path)
		if tex == null:
			push_warning("ExplosionFX: no sheet at %s -- that layer is off. " % path
				+ "Run tools/bake_flipbook_grid.py.")
			return null
		var meta: = _sheet_meta(path)
		grid = Vector2(meta.get("cols", grid.x), meta.get("rows", grid.y))
		ease = meta.get("ease", ease)
		dur = meta.get("duration", dur)
		var dir: = path.get_base_dir() + "/"
		data = ExplosionPreset.tex(dir + str(meta.get("data_sheet", "")))
		if _frame_starved(meta):
			flow = ExplosionPreset.tex(dir + str(meta.get("flow_sheet", "")))
		flow_scale = meta.get("flow_scale", flow_scale)

	var shader: Shader = load(PLATE_SHADER)
	var quad: = QuadMesh.new()
	quad.size = Vector2.ONE
	var pool: = PlatePool.new()
	pool.dur = dur
	pool.size = size
	pool.lift = lift
	pool.roll = roll
	for i in maxi(depth, 1):
		var mat: = ShaderMaterial.new()
		mat.shader = shader

		if shade > 0.0:
			mat.render_priority = SHADOW_PRIORITY
		mat.set_shader_parameter("sheet", tex)
		mat.set_shader_parameter("grid", grid)
		mat.set_shader_parameter("ease", ease)
		_bind_extras(mat, data, flow, flow_scale)
		mat.set_shader_parameter("fire_energy", maxf(energy, 1.0) * (fire_oomph() if shade <= 0.0 else 1.0))
		mat.set_shader_parameter("smoke_tint", preset.smoke_tint if shade <= 0.0 else Color.BLACK)
		mat.set_shader_parameter("density", opacity)
		mat.set_shader_parameter("soft_dist", soft)
		mat.set_shader_parameter("billboard", not flat)
		mat.set_shader_parameter("shade", shade)
		mat.set_shader_parameter("progress", 1.0)
		mat.set_shader_parameter("fade", 0.0)

		var mi: = MeshInstance3D.new()
		mi.mesh = quad
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if flat:


			mi.rotation = Vector3( - PI * 0.5, 0.0, 0.0)
		else:
			mi.custom_aabb = AABB(Vector3.ONE * -1.5, Vector3.ONE * 3.0)
		mi.visible = false
		add_child(mi)
		pool.mesh.append(mi)
		pool.mats.append(mat)
		pool.age.append(-1.0)
		pool.born.append(size)
		pool.stretch_of.append(1.0)
		pool.vel.append(Vector3.ZERO)
		pool.from.append(0.0)
		pool.pos0.append(Vector3.ZERO)
	return pool





















func _speed_pos(t: float, dur: float, punch: float, c: PackedFloat32Array, 
		norm: = -1.0) -> float:
	if t >= dur:
		return 1.0





	var whole: = norm if norm > 0.0 else maxf(_integrate(dur, punch, SPEED_STEPS, c), 0.0001)
	return clampf(_integrate(t, punch, SPEED_STEPS, c) / whole, 0.0, 1.0)



const SPEED_STEPS: = 16



func _integrate(upto: float, punch: float, steps: int, c: PackedFloat32Array) -> float:
	if upto <= 0.0:
		return 0.0
	var dt: = upto / float(steps)
	var acc: = 0.0
	for i in steps:
		acc += _rate_at((float(i) + 0.5) * dt, punch, c) * dt
	return acc








func _rate_at(t: float, punch: float, c: PackedFloat32Array) -> float:
	var p: ExplosionPreset = preset
	var b: = maxf(p.speed_blend, 0.001)
	var r: = lerpf(c[0], c[1], smoothstep(c[3] - b, c[3] + b, t))
	r = lerpf(r, c[2], smoothstep(c[4] - b, c[4] + b, t))


	return maxf(r * punch, 0.02)















static func _frame_starved(meta: Dictionary) -> bool:
	var src: = int(meta.get("source_frames", 0))
	var cells: = int(meta.get("frames", 0))







	if src > 0 and cells > 0 and src * 2 < cells:
		return true






	var dur: = float(meta.get("duration", 0.0))
	if cells > 0 and dur > 0.0 and float(cells) / dur < STARVED_RATE:
		return true










	if not tail_smooth:
		return false
	var ct: = _cell_table(meta)
	if ct.size() >= 8 and dur > 0.0:
		var tail: = 0
		for f in ct:
			if f >= 1.0 - TAIL_SPAN:
				tail += 1
		if float(tail) / (dur * TAIL_SPAN) < TAIL_RATE:
			return true
	return false




const STARVED_RATE: = 10.0




const TAIL_SPAN: = 0.35
const TAIL_RATE: = 18.0


static var tail_smooth: = true


const OCCLUDE_DIST: = 1.2


const FLOW_MAX: = 0.035


const DETAIL_GAIN: = 0.85
const GROUND_FEATHER: = 0.85











func _bind_extras(mat: ShaderMaterial, data: Texture2D, flow: Texture2D, 
		flow_scale: float) -> void :
	mat.set_shader_parameter("data_tex", data)
	mat.set_shader_parameter("has_data", data != null)
	mat.set_shader_parameter("flow_tex", flow)
	mat.set_shader_parameter("has_flow", flow != null)
	mat.set_shader_parameter("flow_scale", flow_scale)








static func _set_param(mat: ShaderMaterial, name: String, value: Variant) -> void :
	while mat != null:
		mat.set_shader_parameter(name, value)
		mat = mat.next_pass as ShaderMaterial






func _pinned(paths: PackedStringArray) -> PackedStringArray:
	if only_sheet == "":
		return paths
	var keep: = PackedStringArray()
	for path in paths:
		if path.get_file().contains(only_sheet):
			keep.append(path)
	return keep







func _load_set(paths: PackedStringArray, hollow: = false, 
		family: StringName = &"blast") -> SheetSet:
	var s: = SheetSet.new()
	for path in paths:
		var sheet: Texture2D = null
		if hollow:
			if not ResourceLoader.exists(path):
				continue
		else:
			sheet = ExplosionPreset.tex(path)
			if sheet == null:
				push_warning("ExplosionFX: no sheet at %s -- skipped. " % path
					+ "Run tools/bake_explosion.py --auto.")
				continue
		var meta: = _sheet_meta(path)
		var dir: = path.get_base_dir() + "/"



		var data: Texture2D = null
		var flow: Texture2D = null
		if not hollow:
			data = ExplosionPreset.tex(dir + str(meta.get("data_sheet", "")))
			if _frame_starved(meta):
				flow = ExplosionPreset.tex(dir + str(meta.get("flow_sheet", "")))




		var deck: = -1.0
		if meta.has("deck"):
			deck = clampf(float(meta["deck"]), 0.0, 0.5)





		var boxed: = bool(meta.get("letterboxed", deck < 0.0 or deck >= 0.02))
		var curve: = PackedFloat32Array()
		var spec: Variant = meta.get("speed", null)
		if spec is Array and (spec as Array).size() == 5:
			for v in spec as Array:
				curve.append(float(v))
		var late: = Color.BLACK
		var lc: Variant = meta.get("late_color", null)
		if lc is Array and (lc as Array).size() == 3:
			var v: Array = lc
			late = Color(float(v[0]), float(v[1]), float(v[2]))


		var cell_aspect: = clampf(float(meta.get("cell_aspect", 1.0)), 0.05, 4.0)
		var fill: = -1.0
		var box: Variant = meta.get("content", null)
		if box is Array and (box as Array).size() == 4:
			var b: Array = box


			fill = clampf((float(b[2]) - float(b[0])) * cell_aspect, 0.05, 1.0)
		var anchor: = -1.0
		if meta.has("centroid"):
			anchor = 0.5 - clampf(float(meta["centroid"]), 0.0, 1.0)
		var base: = PackedFloat32Array()
		var rise: Variant = meta.get("base", null)
		if rise is Array and (rise as Array).size() >= 2:
			for v in rise as Array:
				base.append(clampf(float(v), 0.0, 0.5))
		var cells: = _cell_table(meta)
		var gshadow: Texture2D = null
		var grect: = Vector4.ZERO
		var gsun: = Vector3.ZERO


		var glayers: = meta.has("ground_sheet")
		if not hollow and (glayers or meta.has("shadow_sheet")):
			gshadow = ExplosionPreset.tex(dir + str(meta["ground_sheet" if glayers else "shadow_sheet"]))
			var r: Variant = meta.get("shadow_rect", null)
			if r is Array and (r as Array).size() == 4:
				grect = Vector4(float(r[0]), float(r[1]), float(r[2]), float(r[3]))
				var su: Variant = meta.get("shadow_sun", null)
				if su is Array and (su as Array).size() == 3:
					gsun = Vector3(float(su[0]), float(su[1]), float(su[2])).normalized()
			else:
				gshadow = null
		var gdepth: Texture2D = null
		var drange: = Vector2(0.0, 1.0)
		var dr: Variant = meta.get("depth_range", null)
		if not hollow and meta.has("depth_sheet") and dr is Array and (dr as Array).size() == 2:
			gdepth = ExplosionPreset.tex(dir + str(meta["depth_sheet"]))
			drange = Vector2(float(dr[0]), float(dr[1]))
		var gsoft: Texture2D = null
		if not hollow and meta.has("soft_sheet"):
			gsoft = ExplosionPreset.tex(dir + str(meta["soft_sheet"]))
		var fcol: = Color(-1.0, -1.0, -1.0)
		var fcv: Variant = meta.get("foot_color", null)
		if fcv is Array and (fcv as Array).size() == 3:
			fcol = Color(float(fcv[0]), float(fcv[1]), float(fcv[2]))



		var rg: = regrade_for(path.get_file().get_basename(), plate_style)
		if rg > 0.0:
			if lc is Array and (lc as Array).size() == 3:
				late = regrade_color(late, family, rg)
			if fcol.r >= 0.0:
				fcol = regrade_color(fcol, family, rg)
		var org: = Vector2(-1.0, -1.0)
		var o: Variant = meta.get("origin", null)
		if o is Array and (o as Array).size() == 2:
			org = Vector2(float(o[0]), float(o[1]))
		s.add(sheet, 
			Vector2(meta.get("cols", preset.sheet_cols), meta.get("rows", preset.sheet_rows)), 
			meta.get("ease", preset.sheet_ease), 
			meta.get("duration", preset.burst_time), 
			data, flow, meta.get("flow_scale", 0.03), deck, curve, boxed, late, 
			fill, base, anchor, bool(meta.get("upright", true)), 
			float(meta.get("seat_follow", -1.0)), float(meta.get("ortho_w", -1.0)), 
			cell_aspect, cells, gshadow, grect, org, gsun, gdepth, drange, 
			gshadow != null and glayers, fcol, gsoft)
	return s





static func _cell_table(meta: Dictionary) -> PackedFloat32Array:
	var out: = PackedFloat32Array()
	var raw: Variant = meta.get("cell_frames", null)
	if not raw is Array or (raw as Array).size() != int(meta.get("frames", -1))\
	or (raw as Array).size() < 2:
		return out
	var fr: Array = raw
	var last: = float(fr[fr.size() - 1])
	if last <= 0.0 or float(fr[0]) != 0.0:
		return out
	for n in fr.size():
		if n > 0 and float(fr[n]) <= float(fr[n - 1]):
			return PackedFloat32Array()
		out.append(float(fr[n]) / last)
	return out




func _compress_set(s: SheetSet) -> void :
	if xg_compress == "" or s == null:
		return
	for k in s.tex.size():
		s.tex[k] = _compressed_tex(s.tex[k])
		s.data[k] = _compressed_tex(s.data[k])


static func _compressed_tex(t: Texture2D) -> Texture2D:

	if t == null or t.resource_path == "":
		return t
	var key: = "%s|%s" % [xg_compress, t.resource_path]
	if _compressed.has(key):
		return _compressed[key]
	var img: = t.get_image()
	if img == null:
		return t
	var took: = Time.get_ticks_msec()
	var err: = OK
	if xg_compress == "astc":
		err = img.compress(Image.COMPRESS_ASTC, Image.COMPRESS_SOURCE_GENERIC, 
			Image.ASTC_FORMAT_4x4)
	else:
		err = img.compress(Image.COMPRESS_BPTC, Image.COMPRESS_SOURCE_GENERIC)
	if err != OK or not img.is_compressed():
		push_warning("ExplosionFX: --xgcompress=%s could not compress %s (%s); left lossless"
			%[xg_compress, t.resource_path, error_string(err)])
		return t
	var out: = ImageTexture.create_from_image(img)

	out.resource_name = t.resource_path.get_file().get_basename()
	print("[xgcompress] %s %s: %dx%d, %.1f MB, %d ms" % [xg_compress, t.resource_path.get_file(), 
		img.get_width(), img.get_height(), img.get_data_size() / 1048576.0, 
		Time.get_ticks_msec() - took])
	_compressed[key] = out
	return out






static func _cell_at(cells: PackedFloat32Array, p: float) -> float:
	var n: = cells.size()
	var q: = clampf(p, 0.0, 1.0)
	var j: = clampi(cells.bsearch(q, false), 1, n - 1)
	var lo: float = cells[j - 1]
	var hi: float = cells[j]
	return float(j - 1) + clampf((q - lo) / maxf(hi - lo, 1e-06), 0.0, 1.0)


func _build_smoke() -> void :
	var tex: = puff_atlas(128, 4271)
	_smoke_rng = RandomNumberGenerator.new()
	_smoke_rng.seed = SMOKE_SEED
	for i in EMITTER_POOL:
		var p: = GPUParticles3D.new()
		p.amount = maxi(preset.smoke_count, 1)
		p.lifetime = preset.smoke_life
		p.one_shot = true





		p.use_fixed_seed = true





		p.explosiveness = clampf(
			1.0 - preset.smoke_emit_time / maxf(preset.smoke_life, 0.01), 0.0, 1.0)
		p.speed_scale = 1.0
		p.preprocess = 0.0
		p.emitting = false
		p.local_coords = false
		p.draw_order = GPUParticles3D.DRAW_ORDER_VIEW_DEPTH




		p.visibility_aabb = AABB(Vector3(-24, -3, -24), Vector3(48, 40, 48))

		var pm: = ParticleProcessMaterial.new()
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE






		pm.lifetime_randomness = clampf(preset.smoke_life_spread, 0.0, 0.9)





		pm.emission_sphere_radius = 2.5
		pm.direction = Vector3(0, 1, 0)
		pm.spread = 55.0
		pm.flatness = 0.0
		pm.initial_velocity_min = preset.smoke_speed_min
		pm.initial_velocity_max = preset.smoke_speed_max
		pm.gravity = preset.smoke_drift
		pm.damping_min = 1.2
		pm.damping_max = 2.4
		pm.angle_min = -180.0
		pm.angle_max = 180.0
		pm.angular_velocity_min = -14.0
		pm.angular_velocity_max = 14.0



		pm.anim_offset_min = 0.0
		pm.anim_offset_max = 1.0



		pm.scale_min = preset.smoke_start_size * SMOKE_SMALL
		pm.scale_max = preset.smoke_start_size * SMOKE_LARGE














		var bloom: = clampf(preset.smoke_bloom / maxf(preset.smoke_life, 0.01), 
			0.02, 0.45)
		pm.scale_curve = ramp_curve(1.0, 
			preset.smoke_end_size / maxf(preset.smoke_start_size, 0.01), bloom, 
			0.34)




		pm.color_ramp = _smoke_gradient(preset.smoke_color, preset.smoke_opacity, 
			1.12, bloom)







		pm.color_initial_ramp = spread_ramp(0.46, 1.18)


		pm.turbulence_enabled = true
		pm.turbulence_noise_strength = 0.52
		pm.turbulence_noise_scale = 1.6
		pm.turbulence_influence_min = 0.1
		pm.turbulence_influence_max = 0.38
		p.process_material = pm
		p.draw_pass_1 = puff_quad()
		p.material_override = puff_material(tex)
		add_child(p)
		_smoke.append(p)





















func _blast_smoke_count(pre) -> int:
	var n: int = pre.blast_smoke_count
	var g: = get_tree().root.get_node_or_null("Main") if is_inside_tree() else null
	if g != null and g.get("quality") != null:
		n = int(float(n) * (g.quality as Quality).fx_smoke())
	return maxi(n, 4)







func rebuild_blast_smoke() -> void :
	for c in _blast_smoke:
		if is_instance_valid(c):
			if c.get_parent() != null:
				c.get_parent().remove_child(c)
			c.queue_free()
	_blast_smoke.clear()
	_blast_smoke_i = 0
	if preset != null and preset.blast_smoke_enabled:
		_build_blast_smoke()


func _build_blast_smoke() -> void :
	for i in maxi(maxi(preset.blast_smoke_pool, 1), HAZE_SLOTS):
		var c: = BlastSmoke.new()
		c.name = "BlastSmoke%d" % i
		add_child(c)
		c.build(preset.blast_smoke_opacity, preset.blast_smoke_surge_color, 
			preset.blast_smoke_body_color, preset.blast_smoke_crown_color, 
			preset.blast_smoke_jet_color, _blast_smoke_count(preset))
		_blast_smoke.append(c)


func _build_dust() -> void :
	var tex: = puff_atlas(128, 90210)
	for i in EMITTER_POOL:
		var p: = GPUParticles3D.new()
		p.amount = maxi(preset.dust_count, 1)
		p.lifetime = preset.dust_life
		p.one_shot = true


		p.explosiveness = 1.0
		p.emitting = false
		p.local_coords = false
		p.draw_order = GPUParticles3D.DRAW_ORDER_VIEW_DEPTH
		p.visibility_aabb = AABB(Vector3(-16, -2, -16), Vector3(32, 12, 32))

		var pm: = ParticleProcessMaterial.new()
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
		pm.emission_sphere_radius = 0.4
		pm.direction = Vector3(0, 1, 0)

		pm.spread = 90.0
		pm.flatness = 0.92
		pm.initial_velocity_min = preset.dust_speed * 0.45
		pm.initial_velocity_max = preset.dust_speed
		pm.gravity = Vector3(0, 0.35, 0)
		pm.damping_min = 5.0
		pm.damping_max = 8.5
		pm.angle_min = -180.0
		pm.angle_max = 180.0
		pm.angular_velocity_min = -22.0
		pm.angular_velocity_max = 22.0
		pm.scale_min = preset.dust_size * 0.72
		pm.scale_max = preset.dust_size * 1.85
		pm.scale_curve = ramp_curve(1.0, preset.dust_end_size / maxf(preset.dust_size, 0.01))
		pm.color_ramp = _smoke_gradient(preset.dust_color, preset.dust_opacity)




		pm.anim_offset_min = 0.0
		pm.anim_offset_max = 1.0
		p.process_material = pm
		p.draw_pass_1 = puff_quad()
		p.material_override = puff_material(tex)
		add_child(p)
		_dust.append(p)










func _build_chunks() -> void :
	for i in EMITTER_POOL:
		_chunks.append(_chunk_emitter(false))
		_chunks.append(_chunk_emitter(true))


func _chunk_emitter(ember: bool) -> GPUParticles3D:
	var p: = preset
	var n: = maxi(int(p.chunk_count * (p.chunk_ember if ember else 1.0 - p.chunk_ember)), 1)
	var g: = GPUParticles3D.new()
	g.amount = n
	g.lifetime = p.chunk_life * (1.25 if ember else 1.0)
	g.one_shot = true

	g.explosiveness = 1.0
	g.emitting = false
	g.local_coords = false
	g.visibility_aabb = AABB(Vector3(-26, -3, -26), Vector3(52, 30, 52))

	var pm: = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.5
	pm.direction = Vector3(0, 1, 0)
	pm.spread = p.chunk_spread

	pm.flatness = 0.25
	pm.initial_velocity_min = p.chunk_speed_min * (1.15 if ember else 1.0)
	pm.initial_velocity_max = p.chunk_speed_max * (1.15 if ember else 1.0)
	pm.gravity = Vector3(0, - p.chunk_gravity * (0.55 if ember else 1.0), 0)
	pm.damping_min = 0.0
	pm.damping_max = 1.5 if ember else 0.6
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	pm.angular_velocity_min = - p.chunk_spin
	pm.angular_velocity_max = p.chunk_spin
	var lo: = p.chunk_size_min * (0.45 if ember else 1.0)
	var hi: = p.chunk_size_max * (0.4 if ember else 1.0)
	pm.scale_min = lo
	pm.scale_max = hi

	if ember:
		pm.scale_curve = ramp_curve(1.0, 0.15)
	pm.color_ramp = _chunk_gradient(p.chunk_ember_color if ember else p.chunk_color, ember)
	g.process_material = pm

	var box: = BoxMesh.new()
	box.size = Vector3.ONE
	g.draw_pass_1 = box

	var mat: = StandardMaterial3D.new()
	if ember:

		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.emission_enabled = true
		mat.emission = p.chunk_ember_color
		mat.emission_energy_multiplier = 3.0
	else:
		mat.roughness = 0.95



		mat.albedo_color = Color.WHITE
	mat.vertex_color_use_as_albedo = true
	g.material_override = mat
	add_child(g)
	return g



func _chunk_gradient(col: Color, ember: bool) -> GradientTexture1D:
	var gr: = Gradient.new()
	gr.set_color(0, Color(col.r, col.g, col.b, 1.0))
	gr.set_color(1, Color(col.r, col.g, col.b, 0.0))
	gr.add_point(0.82 if ember else 0.9, Color(col.r, col.g, col.b, 1.0))
	var t: = GradientTexture1D.new()
	t.gradient = gr
	t.width = 64
	return t


func _build_craters() -> void :
	var albedo: Array[Texture2D] = []
	var normal: Array[Texture2D] = []
	for i in preset.crater_albedo_paths.size():
		var a: = ExplosionPreset.tex(preset.crater_albedo_paths[i])
		if a == null:
			continue
		albedo.append(a)
		normal.append(ExplosionPreset.tex(preset.crater_normal_paths[i])
			if i < preset.crater_normal_paths.size() else null)
	if albedo.is_empty():
		push_warning("ExplosionFX: no crater textures found -- craters disabled. "
			+ "Run tools/bake_crater.py.")
		return

	for i in maxi(preset.crater_max, 1):
		var d: = Decal.new()
		var k: = i % albedo.size()
		d.texture_albedo = albedo[k]
		if normal[k] != null:
			d.texture_normal = normal[k]
			d.normal_fade = 0.0
		d.albedo_mix = 1.0
		d.cull_mask = DECAL_LAYER


		d.upper_fade = 0.6
		d.lower_fade = 0.6
		d.modulate = Color(1, 1, 1, 0)
		d.visible = false
		add_child(d)
		_craters.append(d)
		_crater_age.append(-1.0)



































func blast(at: Vector3, ground_y: float, size: = 1.0, 
		kind: = Kind.GRENADE, ground_shock: = false, air: = false, 
		on_cloth: = false, seat: = 0, room: Dictionary = {}) -> BlastSmoke:
	var deck: = Vector3(at.x, ground_y, at.z)
	_on_cloth = on_cloth



	var in_room: = not room.is_empty() and has_room_takes()






	var on_wall: = seat == BlockHitFX.Seat.WALL and not in_room
	var indoor: = seat == BlockHitFX.Seat.INSIDE or in_room
	var on_deck: = not on_wall and not indoor
	_seat_wall = on_wall






	var vis: = Vector3.ZERO
	if on_cloth:
		var cam_v: = get_viewport().get_camera_3d() if is_inside_tree() else null
		if cam_v != null:
			vis = cam_v.global_transform.basis.z.normalized() * CLOTH_PULL



	_layer = TunnelNet.fx_layer(at)
	_lit_own_fire = false





	var play_kind: = kind
	var play_size: = size
	var grad: = kind == Kind.ROCKET and ground_shock



	if grad and draws_layered(GRAD_KIND):
		kind = GRAD_KIND
	var burst_dur: = 0.0


	var plate_off: = plate_off_once
	plate_off_once = false
	var on_aircraft: = aircraft_once
	aircraft_once = false
	if (indoor and not in_room) or plate_off:
		_burst_eff = size
		_burst_realtime = false
		_burst_hero_bag = null
		_burst_hero_slot = -1
		_burst_hero_k = -1
		_burst_blend = false
		last_mix = -1
	else:
		_room = room if in_room else {}
		burst_dur = _fire_burst(at, ground_y, size, kind, grad, air)
		_room = {}
	_on_cloth = false
	_seat_wall = false
	size = _burst_eff


	_last_flash = 0.0
	var over: = tos_over(play_kind, play_size, grad)
	if _flash != null:
		_last_flash = BlastFlashFX.reach_of(play_kind, play_size, grad) * minf(over, TOS_FLASH_OVER)

		if in_room:
			_last_flash *= preset.room_flash
		_flash.fire(at, ground_y, _last_flash, _layer, air)


	if _burst_realtime and _layer == 1 and on_deck:
		if preset.xg_skirt:
			_fire_skirt(deck, _burst_hero_big, _burst_clear_t + preset.xg_skirt_linger)
		if preset.xg_light:
			_fire_glow(deck, _burst_hero_big)
			_lit_own_fire = not _glows.is_empty()
	if _impact_shock != null and on_deck:
		var wave: = _shock_profile(kind, size, ground_shock)
		if wave.x > 0.0:
			var dust: = preset.heavy_shock_dust_color\
			if kind == Kind.HEAVY_ARTILLERY else preset.armour_shock_dust_color
			if kind == Kind.AIR_BOMB:
				dust = preset.air_bomb_shock_dust_color
			if ground_shock and not ExplosionPreset.heavy(kind):
				dust = preset.rocket_shock_dust_color
			TunnelNet.relayer(_impact_shock, _layer)
			_impact_shock.fire(deck, wave.x, wave.y, dust, wave.z)


	if kind == Kind.AIR_BOMB and _dome != null and preset.air_bomb_dome_enabled\
	and _layer == 1 and on_deck:
		_dome.fire(deck, preset.air_bomb_dome_radius * size / maxf(preset.air_bomb_size, 0.01), 
			preset.air_bomb_dome_strength, preset.air_bomb_dome_life)


	if _cloud != null and _layer == 1 and on_deck:
		_cloud.fire_blast(play_kind, grad, play_size, deck, 
			ground_sun if ground_sun != Vector3.ZERO else - sun_dir, 
			preset.ground_shadow_shade, preset.ground_dust_color)




	_last_dome = -1.0
	if _wdome != null and _layer == 1 and on_deck:
		if grad or CondensationDomeFX.KINDS.has(play_kind):
			_last_dome = CondensationDomeFX.deal(play_kind, grad, play_size, deck, over).x
		var wd: = _wdome.fire_blast(play_kind, grad, play_size, deck, 
			ground_sun if ground_sun != Vector3.ZERO else - sun_dir, 
			preset.ground_shadow_shade, over)
		if wd >= 0:
			_sort_on_ground(_wdome.far_mesh(wd), deck)
			_sort_with_blast(_wdome.near_mesh(wd), deck)
			_wdome.near_mesh(wd).sorting_offset += _wdome.near_lead(wd)
	if _shock != null and on_deck:
		_shock.fire(deck, size, Vector3.ZERO, Vector3.ZERO, INF, 1.0, _layer)
	if _ring != null and on_deck:
		_ring.fire(deck, size, Vector3.ZERO, Vector3.ZERO, INF, 1.0, _layer)
	if _debris != null and not indoor:
		_debris.fire(at, size, Vector3.ZERO, Vector3.ZERO, INF, 1.0, _layer)




	var baked: = preset.shadow_enabled and preset.xg_ground_shadow and _layer == 1 and on_deck\
	and _burst_hero_bag != null and _burst_hero_k >= 0\
	and _burst_hero_bag.shadow[_burst_hero_k] != null and _burst_hero_slot >= 0
	if baked:
		_fire_ground_shadow(_burst_hero_slot, deck, _burst_hero_big, _burst_hero_bag, 
			_burst_hero_k)
	if _shadow != null and preset.shadow_enabled and not baked and on_deck:



































		var lift_m: float = preset.plate_size(kind, size) * preset.plate_frame(kind).y
		var throw_m: = _shadow_bearing() * (lift_m * _shadow_reach()
			* preset.shadow_offset)
		var anchor: = Vector3(0.0, 0.0, 
			- (_burst_anchor if _burst_anchor >= 0.0 else preset.shadow_anchor))












		var shade_fill: float = _burst_fill if _burst_fill > 0.0 else 1.0

		if wind_glide > 0.0:
			_shadow.glide = _wind_glide_rate() * glide_k(at)
		_shadow.fire(deck, size * shade_fill, anchor, throw_m, _shadow_spin(), 
			_shadow_stretch(), _layer)
	if preset.dust_enabled and not _dust.is_empty() and not indoor:
		_restart(_dust[_dust_i], Vector3(at.x, ground_y + 0.25, at.z) + vis)
		_sort_with_blast(_dust[_dust_i], deck)
		_dust_i = (_dust_i + 1) % _dust.size()
	if preset.smoke_enabled and not _smoke.is_empty() and not indoor:
		var heavy: = ExplosionPreset.heavy(kind)





		var plate: float = preset.plate_size(kind, size)
		var span: float = plate * (preset.heavy_smoke_match\
		* preset.heavy_smoke_particle_fit if heavy else preset.smoke_match)













		if _burst_fill > 0.0 and not heavy:
			span *= _burst_fill / preset.smoke_fill_ref
		var lift: = preset.heavy_smoke_lift if heavy\
		else preset.plate_frame(kind).y
		var centre: = deck + Vector3.UP * (plate * lift) + vis
		if heavy and _burst_realtime:









			if preset.heavy_linger and play_kind == Kind.HEAVY_ARTILLERY and on_deck\
			and not _linger_heavy.is_empty() and burst_dur > 0.0:
				_linger_queue.append([0.0, deck + vis, 
					_burst_hero_big / LINGER_REF * preset.heavy_linger_size, burst_dur, 
					_layer, true])
		elif _burst_blend and not preset.xg_small_column\
		and (play_kind == Kind.GRENADE or play_kind == Kind.ROCKET):







			if preset.xg_linger and not _linger.is_empty() and burst_dur > 0.0:
				var ls: float = _burst_hero_big / LINGER_REF * preset.xg_linger_size * linger_k
				_linger_queue.append([burst_dur * preset.xg_linger_at, deck + vis, ls, 
					burst_dur * (1.0 - preset.xg_linger_at), _layer])
		elif _burst_blend and preset.xg_wreck_alone and play_kind == Kind.VEHICLE:






			pass
		elif heavy:



			var handoff_delay: = burst_dur * preset.heavy_handoff_time\
			if burst_dur > 0.0 else 0.0
			_smoke_queue.append([handoff_delay, centre, span, deck.y, true, 
				preset.heavy_handoff_prewarm, _burst_tint, _layer])
		else:


			var delay: = minf(preset.smoke_delay, burst_dur * 0.85)\
			if burst_dur > 0.0 else preset.smoke_delay




			if _burst_realtime and burst_dur > 0.0:
				delay = maxf(preset.smoke_delay, burst_dur * preset.xg_handoff)
			_smoke_queue.append([delay, centre, span, deck.y, true, 0.0, 
				_burst_tint, _layer])













		if preset.smoke_impact and not heavy and (preset.xg_impact_puff or not _burst_realtime):






			var drawn: = plate * (_burst_fill if _burst_fill > 0.0 else 1.0)
			var puff: = drawn * preset.smoke_impact_size




			_smoke_queue.append([0.0, 
				Vector3(at.x, ground_y + puff * preset.smoke_impact_lift, at.z) + vis, 
				puff, ground_y, false, preset.smoke_impact_prewarm, _burst_tint, _layer])
	if preset.chunk_enabled and not _chunks.is_empty() and not indoor and not on_aircraft:


		for k in 2:
			var g: = _chunks[_chunk_i]
			_chunk_i = (_chunk_i + 1) % _chunks.size()


			if k == 0 and _burst_blend and not preset.xg_small_masonry\
			and (play_kind == Kind.GRENADE or play_kind == Kind.ROCKET):
				continue

			if k == 0 and on_cloth:
				continue
			var pm: = g.process_material as ParticleProcessMaterial
			if pm != null:
				pm.initial_velocity_min = preset.chunk_speed_min * play_size
				pm.initial_velocity_max = preset.chunk_speed_max * play_size
			_restart(g, Vector3(at.x, ground_y + 0.35, at.z) + vis)
			_sort_with_blast(g, deck)
	if preset.crater_enabled and not _craters.is_empty() and not on_cloth and on_deck:
		_stamp_crater(Vector3(at.x, ground_y, at.z), play_size)










	if not _blast_smoke.is_empty():
		var haze: = _claim_haze()
		TunnelNet.relayer(haze, _layer)


		var ground_span: = preset.plate_size(play_kind, play_size) * preset.smoke_match
		if ExplosionPreset.heavy(play_kind):



			ground_span = preset.plate_size(play_kind, play_size)\
			* preset.heavy_smoke_match * preset.heavy_ground_smoke_scale


		haze.fire(deck, ground_span, -1, 
			preset.heavy_ground_smoke_hold
			if ExplosionPreset.heavy(play_kind) else 1.0, 
			(preset.xg_blast_smoke or not _burst_realtime) and on_deck)
		_haze_fired(haze)
		return haze
	return null






func tos_over(kind: int, size: float, grad: bool) -> float:
	if kind != Kind.AIR_BOMB or grad:
		return 1.0
	var k: = size / maxf(preset.tier_size(Kind.AIR_BOMB), 0.01)
	return k if k >= TOS_OVER_FROM or absf(k - TosRocket.BLAST_SIZE) < 0.005 else 1.0






func _shock_profile(kind: int, size: float, ground_shock: = false) -> Vector3:


	if ground_shock and not ExplosionPreset.heavy(kind)\
	and preset.rocket_shock_enabled:
		return Vector3(preset.plate_size(kind, size) * preset.rocket_shock_reach, 
			preset.rocket_shock_strength, preset.rocket_shock_life)
	if kind == Kind.AIR_BOMB and preset.air_bomb_shock_enabled:
		return Vector3(preset.plate_size(kind, size) * preset.air_bomb_shock_reach, 
			preset.air_bomb_shock_strength, preset.air_bomb_shock_life)
	if kind == Kind.HEAVY_ARTILLERY and preset.heavy_shock_enabled:
		return Vector3(preset.plate_size(kind, size) * preset.heavy_shock_reach, 
			preset.heavy_shock_strength, preset.heavy_shock_life)
	if (kind == Kind.SHELL or kind == Kind.VEHICLE)\
	and preset.armour_shock_enabled:
		return Vector3(preset.plate_size(kind, size) * preset.armour_shock_reach, 
			preset.armour_shock_strength, preset.armour_shock_life)
	return Vector3.ZERO
















func dust_cloud(at: Vector3, span: float, drawn: = true) -> BlastSmoke:
	if _blast_smoke.is_empty():
		return null
	var haze: = _claim_haze()
	TunnelNet.relayer(haze, TunnelNet.fx_layer(at))
	haze.fire(at, maxf(span, 0.8), -1, 1.0, drawn)
	_haze_fired(haze)
	return haze











const HAZE_SLOTS: = 24
const HAZE_RESERVE: = 6
var _haze_seq: = {}
var _haze_n: = 0



func _claim_haze() -> BlastSmoke:
	var n: = _blast_smoke.size()
	for k in n:
		var i: = (_blast_smoke_i + k) % n
		if not _blast_smoke[i].live:
			_blast_smoke_i = (i + 1) % n
			return _blast_smoke[i]
	var pick: = 0
	var best: = INF
	for i in n:
		var c: = _blast_smoke[i]
		var key: = float(_haze_seq.get(c.get_instance_id(), 0))\
		- (1000000000.0 if c.retiring() else 0.0)
		if key < best:
			best = key
			pick = i


	_cut(&"haze_popped_drawn" if _blast_smoke[pick].visible else &"haze_popped_undrawn")
	_blast_smoke_i = (pick + 1) % n
	return _blast_smoke[pick]



func _haze_fired(c: BlastSmoke) -> void :
	_haze_n += 1
	_haze_seq[c.get_instance_id()] = _haze_n
	var cap: = maxi(preset.blast_smoke_pool, 1)
	var spare: = 0
	var oldest: Array = []
	for h in _blast_smoke:
		var seq: = int(_haze_seq.get(h.get_instance_id(), 0))
		h.conceals = _haze_n - seq < cap
		if not h.live or h.retiring():
			spare += 1
		elif not h.conceals:
			oldest.append(h)
	if spare >= HAZE_RESERVE or oldest.is_empty():
		return
	oldest.sort_custom( func(a, b): return int(_haze_seq.get(a.get_instance_id(), 0))\
	< int(_haze_seq.get(b.get_instance_id(), 0)))
	for h in oldest:
		if spare >= HAZE_RESERVE:
			break
		h.retire()
		_cut(&"haze_retired")
		spare += 1





func _keep_gshadow_reserve() -> void :
	var have: = 0
	for g in _gshadows.size():
		if not _gshadows[g].visible or _gs_retire[g] >= 0.0:
			have += 1





	var held: = {}
	for j in _burst_gshadow.size():
		if _burst_gshadow[j] >= 0 and _burst_smoke[j] >= 2:
			held[_burst_gshadow[j]] = true
	while have < GSHADOW_RESERVE:
		var pick: = -1
		var oldest: = 9223372036854775807
		for g in _gshadows.size():
			if held.has(g):
				continue
			if _gshadows[g].visible and _gs_retire[g] < 0.0 and _gs_seq[g] < oldest:
				oldest = _gs_seq[g]
				pick = g
		if pick < 0:
			return
		_gs_retire[pick] = GSHADOW_RETIRE
		_cut(&"gshadow_retired")
		have += 1









func _gs_push() -> void :
	if _gs_merge == null:
		return
	var live: = 0
	for g in _gshadows.size():
		var box: = _gshadows[g]
		if not box.visible:
			continue
		live |= 1 << g
		var t: = box.global_transform
		var h: = Vector3(absf(t.basis.x.x), absf(t.basis.y.y), absf(t.basis.z.z)) * 0.5
		_gs_data[g * GS_ROWS] = Vector4(t.origin.x - h.x, t.origin.z - h.z, t.origin.x + h.x, 
			t.origin.z + h.z)
	if live == 0 and _gs_live == 0:
		return
	_gs_merge.set_shader_parameter("slot_data", _gs_data)
	if live != _gs_live:
		_gs_merge.set_shader_parameter("live", live)
	_gs_neighbours(live, live != _gs_live)
	_gs_live = live










func _gs_neighbours(live: int, changed: bool) -> void :
	var cam: = get_viewport().get_camera_3d() if is_inside_tree() else null
	var view: = - cam.global_transform.basis.z if cam != null else Vector3.DOWN
	var now: = Time.get_ticks_msec()
	if not changed and view.is_equal_approx(_gs_near_view) and now - _gs_near_ms < GS_NEAR_MS:
		return
	_gs_near_ms = now
	_gs_near_view = view

	var hv: = Vector2(view.x, view.z) / maxf(absf(view.y), 0.05)
	var masks: = PackedInt32Array()
	masks.resize(_gshadows.size())
	var ids: = PackedInt32Array()
	for g in _gshadows.size():
		if live & (1 << g):
			ids.append(g)
	for i in ids.size():
		var a: = ids[i]
		var ba: = _gs_data[a * GS_ROWS]
		var ya: = _gs_data[a * GS_ROWS + 3].w
		for j in range(i + 1, ids.size()):
			var b: = ids[j]
			var bb: = _gs_data[b * GS_ROWS]
			var yb: = _gs_data[b * GS_ROWS + 3].w


			var dlo: = yb - ya - GSHADOW_REACH * 2.0
			var dhi: = yb - ya + GSHADOW_REACH * 2.0
			var ex: = Vector2(minf(dlo * hv.x, dhi * hv.x), maxf(dlo * hv.x, dhi * hv.x))
			var ez: = Vector2(minf(dlo * hv.y, dhi * hv.y), maxf(dlo * hv.y, dhi * hv.y))
			if bb.x + ex.x - GS_NEAR_MARGIN <= ba.z and ba.x <= bb.z + ex.y + GS_NEAR_MARGIN\
			and bb.y + ez.x - GS_NEAR_MARGIN <= ba.w and ba.y <= bb.w + ez.y + GS_NEAR_MARGIN:
				masks[a] |= 1 << b
				masks[b] |= 1 << a
	for g in _gshadows.size():
		if masks[g] != _gs_near[g]:
			var was: = _gs_near[g] != 0
			_gs_near[g] = masks[g]
			_gshadows[g].set_instance_shader_parameter("near", masks[g])
			if (masks[g] != 0) != was:
				_gs_mode(g, masks[g] != 0)






func _gs_mode(g: int, merged: bool) -> void :
	var box: = _gshadows[g]
	var m: = _gs_mats[g]
	if merged:
		box.material_override = m.next_pass
		box.material_overlay = _gs_merge
		box.set_instance_shader_parameter("slot", g)
		box.set_instance_shader_parameter("near", _gs_near[g])
	else:
		box.material_override = m
		box.material_overlay = null




func _gs_apply_modes() -> void :
	for g in _gshadows.size():
		_gs_mode(g, _gs_merge != null and _gs_near[g] != 0)




static func _gs_rect_row(r: Vector4) -> Vector4:
	return Vector4(r.x, r.y, 1.0 / maxf(r.z - r.x, 0.001), 1.0 / maxf(r.w - r.y, 0.001))

















func _claim_burst(skip: = -1) -> int:
	var n: = _bursts.size()
	for k in n:
		var i: int = (_burst_i + k) % n
		if i != skip and _burst_age[i] < 0.0:
			_burst_i = (i + 1) % n
			_cut(&"plate_fired")
			return i




	var worst: = -1
	var most: = -1.0
	for i in n:
		if i == skip:
			continue
		var t: float = _burst_age[i] / maxf(_burst_dur[i], 0.01)
		if _burst_retire[i] >= 0.0:
			t = 10.0 - _burst_retire[i]


		if _burst_smoke[i] != 0:
			t -= 100.0
		if t > most:
			most = t
			worst = i
	if worst < 0:
		return -1
	_burst_i = (worst + 1) % n
	_cut(&"plate_fired")
	_cut(&"plate_stolen" if _burst_retire[worst] < 0.0 else &"plate_stolen_retiring")
	return worst



func _free_bursts() -> int:
	var free: = 0
	for a in _burst_age:
		if a < 0.0:
			free += 1
	return free








func _keep_reserve() -> void :
	var have: = 0
	for i in _bursts.size():
		if _burst_age[i] < 0.0 or _burst_retire[i] >= 0.0:
			have += 1
	while have < BURST_RESERVE:
		var pick: = -1
		var most: = -1.0
		for i in _bursts.size():



			if _burst_age[i] <= 0.0 or _burst_retire[i] >= 0.0 or _burst_smoke[i] != 0:
				continue
			var t: float = _burst_age[i] / maxf(_burst_dur[i], 0.01)
			if t > most:
				most = t
				pick = i
		if pick < 0:
			return
		_burst_retire[pick] = BURST_RETIRE
		_cut(&"plate_retired")
		have += 1







func _clear_time(bag: SheetSet, k: int, dur: float) -> float:
	var b: = bag.base[k]
	if b.size() < 2:
		return dur * 0.35
	var n: = b.size()
	for j in n:
		if b[j] > b[0] + 0.05:
			var f: = float(j) / float(n - 1)
			var cells: = bag.cells[k]
			if not cells.is_empty():
				var c: = f * float(cells.size() - 1)
				var lo: = int(c)
				var hi: = mini(lo + 1, cells.size() - 1)
				f = lerpf(cells[lo], cells[hi], c - float(lo))
			return f * dur
	return dur








func sky_top() -> float:



	var top: = 0.0
	for i in _bursts.size():

		if _burst_age[i] >= 0.0 and _burst_layered[i] == 1 and _burst_smoke[i] != 2:
			top = maxf(top, _bursts[i].global_position.y + _burst_big[i] * 0.5 * 0.8165)






		elif _burst_age[i] >= 0.0 and _burst_smoke[i] == 2 and _nuke_slide > 0.0:
			top = maxf(top, (_nuke_slide + NUKE_NEAR) * 0.57735)
	return top









func snow_pair(kind: int) -> bool:
	return preset != null and preset.xg_snow_pair and snow_look(plate_style)\
	and (kind == Kind.HEAVY_ARTILLERY or kind == Kind.AIR_BOMB)


func draws_layered(kind: int) -> bool:
	return not _pinned_now and plate_mode != PlateMode.OLD and kind >= 0\
	and kind < _xg_sets.size() and not (_xg_sets[kind] as SheetSet).is_empty()

































func _fire_burst(at: Vector3, ground_y: float, size: = 1.0, kind: = Kind.GRENADE, 
		grad: = false, air: = false) -> float:
	_burst_eff = size
	_burst_realtime = false


	var artillery: = grad and kind == GRAD_KIND
	_last_grad = artillery
	_burst_hero_bag = null
	_burst_blend = false
	_burst_hero_k = -1
	_burst_hero_slot = -1
	last_mix = -1
	if _bursts.is_empty() or _sets.is_empty():
		return 0.0
	var grounded: = ExplosionPreset.grounded(kind)
	var heavy: = ExplosionPreset.heavy(kind)
	var t: = preset.tier(kind)


	var speed: = maxf(t.y, 0.05)
	var tail: = clampf(t.w, 0.0, 0.99)




	var frame: = preset.plate_frame(kind)







	var xg: SheetSet = null


	var hind: = air and kind == Kind.ROCKET
	if draws_layered(kind):
		xg = _xg_hind if hind and _xg_hind != null else _xg_sets[kind]


	var in_room: = not _room.is_empty() and _xg_room != null and not _xg_room.is_empty()
	if in_room:
		xg = _xg_room
	var xk: = -1
	var pair: = false
	var jitter: = 1.0
	if xg != null:
		var alone: = false


		if Net.role != Net.Role.OFF or ReplayRec.solo or _xg_rng == null:
			var pick: = plate_pick(kind, at, xg.tex.size(), preset.xg_solo_share)
			xk = pick.x
			alone = pick.y == 1
			jitter = plate_jitter(kind, at, preset.xg_size_jitter)
		else:
			alone = _xg_rng.randf() < preset.xg_solo_share
			xk = xg.next()
			jitter = 1.0 + _xg_rng.randf_range( - preset.xg_size_jitter, 
				preset.xg_size_jitter)
		if grad and preset.xg_grad_alone:
			alone = true


		elif preset.xg_small_alone and (kind == Kind.GRENADE or kind == Kind.ROCKET):
			alone = true

		elif preset.xg_shell_alone and kind == Kind.SHELL:
			alone = true

		elif preset.xg_wreck_alone and kind == Kind.VEHICLE:
			alone = true

		elif snow_pair(kind):
			alone = false
		pair = plate_mode == PlateMode.BLEND\
		or (plate_mode == PlateMode.MIXED and not alone)


		if pair and _free_bursts() < 2:
			pair = false



	var under_big: float = frame.x * size * jitter
	var hero_big: = under_big
	if xg != null and xg.ortho[xk] > 0.0:
		hero_big = xg.ortho[xk] * preset.xg_scale(kind, artillery, hind, 
			_xg_hind_own if hind else _xg_grad_own) * size * jitter

	if in_room and xg.ortho[xk] > 0.0:
		hero_big = xg.ortho[xk] * preset.xg_room_scale * size / maxf(preset.tier_size(kind), 0.01)\
		* (preset.xg_room_rocket if kind == Kind.ROCKET else 1.0) * jitter\
		* (RoomBlast.SMALL_TAKE if RoomBlast.small else 1.0)











	var bag: SheetSet = _sets[kind]
	var k: = bag.next()
	if pair and kind < _partner_sets.size():
		var widest: float = xg.fill[xk] * hero_big * preset.xg_partner_fit\
		/ maxf(under_big, 0.01) if xg.fill[xk] > 0.0 else INF
		bag = _partner_sets[kind]
		k = bag.next_fitting(widest)








	var seed_v: = Vector2(randf_range(-40.0, 40.0), randf_range(-40.0, 40.0))\
	if heavy else Vector2.ZERO
	var roll: = 0.0 if grounded else randf_range( - preset.burst_roll, preset.burst_roll)





	if xg != null and (kind == Kind.GRENADE or kind == Kind.ROCKET)\
	and preset.xg_small_roll >= 0.0 and preset.burst_roll > 0.0:
		roll *= preset.xg_small_roll / preset.burst_roll

	var hero_bag: = bag
	var hero_k: = k
	if xg != null:
		hero_bag = xg
		hero_k = xk
	elif hero_bag.layered and hero_bag.ortho[hero_k] > 0.0:


		hero_big = hero_bag.ortho[hero_k] * preset.xg_scale(kind, artillery, hind) * size * jitter
	_burst_realtime = hero_bag.layered and hero_bag.curve[hero_k].size() == 5
	var hero_dur: float = hero_bag.dur[hero_k] if _burst_realtime\
	else hero_bag.dur[hero_k] / speed
	_burst_hero_big = hero_big
	_burst_clear_t = _clear_time(hero_bag, hero_k, hero_dur)
	_burst_hero_bag = hero_bag
	_burst_hero_k = hero_k
	last_slots.clear()
	var under: = _claim_burst() if pair else -1
	var i: = _claim_burst(under)
	if pair and i < 0:

		i = under
		under = -1
	if under >= 0:
		_bind(under, bag, k, at, ground_y, kind, under_big, Role.UNDER, 
			minf(bag.dur[k] / speed, hero_dur), 
			clampf(t.w - preset.xg_under_tail_lead, 0.0, 0.99), roll, seed_v)
		last_slots.append(under)



	_burst_hero_slot = i
	_bind_room = _room if in_room else {}
	_bind(i, hero_bag, hero_k, at, ground_y, kind, hero_big, 
		Role.HERO if under >= 0 else Role.SOLO, hero_dur, tail, roll, seed_v, 
		preset.xg_dark_lift if xg != null else 0.0, 
		maxf(hero_big, under_big) * preset.xg_sort_offset if under >= 0 else 0.0)
	_bind_room = {}
	last_slots.append(i)


	if xg != null and kind == Kind.HEAVY_ARTILLERY:
		_mix_in(at, ground_y, size, jitter)
	_keep_reserve()







	_burst_tint = hero_bag.late[hero_k]
	_burst_fill = hero_bag.fill[hero_k]
	_burst_anchor = hero_bag.anchor[hero_k]
	_burst_eff = hero_big / maxf(frame.x, 0.01)
	return hero_dur




















func _mix_in(at: Vector3, ground_y: float, size: float, jitter: float) -> void :
	if _mix_set == null or preset.heavy_mix_share <= 0.0 or _seat_wall:
		return
	var mk: = -1
	if Net.role != Net.Role.OFF or ReplayRec.solo:
		var pick: = mix_pick(Kind.HEAVY_ARTILLERY, at, _mix_set.tex.size(), 
			preset.heavy_mix_share)
		if pick.y == 0:
			return
		mk = pick.x
	elif _mix_rng.randf() >= preset.heavy_mix_share:
		return
	if _free_bursts() <= BURST_RESERVE:
		_cut(&"heavy_mix_given_way")
		return
	if mk < 0:
		mk = _mix_set.next()
	if _mix_set.ortho[mk] <= 0.0:
		return
	var m: = _claim_burst()
	if m < 0:
		return
	var ts: = preset.tier(Kind.SHELL)
	var big: float = _mix_set.ortho[mk] * preset.heavy_mix_scale() * size * jitter
	var dur: float = _mix_set.dur[mk] if _mix_set.curve[mk].size() == 5\
	else _mix_set.dur[mk] / maxf(ts.y, 0.05)
	_bind(m, _mix_set, mk, at, ground_y, Kind.SHELL, big, Role.MIX, dur, 
		clampf(ts.w, 0.0, 0.99), 0.0, Vector2.ZERO, preset.xg_dark_lift, - MIX_SORT_BACK)
	last_mix = m
	if preset.shadow_enabled and preset.xg_ground_shadow and _layer == 1\
	and _mix_set.shadow[mk] != null:
		_fire_ground_shadow(m, Vector3(at.x, ground_y, at.z), big, _mix_set, mk)













func _bind(i: int, bag: SheetSet, k: int, at: Vector3, ground_y: float, 
		kind: int, big: float, role: int, dur: float, tail: float, roll: float, 
		seed_v: Vector2, dark: = 0.0, sort: = 0.0) -> void :
	var mi: = _bursts[i]
	TunnelNet.relayer(mi, _layer)

	_drop_nuke_depth(i)

	if i < _burst_smoke.size():
		_burst_smoke[i] = 0
	_smoke_open.erase(i)
	_room_spots.erase(i)

	if i < _burst_gshadow.size() and _burst_gshadow[i] >= 0:
		_gshadows[_burst_gshadow[i]].visible = false
		_burst_gshadow[i] = -1
		_gs_push()
	var frame: = preset.plate_frame(kind)





	var lift: float = frame.y if bag.deck[k] < 0.0 else 0.5 - bag.deck[k]















	var ca: float = bag.aspect[k]






	var org: Vector2 = bag.origin[k]
	var by_point: = org.x >= 0.0 and not bag.upright[k]


	var up_y: = 0.8165
	var right: = Vector3(0.70711, 0.0, -0.70711)
	var back: = Vector3(0.57735, 0.57735, 0.57735)
	var cam: = get_viewport().get_camera_3d() if is_inside_tree() else null
	_burst_vx[i] = Vector3.ZERO
	_burst_vz[i] = Vector3.ZERO
	if cam != null:
		var cb: = cam.global_transform.basis
		up_y = clampf(cb.y.y, 0.2, 1.0)
		right = Vector3(cb.x.x, 0.0, cb.x.z).normalized()
		back = cb.z.normalized()
		_burst_vx[i] = cb.x
		_burst_vz[i] = cb.z
	var ground: = Vector3(at.x, ground_y, at.z)
	var rise: float = big * (0.5 - org.y) if by_point else big * lift
	var side: float = big * ca * (0.5 - org.x) if by_point else 0.0






	var pull: = CLOTH_PULL if _on_cloth and cam != null else 0.0
	var seat: = plate_seat(ground, rise, side, pull, by_point, right, back, up_y)


	_burst_ground[i] = ground
	_burst_rise[i] = rise
	_burst_side[i] = side
	_burst_pull[i] = pull
	_burst_below[i] = -1.0
	_burst_body[i] = -1
	_burst_shift[i] = Vector3.ZERO
	_burst_sort[i] = sort
	_burst_viewed[i] = 1 if by_point else (2 if pull != 0.0 else 0)
	mi.global_position = seat
	mi.scale = Vector3(big * ca, big, big * ca)
	mi.visible = true











	mi.sorting_offset = sort - _ground_lead(seat, Vector3(at.x, ground_y, at.z))


	_burst_seat[i] = seat
	_burst_big[i] = big
	_burst_base[i] = bag.base[k]
	_burst_cells[i] = bag.cells[k]
	_burst_layered[i] = 1 if bag.layered else 0


	var sf: float = bag.seat_follow[k]
	_burst_follow[i] = preset.plate_seat_follow if sf < 0.0 else sf
	var t: = preset.tier(kind)
	_burst_age[i] = 0.0

	_nuke_held.erase(i)
	_cook_slide.erase(i)
	_burst_dur[i] = dur
	_burst_punch[i] = maxf(t.z, 0.05)
	_burst_tail[i] = tail
	_burst_role[i] = role
	_burst_retire[i] = -1.0
	_burst_pos[i] = 0.0



	_burst_curve[i] = bag.curve[k] if bag.curve[k].size() == 5 else preset.curve(kind)
	_burst_norm[i] = maxf(_integrate(dur, _burst_punch[i], SPEED_STEPS, _burst_curve[i]), 0.0001)
	var mat: = _burst_mats[i]
	var heavy: = ExplosionPreset.heavy(kind)



	var clean: = bag.layered and preset.xg_clean and role != Role.UNDER

	var footed: = bag.layered and role != Role.UNDER and not _seat_wall






	_set_param(mat, "plate_metres", big)



	mat.set_shader_parameter("density", preset.smoke_density
		* (preset.xg_under_smoke if role == Role.UNDER else 1.0))
	mat.set_shader_parameter("fire_alpha", 
		preset.xg_under_fire if role == Role.UNDER else 1.0)
	mat.set_shader_parameter("dark_lift", dark)


	set_regrade(mat, &"blast", 
		regrade_for(_plate_name(bag.tex[k]), plate_style) if bag.layered else 0.0)


	_set_param(mat, "alpha_lift", 1.0 if clean else preset.alpha_lift)



	_set_param(mat, "normal_strength", 0.0 if clean else preset.normal_strength)
	_set_param(mat, "prelit", 1.0 if clean else 0.0)
	_set_param(mat, "prelit_level", preset.xg_prelit_level)
	_set_param(mat, "detail_gain", 0.0 if clean else DETAIL_GAIN)
	_set_param(mat, "edge_noise", 0.0 if clean
		else (preset.heavy_edge_noise if heavy else preset.edge_noise))
	_set_param(mat, "edge_scale", 
		preset.heavy_edge_scale if heavy else preset.edge_scale)
	_set_param(mat, "edge_tear", 0.0 if clean or not heavy else preset.heavy_edge_tear)



	_set_param(mat, "edge_wrap", preset.xg_edge_wrap if clean else 0.0)
	_set_param(mat, "edge_wrap_lod", preset.xg_edge_wrap_lod)

	_set_param(mat, "gs_on", 0.0)
	_set_param(mat, "ground_tint", preset.ground_dust_color)
	_set_param(mat, "ground_tint_mix", preset.xg_ground_tint if footed else 0.0)
	_set_param(mat, "ground_tint_height", maxf(preset.xg_ground_tint_height * big, 0.05))
	_set_param(mat, "ground_feather", maxf(GROUND_FEATHER, preset.xg_ground_feather * big)
		if footed else GROUND_FEATHER)






	var dt: Texture2D = bag.depth[k] if footed and k < bag.depth.size() else null
	var deep: = dt != null and preset.xg_depth > 0.0 and bag.ortho[k] > 0.0
	_set_param(mat, "has_depth", deep)
	_set_param(mat, "smoke_depth", dt if deep else null)
	_set_param(mat, "depth_range", bag.depth_range[k] if deep else Vector2(0.0, 1.0))
	_set_param(mat, "depth_scale", big / bag.ortho[k] * preset.xg_depth if deep else 0.0)
	_set_param(mat, "depth_bias", CLOTH_PULL if _on_cloth else 0.0)
	_set_param(mat, "burst_ground", Vector3(at.x, ground_y, at.z))



	if i < _burst_glide_k.size():
		_burst_glide_k[i] = glide_k(at) if wind_glide > 0.0 and _bind_room.is_empty() else 0.0
		if _glide_log:
			print("[glide]%s k %.2f at (%d, %d)" % ["" if Net.role == Net.Role.OFF
				else (" host" if Net.role == Net.Role.HOST else " joiner"), 
				_burst_glide_k[i], floori(at.x), floori(at.z)])

	var cf: = ExplosionPreset.xg_contact_factors(_plate_name(bag.tex[k]))













	var blend: = clean and kind < _xg_sets.size()\
	and (bag == _xg_sets[kind] or (kind == Kind.ROCKET and bag == _xg_hind)
		or (role == Role.MIX and bag == _mix_set) or (bag == _xg_room and _xg_room != null))\
		and (preset.xg_blend_all or kind == Kind.GRENADE or kind == Kind.ROCKET
		or kind == Kind.SHELL or kind == Kind.VEHICLE
		or (kind == GRAD_KIND and _xg_grad_own))
	var cs: = clampf(big / preset.xg_contact_ref, 0.25, 1.0)\
	if blend and preset.xg_contact_ref > 0.0 else 1.0
	_set_param(mat, "contact_h", preset.xg_contact_height * cf.x * cs if deep else 0.0)
	_set_param(mat, "contact_ragged", clampf(preset.xg_contact_ragged * cf.y, 0.0, 1.0))
	_set_param(mat, "contact_noise", preset.xg_contact_noise * cs)
	_set_param(mat, "occlude_dist", OCCLUDE_DIST * cs)


	_set_param(mat, "deck_veil", 0.0)
	if deep:
		_set_param(mat, "ground_feather", 0.05)


	if _seat_wall:
		_set_param(mat, "ground_feather", maxf(big * WALL_FEATHER, 0.6))








	_set_param(mat, "top_mask", 
		preset.heavy_top_mask if heavy and bag.letterboxed[k] else 0.0)
	_set_param(mat, "top_content", preset.heavy_top_content)
	_set_param(mat, "top_jag", preset.heavy_top_jag)
	_set_param(mat, "top_feather", preset.heavy_top_feather)
	_set_param(mat, "top_scale", preset.heavy_top_scale)
	_set_param(mat, "top_start", preset.heavy_top_start)
	_set_param(mat, "shade_noise", 0.0 if clean
		else (preset.heavy_shade_noise if heavy else preset.shade_noise))
	_set_param(mat, "shade_scale", 
		preset.heavy_shade_scale if heavy else preset.shade_scale)
	_set_param(mat, "dissolve_soft", 
		preset.heavy_dissolve_soft if heavy else preset.dissolve_soft)
	_set_param(mat, "dissolve_noise", 
		preset.heavy_dissolve_noise if heavy else preset.dissolve_noise)
	_set_param(mat, "dissolve_scale", 
		preset.heavy_dissolve_scale if heavy else preset.dissolve_scale)
	_set_param(mat, "handoff_mix", 1.0 if heavy and not clean else 0.0)
	_set_param(mat, "handoff_start", preset.heavy_handoff_start)
	_set_param(mat, "handoff_tint", preset.heavy_handoff_tint)
	_set_param(mat, "noise_seed", seed_v)





	_set_param(mat, "upright", bag.upright[k])


	_set_param(mat, "cell_aspect", ca)
	_set_param(mat, "sheet", bag.tex[k])
	_set_param(mat, "grid", bag.grid[k])
	_set_param(mat, "ease", bag.ease[k])
	_set_param(mat, "data_tex", bag.data[k])
	_set_param(mat, "has_data", bag.data[k] != null)
	_set_param(mat, "flow_tex", bag.flow[k])
	_set_param(mat, "has_flow", bag.flow[k] != null)
	_set_param(mat, "flow_scale", bag.flow_scale[k])








	var starved: = bag.flow[k] != null
	_set_param(mat, "blend", 1.0 if starved else 0.0)
	_set_param(mat, "flow_max", maxf(FLOW_MAX, bag.flow_scale[k]) if starved else FLOW_MAX)
	_set_param(mat, "progress", 0.0)
	_set_param(mat, "cell_pos", 0.0 if not bag.cells[k].is_empty() else -1.0)
	_set_param(mat, "fade", 1.0)
	_set_param(mat, "dissolve", 0.0)
	_set_param(mat, "roll", roll)


	_set_param(mat, "grow", 1.0)
	_set_param(mat, "grow_r", 0.0)
	_set_param(mat, "heat_scale", 1.0)
	_set_param(mat, "smoke_tint", preset.smoke_tint)



	var soft: Texture2D = bag.soft[k] if blend and k < bag.soft.size() else null

	if role != Role.UNDER and role != Role.MIX:
		_burst_blend = blend
	_set_param(mat, "pm_srgb", preset.xg_pm_srgb if blend else 0.0)
	_set_param(mat, "opacity", preset.xg_opacity if blend else 1.0)
	_set_param(mat, "border_feather", preset.xg_border_feather if blend else 0.0)
	_set_param(mat, "soft_sheet", soft)
	_set_param(mat, "has_soft", soft != null)
	_set_param(mat, "soft_feather", preset.xg_feather if soft != null else 0.0)
	_set_param(mat, "soft_body", preset.xg_feather_body)
	_set_param(mat, "sheet_aa", preset.xg_sheet_aa if blend else 0.0)
	_set_param(mat, "sheet_sharpen", preset.xg_sharpen if soft != null else 0.0)
	_bind_room_cut(mat)





const BURST_ROWS: = 23





func _bind_room_cut(mat: ShaderMaterial) -> void :

	_set_param(mat, "keep_n", 0)
	_set_param(mat, "room_clip", 0.0)
	_set_param(mat, "room_rag", 0.0)
	if _bind_room.is_empty():
		_set_param(mat, "room_on", 0.0)
		_set_param(mat, "room_lay", 0.0)
		return
	var r: = _bind_room
	_set_param(mat, "room_on", 1.0)





	_set_param(mat, "room_lay", 0.0 if RoomBlast.old_foot else 1.0)
	if not RoomBlast.old_foot:
		_set_param(mat, "contact_h", 0.0)
		_set_param(mat, "ground_tint_mix", 0.0)
	_set_param(mat, "room_c", r.c)
	_set_param(mat, "room_half", r.half)
	_set_param(mat, "room_u", r.u)
	_set_param(mat, "room_y", Vector2(float(r.floor), float(r.ceil)))
	_set_param(mat, "room_feather", preset.room_feather)
	_set_param(mat, "room_debug", 1.0 if UserArgs.args.has("--roomdebug") else 0.0)
	var gaps: Array = r.get("gaps", [])
	var gp: = PackedVector4Array()
	var gn: = PackedVector4Array()
	gp.resize(RoomBlast.MAX_GAPS)
	gn.resize(RoomBlast.MAX_GAPS)
	var n: = mini(gaps.size(), RoomBlast.MAX_GAPS)
	for j in n:
		var g: Array = gaps[j]
		var p: Vector3 = g[0]
		var o: Vector3 = g[1]
		gp[j] = Vector4(p.x, p.z, float(g[2]), float(g[5]))
		gn[j] = Vector4(o.x, o.z, float(g[3]), float(g[4]))
	_set_param(mat, "room_gap", gp)
	_set_param(mat, "room_gap_n", gn)
	_set_param(mat, "room_gaps", n)



const ROOM_SMOKE: = preload("res://scripts/fx/room_smoke.gd")

var linger_k: = 1.0

var plate_off_once: = false




var aircraft_once: = false


var _room_spots: = {}






func _room_seat(i: int) -> void :
	var r: Array = _room_spots[i]
	var from: Vector2 = r[0]
	var to: Vector2 = r[1]
	var at: = from.lerp(to, smoothstep(0.0, 1.0, _burst_age[i] / ROOM_SMOKE.SETTLE_S))
	var cam: = _playing_camera()
	if cam != null:
		_burst_vx[i] = cam.global_transform.basis.x
		_burst_vz[i] = cam.global_transform.basis.z
	var right: = Vector3(_burst_vx[i].x, 0.0, _burst_vx[i].z)
	right = right.normalized() if right.length_squared() > 1e-06 else Vector3(0.70711, 0.0, -0.70711)
	var back: = _burst_vz[i] if _burst_vz[i].length_squared() > 1e-06 else Vector3(0.57735, 0.57735, 0.57735)
	var up_y: = clampf(sqrt(maxf(1.0 - back.y * back.y, 0.0)), 0.2, 1.0)
	var p: = Vector2.ZERO
	if _burst_body[i] >= 0:
		p = smoke_body(_burst_body[i], _burst_age[i] / float(r[3])) * _burst_body_m[i]
		var t: = view_turn(right)
		p = Vector2(p.x * t.x - p.y * t.y, p.x * t.y + p.y * t.x)
	var ground: = Vector3(at.x - p.x, float(r[2]), at.y - p.y)
	var seat: = plate_seat(ground, _burst_rise[i], _burst_side[i], 0.0, true, right, back, up_y)
	_burst_ground[i] = ground
	_burst_seat[i] = seat
	var mi: = _bursts[i]
	mi.global_position = seat


	var so: = _burst_sort[i] - (seat - Vector3(to.x, float(r[2]), to.y)).dot(back)
	if absf(mi.sorting_offset - so) > 0.001:
		mi.sorting_offset = so
	_set_param(_burst_mats[i], "burst_ground", ground)





func _bind_room_smoke(mat: ShaderMaterial) -> void :
	_set_param(mat, "room_lay", 2.0)
	_set_param(mat, "room_clip", ROOM_SMOKE.CLIP)
	_set_param(mat, "room_rag", ROOM_SMOKE.RAG)
	_set_param(mat, "room_feather", ROOM_SMOKE.FEATHER)
	_set_param(mat, "occlude_dist", 0.3)



func _bind_keep_out(mat: ShaderMaterial, keep: PackedFloat32Array) -> void :
	var n: = mini(keep.size() / 6, ROOM_SMOKE.KEEP_MAX)
	var box: = PackedVector4Array()
	var ys: = PackedVector4Array()
	box.resize(ROOM_SMOKE.KEEP_MAX)
	ys.resize(ROOM_SMOKE.KEEP_MAX)
	for j in n:
		box[j] = Vector4(keep[j * 6], keep[j * 6 + 1], keep[j * 6 + 2], keep[j * 6 + 3])
		ys[j] = Vector4(keep[j * 6 + 4], keep[j * 6 + 5], 0.0, 0.0)
	_set_param(mat, "keep_box", box)
	_set_param(mat, "keep_y", ys)
	_set_param(mat, "keep_n", n)




func has_room_takes() -> bool:
	return _xg_room != null and not _xg_room.is_empty()






func describe_last() -> String:
	var parts: = PackedStringArray()


	var slots: = last_slots.duplicate()
	if last_mix >= 0:
		slots.append(last_mix)
	for i in slots:
		var tex: = _burst_mats[i].get_shader_parameter("sheet") as Texture2D
		var sheet: = "?"
		if tex != null:

			sheet = tex.resource_path.get_file().get_basename() if tex.resource_path != ""\
			else tex.resource_name + " (%s)" % xg_compress
		parts.append("%s=%s@%.1fm" % [Role.keys()[_burst_role[i]].to_lower(), sheet, 
			_burst_big[i]])
	var mode: String = "pinned" if _pinned_now else PLATE_MODE_NAMES[plate_mode]

	if _last_dome >= 0.0:
		parts.append("dome=%s" % ("%.1fm" % _last_dome if _last_dome > 0.0 else "none"))
	if _last_flash > 0.0:
		parts.append("flash=%.1fm" % _last_flash)
	return "%s%s %s" % [mode, " grad" if _last_grad and plate_mode != PlateMode.OLD
		else "", " ".join(parts)]



























func _fire_smoke(p: GPUParticles3D, at: Vector3, span: float, 
		prewarm: = 0.0, tint: = Color.BLACK) -> void :
	var pm: = p.process_material as ParticleProcessMaterial
	if pm != null:
		var birth: float = maxf(span, 0.5) * SMOKE_BIRTH * preset.smoke_start_size
		pm.emission_sphere_radius = maxf(span * SMOKE_SPREAD, 0.3)
		pm.scale_min = birth * SMOKE_SMALL
		pm.scale_max = birth * SMOKE_LARGE
		if wind_glide > 0.0:
			pm.gravity = _turn_to_wind(preset.smoke_drift)

			p.local_coords = true
	var mat: = p.material_override as StandardMaterial3D
	if mat != null:



		var base: = preset.smoke_color



		if _layer == TunnelNet.LAYER:
			base = base * BELOW_SMOKE_DIM
		if tint.r + tint.g + tint.b > 0.001:























			var k: = clampf(_lum(tint) * SMOKE_TINT_LIT / maxf(_lum(base), 0.001), 
				SMOKE_TINT_MIN, SMOKE_TINT_MAX)
			mat.albedo_color = Color(k, k, k)
		else:
			mat.albedo_color = Color.WHITE


	p.preprocess = maxf(prewarm, 0.0)
	if _smoke_rng != null:
		p.seed = _smoke_rng.randi()
	_restart(p, at)













const LINGER_POOL: = 10


const LINGER_REF: = 11.0




const LINGER_LIFE: = 14.0
const LINGER_SEED: = 6113
const LINGER_FRAMES: = 3



const HEAVY_LINGER_POOL: = 6
const HEAVY_LINGER_LIFE: = 28.0

static var _linger_tex: ImageTexture = null
static var _linger_nrm: ImageTexture = null


func _build_linger() -> void :


	if _linger_tex == null:
		_linger_tex = puff_atlas(128, LINGER_SEED, LINGER_FRAMES, 0.72, 0.5)
		_linger_nrm = puff_normals(_linger_tex.get_image(), LINGER_FRAMES, 16.0)
	_linger_rng = RandomNumberGenerator.new()
	_linger_rng.seed = LINGER_SEED
	_linger_ramps.clear()
	for i in LINGER_POOL:
		_linger.append(_linger_emitter(preset.xg_linger_count, LINGER_LIFE, false))

	for i in HEAVY_LINGER_POOL:
		_linger_heavy.append(_linger_emitter(preset.heavy_linger_count, HEAVY_LINGER_LIFE, true))
		_linger_heavy_fired.append( - INF)




func _linger_emitter(amount: int, life: float, heavy: bool) -> GPUParticles3D:
	var tex: = _linger_tex
	var p: = GPUParticles3D.new()
	p.amount = maxi(amount, 2)
	p.lifetime = life
	p.preprocess = 0.0
	p.one_shot = true

	p.use_fixed_seed = true

	p.explosiveness = 0.8
	p.emitting = false
	p.local_coords = false
	p.draw_order = GPUParticles3D.DRAW_ORDER_VIEW_DEPTH


	p.visibility_aabb = AABB(Vector3(-18, -8, -18), Vector3(36, 26, 36)) if heavy\
	else AABB(Vector3(-10, -2, -10), Vector3(20, 12, 20))
	var pm: = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 1.1
	pm.lifetime_randomness = 0.12
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 75.0
	pm.initial_velocity_min = 0.05
	pm.initial_velocity_max = 0.3


	pm.gravity = preset.smoke_drift * 0.08 + Vector3(0.0, 0.06, 0.0)
	pm.damping_min = 0.4
	pm.damping_max = 0.9
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	pm.angular_velocity_min = -6.0
	pm.angular_velocity_max = 6.0
	pm.anim_offset_min = 0.0
	pm.anim_offset_max = 1.0
	pm.scale_min = 1.3
	pm.scale_max = 2.6
	pm.scale_curve = ramp_curve(1.0, 1.8, 0.3, 0.34)
	pm.color_ramp = _linger_ramp(0.15, 0.7, 0.95)


	pm.color_initial_ramp = spread_ramp(0.8, 1.1)
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.25
	pm.turbulence_noise_scale = 1.8
	pm.turbulence_influence_min = 0.05
	pm.turbulence_influence_max = 0.18
	p.process_material = pm
	p.draw_pass_1 = puff_quad()
	var m: = puff_material(tex, LINGER_FRAMES)



	m.proximity_fade_distance = 0.8





	m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
	m.normal_enabled = true
	m.normal_texture = _linger_nrm
	m.roughness = 1.0
	m.metallic_specular = 0.0
	p.material_override = m
	add_child(p)
	return p





func _linger_ramp(fin: float, hold: float, end: float, opacity: = -1.0) -> GradientTexture1D:
	var op: = preset.xg_linger_opacity if opacity < 0.0 else opacity
	var f: = clampf(fin, 0.02, 0.5)
	var e: = clampf(end, f + 0.06, 1.0)
	var h: = clampf(hold, f + 0.02, e - 0.04)
	var key: = "%.3f|%.3f|%.3f|%.3f" % [f, h, e, op]
	if _linger_ramps.has(key):
		return _linger_ramps[key]
	var g: = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, f, h, h + (e - h) * 0.35, e, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 0.0), Color(1, 1, 1, op), 
		Color(1, 1, 1, op * 0.94), Color(1, 1, 1, op * 0.5), Color(1, 1, 1, 0.0), 
		Color(1, 1, 1, 0.0)])
	var t: = GradientTexture1D.new()
	t.gradient = g
	_linger_ramps[key] = t
	return t





func _fire_linger(p: GPUParticles3D, deck: Vector3, s: float, left: float, 
		heavy: = false) -> void :


	var life: = p.lifetime
	var l: = maxf(left, 0.5)
	var fade: = minf(preset.heavy_linger_fade if heavy else preset.xg_linger_fade, life * 0.4)
	var hold: = clampf(preset.heavy_linger_hold if heavy else preset.xg_linger_hold, 0.0, 
		life - l - fade)
	var fade_in: = preset.heavy_linger_fade_in if heavy else preset.xg_linger_fade_in
	var pm: = p.process_material as ParticleProcessMaterial
	if pm != null:
		pm.emission_sphere_radius = 1.1 * s


		var b: = sqrt(s) if heavy else s
		pm.scale_min = 1.3 * b
		pm.scale_max = 2.6 * b
		if wind_glide > 0.0:
			pm.gravity = _turn_to_wind(preset.smoke_drift) * 0.08 + Vector3(0.0, 0.06, 0.0)
		pm.color_ramp = _linger_ramp(minf(fade_in, l * 0.7) / life, (l + hold) / life, 
			(l + hold + fade) / life, preset.heavy_linger_opacity if heavy else -1.0)
	var mat: = p.material_override as StandardMaterial3D
	if mat != null:
		mat.albedo_color = preset.heavy_linger_color if heavy else preset.xg_linger_color


	var turn: = _linger_rng.randf() * TAU if _linger_rng != null else 0.0
	TunnelNet.relayer(p, _layer)


	p.global_transform = Transform3D(Basis(Vector3.UP, turn), 
		deck + Vector3.UP * ((1.6 if heavy else 0.9) * s))


	_sort_on_ground(p, deck)
	p.restart(true)






func _fire_heavy_linger(lq: Array) -> void :
	for i in _linger_heavy.size():
		var out: = _linger_heavy[i].lifetime * (2.0 - _linger_heavy[i].explosiveness)
		if _linger_clock - _linger_heavy_fired[i] >= out:
			_linger_heavy_fired[i] = _linger_clock
			_fire_linger(_linger_heavy[i], lq[1], float(lq[2]), float(lq[3]), true)
			return
	_cut(&"heavy_linger_given_way")


func _restart(p: GPUParticles3D, at: Vector3) -> void :
	_note_reuse(p, p.lifetime, &"dust_cut" if _dust.has(p) else (&"skirt_cut" if _skirts.has(p)
		else (&"chunk_cut" if _chunks.has(p) else &"column_cut")))
	TunnelNet.relayer(p, _layer)
	p.global_position = at
	p.emitting = false
	p.restart()
	p.emitting = true












func _build_ground_layers() -> void :



	var tex: = puff_atlas(160, 9127, 1, 0.48, 0.26)
	for i in SKIRT_POOL:
		var p: = GPUParticles3D.new()
		p.amount = maxi(preset.xg_skirt_count, 4)
		p.lifetime = 6.0
		p.one_shot = true


		p.use_fixed_seed = true

		p.explosiveness = 0.9
		p.emitting = false
		p.local_coords = false
		p.draw_order = GPUParticles3D.DRAW_ORDER_VIEW_DEPTH
		p.visibility_aabb = AABB(Vector3(-48, -4, -48), Vector3(96, 24, 96))
		var pm: = ParticleProcessMaterial.new()



		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
		pm.emission_ring_axis = Vector3.UP
		pm.emission_ring_height = 0.2
		pm.emission_ring_radius = 2.0
		pm.emission_ring_inner_radius = 0.8
		pm.direction = Vector3(0, 1, 0)
		pm.spread = 8.0
		pm.initial_velocity_min = 0.0
		pm.initial_velocity_max = 0.3
		pm.radial_velocity_min = 2.0
		pm.radial_velocity_max = 5.0
		pm.gravity = Vector3(0.0, 0.1, 0.0)
		pm.damping_min = 1.8
		pm.damping_max = 3.2
		pm.angle_min = -180.0
		pm.angle_max = 180.0
		pm.angular_velocity_min = -8.0
		pm.angular_velocity_max = 8.0
		pm.anim_offset_min = 0.0
		pm.anim_offset_max = 1.0
		pm.lifetime_randomness = 0.25

		pm.scale_curve = ramp_curve(0.55, 1.45, 0.3, 0.72)
		var g: = Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.06, 0.45, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 0.0), Color(1, 1, 1, 1.0), 
			Color(1, 1, 1, 0.75), Color(1, 1, 1, 0.0)])
		var gt: = GradientTexture1D.new()
		gt.gradient = g
		pm.color_ramp = gt
		pm.color_initial_ramp = spread_ramp(0.86, 1.08)
		pm.turbulence_enabled = true
		pm.turbulence_noise_strength = 0.35
		pm.turbulence_noise_scale = 2.2
		pm.turbulence_influence_min = 0.05
		pm.turbulence_influence_max = 0.18
		p.process_material = pm
		p.draw_pass_1 = puff_quad()
		p.material_override = puff_material(tex, 1)
		add_child(p)
		_skirts.append(p)
	var gs: Shader = load(GSHADOW_SHADER)
	var gc: Shader = load(GCONTACT_SHADER)

	_gs_merge = null
	_gs_live = 0




	if not old_shadow_stack and not Quality.is_compat():
		_gs_merge = ShaderMaterial.new()
		_gs_merge.shader = load(GSHADOW_MERGE_SHADER)
		_gs_merge.render_priority = -8
		_gs_data = PackedVector4Array()
		_gs_data.resize(GS_SLOTS * GS_ROWS)
		_gs_sheets.clear()
		_gs_sheets.resize(GS_SLOTS)
		_gs_near = PackedInt32Array()
		_gs_near.resize(GSHADOW_POOL)
		_gs_near_view = Vector3.ZERO
		_gs_merge.set_shader_parameter("slot_data", _gs_data)
		_gs_merge.set_shader_parameter("live", 0)
		_gs_merge.set_shader_parameter("reach_y", GSHADOW_REACH)
	_gs_mats.clear()
	for i in GSHADOW_POOL:
		var box: = MeshInstance3D.new()
		var bm: = BoxMesh.new()
		bm.size = Vector3.ONE
		box.mesh = bm
		var m: = ShaderMaterial.new()
		m.shader = gs


		m.render_priority = -8


		var cm: = ShaderMaterial.new()
		cm.shader = gc
		cm.render_priority = -7
		m.next_pass = cm



		box.material_override = m
		_gs_mats.append(m)
		box.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		box.visible = false
		add_child(box)
		if _gs_merge != null:
			box.set_instance_shader_parameter("slot", i)
		_gshadows.append(box)
		_gs_pos0.append(Vector3.ZERO)
		_gs_rect0.append(Vector4.ZERO)
		_gs_pivot0.append(Vector2.ZERO)
		_gs_retire.append(-1.0)
		_gs_seq.append(0)
	for i in GLOW_POOL:
		var l: = OmniLight3D.new()
		l.shadow_enabled = false
		l.visible = false
		l.light_energy = 0.0
		add_child(l)
		_glows.append(l)
		_glow_age.append(-1.0)
		_glow_e0.append(0.0)




func _fire_skirt(deck: Vector3, big: float, life: float) -> void :
	if _skirts.is_empty():
		return
	var p: = _skirts[_skirt_i]
	_skirt_i = (_skirt_i + 1) % _skirts.size()
	var pm: = p.process_material as ParticleProcessMaterial
	var r: = big * preset.xg_skirt_radius
	pm.emission_ring_radius = r
	pm.emission_ring_inner_radius = r * 0.45
	pm.emission_ring_height = big * 0.015
	var v: = big * preset.xg_skirt_speed
	pm.radial_velocity_min = v * 0.45
	pm.radial_velocity_max = v
	var puff: = big * preset.xg_skirt_puff
	pm.scale_min = puff * 0.7
	pm.scale_max = puff * 1.3
	p.lifetime = maxf(life, 0.5)
	var mat: = p.material_override as StandardMaterial3D
	if mat != null:


		var c: = preset.ground_dust_color * 0.82
		mat.albedo_color = Color(c.r, c.g, c.b, preset.xg_skirt_alpha)
		mat.proximity_fade_distance = maxf(big * 0.04, 0.6)
	p.preprocess = 0.0
	if _smoke_rng != null:
		p.seed = _smoke_rng.randi()

	_restart(p, deck + Vector3.UP * (puff * 0.25))
	_sort_with_blast(p, deck)



func _fire_glow(deck: Vector3, big: float) -> void :
	if _glows.is_empty():
		return
	var i: = _glow_i
	_glow_i = (_glow_i + 1) % _glows.size()
	var l: = _glows[i]
	l.light_color = preset.xg_light_color
	l.omni_range = maxf(big * preset.xg_light_range, 2.0)
	l.global_position = deck + Vector3.UP * (big * 0.16)
	l.light_energy = 0.0
	l.visible = true
	_glow_age[i] = 0.0
	_glow_e0[i] = preset.xg_light_energy









func _fire_ground_shadow(slot: int, deck: Vector3, big: float, bag: SheetSet, k: int) -> void :
	if _gshadows.is_empty() or slot < 0 or slot >= _burst_gshadow.size():
		return
	var ow: float = bag.ortho[k]
	if ow <= 0.0:
		return



	var used: = {}
	for j in _burst_gshadow.size():
		if _burst_gshadow[j] >= 0 and j != slot:
			used[_burst_gshadow[j]] = true
	var g: = -1
	for tries in _gshadows.size():
		var c: = (_gshadow_i + tries) % _gshadows.size()
		if not used.has(c):
			g = c
			break
	if g < 0:


		var least: = INF
		for b in _gshadows.size():
			if _gs_retire[b] >= 0.0 and _gs_retire[b] < least:
				least = _gs_retire[b]
				g = b
		if g >= 0:
			_gs_retire[g] = -1.0
	if g < 0:
		_cut(&"gshadow_stolen")
		g = _gshadow_i



		for tries in _gshadows.size():
			var held: = false
			for j in _burst_gshadow.size():
				if _burst_gshadow[j] == g and _burst_smoke[j] != 0 and j != slot:
					held = true
					break
			if not held:
				break
			g = (g + 1) % _gshadows.size()
	_gshadow_i = (g + 1) % _gshadows.size()

	for j in _burst_gshadow.size():
		if _burst_gshadow[j] == g:
			_burst_gshadow[j] = -1
			_set_param(_burst_mats[j], "gs_on", 0.0)
	var f: = big / ow
	var r: Vector4 = bag.shadow_rect[k]
	var x0: = deck.x + r.x * f
	var z0: = deck.z + r.y * f
	var x1: = deck.x + r.z * f
	var z1: = deck.z + r.w * f








	var turn: = 0.0
	var stretch: = 1.0
	var axis: = Vector2.RIGHT
	var s0: Vector3 = bag.shadow_sun[k]
	var h0: = Vector2( - s0.x, - s0.z)
	var h1: = Vector2( - ground_sun.x, - ground_sun.z)
	if s0.y > 0.05 and ground_sun.y > 0.05 and h0.length() > 0.001 and h1.length() > 0.001:
		turn = h0.angle_to(h1)
		stretch = (h1.length() / ground_sun.y) / (h0.length() / s0.y)
		axis = h0.normalized()

	var pivot: = Vector2(deck.x, deck.z)
	var lo: = Vector2(INF, INF)
	var hi: = Vector2( - INF, - INF)
	for c: Vector2 in [Vector2(x0, z0), Vector2(x1, z0), Vector2(x0, z1), Vector2(x1, z1)]:
		var v: = c - pivot
		v += axis * (maxf(v.dot(axis), 0.0) * (stretch - 1.0))
		v = pivot + v.rotated(turn)
		lo = lo.min(v)
		hi = hi.max(v)
	var turn_cs: = Vector2(cos( - turn), sin( - turn))
	var box: = _gshadows[g]
	box.global_position = Vector3((lo.x + hi.x) * 0.5, deck.y, (lo.y + hi.y) * 0.5)
	box.scale = Vector3(maxf(hi.x - lo.x, 0.1), GSHADOW_REACH * 2.0, maxf(hi.y - lo.y, 0.1))




	var m: = _gs_mats[g]
	_set_param(m, "shadow_sheet", bag.shadow[k])
	_set_param(m, "grid", bag.grid[k])
	_set_param(m, "rect", Vector4(x0, z0, x1, z1))
	_set_param(m, "ground_y", deck.y)
	_set_param(m, "reach_y", GSHADOW_REACH)


	_set_param(m, "reach_fade", 2.2 if plate_style == "grass" else 0.0)
	var layers: bool = k < bag.ground_rgb.size() and bag.ground_rgb[k] != 0
	_set_param(m, "ground_layers", 1.0 if layers else 0.0)
	_set_param(m, "ao_strength", preset.xg_ground_ao)
	_set_param(m, "contact_opacity", clampf(preset.xg_contact_smoke
		* ExplosionPreset.xg_contact_factors(_plate_name(bag.tex[k])).z, 0.0, 1.0))
	var fc: Color = bag.foot[k] if k < bag.foot.size() else Color(-1.0, -1.0, -1.0)
	_set_param(m, "foot_color", fc if fc.r >= 0.0 else preset.ground_dust_color)
	_set_param(m, "prelit_level", preset.xg_prelit_level)
	var shade: = Color.WHITE.lerp(preset.ground_shadow_shade, preset.xg_shadow_opacity)
	_set_param(m, "shade", shade)
	_set_param(m, "fade", 1.0)
	_set_param(m, "cell_pos", 0.0)
	_set_param(m, "pivot", pivot)
	_set_param(m, "turn_cs", turn_cs)
	_set_param(m, "axis", axis)
	_set_param(m, "inv_stretch", 1.0 / stretch)


	if _gs_merge != null:
		var o: = g * GS_ROWS
		_gs_data[o + 1] = _gs_rect_row(Vector4(x0, z0, x1, z1))
		_gs_data[o + 2] = Vector4(pivot.x, pivot.y, turn_cs.x, turn_cs.y)
		_gs_data[o + 3] = Vector4(axis.x, axis.y, 1.0 / stretch - 1.0, deck.y)
		_gs_data[o + 4] = Vector4(0.0, 1.0, bag.grid[k].x, bag.grid[k].y)

		var sl: = shade.srgb_to_linear()
		_gs_data[o + 5] = Vector4(sl.r, sl.g, sl.b, preset.xg_ground_ao if layers else 0.0)
		_gs_merge.set_shader_parameter("reach_fade", 2.2 if plate_style == "grass" else 0.0)
		_gs_sheets[g] = bag.shadow[k]
		_gs_merge.set_shader_parameter("sheets", _gs_sheets)
	box.visible = true
	_burst_gshadow[slot] = g
	_gs_retire[g] = -1.0
	_gs_n += 1
	_gs_seq[g] = _gs_n
	_keep_gshadow_reserve()

	_gs_pos0[g] = box.global_position
	_gs_rect0[g] = Vector4(x0, z0, x1, z1)
	_gs_pivot0[g] = pivot

	_gs_push()


	var pm: = _burst_mats[slot]
	_set_param(pm, "gs_on", 1.0)
	_set_param(pm, "gs_sheet", bag.shadow[k])
	_set_param(pm, "gs_rect", Vector4(x0, z0, x1, z1))
	_set_param(pm, "gs_ground_y", deck.y)
	_set_param(pm, "gs_reach", GSHADOW_REACH)
	_set_param(pm, "gs_shade", shade)
	_set_param(pm, "gs_pivot", pivot)
	_set_param(pm, "gs_turn_cs", turn_cs)
	_set_param(pm, "gs_axis", axis)
	_set_param(pm, "gs_inv_stretch", 1.0 / stretch)
	_set_param(pm, "gs_layers", 1.0 if layers else 0.0)
	_set_param(pm, "gs_ao", preset.xg_ground_ao)




static func _plate_name(t: Texture2D) -> String:
	if t == null:
		return ""
	return t.resource_path.get_file().get_basename() if t.resource_path != ""\
	else t.resource_name







func lights_own_fire() -> bool:
	return _lit_own_fire



func _tick_glows(delta: float) -> void :
	for i in _glows.size():
		if _glow_age[i] < 0.0:
			continue
		_glow_age[i] += delta
		var x: = _glow_age[i] / maxf(preset.xg_light_time, 0.1)
		if x >= 1.0:
			_glow_age[i] = -1.0
			_glows[i].visible = false
			_glows[i].light_energy = 0.0
			continue
		var rise: = smoothstep(0.0, 0.03, x)
		_glows[i].light_energy = _glow_e0[i] * rise * (1.0 - x) * (1.0 - x)


func _stamp_crater(at: Vector3, size: = 1.0) -> void :
	var i: = _crater_i
	_crater_i = (_crater_i + 1) % _craters.size()
	var d: = _craters[i]
	TunnelNet.relayer(d, _layer)
	var s: = preset.crater_size * size * randf_range(
		1.0 - preset.crater_size_jitter, 1.0 + preset.crater_size_jitter)
	d.size = Vector3(s, preset.crater_depth, s)
	d.global_position = at

	d.rotation = Vector3(0.0, randf_range(0.0, TAU), 0.0)
	d.normal_fade = 0.0
	d.modulate = Color(1, 1, 1, preset.crater_opacity)
	d.visible = true
	_crater_age[i] = 0.0




func _process(delta: float) -> void :
	if not _glows.is_empty():
		_tick_glows(delta)
	_linger_clock += delta
	for li in range(_linger_queue.size() - 1, -1, -1):
		var lq: Array = _linger_queue[li]
		lq[0] -= delta
		if lq[0] > 0.0:
			continue
		_linger_queue.remove_at(li)
		_layer = int(lq[4])
		if lq.size() > 5 and bool(lq[5]):
			_fire_heavy_linger(lq)
			continue
		_fire_linger(_linger[_linger_i], lq[1], float(lq[2]), float(lq[3]))
		_linger_i = (_linger_i + 1) % _linger.size()
	for qi in range(_smoke_queue.size() - 1, -1, -1):
		var q: Array = _smoke_queue[qi]
		q[0] -= delta
		if q[0] > 0.0:
			continue
		_smoke_queue.remove_at(qi)
		var centre: Vector3 = q[1]
		var span: float = q[2]
		var prewarm: float = float(q[5]) if q.size() > 5 else 0.0
		var tint: Color = q[6] if q.size() > 6 else Color.BLACK
		_layer = int(q[7]) if q.size() > 7 else 1
		_fire_smoke(_smoke[_smoke_i], centre, span, prewarm, tint)


		_sort_on_ground(_smoke[_smoke_i], Vector3(centre.x, float(q[3]), centre.z))


		var carried: = Vector3.ZERO
		var gk: = 0.0
		var ga: = 0.0
		if wind_glide > 0.0:
			var pn: = _plate_near(centre)
			gk = _burst_glide_k[pn] if pn >= 0 else glide_k(centre)
			ga = _burst_age[pn] if pn >= 0 else GLIDE_ONSET + GLIDE_RAMP
			if gk > 0.0:
				carried = _wind_glide_rate() * (gk * _glide_e(ga))
				_smoke[_smoke_i].global_position += carried
				_glide_smoke(_smoke_i, gk, ga)
		_smoke_i = (_smoke_i + 1) % _smoke.size()
		if _smoke_shadow != null and preset.smoke_shadow and bool(q[4]):




			var floor_y: float = q[3]
			var deck: = Vector3(centre.x, floor_y, centre.z)






			var lean: = _shadow_bearing() * ((centre.y - floor_y) * _shadow_reach())





			if gk > 0.0:
				_smoke_shadow.glide = _wind_glide_rate() * gk
				_smoke_shadow.glide_from = ga
			_smoke_shadow.fire(deck + carried, span * preset.smoke_shadow_size, 
				Vector3.ZERO, lean, _shadow_spin(), _shadow_stretch(), _layer)



	var view_read: = false
	var view_on: = false
	var view_turned: = false
	var view_cb: = Basis.IDENTITY
	for i in _bursts.size():
		if _burst_age[i] < 0.0:
			continue
		var was: = _burst_age[i]

		var held: = _nuke_held.has(i)
		if not held:
			_burst_age[i] += delta
		var t: float = _burst_age[i] / maxf(_burst_dur[i], 0.01)


		var retiring: = _burst_retire[i] >= 0.0
		if retiring:
			_burst_retire[i] -= delta

		if t >= (0.999 if held else 1.0) or (retiring and _burst_retire[i] <= 0.0):
			_burst_age[i] = -1.0
			_burst_retire[i] = -1.0
			_burst_smoke[i] = 0
			_room_spots.erase(i)
			_smoke_open.erase(i)
			_nuke_held.erase(i)
			_cook_slide.erase(i)
			_bursts[i].visible = false
			_set_param(_burst_mats[i], "fade", 0.0)
			if _burst_gshadow[i] >= 0:
				_gshadows[_burst_gshadow[i]].visible = false
				_burst_gshadow[i] = -1
			continue












		if not held:
			_burst_pos[i] += _rate_at(was + delta * 0.5, _burst_punch[i], _burst_curve[i])\
			* delta / _burst_norm[i]



		if _burst_viewed[i] != 0:
			if not view_read:
				view_read = true
				var vcam: = _playing_camera()
				if vcam != null:
					view_on = true
					view_cb = vcam.global_transform.basis
					view_turned = not no_body_seat and view_is_turned(view_cb.x)



			if view_on and (view_cb.x != _burst_vx[i] or view_cb.z != _burst_vz[i]
					or (view_turned and _burst_body[i] >= 0)):
				_view_seat(i, view_cb)

		if _burst_smoke[i] == 4 and _room_spots.has(i):
			_room_seat(i)
		var p: = clampf(_burst_pos[i], 0.0, 1.0)
		_set_param(_burst_mats[i], "progress", p)


		var glide: = Vector3.ZERO
		if _burst_glide_k[i] > 0.0 and _burst_smoke[i] == 0:
			glide = _wind_glide_rate() * (_burst_glide_k[i] * _glide_e(_burst_age[i]))


		var cell: = -1.0
		if not _burst_cells[i].is_empty():
			cell = _cell_at(_burst_cells[i], p)
			_set_param(_burst_mats[i], "cell_pos", cell)














		var rise: = _burst_base[i]
		if not rise.is_empty() and _burst_follow[i] != 0.0:
			var f: = clampf(p, 0.0, 1.0) * (rise.size() - 1)
			var lo: = int(f)
			var hi: int = mini(lo + 1, rise.size() - 1)
			var up: float = lerpf(rise[lo], rise[hi], f - lo)
			_bursts[i].global_position = _burst_seat[i]\
			- Vector3.UP * (_burst_big[i] * up * _burst_follow[i]) + glide
		elif glide != Vector3.ZERO:
			_bursts[i].global_position = _burst_seat[i] + glide

		if _burst_smoke[i] == 2:
			_bursts[i].global_position = _nuke_flat(_burst_seat[i])

		elif _burst_smoke[i] == 3:
			_bursts[i].global_position = _cook_flat(i)














		var dis: = smoothstep(_burst_tail[i], 1.0, p)
		if retiring:
			dis = maxf(dis, 1.0 - _burst_retire[i] / BURST_RETIRE)
		if dis > 0.0:
			_set_param(_burst_mats[i], "dissolve", dis)



		var gfade: = (1.0 - dis) * float(_nuke_held.get(i, 1.0))
		if _burst_gshadow[i] >= 0 and _gs_retire[_burst_gshadow[i]] >= 0.0:
			var gr: = _burst_gshadow[i]
			_gs_retire[gr] -= delta
			if _gs_retire[gr] <= 0.0:
				_gs_retire[gr] = -1.0
				_gshadows[gr].visible = false
				_burst_gshadow[i] = -1
				_set_param(_burst_mats[i], "gs_on", 0.0)
			else:
				gfade *= _gs_retire[gr] / GSHADOW_RETIRE
		if _burst_gshadow[i] >= 0:
			var gm: = _gs_mats[_burst_gshadow[i]]
			if cell < 0.0:
				var mat: = _burst_mats[i]
				var g2: Vector2 = mat.get_shader_parameter("grid")
				cell = pow(p, 1.0 / maxf(float(mat.get_shader_parameter("ease")), 0.01))\
				* (g2.x * g2.y - 1.0)
			_set_param(gm, "cell_pos", cell)
			_set_param(gm, "fade", gfade)
			if _gs_merge != null:
				var co: = _burst_gshadow[i] * GS_ROWS + 4
				var cf: = _gs_data[co]
				_gs_data[co] = Vector4(cell, gfade, cf.z, cf.w)


			if glide != Vector3.ZERO:
				var g: = _burst_gshadow[i]
				var gv: = Vector2(glide.x, glide.z)
				var r0: Vector4 = _gs_rect0[g]
				var r: = Vector4(r0.x + gv.x, r0.y + gv.y, r0.z + gv.x, r0.w + gv.y)
				_gshadows[g].global_position = _gs_pos0[g] + Vector3(gv.x, 0.0, gv.y)
				_set_param(gm, "rect", r)
				_set_param(gm, "pivot", _gs_pivot0[g] + gv)
				_set_param(_burst_mats[i], "gs_rect", r)
				_set_param(_burst_mats[i], "gs_pivot", _gs_pivot0[g] + gv)
				if _gs_merge != null:
					var xo: = g * GS_ROWS
					var xf: = _gs_data[xo + 2]
					var pv: = _gs_pivot0[g] + gv
					_gs_data[xo + 1] = _gs_rect_row(r)
					_gs_data[xo + 2] = Vector4(pv.x, pv.y, xf.z, xf.w)

		if _burst_smoke[i] != 0 and _smoke_open.has(i):
			_grow_smoke(i, _burst_age[i])

	_gs_push()

	for pool in [_shock, _ring, _debris, _shadow, _smoke_shadow]:
		if pool != null:
			pool.tick(delta)

	if wind_glide > 0.0 and not _smoke_glide_t.is_empty():
		var rate: = _wind_glide_rate()
		for s in _smoke_glide_t.size():
			if _smoke_glide_t[s] < 0.0:
				continue
			_smoke_glide_t[s] += delta
			var a0: = _smoke_glide_a0[s]
			_smoke[s].global_position = _smoke_pos0[s] + rate * (_smoke_glide_k[s]
				* (_glide_e(a0 + _smoke_glide_t[s]) - _glide_e(a0)))
			if _smoke_glide_t[s] > preset.smoke_life * 2.0:
				_smoke_glide_t[s] = -1.0

	if _craters.is_empty():
		return
	var hold: = 2.0 if preset.crater_debug_fast else preset.crater_hold
	var fade: = 1.5 if preset.crater_debug_fast else preset.crater_fade
	for i in _craters.size():
		if _crater_age[i] < 0.0:
			continue
		_crater_age[i] += delta
		if _crater_age[i] < hold:
			continue
		var k: = 1.0 - (_crater_age[i] - hold) / maxf(fade, 0.01)
		if k <= 0.0:
			_crater_age[i] = -1.0
			_craters[i].visible = false
			continue
		_craters[i].modulate = Color(1, 1, 1, preset.crater_opacity * k)



func clear() -> void :
	_smoke_open.clear()
	_nuke_held.clear()
	_cook_slide.clear()
	for i in _bursts.size():
		_burst_age[i] = -1.0
		_burst_retire[i] = -1.0
		_burst_smoke[i] = 0
		_bursts[i].visible = false
	for i in _craters.size():
		_crater_age[i] = -1.0
		_craters[i].visible = false
	for g in _chunks:
		g.emitting = false
	_smoke_queue.clear()

	for c in _blast_smoke:
		c.douse()
	for p in _smoke:
		p.emitting = false
	for p in _dust:
		p.emitting = false
	for p in _skirts:
		p.emitting = false
	for i in _glows.size():
		_glow_age[i] = -1.0
		_glows[i].visible = false
	for g in _gshadows:
		g.visible = false
	for g in _gs_retire.size():
		_gs_retire[g] = -1.0
	for i in _burst_gshadow.size():
		_burst_gshadow[i] = -1
	_gs_push()
	for pool in [_shock, _ring, _debris, _shadow, _smoke_shadow]:
		if pool != null:
			pool.clear()
	if _impact_shock != null:
		_impact_shock.clear()
	if _cloud != null:
		_cloud.clear()
	if _wdome != null:
		_wdome.clear()
	if _flash != null:
		_flash.clear()
















func burning_column() -> GPUParticles3D:



	_ensure_burning_column_assets()
	var p: = _burning_spare
	_burning_spare = null
	if p != null:



		remove_child(p)
	else:
		p = _new_burning_column(false)
	p.emitting = true
	return p


func _new_burning_column(emit: bool) -> GPUParticles3D:
	var p: = GPUParticles3D.new()
	p.amount = 46
	p.lifetime = 9.0
	p.explosiveness = 0.0
	p.local_coords = false
	p.draw_order = GPUParticles3D.DRAW_ORDER_VIEW_DEPTH
	p.visibility_aabb = AABB(Vector3(-8, -2, -8), Vector3(16, 22, 16))




	p.sorting_use_aabb_center = false
	p.sorting_offset = - SMOKE_SORT_BACK

	p.process_material = _burning_process
	p.draw_pass_1 = _burning_quad
	p.material_override = _burning_material
	p.emitting = emit
	return p









func _ensure_burning_column_assets() -> void :
	if _burning_process != null:
		return
	_fire_tex = puff_atlas(128, 60117)

	var pm: = ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.75
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 16.0
	pm.initial_velocity_min = 1.1
	pm.initial_velocity_max = 2.6

	pm.gravity = Vector3(0.55, 0.85, -0.35)
	pm.damping_min = 0.35
	pm.damping_max = 0.9
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	pm.angular_velocity_min = -22.0
	pm.angular_velocity_max = 22.0
	pm.scale_min = 1.3
	pm.scale_max = 2.9
	pm.scale_curve = ramp_curve(1.0, 4.2)


	pm.color_ramp = _smoke_gradient(Color(0.14, 0.13, 0.125), 0.62)
	pm.color_initial_ramp = spread_ramp(0.45, 1.35)
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 0.42
	pm.turbulence_noise_scale = 1.8
	pm.turbulence_influence_min = 0.1
	pm.turbulence_influence_max = 0.3
	_burning_process = pm
	_burning_quad = puff_quad()
	_burning_material = puff_material(_fire_tex)







func _prewarm_burning_column() -> void :
	_ensure_burning_column_assets()
	if _burning_spare != null:
		return
	_burning_spare = _new_burning_column(false)
	add_child(_burning_spare)


var _fire_tex: Texture2D = null
var _burning_process: ParticleProcessMaterial = null
var _burning_quad: QuadMesh = null
var _burning_material: StandardMaterial3D = null
var _burning_spare: GPUParticles3D = null
















static func puff_quad(size: = Vector2.ONE) -> QuadMesh:
	var q: = QuadMesh.new()
	q.size = size
	return q






static func puff_material(tex: Texture2D, 
		frames: = PUFF_FRAMES) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_texture = tex
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true





	m.particles_anim_h_frames = frames
	m.particles_anim_v_frames = frames
	m.particles_anim_loop = false
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	m.disable_receive_shadows = true


	m.proximity_fade_enabled = true
	m.proximity_fade_distance = 1.4
	return m























static func puff_atlas(n: int, seed_v: int, frames: = PUFF_FRAMES, 
		lobes: = 0.62, bite: = 0.44) -> ImageTexture:
	var img: = Image.create(n * frames, n * frames, false, 
		Image.FORMAT_RGBA8)
	var f: = 0
	for ty in frames:
		for tx in frames:


			_draw_puff(img, tx * n, ty * n, n, seed_v + f * 7919, lobes, bite)
			f += 1
	return ImageTexture.create_from_image(img)




















static func _draw_puff(img: Image, ox: int, oy: int, n: int, seed_v: int, 
		lobes: = 0.62, bite: = 0.44) -> void :
	var lobe: = FastNoiseLite.new()
	lobe.seed = seed_v
	lobe.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH




	lobe.frequency = lobes



	lobe.fractal_octaves = 2 if lobes < 1.0 else 3

	var grain: = FastNoiseLite.new()
	grain.seed = seed_v + 4177
	grain.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH


	grain.frequency = 0.038 * (1.0 + (lobes - 0.62))
	grain.fractal_octaves = 4
	grain.fractal_gain = 0.55

	var c: = (n - 1) * 0.5
	for y in n:
		for x in n:
			var dx: = float(x) - c
			var dy: = float(y) - c
			var d: = Vector2(dx, dy).length() / c
			var a: = 0.0
			if d < 1.0:
				var ang: = atan2(dy, dx)
				var lo: float = lobe.get_noise_2d(cos(ang) * 2.0, 
					sin(ang) * 2.0) * 0.5 + 0.5



				var reach: = 0.5 + 0.44 * lo
				var edge: = clampf(1.0 - d / reach, 0.0, 1.0)
				edge = edge * edge * (3.0 - 2.0 * edge)
				var v: float = grain.get_noise_2d(float(x + ox), 
					float(y + oy)) * 0.5 + 0.5
				v = clampf((v - 0.5) * 1.8 + 0.5, 0.0, 1.0)



				var core: = 0.34 + 0.66 * edge








				a = clampf((edge * core * 1.72) - (1.0 - v) * bite, 0.0, 1.0)
			img.set_pixel(ox + x, oy + y, Color(1, 1, 1, a))







static func puff_normals(atlas: Image, frames: int, k: float) -> ImageTexture:
	var src: = atlas.duplicate() as Image
	src.convert(Image.FORMAT_RGBA8)
	var w: = src.get_width() / 2
	var h: = src.get_height() / 2
	src.resize(w, h, Image.INTERPOLATE_BILINEAR)
	var bl: = src.duplicate() as Image

	bl.resize(frames * 32, frames * 32, Image.INTERPOLATE_BILINEAR)
	bl.resize(w, h, Image.INTERPOLATE_CUBIC)
	var ba: = bl.get_data()
	var hf: = PackedFloat32Array()
	hf.resize(w * h)
	for i in w * h:
		hf[i] = ba[i * 4 + 3] / 255.0

	var kk: = k * 0.5 * float(w / frames) / 192.0
	var out: = PackedByteArray()
	out.resize(w * h * 4)
	for y in h:
		var yu: = maxi(y - 1, 0) * w
		var yd: = mini(y + 1, h - 1) * w
		for x in w:
			var dx: = (hf[y * w + mini(x + 1, w - 1)] - hf[y * w + maxi(x - 1, 0)]) * kk
			var dy: = (hf[yd + x] - hf[yu + x]) * kk
			var n: = Vector3( - dx, dy, 1.0).normalized()
			var i: = (y * w + x) * 4
			out[i] = int((n.x * 0.5 + 0.5) * 255.0)
			out[i + 1] = int((n.y * 0.5 + 0.5) * 255.0)
			out[i + 2] = int((n.z * 0.5 + 0.5) * 255.0)
			out[i + 3] = 255
	return ImageTexture.create_from_image(
		Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, out))



static func spread_ramp(lo: float, hi: float) -> GradientTexture1D:
	var g: = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 1.0])
	g.colors = PackedColorArray([Color(lo, lo, lo, 1.0), Color(hi, hi, hi, 1.0)])
	var t: = GradientTexture1D.new()
	t.gradient = g
	t.width = 64
	return t




static func ramp_curve(from: float, to: float, knee: = 0.35, 
		at_knee: = 0.68) -> CurveTexture:
	var c: = Curve.new()
	c.min_value = 0.0
	c.max_value = maxf(from, to)





	c.add_point(Vector2(0.0, from))
	c.add_point(Vector2(clampf(knee, 0.02, 0.9), 
		from + (to - from) * clampf(at_knee, 0.0, 1.0)))
	c.add_point(Vector2(1.0, to))
	var t: = CurveTexture.new()
	t.curve = c
	return t












func _smoke_gradient(col: Color, opacity: float, lift: = 1.45, 
		peak: = 0.34) -> GradientTexture1D:
	var g: = Gradient.new()











	var pk: = clampf(peak, 0.02, 0.45)





	var rest: = 1.0 - pk
	var stops: = PackedFloat32Array([0.22, 0.46, 0.72])
	var alphas: = PackedFloat32Array([0.72, 0.42, 0.17])
	var offs: = PackedFloat32Array([0.0, pk * 0.45, pk])
	var cols: = PackedColorArray([
		Color(col.r * 0.72, col.g * 0.72, col.b * 0.72, 0.0), 
		Color(col.r * 0.85, col.g * 0.85, col.b * 0.85, opacity * 0.7), 
		Color(col.r, col.g, col.b, opacity), 
	])
	for i in stops.size():
		var f: = stops[i]


		var k: = 1.0 + (lift - 1.0) * f
		offs.append(pk + rest * f)
		cols.append(Color(minf(col.r * k, 1.0), minf(col.g * (k - 0.02 * f), 1.0), 
			minf(col.b * (k - 0.04 * f), 1.0), opacity * alphas[i]))
	offs.append(1.0)
	cols.append(Color(minf(col.r * lift, 1.0), minf(col.g * (lift - 0.01), 1.0), 
		minf(col.b * (lift - 0.03), 1.0), 0.0))
	g.offsets = offs
	g.colors = cols
	var t: = GradientTexture1D.new()
	t.gradient = g
	t.width = 128
	return t
