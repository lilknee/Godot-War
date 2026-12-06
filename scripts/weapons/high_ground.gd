class_name HighGround
extends RefCounted

















static var on: bool = not UserArgs.args.has("--nohighground")


const MOST: = 0.1
const FULL_AT: = TerraceSet.STEP * 2.0

static var campaign = null



static func reach_k(from_y: float, to_y: float) -> float:
	if not on:
		return 1.0
	return 1.0 + MOST * clampf((from_y - to_y) / FULL_AT, 0.0, 1.0)




static func effective(from: Vector3, to: Vector3) -> float:
	var d: = Vector2(to.x - from.x, to.z - from.z).length()
	if not on or not Terraces.on:
		return d
	return d / reach_k(Terraces.y_at(from), Terraces.y_at(to))




static func paper_k(from: Vector2, to: Vector2) -> float:
	if not on or not Terraces.on or campaign == null or not is_instance_valid(campaign):
		return 1.0
	var live: int = int(campaign.get("live"))
	var front = campaign.get("front")
	if live < 0 or front == null:
		return 1.0
	var a: Vector3 = front.local_of(live, from)
	var b: Vector3 = front.local_of(live, to)
	return reach_k(Terraces.y_at(a), Terraces.y_at(b))
