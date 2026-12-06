class_name RoomStance
extends RefCounted























static var on: bool = not UserArgs.args.has("--oldroomset")
const CQB_HOME: = preload("res://scripts/ai/cqb_home.gd")
const AT_M: = 2.0
const LATCH_S: = 8.0
const LOOK_S: = 0.5



static func holds_off(b: SoldierBrain) -> bool:
	if not on or b == null or b.body == null:
		return false
	var now: float = b._now()
	if b.cqb_quick:
		b.room_fight_t = now
	if now - b.room_fight_t < LATCH_S:
		return true

	if now < b.room_look_t:
		return false
	b.room_look_t = now + LOOK_S
	if CQB_HOME.building_of(b.game, b.body.global_position, AT_M) != null:
		b.room_fight_t = now - LATCH_S + LOOK_S * 1.5
		return true
	return false
