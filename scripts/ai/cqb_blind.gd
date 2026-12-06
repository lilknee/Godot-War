class_name CqbBlind
extends RefCounted


















static var on: bool = UserArgs.args.has("--cqbblind") and not UserArgs.args.has("--oldcqbblind")
const SHARE: = 0.8
const AT_M: = 2.5
const CQB_HOME: = preload("res://scripts/ai/cqb_home.gd")



static func share(bv, was: float, why: String) -> float:
	if not on or why != "corner":
		return was


	var b: = bv as SoldierBrain
	if b == null or b.body == null:
		return was
	var s: Soldier = b.body
	if CQB_HOME.building_of(b.game, s.global_position, AT_M) == null:
		return was
	return maxf(was, SHARE)
