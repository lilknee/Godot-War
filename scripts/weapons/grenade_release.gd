class_name GrenadeRelease
extends RefCounted

















static var on: = not UserArgs.args.has("--oldreleasearc")

static var moved: = 0
static var kept: = 0




static func solve(s: Soldier, hand: Vector3, at: Vector3) -> Array:
	var space: = s.get_world_3d().direct_space_state
	if not on:
		return [hand, Grenade.clear_arc(space, hand, at)]
	var v: = Grenade.best_arc(space, hand, at)
	if v != Vector3.ZERO:
		return [hand, v]
	var weighed: = s.throw_release_point(at)
	v = Grenade.best_arc(space, weighed, at)
	if v != Vector3.ZERO:
		moved += 1
		return [weighed, v]
	kept += 1
	return []
