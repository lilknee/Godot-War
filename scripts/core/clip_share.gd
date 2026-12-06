class_name ClipShare
extends Node

































const WALL: = "https://defilade-clips.defilade-clips.workers.dev"
const PREFS: = "user://clips.cfg"
const EXTS: Array[String] = ["mp4", "mov", "webm", "mkv", "m4v"]

const RECENT_DAYS: = 30
const RECENT_MAX: = 7
const LOOK_MAX: = 6000

const PART_TRIES: = 4


enum State{IDLE, STARTING, LINKING, SENDING, DONE, FAILED}


signal changed()








static var enabled: = not UserArgs.args.has("--noclips") and not OS.has_feature("demo") and not UserArgs.args.has("--demo")\
and not (((OS.has_feature("tester") and not OS.has_feature("earlyaccess")) or UserArgs.args.has("--playtestfront"))
	and not UserArgs.args.has("--noplaytestfront"))


static var silent: = false
static var last_opened: = ""

static var last_how: = ""
static var recent_override: Array[Dictionary] = []


var game: Node = null


var quiet: = false
var state: = State.IDLE

var who: = ""

var code: = ""
var link_url: = ""

var sent: = 0
var total: = 0
var part_bytes: = 0
var part_started_ms: = 0

var speed: = 0.0

var clip_url: = ""
var clip_path: = ""
var error: = ""

var _token: = ""
var _secret: = ""
var _stop: = false



static func wall() -> String:
	for a in UserArgs.args:
		if a.begins_with("--clipswall="):
			return a.get_slice("=", 1).rstrip("/")
	return WALL



static func usable() -> bool:
	return enabled and wall() != ""



static func refused_now(game: Node) -> String:
	if Net.role != Net.Role.OFF and game != null and not bool(game.get("match_over")):
		return "In an online match, share from the end screen. An upload now would slow everyone's game."
	return ""


func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	var prefs: = ConfigFile.new()
	if PlainVar.load_config(prefs, PREFS) == OK and str(prefs.get_value("wall", "at", "")) == wall():
		_token = str(prefs.get_value("wall", "token", ""))
		who = str(prefs.get_value("wall", "who", ""))








static func recent() -> Array[Dictionary]:
	if not recent_override.is_empty():
		return recent_override
	var found: Array[Dictionary] = []
	var since: int = int(Time.get_unix_time_from_system()) - RECENT_DAYS * 86400
	var looks: Array[int] = [LOOK_MAX]
	var home: = OS.get_environment("USERPROFILE") if OS.get_name() == "Windows" else OS.get_environment("HOME")
	var deep: = PackedStringArray([OS.get_system_dir(OS.SYSTEM_DIR_MOVIES)])
	if home != "":
		deep.append(home.path_join("Medal").path_join("Clips"))

	deep.append(ProjectSettings.globalize_path(ClipRecorder.KEEP))
	for d in deep:
		_look(d, 3, since, found, looks)
	for d in [OS.get_system_dir(OS.SYSTEM_DIR_DESKTOP), OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)]:
		_look(str(d), 0, since, found, looks)
	found.sort_custom( func(a: Dictionary, b: Dictionary) -> bool: return int(a["at"]) > int(b["at"]))
	if found.size() > RECENT_MAX:
		found.resize(RECENT_MAX)
	return found


static func _look(dir: String, deeper: int, since: int, into: Array[Dictionary], looks: Array[int]) -> void :
	if dir == "" or looks[0] <= 0 or not DirAccess.dir_exists_absolute(dir):
		return
	for f in DirAccess.get_files_at(dir):
		looks[0] -= 1
		if looks[0] <= 0:
			return
		if not EXTS.has(f.get_extension().to_lower()):
			continue
		var path: = dir.path_join(f)
		var at: int = FileAccess.get_modified_time(path)
		if at < since:
			continue
		var bytes: int = FileAccess.get_size(path)
		if bytes > 0:
			into.append({"path": path, "name": f, "at": at, "bytes": bytes})
	if deeper <= 0:
		return
	for d in DirAccess.get_directories_at(dir):
		if not d.begins_with("."):
			_look(dir.path_join(d), deeper - 1, since, into, looks)



static func title_of(file_name: String) -> String:
	return file_name.get_basename().replace("_", " ").replace("-", " ").strip_edges().left(90)







func _ask(method: int, path: String, body: Variant = null, raw: = PackedByteArray(), wait_s: = 30.0) -> Dictionary:
	var req: = HTTPRequest.new()
	req.process_mode = Node.PROCESS_MODE_ALWAYS
	req.use_threads = true
	req.timeout = wait_s
	add_child(req)
	var headers: = PackedStringArray()
	if _token != "":
		headers.append("Authorization: Bearer " + _token)
	var started: int
	if raw.is_empty():
		headers.append("Content-Type: application/json")
		started = req.request(wall() + path, headers, method, JSON.stringify(body) if body != null else "")
	else:
		headers.append("Content-Type: application/octet-stream")
		started = req.request_raw(wall() + path, headers, method, raw)
	if started != OK:
		req.queue_free()
		return {"ok": false, "http": 0, "error": "The game could not start the request."}
	var got: Array = await req.request_completed
	req.queue_free()
	var result: int = got[0]
	var status: int = got[1]
	var bytes: PackedByteArray = got[3]
	if result != HTTPRequest.RESULT_SUCCESS:
		return {"ok": false, "http": 0, "error": "The clip wall could not be reached. Check the connection and try again."}
	var data: = {}
	var json: = JSON.new()
	if json.parse(bytes.get_string_from_utf8()) == OK and json.data is Dictionary:
		data = json.data
	data["http"] = status
	data["ok"] = status >= 200 and status < 300
	if not bool(data["ok"]) and not data.has("error"):
		data["error"] = "The clip wall said no (%d)." % status
	return data


func _keep(token: String, name: String) -> void :
	_token = token
	who = name
	var prefs: = ConfigFile.new()
	PlainVar.load_config(prefs, PREFS)
	prefs.set_value("wall", "at", wall())
	prefs.set_value("wall", "token", token)
	prefs.set_value("wall", "who", name)
	prefs.save(PREFS)




func open_url(url: String) -> void :
	last_opened = url
	if silent:
		last_how = "silent"
		return
	if SteamLink.i != null and SteamLink.i.on and SteamLink.i.open_web(url, true):
		last_how = "overlay"
		return
	OS.shell_open(url)
	last_how = "browser"








static func open_tv(host: Node, path: = "/") -> String:
	if not enabled or wall() == "" or host == null or not is_instance_valid(host) or not host.is_inside_tree():
		return ""
	var door: = ClipShare.new()
	door.name = "ClipShareDoor"
	host.add_child(door)
	last_how = ""
	await door.open_page(path)
	if is_instance_valid(door):
		door.queue_free()
	return last_how







func open_page(path: String) -> void :
	var url: = wall() + path
	if _token == "":
		await _quiet_sign_in()
	if _token != "":
		var k: Dictionary = await _ask(HTTPClient.METHOD_POST, "/api/game/web-key", {})
		if bool(k["ok"]) and k.has("key"):
			url = "%s/auth/game?k=%s&next=%s" % [wall(), str(k["key"]), path.uri_encode()]
	open_url(url)




func _quiet_sign_in() -> bool:
	var me: Dictionary = await _ask(HTTPClient.METHOD_GET, "/api/me")
	if not bool(me["ok"]):
		error = str(me["error"])
		return false
	if me.get("user") is Dictionary:
		who = str((me["user"] as Dictionary).get("name", who))
		return true
	_token = ""
	if bool(me.get("ticket_auth", false)) and SteamLink.i != null and SteamLink.i.on:
		var ticket: String = await SteamLink.i.web_ticket("defilade-clips")
		if ticket != "":
			var s: Dictionary = await _ask(HTTPClient.METHOD_POST, "/api/game/session", 
				{"ticket": ticket, "app_id": SteamLink.app_id(), "name": SteamLink.i.my_name})
			if bool(s["ok"]) and s.has("token"):
				_keep(str(s["token"]), str((s.get("user", {}) as Dictionary).get("name", "")))
				return true
	return false



func _sign_in() -> bool:
	error = ""
	if await _quiet_sign_in():
		return true
	if error != "":
		return false
	if quiet:
		error = "Steam did not sign this game in. Start it through Steam and try again."
		return false

	var l: Dictionary = await _ask(HTTPClient.METHOD_POST, "/api/game/link", {})
	if not bool(l["ok"]):
		error = str(l["error"])
		return false
	code = str(l.get("code", ""))
	_secret = str(l.get("secret", ""))
	link_url = str(l.get("url", ""))
	state = State.LINKING
	changed.emit()
	open_url(link_url)
	var until: int = Time.get_ticks_msec() + int(l.get("minutes", 15)) * 60000
	while not _stop and Time.get_ticks_msec() < until:
		await get_tree().create_timer(2.0).timeout
		if _stop:
			break
		var c: Dictionary = await _ask(HTTPClient.METHOD_POST, "/api/game/link/claim", {"code": code, "secret": _secret})
		if bool(c["ok"]) and c.has("token"):
			_keep(str(c["token"]), str((c.get("user", {}) as Dictionary).get("name", "")))
			return true
		if not bool(c["ok"]) and int(c["http"]) != 0:
			break
	if not _stop:
		error = "The link was not confirmed in time. Press SHARE A CLIP again."
	return false



func _facts() -> Dictionary:
	return facts_of(game)





const MODE_WORD: = {MatchConfig.Mode.RTS: "SKIRMISH RTS", MatchConfig.Mode.CAMPAIGN: "FRONTLINES", 
	MatchConfig.Mode.SANDBOX: "SANDBOX"}








static func match_words(game: Node) -> PackedStringArray:
	var out: = PackedStringArray(["", ""])
	var c: Variant = game.get("cfg") if game != null and is_instance_valid(game) else null
	if c == null or game.get("arena") == null or bool(game.get("_menu_backdrop")):
		return out
	var mode: = int(c.mode)
	var layout: = int(c.layout)
	var style: = int(c.style)
	var ground: = int(c.sandbox_ground)
	if ground >= 0 and ground < SandboxGround.NAME.size():
		out[0] = String(SandboxGround.NAME[ground])
	elif mode == MatchConfig.Mode.CAMPAIGN:
		out[0] = ""
	elif layout == MatchConfig.Layout.COUNTRY and style == MatchConfig.Style.DESERT:
		out[0] = String(TesterMenu.MAP_NAME[TesterMenu.Map.DESERT])
	elif layout == MatchConfig.Layout.FARMLAND and style == MatchConfig.Style.SNOW:
		out[0] = String(TesterMenu.MAP_NAME[TesterMenu.Map.FARMS])
	elif layout == MatchConfig.Layout.TOWNS and bool(c.real_east) and not bool(c.capital):


		out[0] = String(TesterMenu.MAP_NAME[TesterMenu.Map.REALEAST])
	else:
		out[0] = String(MatchConfig.LAYOUT_NAME[clampi(layout, 0, MatchConfig.LAYOUT_NAME.size() - 1)])
	out[1] = String(MODE_WORD[mode]) if MODE_WORD.has(mode) else String(c.mode_word())


	if bool(c.tutorial):
		out[1] = "TUTORIAL"
	elif mode == MatchConfig.Mode.RTS and TesterMenu.DEMO_FRONT.on:
		out[1] = String(TesterMenu.DEMO_FRONT.SKIRMISH_WORD)
	return out



static func facts_of(game: Node) -> Dictionary:
	var out: = {"build": ("v" + BuildStamp.VERSION) if BuildStamp.VERSION != "" else "source"}
	var words: = match_words(game)
	if words[0] != "":
		out["map"] = words[0]
	if words[1] != "":
		out["mode"] = words[1]
	return out


func _fail(why: String) -> void :
	error = why
	state = State.FAILED
	changed.emit()






func send(path: String, title: String, facts: = {}) -> void :
	if busy():
		return
	_stop = false
	error = ""
	clip_url = ""
	clip_path = ""
	sent = 0
	total = 0
	part_bytes = 0
	state = State.STARTING
	changed.emit()
	if not await _sign_in():
		if _stop:
			state = State.IDLE
			changed.emit()
		else:
			_fail(error if error != "" else "The wall does not know this game yet. Try again.")
		return
	var f: = FileAccess.open(path, FileAccess.READ)
	if f == null:
		_fail("That file could not be opened. Is it still being recorded?")
		return
	total = f.get_length()
	sent = 0
	speed = 0.0
	part_bytes = 0
	state = State.SENDING
	changed.emit()
	var ask: Dictionary = facts.duplicate() if not facts.is_empty() else _facts()
	ask["bytes"] = total
	ask["filename"] = path.get_file()
	ask["title"] = title
	var start: Dictionary = await _ask(HTTPClient.METHOD_POST, "/api/uploads", ask)
	if not bool(start["ok"]):
		_fail(str(start["error"]))
		return
	var id: = str(start.get("id", ""))
	var size: int = int(start.get("part_bytes", 0))
	var parts: int = int(start.get("parts", 0))
	if id == "" or size <= 0 or parts <= 0:
		_fail("The clip wall answered with something the game does not understand.")
		return
	var began: int = Time.get_ticks_msec()
	for n in range(1, parts + 1):
		f.seek((n - 1) * size)
		var bytes: PackedByteArray = f.get_buffer(mini(size, total - (n - 1) * size))
		part_bytes = bytes.size()
		var landed: = false
		for go in PART_TRIES:
			if _stop:
				break
			part_started_ms = Time.get_ticks_msec()
			changed.emit()
			var r: Dictionary = await _ask(HTTPClient.METHOD_PUT, "/api/uploads/%s/parts/%d" % [id, n], null, bytes, 600.0)
			if bool(r["ok"]):
				landed = true
				break
			var status: int = int(r["http"])
			if status >= 400 and status < 500 and status != 429:
				_fail(str(r["error"]))
				return
			error = str(r["error"])
			await get_tree().create_timer(1.5 * float(go + 1)).timeout
		if _stop:
			await _ask(HTTPClient.METHOD_DELETE, "/api/uploads/" + id)
			state = State.IDLE
			changed.emit()
			return
		if not landed:
			await _ask(HTTPClient.METHOD_DELETE, "/api/uploads/" + id)
			_fail(error if error != "" else "The upload stopped part way. Try again.")
			return
		sent = mini(n * size, total)
		part_bytes = 0
		speed = float(sent) / maxf(0.5, float(Time.get_ticks_msec() - began) / 1000.0)
		changed.emit()
	var done: Dictionary = await _ask(HTTPClient.METHOD_POST, "/api/uploads/%s/done" % id, {}, PackedByteArray(), 120.0)
	if not bool(done["ok"]):
		_fail(str(done["error"]))
		return
	clip_path = "/c/" + id
	clip_url = wall() + clip_path
	state = State.DONE
	PlayLog.note("CLIP", "sent to the wall: %s (%.0f MB)" % [clip_url, float(total) / 1048576.0])
	changed.emit()



func stop() -> void :
	_stop = true



func busy() -> bool:
	return state == State.STARTING or state == State.LINKING or state == State.SENDING




func sent_shown() -> int:
	if state != State.SENDING or part_bytes <= 0:
		return sent
	var rate: float = speed if speed > 0.0 else 600000.0
	var guess: int = int(rate * float(Time.get_ticks_msec() - part_started_ms) / 1000.0)
	return sent + mini(guess, int(float(part_bytes) * 0.95))
