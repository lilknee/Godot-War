class_name FrontHold
extends RefCounted


static var _cut_ffed89_1: bool = false
static var _cut_ffed89_2: bool = false
static var _cut_ffed89_3: bool = false
static var _cut_ffed89_4: bool = false
static var _cut_ffed89_5: bool = false
const FRONT_NEW: = preload("res://scripts/logistics/front_new.gd")
static var on: bool = not UserArgs.args.has("--oldfrontground") and FRONT_NEW.live()
const FRONT_WORTH: = preload("res://scripts/logistics/front_worth.gd")
const MAIN_R: = 4
const MAIN_W: = 10.0
const FOB_R: = 3
const FOB_W: = 6.0
const POST_R: = 1
const POST_W: = 3.0
const FULL_AT: = 1900.0
const HOLD_T: = 1.0
const DOMINATE: = 2.0
const FLIPS_KEPT: = 600
static func radii(apart: float) -> Vector2i:
	if not _cut_ffed89_1:
		_cut_ffed89_1 = true
		print("[demo-cut] res://scripts/logistics/front_hold.gd:radii")
	var _cut: Vector2i
	return _cut
static func applies(w: CampaignWar) -> bool:
	return on and w != null and FrontZones.of(w) != null
static func stamp(w: CampaignWar) -> void :
	if not _cut_ffed89_2:
		_cut_ffed89_2 = true
		print("[demo-cut] res://scripts/logistics/front_hold.gd:stamp")
static func _put(g: PackedFloat32Array, w: CampaignWar, at: Vector2, rad: int, wt: float) -> void :
	if not _cut_ffed89_3:
		_cut_ffed89_3 = true
		print("[demo-cut] res://scripts/logistics/front_hold.gd:_put")
static func _trace(w: CampaignWar) -> void :
	if not _cut_ffed89_4:
		_cut_ffed89_4 = true
		print("[demo-cut] res://scripts/logistics/front_hold.gd:_trace")
static func read_posts(c) -> void :
	if not _cut_ffed89_5:
		_cut_ffed89_5 = true
		print("[demo-cut] res://scripts/logistics/front_hold.gd:read_posts")
