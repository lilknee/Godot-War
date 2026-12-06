class_name StartStand
extends RefCounted



























static var on: bool = not UserArgs.args.has("--oldopeningwalk")

static var put: = 0
static var men_put: = 0



static func apply(game: Node) -> void :
	if not on or game == null or Net.puppet():
		return
	for sq in game.squads:
		if sq == null or not is_instance_valid(sq) or not bool(sq.player) or bool(sq.medical) or sq.has_meta(&"recon"):
			continue
		stand(game, sq)



static func stand(game: Node, sq) -> bool:
	if not on or sq == null or not is_instance_valid(sq) or game.get("supply") == null:
		return false
	var live: Array = sq.alive()
	if live.is_empty():
		return false
	var at: Vector3 = StartBase.stand(game, int(sq.team), SupplyNet.squad_force(sq))
	if at == Vector3.INF:
		return false
	var c: = Vector3.ZERO
	for m in live:
		c += (m.body as Node3D).global_position
	c /= float(live.size())
	var delta: = Vector3(at.x - c.x, 0.0, at.z - c.z)

	var moved: = delta.length() > 2.0
	var mid: = Vector3.ZERO
	for m in live:
		var s = m.body
		if moved:
			var p: Vector3 = s.global_position + delta
			if game.has_method("_free_spot"):
				var f: Vector3 = game.call("_free_spot", p)

				if Vector2(f.x - p.x, f.z - p.z).length() < 6.0:
					p = Vector3(f.x, p.y, f.z)
			s.halt()
			s.global_position = p
			s.reset_physics_interpolation()
			men_put += 1
		mid += s.global_position
	mid /= float(live.size())
	sq.objective = Vector3(mid.x, 0.0, mid.z)
	for m in live:
		m.hold_here()
	put += 1
	return true
