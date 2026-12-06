class_name CampaignTable
extends Node2D


static var _cut_ecebcb_1: bool = false
static var _cut_ecebcb_2: bool = false
static var _cut_ecebcb_3: bool = false
const NEAR: = preload("res://Assets/Campaign/map/table_near.png")
const FAR: = preload("res://Assets/Campaign/map/table_far.png")
const TABLE: = preload("res://shaders/campaign_table.gdshader")
const MARGIN: = 360.0
const THICK: = 110.0
static var EDGE_LIT: = Color(0.2, 0.155, 0.12)
static var EDGE_DARK: = Color(0.085, 0.065, 0.055)
const PRINT_SIZES: = [9, 12, 16, 22, 30, 42, 58, 80]
var map
var board_mat: ShaderMaterial
var table_mat: ShaderMaterial
var _table: Node2D
var _slab: _Slab
var _board: Node2D
var _print: _Print
var _down: = Vector2.ZERO
var margin: = MARGIN
func setup(m) -> void :
	if not _cut_ecebcb_1:
		_cut_ecebcb_1 = true
		print("[demo-cut] res://scripts/ui/campaign_table.gd:setup")
func view(tf: Transform2D, down_px: Vector2, ppm: float, _night: float, style: int) -> void :
	if not _cut_ecebcb_2:
		_cut_ecebcb_2 = true
		print("[demo-cut] res://scripts/ui/campaign_table.gd:view")
static func warm() -> void :
	if not _cut_ecebcb_3:
		_cut_ecebcb_3 = true
		print("[demo-cut] res://scripts/ui/campaign_table.gd:warm")
class _Rects extends Node2D:
	var lo: = Vector2.ZERO
	var hi: = Vector2.ZERO
	var out: = Vector2.ZERO
	func _draw() -> void :
		pass
class _BoardQuad extends Node2D:
	var lo: = Vector2.ZERO
	var hi: = Vector2.ZERO
	func _draw() -> void :
		pass
class _Slab extends Node2D:
	var lo: = Vector2.ZERO
	var hi: = Vector2.ZERO
	var down: = Vector2.ZERO
	func _draw() -> void :
		pass
class _Print extends Node2D:
	var front: CampaignFront
	var size: = 16
	var margin: = CampaignTable.MARGIN
	static var _face: Font = null
	static func face() -> Font:
		var _cut: Font
		return _cut
	func _draw() -> void :
		pass
	func _word(f: Font, word: String, at: Vector2, s: float, ink: Color) -> void :
		pass
