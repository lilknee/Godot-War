class_name MatchSheets
extends RefCounted























static var on: = not UserArgs.args.has("--oldmatchsheets")








static var feed_on: bool = not UserArgs.args.has("--oldsheetfeed")
const FEED_MOST: = 4

static var _queue: PackedStringArray = []
static var _flying: PackedStringArray = []
static var _game: Game = null
static var _feeder: Node = null

static var fed_most: = 0
static var fed_n: = 0

static var recording: = false

static var asked: = 0
static var _open: = false
static var _style: = ""
static var _seen: = {}
static var _lock: = Mutex.new()

const LEARNED: = "user://match_sheets.cfg"
const MOST: = 600



static func begin(g: Game) -> void :
	asked = 0
	_open = false
	recording = false
	if not on or g == null or g._no_prefetch or g._picture_village() or g.cfg == null:
		return
	_style = ExplosionPreset.style_plate_variant(g.cfg.style)
	_lock.lock()
	_seen.clear()
	_lock.unlock()
	var before: = g._prefetching.size()
	g._prefetch_fx(_style)
	var from_boot: = g._prefetching.size() - before

	var more: = PackedStringArray()
	for p in learned(_key()):
		g._prefetch_one(more, p)
	var from_learned: = 0
	_queue.clear()
	_flying.clear()
	fed_most = 0
	fed_n = 0
	for p in more:
		if g._prefetching.has(p):
			continue
		if feed_on:
			_queue.append(p)
			from_learned += 1
			continue
		if ResourceLoader.load_threaded_request(p) == OK:
			g._prefetching.append(p)
			from_learned += 1
	asked = from_boot + from_learned
	if feed_on and not _queue.is_empty():
		_game = g
		_feed()
		if _feeder == null or not is_instance_valid(_feeder):
			_feeder = _Feeder.new()
			_feeder.name = "MatchSheetsFeeder"


			_feeder.process_mode = Node.PROCESS_MODE_ALWAYS
			g.add_child(_feeder)
	_open = asked > 0

	recording = true
	print("[matchsheets] %d effect sheets asked of the loader's threads as the load starts (%d the boot's list, %d learned for %s)%s" % [
		asked, from_boot, from_learned, _key(), (", the learned fed %d at a time" % FEED_MOST) if feed_on and from_learned > 0 else ""])



static func note(p: String) -> void :
	_lock.lock()
	_seen[p] = true
	_lock.unlock()




static func close(g: Game) -> void :
	_stop_feed()
	if not recording and not _open:
		return
	recording = false
	if _open and g != null:
		g._await_prefetch()
	_open = false
	_lock.lock()
	var got: = PackedStringArray(_seen.keys())
	_seen.clear()
	_lock.unlock()
	if got.is_empty():
		return
	got.sort()
	if got.size() > MOST:
		got = got.slice(0, MOST)
	var cf: = ConfigFile.new()
	PlainVar.load_config(cf, LEARNED)
	var key: = _key()
	if PackedStringArray(cf.get_value("styles", key, PackedStringArray())) == got:
		return
	cf.set_value("styles", key, got)
	cf.save(LEARNED)



static func _key() -> String:
	return (_style if _style != "" else "default") + ("_half" if FxSheets.half else "") + ("_small" if FxSheets.tank_small else "")



static func learned(key: String) -> PackedStringArray:
	var cf: = ConfigFile.new()
	if PlainVar.load_config(cf, LEARNED) != OK:
		return PackedStringArray()
	var out: = PackedStringArray()
	for p: String in PackedStringArray(cf.get_value("styles", key, PackedStringArray())):
		if p.begins_with("res://") and ResourceLoader.exists(p):
			out.append(p)
	return out



static func _feed() -> void :
	if _game == null or not is_instance_valid(_game):
		_stop_feed()
		return
	var still: PackedStringArray = []
	for p in _flying:
		if ResourceLoader.load_threaded_get_status(p) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			still.append(p)
	_flying = still
	while _flying.size() < FEED_MOST and not _queue.is_empty():
		var p: = _queue[0]
		_queue.remove_at(0)
		if _game._prefetching.has(p) or ResourceLoader.has_cached(p):
			continue
		if ResourceLoader.load_threaded_request(p) == OK:
			_game._prefetching.append(p)
			_flying.append(p)
			fed_n += 1
	fed_most = maxi(fed_most, _flying.size())
	if _queue.is_empty() and _flying.is_empty():
		_stop_feed()



static func _stop_feed() -> void :
	if _game != null and is_instance_valid(_game):
		print("[matchsheets] the feed over: %d of the learned asked in turn, %d left to the style step, at most %d in flight" % [
			fed_n, _queue.size(), fed_most])
	_queue.clear()
	_flying.clear()
	_game = null
	if _feeder != null and is_instance_valid(_feeder):
		_feeder.queue_free()
	_feeder = null



class _Feeder extends Node:
	func _process(_d: float) -> void :
		MatchSheets._feed()
