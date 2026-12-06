class_name CrossingFile
extends RefCounted

































static var on: bool = not UserArgs.args.has("--oldcrossingfile")



const IN: = 18.0
const IN_SIDE: = 10.0

const OUT: = 8.0

const LOOK: = 22.0

static var files: = 0



static func lane_hw(b) -> float:
	return TankBridge.HALF_W if b is TankBridge else Bridge.LANE_W * 0.5





static func at(arena, pos: Vector3, heading: Vector3, path: PackedVector3Array, from: int) -> bool:
	if arena == null or (arena.bridges as Array).is_empty():
		return false
	var hx: = heading.x
	var hz: = heading.z
	var hl: = sqrt(hx * hx + hz * hz)
	for b in arena.bridges:
		if not is_instance_valid(b) or not b.built:
			continue
		var re: float = b.ramp_end()
		var ox: float = b.origin.x - pos.x
		var oz: float = b.origin.z - pos.z
		var far: = re + IN + LOOK
		if ox * ox + oz * oz > far * far:
			continue
		var lo: Vector2 = b.local(pos)
		var hw: float = lane_hw(b)
		var along: = absf(lo.x)

		if along <= re + OUT and absf(lo.y) <= hw + 1.0:
			return true

		if along <= re + IN and absf(lo.y) <= hw + IN_SIDE and hl > 0.1:
			var ol: = sqrt(ox * ox + oz * oz)
			if ol > 0.1 and (hx * ox + hz * oz) / (hl * ol) > 0.3:
				return true

		var left: = LOOK
		var prev: = pos
		for i in range(from, path.size()):
			var q: Vector3 = path[i]
			var lq: Vector2 = b.local(q)
			if absf(lq.x) <= re and absf(lq.y) <= hw:
				return true
			left -= Vector2(q.x - prev.x, q.z - prev.z).length()
			if left <= 0.0:
				break
			prev = q
	return false
