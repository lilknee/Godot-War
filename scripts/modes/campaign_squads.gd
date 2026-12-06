class_name CampaignSquads
extends RefCounted


static var _cut_2445cb_1: bool = false
static var _cut_2445cb_2: bool = false
static var _cut_2445cb_3: bool = false
static var _cut_2445cb_4: bool = false
static var _cut_2445cb_5: bool = false
static var _cut_2445cb_6: bool = false
static var _cut_2445cb_7: bool = false
static var on: bool = not UserArgs.args.has("--oldsquadbook")
static var trace: bool = UserArgs.args.has("--squadtrace")
static var moved: = 0
static func resync(c) -> int:
	if not _cut_2445cb_1:
		_cut_2445cb_1 = true
		print("[demo-cut] res://scripts/modes/campaign_squads.gd:resync")
	var _cut: int
	return _cut
static func numbered(sq) -> bool:
	if not _cut_2445cb_2:
		_cut_2445cb_2 = true
		print("[demo-cut] res://scripts/modes/campaign_squads.gd:numbered")
	var _cut: bool
	return _cut
static func squad_for(c, u):
	if not _cut_2445cb_3:
		_cut_2445cb_3 = true
		print("[demo-cut] res://scripts/modes/campaign_squads.gd:squad_for")
static func units_in(c, sq, side: int) -> Array:
	if not _cut_2445cb_4:
		_cut_2445cb_4 = true
		print("[demo-cut] res://scripts/modes/campaign_squads.gd:units_in")
	var _cut: Array
	return _cut
static func expand(c, side: int, ids: Array) -> Array:
	if not _cut_2445cb_5:
		_cut_2445cb_5 = true
		print("[demo-cut] res://scripts/modes/campaign_squads.gd:expand")
	var _cut: Array
	return _cut
static func strays(c, u, sq) -> Array:
	if not _cut_2445cb_6:
		_cut_2445cb_6 = true
		print("[demo-cut] res://scripts/modes/campaign_squads.gd:strays")
	var _cut: Array
	return _cut
static var pickup_on: bool = not UserArgs.args.has("--oldlivepickup")
const PICKUP_REACH: = 150.0
const MECH: = preload("res://scripts/ai/mech_squad.gd")
static var picked: = 0
static var picked_ids: Array = []
static func pickup(c, side: int, ids: Array, at: Vector2) -> int:
	if not _cut_2445cb_7:
		_cut_2445cb_7 = true
		print("[demo-cut] res://scripts/modes/campaign_squads.gd:pickup")
	var _cut: int
	return _cut
