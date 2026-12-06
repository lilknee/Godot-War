class_name TruckRearm
extends RefCounted





















const BESIDE: = 32.0

const REACH: = 260.0

static var on: bool = not UserArgs.args.has("--notruckrearm")




static func nearest(game: Node, team: int, at: Vector3, within: float) -> AmmoTruck:
	if not on or game == null:
		return null
	var vs = game.get("vehicles")
	if vs == null:
		return null
	var best: AmmoTruck = null
	var best_d: = within
	for v in vs:
		if not is_instance_valid(v) or v.dead or v.team != team or v.ammo == null:
			continue
		var t: AmmoTruck = v.ammo
		if not t.deployed() or t.stock < 1.0:
			continue
		var d: = Vector2(v.global_position.x - at.x, v.global_position.z - at.z).length()
		if d < best_d:
			best_d = d
			best = t
	return best



static func usable(t: AmmoTruck) -> bool:
	return t != null and is_instance_valid(t) and t.veh != null and is_instance_valid(t.veh)\
	and not t.veh.dead and t.deployed()



static func take(t: AmmoTruck, crates: float) -> float:
	if not usable(t) or crates <= 0.0:
		return 0.0
	var got: = clampf(minf(crates, t.stock), 0.0, crates)
	if got <= 0.0:
		return 0.0
	t.stock -= got
	t._slide_crate(true)
	return got




static func stand_for(t: AmmoTruck, from: Vector3) -> Vector3:
	var d: = t.door_point()
	var away: = Vector3(from.x - d.x, 0.0, from.z - d.z)
	away = away.normalized() if away.length_squared() > 0.01 else Vector3.BACK
	return Vector3(d.x, 0.0, d.z) + away * 7.0
