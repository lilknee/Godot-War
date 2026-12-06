class_name MeadowAmbience
extends Node










































































const PATHS: = [
	"res://Assets/Audio/ambience/meadow_0.ogg", 
	"res://Assets/Audio/ambience/meadow_1.ogg", 
]


const BEDS: = {
	MatchConfig.Style.PROTOTYPE: [0, 1], 
	MatchConfig.Style.DESERT: [0, 1], 
	MatchConfig.Style.GRASS: [0, 1], 
	MatchConfig.Style.SNOW: [0, 1], 
}
const BUS: = &"Meadow"



const FULL_DB: = -9.0

const NEAR_M: = 3.0

const ARM: = 1.4


const NEAR_SHARE: = 0.5



const HANDOVER_M: = 85.0

const FAR_HZ: = 5500.0
const OPEN_HZ: = 20500.0

const SWELL_S: = 2.5


const LEAVE_S: = 0.22


const EASE: = 5.0


const STEP_MAX: = 1.0 / 30.0

const SILENT: = 0.004


static var enabled: = not UserArgs.args.has("--nomeadow")



var close_zoom: = 8.0
var full_zoom: = 176.0

var live: = false

var below: = false

var want_frac: = 1.0
var now_frac: = 1.0

var swell: = 0.0

var _players: Array[AudioStreamPlayer] = []
var _streams: Array[AudioStream] = []
var _lp: AudioEffectLowPassFilter = null
var _rng: = RandomNumberGenerator.new()


var _leaving: Tween = null






static func bus() -> StringName:
	var sfx: = MenuMusic.sfx_bus()
	if AudioServer.get_bus_index(BUS) < 0:
		var i: = AudioServer.bus_count
		SoundLevels.new_bus(i, BUS, sfx)
		var lp: = AudioEffectLowPassFilter.new()
		lp.cutoff_hz = OPEN_HZ
		lp.resonance = 0.5
		lp.db = AudioEffectFilter.FILTER_6DB
		AudioServer.add_bus_effect(i, lp)
	return BUS


func _ready() -> void :


	_rng.randomize()
	set_process(false)
	if not enabled:
		return
	bus()
	var i: = AudioServer.get_bus_index(BUS)
	_lp = AudioServer.get_bus_effect(i, 0) as AudioEffectLowPassFilter
	for k in PATHS.size():
		var p: = AudioStreamPlayer.new()
		p.name = "Meadow%d" % k
		p.bus = BUS
		p.volume_db = -80.0
		add_child(p)
		_players.append(p)






func start_match(c: MatchConfig) -> void :
	live = enabled and c != null and not c.backdrop
	var bed: Array[AudioStream] = []
	if live:
		for k: int in BEDS.get(c.style, []):
			var path: String = PATHS[k]
			if not ResourceLoader.exists(path):
				push_warning("[meadow] missing " + path)
				continue
			var s: = load(path) as AudioStream
			if s is AudioStreamOggVorbis:
				(s as AudioStreamOggVorbis).loop = true
			bed.append(s)
	set_process(false)
	if _leaving != null and _leaving.is_valid():
		_leaving.kill()
	_leaving = null
	if not is_playing():
		_take(bed)
		return
	_leaving = create_tween().set_parallel()
	for p in _players:
		if p.playing:
			_leaving.tween_property(p, "volume_db", -80.0, LEAVE_S)
	_leaving.chain().tween_callback(_take.bind(bed))



func _take(bed: Array[AudioStream]) -> void :
	_leaving = null
	_stop()
	_streams = bed
	for k in _players.size():
		_players[k].stream = _streams[k] if k < _streams.size() else null

	now_frac = maxf(want_frac, zoom_frac(HANDOVER_M, close_zoom, full_zoom))
	if live and not _streams.is_empty()\
	and gain(frac_zoom(want_frac, close_zoom, full_zoom), close_zoom) > SILENT:
		set_process(true)




func set_zoom(cam_zoom: float) -> void :
	want_frac = zoom_frac(cam_zoom, close_zoom, full_zoom)
	if not live or _streams.is_empty() or _leaving != null:
		return

	var quiet: = zoom_frac(HANDOVER_M, close_zoom, full_zoom)
	if want_frac >= quiet and now_frac >= quiet and not is_playing():
		now_frac = want_frac
		return
	if want_frac != now_frac or is_playing():
		set_process(true)




func set_below(on: bool) -> void :
	below = on
	if live and not _streams.is_empty() and _leaving == null:
		set_process(true)




static func zoom_frac(cam_zoom: float, zmin: float, zmax: float) -> float:
	return clampf(log(maxf(cam_zoom, zmin) / zmin) / log(maxf(zmax, zmin * 1.01) / zmin), 0.0, 4.0)



static func frac_zoom(frac: float, zmin: float, zmax: float) -> float:
	return zmin * pow(maxf(zmax, zmin * 1.01) / zmin, frac)



static func distance(z: float, zmin: float) -> float:
	return NEAR_M + ARM * maxf(z - zmin, 0.0)





static func gain(z: float, zmin: float) -> float:
	if z >= HANDOVER_M:
		return 0.0
	var r: = NEAR_M / distance(z, zmin)
	return sqrt(NEAR_SHARE * r * r + (1.0 - NEAR_SHARE) * r) * handover(z)





static func handover(z: float) -> float:
	var start: = WindAmbience.QUIET_ZOOM
	var t: = clampf(log(maxf(z, start) / start) / log(HANDOVER_M / start), 0.0, 1.0)
	return 1.0 - t * t * (3.0 - 2.0 * t)




static func corner_hz(z: float, zmin: float) -> float:
	var extra: = distance(z, zmin) - NEAR_M
	if extra <= 0.0:
		return OPEN_HZ
	var ref: = distance(WindAmbience.QUIET_ZOOM, zmin) - NEAR_M
	return clampf(FAR_HZ * sqrt(ref / extra), 1000.0, OPEN_HZ)


func is_playing() -> bool:
	for p in _players:
		if p.playing:
			return true
	return false


func level_db() -> float:
	return _players[0].volume_db if not _players.is_empty() else -80.0


func corner() -> float:
	return _lp.cutoff_hz if _lp != null else OPEN_HZ



func positions() -> PackedFloat32Array:
	var out: = PackedFloat32Array()
	for p in _players:
		out.append(p.get_playback_position() if p.playing else -1.0)
	return out


func _start() -> void :
	swell = 0.0
	for k in _streams.size():
		var p: = _players[k]
		p.volume_db = -80.0

		p.play(_rng.randf() * maxf(_streams[k].get_length() - 0.1, 0.0))


func _stop() -> void :
	for p in _players:
		if p.playing:
			p.stop()
		p.volume_db = -80.0
	swell = 0.0


func _process(delta: float) -> void :
	if _leaving != null:
		set_process(false)
		return
	var d: = minf(delta, STEP_MAX)
	now_frac = lerpf(now_frac, want_frac, 1.0 - exp( - EASE * d))
	if absf(now_frac - want_frac) < 0.0005:
		now_frac = want_frac
	var on: = live and not below and not _streams.is_empty()
	var z: = frac_zoom(now_frac, close_zoom, full_zoom)
	var g: = gain(z, close_zoom)
	if not is_playing():

		if not on or gain(frac_zoom(want_frac, close_zoom, full_zoom), close_zoom) <= SILENT:
			now_frac = want_frac
			set_process(false)
			return

		if g <= SILENT:
			return
		_start()
	swell = move_toward(swell, 1.0 if on else 0.0, d / SWELL_S)


	if g <= SILENT or ( not on and swell <= 0.0):
		_stop()
		return
	var amp: = g * smoothstep(0.0, 1.0, swell)
	var db: = FULL_DB + linear_to_db(maxf(amp, 1e-05))
	for k in _streams.size():
		_players[k].volume_db = db
	if _lp != null:
		_lp.cutoff_hz = SoundKeeper.ok(corner_hz(z, close_zoom), OPEN_HZ)
	if now_frac == want_frac and swell == (1.0 if on else 0.0):
		set_process(false)
