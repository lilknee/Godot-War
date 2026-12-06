class_name ShellAirburst
extends RefCounted





















































const TAKES: = [
	{"id": "x68", "name": "Long Threads", "h": 14.1, "w": 66.0}, 
	{"id": "x63", "name": "Hanging Threads", "h": 12.0, "w": 61.8}, 
	{"id": "x67", "name": "Threads over the Trench", "h": 12.1, "w": 63.0}, 
	{"id": "x64", "name": "Over the Trench", "h": 10.8, "w": 63.0}, 
	{"id": "x69", "name": "Low over the Trench", "h": 7.6, "w": 53.9}, 
]

const BASE: = "res://Assets/Explosions/baked/exp_xg_air_%s_1.png"

const RENDER_HEIGHT: = 14.1
const RENDER_WIDTH: = 66.0




const SCALE: = 0.75


const HEIGHT: = RENDER_HEIGHT * SCALE

const TAIL: = 0.92


const FLASH: = Color(1.0, 0.8, 0.52)
const FLASH_ENERGY: = 15.0



static var EDGE_NOISE: float = _arg_pair("--airedge=", 0).x if _arg_pair("--airedge=", 0) != Vector2.INF else 0.7
static var EDGE_TEAR: float = _arg_pair("--airedge=", 0).y if _arg_pair("--airedge=", 0) != Vector2.INF else 0.6


static func _arg_pair(prefix: String, _k: int) -> Vector2:
	for a: String in UserArgs.args:
		if a.begins_with(prefix):
			var v: = a.substr(prefix.length()).split(",")
			if v.size() == 2:
				return Vector2(float(v[0]), float(v[1]))
	return Vector2.INF









const PITS: = 14
const PIT_R: = Vector2(0.9, 1.25)
const PIT_DEV: = Vector2(0.12, 0.32)
static var pits_on: bool = not UserArgs.args.has("--noairpits")

static var pitted: = 0
static var last_pits: = PackedVector3Array()








const SHOT_SIZE: = 0.8
const SHOT_HARM: = 0.3
static var shot_on: bool = not UserArgs.args.has("--oldflakburst")
static var shot_down_n: = 0










static var at_kill_on: bool = not UserArgs.args.has("--oldshotpuff")
const LOW_K: = 0.5
static var FOOT_FADE: float = _arg_f("--shotfoot=", 0.62)
const RISE_SPREAD: = 3.0
const RISE_THIN: = 0.15


static func _arg_f(prefix: String, dflt: float) -> float:
	for a: String in UserArgs.args:
		if a.begins_with(prefix):
			return float(a.substr(prefix.length()))
	return dflt



const SOUND_DB: = 0.0

static var off: bool = UserArgs.args.has("--noairburst")
static var plates_on: bool = not UserArgs.args.has("--noairplate")
static var steel_on: bool = not UserArgs.args.has("--noairsteel")



static var _asked: PackedStringArray = PackedStringArray()
static var _held: Dictionary = {}
static var _style: = "?"
static var _bad: = false

static var _sets: Array = []

static var _deal: = 0


static var plated: = 0
static var balled: = 0
static var last: Array = []
static var heard: = 0




static func next_take() -> int:

	for _k in TAKES.size():
		var t: = posmod(_deal, TAKES.size())
		_deal += 1
		if _path(t) != "":
			return t
	var t0: = posmod(_deal, TAKES.size())
	_deal += 1
	return t0



static func height(take: int) -> float:
	return float(TAKES[clampi(take, 0, TAKES.size() - 1)].h) * SCALE



static func oval(take: int) -> float:
	return float(TAKES[clampi(take, 0, TAKES.size() - 1)].w) / RENDER_WIDTH



static func height_range() -> Vector2:
	var lo: = INF
	var hi: = 0.0
	for t: Dictionary in TAKES:
		lo = minf(lo, float(t.h) * SCALE)
		hi = maxf(hi, float(t.h) * SCALE)
	return Vector2(lo, hi)




static func warm(g: Node) -> void :
	if off or not plates_on or g == null:
		return
	var style: = String(ExplosionFX.plate_style)
	if style != _style:
		_style = style
		_asked = PackedStringArray()
		_held.clear()
		_sets.clear()
		_bad = false
	if not _asked.is_empty() or _bad:
		return
	if _sets.size() != TAKES.size():
		_sets.resize(TAKES.size())
	for take in TAKES.size():
		var path: = _path(take)
		if path == "":
			continue
		var meta: = _meta(path)
		var dir: = path.get_base_dir() + "/"
		var want: = PackedStringArray([path])
		for key: String in ["data_sheet", "ground_sheet", "depth_sheet", "soft_sheet"]:
			if meta.has(key):
				want.append(dir + String(meta[key]))
		if meta.has("flow_sheet") and ExplosionFX._frame_starved(meta):
			want.append(dir + String(meta["flow_sheet"]))
		for p: String in want:
			if not ResourceLoader.exists(p):
				continue
			var real: = FxSheets.path(p)
			_asked.append(real)
			if ResourceLoader.load_threaded_request(real) != OK:

				_held[real] = null
	if _asked.is_empty():
		_bad = true



static func _path(take: int) -> String:
	var style: = String(ExplosionFX.plate_style)
	if style == "":
		return ""
	var base: = BASE % String(TAKES[clampi(take, 0, TAKES.size() - 1)].id)
	var own: = ExplosionFX.style_path(base, style, true)
	return own if own != base and ResourceLoader.exists(own) else ""


static func _meta(path: String) -> Dictionary:
	var j: = path.get_basename() + ".json"
	if not FileAccess.file_exists(j):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(j))
	return parsed if parsed is Dictionary else {}



static func ready() -> bool:
	if _asked.is_empty() or _bad:
		return false
	for p: String in _asked:
		if _held.has(p):
			continue
		var st: = ResourceLoader.load_threaded_get_status(p)
		if st == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return false
		if st != ResourceLoader.THREAD_LOAD_LOADED:
			_held[p] = null
			continue
		_held[p] = ResourceLoader.load_threaded_get(p)
	return true



static func _bag(fx: ExplosionFX, take: int) -> ExplosionFX.SheetSet:
	if take < 0 or take >= _sets.size():
		return null
	if _sets[take] != null:
		return _sets[take]
	if not ready():
		return null
	var path: = _path(take)
	if path == "":
		return null
	var s: ExplosionFX.SheetSet = fx._load_set(PackedStringArray([path]), false, &"blast")
	if s == null or s.is_empty():
		return null
	s.layered = true
	fx._compress_set(s)
	_sets[take] = s
	return s



static func release() -> void :
	_asked = PackedStringArray()
	_held.clear()
	_sets.clear()
	_style = "?"
	_bad = false








static func burst(g: Node, at: Vector3, ground: Vector3, spray: int, going: Vector3, sound: = true, take: = 0, 
		size: = 1.0, foot: = Vector3.INF) -> void :
	if g == null or not is_instance_valid(g):
		return
	var game: = g as Game
	if game == null:
		return

	game.flash_light(at, FLASH, FLASH_ENERGY)



	var aloft: = foot != Vector3.INF and foot.y > ground.y + 0.05
	var slot: = -1
	var fx: = game._explosions
	if fx != null and plates_on:
		slot = plate(fx, foot if aloft else ground, take, size, aloft)
	if slot >= 0:
		plated += 1
	else:
		balled += 1



	var rise: = 1.0
	if aloft:
		rise = maxf((at.y - ground.y) / maxf(height(take) * size, 0.01), 1.0)
	var spread: = minf(rise, RISE_SPREAD)
	var thin: = clampf(1.0 / (rise * rise), RISE_THIN, 1.0)

	if steel_on and game.shrapnel != null:
		game.shrapnel.burst(at, ground.y, Vector3.UP, 1.0, Shrapnel.AIR_SHELL, false, false, spray, {}, 
			Vector2(going.x, going.z), oval(take) * size * spread, thin)

	if sound and not Net.puppet():
		game.on_sound(null, at, Game.Sfx.SHELL_AIR, true, SOUND_DB)
		heard += 1

	if pits_on:
		_pits(game, ground, spray, going, oval(take) * size * spread, thin)
	last.append([at, ground, slot, spray, take, foot if aloft else ground])
	if last.size() > 16:
		last.pop_front()






static func _pits(game: Game, ground: Vector3, spray: int, going: Vector3, k: = 1.0, thin: = 1.0) -> void :
	if game.get("_no_craters") == true or game.arena == null or game.arena.craters == null:
		return
	if game._explosion_preset != null and not game._explosion_preset.scar_enabled:
		return
	if ground.y > 0.5 or ground.y < -0.4:
		return
	var rng: = RandomNumberGenerator.new()
	rng.seed = spray * 31 + 7
	var lean: = Vector2(going.x, going.z)
	lean = lean.normalized() if lean.length_squared() > 1.0 else Vector2.from_angle(rng.randf() * TAU)
	var n: = roundi(float(PITS + rng.randi_range(-3, 3)) * thin)
	last_pits.clear()
	for i in n:
		var o: = Shrapnel._air_spray(rng, rng.randf() * TAU, lean, k)
		var p: = Vector3(ground.x + o.x, 0.0, ground.z + o.y)
		var r: = rng.randf_range(PIT_R.x, PIT_R.y)
		var dev: = rng.randf_range(PIT_DEV.x, PIT_DEV.y)
		if game.trench != null and game.trench.contains_point(p):
			continue
		var ar = game.arena
		if ar.has_method("building_at") and ar.building_at(p, 0.5) != null:
			continue
		ar.craters.queue_stamp(p, r, dev)
		last_pits.append(p)
		pitted += 1







static func shot_down(g: Node, at: Vector3, going: Vector3, take: int, host: bool, harm_from: Node = null, 
		armour: = 0.0) -> void :
	var game: = g as Game
	if game == null or not is_instance_valid(game) or not game.is_inside_tree():
		return
	var q: = PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.5, at + Vector3.DOWN * 600.0, Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	var hit: = game.get_world_3d().direct_space_state.intersect_ray(q)
	var gy: float = (hit.position as Vector3).y if not hit.is_empty() else 0.0
	var ground: = Vector3(at.x, gy, at.z)
	var spray: = (hash(at.snapped(Vector3(0.01, 0.01, 0.01))) * 31 + take) & 2147483647
	var puff_h: = height(take) * SHOT_SIZE
	var puff: = ground + Vector3.UP * puff_h
	var size: = SHOT_SIZE
	var foot: = Vector3.INF
	if at_kill_on:
		var rise: = maxf(at.y - gy, 0.0)
		if rise > puff_h:

			puff = at
			foot = at - Vector3.UP * puff_h
		else:

			size = SHOT_SIZE * clampf(rise / maxf(puff_h, 0.01), LOW_K, 1.0)
			puff = ground + Vector3.UP * height(take) * size
	burst(game, puff, ground, spray, going, host, take, size, foot)
	shot_down_n += 1
	if host and not Net.puppet():
		AirburstHarm.apply(game, puff, ground, harm_from, armour * SHOT_HARM, SHOT_HARM)





static func plate(fx: ExplosionFX, ground: Vector3, take: = 0, size: = 1.0, aloft: = false) -> int:
	var s: = _bag(fx, take)
	if s == null or fx._bursts.is_empty():
		return -1
	var i: int = fx._claim_burst()
	if i < 0:
		return -1
	var big: float = s.ortho[0] * SCALE * size
	var dur: float = s.dur[0]
	fx._layer = 1
	fx._bind(i, s, 0, ground, ground.y, ExplosionFX.Kind.HEAVY_ARTILLERY, big, ExplosionFX.Role.SOLO, dur, TAIL, 0.0, 
		Vector2.ZERO, 0.0, 0.0)

	fx._burst_punch[i] = 1.0
	fx._burst_norm[i] = maxf(fx._integrate(dur, 1.0, ExplosionFX.SPEED_STEPS, fx._burst_curve[i]), 0.0001)
	var m: ShaderMaterial = fx._burst_mats[i]
	var p: = fx.preset
	var soft: Texture2D = s.soft[0] if not s.soft.is_empty() else null
	ExplosionFX._set_param(m, "pm_srgb", p.xg_pm_srgb)
	ExplosionFX._set_param(m, "opacity", p.xg_opacity)
	ExplosionFX._set_param(m, "border_feather", p.xg_border_feather)
	ExplosionFX._set_param(m, "soft_sheet", soft)
	ExplosionFX._set_param(m, "has_soft", soft != null)
	ExplosionFX._set_param(m, "soft_feather", p.xg_feather if soft != null else 0.0)
	ExplosionFX._set_param(m, "soft_body", p.xg_feather_body)
	ExplosionFX._set_param(m, "sheet_aa", p.xg_sheet_aa)
	ExplosionFX._set_param(m, "sheet_sharpen", p.xg_sharpen if soft != null else 0.0)
	if aloft:




		for kv: Array in [["ground_feather", height(take) * size * FOOT_FADE], ["contact_h", 0.0], ["ground_tint_mix", 0.0]]:
			ExplosionFX._set_param(m, String(kv[0]), kv[1])
	else:





		for kv: Array in [["room_on", 1.0], ["room_lay", 1.0], ["room_c", ground], ["room_half", Vector2(10000.0, 10000.0)], 
				["room_u", Vector2(1.0, 0.0)], ["room_y", Vector2(ground.y, 10000.0)], ["room_gaps", 0], ["room_clip", 0.0], 
				["room_debug", 0.0], ["contact_h", 0.0], ["ground_tint_mix", 0.0]]:
			ExplosionFX._set_param(m, String(kv[0]), kv[1])



	ExplosionFX._set_param(m, "edge_noise", EDGE_NOISE)
	ExplosionFX._set_param(m, "edge_scale", p.heavy_edge_scale)
	ExplosionFX._set_param(m, "edge_tear", EDGE_TEAR)


	if p.shadow_enabled and p.xg_ground_shadow and not aloft:
		fx._fire_ground_shadow(i, ground, big, s, 0)
	return i



static func summary() -> String:
	var built: = 0
	for x in _sets:
		if x != null:
			built += 1
	return "airburst: %d plated, %d with no plate, %d heard, %d dealt, %d rockets shot down as one; %d of %d takes built, sheets %s" % [
		plated, balled, heard, _deal, shot_down_n, built, TAKES.size(), "asked" if not _asked.is_empty() else "not asked"]
