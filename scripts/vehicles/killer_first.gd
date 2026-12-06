class_name KillerFirst
extends RefCounted











static var on: bool = not UserArgs.args.has("--oldgunpick")


const REACH_K: = 1.3

const FIRST: = 8.0

const COMING: = 3.0



static func weight(s, d: float) -> float:
	if not on or s == null:
		return 0.0
	if s.atgm_team != null:
		return FIRST
	if s.has_rocket():
		return FIRST if d <= SoldierBrain.ARMOUR_SHOT_RANGE * REACH_K else COMING
	return 0.0
