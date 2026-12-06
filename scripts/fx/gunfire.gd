class_name Gunfire
extends RefCounted

















































const BANK: = "res://Assets/Audio/gunfire/bank.json"
const DIR: = "res://Assets/Audio/gunfire/"






enum Fam{R556, AK, R308, MG, HMG, CANNON, PISTOL, R338, SUPP, ECHO, THUMP, PKM, DSHK}


const GUNNER_LOOK: = preload("res://scripts/fx/gunner_look.gd")




const HEAVY_GUN: = preload("res://scripts/fx/heavy_gun_look.gd")




const RIFLE_BASS: = preload("res://scripts/fx/rifle_bass.gd")




const CRACK_AIR: = preload("res://scripts/fx/crack_air.gd")





const CQB_GUNFIRE: = preload("res://scripts/fx/cqb_gunfire.gd")
var cqb = null





const CLOSE_GUNS: = preload("res://scripts/fx/close_gunfire.gd")



const CRACK_BACK: = preload("res://scripts/fx/crack_back.gd")




const CRACK_PLACE: = preload("res://scripts/fx/crack_place.gd")





const BORROW: = {
	Fam.R556: {"556": 0.0, "ak": 0.55, "308": 1.1}, 
	Fam.AK: {"ak": 0.0, "556": 0.55, "308": 1.1}, 
	Fam.R308: {"308": 0.0, "338": 0.35, "ak": 1.0}, 
	Fam.MG: {"mg": 0.0, "308": 0.45, "338": 0.8}, 
	Fam.PKM: {"mg": 0.0, "308": 0.45, "338": 0.8}, 
	Fam.HMG: {"50": 0.0, "338": 0.35, "308": 0.7}, 
	Fam.DSHK: {"50": 0.0, "338": 0.6, "308": 1.2}, 
	Fam.CANNON: {"50": 0.0, "338": 0.4}, 
	Fam.PISTOL: {"pistol": 0.0, "556": 1.4}, 




	Fam.R338: {"338": 0.0, "50": 0.45, "308": 0.9}, 
	Fam.SUPP: {"supp": 0.0, "556": 2.5}, 
	Fam.ECHO: {"echo": 0.0}, 
	Fam.THUMP: {"thump": 0.0, "echo": 1.0}, 
}





const CRACK_BORROW: = {"ak": 0.0, "308": 0.15}
const CRACK_W_DIST: = 0.3
const CRACK_SHARE: = 8


const RATE: = {Fam.HMG: 0.93, Fam.CANNON: 0.76}


const PLACES: = ["open", "field", "forest", "village", "hills"]
const OPEN: = 0
const FIELD: = 1
const FOREST: = 2
const VILLAGE: = 3
const HILLS: = 4


const PLACE_COST: = [
	[0.0, 0.25, 0.6, 0.5, 0.5], 
	[0.25, 0.0, 0.4, 0.35, 0.35], 
	[0.6, 0.4, 0.0, 0.45, 0.45], 
	[0.5, 0.35, 0.45, 0.0, 0.55], 
	[0.5, 0.35, 0.45, 0.55, 0.0], 
]

enum Kind{SHOT, CRACK, WHIZ, CRACK_MID, CRACK_FAR, BOOM, LAND_MID, LAND_FAR}
const KIND_NAMES: = ["shot", "crack", "whiz", "crackmid", "crackfar", "boom", "landmid", "landfar"]







const CRACK_MID_ZOOM: = 50.0
const CRACK_FAR_ZOOM: = 100.0







const CRACK_PITCH: = {Fam.R556: 1.0, Fam.AK: 0.0, Fam.R308: -1.5, Fam.MG: -2.0, 
	Fam.HMG: -6.0, Fam.R338: -3.5, Fam.SUPP: 1.0, Fam.PKM: -2.0, Fam.DSHK: -7.0}
const CRACK_PITCH_MISS: = -2.5
const CRACK_PITCH_LOW: = -4.5
const CRACK_PITCH_HIGH: = 1.5


const SHOT_PITCH: = 1.0





























const LAND_MID_FROM: = 30.0
const LAND_FAR_FROM: = 55.0
const LAND_STEPS: = {Kind.LAND_MID: [-3, -6], Kind.LAND_FAR: [-6, -9]}
const LAND_PAN: = 0.75
const CRACK_B_REF: = 16.5







const LAND_EVEN_DB: = 3.0
const CRACK_PITCH_DOUBLING: = -3.0

const CONE: = 0.0026









const FAR_SEL_FROM: = 70.0
const FAR_SEL_K: = 1.0
const FAR_SEL_POW: = 1.0








const SHOT_LOUD_REF: = -36.0
const FAR_TRIM_MAX: = 15.0








const BOOM_BANK: = "res://Assets/Audio/booms/bank.json"
const BOOM_DIR: = "res://Assets/Audio/booms/"





const DRONE_BANK: = "res://Assets/Audio/drone_strike/bank.json"
const DRONE_DIR: = "res://Assets/Audio/drone_strike/"









const SNIPER_BANK: = "res://Assets/Audio/sniper/bank.json"
const SNIPER_DIR: = "res://Assets/Audio/sniper/"
const SNIPER_DB: = 6.0
const SNIPER_LAW: = 3.2
const SNIPER_RANGE: = 2.0
const SNIPER_CRACK_DB: = 3.0
const ECHO_AFTER: = Vector2(0.22, 0.42)
const ECHO_DB: = -5.0
const ECHO_LAW: = 2.0
const SUPP_DB: = -10.0
const SUPP_LAW: = 7.0
const SUPP_RANGE: = 260.0




const THUMP_DB: = 3.0
const THUMP_LAW: = 2.0
enum Boom{SMALL, MEDIUM, HEAVY, HUGE, DRONE}
const BOOM_NAMES: = ["small", "medium", "heavy", "huge", "drone"]



const BOOM_BORROW: = {
	Boom.SMALL: {"small": 0.0, "medium": 0.6}, 
	Boom.MEDIUM: {"medium": 0.0, "small": 0.6, "heavy": 0.6}, 
	Boom.HEAVY: {"heavy": 0.0, "medium": 0.6, "huge": 0.5}, 
	Boom.HUGE: {"huge": 0.0, "heavy": 0.4}, 
	Boom.DRONE: {"drone": 0.0, "small": 10.0}, 
}




const BOOM_SHARE: = 12


















const BOOM_DB: = [0.5, 3.5, 5.5, 7.5, 0.5]
const BOOM_LOUD: = -14.4
const BOOM_TRIM_MAX: = 6.0





const DRONE_TRIM_MAX: = 12.0



const BOOM_LAW: = 2.0
const BOOM_REF: = 30.0





const BOOM_HEAVY_FROM: = 3.0
const BOOM_SMALL_UNDER: = -5.0
const DIRECT_DB: = -4.0


const TUBE_DB: = -7.0
const TUBE_SIZE: = 0.55



const BOOM_SIZE_POW: = -0.2
const BOOM_PITCH: = 1.0



const BOOM_LIVE: = 10
const BOOM_FADE: = 0.8

const BOOM_RANGE: = 2500.0





const W_DIST: = 1.2



const SHARE: = 5
const SHARE_FALL: = 3.0


const BIN0: = 6.0
const BIN_STEP: = 1.22
const BINS: = 28



const SEL_REF: = 25.0
const SEL_POW: = 0.72




const SHOT_DB: = -6.0








const CRACK_DB: = 3.0
const CRACK_MISS_DB: = 6.0
const CRACK_ZOOM_DB: = 1.5

const SOUND: = 343.0
const BULLET: = 760.0



const DELAY_MAX: = 1.5







const RING: = 6
const RING_FAR: = 3
const RING_FADE: = 0.8



const MID_FROM: = 110.0
const FAR_FROM: = 230.0
const MID_RATE: = 35.0
const FAR_RATE: = 16.0


const STARTS_PER_FRAME: = 3

const MAX_RANGE: = 900.0






const CRACK_R: = 18.0
const CRACK_ZOOM: = 0.3
const CRACK_MIN: = 15.0
const CRACK_GAP: = 0.045



const CRACK_REPLACE: = 45.0


const WHEEL_HZ: = 60.0
enum Ev{SHOT, CRACK, BOOM}


const ENV_CELL: = 32.0
const ENV_WAIT_MS: = 3000

var enabled: = true
var cracks: = true


var delay_scale: = 1.0
var log_stats: = false


var pitch_spread: = true

var booms: = true


var boom_test: = false

var boom_test_drone: = false


var drone_set: = true
var _boom_test_at: = 0.0
var _booms: Array = []
var _loud: = {}
var _has_booms: = false
var _has_m60: = false



var crack_test: = false
var _crack_test_at: = 0.0


var land_cracks: = true
var far_shots: = true
var far_delay: = true


var land_even: = true



var far_db: = 0.0

var audio: Audio



var blast = null
const _BLAST: = preload("res://scripts/fx/blast_sound.gd")

var _loaded: = false
var _groups: Array = []
var _loading: Array = []
var _cand: = {}
var _wheel: = {}
var _wheel_at: = -1
var _ring: = {}
var _crack_fams: = {}
var _fam_of: = {}
var _hz: = 16.5
var _starts: = 0
var _skip_at: = Vector3.INF
var _skip_frame: = -1
var _last_crack: = -99.0
var _mid_budget: = MID_RATE
var _far_budget: = FAR_RATE
var _last_tick: = -1.0
var _ring_swept: = 0.0

var _env_arena: = 0
var _env_half: = 0.0
var _env_n: = 0
var _env: = PackedByteArray()
var _env_next: = 0
var _env_default: = OPEN
var _env_from_ms: = 0

var _stat: = {"shot": 0, "crack": 0, "whiz": 0, "thin": 0, "ring": 0, "boom": 0, "drone": 0, 
	"land": 0}
var _fam_n: = PackedInt32Array([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0])
var _place_n: = PackedInt32Array([0, 0, 0, 0, 0])
var _land_n: = PackedInt32Array([0, 0, 0, 0, 0])
var _stat_at: = 0.0


func _init(owner: Audio) -> void :
	audio = owner
	if not FileAccess.file_exists(BANK):
		push_warning("Gunfire: no bank at %s -- run tools/bake_gunfire.py. " % BANK
			+ "Gunshots stay on the old sounds.")
		enabled = false
		return
	var index: = {}
	if not _read_bank(BANK, DIR, index):
		enabled = false
		return


	if CLOSE_GUNS.wanted():
		_read_bank(CLOSE_GUNS.BANK, CLOSE_GUNS.DIR, {})

	if CRACK_PLACE.wanted():
		_read_bank(CRACK_PLACE.BANK, CRACK_PLACE.DIR, {})




	var real: bool = not _BLAST.old and FileAccess.file_exists(_BLAST.BANK)
	if not real and not (FileAccess.file_exists(BOOM_BANK) and _read_bank(BOOM_BANK, BOOM_DIR, index)):
		booms = false
	elif FileAccess.file_exists(DRONE_BANK) and ( not real or _BLAST.old_mix):



		_read_bank(DRONE_BANK, DRONE_DIR, index)
	if real:
		blast = _BLAST.new(self)

	if FileAccess.file_exists(SNIPER_BANK):
		_read_bank(SNIPER_BANK, SNIPER_DIR, index)

	if HEAVY_GUN.sound_on and FileAccess.file_exists(HEAVY_GUN.M60_BANK):
		_read_bank(HEAVY_GUN.M60_BANK, HEAVY_GUN.M60_DIR, index)

	if CQB_GUNFIRE.on:
		cqb = CQB_GUNFIRE.new(self)



	for item in _loading:
		ResourceLoader.load_threaded_request(item[0], "AudioStream")




func _read_bank(path: String, dir: String, index: Dictionary) -> bool:
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(data) != TYPE_DICTIONARY:
		return false
	for e: Dictionary in data.get("samples", []):
		var kind: = KIND_NAMES.find(String(e.get("kind", "")))
		var place: = PLACES.find(String(e.get("place", "")))
		if kind < 0 or place < 0:
			continue
		var pitch: = int(e.get("pitch", 0))
		var key: = "%s|%d|%d|%d|%d" % [e["fam"], int(e["dist"]), place, kind, pitch]
		var g: Dictionary = index.get(key, {})
		if g.is_empty():
			g = {"fam": String(e["fam"]), "dist": float(e["dist"]), "place": place, 
				"kind": kind, "pitch": pitch, "streams": [], "order": PackedInt32Array(), 
				"next": 0}
			index[key] = g
			_groups.append(g)
		_loading.append([dir + String(e["file"]), g, (g["streams"] as Array).size(), 
			e.get("loud")])
		(g["streams"] as Array).append(null)
	return true




func live() -> bool:
	return enabled and _loaded


func summary() -> String:
	if not enabled:
		return "gunfire OFF"
	var n: = 0
	for g: Dictionary in _groups:
		n += (g["streams"] as Array).size()
	return "gunfire %d groups / %d samples%s%s" % [_groups.size(), n, 
		"" if _loaded else " (loading)", "; " + blast.summary() if blast != null else ""]







func fam_for(s: Soldier) -> int:
	if s == null or s.cls == null:
		return Fam.AK
	var c: = s.cls
	if s.downed and s.pistol_out:
		return Fam.PISTOL

	if s.on_gun != null and is_instance_valid(s.on_gun):
		var gun_cls = s.on_gun.get(&"_cls")
		if gun_cls is SoldierClass:
			c = gun_cls


	if c.heavy_gun and HEAVY_GUN.sound_on:
		return Fam.DSHK


	if c.foot_gunner and not GUNNER_LOOK.old_sound:
		return Fam.PKM
	if c.kind == SoldierClass.Kind.LMG:
		return Fam.MG

	if c.muzzle_scale >= 2.5:
		return Fam.HMG
	if c.sound_stem == "shot_lmg":
		return Fam.MG
	if c.kind == SoldierClass.Kind.SNIPER:
		return Fam.R338
	if c.kind == SoldierClass.Kind.SPOTTER:
		return Fam.SUPP
	if c.kind == SoldierClass.Kind.MARKSMAN:
		return Fam.R308
	return Fam.R556 if Game.faction_of(s.team) == Faction.Kind.BLUE else Fam.AK




func fam_of_round(shooter: Soldier, cls: SoldierClass) -> int:
	if shooter != null and is_instance_valid(shooter):
		return fam_for(shooter)
	if cls == null:
		return Fam.AK
	if cls.heavy_gun and HEAVY_GUN.sound_on:
		return Fam.DSHK
	if cls.muzzle_scale >= 2.5:
		return Fam.HMG
	if cls.sound_stem == "shot_lmg":
		return Fam.MG
	if cls.kind == SoldierClass.Kind.SNIPER:
		return Fam.R338
	if cls.kind == SoldierClass.Kind.SPOTTER:
		return Fam.SUPP
	if cls.kind == SoldierClass.Kind.MARKSMAN:
		return Fam.R308
	return Fam.AK





func shot(from: Soldier, at: Vector3, kind: int, db: float) -> bool:
	if not enabled or not _loaded:
		return false
	var fam: = Fam.AK
	var key: = 0
	match kind:
		Game.Sfx.CANNON:
			fam = Fam.CANNON
		Game.Sfx.HULL_HMG:
			fam = Fam.HMG
		Game.Sfx.HULL_MG:
			fam = Fam.MG
		_:
			if from != null:
				key = from.get_instance_id()
				if from.downed and from.pistol_out:
					fam = Fam.PISTOL
				else:

					var f = _fam_of.get(key)
					if f == null:
						f = fam_for(from)
						_fam_of[key] = f
					fam = f
	if key == 0:


		key = hash(Vector3i(floori(at.x * 0.25), kind, floori(at.z * 0.25)))
	return report(key, fam, at, db)




func report(key: int, fam: int, at: Vector3, db: float) -> bool:
	if not enabled or not _loaded:
		return false



	var dx: = at.x - audio.listener_at.x
	var dz: = at.z - audio.listener_at.z
	var h2: = dx * dx + dz * dz
	var d2: = h2 + _hz * _hz
	var sniper: = fam == Fam.R338
	var reach: = MAX_RANGE * SNIPER_RANGE if sniper\
	else (SUPP_RANGE if fam == Fam.SUPP else MAX_RANGE)
	if d2 > reach * reach:
		return true
	var h: = sqrt(h2)

	if _skip_frame == Engine.get_physics_frames() and at.distance_squared_to(_skip_at) < 0.6:
		return true
	var d: = sqrt(d2)
	if sniper:
		pass
	elif d > FAR_FROM:
		if _far_budget < 1.0:
			_stat["thin"] += 1
			return true
		_far_budget -= 1.0
	elif d > MID_FROM:
		if _mid_budget < 1.0:
			_stat["thin"] += 1
			return true
		_mid_budget -= 1.0
	var heard: = audio._t + minf(delay_scale * (d if far_delay else h) / SOUND, DELAY_MAX)
	_at(heard, [Ev.SHOT, fam, at, db, key])

	if sniper:
		_at(heard + randf_range(ECHO_AFTER.x, ECHO_AFTER.y), [Ev.SHOT, Fam.ECHO, at, db, key + 1])
	if log_stats:
		_stat["shot"] += 1
		_fam_n[fam] += 1
	return true






func impact(at: Vector3) -> void :
	if not enabled or not _loaded:
		return
	var dx: = at.x - audio.listener_at.x
	var dz: = at.z - audio.listener_at.z
	var h: = sqrt(dx * dx + dz * dz)
	var d: = sqrt(h * h + _hz * _hz)
	if d > MAX_RANGE * SNIPER_RANGE:
		return
	var heard: = audio._t + minf(delay_scale * (d if far_delay else h) / SOUND, DELAY_MAX)
	_at(heard, [Ev.SHOT, Fam.THUMP, at, 0.0, hash(Vector3i(floori(at.x), 77, floori(at.z)))])
	if log_stats:
		_fam_n[Fam.THUMP] += 1









func round_path(from: Vector3, to: Vector3, fam: int) -> bool:
	if not cracks or not enabled or not _loaded:
		return false
	var lx: = audio.listener_at.x
	var lz: = audio.listener_at.z
	var dx: = to.x - from.x
	var dz: = to.z - from.z
	var len2: = dx * dx + dz * dz
	if len2 < 1.0:
		return false
	var rx: = lx - from.x
	var rz: = lz - from.z
	var u: = clampf((rx * dx + rz * dz) / len2, 0.0, 1.0)
	var px: = from.x + dx * u - lx
	var pz: = from.z + dz * u - lz
	var miss2: = px * px + pz * pz
	var zoom: = audio.zoom
	var reach: = CRACK_R + CRACK_ZOOM * zoom
	if miss2 > reach * reach:
		return false
	var hs2: = rx * rx + rz * rz
	if hs2 < CRACK_MIN * CRACK_MIN:
		return false
	var travel: = sqrt(len2) * u
	if travel < 10.0:
		return false
	var now: float = audio._t
	if now - _last_crack < CRACK_GAP or not _crack_fams.has(fam):
		return false
	_last_crack = now
	var miss: = sqrt(miss2)
	var at: = Vector3(lx + px, from.y + (to.y - from.y) * u, lz + pz)


	var cone: = CONE * sqrt(miss2 + _hz * _hz) if far_delay else 0.0


	if land_cracks:
		cone *= CRACK_BACK.factor(zoom if audio.zoom_audio else CRACK_BACK.OPEN_ZOOM)
	_at(now + minf(delay_scale * (travel / BULLET + cone), DELAY_MAX), 
		[Ev.CRACK, Kind.CRACK, fam, travel, at, miss])
	if log_stats:
		_stat["crack"] += 1
	if hs2 >= CRACK_REPLACE * CRACK_REPLACE:
		_skip_at = from
		_skip_frame = Engine.get_physics_frames()
	return true





func tick() -> void :
	if not enabled:
		return
	if blast != null:
		blast.tick()
	if not _loaded:
		_poll_loads()
		return
	if cqb != null:
		cqb.tick()
	var now: float = audio._t
	if _last_tick > 0.0:
		var dt: = clampf(now - _last_tick, 0.0, 0.25)
		_mid_budget = minf(_mid_budget + MID_RATE * dt, MID_RATE * 0.5)
		_far_budget = minf(_far_budget + FAR_RATE * dt, FAR_RATE * 0.5)
	_last_tick = now
	_hz = audio.gun_distance(0.0)

	CRACK_AIR.tick(CRACK_BACK.air_zoom(audio.zoom if audio.zoom_audio else CRACK_AIR.FROM_ZOOM))
	_starts = 0
	var cur: = int(floor(now * WHEEL_HZ))
	if _wheel_at < 0:
		_wheel_at = cur - 1
	if not _wheel.is_empty():
		if cur - _wheel_at > 240:

			for slot in _wheel.keys():
				if int(slot) <= cur:
					_run(int(slot))
		else:
			for slot in range(_wheel_at + 1, cur + 1):
				if _wheel.has(slot):
					_run(slot)
	_wheel_at = cur
	if crack_test and now >= _crack_test_at:
		_crack_test_at = now + randf_range(0.35, 0.9)
		var a: = randf() * TAU
		var dir: = Vector3(cos(a), 0.0, sin(a))
		var side: = Vector3( - dir.z, 0.0, dir.x) * randf_range(-12.0, 12.0)
		var from: = audio.listener_at + dir * randf_range(120.0, 350.0) + Vector3.UP * 1.4
		var to: = audio.listener_at - dir * 80.0 + side + Vector3.UP * 1.2
		var r: = randf()
		var fam: = Fam.AK if r < 0.4 else (Fam.R556 if r < 0.6 else (Fam.R308 if r < 0.75
			else (Fam.MG if r < 0.85 else Fam.HMG)))
		_skip_frame = -1
		if round_path(from, to, fam):



			if _skip_frame < 0:
				report(-7, fam, from, 0.0)
		else:
			report(-7, fam, from, 0.0)
	if boom_test and now >= _boom_test_at:
		_boom_test_at = now + randf_range(1.6, 3.2)
		var ba: = randf() * TAU
		var br: float = [22.0, 60.0, 140.0, 300.0, 650.0][randi() % 5] * randf_range(0.8, 1.25)
		boom(audio.listener_at + Vector3(cos(ba) * br, 0.0, sin(ba) * br), 
			Boom.DRONE if boom_test_drone else randi() % BOOM_NAMES.size(), 0.0, 1.0)

	if now - _ring_swept > 2.0:
		_ring_swept = now
		var gone: Array = []
		for key in _ring:
			var live_any: = false
			for v in _ring[key]:
				if audio.gun_alive(v[0], v[1]):
					live_any = true
					break
			if not live_any:
				gone.append(key)
		for key in gone:
			_ring.erase(key)
	_env_step()
	if log_stats and now - _stat_at >= 5.0:
		_stat_at = now
		print(("[gunfire] joiner" if Net.puppet() else "[gunfire]") + " 5s shot=%d crack=%d land=%d whiz=%d boom=%d drone=%d thinned=%d ring-faded=%d slots=%d shooters=%d voices=%d fam[556=%d ak=%d 308=%d mg=%d pkm=%d hmg=%d cannon=%d pistol=%d] place[open=%d field=%d forest=%d village=%d hills=%d] land[open=%d field=%d forest=%d village=%d] zoom=%.0f"
			%[_stat["shot"], _stat["crack"], _stat["land"], _stat["whiz"], _stat["boom"], _stat["drone"], _stat["thin"], 
				_stat["ring"], 
				_wheel.size(), _ring.size(), audio.gun_voices_busy(), 
				_fam_n[0], _fam_n[1], _fam_n[2], _fam_n[3], _fam_n[Fam.PKM], _fam_n[4], _fam_n[5], _fam_n[6], 
				_place_n[0], _place_n[1], _place_n[2], _place_n[3], _place_n[4], 
				_land_n[0], _land_n[1], _land_n[2], _land_n[3], audio.zoom])

		print(("[riflebass] joiner " if Net.puppet() else "[riflebass] ") + RIFLE_BASS.summary())
		RIFLE_BASS.started = 0

		print(("[heavygun] joiner " if Net.puppet() else "[heavygun] ") + HEAVY_GUN.summary())
		HEAVY_GUN.started = 0

		print(("[crackair] joiner " if Net.puppet() else "[crackair] ")
			+ CRACK_AIR.summary(CRACK_BACK.air_zoom(audio.zoom if audio.zoom_audio else CRACK_AIR.FROM_ZOOM)))
		CRACK_AIR.started = 0

		if cqb != null:
			print(("[cqbgun] joiner " if Net.puppet() else "[cqbgun] ") + cqb.summary())

		print(("[closeguns] joiner " if Net.puppet() else "[closeguns] ") + CLOSE_GUNS.summary())
		CLOSE_GUNS.started = 0
		CLOSE_GUNS.lifted = 0
		print(("[crackback] joiner " if Net.puppet() else "[crackback] ")
			+ CRACK_BACK.summary(audio.zoom if audio.zoom_audio else CRACK_BACK.OPEN_ZOOM))
		CRACK_BACK.started = 0
		print(("[crackplace] joiner " if Net.puppet() else "[crackplace] ") + CRACK_PLACE.summary())
		CRACK_PLACE.started = 0
		for k in _stat:
			_stat[k] = 0
		_fam_n.fill(0)
		_place_n.fill(0)
		_land_n.fill(0)



func _at(t: float, ev: Array) -> void :
	var slot: = maxi(int(ceil(t * WHEEL_HZ)), _wheel_at + 1)
	(_wheel.get_or_add(slot, []) as Array).append(ev)





func _run(slot: int) -> void :
	var list: Array = _wheel[slot]
	_wheel.erase(slot)
	for ev: Array in list:
		if int(ev[0]) == Ev.SHOT:
			_start_shot(ev)
		elif int(ev[0]) == Ev.BOOM:
			_start_boom(ev)
		elif land_cracks:
			_start_land(ev)
		else:
			var fam: = int(ev[2])
			var kind: = crack_kind(audio.zoom, randf())
			var reach: = CRACK_R + CRACK_ZOOM * audio.zoom
			var want: = crack_pitch(fam, float(ev[5]) / reach, randf()) if pitch_spread\
			else randf_range(-0.5, 0.5)


			var step: = 0
			if kind == Kind.CRACK:
				step = clampi(roundi(want / 3.0) * 3, -12, 0)
			var rest: = clampf(want - step, -3.0, 3.0)
			var pick: = _pick(kind, fam, -1, float(ev[3]), step)
			if pick.is_empty():
				kind = Kind.CRACK
				pick = _pick(kind, fam, -1, float(ev[3]), 0)
				rest = clampf(want, -3.0, 3.0)
			if pick.is_empty():
				continue
			audio.play_gun(pick[0], ev[4], 
				crack_level(float(ev[5]), audio.zoom) + randf_range(-1.0, 1.0)
					+ (SNIPER_CRACK_DB if fam == Fam.R338 else 0.0), 
				pow(2.0, rest / 12.0), 8, 1.0 if kind == Kind.CRACK else 0.75)


func _start_shot(ev: Array) -> void :
	var fam: = int(ev[1])
	var at: Vector3 = ev[2]
	var d: = audio.gun_distance(Vector2(at.x - audio.listener_at.x, 
		at.z - audio.listener_at.z).length())
	var near: = d < MID_FROM


	var recon: = fam == Fam.R338 or fam == Fam.ECHO or fam == Fam.THUMP
	if not near and not recon:


		if _starts >= STARTS_PER_FRAME or not audio.gun_free():
			_stat["thin"] += 1
			return
		_starts += 1



	var room_cut: = 0.0
	if cqb != null and near:
		var rw: Array = cqb.weight(Fam.R338 if fam == Fam.ECHO else fam, at)
		var w: float = rw[0]
		if w > 0.0 and (fam == Fam.ECHO or cqb.start(fam, at, int(ev[4]), w, int(rw[1]), int(rw[2]))):
			if w >= CQB_GUNFIRE.ALONE:
				cqb.stats["field_cut"] += 1
				return
			room_cut = CQB_GUNFIRE.field_db(w)
	var place: = _place_at(at)
	var pick: = _pick(Kind.SHOT, fam, place, shot_sel(Vector2(at.x - audio.listener_at.x, 
		at.z - audio.listener_at.z).length()))
	var trim: = 0.0
	if far_shots and not pick.is_empty() and fam != Fam.ECHO and fam != Fam.THUMP:
		var w: = far_weight()
		if w > 0.0:
			trim = w * (clampf(SHOT_LOUD_REF - float(_loud.get(pick[0], SHOT_LOUD_REF)), 
				- FAR_TRIM_MAX, FAR_TRIM_MAX) + far_db)
	if pick.is_empty():
		return

	trim += CLOSE_GUNS.lift_of(pick[0])
	var rate: float = RATE.get(fam, 1.0) * (pow(2.0, randf_range( - SHOT_PITCH, SHOT_PITCH) / 12.0)
		if pitch_spread else randf_range(0.965, 1.035))
	var s: AudioStream = pick[0]


	var wav: = s as AudioStreamWAV
	var pan: = 0.7 if wav != null and wav.stereo else 1.25
	var key = ev[4]
	var ring: Array = _ring.get(key, [])

	var live: Array = []
	for v in ring:
		if audio.gun_alive(v[0], v[1]):
			live.append(v)
	while live.size() >= (RING if near else RING_FAR):
		var old: Array = live.pop_front()
		audio.fade_gun(old[0], old[1], RING_FADE)
		_stat["ring"] += 1


	var pri: = 7 if near else (6 if d < FAR_FROM else 5)
	var extra: = 0.0
	var law: = Audio.GUN_LAW
	var bus: = &""
	match fam:
		Fam.R556, Fam.AK, Fam.R308:

			bus = RIFLE_BASS.bus_for(at)
		Fam.PKM:

			extra = GUNNER_LOOK.DB
			rate *= GUNNER_LOOK.RATE
			bus = GUNNER_LOOK.bus_for(at)
		Fam.DSHK:


			extra = HEAVY_GUN.report_db()
			rate *= HEAVY_GUN.report_rate()
			bus = HEAVY_GUN.bus_for(at)
		Fam.R338:
			extra = SNIPER_DB
			law = SNIPER_LAW
			pri = 8
		Fam.ECHO:
			extra = ECHO_DB
			law = ECHO_LAW
			pri = 6
			pan = 0.55
		Fam.SUPP:
			extra = SUPP_DB
			law = SUPP_LAW
		Fam.THUMP:
			extra = THUMP_DB
			law = THUMP_LAW
			pri = 6
			pan = 0.6
	var v: = audio.play_gun(s, at, SHOT_DB + trim + extra + room_cut + float(ev[3]) + randf_range(-1.2, 1.2), 
		rate, pri, pan, 0.0, law, Audio.GUN_REF, 0.0, bus)
	if not v.is_empty():
		live.append(v)
	_ring[key] = live
	if log_stats:
		_place_n[place] += 1
		CLOSE_GUNS.note(s)




func booms_live() -> bool:
	return enabled and booms and ((_loaded and _has_booms) or (blast != null and blast.live()))








func radio_shot(from, kind: int, at: Vector3, d: float, k: int) -> AudioStream:
	if not enabled or not _loaded:
		return null
	var fam: = Fam.AK
	match kind:
		Game.Sfx.CANNON:
			fam = Fam.CANNON
		Game.Sfx.HULL_HMG:
			fam = Fam.HMG
		Game.Sfx.HULL_MG:
			fam = Fam.MG
		_:
			if from != null and is_instance_valid(from) and from is Soldier:
				var f = _fam_of.get(from.get_instance_id())
				fam = int(f) if f != null else fam_for(from)
	return _radio_pick(Kind.SHOT, fam, _place_at(at), shot_sel(d), k)




func radio_fam(fam: int, d: float, k: int) -> AudioStream:
	if not enabled or not _loaded:
		return null
	return _radio_pick(Kind.SHOT, fam, -1, shot_sel(d), k)


func radio_boom(kind: int, cls: int, d: float, k: int) -> AudioStream:
	if blast != null and blast.live() and cls != Boom.DRONE:
		return blast.radio_pick(kind, cls, d, k)
	if not booms_live():
		return null
	if cls < 0:
		cls = Boom.HEAVY if kind == Game.Sfx.BOMB else Boom.MEDIUM
	return _radio_pick(Kind.BOOM, cls, -1, _sel(d), k)


func _radio_pick(kind: int, fam: int, place: int, d: float, k: int) -> AudioStream:
	var b: = clampi(int(log(maxf(d, BIN0) / BIN0) / log(BIN_STEP)), 0, BINS - 1)
	var key: = (((kind * 16 + fam) * 8 + place + 1) * 64 + b) * 16
	var c: Array = _cand.get(key, [])
	if c.is_empty():
		c = _candidates(kind, fam, place, BIN0 * pow(BIN_STEP, b + 0.5))
		_cand[key] = c
	var groups: Array = c[0]
	if groups.is_empty():
		return null
	var streams: Array = (groups[k % groups.size()] as Dictionary)["streams"]
	return streams[(k / 7) % streams.size()] if not streams.is_empty() else null










func boom_class(kind: int, shock: = false, drone: = false, size: = 1.0, air: = false) -> int:
	if drone and drone_set:




		if blast != null and blast.live() and not _BLAST.old_mix:
			return _BLAST.Cls.DRONE
		return Boom.DRONE
	if blast != null and blast.live():
		return blast.cls_for(kind, shock, size, air)
	match kind:
		ExplosionFX.Kind.GRENADE:
			return Boom.SMALL
		ExplosionFX.Kind.ROCKET:
			return Boom.HEAVY if shock else Boom.MEDIUM
		ExplosionFX.Kind.SHELL:
			return Boom.MEDIUM
		ExplosionFX.Kind.VEHICLE, ExplosionFX.Kind.BOMB_SMALL:
			return Boom.HEAVY
		ExplosionFX.Kind.HEAVY_ARTILLERY, ExplosionFX.Kind.BOMB, ExplosionFX.Kind.AIR_BOMB:
			return Boom.HUGE
	return Boom.MEDIUM






func boom_sound(kind: int, at: Vector3, db: float, cls: int, size: float) -> bool:




	if blast != null and cls != Boom.DRONE:
		return blast.sound(kind, at, db, cls, size) if blast.live() else false


	kind = Game.SFX_AS.get(kind, kind)
	if kind != Game.Sfx.BLAST and kind != Game.Sfx.BOMB and kind != Game.Sfx.MORTAR:
		return false
	if not booms_live():
		return false
	if kind == Game.Sfx.MORTAR:
		return boom(at, Boom.SMALL, db + TUBE_DB, TUBE_SIZE)
	if cls < 0:
		if kind == Game.Sfx.BOMB:
			cls = Boom.HUGE
		elif db >= BOOM_HEAVY_FROM:
			return boom(at, Boom.HEAVY, DIRECT_DB, size)
		elif db <= BOOM_SMALL_UNDER:
			cls = Boom.SMALL
		else:
			cls = Boom.MEDIUM


	return boom(at, cls, minf(db, 0.0), size)





func boom(at: Vector3, cls: int, db: float, size: = 1.0) -> bool:
	if blast != null and cls != Boom.DRONE:
		return blast.sound(Game.Sfx.BLAST, at, db, cls, size) if blast.live() else false
	if not booms_live():
		return false
	var h: = Vector2(at.x - audio.listener_at.x, at.z - audio.listener_at.z).length()
	if h > BOOM_RANGE:
		return true
	if far_delay:
		h = sqrt(h * h + _hz * _hz)
	_at(audio._t + minf(delay_scale * h / SOUND, DELAY_MAX), 
		[Ev.BOOM, clampi(cls, 0, BOOM_NAMES.size() - 1), at, db, size])
	return true





func _start_boom(ev: Array) -> void :
	var cls: = int(ev[1])
	var at: Vector3 = ev[2]
	var d: = audio.gun_distance(Vector2(at.x - audio.listener_at.x, 
		at.z - audio.listener_at.z).length())
	var pick: = _pick(Kind.BOOM, cls, -1, _sel(d))
	if pick.is_empty():
		return
	var s: AudioStream = pick[0]
	var wav: = s as AudioStreamWAV

	var rate: = (1.0 if cls == Boom.DRONE else pow(clampf(float(ev[4]), 0.3, 2.0), BOOM_SIZE_POW))\
	* pow(2.0, randf_range( - BOOM_PITCH, BOOM_PITCH) / 12.0)
	var live: Array = []
	for v in _booms:
		if audio.gun_alive(v[0], v[1]):
			live.append(v)
	while live.size() >= BOOM_LIVE:
		var old: Array = live.pop_front()
		audio.fade_gun(old[0], old[1], BOOM_FADE)
	var trim_max: = DRONE_TRIM_MAX if cls == Boom.DRONE else BOOM_TRIM_MAX
	var trim: = clampf(BOOM_LOUD - float(_loud.get(s, BOOM_LOUD)), - trim_max, trim_max)
	var v: = audio.play_gun(s, at, float(BOOM_DB[cls]) + trim + float(ev[3]) + randf_range(-1.0, 1.0), 
		rate, 9, 0.6 if wav != null and wav.stereo else 1.0, 0.0, BOOM_LAW, BOOM_REF)
	if not v.is_empty():
		live.append(v)
	_booms = live
	if log_stats:
		_stat["boom"] += 1
		if cls == Boom.DRONE:
			_stat["drone"] += 1




func _start_land(ev: Array) -> void :
	var fam: = int(ev[2])
	var at: Vector3 = ev[4]
	var b: = audio.gun_distance(float(ev[5]))


	var back: float = CRACK_BACK.factor(audio.zoom if audio.zoom_audio else CRACK_BACK.OPEN_ZOOM)
	b *= back
	if back > 1.0:
		CRACK_BACK.started += 1
	var kind: = land_kind(b, randf())
	var want: = crack_pitch_at(fam, b, randf()) if pitch_spread else randf_range(-0.5, 0.5)


	if pitch_spread and back > 1.0:
		want += CRACK_BACK.pitch_kept(b, back)
	var step: = 0
	var place: = -1
	if kind == Kind.CRACK:
		step = clampi(roundi(want / 3.0) * 3, -12, 0)
	else:
		var steps: Array = LAND_STEPS[kind]
		step = int(steps[0]) if absf(want - float(steps[0])) <= absf(want - float(steps[1]))\
		else int(steps[1])
		place = _place_at(at)



	var placed: bool = kind != Kind.CRACK and CRACK_PLACE.takes(back)
	if placed:
		if pitch_spread:
			want -= minf(CRACK_PITCH_DOUBLING * log(maxf(b, 1.0) / CRACK_B_REF) / log(2.0), 0.0)\
			+ CRACK_BACK.pitch_kept(b, back)
		step = CRACK_PLACE.step_for(want)
	var pick: = _pick(kind, fam, place, float(ev[3]), step)
	if placed:
		var in_place: = _pick(kind, CRACK_PLACE.FAM, place, float(ev[3]), step)
		if not in_place.is_empty():
			pick = in_place
			CRACK_PLACE.started += 1
	if pick.is_empty() and kind != Kind.CRACK:
		kind = Kind.CRACK
		step = clampi(roundi(want / 3.0) * 3, -12, 0)
		pick = _pick(kind, fam, -1, float(ev[3]), step)
	if pick.is_empty():
		pick = _pick(Kind.CRACK, fam, -1, float(ev[3]), 0)
		step = 0
	if pick.is_empty():
		return



	var heard: = 0.0
	if back > 1.0 and kind == Kind.CRACK:
		heard = crack_level(float(ev[5]), audio.zoom) + audio.gun_level(audio.gun_distance(float(ev[5])))\
		+ (SNIPER_CRACK_DB if fam == Fam.R338 else 0.0)
	audio.play_gun(pick[0], at, 
		land_db(kind, float(ev[5]), b) + randf_range(-1.0, 1.0)
			+ (far_db * far_weight() if kind != Kind.CRACK else 0.0)
			+ (CRACK_BACK.dry_db(back, heard) if kind == Kind.CRACK else 0.0)
			+ (SNIPER_CRACK_DB if fam == Fam.R338 else 0.0), 
		pow(2.0, clampf(want - step, -3.0, 3.0) / 12.0), 8, 
		1.0 if kind == Kind.CRACK else LAND_PAN, 0.0, 
		0.0 if land_even and kind != Kind.CRACK else Audio.GUN_LAW, Audio.GUN_REF, 0.0, 



		CRACK_AIR.bus_for(at, CRACK_BACK.air_zoom(audio.zoom if audio.zoom_audio else CRACK_AIR.FROM_ZOOM)))
	if log_stats and kind != Kind.CRACK:
		_stat["land"] += 1
		if place >= 0:
			_land_n[place] += 1







func land_db(kind: int, miss: float, b: float) -> float:
	if not land_even or kind == Kind.CRACK:
		return crack_level(miss, audio.zoom)
	var hz: = audio.gun_distance(0.0)
	return crack_level(3.0, audio.zoom) + audio.gun_level(hz) - LAND_EVEN_DB\
	- 4.5 * log(maxf(b, hz) / hz) / log(2.0)




func land_kind(b: float, r: float) -> int:
	if b >= LAND_FAR_FROM:
		return Kind.LAND_FAR if r >= 0.2 else Kind.LAND_MID
	if b >= LAND_MID_FROM:
		return Kind.LAND_MID if r >= 0.2 else Kind.CRACK
	return Kind.CRACK






func crack_pitch_at(fam: int, b: float, r: float) -> float:
	return float(CRACK_PITCH.get(fam, 0.0))\
	+ minf(CRACK_PITCH_DOUBLING * log(maxf(b, 1.0) / CRACK_B_REF) / log(2.0), 0.0)\
	+ lerpf(CRACK_PITCH_LOW, CRACK_PITCH_HIGH, r)





func shot_sel(h: float) -> float:
	var z: = audio.zoom if audio.zoom_audio else 33.0
	var w: = far_weight()
	if not far_shots or w <= 0.0:
		return _sel(audio.gun_distance(h))
	var hz: = lerpf(Audio.GUN_ZOOM_K, FAR_SEL_K, w) * z
	var d: = sqrt(h * h + hz * hz)
	return d if d <= SEL_REF else SEL_REF * pow(d / SEL_REF, lerpf(SEL_POW, FAR_SEL_POW, w))



func far_weight() -> float:
	var z: = audio.zoom if audio.zoom_audio else 33.0
	return clampf((z - FAR_SEL_FROM) / (Game.ZOOM_MAX - FAR_SEL_FROM), 0.0, 1.0)





func crack_kind(zoom: float, r: float) -> int:
	if zoom >= CRACK_FAR_ZOOM:
		return Kind.CRACK_FAR if r >= 0.2 else Kind.CRACK_MID
	if zoom >= CRACK_MID_ZOOM:
		return Kind.CRACK_MID if r >= 0.2 else Kind.CRACK
	return Kind.CRACK





func crack_pitch(fam: int, miss_frac: float, r: float) -> float:
	return float(CRACK_PITCH.get(fam, 0.0)) + CRACK_PITCH_MISS * clampf(miss_frac, 0.0, 1.0)\
	+ lerpf(CRACK_PITCH_LOW, CRACK_PITCH_HIGH, r)




func crack_level(miss: float, zoom: float) -> float:
	return CRACK_DB - CRACK_MISS_DB * log(maxf(miss, 2.0) / 3.0) / log(10.0)\
	- CRACK_ZOOM_DB * log(maxf(zoom, 33.0) / 33.0) / log(2.0)



func _sel(d: float) -> float:
	return d if d <= SEL_REF else SEL_REF * pow(d / SEL_REF, SEL_POW)



func _pick(kind: int, fam: int, place: int, d: float, pitch: = 0) -> Array:
	var b: = clampi(int(log(maxf(d, BIN0) / BIN0) / log(BIN_STEP)), 0, BINS - 1)
	var key: = (((kind * 16 + fam) * 8 + place + 1) * 64 + b) * 16 - pitch
	var c: Array = _cand.get(key, [])
	if c.is_empty():
		c = _candidates(kind, fam, place, BIN0 * pow(BIN_STEP, b + 0.5), pitch)
		_cand[key] = c
	var groups: Array = c[0]
	if groups.is_empty():
		return []
	var cum: PackedFloat32Array = c[1]
	var r: = randf() * cum[cum.size() - 1]
	var gi: = 0
	while gi < cum.size() - 1 and r > cum[gi]:
		gi += 1
	var g: Dictionary = groups[gi]
	var s: AudioStream = _draw(g)
	return [s, s.get_length()]






func _candidates(kind: int, fam: int, place: int, d: float, pitch: = 0) -> Array:
	var crack: = kind == Kind.CRACK or kind == Kind.CRACK_MID or kind == Kind.CRACK_FAR\
	or kind == Kind.LAND_MID or kind == Kind.LAND_FAR
	var borrow: Dictionary = CRACK_BORROW if crack else (BOOM_BORROW.get(fam, {})
		if kind == Kind.BOOM else BORROW.get(fam, {}))


	if fam == Fam.DSHK and kind == Kind.SHOT and HEAVY_GUN.m60_on and _has_m60:
		borrow = HEAVY_GUN.M60_BORROW

	if kind == Kind.SHOT:
		borrow = CLOSE_GUNS.borrow_for(fam, borrow)

	if fam == CRACK_PLACE.FAM:
		borrow = CRACK_PLACE.borrow_for(place, PLACES)
	var w_dist: = CRACK_W_DIST if crack else W_DIST
	var scored: Array = []
	for g: Dictionary in _groups:
		if int(g["kind"]) != kind or not borrow.has(g["fam"]) or int(g["pitch"]) != pitch:
			continue
		var s: float = w_dist * absf(log(float(g["dist"]) / d)) + float(borrow[g["fam"]])
		if place >= 0:
			s += float(PLACE_COST[place][int(g["place"])])
		scored.append([s, g])
	scored.sort_custom( func(a, b): return a[0] < b[0])
	var groups: Array = []
	var cum: = PackedFloat32Array()
	var total: = 0.0
	var share: = CRACK_SHARE if crack else (BOOM_SHARE if kind == Kind.BOOM else SHARE)
	for i in mini(share, scored.size()):
		total += exp( - (float(scored[i][0]) - float(scored[0][0])) * SHARE_FALL)\
		* sqrt(float((scored[i][1]["streams"] as Array).size()))
		groups.append(scored[i][1])
		cum.append(total)
	return [groups, cum]




func _draw(g: Dictionary) -> AudioStream:
	var streams: Array = g["streams"]
	var order: PackedInt32Array = g["order"]
	var n: = int(g["next"])
	if n >= order.size():
		var last: = order[order.size() - 1] if order.size() > 0 else -1
		order = PackedInt32Array(range(streams.size()))
		for i in range(order.size() - 1, 0, -1):
			var j: = randi() % (i + 1)
			var t: = order[i]
			order[i] = order[j]
			order[j] = t
		if order.size() > 1 and order[0] == last:
			order[0] = order[1]
			order[1] = last
		g["order"] = order
		n = 0
	g["next"] = n + 1
	return streams[order[n]]





func loading() -> bool:
	for item in _loading:
		if ResourceLoader.load_threaded_get_status(item[0]) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return true
	return (blast != null and blast.loading()) or (cqb != null and cqb.loading())


func _poll_loads() -> void :
	var still: Array = []
	var budget: = 96
	for item in _loading:
		if budget <= 0:
			still.append(item)
			continue
		budget -= 1
		var st: = ResourceLoader.load_threaded_get_status(item[0])
		if st == ResourceLoader.THREAD_LOAD_LOADED:
			var s: = ResourceLoader.load_threaded_get(item[0]) as AudioStream
			(item[1]["streams"] as Array)[int(item[2])] = s

			if item[3] != null and s != null:
				_loud[s] = float(item[3])
		elif st == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			still.append(item)
		else:
			push_warning("Gunfire: could not load %s" % item[0])
	_loading = still
	if _loading.is_empty():


		for g: Dictionary in _groups:
			g["streams"] = (g["streams"] as Array).filter( func(x): return x != null)
		_groups = _groups.filter( func(g): return not (g["streams"] as Array).is_empty())
		_loaded = not _groups.is_empty()
		_has_booms = _groups.any( func(g): return int(g["kind"]) == Kind.BOOM)
		_has_m60 = _groups.any( func(g): return String(g["fam"]) == HEAVY_GUN.M60_FAM)


		for fam in BORROW:
			for g: Dictionary in _groups:
				if int(g["kind"]) == Kind.CRACK and (BORROW[fam] as Dictionary).has(g["fam"]):
					_crack_fams[fam] = true







func _place_at(p: Vector3) -> int:
	if _env_n <= 0:
		return _env_default
	var cx: = int(floor((p.x + _env_half) / ENV_CELL))
	var cz: = int(floor((p.z + _env_half) / ENV_CELL))
	if cx < 0 or cz < 0 or cx >= _env_n or cz >= _env_n:
		return _env_default
	var v: = _env[cz * _env_n + cx]
	return _env_default if v == 0 else int(v) - 1


func _env_step() -> void :
	var game = audio.game
	if game == null or not is_instance_valid(game):
		return
	var arena = game.get("arena")
	if arena == null or not is_instance_valid(arena):
		return
	if arena.get_instance_id() != _env_arena:
		_env_arena = arena.get_instance_id()
		_env_half = float(arena.half) + ENV_CELL
		_env_n = int(ceil(_env_half * 2.0 / ENV_CELL))
		_env = PackedByteArray()
		_env.resize(_env_n * _env_n)
		_env_next = 0
		_env_from_ms = Time.get_ticks_msec() + ENV_WAIT_MS
		match int(arena.style):
			MatchConfig.Style.GRASS, MatchConfig.Style.SNOW:
				_env_default = FIELD
			_:
				_env_default = OPEN
		_cand.clear()
		return
	if _env_next >= _env.size() or Time.get_ticks_msec() < _env_from_ms:
		return
	var i: = _env_next
	_env_next += 1
	var cx: = i % _env_n
	var cz: = i / _env_n
	var c: = Vector3( - _env_half + (cx + 0.5) * ENV_CELL, 0.0, 
		- _env_half + (cz + 0.5) * ENV_CELL)
	var houses: = 0
	for b in arena.buildings:
		if b != null and Vector2(b.centre.x - c.x, b.centre.z - c.z).length_squared() < 34.0 * 34.0:
			houses += 1
	var place: = _env_default
	if houses >= 2:
		place = VILLAGE
	elif arena.growth != null and arena.growth.has_method("trees_near")\
	and arena.growth.trees_near(c, 22.0).size() >= 9:
		place = FOREST
	_env[i] = place + 1



func pending() -> Array:
	var out: Array = []
	for slot in _wheel:
		for ev in _wheel[slot]:
			out.append([float(slot) / WHEEL_HZ, ev])
	out.sort_custom( func(a, b): return a[0] < b[0])
	return out



func clear() -> void :
	_wheel.clear()
	_ring.clear()
	_booms.clear()
	_fam_of.clear()
	if blast != null:
		blast.clear()
	if cqb != null:
		cqb.clear()
