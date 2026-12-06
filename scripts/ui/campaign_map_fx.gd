class_name CampaignMapFx
extends RefCounted


static var _cut_f26efe_1: bool = false
static var _cut_f26efe_2: bool = false
static var _cut_f26efe_3: bool = false
static var _cut_f26efe_4: bool = false
const FRESH: = 900.0
const FRESH_ALPHA: = 0.32
const TRACERS: = 3
const TRACER_LEN: = 0.16
const RING_R: = 22.0
const RING_S: = 0.9
var _fresh_mesh: ArrayMesh = null
var _fresh_key: = -1
static func tracers(ci: CanvasItem, a: Vector2, b: Vector2, c: Color, k: float, heavy: bool, seed_v: int) -> void :
	if not _cut_f26efe_1:
		_cut_f26efe_1 = true
		print("[demo-cut] res://scripts/ui/campaign_map_fx.gd:tracers")
static func burst(ci: CanvasItem, s: Vector2, age: float, heavy: bool, flash: Color) -> void :
	if not _cut_f26efe_2:
		_cut_f26efe_2 = true
		print("[demo-cut] res://scripts/ui/campaign_map_fx.gd:burst")
static func live_edge(ci: CanvasItem, quad: PackedVector2Array, c: Color) -> void :
	if not _cut_f26efe_3:
		_cut_f26efe_3 = true
		print("[demo-cut] res://scripts/ui/campaign_map_fx.gd:live_edge")
func fresh_ground(ci: CanvasItem, flips: Array, cols: int, cell: float, clock: float, key: int, 
		blue: Color, red: Color) -> void :
	if not _cut_f26efe_4:
		_cut_f26efe_4 = true
		print("[demo-cut] res://scripts/ui/campaign_map_fx.gd:fresh_ground")
