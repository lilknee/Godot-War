class_name OrderedSquad
extends RefCounted

















































const SQUAD_BOOK: = preload("res://scripts/core/squad_book.gd")
const SQUAD_NUMBERS: = preload("res://scripts/core/squad_numbers.gd")

static var on: = not UserArgs.args.has("--oldorderedsquad")


static var made_n: = 0
static var on_map_n: = 0
static var renumbered: = 0



static func mark(u) -> void :
	if u != null and is_instance_valid(u):
		u.bought = true




static func made(c, sq: Squad, u) -> bool:
	if not on or c == null or u == null or sq == null or not is_instance_valid(sq):
		return false
	var game = c.game
	if game == null or not bool(u.bought) or sq.formed or not sq.player or sq.has_meta(&"recon"):
		return false
	if (sq.alive() as Array).is_empty():
		return false
	var n: = SQUAD_BOOK.make_whole(game, sq, _want(c, sq, u))
	if n > 0:
		u.set_meta(&"callsign", n)
	if not u.yours():

		sq.set_meta(&"premade", true)
	elif n > 0:
		_on_map(c, u, n)
	made_n += 1
	if PlayLog.on:
		PlayLog.note("SQUAD", "%s out of training: made squad %d of %d men" % [u.label, n, (sq.alive() as Array).size()])
	return true




static func _want(c, sq: Squad, u) -> int:
	var grs = c.war.system("groups") if c.war != null else null
	if grs != null:
		var g: = int(grs.group_of(u))
		if g > 0:
			return g

	var held: Dictionary = {}
	if grs != null and CampaignUnit.forces_of(int(sq.team)) < 2 and u.side >= 0 and u.side < (grs.groups as Array).size():
		held = grs.groups[u.side]
	var had: = int(u.get_meta(&"callsign", 0))
	if had > 0 and not _held_by_others(held, had, int(u.id)):
		return had
	var nf: int = SQUAD_NUMBERS.force_of(sq)
	for n in range(1, SQUAD_BOOK.NUMBERS + 1):
		if SQUAD_NUMBERS.of_number(c.game, sq.team, n, nf) != null or _held_by_others(held, n, int(u.id)):
			continue
		return n
	return 0



static func _held_by_others(held: Dictionary, n: int, id: int) -> bool:
	var ids = held.get(n)
	if ids == null:
		return false
	for k in ids:
		if int(k) != id:
			return true
	return false




static func _on_map(c, u, n: int) -> void :
	if not CampaignGroups.sync_on or not OneMapFront.on or c.war == null or c.war.system("groups") == null:
		return
	if CampaignUnit.forces_of(int(u.side)) >= 2 or n > CampaignGroups.NUMBERS:
		return
	var grs = c.war.system("groups")
	if int(grs.group_of(u)) == n:
		return
	c._sync()
	var was: = CampaignUnit.ordering_force
	CampaignUnit.ordering_force = -1
	var why: String = c.war.order(int(u.side), "group", {"num": n, "units": [u.id], "from_battle": true})
	CampaignUnit.ordering_force = was
	if why == "":
		on_map_n += 1




static func woke(game: Node, sq) -> void :
	if not on or game == null or sq == null or not is_instance_valid(sq) or not (sq is Squad) or not sq.formed\
	or int(sq.callsign) <= 0:
		return
	var nf: int = SQUAD_NUMBERS.force_of(sq)
	for o in game.squads:
		if o != sq and is_instance_valid(o) and o.formed and o.team == sq.team and int(o.callsign) == int(sq.callsign)\
		and not (o.alive() as Array).is_empty() and (nf < 0 or SupplyNet.squad_force(o) == nf):
			var keep: = int(sq.callsign)
			sq.callsign = 0
			var n: int = SQUAD_NUMBERS.free_number(game, sq.team, nf)
			sq.callsign = n
			sq.name = "%s_Squad_%d" % [Game.TEAM_NAME[sq.team % Game.TEAM_NAME.size()], n]
			renumbered += 1
			if PlayLog.on:
				PlayLog.note("SQUAD", "squad %d woke with its number taken: now %d" % [keep, n])
			return
