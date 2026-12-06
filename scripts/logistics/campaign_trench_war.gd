class_name CampaignTrenchWar
extends CampaignSystem


static var _cut_cf3542_1: bool = false
static var _cut_cf3542_2: bool = false
static var _cut_cf3542_3: bool = false
static var _cut_cf3542_4: bool = false
static var _cut_cf3542_5: bool = false
static var _cut_cf3542_6: bool = false
static var _cut_cf3542_7: bool = false
static var _cut_cf3542_8: bool = false
static var _cut_cf3542_9: bool = false
static var _cut_cf3542_10: bool = false
static var _cut_cf3542_11: bool = false
static var _cut_cf3542_12: bool = false
static var _cut_cf3542_13: bool = false
static var _cut_cf3542_14: bool = false
static var _cut_cf3542_15: bool = false
static var _cut_cf3542_16: bool = false
static var _cut_cf3542_17: bool = false
static var _cut_cf3542_18: bool = false
static var _cut_cf3542_19: bool = false
static var _cut_cf3542_20: bool = false
static var _cut_cf3542_21: bool = false
static var _cut_cf3542_22: bool = false
static var _cut_cf3542_23: bool = false
static var _cut_cf3542_24: bool = false
static var _cut_cf3542_25: bool = false
static var _cut_cf3542_26: bool = false
static var _cut_cf3542_27: bool = false
static var _cut_cf3542_28: bool = false
static var _cut_cf3542_29: bool = false
static var _cut_cf3542_30: bool = false
static var _cut_cf3542_31: bool = false
static var _cut_cf3542_32: bool = false
static var _cut_cf3542_33: bool = false
static var _cut_cf3542_34: bool = false
static var _cut_cf3542_35: bool = false
static var _cut_cf3542_36: bool = false
static var _cut_cf3542_37: bool = false
static var _cut_cf3542_38: bool = false
static var _cut_cf3542_39: bool = false
static var _cut_cf3542_40: bool = false
static var _cut_cf3542_41: bool = false
static var _cut_cf3542_42: bool = false
static var _cut_cf3542_43: bool = false
static var _cut_cf3542_44: bool = false
static var _cut_cf3542_45: bool = false
static var _cut_cf3542_46: bool = false
static var _cut_cf3542_47: bool = false
const TICK: = 4.0
const GRID: = 250.0
const NEIGH_R: = 140.0
const HOLDS: = [CampaignUnit.Kind.RIFLES, CampaignUnit.Kind.MG, CampaignUnit.Kind.AT, CampaignUnit.Kind.RECON, 
	CampaignUnit.Kind.ENGINEERS, CampaignUnit.Kind.MORTAR, CampaignUnit.Kind.IFV]
var on: = false
var stretches: Array = []
var _by_key: = {}
var _grid: = {}
var _sig: = ""
var _pos_of: = {}
var _acc: = 0.0
var _pin_dirty: = true
var _in: = {}
var _ground: = {}
var _restored: = {}
var adapt: CampaignTrenchAdapt = null
var _pub: Array = []
var _pub_n: = 0
var _pub_dirty: = true
var taken: = [0, 0]
var retaken: = [0, 0]
var _placed: = {}
var _open_fwd: = 0
var _open_fwd_laid: = 0
var raised: = [0, 0]
var belt_laid: = false
var belt_mines: Array = [PackedVector2Array(), PackedVector2Array()]
var belt_traps: Array = [[], []]
var belt_n: = [0, 0]
var _belt_mask: Array = [PackedByteArray(), PackedByteArray()]
var _bw: = 0
var _bh: = 0
const BELT_CELL: = 25.0
var _belt_each: Array = [PackedVector2Array(), PackedVector2Array()]
var _belt_late: = -1
var fwd_back: = 150.0
var main_back: = 700.0
var open_forward: = 3
var open_main: = 2
var stretch_max: = 200.0
var in_r: = 32.0
var leave_r: = 52.0
var take_s: = 45.0
var take_men: = 4
var band: = 40.0
var pin_depth: = 320.0
var pin_front: = 120.0
var open_move: = 0.8
var open_hold: = 1.3
var trees_k: = 2.0
var scrape: = 0.5
var line_direct: Array = [7.0, 8.5, 10.0, 11.5]
var line_indirect: Array = [3.5, 4.5, 8.0, 9.0]
var settle: = 0.3
var settle_s: = 3600.0
var taken_k: = 0.55
var turn_s: = 1200.0
var close_stage: = 0.5
var op_line: = 0.2
var garrison_r: = 420.0
var garrison_min_len: = 40.0
var belt_min_gap: = 100.0
var belt_near: = 40.0
var belt_share: = 0.42
var belt_far: = 170.0
var belt_every: = 36.0
var belt_mine_n: Array = [2, 4]
var trap_at: Array = [0.32, 55.0, 125.0]
var trap_min_gap: = 70.0
var trap_half: = 0.45
var trap_rows: = 2
var trap_band2: = 200.0
var trap_band_gap: = 24.0
func _init() -> void :
	if not _cut_cf3542_1:
		_cut_cf3542_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:_init")
func setup(w: CampaignWar) -> void :
	if not _cut_cf3542_2:
		_cut_cf3542_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:setup")
func _read_book() -> void :
	if not _cut_cf3542_3:
		_cut_cf3542_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:_read_book")
func _open() -> void :
	if not _cut_cf3542_4:
		_cut_cf3542_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:_open")
func laid(p: Dictionary) -> void :
	if not _cut_cf3542_5:
		_cut_cf3542_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:laid")
func _garrison(p: Dictionary) -> void :
	if not _cut_cf3542_6:
		_cut_cf3542_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:_garrison")
func _lay_belt() -> void :
	if not _cut_cf3542_7:
		_cut_cf3542_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:_lay_belt")
func _put_mine(side: int, q: Vector2) -> void :
	if not _cut_cf3542_8:
		_cut_cf3542_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:_put_mine")
func _put_traps(side: int, pts: PackedVector2Array) -> void :
	if not _cut_cf3542_9:
		_cut_cf3542_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:_put_traps")
func _traps_piece(side: int, s: int, pts: PackedVector2Array) -> void :
	if not _cut_cf3542_10:
		_cut_cf3542_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:_traps_piece")
func _traps_entry(side: int, local: PackedVector2Array) -> Array:
	if not _cut_cf3542_11:
		_cut_cf3542_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:_traps_entry")
	var _cut: Array
	return _cut
func _belt_on(s: int) -> Dictionary:
	if not _cut_cf3542_12:
		_cut_cf3542_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:_belt_on")
	var _cut: Dictionary
	return _cut
func _mark(side: int, c: Vector2, r: float) -> void :
	if not _cut_cf3542_13:
		_cut_cf3542_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:_mark")
func in_belt(side: int, at: Vector2) -> bool:
	if not _cut_cf3542_14:
		_cut_cf3542_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:in_belt")
	var _cut: bool
	return _cut
const REACH: = 3
static func front_most(e: Dictionary, lo: int, hi: int, least: bool) -> Dictionary:
	if not _cut_cf3542_15:
		_cut_cf3542_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:front_most")
	var _cut: Dictionary
	return _cut
static func bridge(e: Dictionary, lo: int, hi: int, most: int) -> void :
	if not _cut_cf3542_16:
		_cut_cf3542_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:bridge")
func step(dt: float) -> void :
	if not _cut_cf3542_17:
		_cut_cf3542_17 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:step")
func _rebuild() -> void :
	if not _cut_cf3542_18:
		_cut_cf3542_18 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:_rebuild")
static func _box(pts: PackedVector2Array) -> Rect2:
	if not _cut_cf3542_19:
		_cut_cf3542_19 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:_box")
	var _cut: Rect2
	return _cut
func _neighbours() -> void :
	if not _cut_cf3542_20:
		_cut_cf3542_20 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:_neighbours")
func _holders() -> void :
	if not _cut_cf3542_21:
		_cut_cf3542_21 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:_holders")
func _flip(st: Dictionary, to: int) -> void :
	if not _cut_cf3542_22:
		_cut_cf3542_22 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:_flip")
static func _dist(p: Vector2, pts: PackedVector2Array) -> float:
	if not _cut_cf3542_23:
		_cut_cf3542_23 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:_dist")
	var _cut: float
	return _cut
func in_line(u: CampaignUnit) -> bool:
	if not _cut_cf3542_24:
		_cut_cf3542_24 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:in_line")
	var _cut: bool
	return _cut
func last_holder(u: CampaignUnit) -> bool:
	if not _cut_cf3542_25:
		_cut_cf3542_25 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:last_holder")
	var _cut: bool
	return _cut
func enemy_in_line(side: int, p: Vector2) -> bool:
	if not _cut_cf3542_26:
		_cut_cf3542_26 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:enemy_in_line")
	var _cut: bool
	return _cut
func count_in(st: Dictionary, side: int) -> int:
	if not _cut_cf3542_27:
		_cut_cf3542_27 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:count_in")
	var _cut: int
	return _cut
func held_near(side: int, p: Vector2, r: float) -> Dictionary:
	if not _cut_cf3542_28:
		_cut_cf3542_28 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:held_near")
	var _cut: Dictionary
	return _cut
func stretch(key: String) -> Dictionary:
	if not _cut_cf3542_29:
		_cut_cf3542_29 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:stretch")
	var _cut: Dictionary
	return _cut
func stage_of(st: Dictionary) -> int:
	if not _cut_cf3542_30:
		_cut_cf3542_30 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:stage_of")
	var _cut: int
	return _cut
func _make_pin() -> void :
	if not _cut_cf3542_31:
		_cut_cf3542_31 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:_make_pin")
const CONTAINED: = 60.0
func _contained(st: Dictionary) -> bool:
	if not _cut_cf3542_32:
		_cut_cf3542_32 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:_contained")
	var _cut: bool
	return _cut
func fortify() -> void :
	if not _cut_cf3542_33:
		_cut_cf3542_33 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:fortify")
func _note_ground(u: CampaignUnit) -> void :
	if not _cut_cf3542_34:
		_cut_cf3542_34 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:_note_ground")
func protection(b: CampaignUnit, indirect: bool) -> float:
	if not _cut_cf3542_35:
		_cut_cf3542_35 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:protection")
	var _cut: float
	return _cut
func close_k(o: CampaignUnit) -> float:
	if not _cut_cf3542_36:
		_cut_cf3542_36 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:close_k")
	var _cut: float
	return _cut
func area_may_attack(side: int, p: Vector2) -> bool:
	if not _cut_cf3542_37:
		_cut_cf3542_37 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:area_may_attack")
	var _cut: bool
	return _cut
const LINE_REACH: = 220.0
func behind_line(enemy: int, p: Vector2) -> bool:
	if not _cut_cf3542_38:
		_cut_cf3542_38 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:behind_line")
	var _cut: bool
	return _cut
func break_in(side: int, goal: Vector2) -> Vector2:
	if not _cut_cf3542_39:
		_cut_cf3542_39 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:break_in")
	var _cut: Vector2
	return _cut
func op_theirs(side: int, areas: Array, theirs: float) -> float:
	if not _cut_cf3542_40:
		_cut_cf3542_40 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:op_theirs")
	var _cut: float
	return _cut
const OP_UNSEEN: = 9.0
func weakest(side: int, a: int) -> Dictionary:
	if not _cut_cf3542_41:
		_cut_cf3542_41 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:weakest")
	var _cut: Dictionary
	return _cut
func op_def_k(fort: float) -> float:
	if not _cut_cf3542_42:
		_cut_cf3542_42 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:op_def_k")
	var _cut: float
	return _cut
func live(c, _delta: float) -> void :
	if not _cut_cf3542_43:
		_cut_cf3542_43 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:live")
func publish(snap: Dictionary) -> void :
	if not _cut_cf3542_44:
		_cut_cf3542_44 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:publish")
func save() -> Dictionary:
	if not _cut_cf3542_45:
		_cut_cf3542_45 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_cf3542_46:
		_cut_cf3542_46 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_cf3542_47:
		_cut_cf3542_47 = true
		print("[demo-cut] res://scripts/logistics/campaign_trench_war.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
