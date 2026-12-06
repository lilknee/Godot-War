class_name RadioRig
extends Node










































































enum Style{ANALOG, DIGITAL}

const BUS_MIC: = &"RadioMic"
const BUS_TX: = &"RadioTx"
const BUS_RX: = &"RadioRx"
const BUS_SPK: = &"RadioSpk"






const FX_DIR: = "res://Assets/Audio/radio/fx/"
const GRAINS: = {&"key_a": 8, &"tail_a": 10, &"key_r": 8, &"end_d": 6, &"crackle": 8, 
	&"crash": 10, &"warble": 6, &"hiss": 4, &"wind": 3, &"rumble": 2}


const BLEEPS_EAST: = [0, 1, 2, 3]
const BLEEPS_WEST: = [4, 5, 6, 7]


const BLEEP_END_WEST: = 0.35
const BLEEP_KEY_EAST: = 0.3
const BLEEP_END_EAST: = 0.12


enum Mic{LOWCUT, PREAMP, AGC}
enum Tx{HIGHPASS, PRE, LIMIT, SPLATTER, CODEC}
enum Rx{DE, HIGHPASS, LOWPASS}
enum Spk{HIGHPASS, LOWPASS, DRIVE, CEILING}








const STYLE: = {
	Style.ANALOG: {"hp": 203.6, "hp_q": 1.088, "pre": 1.74, "top": 2230.0, "top_q": 1.033, 
		"de": 0.3353, "rx_hp": 209.7, "rx_hp_q": 0.567, "rx_lp": 4536.0, "rx_lp_q": 1.043}, 
	Style.DIGITAL: {"hp": 201.1, "hp_q": 0.9771, "pre": 3.077, "top": 3067.0, "top_q": 0.9977, 
		"de": 0.3825, "rx_hp": 200.3, "rx_hp_q": 0.5562, "rx_lp": 3147.0, "rx_lp_q": 0.5457}, 
}
const TOP_WEAK: = 1800.0

const EMPHASIS_HZ: = 1500.0


const SPK_GAIN_DB: = -4.0




const PREAMP_CALM_DB: = 4.0
const PREAMP_SHOUT_DB: = 16.0
const PREAMP_CALM_DRIVE: = 0.32
const PREAMP_SHOUT_DRIVE: = 0.7


const VOICE_CALM_DB: = -3.0
const VOICE_SHOUT_DB: = 2.0


const WIND_DB: = -30.0
const RUMBLE_DB: = -20.0



const HISS_STRONG_DB: = -12.0
const HISS_WEAK_DB: = -2.0
const HISS_DIGITAL_DB: = -30.0


const CRASH_RATE: = {Style.ANALOG: 1.8, Style.DIGITAL: 0.45}
const CRACKLE_RATE: = 1.4
const DROPOUT_RATE: = 1.2


const BLEEDS: = 4




const DEFAULT_LEVEL: = 0.75
static var level: = DEFAULT_LEVEL

var _clock: = 0.0

var _timeline: Array = []

var busy_until: = 0.0
var _live: = false
var _style: int = Style.DIGITAL
var _signal: = 1.0


var _open_from: = 0.0
var _open_to: = 0.0
var _rng: = RandomNumberGenerator.new()

var _voice: Array[AudioStreamPlayer] = []
var _voice_i: = 0
var _bleed: Array[AudioStreamPlayer] = []
var _wind: AudioStreamPlayer
var _rumble: AudioStreamPlayer
var _hiss: AudioStreamPlayer
var _fx: Array[AudioStreamPlayer] = []
var _fx_i: = 0
var _grains: = {}
var _last_grain: = {}

var _tok: = {}
var _tok_n: = 0


func _ready() -> void :
	name = "RadioRig"
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	RadioRig.ensure_buses()
	for i in 2:
		_voice.append(_player(BUS_MIC))
	for i in BLEEDS:
		_bleed.append(_player(BUS_MIC))
	_wind = _player(BUS_MIC)
	_rumble = _player(BUS_MIC)
	_hiss = _player(BUS_SPK)
	for i in 4:
		_fx.append(_player(BUS_SPK))


func _player(bus: StringName) -> AudioStreamPlayer:
	var p: = AudioStreamPlayer.new()
	p.bus = bus
	add_child(p)
	return p




static func ensure_buses() -> void :
	if AudioServer.get_bus_index(BUS_SPK) >= 0:
		return
	var spk: = _add_bus(BUS_SPK, &"Master")
	AudioServer.add_bus_effect(spk, _filter(AudioEffectHighPassFilter.new(), 120.0, 0.71, 
		AudioEffectFilter.FILTER_12DB), Spk.HIGHPASS)
	AudioServer.add_bus_effect(spk, _filter(AudioEffectLowPassFilter.new(), 9000.0, 0.71, 
		AudioEffectFilter.FILTER_6DB), Spk.LOWPASS)


	var drive: = AudioEffectDistortion.new()
	drive.mode = AudioEffectDistortion.MODE_WAVESHAPE
	drive.drive = 0.2
	drive.keep_hf_hz = 20000.0
	AudioServer.add_bus_effect(spk, drive, Spk.DRIVE)
	var top: = AudioEffectLimiter.new()
	top.threshold_db = -2.0
	top.ceiling_db = -1.0
	AudioServer.add_bus_effect(spk, top, Spk.CEILING)
	AudioServer.set_bus_volume_db(spk, RadioRig.level_db())

	var rx: = _add_bus(BUS_RX, BUS_SPK)
	AudioServer.add_bus_effect(rx, _filter(AudioEffectHighShelfFilter.new(), EMPHASIS_HZ, 0.7, 
		AudioEffectFilter.FILTER_6DB, 0.4), Rx.DE)
	AudioServer.add_bus_effect(rx, _filter(AudioEffectHighPassFilter.new(), 200.0, 0.56, 
		AudioEffectFilter.FILTER_6DB), Rx.HIGHPASS)
	AudioServer.add_bus_effect(rx, _filter(AudioEffectLowPassFilter.new(), 3147.0, 0.55, 
		AudioEffectFilter.FILTER_6DB), Rx.LOWPASS)

	var tx: = _add_bus(BUS_TX, BUS_RX)
	AudioServer.add_bus_effect(tx, _filter(AudioEffectHighPassFilter.new(), 201.0, 0.98, 
		AudioEffectFilter.FILTER_12DB), Tx.HIGHPASS)
	AudioServer.add_bus_effect(tx, _filter(AudioEffectHighShelfFilter.new(), EMPHASIS_HZ, 0.7, 
		AudioEffectFilter.FILTER_6DB, 3.0), Tx.PRE)


	var lim: = AudioEffectDistortion.new()
	lim.mode = AudioEffectDistortion.MODE_CLIP
	lim.pre_gain = 6.0
	lim.post_gain = -6.0
	lim.keep_hf_hz = 20000.0
	AudioServer.add_bus_effect(tx, lim, Tx.LIMIT)
	AudioServer.add_bus_effect(tx, _filter(AudioEffectLowPassFilter.new(), 3067.0, 1.0, 
		AudioEffectFilter.FILTER_12DB), Tx.SPLATTER)
	var codec: = AudioEffectDistortion.new()
	codec.mode = AudioEffectDistortion.MODE_LOFI
	codec.drive = 0.56
	codec.keep_hf_hz = 20000.0
	AudioServer.add_bus_effect(tx, codec, Tx.CODEC)

	var mic: = _add_bus(BUS_MIC, BUS_TX)
	AudioServer.add_bus_effect(mic, _filter(AudioEffectHighPassFilter.new(), 160.0, 0.71, 
		AudioEffectFilter.FILTER_6DB), Mic.LOWCUT)
	var pre: = AudioEffectDistortion.new()
	pre.mode = AudioEffectDistortion.MODE_WAVESHAPE
	pre.drive = PREAMP_CALM_DRIVE
	pre.keep_hf_hz = 20000.0
	AudioServer.add_bus_effect(mic, pre, Mic.PREAMP)



	var agc: = AudioEffectCompressor.new()
	agc.threshold = -14.0
	agc.ratio = 5.0
	agc.attack_us = 500.0
	agc.release_ms = 180.0
	agc.gain = 10.0
	AudioServer.add_bus_effect(mic, agc, Mic.AGC)








static func duck_battle(bus_name: StringName) -> void :
	var b: = AudioServer.get_bus_index(bus_name)
	if b < 0:
		return
	for i in AudioServer.get_bus_effect_count(b):
		var e: = AudioServer.get_bus_effect(b, i)
		if e is AudioEffectCompressor and (e as AudioEffectCompressor).sidechain == BUS_RX:
			return
	var c: = AudioEffectCompressor.new()
	c.sidechain = BUS_RX
	c.threshold = -5.0
	c.ratio = 2.0
	c.attack_us = 2000.0
	c.release_ms = 450.0
	c.gain = 0.0
	AudioServer.add_bus_effect(b, c)


static func _filter(f: AudioEffectFilter, hz: float, q: float, db: int, gain: = 1.0) -> AudioEffectFilter:
	f.cutoff_hz = hz
	f.resonance = q
	f.db = db as AudioEffectFilter.FilterDB
	f.gain = gain
	return f


static func _add_bus(n: StringName, send: StringName) -> int:
	var i: = AudioServer.bus_count
	SoundLevels.new_bus(i, n, send)
	return i



static func set_level(v: float) -> void :
	level = clampf(v, 0.0, 1.0)
	var spk: = AudioServer.get_bus_index(BUS_SPK)
	if spk >= 0:
		AudioServer.set_bus_volume_db(spk, level_db())


static func level_db() -> float:
	return SPK_GAIN_DB + linear_to_db(maxf(level, 0.0001))





func live() -> bool:
	return _live



func busy_for() -> float:
	return maxf(busy_until - _clock, 0.0)












func transmit(tx: Dictionary) -> float:
	var lines: Array = tx.get("lines", [])
	if lines.is_empty():
		return 0.0
	var style: int = int(tx.get("style", Style.DIGITAL))
	var drive: = clampf(float(tx.get("drive", 0.0)), 0.0, 1.0)
	var sig: = clampf(float(tx.get("signal", 1.0)), 0.0, 1.0)
	var pitch: = float(tx.get("pitch", 1.0))
	var gaps: Array = tx.get("gaps", [])
	var t: = float(tx.get("delay", 0.0))
	var t0: = t
	_at(t, _begin.bind(style, drive, sig))


	if style == Style.DIGITAL:
		var key: AudioStream = _bleep(BLEEPS_WEST)
		_at(t, _fx_play.bind(key, -1.0))
		_at(t, _hiss_on.bind(HISS_DIGITAL_DB))
		t += (key.get_length() * 0.86 if key != null else 0.25) + _rng.randf_range(0.0, 0.05)
	else:
		var key: AudioStream = _grain(&"key_a")
		_at(t, _fx_play.bind(key, 0.0))
		var key_len: = key.get_length() if key != null else 0.05
		_at(t + key_len * 0.55, _hiss_on.bind(lerpf(HISS_WEAK_DB, HISS_STRONG_DB, sig)))
		t += key_len * 0.75
		if _rng.randf() < BLEEP_KEY_EAST:
			var b: AudioStream = _bleep(BLEEPS_EAST)
			_at(t, _fx_play.bind(b, -4.0))
			t += b.get_length() * 0.86 if b != null else 0.25
		t += _rng.randf_range(0.02, 0.09)
	var wind: = clampf(float(tx.get("wind", 0.6)), 0.0, 1.0)
	if wind > 0.0:
		_at(t0, _bed_on.bind(_wind, &"wind", WIND_DB + linear_to_db(maxf(wind, 0.01))))
	var rumble: = clampf(float(tx.get("rumble", 0.0)), 0.0, 1.0)
	if rumble > 0.0:
		_at(t0, _bed_on.bind(_rumble, &"rumble", RUMBLE_DB + linear_to_db(maxf(rumble, 0.01))))
	var pre: Dictionary = _take(tx.get("pre", null))
	var voice_db: = lerpf(VOICE_CALM_DB, VOICE_SHOUT_DB, drive)
	if not pre.is_empty():
		_at(t, _say.bind(pre, voice_db - 2.0, pitch))
		t += float(pre["dur"]) * float(tx.get("pre_cut", 1.0)) / maxf(pitch, 0.5)\
		+ _rng.randf_range(0.02, 0.08)
	var talk_from: = t
	for i in lines.size():
		var tk: = _take(lines[i])
		if tk.is_empty():
			continue
		if i > 0:
			t += float(gaps[i - 1]) if i - 1 < gaps.size() else _rng.randf_range(0.12, 0.3)
		_at(t, _say.bind(tk, voice_db, pitch))
		t += float(tk["dur"]) / maxf(pitch, 0.5)
	_weak_signal(style, sig, talk_from, t)
	_crashes(style, sig, t0, t)
	t += _rng.randf_range(0.05, 0.16)
	_open_from = _clock + t0
	_open_to = _clock + t
	_at(t, _unkey)



	if style == Style.DIGITAL:
		if _rng.randf() < BLEEP_END_WEST:
			var b: AudioStream = _bleep(BLEEPS_WEST)
			_at(t, _fx_play.bind(b, -3.0))
			t += b.get_length() if b != null else 0.3
		else:
			var e: AudioStream = _grain(&"end_d")
			_at(t, _fx_play.bind(e, -1.0))
			t += e.get_length() if e != null else 0.08
	else:
		if _rng.randf() < BLEEP_END_EAST:
			var b: AudioStream = _bleep(BLEEPS_EAST)
			_at(t, _fx_play.bind(b, -5.0))
			t += (b.get_length() if b != null else 0.3) * 0.9
		var tail: AudioStream = _grain(&"tail_a")
		_at(t, _fx_play.bind(tail, lerpf(2.0, 5.0, 1.0 - sig)))
		t += tail.get_length() if tail != null else 0.2
	_at(t + 0.05, _end)
	busy_until = _clock + t
	_live = true
	return t







func bleed(s, db: float, delay: = 0.0) -> bool:
	if not _live or s == null:
		return false
	var at: = _clock + delay
	if at < _open_from or at > _open_to:
		return false
	_timeline_add(at, _bleed_play.bind(s, db))
	return true


func _bleed_play(src, db: float) -> void :
	var s: AudioStream = src.call() if src is Callable else src
	if s == null:
		return

	var best: AudioStreamPlayer = null
	var best_k: = - INF
	for p in _bleed:
		var k: = 1000000000.0 if not p.playing else p.get_playback_position()
		if k > best_k:
			best_k = k
			best = p
	best.stream = s
	best.volume_db = db + _rng.randf_range(-1.5, 1.5)
	best.pitch_scale = _rng.randf_range(0.97, 1.03)
	best.play()




func _at(rel: float, c: Callable) -> void :
	_timeline_add(_clock + rel, c)


func _timeline_add(at: float, c: Callable) -> void :
	var i: = _timeline.size()
	while i > 0 and float(_timeline[i - 1][0]) > at:
		i -= 1
	_timeline.insert(i, [at, c])





func clock() -> float:
	return _clock


func _process(delta: float) -> void :



	_clock += delta / maxf(Engine.time_scale, 0.01)
	while not _timeline.is_empty() and float(_timeline[0][0]) <= _clock:
		var ev: Array = _timeline.pop_front()
		(ev[1] as Callable).call()





func _begin(style: int, drive: float, sig: float) -> void :
	_style = style
	_signal = sig
	var mic: = AudioServer.get_bus_index(BUS_MIC)
	var tx: = AudioServer.get_bus_index(BUS_TX)
	var rx: = AudioServer.get_bus_index(BUS_RX)
	if mic < 0 or tx < 0 or rx < 0:
		return
	var pre: = AudioServer.get_bus_effect(mic, Mic.PREAMP) as AudioEffectDistortion
	var shout: = pow(drive, 1.3)
	pre.pre_gain = lerpf(PREAMP_CALM_DB, PREAMP_SHOUT_DB, shout)
	pre.drive = lerpf(PREAMP_CALM_DRIVE, PREAMP_SHOUT_DRIVE, shout)
	pre.post_gain = - pre.pre_gain * 0.8
	var c: Dictionary = STYLE[style]
	_set_filter(tx, Tx.HIGHPASS, c["hp"], c["hp_q"])
	_set_filter(tx, Tx.PRE, EMPHASIS_HZ, 0.7, c["pre"])
	var top: float = c["top"]
	if style == Style.ANALOG:
		top = lerpf(TOP_WEAK, top, sig)
	_set_filter(tx, Tx.SPLATTER, top, c["top_q"])
	_set_filter(rx, Rx.DE, EMPHASIS_HZ, 0.7, c["de"])
	_set_filter(rx, Rx.HIGHPASS, c["rx_hp"], c["rx_hp_q"])
	_set_filter(rx, Rx.LOWPASS, c["rx_lp"], c["rx_lp_q"])
	AudioServer.set_bus_effect_enabled(tx, Tx.CODEC, style == Style.DIGITAL)
	AudioServer.set_bus_volume_db(tx, 0.0)


func _set_filter(bus: int, slot: int, hz: float, q: float, gain: = 1.0) -> void :
	var f: = AudioServer.get_bus_effect(bus, slot) as AudioEffectFilter
	f.cutoff_hz = hz
	f.resonance = q
	f.gain = gain



func _take(x) -> Dictionary:
	if x is Dictionary:
		return x if (x as Dictionary).has("stream") and x["stream"] != null else {}
	if x is AudioStream:
		return {"stream": x, "from": 0.0, "dur": (x as AudioStream).get_length()}
	return {}


func _say(tk: Dictionary, db: float, pitch: float) -> void :
	var p: = _voice[_voice_i]
	_voice_i = (_voice_i + 1) % _voice.size()
	if p.stream != tk["stream"]:
		p.stream = tk["stream"]
	p.volume_db = db
	p.pitch_scale = pitch
	var from: = float(tk.get("from", 0.0))
	_tok_n += 1
	_tok[p.get_instance_id()] = _tok_n
	p.play(from)


	if from > 0.0 or float(tk["dur"]) < tk["stream"].get_length() - 0.05:
		_at(float(tk["dur"]) / maxf(pitch, 0.5) + 0.04, _stop_if.bind(p, _tok_n))


func _stop_if(p: AudioStreamPlayer, tok: int) -> void :


	if int(_tok.get(p.get_instance_id(), -1)) == tok:
		p.stop()


func _fx_play(s: AudioStream, db: float) -> void :
	if s == null:
		return
	var p: = _fx[_fx_i]
	_fx_i = (_fx_i + 1) % _fx.size()
	p.stream = s
	p.volume_db = db
	p.pitch_scale = _rng.randf_range(0.97, 1.03)
	p.play()


func _hiss_on(db: float) -> void :
	_bed_on(_hiss, &"hiss", db)




func _bed_on(p: AudioStreamPlayer, kind: StringName, db: float) -> void :
	var s: AudioStream = _grain(kind)
	if s == null:
		return
	_loop(s)
	p.stream = s
	p.volume_db = db
	p.play(_rng.randf_range(0.0, s.get_length() * 0.9))


func _unkey() -> void :
	_hiss.stop()
	_wind.stop()
	_rumble.stop()


func _end() -> void :
	_live = false
	var tx: = AudioServer.get_bus_index(BUS_TX)
	if tx >= 0:
		AudioServer.set_bus_volume_db(tx, 0.0)




func _weak_signal(style: int, sig: float, from: float, to: float) -> void :
	var weak: = 1.0 - sig
	if weak <= 0.05 or to <= from:
		return
	var span: = to - from
	var n: = int(floor(span * weak * (DROPOUT_RATE if style == Style.DIGITAL else CRACKLE_RATE)
		+ _rng.randf()))
	for i in n:
		var at: = from + _rng.randf_range(0.1, maxf(span - 0.1, 0.11))
		if style == Style.DIGITAL:
			var w: AudioStream = _grain(&"warble")
			var wl: = w.get_length() if w != null else 0.08
			_at(at, _drop.bind(true))
			_at(at, _fx_play.bind(w, -6.0))
			_at(at + wl, _drop.bind(false))
		else:
			_at(at, _fx_play.bind(_grain(&"crackle"), lerpf(-14.0, -4.0, weak)))




func _crashes(style: int, sig: float, from: float, to: float) -> void :
	var span: = to - from
	if span <= 0.1:
		return
	var rate: float = float(CRASH_RATE[style]) * (0.35 + 1.3 * (1.0 - sig))
	var n: = int(floor(span * rate + _rng.randf()))
	for i in n:
		var at: = from + _rng.randf_range(0.05, span)
		_at(at, _fx_play.bind(_grain(&"crash"), _rng.randf_range(-14.0, -5.0) + 5.0 * (1.0 - sig)))


func _drop(on: bool) -> void :
	var tx: = AudioServer.get_bus_index(BUS_TX)
	if tx >= 0:
		AudioServer.set_bus_volume_db(tx, -42.0 if on else 0.0)



func _bleep(which: Array) -> AudioStream:
	var i: int = which[_rng.randi() % which.size()]
	if which.size() > 1 and i == int(_last_grain.get(&"key_r", -1)):
		i = which[(which.find(i) + 1) % which.size()]
	_last_grain[&"key_r"] = i
	return _grain_at(&"key_r", i)



func _grain(kind: StringName) -> AudioStream:
	var n: = int(GRAINS.get(kind, 0))
	if n <= 0:
		return null
	var i: = _rng.randi() % n
	if n > 1 and i == int(_last_grain.get(kind, -1)):
		i = (i + 1 + _rng.randi() % (n - 1)) % n
	_last_grain[kind] = i
	return _grain_at(kind, i)


func _grain_at(kind: StringName, i: int) -> AudioStream:
	var key: = "%s_%d" % [kind, i]
	if not _grains.has(key):
		var path: = "%s%s.wav" % [FX_DIR, key]
		_grains[key] = load(path) as AudioStream if ResourceLoader.exists(path) else null
	return _grains[key]


func _loop(s: AudioStream) -> void :
	var w: = s as AudioStreamWAV
	if w != null and w.loop_mode == AudioStreamWAV.LOOP_DISABLED:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = int(w.get_length() * w.mix_rate)



func silence() -> void :
	_timeline.clear()
	for p in _voice + _bleed + _fx:
		p.stop()
	_unkey()
	_end()
	busy_until = _clock
