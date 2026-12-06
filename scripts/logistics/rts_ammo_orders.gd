extends RefCounted





















static var on: bool = not UserArgs.args.has("--oldammoorders")

const AMMO_ORDERS: = preload("res://scripts/ai/ammo_orders.gd")




static func think(cmd, team: int, p) -> int:
	if not on or not AMMO_ORDERS.on or int(RtsSettings.i().ai_preserve_thin) <= 0:
		return 0
	var scarce: bool = cmd.bases_dry(team, p)
	var n: = 0
	for sq in cmd._my_squads(team):
		var job: Dictionary = cmd._plan.get(sq.get_instance_id(), {})
		var want: bool = scarce and not cmd._is_attack(int(job.get("task", -1)))
		if bool(sq.ammo_save) != want:
			AMMO_ORDERS.set_squad(sq, AMMO_ORDERS.KEEP, 1 if want else 0)
		if want:
			n += 1
	for v in cmd.game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team != team or v.hull_ammo == null:
			continue
		var ordered: bool = v.attack_hull != null or v.attack_man != null or v.attack_wall != null
		var want_v: bool = scarce and not ordered
		if bool(v.hull_ammo.save) != want_v:
			AMMO_ORDERS.set_hull(v, AMMO_ORDERS.KEEP, 1 if want_v else 0)
	if n > 0 and cmd.brain != null:
		cmd.brain._stat(team, "preserving", n)
	return n
