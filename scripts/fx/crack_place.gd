class_name CrackPlace
extends RefCounted




































const CB: = preload("res://scripts/fx/crack_back.gd")
const BANK: = "res://Assets/Audio/crack_place/bank.json"
const DIR: = "res://Assets/Audio/crack_place/"

const FAM_PREFIX: = "p_"

const NO_GROUND: = "field"

const FAM: = 15

const STEPS: = [0, -3]

static var on: bool = not UserArgs.args.has("--nocrackplace")

static var started: = 0
static var _there: = -1
static var _borrow: = {}




static func wanted() -> bool:
	if _there < 0:
		_there = 1 if FileAccess.file_exists(BANK) else 0
	return on and CB.on and _there == 1





static func takes(back: float) -> bool:
	if back <= 1.0 or not wanted():
		return false
	var most: float = minf(CB.k, CB.most())
	if most <= 1.0:
		return false
	var share: = clampf((back - 1.0) / (most - 1.0), 0.0, 1.0)
	return share >= 0.999 or randf() < share




static func borrow_for(place: int, places: Array) -> Dictionary:
	var name: = String(places[place]) if place >= 0 and place < places.size() else NO_GROUND
	if not _borrow.has(name):
		_borrow[name] = {FAM_PREFIX + (NO_GROUND if name == "hills" else name): 0.0}
	return _borrow[name]



static func step_for(want: float) -> int:
	return 0 if want > -1.5 else -3



static func summary() -> String:
	var bank: = "in"
	if not wanted():
		bank = "not wanted" if not on else ("not read (nothing is set back)" if not CB.on else "MISSING")
	return "on=%s bank=%s cracks in their place=%d" % [on, bank, started]
