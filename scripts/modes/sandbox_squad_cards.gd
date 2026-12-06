class_name SandboxSquadCards
extends RefCounted
































const UNIT_FIGURES: = preload("res://scripts/ui/unit_figures.gd")
const GLASS: = preload("res://scripts/ui/campaign_glass.gd")

static var on: = not UserArgs.args.has("--nosandboxsquads")


static var placed: Array = []



static func defs_for(team: int) -> Array:
	var out: Array = []
	if not on:
		return out
	var bk: = CampaignBook.i()
	var f: = Game.faction_of(team)
	for i in bk.units.size():
		var d: Dictionary = bk.units[i]
		if String(d.get("group", "")) != "FOOT" or (d.get("men_i", PackedInt32Array()) as PackedInt32Array).is_empty():
			continue
		if not CampaignBook.side_may(d, team) or not fields(d, f):
			continue
		out.append(i)
	return out




static func fields(d: Dictionary, f: int) -> bool:
	if String(d.get("id", "")) == "support" and not SupportSquad.on:
		return false
	for k in d.get("men_i", PackedInt32Array()):
		var kind: = int(k)
		if kind in [SoldierClass.Kind.MANPADS, SoldierClass.Kind.ATGM, SoldierClass.Kind.SNIPER]\
		and not SquadCards.side_fields(f, kind):
			return false
	return true





static func cards(team: int) -> Array:
	var out: Array = []
	var bk: = CampaignBook.i()
	for i in defs_for(team):
		var d: Dictionary = bk.units[i]
		out.append({"squad": String(d.get("id", "")), "def": int(i), "kind": -1, "hull": -1, "tool": -1, 
			"vehicle": false, "name": String(d.get("name", "SQUAD")).to_upper(), 
			"men": (d.get("men_i", PackedInt32Array()) as PackedInt32Array).size()})
	return out




static func card_of(team: int, id: String) -> Dictionary:
	for c in cards(team):
		if String(c.squad) == id:
			return c
	return {}



static func _def(def: int) -> Dictionary:
	var bk: = CampaignBook.i()
	return bk.units[def] if def >= 0 and def < bk.units.size() else {}



static func picture(card: Dictionary, faction: int) -> Texture2D:
	var d: Dictionary = _def(int(card.get("def", -1)))
	return GLASS.card(d, faction) if not d.is_empty() else null





static func roster(game: Node, team: int, def: int) -> Array:
	var out: Array = []
	var d: Dictionary = _def(def)
	if d.is_empty():
		return out
	var f: = Game.faction_of(team)
	var drones: = true
	var c = game.get("cfg") if game != null else null
	if c != null and c.get("drones") != null:
		drones = bool(c.get("drones"))
	for k in d.get("men_i", PackedInt32Array()):
		var kind: = int(k)
		if not SquadCards.side_fields(f, kind) or (kind == SoldierClass.Kind.DRONE and not drones):
			kind = SoldierClass.Kind.RIFLEMAN
		out.append(kind)
	return out




static func men_line(game: Node, team: int, def: int) -> String:
	var men: = roster(game, team, def)
	if men.is_empty():
		return ""
	var order: Array = []
	var count: = {}
	for k in men:
		if not count.has(k):
			order.append(k)
		count[k] = int(count.get(k, 0)) + 1
	var parts: = PackedStringArray()
	parts.append("%d MEN" % men.size())
	for k in order:
		var tag: String = SoldierClass.TAG[int(k)] if int(k) >= 0 and int(k) < SoldierClass.TAG.size() else "?"
		parts.append(("%d %s" % [int(count[k]), tag]) if int(count[k]) > 1 else tag)
	return " · ".join(parts)








static func make(game: Node, sq: Squad, def: int) -> void :
	if sq == null or not is_instance_valid(sq):
		return
	var d: Dictionary = _def(def)
	var id: = String(d.get("id", ""))
	sq.set_meta(&"sandbox_squad", id)
	sq.set_meta(&"unit_figure", UNIT_FIGURES.of_book(def))
	if id == "support":
		SupportSquad.dress(sq)


	if id == SpecialForces.BOOK_ID:
		for m in sq.alive():
			if m.body != null and is_instance_valid(m.body):
				SpecialForces.raise(m.body)
		SpecialForces.mark(sq)
	var human: bool = game.human_team(sq.team) if game.has_method(&"human_team") else false
	sq.player = human


	if id == "snipers":
		for m in sq.alive():
			if m.body != null and m.body.cls.kind == SoldierClass.Kind.SNIPER:
				sq.leader = m
		placed.append({"team": sq.team, "id": id, "men": sq.alive().size(), "formed": false, "callsign": 0})
		return


	if human:
		SquadBook.make_whole(game, sq)
	else:
		SquadBook._lead_by_rank(sq)
	placed.append({"team": sq.team, "id": id, "men": sq.alive().size(), "formed": sq.formed, 
		"callsign": sq.callsign})
