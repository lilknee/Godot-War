class_name SimLab
extends Node


static var _cut_f90f61_1: bool = false
static var _cut_f90f61_2: bool = false
static var _cut_f90f61_3: bool = false
static var _cut_f90f61_4: bool = false
static var _cut_f90f61_5: bool = false
static var _cut_f90f61_6: bool = false
static var _cut_f90f61_7: bool = false
static var _cut_f90f61_8: bool = false
static var _cut_f90f61_9: bool = false
static var _cut_f90f61_10: bool = false
static var _cut_f90f61_11: bool = false
static var _cut_f90f61_12: bool = false
static var _cut_f90f61_13: bool = false
static var _cut_f90f61_14: bool = false
static var _cut_f90f61_15: bool = false
static var _cut_f90f61_16: bool = false
static var _cut_f90f61_17: bool = false
static var _cut_f90f61_18: bool = false
static var _cut_f90f61_19: bool = false
static var _cut_f90f61_20: bool = false
static var _cut_f90f61_21: bool = false
static var _cut_f90f61_22: bool = false
static var _cut_f90f61_23: bool = false
static var _cut_f90f61_24: bool = false
static var _cut_f90f61_25: bool = false
const PAGE: = preload("res://scripts/ui/sim_lab_page.gd")
const CQB: = "res://scripts/modes/cqb_lab.gd"
const SELF: = "res://scripts/modes/sim_lab.gd"
const SKIRMISH: = "res://scripts/modes/skirmish_lab.gd"
const CHOOSER: = "res://scripts/ui/sim_lab_chooser.gd"
const SECTION: = "sim_lab"
const WORD_CQB: = "CQB LAB"
const WORD_SKIRMISH: = "SKIRMISH LAB"
static var prefs_path: = "user://display.cfg"
static var enabled: bool = not UserArgs.args.has("--nosimlab")
static var pass_locked: = false
static var live: Node = null
static var which: = "cqb"
static var _prefs_read: = false
static var rounds_session: = 0
static var page_headless: = false
static var ended_ms: = {}
var game: Game = null
var lab: Node = null
var card: Node = null
var _metrics_node: Node = null
var _metrics_was: = Node.PROCESS_MODE_INHERIT
var _metrics_looked: = false
static func offered() -> bool:
	if not _cut_f90f61_1:
		_cut_f90f61_1 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:offered")
	var _cut: bool
	return _cut
static func read_prefs() -> void :
	if not _cut_f90f61_2:
		_cut_f90f61_2 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:read_prefs")
static func _save(key: String, v: Variant) -> void :
	if not _cut_f90f61_3:
		_cut_f90f61_3 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:_save")
static func game_of(n: Node) -> Game:
	if not _cut_f90f61_4:
		_cut_f90f61_4 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:game_of")
	var _cut: Game
	return _cut
static func kind_of(l) -> String:
	if not _cut_f90f61_5:
		_cut_f90f61_5 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:kind_of")
	var _cut: String
	return _cut
static func open_lab() -> Node:
	if not _cut_f90f61_6:
		_cut_f90f61_6 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:open_lab")
	var _cut: Node
	return _cut
static func choose(over: Node) -> void :
	if not _cut_f90f61_7:
		_cut_f90f61_7 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:choose")
static func open_from_menu(g: Game, kind: = "") -> void :
	if not _cut_f90f61_8:
		_cut_f90f61_8 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:open_from_menu")
static func open_in(g: Game, kind: = "cqb") -> Node:
	if not _cut_f90f61_9:
		_cut_f90f61_9 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:open_in")
	var _cut: Node
	return _cut
static func shut_lab() -> void :
	if not _cut_f90f61_10:
		_cut_f90f61_10 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:shut_lab")
static func close(g: Game) -> void :
	if not _cut_f90f61_11:
		_cut_f90f61_11 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:close")
static func attach(l: Node) -> void :
	if not _cut_f90f61_12:
		_cut_f90f61_12 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:attach")
static func make_page(l: Node) -> Node:
	if not _cut_f90f61_13:
		_cut_f90f61_13 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:make_page")
	var _cut: Node
	return _cut
static func stamp_or(hash8: String) -> String:
	if not _cut_f90f61_14:
		_cut_f90f61_14 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:stamp_or")
	var _cut: String
	return _cut
static func round_done(_l: Node, rec: Dictionary) -> void :
	if not _cut_f90f61_15:
		_cut_f90f61_15 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:round_done")
static func round_attrs(rec: Dictionary) -> Dictionary:
	if not _cut_f90f61_16:
		_cut_f90f61_16 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:round_attrs")
	var _cut: Dictionary
	return _cut
static func match_done(_l: Node, rec: Dictionary) -> void :
	if not _cut_f90f61_17:
		_cut_f90f61_17 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:match_done")
static func note_word() -> String:
	if not _cut_f90f61_18:
		_cut_f90f61_18 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:note_word")
	var _cut: String
	return _cut
static func vote(l: Node, id: String, what: String) -> void :
	if not _cut_f90f61_19:
		_cut_f90f61_19 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:vote")
static func note_saved(l: Node, rec: Dictionary) -> void :
	if not _cut_f90f61_20:
		_cut_f90f61_20 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:note_saved")
func _ready() -> void :
	if not _cut_f90f61_21:
		_cut_f90f61_21 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:_ready")
func _take_card() -> void :
	if not _cut_f90f61_22:
		_cut_f90f61_22 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:_take_card")
func _exit_tree() -> void :
	if not _cut_f90f61_23:
		_cut_f90f61_23 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:_exit_tree")
func _physics_process(_delta: float) -> void :
	if not _cut_f90f61_24:
		_cut_f90f61_24 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:_physics_process")
func _read_me() -> void :
	if not _cut_f90f61_25:
		_cut_f90f61_25 = true
		print("[demo-cut] res://scripts/modes/sim_lab.gd:_read_me")
const READ_ME: = "DEFILADE · THE SIMULATION LAB · THE CQB LAB'S RECORDS\nWritten by the game each time the lab opens (build %s, CQB code %s).\n\nA round: attackers (4 to 8) sent at one building held by defenders (1 to 4), to its end; what changes a round is in\nits \"vars\". Its name is its number and its scenario's letter: \"11B\" is the eleventh round of scenario B. Scenarios:\nB village house, D city block, F desert house, G soviet block, H autumn village house (A small house, C town house and\nE the parliament are no longer run; older records still name them).\n\nruns.jsonl    one line a round, JSON: id, round, letter, scene, ground, when, version, code, building {kind, size, rooms,\n              door, doors, deep}, outcome (cleared = the attackers won, held = the defenders won, stalemate = nobody in\n              150 s, or nothing at all for 45 s: \"quiet\" true; skipped), secs, times {stack, kick, bang, entry, first_in, clear ...: seconds from the order},\n              att and def {n, down, dead, shots, hits, dives, react_med, react_n, react_worst (seconds from seen to\n              rifle up), door_s (seconds stood in a doorway), dwell, cross_n, cross_med, cross_worst (metres off a\n              doorway's middle), stall_s, dither, prone_in_s, rifle_up (share of the walk inside with the rifle up)},\n              jam_s, surrenders, own_at_feet, own_stepped, dials (every variable's value), changed (those off the\n              game's own), switches, mark (mark_when \"during\" when it was cast while the round ran), notes;\n              vars {att, out, side, side_used, def, place, place_used, do, order, order_used, seed, start_m ...};\n              att and def also {spin_deg_s, half_turns, walked_in, gained_in, overlap_n, flips, short_stays,\n              idle_alive_s, rifle_off_s, slide_s, own_hurt, own_down (men hurt and put down by a grenade of their own\n              side's, 20 hp or more in the instant it burst)}; throws [{t, side, man, take, near_door, aim_in}], door_throws\n              {take: n}, burst_to_in, dive_log [{t, side, man, nade, thrower, m, wall}], def_end, stale_kind.\nruns.md       the same as a table.\ntracks/ID.json  one file a round: every man every 0.25 s as [t, x, y, z, state, speed, flags, hp, face, aim, take]\n              (face and aim in degrees; take an index into that man's own \"takes\"); \"flags\" and \"states\"\n              in the file say what the numbers mean; \"events\" is the round's own timeline [t, kind, text].\nmarks.jsonl   the votes: {id, mark (good, bad or best), when}. BEST also makes that round's variables the base.\nnotes.jsonl   the notes (L or N in the lab): the round, the second in it, the drill's stage, the camera, every man's\n              state, the variables, the words; its picture is notes/<round>_<time>_<n>.png.\ndials.json    the base the next round starts from: {\"dials\": {id: value}, \"rules\": {narrow, wait, doorpost},\n              \"explore\": bool, \"scenes\": \"BHFDG\", \"vary\": bool}. The lab reads it before every round, so writing this file\n              retunes the lab from the next round with the game untouched. A variable's id, range and meaning are in\n              every runs.jsonl line's \"dials\" and on the lab's page. \"learn\": true is LEARN BY ITSELF.\nlearn.json    THE LAB THAT LEARNS' sheet (only once LEARN BY ITSELF has been on): for each switch it deals -- the\n              order (AUTO or the plain click, from four attackers), the fire team outside (five or more, on the plain\n              click) and blind fire at the door -- [off, on] over its TRIAL rounds (each switch a fair coin on a round\n              that can take it): n, the sum of their scores, the sum of squares, the same by building letter;\n              \"sets\" every round by the exact set it played, \"kinds\" by kind (trial, best, base = the lab as it\n              is); \"learned\" says it all in words.\n              A round's score (0 to 1) is in its runs.jsonl line under \"learn\": did the squad take the building\n              (0.45), how many of it were left (0.25), how fast (0.10), how clean it looked, its own grenades counted\n              (0.20), moved by a vote. It scores the assault only, and it never changes the game: a winner is a recommendation.\n              A new build's code starts a new sheet (the old one is kept as learn_<code>.json), and so does a sheet of\n              an older kind. \"learn\" is on by itself in a build until the page or dials.json switches it off.\n\nA version is the set of variables and the CQB code a round ran with; it goes up by one whenever either changes.\nOne round is one sample: compare versions over many rounds of the same scenario.\n"
