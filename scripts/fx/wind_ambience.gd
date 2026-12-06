class_name WindAmbience
extends Node



































const PATHS: = [
	"res://Assets/Audio/ambience/wind_0.ogg", 
	"res://Assets/Audio/ambience/wind_1.ogg", 
]




const QUIET_ZOOM: = 50.0

const FULL_DB: = -6.0

const EASE: = 2.5


const STEP_MAX: = 1.0 / 30.0

const SILENT: = 0.004
const PREF: = "user://ambience.cfg"


static var enabled: = not UserArgs.args.has("--nowindsound")

static var last_pick: = -1
static var _pref_read: = false


var full_zoom: = 176.0

var pick: = -1

var want: = 0.0

var amp: = 0.0

var live: = false

var _player: AudioStreamPlayer = null
var _resume: = 0.0
var _rng: = RandomNumberGenerator.new()


func _ready() -> void :


	_rng.randomize()
	_player = AudioStreamPlayer.new()
	_player.name = "Wind"
	_player.bus = MenuMusic.sfx_bus()
	_player.volume_db = -80.0
	add_child(_player)
	set_process(false)




func start_match(backdrop: bool) -> void :
	if backdrop or not enabled:
		live = false
		set_process(true)
		return
	pick = next_pick(PATHS.size())
	var path: String = PATHS[pick]
	if not ResourceLoader.exists(path):
		push_warning("[wind] missing " + path)
		live = false
		return
	var s: = load(path) as AudioStream
	if s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = true
	if _player.playing:
		_player.stop()
	_player.stream = s

	_resume = _rng.randf() * maxf(s.get_length() - 1.0, 0.0) if s != null else 0.0
	amp = 0.0
	live = true
	set_process(true)




func set_zoom(cam_zoom: float) -> void :
	want = zoom_level(cam_zoom, full_zoom)
	if live and not is_equal_approx(want, amp):
		set_process(true)



static func zoom_level(cam_zoom: float, full: float) -> float:
	var z: = maxf(cam_zoom, 0.01)
	var t: = clampf(log(z / QUIET_ZOOM) / log(maxf(full, QUIET_ZOOM + 1.0) / QUIET_ZOOM), 
		0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)



static func next_pick(count: int) -> int:
	if not _pref_read:
		_pref_read = true
		var cf: = ConfigFile.new()
		if PlainVar.load_config(cf, PREF) == OK:
			last_pick = int(cf.get_value("wind", "last", -1))
	var n: = maxi(count, 1)



	var p: = (last_pick + 1) % n if last_pick >= 0\
	else int(Time.get_ticks_usec() % n)
	last_pick = p

	if DisplayServer.get_name() != "headless":
		var cf: = ConfigFile.new()
		PlainVar.load_config(cf, PREF)
		cf.set_value("wind", "last", p)
		cf.save(PREF)
	return p


func level_db() -> float:
	return _player.volume_db if _player != null else -80.0


func is_playing() -> bool:
	return _player != null and _player.playing


func _process(delta: float) -> void :
	var target: = want if live else 0.0
	var d: = minf(delta, STEP_MAX)
	amp = lerpf(amp, target, 1.0 - exp( - EASE * d))
	if absf(amp - target) < 0.002:
		amp = target
	if amp <= SILENT:
		if _player.playing:
			_resume = _player.get_playback_position()
			_player.stop()
		_player.volume_db = -80.0
		if target <= SILENT:
			amp = 0.0
			set_process(false)
		return
	_player.volume_db = FULL_DB + linear_to_db(amp)
	if not _player.playing and _player.stream != null:
		_player.play(_resume)
	if amp == target:
		set_process(false)
