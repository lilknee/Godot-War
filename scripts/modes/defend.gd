class_name Defend
extends Node


static var _cut_777dc5_1: bool = false
static var _cut_777dc5_2: bool = false
static var _cut_777dc5_3: bool = false
static var _cut_777dc5_4: bool = false
static var _cut_777dc5_5: bool = false
static var _cut_777dc5_6: bool = false
static var _cut_777dc5_7: bool = false
static var _cut_777dc5_8: bool = false
static var _cut_777dc5_9: bool = false
static var _cut_777dc5_10: bool = false
static var _cut_777dc5_11: bool = false
static var _cut_777dc5_12: bool = false
static var _cut_777dc5_13: bool = false
static var _cut_777dc5_14: bool = false
static var _cut_777dc5_15: bool = false
static var _cut_777dc5_16: bool = false
static var _cut_777dc5_17: bool = false
static var _cut_777dc5_18: bool = false
static var _cut_777dc5_19: bool = false
static var _cut_777dc5_20: bool = false
static var _cut_777dc5_21: bool = false
static var _cut_777dc5_22: bool = false
static var _cut_777dc5_23: bool = false
static var _cut_777dc5_24: bool = false
static var _cut_777dc5_25: bool = false
static var _cut_777dc5_26: bool = false
static var _cut_777dc5_27: bool = false
static var _cut_777dc5_28: bool = false
static var _cut_777dc5_29: bool = false
static var _cut_777dc5_30: bool = false
static var _cut_777dc5_31: bool = false
static var _cut_777dc5_32: bool = false
static var _cut_777dc5_33: bool = false
static var _cut_777dc5_34: bool = false
static var _cut_777dc5_35: bool = false
static var _cut_777dc5_36: bool = false
static var _cut_777dc5_37: bool = false
static var _cut_777dc5_38: bool = false
static var _cut_777dc5_39: bool = false
static var _cut_777dc5_40: bool = false
static var _cut_777dc5_41: bool = false
static var _cut_777dc5_42: bool = false
static var _cut_777dc5_43: bool = false
static var _cut_777dc5_44: bool = false
static var _cut_777dc5_45: bool = false
static var _cut_777dc5_46: bool = false
static var _cut_777dc5_47: bool = false
static var _cut_777dc5_48: bool = false
static var _cut_777dc5_49: bool = false
static var _cut_777dc5_50: bool = false
static var _cut_777dc5_51: bool = false
static var _cut_777dc5_52: bool = false
static var _cut_777dc5_53: bool = false
static var _cut_777dc5_54: bool = false
const WORD: = "DEFEND"
enum Kind{OFF, LINE, RING}
const KIND_NAME: = ["", "THE LINE", "ENCIRCLED"]
const KIND_NOTE: = ["", "Four points down a long map. Lose one and you fall back to the next.", 
	"One town. They come from every side."]
enum Rule{WAVES, RESERVES}
const RULE_NAME: = ["WAVES", "RESERVES"]
const RULE_NOTE: = ["Wave after wave, each one stronger. A quiet between them to dig.", 
	"They attack without a pause until their reserves are spent."]
enum Phase{BUILD, FIGHT, BREAK, LULL, OVER}
const PHASE_NAME: = ["BUILD", "FIGHT", "BREAK", "LULL", "OVER"]
const SEATS: = 4
const MAP_DOOR: = preload("res://scripts/world/map_door.gd")
const MEMBERS: = 8
const TICK: = 0.5
const AI_SHOP_EVERY: = 15.0
const HOLD_IN_EVERY: = 2.5
const HOLD_IN_PAD: = 16.0
const HOLD_IN_KEEP: = 30.0
const WAVE_CHOICES: = [6, 10, 15, 0]
const SIDE_WORD: = ["DEFENDERS", "ATTACKERS"]
static var on: = false
static var enabled: bool = not UserArgs.args.has("--nodefend")
static var i: Defend = null
static var _attack_side: = false
static var _build_s: = -1.0
static var _take_k: = 1.0
static var _end_at: = -1.0
static var _biome: = -1
static var tell_rides: bool = UserArgs.args.has("--defendrides")
var hunt: Hunt = null
var game: Game = null
var sites: = DefendSites.new()
var kind: = Kind.LINE
var rule: = Rule.WAVES
var phase: = Phase.BUILD
var phase_left: = 0.0
var wave: = 0
var waves_total: = 10
var tier: = 0
var active: = 0
var holders: Array[int] = []
var take: = 0.0
var in_ring: = Vector2i.ZERO
var reserve: = 0
var reserve_start: = 0
var def_seats: = 1
var att_seats: = 1
var def_total: = 40
var att_total: = 60
var k: = 1.0
var build_s: = DefendWaves.FIRST_BUILD
var wave_max: = DefendWaves.WAVE_MAX
var break_s: = DefendWaves.BREAK_S
var lull_s: = DefendWaves.LULL_S
var strength: = 1.0
var supply_k: = 1.0
var alive: = [0, 0]
var coming: = [0, 0]
var fighting: = [0, 0]
var kills: = [0, 0]
var hull_kills: = [0, 0]
var paid: = [0.0, 0.0]
var news: Array = []
var news_n: = 0
var reason: = ""
var arrive: DefendArrive = null
var attack: DefendAttack = null
var hold: DefendHold = null
var works: = DefenceWorks.new()
var hud: DefendHud = null
var incoming: DefendIncoming = null
var flags: Array = []
var _t: = 0.0
var _wave_t: = 0.0
var _wave_peak: = 0
var _last_sent: = false
var _hold_t: = 0.0
var _paid_hulls: = {}
var _income: = [0.0, 0.0]
var _turned: = {}
var _tell_t: = 0.0
var stood: Array = []
var _stood_t: = 0.0
var _most_take: = 0.0
static var old_break: = UserArgs.args.has("--olddefendbreak")
const GONE_MIN: = 3
const GONE_ODDS: = 12
const GONE_NEEDS: = 8
var pressed_on: = 0
var _pressing: = false
static func shell_word(cfg: MatchConfig, a: String) -> void :
	if not _cut_777dc5_1:
		_cut_777dc5_1 = true
		print("[demo-cut] res://scripts/modes/defend.gd:shell_word")
static func sync(cfg: MatchConfig) -> void :
	if not _cut_777dc5_2:
		_cut_777dc5_2 = true
		print("[demo-cut] res://scripts/modes/defend.gd:sync")
static func after_sync(cfg: MatchConfig, slots: HuntSlots) -> void :
	if not _cut_777dc5_3:
		_cut_777dc5_3 = true
		print("[demo-cut] res://scripts/modes/defend.gd:after_sync")
static func play_from_menu(g: Game, st: DefendSetup) -> void :
	if not _cut_777dc5_4:
		_cut_777dc5_4 = true
		print("[demo-cut] res://scripts/modes/defend.gd:play_from_menu")
static func begin_lobby(g: Game, lb, versus: bool) -> void :
	if not _cut_777dc5_5:
		_cut_777dc5_5 = true
		print("[demo-cut] res://scripts/modes/defend.gd:begin_lobby")
static func att_men_for(def_seats: int, str_k: float) -> int:
	if not _cut_777dc5_6:
		_cut_777dc5_6 = true
		print("[demo-cut] res://scripts/modes/defend.gd:att_men_for")
	var _cut: int
	return _cut
static func side_word(side: int) -> String:
	if not _cut_777dc5_7:
		_cut_777dc5_7 = true
		print("[demo-cut] res://scripts/modes/defend.gd:side_word")
	var _cut: String
	return _cut
static func title() -> String:
	if not _cut_777dc5_8:
		_cut_777dc5_8 = true
		print("[demo-cut] res://scripts/modes/defend.gd:title")
	var _cut: String
	return _cut
func setup(h: Hunt) -> void :
	if not _cut_777dc5_9:
		_cut_777dc5_9 = true
		print("[demo-cut] res://scripts/modes/defend.gd:setup")
func _exit_tree() -> void :
	if not _cut_777dc5_10:
		_cut_777dc5_10 = true
		print("[demo-cut] res://scripts/modes/defend.gd:_exit_tree")
func deal_starts() -> void :
	if not _cut_777dc5_11:
		_cut_777dc5_11 = true
		print("[demo-cut] res://scripts/modes/defend.gd:deal_starts")
func _raise_flags() -> void :
	if not _cut_777dc5_12:
		_cut_777dc5_12 = true
		print("[demo-cut] res://scripts/modes/defend.gd:_raise_flags")
func seat_index(p) -> int:
	if not _cut_777dc5_13:
		_cut_777dc5_13 = true
		print("[demo-cut] res://scripts/modes/defend.gd:seat_index")
	var _cut: int
	return _cut
func bearing_of(p, front: = 0) -> float:
	if not _cut_777dc5_14:
		_cut_777dc5_14 = true
		print("[demo-cut] res://scripts/modes/defend.gd:bearing_of")
	var _cut: float
	return _cut
func seat_entry(p, slot: int, front: = 0) -> Vector3:
	if not _cut_777dc5_15:
		_cut_777dc5_15 = true
		print("[demo-cut] res://scripts/modes/defend.gd:seat_entry")
	var _cut: Vector3
	return _cut
func rally_of(p, front: = 0) -> Vector3:
	if not _cut_777dc5_16:
		_cut_777dc5_16 = true
		print("[demo-cut] res://scripts/modes/defend.gd:rally_of")
	var _cut: Vector3
	return _cut
func begin() -> void :
	if not _cut_777dc5_17:
		_cut_777dc5_17 = true
		print("[demo-cut] res://scripts/modes/defend.gd:begin")
func _set_supply(team: int, amount: float) -> void :
	if not _cut_777dc5_18:
		_cut_777dc5_18 = true
		print("[demo-cut] res://scripts/modes/defend.gd:_set_supply")
func pay(team: int, amount: float) -> void :
	if not _cut_777dc5_19:
		_cut_777dc5_19 = true
		print("[demo-cut] res://scripts/modes/defend.gd:pay")
func supply(team: int) -> float:
	if not _cut_777dc5_20:
		_cut_777dc5_20 = true
		print("[demo-cut] res://scripts/modes/defend.gd:supply")
	var _cut: float
	return _cut
func command(p) -> void :
	if not _cut_777dc5_21:
		_cut_777dc5_21 = true
		print("[demo-cut] res://scripts/modes/defend.gd:command")
static func clock_word(s: float) -> String:
	if not _cut_777dc5_22:
		_cut_777dc5_22 = true
		print("[demo-cut] res://scripts/modes/defend.gd:clock_word")
	var _cut: String
	return _cut
func say(words: String, theirs: = "") -> void :
	if not _cut_777dc5_23:
		_cut_777dc5_23 = true
		print("[demo-cut] res://scripts/modes/defend.gd:say")
func step(delta: float) -> void :
	if not _cut_777dc5_24:
		_cut_777dc5_24 = true
		print("[demo-cut] res://scripts/modes/defend.gd:step")
func defenders_gone() -> bool:
	if not _cut_777dc5_25:
		_cut_777dc5_25 = true
		print("[demo-cut] res://scripts/modes/defend.gd:defenders_gone")
	var _cut: bool
	return _cut
func _count_sides() -> void :
	if not _cut_777dc5_26:
		_cut_777dc5_26 = true
		print("[demo-cut] res://scripts/modes/defend.gd:_count_sides")
func man_died(who) -> void :
	if not _cut_777dc5_27:
		_cut_777dc5_27 = true
		print("[demo-cut] res://scripts/modes/defend.gd:man_died")
func _pay_hulls() -> void :
	if not _cut_777dc5_28:
		_cut_777dc5_28 = true
		print("[demo-cut] res://scripts/modes/defend.gd:_pay_hulls")
func _tick_income() -> void :
	if not _cut_777dc5_29:
		_cut_777dc5_29 = true
		print("[demo-cut] res://scripts/modes/defend.gd:_tick_income")
func _open() -> void :
	if not _cut_777dc5_30:
		_cut_777dc5_30 = true
		print("[demo-cut] res://scripts/modes/defend.gd:_open")
func _send_wave() -> void :
	if not _cut_777dc5_31:
		_cut_777dc5_31 = true
		print("[demo-cut] res://scripts/modes/defend.gd:_send_wave")
func _tick_fight() -> void :
	if not _cut_777dc5_32:
		_cut_777dc5_32 = true
		print("[demo-cut] res://scripts/modes/defend.gd:_tick_fight")
func _pay_wave(share: = 1.0) -> void :
	if not _cut_777dc5_33:
		_cut_777dc5_33 = true
		print("[demo-cut] res://scripts/modes/defend.gd:_pay_wave")
func _tick_point() -> void :
	if not _cut_777dc5_34:
		_cut_777dc5_34 = true
		print("[demo-cut] res://scripts/modes/defend.gd:_tick_point")
func _point_falls() -> void :
	if not _cut_777dc5_35:
		_cut_777dc5_35 = true
		print("[demo-cut] res://scripts/modes/defend.gd:_point_falls")
func _resume() -> void :
	if not _cut_777dc5_36:
		_cut_777dc5_36 = true
		print("[demo-cut] res://scripts/modes/defend.gd:_resume")
func _plan_next() -> void :
	if not _cut_777dc5_37:
		_cut_777dc5_37 = true
		print("[demo-cut] res://scripts/modes/defend.gd:_plan_next")
func _push_tell() -> String:
	if not _cut_777dc5_38:
		_cut_777dc5_38 = true
		print("[demo-cut] res://scripts/modes/defend.gd:_push_tell")
	var _cut: String
	return _cut
func _way_tail(me: int) -> String:
	if not _cut_777dc5_39:
		_cut_777dc5_39 = true
		print("[demo-cut] res://scripts/modes/defend.gd:_way_tail")
	var _cut: String
	return _cut
func point_word(idx: int) -> String:
	if not _cut_777dc5_40:
		_cut_777dc5_40 = true
		print("[demo-cut] res://scripts/modes/defend.gd:point_word")
	var _cut: String
	return _cut
func forfeit(side: int) -> void :
	if not _cut_777dc5_41:
		_cut_777dc5_41 = true
		print("[demo-cut] res://scripts/modes/defend.gd:forfeit")
func _finish(w: int, why: String) -> void :
	if not _cut_777dc5_42:
		_cut_777dc5_42 = true
		print("[demo-cut] res://scripts/modes/defend.gd:_finish")
func end_lines(me: int) -> String:
	if not _cut_777dc5_43:
		_cut_777dc5_43 = true
		print("[demo-cut] res://scripts/modes/defend.gd:end_lines")
	var _cut: String
	return _cut
static func _theirs_of(why: String) -> String:
	if not _cut_777dc5_44:
		_cut_777dc5_44 = true
		print("[demo-cut] res://scripts/modes/defend.gd:_theirs_of")
	var _cut: String
	return _cut
func reason_for(me: int) -> String:
	if not _cut_777dc5_45:
		_cut_777dc5_45 = true
		print("[demo-cut] res://scripts/modes/defend.gd:reason_for")
	var _cut: String
	return _cut
func end_reason(w: int) -> String:
	if not _cut_777dc5_46:
		_cut_777dc5_46 = true
		print("[demo-cut] res://scripts/modes/defend.gd:end_reason")
	var _cut: String
	return _cut
func attack_limit(at: Vector3, bearing: = 0.0) -> Vector3:
	if not _cut_777dc5_47:
		_cut_777dc5_47 = true
		print("[demo-cut] res://scripts/modes/defend.gd:attack_limit")
	var _cut: Vector3
	return _cut
func _hold_in() -> void :
	if not _cut_777dc5_48:
		_cut_777dc5_48 = true
		print("[demo-cut] res://scripts/modes/defend.gd:_hold_in")
func camera_keep(at: Vector3) -> Vector3:
	if not _cut_777dc5_49:
		_cut_777dc5_49 = true
		print("[demo-cut] res://scripts/modes/defend.gd:camera_keep")
	var _cut: Vector3
	return _cut
func why_not(p, e: Dictionary) -> String:
	if not _cut_777dc5_50:
		_cut_777dc5_50 = true
		print("[demo-cut] res://scripts/modes/defend.gd:why_not")
	var _cut: String
	return _cut
func by_road(p, e: Dictionary) -> bool:
	if not _cut_777dc5_51:
		_cut_777dc5_51 = true
		print("[demo-cut] res://scripts/modes/defend.gd:by_road")
	var _cut: bool
	return _cut
func bought(p, e: Dictionary, hull_kind: int) -> void :
	if not _cut_777dc5_52:
		_cut_777dc5_52 = true
		print("[demo-cut] res://scripts/modes/defend.gd:bought")
func unbought(p, e: Dictionary) -> bool:
	if not _cut_777dc5_53:
		_cut_777dc5_53 = true
		print("[demo-cut] res://scripts/modes/defend.gd:unbought")
	var _cut: bool
	return _cut
func state_from_host(d: Dictionary) -> void :
	if not _cut_777dc5_54:
		_cut_777dc5_54 = true
		print("[demo-cut] res://scripts/modes/defend.gd:state_from_host")
