class_name DoorWay
extends RefCounted





























static var on: bool = not UserArgs.args.has("--nodoorway")


const NARROW: = 1.95



const SPINE_DEEP: = 2.6




static func snap(arena: Node, x: float) -> float:
	if arena == null:
		return x
	var half = arena.get("half")
	if half == null:
		return x
	var o: = - (float(half) + 0.1)
	var c: = TacticalMap.CELL
	return o + (round((x - o) / c - 0.5) + 0.5) * c



static func off_grid(arena: Node, x: float) -> float:
	return absf(snap(arena, x) - x)




static func carves(arena: Node) -> Array:
	var out: Array = []
	if not on or arena == null:
		return out
	var list = arena.get("buildings")
	if list == null:
		return out
	for b in list:
		if b == null or not (b is BuildingGen.Building):
			continue
		var bb: BuildingGen.Building = b
		if bb.fallen:
			continue
		for o: BuildingGen.Opening in bb.openings:
			if o == null or not o.is_door or o.width() >= NARROW:
				continue
			var n: = o.normal
			if n.length_squared() < 0.5:
				continue
			out.append(spine_rect(o.pos, n))
	return out



static func spine_rect(at: Vector3, n: Vector3) -> Rect2:
	if absf(n.x) > absf(n.z):

		return Rect2(at.x - SPINE_DEEP * 0.5, at.z, SPINE_DEEP, 0.0)
	return Rect2(at.x, at.z - SPINE_DEEP * 0.5, 0.0, SPINE_DEEP)
