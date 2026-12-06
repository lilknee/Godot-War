class_name CollapseDustFX
extends Node3D




































































const DIR: = "res://Assets/Explosions/collapse/"
const CANDIDATES: = 8


const FAMILIES: Array[StringName] = [&"building", &"roof", &"breach", &"hit_in", &"hit_out"]
const PREFIX: = {&"building": "bc", &"roof": "rc", &"breach": "wb", &"hit_in": "hi", &"hit_out": "ho"}


const POOL: = {&"building": 6, &"roof": 8, &"breach": 12, &"hit_in": 6, &"hit_out": 6}

const SHADOW: = {&"building": 0.75, &"roof": 0.6, &"breach": 0.55, &"hit_in": 0.45, &"hit_out": 0.45}

const HOUSE_HITS: Array[StringName] = [&"hit_in", &"hit_out"]



const SNOW_FINES: Array[String] = ["RC3"]


const BREACH_NEAR: = 3.0
const BREACH_GAP: = 1.2




const HOUSE_HIT_SHADOW: = preload("res://scripts/fx/house_hit_shadow.gd")


static var on: = not UserArgs.args.has("--nodustplates")
static var _log: = UserArgs.args.has("--log")

var style: = ""


var atlas_style: = ""

var regrade: = 0.0


var map_sun: = Vector3.ZERO
var enabled: = false

var pinned: = {&"building": 0, &"roof": 0, &"breach": 0, &"hit_in": 0, &"hit_out": 0}

var last: = {&"building": 0, &"roof": 0, &"breach": 0, &"hit_in": 0, &"hit_out": 0}
var played: = 0


var _players: = {}


var _tex: = {}

var _bad: = {}

var _all_warm: = false

var _have: = {}
var _recent: Array[Vector4] = []

var pair_shadow = null


func _init() -> void :
	name = "CollapseDust"
	if HOUSE_HIT_SHADOW.on:
		pair_shadow = HOUSE_HIT_SHADOW.new()
		add_child(pair_shadow)
	for a: String in UserArgs.args:
		for spec: Array in [["--collapsedust=", &"building"], ["--roofdust=", &"roof"], 
				["--breachdust=", &"breach"], ["--househit=", &"hit_in"], ["--househit=", &"hit_out"]]:
			if a.begins_with(spec[0]):
				pinned[spec[1]] = clampi(int(a.substr(String(spec[0]).length())), 0, CANDIDATES)


static func atlas_path(family: StringName, s: String, n: int) -> String:
	return DIR + "%s_%s_%d.json" % [PREFIX[family], s, n]




func set_style(s: String) -> bool:
	style = s
	atlas_style = s
	regrade = 0.0
	for k: String in _players:
		(_players[k] as Node).queue_free()
	_players.clear()
	if pair_shadow != null:
		pair_shadow.reset()
	_have.clear()
	_recent.clear()
	_tex.clear()
	_bad.clear()
	_all_warm = false
	enabled = false
	if not on:
		return false

	var from: = ExplosionFX.lender(s)
	if from != "" and not _has_any(s) and _has_any(from):
		atlas_style = from
		regrade = ExplosionFX.regrade_amount
	for f: StringName in FAMILIES:
		var got: Array[int] = []
		for n in range(1, CANDIDATES + 1):
			if FileAccess.file_exists(atlas_path(f, atlas_style, n)):
				got.append(n)




		if HOUSE_HITS.has(f) and FxSheets.tank_small and ExplosionFX.small_plates_on and got.size() > ExplosionFX.SMALL_PLATES:
			got.resize(ExplosionFX.SMALL_PLATES)

		if HOUSE_HITS.has(f) and not HouseHitDust.on:
			got.clear()
		for n: int in got:
			for p in _textures(f, atlas_style, n):
				if ResourceLoader.exists(p) and not _tex.has(p):
					ResourceLoader.load_threaded_request(p)
					_tex[p] = null
		_have[f] = got
		enabled = enabled or not got.is_empty()
	return enabled



static func _has_any(s: String) -> bool:
	for f: StringName in FAMILIES:
		for n in range(1, CANDIDATES + 1):
			if FileAccess.file_exists(atlas_path(f, s, n)):
				return true
	return false





static func _textures(family: StringName, s: String, n: int) -> PackedStringArray:
	var base: = atlas_path(family, s, n).get_basename()

	var out: = PackedStringArray([FxSheets.path(base + ".png"), FxSheets.path(base + "_depth.png"), 
		FxSheets.path(base + "_shadow.png")])
	if HOUSE_HITS.has(family):
		out.append(FxSheets.path(base + "_flow.png"))
	return out




func _loaded(family: StringName, n: int) -> bool:
	var key: = "%s_%d" % [PREFIX[family], n]
	if _bad.has(key):
		return false
	for p in _textures(family, atlas_style, n):
		if not _tex.has(p) or _tex[p] != null:
			continue
		var st: = ResourceLoader.load_threaded_get_status(p)
		if st == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return false
		if st != ResourceLoader.THREAD_LOAD_LOADED:
			_bad[key] = true
			push_warning("CollapseDustFX: %s did not load" % p)
			return false
		_tex[p] = ResourceLoader.load_threaded_get(p)
	return true




func warm_one() -> bool:
	if not enabled or _all_warm:
		return false
	var waiting: = false
	for f: StringName in FAMILIES:
		for n: int in _have.get(f, []):
			var key: = "%s_%d" % [PREFIX[f], n]
			if _players.has(key) or _bad.has(key):
				continue
			if not _loaded(f, n):
				waiting = true
				continue
			return _player(f, n, true) != null
	_all_warm = not waiting
	return false



func warm_count() -> int:
	return _players.size()


func ready_for(family: StringName) -> bool:
	return enabled and not (_have.get(family, []) as Array).is_empty()




func pick(family: StringName, at: Vector3) -> int:
	var have: Array = _have.get(family, [])
	if have.is_empty():
		return 0
	var p: int = pinned.get(family, 0)
	if p > 0 and have.has(p):
		return p
	var h: = hash(Vector3i(roundi(at.x * 2.0), roundi(at.z * 2.0), FAMILIES.find(family)))
	return have[posmod(h, have.size())]




func _player(family: StringName, n: int, make: = false) -> MuzzleBlastFX:
	var key: = "%s_%d" % [PREFIX[family], n]
	if _players.has(key):
		return _players[key]


	if not make or not _loaded(family, n):
		return null
	var fx: = MuzzleBlastFX.new()
	fx.name = "Dust_" + key
	fx.kind = StringName("dust_" + key)
	fx.pool = POOL[family]
	fx.shadow_opacity = SHADOW[family]

	fx.drifts = family == &"breach" or family == &"hit_in" or family == &"hit_out"
	fx.atlas_override = atlas_path(family, atlas_style, n)

	if pair_shadow != null and HOUSE_HITS.has(family) and not HOUSE_HIT_SHADOW.ab:
		fx.shadows = false
	add_child(fx)
	fx.setup()
	if not fx.set_style(atlas_style):
		fx.queue_free()
		_bad[key] = true
		return null

	if regrade > 0.0 or atlas_style != style:
		fx.set_regrade(&"strike" if SNOW_FINES.has(fx.shot()) else &"dust", regrade)
		fx.sun_turn = ExplosionFX.sun_turn(ExplosionFX.style_sun(atlas_style), map_sun)
	_players[key] = fx

	if pair_shadow != null and HOUSE_HITS.has(family):
		var sp: = FxSheets.path(atlas_path(family, atlas_style, n).get_basename() + "_shadow.png")
		var sheet = _tex.get(sp)
		if not (sheet is Texture2D) and ResourceLoader.exists(sp):
			sheet = load(sp)
		pair_shadow.part(n, family, atlas_path(family, atlas_style, n), sheet as Texture2D)
	return fx










func play(family: StringName, at: Vector3, scale: = 1.0, face: = Vector3.RIGHT, 
		take: = 0) -> bool:
	if not ready_for(family):
		return false
	if family == &"breach":
		var now: = Time.get_ticks_msec() * 0.001
		for r: Vector4 in _recent:
			if now - r.w < BREACH_GAP and Vector3(r.x, r.y, r.z).distance_to(at) < BREACH_NEAR:
				return true
		_recent.append(Vector4(at.x, at.y, at.z, now))
		if _recent.size() > 16:
			_recent.pop_front()
	var n: = pick(family, at)
	if take > 0 and int(pinned.get(family, 0)) == 0\
	and (_have.get(family, []) as Array).has(take):
		n = take
	var fx: = _player(family, n) if n > 0 else null
	if fx == null or not fx.fire(at, face, scale):
		return false
	last[family] = n
	played += 1
	if _log:
		print("[collapsedust] %s %s%d at (%.0f, %.1f, %.0f) x%.2f" % [family, PREFIX[family].to_upper(), 
			n, at.x, at.y, at.z, scale])
	return true


func clear() -> void :
	for k: String in _players:
		(_players[k] as MuzzleBlastFX).clear()
	if pair_shadow != null:
		pair_shadow.clear()
	_recent.clear()




func release() -> void :
	set_style("")


func live_count() -> int:
	var c: = 0
	for k: String in _players:
		c += (_players[k] as MuzzleBlastFX).live_count()
	return c


func summary() -> String:
	if not enabled:
		return "collapse dust off (%s)" % (style if style != "" else "no style")
	var lent: = " (the %s's, graded x%.2f)" % [atlas_style, regrade] if atlas_style != style else ""
	var parts: PackedStringArray = []
	for f: StringName in FAMILIES:
		var p: int = pinned.get(f, 0)
		parts.append("%s %d%s" % [f, (_have.get(f, []) as Array).size(), 
			(" (pinned %d)" % p) if p > 0 else ""])
	return "collapse dust %s%s: %s, loading on a worker thread" % [style, lent, ", ".join(parts)]
