class_name CampaignFobSite
extends RefCounted


static var _cut_0e5117_1: bool = false
static var _cut_0e5117_2: bool = false
static var _cut_0e5117_3: bool = false
static var on: bool = not UserArgs.args.has("--oldfobsite")
static var refused: = 0
static func install(c) -> void :
	if not _cut_0e5117_1:
		_cut_0e5117_1 = true
		print("[demo-cut] res://scripts/modes/campaign_fob_site.gd:install")
static func _check(side: int, at: Vector2, cref: WeakRef) -> String:
	if not _cut_0e5117_2:
		_cut_0e5117_2 = true
		print("[demo-cut] res://scripts/modes/campaign_fob_site.gd:_check")
	var _cut: String
	return _cut
static func blocked(c, side: int, at: Vector2) -> String:
	if not _cut_0e5117_3:
		_cut_0e5117_3 = true
		print("[demo-cut] res://scripts/modes/campaign_fob_site.gd:blocked")
	var _cut: String
	return _cut
