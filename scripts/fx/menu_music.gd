class_name MenuMusic
extends Node




























































const SOUNDTRACK: = "res://Assets/Audio/music/defilade_soundtrack.ogg"

const PATH: = "res://Assets/Audio/music/menu_theme.ogg"

const TRACKS: Array[String] = [SOUNDTRACK, PATH]

const GAP: = 2.0


const HOLD_MAX_MS: = 30000

const LEVEL_DB: = 2.5


const SFX_BUS: = &"SFX"
const DUCK_DB: = -10.0

static var enabled: = true
static var level_db: = LEVEL_DB

static var old_music: = UserArgs.args.has("--oldmenumusic")
static var old_start: = UserArgs.args.has("--oldmusicstart")








static var old_boot_note: = UserArgs.args.has("--oldbootnote")
var _boot_owed: = false
static var wind_on: = not UserArgs.args.has("--nomenuwind")

const WIND_DB: = WindAmbience.FULL_DB



const FADE_IN: = 2.5
const FADE_OUT: = 1.4

const STEP_MAX: = 1.0 / 30.0



var hold: = Callable()

var track: = 0


var started_us: = 0

var _p: AudioStreamPlayer = null

var _amp: = 0.0
var _want: = 0.0
var _fade: = FADE_IN
var _warned: = {}

var _held_since: = 0

var _between: = false

var _run: = 0

var _w: AudioStreamPlayer = null
var _wamp: = 0.0
var _wwant: = 0.0
var _wfade: = FADE_IN


var _rng: = RandomNumberGenerator.new()

var _wind_path: = ""

var _fetching: = {}






var _owe_track: = -1
var _owe_amp: = -1.0
var _owe_wind: = false
var _owe_wamp: = -1.0


func _ready() -> void :


	process_mode = Node.PROCESS_MODE_ALWAYS
	_p = AudioStreamPlayer.new()
	_p.name = "Theme"

	_p.bus = SoundLevels.music_bus()
	add_child(_p)
	_p.finished.connect(_on_finished)
	_rng.randomize()
	_w = AudioStreamPlayer.new()
	_w.name = "Wind"
	_w.bus = SoundLevels.effects_bus()
	add_child(_w)
	set_process(false)










func play(fade: = true) -> void :
	if _p == null:
		return
	var music: = enabled
	var wind: = wind_on and _picture_up()
	if not music and not wind:
		return
	if music:
		_want = 1.0
		_fade = FADE_IN
	if wind:
		_wwant = 1.0
		_wfade = FADE_IN
	var music_starts: = music and not (_p.playing or _between or _owe_track >= 0)
	var wind_starts: = wind and not (_w.playing or _owe_wind)


	if music_starts:
		_prefetch(_order()[0])
	if wind_starts:
		if _wind_path == "":
			_deal_wind()
		_prefetch(_wind_path)
	if not (music_starts or wind_starts):
		set_process(true)
		return
	if _held_since > 0:
		return
	if not old_start and hold.is_valid() and bool(hold.call()):
		_held_since = Time.get_ticks_msec()
		set_process(true)
		return
	_begin(fade)





func _begin(fade: bool) -> void :

	if not old_boot_note and Engine.get_process_frames() == 0 and is_inside_tree():
		if not _boot_owed:
			_boot_owed = true
			get_tree().process_frame.connect( func() -> void :
				_boot_owed = false
				if is_instance_valid(self):
					_begin(fade), CONNECT_ONE_SHOT)
		return
	if _want > 0.0 and enabled and not (_p.playing or _between) and _owe_track < 0:
		_start(0, 0.0 if fade else 1.0)
	if _wwant > 0.0 and wind_on and not _w.playing and not _owe_wind:
		_start_wind(0.0 if fade else 1.0)
	_volume()
	_wind_volume()
	_duck()
	set_process(true)






func stop(keep_wind: = false) -> void :
	_want = 0.0
	_fade = FADE_OUT
	_owe_track = -1
	if not keep_wind:
		_wwant = 0.0
		_wfade = FADE_OUT
		_owe_wind = false
		_held_since = 0
	if _p != null and (_p.playing or _amp > 0.0 or _w.playing or _wamp > 0.0 or _held_since > 0):
		set_process(true)



func is_playing() -> bool:
	return _p != null and _want > 0.0 and (_p.playing or _between or _held_since > 0 or _owe_track >= 0)



func wind_playing() -> bool:
	return _w != null and _wwant > 0.0 and (_w.playing or _held_since > 0 or _owe_wind)



func _picture_up() -> bool:
	var g: = get_parent()
	return g != null and g.get_node_or_null(^"MenuPicture") != null


func _deal_wind() -> void :
	var paths: Array = WindAmbience.PATHS
	_wind_path = paths[_rng.randi() % paths.size()]




func _start_wind(amp: = -1.0) -> void :
	if _wind_path == "":
		_deal_wind()
	if not _in_memory(_wind_path):
		_owe_wind = true
		_owe_wamp = amp
		set_process(true)
		return
	_owe_wind = false
	var s: = _stream(_wind_path)

	_wind_path = ""
	if s == null:
		return
	if s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = true
	if amp >= 0.0:
		_wamp = amp
	_w.stream = s
	_wind_volume()
	_w.play(_rng.randf() * maxf(s.get_length() - 1.0, 0.0))




func _in_memory(path: String) -> bool:
	if not ResourceLoader.exists(path) or ResourceLoader.has_cached(path):
		return true
	if not _fetching.has(path):
		_prefetch(path)
		if not _fetching.has(path):

			return true
	return ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_IN_PROGRESS



static func _order() -> Array[String]:
	if old_music:
		return [PATH]
	return TRACKS



func _stream(path: String) -> AudioStream:
	if not ResourceLoader.exists(path):
		if not _warned.has(path):
			push_warning("[music] %s is missing" % path)
			_warned[path] = true
		return null
	var s: AudioStream = null
	if _fetching.has(path):
		_fetching.erase(path)

		s = ResourceLoader.load_threaded_get(path) as AudioStream
	if s == null:
		s = load(path) as AudioStream
	if s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = old_music
	return s




func _prefetch(path: String) -> void :
	if _fetching.has(path) or ResourceLoader.has_cached(path) or not ResourceLoader.exists(path):
		return
	if ResourceLoader.load_threaded_request(path, "AudioStream") == OK:
		_fetching[path] = true




func _start(i: int, amp: = -1.0, tries: = 0) -> void :
	var order: = _order()
	var at: = i % order.size()
	if not _in_memory(order[at]):
		_owe_track = at
		_owe_amp = amp
		set_process(true)
		return
	_owe_track = -1
	var s: = _stream(order[at])
	if s == null:

		if tries + 1 < order.size():
			_start(at + 1, amp, tries + 1)
		return
	track = at
	if amp >= 0.0:
		_amp = amp
	_run += 1
	_between = false
	_p.stream = s
	_volume()
	_p.play()
	started_us = Time.get_ticks_usec()

	if order.size() > 1:
		_prefetch(order[(track + 1) % order.size()])



func _on_finished() -> void :
	if _want <= 0.0 or not enabled:
		return
	_between = true
	get_tree().create_timer(GAP, true, false, true).timeout.connect(_next.bind(_run))


func _next(run: int) -> void :
	if run != _run or not _between:
		return
	_between = false
	if _want <= 0.0 or not enabled:
		return
	_start(track + 1)








static func sfx_bus() -> StringName:
	if AudioServer.get_bus_index(SFX_BUS) < 0:
		var send: = SoundLevels.effects_bus()
		var i: = AudioServer.bus_count
		SoundLevels.new_bus(i, SFX_BUS, send)
	return SFX_BUS






func reduck() -> void :
	if _amp > 0.0:
		_duck()






func _duck() -> void :
	var depth: = DUCK_DB * SoundLevels.music
	var duck: = linear_to_db(lerpf(1.0, db_to_linear(depth), clampf(_amp, 0.0, 1.0)))
	var i: = AudioServer.get_bus_index(SFX_BUS)
	if i >= 0:
		AudioServer.set_bus_volume_db(i, duck)



	var t: = AudioServer.get_bus_index(TunnelSound.BUS)
	if t >= 0:
		AudioServer.set_bus_volume_db(t, TunnelSound.base_db(TunnelSound.view_below) + duck)





static func duck_tunnel() -> void :
	var t: = AudioServer.get_bus_index(TunnelSound.BUS)
	if t < 0:
		return
	var i: = AudioServer.get_bus_index(SFX_BUS)
	var duck: = AudioServer.get_bus_volume_db(i) if i >= 0 else 0.0
	AudioServer.set_bus_volume_db(t, TunnelSound.base_db(TunnelSound.view_below) + duck)




func _volume() -> void :
	_p.volume_db = linear_to_db(maxf(_amp * _amp, 0.0001)) + level_db



func _wind_volume() -> void :
	_w.volume_db = linear_to_db(maxf(_wamp * _wamp, 0.0001)) + WIND_DB


func _process(delta: float) -> void :
	if _held_since > 0:
		var waited: = Time.get_ticks_msec() - _held_since
		var wanted: = (_want > 0.0 and enabled) or (_wwant > 0.0 and wind_on)
		if wanted and hold.is_valid() and bool(hold.call()) and waited < HOLD_MAX_MS:
			return
		_held_since = 0
		if wanted:
			print("[music] first note %d ms after it was asked for: the sound banks %s" % [waited, 
				"still loading" if waited >= HOLD_MAX_MS else "in"])
			_begin(true)

	if _owe_track >= 0 and _want > 0.0 and enabled:
		_start(_owe_track, 0.0 if _owe_amp >= 0.0 else -1.0)
	if _owe_wind and _wwant > 0.0 and wind_on:
		_start_wind(0.0 if _owe_wamp >= 0.0 else -1.0)
	var step: = minf(delta, STEP_MAX)
	_amp = move_toward(_amp, _want, step / maxf(_fade, 0.01))
	_wamp = move_toward(_wamp, _wwant, step / maxf(_wfade, 0.01))
	_volume()
	_wind_volume()
	_duck()
	if _want <= 0.0 and _amp <= 0.0:
		if _p.playing:
			_p.stop()
		_between = false
	if _wwant <= 0.0 and _wamp <= 0.0 and _w.playing:
		_w.stop()
	if _amp == _want and _wamp == _wwant and _owe_track < 0 and not _owe_wind:
		set_process(false)
