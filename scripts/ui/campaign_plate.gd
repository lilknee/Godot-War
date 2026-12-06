extends Control


static var _cut_d48672_1: bool = false
static var _cut_d48672_2: bool = false
static var _cut_d48672_3: bool = false
static var _cut_d48672_4: bool = false
static var _cut_d48672_5: bool = false
static var _cut_d48672_6: bool = false
static var _cut_d48672_7: bool = false
static var _cut_d48672_8: bool = false
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
const MAP_GROUND: = preload("res://scripts/ui/campaign_map_ground.gd")
const DWELL_UNIT: = 0.35
const DWELL_GROUND: = 0.7
const PICK_EVERY: = 0.1
const OFFSET: = Vector2(18.0, 20.0)
const PAD: = 14.0
var map = null
var building: = ""
var vm: = {}
var _at: = Vector2.ZERO
var _key: = ""
var _still: = 0.0
var _pick_t: = 0.0
var _age: = 99.0
var _last_mouse: = Vector2.INF
func setup(m) -> void :
	if not _cut_d48672_1:
		_cut_d48672_1 = true
		print("[demo-cut] res://scripts/ui/campaign_plate.gd:setup")
func _process(delta: float) -> void :
	if not _cut_d48672_2:
		_cut_d48672_2 = true
		print("[demo-cut] res://scripts/ui/campaign_plate.gd:_process")
func _pick() -> Dictionary:
	if not _cut_d48672_3:
		_cut_d48672_3 = true
		print("[demo-cut] res://scripts/ui/campaign_plate.gd:_pick")
	var _cut: Dictionary
	return _cut
func _pick_sector(s: int) -> Dictionary:
	if not _cut_d48672_4:
		_cut_d48672_4 = true
		print("[demo-cut] res://scripts/ui/campaign_plate.gd:_pick_sector")
	var _cut: Dictionary
	return _cut
func _draw() -> void :
	if not _cut_d48672_5:
		_cut_d48672_5 = true
		print("[demo-cut] res://scripts/ui/campaign_plate.gd:_draw")
func _cells(r: Rect2, b: float, word: String, v: float) -> void :
	if not _cut_d48672_6:
		_cut_d48672_6 = true
		print("[demo-cut] res://scripts/ui/campaign_plate.gd:_cells")
func _draw_building() -> void :
	if not _cut_d48672_7:
		_cut_d48672_7 = true
		print("[demo-cut] res://scripts/ui/campaign_plate.gd:_draw_building")
func show_building(sector_name: String) -> void :
	if not _cut_d48672_8:
		_cut_d48672_8 = true
		print("[demo-cut] res://scripts/ui/campaign_plate.gd:show_building")
