class_name CrackAir
extends RefCounted









































const FROM_ZOOM: = 33.0

const CUT_PCT: = 15.0



const CUT_HZ: = 3000.0

const THUMP_DB: = 3.0
const THUMP_HZ: = 200.0

const KNEE: = 0.5
const BUS: = &"CrackAir"

const STEP: = 0.0025

static var air_on: bool = not UserArgs.args.has("--nocrackair")
static var thump_on: bool = not UserArgs.args.has("--nocrackthump")
static var cut_pct: float = _arg("--crackair=", CUT_PCT)
static var thump_db: float = _arg("--crackthump=", THUMP_DB)

static var _made: = false
static var _w: = -1.0

static var started: = 0


static func _arg(flag: String, fallback: float) -> float:
	for a in UserArgs.args:
		if a.begins_with(flag):
			return float(a.substr(flag.length()))
	return fallback



static func weight(zoom: float) -> float:
	return clampf((zoom - FROM_ZOOM) / (Game.ZOOM_MAX - FROM_ZOOM), 0.0, 1.0)



static func top_level(w: float) -> float:
	return 1.0 - clampf(cut_pct, 0.0, 90.0) / 100.0 * w if air_on else 1.0



static func low_level(w: float) -> float:
	return db_to_linear(thump_db * w) if thump_on else 1.0





static func bus_for(at: Vector3, zoom: float) -> StringName:
	if zoom <= FROM_ZOOM or not (air_on or thump_on):
		return &""
	if TunnelSound.enabled and at.y < TunnelNet.BELOW_Y:
		return &""




	var w: = weight(zoom)
	if not _made:
		if AudioServer.get_bus_index(BUS) < 0:
			_make_bus()
		_made = true
		_put(w)
	elif absf(w - _w) >= STEP:
		_put(w)
	started += 1
	return BUS




static func tick(zoom: float) -> void :
	if not _made:
		return
	var w: = weight(zoom)
	if absf(w - _w) < STEP:
		return
	_put(w)




static func refresh() -> void :
	_w = -1.0



static func _put(w: float) -> void :
	var bus: = AudioServer.get_bus_index(BUS)
	if bus < 0 or AudioServer.get_bus_effect_count(bus) < 2:
		_made = false
		return
	_w = w
	_shelf_to(AudioServer.get_bus_effect(bus, 0) as AudioEffectFilter, top_level(w))
	_shelf_to(AudioServer.get_bus_effect(bus, 1) as AudioEffectFilter, low_level(w))



static func _shelf_to(shelf: AudioEffectFilter, level: float) -> void :
	if shelf != null:
		shelf.gain = SoundKeeper.ok(sqrt(maxf(level, 0.01)), 1.0)


static func _make_bus() -> void :


	var send: = MenuMusic.sfx_bus()
	var i: = AudioServer.bus_count
	SoundLevels.new_bus(i, BUS, send)
	var air: = AudioEffectHighShelfFilter.new()
	air.cutoff_hz = CUT_HZ
	air.resonance = KNEE
	air.db = AudioEffectFilter.FILTER_6DB
	air.gain = 1.0
	AudioServer.add_bus_effect(i, air)
	var thump: = AudioEffectLowShelfFilter.new()
	thump.cutoff_hz = THUMP_HZ
	thump.resonance = KNEE
	thump.db = AudioEffectFilter.FILTER_6DB
	thump.gain = 1.0
	AudioServer.add_bus_effect(i, thump)
	_made = true
	_w = -1.0



static func summary(zoom: float) -> String:
	var w: = weight(zoom)
	return "zoom=%.0f weight=%.2f top=%.2f dB (from %d Hz) low=%+.2f dB (under %d Hz) on its bus=%d" % [zoom, w, 
		linear_to_db(top_level(w)), int(CUT_HZ), linear_to_db(low_level(w)), int(THUMP_HZ), started]
