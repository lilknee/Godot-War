class_name CoachVoice
extends Node


















const LINES: = preload("res://scripts/modes/first_battle_lines.gd")
const DIR: = "res://Assets/Audio/tutorial_mission/"
const BAKED: = DIR + "lines.json"
const DUCK_DB: = -9.0


var line: = ""
var words: Array = []
var chunks: Array = []
var duration: = 0.0
var t: = 0.0

var voiced: = false
var clock_only: = DisplayServer.get_name() == "headless"

var said: PackedStringArray = PackedStringArray()

var unvoiced: PackedStringArray = PackedStringArray()


var resumed: = 0
const OLD_RESUME_FLAG: = "--oldcoachresume"
static var OLD_RESUME: bool = UserArgs.args.has("--oldcoachresume")

var _player: AudioStreamPlayer
var _baked: = {}
var _loaded: = false
var _ducked: = false
var _bus_was: = 0.0


func _ready() -> void :
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_player = AudioStreamPlayer.new()
	_player.name = "Narrator"
	_player.bus = &"Master"
	add_child(_player)


func _exit_tree() -> void :
	stop()
	if _player != null:
		_player.stream = null



func _load() -> void :
	if _loaded:
		return
	_loaded = true
	if not FileAccess.file_exists(BAKED):
		return
	var f: = FileAccess.open(BAKED, FileAccess.READ)
	if f == null:
		return
	var data = JSON.parse_string(f.get_as_text())
	f.close()
	if data is Dictionary and (data as Dictionary).get("lines") is Dictionary:
		_baked = data.lines



func recorded(id: String) -> bool:
	_load()
	var e = _baked.get(id)
	return e is Dictionary and String((e as Dictionary).get("file", "")) != ""\
	and ResourceLoader.exists(DIR + String(e.file))



func entry(id: String) -> Dictionary:
	_load()
	var e = _baked.get(id)
	if e is Dictionary and not ((e as Dictionary).get("words", []) as Array).is_empty():
		var d: Dictionary = (e as Dictionary).duplicate(true)
		d["chunks"] = LINES.group(d.words)
		if not d.has("duration") or float(d.duration) <= 0.0:
			var last: Dictionary = (d.words as Array).back()
			d["duration"] = float(last.t) + float(last.get("d", 0.3)) + LINES.TAIL
		else:
			d["duration"] = float(d.duration) + LINES.TAIL
		return d
	return LINES.placeholder(id)


func play(id: String) -> void :
	stop()
	var e: = entry(id)
	line = id
	words = e.words
	chunks = e.chunks
	duration = float(e.duration)
	t = 0.0
	voiced = false
	said.append(id)
	if recorded(id):
		var s = load(DIR + String(_baked[id].file))
		if s is AudioStream:
			_player.stream = s
			_player.play()
			voiced = true
			_duck(true)

	if not voiced and not LINES.TEXT_ONLY.has(id):
		unvoiced.append(id)
	_tell(id)





func _tell(id: String) -> void :
	var how: = ("recorded, %.1f s, %d words" % [duration, words.size()]) if voiced\
	else "NO RECORDING, the script's words in silence"
	if not voiced and LINES.TEXT_ONLY.has(id):
		how = "text only until a voice is recorded, %.1f s, %d words" % [duration, words.size()]
	if UserArgs.args.has("--log"):
		print("[tutorial] voice %s: %s" % [id, how])
	if PlayLog.on:
		PlayLog.note("TUTORIAL", "voice %s: %s" % [id, how])





func play_text(id: String, words_said: String) -> void :
	stop()
	var e: Dictionary = LINES.placeholder_text(words_said)
	line = id
	words = e.words
	chunks = e.chunks
	duration = float(e.duration)
	t = 0.0
	voiced = false
	said.append(id)
	var how: = "a tip as text, %.1f s, %d words" % [duration, words.size()]
	if UserArgs.args.has("--log"):
		print("[tutorial] voice %s: %s" % [id, how])
	if PlayLog.on:
		PlayLog.note("TUTORIAL", "voice %s: %s" % [id, how])


func stop() -> void :
	if _player != null and _player.playing:
		_player.stop()
	_duck(false)
	line = ""
	words = []
	chunks = []
	duration = 0.0
	t = 0.0
	voiced = false


func busy() -> bool:
	return line != ""



func progress() -> float:
	return clampf(t / maxf(duration, 0.01), 0.0, 1.0)


func _process(delta: float) -> void :
	if line == "":
		return
	t += delta

	if voiced and _player.playing and not clock_only:
		var p: = _player.get_playback_position() + AudioServer.get_time_since_last_mix()
		if p > 0.05 and absf(p - t) > 0.08:
			t = p






	if voiced and not clock_only and not OLD_RESUME and not _player.playing and _player.stream != null\
	and t < _player.stream.get_length() - 0.15:
		_player.play(t)
		resumed += 1
		if PlayLog.on:
			PlayLog.note("TUTORIAL", "voice %s picked up again at %.1f s" % [line, t])
	if t >= duration and ( not voiced or not _player.playing or clock_only):
		stop()



func step(delta: float) -> void :
	_process(delta)


func _duck(on: bool) -> void :
	var i: = AudioServer.get_bus_index(MenuMusic.sfx_bus())
	if i < 0:
		return
	if on and not _ducked:
		_bus_was = AudioServer.get_bus_volume_db(i)
		AudioServer.set_bus_volume_db(i, _bus_was + DUCK_DB)
		_ducked = true
	elif not on and _ducked:
		AudioServer.set_bus_volume_db(i, _bus_was)
		_ducked = false
