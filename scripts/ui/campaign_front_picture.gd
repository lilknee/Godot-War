extends RefCounted


static var _cut_96861c_1: bool = false
static var _cut_96861c_2: bool = false
static var _cut_96861c_3: bool = false
static var _cut_96861c_4: bool = false
static var _cut_96861c_5: bool = false
static var _cut_96861c_6: bool = false
static var _cut_96861c_7: bool = false
static var _cut_96861c_8: bool = false
static var PAPER: = Color(0.905, 0.918, 0.928)
static var HEIGHT: = Color(0.835, 0.852, 0.868)
static var GRID: = Color(0.8, 0.82, 0.835)
static var ROAD: = Color(0.6, 0.585, 0.56)
static var RIVER: = Color(0.46, 0.56, 0.66)
static var ROOF: = Color(0.3, 0.29, 0.285)
static var ROOF_LIT: = Color(0.5, 0.44, 0.4)
static var BLUE: = Color(0.22, 0.42, 0.72)
static var RED: = Color(0.74, 0.27, 0.2)
const ZERO_BAND: = 0.18
const TRENCH_GREY: = 150.0
const TRENCH_LINE: = 150.0
static func paint(f: CampaignFront, own: PackedFloat32Array, start: String, w: int) -> ImageTexture:
	if not _cut_96861c_1:
		_cut_96861c_1 = true
		print("[demo-cut] res://scripts/ui/campaign_front_picture.gd:paint")
	var _cut: ImageTexture
	return _cut
static func paint_image(f: CampaignFront, own: PackedFloat32Array, start: String, w: int, 
		region: = Rect2()) -> Image:
	if not _cut_96861c_2:
		_cut_96861c_2 = true
		print("[demo-cut] res://scripts/ui/campaign_front_picture.gd:paint_image")
	var _cut: Image
	return _cut
static func crop(img: Image, aspect: float, w: int) -> ImageTexture:
	if not _cut_96861c_3:
		_cut_96861c_3 = true
		print("[demo-cut] res://scripts/ui/campaign_front_picture.gd:crop")
	var _cut: ImageTexture
	return _cut
static func whole(img: Image) -> ImageTexture:
	if not _cut_96861c_4:
		_cut_96861c_4 = true
		print("[demo-cut] res://scripts/ui/campaign_front_picture.gd:whole")
	var _cut: ImageTexture
	return _cut
static func _side(v: float) -> int:
	if not _cut_96861c_5:
		_cut_96861c_5 = true
		print("[demo-cut] res://scripts/ui/campaign_front_picture.gd:_side")
	var _cut: int
	return _cut
static func _blend(img: Image, r: Rect2i, col: Color) -> void :
	if not _cut_96861c_6:
		_cut_96861c_6 = true
		print("[demo-cut] res://scripts/ui/campaign_front_picture.gd:_blend")
static func _line(img: Image, pts: PackedVector2Array, s: float, col: Color, px: int, 
		o: = Vector2.ZERO) -> void :
	if not _cut_96861c_7:
		_cut_96861c_7 = true
		print("[demo-cut] res://scripts/ui/campaign_front_picture.gd:_line")
static func _hash(k: int) -> float:
	if not _cut_96861c_8:
		_cut_96861c_8 = true
		print("[demo-cut] res://scripts/ui/campaign_front_picture.gd:_hash")
	var _cut: float
	return _cut
