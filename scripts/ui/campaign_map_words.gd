extends RefCounted


static var _cut_41ee3f_1: bool = false
static var _cut_41ee3f_2: bool = false
static var _cut_41ee3f_3: bool = false
static var _cut_41ee3f_4: bool = false
static var _cut_41ee3f_5: bool = false
static var _cut_41ee3f_6: bool = false
static var _cut_41ee3f_7: bool = false
static var _cut_41ee3f_8: bool = false
static var _cut_41ee3f_9: bool = false
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
enum Prio{STANCE, FOB, NAME, TOWN, OBJECTIVE, CUT, OP}
const GAP: = 3.0
var _words: Array = []
var _blocks: Array = []
var _grid: = {}
const GRID: = 64.0
var _widths: = {}
static var old: = UserArgs.args.has("--oldmapwords")
var hidden: = 0
var shown: = 0
func clear() -> void :
	if not _cut_41ee3f_1:
		_cut_41ee3f_1 = true
		print("[demo-cut] res://scripts/ui/campaign_map_words.gd:clear")
func block(r: Rect2) -> void :
	if not _cut_41ee3f_2:
		_cut_41ee3f_2 = true
		print("[demo-cut] res://scripts/ui/campaign_map_words.gd:block")
func _file(r: Rect2) -> void :
	if not _cut_41ee3f_3:
		_cut_41ee3f_3 = true
		print("[demo-cut] res://scripts/ui/campaign_map_words.gd:_file")
func _width(f: Font, s: String, px: int) -> float:
	if not _cut_41ee3f_4:
		_cut_41ee3f_4 = true
		print("[demo-cut] res://scripts/ui/campaign_map_words.gd:_width")
	var _cut: float
	return _cut
func add(at: Vector2, lines: Array, prio: int, centre: = true, nudge: = 40.0, font: Font = null, 
		halo: = 0.72, below: = false) -> void :
	if not _cut_41ee3f_5:
		_cut_41ee3f_5 = true
		print("[demo-cut] res://scripts/ui/campaign_map_words.gd:add")
func add_ink(at: Vector2, s: String, px: int, col: Color, prio: int, right: = false, nudge: = 24.0) -> void :
	if not _cut_41ee3f_6:
		_cut_41ee3f_6 = true
		print("[demo-cut] res://scripts/ui/campaign_map_words.gd:add_ink")
func draw(ci: CanvasItem) -> void :
	if not _cut_41ee3f_7:
		_cut_41ee3f_7 = true
		print("[demo-cut] res://scripts/ui/campaign_map_words.gd:draw")
func _free(r: Rect2, _taken: Array) -> bool:
	if not _cut_41ee3f_8:
		_cut_41ee3f_8 = true
		print("[demo-cut] res://scripts/ui/campaign_map_words.gd:_free")
	var _cut: bool
	return _cut
func _print(ci: CanvasItem, wd: Dictionary, off: Vector2) -> void :
	if not _cut_41ee3f_9:
		_cut_41ee3f_9 = true
		print("[demo-cut] res://scripts/ui/campaign_map_words.gd:_print")
