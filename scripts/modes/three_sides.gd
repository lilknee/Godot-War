class_name ThreeSides
extends RefCounted































static var out: = {}

static var order: Array[int] = []

static var stamp: = 0


static var strip_h: = 0.0

const HUD: = preload("res://scripts/ui/three_sides_hud.gd")




static func attach(g, parent: Node) -> void :
	strip_h = 0.0
	if g == null or parent == null or not active(g):
		return
	_stage(g)
	if DisplayServer.get_name() == "headless":
		return
	var h = HUD.new()
	h.setup(g)
	parent.add_child(h)



static func reset() -> void :
	out.clear()
	order.clear()
	stamp += 1




static func active(g) -> bool:
	return g != null and g.cfg != null and int(g.cfg.teams) > 2 and g.cfg.is_rts_like() and not g.cfg.backdrop


static func is_out(team: int) -> bool:
	return out.has(team)



static func standing(teams: int) -> Array[int]:
	var s: Array[int] = []
	for t in teams:
		if not out.has(t):
			s.append(t)
	return s



static func why(team: int) -> String:
	return String((out[team] as Array)[0]) if out.has(team) else ""



static func last_out() -> int:
	return order[order.size() - 1] if not order.is_empty() else -1




static func knock_out(g, team: int, reason: String, clock: = -1.0) -> void :
	if team < 0 or out.has(team):
		return
	var t: float = clock if clock >= 0.0 else (float(g.get("_round_t")) if g != null else 0.0)
	out[team] = [reason, t]
	order.append(team)
	stamp += 1
	var who: = name_of(team)
	print("[rts] %s is out: %s. %d side%s still in." % [who, reason, standing(int(g.cfg.teams)).size() if g != null
		and g.cfg != null else 0, "" if g != null and g.cfg != null and standing(int(g.cfg.teams)).size() == 1 else "s"])
	if g == null:
		return
	if g.has_method(&"on_side_out"):
		g.on_side_out(team, reason)

	if int(g.get("player_team")) == team and not bool(g.cfg.spectator) and DisplayServer.get_name() != "headless":
		return
	SupplyDropMark.say(line_for(g, team, reason), ink_of(team))




static func _stage(g) -> void :
	if Net.puppet():
		return
	for a: String in UserArgs.args:
		if not a.begins_with("--threetest"):
			continue
		var who: int = int(g.player_team) if a.ends_with("=me") else 2
		g.get_tree().create_timer(10.0, false).timeout.connect( func() -> void :
			if is_instance_valid(g) and active(g) and not is_out(who):
				g.rts_give_up(who, "%s has lost its last base" % name_of(who)))
		print("[threetest] side %d goes out ten seconds in" % who)
		return



static func name_of(team: int) -> String:
	return String(Game.TEAM_NAME[clampi(team, 0, Game.TEAM_NAME.size() - 1)])



static func ink_of(team: int) -> Color:
	var c: Color = Game.TEAM_ACCENT[clampi(team, 0, Game.TEAM_ACCENT.size() - 1)]
	return c.lerp(Color.WHITE, 0.25)



static func line_for(g, team: int, reason: String) -> String:
	if g != null and int(g.get("player_team")) == team and not bool(g.cfg.spectator):
		return "YOU ARE OUT  ·  %s" % said_reason(team, reason, true)
	var n: = plural_name(team)
	return "%s %s OUT  ·  %s" % [n, "ARE" if n.begins_with("THE ") else "IS", said_reason(team, reason, false)]




static func said_reason(team: int, reason: String, mine: bool) -> String:
	var r: = short_reason(team, reason)
	var whose: = "YOUR" if mine else ("THEIR" if plural_name(team).begins_with("THE ") else "ITS")
	var words: = r.split(" ")
	for i in words.size():
		if words[i] == "ITS":
			words[i] = whose
	return " ".join(words)



static func plural_name(team: int) -> String:
	var n: = name_of(team)

	return "THE " + n if n.ends_with("S") or n == "MILITIA" else n



static func short_reason(team: int, reason: String) -> String:
	var r: = reason
	var who: = name_of(team)
	if r.begins_with(who + " "):
		r = r.substr(who.length() + 1)
	for lead in ["has ", "have "]:
		if r.begins_with(lead):
			r = r.substr(lead.length())
	return r.to_upper()
