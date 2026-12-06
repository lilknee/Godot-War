class_name Hunt
extends Node


static var _cut_a19ed3_1: bool = false
static var _cut_a19ed3_2: bool = false
static var _cut_a19ed3_3: bool = false
static var _cut_a19ed3_4: bool = false
static var _cut_a19ed3_5: bool = false
static var _cut_a19ed3_6: bool = false
static var _cut_a19ed3_7: bool = false
static var _cut_a19ed3_8: bool = false
static var _cut_a19ed3_9: bool = false
static var _cut_a19ed3_10: bool = false
static var _cut_a19ed3_11: bool = false
static var _cut_a19ed3_12: bool = false
static var _cut_a19ed3_13: bool = false
static var _cut_a19ed3_14: bool = false
static var _cut_a19ed3_15: bool = false
static var _cut_a19ed3_16: bool = false
static var _cut_a19ed3_17: bool = false
static var _cut_a19ed3_18: bool = false
static var _cut_a19ed3_19: bool = false
static var _cut_a19ed3_20: bool = false
static var _cut_a19ed3_21: bool = false
static var _cut_a19ed3_22: bool = false
static var _cut_a19ed3_23: bool = false
static var _cut_a19ed3_24: bool = false
static var _cut_a19ed3_25: bool = false
static var _cut_a19ed3_26: bool = false
static var _cut_a19ed3_27: bool = false
static var _cut_a19ed3_28: bool = false
static var _cut_a19ed3_29: bool = false
static var _cut_a19ed3_30: bool = false
static var _cut_a19ed3_31: bool = false
static var _cut_a19ed3_32: bool = false
static var _cut_a19ed3_33: bool = false
static var _cut_a19ed3_34: bool = false
static var _cut_a19ed3_35: bool = false
static var _cut_a19ed3_36: bool = false
static var _cut_a19ed3_37: bool = false
static var _cut_a19ed3_38: bool = false
static var _cut_a19ed3_39: bool = false
static var _cut_a19ed3_40: bool = false
static var _cut_a19ed3_41: bool = false
static var _cut_a19ed3_42: bool = false
static var _cut_a19ed3_43: bool = false
static var _cut_a19ed3_44: bool = false
static var _cut_a19ed3_45: bool = false
static var _cut_a19ed3_46: bool = false
static var _cut_a19ed3_47: bool = false
static var _cut_a19ed3_48: bool = false
static var _cut_a19ed3_49: bool = false
static var _cut_a19ed3_50: bool = false
static var _cut_a19ed3_51: bool = false
static var _cut_a19ed3_52: bool = false
static var _cut_a19ed3_53: bool = false
static var _cut_a19ed3_54: bool = false
static var _cut_a19ed3_55: bool = false
static var _cut_a19ed3_56: bool = false
static var _cut_a19ed3_57: bool = false
static var _cut_a19ed3_58: bool = false
static var _cut_a19ed3_59: bool = false
static var _cut_a19ed3_60: bool = false
static var _cut_a19ed3_61: bool = false
static var _cut_a19ed3_62: bool = false
static var _cut_a19ed3_63: bool = false
static var _cut_a19ed3_64: bool = false
static var _cut_a19ed3_65: bool = false
static var _cut_a19ed3_66: bool = false
static var _cut_a19ed3_67: bool = false
static var _cut_a19ed3_68: bool = false
const WORD: = "SEARCH AND DESTROY"
const FIELD_GENERAL: = preload("res://scripts/ai/field_general.gd")
const OUT_AFTER: = 20.0
const HOLD_S: = 75.0
const TICK: = 0.5
const SECTION: = 8
const BIG: = [SandboxGround.Ground.CITY, SandboxGround.Ground.FRONT, SandboxGround.Ground.AUTUMN, 
	SandboxGround.Ground.DESERT]
const START_SUPPLY: = 400
const TOOLS: = [CommandLayer.Tool.TRENCH, CommandLayer.Tool.WIRE, CommandLayer.Tool.MINE, CommandLayer.Tool.IED, 
	CommandLayer.Tool.NETTING, 
	CommandLayer.Tool.TANKPIT, CommandLayer.Tool.CWALL, CommandLayer.Tool.TANKTRAP, CommandLayer.Tool.HMG, 
	CommandLayer.Tool.TOWER, CommandLayer.Tool.BUNKER, CommandLayer.Tool.SANDBAGS, CommandLayer.Tool.DEFENCES, 
	CommandLayer.Tool.MEDIC_TENT, CommandLayer.Tool.MEDEVAC]
const AI_SHOP_EVERY: = 20.0
static var on: = false
static var enabled: bool = not UserArgs.args.has("--nohunt")
static var i: Hunt = null
static var _slots: HuntSlots = null
static var _played_dice: = 0
static var _wide: = false
static var _tested: bool = ( func() -> bool:
	var t: = false
	for a in UserArgs.args:
		t = t or (a.begins_with("--nettest") and a != "--nettest-child")
	return t and not UserArgs.args.has("--nettest-child")).call()
static var _end_at: float = ( func() -> float:
	for a in UserArgs.args:
		if a.begins_with("--huntend="):
			return float(a.get_slice("=", 1))
	return -1.0).call()
class Player:
	extends RefCounted
	var seat: = ""
	var side: = 0
	var force: = 0
	var who: = 0
	var name: = ""
	var army: Army = null
	var spot: = Vector3.INF
	var squads: Array = []
	var hulls: Array = []
	var general = null
	var out: = false
	var place: = 0
	var none_t: = 0.0
	var standing: = 0
	var down: = 0
	var hulls_left: = 0
	var start_men: = 0
	var start_hulls: = 0
	var out_at: = -1.0
	var shop_t: = 0.0
	var crew: = 0
	var start_total: = 0
	func human() -> bool:
		var _cut: bool
		return _cut
	func label() -> String:
		var _cut: String
		return _cut
var game: Game = null
var slots: HuntSlots = null
var players: Array[Player] = []
var teams: = 2
var homes: Array = []
var search: HuntSearch = null
var ring: HuntRing = null
var drops: HuntDrops = null
var shop: HuntShop = null
var drop: RoyaleDrop = null
var works: HuntWorks = null
var hud: HuntHud = null
var net: NetHunt = null
var defend: Defend = null
var rng: = RandomNumberGenerator.new()
var begun: = false
var over: = false
var winner: = -1
var clock: = 0.0
var outs: = 0
var _await: = false
var _await_t: = 0.0
var _t: = 0.0
var _gen_next: = 0
var _serial: = {}
var _fogless: = false
static func sync(cfg: MatchConfig) -> void :
	if not _cut_a19ed3_1:
		_cut_a19ed3_1 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:sync")
static func _shell_seats(t: int, z: int) -> HuntSlots:
	if not _cut_a19ed3_2:
		_cut_a19ed3_2 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_shell_seats")
	var _cut: HuntSlots
	return _cut
static func widen_tables() -> void :
	if not _cut_a19ed3_3:
		_cut_a19ed3_3 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:widen_tables")
static func _narrow_tables() -> void :
	if not _cut_a19ed3_4:
		_cut_a19ed3_4 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_narrow_tables")
static func enet_seat(taken: Array) -> String:
	if not _cut_a19ed3_5:
		_cut_a19ed3_5 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:enet_seat")
	var _cut: String
	return _cut
static func grounds() -> Array:
	if not _cut_a19ed3_6:
		_cut_a19ed3_6 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:grounds")
	var _cut: Array
	return _cut
static func random_ground() -> int:
	if not _cut_a19ed3_7:
		_cut_a19ed3_7 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:random_ground")
	var _cut: int
	return _cut
static func forces_of(side: int) -> int:
	if not _cut_a19ed3_8:
		_cut_a19ed3_8 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:forces_of")
	var _cut: int
	return _cut
static func human_side(side: int) -> bool:
	if not _cut_a19ed3_9:
		_cut_a19ed3_9 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:human_side")
	var _cut: bool
	return _cut
static func seat_me(g: Node) -> void :
	if not _cut_a19ed3_10:
		_cut_a19ed3_10 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:seat_me")
static func offers(t: int) -> bool:
	if not _cut_a19ed3_11:
		_cut_a19ed3_11 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:offers")
	var _cut: bool
	return _cut
static func play_from_menu(g: Game, h: HuntSlots) -> void :
	if not _cut_a19ed3_12:
		_cut_a19ed3_12 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:play_from_menu")
static func begin_lobby(g: Game, lb, versus: bool) -> void :
	if not _cut_a19ed3_13:
		_cut_a19ed3_13 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:begin_lobby")
static func _begin_with_plate(g: Game, c: MatchConfig) -> void :
	if not _cut_a19ed3_14:
		_cut_a19ed3_14 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_begin_with_plate")
func setup(g: Game) -> void :
	if not _cut_a19ed3_15:
		_cut_a19ed3_15 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:setup")
func _deal_starts() -> void :
	if not _cut_a19ed3_16:
		_cut_a19ed3_16 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_deal_starts")
func _exit_tree() -> void :
	if not _cut_a19ed3_17:
		_cut_a19ed3_17 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_exit_tree")
func my_seat() -> String:
	if not _cut_a19ed3_18:
		_cut_a19ed3_18 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:my_seat")
	var _cut: String
	return _cut
func player_at(seat: String) -> Player:
	if not _cut_a19ed3_19:
		_cut_a19ed3_19 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:player_at")
	var _cut: Player
	return _cut
func me() -> Player:
	if not _cut_a19ed3_20:
		_cut_a19ed3_20 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:me")
	var _cut: Player
	return _cut
func home_of(team: int) -> Vector3:
	if not _cut_a19ed3_21:
		_cut_a19ed3_21 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:home_of")
	var _cut: Vector3
	return _cut
func objective_for(team: int, from: Vector3) -> Vector3:
	if not _cut_a19ed3_22:
		_cut_a19ed3_22 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:objective_for")
	var _cut: Vector3
	return _cut
func commanded(_v) -> bool:
	if not _cut_a19ed3_23:
		_cut_a19ed3_23 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:commanded")
	var _cut: bool
	return _cut
func canopy_colours() -> Array:
	if not _cut_a19ed3_24:
		_cut_a19ed3_24 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:canopy_colours")
	var _cut: Array
	return _cut
func on_round_spawned() -> void :
	if not _cut_a19ed3_25:
		_cut_a19ed3_25 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:on_round_spawned")
func _joiners_wanted() -> int:
	if not _cut_a19ed3_26:
		_cut_a19ed3_26 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_joiners_wanted")
	var _cut: int
	return _cut
func _joiners_live() -> int:
	if not _cut_a19ed3_27:
		_cut_a19ed3_27 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_joiners_live")
	var _cut: int
	return _cut
func _camera_home() -> void :
	if not _cut_a19ed3_28:
		_cut_a19ed3_28 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_camera_home")
func begin() -> void :
	if not _cut_a19ed3_29:
		_cut_a19ed3_29 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:begin")
func _lay(p: Player) -> void :
	if not _cut_a19ed3_30:
		_cut_a19ed3_30 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_lay")
func _inward(at: Vector3) -> Vector3:
	if not _cut_a19ed3_31:
		_cut_a19ed3_31 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_inward")
	var _cut: Vector3
	return _cut
func _hull_at(team: int, kind: int, spot: Vector3, facing: Vector3) -> Vehicle:
	if not _cut_a19ed3_32:
		_cut_a19ed3_32 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_hull_at")
	var _cut: Vehicle
	return _cut
func _own_hull(p: Player, v: Vehicle) -> void :
	if not _cut_a19ed3_33:
		_cut_a19ed3_33 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_own_hull")
func _next_squad(team: int) -> int:
	if not _cut_a19ed3_34:
		_cut_a19ed3_34 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_next_squad")
	var _cut: int
	return _cut
func _own_squad(p: Player, sq: Squad) -> void :
	if not _cut_a19ed3_35:
		_cut_a19ed3_35 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_own_squad")
func _command(p: Player) -> void :
	if not _cut_a19ed3_36:
		_cut_a19ed3_36 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_command")
func _hand_to(p: Player) -> void :
	if not _cut_a19ed3_37:
		_cut_a19ed3_37 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_hand_to")
func drop_point(p: Player) -> Vector3:
	if not _cut_a19ed3_38:
		_cut_a19ed3_38 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:drop_point")
	var _cut: Vector3
	return _cut
func buy(id: String) -> String:
	if not _cut_a19ed3_39:
		_cut_a19ed3_39 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:buy")
	var _cut: String
	return _cut
func buy_for(team: int, force: int, id: String, at: Vector3) -> String:
	if not _cut_a19ed3_40:
		_cut_a19ed3_40 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:buy_for")
	var _cut: String
	return _cut
func hull_down(p: Player, kind: int, at: Vector3) -> void :
	if not _cut_a19ed3_41:
		_cut_a19ed3_41 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:hull_down")
func men_down(p: Player, kinds: Array, spots: Array) -> void :
	if not _cut_a19ed3_42:
		_cut_a19ed3_42 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:men_down")
func load_landed(l: RoyaleDrop.Load) -> void :
	if not _cut_a19ed3_43:
		_cut_a19ed3_43 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:load_landed")
func _ai_shop(p: Player) -> void :
	if not _cut_a19ed3_44:
		_cut_a19ed3_44 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_ai_shop")
static func _ai_hull(hull_i: int) -> bool:
	if not _cut_a19ed3_45:
		_cut_a19ed3_45 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_ai_hull")
	var _cut: bool
	return _cut
func _physics_process(delta: float) -> void :
	if not _cut_a19ed3_46:
		_cut_a19ed3_46 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_physics_process")
func _count() -> void :
	if not _cut_a19ed3_47:
		_cut_a19ed3_47 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_count")
static var old_wounded: = UserArgs.args.has("--oldhuntwounded")
static var wounded_lost: = 0
func _out(p: Player) -> void :
	if not _cut_a19ed3_48:
		_cut_a19ed3_48 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_out")
func team_word(team: int) -> String:
	if not _cut_a19ed3_49:
		_cut_a19ed3_49 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:team_word")
	var _cut: String
	return _cut
func _who(p: Player) -> String:
	if not _cut_a19ed3_50:
		_cut_a19ed3_50 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_who")
	var _cut: String
	return _cut
static var forfeit_on: = not UserArgs.args.has("--nohuntforfeit")
var forfeited: = -1
func _people(side: int) -> Array:
	if not _cut_a19ed3_51:
		_cut_a19ed3_51 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_people")
	var _cut: Array
	return _cut
func may_forfeit(side: int) -> bool:
	if not _cut_a19ed3_52:
		_cut_a19ed3_52 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:may_forfeit")
	var _cut: bool
	return _cut
func joiner_may_forfeit(side: int) -> bool:
	if not _cut_a19ed3_53:
		_cut_a19ed3_53 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:joiner_may_forfeit")
	var _cut: bool
	return _cut
func forfeit(side: int) -> void :
	if not _cut_a19ed3_54:
		_cut_a19ed3_54 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:forfeit")
func _force_end() -> void :
	if not _cut_a19ed3_55:
		_cut_a19ed3_55 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_force_end")
func _end(w: int) -> void :
	if not _cut_a19ed3_56:
		_cut_a19ed3_56 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_end")
func _show_end(w: int) -> void :
	if not _cut_a19ed3_57:
		_cut_a19ed3_57 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_show_end")
func _spectate_check() -> void :
	if not _cut_a19ed3_58:
		_cut_a19ed3_58 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_spectate_check")
func _lift_fog() -> void :
	if not _cut_a19ed3_59:
		_cut_a19ed3_59 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:_lift_fog")
func idle_step(budget_us: int) -> bool:
	if not _cut_a19ed3_60:
		_cut_a19ed3_60 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:idle_step")
	var _cut: bool
	return _cut
func tally() -> Array:
	if not _cut_a19ed3_61:
		_cut_a19ed3_61 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:tally")
	var _cut: Array
	return _cut
func roster_rows() -> Array:
	if not _cut_a19ed3_62:
		_cut_a19ed3_62 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:roster_rows")
	var _cut: Array
	return _cut
func enemy_has_person(team: int) -> bool:
	if not _cut_a19ed3_63:
		_cut_a19ed3_63 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:enemy_has_person")
	var _cut: bool
	return _cut
func person_left(team: int, force: int, who: String) -> void :
	if not _cut_a19ed3_64:
		_cut_a19ed3_64 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:person_left")
func begun_from_host(hs: Array, at_clock: float) -> void :
	if not _cut_a19ed3_65:
		_cut_a19ed3_65 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:begun_from_host")
func out_from_host(seat: String, place: int) -> void :
	if not _cut_a19ed3_66:
		_cut_a19ed3_66 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:out_from_host")
func over_from_host(w: int, rows: Array) -> void :
	if not _cut_a19ed3_67:
		_cut_a19ed3_67 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:over_from_host")
func state_from_host(at_clock: float, rows: Array) -> void :
	if not _cut_a19ed3_68:
		_cut_a19ed3_68 = true
		print("[demo-cut] res://scripts/modes/hunt.gd:state_from_host")
