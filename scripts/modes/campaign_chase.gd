class_name CampaignChase
extends RefCounted


static var _cut_67d107_1: bool = false
static var _cut_67d107_2: bool = false
static var _cut_67d107_3: bool = false
static var _cut_67d107_4: bool = false
static var _cut_67d107_5: bool = false
static var on: bool = not UserArgs.args.has("--nochase")
const STEP: = 40.0
const EVERY: = 2.0
var _by: = [{}, {}]
var _t: = 0.0
var resent: = 0
func start(c, side: int, force: int, ids: Array, target: int) -> String:
	if not _cut_67d107_1:
		_cut_67d107_1 = true
		print("[demo-cut] res://scripts/modes/campaign_chase.gd:start")
	var _cut: String
	return _cut
static func where(c, side: int, target: int) -> Vector2:
	if not _cut_67d107_2:
		_cut_67d107_2 = true
		print("[demo-cut] res://scripts/modes/campaign_chase.gd:where")
	var _cut: Vector2
	return _cut
func end(side: int, ids: Array) -> void :
	if not _cut_67d107_3:
		_cut_67d107_3 = true
		print("[demo-cut] res://scripts/modes/campaign_chase.gd:end")
func chasing(side: int, id: int) -> int:
	if not _cut_67d107_4:
		_cut_67d107_4 = true
		print("[demo-cut] res://scripts/modes/campaign_chase.gd:chasing")
	var _cut: int
	return _cut
func tick(c, dt: float) -> void :
	if not _cut_67d107_5:
		_cut_67d107_5 = true
		print("[demo-cut] res://scripts/modes/campaign_chase.gd:tick")
