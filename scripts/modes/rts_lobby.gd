class_name RtsLobby
extends RefCounted























const AI_GENERAL_PICK: = preload("res://scripts/logistics/ai_general_pick.gd")

const AI_SUPPLY: = preload("res://scripts/logistics/ai_supply.gd")

static var enabled: bool = not UserArgs.args.has("--nortslobby")

const WORD: = "SKIRMISH RTS"

const KEY_GROUND: = "sground"
const KEY_SIZE: = "ssize"
const KEY_ARMIES: = "sarmies"

const KEY_RULES: = "srules"
const KEY_TICKETS: = "stickets"

const KEY_GEN: = "sgen"


const KEY_IGEN: = "igen"


const KEY_THREE: = "sthree"


const THREE_SEATS: Array[String] = ["w1", "w2", "e1", "e2", "x1"]

const THREE_NAMES: = ["WEST", "EAST", "REBELS"]
const THREE_ARMIES: = [Faction.Kind.BLUE, Faction.Kind.RED, Faction.Kind.REBELS]






const KEY_LAYOUT: = "slay"
const KEY_FILL: = "sfill"




static func layout(lb) -> Vector2i:
	if not enabled or lb == null or not MatchSeats.on:
		return MatchSeats.FIRST
	var raw: = String(lb.rts_data(KEY_LAYOUT))
	if raw == "":
		return Vector2i(3, 1) if String(lb.rts_data(KEY_THREE)) == "1" and Game.three_sides_on else MatchSeats.FIRST
	var lay: = MatchSeats.from_text(raw)
	if lay.x >= 3 and not Game.three_sides_on:
		return MatchSeats.FIRST
	return lay




static func fill(lb) -> bool:
	if not MatchSeats.allies_on:
		return false
	var raw: = String(lb.rts_data(KEY_FILL)) if lb != null else ""
	if raw == "1" or raw == "0":
		return raw == "1"
	return layout(lb) != MatchSeats.FIRST





static func fill_matters(lb) -> bool:
	return MatchSeats.allies_on and layout(lb).y >= 2





static func step_layout(lb) -> void :
	var nx: = MatchSeats.next(layout(lb))
	if nx.x >= 3 and not Game.three_sides_on:
		nx = MatchSeats.FIRST
	set_layout(lb, nx)


static func set_layout(lb, lay: Vector2i) -> void :
	if not lb.i_am_owner():
		return
	lb.set_rts_data(KEY_FILL, "")
	lb.set_rts_data(KEY_THREE, "")
	lb.set_rts_data(KEY_LAYOUT, MatchSeats.to_text(lay))
	lb.fit_members()
	lb._arbitrate()


static func step_fill(lb) -> void :
	lb.set_rts_data(KEY_FILL, "0" if fill(lb) else "1")
	lb._arbitrate()



static func three(lb) -> bool:
	return enabled and Game.three_sides_on and lb != null and layout(lb).x >= 3



static func step_three(lb) -> void :
	set_layout(lb, MatchSeats.FIRST if three(lb) else Vector2i(3, 1))




static func book(lb) -> Dictionary:
	var lay: = layout(lb)
	var people: = {}
	for seat: String in MatchSeats.seats(lay.x, lay.y):
		if int(lb.seats.get(seat, 0)) != 0:
			people[seat] = true
	return MatchSeats.book(lay.x, lay.y, people, fill(lb))




static func side_word(lb, side: int) -> String:
	var lay: = layout(lb)
	if lay.x <= 2:
		return "WEST" if side == 0 else "EAST"
	var a: = armies(lb)
	var f: = int(a[clampi(side, 0, a.size() - 1)])
	var again: = false
	for u in side:
		again = again or int(a[u]) == f
	var plain: Array = ["WEST", "EAST", "REBELS"]
	var second: Array = ["WEST II", "EAST II", "MILITIA"]
	return String(second[f] if again else plain[f])



static func ground(lb) -> int:
	var g: = SandboxGround.from_id(String(lb.rts_data(KEY_GROUND)))
	if g == SandboxGround.Ground.GENERATED and SandboxGround.offered(g):
		return g
	if g < 0 or not SandboxGround.offered(g):
		var shown: Array = SandboxGround.shown()
		return int(shown[0]) if not shown.is_empty() else SandboxGround.Ground.TOWNS
	return g



static func size(lb) -> int:
	var g: = ground(lb)
	var names: Array = SandboxGround.sizes(g)
	if names.is_empty():
		return 0
	var raw: = String(lb.rts_data(KEY_SIZE))
	return clampi(int(raw) if raw != "" else SandboxGround.first_size(g), 0, names.size() - 1)




static func armies(lb) -> Array:
	if three(lb):

		return MatchSeats.armies(layout(lb).x, Faction.Kind.BLUE, Faction.Kind.RED)
	var raw: = String(lb.rts_data(KEY_ARMIES)).split(",")
	var out: Array = Faction.DEFAULT.duplicate()
	if raw.size() == 2:
		for k in 2:
			out[k] = clampi(int(raw[k]), 0, Faction.NAME.size() - 1)
	return out




static func rules(lb) -> int:
	if RtsConquest.off:
		return MatchConfig.RtsRules.LEGACY

	if infantry(lb):
		return MatchConfig.RtsRules.CONQUEST
	return MatchConfig.RtsRules.LEGACY if String(lb.rts_data(KEY_RULES)) == "legacy"\
	else MatchConfig.RtsRules.CONQUEST



static func tickets(lb) -> int:
	var raw: = String(lb.rts_data(KEY_TICKETS))
	return maxi(int(raw), 0) if raw != "" else 0


static func step_rules(lb) -> void :
	lb.set_rts_data(KEY_RULES, "legacy" if rules(lb) == MatchConfig.RtsRules.CONQUEST else "conquest")


static func step_tickets(lb) -> void :
	var row: Array = TesterMenu.TICKET_ROW
	var i: = row.find(tickets(lb))
	lb.set_rts_data(KEY_TICKETS, str(int(row[(i + 1) % row.size()])))



static func grounds() -> Array:
	var out: Array = SandboxGround.shown()
	if SandboxGround.offered(SandboxGround.Ground.GENERATED):
		out.append(SandboxGround.Ground.GENERATED)
	return out




static func gen(lb) -> MapGen.Settings:

	if infantry(lb):
		return igen(lb)
	var s: = MapGen.from_code(String(lb.rts_data(KEY_GEN)))
	return s if s != null and not s.urban else null


static func set_gen(lb, s: MapGen.Settings) -> void :
	lb.set_rts_data(KEY_IGEN if s.urban else KEY_GEN, s.code())



static func infantry(lb) -> bool:
	return lb != null and InfantryMode.enabled and String(lb.map_word()) == InfantryMode.WORD



static func igen(lb) -> MapGen.Settings:
	var s: = MapGen.from_code(String(lb.rts_data(KEY_IGEN))) if lb != null else null
	return s if s != null and s.urban else null



static func step_ground(lb) -> void :
	var shown: Array = grounds()
	if shown.is_empty():
		return
	var i: = shown.find(ground(lb))
	var nx: int = shown[(i + 1) % shown.size()]
	lb.set_rts_data(KEY_GROUND, SandboxGround.id_of(nx))
	lb.set_rts_data(KEY_SIZE, str(SandboxGround.first_size(nx)))

	if nx == SandboxGround.Ground.GENERATED and gen(lb) == null:
		MapGenPreview.roll(lb, MapGen.default_settings())



static func step_size(lb) -> void :
	var names: Array = SandboxGround.sizes(ground(lb))
	if names.is_empty():
		return
	lb.set_rts_data(KEY_SIZE, str((size(lb) + 1) % names.size()))



static func step_army(lb, side: int) -> void :
	var a: = armies(lb)
	var k: = clampi(side, 0, 1)
	a[k] = (int(a[k]) + 1) % Faction.NAME.size()
	lb.set_rts_data(KEY_ARMIES, "%d,%d" % [int(a[0]), int(a[1])])



static func ground_word(lb) -> String:

	if infantry(lb):
		var ig: = igen(lb)
		return InfantryMode.CITY_WORD + (("   " + ig.summary()) if ig != null else "")
	var g: = ground(lb)
	if g == SandboxGround.Ground.GENERATED:
		var gs: = gen(lb)
		return String(SandboxGround.NAME[g]) + (("   " + gs.summary()) if gs != null else "")
	var sz: = SandboxGround.size_words(g, size(lb))
	return String(SandboxGround.NAME[g]) + (("   " + sz) if sz != "" else "")



static func rows(lb) -> Array:
	var a: = armies(lb)
	var out: Array = [
		["GROUND   ·   %s" % ground_word(lb), func() -> void : step_ground(lb)], 
	]

	if infantry(lb):
		out.clear()

	if not three(lb):
		out.append(["WEST   ·   %s" % String(Faction.NAME[int(a[0])]), func() -> void : step_army(lb, 0)])
		out.append(["EAST   ·   %s" % String(Faction.NAME[int(a[1])]), func() -> void : step_army(lb, 1)])

	if not RtsConquest.off:

		out.append(["MODE   ·   %s" % TesterMenu.mode_value(rules(lb)), ( func() -> void : step_rules(lb)) if not infantry(lb)
			else Callable()])
		if rules(lb) == MatchConfig.RtsRules.CONQUEST:
			out.append(["TICKETS   ·   %s" % TesterMenu.tickets_value(tickets(lb)), func() -> void : step_tickets(lb)])


	if MatchSeats.on:
		var lay: = layout(lb)
		out.append(["TEAMS   ·   %s" % MatchSeats.word(lay.x, lay.y), func() -> void : step_layout(lb)])
		if fill_matters(lb):
			out.append(["EMPTY SEATS   ·   %s" % ("AI" if fill(lb) else "LEFT EMPTY"), func() -> void : step_fill(lb)])
	elif Game.three_sides_on:
		out.append(["SIDES   ·   %s" % ("THREE" if three(lb) else "TWO"), func() -> void : step_three(lb)])
	return out



static func summary(lb) -> String:
	var a: = armies(lb)
	var mode: = ("   ·   CONQUEST") if rules(lb) == MatchConfig.RtsRules.CONQUEST else ""
	var lay: = layout(lb)
	var teams: = ("   ·   " + MatchSeats.word(lay.x, lay.y)) if lay != MatchSeats.FIRST else ""
	if lay.x > 3:
		return "%s   ·   %d sides, every one against the rest%s%s" % [ground_word(lb), lay.x, teams, mode]
	if three(lb):
		return "%s   ·   %s, %s and %s, three sides%s%s" % [ground_word(lb), String(Faction.NAME[int(a[0])]), 
			String(Faction.NAME[int(a[1])]), String(Faction.NAME[int(a[2])]), teams, mode]
	return "%s   ·   %s against %s%s%s" % [ground_word(lb), String(Faction.NAME[int(a[0])]), 
		String(Faction.NAME[int(a[1])]), teams, mode]






static func begin_lobby(g: Game, lb, versus: bool) -> void :
	var c: = MatchConfig.new()
	c.mode = MatchConfig.Mode.RTS
	c.versus = versus
	c.spectator = false

	if ground(lb) == SandboxGround.Ground.GENERATED and gen(lb) != null:
		c.mapgen = gen(lb).code()
	SandboxGround.configure(c, ground(lb), size(lb))

	if infantry(lb):
		var ig: = igen(lb)
		if ig == null:
			ig = SandboxGround.MAP_DOOR.fresh(InfantryMode.first_settings())
		c.infantry = true
		c.mapgen = ig.code()
		SandboxGround.configure(c, SandboxGround.Ground.GENERATED, 0)
	c.factions = armies(lb)

	if three(lb):
		c.third_side = true
		c.teams = layout(lb).x


	if MatchSeats.on and (layout(lb) != MatchSeats.FIRST or fill(lb)):
		c.side_seats = layout(lb).y
		c.seat_fill = fill(lb)

	c.rts_rules = rules(lb)
	c.rts_tickets = tickets(lb)

	c.rts_fog = lb.fog()

	c.black_fog = lb.black()

	c.ai_general = AI_GENERAL_PICK.of_lobby(lb)

	c.ai_supply = AI_SUPPLY.of_lobby(lb)

	c.map_seed = randi() % 1000000
	c.graphics = clampi(g.cfg.graphics, TesterMenu.FIRST_PRESET, TesterMenu.LAST_PRESET)
	c.fps_cap = g.cfg.fps_cap

	c.drones = preload("res://scripts/core/lobby_host.gd").drones(lb, g.cfg.drones)
	print("[net] SKIRMISH RTS from the lobby: %s, fog %s, %s" % [summary(lb), NetLobby.FOG_WORDS[lb.fog_level()], 
		"PvP" if versus else "CO-OP"])
	if g.tester_menu != null:
		g.tester_menu.queue_free()
		g.tester_menu = null
	_begin_with_plate(g, c)




static func _begin_with_plate(g: Game, c: MatchConfig) -> void :
	g._menu_backdrop = false
	if g.hud != null:
		g.hud.ui_on = true
	var loading = g._show_loading("building the front -- this takes longer ..."
		if SandboxGround.is_front(int(c.sandbox_ground)) else "building the mission ...")
	await g.get_tree().process_frame
	await g.get_tree().process_frame

	await LoadSlices.build(g, c)
	await g._settle_first_frames()
	if is_instance_valid(loading):
		loading.queue_free()
	g._open_pause_menu()
