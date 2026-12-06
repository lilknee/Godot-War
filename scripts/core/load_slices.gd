class_name LoadSlices
extends RefCounted














































const LOAD_PROGRESS: = preload("res://scripts/ui/load_progress.gd")







static var on: = not UserArgs.args.has("--oldloadframe")

static var parts_only: = UserArgs.args.has("--loadparts")



const SLICE_US: = 40000


const STUCK_MS: = 20000

static var slice_us: = _slice_arg()

static var active: = false

static var last: = {}

static var _held: Array = []
static var _watch: Node = null
static var _input_was: = false

static var _done: = false
static var _given_up: = false




static func build(g: Game, c: MatchConfig) -> void :
	BuildWarm.covered = true

	LOAD_PROGRESS.begin(c, first_load_here())

	if ( not on and not parts_only) or CampaignBuild.timing or active:
		var t0: = Time.get_ticks_usec()
		g._start_match(c)
		BuildWarm.covered = false
		var ms: = float(Time.get_ticks_usec() - t0) / 1000.0
		last = {"wall_ms": ms, "frames": 0, "longest_ms": ms, "longest_part": "-", "main_ms": ms, 
			"sliced": false}
		print("[load] %s built in one frame: %.0f ms" % [_what(c), ms])
		LOAD_PROGRESS.built()
		return
	var tree: = g.get_tree()
	_first_line(g)
	active = true
	CampaignBuild._tree = tree
	CampaignBuild.parts.clear()
	CampaignBuild.longest.clear()
	CampaignBuild.frames = 0
	CampaignBuild.timing = true
	CampaignBuild.slicing = not parts_only
	CampaignBuild.dive = false
	CampaignBuild.slice_us = slice_us
	var t0: = Time.get_ticks_usec()
	CampaignBuild._part_t = t0
	CampaignBuild._slice_t0 = t0
	CampaignBuild._beat_ms = Time.get_ticks_msec()
	_hold(tree)
	_input_was = tree.root.gui_disable_input
	tree.root.gui_disable_input = true
	_watch = _Watch.new()
	_watch.name = "LoadSlicesWatch"
	_watch.process_mode = Node.PROCESS_MODE_ALWAYS
	tree.root.add_child(_watch)



	_done = false
	_given_up = false
	_run(g, c)
	while not _done and not _given_up:
		await tree.process_frame
	if CampaignBuild.timing and not _given_up:
		await CampaignBuild.point(&"tail")
		await CampaignBuild._drain_doomed(true)
	var longest_ms: float = _watch.longest_ms if is_instance_valid(_watch) else 0.0
	var longest_part: String = _watch.longest_part if is_instance_valid(_watch) else "-"
	_let_go(tree)
	BuildWarm.covered = false
	var wall: = float(Time.get_ticks_usec() - t0) / 1000.0
	var main: = 0.0
	for k in CampaignBuild.parts:
		if not String(k).begins_with("w_"):
			main += float(CampaignBuild.parts[k])

	if CampaignBuild.frames == 0:
		longest_ms = maxf(longest_ms, wall)
	last = {"wall_ms": wall, "frames": CampaignBuild.frames, "longest_ms": longest_ms, 
		"longest_part": longest_part, "main_ms": main, "sliced": not parts_only}
	print("[load] %s built in %.0f ms over %d frames%s, the longest frame %.0f ms (%s)" % [_what(c), 
		wall, CampaignBuild.frames, "" if not parts_only else " (timed, one frame)", longest_ms, 
		longest_part])
	LOAD_PROGRESS.built()
	if bool(g.get("_log")):
		_print_parts()
	if not _given_up:
		_note_loaded()








const FIRST_LOADS: = "user://first_loads.cfg"
const FIRST_LINE: = "First launch: getting the graphics ready for your %s. This happens only once."
static var first_line_on: = not UserArgs.args.has("--nofirstline")



static func first_load_here() -> bool:
	var cf: = ConfigFile.new()
	if PlainVar.load_config(cf, FIRST_LOADS) != OK:
		return true
	return not cf.has_section_key("programs", _program_key())


static func _program_key() -> String:
	return "p%d" % OS.get_executable_path().hash()


static func _note_loaded() -> void :
	if not first_load_here():
		return
	var cf: = ConfigFile.new()
	PlainVar.load_config(cf, FIRST_LOADS)
	cf.set_value("programs", _program_key(), Time.get_datetime_string_from_system())
	cf.save(FIRST_LOADS)



static func _first_line(g: Game) -> void :
	if not first_line_on or DisplayServer.get_name() == "headless" or not first_load_here():
		return
	var card: = g.get_node_or_null(^"Loading") as CanvasLayer
	if card == null or card.get_node_or_null(^"FirstLoadLine") != null:
		return
	var l: = Label.new()
	l.name = "FirstLoadLine"
	l.text = FIRST_LINE % ("Mac" if OS.get_name() == "macOS" else "PC")
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 20)
	l.add_theme_color_override("font_color", Color(0.62, 0.66, 0.71))
	l.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	l.grow_horizontal = Control.GROW_DIRECTION_BOTH
	l.grow_vertical = Control.GROW_DIRECTION_BOTH

	l.offset_top += 86.0
	l.offset_bottom += 86.0
	card.add_child(l)
	print("[load] the first match this program builds here: the card says so")



static func slicing() -> bool:
	return active and CampaignBuild.slicing


static func _slice_arg() -> int:
	for a: String in UserArgs.args:
		if a.begins_with("--loadslice="):
			return maxi(1000, int(float(a.substr(12)) * 1000.0))
	return SLICE_US


static func _run(g: Game, c: MatchConfig) -> void :
	await g._start_match(c)
	_done = true



static func _what(c: MatchConfig) -> String:
	var m: String = MatchConfig.Mode.keys()[c.mode] if c.mode >= 0 and c.mode < MatchConfig.Mode.size()\
	else str(c.mode)
	return "%s (%s, seed %d)" % [m, "joiner" if Net.puppet() else "host" if Net.is_host() else "solo", 
		c.map_seed]


static func _print_parts() -> void :
	var parts: Dictionary = CampaignBuild.parts
	var keys: = parts.keys()
	keys.sort_custom( func(a, b) -> bool: return float(parts[a]) > float(parts[b]))
	var words: = PackedStringArray()
	for k in keys:
		if float(parts[k]) >= 5.0:
			words.append("%s=%.0f" % [k, float(parts[k])])
	print("[load] parts (ms; a worker's own as w_...): %s" % " ".join(words))
	var lk: = CampaignBuild.longest.keys()
	lk.sort_custom( func(a, b) -> bool: return float(CampaignBuild.longest[a]) > float(CampaignBuild.longest[b]))
	var lw: = PackedStringArray()
	for k in lk.slice(0, 14):
		lw.append("%s=%.0f" % [k, float(CampaignBuild.longest[k])])
	print("[load] longest stretch between checkpoints (ms, by the part it ended in): %s" % " ".join(lw))













static func load_side_by_side(paths: PackedStringArray) -> Array:
	var got: = {}
	var asked: = PackedStringArray()
	var threaded: = slicing() and BuildWarm.sliced_on
	for p in paths:
		if not ResourceLoader.exists(p):
			continue
		if threaded and not ResourceLoader.has_cached(p) and ResourceLoader.load_threaded_request(p, "", true) == OK:
			asked.append(p)
		else:
			got[p] = load(p)
	while not asked.is_empty():
		var left: = PackedStringArray()
		for p in asked:
			var st: = ResourceLoader.load_threaded_get_status(p)
			if st == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				left.append(p)
			elif st == ResourceLoader.THREAD_LOAD_LOADED:
				got[p] = ResourceLoader.load_threaded_get(p)
			else:
				got[p] = load(p)
		asked = left
		if not asked.is_empty():
			await CampaignBuild._wait_frame()
	var out: Array = []
	for p in paths:
		if got.get(p) != null:
			out.append(got[p])
	return out




static func _hold(tree: SceneTree) -> void :
	_held.clear()
	var stack: Array[Node] = [tree.root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n.process_mode == Node.PROCESS_MODE_ALWAYS and n != tree.root\
		and not (n is FramePacer or n is MenuMusic or n is SentryReport or n is LOAD_PROGRESS):
			_held.append([n, n.process_mode])
			n.process_mode = Node.PROCESS_MODE_PAUSABLE
		for ch in n.get_children():
			stack.append(ch)



static func _let_go(tree: SceneTree) -> void :
	CampaignBuild.slicing = false
	CampaignBuild.timing = false
	CampaignBuild.slice_us = CampaignBuild.SLICE_US
	tree.paused = false
	for e in _held:
		if is_instance_valid(e[0]):
			(e[0] as Node).process_mode = e[1]
	_held.clear()
	tree.root.gui_disable_input = _input_was

	BackgroundCap.again(tree)
	if is_instance_valid(_watch):
		_watch.queue_free()
	_watch = null
	active = false




class _Watch extends Node:
	var longest_ms: = 0.0
	var longest_part: = "-"
	var _last_us: = 0

	func _process(_d: float) -> void :
		var now: = Time.get_ticks_usec()
		if _last_us > 0:
			var ms: = float(now - _last_us) / 1000.0
			if ms > longest_ms:
				longest_ms = ms
				longest_part = String(CampaignBuild.phase)
		_last_us = now
		if LoadSlices.active and Time.get_ticks_msec() - CampaignBuild._beat_ms > LoadSlices.STUCK_MS:
			push_error("[load] the match's build has not moved in %d s: given up, the rest in one frame"
				%(LoadSlices.STUCK_MS / 1000))
			LoadSlices._given_up = true
			LoadSlices._let_go(get_tree())
