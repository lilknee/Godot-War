class_name CampaignTownGround
extends RefCounted


static var _cut_2a478e_1: bool = false
static var _cut_2a478e_2: bool = false
static var _cut_2a478e_3: bool = false
static var on: bool = not UserArgs.args.has("--oldtownflags")
const TAKE: = 0.2
const KEEP: = 0.0
const PAST: = 30.0
const RING_MIN: = 60.0
const RING: = 8
static func applies() -> bool:
	if not _cut_2a478e_1:
		_cut_2a478e_1 = true
		print("[demo-cut] res://scripts/logistics/campaign_town_ground.gd:applies")
	var _cut: bool
	return _cut
static func samples(centre: Vector2, pts: Array) -> PackedVector2Array:
	if not _cut_2a478e_2:
		_cut_2a478e_2 = true
		print("[demo-cut] res://scripts/logistics/campaign_town_ground.gd:samples")
	var _cut: PackedVector2Array
	return _cut
static func holder(war, at: PackedVector2Array, was: int) -> int:
	if not _cut_2a478e_3:
		_cut_2a478e_3 = true
		print("[demo-cut] res://scripts/logistics/campaign_town_ground.gd:holder")
	var _cut: int
	return _cut
