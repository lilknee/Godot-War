class_name StandingOrder
extends RefCounted
































const FIELD_ORDER: = preload("res://scripts/ai/field_order.gd")





enum Kind{MOVE, ATTACK, SECURE, AMBUSH, DIRECT}
const WORD: = ["MOVE", "ATTACK MOVE", "SECURE AREA", "AMBUSH", "DIRECT"]







static var on: bool = not (UserArgs.args.has("--oldorders") or UserArgs.args.has("--nostanding"))




static func allowed(k: int, team: int) -> bool:
	if k < 0 or k >= Kind.size():
		return false
	if k == Kind.AMBUSH:
		return SoldierBrain.stance_allowed(SoldierBrain.Stance.AMBUSH, team)
	if k == Kind.DIRECT:
		return SoldierBrain.DIRECT.on
	return true




static func next(k: int, team: int) -> int:
	var n: = (k + 1) % Kind.size() if k >= 0 else Kind.MOVE
	while not allowed(n, team):
		n = (n + 1) % Kind.size()
	return n





static func stance(k: int) -> int:
	match k:
		Kind.ATTACK:
			return SoldierBrain.Stance.ATTACK_MOVE
		Kind.SECURE:
			return SoldierBrain.Stance.DEFEND
		Kind.AMBUSH:
			return SoldierBrain.Stance.AMBUSH
		Kind.DIRECT:
			return StanceMenu.DIRECT_ON
	return -1




static func any(squads: Array, team: int) -> bool:
	if not on:
		return false
	for sq in squads:
		if sq != null and is_instance_valid(sq) and sq.formed and sq.team == team\
		and sq.standing != Kind.MOVE and allowed(sq.standing, team):
			return true
	return false













static func give(g: Node, tm: int, squads: Array, men: Array, at: Vector3, 
		attack_at: Vector3, r: float, thing) -> Array:
	var taken: Array = []
	if not on or g == null or at == Vector3.INF:
		return taken
	var held: = {}
	for m in men:
		held[m] = true
	var by: = {}
	for sq in squads:
		if sq == null or not is_instance_valid(sq) or not sq.formed or sq.team != tm:
			continue
		var k: int = sq.standing
		if k == Kind.MOVE or not allowed(k, tm):
			continue
		if not by.has(k):
			by[k] = []
		(by[k] as Array).append(sq)
	for k in [Kind.ATTACK, Kind.SECURE, Kind.AMBUSH]:
		if not by.has(k):
			continue
		var sqs: Array = by[k]
		var mine: Array = []
		for sq in sqs:
			for m in sq.alive():
				if held.has(m):
					mine.append(m)
		if mine.is_empty():
			continue
		var fos: Array = []
		if k == Kind.ATTACK:
			fos = FIELD_ORDER.give_attack(g, tm, mine, sqs, 
				attack_at if attack_at != Vector3.INF else at)
		else:
			var rr: = clampf(r, FIELD_ORDER.SECURE_MIN_R, FIELD_ORDER.max_radius(mine.size()))
			fos = FIELD_ORDER.give_secure(g, tm, mine, sqs, at, rr, thing, k == Kind.AMBUSH)
		for fo in fos:
			if fo.squad != null and is_instance_valid(fo.squad) and sqs.has(fo.squad):
				taken.append(fo.squad)
	return taken
