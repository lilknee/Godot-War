class_name RifleBass
extends RefCounted
































const LIFT_DB: = 8.0

const SHELF_HZ: = 170.0

const KNEE: = 0.5
const BUS: = &"RifleBass"

static var on: bool = not UserArgs.args.has("--noriflebass")
static var lift_db: float = _arg("--riflebass=", LIFT_DB)

static var _made: = false

static var started: = 0


static func _arg(flag: String, fallback: float) -> float:
	for a in UserArgs.args:
		if a.begins_with(flag):
			return float(a.substr(flag.length()))
	return fallback





static func gain_for(db: float) -> float:
	return clampf(pow(db_to_linear(db), 0.75), 0.0, 4.0)





static func bus_for(at: Vector3) -> StringName:
	if not on or lift_db <= 0.0:
		return &""
	if TunnelSound.enabled and at.y < TunnelNet.BELOW_Y:
		return &""
	if not _made:
		if AudioServer.get_bus_index(BUS) < 0:
			_make_bus()
		_made = true
	started += 1
	return BUS



static func set_lift(db: float) -> void :
	lift_db = db
	var bus: = AudioServer.get_bus_index(BUS)
	if bus >= 0 and AudioServer.get_bus_effect_count(bus) > 0:
		(AudioServer.get_bus_effect(bus, 0) as AudioEffectFilter).gain = gain_for(maxf(db, 0.0))


static func _make_bus() -> void :


	var send: = MenuMusic.sfx_bus()
	var i: = AudioServer.bus_count
	SoundLevels.new_bus(i, BUS, send)
	var shelf: = AudioEffectLowShelfFilter.new()
	shelf.cutoff_hz = SHELF_HZ
	shelf.resonance = KNEE
	shelf.db = AudioEffectFilter.FILTER_12DB
	shelf.gain = gain_for(maxf(lift_db, 0.0))
	AudioServer.add_bus_effect(i, shelf)



static func summary() -> String:
	return "lift=%+.1f dB under %d Hz (gain %.3f) %s, reports on its bus=%d" % [lift_db, int(SHELF_HZ), 
		gain_for(maxf(lift_db, 0.0)), "on" if on else "OFF (--noriflebass)", started]
