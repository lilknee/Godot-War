class_name CampaignCounters
extends Node


static var _cut_8d92be_1: bool = false
static var _cut_8d92be_2: bool = false
static var _cut_8d92be_3: bool = false
static var _cut_8d92be_4: bool = false
static var _cut_8d92be_5: bool = false
static var _cut_8d92be_6: bool = false
static var _cut_8d92be_7: bool = false
static var _cut_8d92be_8: bool = false
static var _cut_8d92be_9: bool = false
static var _cut_8d92be_10: bool = false
static var _cut_8d92be_11: bool = false
static var _cut_8d92be_12: bool = false
static var _cut_8d92be_13: bool = false
static var _cut_8d92be_14: bool = false
static var _cut_8d92be_15: bool = false
static var _cut_8d92be_16: bool = false
static var _cut_8d92be_17: bool = false
static var _cut_8d92be_18: bool = false
static var _cut_8d92be_19: bool = false
static var _cut_8d92be_20: bool = false
static var _cut_8d92be_21: bool = false
const UNIT_MARKS: = preload("res://scripts/ui/unit_marks.gd")
const UNIT_FIGURES: = preload("res://scripts/ui/unit_figures.gd")
const BAKE: = 3.0
const CELL: = Vector2(50.0, 40.0)
const ORIGIN: = Vector2(24.0, 17.0)
const THICK: = 4.0
const FAN: = Vector2(5.0, -6.0)
const OVER_H: = 0.62
const KEEP: = 1.15
const SLIDE: = 16.0
const SLIDE_DT: = 0.033
const GONE_MS: = 400
const COLS: = 12
const POINT: = 4.0
const FIG_DIR: = "res://Assets/Campaign/pieces/%s/%s.png"
static var PAPER: = Color(0.965, 0.968, 0.955)
const PIECES: = {
	&"rifles": [["rifleman", -7.6, 9.0, 12.0, 15.6, 0.58], ["rifleman", -1.8, 9.2, 12.0, 16.8, 0.8], 
		["rifleman", 4.8, 9.4, 12.0, 18.2, 1.0]], 
	&"mg": [["gunner", 0.0, 8.0, 29.0, 13.0, 1.0]], 
	&"at": [["rpg", 0.0, 9.4, 27.0, 18.4, 1.0]], 
	&"mortar": [["mortar", 0.0, 9.4, 29.0, 18.4, 1.0]], 
	&"recon": [["glasses", 0.0, 9.4, 18.0, 18.4, 1.0]], 
	&"tanks": [["tank", 0.0, 7.6, 30.0, 16.0, 1.0]], 
	&"ifv": [["carrier", -3.6, 6.4, 23.0, 13.0, 0.86], ["rifleman", 9.0, 9.4, 11.0, 14.6, 1.0]], 
	&"engineers": [["digger", 0.0, 9.4, 21.0, 18.4, 1.0]], 
	&"artillery": [["artillery", 0.0, 7.6, 30.0, 17.5, 1.0]], 
	&"grad": [["grad", 0.0, 7.6, 30.0, 16.5, 1.0]], 
	&"ammo": [["ammo", 0.0, 7.6, 29.0, 16.0, 1.0]], 
	&"fuel": [["lorry", 0.0, 7.6, 29.0, 16.0, 1.0]], 
	&"radar": [["radar", 0.0, 8.6, 24.0, 18.4, 1.0]], 
	&"heli": [["gunship", 0.0, 0.0, 31.0, 16.0, 1.0]], 
	&"aa": [["manpads", 0.0, 9.4, 22.0, 18.4, 1.0]], 
	&"apc": [["carrier", 0.0, 7.6, 30.0, 16.0, 1.0]], 
}
const BY_KIND: = [&"rifles", &"mg", &"at", &"mortar", &"recon", &"tanks", &"ifv", &"engineers", 
	&"artillery", &"grad", &"ammo", &"radar", &"heli", &"aa", &"apc"]
const ORDER: = [&"rifles", &"mg", &"at", &"mortar", &"recon", &"tanks", &"ifv", &"engineers", 
	&"artillery", &"grad", &"ammo", &"fuel", &"radar", &"heli", &"aa", &"apc", 
	&"atgm", &"snipers", &"support", &"digger", &"sam", &"tos", &"kozak", &"maxxpro", &"motor"]
const BY_ROLE: = 16
const MARKS: = {
	&"rifles": [&"rifles", -1], &"mg": [&"mg", -1], &"at": [&"at", -1], &"mortar": [&"mortar", -1], 
	&"recon": [&"recon", -1], &"tanks": [&"", Vehicle.Kind.TANK], &"ifv": [&"", Vehicle.Kind.BRADLEY], 
	&"engineers": [&"sappers", -1], &"artillery": [&"", Vehicle.Kind.ARTILLERY], &"grad": [&"", Vehicle.Kind.GRAD], 
	&"ammo": [&"", Vehicle.Kind.AMMO], &"fuel": [&"", Vehicle.Kind.TRUCK], &"radar": [&"", Vehicle.Kind.RADAR], 
	&"heli": [&"", Vehicle.Kind.HIND], &"aa": [&"manpads", -1], &"apc": [&"", Vehicle.Kind.APC], 
	&"atgm": [&"atgm", -1], &"snipers": [&"snipers", -1], &"support": [&"support", -1], 
	&"digger": [&"", Vehicle.Kind.EXCAVATOR], &"sam": [&"", Vehicle.Kind.SAM], &"tos": [&"", Vehicle.Kind.TOS], 
	&"kozak": [&"", Vehicle.Kind.KOZAK], &"maxxpro": [&"", Vehicle.Kind.MAXXPRO], &"motor": [&"", Vehicle.Kind.STRYKER], 
}
const OWN: = {"atgm": &"atgm", "snipers": &"snipers", "support": &"support", "digger": &"digger", "sam": &"sam", 
	"tos": &"tos", "kozak": &"kozak", "maxxpro": &"maxxpro", "motor": &"motor", "fuel_truck": &"fuel"}
const MARK_BOX: = Vector2(27.0, 16.6)
const MARK_BOX_HULL: = Vector2(29.0, 15.6)
const TURN: = 6.0
var atlas: Texture2D = null
var _cells: = {}
var _vp: SubViewport = null
var _holder: Node = null
var _frames: = 0
var old: = false
var drawn: = {}
var drawn_theirs: = {}
var drawn_scale: = 1.0
var drawn_frame: = -100
var _right: = {}
static var old_stack: = UserArgs.args.has("--oldpiecestack")
static var old_force_glyphs: = UserArgs.args.has("--oldforceglyphs")
static var glyph_draws: = 0
static var tint_draws: = 0
const TINT_FRAMES: = 4
const LIGHT_FACE: = 0.55
var _map: Node = null
var _figs: Array = [{}, {}]
var _tinted: = {}
var _rank: = {}
var _next_rank: = 0
var _held: = {}
func setup(map: Node) -> void :
	if not _cut_8d92be_1:
		_cut_8d92be_1 = true
		print("[demo-cut] res://scripts/ui/campaign_counters.gd:setup")
static func _figures(faction: int) -> Dictionary:
	if not _cut_8d92be_2:
		_cut_8d92be_2 = true
		print("[demo-cut] res://scripts/ui/campaign_counters.gd:_figures")
	var _cut: Dictionary
	return _cut
func _process(_delta: float) -> void :
	if not _cut_8d92be_3:
		_cut_8d92be_3 = true
		print("[demo-cut] res://scripts/ui/campaign_counters.gd:_process")
static func _tint_key(colour: Color, own: bool) -> int:
	if not _cut_8d92be_4:
		_cut_8d92be_4 = true
		print("[demo-cut] res://scripts/ui/campaign_counters.gd:_tint_key")
	var _cut: int
	return _cut
static func light_face(c: Color) -> bool:
	if not _cut_8d92be_5:
		_cut_8d92be_5 = true
		print("[demo-cut] res://scripts/ui/campaign_counters.gd:light_face")
	var _cut: bool
	return _cut
func _tint_for(colour: Color, own: bool):
	if not _cut_8d92be_6:
		_cut_8d92be_6 = true
		print("[demo-cut] res://scripts/ui/campaign_counters.gd:_tint_for")
static func _key(piece: int, variant: int, right: bool) -> int:
	if not _cut_8d92be_7:
		_cut_8d92be_7 = true
		print("[demo-cut] res://scripts/ui/campaign_counters.gd:_key")
	var _cut: int
	return _cut
static func piece_of(kind: int, def: = -1) -> int:
	if not _cut_8d92be_8:
		_cut_8d92be_8 = true
		print("[demo-cut] res://scripts/ui/campaign_counters.gd:piece_of")
	var _cut: int
	return _cut
static var _kind_piece: = PackedInt32Array()
static var _def_piece: = {}
static func _spec(piece: StringName, figs: Dictionary) -> Array:
	if not _cut_8d92be_9:
		_cut_8d92be_9 = true
		print("[demo-cut] res://scripts/ui/campaign_counters.gd:_spec")
	var _cut: Array
	return _cut
func draw(ci: CanvasItem, at: Vector2, own: bool, kind: int, size: int, strength: = 1.0, 
		faded: = false, s: = 1.0, right: = true, piece: = -1, tint: = Color.WHITE, 
		frame: = Color(0, 0, 0, 0)) -> void :
	if not _cut_8d92be_10:
		_cut_8d92be_10 = true
		print("[demo-cut] res://scripts/ui/campaign_counters.gd:draw")
static var known_own_piece: bool = not UserArgs.args.has("--oldknownpiece")
static var remembered_fade: bool = not UserArgs.args.has("--oldknownfade")
static func list(map: CampaignMap, snap: Dictionary) -> Array:
	if not _cut_8d92be_11:
		_cut_8d92be_11 = true
		print("[demo-cut] res://scripts/ui/campaign_counters.gd:list")
	var _cut: Array
	return _cut
func facing(map: CampaignMap, e: Dictionary) -> bool:
	if not _cut_8d92be_12:
		_cut_8d92be_12 = true
		print("[demo-cut] res://scripts/ui/campaign_counters.gd:facing")
	var _cut: bool
	return _cut
func draw_pieces(map: CampaignMap, ci: Control, snap: Dictionary, view: Rect2) -> void :
	if not _cut_8d92be_13:
		_cut_8d92be_13 = true
		print("[demo-cut] res://scripts/ui/campaign_counters.gd:draw_pieces")
func order(list: Array, size: float) -> void :
	if not _cut_8d92be_14:
		_cut_8d92be_14 = true
		print("[demo-cut] res://scripts/ui/campaign_counters.gd:order")
func stand(list: Array, s: float, now: = Time.get_ticks_msec(), 
		frame: = Engine.get_process_frames()) -> PackedVector2Array:
	if not _cut_8d92be_15:
		_cut_8d92be_15 = true
		print("[demo-cut] res://scripts/ui/campaign_counters.gd:stand")
	var _cut: PackedVector2Array
	return _cut
static func place(pts: PackedVector2Array, s: float, over_h: = OVER_H, 
		was: = PackedInt32Array()) -> PackedVector2Array:
	if not _cut_8d92be_16:
		_cut_8d92be_16 = true
		print("[demo-cut] res://scripts/ui/campaign_counters.gd:place")
	var _cut: PackedVector2Array
	return _cut
static func _over(grid: Dictionary, p: Vector2, w: float, h: float, cell: Vector2) -> bool:
	if not _cut_8d92be_17:
		_cut_8d92be_17 = true
		print("[demo-cut] res://scripts/ui/campaign_counters.gd:_over")
	var _cut: bool
	return _cut
func hit(sp: Vector2, where: Dictionary) -> int:
	if not _cut_8d92be_18:
		_cut_8d92be_18 = true
		print("[demo-cut] res://scripts/ui/campaign_counters.gd:hit")
	var _cut: int
	return _cut
class _Held extends RefCounted:
	var off: = 0.0
	var want: = 0
	var frame: = -1
	var t: = 0
class _Painter extends Node2D:
	var keys: Array = []
	var figs: Array = [{}, {}]
	var colour: = Color(0, 0, 0, 0)
	func _draw() -> void :
		pass
static func outline(at: Vector2, own: bool) -> PackedVector2Array:
	if not _cut_8d92be_19:
		_cut_8d92be_19 = true
		print("[demo-cut] res://scripts/ui/campaign_counters.gd:outline")
	var _cut: PackedVector2Array
	return _cut
static func chip(ci: Node2D, piece: StringName, variant: int, right: bool, figs: Dictionary, 
		origin: Vector2, colour: = Color(0, 0, 0, 0)) -> void :
	if not _cut_8d92be_20:
		_cut_8d92be_20 = true
		print("[demo-cut] res://scripts/ui/campaign_counters.gd:chip")
static func _figure(ci: Node2D, tex: Texture2D, f: Array, knock: Color, ink: Color) -> void :
	if not _cut_8d92be_21:
		_cut_8d92be_21 = true
		print("[demo-cut] res://scripts/ui/campaign_counters.gd:_figure")
