extends Control


static var _cut_d1358a_1: bool = false
static var _cut_d1358a_2: bool = false
static var _cut_d1358a_3: bool = false
static var _cut_d1358a_4: bool = false
static var _cut_d1358a_5: bool = false
static var _cut_d1358a_6: bool = false
static var _cut_d1358a_7: bool = false
static var _cut_d1358a_8: bool = false
static var _cut_d1358a_9: bool = false
static var _cut_d1358a_10: bool = false
static var _cut_d1358a_11: bool = false
static var _cut_d1358a_12: bool = false
static var _cut_d1358a_13: bool = false
static var _cut_d1358a_14: bool = false
static var _cut_d1358a_15: bool = false
static var _cut_d1358a_16: bool = false
static var _cut_d1358a_17: bool = false
static var _cut_d1358a_18: bool = false
static var _cut_d1358a_19: bool = false
static var _cut_d1358a_20: bool = false
static var _cut_d1358a_21: bool = false
static var _cut_d1358a_22: bool = false
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
const INSIGNIA: = preload("res://scripts/ui/officer_insignia.gd")
const AMMO_CHIPS: = preload("res://scripts/ui/ammo_chips.gd")
const FRONT_PICTURE: = preload("res://scripts/ui/campaign_front_picture.gd")
const RANK_LONG: = ["MAJOR", "LIEUTENANT COLONEL", "COLONEL", "BRIGADIER"]
const STANCE_GLYPH: = [&"balanced", &"attack", &"hold", &"crate"]
const STANCE_WORD: = ["BALANCED", "ATTACK", "HOLD", "SPECIALIST"]
const LEAN_WORD: = ["AS IT COMES", "INFANTRY", "ARMOUR", "ANTI-TANK"]
const GIVEN: = [["Arthur", "Edward", "Henry", "Thomas", "Walter", "George", "Richard", "James", "Robert", 
	"Charles", "Francis", "Hugh"], ["Pavel", "Mikhail", "Oleg", "Viktor", "Andrei", "Yuri", "Sergei", "Ivan", 
	"Dmitri", "Lev", "Nikolai", "Fyodor"]]
var map = null
var campaign = null
var open: = false
var selected: = -1
var picking: = -1
var vm: = {}
var _tab: _Tab
var _roll: _Roll
var _card: _Card
var _paint_task: = -1
var _paint_key: = ""
var _paint_img: Image = null
var _paint_mutex: = Mutex.new()
var _paint_t: = 0.0
const REPAINT: = 30.0
func setup(m) -> void :
	if not _cut_d1358a_1:
		_cut_d1358a_1 = true
		print("[demo-cut] res://scripts/ui/campaign_staff.gd:setup")
func _process(delta: float) -> void :
	if not _cut_d1358a_2:
		_cut_d1358a_2 = true
		print("[demo-cut] res://scripts/ui/campaign_staff.gd:_process")
func _paint(g: Dictionary) -> void :
	if not _cut_d1358a_3:
		_cut_d1358a_3 = true
		print("[demo-cut] res://scripts/ui/campaign_staff.gd:_paint")
func _paint_job(f: CampaignFront, own: PackedFloat32Array, start: String, w: int, r: Rect2) -> void :
	if not _cut_d1358a_4:
		_cut_d1358a_4 = true
		print("[demo-cut] res://scripts/ui/campaign_staff.gd:_paint_job")
func _exit_tree() -> void :
	if not _cut_d1358a_5:
		_cut_d1358a_5 = true
		print("[demo-cut] res://scripts/ui/campaign_staff.gd:_exit_tree")
func refresh() -> void :
	if not _cut_d1358a_6:
		_cut_d1358a_6 = true
		print("[demo-cut] res://scripts/ui/campaign_staff.gd:refresh")
func _layout() -> void :
	if not _cut_d1358a_7:
		_cut_d1358a_7 = true
		print("[demo-cut] res://scripts/ui/campaign_staff.gd:_layout")
func toggle() -> void :
	if not _cut_d1358a_8:
		_cut_d1358a_8 = true
		print("[demo-cut] res://scripts/ui/campaign_staff.gd:toggle")
func pick(i: int) -> void :
	if not _cut_d1358a_9:
		_cut_d1358a_9 = true
		print("[demo-cut] res://scripts/ui/campaign_staff.gd:pick")
func general(a: int) -> Dictionary:
	if not _cut_d1358a_10:
		_cut_d1358a_10 = true
		print("[demo-cut] res://scripts/ui/campaign_staff.gd:general")
	var _cut: Dictionary
	return _cut
func order(kind: String, args: Dictionary) -> void :
	if not _cut_d1358a_11:
		_cut_d1358a_11 = true
		print("[demo-cut] res://scripts/ui/campaign_staff.gd:order")
func set_supreme(on: bool) -> void :
	if not _cut_d1358a_12:
		_cut_d1358a_12 = true
		print("[demo-cut] res://scripts/ui/campaign_staff.gd:set_supreme")
func set_full_control(on: bool) -> void :
	if not _cut_d1358a_13:
		_cut_d1358a_13 = true
		print("[demo-cut] res://scripts/ui/campaign_staff.gd:set_full_control")
func set_fire_at_will(on: bool) -> void :
	if not _cut_d1358a_14:
		_cut_d1358a_14 = true
		print("[demo-cut] res://scripts/ui/campaign_staff.gd:set_fire_at_will")
func _will_of(snap: Dictionary) -> int:
	if not _cut_d1358a_15:
		_cut_d1358a_15 = true
		print("[demo-cut] res://scripts/ui/campaign_staff.gd:_will_of")
	var _cut: int
	return _cut
func watch(a: int) -> void :
	if not _cut_d1358a_16:
		_cut_d1358a_16 = true
		print("[demo-cut] res://scripts/ui/campaign_staff.gd:watch")
func given_name(a: int) -> String:
	if not _cut_d1358a_17:
		_cut_d1358a_17 = true
		print("[demo-cut] res://scripts/ui/campaign_staff.gd:given_name")
	var _cut: String
	return _cut
func _card_vm() -> Dictionary:
	if not _cut_d1358a_18:
		_cut_d1358a_18 = true
		print("[demo-cut] res://scripts/ui/campaign_staff.gd:_card_vm")
	var _cut: Dictionary
	return _cut
func _deeds(list: Array, start: float) -> Array:
	if not _cut_d1358a_19:
		_cut_d1358a_19 = true
		print("[demo-cut] res://scripts/ui/campaign_staff.gd:_deeds")
	var _cut: Array
	return _cut
static func _clock(t: float, start: float) -> String:
	if not _cut_d1358a_20:
		_cut_d1358a_20 = true
		print("[demo-cut] res://scripts/ui/campaign_staff.gd:_clock")
	var _cut: String
	return _cut
static func stance_glyph(c: CanvasItem, st: int, m: Vector2, u: float, col: Color) -> void :
	if not _cut_d1358a_21:
		_cut_d1358a_21 = true
		print("[demo-cut] res://scripts/ui/campaign_staff.gd:stance_glyph")
static func star(c: CanvasItem, m: Vector2, r: float, col: Color) -> void :
	if not _cut_d1358a_22:
		_cut_d1358a_22 = true
		print("[demo-cut] res://scripts/ui/campaign_staff.gd:star")
class _Part:
	extends Control
	var staff = null
	var age: = 99.0
	var hover: = -1
	func _init() -> void :
		pass
	func arrive() -> void :
		pass
	func lift() -> float:
		var _cut: float
		return _cut
	func step(delta: float) -> void :
		pass
	func _notification(what: int) -> void :
		pass
	func set_hover(i: int) -> void :
		pass
class _Tab:
	extends _Part
	var count: = 0
	var lit_sup: = false
	func measure() -> void :
		pass
	func _gui_input(e: InputEvent) -> void :
		pass
	func _draw() -> void :
		pass
class _Roll:
	extends _Part
	var vm: = {}
	var rank_w: = 0.0
	const TOP: = 138.0
	const ROW: = 24.0
	const FOOT: = 10.0
	const SUP_Y: = 40.0
	const FULL_Y: = 66.0
	const WILL_Y: = 92.0
	const WILL_H: = 26.0
	func show_vm(v: Dictionary) -> void :
		pass
	func _top() -> float:
		var _cut: float
		return _cut
	func _rows_top() -> float:
		var _cut: float
		return _cut
	func _switch_rect() -> Rect2:
		var _cut: Rect2
		return _cut
	func _full_rect() -> Rect2:
		var _cut: Rect2
		return _cut
	func _will_rect() -> Rect2:
		var _cut: Rect2
		return _cut
	func _close_rect() -> Rect2:
		var _cut: Rect2
		return _cut
	func _row_at(p: Vector2) -> int:
		var _cut: int
		return _cut
	func _gui_input(e: InputEvent) -> void :
		pass
	func _draw() -> void :
		pass
	func _row_bg(r: Rect2, on: bool) -> void :
		pass
class _Card:
	extends _Part
	var vm: = {}
	var level: = -1.0
	var _id: = -99
	var _chips: Array = []
	var _watch: = Rect2()
	var _photo: Dossier._Photo
	var _face: _Face
	const PAD: = 16.0
	const CHIP_H: = 22.0
	func _init() -> void :
		super ()
		pass
	func set_photo(t: Texture2D) -> void :
		pass
	func _lay() -> void :
		pass
	func queue_redraw_all() -> void :
		pass
	func show_vm(v: Dictionary) -> void :
		pass
	func _stats_base() -> float:
		var _cut: float
		return _cut
	func _deeds_top() -> float:
		var _cut: float
		return _cut
	func _chips_top() -> float:
		var _cut: float
		return _cut
	func _status_base() -> float:
		var _cut: float
		return _cut
	func _height() -> float:
		var _cut: float
		return _cut
	func step(delta: float) -> void :
		pass
	func _chip_rects() -> Array:
		var _cut: Array
		return _cut
	func _gui_input(e: InputEvent) -> void :
		pass
	func _chip(i: int, back: bool) -> void :
		pass
	func _draw() -> void :
		pass
	func _notification(what: int) -> void :
		pass
	func draw_face(c: CanvasItem) -> void :
		pass
	func _draw_chips(c: CanvasItem) -> void :
		pass
class _Face:
	extends Control
	var card = null
	func _draw() -> void :
		pass
