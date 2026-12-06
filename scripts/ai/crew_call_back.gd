class_name CrewCallBack
extends RefCounted


























static var on: bool = not UserArgs.args.has("--oldcrewcall")


const IDLE_STATES: Array[int] = [SoldierBrain.State.ADVANCE, SoldierBrain.State.MOVE_TO_COVER, 
	SoldierBrain.State.IN_COVER, SoldierBrain.State.PEEK, SoldierBrain.State.REPOSITION, SoldierBrain.State.LAST_STAND, 
	SoldierBrain.State.PRONE]



static func ai_side(b) -> bool:
	if b == null or b.body == null:
		return false
	var g = b.game
	if g == null or not g.has_method("human_team"):
		return true
	var human: bool = g.human_team(int(b.body.team))
	return not human



static func call_back(b) -> bool:
	if not on or b == null:
		return false
	var st: int = int(b.state)
	if st == int(SoldierBrain.State.DIG) or not IDLE_STATES.has(st):
		return false
	if not ai_side(b):
		return false
	var may: bool = b.can_dig()
	return may



static func up_to_dig(b) -> bool:
	if not on or b == null:
		return false
	var st: int = int(b.state)
	if st != int(SoldierBrain.State.DIG):
		return false
	return ai_side(b)
