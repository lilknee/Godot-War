class_name TunnelSound
extends Node









































const BUS: = &"Tunnel"
const CAVE: = "res://Assets/Audio/ambience/cave_0.mp3"

const CAVE_DB: = -9.0
const CAVE_FADE: = 1.4

const ROOM: = 0.58
const DAMPING: = 0.62
const WET: = 0.3
const DRY: = 0.86
const PREDELAY_MS: = 16.0
const SPREAD: = 0.75
const HIPASS: = 0.18


const ABOVE_DB: = -11.0
const ABOVE_LOWPASS_HZ: = 520.0
const STEP_MAX: = 1.0 / 30.0

static var enabled: = not UserArgs.args.has("--nocavesound")
static var _lp_idx: = -1
static var _reverb_idx: = -1


static var view_below: = false

var below: = false
var _player: AudioStreamPlayer = null
var _amp: = 0.0
var _resume: = 0.0





static func bus() -> StringName:
	if not enabled:
		return MenuMusic.sfx_bus()
	if AudioServer.get_bus_index(BUS) < 0:


		var send: = SoundLevels.effects_bus()
		var i: = AudioServer.bus_count
		SoundLevels.new_bus(i, BUS, send)
		var rv: = AudioEffectReverb.new()
		rv.room_size = ROOM
		rv.damping = DAMPING
		rv.wet = WET
		rv.dry = DRY
		rv.predelay_msec = PREDELAY_MS
		rv.predelay_feedback = 0.3
		rv.spread = SPREAD
		rv.hipass = HIPASS
		AudioServer.add_bus_effect(i, rv)
		_reverb_idx = AudioServer.get_bus_effect_count(i) - 1
		var lp: = AudioEffectLowPassFilter.new()
		lp.cutoff_hz = ABOVE_LOWPASS_HZ
		AudioServer.add_bus_effect(i, lp)
		_lp_idx = AudioServer.get_bus_effect_count(i) - 1
		AudioServer.set_bus_effect_enabled(i, _lp_idx, true)
		AudioServer.set_bus_volume_db(i, ABOVE_DB)
	return BUS




static func bus_for(at: Vector3) -> StringName:
	if enabled and at.y < TunnelNet.BELOW_Y:
		return bus()
	return MenuMusic.sfx_bus()




static func base_db(is_below: bool) -> float:
	return 0.0 if is_below else ABOVE_DB


func _ready() -> void :
	name = "TunnelSound"
	if not enabled:
		set_process(false)
		return
	bus()
	_player = AudioStreamPlayer.new()
	_player.name = "Cave"
	_player.bus = BUS
	_player.volume_db = -80.0
	add_child(_player)
	if ResourceLoader.exists(CAVE):
		var s: = load(CAVE) as AudioStream
		if s is AudioStreamMP3:
			(s as AudioStreamMP3).loop = true
		_player.stream = s
	else:
		push_warning("[tunnelsound] missing " + CAVE)
	set_process(false)




func set_view(on: bool) -> void :
	if not enabled or on == below:
		return
	below = on
	view_below = on
	var i: = AudioServer.get_bus_index(BUS)
	if i >= 0:
		if _lp_idx >= 0 and _lp_idx < AudioServer.get_bus_effect_count(i):
			AudioServer.set_bus_effect_enabled(i, _lp_idx, not on)
		MenuMusic.duck_tunnel()
	set_process(true)




func stop() -> void :
	_amp = 0.0
	if _player != null and _player.playing:
		_player.stop()
		_player.volume_db = -80.0
	set_process(false)


func is_playing() -> bool:
	return _player != null and _player.playing


func _process(delta: float) -> void :
	var target: = 1.0 if below else 0.0
	var d: = minf(delta, STEP_MAX)
	_amp = move_toward(_amp, target, d / CAVE_FADE)
	if _amp <= 0.002:
		_amp = 0.0
		if _player.playing:
			_resume = _player.get_playback_position()
			_player.stop()
		_player.volume_db = -80.0
		set_process(false)
		return

	_player.volume_db = CAVE_DB + linear_to_db(_amp * _amp)
	if not _player.playing and _player.stream != null:
		_player.play(_resume)
	if _amp >= target:
		set_process(false)
