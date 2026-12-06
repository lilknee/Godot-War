class_name SquadNumbers
extends RefCounted















static var on: = not UserArgs.args.has("--oldsquadnumbers")









static var skip_groups: = not UserArgs.args.has("--oldsquadnumber")

static var skipped: = 0
const HULL_GROUPS: = preload("res://scripts/core/hull_groups.gd")




static func _groups_of(game: Node, team: int, force: int) -> Array:
	if not skip_groups or not HULL_GROUPS.on or game == null or Net.puppet():
		return []



	if game.get("player_team") == null or int(game.player_team) != team:
		return []
	if force >= 0 and int(game.get("player_force")) != force:
		return []
	return HULL_GROUPS.numbers()



static func force_of(sq) -> int:
	if not on or sq == null or not is_instance_valid(sq):
		return -1
	if CampaignUnit.forces_of(int(sq.team)) < 2:
		return -1
	return SupplyNet.squad_force(sq)




static func force_of_men(team: int, men: Array) -> int:
	if not on or CampaignUnit.forces_of(team) < 2:
		return -1
	for m in men:
		if m == null or not is_instance_valid(m):
			continue
		var b = m.body if m is SoldierBrain else m
		if b != null and is_instance_valid(b) and b.get("force") != null:
			return int(b.force)
	return -1



static func list_force(team: int, force: int) -> int:
	if not on or CampaignUnit.forces_of(team) < 2:
		return -1
	return force


static func _of_force(sq, force: int) -> bool:
	return force < 0 or SupplyNet.squad_force(sq) == force



static func of_number(game: Node, team: int, n: int, force: = -1) -> Squad:
	if game == null or n <= 0:
		return null
	for sq in game.squads:
		if is_instance_valid(sq) and sq.formed and sq.team == team and sq.callsign == n\
		and not sq.alive().is_empty() and _of_force(sq, force):
			return sq
	return null



static func free_number(game: Node, team: int, force: = -1) -> int:

	var groups: = _groups_of(game, team, force)
	var shadowed: = 0
	for n in range(1, SquadBook.NUMBERS + 1):
		if of_number(game, team, n, force) != null:
			continue
		if groups.has(n):
			if shadowed == 0:
				shadowed = n
			continue
		if shadowed > 0:
			skipped += 1
		return n
	return shadowed




static func squads_of(game: Node, team: int, force: = -1) -> Array:
	var out: Array = []
	if game == null:
		return out
	for sq in game.squads:
		if is_instance_valid(sq) and sq.formed and sq.team == team and not sq.alive().is_empty()\
		and _of_force(sq, force):
			out.append(sq)
	out.sort_custom( func(a, b) -> bool:
		var na: int = a.callsign if a.callsign > 0 else 99
		var nb: int = b.callsign if b.callsign > 0 else 99
		return na < nb)
	return out
