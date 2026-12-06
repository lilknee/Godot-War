class_name RoyaleRules
extends RefCounted


static var _cut_5983ee_1: bool = false
static var _cut_5983ee_2: bool = false
static var _cut_5983ee_3: bool = false
static var _cut_5983ee_4: bool = false
static var _cut_5983ee_5: bool = false
static var _cut_5983ee_6: bool = false
static var _cut_5983ee_7: bool = false
static var _cut_5983ee_8: bool = false
static var _cut_5983ee_9: bool = false
static var _cut_5983ee_10: bool = false
static var _cut_5983ee_11: bool = false
static var _cut_5983ee_12: bool = false
static var _cut_5983ee_13: bool = false
static var on: = false
static func offered() -> bool:
	if not _cut_5983ee_1:
		_cut_5983ee_1 = true
		print("[demo-cut] res://scripts/modes/royale_rules.gd:offered")
	var _cut: bool
	return _cut
const SQUADS: = 10
const START_KIND: = SoldierClass.Kind.RIFLEMAN
const ROOM: = 12
const START_SUPPLY: = 150.0
const PAY_KILL: = 100.0
const PAY_TAKEN: = 150.0
const PAY_CACHE: = 25.0
const PAY_HULL: = 300.0
const LENGTH: = 2400.0
const GROUNDS: = [SandboxGround.Ground.FRONT, SandboxGround.Ground.REAL_EAST, SandboxGround.Ground.REAL_AUTUMN, 
	SandboxGround.Ground.AUTUMN, SandboxGround.Ground.DESERT, SandboxGround.Ground.DESERT_RIVER, 
	SandboxGround.Ground.CAPITAL]
const EDGE_K: = 0.12
const CITY_KEEP: = 90.0
const START_TRIES: = 260
const START_APART: = 4.5
const TOOLS: = [CommandLayer.Tool.TRENCH, CommandLayer.Tool.WIRE, CommandLayer.Tool.MINE, CommandLayer.Tool.IED, 
	CommandLayer.Tool.NETTING, CommandLayer.Tool.TANKPIT, CommandLayer.Tool.CWALL, CommandLayer.Tool.TANKTRAP, 
	CommandLayer.Tool.HMG, CommandLayer.Tool.TOWER, CommandLayer.Tool.BUNKER, CommandLayer.Tool.BUNKER_FORT, 
	CommandLayer.Tool.SANDBAGS, CommandLayer.Tool.DEFENCES, CommandLayer.Tool.MEDIC_TENT, CommandLayer.Tool.MEDEVAC, 
	CommandLayer.Tool.OUTPOST]
static func sync(cfg: MatchConfig) -> void :
	if not _cut_5983ee_2:
		_cut_5983ee_2 = true
		print("[demo-cut] res://scripts/modes/royale_rules.gd:sync")
static func grounds() -> Array:
	if not _cut_5983ee_3:
		_cut_5983ee_3 = true
		print("[demo-cut] res://scripts/modes/royale_rules.gd:grounds")
	var _cut: Array
	return _cut
static func ground_now(cfg: MatchConfig) -> int:
	if not _cut_5983ee_4:
		_cut_5983ee_4 = true
		print("[demo-cut] res://scripts/modes/royale_rules.gd:ground_now")
	var _cut: int
	return _cut
static func ground_pick() -> int:
	if not _cut_5983ee_5:
		_cut_5983ee_5 = true
		print("[demo-cut] res://scripts/modes/royale_rules.gd:ground_pick")
	var _cut: int
	return _cut
static func set_ground_pick(g: int) -> void :
	if not _cut_5983ee_6:
		_cut_5983ee_6 = true
		print("[demo-cut] res://scripts/modes/royale_rules.gd:set_ground_pick")
static func next_ground(g: int) -> int:
	if not _cut_5983ee_7:
		_cut_5983ee_7 = true
		print("[demo-cut] res://scripts/modes/royale_rules.gd:next_ground")
	var _cut: int
	return _cut
static func length() -> float:
	if not _cut_5983ee_8:
		_cut_5983ee_8 = true
		print("[demo-cut] res://scripts/modes/royale_rules.gd:length")
	var _cut: float
	return _cut
static func offers(t: int) -> bool:
	if not _cut_5983ee_9:
		_cut_5983ee_9 = true
		print("[demo-cut] res://scripts/modes/royale_rules.gd:offers")
	var _cut: bool
	return _cut
static func deal_starts(g: Node, rng: RandomNumberGenerator, n: int) -> Array:
	if not _cut_5983ee_10:
		_cut_5983ee_10 = true
		print("[demo-cut] res://scripts/modes/royale_rules.gd:deal_starts")
	var _cut: Array
	return _cut
static func men_round(g: Node, at: Vector3, count: int) -> Array:
	if not _cut_5983ee_11:
		_cut_5983ee_11 = true
		print("[demo-cut] res://scripts/modes/royale_rules.gd:men_round")
	var _cut: Array
	return _cut
static func strongest(sides: Array, game: Node) -> int:
	if not _cut_5983ee_12:
		_cut_5983ee_12 = true
		print("[demo-cut] res://scripts/modes/royale_rules.gd:strongest")
	var _cut: int
	return _cut
static func _beats(a: Array, b: Array) -> bool:
	if not _cut_5983ee_13:
		_cut_5983ee_13 = true
		print("[demo-cut] res://scripts/modes/royale_rules.gd:_beats")
	var _cut: bool
	return _cut
