class_name BlastSound
extends RefCounted








































































































const BANK: = "res://Assets/Audio/warfare/bank.json"
const DIR: = "res://Assets/Audio/warfare/"



static var old: bool = UserArgs.args.has("--oldgunbooms")


static var no_incoming: bool = UserArgs.args.has("--noincoming")
static var no_echo: bool = UserArgs.args.has("--noblastecho")
static var no_sub: bool = UserArgs.args.has("--noblastsub")


static var old_mix: bool = UserArgs.args.has("--oldblastmix")
static var no_low: bool = UserArgs.args.has("--noblastlow")

static var test: bool = UserArgs.args.has("--blasttest")




enum Cls{GRENADE = 16, MORTAR, CANNON, ROCKET, SHELL, GRAD, HOWITZER, VEHICLE, 
	BOMB_SMALL, BOMB, AIR_BOMB, TOS, COLLAPSE, POP, AIRBURST, LIGHT_HOWITZER, DRONE, TOS_COOK, ARTY_AIR}



enum Gun{HOWITZER, GRAD, TOS, MORTAR, TANK, FAR, FAR_ROCKET, ROCKET, SAM, LIGHT_HOWITZER}



const LIGHT_SIZE: = 0.95

enum Round{SHELL, GRAD, TOS, MORTAR, BOMB}










const CLASSES: = {
	Cls.GRENADE: {"src": [["i155", 6.5, 1.0], ["i155x", 6.0, 0.8], ["i105", 5.0, 0.7]], 
		"st": 6.0, "db": 0.5, "echo": 0.5, "sub": 0.0}, 


	Cls.MORTAR: {"src": [["i105", 2.0, 1.0], ["i155", 3.0, 0.9, 120.0], ["i155d", 3.0, 0.9], ["i155xd", 2.5, 0.7]], 
		"st": 2.5, "db": 5.0, "echo": 0.8, "sub": 0.8, "sub_until": 260.0, "low": -3.5, "low_st": 2.0, 
		"ceil": 3.5}, 


	Cls.CANNON: {"src": [["i57", 0.0, 1.0]], "far": [["far", 6.0, 1.0]], "st": 7.0, "db": -3.0, 
		"echo": 0.0, "sub": 0.0, "layer": "pop"}, 
	Cls.ROCKET: {"src": [["i122", 2.5, 1.0], ["i105", 2.0, 0.8], ["i155x", 3.0, 0.6]], 
		"st": 2.5, "db": 3.0, "echo": 0.8, "sub": 0.3}, 
	Cls.SHELL: {"src": [["i105", 1.0, 1.0], ["i155", 2.0, 0.8], ["i155x", 1.5, 0.7]], 
		"st": 1.5, "db": 3.5, "echo": 1.0, "sub": 0.5}, 




	Cls.GRAD: {"src": [["i122", 0.0, 1.0], ["i105", 0.5, 0.6]], 
		"st": 0.5, "db": 6.0, "echo": 1.0, "sub": 0.7, "sub_until": 260.0, "low": -6.0, "low_st": 0.5, 
		"ceil": 4.0}, 
	Cls.HOWITZER: {"src": [["i155", 0.0, 1.0, 120.0], ["i155d", 0.0, 1.0], ["i155xd", 0.0, 0.9], ["i105", -1.5, 0.5]], 
		"st": 0.0, "db": 8.0, "echo": 1.0, "sub": 1.2, "sub_until": 400.0, "low": -3.0, "low_st": 0.0, 
		"ceil": 4.0}, 




	Cls.LIGHT_HOWITZER: {"src": [["i105", 0.0, 1.0], ["i155", 1.5, 1.0, 120.0], ["i155xd", 1.0, 0.9, 120.0]], 
		"st": 0.5, "db": 5.5, "echo": 1.0, "sub": 0.9, "sub_until": 300.0, "low": -5.0, "low_st": 1.0, 
		"ceil": 4.0}, 
	Cls.VEHICLE: {"src": [["i155", -1.0, 1.0], ["i105", -1.5, 0.7]], 
		"st": -1.0, "db": 5.5, "echo": 1.0, "sub": 0.8}, 
	Cls.BOMB_SMALL: {"src": [["i155", -0.5, 1.0], ["i155x", -0.5, 0.6]], 
		"st": -0.5, "db": 5.5, "echo": 1.0, "sub": 0.8}, 
	Cls.BOMB: {"src": [["i155", -2.5, 1.0], ["i105", -3.0, 0.5]], 
		"st": -2.5, "db": 7.5, "echo": 1.0, "sub": 1.0}, 

	Cls.AIR_BOMB: {"src": [["i155", -2.0, 1.0, 120.0], ["i155d", -2.0, 1.0], ["i155xd", -2.0, 0.6], ["i122", -3.0, 0.4]], 
		"st": -2.0, "db": 8.5, "echo": 1.0, "sub": 1.1, "sub_until": 400.0, "low": -3.0, "low_st": -1.0, 
		"ceil": 5.0}, 







	Cls.TOS: {"src": [["i105", -3.0, 1.0], ["i155", -3.5, 0.8, 120.0], ["i155d", -3.5, 0.8], ["i122", -3.0, 0.5], 
		["i155xd", -3.5, 0.4]], 
		"st": -3.0, "db": 11.0, "echo": 1.6, "echo_from": 0.0, "sub": 1.6, 
		"sub_until": INF, "sub_ceil": -3.0, "low": 0.0, "low_st": -3.0, "ceil": 7.0}, 







	Cls.TOS_COOK: {"src": [["i155", -5.0, 1.0, 120.0], ["i155d", -5.0, 1.0], ["i105", -4.5, 1.0], ["i122", -4.5, 0.6], 
		["i155xd", -5.0, 0.5]], 
		"st": -5.0, "db": 13.0, "echo": 2.2, "echo_from": 0.0, "echo_always": true, "sub": 2.2, 
		"sub_until": INF, "sub_ceil": -1.0, "low": 2.0, "low_st": -5.0, "ceil": 10.0, "layer": "cook", 
		"after": -4.0, "thunder": [[0.8, -3.0, "echo"], [1.8, -5.0, "far"], [3.0, -8.0, "echo"], 
			[4.6, -12.0, "far"]]}, 



	Cls.DRONE: {"src": [["i122", 2.5, 1.0], ["i105", 2.0, 0.8], ["i155x", 3.0, 0.6]], 
		"st": 2.5, "db": 3.0, "echo": 0.8, "sub": 0.15}, 

	Cls.COLLAPSE: {"src": [["i155", -4.5, 1.0], ["i105", -5.0, 0.6]], 
		"st": -4.5, "db": -2.0, "echo": 0.6, "sub": 0.6}, 









	Cls.ARTY_AIR: {"src": [["i155x", 1.0, 1.0], ["i155xd", 1.0, 0.8, 200.0], ["i155", 1.5, 0.6, 120.0], ["i105", 0.5, 0.6]], 
		"st": 0.5, "db": 6.5, "echo": 1.6, "echo_from": 0.0, "echo_always": true, "sub": 0.3, "sub_until": 220.0, 
		"low": -9.0, "low_st": 1.0, "ceil": 4.5, 
		"thunder": [[0.9, -7.0, "echo"], [2.0, -9.5, "far"], [3.4, -12.0, "echo"], [5.2, -15.0, "far"]], 
		"frags": [8, 0.04, 0.8, -3.0]}, 


	Cls.AIRBURST: {"src": [["f155", -1.0, 1.0], ["f70", 0.0, 0.8], ["f105", 0.5, 0.6]], "far": [], 
		"st": -1.0, "db": 4.0, "echo": 1.0, "sub": 0.0}, 






	Cls.POP: {"src": [["i57", -2.0, 1.0]], "far": [["far", 4.0, 1.0]], "st": 5.0, "db": -7.0, 
		"echo": 0.0, "sub": 0.0, "layer": "pop", "skip": 0.45, "jitter": 0.3, "spread": 4.0, 
		"pitch": 2.5}, 
}


const OLD_CLASSES: = {
	Cls.MORTAR: {"src": [["i105", 3.5, 1.0], ["i155", 4.5, 0.9], ["i155x", 4.0, 0.7]], 
		"st": 3.5, "db": 2.5, "echo": 0.8, "sub": 0.3}, 
	Cls.GRAD: {"src": [["i122", 0.0, 1.0], ["i105", 0.5, 0.6]], 
		"st": 0.5, "db": 5.0, "echo": 1.0, "sub": 0.6}, 
	Cls.HOWITZER: {"src": [["i155", 0.0, 1.0], ["i155x", 0.0, 0.9], ["i105", -1.5, 0.5]], 
		"st": 0.0, "db": 6.0, "echo": 1.0, "sub": 0.9}, 
	Cls.LIGHT_HOWITZER: {"src": [["i105", 0.0, 1.0], ["i155", 1.5, 1.0, 120.0], ["i155x", 1.0, 0.9, 120.0]], 
		"st": 0.5, "db": 4.5, "echo": 1.0, "sub": 0.7}, 
	Cls.AIR_BOMB: {"src": [["i155", -2.0, 1.0], ["i155x", -2.0, 0.6], ["i122", -3.0, 0.4]], 
		"st": -2.0, "db": 7.5, "echo": 1.0, "sub": 1.0}, 
	Cls.TOS: {"src": [["i122", -3.0, 1.0], ["i155", -3.5, 0.8]], 
		"st": -3.0, "db": 8.5, "echo": 1.0, "sub": 1.0}, 
}





const FAR_SRC: = [["f105", 0.0, 0.4], ["f155", 0.0, 0.45], ["f70", 0.0, 0.45], ["far", 0.0, 0.3]]


const GUNS: = {
	Gun.HOWITZER: {"src": [["f155", 0.0, 1.0]], "db": 3.0}, 

	Gun.LIGHT_HOWITZER: {"src": [["f105", 0.0, 1.0]], "db": 1.5}, 
	Gun.GRAD: {"src": [["f122", 0.0, 1.0]], "db": 0.0}, 
	Gun.TOS: {"src": [["f122", -2.0, 1.0]], "db": 2.0}, 
	Gun.MORTAR: {"src": [["fm120", 4.0, 1.0]], "db": -3.0}, 
	Gun.TANK: {"src": [["f105", 1.0, 1.0], ["f70", 0.0, 0.5]], "db": 1.0}, 
	Gun.FAR: {"src": [["far", 0.0, 1.0], ["f155", 0.0, 0.5]], "db": 0.0, "from": 1800.0}, 
	Gun.FAR_ROCKET: {"src": [["f122", 0.0, 1.0], ["far", 1.0, 0.4]], "db": 0.0, "from": 900.0}, 







	Gun.ROCKET: {"src": [["rpg", 0.0, 1.0]], "db": 0.0}, 

	Gun.SAM: {"src": [["f122", 2.0, 1.0]], "db": 1.0, "hold": 3.4}, 
}





const ROUNDS: = {
	Round.SHELL: {"src": [["w105", -1.0, 1.0], ["w155", 0.0, 0.6]], "db": 0.0}, 
	Round.GRAD: {"src": [["w122", 0.0, 1.0]], "db": 0.5}, 
	Round.TOS: {"src": [["w122", -2.0, 1.0]], "db": 1.0}, 
	Round.MORTAR: {"src": [["w60", 2.5, 1.0]], "db": -8.0}, 
	Round.BOMB: {"src": [["w105", -3.0, 1.0]], "db": 0.0}, 
}

const OLD_ROUNDS: = {
	Round.MORTAR: {"src": [["w70", 1.5, 1.0]], "db": -1.0}, 
}

const MORTAR_WHISTLE_PITCH: = 1.0




const LOD_ZOOM_K: = 2.0
const DELAY_ZOOM_K: = 2.0
const SOUND: = 343.0

const DELAY_MAX: = 2.4


const W_DIST: = 1.4
const SHARE: = 4
const SHARE_FALL: = 2.5
const BIN0: = 6.0
const BIN_STEP: = 1.18
const BINS: = 36



const BLAST_LOUD: = -14.4
const WHISTLE_LOUD: = -16.0
const TRIM_MAX: = 7.0
const FAR_TAKE_DB: = -1.5


const BLAST_LAW: = 2.0
const BLAST_REF: = 30.0
const REPORT_LAW: = 2.5
const REPORT_REF: = 25.0
const WHISTLE_LAW: = 3.5
const WHISTLE_REF: = 40.0
const WHISTLE_RANGE: = 900.0


const WHISTLE_PITCH: = 1.2


const PITCH: = 1.0
const SIZE_POW: = -0.2




const ECHO_FROM: = 70.0
const ECHO_FULL: = 600.0
const ECHO_AFTER: = Vector2(0.25, 0.9)
const ECHO_DB: = Vector2(-13.0, -4.0)
const ECHO_GAP: = 0.3
const ECHO_LIVE: = 4

const SUB_UNTIL: = 160.0
const SUB_DB: = Vector2(-4.0, -14.0)
const SUB_LIVE: = 3


const BLAST_LIVE: = 12
const POP_LIVE: = 4
const REPORT_LIVE: = 8
const WHISTLE_LIVE: = 6
const FADE: = 0.8







const PEAK_CEIL: = 3.0
const LAYER_CEIL: = {"sub": -6.0, "water": -3.0, "bunker": -1.0, "echo": -2.0}


const LOW_LAW: = 1.5
const LOW_LIVE: = 6
const COOK_LIVE: = 2


const SUB_FAR: = 1200.0

const BUNKER_DUCK: = -6.0
const BUNKER_DB: = -2.0


const MIN_LEFT: = 0.6



const LEAD: = {Round.SHELL: 6.5, Round.GRAD: 9.0, Round.TOS: 9.5, Round.MORTAR: 3.2, Round.BOMB: 7.5}
const OLD_LEAD: = {Round.MORTAR: 6.0}


const EXPECT_R: = 12.0
const EXPECT_T: = 1.2



const ASK_AHEAD: = 0.4

enum K{BLAST, WHISTLE, REPORT, ECHO, SUB, WATER, BUNKER, RICO, TRAIL, LOW}
const K_NAMES: = ["blast", "whistle", "report", "echo", "sub", "water", "bunker", "rico", "trail", "low"]



enum Ev{BLAST, ECHO, REPORT, WHISTLE, LAND, LET_GO, RICO, LOW}


const BARE: = 1

const LET_GO_FADE: = 0.7



const RICO_DB: = 1.0
const RICO_PITCH: = 2.0
const RICO_LAW: = 3.0
const RICO_LIVE: = 3






const TRAIL_DB: = -3.0
const TRAIL_LAW: = 3.5
const TRAIL_REF: = 20.0
const TRAIL_LIVE: = 6
const TRAIL_STOP: = 0.06
const TRAIL_HOLD: = 90.0




var audio = null
var _loaded: = false
var _groups: Array = []
var _loading: Array = []
var _cand: = {}
var _due: Array = []
var _expect: Array = []
var _live: = {}
var _last_echo: = -99.0


var _rng: = RandomNumberGenerator.new()


var _trails: Array = []
var _test_at: = 2.0
var _test_n: = 0
var _stat: = {"blast": 0, "report": 0, "whistle": 0, "echo": 0, "sub": 0, "water": 0, 
	"bunker": 0, "mortar": 0, "rico": 0, "trail": 0, "low": 0}

var _cand_old: = false
var _stat_at: = 0.0

var total: = {"blast": 0, "whistle": 0, "report": 0, "mortar": 0}


var last: = []


func _init(owner) -> void :
	audio = owner.audio
	if old or not FileAccess.file_exists(BANK):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(BANK))
	if typeof(data) != TYPE_DICTIONARY:
		push_warning("BlastSound: %s is not a bank -- run tools/bake_warfare.py" % BANK)
		return
	var index: = {}
	for e: Dictionary in data.get("samples", []):
		var kind: = K_NAMES.find(String(e.get("kind", "")))
		if kind < 0:
			continue
		var key: = "%d|%s|%d" % [kind, e["fam"], int(e["dist"])]
		var g: Dictionary = index.get(key, {})
		if g.is_empty():
			g = {"kind": kind, "fam": String(e["fam"]), "dist": float(e["dist"]), 
				"ch": int(e.get("ch", 1)), "streams": [], "loud": PackedFloat32Array(), 
				"lowpk": PackedFloat32Array(), "order": PackedInt32Array(), "next": 0}
			index[key] = g
			_groups.append(g)
		_loading.append([DIR + String(e["file"]), g, (g["streams"] as Array).size()])
		(g["streams"] as Array).append(null)


		g["loud"].append(float(e.get("loud", BLAST_LOUD)))

		g["lowpk"].append(float(e.get("lowpk", 0.0)))

	for item in _loading:
		ResourceLoader.load_threaded_request(item[0], "AudioStream")



func live() -> bool:
	var gf = audio.gunfire
	return _loaded and gf != null and gf.enabled and gf.booms


func summary() -> String:
	if old:
		return "blasts OLD (--oldgunbooms)"
	var n: = 0
	for g: Dictionary in _groups:
		n += (g["streams"] as Array).size()
	return "blasts %d groups / %d takes%s" % [_groups.size(), n, "" if _loaded else " (loading)"]










func cls_for(kind: int, shock: bool, size: float, air: bool) -> int:
	if kind == ExplosionFX.Kind.AIR_BOMB and not old_mix:
		if absf(size - TosCookoff.SIZE) < 0.005:
			return Cls.TOS_COOK
		if absf(size - TosCookoff.FIRST_SIZE) < 0.005:
			return Cls.TOS
	match kind:
		ExplosionFX.Kind.GRENADE:

			return Cls.CANNON if size < 0.5 else Cls.GRENADE
		ExplosionFX.Kind.ROCKET:
			return Cls.GRAD if shock and not air else Cls.ROCKET
		ExplosionFX.Kind.SHELL:
			return Cls.SHELL
		ExplosionFX.Kind.VEHICLE:
			return Cls.VEHICLE
		ExplosionFX.Kind.BOMB_SMALL:
			return Cls.BOMB_SMALL
		ExplosionFX.Kind.HEAVY_ARTILLERY:
			return Cls.LIGHT_HOWITZER if size < LIGHT_SIZE else Cls.HOWITZER
		ExplosionFX.Kind.BOMB:
			return Cls.BOMB
		ExplosionFX.Kind.AIR_BOMB:
			return Cls.TOS if absf(size - TosRocket.BLAST_SIZE) < 0.005 else Cls.AIR_BOMB
	return Cls.SHELL



func _spec(cls: int) -> Dictionary:
	if old_mix and OLD_CLASSES.has(cls):
		return OLD_CLASSES[cls]
	return CLASSES.get(cls, CLASSES[Cls.SHELL])



static func _round_spec(r: int) -> Dictionary:
	if old_mix and OLD_ROUNDS.has(r):
		return OLD_ROUNDS[r]
	return ROUNDS[r]


static func _lead(r: int) -> float:
	if old_mix and OLD_LEAD.has(r):
		return float(OLD_LEAD[r])
	return float(LEAD.get(r, 6.0))






func sound(kind: int, at: Vector3, db: float, cls: int, size: float) -> bool:
	if not live():
		return false
	match kind:
		Game.Sfx.MORTAR:
			return report(at, Gun.MORTAR, db)
		Game.Sfx.HOWITZER:
			return report(at, Gun.HOWITZER, db - 11.0)
		Game.Sfx.LIGHT_HOWITZER:
			return report(at, Gun.LIGHT_HOWITZER, db - 11.0)
		Game.Sfx.SALVO:
			return report(at, Gun.GRAD, db)
		Game.Sfx.TOS_LAUNCH:
			return report(at, Gun.TOS, db)
		Game.Sfx.TANK_GUN:
			return report(at, Gun.TANK, db)
		Game.Sfx.FAR_GUNS:
			return report(at, Gun.FAR, db + 10.0)
		Game.Sfx.FAR_ROCKETS:
			return report(at, Gun.FAR_ROCKET, db + 10.0)
		Game.Sfx.ROCKET:
			return report(at, Gun.ROCKET, db)
		Game.Sfx.SAM:
			return report(at, Gun.SAM, db)
		Game.Sfx.DEFLECT:
			return ricochet(at, db)

		Game.Sfx.SHELL_AIR:
			return blast(at, Cls.ARTY_AIR, db, 1.0)
		Game.Sfx.INCOMING:
			var r: = clampi(roundi(db), 0, Round.size() - 1)
			incoming(at, ahead(r), r)
			return true
	if cls >= 0 and cls < Cls.GRENADE:

		cls = [Cls.GRENADE, Cls.SHELL, Cls.VEHICLE, Cls.HOWITZER, Cls.GRENADE][clampi(cls, 0, 4)]
	if cls < 0:
		if kind == Game.Sfx.BOMB:
			cls = Cls.AIR_BOMB
		elif db <= -5.0:

			cls = Cls.POP
		else:


			cls = Cls.COLLAPSE
		db = 0.0
	return blast(at, cls, minf(db, 0.0), size)






func blast(at: Vector3, cls: int, db: = 0.0, size: = 1.0) -> bool:
	if not live():
		return false
	var now: float = audio.now()

	if cls == Cls.GRENADE or cls == Cls.SHELL or cls == Cls.ROCKET:
		var r: = _expected(at, now)
		if r == Round.MORTAR:
			cls = Cls.MORTAR
	if _h(at) > Gunfire.BOOM_RANGE:
		return true
	var spec: Dictionary = _spec(cls)
	if _rng.randf() < float(spec.get("skip", 0.0)):
		return true
	_put(now + delay_of(at) + _rng.randf_range(0.0, float(spec.get("jitter", 0.0))), 
		[Ev.BLAST, at, cls, db, size, 0])
	return true




func air(at: Vector3, pitch: = 1.0, db: = 0.0) -> bool:
	if not live():
		return false
	_put(audio.now() + delay_of(at), [Ev.BLAST, at, Cls.AIRBURST, db, pow(clampf(pitch, 0.3, 2.0), 1.0 / SIZE_POW)])
	return true






func ricochet(at: Vector3, db: = 0.0) -> bool:
	if not live():
		return false
	if _h(at) > WHISTLE_RANGE:
		return true
	_put(audio.now() + delay_of(at), [Ev.RICO, at, db])
	return true


func _start_rico(ev: Array) -> void :
	var at: Vector3 = ev[1]
	var pick: = _pick(K.RICO, 300, [["rico", 0.0, 1.0]], 60.0)
	if pick.is_empty():
		return
	var v: Array = audio.play_gun(pick["stream"], at, _capped(RICO_DB + float(ev[2]) + _trim(pick, BLAST_LOUD)
		+ _rng.randf_range(-1.5, 1.5), at, RICO_LAW, BLAST_REF, PEAK_CEIL), 
		pow(2.0, _rng.randf_range( - RICO_PITCH, RICO_PITCH) / 12.0), 8, 1.0, 0.0, RICO_LAW, BLAST_REF)
	_hold("rico", v, RICO_LIVE)
	_stat["rico"] += 1



func report(at: Vector3, gun: int, db: = 0.0) -> bool:
	if not live():
		return false
	if _h(at) > Gunfire.BOOM_RANGE:
		return true
	_put(audio.now() + delay_of(at), [Ev.REPORT, at, gun, db])
	return true




func _start_blast(ev: Array) -> void :
	var at: Vector3 = ev[1]
	var cls: int = ev[2]
	var flags: int = int(ev[5]) if ev.size() > 5 else 0
	var spec: Dictionary = _spec(cls)
	var h: = _h(at)
	var d: = lod_distance(h)
	var pick: = _pick(K.BLAST, cls, spec["src"] + spec.get("far", _far_src(float(spec["st"]))), d)
	if pick.is_empty():
		return
	var size: = clampf(float(ev[4]), 0.5, 3.0)
	var pitch: = float(spec.get("pitch", PITCH))
	var rate: = pow(2.0, (float(pick["st"]) + _rng.randf_range( - pitch, pitch)) / 12.0)
	if cls != Cls.TOS and cls != Cls.LIGHT_HOWITZER and cls != Cls.TOS_COOK:
		rate *= pow(size, SIZE_POW)
	var below_view: = TunnelSound.view_below and at.y >= TunnelNet.BELOW_Y
	var spread: = float(spec.get("spread", 1.0))
	var level: = float(spec["db"]) + _trim(pick, BLAST_LOUD)\
	+ (FAR_TAKE_DB if float(pick["dist"]) >= 150.0 else 0.0) + _rng.randf_range( - spread, spread)\
	+ (BUNKER_DUCK if below_view else 0.0)
	if old_mix:
		level = _capped(level + float(ev[3]), at, BLAST_LAW, BLAST_REF, PEAK_CEIL)
	else:


		level = _capped(level, at, BLAST_LAW, BLAST_REF, float(spec.get("ceil", PEAK_CEIL))) + float(ev[3])
	var v: Array = audio.play_gun(pick["stream"], at, level, rate, 9, 
		0.55 if int(pick["ch"]) == 2 else 1.0, 0.0, BLAST_LAW, BLAST_REF)
	var layer: = String(spec.get("layer", "blast"))
	_hold(layer, v, {"pop": POP_LIVE, "cook": COOK_LIVE}.get(layer, BLAST_LIVE))
	last = [cls, String(pick["fam"]), float(pick["dist"]), d, delay_of(at)]
	_stat["blast"] += 1
	total["blast"] += 1
	if cls == Cls.MORTAR:
		_stat["mortar"] += 1
		total["mortar"] += 1
	var st: = float(spec["st"])

	if not old_mix and not no_low and spec.has("low"):
		_low(at, spec, float(ev[3]) + (BUNKER_DUCK if below_view else 0.0), pick, rate)
	if flags & BARE:
		return

	var echo_from: = ECHO_FROM if old_mix else float(spec.get("echo_from", ECHO_FROM))
	if not no_echo and float(spec["echo"]) > 0.0 and d >= echo_from:
		var now: float = audio.now()
		if now - _last_echo >= ECHO_GAP or ( not old_mix and spec.get("echo_always", false)):
			_last_echo = now
			var s: = smoothstep(ECHO_FROM, ECHO_FULL, d)
			_put(now + lerpf(ECHO_AFTER.x, ECHO_AFTER.y, s) + _rng.randf_range(0.0, 0.25), 
				[Ev.ECHO, at, cls, lerpf(ECHO_DB.x, ECHO_DB.y, s) + float(spec["db"])
					+ 20.0 * log(float(spec["echo"])) / log(10.0) + float(ev[3]), st])
	var sub_until: = SUB_UNTIL if old_mix else float(spec.get("sub_until", SUB_UNTIL))
	if not no_sub and float(spec["sub"]) > 0.0 and d < sub_until:


		_layer(K.SUB, "sub", at, st, lerpf(SUB_DB.x, SUB_DB.y, smoothstep(25.0, minf(sub_until, SUB_FAR), d))
			+ float(spec["db"]) + 20.0 * log(float(spec["sub"])) / log(10.0), 0.3, SUB_LIVE, &"", 
			float(LAYER_CEIL["sub"]) if old_mix else float(spec.get("sub_ceil", LAYER_CEIL["sub"])), 
			0.0 if old_mix else float(ev[3]))

	if at.y < 3.0 and _wet(at):
		_layer(K.WATER, "water", at, st, float(spec["db"]) - 3.0, 1.0, 3)
		audio.play("splash", at)
	if TunnelSound.view_below:
		var bus: = TunnelSound.bus()
		_layer(K.BUNKER, "bunker", at, st, float(spec["db"]) + BUNKER_DB
			- (0.0 if at.y < TunnelNet.BELOW_Y else 3.0), 1.0, 4, bus)
	if not old_mix and spec.has("after"):
		_after(at, float(spec["after"]) + float(ev[3]))
	if not old_mix and spec.has("thunder") and not no_echo:
		var now2: float = audio.now()
		for t: Array in spec["thunder"]:

			_put(now2 + float(t[0]) + _rng.randf_range(-0.12, 0.12), 
				[Ev.ECHO, at, cls, float(t[1]) + 1.0 + float(ev[3]), st, String(t[2]), float(t[1])])
	if not old_mix and spec.has("frags"):
		_frags(at, spec["frags"], float(ev[3]))





func _frags(at: Vector3, f: Array, db: float) -> void :
	var now: float = audio.now()
	for _i in int(f[0]):
		var a: = _rng.randf() * TAU
		var r: = _rng.randf_range(4.0, 30.0)
		var p: = Vector3(at.x + cos(a) * r, at.y - _rng.randf_range(4.0, 12.0), at.z + sin(a) * r)
		_put(now + _rng.randf_range(float(f[1]), float(f[2])), [Ev.RICO, p, float(f[3]) + db + _rng.randf_range(-3.0, 1.0)])







func _low(at: Vector3, spec: Dictionary, db: float, pick: Dictionary, rate: float) -> void :
	var lp: = _pick(K.LOW, -1, [["low", 0.0, 1.0]], 50.0)
	if lp.is_empty():
		return
	var lrate: = pow(2.0, (float(spec.get("low_st", 0.0)) + _rng.randf_range(-0.5, 0.5)) / 12.0)
	var wait: = maxf(float(pick.get("lowpk", 0.0)) / rate - float(lp.get("lowpk", 0.0)) / lrate, 0.0)
	_put(audio.now() + wait, [Ev.LOW, at, lp, lrate, float(spec["low"]) + db])


func _start_low(ev: Array) -> void :
	var at: Vector3 = ev[1]
	var lp: Dictionary = ev[2]

	var v: Array = audio.play_gun(lp["stream"], at, float(ev[4]) + 1.0, float(ev[3]), 8, 1.0, 0.0, 
		LOW_LAW, BLAST_REF)
	_hold("low", v, LOW_LIVE)
	_stat["low"] += 1






func _after(at: Vector3, db: float) -> void :
	var now: float = audio.now()
	var base: = delay_of(at)
	for r: Array in TosCookoff.RING:
		var a: = deg_to_rad(float(r[4]))
		var p: = at + Vector3(cos(a), 0.0, sin(a)) * float(r[3])
		_put(now + float(r[0]) - TosCookoff.SECOND_AT + delay_of(p) - base + _rng.randf_range(0.0, 0.08), 
			[Ev.BLAST, p, Cls.TOS, db + _rng.randf_range(-2.0, 1.0), 1.0, BARE])


func _start_echo(ev: Array) -> void :
	var at: Vector3 = ev[1]


	var fam: = String(ev[5]) if ev.size() > 5 else "echo"


	var pick: = _pick(K.ECHO, -1 if fam == "echo" else -2, [[fam, 0.0, 1.0]], lod_distance(_h(at)))
	if pick.is_empty():
		return
	var level: = float(ev[3]) if ev.size() > 6 else _capped(float(ev[3]) + _trim(pick, BLAST_LOUD), 
		at, 1.5, BLAST_REF, float(LAYER_CEIL["echo"]))
	var v: Array = audio.play_gun(pick["stream"], at, level, 
		pow(2.0, (float(ev[4]) + _rng.randf_range(-0.5, 0.5)) / 12.0), 6, 0.4, 0.0, 1.5, BLAST_REF)
	_hold("echo", v, ECHO_LIVE)
	_stat["echo"] += 1




func _layer(kind: int, name: String, at: Vector3, st: float, db: float, pan: float, keep: int, 
		bus: = &"", ceil: = INF, post: = 0.0) -> void :
	var fam: = {K.SUB: "geo", K.WATER: "lake", K.BUNKER: "bunker"}[kind] as String

	var pick: = _pick(kind, -1, [[fam, 0.0, 1.0]], 30.0)
	if pick.is_empty():
		return
	var v: Array = audio.play_gun(pick["stream"], at, _capped(db + _trim(pick, BLAST_LOUD), at, 
		BLAST_LAW, BLAST_REF, ceil if ceil < INF else float(LAYER_CEIL.get(name, -1.0))) + post, 
		pow(2.0, (st * 0.5 + _rng.randf_range(-0.5, 0.5)) / 12.0), 7, pan, 0.0, BLAST_LAW, 
		BLAST_REF, 0.0, bus)
	_hold(name, v, keep)
	_stat[name] += 1


func _start_report(ev: Array) -> void :
	var at: Vector3 = ev[1]
	var gun: int = ev[2]
	var spec: Dictionary = GUNS[gun]
	var d: = float(spec.get("from", lod_distance(_h(at))))
	var pick: = _pick(K.REPORT, 100 + gun, spec["src"], d)
	if pick.is_empty():
		return
	var v: Array = audio.play_gun(pick["stream"], at, _capped(
		float(spec["db"]) + float(ev[3]) + _trim(pick, BLAST_LOUD) + _rng.randf_range(-1.0, 1.0), 
		at, REPORT_LAW, REPORT_REF, PEAK_CEIL), 
		pow(2.0, (float(pick["st"]) + _rng.randf_range(-0.7, 0.7)) / 12.0), 9, 
		0.55 if int(pick["ch"]) == 2 else 1.0, 0.0, REPORT_LAW, REPORT_REF)
	_hold("report", v, REPORT_LIVE)
	_stat["report"] += 1
	total["report"] += 1
	if spec.has("hold") and not v.is_empty():
		_put(audio.now() + float(spec["hold"]), [Ev.LET_GO, v[0], v[1]])









static func asked(g: Node, p: Node3D, vel: Vector3, grav: float, r: int) -> bool:
	if g == null or not is_instance_valid(g):
		return true
	var a = g.get("audio")
	if a == null or a.gunfire == null or a.gunfire.blast == null:
		return true
	return a.gunfire.blast.coming(p, vel, grav, r)




static func trail(g: Node, p: Node3D) -> void :
	if g == null or not is_instance_valid(g) or p == null:
		return
	var a = g.get("audio")
	if a == null or a.gunfire == null or a.gunfire.blast == null:
		return
	a.gunfire.blast.ride(p)





static func ahead(r: int) -> float:
	return _lead(r) - ASK_AHEAD





func coming(p: Node3D, vel: Vector3, grav: float, r: int) -> bool:
	if not live():


		var gf = audio.gunfire
		return _groups.is_empty() or gf == null or not (gf.enabled and gf.booms)
	var y: = p.global_position.y
	var disc: = vel.y * vel.y + 2.0 * grav * maxf(y, 0.0)
	var t: = (vel.y + sqrt(maxf(disc, 0.0))) / maxf(grav, 0.01)
	if t > _lead(r):
		return false
	var at: = p.global_position + Vector3(vel.x, 0.0, vel.z) * t
	at.y = 0.0
	var now: float = audio.now()
	_expect.append([now + t, at, r])
	if _expect.size() > 64:
		_expect.pop_front()
	incoming(at, t, r)
	return true






func ride(p: Node3D) -> void :
	if not live() or not is_instance_valid(p):
		return
	while _trails.size() >= TRAIL_LIVE:
		var o: Dictionary = _trails.pop_front()
		var ov: Array = o["v"]
		if not ov.is_empty():
			audio.fade_gun(int(ov[0]), int(ov[1]), FADE)
	var at: = p.global_position
	_trails.append({"ref": weakref(p), "at": at, "v": [], "start": audio.now() + delay_of(at), 
		"end": -1.0})


func _tick_trails(now: float) -> void :
	for i in range(_trails.size() - 1, -1, -1):
		var t: Dictionary = _trails[i]
		var p = t["ref"].get_ref()
		var flying: = p != null and is_instance_valid(p) and (p as Node).is_inside_tree()
		if flying:
			var lv = p.get("live")
			if lv == null:
				lv = p.get("flying")
			flying = lv == null or bool(lv)
		var v: Array = t["v"]
		if flying:
			t["at"] = (p as Node3D).global_position
			if v.is_empty() and now >= float(t["start"]):
				var pick: = _pick(K.TRAIL, 400, [["trail", 0.0, 1.0]], 30.0)
				if not pick.is_empty():
					v = audio.play_gun(pick["stream"], t["at"], _capped(TRAIL_DB + _trim(pick, BLAST_LOUD), 
						t["at"], TRAIL_LAW, TRAIL_REF, -2.0), pow(2.0, _rng.randf_range(-1.0, 1.0) / 12.0), 7, 
						1.0, 0.0, TRAIL_LAW, TRAIL_REF)
					if not v.is_empty():
						audio.keep_gun(int(v[0]), int(v[1]), now + TRAIL_HOLD)
						t["v"] = v
						_stat["trail"] += 1
			elif not v.is_empty():
				audio.move_gun(int(v[0]), int(v[1]), t["at"])
		elif float(t["end"]) < 0.0:

			t["end"] = now + delay_of(t["at"])
		if float(t["end"]) >= 0.0 and now >= float(t["end"]):
			if not v.is_empty():
				audio.fade_gun(int(v[0]), int(v[1]), TRAIL_STOP)
			_trails.remove_at(i)





func incoming(at: Vector3, t_left: float, r: int) -> void :
	if not live() or no_incoming or t_left < MIN_LEFT:
		return
	if _h(at) > WHISTLE_RANGE + 200.0:
		return
	var spec: Dictionary = _round_spec(r)
	var pick: = _pick(K.WHISTLE, 200 + r, spec["src"], 150.0)
	if pick.is_empty():
		return
	var spread: = MORTAR_WHISTLE_PITCH if r == Round.MORTAR and not old_mix else WHISTLE_PITCH
	var rate: = pow(2.0, (float(pick["st"]) + _rng.randf_range( - spread, spread)) / 12.0)
	var now: float = audio.now()
	var end: = now + t_left + delay_of(at)
	var span: = (pick["stream"] as AudioStream).get_length() / rate
	var start: = end - span
	var from: = 0.0
	if start < now:
		from = (now - start) * rate
		start = now
		if end - now < MIN_LEFT:
			return
	_put(start, [Ev.WHISTLE, at, pick, rate, float(spec["db"]), from])


func _start_whistle(ev: Array) -> void :
	var at: Vector3 = ev[1]
	if _h(at) > WHISTLE_RANGE:
		return
	var pick: Dictionary = ev[2]
	var v: Array = audio.play_gun(pick["stream"], at, float(ev[4]) + _trim(pick, WHISTLE_LOUD), 
		float(ev[3]), 8, 1.0, 0.0, WHISTLE_LAW, WHISTLE_REF, float(ev[5]))
	_hold("whistle", v, WHISTLE_LIVE)
	_stat["whistle"] += 1
	total["whistle"] += 1



func _expected(at: Vector3, now: float) -> int:
	for i in range(_expect.size() - 1, -1, -1):
		var e: Array = _expect[i]
		if absf(now - float(e[0])) <= EXPECT_T\
		and Vector2(at.x - e[1].x, at.z - e[1].z).length() <= EXPECT_R:
			_expect.remove_at(i)
			return int(e[2])
	return -1







func radio_pick(kind: int, cls: int, d: float, k: int) -> AudioStream:
	if not live():
		return null
	if cls < Cls.GRENADE:
		cls = Cls.AIR_BOMB if kind == Game.Sfx.BOMB else Cls.SHELL
	var spec: Dictionary = _spec(cls)
	var pick: = _pick(K.BLAST, cls, spec["src"] + spec.get("far", _far_src(float(spec["st"]))), d, k)
	return pick.get("stream")




func tick() -> void :
	if not _loaded:
		if not _loading.is_empty():
			_poll_loads()
		return
	var now: float = audio.now()
	while not _due.is_empty() and float(_due[0][0]) <= now:
		var ev: Array = _due.pop_front()[1]
		match int(ev[0]):
			Ev.BLAST:
				_start_blast(ev)
			Ev.ECHO:
				_start_echo(ev)
			Ev.REPORT:
				_start_report(ev)
			Ev.WHISTLE:
				_start_whistle(ev)
			Ev.LAND:
				blast(ev[1], int(ev[2]))
			Ev.LET_GO:
				audio.fade_gun(int(ev[1]), int(ev[2]), LET_GO_FADE)
			Ev.RICO:
				_start_rico(ev)
			Ev.LOW:
				_start_low(ev)
	if not _expect.is_empty() and now - float(_expect[0][0]) > EXPECT_T * 3.0:
		_expect.pop_front()
	if not _trails.is_empty():
		_tick_trails(now)
	if test and now >= _test_at:
		_test()
	if audio.gunfire.log_stats and now - _stat_at >= 5.0:
		_stat_at = now
		print("[blast] 5s blast=%d mortar=%d report=%d whistle=%d echo=%d sub=%d low=%d water=%d bunker=%d rico=%d trail=%d due=%d expect=%d zoom=%.0f last=%s"
			%[_stat["blast"], _stat["mortar"], _stat["report"], _stat["whistle"], _stat["echo"], 
				_stat["sub"], _stat["low"], _stat["water"], _stat["bunker"], _stat["rico"], _stat["trail"], _due.size(), 
				_expect.size(), audio.zoom, str(last)])
		for key in _stat:
			_stat[key] = 0


func _put(t: float, ev: Array) -> void :
	var item: = [t, ev]
	var i: = _due.bsearch_custom(item, func(a, b): return float(a[0]) < float(b[0]), false)
	_due.insert(i, item)



func clear() -> void :
	_due.clear()
	_expect.clear()
	_live.clear()
	_trails.clear()



func pending() -> Array:
	return _due.duplicate()




func _test() -> void :
	var now: float = audio.now()
	_test_at = now + _rng.randf_range(1.8, 3.0)
	var a: = _rng.randf() * TAU
	var r: float = [25.0, 60.0, 140.0, 300.0, 650.0][_test_n % 5] * _rng.randf_range(0.8, 1.2)
	var at: Vector3 = audio.listener_at + Vector3(cos(a) * r, 0.0, sin(a) * r)
	at.y = 0.0
	var classes: = CLASSES.keys()
	match _test_n % 3:
		0:
			blast(at, int(classes[(_test_n / 3) % classes.size()]))
		1:


			var rr: = (_test_n / 3) % Round.size()
			_expect.append([now + 4.0, at, rr])
			incoming(at, 4.0, rr)
			_put(now + 4.0, [Ev.LAND, at, [Cls.HOWITZER, Cls.GRAD, Cls.TOS, Cls.GRENADE, 
				Cls.AIR_BOMB][rr]])
		2:
			report(at, (_test_n / 3) % Gun.size())
	_test_n += 1






func lod_distance(h: float) -> float:
	var hz: float = LOD_ZOOM_K * (audio.zoom if audio.zoom_audio else 33.0)
	return sqrt(h * h + hz * hz)




func delay_of(at: Vector3) -> float:
	var h: = _h(at)
	if audio.gunfire.far_delay:
		var hz: float = DELAY_ZOOM_K * (audio.zoom if audio.zoom_audio else 33.0)
		h = sqrt(h * h + hz * hz)
	return minf(float(audio.gunfire.delay_scale) * h / SOUND, DELAY_MAX)


func _h(at: Vector3) -> float:
	var l: Vector3 = audio.listener_at
	return Vector2(at.x - l.x, at.z - l.z).length()


func _far_src(st: float) -> Array:
	var out: Array = []
	for s in FAR_SRC:
		out.append([s[0], float(s[1]) + st, s[2]])
	return out


func _trim(pick: Dictionary, target: float) -> float:
	return clampf(target - float(pick["loud"]), - TRIM_MAX, TRIM_MAX)




func _capped(level: float, at: Vector3, law: float, ref: float, ceil: float) -> float:
	var d: float = audio.gun_distance(_h(at))
	var loss: = law * log(maxf(d, ref) / ref) / log(2.0)
	return minf(level, ceil + 1.0 + loss)





func _pick(kind: int, key: int, src: Array, d: float, k: = -1) -> Dictionary:
	if _cand_old != old_mix:

		_cand.clear()
		_cand_old = old_mix
	var b: = clampi(int(log(maxf(d, BIN0) / BIN0) / log(BIN_STEP)), 0, BINS - 1)
	var ck: = (kind * 512 + key + 64) * 64 + b
	var c: Array = _cand.get(ck, [])
	if c.is_empty():
		c = _candidates(kind, src, BIN0 * pow(BIN_STEP, b + 0.5))
		_cand[ck] = c
	var groups: Array = c[0]
	if groups.is_empty():
		return {}
	var cum: PackedFloat32Array = c[1]
	var gi: = 0
	if k >= 0:
		gi = k % groups.size()
	else:
		var r: = _rng.randf() * cum[cum.size() - 1]
		while gi < cum.size() - 1 and r > cum[gi]:
			gi += 1
	var g: Dictionary = groups[gi]
	var streams: Array = g["streams"]
	var i: = (k / 7) % streams.size() if k >= 0 else _draw(g)
	return {"stream": streams[i], "loud": (g["loud"] as PackedFloat32Array)[i], 
		"st": (c[2] as PackedFloat32Array)[gi], "ch": g["ch"], "dist": g["dist"], "fam": g["fam"], 
		"lowpk": (g["lowpk"] as PackedFloat32Array)[i]}





func _candidates(kind: int, src: Array, d: float) -> Array:
	var scored: Array = []




	for s in src:
		var upto: float = float(s[3]) if s.size() > 3 else INF
		for g: Dictionary in _groups:
			if String(g["fam"]) != String(s[0]) or float(g["dist"]) > upto:
				continue
			var cost: = W_DIST * absf(log(float(g["dist"]) / d)) - log(maxf(float(s[2]), 0.01))
			scored.append([cost, g, float(s[1])])
	scored.sort_custom( func(a, b): return a[0] < b[0])
	var groups: Array = []
	var cum: = PackedFloat32Array()
	var sts: = PackedFloat32Array()
	var total: = 0.0
	for i in mini(SHARE, scored.size()):
		total += exp( - (float(scored[i][0]) - float(scored[0][0])) * SHARE_FALL)\
		* sqrt(float((scored[i][1]["streams"] as Array).size()))
		groups.append(scored[i][1])
		cum.append(total)
		sts.append(float(scored[i][2]))
	return [groups, cum, sts]



func _draw(g: Dictionary) -> int:
	var n: int = (g["streams"] as Array).size()
	var order: PackedInt32Array = g["order"]
	var at: = int(g["next"])
	if at >= order.size():
		var prev: = order[order.size() - 1] if order.size() > 0 else -1
		order = PackedInt32Array(range(n))
		for i in range(n - 1, 0, -1):
			var j: = _rng.randi() % (i + 1)
			var t: = order[i]
			order[i] = order[j]
			order[j] = t
		if n > 1 and order[0] == prev:
			order[0] = order[1]
			order[1] = prev
		g["order"] = order
		at = 0
	g["next"] = at + 1
	return order[at]



func _hold(layer: String, v: Array, keep: int) -> void :
	var list: Array = _live.get(layer, [])
	var still: Array = []
	for x in list:
		if audio.gun_alive(x[0], x[1]):
			still.append(x)
	while still.size() >= keep:
		var o: Array = still.pop_front()
		audio.fade_gun(o[0], o[1], FADE)
	if not v.is_empty():
		still.append(v)
	_live[layer] = still


func _wet(at: Vector3) -> bool:
	var g = audio.game
	if g == null or not is_instance_valid(g):
		return false
	var arena = g.get("arena")
	if arena == null or not is_instance_valid(arena):
		return false
	var w = arena.get("water")
	return w != null and is_instance_valid(w) and w.wet(Vector2(at.x, at.z))



func loading() -> bool:
	for item in _loading:
		if ResourceLoader.load_threaded_get_status(item[0]) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return true
	return false


func _poll_loads() -> void :
	var still: Array = []
	var budget: = 64
	for item in _loading:
		if budget <= 0:
			still.append(item)
			continue
		budget -= 1
		var st: = ResourceLoader.load_threaded_get_status(item[0])
		if st == ResourceLoader.THREAD_LOAD_LOADED:
			(item[1]["streams"] as Array)[int(item[2])] = ResourceLoader.load_threaded_get(item[0]) as AudioStream
		elif st == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			still.append(item)
		else:
			push_warning("BlastSound: could not load %s" % item[0])
	_loading = still
	if not _loading.is_empty():
		return

	for g: Dictionary in _groups:
		var streams: Array = []
		var loud: = PackedFloat32Array()
		var lowpk: = PackedFloat32Array()
		for i in (g["streams"] as Array).size():
			if g["streams"][i] != null:
				streams.append(g["streams"][i])
				loud.append((g["loud"] as PackedFloat32Array)[i])
				lowpk.append((g["lowpk"] as PackedFloat32Array)[i])
		g["streams"] = streams
		g["loud"] = loud
		g["lowpk"] = lowpk
	_groups = _groups.filter( func(g): return not (g["streams"] as Array).is_empty())
	_loaded = _groups.any( func(g): return int(g["kind"]) == K.BLAST)
