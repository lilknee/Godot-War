class_name RoyaleHud
extends CanvasLayer


static var _cut_354963_1: bool = false
static var _cut_354963_2: bool = false
static var _cut_354963_3: bool = false
static var _cut_354963_4: bool = false
static var _cut_354963_5: bool = false
static var _cut_354963_6: bool = false
static var _cut_354963_7: bool = false
static var _cut_354963_8: bool = false
static var _cut_354963_9: bool = false
static var _cut_354963_10: bool = false
static var _cut_354963_11: bool = false
static var _cut_354963_12: bool = false
static var _cut_354963_13: bool = false
static var _cut_354963_14: bool = false
static var _cut_354963_15: bool = false
static var _cut_354963_16: bool = false
static var _cut_354963_17: bool = false
static var _cut_354963_18: bool = false
static var _cut_354963_19: bool = false
static var _cut_354963_20: bool = false
static var _cut_354963_21: bool = false
static var _cut_354963_22: bool = false
static var _cut_354963_23: bool = false
static var _cut_354963_24: bool = false
static var _cut_354963_25: bool = false
static var _cut_354963_26: bool = false
static var _cut_354963_27: bool = false
static var _cut_354963_28: bool = false
static var _cut_354963_29: bool = false
static var _cut_354963_30: bool = false
static var _cut_354963_31: bool = false
static var _cut_354963_32: bool = false
static var _cut_354963_33: bool = false
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
const PLATE: = Vector2(196.0, 62.0)
const SHOP_ICON: = Vector2(62.0, 62.0)
const TOP: = 14.0
const RIGHT: = 14.0
const ICON: = Vector2(40.0, 40.0)
const CARD: = Vector2(118.0, 92.0)
const CARD_GAP: = 8.0
static var LINE_COL: = Color(1.0, 0.56, 0.26)
const FEED_S: = 6.0
const FEED_MOST: = 5
const LOOT_R: = 130.0
const LOOT_MOST: = 10
const LOOT_ZOOM: = 110.0
const LOOT_HIT: = 15.0
var royale: Royale = null
var game: Node = null
var shop_open: = false
var aim: = ""
var out_card: = false
var over_card: = false
var watching: = -1
var _top: Control = null
var _icon: Control = null
var _world: Control = null
var _shop: Control = null
var _jump: Control = null
var _out: Control = null
var _end: Control = null
var _pact: RoyalePactPanel = null
var feed: Array = []
var marks: Array = []
var circles: Array = []
var bubbles: Array = []
var _loot: Array = []
var _loot_t: = 0.0
var _jobs: Array = []
var _cam_t: = 0.0
var _hover_ground: = Vector3.INF
func setup(r: Royale) -> void :
	if not _cut_354963_1:
		_cut_354963_1 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:setup")
func on_begin() -> void :
	if not _cut_354963_2:
		_cut_354963_2 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:on_begin")
func _place() -> void :
	if not _cut_354963_3:
		_cut_354963_3 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:_place")
func _tuck():
	if not _cut_354963_4:
		_cut_354963_4 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:_tuck")
func _radar():
	if not _cut_354963_5:
		_cut_354963_5 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:_radar")
func feed_line(words: String) -> void :
	if not _cut_354963_6:
		_cut_354963_6 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:feed_line")
func bubble(m: Soldier, words: String) -> void :
	if not _cut_354963_7:
		_cut_354963_7 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:bubble")
func add_marks(list: Array, t: = 60.0) -> void :
	if not _cut_354963_8:
		_cut_354963_8 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:add_marks")
func add_circle(at: Vector3, r: float, t: float, what: int) -> void :
	if not _cut_354963_9:
		_cut_354963_9 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:add_circle")
func on_out(s: Royale.Party) -> void :
	if not _cut_354963_10:
		_cut_354963_10 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:on_out")
func _reveal() -> void :
	if not _cut_354963_11:
		_cut_354963_11 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:_reveal")
func _watch_killers(s: Royale.Party) -> void :
	if not _cut_354963_12:
		_cut_354963_12 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:_watch_killers")
func _next_alive(from: int, d: int) -> int:
	if not _cut_354963_13:
		_cut_354963_13 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:_next_alive")
	var _cut: int
	return _cut
func watch(t: int) -> void :
	if not _cut_354963_14:
		_cut_354963_14 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:watch")
func on_over(w: int) -> void :
	if not _cut_354963_15:
		_cut_354963_15 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:on_over")
func _process(delta: float) -> void :
	if not _cut_354963_16:
		_cut_354963_16 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:_process")
func _input(e: InputEvent) -> void :
	if not _cut_354963_17:
		_cut_354963_17 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:_input")
func _is_ours(c: Control) -> bool:
	if not _cut_354963_18:
		_cut_354963_18 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:_is_ours")
	var _cut: bool
	return _cut
func ground_under_mouse() -> Vector3:
	if not _cut_354963_19:
		_cut_354963_19 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:ground_under_mouse")
	var _cut: Vector3
	return _cut
func press_jump() -> void :
	if not _cut_354963_20:
		_cut_354963_20 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:press_jump")
func say_spot(g: Vector3) -> void :
	if not _cut_354963_21:
		_cut_354963_21 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:say_spot")
func toggle_shop() -> void :
	if not _cut_354963_22:
		_cut_354963_22 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:toggle_shop")
func press_card(id: String) -> void :
	if not _cut_354963_23:
		_cut_354963_23 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:press_card")
func _buy(id: String, at: Vector3) -> void :
	if not _cut_354963_24:
		_cut_354963_24 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:_buy")
func _squad_at() -> Vector3:
	if not _cut_354963_25:
		_cut_354963_25 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:_squad_at")
	var _cut: Vector3
	return _cut
func _find_loot() -> void :
	if not _cut_354963_26:
		_cut_354963_26 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:_find_loot")
func _loot_at(at: Vector2):
	if not _cut_354963_27:
		_cut_354963_27 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:_loot_at")
func press_cache(n: Node) -> void :
	if not _cut_354963_28:
		_cut_354963_28 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:press_cache")
func press_wounded(m: Soldier) -> void :
	if not _cut_354963_29:
		_cut_354963_29 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:press_wounded")
func press_crate(c) -> void :
	if not _cut_354963_30:
		_cut_354963_30 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:press_crate")
func press_loot(b: Soldier) -> void :
	if not _cut_354963_31:
		_cut_354963_31 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:press_loot")
func loot_for(team: int, b: Soldier, held: Array) -> void :
	if not _cut_354963_32:
		_cut_354963_32 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:loot_for")
func _tick_jobs(delta: float) -> void :
	if not _cut_354963_33:
		_cut_354963_33 = true
		print("[demo-cut] res://scripts/ui/royale_hud.gd:_tick_jobs")
class _World:
	extends Control
	const TAG_NEAR: = 32.0
	const TAG_UP: = 2.3
	var hud: RoyaleHud
	func _draw() -> void :
		pass
	func _line_of(cam: Camera3D, vp: Vector2, r: Royale) -> void :
		pass
	func _circle(cam: Camera3D, vp: Vector2, c: Vector2, rr: float, col: Color, w: float, dotted: bool) -> void :
		pass
	func _radar_marks(r: Royale) -> void :
		pass
	func _radar_circle(rd: RtsRadar, at: Vector2, box: Rect2, c: Vector2, rr: float, col: Color) -> void :
		pass
	func _flight(cam: Camera3D, _vp: Vector2, r: Royale) -> void :
		pass
	func _spot(cam: Camera3D, at: Vector3, col: Color, r: = 6.0) -> void :
		pass
	func _shadow(cam: Camera3D, at: Vector3, dir: Vector3, a: float) -> void :
		pass
	func _marks(cam: Camera3D, vp: Vector2) -> void :
		pass
	func _squad_tags(cam: Camera3D, vp: Vector2, r: Royale) -> void :
		pass
	func _loot(cam: Camera3D, _r: Royale) -> void :
		pass
	func _bubbles(cam: Camera3D, _r: Royale) -> void :
		pass
	func _feed(vp: Vector2) -> void :
		pass
	func _cursor(cam: Camera3D, r: Royale) -> void :
		pass
class _ShopIcon:
	extends Control
	var hud: RoyaleHud
	var hover: = false
	func _ready() -> void :
		pass
	func _gui_input(e: InputEvent) -> void :
		pass
	func _notification(what: int) -> void :
		pass
	func _draw() -> void :
		pass
class _Top:
	extends Control
	var hud: RoyaleHud
	func _ready() -> void :
		pass
	func _draw() -> void :
		pass
class _Jump:
	extends Control
	var hud: RoyaleHud
	var hover: = false
	func _ready() -> void :
		pass
	func _gui_input(e: InputEvent) -> void :
		pass
	func _notification(what: int) -> void :
		pass
	func _draw() -> void :
		pass
class _Shop:
	extends Control
	var hud: RoyaleHud
	var cards: Array = []
	func _ready() -> void :
		pass
	func open() -> void :
		pass
	func refresh() -> void :
		pass
	func _draw() -> void :
		pass
class _ShopCard:
	extends Control
	var hud: RoyaleHud
	var e: Dictionary = {}
	var tex: Texture2D = null
	var hover: = false
	var why: = ""
	var _pic: Control = null
	func _ready() -> void :
		pass
	func refresh() -> void :
		pass
	func _gui_input(ev: InputEvent) -> void :
		pass
	func _notification(what: int) -> void :
		pass
	func _draw() -> void :
		pass
class _Out:
	extends Control
	var hud: RoyaleHud
	func _ready() -> void :
		pass
	func _gui_input(e: InputEvent) -> void :
		pass
	func _draw() -> void :
		pass
class _End:
	extends Control
	var hud: RoyaleHud
	func _ready() -> void :
		pass
	func _draw() -> void :
		pass
