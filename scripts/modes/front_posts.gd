class_name FrontPosts
extends RefCounted


static var _cut_7f2f66_1: bool = false
static var _cut_7f2f66_2: bool = false
static var _cut_7f2f66_3: bool = false
static var _cut_7f2f66_4: bool = false
static var _cut_7f2f66_5: bool = false
static var _cut_7f2f66_6: bool = false
static var _cut_7f2f66_7: bool = false
const FRONT_NEW: = preload("res://scripts/logistics/front_new.gd")
const FRONT_HOLD: = preload("res://scripts/logistics/front_hold.gd")
static var on: bool = UserArgs.args.has("--frontposts") and FRONT_NEW.live()
const EVERY: = 90.0
const AGAIN: = 20.0
const RICH: = 2.5
const PER_BASE: = 1
const MEN_NEAR: = 6
const MEN_R: = 150.0
const OUT: = [74.0, 86.0, 62.0, 98.0, 50.0]
const TURN: = [0.0, 0.3, -0.3, 0.55, -0.55]
const FOE_R: = 45.0
static var _next: = [0.0, 0.0]
static var staked: = [0, 0]
static var why: = ["", ""]
static func reset() -> void :
	if not _cut_7f2f66_1:
		_cut_7f2f66_1 = true
		print("[demo-cut] res://scripts/modes/front_posts.gd:reset")
static func tick(c) -> void :
	if not _cut_7f2f66_2:
		_cut_7f2f66_2 = true
		print("[demo-cut] res://scripts/modes/front_posts.gd:tick")
static func _stake(c, w: CampaignWar, side: int) -> void :
	if not _cut_7f2f66_3:
		_cut_7f2f66_3 = true
		print("[demo-cut] res://scripts/modes/front_posts.gd:_stake")
static func _site(net, g, side: int, f: Fob, out: Vector3) -> Vector3:
	if not _cut_7f2f66_4:
		_cut_7f2f66_4 = true
		print("[demo-cut] res://scripts/modes/front_posts.gd:_site")
	var _cut: Vector3
	return _cut
static func _his_nearest(w: CampaignWar, side: int, fp: Vector2) -> Vector2:
	if not _cut_7f2f66_5:
		_cut_7f2f66_5 = true
		print("[demo-cut] res://scripts/modes/front_posts.gd:_his_nearest")
	var _cut: Vector2
	return _cut
static func _men_near(g, side: int, at: Vector3) -> int:
	if not _cut_7f2f66_6:
		_cut_7f2f66_6 = true
		print("[demo-cut] res://scripts/modes/front_posts.gd:_men_near")
	var _cut: int
	return _cut
static func _foe_on(g, side: int, p: Vector3) -> bool:
	if not _cut_7f2f66_7:
		_cut_7f2f66_7 = true
		print("[demo-cut] res://scripts/modes/front_posts.gd:_foe_on")
	var _cut: bool
	return _cut
