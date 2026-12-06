extends RefCounted


static var _cut_fd1113_1: bool = false
static var _cut_fd1113_2: bool = false
static var _cut_fd1113_3: bool = false
static var _cut_fd1113_4: bool = false
static var _cut_fd1113_5: bool = false
static var _cut_fd1113_6: bool = false
static var _cut_fd1113_7: bool = false
static var _cut_fd1113_8: bool = false
static var _cut_fd1113_9: bool = false
static var off: = UserArgs.args.has("--notownrings")
static var one_ring_on: bool = not UserArgs.args.has("--oldzonemap")
static var PAPER: = Color(0.96, 0.97, 0.96)
static var HAIR: = Color(0.11, 0.13, 0.14, 0.22)
const RING_W: = 1.7
const HALO: = 2.6
const RING_K: = 1.5
const CITY_K: = 1.3
const POINT_PAD: = 30.0
const SEG_PX: = 6.0
const SEGS_MIN: = 14
const SEGS_MAX: = 64
const CLOSE_S: = 1.1
const CLOSE_W: = 1.6
const RIPPLE: = 0.28
const DOT_UNDER: = 7.0
const FLAG_R: = 6.5
var _r: = {}
var _whole: = {}
var _since: = {}
var _war_id: = 0
var _now: = 0.0
var _frame: = -1
func ring_r(map, k: int, pts: Array = []) -> float:
	if not _cut_fd1113_1:
		_cut_fd1113_1 = true
		print("[demo-cut] res://scripts/ui/campaign_map_towns.gd:ring_r")
	var _cut: float
	return _cut
func name_at(map, k: int, pts: Array = [], below: = 15.0, zone: = {}) -> Vector2:
	if not _cut_fd1113_2:
		_cut_fd1113_2 = true
		print("[demo-cut] res://scripts/ui/campaign_map_towns.gd:name_at")
	var _cut: Vector2
	return _cut
func draw(ci: CanvasItem, map, snap: Dictionary, view: Rect2) -> void :
	if not _cut_fd1113_3:
		_cut_fd1113_3 = true
		print("[demo-cut] res://scripts/ui/campaign_map_towns.gd:draw")
static func zoned_towns(snap: Dictionary) -> bool:
	if not _cut_fd1113_4:
		_cut_fd1113_4 = true
		print("[demo-cut] res://scripts/ui/campaign_map_towns.gd:zoned_towns")
	var _cut: bool
	return _cut
static func zone_of(snap: Dictionary, k: int) -> Dictionary:
	if not _cut_fd1113_5:
		_cut_fd1113_5 = true
		print("[demo-cut] res://scripts/ui/campaign_map_towns.gd:zone_of")
	var _cut: Dictionary
	return _cut
static func zone_lines(z: Dictionary, town: String, mine: int, px: int, ink: Color) -> Array:
	if not _cut_fd1113_6:
		_cut_fd1113_6 = true
		print("[demo-cut] res://scripts/ui/campaign_map_towns.gd:zone_lines")
	var _cut: Array
	return _cut
static func _zones(ci: CanvasItem, map, snap: Dictionary, mine: int) -> void :
	if not _cut_fd1113_7:
		_cut_fd1113_7 = true
		print("[demo-cut] res://scripts/ui/campaign_map_towns.gd:_zones")
static func _flags(ci: CanvasItem, map, pts: Array, mine: int) -> void :
	if not _cut_fd1113_8:
		_cut_fd1113_8 = true
		print("[demo-cut] res://scripts/ui/campaign_map_towns.gd:_flags")
static func _arc(ci: CanvasItem, map, c: Vector2, r: float, a0: float, sweep: float, col: Color, w: float, 
		halo: = true) -> void :
	if not _cut_fd1113_9:
		_cut_fd1113_9 = true
		print("[demo-cut] res://scripts/ui/campaign_map_towns.gd:_arc")
