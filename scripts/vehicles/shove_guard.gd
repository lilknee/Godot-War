class_name ShoveGuard
















static var on: bool = not UserArgs.args.has("--oldshoveoff")

const KERB_IN: = 0.55

const ON_SLACK: = 0.3

static var kept: = 0



static func off_roadway(arena, from: Vector3, out: Vector3) -> bool:
	if not on or arena == null:
		return false
	var list = arena.get("bridges")
	if list == null:
		return false
	for b in list:
		if not is_instance_valid(b) or not bool(b.get("built")):
			continue
		var hw: float = TankBridge.HALF_W if b is TankBridge else Bridge.LANE_W * 0.5
		var end: float = b.deck_end()
		var lf: Vector2 = b.local(from)


		if absf(lf.x) > end or absf(lf.y) > maxf(hw, float(b.deck_w) * 0.5) + ON_SLACK:
			continue

		if from.y < float(b.deck_y) - 0.6:
			continue


		var lo: Vector2 = b.local(out)
		if absf(lo.y) > maxf(hw - KERB_IN, absf(lf.y) + 0.01):
			kept += 1
			return true
		return false
	return false
