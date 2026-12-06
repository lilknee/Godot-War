class_name RoofAsk
extends RefCounted





















static var on: bool = not SpeedSwitch.old("roofask")

static var kept: = 0
static var asked: = 0



static func live_count(b) -> int:
	var n: = 0
	for list: Array in [b.roof_sections, b.roof_gables]:
		for nd in list:
			if nd != null and is_instance_valid(nd):
				n += 1
	return n
