class_name BenchBattles
extends Node


static var _cut_44fbcb_1: bool = false
static var _cut_44fbcb_2: bool = false
static var _cut_44fbcb_3: bool = false
static var _cut_44fbcb_4: bool = false
static var _cut_44fbcb_5: bool = false
static var _cut_44fbcb_6: bool = false
static var _cut_44fbcb_7: bool = false
static var _cut_44fbcb_8: bool = false
static var _cut_44fbcb_9: bool = false
static var _cut_44fbcb_10: bool = false
static var _cut_44fbcb_11: bool = false
static var _cut_44fbcb_12: bool = false
static var _cut_44fbcb_13: bool = false
static var _cut_44fbcb_14: bool = false
static var _cut_44fbcb_15: bool = false
static var _cut_44fbcb_16: bool = false
static var _cut_44fbcb_17: bool = false
static var _cut_44fbcb_18: bool = false
static var _cut_44fbcb_19: bool = false
static var _cut_44fbcb_20: bool = false
static var _cut_44fbcb_21: bool = false
static var enabled: = not UserArgs.args.has("--nobattles")
const GAP: = 30.0
const SEED: = 4242
const SETTLE_S: = 5.0
const WINDOW_S: = 20.0
const SECTION: = 9
const COL_W: = 10.0
const ROW_D: = 9.0
const HULL_BACK: = 22.0
const HULL_ROW: = 13.0
const HULL_ACROSS: = 12.0
const AIR_BACK: = 48.0
const STRIKE_AT: = [8.0, 9.5]
enum Ground{OPEN, TOWN, TRENCH}
const OPEN_AT: = Vector3(210.0, 0.0, 135.0)
const IFV: = -2
const ALL: = [
	["inf10", "10 V 10", "Ten riflemen a side in the open. The lightest fight.", Ground.OPEN, 60.0, 
		[["men", 10]], [["men", 10]]], 
	["inf30", "30 V 30", "Thirty riflemen a side in the open.", Ground.OPEN, 80.0, 
		[["men", 30]], [["men", 30]]], 
	["inf50", "50 V 50", "Fifty riflemen a side in the open.", Ground.OPEN, 95.0, 
		[["men", 50]], [["men", 50]]], 
	["gate", "70 V 70 THE GATE", "Seventy men, ten tanks, four technicals and three gunships a side. The battle the game's own speed gate is timed on.", 
		Ground.OPEN, 120.0, 
		[["men", 70], ["hull", Vehicle.Kind.TANK, 10], ["hull", Vehicle.Kind.TECHNICAL, 4], ["air", 3]], 
		[["men", 70], ["hull", Vehicle.Kind.TANK, 10], ["hull", Vehicle.Kind.TECHNICAL, 4], ["air", 3]]], 
	["inf100", "100 V 100", "A hundred riflemen a side in the open.", Ground.OPEN, 110.0, 
		[["men", 100]], [["men", 100]]], 
	["inf150", "150 V 150", "A hundred and fifty riflemen a side. The heaviest infantry fight.", Ground.OPEN, 130.0, 
		[["men", 150]], [["men", 150]]], 
	["squads", "RIFLE SQUADS", "Four full rifle squads a side, with their rockets, medics and marksmen.", 
		Ground.OPEN, 80.0, 
		[["card", CommandLayer.Tool.SQ_RIFLES, 4]], [["card", CommandLayer.Tool.SQ_RIFLES, 4]]], 
	["town", "TOWN FIGHT", "Thirty a side down the village's main street, among the houses.", Ground.TOWN, 75.0, 
		[["men", 30]], [["men", 30]]], 
	["houses", "HOUSE TO HOUSE", "Thirty men in the village against thirty with four tanks. Houses come down.", 
		Ground.TOWN, 85.0, 
		[["men", 30]], [["men", 30], ["hull", Vehicle.Kind.TANK, 4]]], 
	["trench", "TRENCH ASSAULT", "Thirty men in a fire trench against fifty with three tanks.", Ground.TRENCH, 85.0, 
		[["men", 30]], [["men", 50], ["hull", Vehicle.Kind.TANK, 3]]], 
	["mg", "MACHINE GUNS", "Four MG teams and ten riflemen a side.", Ground.OPEN, 80.0, 
		[["card", CommandLayer.Tool.SQ_MG, 4], ["men", 10]], [["card", CommandLayer.Tool.SQ_MG, 4], ["men", 10]]], 
	["snipers", "SNIPERS", "Four sniper pairs, two recon teams and eighteen riflemen a side.", Ground.OPEN, 85.0, 
		[["card", CommandLayer.Tool.SQ_SNIPERS, 4], ["card", CommandLayer.Tool.SQ_RECON, 2], ["men", 18]], 
		[["card", CommandLayer.Tool.SQ_SNIPERS, 4], ["card", CommandLayer.Tool.SQ_RECON, 2], ["men", 18]]], 
	["tanks", "TANKS 10 V 10", "Ten tanks a side in the open.", Ground.OPEN, 120.0, 
		[["hull", Vehicle.Kind.TANK, 10]], [["hull", Vehicle.Kind.TANK, 10]]], 
	["at", "ANTI-TANK", "Four AT teams and two ATGM teams with ten riflemen against eight tanks and ten riflemen.", 
		Ground.OPEN, 110.0, 
		[["card", CommandLayer.Tool.SQ_AT, 4], ["card", CommandLayer.Tool.SQ_ATGM, 2], ["men", 10]], 
		[["hull", Vehicle.Kind.TANK, 8], ["men", 10]]], 
	["mech", "MECHANISED", "Six IFVs and thirty riflemen a side.", Ground.OPEN, 110.0, 
		[["hull", IFV, 6], ["men", 30]], [["hull", IFV, 6], ["men", 30]]], 
	["combined", "COMBINED ARMS", "Fifty men, six tanks, three IFVs and two technicals a side.", Ground.OPEN, 120.0, 
		[["men", 50], ["hull", Vehicle.Kind.TANK, 6], ["hull", IFV, 3], ["hull", Vehicle.Kind.TECHNICAL, 2]], 
		[["men", 50], ["hull", Vehicle.Kind.TANK, 6], ["hull", IFV, 3], ["hull", Vehicle.Kind.TECHNICAL, 2]]], 
	["bombard", "BOMBARDMENT", "Two mortar sections and thirty riflemen a side, and an air strike on each line.", 
		Ground.OPEN, 120.0, 
		[["back", CommandLayer.Tool.SQ_MORTARS, 2, 70.0], ["men", 30], ["strike"]], 
		[["back", CommandLayer.Tool.SQ_MORTARS, 2, 70.0], ["men", 30], ["strike"]]], 
	["air", "GUNSHIPS", "Three gunships, two MANPADS teams and twenty riflemen a side.", Ground.OPEN, 130.0, 
		[["air", 3], ["card", CommandLayer.Tool.SQ_MANPADS, 2], ["men", 20]], 
		[["air", 3], ["card", CommandLayer.Tool.SQ_MANPADS, 2], ["men", 20]]], 
	["drones", "DRONES", "Three recon teams with their drone operators and twenty riflemen a side.", Ground.OPEN, 95.0, 
		[["card", CommandLayer.Tool.SQ_RECON, 3], ["men", 20]], [["card", CommandLayer.Tool.SQ_RECON, 3], ["men", 20]]], 
	["all", "EVERYTHING", "Eighty men, eight tanks, four IFVs, two gunships, two mortar sections, drone teams and an air strike a side.", 
		Ground.OPEN, 140.0, 
		[["men", 80], ["card", CommandLayer.Tool.SQ_RECON, 2], ["back", CommandLayer.Tool.SQ_MORTARS, 2, 70.0], 
			["hull", Vehicle.Kind.TANK, 8], ["hull", IFV, 4], ["air", 2], ["strike"]], 
		[["men", 80], ["card", CommandLayer.Tool.SQ_RECON, 2], ["back", CommandLayer.Tool.SQ_MORTARS, 2, 70.0], 
			["hull", Vehicle.Kind.TANK, 8], ["hull", IFV, 4], ["air", 2], ["strike"]]], 
]
static var current: = ""
static var phase: = ""
static var age: = 0.0
static var results: = {}
static var holding: = false
static var staged: = {}
static var _pads_kept: = -1
static var settle_s: = SETTLE_S
static var window_s: = WINDOW_S
static var _live: BenchBattles = null
var game: Game = null
var _arena: Node = null
var _strikes: Array = []
var _busy: = false
var _rng: = RandomNumberGenerator.new()
static func _static_init() -> void :
	for a in UserArgs.args:
		if String(a).begins_with("--battlesettle="):
			settle_s = maxf(float(String(a).get_slice("=", 1)), 0.0)
		elif String(a).begins_with("--battlewindow="):
			window_s = maxf(float(String(a).get_slice("=", 1)), 0.5)
static func row(id: String) -> Array:
	if not _cut_44fbcb_1:
		_cut_44fbcb_1 = true
		print("[demo-cut] res://scripts/modes/bench_battles.gd:row")
	var _cut: Array
	return _cut
static func why_not(g: Game) -> String:
	if not _cut_44fbcb_2:
		_cut_44fbcb_2 = true
		print("[demo-cut] res://scripts/modes/bench_battles.gd:why_not")
	var _cut: String
	return _cut
static func run(g: Game, id: String) -> bool:
	if not _cut_44fbcb_3:
		_cut_44fbcb_3 = true
		print("[demo-cut] res://scripts/modes/bench_battles.gd:run")
	var _cut: bool
	return _cut
func _ready() -> void :
	if not _cut_44fbcb_4:
		_cut_44fbcb_4 = true
		print("[demo-cut] res://scripts/modes/bench_battles.gd:_ready")
func _exit_tree() -> void :
	if not _cut_44fbcb_5:
		_cut_44fbcb_5 = true
		print("[demo-cut] res://scripts/modes/bench_battles.gd:_exit_tree")
func _process(delta: float) -> void :
	if not _cut_44fbcb_6:
		_cut_44fbcb_6 = true
		print("[demo-cut] res://scripts/modes/bench_battles.gd:_process")
static func clear_field(g: Game) -> void :
	if not _cut_44fbcb_7:
		_cut_44fbcb_7 = true
		print("[demo-cut] res://scripts/modes/bench_battles.gd:clear_field")
func _hold_economy() -> void :
	if not _cut_44fbcb_8:
		_cut_44fbcb_8 = true
		print("[demo-cut] res://scripts/modes/bench_battles.gd:_hold_economy")
func _stage(b: Array) -> void :
	if not _cut_44fbcb_9:
		_cut_44fbcb_9 = true
		print("[demo-cut] res://scripts/modes/bench_battles.gd:_stage")
func _where(ground: int) -> Dictionary:
	if not _cut_44fbcb_10:
		_cut_44fbcb_10 = true
		print("[demo-cut] res://scripts/modes/bench_battles.gd:_where")
	var _cut: Dictionary
	return _cut
func _blue_trench():
	if not _cut_44fbcb_11:
		_cut_44fbcb_11 = true
		print("[demo-cut] res://scripts/modes/bench_battles.gd:_blue_trench")
func _stage_side(team: int, forces: Array, w: Dictionary, hulls: Dictionary) -> void :
	if not _cut_44fbcb_12:
		_cut_44fbcb_12 = true
		print("[demo-cut] res://scripts/modes/bench_battles.gd:_stage_side")
func _card_kinds(team: int, tool: int) -> Array:
	if not _cut_44fbcb_13:
		_cut_44fbcb_13 = true
		print("[demo-cut] res://scripts/modes/bench_battles.gd:_card_kinds")
	var _cut: Array
	return _cut
func _line_spots(n: int, line: Vector3, f: Vector3, across: Vector3, lay: String, pts: PackedVector2Array) -> Array:
	if not _cut_44fbcb_14:
		_cut_44fbcb_14 = true
		print("[demo-cut] res://scripts/modes/bench_battles.gd:_line_spots")
	var _cut: Array
	return _cut
static func _along(pts: PackedVector2Array, t: float) -> Vector2:
	if not _cut_44fbcb_15:
		_cut_44fbcb_15 = true
		print("[demo-cut] res://scripts/modes/bench_battles.gd:_along")
	var _cut: Vector2
	return _cut
func _put_squad(team: int, kinds: Array, at: Vector3, f: Vector3, across: Vector3, enemy: Vector3, 
		pts: = PackedVector2Array(), span: = Vector2(-1.0, -1.0)) -> void :
	if not _cut_44fbcb_16:
		_cut_44fbcb_16 = true
		print("[demo-cut] res://scripts/modes/bench_battles.gd:_put_squad")
func _hull(team: int, kind: int, at: Vector3, f: Vector3) -> Vehicle:
	if not _cut_44fbcb_17:
		_cut_44fbcb_17 = true
		print("[demo-cut] res://scripts/modes/bench_battles.gd:_hull")
	var _cut: Vehicle
	return _cut
func _ifv_for(team: int) -> int:
	if not _cut_44fbcb_18:
		_cut_44fbcb_18 = true
		print("[demo-cut] res://scripts/modes/bench_battles.gd:_ifv_for")
	var _cut: int
	return _cut
func _orders(hulls: Dictionary, w: Dictionary) -> void :
	if not _cut_44fbcb_19:
		_cut_44fbcb_19 = true
		print("[demo-cut] res://scripts/modes/bench_battles.gd:_orders")
func _close_window() -> void :
	if not _cut_44fbcb_20:
		_cut_44fbcb_20 = true
		print("[demo-cut] res://scripts/modes/bench_battles.gd:_close_window")
func _finish() -> void :
	if not _cut_44fbcb_21:
		_cut_44fbcb_21 = true
		print("[demo-cut] res://scripts/modes/bench_battles.gd:_finish")
