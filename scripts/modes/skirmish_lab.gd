class_name SkirmishLab
extends Node


static var _cut_d914c9_1: bool = false
static var _cut_d914c9_2: bool = false
static var _cut_d914c9_3: bool = false
static var _cut_d914c9_4: bool = false
static var _cut_d914c9_5: bool = false
static var _cut_d914c9_6: bool = false
static var _cut_d914c9_7: bool = false
static var _cut_d914c9_8: bool = false
static var _cut_d914c9_9: bool = false
static var _cut_d914c9_10: bool = false
static var _cut_d914c9_11: bool = false
static var _cut_d914c9_12: bool = false
static var _cut_d914c9_13: bool = false
static var _cut_d914c9_14: bool = false
static var _cut_d914c9_15: bool = false
static var _cut_d914c9_16: bool = false
static var _cut_d914c9_17: bool = false
static var _cut_d914c9_18: bool = false
static var _cut_d914c9_19: bool = false
static var _cut_d914c9_20: bool = false
static var _cut_d914c9_21: bool = false
static var _cut_d914c9_22: bool = false
static var _cut_d914c9_23: bool = false
static var _cut_d914c9_24: bool = false
static var _cut_d914c9_25: bool = false
static var _cut_d914c9_26: bool = false
static var _cut_d914c9_27: bool = false
static var _cut_d914c9_28: bool = false
static var _cut_d914c9_29: bool = false
static var _cut_d914c9_30: bool = false
static var _cut_d914c9_31: bool = false
static var _cut_d914c9_32: bool = false
static var _cut_d914c9_33: bool = false
static var _cut_d914c9_34: bool = false
static var _cut_d914c9_35: bool = false
static var _cut_d914c9_36: bool = false
static var _cut_d914c9_37: bool = false
static var _cut_d914c9_38: bool = false
static var _cut_d914c9_39: bool = false
static var _cut_d914c9_40: bool = false
static var _cut_d914c9_41: bool = false
static var _cut_d914c9_42: bool = false
static var _cut_d914c9_43: bool = false
static var _cut_d914c9_44: bool = false
static var _cut_d914c9_45: bool = false
static var _cut_d914c9_46: bool = false
static var _cut_d914c9_47: bool = false
static var _cut_d914c9_48: bool = false
static var _cut_d914c9_49: bool = false
static var _cut_d914c9_50: bool = false
static var _cut_d914c9_51: bool = false
static var _cut_d914c9_52: bool = false
static var _cut_d914c9_53: bool = false
static var _cut_d914c9_54: bool = false
static var _cut_d914c9_55: bool = false
static var _cut_d914c9_56: bool = false
static var _cut_d914c9_57: bool = false
static var _cut_d914c9_58: bool = false
static var _cut_d914c9_59: bool = false
static var _cut_d914c9_60: bool = false
static var _cut_d914c9_61: bool = false
static var _cut_d914c9_62: bool = false
static var _cut_d914c9_63: bool = false
static var _cut_d914c9_64: bool = false
static var _cut_d914c9_65: bool = false
const SIM: = "res://scripts/modes/sim_lab.gd"
const PAGE: = "res://scripts/ui/skirmish_lab_page.gd"
const SELF: = "res://scripts/modes/skirmish_lab.gd"
const SHEET: = "res://scripts/modes/skirmish_sheet.gd"
const WATCH: = "res://scripts/modes/skirmish_watch.gd"
const MIND: = "res://scripts/logistics/general_mind.gd"
const MIND_EVERY: = 1.0
const LEAGUE: = "res://scripts/modes/general_league.gd"
const ROSTER: = preload("res://scripts/logistics/general_roster.gd")
const PLAN: = "res://scripts/ui/general_plan_view.gd"
const WORD: = "SKIRMISH LAB"
const KIND: = "skirmish"
const REST_S: = 8.0
const SAMPLE_S: = 10.0
const KEEP_LAST: = 8
const CAPS: = [10, 20, 30, 45, 60]
const DEFAULT_CAP: = 45
const SIDES: = [2, 3, 6]
const PAIRS: = [[0, 1], [1, 0], [0, 2], [2, 1], [1, 2], [2, 0]]
const DEFAULT_MAPS: = [TesterMenu.Map.REALEAST]
const KEEP_FILES: = 400
enum St{LOADING, BUILDING, STARTING, RUNNING, DONE}
static var live: Node = null
static var _cfg_id: = 0
var game: Game = null
var state: int = St.LOADING
var panel: Node = null
var rec_dir: = ""
var rec_arg: = ""
var code_stamp: = ""
var version: = 1
var match_n: = 0
var run_id: = ""
var pick: = {}
var last: Array = []
var paused: = false
var typing: = false
var cap_min: = DEFAULT_CAP
var maps: Array = []
var sizes: Array = []
var sides: Array = []
var numbers: = {}
var changed: = {}
var changes: Array = []
var versions: = {}
var runs_left: = -1
var notes_n: = 0
var mark_now: = ""
var end_frame: Image = null
var end_frame_id: = ""
var note_for: = ""
var _busy: = false
var _built_once: = false
var _done_t: = 0.0
var _sample_m: = 0.0
var _tl: FileAccess = null
var _acc: = {}
var _alive: = {}
var _bal: = {}
var _sheet_was: = {}
var _lab_mtime: = 0
var _last_sig: = ""
var _note_seen: = 0
var _reader: MatchRecord = null
var _say_log: PackedStringArray = []
var _ended: = false
var _menu_map: = -1
var _change_t: = 0.0
var _end_card_was: = true
var _close_due: = false
const MIDGAME: = "res://scripts/modes/midgame_stage.gd"
var midgame = null
var watch = null
var plan = null
var mind = null
var mind_team: = 0
var _mind_t: = 0.0
var _mind_n: = {}
var league = null
const PAIRS_WE: = [[0, 1], [1, 0]]
var rebels: = false
var _ch_seed: = 0
var _ch_armies: Array = []
const ROTATION_V: = 3
var _rotation_old: = false
var watch_arg: = 0.0
var flags_now: Array = []
var _flag_day: = {}
var _changes_out: = 0
static func _now() -> float:
	if not _cut_d914c9_1:
		_cut_d914c9_1 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_now")
	var _cut: float
	return _cut
static func is_lab_match(g) -> bool:
	if not _cut_d914c9_2:
		_cut_d914c9_2 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:is_lab_match")
	var _cut: bool
	return _cut
static func hosted_untouched(g) -> bool:
	if not _cut_d914c9_3:
		_cut_d914c9_3 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:hosted_untouched")
	var _cut: bool
	return _cut
static func open_in(g: Node) -> Node:
	if not _cut_d914c9_4:
		_cut_d914c9_4 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:open_in")
	var _cut: Node
	return _cut
static func shut() -> void :
	if not _cut_d914c9_5:
		_cut_d914c9_5 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:shut")
static func map_list() -> Array:
	if not _cut_d914c9_6:
		_cut_d914c9_6 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:map_list")
	var _cut: Array
	return _cut
static func size_list() -> Array:
	if not _cut_d914c9_7:
		_cut_d914c9_7 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:size_list")
	var _cut: Array
	return _cut
static func side_counts() -> Array:
	if not _cut_d914c9_8:
		_cut_d914c9_8 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:side_counts")
	var _cut: Array
	return _cut
func _ready() -> void :
	if not _cut_d914c9_9:
		_cut_d914c9_9 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_ready")
func _exit_tree() -> void :
	if not _cut_d914c9_10:
		_cut_d914c9_10 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_exit_tree")
func _say(s: String) -> void :
	print("[skirmishlab] " + s)
	_say_log.append("%s  %s" % [Time.get_time_string_from_system(), s])
	if _say_log.size() > 40:
		_say_log.remove_at(0)
func said() -> PackedStringArray:
	if not _cut_d914c9_11:
		_cut_d914c9_11 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:said")
	var _cut: PackedStringArray
	return _cut
func _keep_sheet() -> void :
	if not _cut_d914c9_12:
		_cut_d914c9_12 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_keep_sheet")
func _restore_sheet() -> void :
	if not _cut_d914c9_13:
		_cut_d914c9_13 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_restore_sheet")
func _ok() -> bool:
	if not _cut_d914c9_14:
		_cut_d914c9_14 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_ok")
	var _cut: bool
	return _cut
func _pick() -> Dictionary:
	if not _cut_d914c9_15:
		_cut_d914c9_15 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_pick")
	var _cut: Dictionary
	return _cut
func _config(p: Dictionary) -> MatchConfig:
	if not _cut_d914c9_16:
		_cut_d914c9_16 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_config")
	var _cut: MatchConfig
	return _cut
func _next() -> void :
	if not _cut_d914c9_17:
		_cut_d914c9_17 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_next")
func number(id: String) -> float:
	if not _cut_d914c9_18:
		_cut_d914c9_18 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:number")
	var _cut: float
	return _cut
func set_number(id: String, v: float) -> void :
	if not _cut_d914c9_19:
		_cut_d914c9_19 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:set_number")
func reset_numbers() -> void :
	if not _cut_d914c9_20:
		_cut_d914c9_20 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:reset_numbers")
func load_version(n: int) -> void :
	if not _cut_d914c9_21:
		_cut_d914c9_21 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:load_version")
func version_list() -> Array:
	if not _cut_d914c9_22:
		_cut_d914c9_22 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:version_list")
	var _cut: Array
	return _cut
func version_now() -> int:
	if not _cut_d914c9_23:
		_cut_d914c9_23 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:version_now")
	var _cut: int
	return _cut
func _save_version() -> void :
	if not _cut_d914c9_24:
		_cut_d914c9_24 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_save_version")
func _flush_changes(all: = false) -> void :
	if not _cut_d914c9_25:
		_cut_d914c9_25 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_flush_changes")
func _begin() -> void :
	if not _cut_d914c9_26:
		_cut_d914c9_26 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_begin")
func _on_supply(team: int, _amount: float) -> void :
	if not _cut_d914c9_27:
		_cut_d914c9_27 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_on_supply")
func _on_delivered(f: Fob, amount: float) -> void :
	if not _cut_d914c9_28:
		_cut_d914c9_28 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_on_delivered")
func _physics_process(delta: float) -> void :
	if not _cut_d914c9_29:
		_cut_d914c9_29 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_physics_process")
func _mind_tick(delta: float) -> void :
	if not _cut_d914c9_30:
		_cut_d914c9_30 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_mind_tick")
func set_mind_team(t: int) -> void :
	if not _cut_d914c9_31:
		_cut_d914c9_31 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:set_mind_team")
func _stop(why: String) -> void :
	if not _cut_d914c9_32:
		_cut_d914c9_32 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_stop")
func close_when_built() -> bool:
	if not _cut_d914c9_33:
		_cut_d914c9_33 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:close_when_built")
	var _cut: bool
	return _cut
func toggle_pause() -> void :
	if not _cut_d914c9_34:
		_cut_d914c9_34 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:toggle_pause")
func skip() -> void :
	if not _cut_d914c9_35:
		_cut_d914c9_35 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:skip")
func open_note() -> void :
	if not _cut_d914c9_36:
		_cut_d914c9_36 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:open_note")
func open_note_for(id: String) -> void :
	if not _cut_d914c9_37:
		_cut_d914c9_37 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:open_note_for")
func open_note_last() -> void :
	if not _cut_d914c9_38:
		_cut_d914c9_38 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:open_note_last")
func _note_sent() -> int:
	if not _cut_d914c9_39:
		_cut_d914c9_39 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_note_sent")
	var _cut: int
	return _cut
func _watch_note(note) -> void :
	if not _cut_d914c9_40:
		_cut_d914c9_40 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_watch_note")
func note_word() -> String:
	if not _cut_d914c9_41:
		_cut_d914c9_41 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:note_word")
	var _cut: String
	return _cut
func side_rows() -> Array:
	if not _cut_d914c9_42:
		_cut_d914c9_42 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:side_rows")
	var _cut: Array
	return _cut
func clock() -> float:
	if not _cut_d914c9_43:
		_cut_d914c9_43 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:clock")
	var _cut: float
	return _cut
func _open_timeline() -> void :
	if not _cut_d914c9_44:
		_cut_d914c9_44 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_open_timeline")
func _close_timeline() -> void :
	if not _cut_d914c9_45:
		_cut_d914c9_45 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_close_timeline")
func _general_label(t: int) -> String:
	if not _cut_d914c9_46:
		_cut_d914c9_46 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_general_label")
	var _cut: String
	return _cut
func _event(kind: String, more: Dictionary = {}) -> void :
	if not _cut_d914c9_47:
		_cut_d914c9_47 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_event")
func _sample() -> void :
	if not _cut_d914c9_48:
		_cut_d914c9_48 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_sample")
func _end(outcome: String) -> void :
	if not _cut_d914c9_49:
		_cut_d914c9_49 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_end")
static func clock_words(secs: float) -> String:
	if not _cut_d914c9_50:
		_cut_d914c9_50 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:clock_words")
	var _cut: String
	return _cut
func flag(w: Dictionary) -> void :
	if not _cut_d914c9_51:
		_cut_d914c9_51 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:flag")
func adapt_words() -> Array:
	if not _cut_d914c9_52:
		_cut_d914c9_52 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:adapt_words")
	var _cut: Array
	return _cut
func mark(id: String, what: String) -> void :
	_append("marks.jsonl", {"id": id, "mark": what, "when": Time.get_datetime_string_from_system()})
	var its: = {}
	var found: = false
	if id == run_id:
		mark_now = what
		its = changed
		found = true
	for r: Dictionary in last:
		if String(r.id) == id:
			r.mark = what
			its = r.get("changed", {})
			found = true
	if found and what == "best":
		numbers = its.duplicate()
		_save_lab_file()
	_say("match %s marked %s" % [id, what.to_upper()])
func _append(file: String, rec: Dictionary) -> void :
	if rec_dir == "":
		return
	var p: = rec_dir.path_join(file)
	var f: = FileAccess.open(p, FileAccess.READ_WRITE if FileAccess.file_exists(p) else FileAccess.WRITE)
	if f == null:
		return
	f.seek_end()
	f.store_line(JSON.stringify(rec))
	f.close()
func _table_line(rec: Dictionary) -> void :
	if not _cut_d914c9_53:
		_cut_d914c9_53 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_table_line")
func _prune() -> void :
	if not _cut_d914c9_54:
		_cut_d914c9_54 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_prune")
static func _rec_dir(arg: String) -> String:
	if not _cut_d914c9_55:
		_cut_d914c9_55 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_rec_dir")
	var _cut: String
	return _cut
static func _code_stamp() -> String:
	if not _cut_d914c9_56:
		_cut_d914c9_56 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_code_stamp")
	var _cut: String
	return _cut
func _read_records() -> void :
	if not _cut_d914c9_57:
		_cut_d914c9_57 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_read_records")
func _load_lab_file(first: bool) -> void :
	if not _cut_d914c9_58:
		_cut_d914c9_58 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_load_lab_file")
func _save_lab_file() -> void :
	if rec_dir == "":
		return
	var ms: Array = []
	for m: int in maps:
		ms.append(String(TesterMenu.MAP_NAME[m]))
	var ss: Array = []
	for s: int in sizes:
		ss.append(String(TesterMenu.MAP_SIZE_SHOWN[s]))
	var f: = FileAccess.open(rec_dir.path_join("lab.json"), FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({"maps": ms, "sizes": ss, "sides": sides, "cap_min": cap_min, "numbers": numbers, 
		"rebels": rebels, "rotation_v": ROTATION_V}, "\t"))
	f.close()
	_lab_mtime = int(FileAccess.get_modified_time(rec_dir.path_join("lab.json")))
func toggle_rebels() -> void :
	if not _cut_d914c9_59:
		_cut_d914c9_59 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:toggle_rebels")
func toggle_map(m: int) -> void :
	if not _cut_d914c9_60:
		_cut_d914c9_60 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:toggle_map")
func toggle_size(s: int) -> void :
	if not _cut_d914c9_61:
		_cut_d914c9_61 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:toggle_size")
func toggle_sides(n: int) -> void :
	if not _cut_d914c9_62:
		_cut_d914c9_62 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:toggle_sides")
func set_cap(minutes: int) -> void :
	if not _cut_d914c9_63:
		_cut_d914c9_63 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:set_cap")
func _toggle(list: Array, v: int, offered: Array) -> void :
	if not _cut_d914c9_64:
		_cut_d914c9_64 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_toggle")
func _read_me() -> void :
	if not _cut_d914c9_65:
		_cut_d914c9_65 = true
		print("[demo-cut] res://scripts/modes/skirmish_lab.gd:_read_me")
const READ_ME: = "DEFILADE · THE SIMULATION LAB · THE SKIRMISH LAB'S RECORDS\nWritten by the game each time the lab opens (build %s, the general's code %s).\n\nA match: a whole skirmish (the game's SKIRMISH mode: bases, supply lorries, sheds, units bought with supply and men)\nwith nobody playing. The game's own AI general commands every side. It runs in real time, to its end: a side wins when\nthe others have no base left, or the lab stops it at its cap of minutes and records NO WINNER. A match's name is its\nnumber: \"12\" is the twelfth match this PC's lab has run.\n\nmatches.jsonl   one line a match, JSON: id, n, when, version, code, build, map, size, mapgen (the generated map's code,\n                else \"\"), sides (how many), seed, outcome (\"won\", \"no winner\" = the cap came first, \"skipped\" = NEXT\n                MATCH was pressed), winner (the side's number, -1 for none), winner_name, why (the game's own words),\n                secs (the match's length), cap_min, side (one entry a side: team, name, army, general, and as the match\n                ended: bank = supply in hand, men_bank = men it could still call up, men and hulls on the map, bases and\n                sheds built; over the whole match: earned and spent (supply), deliveries (lorry runs that arrived) and\n                delivered (supply they brought), lost (men), peak_men, peak_hulls), changed (the lab's numbers that were\n                off the game's own when the match was built, by id), changes (a number moved while the match ran:\n                m = the match second, id, from, to), watches (see HOW HE ADAPTS), flags (the rules it was flagged by),\n                mark, notes. Each side's entry also has, over the whole match: buys (what it bought: name -> how\n                many), spent_on (name -> supply), broke_s (seconds its bank was under the price of a rifle squad),\n                hoard_s (seconds its bank was over three rifle squads with nothing bought for 30 s), quiet_s (seconds\n                with nothing bought, no battle group formed or moved and nothing new said for 30 s), groups_formed,\n                groups_sent, attacks, bases_lost, lorries_lost, refused_s (why it bought nothing: the general's own\n                words -> seconds they stood) and said_s (every word of its spending -> seconds).\nmatches.md      the same as a table.\nmatch/ID.jsonl  one file a match, a line every 10 s of match: {\"k\":\"T\",\"m\": match seconds, \"sides\": one row a side\n                [team, bank, men_bank, men, hulls, bases, sheds, earned, spent, deliveries, lost], \"minds\": one entry a\n                side: \"rts\" and \"mind\" are the general's own status lines (what it is doing and why, in its own short\n                words), \"groups\" its battle groups (plan, phase, target, where, men)}. The first line (\"k\":\"head\") is the\n                match; lines with \"k\":\"E\" are things that happened (\"e\": what, \"m\": when): \"buy\" (team, what, price, bank\n                after), \"delivery\" (team, supply, bank), \"said\" (team, word: the general's spending pass said something\n                new), \"note\" (team, text: his own last note), \"group\" (team, id, plan, phase: FORM, MOVE, ATTACK, HOLD,\n                ENDED), \"base_lost\", \"lorry_lost\", \"change\" (a number moved: id, from, to), \"watch\", \"verdict\" and \"mind\" (team, text: a change\n                of that general's mind in plain words: a new main effort and why, a battle group formed, setting off,\n                attacking or over, a conclusion about the other side).\n                The newest 400 files are kept, and every match that has a vote, a note or a flag.\nflags.jsonl     the lab's own reports: {id, m, version, rule, number, from, to, why, when, first_today}.\nmarks.jsonl     the votes: {id, mark (good, bad or best), when}. BEST makes that match's numbers the base.\nnotes.jsonl     the notes written in the lab (L or REPORT): {id, m (match seconds), version, when, text}.\nlab.json        what the lab plays: {\"maps\": [names], \"sizes\": [names], \"sides\": [2, 3 or 6], \"cap_min\": minutes,\n                \"numbers\": {id: value}}. The lab reads it before every match, so writing this file changes what the\n                lab plays from the next match with the game untouched.\nversions.json   every set of numbers a match was built on, under its version's number: {\"3\": {\"numbers\": {id: value},\n                \"code\": the general's code stamp, \"when\"}}.\n\nTHE NUMBERS. An id is one number of the game's own balance sheet: \"truck_load\" (supply a lorry run brings),\n\"delivery_interval\" (seconds between lorry runs), \"truck_cost\", \"fob_cost\" (a new base), \"start_supply\", \"train_time\"\n(1 = the game's own, 2 = twice as long), \"build_rate\", \"mp_start\", \"mp_refill\" (men a minute), \"mp_max\",\n\"ai_bank_floor\" (supply the general keeps in hand), and a price \"cost:KEY\" for a unit or a building, KEY being the\ncard's own short name in capitals (\"cost:TANK\", \"cost:SQ_RIFLES\" the rifle squad, \"cost:BARRACKS\"). The lab offers only the numbers a check has proved do what they say; an id it does not\noffer is ignored. A number absent from \"numbers\" is at the game's own value.\n\nHOW HE ADAPTS. When a number is moved while a match runs, or the general loses lorries or a base, the lab watches his\nnext four minutes and gives a verdict a side: ADAPTED, DID NOT ADAPT, or NOT TESTED (he was not buying the thing, or the\nmatch ended first). The rules: \"price up\" (a unit's price raised a quarter or more: ADAPTED when the share of his\nspending on it falls by a fifth of what it was in the four minutes before), \"price down\" (lowered a fifth or more:\nADAPTED when he buys it a quarter more often), \"supply cut\" (a delivery's supply cut a quarter or more: ADAPTED when he\nbuys a lorry or stakes a base, or what he pays for a purchase falls by a fifth), \"lorries lost\" (two lost within a\nminute: ADAPTED when he buys one again), \"base lost\" (ADAPTED when he stakes another or forms a battle group). DID NOT\nADAPT flags the match: its line in matches.jsonl lists the rule under \"flags\", and flags.jsonl has the why.\n\nA version is the set of the lab's numbers and the general's code a match ran with; it goes up by one whenever either\nchanges. One match is one sample: compare versions over many matches on the same map and size.\n"
