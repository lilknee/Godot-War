class_name CampaignRally
extends CampaignSystem


static var _cut_9f4f98_1: bool = false
static var _cut_9f4f98_2: bool = false
static var _cut_9f4f98_3: bool = false
static var _cut_9f4f98_4: bool = false
static var _cut_9f4f98_5: bool = false
static var _cut_9f4f98_6: bool = false
static var _cut_9f4f98_7: bool = false
static var _cut_9f4f98_8: bool = false
static var _cut_9f4f98_9: bool = false
static var _cut_9f4f98_10: bool = false
static var _cut_9f4f98_11: bool = false
static var _cut_9f4f98_12: bool = false
var rally: = [[-1, -1, -1], [-1, -1, -1]]
const MOST: = 3
const BASE: = -2
var rally_at: = [[Vector2.INF, Vector2.INF, Vector2.INF], [Vector2.INF, Vector2.INF, Vector2.INF]]
const SNAP_R: = 40.0
var sent: = 0
var refused: = 0
var sent_by: = [[0, 0, 0], [0, 0, 0]]
var refused_by: = [[0, 0, 0], [0, 0, 0]]
func _init() -> void :
	if not _cut_9f4f98_1:
		_cut_9f4f98_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_rally.gd:_init")
func order(side: int, kind: String, args: Dictionary) -> Variant:
	if not _cut_9f4f98_2:
		_cut_9f4f98_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_rally.gd:order")
	var _cut: Variant
	return _cut
func fob_of(side: int, force: int) -> Dictionary:
	if not _cut_9f4f98_3:
		_cut_9f4f98_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_rally.gd:fob_of")
	var _cut: Dictionary
	return _cut
func point_of(side: int, force: int) -> Vector2:
	if not _cut_9f4f98_4:
		_cut_9f4f98_4 = true
		print("[demo-cut] res://scripts/logistics/campaign_rally.gd:point_of")
	var _cut: Vector2
	return _cut
func _fob_near(side: int, p: Vector2, r: float) -> Dictionary:
	if not _cut_9f4f98_5:
		_cut_9f4f98_5 = true
		print("[demo-cut] res://scripts/logistics/campaign_rally.gd:_fob_near")
	var _cut: Dictionary
	return _cut
func send_new(u: CampaignUnit) -> void :
	if not _cut_9f4f98_6:
		_cut_9f4f98_6 = true
		print("[demo-cut] res://scripts/logistics/campaign_rally.gd:send_new")
func step(_dt: float) -> void :
	if not _cut_9f4f98_7:
		_cut_9f4f98_7 = true
		print("[demo-cut] res://scripts/logistics/campaign_rally.gd:step")
static func live_bases(c) -> void :
	if not _cut_9f4f98_8:
		_cut_9f4f98_8 = true
		print("[demo-cut] res://scripts/logistics/campaign_rally.gd:live_bases")
func publish(snap: Dictionary) -> void :
	if not _cut_9f4f98_9:
		_cut_9f4f98_9 = true
		print("[demo-cut] res://scripts/logistics/campaign_rally.gd:publish")
func save() -> Dictionary:
	if not _cut_9f4f98_10:
		_cut_9f4f98_10 = true
		print("[demo-cut] res://scripts/logistics/campaign_rally.gd:save")
	var _cut: Dictionary
	return _cut
func restore(d: Dictionary) -> void :
	if not _cut_9f4f98_11:
		_cut_9f4f98_11 = true
		print("[demo-cut] res://scripts/logistics/campaign_rally.gd:restore")
func ai_rows() -> PackedStringArray:
	if not _cut_9f4f98_12:
		_cut_9f4f98_12 = true
		print("[demo-cut] res://scripts/logistics/campaign_rally.gd:ai_rows")
	var _cut: PackedStringArray
	return _cut
