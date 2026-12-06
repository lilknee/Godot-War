class_name HqVoice
extends Node




























































const DIR: = "res://Assets/Audio/hq/west/"
const FX_DIR: = "res://Assets/Audio/hq/fx/"

const FX: = {"kw_open": 12, "kw_tail": 12, "kw_beep": 3, "kw_crackle": 12, "kw_bed": 3, "vx_tone": 8, "vx_burst": 12, 
	"vx_tail": 14, "vx_crackle": 14, "vx_bed": 3, "net_traffic": 16}

static var enabled: bool = not UserArgs.args.has("--nohqvoice")
static var post_on: bool = not UserArgs.args.has("--nohqpost")
static var _log: bool = UserArgs.args.has("--hqvoicelog") or UserArgs.args.has("--log")









const STYLE: = {
	"HC059": {"set": "vx", "weak": Vector2(0.0, 0.25)}, 
	"HC060": {"set": "vx", "weak": Vector2(0.0, 0.15)}, 
	"HC061": {"set": "kw", "weak": Vector2(0.3, 0.55)}, 
	"HC062": {"set": "jam", "weak": Vector2(0.75, 0.95), "after": 2.5}, 
	"HC063": {"set": "kw", "weak": Vector2(0.45, 0.7)}, 
	"HC064": {"set": "jam", "weak": Vector2(0.85, 1.0), "after": 2.5}, 
	"HC065": {"set": "jam", "weak": Vector2(0.7, 0.9), "net": true}, 
	"HC066": {"set": "vx", "weak": Vector2(0.0, 0.2), "after": 1.5}, 
	"HC067": {"set": "vx", "weak": Vector2(0.2, 0.45)}, 


	"HC174": {"set": "vx", "weak": Vector2(0.0, 0.25)}, 
	"HC175": {"set": "vx", "weak": Vector2(0.0, 0.2)}, 
	"HC176": {"set": "vx", "weak": Vector2(0.0, 0.15)}, 
	"HC177": {"set": "kw", "weak": Vector2(0.3, 0.55)}, 
	"HC178": {"set": "kw", "weak": Vector2(0.45, 0.7)}, 
	"HC179": {"set": "kw", "weak": Vector2(0.35, 0.6)}, 
	"HC180": {"set": "jam", "weak": Vector2(0.75, 0.95), "after": 2.5}, 
	"HC181": {"set": "kw", "weak": Vector2(0.35, 0.6)}, 
	"HC182": {"set": "vx", "weak": Vector2(0.05, 0.25)}, 
	"HC183": {"set": "jam", "weak": Vector2(0.7, 0.9)}, 
	"HC184": {"set": "vx", "weak": Vector2(0.05, 0.25)}, 
	"HC185": {"set": "vx", "weak": Vector2(0.2, 0.45)}, 
	"HC186": {"set": "vx", "weak": Vector2(0.1, 0.3)}, 
	"HC187": {"set": "vx", "weak": Vector2(0.0, 0.2), "after": 1.0}, 
	"HC188": {"set": "vx", "weak": Vector2(0.1, 0.3), "stale": 20.0}, 
	"HC189": {"set": "vx", "weak": Vector2(0.0, 0.2)}, 
	"HC190": {"set": "vx", "weak": Vector2(0.0, 0.2), "after": 1.5}, 
	"HC191": {"set": "kw", "weak": Vector2(0.45, 0.7), "stale": 20.0}, 
	"HC192": {"set": "vx", "weak": Vector2(0.0, 0.2)}, 
	"HC193": {"set": "vx", "weak": Vector2(0.0, 0.15)}, 
	"HC194": {"set": "kw", "weak": Vector2(0.25, 0.5), "stale": 20.0}, 
	"HC195": {"set": "kw", "weak": Vector2(0.4, 0.65), "stale": 20.0}, 
	"HC196": {"set": "vx", "weak": Vector2(0.1, 0.3), "stale": 20.0}, 
	"HC197": {"set": "kw", "weak": Vector2(0.3, 0.55)}, 
	"HC198": {"set": "kw", "weak": Vector2(0.4, 0.65), "stale": 20.0}, 
	"HC199": {"set": "vx", "weak": Vector2(0.0, 0.2)}, 
	"HC200": {"set": "vx", "weak": Vector2(0.0, 0.2)}, 
	"HC201": {"set": "vx", "weak": Vector2(0.0, 0.2)}, 
	"HC202": {"set": "vx", "weak": Vector2(0.0, 0.2)}, 
	"HC203": {"set": "vx", "weak": Vector2(0.0, 0.2)}, 
	"HC204": {"set": "vx", "weak": Vector2(0.0, 0.2)}, 
}

const WORDS: = {
	"HC059": "Forward base going up.", "HC060": "Forward base established.", "HC061": "Our forward base is under attack.", 
	"HC062": "We've lost a forward base.", "HC063": "Main base under attack.", "HC064": "Our main base is lost.", 
	"HC065": "That's our last base. Hold it.", "HC066": "Enemy base destroyed.", "HC067": "Enemy forward base spotted.", 
	"HC174": "Outpost going up.", "HC175": "Trench to the outpost is through.", "HC176": "Outpost established.", 
	"HC177": "Our outpost is under attack.", "HC178": "Our outpost is badly damaged.", 
	"HC179": "The sandbag block at our outpost is blown open.", "HC180": "Our outpost has been destroyed.", 
	"HC181": "The enemy is taking our outpost.", "HC182": "Outpost held.", "HC183": "The enemy has taken our outpost.", 
	"HC184": "We've retaken our outpost.", "HC185": "Enemy outpost spotted.", "HC186": "Taking the enemy outpost.", 
	"HC187": "Enemy outpost captured. Their ammo is ours.", "HC188": "The captured outpost is cut off. Take its forward base.", 
	"HC189": "The captured outpost is linked up.", "HC190": "Enemy outpost destroyed.", "HC191": "Our outpost is cut off.", 
	"HC192": "Our outpost is linked up again.", "HC193": "Outpost fully stocked.", "HC194": "Outpost ammo is running low.", 
	"HC195": "Our outpost is out of ammo.", "HC196": "The forward base has no ammo to spare.", "HC197": "We've lost a runner.", 
	"HC198": "The outpost has no runners left.", "HC199": "Runner ready.", "HC200": "Medevacs ready.", 
	"HC201": "Outpost gun manned.", "HC202": "Observer in position.", "HC203": "Mortar crew in position.", 
	"HC204": "Drone pilot in position.", 
}

const ALARM: = ["HC061", "HC062", "HC063", "HC064", "HC065", "HC177", "HC178", "HC179", "HC180", "HC181", "HC183", 
	"HC188", "HC191", "HC194", "HC195", "HC196", "HC197", "HC198"]

const RANK: = ["HC064", "HC065", "HC062", "HC063", "HC183", "HC180", "HC181", "HC061", "HC177", "HC179", "HC191", "HC195", 
	"HC198", "HC178", "HC188", "HC066", "HC187", "HC190", "HC184", "HC182", "HC186", "HC197", "HC194", "HC067", "HC185", 
	"HC189", "HC192", "HC196", "HC060", "HC176", "HC175", "HC059", "HC174", "HC193", "HC201", "HC202", "HC203", "HC204", 
	"HC199", "HC200"]


const AGAIN: = {"HC059": 6.0, "HC060": 6.0, "HC061": 30.0, "HC062": 2.0, "HC063": 30.0, "HC064": 2.0, "HC065": 60.0, 
	"HC066": 8.0, "HC067": 20.0, 

	"HC174": 6.0, "HC175": 6.0, "HC176": 6.0, "HC177": 30.0, "HC178": 20.0, "HC179": 20.0, "HC180": 2.0, "HC181": 20.0, 
	"HC182": 10.0, "HC183": 2.0, "HC184": 4.0, "HC185": 20.0, "HC186": 20.0, "HC187": 4.0, "HC188": 10.0, "HC189": 6.0, 
	"HC190": 8.0, "HC191": 15.0, "HC192": 10.0, "HC193": 60.0, "HC194": 45.0, "HC195": 30.0, "HC196": 90.0, "HC197": 20.0, 
	"HC198": 30.0, "HC199": 4.0, "HC200": 6.0, "HC201": 6.0, "HC202": 6.0, "HC203": 6.0, "HC204": 6.0}

const STALE: = 10.0
const QUEUE_MOST: = 3

const GAP: = 0.6





const LEVEL: = {"open": Vector2(-12.0, 3.0), "tail": Vector2(-10.0, 3.0), "burst": Vector2(-13.0, 3.0), 
	"tone": Vector2(-12.0, 0.0), "beep": Vector2(-12.0, 0.0), "crackle": Vector2(-19.0, 8.0), "bed": Vector2(-16.0, 9.0), 
	"traffic": Vector2(-9.0, 0.0), "net_tail": Vector2(-13.0, 0.0)}

const CRACKLES: = {"kw": 1.4, "vx": 2.2, "jam": 4.0}

const FX_LOUD: = -20.0
const VREF: = -13.3


const WORDS_AT: = 0.12
const LET_GO: = 0.23




const POST_ZOOM: = 30.0
const POST_R: = 45.0

const POST_UNIT: = 18.0
const POST_MAX: = 140.0
const POST_UP: = 2.5

const BUS: = &"HqVoice"
const BUS_SET: = &"HqSet"
const BUS_POST: = &"HqPost"

var game: Node = null
var command: Node = null

var caption = null



var said: Array = []

var _clock: = 0.0
var _last_seq: = 0
var _queue: Array = []
var _said_at: = {}
var _take: = {}
var _busy_until: = 0.0
var _plan: Array = []
var _live: Array = []
var _post_nodes: Array = []
var _streams: = {}
var _pool: Array = []

var _cues: Array = []


func _ready() -> void :
	name = "HqVoice"
	ensure_buses()
	_last_seq = HighCommand.seq




static func ensure_buses() -> void :
	if AudioServer.get_bus_index(BUS) >= 0:
		return
	_add_bus(BUS, &"Master")

	SoundLevels.set_hq(SoundLevels.hq)

	var b: = _add_bus(BUS_SET, BUS)
	AudioServer.add_bus_effect(b, _filter(AudioEffectHighPassFilter.new(), 250.0, 0.7071, AudioEffectFilter.FILTER_6DB))
	AudioServer.add_bus_effect(b, _filter(AudioEffectLowPassFilter.new(), 9000.0, 0.7071, AudioEffectFilter.FILTER_6DB))

	var p: = _add_bus(BUS_POST, BUS)
	AudioServer.add_bus_effect(p, _filter(AudioEffectHighPassFilter.new(), 220.0, 0.8, AudioEffectFilter.FILTER_6DB))
	AudioServer.add_bus_effect(p, _filter(AudioEffectLowPassFilter.new(), 4800.0, 0.7071, AudioEffectFilter.FILTER_6DB))
	var peq: = AudioEffectEQ10.new()
	peq.set_band_gain_db(4, 3.0)
	peq.set_band_gain_db(6, 2.5)
	AudioServer.add_bus_effect(p, peq)
	var room: = AudioEffectReverb.new()
	room.room_size = 0.2
	room.damping = 0.6
	room.spread = 0.6
	room.wet = 0.18
	room.dry = 1.0
	AudioServer.add_bus_effect(p, room)
	_duck_battle()







static func preview(host: Node) -> void :
	if not enabled or host == null or not is_instance_valid(host) or SoundLevels.hq <= 0.0:
		return
	ensure_buses()
	var p: = host.get_node_or_null("HqPreview") as AudioStreamPlayer
	if p == null:
		p = AudioStreamPlayer.new()
		p.name = "HqPreview"
		p.bus = BUS
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		host.add_child(p)
	if p.playing:
		return
	var path: = DIR + "HC060_%d.ogg" % (1 + randi() % 2)
	if not ResourceLoader.exists(path):
		return
	p.stream = load(path)
	p.play()
	var bed_path: = FX_DIR + "vx_bed_%d.wav" % (randi() % int(FX["vx_bed"]))
	if not ResourceLoader.exists(bed_path):
		return
	var b: = host.get_node_or_null("HqPreviewBed") as AudioStreamPlayer
	if b == null:
		b = AudioStreamPlayer.new()
		b.name = "HqPreviewBed"
		b.bus = BUS_SET
		b.process_mode = Node.PROCESS_MODE_ALWAYS
		host.add_child(b)
	if b.has_meta("fade"):
		var was = b.get_meta("fade")
		if was is Tween and (was as Tween).is_valid():
			(was as Tween).kill()
	var bed: AudioStream = load(bed_path)
	var need: float = p.stream.get_length() + 0.02
	var lv: Vector2 = LEVEL["bed"]
	var st: Dictionary = STYLE["HC060"]
	b.stream = bed
	b.volume_db = -60.0
	b.play(randf() * maxf(bed.get_length() - need - 0.01, 0.0))

	var fade: = b.create_tween()
	fade.tween_property(b, "volume_db", lv.x + lv.y * float(st.weak.x) + VREF - FX_LOUD, 0.03)
	fade.tween_interval(maxf(need - 0.05, 0.0))
	fade.tween_property(b, "volume_db", -60.0, 0.02)
	fade.tween_callback(b.stop)
	b.set_meta("fade", fade)


static func _duck_battle() -> void :
	var b: = AudioServer.get_bus_index(MenuMusic.sfx_bus())
	if b < 0:
		return
	for i in AudioServer.get_bus_effect_count(b):
		var fx: = AudioServer.get_bus_effect(b, i)
		if fx is AudioEffectCompressor and (fx as AudioEffectCompressor).sidechain == BUS:
			return
	var c: = AudioEffectCompressor.new()
	c.sidechain = BUS
	c.threshold = -5.0
	c.ratio = 2.0
	c.attack_us = 2000.0
	c.release_ms = 450.0
	c.gain = 0.0
	AudioServer.add_bus_effect(b, c)


static func _filter(f: AudioEffectFilter, hz: float, q: float, db: int) -> AudioEffectFilter:
	f.cutoff_hz = hz
	f.resonance = q
	f.db = db as AudioEffectFilter.FilterDB
	return f


static func _add_bus(n: StringName, send: StringName) -> int:
	var i: = AudioServer.bus_count
	SoundLevels.new_bus(i, n, send)
	return i



static func line_for(kind: int, code: int) -> String:
	var K: = HighCommand.Kind
	var main: bool = code == HighCommand.BaseCode.MAIN
	if kind == K.BASE_GOING_UP:
		return "HC059"
	if kind == K.BASE_UP:
		return "HC060"
	if kind == K.BASE_HIT or kind == K.BASE_TAKEN:
		return "HC063" if main else "HC061"
	if kind == K.BASE_LOST:
		return "HC064" if main else "HC062"
	if kind == K.LAST_BASE:
		return "HC065"
	if kind == K.ENEMY_BASE_LOST:
		return "HC066"
	if kind == K.ENEMY_BASE_SEEN:
		return "HC067"
	if kind == K.POST_NEWS and code >= 0 and code < HighCommand.PostNews.size():
		return "HC%03d" % (HighCommand.POST_LINE0 + code)
	return ""






func tick(delta: float) -> void :
	if not enabled:
		return
	_clock += delta
	_take_news()
	_play(delta)
	_cue()
	if _queue.is_empty() or _clock < _busy_until:
		return

	while not _queue.is_empty() and _clock - float(_queue[0].at) > float((STYLE[_queue[0].line] as Dictionary).get("stale", STALE)):
		_queue.pop_front()
	if _queue.is_empty() or _hushed():
		return
	var n: Dictionary = _queue[0]
	if _clock - float(n.at) < float((STYLE[n.line] as Dictionary).get("after", 0.0)):
		return
	_queue.pop_front()
	_say(n)


func _my_side() -> int:
	if command != null and is_instance_valid(command) and bool(command.get("spectating")):
		return -1
	if game != null and is_instance_valid(game) and game.get("player_team") != null:
		return int(game.player_team)
	return 0


func _hushed() -> bool:
	if game == null or not is_instance_valid(game):
		return true
	if bool(game.get("match_over")) or SpeechBubbles.menu_up(game):
		return true
	var hud = game.get("hud")
	return hud != null and is_instance_valid(hud) and not bool(hud.get("ui_on"))


func _take_news() -> void :

	if HighCommand.seq < _last_seq:
		_last_seq = 0
	if HighCommand.seq == _last_seq:
		return
	var mine: = _my_side()
	for e: Dictionary in HighCommand.board:
		var n: = int(e.seq)
		if n <= _last_seq or mine < 0 or int(e.team) != mine:
			continue
		var line: = line_for(int(e.kind), int(e.code))
		if line == "" or _clock - float(_said_at.get(line, -1000.0)) < float(AGAIN[line]):
			continue
		var queued: = false
		for q in _queue:
			queued = queued or String(q.line) == line
		if queued:
			continue
		_queue.append({"line": line, "at": _clock, "kind": int(e.kind), "seq": n})
		if _queue.size() > QUEUE_MOST:
			var worst: = 0
			for i in _queue.size():
				if RANK.find(String(_queue[i].line)) > RANK.find(String(_queue[worst].line)):
					worst = i
			_queue.remove_at(worst)
	_last_seq = HighCommand.seq






func _say(n: Dictionary) -> void :
	var line: String = n.line
	var st: Dictionary = STYLE[line]
	var k: int = 1 + (int(_take.get(line, randi() % 2)) + 1) % 2
	_take[line] = k - 1
	var post: Node3D = _post_base()
	var voice: AudioStream = _stream(DIR + "%s_%d%s.ogg" % [line, k, "_post" if post != null else ""])
	if voice == null:
		return
	var set_: String = st["set"]
	var weak: = randf_range(float(st.weak.x), float(st.weak.y))
	var band: StringName = BUS_POST if post != null else BUS_SET
	var t: = 0.0
	if bool(st.get("net", false)):
		t = _other_station(0.0, band, post)
		t += randf_range(0.25, 0.7)
	var key: = t

	var src: = "kw" if set_ == "kw" else "vx"
	if set_ == "kw" and randf() < 0.2:
		t += _sound(_fx("kw_beep"), t, band, _db("beep", weak), post) + 0.02
	elif set_ == "vx" and randf() < 0.35:
		t += _sound(_fx("vx_tone"), t, band, _db("tone", weak), post) + 0.02
	var kind: = "open" if src == "kw" else "burst"
	var opener: = _fx("%s_%s" % [src, kind])
	var capture: = randf_range(0.1, 0.32) if src == "kw" else randf_range(0.08, 0.22)
	var voice_at: = t + capture
	if opener != null:
		var full: = opener.get_length()
		var d: = minf(full, voice_at - 0.02 - t + 0.07)
		var brk: = -1.0
		if set_ == "jam" and d - 0.07 - 0.04 > 0.02:

			brk = t + randf_range(0.4, 0.6) * (d - 0.07 - 0.04)
		_sound(opener, t, band, _db(kind, weak), post, 0.0, d, 0.0, 0.07 if d < full else 0.0, brk)

	_sound(voice, voice_at, BUS, 0.0, post)
	var let_go: = voice_at + voice.get_length()


	_cues.append({"at": _clock + voice_at + WORDS_AT, "line": line, 
		"speak": maxf(voice.get_length() - WORDS_AT - LET_GO, 0.4)})


	var hiss: = NAN
	var bed: = _fx(("kw" if set_ == "jam" else set_) + "_bed")
	if bed != null:
		var need: = let_go + 0.02 - key
		var off: = randf() * maxf(bed.get_length() - need - 0.01, 0.0)
		var bed_db: = _db("bed", weak)
		_sound(bed, key, band, bed_db, post, off, need, 0.03, 0.02)
		hiss = bed_db - (VREF - FX_LOUD)
	var from: = voice_at + WORDS_AT + 0.05
	var to: = let_go - 0.25
	for i in int(floor(float(CRACKLES[set_]) * weak + randf())):
		var c: = _fx(("vx" if randf() < 0.5 else "kw") + "_crackle" if set_ == "jam" else set_ + "_crackle")
		if c == null:
			continue
		var at: = from + randf() * maxf(to - from, 0.0)
		var d: = minf(c.get_length(), let_go - at)
		if d > 0.03:
			_sound(c, at, band, _db("crackle", weak), post, 0.0, d, 0.0, 0.02 if d < c.get_length() else 0.0)

	var tail_set: = src if set_ != "jam" else ("kw" if randf() < 0.5 else "vx")
	var end: = let_go + _sound(_fx(tail_set + "_tail"), let_go, band, _db("tail", weak), post)
	if bool(st.get("net", false)) and randf() < 0.3:
		end = _other_station(end + randf_range(0.35, 0.8), band, post)
	_busy_until = _clock + end + GAP
	_said_at[line] = _clock
	said.append([line, k, post != null, int(n.kind), int(n.seq), hiss])
	if _log:
		print("[hqvoice] %s_%d %s, %s, signal %.2f, hiss %.1f dB, %.2f s, for %s #%d" % [line, k, "the post's speaker" if 
			post != null else "the radio", set_, 1.0 - weak, hiss, end, HighCommand.kind_name(int(n.kind)), int(n.seq)])



func _other_station(t: float, band: StringName, post: Node3D) -> float:
	var tr: = _fx("net_traffic")
	if tr == null:
		return t
	var cut: = minf(randf_range(0.45, 1.25), tr.get_length())
	_sound(tr, t, band, _db("traffic", 0.0), post, 0.0, cut, 0.0, 0.012)
	t += cut
	return t + _sound(_fx(("kw" if randf() < 0.5 else "vx") + "_tail"), t, band, _db("net_tail", 0.0), post)



func _db(kind: String, weak: float) -> float:
	var l: Vector2 = LEVEL[kind]
	return l.x + l.y * weak + randf_range(-1.5, 1.5) + VREF - FX_LOUD



func _post_base() -> Node3D:
	if not post_on or game == null or not is_instance_valid(game) or float(game.get("_cam_zoom")) > POST_ZOOM:
		return null
	var pivot = game.get("_cam_pivot")
	var sn = game.get("supply")
	if pivot == null or not is_instance_valid(pivot) or sn == null or not is_instance_valid(sn):
		return null
	var mine: = _my_side()
	var at: Vector3 = (pivot as Node3D).global_position
	var best: Node3D = null
	var bd: = POST_R * POST_R
	for f in sn.fobs:
		if not is_instance_valid(f) or f.team != mine or not f.built or f.hp <= 0.0 or not sn.is_main_fob(f):
			continue
		var d: = Vector2(f.global_position.x - at.x, f.global_position.z - at.z).length_squared()
		if d <= bd:
			bd = d
			best = f
	return best







func _sound(s: AudioStream, at: float, bus: StringName, db: float, post: Node3D, off: = 0.0, d: = -1.0, fi: = 0.0, 
		fo: = 0.0, brk: = -1.0) -> float:
	if s == null:
		return 0.0
	var dur: = s.get_length() - off if d < 0.0 else d
	_plan.append({"s": s, "at": _clock + at, "bus": bus, "db": db, "off": off, "d": dur, "fi": fi, "fo": fo, 
		"brk": _clock + brk if brk >= 0.0 else -1.0, "post": post})
	return dur




func _play(_delta: float) -> void :
	var i: = 0
	while i < _plan.size():
		var p: Dictionary = _plan[i]
		if _clock < float(p.at):
			i += 1
			continue
		_plan.remove_at(i)
		var late: = _clock - float(p.at)
		if late >= float(p.d):
			continue
		var pl: = _player(p.post)
		if pl == null:
			continue
		pl.set("stream", p.s)
		pl.set("bus", p.bus)
		pl.set("volume_db", float(p.db))
		pl.call("play", float(p.off) + late)
		_live.append({"pl": pl, "start": float(p.at), "d": float(p.d), "fi": float(p.fi), "fo": float(p.fo), 
			"db": float(p.db), "brk": float(p.brk)})
	var j: = 0
	while j < _live.size():
		var l: Dictionary = _live[j]
		var pl: Node = l.pl
		var t: = _clock - float(l.start)
		if not is_instance_valid(pl) or t >= float(l.d):
			if is_instance_valid(pl):
				pl.call("stop")
				_free(pl)
			_live.remove_at(j)
			continue
		var g: = 1.0
		if float(l.fi) > 0.0 and t < float(l.fi):
			g = t / float(l.fi)
		if float(l.fo) > 0.0 and t > float(l.d) - float(l.fo):
			g = minf(g, (float(l.d) - t) / float(l.fo))
		var b: = float(l.brk)
		if b >= 0.0 and _clock >= b and _clock < b + 0.04:
			g = 0.0
		pl.set("volume_db", float(l.db) + linear_to_db(maxf(g, 0.0001)))
		j += 1



func _player(post: Node3D) -> Node:
	if post != null:
		if not is_instance_valid(post):
			return null
		var p3: = AudioStreamPlayer3D.new()
		p3.unit_size = POST_UNIT
		p3.max_distance = POST_MAX
		p3.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		post.add_child(p3)
		p3.position = Vector3(0.0, POST_UP, 0.0)
		_post_nodes.append(p3)
		return p3
	if not _pool.is_empty():
		return _pool.pop_back()
	var p: = AudioStreamPlayer.new()
	add_child(p)
	return p


func _free(pl: Node) -> void :
	if pl is AudioStreamPlayer3D:
		_post_nodes.erase(pl)
		pl.queue_free()
	elif _pool.size() < 12:
		_pool.append(pl)
	else:
		pl.queue_free()



func _stream(path: String) -> AudioStream:
	if not _streams.has(path):
		_streams[path] = load(path) if ResourceLoader.exists(path) else null
	return _streams[path]



func _fx(kind: String) -> AudioStream:
	var n: = int(FX.get(kind, 0))
	if n <= 0:
		return null
	var i: = randi() % n
	var last: = int(_take.get("fx_" + kind, -1))
	if n > 1 and i == last:
		i = (i + 1 + randi() % (n - 1)) % n
	_take["fx_" + kind] = i
	return _stream(FX_DIR + "%s_%d.wav" % [kind, i])



func _cue() -> void :
	while not _cues.is_empty() and _clock >= float(_cues[0].at):
		var c: Dictionary = _cues.pop_front()
		if caption != null and is_instance_valid(caption):
			caption.call("say", String(WORDS.get(c.line, "")), float(c.speak), ALARM.has(c.line), String(c.line))



func hush() -> void :
	_plan.clear()
	_queue.clear()
	_cues.clear()
	if caption != null and is_instance_valid(caption):
		caption.call("clear_now")
	for l in _live:
		if is_instance_valid(l.pl):
			l.pl.call("stop")
			_free(l.pl)
	_live.clear()
	_busy_until = 0.0


func _exit_tree() -> void :
	for p in _post_nodes:
		if is_instance_valid(p):
			p.queue_free()
	_post_nodes.clear()
