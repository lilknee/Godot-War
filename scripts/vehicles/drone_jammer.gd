class_name DroneJammer
extends RefCounted





















static var enabled: = not UserArgs.args.has("--nolorryjammer")



const CUT: = 150.0

const NOISE: = 300.0


const EVERY: = 0.1



static func carries(v) -> bool:
	return enabled and is_instance_valid(v) and not v.dead\
	and v.kind == Vehicle.Kind.TRUCK




static func gap(g: Node, pos: Vector3, team: int) -> float:
	if not enabled or g == null:
		return INF
	var best: = INF


	for v in g.get("vehicles"):
		if not carries(v) or v.team == team:
			continue
		best = minf(best, pos.distance_to(v.global_position))
	return best



static func cuts(g: Node, pos: Vector3, team: int) -> bool:
	return gap(g, pos, team) < CUT



static func noise(g: Node, pos: Vector3, team: int) -> float:
	var d: = gap(g, pos, team)
	if d >= NOISE:
		return 0.0
	return clampf(1.0 - (d - CUT) / (NOISE - CUT), 0.0, 1.0)
