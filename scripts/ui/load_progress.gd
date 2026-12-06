class_name LoadProgress
extends Control




































const SAVE: = "user://load_progress.cfg"
const SELF_PATH: = "res://scripts/ui/load_progress.gd"

const REF: = preload("res://scripts/ui/load_progress_ref.gd")


const CREEP_LINE: = 0.7
const CREEP_MAX: = 0.9



const JUMP_MAX: = 0.25

const STALE_MS: = 2500.0
const STALE_MAX_MS: = 10000.0

const AHEAD_RUN: = 3

const GLIDE_S: = 0.12


const WORDS_SETTLE_MS: = 120.0
const WORDS_HOLD_MS: = 450.0

const FADE_MS: = 180.0

const BLIND_MS: = 20000.0

const KEEP_KINDS: = 48



const BAR_W: = 480.0
const BAR_H: = 2.0
const GAP_LINE: = 30.0
const GAP_WORDS: = 12.0
const GAP_FIRST: = 30.0
const WORDS_SIZE: = 17
static var TRACK: = Color(1.0, 1.0, 1.0, 0.1)
static var WORDS_INK: = Color(0.56, 0.6, 0.65)



const STAGES: = [
	["world_free", "clearing the last map"], ["deck_free", "clearing the last map"], ["take_down", "clearing the last map"], 
	["warm_", "getting the graphics ready"], 
	["block_ground", "laying the ground"], ["deck", "laying the ground"], ["stones", "laying the ground"], 
	["world_head", "laying the ground"], 
	["water_", "filling the rivers"], ["banks_", "filling the rivers"], ["a_water", "filling the rivers"], 
	["a_banks", "filling the rivers"], 
	["bridge_", "building the bridges"], ["a_bridges", "building the bridges"], 
	["a_materials", "laying the ground"], ["a_floor", "laying the ground"], ["a_rocks", "laying the ground"], 
	["a_edge", "laying the ground"], 
	["a_runs", "digging the trenches"], 
	["a_buildings", "raising the buildings"], ["a_interior", "raising the buildings"], 
	["a_skin", "dressing the walls"], ["a_planting", "planting trees and fields"], 
	["a_", "laying out the map"], ["town_plot", "laying out the map"], ["terraces", "laying out the map"], 
	["works_shed", "raising the buildings"], ["works_yard", "raising the buildings"], 
	["house_", "raising the buildings"], ["block_", "raising the buildings"], ["city_", "raising the buildings"], 
	["town_block", "raising the buildings"], 
	["v_", "building the village"], 
	["skin_", "dressing the walls"], ["wall_foot", "dressing the walls"], 
	["plant_", "planting trees and fields"], ["shrub_", "planting trees and fields"], 
	["cover", "placing the cover"], ["rb_head", "placing the cover"], 
	["works", "setting up the defences"], ["defences", "setting up the defences"], ["nets", "setting up the defences"], 
	["rats", "setting up the defences"], 
	["nav", "mapping the routes"], ["w_nav", "mapping the routes"], ["w_water", "filling the rivers"], 
	["w_", "laying out the map"], 
	["gate_", "laying the supply lines"], ["supply", "laying the supply lines"], 
	["post", "setting up the capture points"], 
	["rigs", "kitting out the soldiers"], 
	["wake", "bringing in the troops"], ["spawn_round", "bringing in the troops"], 
	["squads", "bringing in the troops"], ["woken", "bringing in the troops"], 
	["command", "setting up the command"], ["cmd_", "setting up the command"], 
	["prewarm_", "getting the graphics ready"], ["style", "getting the graphics ready"], 
	["buildwarm", "getting the graphics ready"], ["fightwarm", "getting the graphics ready"], 
	["blastwarm", "getting the graphics ready"], ["smoke", "getting the graphics ready"], 
	["settle_", "getting the graphics ready"], 
	["map_photo", "drawing the map"], 
	["match_head", "setting up"], ["prepare", "setting up"], ["begin", "setting up"], ["wind", "setting up"], 
	["quality", "setting up"], ["view", "setting up"], ["factions", "setting up"], 
]

const FIRST_WORDS: = "setting up"

const MAP_FLAGS: = [["real_east", "E"], ["real_autumn", "A"], ["autumn", "a"], ["desert_map", "D"], 
	["desert_river", "R"], ["city_assault", "C"], ["soviet_city", "S"], ["industrial_town", "I"], ["capital", "K"], 
	["infantry", "N"], ["front_infantry", "F"], ["tutorial", "T"], ["auto_battle", "B"]]

static var on: = not UserArgs.args.has("--noloadprogress")
static var print_list: = UserArgs.args.has("--loadprogressprint")
static var save_path: = _save_arg()

static var _live: Control = null
static var _words_of: = {}


var line: Label = null

var clock_ms: = -1.0
var _t0_us: = 0
var _began: = false
var _began_ms: = 0.0
var _built: = false
var _built_ms: = 0.0
var _kind: = ""
var _first_here: = false

var _seen: = {}
var _labels: = PackedStringArray()
var _ms: = PackedInt32Array()
var _fresh: Array[StringName] = []
var _last: = &""

var _ref_idx: = {}
var _ref_labels: = PackedStringArray()
var _ref_ms: = PackedFloat32Array()
var _ref_total: = 0.0
var _ref_from: = "nothing"

var _idx: = -1
var _idx_ms: = 0.0
var _ahead: = -1
var _ahead_ms: = 0.0
var _ahead_n: = 0
var _pace: = 1.0
var _met: = 0
var _shown: = 0.0
var _at_built: = -1.0
var _words_shown: = ""
var _words_since: = -1000000000.0
var _cand: = ""
var _cand_since: = 0.0
var _track: ColorRect
var _fill: ColorRect
var _words: Label
var _pct: Label




static func dress(card: CanvasLayer, l: Label) -> void :
	if not on or card == null:
		return

	var s: = ResourceLoader.load(SELF_PATH) as GDScript
	if s == null:
		return
	var p: Control = s.new()
	p.name = "LoadProgress"
	p.set("line", l)
	card.add_child(p)




static func begin(c: MatchConfig, first_here: bool) -> void :
	if _live != null and is_instance_valid(_live):
		_live.call(&"_begin", kind_of(c), first_here)




static func at(label: StringName) -> void :
	if _live != null:
		_live.call(&"_note", label)



static func built() -> void :
	if _live != null:
		_live.call(&"_note", &"built")



static func live_bar() -> Control:
	return _live if _live != null and is_instance_valid(_live) else null




static func kind_of(c: MatchConfig) -> String:
	var flags: = ""
	for f in MAP_FLAGS:
		if c.get(f[0]) == true:
			flags += String(f[1])
	var k: = "m%d s%d l%d z%d v%d r%d t%d" % [c.mode, c.style, c.layout, c.scale_index, c.village_size, 
		c.rts_rules, c.teams]
	if flags != "":
		k += " " + flags
	if String(c.mapgen) != "":
		k += " g" + String(c.mapgen).left(16)
	if c.mode == MatchConfig.Mode.CAMPAIGN:
		k += " c" + String(c.campaign_start)
	return k



static func stage_of(label: StringName) -> String:
	if _words_of.has(label):
		return _words_of[label]
	var s: = String(label)
	var w: = ""
	for r in STAGES:
		if s.begins_with(String(r[0])):
			w = String(r[1])
			break
	_words_of[label] = w
	return w


static func _save_arg() -> String:
	for a: String in UserArgs.args:
		if a.begins_with("--loadprogressfile="):
			return a.substr(19)
	return SAVE


func _init() -> void :
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_t0_us = Time.get_ticks_usec()
	_track = ColorRect.new()
	_track.color = TRACK
	_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_track.set_anchors_preset(Control.PRESET_CENTER)
	add_child(_track)
	_fill = ColorRect.new()
	_fill.color = MenuStyle.ACCENT
	_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fill.set_anchors_preset(Control.PRESET_CENTER)
	add_child(_fill)
	_words = _label(HORIZONTAL_ALIGNMENT_LEFT)
	_words.text = FIRST_WORDS
	_pct = _label(HORIZONTAL_ALIGNMENT_RIGHT)
	_pct.text = "0%"


func _label(align: HorizontalAlignment) -> Label:
	var l: = Label.new()
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", WORDS_SIZE)
	l.add_theme_color_override("font_color", WORDS_INK)
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.set_anchors_preset(Control.PRESET_CENTER)
	add_child(l)
	return l


func _enter_tree() -> void :
	_live = self
	var root: = get_tree().root
	if not root.size_changed.is_connected(_hold_size):
		root.size_changed.connect(_hold_size)
	_hold_size()







func _hold_size() -> void :
	var layer: = get_parent() as CanvasLayer
	if layer == null or not is_inside_tree():
		return
	var f: = get_tree().root.content_scale_factor
	if is_equal_approx(f, 1.0) or f <= 0.0:
		if layer.scale != Vector2.ONE or layer.offset != Vector2.ZERO:
			layer.scale = Vector2.ONE
			layer.offset = Vector2.ZERO
		return
	var c: = get_viewport_rect().size * 0.5
	layer.scale = Vector2.ONE / f
	layer.offset = c * (1.0 - 1.0 / f)


func _exit_tree() -> void :
	var root: = get_tree().root if is_inside_tree() else null
	if root != null and root.size_changed.is_connected(_hold_size):
		root.size_changed.disconnect(_hold_size)
	if _live != self:
		return
	_live = null
	if not _began:
		return
	var bar_end: = _shown
	_note(&"done")
	var total: = _now()
	print("[loadprogress] %s: measured against %s, %d of its %d checkpoints met; the bar at %d%% as the build ended, %d%% as the card went, the load %.1f s%s" % [
		_kind, _ref_from, _met, _ref_labels.size(), roundi(maxf(_at_built, 0.0) * 100.0), roundi(bar_end * 100.0), 
		total / 1000.0, "" if _built else " (the build never ended: nothing kept)"])
	if not _built:
		return
	if print_list:
		var ms: = PackedStringArray()
		for m in _ms:
			ms.append(str(m))
		print("[loadprogress] list %s|%s|%s" % [_kind, ",".join(_labels), ",".join(ms)])

	if DisplayServer.get_name() != "headless" and not _first_here:
		var t0: = Time.get_ticks_usec()
		_keep()
		print("[loadprogress] its list kept for the next load of the kind (%.1f ms)" % (float(Time.get_ticks_usec() - t0) / 1000.0))


func _begin(kind: String, first_here: bool) -> void :

	if _began:
		return
	_kind = kind
	_first_here = first_here
	_began = true
	_began_ms = _now()
	_choose(first_here)
	_note(&"begin")
	visible = true
	modulate.a = 0.0
	_words_shown = FIRST_WORDS
	_words.text = FIRST_WORDS


func _note(label: StringName) -> void :
	if not _began:
		return
	_last = label
	if _seen.has(label):
		return
	var ms: = _now()
	_seen[label] = ms
	_labels.append(String(label))
	_ms.append(roundi(ms))
	_fresh.append(label)
	if label == &"built":
		_built = true
		_built_ms = ms


func _now() -> float:
	if clock_ms >= 0.0:
		return clock_ms
	return float(Time.get_ticks_usec() - _t0_us) / 1000.0


func _process(delta: float) -> void :
	if not _began:
		return
	var now: = _now()
	for l in _fresh:
		_reach(l, now)
	_fresh.clear()
	if _ahead > _idx and now - _idx_ms > _stale_ms():
		_take(_ahead, now)
	_shown = clampf(maxf(_shown, lerpf(_shown, _target(now), 1.0 - exp( - maxf(delta, 0.0) / GLIDE_S))), 0.0, 1.0)
	if _built and _at_built < 0.0:
		_at_built = _shown
	modulate.a = clampf((now - _began_ms) / FADE_MS, 0.0, 1.0)
	_words_now(now)
	_pct.text = "%d%%" % mini(int(floor(_shown * 100.0)), 99)
	_place()



func _target(now: float) -> float:
	if _ref_total <= 0.0:
		if _built:
			return 0.9 + 0.09 * (1.0 - exp( - (now - _built_ms) / 1500.0))
		return CREEP_MAX * (1.0 - exp( - now / BLIND_MS))
	var a: = _frac(_idx)
	var n: = _idx + 1
	if n >= _ref_ms.size():
		return a
	var gap: = (_ref_ms[n] - _ref_at(_idx)) * _pace
	return a + (_frac(n) - a) * _creep(now - _idx_ms, maxf(gap, 50.0))


static func _creep(since: float, gap: float) -> float:
	if since <= gap:
		return CREEP_LINE * since / gap
	return CREEP_LINE + (CREEP_MAX - CREEP_LINE) * (1.0 - exp( - (since - gap) / gap))


func _ref_at(i: int) -> float:
	return 0.0 if i < 0 else _ref_ms[i]


func _frac(i: int) -> float:
	return clampf(_ref_at(i) / _ref_total, 0.0, 1.0) if _ref_total > 0.0 else 0.0






func _reach(label: StringName, now: float) -> void :
	var j: int = int(_ref_idx.get(label, -1))
	if j <= _idx:
		return
	_met += 1
	var ms: float = float(_seen.get(label, now))
	if _frac(j - 1) - _frac(_idx) <= JUMP_MAX:
		_take(j, ms)
		return
	_ahead_n += 1
	if j > _ahead:
		_ahead = j
		_ahead_ms = ms


	if _ahead_n >= AHEAD_RUN:
		_take(_ahead, ms)



func _take(j: int, ms: float) -> void :
	_idx = j
	_idx_ms = ms
	var r: = _ref_ms[j]
	if r >= 250.0:
		_pace = clampf(ms / r, 0.05, 40.0)


	if _ahead <= _idx or _ahead_ms <= ms:
		_ahead = -1
	_ahead_n = 0




func _stale_ms() -> float:
	var n: = _idx + 1
	var gap: = 0.0
	if n < _ref_ms.size():
		gap = (_ref_ms[n] - _ref_at(_idx)) * _pace
	return clampf(3.0 * gap, STALE_MS, STALE_MAX_MS)




func _words_now(now: float) -> void :
	var w: = ""
	if _ref_total > 0.0 and _idx + 1 < _ref_labels.size():
		w = stage_of(StringName(_ref_labels[_idx + 1]))
	if w == "":
		w = stage_of(_last)
	if w == "":
		return
	if w != _cand:
		_cand = w
		_cand_since = now
	if _cand != _words_shown and now - _cand_since >= WORDS_SETTLE_MS and now - _words_since >= WORDS_HOLD_MS:
		_words_shown = _cand
		_words_since = now
		_words.text = _cand







func _place() -> void :
	var w: = minf(BAR_W, get_viewport_rect().size.x - 40.0)
	var top: = 40.0
	if line != null and is_instance_valid(line) and line.size.y > 0.0:
		top = line.size.y * 0.5 + GAP_LINE
	_at(_track, - w * 0.5, top, w, BAR_H)
	_at(_fill, - w * 0.5, top, w * _shown, BAR_H)
	var ty: = top + BAR_H + GAP_WORDS
	var wh: = maxf(_words.get_combined_minimum_size().y, float(WORDS_SIZE))
	_at(_words, - w * 0.5, ty, w * 0.78, wh)
	_at(_pct, w * 0.28, ty, w * 0.22, wh)
	var first: = get_parent().get_node_or_null(^"FirstLoadLine") as Control if get_parent() != null else null
	if first != null:
		var h: = first.size.y
		first.offset_top = ty + wh + GAP_FIRST
		first.offset_bottom = first.offset_top + h



static func _at(c: Control, x: float, y: float, w: float, h: float) -> void :
	c.offset_left = x
	c.offset_top = y
	c.offset_right = x + w
	c.offset_bottom = y + h




func _choose(first_here: bool) -> void :
	var cf: = ConfigFile.new()
	var have: = PlainVar.load_config(cf, save_path) == OK
	var head: = _kind.split(" ").slice(0, 3)
	var tries: Array = []
	if first_here:
		tries.append([_shipped("cold:" + _kind), "the game's first-load list of this map"])
		tries.append([_shipped(REF.GENERIC_COLD), "the game's first-load list"])
	if have and cf.has_section_key("loads", _kind):
		tries.append([cf.get_value("loads", _kind), "this machine's last load of this map"])
	tries.append([_shipped(_kind), "the game's list of this map"])
	if have:
		tries.append([_latest(cf, " ".join(head)), "this machine's last load of a like map"])
		tries.append([_latest(cf, ""), "this machine's last load"])
	tries.append([_shipped(REF.GENERIC), "the game's list"])
	for t in tries:
		if _use(t[0]):
			_ref_from = String(t[1])
			return


static func _shipped(kind: String) -> Variant:
	if kind == "" or not REF.REFS.has(kind):
		return null
	var e: Array = REF.REFS[kind]
	return {"labels": e[0], "ms": e[1]}



static func _latest(cf: ConfigFile, head: String) -> Variant:
	if not cf.has_section("loads"):
		return null
	var best: Variant = null
	var when : = -1
	for k in cf.get_section_keys("loads"):
		if head != "" and not k.begins_with(head):
			continue
		var e: Variant = cf.get_value("loads", k)
		if e is Dictionary and int(e.get("when", 0)) > when :
			best = e
			when = int(e.get("when", 0))
	return best





static func blend(labels: PackedStringArray, ms: PackedInt32Array, old_labels: Variant, old_ms: Variant) -> PackedInt32Array:
	var n_total: = float(ms[ms.size() - 1])
	var o_total: = float(old_ms[old_ms.size() - 1])
	if n_total <= 0.0 or o_total <= 0.0:
		return ms
	var o_frac: = {}
	for i in old_labels.size():
		o_frac[String(old_labels[i])] = float(old_ms[i]) / o_total
	var total: = (n_total + o_total) * 0.5
	var out: = PackedInt32Array()
	var last: = 0
	for i in labels.size():
		var f: = float(ms[i]) / n_total
		if o_frac.has(labels[i]):
			f = (f + float(o_frac[labels[i]])) * 0.5
		var m: = maxi(roundi(f * total), last)
		out.append(m)
		last = m
	return out



func _use(e: Variant) -> bool:
	if not (e is Dictionary):
		return false
	var labels: Variant = e.get("labels")
	var ms: Variant = e.get("ms")
	if labels == null or ms == null or labels.size() != ms.size() or labels.size() < 3:
		return false
	_ref_idx.clear()
	_ref_labels = PackedStringArray()
	_ref_ms = PackedFloat32Array()
	var last: = 0.0
	for i in labels.size():
		var t: = maxf(float(ms[i]), last)
		last = t
		_ref_labels.append(String(labels[i]))
		_ref_ms.append(t)
		_ref_idx[StringName(labels[i])] = i
	_ref_total = last
	if _ref_total <= 0.0:
		_ref_idx.clear()
		return false
	return true






func _keep() -> void :
	var cf: = ConfigFile.new()
	PlainVar.load_config(cf, save_path)
	var ms: = _ms
	var old: Variant = cf.get_value("loads", _kind, null) if cf.has_section_key("loads", _kind) else null
	if old is Dictionary and old.get("labels") != null and old.get("ms") != null and old.get("ms").size() > 2\
	and _ms.size() > 2:
		ms = blend(_labels, _ms, old.get("labels"), old.get("ms"))
	cf.set_value("loads", _kind, {"labels": _labels, "ms": ms, "when": int(Time.get_unix_time_from_system())})
	var keys: PackedStringArray = cf.get_section_keys("loads")
	while keys.size() > KEEP_KINDS:
		var oldest: = ""
		var when : = 1 << 62
		for k in keys:
			var e: Variant = cf.get_value("loads", k)
			var w: = int(e.get("when", 0)) if e is Dictionary else 0
			if w < when :
				when = w
				oldest = k
		cf.erase_section_key("loads", oldest)
		keys = cf.get_section_keys("loads")
	cf.save(save_path)
