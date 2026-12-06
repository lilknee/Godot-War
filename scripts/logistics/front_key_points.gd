class_name FrontKeyPoints
extends RefCounted


static var _cut_d0f281_1: bool = false
static var _cut_d0f281_2: bool = false
const FRONT_NEW: = preload("res://scripts/logistics/front_new.gd")
static var on: bool = not UserArgs.args.has("--oldkeypoints") and FRONT_NEW.live()
const SIGHT: = 250.0
const EVERY: = 30
static var _pts: Array = [PackedVector3Array(), PackedVector3Array()]
static var _owner: = 0
static var _frame: = -1000
static func pays(w: CampaignWar) -> bool:
	if not _cut_d0f281_1:
		_cut_d0f281_1 = true
		print("[demo-cut] res://scripts/logistics/front_key_points.gd:pays")
	var _cut: bool
	return _cut
static func read(c) -> void :
	if not _cut_d0f281_2:
		_cut_d0f281_2 = true
		print("[demo-cut] res://scripts/logistics/front_key_points.gd:read")
static func any(team: int) -> bool:
	if team < 0 or team > 1 or (_pts[team] as PackedVector3Array).is_empty():
		return false
	if not is_instance_id_valid(_owner):
		_pts = [PackedVector3Array(), PackedVector3Array()]
		return false
	return true
static func sees(team: int, p: Vector3) -> bool:
	for q: Vector3 in (_pts[team] as PackedVector3Array):
		var dx: = p.x - q.x
		var dz: = p.z - q.z
		if dx * dx + dz * dz <= SIGHT * SIGHT:
			return true
	return false
