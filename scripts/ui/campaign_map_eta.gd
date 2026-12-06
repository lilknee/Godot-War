extends RefCounted


static var _cut_9e4df1_1: bool = false
static var _cut_9e4df1_2: bool = false
static var _cut_9e4df1_3: bool = false
static var _cut_9e4df1_4: bool = false
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
const ETA: = preload("res://scripts/logistics/campaign_eta.gd")
const NEAR: = 450.0
const FAR: = 600.0
const SHARE: = 30.0
const RING_FULL: = 600.0
const R: = 6.5
static var enabled: = not UserArgs.args.has("--nomapeta")
static var drawn: = 0
static var said: Array = []
static func draw(map, ci: Control, snap: Dictionary, view: Rect2, wclock: float) -> void :
	if not _cut_9e4df1_1:
		_cut_9e4df1_1 = true
		print("[demo-cut] res://scripts/ui/campaign_map_eta.gd:draw")
static func _mark(map, ci: Control, m: Dictionary, a: float) -> void :
	if not _cut_9e4df1_2:
		_cut_9e4df1_2 = true
		print("[demo-cut] res://scripts/ui/campaign_map_eta.gd:_mark")
static func _out(a: Vector2, b: Vector2, r: Rect2) -> float:
	if not _cut_9e4df1_3:
		_cut_9e4df1_3 = true
		print("[demo-cut] res://scripts/ui/campaign_map_eta.gd:_out")
	var _cut: float
	return _cut
static func _ink(ci: Control, at: Vector2, s: String, f: Font, px: int, col: Color) -> float:
	if not _cut_9e4df1_4:
		_cut_9e4df1_4 = true
		print("[demo-cut] res://scripts/ui/campaign_map_eta.gd:_ink")
	var _cut: float
	return _cut
