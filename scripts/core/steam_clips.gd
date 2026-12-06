class_name SteamClips
extends RefCounted





























const MODE_PLAYING: = 1
const MODE_STAGING: = 2
const MODE_MENUS: = 3
const CLIP_NONE: = 1
const CLIP_STANDARD: = 2
const CLIP_FEATURED: = 3



const PINS: = {
	"KNOCKED": ["Vehicle knocked out", "steam_explosion", CLIP_STANDARD, 40], 
	"CAPTURED": ["Base captured", "steam_flag", CLIP_FEATURED, 70], 
	"LOST": ["Lost", "steam_caution", CLIP_STANDARD, 50], 
	"TOWN": ["Town", "steam_flag", CLIP_STANDARD, 45], 
	"POINT": ["Capture point", "steam_flag", CLIP_STANDARD, 45], 
	"MARK": ["Marked by you", "steam_bookmark", CLIP_FEATURED, 90], 
}


const SAME_MS: = 2500
const QUEUE_MAX: = 64
const TEXT_MAX: = 110

static var enabled: = not UserArgs.args.has("--nopins")

static var live: = false


static var phase: = ""
static var last_phase: = ""

static var pins: = 0

static var _mode: = 0
static var _queue: Array = []
static var _mutex: = Mutex.new()
static var _last_ms: = {}



static func boot() -> void :
	live = enabled and SteamLink.i != null and SteamLink.i.on and SteamLink.i.has_timeline()
	if live:


		heard("", "")
		heard("MARK", "")
		_queue.clear()
		mode(MODE_MENUS)
		print("[clips] Steam's recording timeline is on: pins and chapters will be written")



static func mode(m: int) -> void :
	if not live or m == _mode:
		return
	_mode = m
	SteamLink.i.timeline_mode(m)



static func match_started(game: Node) -> void :


	if UserArgs.args.has("--cliptest"):
		ClipSharePanel.stage(game)
	if not live:
		return
	if phase != "":
		SteamLink.i.phase_end()
	phase = "match-%d" % int(Time.get_unix_time_from_system())
	last_phase = phase
	mode(MODE_PLAYING)
	SteamLink.i.phase_begin(phase)
	var c: Variant = game.get("cfg") if game != null else null
	if c != null:
		var layout: = String(MatchConfig.LAYOUT_NAME[clampi(int(c.layout), 0, MatchConfig.LAYOUT_NAME.size() - 1)])
		var word: = String(c.mode_word())
		SteamLink.i.phase_tag(layout, "steam_flag", "Map", 60)
		SteamLink.i.phase_tag(word, "steam_combat", "Mode", 50)
		SteamLink.i.phase_fact("Match", "%s, %s" % [word, layout], 60)




static func match_over(verdict: String, clock: String) -> void :
	if not live or phase == "":
		return
	flush()
	SteamLink.i.timeline_pin("Match over", _cut("%s after %s" % [verdict, clock]), "steam_trophy", 95, 0.0, CLIP_FEATURED)
	pins += 1
	SteamLink.i.phase_fact("Result", _cut(verdict), 80)



static func menu() -> void :
	if not live:
		return
	flush()
	if phase != "":
		SteamLink.i.phase_end()
		phase = ""
	mode(MODE_MENUS)



static func heard(tag: String, text: String) -> void :
	if not live or not PINS.has(tag):
		return
	_mutex.lock()
	if _queue.size() < QUEUE_MAX:
		_queue.append([tag, text, Time.get_ticks_msec()])
	_mutex.unlock()



static func flush() -> void :
	if not live:
		return
	_mutex.lock()
	var waiting: Array = _queue
	_queue = []
	_mutex.unlock()
	var now: int = Time.get_ticks_msec()
	for w: Array in waiting:
		var tag: String = w[0]
		var at: int = w[2]
		if _last_ms.has(tag) and at - int(_last_ms[tag]) < SAME_MS:
			continue
		_last_ms[tag] = at
		var p: Array = PINS[tag]
		var back: float = - float(now - at) / 1000.0
		SteamLink.i.timeline_pin(String(p[0]), _cut(String(w[1])), String(p[1]), int(p[3]), back, int(p[2]))
		pins += 1



static func open_match() -> bool:
	if not live or last_phase == "":
		return false
	flush()
	SteamLink.i.open_phase(last_phase)
	return true


static func _cut(s: String) -> String:
	return s if s.length() <= TEXT_MAX else s.left(TEXT_MAX - 1) + "…"
