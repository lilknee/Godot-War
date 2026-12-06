class_name SoundLevels
extends RefCounted















































const EFFECTS_BUS: = &"Effects"
const MUSIC_BUS: = &"Music"
const DEFAULT: = 1.0






const SHOUTS_BUS: = &"Shouts"
const SHOUTS_DEFAULT: = 0.5




const HQ_BUS: = &"HqVoice"
const HQ_DEFAULT: = 0.75


static var master: = DEFAULT
static var effects: = DEFAULT
static var music: = DEFAULT
static var shouts: = SHOUTS_DEFAULT
static var hq: = HQ_DEFAULT




static func setup() -> void :
	effects_bus()
	music_bus()
	set_master(master)
	set_effects(effects)
	set_music(music)
	set_shouts(shouts)
	set_hq(hq)



static func effects_bus() -> StringName:
	if AudioServer.get_bus_index(EFFECTS_BUS) < 0:
		_make(EFFECTS_BUS)
		_apply(EFFECTS_BUS, effects)

		for feeder: StringName in [MenuMusic.SFX_BUS, TunnelSound.BUS]:
			var i: = AudioServer.get_bus_index(feeder)
			if i > 0:
				resend(i, EFFECTS_BUS)
	return EFFECTS_BUS



static func music_bus() -> StringName:
	if AudioServer.get_bus_index(MUSIC_BUS) < 0:
		_make(MUSIC_BUS)
		_apply(MUSIC_BUS, music)
	return MUSIC_BUS


static func _make(n: StringName) -> void :
	new_bus(1, n, &"Master")










static var old_bus_lock: = UserArgs.args.has("--oldbuslock")




static func new_bus(at: int, n: StringName, send: StringName) -> int:
	if not old_bus_lock:
		AudioServer.lock()
	AudioServer.add_bus(at)
	AudioServer.set_bus_name(at, String(n))
	AudioServer.set_bus_send(at, send)
	if not old_bus_lock:
		AudioServer.unlock()
	return at



static func resend(i: int, send: StringName) -> void :
	if not old_bus_lock:
		AudioServer.lock()
	AudioServer.set_bus_send(i, send)
	if not old_bus_lock:
		AudioServer.unlock()



static func level_db(v: float) -> float:
	return linear_to_db(maxf(v, 0.0001))


static func set_master(v: float) -> void :
	master = clampf(v, 0.0, 1.0)
	_apply(&"Master", master)


static func set_effects(v: float) -> void :
	effects = clampf(v, 0.0, 1.0)
	_apply(effects_bus(), effects)


static func set_music(v: float) -> void :
	music = clampf(v, 0.0, 1.0)
	_apply(music_bus(), music)



static func set_shouts(v: float) -> void :
	shouts = clampf(v, 0.0, 1.0)
	_apply(SHOUTS_BUS, shouts)



static func set_hq(v: float) -> void :
	hq = clampf(v, 0.0, 1.0)
	_apply(HQ_BUS, hq)



static func _apply(bus: StringName, v: float) -> void :
	var i: = AudioServer.get_bus_index(bus)
	if i < 0:
		return
	AudioServer.set_bus_volume_db(i, level_db(v))
	AudioServer.set_bus_mute(i, v <= 0.0)






static func read(prefs: ConfigFile, old: ConfigFile = null) -> void :
	if prefs.has_section_key("audio", "master"):
		set_master(float(prefs.get_value("audio", "master", 100)) / 100.0)
	elif old != null and String(old.get_value("audio", "sound", "ON")) == "OFF":
		set_master(0.0)
	if prefs.has_section_key("audio", "effects"):
		set_effects(float(prefs.get_value("audio", "effects", 100)) / 100.0)
	if prefs.has_section_key("audio", "music"):
		set_music(float(prefs.get_value("audio", "music", 100)) / 100.0)
	elif old != null and String(old.get_value("audio", "music", "ON")) == "OFF":
		set_music(0.0)
	if prefs.has_section_key("audio", "shouts"):
		set_shouts(float(prefs.get_value("audio", "shouts", 50)) / 100.0)
	if prefs.has_section_key("audio", "hq"):
		set_hq(float(prefs.get_value("audio", "hq", 75)) / 100.0)
