class_name CampaignMapTrench
extends RefCounted


static var _cut_871831_1: bool = false
static var _cut_871831_2: bool = false
static var _cut_871831_3: bool = false
static var _cut_871831_4: bool = false
static var _cut_871831_5: bool = false
static var _cut_871831_6: bool = false
const STEP: = 30.0
const BRIDGE: = 5
static var GREY: = Color(0.3, 0.31, 0.32, 0.2)
const MIN_DEPTH: = 10.0
const MAX_DEPTH: = 700.0
const MINE_R: = 3.0
const MINE_HALO: = 4.4
static var _n: = -1
static var _polys: Array = []
static func under(map, ci: Control, snap: Dictionary, ppm: float, vbox: Rect2, mine: int) -> void :
	if not _cut_871831_1:
		_cut_871831_1 = true
		print("[demo-cut] res://scripts/ui/campaign_map_trench.gd:under")
static func _grey(sts: Array) -> Array:
	if not _cut_871831_2:
		_cut_871831_2 = true
		print("[demo-cut] res://scripts/ui/campaign_map_trench.gd:_grey")
	var _cut: Array
	return _cut
static func over(ci: Control, snap: Dictionary, mpx: float, mine: int) -> void :
	if not _cut_871831_3:
		_cut_871831_3 = true
		print("[demo-cut] res://scripts/ui/campaign_map_trench.gd:over")
static func _ticks(ci: Control, pts: PackedVector2Array, col: Color, mpx: float, toward: float) -> void :
	if not _cut_871831_4:
		_cut_871831_4 = true
		print("[demo-cut] res://scripts/ui/campaign_map_trench.gd:_ticks")
const TOOTH: = 9.0
static func _teeth(ci: Control, pts: PackedVector2Array, col: Color, mpx: float) -> void :
	if not _cut_871831_5:
		_cut_871831_5 = true
		print("[demo-cut] res://scripts/ui/campaign_map_trench.gd:_teeth")
static func _dashes(ci: Control, pts: PackedVector2Array, col: Color, mpx: float) -> void :
	if not _cut_871831_6:
		_cut_871831_6 = true
		print("[demo-cut] res://scripts/ui/campaign_map_trench.gd:_dashes")
