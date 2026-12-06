class_name Facility
extends Node3D





































































enum Kind{BARRACKS, FACTORY, RESEARCH, HELIPAD, MEDIC_TENT, DOCKS, SILO}

const KIND_NAME: = ["BARRACKS", "FACTORY", "RESEARCH", "HELIPAD", "MEDIC TENT", "DOCKS", 
	"MISSILE SILO"]
























const COST: = [170.0, 340.0, 260.0, 300.0, 160.0, 380.0, 500.0]






static func cost(k: int) -> float:
	match k:
		Kind.BARRACKS:
			return RtsSettings.cost(CommandLayer.Tool.BARRACKS)
		Kind.FACTORY:
			return RtsSettings.cost(CommandLayer.Tool.FACTORY)
		Kind.RESEARCH:
			return RtsSettings.cost(CommandLayer.Tool.RESEARCH)
		Kind.HELIPAD:
			return RtsSettings.cost(CommandLayer.Tool.HELIPAD)
		Kind.MEDIC_TENT:
			return RtsSettings.cost(CommandLayer.Tool.MEDIC_TENT)
		Kind.DOCKS:
			return RtsSettings.cost(CommandLayer.Tool.DOCKS)
		Kind.SILO:
			return RtsSettings.cost(CommandLayer.Tool.SILO)
	return 0.0













const PAD: = [13.0, 17.0, 14.0, 22.0, 12.0, 30.0, 22.0]








const SETTLE_WEIGHT: = [0.86, 1.0, 0.78, 0.34, 0.72, 0.8, 0.9]







const PAD_CELLS: = [4, 6, 4, 6, 3, 9, 8]


const BUILD_SPEED: = 5.0



const BUILD_CREW: = 6
const BUILD_CALL: = 40.0


const GROW_MIN: = 0.02







const NEAR_BASE: = 46.0

const MAX_HP: = 700.0


static func max_hp() -> float:
	return RtsSettings.i().facility_hp



































const CYCLE: = [6.4, 15.4, 0.0, 21.7, 8.0, 20.0, 40.0]



const UNIT_COST: = [34.0, 150.0, 0.0, 265.0, 30.0, 150.0, 0.0]



const MEDICS_PER_TENT: = 3







static func unit_cost(k: int) -> float:
	match k:
		Kind.BARRACKS:
			return RtsSettings.cost(CommandLayer.Tool.RIFLEMAN)
		Kind.FACTORY:
			return RtsSettings.cost(CommandLayer.Tool.APC)
		Kind.HELIPAD:
			return RtsSettings.cost(CommandLayer.Tool.HIND)
		Kind.MEDIC_TENT:
			return RtsSettings.cost(CommandLayer.Tool.MEDEVAC)
		Kind.DOCKS:
			return UNIT_COST[Kind.DOCKS]
		_:
			return 0.0






func cycle_time() -> float:
	var base: float = float(net.cycle_of(team, kind))\
	if net != null and net.has_method(&"cycle_of") else float(CYCLE[kind])


	if kind == Kind.BARRACKS and not queue.is_empty():
		base *= SQUAD_CARDS.cycle_factor(int(queue.front()))
	return base






func _own_unit_men() -> int:
	match kind:
		Kind.BARRACKS:
			return SupplyNet.men_for(kind, SoldierClass.Kind.RIFLEMAN)
		Kind.FACTORY:
			return SupplyNet.men_for(kind, Vehicle.Kind.APC)
		Kind.HELIPAD:
			return SupplyNet.men_for(kind, Vehicle.Kind.HIND)
		Kind.MEDIC_TENT:
			return SupplyNet.men_for(kind, SoldierClass.Kind.MEDEVAC)
	return 0


func _own_unit_cost() -> float:
	var t: = -1
	match kind:
		Kind.BARRACKS:
			t = CommandLayer.Tool.RIFLEMAN
		Kind.FACTORY:
			t = CommandLayer.Tool.APC
		Kind.HELIPAD:
			t = CommandLayer.Tool.HIND
		Kind.MEDIC_TENT:
			t = CommandLayer.Tool.MEDEVAC
	if t >= 0 and net != null and net.has_method(&"unit_price"):
		return float(net.unit_price(team, t))
	return unit_cost(kind)




























const PORTAL_W: = 7.6
const PORTAL_H: = 5.4
const PORTAL_X: = 0.0
const DOOR_X: = PORTAL_X
const DOOR_LEAD: = 6.0
const DOOR_HOLD: = 5.0







const DOOR_SWING: = deg_to_rad(112.0)
const DOOR_RATE: = deg_to_rad(27.0)




const RESEARCH_DISH_R: = 2.75
const RESEARCH_DISH_YAW_RATE: = deg_to_rad(9.0)
const RESEARCH_DISH_TILT: = deg_to_rad(-57.0)

signal finished(who: Facility)






signal produced(who: Facility, kind: int, unit: int)

var game: Node = null
var net: Node = null
var team: = 0


var force: = -1
var kind: int = Kind.BARRACKS
var hp: = max_hp()
var built: = false

var _footprint: = Rect2()
var _footprint_kept: = false

var pad_cells: Array[Vector2i] = []
var pad_left: = 0

var _cycle_t: = 0.0


var _clock_on: = false











var queue: Array[int] = []





var queue_paid: = PackedVector2Array()


var last_paid: = Vector2(-1.0, -1.0)



var queue_force: = PackedInt32Array()
var last_force: = -1
var cancel_force: = -1






var auto: = true

static var campaign_door_only: bool = not UserArgs.args.has("--oldcampaignauto")










var rally: = Vector3.INF:
	set(v):
		if v == Vector3.INF:
			rally_seq = 0
		elif v != rally:
			_rally_clock += 1
			rally_seq = _rally_clock
		rally = v
var rally_sent: = 0

var rally_seq: = 0
static var _rally_clock: = 0

var _boxes: Array = []
var _site: Node3D = null


var site_cell: = Vector2i(-9999, -9999)


var _growing: = false
var _structure: Node3D = null
var _factory_visual: RefCounted = null
var _barracks_visual: RefCounted = null
var _research_visual: RefCounted = null
var _medic_visual: MedicTentVisual = null

var _docks: DocksVisual = null


var _silo_visual: RefCounted = null
var silo: RefCounted = null
const SILO_VISUAL: = preload("res://scripts/logistics/silo_visual.gd")
const HULL_KEEP_OUT: = preload("res://scripts/vehicles/hull_keep_out.gd")
const NUKE_SILO: = preload("res://scripts/logistics/nuke_silo.gd")

const SQUAD_CARDS: = preload("res://scripts/logistics/squad_cards.gd")

var medic_tent: MedicTent = null
var _rng: = RandomNumberGenerator.new()











var _door: Node3D = null



var _door_leaves: Array[Node3D] = []
var _fans: Array[Node3D] = []
var _turbines: Array[Node3D] = []
var _dishes: Array[Node3D] = []
var _radar_tilt: Node3D = null

var _windsock: Node3D = null
var _radar_time: = 0.0
var _stacks: Array[GPUParticles3D] = []


var _door_t: = 0.0
var _door_want: = false

var _door_hold: = 0.0
var _departures: Array[WeakRef] = []


func setup(g: Node, n: Node, in_team: int, in_kind: int, at: Vector3) -> void :
	game = g
	net = n
	team = in_team
	kind = in_kind
	if Net.role != Net.Role.OFF or ReplayRec.solo:
		NetWorks.born(g, self)

	global_position = Vector3(at.x, SupplyNet.ground_y(at), at.z)







	var human: bool = in_team == 0 and g != null and g.cfg != null and not g.cfg.spectator
	if g != null and g.has_method("human_team"):
		human = bool(g.human_team(in_team))
	auto = not human







	if auto and campaign_door_only and g != null and g.get("campaign") != null\
	and in_kind != Kind.MEDIC_TENT and in_kind != Kind.SILO:
		auto = false
	_rng.seed = hash(Vector2(at.x, at.z)) ^ (in_kind * 7919)
	if in_kind == Kind.DOCKS:



		var site: = DocksVisual.site_for(g, at)
		if site.has("at"):
			global_position = site.at
			rotation.y = float(site.yaw)
			host = host_for(g, DocksVisual.land_anchor(site), in_team, DocksVisual.NEAR_BASE)
	_footprint = footprint_rect()
	_footprint_kept = true
	_build_site()
	_stake()











static func shed_ground(at: Vector3, kind: int) -> Rect2:
	var h: float = PAD[kind] * 0.5 + 1.2
	return Rect2(at.x - h, at.z - h, h * 2.0, h * 2.0 + 8.0)









static var hunt_tent_on: = not UserArgs.args.has("--oldhunttent")


static func stands_alone(kind: int) -> bool:
	if RoyaleRules.on and kind == Kind.MEDIC_TENT:
		return true
	return hunt_tent_on and kind == Kind.MEDIC_TENT and Hunt.on











static var shed_ground_on: bool = not UserArgs.args.has("--oldshedground")



static func shed_ground_error(g: Node, at: Vector3, kind: int) -> String:
	var foot: = Rect2(at.x - PAD[kind] * 0.5, at.z - PAD[kind] * 0.5, PAD[kind], PAD[kind])
	var arena = g.get("arena")
	if arena != null:
		for building in arena.buildings:
			if not building.fallen and (building.rect as Rect2).grow(1.0).intersects(foot):
				return "ON A BUILDING"
	var net = g.get("supply")
	if net == null:
		return ""
	if SupplyNet.trench_rule_on and net._on_trench(foot.grow(1.0)):
		return "ON A TRENCH"
	for f in net.fobs:
		if is_instance_valid(f) and f.hp > 0.0 and (f as Fob).traffic_rect().grow(1.0).intersects(foot):
			return "ON A BASE"
	return ""


static func placement_error(g: Node, at: Vector3, team: int, kind: int) -> String:
	var net = g.supply
	if net == null:
		return "NO SUPPLY NET"


	if kind == Kind.DOCKS:
		return DocksVisual.placement_error(g, at, team)


	if kind == Kind.HELIPAD and not net.tech_open(team):
		return "NEEDS RESEARCH"

	if kind == Kind.SILO and not net.tech_open(team):
		return "NEEDS RESEARCH"

	if kind == Kind.SILO and not NukeStrike.offered():
		return "NOT IN THIS MATCH"
	var half: float = g.arena.half - 8.0
	if absf(at.x) > half or absf(at.z) > half:
		return "OFF MAP"



	if Terraces.on:
		if kind == Kind.HELIPAD and SupplyNet.ground_y(at) > 0.1:
			return "NOT ON A HILL"
		var rock_why: = SupplyNet.rock_error(at, shed_ground(at, kind))
		if rock_why != "":
			return rock_why

	if shed_ground_on:
		var ground_why: = shed_ground_error(g, at, kind)
		if ground_why != "":
			return ground_why
	if not net.off_supply_road(at, SupplyNet.ROAD_CLEAR + PAD[kind] * 0.5):
		return SupplyNet.road_words()
	var point_why: = CapturePoints.ground_error(g, at, PAD[kind] * 0.5)
	if point_why != "":
		return point_why




	var own_f: int = net.ally_force(team)
	var host: = host_for(g, at, team, NEAR_BASE, own_f)
	if host == null and own_f >= 0 and not stands_alone(kind) and host_for(g, at, team) != null:
		return "NEEDS YOUR OWN BASE"
	if host == null and stands_alone(kind):

		var men_why: String = net.stake_error(at, team)
		if men_why != "":
			return men_why
	elif host == null:
		return "NEEDS A BASE NEARBY"

	elif at.distance_to(host.global_position) < host.pad() * 0.5 + PAD[kind] * 0.5 + 3.0:
		return "TOO NEAR THE BASE"






	if (kind == Kind.BARRACKS or kind == Kind.MEDIC_TENT) and Fob.fix_on():
		var door: = at + Vector3(0.0, 0.0, PAD[kind] * 0.5 + 4.0)
		for f in net.fobs:
			if is_instance_valid(f) and (f as Fob).in_zone(door, 2.0):
				return "DOOR INTO A BASE"







	var clear: = Rect2(at.x - PAD[kind] * 0.5, at.z - PAD[kind] * 0.5, PAD[kind], 
		PAD[kind]).grow(SupplyNet.BASE_CLEAR + 1.0)
	for f in net.fobs:
		if is_instance_valid(f):
			var dp: Vector3 = (f as Fob).delivery_point()
			if clear.has_point(Vector2(dp.x, dp.z)):
				return "BLOCKS A BASE'S ENTRANCE"
	for other: Facility in net.facilities:
		if not is_instance_valid(other):
			continue
		if other.kind == Kind.DOCKS:
			if other.footprint_rect().grow(PAD[kind] * 0.5 + 3.0).has_point(Vector2(at.x, at.z)):
				return "TOO NEAR DOCKS"
			continue
		if at.distance_to(other.global_position) < (PAD[kind] + PAD[other.kind]) * 0.5 + 3.0:
			return "TOO NEAR %s" % KIND_NAME[other.kind]
	return ""




func _stake() -> void :

	SiteTrees.clear(game, footprint_rect())
	var trench: TrenchNet = game.trench
	if trench == null:
		return
	var here: Vector2i = trench.cell_of(global_position if kind != Kind.DOCKS
		else docks_work_point())







	here = trench.plan_site(here, team, {"facility": get_instance_id(), 
		"speed": TrenchNet.DIG_TIME / build_work(), 
		"crew": BUILD_CREW, "call": BUILD_CALL}, 
		PAD[kind] * 0.5 if kind != Kind.DOCKS else 6.0)
	if here == TrenchNet.NONE:
		push_warning("[facility] site off the grid at %v -- raising immediately"
			%global_position)
		_raise()
		return
	site_cell = here
	pad_cells = [here]
	pad_left = 1
	_build_structure()
	_begin_growth()










func build_work() -> float:
	return work_for(kind)


static func work_for(k: int) -> float:
	var w: = float(PAD_CELLS[k]) * TrenchNet.DIG_TIME / BUILD_SPEED
	return w * Fob.BUILD_LABOUR




func on_cell_built(_cell: Vector2i) -> void :
	pad_left = 0
	_raise(RaiseOwed.on(game))




func _raise(owe: = false) -> void :
	if built:
		return
	built = true

	var prof: bool = game != null and game.has_method("_prof_begin")
	var t: int = game._prof_begin() if prof else 0
	if _site != null:
		_site.queue_free()
		_site = null

	if _structure == null:
		_build_structure()
	_end_growth()
	_register_boxes()



	if game != null and game.arena != null and kind == Kind.DOCKS:
		game.arena.settle_ground(_docks_settle(), SETTLE_WEIGHT[kind])
	elif game != null and game.arena != null and global_position.y < 0.1:

		game.arena.settle_ground(_boxes, SETTLE_WEIGHT[kind])


	_crumble()
	if prof:
		game._prof_end(&"shed_boxes", t)
		t = game._prof_begin()
	if game != null and game.has_method("rebuild_terrain_near"):
		var r: float = PAD[kind] * 0.5 + TrenchNet.CELL
		var region: = Rect2(global_position.x - r, global_position.z - r, r * 2.0, r * 2.0)
		if kind == Kind.DOCKS:
			region = footprint_rect().grow(TrenchNet.CELL * 2.0)


		game.rebuild_terrain_near(region, false, owe)
	if prof:
		game._prof_end(&"shed_nav", t)
	if game != null:
		game.on_sound(null, global_position, Game.Sfx.RESUPPLY, false)
	if kind == Kind.MEDIC_TENT and medic_tent == null and MedicTent.enabled():
		medic_tent = MedicTent.new()
		add_child(medic_tent)
		medic_tent.init(game, self)
	finished.emit(self)













var host: Fob = null







func supplied() -> bool:

	if stands_alone(kind) and (host == null or not is_instance_valid(host)):
		return net != null
	if net == null or host == null or not is_instance_valid(host):
		return false
	return host.team == team and host.built and host.hp > 0.0 and net.is_live(host)




func orphaned() -> bool:
	return host == null or not is_instance_valid(host) or host.hp <= 0.0






static func host_for(g: Node, at: Vector3, team: int, reach: = NEAR_BASE, force: = -1) -> Fob:
	var net = g.supply if g != null else null
	if net == null:
		return null
	var best: Fob = null
	var best_d: = INF
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0:
			continue
		if not SupplyNet.counts_for(int(f.force), force):
			continue
		var d: = at.distance_to(f.global_position)
		if d <= reach and d < best_d:
			best_d = d
			best = f
	return best









func order(unit: = -1, paid: = -1.0, men: = -1, by_force: = -1) -> void :
	if not built or hp <= 0.0 or CYCLE[kind] <= 0.0:
		return
	queue.append(unit)
	queue_paid.append(Vector2(paid, float(men)))
	queue_force.append(by_force)








func cancel_at(i: int) -> Vector2:
	if i < 0 or i >= queue.size():
		return Vector2(-1.0, -1.0)
	queue.remove_at(i)
	var paid: = Vector2(-1.0, -1.0)
	if i < queue_paid.size():
		paid = queue_paid[i]
		queue_paid.remove_at(i)
	cancel_force = -1
	if i < queue_force.size():
		cancel_force = queue_force[i]
		queue_force.remove_at(i)
	if i == 0:
		_cycle_t = 0.0
		_door_want = false
	return paid




func queued() -> int:
	return queue.size()

















static var site_words_on: = not UserArgs.args.has("--noshedsite")


var builders: = 0


func _count_builders() -> int:
	var t = game.trench if game != null else null
	if t == null or site_cell.x < -9000 or not t.works.has(site_cell):
		return 0
	var n: = 0
	for s in t.works[site_cell].crew:
		if is_instance_valid(s) and s.digging:
			n += 1

	if t.machine_on(site_cell):
		n += 1
	return n



func site_done() -> float:
	if built:
		return 1.0
	var t = game.trench if game != null else null
	if t == null or site_cell.x < -9000:
		return 0.0
	return clampf(float(t.work_progress(site_cell)), 0.0, 1.0)




func site_words() -> Array:
	var head: = "%s  %d%%" % [KIND_NAME[kind], int(floor(site_done() * 100.0))]
	if builders <= 0:
		return [head + "\nNOBODY ON IT", Color(1.0, 0.78, 0.24)]
	var men: = "%d MAN" % builders if builders == 1 else "%d MEN" % builders
	return [head + "\n" + men, Color(0.55, 0.95, 0.55)]




func lock_words() -> String:
	var pct: = int(floor(site_done() * 100.0))
	if builders <= 0:
		return "%s %d%%, NO MEN" % [KIND_NAME[kind], pct]
	return "%s BUILDING %d%%" % [KIND_NAME[kind], pct]











var _offline: Label3D = null


const WORLD_TAGS: = preload("res://scripts/ui/world_tags.gd")
var tag_words: = ""
var tag_ink: = Color(1.0, 1.0, 1.0)
var tag_high: = 0.0


func _refresh_offline() -> void :

	var v = game.get("player_team") if game != null else null
	var me: int = v if v is int else 0
	var dark: = built and hp > 0.0 and team == me and not supplied()
	if WORLD_TAGS.on:
		if _offline != null and is_instance_valid(_offline):
			_offline.visible = false
		tag_words = ("OFFLINE · NO BASE" if orphaned() else "OFFLINE · CUT OFF") if dark else ""
		tag_ink = Dossier.WARN
		tag_high = _hull().y + 2.0
		return
	if not dark:
		if _offline != null and is_instance_valid(_offline):
			_offline.visible = false
		return
	if _offline == null or not is_instance_valid(_offline):
		_offline = Label3D.new()
		_offline.name = "Offline"
		_offline.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_offline.no_depth_test = true



		_offline.pixel_size = 0.008
		_offline.font_size = 72
		_offline.outline_size = 18
		_offline.modulate = Color(1.0, 0.34, 0.26)
		_offline.outline_modulate = Color(0.0, 0.0, 0.0, 0.85)
		_offline.position = Vector3(0.0, _hull().y + 2.0, 0.0)
		add_child(_offline)
	_offline.text = "OFFLINE, NO BASE" if orphaned() else "OFFLINE, CUT OFF"
	_offline.visible = true


func tick(delta: float) -> void :
	_clock_on = false


	_refresh_offline()


	if not built:
		builders = _count_builders()
	if not built or hp <= 0.0 or CYCLE[kind] <= 0.0:
		_set_running(false)
		return


	if kind == Kind.SILO and (queue.is_empty() or (silo != null and int(silo.state) != 0)):
		_cycle_t = 0.0 if queue.is_empty() else _cycle_t
		_set_running(supplied())
		return
	var live: = supplied()





	_set_running(live)
	if not live:





		return



	if kind == Kind.MEDIC_TENT and medic_count() >= MEDICS_PER_TENT:
		_cycle_t = minf(_cycle_t, cycle_time())
		return
	if auto and kind != Kind.SILO:
		if net.balance(team) < _own_unit_cost():
			return

		if not net.has_force_room(team, 1.0 if kind != Kind.FACTORY
				else RtsSettings.i().hull_cap_weight):
			return


		if net.has_method(&"has_men") and not net.has_men(team, _own_unit_men()):
			return
	elif queue.is_empty():





		_cycle_t = 0.0
		_door_want = false
		return
	_cycle_t += delta
	_clock_on = true

	var cyc: = cycle_time()







	if kind == Kind.FACTORY:
		_door_want = _cycle_t > cyc - DOOR_LEAD
	if _cycle_t < cyc:
		return
	if kind == Kind.FACTORY and departure_active():

		_cycle_t = cyc
		return
	_cycle_t = 0.0
	var unit: = -1
	if auto and kind != Kind.SILO:
		if net.has_method(&"has_men") and not net.has_men(team, _own_unit_men()):
			return
		if not net.spend(team, _own_unit_cost()):
			return
		if net.has_method(&"spend_men"):
			net.spend_men(team, _own_unit_men())
	else:
		unit = queue.pop_front()
		last_paid = Vector2(-1.0, -1.0)
		if not queue_paid.is_empty():
			last_paid = queue_paid[0]
			queue_paid.remove_at(0)
		last_force = -1
		if not queue_force.is_empty():
			last_force = queue_force[0]
			queue_force.remove_at(0)
	if kind == Kind.FACTORY:
		_door_hold = DOOR_HOLD
	produced.emit(self, kind, unit)








func spawn_point() -> Vector3:
	if kind == Kind.HELIPAD:






		return global_position
	if kind == Kind.FACTORY:

		return global_position + Vector3(DOOR_X, 0.34, 0.0)
	if kind == Kind.MEDIC_TENT:

		return door_point() + Vector3(0.0, 0.0, MedicTentVisual.AWN_D + 1.2)
	return global_position + Vector3(0.0, 0.0, PAD[kind] * 0.5 + 4.0)





func door_point() -> Vector3:
	return global_position + Vector3(0.0, 0.0, MedicTentVisual.TENT_HALF + 0.35)





var medics: Array = []
var net_medics: = -1

var net_patients: = -1


func patient_count() -> int:
	if net_patients >= 0 and Net.puppet():
		return net_patients
	if medic_tent != null and is_instance_valid(medic_tent):
		return medic_tent.patients.size()
	return 0


func medic_count() -> int:
	if net_medics >= 0 and Net.puppet():
		return net_medics
	var n: = 0
	for m in medics:
		if is_instance_valid(m) and m.body != null and is_instance_valid(m.body)\
		and not m.body.dead and not m.body.retired:
			n += 1
	return n




func medic_room() -> int:
	if kind != Kind.MEDIC_TENT:
		return 1 << 20
	return MEDICS_PER_TENT - medic_count() - queue.size()


func vehicle_exit_point() -> Vector3:

	return global_position + Vector3(DOOR_X, 0.0, FAC_D * 0.5 + 7.5)


func register_departure(vehicle: Vehicle) -> void :
	_departures.append(weakref(vehicle))
	_door_want = true
	_door_hold = DOOR_HOLD


func departure_active() -> bool:
	for i in range(_departures.size() - 1, -1, -1):
		var vehicle: = _departures[i].get_ref() as Vehicle
		if vehicle == null or vehicle.dead or not vehicle.factory_departing():
			_departures.remove_at(i)
	return not _departures.is_empty()













func _begin_growth() -> void :
	if _structure == null:
		return
	_growing = true
	if _barracks_visual != null:
		_barracks_visual.set_build_progress(0.0)
		return
	if _medic_visual != null:
		_medic_visual.set_build_progress(0.0)
		return
	if _factory_visual != null:
		_factory_visual.set_build_progress(0.0)
		_set_running(false)
		return
	if _research_visual != null:
		_research_visual.set_build_progress(0.0)
		return
	if _docks != null:
		_docks.set_build_progress(0.0)
		_set_running(false)
		return
	_structure.scale.y = GROW_MIN


func _grow() -> void :
	if built or not _growing or _structure == null:
		return
	var t: TrenchNet = game.trench if game != null else null
	if t == null or site_cell.x < -9000:
		return
	if _barracks_visual != null:
		_barracks_visual.set_build_progress(t.work_progress(site_cell))
		return
	if _medic_visual != null:
		_medic_visual.set_build_progress(t.work_progress(site_cell))
		return
	if _factory_visual != null:
		_factory_visual.set_build_progress(t.work_progress(site_cell))
		return
	if _research_visual != null:
		_research_visual.set_build_progress(t.work_progress(site_cell))
		return
	if _docks != null:
		_docks.set_build_progress(t.work_progress(site_cell))
		return
	_structure.scale.y = maxf(GROW_MIN, 
		clampf(t.work_progress(site_cell), 0.0, 1.0))


func _end_growth() -> void :
	_growing = false
	if _barracks_visual != null:
		_barracks_visual.set_build_progress(1.0)
	if _medic_visual != null:
		_medic_visual.set_build_progress(1.0)
	if _factory_visual != null:
		_factory_visual.set_build_progress(1.0)
	if _research_visual != null:
		_research_visual.set_build_progress(1.0)
	if _docks != null:
		_docks.set_build_progress(1.0)
	if _structure != null:
		_structure.scale.y = 1.0


func _process(delta: float) -> void :
	_grow()
	_smoke(delta)
	if _docks != null and built:
		_docks.process(delta, hp > 0.0 and supplied())


	if _factory_visual != null and built:
		_factory_visual.process(delta, hp > 0.0 and supplied())
	if _research_visual is KitVisual and built:
		_research_visual.process(delta, hp > 0.0 and supplied())


	if silo != null and built and hp > 0.0:
		silo.tick(delta)
	if _silo_visual != null and built:
		_silo_visual.process(delta, hp > 0.0 and supplied())

	if _door != null:
		if _door_hold > 0.0:
			_door_hold -= delta
			if _door_hold <= 0.0:
				_door_want = false
		var target: = 1.0 if (_door_want or _door_hold > 0.0 or departure_active()) else 0.0
		var was: = _door_t
		_door_t = move_toward(_door_t, target, DOOR_RATE / DOOR_SWING * delta)
		if not is_equal_approx(was, _door_t):


			for i in _door_leaves.size():
				var sgn: = -1.0 if i == 0 else 1.0
				_door_leaves[i].rotation.y = _door_t * DOOR_SWING * sgn




	for i in _fans.size():
		_fans[i].rotation.z += (5.4 + float(i) * 1.7) * delta

	for i in _turbines.size():
		_turbines[i].rotation.y += (1.05 + float(i) * 0.26) * delta



	for dish in _dishes:
		dish.rotation.y = wrapf(dish.rotation.y
			+ RESEARCH_DISH_YAW_RATE * delta, - PI, PI)
	_radar_time += delta
	if _radar_tilt != null and is_instance_valid(_radar_tilt):
		_radar_tilt.rotation.x = RESEARCH_DISH_TILT\
		+ sin(_radar_time * 0.34) * deg_to_rad(3.5)









	if _windsock != null and is_instance_valid(_windsock):
		var w: = Weather.wind
		if w.length_squared() > 0.0001:



			_windsock.rotation.y = atan2( - w.x, - w.y)\
			+ sin(_radar_time * 0.9) * 0.22 + sin(_radar_time * 2.3) * 0.07









func _set_running(on: bool) -> void :
	for p in _stacks:
		if is_instance_valid(p) and p.emitting != on:
			p.emitting = on












func progress() -> float:
	if CYCLE[kind] <= 0.0:
		return 0.0
	if not auto and queue.is_empty():
		return 0.0
	var t: = _cycle_t
	if _clock_on and net != null and net.has_method("since_tick"):
		t += float(net.since_tick())
	return clampf(t / cycle_time(), 0.0, 1.0)












func take_blast(amount: float, _from: = Vector3.INF) -> void :
	if amount <= 0.0 or hp <= 0.0:
		return
	hp -= amount

	if Net.tells():
		NetWorks.note(game, [NetWorks.Ev.HP, self, maxf(hp, 0.0)])
	if hp > 0.0:
		_crumble()
		return
	hp = 0.0
	if net != null and net.has_method("on_facility_lost"):
		net.on_facility_lost(self)


func integrity() -> float:
	return clampf(hp / maxf(max_hp(), 1.0), 0.0, 1.0)





func _smoke(delta: float) -> void :
	if not built or hp <= 0.0 or game == null:
		return
	var wear: = 1.0 - integrity()
	if wear < 1.0 - RtsSettings.i().facility_crumble_at:
		return
	_smoke_t -= delta
	if _smoke_t > 0.0:
		return
	_smoke_t = lerpf(StructureDamage.SMOKE_EVERY.x, StructureDamage.SMOKE_EVERY.y, 
		clampf(wear, 0.0, 1.0)) * _rng.randf_range(0.7, 1.3)
	var hull: = _hull()
	var at: = global_position + Vector3(
		_rng.randf_range( - hull.x, hull.x) * 0.4, hull.y * 0.5, 
		_rng.randf_range( - hull.z, hull.z) * 0.4)
	game.spawn_dust(at, Vector3.UP, 3, 1.6 + wear * 1.5, 3.6)


var _smoke_t: = 0.0









func _crumble() -> void :
	if not built or _structure == null:
		return
	var frac: = integrity()
	var crumble_at: float = RtsSettings.i().facility_crumble_at
	var n: int = SHED_ORDER.size()
	while _shed_next < n\
	and frac <= StructureDamage.shed_at(_shed_next, n, crumble_at):
		var name: String = SHED_ORDER[_shed_next]
		_shed_next += 1
		var node: Node3D = _bands.get(name)
		if node == null or not is_instance_valid(node):
			continue
		_bands.erase(name)


		if name == "roof":
			_set_running(false)
		StructureDamage.shed(game, node, _rng)
		_prune_parts()


func release() -> void :
	if medic_tent != null and is_instance_valid(medic_tent):
		medic_tent.shutdown()


	if _silo_visual != null:
		_silo_visual.shutdown()
	if silo != null:
		silo.lost(self)
	var trench: TrenchNet = game.trench if game != null else null
	if trench != null:
		for c in pad_cells:
			trench.unplan(c)




	if _docks != null and game != null and game.arena != null:
		var dk_dirty: = PackedInt32Array()
		var dk_open: Array = []
		for id in _docks.box_ids:
			var rect: Rect2 = game.arena.remove_box(id)
			dk_dirty.append(id)
			if rect.size.x > 0.0:
				dk_open.append(rect)
		_docks.release(game)
		_docks.box_ids.clear()




		if game.has_method("_after_geometry_change"):
			game._after_geometry_change(dk_dirty, [])
		if game.has_method("rebuild_terrain_near"):
			game.rebuild_terrain_near(footprint_rect().grow(TrenchNet.CELL * 2.0), false)
	if game != null and game.arena != null:
		var dirty: = PackedInt32Array()
		var opened: Array = []
		for b in _boxes:
			var rect: Rect2 = game.arena.remove_box(int(b.id))
			dirty.append(int(b.id))
			if rect.size.x > 0.0:
				opened.append(rect)
		if not dirty.is_empty() and game.has_method("_after_geometry_change"):
			game._after_geometry_change(dirty, opened)
	_boxes.clear()

	HULL_KEEP_OUT.gone(game, self)







func _build_site() -> void :
	_site = Node3D.new()
	_site.name = "Site"
	add_child(_site)
	var peg: = _mat(Color(0.541, 0.451, 0.29), 1.0)
	var tape: = _mat(Color(0.85, 0.72, 0.2), 1.0)
	if kind == Kind.DOCKS:
		_build_docks_site(peg, tape)
		_flush(_site)
		return
	var half: float = PAD[kind] * 0.5
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_box(_site, Vector3(half * sx, 0.42, half * sz), 
				Vector3(0.1, 0.84, 0.1), peg)
	for i in 4:
		var a: = Vector3(half * (1.0 if i < 2 else -1.0), 0.66, 
			half * (1.0 if i % 2 == 0 else -1.0))
		var b: = Vector3(half * (1.0 if i % 2 == 0 else -1.0), 0.66, 
			half * (-1.0 if i < 2 else 1.0))
		var span: = a.distance_to(b)
		if span < 0.1:
			continue
		_box(_site, (a + b) * 0.5, Vector3(0.03, 0.05, span), tape, 
			Basis.looking_at((b - a).normalized(), Vector3.UP))
	_box(_site, Vector3(1.4, 0.55, -1.0), Vector3(2.8, 1.1, 2.0), 
		StructureMat.mat("canvas_flat"), Basis(Vector3.UP, 0.2))
	_flush(_site)


func _build_structure() -> void :
	_structure = Node3D.new()
	_structure.name = "Structure"
	add_child(_structure)
	match kind:
		Kind.BARRACKS:
			_build_barracks()
		Kind.FACTORY:
			_build_factory()
		Kind.HELIPAD:
			_build_helipad()
		Kind.MEDIC_TENT:
			_build_medic_tent()
		Kind.DOCKS:
			_docks = DocksVisual.new(self)
		Kind.SILO:
			_build_silo()
		_:
			_build_research()
	_build_marking()
	_flush(_structure)
	_bandify_loose()
	if _barracks_visual != null:
		_barracks_visual.finish_setup(self)
	if _medic_visual != null:
		_medic_visual.finish_setup(self)
	if _factory_visual != null:
		_factory_visual.finish_setup(self)
	if _research_visual != null:
		_research_visual.finish_setup(self)
	if _silo_visual != null:
		_silo_visual.finish_setup(self)
	if _docks != null:
		_docks.finish_setup()




	if kind == Kind.HELIPAD and game != null and game.get("helipad") != null:
		game.helipad.mark(global_position, team)






























func _build_barracks() -> void :
	_barracks_visual = preload("res://scripts/logistics/barracks_visual.gd").new(self)




func _build_medic_tent() -> void :
	_medic_visual = MedicTentVisual.new(self)










const FAC_W: = 12.4
const FAC_D: = 16.2
const FAC_H: = 8.4


func _build_factory() -> void :
	_factory_visual = preload("res://scripts/logistics/factory_visual.gd").new(self)













func _build_chimney_smoke(tops: Array[Vector3]) -> void :
	for at in tops:
		var p: = GPUParticles3D.new()
		p.name = "Stack"
		p.position = at
		p.amount = 52
		p.lifetime = 7.0
		p.explosiveness = 0.0
		p.randomness = 0.55
		p.draw_order = GPUParticles3D.DRAW_ORDER_VIEW_DEPTH







		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


		p.visibility_aabb = AABB(Vector3(-4.0, -1.0, -4.0), Vector3(8.0, 13.0, 8.0))




		p.preprocess = 7.0

		var pm: = ParticleProcessMaterial.new()
		pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
		pm.emission_sphere_radius = 0.22
		pm.direction = Vector3(0.0, 1.0, 0.0)
		pm.spread = 8.0
		pm.initial_velocity_min = 1.1
		pm.initial_velocity_max = 1.9




		pm.gravity = Vector3(0.55, 0.3, 0.38)
		pm.damping_min = 0.35
		pm.damping_max = 0.7
		pm.scale_min = 0.75
		pm.scale_max = 1.45
		var curve: = CurveTexture.new()
		var c: = Curve.new()
		c.add_point(Vector2(0.0, 0.35))
		c.add_point(Vector2(1.0, 1.0))
		curve.curve = c
		pm.scale_curve = curve
		pm.color = Color(0.34, 0.33, 0.31, 0.42)
		var ramp: = GradientTexture1D.new()
		var g: = Gradient.new()



		g.set_color(0, Color(0.26, 0.25, 0.24, 0.6))
		g.set_color(1, Color(0.62, 0.6, 0.57, 0.0))
		ramp.gradient = g
		pm.color_ramp = ramp
		p.process_material = pm

		var qm: = QuadMesh.new()
		qm.size = Vector2(1.15, 1.15)
		var sm: = StandardMaterial3D.new()
		sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		sm.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
		sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		sm.vertex_color_use_as_albedo = true
		sm.albedo_color = Color(1, 1, 1, 1)
		sm.disable_receive_shadows = true


		sm.proximity_fade_enabled = true
		sm.proximity_fade_distance = 0.8
		qm.material = sm
		p.draw_pass_1 = qm
		p.emitting = true
		_structure.add_child(p)
		_stacks.append(p)




















func _build_helipad() -> void :
	var conc: = StructureMat.mat("concrete")
	var iron: = StructureMat.mat("iron")
	var steel: = StructureMat.mat("steel")
	var dark: = StructureMat.mat("dark")
	var drum: = StructureMat.mat("drum")
	var paint: = StructureMat.paint(team, 
		Game.TEAM_ACCENT[team % Game.TEAM_ACCENT.size()])

	const R: = 10.4
	const SLAB: = 0.34






	_box(_structure, Vector3(0.0, SLAB * 0.5, 0.0), 
		Vector3(R * 2.0, SLAB, R * 2.0), conc)
	for s in [-1.0, 1.0]:
		_box(_structure, Vector3(R * s, SLAB + 0.09, 0.0), 
			Vector3(0.4, 0.34, R * 2.0 + 0.8), iron)
		_box(_structure, Vector3(0.0, SLAB + 0.09, R * s), 
			Vector3(R * 2.0 + 0.8, 0.34, 0.4), iron)




	for i in 12:
		var a: = TAU * float(i) / 12.0
		var lx: = cos(a) * R * 0.99
		var lz: = sin(a) * R * 0.99
		_box(_structure, Vector3(lx, SLAB + 0.42, lz), 
			Vector3(0.28, 0.62, 0.28), dark)
		_box(_structure, Vector3(lx, SLAB + 0.8, lz), 
			Vector3(0.34, 0.16, 0.34), paint)




	var bx: = - R + 2.1
	var bz: = - R + 2.6
	_box(_structure, Vector3(bx, SLAB + 0.36, bz), Vector3(3.4, 0.72, 2.0), iron)
	_box(_structure, Vector3(bx, SLAB + 1.42, bz), Vector3(3.9, 1.4, 2.3), drum)
	_box(_structure, Vector3(bx - 1.7, SLAB + 1.42, bz), 
		Vector3(0.5, 1.4, 2.3), steel)


	_box(_structure, Vector3(bx + 2.4, SLAB + 1.05, bz), 
		Vector3(1.5, 0.24, 0.24), steel)
	_box(_structure, Vector3(bx + 2.0, SLAB + 0.62, bz + 1.4), 
		Vector3(0.9, 0.9, 0.34), steel)






	var mx: = R - 1.6
	var mz: = R - 1.6
	_box(_structure, Vector3(mx, SLAB + 2.4, mz), Vector3(0.26, 4.8, 0.26), steel)
	_box(_structure, Vector3(mx, SLAB + 0.55, mz), Vector3(1.1, 0.42, 1.1), iron)
	_flush(_structure)
	_build_windsock(Vector3(mx, SLAB + 4.55, mz))










func _build_windsock(at: Vector3) -> void :
	var sock: = Node3D.new()
	sock.name = "Windsock"
	sock.position = at
	_structure.add_child(sock)
	_windsock = sock
	var mi: = MeshInstance3D.new()
	var cm: = CylinderMesh.new()
	cm.top_radius = 0.44
	cm.bottom_radius = 0.14
	cm.height = 2.2
	cm.radial_segments = 8
	mi.mesh = cm


	mi.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	mi.position = Vector3(0.0, 0.0, 1.1)
	var m: = StandardMaterial3D.new()
	m.albedo_color = Color(0.92, 0.42, 0.1)
	m.roughness = 0.9
	mi.material_override = m
	sock.add_child(mi)





func _build_research() -> void :
	_research_visual = preload("res://scripts/logistics/research_visual.gd").new(self)





func _build_silo() -> void :
	if silo == null:
		silo = NUKE_SILO.new(self)
	_silo_visual = SILO_VISUAL.new(self)








func _flag_at(at: Vector3, yaw: float, w: float, h: float) -> void :
	var accent: Color = Game.TEAM_ACCENT[team % Game.TEAM_ACCENT.size()]
	var cloth: = MeshInstance3D.new()
	cloth.name = "Flag"
	cloth.mesh = ShapedMesh.flag_cloth()
	cloth.material_override = StructureMat.flag(team, accent)
	cloth.position = at
	cloth.scale = Vector3(w, h, 1.0)
	cloth.rotation.y = yaw


	cloth.custom_aabb = AABB(Vector3(-0.15, -0.15, -0.6), Vector3(1.3, 1.3, 1.2))
	_structure.add_child(cloth)























const MARK_AT: = [
	Vector3(-3.2, 2.35, 4.78), 


	Vector3.ZERO, 
	Vector3(0.1, 2.45, 4.79), 



	Vector3(-8.3, 1.55, -2.4), 


	Vector3(0.0, 2.18, MedicTentVisual.TENT_HALF + MedicTentVisual.AWN_D + 0.07), 


	Vector3.ZERO, 

	Vector3.ZERO, 
]


func _build_marking() -> void :

	if kind == Kind.DOCKS or kind == Kind.FACTORY or _research_visual is KitVisual\
	or kind == Kind.SILO:
		return
	_box(_structure, MARK_AT[kind], Vector3(1.6, 0.36, 0.1), 
		StructureMat.paint(team, Game.TEAM_ACCENT[team % Game.TEAM_ACCENT.size()]))







func _register_boxes() -> void :
	if game == null or game.arena == null:
		return
	if kind == Kind.DOCKS:



		if _docks != null:
			_docks.register(game)
			_evict_docks()
		return
	var size: = _hull()








	if kind != Kind.HELIPAD:
		var at: = global_position + _hull_at()
		var id: int = game.arena.add_box(at, size, null, {
			"walk": true, "slots": true, "dress": false, "fixed": true})
		if id >= 0:
			var box: Dictionary = game.arena.boxes[id]
			box.hp = 1.0
			box.facility = true
			_boxes.append(box)
			if old_shed_evict:
				_evict(size, at)
			if _factory_visual is KitVisual:
				_register_kit_solids(_factory_visual)
			if _research_visual is KitVisual:
				_register_kit_solids(_research_visual)
			if _silo_visual is KitVisual:
				_register_kit_solids(_silo_visual)
			if not old_shed_evict:
				_evict_all()
			return
	var b: = {
		"id": game.arena.boxes.size(), 
		"center": global_position, 
		"size": size, 
		"high": true, 
		"walk": false, 
		"slots": true, 
		"dress": false, 
		"dead": false, 



		"fixed": true, 
		"hp": 1.0, 
		"facility": true, 
	}
	game.arena.boxes.append(b)
	_boxes.append(b)






func _evict(size: Vector3, at: = Vector3.INF) -> void :

	if game == null or not ("soldiers" in game) or Net.puppet():
		return
	var r: = TacticalMap.SOLDIER_RADIUS + 0.1
	var hx: = size.x * 0.5 + r
	var hz: = size.z * 0.5 + r
	var c: = global_position if at == Vector3.INF else at
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead:
			continue
		var p: Vector3 = s.global_position
		var dx: = p.x - c.x
		var dz: = p.z - c.z
		if absf(dx) >= hx or absf(dz) >= hz:
			continue
		if hx - absf(dx) < hz - absf(dz):
			p.x = c.x + (1.0 if dx >= 0.0 else -1.0) * (hx + 0.05)
		else:
			p.z = c.z + (1.0 if dz >= 0.0 else -1.0) * (hz + 0.05)
		s.global_position = p
		if s.has_method("halt"):
			s.halt()




















static var old_shed_evict: = UserArgs.args.has("--oldshedevict")
const EVICT_OUT: = TacticalMap.SOLDIER_RADIUS + TacticalMap.CELL + 0.1

var evicted: = 0
var evict_failed: = 0


func _evict_all() -> void :

	if game == null or not ("soldiers" in game) or Net.puppet():
		return
	var r: = EVICT_OUT - 0.05
	var rects: Array[Rect2] = []
	for b: Dictionary in _boxes:
		var c: Vector3 = b.center
		var sz: Vector3 = b.size
		rects.append(Rect2(c.x - sz.x * 0.5, c.z - sz.z * 0.5, sz.x, sz.z))
	if rects.is_empty():
		return
	var map = game.get("map")
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead or s.below:
			continue
		var p: Vector3 = s.global_position
		var at: = Vector2(p.x, p.z)
		var inside: = false
		for q: Rect2 in rects:
			if q.grow(r).has_point(at):
				inside = true
				break
		if not inside:
			continue
		var best: = Vector2.INF
		var best_d: = INF
		for q: Rect2 in rects:
			if not q.grow(r).has_point(at):
				continue
			for cand: Vector2 in [
					Vector2(q.position.x - EVICT_OUT, at.y), Vector2(q.end.x + EVICT_OUT, at.y), 
					Vector2(at.x, q.position.y - EVICT_OUT), Vector2(at.x, q.end.y + EVICT_OUT)]:
				var d: = cand.distance_to(at)
				if d < best_d and _evict_clear(cand, rects, r, map):
					best_d = d
					best = cand
		if best == Vector2.INF:

			var reach: = float(PAD[kind]) * 0.5 + 4.0
			var ring: = 1.0
			while ring <= reach and best == Vector2.INF:
				for k in 24:
					var a: = TAU * float(k) / 24.0
					var cand: = at + Vector2(cos(a), sin(a)) * ring
					if _evict_clear(cand, rects, r, map):
						best = cand
						break
				ring += 0.75
		if best == Vector2.INF:
			evict_failed += 1
			continue
		s.global_position = Vector3(best.x, p.y, best.y)
		evicted += 1
		if s.has_method("halt"):
			s.halt()






func _evict_clear(at: Vector2, rects: Array[Rect2], r: float, map) -> bool:
	for o: Rect2 in rects:
		if o.grow(r - 0.05).has_point(at):
			return false
	if map != null and map.has_method("is_solid_world")\
	and map.is_solid_world(Vector3(at.x, 0.0, at.y)):
		return false
	return true









func _register_kit_solids(v: KitVisual) -> void :
	var lay: Dictionary = v.lay
	var st: = String(KitVisual.STYLES[v.style])
	for s: Dictionary in lay.get("solids", []):
		var sst: = String(s.get("style", ""))
		if String(s.get("name", "")) == "hangar" or (sst != "" and sst != st):
			continue
		var sz: Array = s.size
		var size: = Vector3(float(sz[0]), float(sz[1]), float(sz[2]))
		if minf(size.x, size.z) < 0.8:
			continue
		var p: Array = s.pos
		var at: = global_position + Vector3(float(p[0]), 0.0, float(p[2]))
		var id: int = game.arena.add_box(at, size, null, {
			"walk": true, "slots": true, "dress": false, "fixed": true})
		if id < 0:
			continue
		var box: Dictionary = game.arena.boxes[id]
		box.hp = 1.0
		box.facility = true
		_boxes.append(box)
		if old_shed_evict:
			_evict(size, at)





func _hull_at() -> Vector3:
	if _research_visual is KitVisual:
		var a: Array = _research_visual.lay.get("hull_at", [0.0, 0.0])
		return Vector3(float(a[0]), 0.0, float(a[1]))


	if kind == Kind.SILO:
		var b: Array = SILO_VISUAL.layout().get("hull_at", [1.5, 4.8])
		return Vector3(float(b[0]), 0.0, float(b[1]))
	return Vector3.ZERO



func hull_size() -> Vector3:
	return _hull()



func _hull() -> Vector3:
	match kind:
		Kind.BARRACKS:
			return Vector3(11.6, 3.05, 9.4)
		Kind.FACTORY:



			return Vector3(12.9, 7.6, 15.5)
		Kind.MEDIC_TENT:

			return Vector3(MedicTentVisual.TENT_R * 2.0 + 0.3, 3.25, 
				MedicTentVisual.TENT_HALF * 2.0 + 0.2)
		Kind.RESEARCH when _research_visual is KitVisual:


			var hr: Array = _research_visual.lay.get("hull", [8.1, 4.7, 9.7])
			return Vector3(float(hr[0]), float(hr[1]), float(hr[2]))
		Kind.SILO:


			var hs: Array = SILO_VISUAL.layout().get("hull", [8.6, 1.83, 8.6])
			return Vector3(float(hs[0]), float(hs[1]), float(hs[2]))
		Kind.DOCKS:


			var h: Dictionary = DocksVisual.layout().get("hangar", {})
			var r: Array = h.get("rect", [1.0, -14.6, 12.0, 23.2])
			return Vector3(float(r[2]) + 0.7, float(h.get("crown", 7.16)), float(r[3]))
		_:

			return Vector3(10.4, 4.8, 9.4)






func docks_work_point() -> Vector3:
	var h: Array = DocksVisual.layout().get("hangar", {}).get("rect", [1.0, -14.6, 12.0, 23.2])
	return global_transform * Vector3(float(h[0]) + float(h[2]) * 0.5, 0.0, float(h[1]) - 3.6)






func footprint_rect() -> Rect2:


	if _footprint_kept:
		return _footprint
	if kind != Kind.DOCKS:
		return Rect2(global_position.x - PAD[kind] * 0.5, global_position.z - PAD[kind] * 0.5, 
			PAD[kind], PAD[kind])
	var fp: Array = DocksVisual.layout().get("footprint", [-15.0, -22.0, 30.0, 31.0])
	var r: = Rect2()
	var first: = true
	for c in [Vector3(float(fp[0]), 0.0, float(fp[1])), 
			Vector3(float(fp[0]) + float(fp[2]), 0.0, float(fp[1])), 
			Vector3(float(fp[0]), 0.0, float(fp[1]) + float(fp[3])), 
			Vector3(float(fp[0]) + float(fp[2]), 0.0, float(fp[1]) + float(fp[3]))]:
		var w: Vector3 = global_transform * (c as Vector3)
		if first:
			r = Rect2(Vector2(w.x, w.z), Vector2.ZERO)
			first = false
		else:
			r = r.expand(Vector2(w.x, w.z))
	return r






func blast_gap(at: Vector3) -> float:
	if kind != Kind.DOCKS:
		var half: float = PAD[kind] * 0.5
		var dx: = absf(at.x - global_position.x) - half
		var dz: = absf(at.z - global_position.z) - half
		return Vector2(maxf(dx, 0.0), maxf(dz, 0.0)).length()
	var fp: Array = DocksVisual.layout().get("footprint", [-15.0, -22.0, 30.0, 31.0])
	var l: Vector3 = global_transform.affine_inverse() * Vector3(at.x, 0.0, at.z)
	var cx: = float(fp[0]) + float(fp[2]) * 0.5
	var cz: = float(fp[1]) + float(fp[3]) * 0.5
	var ddx: = absf(l.x - cx) - float(fp[2]) * 0.5
	var ddz: = absf(l.z - cz) - float(fp[3]) * 0.5
	return Vector2(maxf(ddx, 0.0), maxf(ddz, 0.0)).length()




func target_centre() -> Vector3:
	if kind != Kind.DOCKS:
		return global_position + _hull_at()
	var h: Array = DocksVisual.layout().get("hangar", {}).get("rect", [1.0, -14.6, 12.0, 23.2])
	return global_transform * Vector3(float(h[0]) + float(h[2]) * 0.5, 0.0, float(h[1]) + float(h[3]) * 0.5)





func _docks_settle() -> Array:
	var out: Array = []
	var b: = global_transform.basis
	for sd: Dictionary in DocksVisual.layout().get("solids", []):
		var lp: = DocksVisual._v3(sd.pos)
		var w: = global_transform * Vector3(lp.x, 0.0, lp.z)
		if game != null and game.arena != null and game.arena.water != null\
		and game.arena.water.edge_at(Vector2(w.x, w.z)) < WaterNet.BANK_RUN:
			continue
		var sz: = DocksVisual._v3(sd.size)
		var ex: Vector3 = (b * Vector3(sz.x, 0.0, 0.0)).abs()
		var ez: Vector3 = (b * Vector3(0.0, 0.0, sz.z)).abs()
		out.append({"center": Vector3(w.x, 0.0, w.z), "size": Vector3(ex.x + ez.x, sz.y, ex.z + ez.z)})
	return out




func _evict_docks() -> void :
	if game == null or not ("soldiers" in game) or Net.puppet():
		return
	var inv: = global_transform.affine_inverse()
	var r: = TacticalMap.SOLDIER_RADIUS + 0.1
	for sd: Dictionary in DocksVisual.layout().get("solids", []):
		if not bool(sd.get("nav", true)):
			continue
		var c: = DocksVisual._v3(sd.pos)
		var z: = DocksVisual._v3(sd.size)
		var hx: = z.x * 0.5 + r
		var hz: = z.z * 0.5 + r
		for s in game.soldiers:
			if not is_instance_valid(s) or s.dead:
				continue
			var l: Vector3 = inv * (s.global_position as Vector3)
			var dx: = l.x - c.x
			var dz: = l.z - c.z
			if absf(dx) >= hx or absf(dz) >= hz:
				continue
			if hx - absf(dx) < hz - absf(dz):
				l.x = c.x + (1.0 if dx >= 0.0 else -1.0) * (hx + 0.05)
			else:
				l.z = c.z + (1.0 if dz >= 0.0 else -1.0) * (hz + 0.05)
			var w: Vector3 = global_transform * l
			s.global_position = Vector3(w.x, s.global_position.y, w.z)
			if s.has_method("halt"):
				s.halt()




func _build_docks_site(peg: Material, tape: Material) -> void :
	var fp: Array = DocksVisual.layout().get("footprint", [-15.0, -22.0, 30.0, 31.0])
	var x0: = float(fp[0])
	var z0: = float(fp[1])
	var x1: = x0 + float(fp[2])

	var z1: = minf(z0 + float(fp[3]), 1.2)
	var corners: = [Vector3(x0, 0.0, z0), Vector3(x1, 0.0, z0), Vector3(x1, 0.0, z1), Vector3(x0, 0.0, z1)]
	for c: Vector3 in corners:
		_box(_site, c + Vector3(0.0, 0.42, 0.0), Vector3(0.1, 0.84, 0.1), peg)
	for i in 4:
		var a: Vector3 = corners[i] + Vector3(0.0, 0.66, 0.0)
		var b: Vector3 = corners[(i + 1) % 4] + Vector3(0.0, 0.66, 0.0)
		_box(_site, (a + b) * 0.5, Vector3(0.03, 0.05, a.distance_to(b)), tape, 
			Basis.looking_at((b - a).normalized(), Vector3.UP))
	var wp: = global_transform.affine_inverse() * docks_work_point()
	_box(_site, wp + Vector3(1.4, 0.55, -1.0), Vector3(2.8, 1.1, 2.0), 
		StructureMat.mat("canvas_flat"), Basis(Vector3.UP, 0.2))
	_box(_site, wp + Vector3(-1.8, 0.4, 0.6), Vector3(1.6, 0.8, 3.2), 
		StructureMat.mat("canvas_flat"), Basis(Vector3.UP, -0.15))























func _box(under: Node3D, at: Vector3, size: Vector3, mat: Material, 
		basis: = Basis.IDENTITY) -> void :
	if under == _structure:







		under = _band_node(_band_for(at.y))
	var batch: BoxBatch = _batches.get(under)
	if batch == null:
		batch = BoxBatch.new()
		_batches[under] = batch




















	var lo: float = size[size.min_axis_index()]
	var cham: float = 0.0 if lo < 0.14 else minf(lo * 0.11, 0.055)
	batch.add(at, size, mat, basis, 
		maxf(maxf(size.x, size.y), size.z) >= 0.52, cham)


func _flush(under: Node3D) -> void :







	if under == _structure:
		for b in _bands.values():
			_flush(b)
	var batch: BoxBatch = _batches.get(under)
	if batch == null:
		return
	batch.flush(under)
	_batches.erase(under)


var _batches: = {}









const BANDS: = ["roof", "upper", "mid", "low"]



const SHED_ORDER: = ["roof", "upper", "mid"]

var _bands: = {}
var _shed_next: = 0







func _band_for(y: float) -> String:
	var h: float = maxf(_hull().y, 0.5)
	var f: = y / h
	if f >= 0.78:
		return "roof"
	if f >= 0.52:
		return "upper"
	if f >= 0.24:
		return "mid"
	return "low"


































func _prune_parts() -> void :
	_stacks = _stacks.filter( func(n) -> bool:
		return is_instance_valid(n) and n.is_inside_tree())
	_door_leaves = _door_leaves.filter( func(n: Node3D) -> bool:
		return is_instance_valid(n) and n.is_inside_tree())
	_fans = _fans.filter( func(n: Node3D) -> bool:
		return is_instance_valid(n) and n.is_inside_tree())
	_turbines = _turbines.filter( func(n: Node3D) -> bool:
		return is_instance_valid(n) and n.is_inside_tree())
	_dishes = _dishes.filter( func(n: Node3D) -> bool:
		return is_instance_valid(n) and n.is_inside_tree())
	if _radar_tilt != null and ( not is_instance_valid(_radar_tilt)
			or not _radar_tilt.is_inside_tree()):
		_radar_tilt = null
	if _door != null and ( not is_instance_valid(_door)
			or not _door.is_inside_tree()):
		_door = null


func _bandify_loose() -> void :
	if _structure == null:
		return
	var loose: Array[Node3D] = []
	for c in _structure.get_children():
		var n: = c as Node3D
		if n == null or _bands.values().has(n):
			continue
		loose.append(n)
	for n in loose:
		var band: = _band_for(_stands_at(n))
		var into: = _band_node(band)



		_structure.remove_child(n)
		into.add_child(n)



func _stands_at(n: Node3D) -> float:
	var box: = AABB()
	var first: = true
	for c in n.get_children():
		var mi: = c as MeshInstance3D
		if mi == null:
			continue
		var a: = mi.get_aabb()
		a.position += mi.position
		if first:
			box = a
			first = false
		else:
			box = box.merge(a)
	var mine: = n as MeshInstance3D
	if mine != null:
		var a2: = mine.get_aabb()
		box = a2 if first else box.merge(a2)
		first = false
	if first:
		return n.position.y
	return n.position.y + box.position.y + box.size.y * 0.5


func _band_node(name: String) -> Node3D:
	var n: Node3D = _bands.get(name)
	if n != null and is_instance_valid(n):
		return n
	n = Node3D.new()
	n.name = name
	_structure.add_child(n)
	_bands[name] = n
	return n


func _mat(col: Color, rough: = 0.9, metallic: = 0.0) -> Material:
	var m: = StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metallic
	return m
