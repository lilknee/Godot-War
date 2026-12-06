class_name HeavyGunLook
extends RefCounted






































































const GUNNER_LOOK: = preload("res://scripts/fx/gunner_look.gd")
const RIFLE_BASS: = preload("res://scripts/fx/rifle_bass.gd")

static var rate_on: bool = not (UserArgs.args.has("--oldnest") or UserArgs.args.has("--oldnestrate"))
static var look_on: bool = not (UserArgs.args.has("--oldnest") or UserArgs.args.has("--oldnestlook"))
static var sound_on: bool = not (UserArgs.args.has("--oldnest") or UserArgs.args.has("--oldnestsound"))


static var m60_on: bool = not UserArgs.args.has("--oldnest50")


static var glow_less: bool = not UserArgs.args.has("--oldnestglow")

static var lift_db: float = _arg("--nestbass=", 8.0)

static var _made_m60: = false
static var started: = 0



const INTERVAL: = 0.118
const BURST: = 6
const BREAK: = Vector2(0.85, 1.25)

const DAMAGE: = 100.0
const BELT: = 96

const REACH: = 135.0

const SPREAD: = 2.6

const SUPPRESS_R: = 9.5
const SUPPRESS_W: = 30.0


const TRACER: = Vector2(0.07, 3.2)
const TRACER_EVERY: = 2
const BRIGHT: = 1.35


const MUZZLE: = 3.4
const MUZZLE_ENERGY: = 11.0
const JET: = 0.46
const JET_TURN: = deg_to_rad(72.0)



const FLAME: = 0.7
const JET_SIZE: = 0.9
const LIGHT: = 2.4
static var flame: float = _arg("--nestflame=", FLAME)
static var jet_size: float = _arg("--nestjet=", JET_SIZE)
static var light: float = _arg("--nestlight=", LIGHT)

const SKIP_K: = 1.9
const SKIP_MAX: = 0.88
const SKIP_LEN: = Vector2(14.0, 38.0)
const SKIP_SCATTER: = 0.62
const SKIP_TAIL: = 0.8


const PITCH_ST: = -5.0
const RATE: = 0.7492
const DB: = 4.5
const BUS: = &"HeavyGun"
const SHELF_HZ: = 115.0
const SHELF_GAIN: = 2.8
const SHELF_RES: = 0.7
const DRIVE_KEEP_HZ: = 1800.0
const DRIVE_PRE_DB: = 5.0
const DRIVE_POST_DB: = -2.5




const M60_SRC: = "GUN Machine Gun M60 Ranch Field Burst 50m CSS5.wav"
const M60_BANK: = "res://Assets/Audio/heavy_gun/bank.json"
const M60_DIR: = "res://Assets/Audio/heavy_gun/"
const M60_FAM: = "m60ranch"
const M60_BORROW: = {"m60ranch": 0.0}






const M60_DB: = 11.5
const LIFT_DB: = 8.0
const M60_SHELF_HZ: = 170.0
const M60_KNEE: = 0.5
const M60_BUS: = &"HeavyGunM60"


static func _arg(flag: String, fallback: float) -> float:
	for a in UserArgs.args:
		if a.begins_with(flag):
			return float(a.substr(flag.length()))
	return fallback



static func arm(c: SoldierClass) -> void :
	if c == null:
		return
	c.heavy_gun = true
	if rate_on:
		c.fire_interval = INTERVAL
		c.damage = DAMAGE
		c.mag_size = BELT
		c.sight_range = REACH * SoldierClass.reach_scale
		c.spread = SPREAD
		c.suppress_radius = SUPPRESS_R
		c.suppression_weight = SUPPRESS_W
	if look_on:
		c.tracer_width = TRACER.x
		c.tracer_len = TRACER.y
		c.tracer_every = TRACER_EVERY
		c.muzzle_scale = MUZZLE

		c.muzzle_energy = light if glow_less else MUZZLE_ENERGY




static func flame_k(cls: SoldierClass) -> float:
	if cls == null or not cls.heavy_gun or not look_on or not glow_less or cls.muzzle_scale <= 0.0:
		return 1.0
	return flame / cls.muzzle_scale



static func is_its(cls: SoldierClass) -> bool:
	return cls != null and cls.heavy_gun




static func tracer(cls: SoldierClass, shooter: Soldier) -> Color:
	var s: = -1
	if shooter != null and is_instance_valid(shooter):
		s = GUNNER_LOOK.side_of(shooter)
	if s < 0:
		var c: = TracerLook.colour(cls.tracer_color, cls.tracer_burns)
		return Color(c.r * BRIGHT, c.g * BRIGHT, c.b * BRIGHT, 1.0)
	return TracerLook.side_colour(GUNNER_LOOK.TRACER[s], BRIGHT)



static func tail_k(shooter: Soldier) -> int:
	if shooter == null or not is_instance_valid(shooter) or TracerLook.old:
		return 0
	return GUNNER_LOOK.side_of(shooter) + 1




static func skip_more(usual: float) -> float:
	var want: = minf(usual * SKIP_K, SKIP_MAX)
	return clampf((want - usual) / maxf(1.0 - usual, 0.001), 0.0, 1.0)




static func jets(g: Game, at: Vector3, dir: Vector3, scale: float) -> void :
	var side: = dir.cross(Vector3.UP)
	if side.length_squared() < 0.0001:
		return
	side = side.normalized()
	var c: = cos(JET_TURN)
	var s: = sin(JET_TURN)

	var size: = jet_size if glow_less else scale * JET
	for sg: float in [-1.0, 1.0]:
		var jd: = (dir * c + side * (s * sg) + Vector3.UP * 0.12).normalized()
		g.gun_flash(at - dir * 0.1, jd, size, false, true)




static func skip(g: Game, at: Vector3, along: Vector3, normal: Vector3, cls: SoldierClass) -> void :
	var n: = normal
	if n.length_squared() < 0.001:
		n = Vector3.UP
	n = n.normalized()
	if n.dot(along) > 0.0:
		n = - n
	var mirror: = (along - 2.0 * n * n.dot(along)).normalized()
	var streaks: = 2 if randf() < 0.3 else 1
	for i in streaks:
		var dir: Vector3 = g._cone_dir(mirror, SKIP_SCATTER)
		dir = (dir + Vector3.DOWN * 0.16).normalized()
		var into: = dir.dot(n)
		if into < 0.12:
			dir = (dir + n * (0.12 - into) * 1.6).normalized()
		if absf(dir.y) > 0.93:
			var sideways: = Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0))
			if sideways.length_squared() < 0.0001:
				sideways = Vector3.RIGHT
			dir = (dir + sideways.normalized() * 0.42).normalized()
		var dist: = randf_range(SKIP_LEN.x, SKIP_LEN.y) * (1.0 if i == 0 else 0.45)
		g._lay_tracer(at + n * 0.05, at + dir * dist, cls.tracer_len * SKIP_TAIL, 
			cls.tracer_width * Game.RICOCHET_TRACER_WIDE, 
			Game.RICOCHET_TRACER_COL * Game.TRACER_GLOW * 0.8, 
			g._ricochet_flight_time(dist), true)




static func report_db() -> float:
	return 0.0 if m60_on else DB



static func report_rate() -> float:
	return 1.0 if m60_on else RATE





static func bus_for(at: Vector3) -> StringName:
	if TunnelSound.enabled and at.y < TunnelNet.BELOW_Y:
		return &""
	if m60_on:
		if not _made_m60:
			if AudioServer.get_bus_index(M60_BUS) < 0:
				_make_m60_bus()
			_made_m60 = true
		started += 1
		return M60_BUS
	if AudioServer.get_bus_index(BUS) < 0:
		_make_bus()
	return BUS



static func set_lift(db: float) -> void :
	lift_db = db
	var bus: = AudioServer.get_bus_index(M60_BUS)
	if bus >= 0 and AudioServer.get_bus_effect_count(bus) > 0:
		(AudioServer.get_bus_effect(bus, 0) as AudioEffectFilter).gain = SoundKeeper.ok(RIFLE_BASS.gain_for(maxf(db, 0.0)), 1.0)


static func _make_m60_bus() -> void :


	var send: = MenuMusic.sfx_bus()
	var i: = AudioServer.bus_count
	SoundLevels.new_bus(i, M60_BUS, send)

	AudioServer.set_bus_volume_db(i, M60_DB)
	var shelf: = AudioEffectLowShelfFilter.new()
	shelf.cutoff_hz = M60_SHELF_HZ
	shelf.resonance = M60_KNEE
	shelf.db = AudioEffectFilter.FILTER_12DB

	shelf.gain = RIFLE_BASS.gain_for(maxf(lift_db, 0.0))
	AudioServer.add_bus_effect(i, shelf)



static func summary() -> String:
	return "report %s, %+.1f dB over its take, lift %+.1f dB under %d Hz (%d reports on its bus); flame %.2f, jets %.2f, light %.1f%s" % [
		"the M60 (%s)" % M60_FAM if m60_on else "the .50 (--oldnest50)", M60_DB if m60_on else DB, lift_db if m60_on else 0.0, 
		int(M60_SHELF_HZ), started, flame if glow_less else MUZZLE, jet_size if glow_less else MUZZLE * JET, 
		light if glow_less else MUZZLE_ENERGY, "" if glow_less else " (--oldnestglow)"]


static func _make_bus() -> void :
	var send: = MenuMusic.sfx_bus()
	var i: = AudioServer.bus_count
	SoundLevels.new_bus(i, BUS, send)
	var shelf: = AudioEffectLowShelfFilter.new()
	shelf.cutoff_hz = SHELF_HZ
	shelf.gain = SHELF_GAIN
	shelf.resonance = SHELF_RES
	shelf.db = AudioEffectFilter.FILTER_12DB
	AudioServer.add_bus_effect(i, shelf)
	var drive: = AudioEffectDistortion.new()
	drive.mode = AudioEffectDistortion.MODE_OVERDRIVE
	drive.keep_hf_hz = DRIVE_KEEP_HZ
	drive.pre_gain = DRIVE_PRE_DB
	drive.post_gain = DRIVE_POST_DB
	AudioServer.add_bus_effect(i, drive)
