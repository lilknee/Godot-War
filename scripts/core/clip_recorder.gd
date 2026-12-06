class_name ClipRecorder
extends Node

















































enum State{IDLE, ARMING, RECORDING, SAVING}


const MAX_S: = 180.0

const TAIL_WAIT_S: = 9.0

const OVER_TAIL_S: = 4.0


const MAX_BYTES: = 900 * 1000 * 1000

const KEEP: = "user://clips"


const LAG_S: = 0.35

const SEEN_LATE_S: = 0.12

const END_S: = 0.25

const PIECE_S: = 3.0

const KEPT_WORDS: Array[String] = ["RTS", "TV", "AI", "FPV"]
const SMALL_WORDS: Array[String] = ["and", "the", "of", "a", "in", "on", "at"]

static var enabled: = not UserArgs.args.has("--norec")

static var old_file: = UserArgs.args.has("--oldclipfile")

static var old_mark: = UserArgs.args.has("--oldrecmark")
static var i: ClipRecorder = null

static var tail_wait_s: = TAIL_WAIT_S
static var over_tail_s: = OVER_TAIL_S

static var send_override: = Callable()

static var _described: = false

var game: Node = null
var state: = State.IDLE
var hud: ClipRecHud = null
var share: ClipShare = null

var out: = ""
var title: = ""
var facts: = {}
var seconds: = 0.0

var error: = ""


var cut_by: = ""

var cut_from_us: = -1
var cut_to_us: = -1

var _dir: = ""


var _n0: = 0
var _seen: = 0
var _width: = 5

var _arrivals: Array = []

var _renames: = false
var _t_press: = 0.0
var _t_clean: = 0.0
var _t_stop: = 0.0
var _started_ms: = 0
var _end_at_ms: = 0

var _queue: Array[Dictionary] = []
var _pumping: = false


var _word: = ""
var _word_hold: = 0.0
var _shown_pct: = -1



static func press(of: Node) -> void :
	if not enabled or not ClipShare.enabled or ClipShare.wall() == "" or of == null or not is_instance_valid(of):
		return
	if i == null or not is_instance_valid(i):
		i = ClipRecorder.new()
		i.name = "ClipRecorder"
		i.game = of
		of.add_child(i)
	i.toggle()




static func match_over() -> void :
	if i != null and is_instance_valid(i) and (i.state == State.RECORDING or i.state == State.ARMING) and i._end_at_ms == 0:
		i._end_at_ms = Time.get_ticks_msec() + int(over_tail_s * 1000.0)



static func match_left() -> void :
	if i == null or not is_instance_valid(i):
		return
	if i.state == State.RECORDING:
		i._stop_and_save()
	elif i.state == State.ARMING:
		i._call_off("")




static func title_of(map: String, mode: String) -> String:
	var parts: = PackedStringArray()
	for w: String in [map, mode]:
		if w.strip_edges() != "":
			parts.append(_title_case(w))
	return " · ".join(parts) if not parts.is_empty() else "Defilade clip"


static func _title_case(s: String) -> String:
	var words: = PackedStringArray()
	for w in s.strip_edges().split(" ", false):
		if KEPT_WORDS.has(w.to_upper()):
			words.append(w.to_upper())
		elif SMALL_WORDS.has(w.to_lower()) and not words.is_empty():
			words.append(w.to_lower())
		else:
			words.append(w.substr(0, 1).to_upper() + w.substr(1).to_lower())
	return " ".join(words)


func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	hud = ClipRecHud.new()
	hud.name = "ClipRecHud"
	add_child(hud)
	set_process(false)
	_prune()



func _prune() -> void :
	var dir: = ProjectSettings.globalize_path(KEEP)
	if not DirAccess.dir_exists_absolute(dir):
		return
	var cutoff: = Time.get_unix_time_from_system() - 30.0 * 86400.0
	for f in DirAccess.get_files_at(dir):
		var path: = dir.path_join(f)
		if f.begins_with("defilade_") and f.ends_with(".mp4") and float(FileAccess.get_modified_time(path)) < cutoff:
			DirAccess.remove_absolute(path)


func _exit_tree() -> void :

	if state == State.ARMING or state == State.RECORDING:
		_clear_corner(false)
	if i == self:
		i = null


func toggle() -> void :
	match state:
		State.IDLE:
			_arm()
		State.ARMING:

			_call_off("RECORDING CALLED OFF")
		State.RECORDING:
			_stop_and_save()
		State.SAVING:
			hud.say("SAVING THE LAST CLIP  ·  ONE MOMENT", 2.5)



func _arm() -> void :
	var dir: = SteamFootage.live_dir()
	if dir == "":

		var why: = SteamFootage.why_not()
		print("[clips] R: Steam is not recording here (%s)" % why)
		PlayLog.note("REC", "no live recording: " + why)
		hud.help()
		return
	if not _described:

		_described = true
		PlayLog.note("REC", "Steam's recording: " + SteamFootage.describe(dir))
	error = ""
	_dir = dir
	var last: = SteamFootage.newest(dir)
	_n0 = int(last.get("n", 0))
	_width = int(last.get("width", 5))
	_seen = _n0
	_arrivals.clear()
	_renames = false
	_t_press = SteamFootage.now()
	_t_clean = 0.0
	_t_stop = 0.0
	_end_at_ms = 0

	facts = ClipShare.facts_of(game)
	title = title_of(String(facts.get("map", "")), String(facts.get("mode", "")))
	if old_mark:

		_t_clean = _t_press
		_started_ms = Time.get_ticks_msec()
		state = State.RECORDING
		hud.rec(_started_ms)
	else:
		state = State.ARMING
		_clear_corner(true)
		hud.cue()
	set_process(true)
	print("[clips] R: recording \"%s\" (Steam's footage in %s, its piece %d being written)" % [title, dir.get_file(), _n0 + 1])



func _call_off(word: String) -> void :
	state = State.IDLE
	_clear_corner(false)
	if word != "":
		hud.say(word, 2.0)
	else:
		hud.hush()
	_say_again()
	set_process(_pumping)




func _clear_corner(on: bool) -> void :
	if game == null or not is_instance_valid(game):
		return
	var corner: Variant = game.get(&"perf_overlay")
	if corner != null and is_instance_valid(corner) and (corner as Object).has_method(&"set_hush"):
		(corner as Object).call(&"set_hush", on)


func _path(n: int, stream: = 0) -> String:
	return _dir.path_join(SteamFootage.piece_name(stream, n, _width))






func _watch() -> void :
	if not _renames and FileAccess.file_exists(_path(_seen + 1) + ".tmp"):
		_renames = true
	var more: = 0
	while more < 8 and FileAccess.file_exists(_path(_seen + 1)):
		_seen += 1
		more += 1
		_arrivals.append([_seen, SteamFootage.now()])


func _process(_delta: float) -> void :
	if state == State.ARMING:
		_watch()
		if hud.cue_done():

			_t_clean = SteamFootage.now()
			_started_ms = Time.get_ticks_msec()
			state = State.RECORDING
	elif state == State.RECORDING:
		_watch()
		var ms: = Time.get_ticks_msec()
		if float(ms - _started_ms) / 1000.0 >= MAX_S or (_end_at_ms > 0 and ms >= _end_at_ms):
			_stop_and_save()
	elif state == State.IDLE and _pumping and share != null and is_instance_valid(share):
		if share.state == ClipShare.State.SENDING:
			var pct: = int(100.0 * float(share.sent_shown()) / float(maxi(1, share.total)))
			if pct != _shown_pct:
				_shown_pct = pct
				_tell("SENDING TO DEFILADE CLIPS  ·  %d%%" % pct)



func _stop_and_save() -> void :
	if state != State.RECORDING:
		return
	_t_stop = SteamFootage.now()
	state = State.SAVING
	_clear_corner(false)
	hud.say("SAVING THE CLIP")
	var tree: = get_tree()


	var until: int = Time.get_ticks_msec() + int(tail_wait_s * 1000.0)
	while Time.get_ticks_msec() < until:
		_watch()
		if not _arrivals.is_empty() and float(_arrivals[_arrivals.size() - 1][1]) > _t_stop:
			break
		await tree.process_frame
		if not is_inside_tree():
			return
	var plan: = _plan()
	PlayLog.note("REC", String(plan["said"]))
	if String(plan["why"]) != "":
		_fail(String(plan["why"]), not String(plan["why"]).begins_with("THAT WAS TOO SHORT"))
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(KEEP))
	out = KEEP.path_join("defilade_%d.mp4" % int(Time.get_unix_time_from_system()))
	var first: int = plan["first"]
	var last: int = plan["last"]
	var job: = {"ok": false, "error": "", "done": true}
	if not old_file:
		job = ClipCut.begin(_dir, first, last, out, int(plan["from_us"]), int(plan["to_us"]), MAX_BYTES, _width)
		while not bool(job["done"]):
			ClipCut.step(job)
			await tree.process_frame
			if not is_inside_tree():
				return
		if not bool(job["ok"]) and String(job["error"]).contains("nothing"):

			_fail("THAT WAS TOO SHORT TO SAVE  ·  RECORD A LITTLE LONGER", false)
			return
		if not bool(job["ok"]):
			PlayLog.note("REC", "the clip's file could not be written (%s): the first cutter's, from whole pieces  (%s)" % [String(job["error"]), SteamFootage.describe(_dir)])
	if not bool(job["ok"]):

		var run: Vector2i = plan["whole"]
		if run.x < 0:
			if old_file:
				_fail("THAT WAS TOO SHORT TO SAVE  ·  RECORD A LITTLE LONGER", false)
			else:
				_fail("THE CLIP COULD NOT BE SAVED  ·  %s" % String(job["error"]))
			return
		var fits: = SteamFootage.fit(_dir, run.x, run.y, MAX_BYTES)
		job = SteamFootage.cut_begin(_dir, run.x, fits, out)
		while not bool(job["done"]):
			SteamFootage.cut_step(job)
			await tree.process_frame
			if not is_inside_tree():
				return
		if not bool(job["ok"]):
			_fail("THE CLIP COULD NOT BE SAVED  ·  %s" % String(job["error"]))
			return
		cut_by = "pieces"
	else:
		cut_by = String(plan["by"])
	seconds = float(job["seconds"])
	cut_from_us = int(job.get("from_us", -1))
	cut_to_us = int(job.get("to_us", -1))
	var told: = facts.duplicate()

	told["duration"] = snappedf(seconds, 0.001)
	if int(job.get("width", 0)) > 0:
		told["width"] = int(job["width"])
		told["height"] = int(job["height"])
	print("[clips] R: a clip of %.1f s cut (%d MB, %s)" % [seconds, int(job["bytes"]) / 1000000, cut_by])
	PlayLog.note("REC", "a clip of %.1f s, %d KB, pieces %d to %d, cut by %s%s" % [seconds, int(job["bytes"]) / 1000, first, last, cut_by, 
		(", %d passed over" % int(job["passed"])) if int(job.get("passed", 0)) > 0 else ""])
	state = State.IDLE
	_queue.append({"out": out, "title": title, "facts": told})
	if _pumping:

		hud.say("CLIP SAVED  ·  IT GOES UP AFTER THE ONE BEFORE", 3.0)
	else:
		_pump()







func _plan() -> Dictionary:
	var plan: = {"first": -1, "last": -1, "from_us": -1, "to_us": -1, "whole": Vector2i(-1, -1), "by": "", "why": "", "said": ""}
	if _arrivals.is_empty():
		plan["why"] = "STEAM HAD NOTHING RECORDED FOR THAT"
		plan["said"] = "no piece of Steam's arrived between the first press and %.1f s after the second (its piece %d was being written)" % [SteamFootage.now() - _t_stop, _n0 + 1]
		return plan



	var seen_at: = {}
	for arr: Array in _arrivals:
		seen_at[int(arr[0])] = float(arr[1])
	var w0: = -1
	var w1: = -1
	var piece_s: = _piece_seconds()
	for n in range(_n0 + 1, _seen + 1):
		var at0: = float(seen_at.get(n, -1.0))


		if at0 < _t_clean + LAG_S + piece_s:
			continue


		var ended: = at0 if _renames else float(seen_at.get(n + 1, -1.0))
		if ended > 0.0 and ended <= _t_stop - END_S:
			if w0 < 0:
				w0 = n
			w1 = n
	plan["whole"] = Vector2i(w0, w1)
	if not _renames:


		plan["by"] = "pieces"
		plan["first"] = w0
		plan["last"] = w1
		plan["said"] = "no .tmp name seen: whole pieces %d to %d of %d arrivals" % [w0, w1, _arrivals.size()]
		if w0 < 0:
			plan["why"] = "THAT WAS TOO SHORT TO SAVE  ·  RECORD A LITTLE LONGER"
		return plan



	var ts: = SteamFootage.clock_of(_dir)
	var starts: = {}
	for n in range(maxi(1, _n0), _seen + 1):
		starts[n] = SteamFootage.piece_start_us(_path(n), ts)
	var apart: = INF
	var ties: = 0
	for arr: Array in _arrivals:
		var n: = int(arr[0])
		var s0: = int(starts.get(n, -1))
		if s0 < 0:
			continue

		var s1: = int(starts.get(n + 1, -1))
		var before: = int(starts.get(n - 1, -1))
		var end_us: = s1 if s1 >= 0 else (s0 + (s0 - before) if before >= 0 else s0 + int(piece_s * 1000000.0))
		apart = minf(apart, float(arr[1]) - float(end_us) / 1000000.0)
		ties += 1
	if ties == 0:
		plan["why"] = "STEAM'S RECORDING COULD NOT BE READ"
		plan["said"] = "none of %d arrived pieces could be read for its start" % _arrivals.size()
		return plan
	plan["by"] = "frame"
	plan["first"] = _n0 + 1
	plan["last"] = _seen
	plan["from_us"] = int((_t_clean - (apart - SEEN_LATE_S) + LAG_S) * 1000000.0)
	plan["to_us"] = int((_t_stop - apart - END_S) * 1000000.0)
	plan["said"] = "pieces %d to %d (%d seen to arrive), the recording's clock %.3f s behind this one; mark gone at %.3f, stop at %.3f: the clip may hold %.3f to %.3f s" % [
		_n0 + 1, _seen, _arrivals.size(), apart, _t_clean - apart, _t_stop - apart, float(plan["from_us"]) / 1000000.0, float(plan["to_us"]) / 1000000.0]
	if int(plan["to_us"]) <= int(plan["from_us"]):
		plan["why"] = "THAT WAS TOO SHORT TO SAVE  ·  RECORD A LITTLE LONGER"
	return plan



func _piece_seconds() -> float:
	var gaps: Array[float] = []
	for k in range(1, _arrivals.size()):
		var g: = float(_arrivals[k][1]) - float(_arrivals[k - 1][1])
		if g > 0.2 and g < 30.0:
			gaps.append(g)
	if gaps.is_empty():
		return PIECE_S
	gaps.sort()
	return gaps[gaps.size() / 2]




func _pump() -> void :
	if _pumping:
		return
	_pumping = true
	set_process(true)
	while not _queue.is_empty():
		var item: Dictionary = _queue[0]
		var said: = false
		while ClipShare.refused_now(game) != "":
			if not said:
				said = true
				_tell("CLIP SAVED  ·  IT GOES UP WHEN THE MATCH ENDS", 6.0)
			await get_tree().create_timer(2.0).timeout
			if not is_inside_tree():
				return
		_shown_pct = -1
		_tell("SENDING TO DEFILADE CLIPS")
		var sent: = false
		var word: = ""
		if send_override.is_valid():
			send_override.call(String(item["out"]), String(item["title"]), item["facts"])
			sent = true
		else:
			share = ClipShare.new()
			share.name = "ClipShareR"
			share.game = game
			share.quiet = true
			add_child(share)
			share.send(String(item["out"]), String(item["title"]), item["facts"])
			while share.state != ClipShare.State.DONE and share.state != ClipShare.State.FAILED:
				await share.changed
				if not is_inside_tree():
					return
			sent = share.state == ClipShare.State.DONE
			word = share.clip_url if sent else share.error
			share.queue_free()
			share = null
		_queue.pop_front()
		_sent(item, sent, word)
	_pumping = false
	set_process(state == State.ARMING or state == State.RECORDING)


func _sent(item: Dictionary, sent: bool, word: String) -> void :
	var name_of: = String(item["title"])
	if sent:
		_tell("ON DEFILADE CLIPS  ·  %s" % name_of.to_upper(), 7.0)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(String(item["out"])))
		print("[clips] R: \"%s\" is on Defilade Clips %s" % [name_of, word])
		PlayLog.note("REC", "on Defilade Clips: %s" % name_of)
	else:

		error = word
		_tell("CLIP NOT SENT  ·  %s" % word, 9.0)
		print("[clips] R: not sent (%s); kept at %s" % [word, String(item["out"])])
		PlayLog.note("REC", "not sent: %s" % word)




func _tell(text: String, hold: = 0.0) -> void :
	_word = text
	_word_hold = hold
	if state == State.IDLE:
		hud.say(text, hold)
		if hold > 0.0:
			_word = ""



func _say_again() -> void :
	if _word != "" and state == State.IDLE and not hud.shown():
		hud.say(_word, _word_hold)
		if _word_hold > 0.0:
			_word = ""




func _fail(word: String, told: = true) -> void :
	error = word
	state = State.IDLE
	hud.say(word, 6.0)
	print("[clips] R: %s" % word)
	PlayLog.note("REC", ("failed: %s  (%s)" % [word, SteamFootage.describe(_dir)]) if told else ("nothing saved: %s" % word))
	set_process(_pumping)
