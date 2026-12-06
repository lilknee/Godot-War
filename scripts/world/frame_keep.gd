class_name FrameKeep
extends RefCounted

























static var on: bool = not SpeedSwitch.old("framekeep")
const KEY: = &"frame_keep"

static var kept: = 0
static var rebuilt: = 0



static func reading(arena: Node, b) -> int:
	var h: = 17 if bool(b.fallen) else 5
	for list: Array in [b.windows, b.doors, b.openings]:
		h = (h * 131 + list.size()) & 4611686018427387903
		for o in list:
			h = (h * 31 + (1 if BuildingGen.blown(arena, o) else 2)) & 4611686018427387903
	return h



static func note(arena: Node, b) -> void :
	if b == null:
		return
	b.set_meta(KEY, reading(arena, b))



static func same(arena: Node, b) -> bool:
	if not on or b == null or not b.has_meta(KEY):
		return false
	if int(b.get_meta(KEY)) != reading(arena, b):
		return false
	kept += 1
	return true
