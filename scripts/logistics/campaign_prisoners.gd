class_name CampaignPrisoners
extends CampaignSystem


static var _cut_03f42d_1: bool = false
static var _cut_03f42d_2: bool = false
static var _cut_03f42d_3: bool = false
static var _cut_03f42d_4: bool = false
static var _cut_03f42d_5: bool = false
static var _cut_03f42d_6: bool = false
static var _cut_03f42d_7: bool = false
static var _cut_03f42d_8: bool = false
static var _cut_03f42d_9: bool = false
static var _cut_03f42d_10: bool = false
static var _cut_03f42d_11: bool = false
static var _cut_03f42d_12: bool = false
static var _cut_03f42d_13: bool = false
static var _cut_03f42d_14: bool = false
static var _cut_03f42d_15: bool = false
static var _cut_03f42d_16: bool = false
static var _cut_03f42d_17: bool = false
static var _cut_03f42d_18: bool = false
static var _cut_03f42d_19: bool = false
static var _cut_03f42d_20: bool = false
static var _cut_03f42d_21: bool = false
static var _cut_03f42d_22: bool = false
static var _cut_03f42d_23: bool = false
static var _cut_03f42d_24: bool = false
static var _cut_03f42d_25: bool = false
const EVERY: = 21600.0
const MOST: = 40
const WINDOW: = 7200.0
const WINDOW_OFFICER: = 3600.0
const BOUNTY_SUPPLY: = 25.0
const FOG_OFF_K: = 1.5
const STEP: = 4.0
const WALK: = 1.2
const RIDE: = 5.0
const AT_R: = 12.0
const FREE_R: = 110.0
const FREE_GRACE: = 180.0
const COLUMN_JOIN: = 70.0
const ROAD_SAY: = 40.0
const MAIN_NEARER: = 400.0
const SEE_R: = 450.0
const KNOWN_FOR: = 1800.0
static var old_swap: = UserArgs.args.has("--oldprisoners") and UserArgs.args.has("--nopens")
var _t: = EVERY * 0.5
var exchanged: = 0
var _acc: = 0.0
var booked: = [0, 0]
var freed: = [0, 0]
var walked: = [0, 0]
var bounty: = [0.0, 0.0]
var penned: = [0, 0]
var sent_back: = [0, 0]
var road_freed: = [0, 0]
var _trains: = [-1, -1]
var _booked_now: = [0, 0]
var _paid_now: = [0.0, 0.0]
var _road_said: = {}
var live_due: Array = []
var live_bodies: = {}
var next_pid: = 0
func _init() -> void :
	if not _cut_03f42d_1:
		_cut_03f42d_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:_init")
func step(dt: float) -> void :
	if not _cut_03f42d_2:
		_cut_03f42d_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:step")
func _simple_step(dt: float) -> void :
	if not _cut_03f42d_3:
		_cut_03f42d_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:_simple_step")
func bounty_for(w: int) -> float:
	if not _cut_03f42d_4:
		_cut_03f42d_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:bounty_for")
	var _cut: float
	return _cut
func _spot(side: int, e: Dictionary) -> void :
	if not _cut_03f42d_5:
		_cut_03f42d_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:_spot")
func known(side: int, e: Dictionary) -> bool:
	if not _cut_03f42d_6:
		_cut_03f42d_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:known")
	var _cut: bool
	return _cut
func _trains_in() -> Array:
	if not _cut_03f42d_7:
		_cut_03f42d_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:_trains_in")
	var _cut: Array
	return _cut
func _walk(side: int, e: Dictionary, span: float, road_free: Dictionary) -> bool:
	if not _cut_03f42d_8:
		_cut_03f42d_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:_walk")
	var _cut: bool
	return _cut
func _freed_on_road(side: int, e: Dictionary, road_free: Dictionary) -> bool:
	if not _cut_03f42d_9:
		_cut_03f42d_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:_freed_on_road")
	var _cut: bool
	return _cut
func _raid_for(side: int, at: Vector2) -> bool:
	if not _cut_03f42d_10:
		_cut_03f42d_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:_raid_for")
	var _cut: bool
	return _cut
func _column_size(side: int, e: Dictionary) -> int:
	if not _cut_03f42d_11:
		_cut_03f42d_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:_column_size")
	var _cut: int
	return _cut
func _say_road_freed(road_free: Dictionary) -> void :
	if not _cut_03f42d_12:
		_cut_03f42d_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:_say_road_freed")
func _say_train(side: int) -> void :
	if not _cut_03f42d_13:
		_cut_03f42d_13 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:_say_train")
func _pen_fob(side: int, p: Vector2) -> Dictionary:
	if not _cut_03f42d_14:
		_cut_03f42d_14 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:_pen_fob")
	var _cut: Dictionary
	return _cut
func _book(side: int, e: Dictionary, by_train: = false) -> float:
	if not _cut_03f42d_15:
		_cut_03f42d_15 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:_book")
	var _cut: float
	return _cut
func _old_swap(dt: float) -> void :
	if not _cut_03f42d_16:
		_cut_03f42d_16 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:_old_swap")
func wake(c, s: int) -> void :
	if not _cut_03f42d_17:
		_cut_03f42d_17 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:wake")
func live(c, _delta: float) -> void :
	if not _cut_03f42d_18:
		_cut_03f42d_18 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:live")
func fold(c, s: int) -> void :
	if not _cut_03f42d_19:
		_cut_03f42d_19 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:fold")
static func where_of(w: CampaignWar, e: Dictionary) -> String:
	if not _cut_03f42d_20:
		_cut_03f42d_20 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:where_of")
	var _cut: String
	return _cut
func publish(snap: Dictionary) -> void :
	if not _cut_03f42d_21:
		_cut_03f42d_21 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:publish")
func _roll_row(side: int, e: Dictionary, where: String) -> Dictionary:
	if not _cut_03f42d_22:
		_cut_03f42d_22 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:_roll_row")
	var _cut: Dictionary
	return _cut
func save() -> Dictionary:
	if not _cut_03f42d_23:
		_cut_03f42d_23 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_03f42d_24:
		_cut_03f42d_24 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_03f42d_25:
		_cut_03f42d_25 = true
		print("[demo-cut] res://scripts/logistics/campaign_prisoners.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
