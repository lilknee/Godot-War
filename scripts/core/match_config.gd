class_name MatchConfig
extends RefCounted








































































enum Mode{SKIRMISH, CONQUEST, TRENCHES, OPERATION, RTS, RANGE, SIEGE, 
	SANDBOX, STUDIO, SURVIVAL, CAMPAIGN, ROYALE, HUNT}

const MODE_NAME: = ["SKIRMISH", "CONQUEST", "TRENCHES", "OPERATION", "RTS", 
	"EXPLOSION RANGE", "HOLD THE TOWN", "BATTLE SANDBOX", 
	"THUMBNAIL STUDIO", "SURVIVAL", "CAMPAIGN", "BATTLE ROYALE", "SEARCH AND DESTROY"]






var campaign_seed: = 0
var campaign_size: = 3
var campaign_battle: = 60
var campaign_speed: = 16.0





var campaign_band: = 100.8

var campaign_continue: = false



var campaign_opening: = false





var campaign_full_control: = false

var campaign_fog: = false



var campaign_fuel: = false




var campaign_half: = 0.0





var campaign_start: = "front"




var campaign_conquest: = false


var autumn: = false


var desert_map: = false



var desert_river: = false


var city_assault: = false



var soviet_city: = false



var industrial_town: = false




var capital: = false




var real_east: = false




var real_autumn: = false


var mapgen: = ""



var infantry: = false




var front_infantry: = false











const MODE_ALIAS: = {"SIEGE": Mode.SIEGE, "TOWN": Mode.SIEGE, 
	"RANGE": Mode.RANGE, "PHOTO": Mode.STUDIO, "THUMB": Mode.STUDIO, "ROYALE": Mode.ROYALE, 
	"HUNT": Mode.HUNT, "SND": Mode.HUNT, "DEFEND": Mode.HUNT}


















enum Style{PROTOTYPE, DESERT, GRASS, SNOW}

const STYLE_NAME: = ["PROTOTYPE", "DESERT RUINS", "GRASSLAND", "WINTER"]




































enum Layout{COUNTRY, CITY, RIVERS, FARMLAND, TOWNS, VILLAGES}

const LAYOUT_NAME: = ["COUNTRYSIDE", "CITY", "RIVERS", "FARMLAND", "TOWNS AND TRENCHES", 
	"VILLAGES"]








const FARM_HALF: = 736.0









const FARM_SIZES: = [280.0, 460.0, FARM_HALF]
const FARM_SIZE_NAME: = ["SMALL", "MEDIUM", "LARGE"]



const VILLAGE_SIZES: = [230.0, 300.0, 430.0]



const VILLAGE_LARGE_OLD: = 380.0











const COUNTRY_SIZES: = [1.0, 1.3, 1.6]
const COUNTRY_SIZE_NAME: = ["STANDARD", "LARGE", "HUGE"]




const VILLAGES_SIZES: = [300.0, 400.0, 500.0]










const RIVER_SCALE: = 2.0




var layout: int = Layout.COUNTRY


var farm_size: = FARM_SIZES.size() - 1

var village_size: = 1


var country_size: = 0

var villages_size: = 0








func is_city() -> bool:
	return layout == Layout.CITY and building_rate() > 0.0








func is_rivers() -> bool:
	return layout == Layout.RIVERS and building_rate() > 0.0




func is_villages() -> bool:
	return layout == Layout.VILLAGES and building_rate() > 0.0



func villages_half() -> float:
	return float(VILLAGES_SIZES[clampi(villages_size, 0, VILLAGES_SIZES.size() - 1)])






static func is_dressed(style_v: int) -> bool:
	return style_v == Style.DESERT or style_v == Style.GRASS\
	or style_v == Style.SNOW










const SCALES: = [21.0, 32.0, 46.0, 62.0, 84.0, 130.0, 260.0]
const SCALE_NAME: = ["SMALL", "MEDIUM", "LARGE", "HUGE", "VAST", "IMMENSE", 
	"COLOSSAL"]






const CONQUEST_MIN_SCALE: = 2



const TRENCH_MIN_SCALE: = 3





const OPERATION_MIN_SCALE: = 5

const CITY_MIN_SCALE: = 5
















const BATTLES: = [
	[1, 5, 0], 
	[2, 5, 0], 
	[4, 6, 2], 
	[8, 8, 4], 
	[16, 9, 5], 
	[25, 8, 6], 
]
const BATTLE_NAME: = ["PATROL", "SECTION", "PLATOON", "COMPANY", "BATTALION", 
	"MASSED ASSAULT"]





const MAX_SQUADS: = 25
const MAX_UNITS: = 12

var mode: int = Mode.SKIRMISH
var style: int = Style.DESERT
var scale_index: = 0
var teams: = 2
var squads_per_team: = 1
var units_per_squad: = 5
var map_seed: = 0




var flag_deal: = 0






var vehicles_per_team: = 1
const MAX_VEHICLES: = 4



var graphics: int = Quality.Preset.HIGH




var fps_cap: = 60



const FPS_CAPS: = [30, 60, 90, 120, 144, 165, 240, 0]





var vsync: = true
















var backdrop: = false


const BACKDROP_MAP_M: = 120.0



const BACKDROP_TOWN_M: = 130.0



var spectator: = false





var versus: = false











var drones: = true








var factions: Array = Faction.DEFAULT.duplicate()






func set_factions(ours: int, theirs: int) -> void :
	ours = clampi(ours, 0, Faction.NAME.size() - 1)
	theirs = clampi(theirs, 0, Faction.NAME.size() - 1)


	if third_side:
		if theirs == ours:
			theirs = (ours + 1) % Faction.NAME.size()

		factions = SEATS.armies(maxi(teams, 3), ours, theirs)
		return
	factions = [ours, theirs]


func faction_of(team: int) -> int:
	return Faction.of(factions, team)











var third_side: = false




func set_third(on: bool, army: = -1) -> void :
	var a: = faction_of(0)
	var b: = faction_of(1)
	third_side = on
	if not on:
		factions = [a, b]
		teams = 2
		return
	if b == a:
		b = (a + 1) % Faction.NAME.size()
	var c: = Faction.third_of(a, b)
	if army == b:
		b = c
		c = army
	factions = [a, b, c]
	teams = 3



func three_sided() -> bool:
	return third_side and teams >= 3 and factions.size() >= 3







var side_seats: = 0



var page_sides: = 0


var seat_fill: = true




func set_seats(sides: int, seats: int) -> void :
	var lay: Vector2i = SEATS.fit(sides, seats)
	var a: = faction_of(0)
	var b: = faction_of(1)
	teams = lay.x
	third_side = lay.x >= 3
	factions = SEATS.armies(lay.x, a, b)
	side_seats = lay.y



func seats_word() -> String:
	return String(SEATS.word(teams, side_seats)) if side_seats > 0 else ""



const SEATS: = preload("res://scripts/core/match_seats.gd")



var tickets: = 60






var supplies: = 240












var siege_town: = 0

var build_seconds: = 120
var wave_strength: = 2

const WAVE_NAME: = ["SKIRMISH LINE", "PROBING", "STANDARD", "HEAVY", "RELENTLESS"]

const WAVE_SCALE: = [0.5, 0.75, 1.0, 1.5, 2.1]





























var trench_defence: Array = []
var trench_attack: Array = []










var trench_attack_tanks: = 0
var trench_attack_apcs: = 0
var trench_attack_grads: = 0








var trench_attack_techs: = 0


















var trench_mounted: = true

















var trench_pressure: = 0.6

















var trench_defence_hulls: Array = []



static func zero_force() -> Array:
	var a: Array = []
	a.resize(SoldierClass.NAME.size())
	a.fill(0)
	return a





static func template_force(n: int) -> Array:
	var a: = zero_force()
	var t: = SoldierClass.SQUAD_TEMPLATE
	for i in maxi(n, 0):
		a[t[i % t.size()]] += 1
	return a






static func force_kinds(counts: Array) -> Array:
	var out: Array = []
	var left: Array = counts.duplicate()
	var any: = true
	while any:
		any = false
		for k in left.size():
			if int(left[k]) > 0:
				out.append(k)
				left[k] = int(left[k]) - 1
				any = true
	return out


func _force_or_template(chosen: Array, men: int) -> Array:
	if chosen.size() == SoldierClass.NAME.size():
		return chosen.duplicate()
	return template_force(men)



func defence_force() -> Array:
	return _force_or_template(trench_defence, squads_per_team * units_per_squad)



func attack_force() -> Array:
	return _force_or_template(trench_attack, units_per_squad)


func defence_men() -> int:
	var n: = 0
	for c in defence_force():
		n += int(c)
	return n


func attack_men() -> int:
	var n: = 0
	for c in attack_force():
		n += int(c)
	return n






func defence_hulls() -> Array:
	if trench_defence_hulls.size() == 3:
		return trench_defence_hulls.duplicate()
	var n: int = maxi(vehicles_per_team, 0)
	return [1 if n > 0 else 0, maxi(n - 1, 0), 0]


func defence_hull_count() -> int:
	var n: = 0
	for h in defence_hulls():
		n += maxi(int(h), 0)
	return n


func attack_hulls() -> int:
	return maxi(trench_attack_tanks, 0) + maxi(trench_attack_apcs, 0)\
	+ maxi(trench_attack_grads, 0) + maxi(trench_attack_techs, 0)








const PRESSURE_FLOOR: = 12.0

func build_seconds_for(base: float) -> float:
	return maxf(base * clampf(trench_pressure, 0.15, 3.0), PRESSURE_FLOOR)










func defence_squads() -> Array:
	var kinds: = force_kinds(defence_force())
	if kinds.is_empty():
		return []
	var n: int = clampi(squads_per_team, 1, kinds.size())
	var out: Array = []
	for _i in n:
		out.append([])
	for i in kinds.size():
		out[i % n].append(kinds[i])
	return out

















var sandbox_armies: Array = []












var sandbox_spawns: Array = []













var sandbox_stamp: = -1








var sandbox_poses: Array = []













var auto_battle: = false



var sandbox_ground: = -1



var sandbox_by_hand: Array = []
var sandbox_goals: Array = []



var sandbox_hold_mine: = false


var sandbox_hold_sides: Array = []




var survival_men: Array = []
var survival_hulls: Array = []


var royale_kinds: Array = []
var royale_looks: Array = []
var royale_side: = -1






var royale_rules: = true
var hunt_slots: Array = []
var hunt_me: = ""
var hunt_dice: = 0
var hunt_teams: = 2
var hunt_size: = 5




var defend_kind: = 0
var defend_rule: = 0
var defend_waves: = 10
var defend_towns: = 2




var defend_build: = 0
var defend_break: = 0
var defend_wave: = 0
var defend_strength: = 100
var defend_supply: = 100



static var lab_word: = ""




func mode_word() -> String:


	if lab_word != "":
		return lab_word
	if int(defend_kind) > 0 and mode == Mode.HUNT:
		return "DEFEND"
	return String(MODE_NAME[clampi(int(mode), 0, MODE_NAME.size() - 1)])











func map_stamp() -> int:
	return hash([map_seed, effective_scale(), style, layout, mode, teams])



func sandbox_army(team: int) -> Army:
	if team >= 0 and team < sandbox_armies.size()\
	and sandbox_armies[team] is Army:
		return sandbox_armies[team]
	return default_army()






func default_army() -> Army:
	var n: int = maxi(vehicles_per_team, 0)
	var a: = Army.template(soldiers_per_team(), squads_per_team, 
		1 if n > 0 else 0)
	a.hulls[1] = maxi(n - 1, 0)
	return a





func seed_armies() -> void :
	while sandbox_armies.size() < teams:
		sandbox_armies.append(default_army())



func sandbox_spawn(team: int) -> Vector3:
	if team < 0 or team >= sandbox_spawns.size():
		return Vector3.INF
	return sandbox_spawns[team]






func set_sandbox_spawn(team: int, at: Vector3) -> void :
	while sandbox_spawns.size() <= team:
		sandbox_spawns.append(Vector3.INF)
	sandbox_spawns[team] = at
	sandbox_stamp = map_stamp()



func sandbox_pose(team: int) -> Array:
	if team < 0 or team >= sandbox_poses.size() or not (sandbox_poses[team] is Array):
		return []
	return sandbox_poses[team]



func sandbox_stale() -> bool:
	return sandbox_stamp != -1 and sandbox_stamp != map_stamp()








func forget_sandbox_spawns() -> void :
	sandbox_spawns.clear()
	sandbox_poses.clear()
	sandbox_by_hand.clear()
	sandbox_goals.clear()
	sandbox_stamp = -1




func sandbox_placed() -> bool:
	if sandbox_stamp != -1 and sandbox_stamp != map_stamp():
		return false
	for t in teams:
		if sandbox_spawn(t) == Vector3.INF:
			return false
	return true







































var rts_supply: = 735 if UserArgs.args.has("--oldstartsupply") else 840












var rts_squads: = 1
var rts_squad_size: = 8













var rts_spacing: = 0.6


















var rts_fog: = true



var black_fog: = false






enum RtsRules{LEGACY, CONQUEST}
var rts_rules: = RtsRules.LEGACY

var rts_tickets: = 0



var tutorial: = false





























var rts_delivery: = 18.0



























var rts_enemy_general: int = CommanderPersonality.Kind.CREATIVE
var rts_ally_general: int = CommanderPersonality.Kind.CREATIVE




var ai_general: = "default"



var ai_supply: = 100




func general_for(team: int) -> int:
	return rts_ally_general if team == 0 else rts_enemy_general







var reinforce_cooldown: = 45.0

















var fog: = false
var operation_minutes: = 30.0








var op_tickets: = 150


var reinforce_enabled: = true










var credits: = UNLIMITED_CREDITS





const UNLIMITED_CREDITS: = 9999999
const CREDIT_STEPS: = [300, 450, 600, 700, 900, 1200, 1600, 2200, 
	UNLIMITED_CREDITS]













var op_mirror_force: = true





var loadout: Loadout = null



func player_loadout() -> Loadout:
	var l: Loadout = loadout if loadout != null else Loadout.standard(credits)
	return _with_grads(l)
















var op_grads: = -1













var op_hinds: = -1


func _with_grads(l: Loadout) -> Loadout:
	if op_grads < 0:
		return l



	var out: = l.duplicate_loadout()
	out.grads = maxi(op_grads, 0)
	return out




























var bench_hulls: Array[int] = []
var op_enemy_armour: = -1


















var op_enemy_tanks: = MAX_OP_ARMOUR




const MAX_OP_ARMOUR: = 8










var op_enemy_build: = true






func ai_loadout() -> Loadout:



	var l: Loadout = loadout.duplicate_loadout()\
	if op_mirror_force and loadout != null else Loadout.ai(credits)
	if op_enemy_armour >= 0:
		var n: = clampi(op_enemy_armour, 0, MAX_OP_ARMOUR)
		l.tanks = clampi(op_enemy_tanks, 0, n)
		l.apcs = n - l.tanks
	return _with_grads(l)


func wave_scale() -> float:
	return WAVE_SCALE[clampi(wave_strength, 0, WAVE_SCALE.size() - 1)]


func wave_label() -> String:
	return WAVE_NAME[clampi(wave_strength, 0, WAVE_NAME.size() - 1)]




















func scale_m() -> float:



	if backdrop:
		return BACKDROP_MAP_M

	if is_farmland():
		return farm_half()

	if is_villages():
		return villages_half()
	var m: float = SCALES[effective_scale()]
	if layout == Layout.RIVERS and building_rate() > 0.0:







		return minf(m * RIVER_SCALE, SCALES[SCALES.size() - 1])\
		* float(COUNTRY_SIZES[clampi(country_size, 0, COUNTRY_SIZES.size() - 1)])
	if layout == Layout.COUNTRY and building_rate() > 0.0:















		m = minf(m * maxf(RtsSettings.i().map_sprawl, 1.0), 
			SCALES[SCALES.size() - 1])


		m *= float(COUNTRY_SIZES[clampi(country_size, 0, COUNTRY_SIZES.size() - 1)])
	return m






func town_scale_m() -> float:



	if backdrop:
		return BACKDROP_TOWN_M

	if is_farmland():
		return farm_half()

	if is_villages():
		return villages_half()
	return float(SCALES[effective_scale()])








func is_farmland() -> bool:
	return (layout == Layout.FARMLAND or layout == Layout.TOWNS) and building_rate() > 0.0




func is_village() -> bool:
	return layout == Layout.TOWNS and building_rate() > 0.0




func farm_half() -> float:
	if campaign_half > 0.0 and (mode == Mode.CAMPAIGN or FrontStage.front != null):
		return campaign_half
	if layout == Layout.TOWNS:
		var i: = clampi(village_size, 0, VILLAGE_SIZES.size() - 1)
		if i == VILLAGE_SIZES.size() - 1 and VillagePlan.old_layout:
			return VILLAGE_LARGE_OLD
		return float(VILLAGE_SIZES[i])
	return float(FARM_SIZES[clampi(farm_size, 0, FARM_SIZES.size() - 1)])


func scale_label() -> String:
	if is_village():
		return FARM_SIZE_NAME[clampi(village_size, 0, FARM_SIZE_NAME.size() - 1)]
	if is_farmland():
		return FARM_SIZE_NAME[clampi(farm_size, 0, FARM_SIZE_NAME.size() - 1)]
	if is_villages():
		return COUNTRY_SIZE_NAME[clampi(villages_size, 0, COUNTRY_SIZE_NAME.size() - 1)]
	if layout == Layout.COUNTRY and country_size > 0:
		return "%s %s" % [SCALE_NAME[effective_scale()], 
			COUNTRY_SIZE_NAME[clampi(country_size, 0, COUNTRY_SIZE_NAME.size() - 1)]]
	return SCALE_NAME[effective_scale()]














func is_wave_defence() -> bool:
	return mode == Mode.TRENCHES or mode == Mode.SIEGE




func survival_map() -> void :
	layout = Layout.TOWNS
	style = Style.SNOW
	village_size = 1
	teams = 2
	spectator = false





func is_rts_like() -> bool:
	return mode == Mode.RTS or mode == Mode.SURVIVAL






func has_supply_economy() -> bool:
	return mode == Mode.RTS or mode == Mode.CAMPAIGN


func effective_scale() -> int:
	var i: = clampi(scale_index, 0, SCALES.size() - 1)
	if mode == Mode.CONQUEST:
		i = maxi(i, CONQUEST_MIN_SCALE)
	elif mode == Mode.TRENCHES:
		i = maxi(i, TRENCH_MIN_SCALE)
	elif mode == Mode.SIEGE:




		i = maxi(i, OPERATION_MIN_SCALE)
	elif mode == Mode.OPERATION or is_rts_like() or mode == Mode.SANDBOX\
	or mode == Mode.STUDIO or mode == Mode.HUNT:





		i = maxi(i, OPERATION_MIN_SCALE)






	if layout == Layout.CITY and building_rate() > 0.0:
		i = maxi(i, CITY_MIN_SCALE)
	return i


























func flag_count() -> int:
	if mode == Mode.OPERATION or is_rts_like():
		return 3
	if mode != Mode.CONQUEST:
		return 0
	return clampi(3 + int(floor((effective_scale() - CONQUEST_MIN_SCALE) * 1.0)), 3, 5)




func building_rate() -> float:




	if backdrop:
		return 0.68
	if mode == Mode.ROYALE:
		return 0.85





	if mode == Mode.SIEGE:
		return 0.68













	if mode == Mode.OPERATION or is_rts_like() or mode == Mode.SANDBOX\
	or mode == Mode.STUDIO or mode == Mode.CAMPAIGN or mode == Mode.HUNT:






		return 0.62 if layout == Layout.CITY else 0.55






	if mode == Mode.CONQUEST and layout == Layout.CITY:
		return 0.58
	return 0.0


func soldiers_per_team() -> int:
	return squads_per_team * units_per_squad





func total_soldiers() -> int:
	return soldiers_per_team() * teams





func set_battle(i: int) -> void :
	var b: Array = BATTLES[clampi(i, 0, BATTLES.size() - 1)]
	squads_per_team = b[0]
	units_per_squad = b[1]
	scale_index = maxi(scale_index, b[2])





func battle_index() -> int:
	for i in BATTLES.size():
		if BATTLES[i][0] == squads_per_team and BATTLES[i][1] == units_per_squad:
			return i
	return -1


func duplicate_config() -> MatchConfig:
	var c: = MatchConfig.new()
	c.mode = mode
	c.style = style
	c.autumn = autumn
	c.desert_map = desert_map
	c.desert_river = desert_river
	c.city_assault = city_assault
	c.soviet_city = soviet_city
	c.industrial_town = industrial_town
	c.capital = capital
	c.real_east = real_east
	c.real_autumn = real_autumn


	c.mapgen = mapgen
	c.infantry = infantry
	c.front_infantry = front_infantry
	c.layout = layout
	c.farm_size = farm_size
	c.village_size = village_size
	c.country_size = country_size
	c.villages_size = villages_size
	c.scale_index = scale_index
	c.teams = teams
	c.squads_per_team = squads_per_team
	c.units_per_squad = units_per_squad
	c.map_seed = map_seed
	c.flag_deal = flag_deal
	c.vehicles_per_team = vehicles_per_team
	c.bench_hulls = bench_hulls.duplicate()
	c.op_enemy_armour = op_enemy_armour
	c.op_enemy_tanks = op_enemy_tanks
	c.op_enemy_build = op_enemy_build
	c.op_grads = op_grads
	c.op_hinds = op_hinds
	c.graphics = graphics
	c.fps_cap = fps_cap
	c.vsync = vsync
	c.spectator = spectator
	c.drones = drones
	c.factions = factions.duplicate()
	c.third_side = third_side
	c.side_seats = side_seats
	c.seat_fill = seat_fill
	c.page_sides = page_sides
	c.tickets = tickets
	c.supplies = supplies
	c.build_seconds = build_seconds
	c.siege_town = siege_town
	c.wave_strength = wave_strength



	c.trench_defence = trench_defence.duplicate()
	c.trench_attack = trench_attack.duplicate()
	c.trench_attack_tanks = trench_attack_tanks
	c.trench_attack_apcs = trench_attack_apcs
	c.trench_attack_grads = trench_attack_grads
	c.trench_attack_techs = trench_attack_techs
	c.trench_mounted = trench_mounted
	c.trench_pressure = trench_pressure
	c.trench_defence_hulls = trench_defence_hulls.duplicate()






	c.sandbox_armies = []
	for a in sandbox_armies:
		c.sandbox_armies.append((a as Army).duplicate_army() if a is Army else null)
	c.sandbox_spawns = sandbox_spawns.duplicate()
	c.sandbox_poses = sandbox_poses.duplicate(true)
	c.sandbox_stamp = sandbox_stamp
	c.auto_battle = auto_battle
	c.sandbox_ground = sandbox_ground
	c.royale_rules = royale_rules
	c.sandbox_by_hand = sandbox_by_hand.duplicate()
	c.sandbox_goals = sandbox_goals.duplicate(true)
	c.sandbox_hold_mine = sandbox_hold_mine
	c.sandbox_hold_sides = sandbox_hold_sides.duplicate()
	c.survival_men = survival_men.duplicate()
	c.survival_hulls = survival_hulls.duplicate()
	c.royale_kinds = royale_kinds.duplicate()
	c.royale_looks = royale_looks.duplicate()
	c.royale_side = royale_side
	c.reinforce_cooldown = reinforce_cooldown
	c.fog = fog




	c.rts_supply = rts_supply
	c.rts_squads = rts_squads
	c.rts_squad_size = rts_squad_size
	c.rts_spacing = rts_spacing
	c.rts_delivery = rts_delivery
	c.rts_fog = rts_fog
	c.black_fog = black_fog
	c.rts_rules = rts_rules
	c.rts_tickets = rts_tickets
	c.tutorial = tutorial
	c.campaign_conquest = campaign_conquest
	c.rts_enemy_general = rts_enemy_general
	c.rts_ally_general = rts_ally_general
	c.ai_general = ai_general
	c.ai_supply = ai_supply
	c.operation_minutes = operation_minutes
	c.op_tickets = op_tickets
	c.reinforce_enabled = reinforce_enabled
	c.credits = credits
	c.op_mirror_force = op_mirror_force


	c.loadout = loadout.duplicate_loadout() if loadout != null else null
	return c
