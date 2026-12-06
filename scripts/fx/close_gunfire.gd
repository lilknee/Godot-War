class_name CloseGunfire
extends RefCounted





































const BANK: = "res://Assets/Audio/close_gunfire/bank.json"
const DIR: = "res://Assets/Audio/close_gunfire/"


const LIFT_MAX: = 4.8


const BORROW: = {
	0: {"c_556": 0.0, "c_ak": 0.55, "c_308": 1.1}, 
	1: {"c_ak": 0.0, "c_556": 0.55, "c_308": 1.1}, 
	2: {"c_308": 0.0, "c_ak": 1.0}, 
	6: {"c_pistol": 0.0}, 
}

static var on: bool = not UserArgs.args.has("--nocloseguns")

static var _lift: = {}
static var _by_id: = {}
static var _read: = false

static var started: = 0
static var lifted: = 0
static var takes: = 0

static var _borrow: = {}



static func wanted() -> bool:
	return on and FileAccess.file_exists(BANK)





static func borrow_for(fam: int, borrow: Dictionary) -> Dictionary:
	if not on or not BORROW.has(fam):
		return borrow
	var b = _borrow.get(fam)
	if b == null:
		b = borrow.duplicate()
		(b as Dictionary).merge(BORROW[fam])
		_borrow[fam] = b
	return b



static func mine(s: AudioStream) -> bool:
	return s != null and s.resource_path.begins_with(DIR)



static func lift_of(s: AudioStream) -> float:
	if not on or s == null:
		return 0.0
	var id: = s.get_instance_id()
	var v = _by_id.get(id)
	if v != null:
		return v
	if not _read:
		_read_lifts()
	var out: = 0.0
	if s.resource_path.begins_with(DIR):
		out = clampf(float(_lift.get(s.resource_path.get_file(), 0.0)), 0.0, LIFT_MAX)
	_by_id[id] = out
	return out



static func note(s: AudioStream) -> void :
	if mine(s):
		started += 1
		if lift_of(s) > 0.05:
			lifted += 1


static func _read_lifts() -> void :
	_read = true
	if not FileAccess.file_exists(BANK):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(BANK))
	if typeof(data) != TYPE_DICTIONARY:
		return
	for e: Dictionary in data.get("samples", []):
		takes += 1
		var l: = float(e.get("lift", 0.0))
		if l > 0.0:
			_lift[String(e["file"])] = l



static func summary() -> String:
	if not _read:
		_read_lifts()
	return "on=%s takes=%d reports on them=%d lifted=%d" % [on, takes, started, lifted]
