class_name PatchNotes
extends RefCounted







































const BAKED: = "[{\"version\":\"0.1.212\",\"date\":\"2026-12-04\",\"text\":\"v0.1.212\\n2026-12-04\\n\\ncrash fixes\\n- the game no longer crashes in its first seconds after launch on some pcs, it was the sound starting up while the menu music played\\n- with a fan translation installed the game no longer crashes every time you close it\\n- RESTART no longer carries the last match into the new one. a burning ammo truck, falling bombs, missiles and shells in the air are gone when the new match starts and can no longer blow up your new base or your first truck\\n- switching to fullscreen or turning VSYNC on or off now lets the screen settle before the game draws again, which should stop the crash some of you got right after the switch\\n\\nfixes\\n- a second match in the same session now loads its effects a few at a time, which should stop the long freeze as it starts\\n- fixed an error at launch on some pcs that kept a few parts of the game from starting\\n\\nfill the screen\\n- new FILL SCREEN option in OPTIONS under INTERFACE. turn it on and the black bars on an ultrawide monitor or a taller laptop screen become more of the battlefield\\n- nothing you saw before moves or changes size, the bars just turn into more map. wider screens see more to the sides and taller ones more above and below\\n- the battle fills the screen, the menus keep their shape\\n- zoomed all the way out a wide screen sees as much ground as a normal screen does, just wider and a bit shorter\\n- off by default, so nothing changes until you turn it on\\n\\ntactical pause\\n- press SPACE in the skirmish or the TUTORIAL to pause the battle. you can still move and turn the camera, select your men, give orders, set waypoints, build and buy units while it is paused\\n- press SPACE again and everyone carries out what you told them\\n- the PAUSE button is in the top left too, next to the other buttons\\n- the ai gets nothing out of a pause either. its plans and timers stop with the game, so a long pause no longer makes it give up an attack or surrender early\\n\"},{\"version\":\"0.1.211\",\"date\":\"2026-12-03\",\"text\":\"v0.1.211\\n2026-12-03\\n\\ncrash fixes\\n- the most common crash is fixed, the one where the game closed in the middle of a match with no warning. that was a bug in how the engine handles something that is already gone\\n- a second mid match crash is fixed too, it came from a light going out next to something that had just changed\\n- turning vsync off, or switching between fullscreen and windowed, no longer freezes the picture while the game keeps running\\n- windows runs on a new build of the engine for this, so if the game does not start or crashes more after this update please tell me right away\\n\\nradio\\n- no more heavy breathing on the west radio before they talk, just a cough now and then. the east keeps theirs\\n\\nstill on the list\\n- crashes inside the nvidia driver on some of the newest laptop cards\\n\"},{\"version\":\"0.1.210\",\"date\":\"2026-12-03\",\"text\":\"v0.1.210\\n2026-12-03\\n\\noutposts\\n- the trench to an outpost now goes around yard fences, walls and tree trunks instead of being dug right under them, so your guys no longer get stuck at a fence on the way to the outpost\\n- an outpost can no longer go down with a tree or a fence standing inside its pit, that spot now says NO ROOM HERE\\n\\ncrash fixes\\n- laptops with built in graphics that cannot hold the menu now restart straight into the older pcs mode instead of closing on the first start\\n- if your graphics card stops answering and the game closes, the next start drops the graphics one level by itself so it does not happen again. on the cards that lose it most it starts in the older pcs mode. on nvidia cards this does not catch every case yet\\n- if some of the games files are damaged the game now tells you, and how to mend them in steam, instead of closing at the menu every time\\n\\nstill on the list\\n- the two most common crashes in the middle of a match, and the picture freezing when you turn vsync off. those fixes come to the demo next\\n- crashes inside the nvidia driver on some of the newest laptop cards\\n\"}]"


const SHOWN: = 3

const MONTHS: = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", 
	"NOV", "DEC"]

static var enabled: = not UserArgs.args.has("--nopatchnotes")
static var staged: = UserArgs.args.has("--patchnotestest")


static var demo: = OS.has_feature("demo") or UserArgs.args.has("--demo")


static var seen_path: = "user://patch_notes.cfg"

static var as_build: = ""

static var _list: Array = []
static var _loaded: = false


static var _code: = RegEx.create_from_string(":[a-z0-9_+-]+:")
static var _version: = RegEx.create_from_string("^v\\d+(\\.\\d+)+\\S*$")
static var _date: = RegEx.create_from_string("^\\d{4}-\\d{2}-\\d{2}$")




static func updates() -> Array:
	if not _loaded:
		_loaded = true
		_list = _load()
	return _list




static func reload() -> void :
	_loaded = false



static func use(raw: Array) -> void :
	_list = shape(raw)
	_loaded = true


static func _load() -> Array:
	var raw: Array = []
	if staged:
		raw = from_dir(kit_dir())
	elif BAKED != "":
		var j: Variant = JSON.parse_string(BAKED)
		if j is Array:
			raw = j
	return shape(raw)






static func shape(raw: Array) -> Array:
	var all: Array = []
	for e in raw:
		if e is Dictionary and (e as Dictionary).has("version"):
			all.append(e)
	all.sort_custom( func(a: Dictionary, b: Dictionary) -> bool:
		return newer(str(a.version), str(b.version)))
	var out: Array = []
	var said: = {}
	for e in all:
		if out.size() >= SHOWN:
			break
		var blocks: Array = []
		for b in parse(str(e.get("text", ""))):
			if b.k == "line":
				var key: = (b.t as String).to_lower()
				if said.has(key):
					continue
				said[key] = true
			blocks.append(b)
		if not blocks.is_empty():

			out.append({"version": str(e.version), "date": str(e.get("date", "")), 
				"blocks": blocks, "sum": str(e.get("text", "")).md5_text().left(8)})
	return out







static func parse(text: String) -> Array:
	var lines: Array[String] = []
	for raw in text.replace("\r", "").split("\n"):
		lines.append(_clean(raw))
	var i: = 0
	for head: RegEx in [_version, _date]:
		while i < lines.size() and lines[i] == "":
			i += 1
		if i < lines.size() and head.search(lines[i]) != null:
			i += 1
	var out: Array = []
	while i < lines.size():
		var s: = lines[i]
		i += 1
		if s == "":
			continue
		var item: = _item(s)
		if item != "":
			out.append({"k": "item", "t": item})
		elif i < lines.size() and _item(lines[i]) != "":
			out.append({"k": "label", "t": s})
		else:
			out.append({"k": "line", "t": s})
	return out


static func _clean(raw: String) -> String:
	var s: = _code.sub(raw, "", true).strip_edges()
	if s.begins_with("@"):
		return ""
	while s.contains("  "):
		s = s.replace("  ", " ")
	return s



static func _item(s: String) -> String:
	for mark in ["- ", "* ", "• "]:
		if s.begins_with(mark):
			return s.substr(mark.length()).strip_edges()
	return ""




static func from_dir(dir: String) -> Array:
	var out: Array = []
	var d: = DirAccess.open(dir)
	if d == null:
		return out
	for f in d.get_files():
		if not f.begins_with("v") or not f.ends_with(".md"):
			continue
		var text: = FileAccess.get_file_as_string(dir.path_join(f))
		var date: = ""
		for line in text.split("\n").slice(0, 3):
			if _date.search(line.strip_edges()) != null:
				date = line.strip_edges()
		out.append({"version": f.trim_prefix("v").trim_suffix(".md"), "date": date, 
			"text": text})
	return out




static func kit_dir() -> String:
	for a in UserArgs.args:
		if a.begins_with("--patchnotes="):
			return a.substr(13)
	return ProjectSettings.globalize_path("res://").path_join(
		"../Windows build defilade/build-tools/" + folder()).simplify_path()



static func folder() -> String:
	return "patch-notes-demo" if demo else "patch-notes"



static func newer(a: String, b: String) -> bool:
	var pa: = a.get_slice("-", 0).split(".")
	var pb: = b.get_slice("-", 0).split(".")
	for i in maxi(pa.size(), pb.size()):
		var x: = int(pa[i]) if i < pa.size() else 0
		var y: = int(pb[i]) if i < pb.size() else 0
		if x != y:
			return x > y
	return false




static func current() -> String:
	if staged:
		var u: = updates()
		return "" if u.is_empty() else str(u[0].version)
	return as_build if as_build != "" else BuildStamp.VERSION



static func fresh() -> bool:
	if not enabled:
		return false
	var u: = updates()
	if u.is_empty() or current() == "" or str(u[0].version) != current():
		return false
	return staged or seen() != mark()




static func seen() -> String:
	var c: = ConfigFile.new()
	if PlainVar.load_config(c, seen_path) != OK:
		return ""
	return str(c.get_value("notes", key(), ""))


static func mark_seen() -> void :
	if staged or current() == "":
		return
	var c: = ConfigFile.new()
	PlainVar.load_config(c, seen_path)
	c.set_value("notes", key(), mark())
	c.save(seen_path)




static func key() -> String:
	return "demo_seen" if demo else "seen"





static func mark() -> String:
	var v: = current()
	if not demo or v == "":
		return v
	var u: = updates()
	return v if u.is_empty() else "%s %s" % [v, str(u[0].get("sum", ""))]






static func teaser(u: Dictionary) -> String:
	var parts: PackedStringArray = []
	for b in u.blocks:
		if b.k == "label" and parts.size() < 3 and not later(b.t):
			parts.append(b.t)
	if parts.is_empty():
		for b in u.blocks:
			return b.t
	return ", ".join(parts)




static func later(label: String) -> bool:
	var s: = label.to_lower()
	return s.begins_with("still ") or s == "not done yet" or s.begins_with("known issue")



static func day(date: String) -> String:
	var p: = date.split("-")
	if p.size() != 3:
		return ""
	var m: = int(p[1])
	if m < 1 or m > 12:
		return ""
	return "%d %s" % [int(p[2]), MONTHS[m - 1]]
