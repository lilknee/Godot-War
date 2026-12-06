class_name ReportBudget
extends RefCounted

















































const EARLY_ACCESS: = preload("res://scripts/core/early_access.gd")

const ERROR_CAP: = 5
const SESSION_CAP: = 50
const LOG_CAP: = 3

const TAIL_KB: = 64
const HEAD_KB: = 8
const TAIL_FRESH_MS: = 2000
const TAIL_HIDE_MS: = 400
const EARNED_MS: = 250
const REPORT_FILES_CAP: = 5
const SESSION_FILES_MB: = 20
const HEAVY_EVERY_MS: = 600000
const SHOT_MAX_PX: = 1920
const SHOT_FULL_N: = 10
const SHOT_SMALL_PX: = 1280
const METRICS_ONE_IN: = 10
const PUBLIC_ONE_IN: = 100
const PUBLIC_ERROR_CAP: = 1
const PUBLIC_SESSION_CAP: = 10
const PUBLIC_FILES_MB: = 3
const PUBLIC_ENVIRONMENT: = "earlyaccess"
const TAIL_FILE: = "user://logs/report-tail.log"
const PACK_FILE: = "user://report-files.zip"

static var _mutex: = Mutex.new()

static var _numbers: = RegEx.create_from_string("0x[0-9a-fA-F]+|[0-9]+")
static var _seen: = {}
static var _sent: = 0
static var _tails: = 0
static var _reports: = 0

static var _files_bytes: = 0

static var _sent_to: = {}

static var _heavy: = {}
static var _heavy_n: = 0
static var _heavy_ms: = -1

static var last_bytes: = 0
static var _cap: = true
static var _tail: = true
static var _log_path: = ""
static var _tail_path: = ""
static var _tail_on: = false
static var _tail_pos: = 0
static var _fresh_ms: = 0
static var _hidden_ms: = 0
static var _earned_ms: = -100000
static var _earned_thread: = -1
static var _always: = -1
static var _metrics: = -1

static var record: = false
static var decisions: Array = []

static var force_demo: = false






static var closed_demo: bool = not UserArgs.args.has("--publicdemo")

static var force_public: = false


static var _public: = -1
static var _in_sample: = -1

static var _lean: = -1


static var log_source: = ""







const LOST_HOLD_MS: = 10000
static var lost_tail: bool = not UserArgs.args.has("--oldlosttail")

static var _lost_ms: = -1







static func begin(sdk: Object) -> void :
	_cap = not UserArgs.args.has("--noreportcap")
	_tail = not UserArgs.args.has("--noreporttail")


	_public = -1
	_in_sample = -1
	in_sample()
	_lean = -1
	lean_demo()
	_tail_on = false
	var setting: = String(ProjectSettings.get_setting("debug/file_logging/log_path", "user://logs/godot.log"))
	_log_path = ProjectSettings.globalize_path(log_source if log_source != "" else setting)
	if bool(ProjectSettings.get_setting("sentry/options/attach_log", false)):
		push_warning("[report] sentry/options/attach_log is on: every report carries the whole log as well")
	if not FileAccess.file_exists(_log_path):
		return
	var path: = _log_path
	if _tail:
		_tail_path = ProjectSettings.globalize_path(TAIL_FILE)
		_mutex.lock()
		_write_tail()
		_mutex.unlock()
		path = _tail_path
	var a: Variant = ClassDB.class_call_static("SentryAttachment", "create_with_path", path)
	if a == null:
		return
	a.set("filename", "godot-tail.log" if _tail else "godot.log")
	a.set("content_type", "text/plain")
	sdk.call("add_attachment", a)
	_tail_on = true



static func end() -> void :
	_tail_on = false



static func reset() -> void :
	_mutex.lock()
	_seen.clear()
	_sent = 0
	_tails = 0
	_reports = 0
	_files_bytes = 0
	_sent_to.clear()
	_heavy.clear()
	_heavy_n = 0
	_heavy_ms = -1
	last_bytes = 0
	_earned_ms = -100000
	_always = -1
	_lost_ms = -1
	decisions.clear()
	_mutex.unlock()
	_metrics = -1
	_public = -1
	_in_sample = -1
	_lean = -1







static func admit(event: Object) -> bool:
	var raw: = _raw(event)
	var sig: = fold_numbers(raw)
	_mutex.lock()
	var n: = int(_seen.get(sig, 0)) + 1
	_seen[sig] = n


	if lost_tail and _cap:
		var now: = Time.get_ticks_msec()
		var first: = _lost_ms < 0 and LostCard.lost_line(raw)
		if first or (_lost_ms >= 0 and now - _lost_ms < LOST_HOLD_MS):
			var sent: = false
			if first:
				_lost_ms = now


				sent = not (_public == 1 and _in_sample != 1)
				if _tail_on and _tail:
					_write_tail()
				_hidden_ms = 0
				_earned_ms = now
				_earned_thread = OS.get_thread_caller_id()
				if sent:
					_sent += 1
			elif _tail_on and _tail:


				_write_tail()
				_hidden_ms = 0
			if record:
				decisions.append({"sig": sig, "n": n, "kept": sent, "tail": sent, "lost": true})
			_mutex.unlock()
			if sent:
				event.call("set_tag", "log", "tail" if _tail else "whole")
				event.call("set_tag", "sig_n", str(n))
			return sent


	var pub: bool = _public == 1

	var always: = _always == OS.get_thread_caller_id()
	if always:
		_always = -1


	var lean: bool = _lean == 1
	var cap_one: int = PUBLIC_ERROR_CAP if pub or (lean and not always) else ERROR_CAP
	var cap_all: int = PUBLIC_SESSION_CAP if pub or lean else SESSION_CAP
	var keep: = not _cap or (n <= cap_one and (_sent < cap_all or (lean and always)))
	if pub and _cap and _in_sample != 1:
		keep = false
	var tail: = false
	if keep:
		_sent += 1
		tail = always or (n == 1 and _tails < LOG_CAP and not pub and not lean)
		if tail and not always:
			_tails += 1
		_dress(tail)
	if record:
		decisions.append({"sig": sig, "n": n, "kept": keep, "tail": tail})
	_mutex.unlock()
	if keep:
		event.call("set_tag", "log", ("tail" if tail else "none") if _tail else "whole")
		event.call("set_tag", "sig_n", str(n))
	return keep




static func tail_next() -> void :
	_mutex.lock()
	_always = OS.get_thread_caller_id()
	_mutex.unlock()



static func signature(event: Object) -> String:
	return fold_numbers(_raw(event))



static func _raw(event: Object) -> String:
	var s: = String(event.get("message"))
	if int(event.call("get_exception_count")) > 0:
		s += "|" + String(event.call("get_exception_value", 0))
	return s


static func fold_numbers(s: String) -> String:
	return _numbers.sub(s, "#", true)



static func decisions_copy() -> Array:
	_mutex.lock()
	var out: = decisions.duplicate(true)
	_mutex.unlock()
	return out








static func _dress(tail: bool) -> void :
	if not _tail_on or not _tail:
		return
	var me: = OS.get_thread_caller_id()
	var now: = Time.get_ticks_msec()
	if tail:
		_write_tail()
		_earned_ms = now
		_earned_thread = me
		return
	if _earned_thread != me and now - _earned_ms < EARNED_MS:
		return
	if FileAccess.file_exists(_tail_path):
		DirAccess.remove_absolute(_tail_path)
	_hidden_ms = maxi(now, 1)




static func dress_report(files: bool) -> void :
	_mutex.lock()
	_dress(files)
	_mutex.unlock()






static func tick() -> void :
	if not _tail_on or not _tail:
		return
	_mutex.lock()
	var now: = Time.get_ticks_msec()
	if now - _earned_ms >= EARNED_MS:
		if _hidden_ms > 0:
			if now - _hidden_ms >= TAIL_HIDE_MS:
				_write_tail()
		elif now - _fresh_ms >= TAIL_FRESH_MS:
			_grow_tail()
	_mutex.unlock()




static func _write_tail() -> void :
	var f: = FileAccess.open(_log_path, FileAccess.READ)
	if f == null:
		return
	var n: = f.get_length()
	var body: = PackedByteArray()
	if n <= TAIL_KB * 1024:
		body = f.get_buffer(n)
	else:
		var head: = f.get_buffer(HEAD_KB * 1024)
		head = head.slice(0, head.rfind(10) + 1)
		var room: = TAIL_KB * 1024 - head.size()
		f.seek(n - room)
		var last: = f.get_buffer(room)
		last = last.slice(last.find(10) + 1)
		body = head
		body.append_array(("\n[... %d KB of the log left out: its last %d KB follow ...]\n\n" % [
			(n - head.size() - last.size()) / 1024, last.size() / 1024]).to_utf8_buffer())
		body.append_array(last)
	f.close()
	var out: = FileAccess.open(_tail_path, FileAccess.WRITE)
	if out == null:
		return
	out.store_buffer(body)
	out.close()
	_tail_pos = n
	_fresh_ms = Time.get_ticks_msec()
	_hidden_ms = 0





static func _grow_tail() -> void :
	_fresh_ms = Time.get_ticks_msec()
	var f: = FileAccess.open(_log_path, FileAccess.READ)
	if f == null:
		return
	var n: = f.get_length()
	if n == _tail_pos:
		f.close()
		return
	var out: FileAccess = null
	if n > _tail_pos and FileAccess.file_exists(_tail_path):
		out = FileAccess.open(_tail_path, FileAccess.READ_WRITE)
	if out == null or out.get_length() + n - _tail_pos > 2 * TAIL_KB * 1024:
		f.close()
		if out != null:
			out.close()
		_write_tail()
		return
	f.seek(_tail_pos)
	var more: = f.get_buffer(n - _tail_pos)
	f.close()
	out.seek_end()
	out.store_buffer(more)
	out.close()
	_tail_pos = n



static func tail_path() -> String:
	return _tail_path







static func report_files() -> bool:
	_reports += 1
	last_bytes = 0
	if not _cap:
		return true
	if UserArgs.args.has("--oldreportfiles"):
		return _reports <= REPORT_FILES_CAP
	return _files_bytes < (PUBLIC_FILES_MB if public_build() else SESSION_FILES_MB) * 1048576





static func heavy(path: String) -> void :
	if path != "" and not _heavy.has(path):
		_heavy[path] = _heavy_n
		_heavy_n += 1









static func pack(paths: Array) -> Array:
	if UserArgs.args.has("--noreportpack") or paths.is_empty():
		return paths
	var old: = UserArgs.args.has("--oldreportfiles")
	var out: = ProjectSettings.globalize_path(PACK_FILE)
	var zp: = ZIPPacker.new()
	if zp.open(out) != OK:
		return paths
	var n: = 0
	var war: = ""
	for p in paths:
		var path: = String(p)
		if not old and _heavy.has(path):
			if int(_heavy[path]) >= 0 and (war == "" or int(_heavy[path]) > int(_heavy[war])):
				war = path
			continue
		n += _zip_from(zp, path, 0 if old else int(_sent_to.get(path, 0)))
	if war != "" and (_heavy_ms < 0 or Time.get_ticks_msec() - _heavy_ms >= HEAVY_EVERY_MS):
		var top: = int(_heavy[war])
		n += _zip_from(zp, war, 0)
		_heavy_ms = Time.get_ticks_msec()
		for h in _heavy:
			if int(_heavy[h]) <= top:
				_heavy[h] = -1
	zp.close()
	if n == 0:
		return []
	var f: = FileAccess.open(out, FileAccess.READ)
	if f != null:
		last_bytes += f.get_length()
		_files_bytes += f.get_length()
		f.close()
	return [out]




static func _zip_from(zp: ZIPPacker, path: String, from: int) -> int:
	var f: = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return 0
	var size: = f.get_length()
	if size < from:
		from = 0
	if size == from:
		f.close()
		return 0
	f.seek(from)
	var bytes: = f.get_buffer(size - from)
	f.close()
	_sent_to[path] = size
	var name: = path.get_file()
	if from > 0:
		name = "%s.from-%d.%s" % [name.get_basename(), from, name.get_extension()]
	zp.start_file(name)
	zp.write_file(bytes)
	zp.close_file()
	return 1






static func shot_jpg(shot: Image) -> PackedByteArray:
	if shot == null or shot.is_empty():
		return PackedByteArray()
	var img: = shot
	var most: = SHOT_MAX_PX
	if (_reports > SHOT_FULL_N or public_build()) and not UserArgs.args.has("--oldreportfiles"):
		most = SHOT_SMALL_PX
	var side: = maxi(shot.get_width(), shot.get_height())
	if side > most and not UserArgs.args.has("--noreportpack"):
		img = Image.new()
		img.copy_from(shot)
		var k: = float(most) / float(side)
		img.resize(maxi(1, roundi(shot.get_width() * k)), maxi(1, roundi(shot.get_height() * k)), 
			Image.INTERPOLATE_BILINEAR)
	var jpg: = img.save_jpg_to_buffer(0.8)
	last_bytes += jpg.size()
	_files_bytes += jpg.size()
	return jpg

















static func metrics_wanted() -> bool:
	if _metrics < 0:
		if public_build():

			_metrics = 1 if in_sample() else 0
		elif demo_build() and not UserArgs.args.has("--olddemometrics") and not UserArgs.args.has("--noreportsample"):
			_metrics = 0
		else:
			var all: = UserArgs.args.has("--noreportsample") or not demo_build() or closed_demo
			_metrics = 1 if all or sampled(install_key()) else 0
	return _metrics == 1





static func demo_build() -> bool:
	if force_demo or UserArgs.args.has("--reportdemo"):
		return true
	if String(ProjectSettings.get_setting("sentry/options/environment", "")) == "demo":
		return true
	return OS.has_feature("demo") and not OS.has_feature("tester")



















static func public_build() -> bool:
	if _public < 0:
		var env: = String(ProjectSettings.get_setting("sentry/options/environment", ""))
		_public = 1 if (force_public or UserArgs.args.has("--reportpublic")
			or env == PUBLIC_ENVIRONMENT or EARLY_ACCESS.build()) else 0
	return _public == 1




static func in_sample() -> bool:
	if _in_sample < 0:
		var all: = UserArgs.args.has("--noreportsample") or not public_build()
		_in_sample = 1 if all or sampled(install_key(), PUBLIC_ONE_IN) else 0
	return _in_sample == 1




static func logs_wanted() -> bool:
	return in_sample() and not lean_demo()










static func lean_demo() -> bool:
	if _lean < 0:
		_lean = 1 if (demo_build() and not public_build() and not UserArgs.args.has("--olddemoerrors")) else 0
	return _lean == 1



static func one_in() -> int:
	if public_build():
		return PUBLIC_ONE_IN
	return METRICS_ONE_IN if demo_build() and not closed_demo else 1




static func install_key() -> String:
	var c: = ConfigFile.new()
	if PlainVar.load_config(c, "user://sentry.dat") == OK:
		var id: = String(c.get_value("main", "installation_id", ""))
		if id != "":
			return id
	return OS.get_unique_id()




static func sampled(key: String, n: int = METRICS_ONE_IN) -> bool:
	return key != "" and key.sha256_text().substr(0, 8).hex_to_int() % maxi(n, 1) == 0
