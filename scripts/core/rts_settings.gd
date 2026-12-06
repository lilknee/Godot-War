class_name RtsSettings
extends RefCounted



























































static var _i: RtsSettings = null


static func i() -> RtsSettings:
	if _i == null:


		_i = RtsSettings.new()
	return _i






static func reset_all() -> void :
	_i = RtsSettings.new()









var fob_cost: = 175.0





var fob_price_step: = 0.2





var base_cap_standard: = 4
var base_cap_large: = 5
var base_cap_huge: = 6




var truck_load: = 70.0










var truck_ammo_load: = 1.12






var town_bonus: = 0.3




var delivery_interval: = 18.0




















var truck_cost: = 135.0
var trucks_per_fob: = 2


var ammo_truck_stock: = 6.0




var start_supply: = 735 if UserArgs.args.has("--oldstartsupply") else 840

















var mp_start: = 12.0




var mp_refill: = 1.0













var mp_max: = 20.0




var mp_point_bonus: = 3.0



var point_capture_time: = 40.0











var ammo_mags_mul: = 1.0


var fob_ammo_max: = 12.0



var fob_ammo_drain_time: = 180.0


var crate_charges: = 6


















var tool_cost: = PackedFloat32Array()









static func cost(tool: int) -> float:
	var c: = i().tool_cost
	if tool < 0 or tool >= c.size():
		return 0.0

	return preload("res://scripts/modes/infantry_mode.gd").price(tool, c[tool])


















var grad_min_range: = 45.0
var grad_max_range: = 170.0


var arty_min_range: = 72.0
var arty_max_range: = 260.0






























var unit_cap_on: = UserArgs.args.has("--unitcap")
var unit_cap_base: = 12
var unit_cap_per_fob: = 6
var hull_cap_weight: = 2.0




static func unit_cap(bases: int) -> int:
	var s: = i()
	return s.unit_cap_base + s.unit_cap_per_fob * maxi(bases, 0)



















var ai_budget_us: = 400
















var ai_rate: = 1.0

var ai_rate_offscreen: = 1.0


var ai_think_ms: = 0.0

var squad_hz: = 8.0

var hull_rate: = 1.0




var far_anim_zoom: = 0.0




















var ai_lorry_rush: = 1.0
var ai_save_horizon: = 45.0
var ai_bank_floor: = 30.0
var ai_expand_gap: = 50.0
var ai_base_target: = 1.0


var ai_bridge_tanks: = 1

var ai_diggers: = 2
var ai_works_share: = 0.12



var ai_bunkers: = 1.0




var ai_forward_sheds: = 1.0



var ai_forward_gain: = 120.0
var ai_barracks_max: = 2



var ai_shed_safe: = 1.0



var ai_stuck_wait: = 60.0


var ai_road_guard: = 1


var ai_at_floor: = 2

var ai_atgm_max: = 2

var ai_recon_max: = 2

var ai_tos_max: = 1

var ai_ugv_max: = 2


var ai_ied_max: = 4
var ai_ied_every: = 40.0

var ai_factory_by: = 300.0
var ai_research_by: = 480.0
var ai_helipad_by: = 900.0
var ai_air_answer: = 1.0
var ai_core_men: = 10


var ai_tech_share: = 0.5

var ai_pool_spend: = 0.75
var ai_counter: = 1.0
var ai_armour_share: = 0.35



var ai_men_free: = 24
var ai_men_per_hull: = 5.0
var ai_hull_share: = 0.6
var ai_crew_keep: = 6
var ai_min_men: = 8

var ai_attack_ratio: = 1.5
var ai_raid_ratio: = 1.3
var ai_desperate_ratio: = 1.1
var ai_abort_ratio: = 0.8
var ai_abort_losses: = 0.4
var ai_gather: = 0.8
var ai_mass_wait: = 120.0
var ai_size_margin: = 0.2
var ai_min_group: = 8


var ai_close: = 1.0
var ai_close_men: = 24
var ai_fort_weight: = 0.35
var ai_fog_weight: = 0.5
var ai_unscouted: = 0.5
var ai_attrition: = 1.56


var ai_roof_drop: = 40.0

var ai_think_every: = 3.0
var ai_react_min: = 2.0
var ai_react_max: = 6.0
var ai_attention: = 3
var ai_commit: = 90.0
var ai_momentum: = 0.15
var ai_switch: = 1.25
var ai_cooldown: = 90.0
var ai_max_ops: = 3
var ai_support_cap: = 0.2
var ai_reserve: = 0.15







var ai_pit_hold: = 0.0
var ai_recon_below: = 0.5

var ai_w_points: = 1.2
var ai_w_bases: = 1.0
var ai_w_logistics: = 1.0
var ai_w_defend: = 1.0
var ai_w_counter: = 1.2

var ai_hl_men: = 45.0
var ai_hl_hulls: = 90.0
var ai_hl_static: = 600.0



var ai_hl_post: = 240.0
var ai_rescout: = 120.0



var ai_prior_scale: = 1.0


var ai_scout_pairs: = 1


var ai_preserve_thin: = 1

var ai_danger_life: = 300.0
var ai_danger_avoid: = 3.0
var ai_danger_radius: = 15.0
var ai_danger_men: = 1.0

var ai_director: = 1.0
var ai_quiet_push: = 240.0
var ai_rest: = 75.0
var ai_counterattack: = 1.0
var ai_counter_odds: = 1.0



var ai_rescue_odds: = 1.2
var ai_counter_window: = 60.0
var ai_exploit: = 1.0
var ai_tilt: = 0.2
var ai_feint: = 0.15
var ai_route_spread: = 0.3
var ai_barks: = 1.0

var ai_blue_fires: = 1.3
var ai_blue_care: = 1.1
var ai_red_armour: = 1.4
var ai_red_mass: = 1.25
var ai_reb_raids: = 1.6
var ai_reb_tunnels: = 1.0
var ai_reb_technicals: = 1.5














var fob_hp: = 900.0
var facility_hp: = 700.0
var fob_crumble_at: = 0.72
var facility_crumble_at: = 0.72








var structure_blast_take: = 26.0






var bunker_hp: = 4.8






var build_rate: = 1.2

var digger_speed: = 1.0
var digger_build_hands: = 7.0








var capture_time: = 60.0






var fob_capture_time: = 30.0







var prod_discount: = 0.02


var prod_speed: = 0.25




var train_time: = 1.0






















var map_sprawl: = 2.0





var sprawl_thinning: = 0.75





var open_cover: = 0.4






enum Kind{FLOAT, INT}






























const LIVE_STATE: Array[String] = [
	"start_supply", "ammo_mags_mul", "fob_hp", "facility_hp", 
]













const NEXT_MATCH: Array[String] = ["map_sprawl", "sprawl_thinning", "open_cover"]


const SPEC: Array[Dictionary] = [

	{"id": "fob_cost", "group": "economy", "label": "forward base", 
		"lo": 40.0, "hi": 600.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.fob_cost / SupplyNet.FOB_COST"}, 
	{"id": "fob_price_step", "group": "economy", "label": "each base owned  +x", 
		"lo": 0.0, "hi": 1.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.fob_price_step / SupplyNet.FOB_PRICE_STEP"}, 
	{"id": "base_cap_standard", "group": "economy", "label": "base limit  standard map", 
		"lo": 1.0, "hi": 20.0, "kind": Kind.INT, "live": true, 
		"where": "RtsSettings.base_cap_standard / SupplyNet.base_cap"}, 
	{"id": "base_cap_large", "group": "economy", "label": "base limit  large map", 
		"lo": 1.0, "hi": 20.0, "kind": Kind.INT, "live": true, 
		"where": "RtsSettings.base_cap_large / SupplyNet.base_cap"}, 
	{"id": "base_cap_huge", "group": "economy", "label": "base limit  huge map", 
		"lo": 1.0, "hi": 20.0, "kind": Kind.INT, "live": true, 
		"where": "RtsSettings.base_cap_huge / SupplyNet.base_cap"}, 
	{"id": "truck_load", "group": "economy", "label": "supply per delivery", 
		"lo": 5.0, "hi": 400.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.truck_load / SupplyNet.LOAD"}, 
	{"id": "truck_ammo_load", "group": "economy", "label": "crates per delivery", 
		"lo": 0.0, "hi": 40.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.truck_ammo_load / SupplyNet.AMMO_LOAD"}, 
	{"id": "town_bonus", "group": "economy", "label": "each town held  +x", 
		"lo": 0.0, "hi": 2.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.town_bonus / SupplyNet.TOWN_BONUS"}, 
	{"id": "delivery_interval", "group": "economy", "label": "delivery interval  s", 
		"lo": 4.0, "hi": 120.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.delivery_interval / MatchConfig.rts_delivery"}, 
	{"id": "truck_cost", "group": "economy", "label": "extra lorry", 
		"lo": 10.0, "hi": 400.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.truck_cost"}, 
	{"id": "trucks_per_fob", "group": "economy", "label": "extra lorries per base", 
		"lo": 0.0, "hi": 3.0, "kind": Kind.INT, "live": true, 
		"where": "RtsSettings.trucks_per_fob"}, 
	{"id": "ammo_truck_stock", "group": "economy", "label": "ammo truck's crates", 
		"lo": 1.0, "hi": 12.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.ammo_truck_stock / AmmoTruck.STOCK_MAX"}, 
	{"id": "prod_discount", "group": "economy", "label": "units cheaper per shed", 
		"lo": 0.0, "hi": 0.1, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.prod_discount / SupplyNet.unit_price"}, 
	{"id": "prod_speed", "group": "economy", "label": "cycle faster per shed", 
		"lo": 0.0, "hi": 1.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.prod_speed / SupplyNet.cycle_of"}, 
	{"id": "train_time", "group": "economy", "label": "training time  x", 
		"lo": 0.25, "hi": 4.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.train_time / SupplyNet.cycle_of"}, 
	{"id": "start_supply", "group": "economy", "label": "starting supply", 
		"lo": 0.0, "hi": 4000.0, "kind": Kind.INT, "live": true, 
		"where": "RtsSettings.start_supply / MatchConfig.rts_supply"}, 


	{"id": "mp_start", "group": "manpower", "label": "starting men", 
		"lo": 0.0, "hi": 200.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.mp_start / SupplyNet.setup"}, 
	{"id": "mp_refill", "group": "manpower", "label": "men a minute", 
		"lo": 0.0, "hi": 30.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.mp_refill / SupplyNet.men_rate"}, 
	{"id": "mp_max", "group": "manpower", "label": "most men banked", 
		"lo": 1.0, "hi": 300.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.mp_max / SupplyNet.men_max"}, 
	{"id": "mp_point_bonus", "group": "manpower", "label": "each point held  +men/min", 
		"lo": 0.0, "hi": 20.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.mp_point_bonus / SupplyNet.point_rate"}, 
	{"id": "point_capture_time", "group": "manpower", "label": "point taken after  s", 
		"lo": 5.0, "hi": 180.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.point_capture_time / SupplyNet._tick_points"}, 


	{"id": "ammo_mags_mul", "group": "ammunition", "label": "spare magazines  x", 
		"lo": 0.25, "hi": 5.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.ammo_mags_mul / SoldierClass.mags"}, 
	{"id": "fob_ammo_max", "group": "ammunition", "label": "base store  crates", 
		"lo": 2.0, "hi": 60.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.fob_ammo_max / Fob.AMMO_MAX"}, 
	{"id": "fob_ammo_drain_time", "group": "ammunition", 
		"label": "cut base runs dry in  s", 
		"lo": 20.0, "hi": 900.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.fob_ammo_drain_time / Fob.AMMO_DRAIN"}, 
	{"id": "crate_charges", "group": "ammunition", "label": "men per crate", 
		"lo": 1.0, "hi": 20.0, "kind": Kind.INT, "live": true, 
		"where": "RtsSettings.crate_charges / AmmoCrate.CHARGES"}, 


	{"id": "grad_min_range", "group": "ranges", "label": "grad  minimum  m", 
		"lo": 5.0, "hi": 200.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.grad_min_range / GradLauncher.MIN_RANGE"}, 
	{"id": "grad_max_range", "group": "ranges", "label": "grad  maximum  m", 
		"lo": 60.0, "hi": 900.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.grad_max_range / GradLauncher.MAX_RANGE"}, 
	{"id": "arty_min_range", "group": "ranges", "label": "HOWITZER  minimum  m", 
		"lo": 10.0, "hi": 300.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.arty_min_range / HeavyArtilleryLauncher.HEAVY_MIN_RANGE"}, 
	{"id": "arty_max_range", "group": "ranges", "label": "HOWITZER  maximum  m", 
		"lo": 100.0, "hi": 1400.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.arty_max_range / HeavyArtilleryLauncher.HEAVY_MAX_RANGE"}, 


	{"id": "unit_cap_base", "group": "force", "label": "unit cap  with no base  (--unitcap)", 
		"lo": 0.0, "hi": 80.0, "kind": Kind.INT, "live": true, 
		"where": "RtsSettings.unit_cap_base"}, 
	{"id": "unit_cap_per_fob", "group": "force", "label": "unit cap  per base  (--unitcap)", 
		"lo": 0.0, "hi": 40.0, "kind": Kind.INT, "live": true, 
		"where": "RtsSettings.unit_cap_per_fob"}, 
	{"id": "hull_cap_weight", "group": "force", "label": "a hull counts as", 
		"lo": 0.0, "hi": 8.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.hull_cap_weight"}, 


	{"id": "ai_budget_us", "group": "the general", "label": "general  µs per idle frame", 
		"lo": 50.0, "hi": 3000.0, "kind": Kind.INT, "live": true, 
		"where": "RtsSettings.ai_budget_us / RtsCommander.idle_step"}, 


	{"id": "fob_hp", "group": "structures", "label": "forward base  health", 
		"lo": 100.0, "hi": 4000.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.fob_hp / Fob.MAX_HP"}, 
	{"id": "facility_hp", "group": "structures", "label": "shed  health", 
		"lo": 100.0, "hi": 4000.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.facility_hp / Facility.MAX_HP"}, 
	{"id": "fob_crumble_at", "group": "structures", "label": "base starts to crumble at", 
		"lo": 0.0, "hi": 1.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.fob_crumble_at"}, 
	{"id": "facility_crumble_at", "group": "structures", "label": "shed starts to crumble at", 
		"lo": 0.0, "hi": 1.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.facility_crumble_at"}, 
	{"id": "structure_blast_take", "group": "structures", "label": "blast damage  x", 
		"lo": 0.0, "hi": 200.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.structure_blast_take"}, 
	{"id": "bunker_hp", "group": "structures", "label": "bunker  health (tank rounds)", 
		"lo": 0.5, "hi": 20.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.bunker_hp / Bunker.setup"}, 
	{"id": "build_rate", "group": "structures", "label": "build speed  x", 
		"lo": 0.2, "hi": 4.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.build_rate / TrenchNet._work_rate"}, 
	{"id": "fob_capture_time", "group": "structures", "label": "empty base taken after  s", 
		"lo": 5.0, "hi": 600.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.fob_capture_time / SupplyNet.base_capture_time"}, 
	{"id": "capture_time", "group": "structures", "label": "town taken after  s", 
		"lo": 5.0, "hi": 600.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.capture_time / SupplyNet._tick_towns"}, 




	{"id": "ai_lorry_rush", "group": "commander · economy", "label": "Lorries first", 
		"lo": 0.0, "hi": 1.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "%", 
		"help": "How soon it fills every base's lorry slots. 100% = the moment a base stands.", 
		"where": "RtsSettings.ai_lorry_rush / RtsEconomy"}, 
	{"id": "digger_speed", "group": "structures", "label": "digger  work speed  x", 
		"lo": 0.25, "hi": 4.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.digger_speed / DiggerWork.rate"}, 
	{"id": "digger_build_hands", "group": "structures", "label": "digger  men's labour on a building", 
		"lo": 1.0, "hi": 40.0, "kind": Kind.FLOAT, "live": true, 
		"where": "RtsSettings.digger_build_hands / DiggerWork._tick_site"}, 
	{"id": "ai_diggers", "group": "commander · economy", "label": "Diggers it keeps at most", 
		"lo": 0.0, "hi": 4.0, "kind": Kind.INT, "live": true, "cmd": true, "fmt": "n", 
		"help": "It starts with one. Lost, it buys another once it has men to spare; with more staked than its men are getting through and the bank well over a tank, a second.", 
		"where": "RtsSettings.ai_diggers / RtsDigger.answer"}, 
	{"id": "ai_bridge_tanks", "group": "commander · economy", "label": "Bridge tanks for a cut-off base", 
		"lo": 0.0, "hi": 3.0, "kind": Kind.INT, "live": true, "cmd": true, "fmt": "n", 
		"help": "When the river cuts one of its bases off from supply it builds a docks, then this many bridge tanks, which lay a bridge by themselves. 0 = never.", 
		"where": "RtsSettings.ai_bridge_tanks / RtsEconomy._bridge"}, 
	{"id": "ai_save_horizon", "group": "commander · economy", "label": "Longest it saves for one thing", 
		"lo": 0.0, "hi": 240.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "s", 
		"help": "It saves for a big purchase only if the money comes in within this time; otherwise it buys something useful now.", 
		"where": "RtsSettings.ai_save_horizon / RtsEconomy"}, 
	{"id": "ai_bank_floor", "group": "commander · economy", "label": "Supply kept in hand", 
		"lo": 0.0, "hi": 400.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "sup", 
		"help": "What it keeps in the bank for emergencies.", 
		"where": "RtsSettings.ai_bank_floor / RtsEconomy"}, 
	{"id": "ai_expand_gap", "group": "commander · economy", "label": "Time between new bases", 
		"lo": 0.0, "hi": 300.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "s", 
		"help": "The shortest wait between staking one forward base and the next.", 
		"where": "RtsSettings.ai_expand_gap / RtsEconomy"}, 
	{"id": "ai_base_target", "group": "commander · economy", "label": "Bases it wants", 
		"lo": 0.25, "hi": 1.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "%", 
		"help": "How much of the map's base limit it tries to hold.", 
		"where": "RtsSettings.ai_base_target / RtsEconomy"}, 
	{"id": "ai_works_share", "group": "commander · economy", "label": "Income for defences", 
		"lo": 0.0, "hi": 0.5, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "%", 
		"help": "Share of income for trenches, wire, mines, gun positions and tunnels.", 
		"where": "RtsSettings.ai_works_share / RtsEconomy"}, 
	{"id": "ai_bunkers", "group": "commander · economy", "label": "Bunkers on its fire trench", 
		"lo": 0.0, "hi": 3.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "How many roofed bunkers it lays over each base's dug fire trench, as a share of what its doctrine wants. 0 = never.", 
		"where": "RtsSettings.ai_bunkers / RtsEngineer._stake_extras"}, 
	{"id": "ai_forward_sheds", "group": "commander · economy", "label": "Barracks, tent and factory forward", 
		"lo": 0.0, "hi": 1.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "%", 
		"help": "How far toward the front it puts its barracks, medic tent and factory. 0% = at its rear base, 100% = at the forward-most base that is safe.", 
		"where": "RtsSettings.ai_forward_sheds / RtsCommander.forward_hub"}, 
	{"id": "ai_forward_gain", "group": "commander · economy", "label": "Second barracks when the front is ahead by", 
		"lo": 40.0, "hi": 400.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "m", 
		"help": "It builds a second barracks at its forward base once that base is this much nearer the enemy than the barracks it has.", 
		"where": "RtsSettings.ai_forward_gain / RtsEconomy._forward_barracks"}, 
	{"id": "ai_barracks_max", "group": "commander · economy", "label": "Barracks at most", 
		"lo": 1.0, "hi": 3.0, "kind": Kind.INT, "live": true, "cmd": true, "fmt": "n", 
		"help": "The most barracks it keeps standing.", 
		"where": "RtsSettings.ai_barracks_max / RtsEconomy._forward_barracks"}, 
	{"id": "ai_shed_safe", "group": "commander · economy", "label": "Care with a forward building", 
		"lo": 0.0, "hi": 2.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "How wide a berth a forward barracks, tent or factory gives the enemy it knows of, and how quickly a base under fire stops counting as safe. 0 = no care.", 
		"where": "RtsSettings.ai_shed_safe / RtsCommander.forward_hub"}, 
	{"id": "ai_stuck_wait", "group": "commander · attack", "label": "Let a stuck section go after", 
		"lo": 20.0, "hi": 240.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "s", 
		"help": "A forming attack stops waiting for a section that has not come any closer for this long.", 
		"where": "RtsSettings.ai_stuck_wait / RtsForce"}, 
	{"id": "ai_road_guard", "group": "commander · economy", "label": "Guards on a raided supply road", 
		"lo": 0.0, "hi": 3.0, "kind": Kind.INT, "live": true, "cmd": true, "fmt": "n", 
		"help": "Sections it posts on its own lorry road once a lorry is lost there or enemy armour is seen near it. 0 = never.", 
		"where": "RtsSettings.ai_road_guard / RtsOps"}, 
	{"id": "ai_at_floor", "group": "commander · army", "label": "RPG men it always keeps", 
		"lo": 0.0, "hi": 8.0, "kind": Kind.INT, "live": true, "cmd": true, "fmt": "n", 
		"help": "Anti-tank men it keeps once it knows the enemy has a factory or a hull has hit it, however little armour it has seen.", 
		"where": "RtsSettings.ai_at_floor / RtsCommander._anti_armour_want"}, 
	{"id": "ai_atgm_max", "group": "commander · army", "label": "ATGM teams it keeps at most", 
		"lo": 0.0, "hi": 4.0, "kind": Kind.INT, "live": true, "cmd": true, "fmt": "n", 
		"help": "Spike teams it buys against enemy armour once its RPG men are up: one against two hulls, a second past five. 0 = never.", 
		"where": "RtsSettings.ai_atgm_max / RtsAtgm.want"}, 
	{"id": "ai_recon_max", "group": "commander · army", "label": "Recon pairs it keeps at most", 
		"lo": 0.0, "hi": 4.0, "kind": Kind.INT, "live": true, "cmd": true, "fmt": "n", 
		"help": "Sniper and spotter pairs it buys once its research stands: one at 14 men, another for every 20 more. 0 = never.", 
		"where": "RtsSettings.ai_recon_max / RtsRecon.want"}, 
	{"id": "ai_tos_max", "group": "commander · army", "label": "TOS-1A it keeps at most", 
		"lo": 0.0, "hi": 3.0, "kind": Kind.INT, "live": true, "cmd": true, "fmt": "n", 
		"help": "RED's thermobaric launchers it buys once its research stands, a Grad of its own does and it has seen enemy works, sheds or bases. 0 = never.", 
		"where": "RtsSettings.ai_tos_max / RtsTos.want"}, 
	{"id": "ai_ugv_max", "group": "commander · army", "label": "Land drones it keeps at most", 
		"lo": 0.0, "hi": 6.0, "kind": Kind.INT, "live": true, "cmd": true, "fmt": "n", 
		"help": "The REBELS' land drones it calls in once it has seen enemy armour or works: one for every two enemy tanks, carriers, technicals or batteries seen, else one for their works. They drive themselves in and blow. 0 = never.", 
		"where": "RtsSettings.ai_ugv_max / RtsUgv.want"}, 
	{"id": "ai_ied_max", "group": "commander · army", "label": "IEDs it keeps at most", 
		"lo": 0.0, "hi": 12.0, "kind": Kind.INT, "live": true, "cmd": true, "fmt": "n", 
		"help": "The REBELS' IEDs it keeps planted and staked at once, on the ground the enemy comes over toward its front base. It fires one on two or more of their men or a vehicle, with none of its own near. 0 = never.", 
		"where": "RtsSettings.ai_ied_max / RtsIed._lay"}, 
	{"id": "ai_ied_every", "group": "commander · army", "label": "Seconds between its IEDs", 
		"lo": 5.0, "hi": 300.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "s", 
		"help": "How long the REBELS' general waits after staking one IED before it stakes the next.", 
		"where": "RtsSettings.ai_ied_every / RtsIed._lay"}, 
	{"id": "ai_factory_by", "group": "commander · tech", "label": "Factory by", 
		"lo": 60.0, "hi": 1200.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "s", 
		"help": "When it wants its factory paid for (the rebels: their radar truck).", 
		"where": "RtsSettings.ai_factory_by / RtsEconomy"}, 
	{"id": "ai_research_by", "group": "commander · tech", "label": "Research by", 
		"lo": 60.0, "hi": 1500.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "s", 
		"help": "When it wants its research block paid for.", 
		"where": "RtsSettings.ai_research_by / RtsEconomy"}, 
	{"id": "ai_helipad_by", "group": "commander · tech", "label": "Helipad by", 
		"lo": 120.0, "hi": 2400.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "s", 
		"help": "When it wants a helipad, if its side flies the Hind.", 
		"where": "RtsSettings.ai_helipad_by / RtsEconomy"}, 
	{"id": "ai_air_answer", "group": "commander · tech", "label": "Air against your armour", 
		"lo": 0.0, "hi": 1.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "%", 
		"help": "Once it believes you field armour in strength and no air defence, its helipad and gunship come at once, ahead of the clock and a tank.", 
		"where": "RtsSettings.ai_air_answer / RtsBrain.air_answer"}, 
	{"id": "ai_tech_share", "group": "commander · tech", "label": "Income put by for a building", 
		"lo": 0.1, "hi": 1.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "%", 
		"help": "While a building is due, this share of income is put by for it and the army spends the rest. 100% = everything waits for it.", 
		"where": "RtsSettings.ai_tech_share / RtsEconomy"}, 
	{"id": "ai_core_men", "group": "commander · tech", "label": "Men before it saves for tech", 
		"lo": 4.0, "hi": 30.0, "kind": Kind.INT, "live": true, "cmd": true, "fmt": "n", 
		"help": "It always has at least this many men before it holds money back for a building.", 
		"where": "RtsSettings.ai_core_men / RtsEconomy"}, 
	{"id": "ai_pool_spend", "group": "commander · army", "label": "Spend manpower above", 
		"lo": 0.3, "hi": 1.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "%", 
		"help": "When its manpower pool is fuller than this, it buys men rather than waste the refill.", 
		"where": "RtsSettings.ai_pool_spend / RtsEconomy"}, 
	{"id": "ai_counter", "group": "commander · army", "label": "Builds counters to what it sees", 
		"lo": 0.0, "hi": 2.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "How strongly what it has seen of your army changes what it builds. 0 = ignores it.", 
		"where": "RtsSettings.ai_counter / RtsBrain.mix"}, 
	{"id": "ai_armour_share", "group": "commander · army", "label": "Armour in its army", 
		"lo": 0.0, "hi": 0.8, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "%", 
		"help": "The share of its fighting strength it wants in vehicles.", 
		"where": "RtsSettings.ai_armour_share / RtsEconomy"}, 
	{"id": "ai_men_free", "group": "commander · army", "label": "Men before its first vehicle", 
		"lo": 8.0, "hi": 80.0, "kind": Kind.INT, "live": true, "cmd": true, "fmt": "n", 
		"help": "In a skirmish, the men each of its seats fields with no fighting vehicle at all.", 
		"where": "RtsSettings.ai_men_free / RtsArmyShape.men_allowed"}, 
	{"id": "ai_men_per_hull", "group": "commander · army", "label": "Men for every vehicle", 
		"lo": 1.0, "hi": 20.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "n", 
		"help": "In a skirmish, the men it buys for each fighting vehicle it has. At that number it saves for the next vehicle instead of another squad.", 
		"where": "RtsSettings.ai_men_per_hull / RtsArmyShape.men_allowed"}, 
	{"id": "ai_hull_share", "group": "commander · army", "label": "Income put by for vehicles", 
		"lo": 0.0, "hi": 1.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "%", 
		"help": "In a skirmish, the share of its income it keeps for its next vehicle while it has more men than its vehicles go with.", 
		"where": "RtsSettings.ai_hull_share / RtsArmyShape.step"}, 
	{"id": "ai_crew_keep", "group": "commander · army", "label": "Men kept for tank crews", 
		"lo": 0.0, "hi": 16.0, "kind": Kind.INT, "live": true, "cmd": true, "fmt": "n", 
		"help": "Manpower it holds back so the vehicles it wants can be crewed.", 
		"where": "RtsSettings.ai_crew_keep / RtsEconomy"}, 
	{"id": "ai_min_men", "group": "commander · army", "label": "Never fewer men than", 
		"lo": 0.0, "hi": 40.0, "kind": Kind.INT, "live": true, "cmd": true, "fmt": "n", 
		"help": "Losses below this are replaced before anything else is bought.", 
		"where": "RtsSettings.ai_min_men / RtsEconomy"}, 
	{"id": "ai_attack_ratio", "group": "commander · attack", "label": "Odds it wants before attacking", 
		"lo": 0.8, "hi": 3.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "Its strength over yours, as it estimates it, before an attack goes in. Higher = more careful.", 
		"where": "RtsSettings.ai_attack_ratio / RtsEstimator"}, 
	{"id": "ai_raid_ratio", "group": "commander · attack", "label": "Odds for a raid", 
		"lo": 0.6, "hi": 3.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "The same, for a quick raid on something thinly held.", 
		"where": "RtsSettings.ai_raid_ratio / RtsEstimator"}, 
	{"id": "ai_desperate_ratio", "group": "commander · attack", "label": "Odds when losing", 
		"lo": 0.6, "hi": 2.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "The odds it accepts when it is losing the match. It still attacks together, never in a trickle.", 
		"where": "RtsSettings.ai_desperate_ratio / RtsBrain"}, 
	{"id": "ai_abort_ratio", "group": "commander · attack", "label": "Calls an attack off below", 
		"lo": 0.2, "hi": 1.4, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "Once in contact, it pulls back if the odds it now sees fall below this.", 
		"where": "RtsSettings.ai_abort_ratio / RtsForce"}, 
	{"id": "ai_abort_losses", "group": "commander · attack", "label": "...or after losing", 
		"lo": 0.1, "hi": 0.9, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "%", 
		"help": "Share of an attack's strength it will lose before it pulls back.", 
		"where": "RtsSettings.ai_abort_losses / RtsForce"}, 
	{"id": "ai_gather", "group": "commander · attack", "label": "Gathered before it goes", 
		"lo": 0.3, "hi": 1.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "%", 
		"help": "Share of an attack force that must be at its staging point before all of it goes together.", 
		"where": "RtsSettings.ai_gather / RtsForce"}, 
	{"id": "ai_mass_wait", "group": "commander · attack", "label": "Longest it waits to mass", 
		"lo": 20.0, "hi": 480.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "s", 
		"help": "After this, an attack that still is not strong enough is called off, not sent in piece by piece.", 
		"where": "RtsSettings.ai_mass_wait / RtsForce"}, 
	{"id": "ai_size_margin", "group": "commander · attack", "label": "Extra force over what it needs", 
		"lo": 0.0, "hi": 1.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "%", 
		"help": "How much bigger than the bare minimum it makes an attack.", 
		"where": "RtsSettings.ai_size_margin / RtsForce"}, 
	{"id": "ai_min_group", "group": "commander · attack", "label": "Smallest attack", 
		"lo": 3.0, "hi": 30.0, "kind": Kind.INT, "live": true, "cmd": true, "fmt": "men", 
		"help": "No attack or raid goes in with fewer men than this (a vehicle counts as four).", 
		"where": "RtsSettings.ai_min_group / RtsForce"}, 
	{"id": "ai_close", "group": "commander · attack", "label": "Finishes with everything", 
		"lo": 0.0, "hi": 1.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "1: once its whole army has the odds on one of your bases, all of it goes together and keeps going to your last. 0: never.", 
		"where": "RtsSettings.ai_close / RtsCloser"}, 
	{"id": "ai_close_men", "group": "commander · attack", "label": "Least army it finishes with", 
		"lo": 8.0, "hi": 80.0, "kind": Kind.INT, "live": true, "cmd": true, "fmt": "men", 
		"help": "It does not send everything at a base with fewer men than this (a vehicle counts as its crew's worth).", 
		"where": "RtsSettings.ai_close_men / RtsCloser"}, 
	{"id": "ai_fort_weight", "group": "commander · attack", "label": "Respect for dug-in positions", 
		"lo": 0.0, "hi": 1.5, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "f", 
		"help": "How much stronger your trenches, nests and bunkers make you look to it.", 
		"where": "RtsSettings.ai_fort_weight / RtsEstimator"}, 
	{"id": "ai_fog_weight", "group": "commander · attack", "label": "Fear of the unknown", 
		"lo": 0.0, "hi": 1.5, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "f", 
		"help": "How much it pads its estimate of you when its information is old. High = it scouts before it commits.", 
		"where": "RtsSettings.ai_fog_weight / RtsEstimator"}, 
	{"id": "ai_unscouted", "group": "commander · attack", "label": "Wariness of unscouted ground", 
		"lo": 0.0, "hi": 1.5, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "f", 
		"help": "Extra caution about a target none of its men has ever seen.", 
		"where": "RtsSettings.ai_unscouted / RtsEstimator"}, 
	{"id": "ai_attrition", "group": "commander · attack", "label": "Strength in numbers", 
		"lo": 1.0, "hi": 2.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "f", 
		"help": "How much it believes a bigger force wins out of proportion (1 = linear, 2 = Lanchester's square law).", 
		"where": "RtsSettings.ai_attrition / RtsEstimator"}, 
	{"id": "ai_roof_drop", "group": "commander · attack", "label": "Ropes a lift onto a roof within", 
		"lo": 0.0, "hi": 120.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "m", 
		"help": "How far from a helicopter lift's drop point it looks for a high-rise roof to rope the men onto instead, over the objective and out of the street. 0 = never.", 
		"where": "RtsSettings.ai_roof_drop / RtsAir.start_lift"}, 
	{"id": "ai_think_every", "group": "commander · decisions", "label": "Thinks every", 
		"lo": 1.0, "hi": 12.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "s", 
		"help": "How often it re-plans. Faster is harder.", 
		"where": "RtsSettings.ai_think_every / RtsBrain"}, 
	{"id": "ai_react_min", "group": "commander · decisions", "label": "Reaction time, fastest", 
		"lo": 0.0, "hi": 15.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "s", 
		"help": "The quickest it notices something big happen (a point lost, a base attacked).", 
		"where": "RtsSettings.ai_react_min / RtsBrain"}, 
	{"id": "ai_react_max", "group": "commander · decisions", "label": "Reaction time, slowest", 
		"lo": 0.0, "hi": 30.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "s", 
		"help": "The slowest. Each event is noticed somewhere between the two.", 
		"where": "RtsSettings.ai_react_max / RtsBrain"}, 
	{"id": "ai_attention", "group": "commander · decisions", "label": "Events it handles per 10 s", 
		"lo": 1.0, "hi": 12.0, "kind": Kind.INT, "live": true, "cmd": true, "fmt": "n", 
		"help": "How many big events it can react to at once. Fewer = easier to overwhelm.", 
		"where": "RtsSettings.ai_attention / RtsBrain"}, 
	{"id": "ai_commit", "group": "commander · decisions", "label": "Sticks to a plan for", 
		"lo": 0.0, "hi": 300.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "s", 
		"help": "The least time it keeps its main objective before it may change its mind.", 
		"where": "RtsSettings.ai_commit / RtsBrain"}, 
	{"id": "ai_momentum", "group": "commander · decisions", "label": "Bonus for the current plan", 
		"lo": 0.0, "hi": 0.6, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "f", 
		"help": "How much it favours what it is already doing.", 
		"where": "RtsSettings.ai_momentum / RtsBrain"}, 
	{"id": "ai_switch", "group": "commander · decisions", "label": "A new plan must be better by", 
		"lo": 1.0, "hi": 2.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "How much better a new objective must score before it switches.", 
		"where": "RtsSettings.ai_switch / RtsBrain"}, 
	{"id": "ai_cooldown", "group": "commander · decisions", "label": "Leaves a target alone after failing", 
		"lo": 0.0, "hi": 300.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "s", 
		"help": "After an attack fails it will not go straight back at the same place.", 
		"where": "RtsSettings.ai_cooldown / RtsBrain"}, 
	{"id": "ai_max_ops", "group": "commander · decisions", "label": "Operations at once", 
		"lo": 1.0, "hi": 6.0, "kind": Kind.INT, "live": true, "cmd": true, "fmt": "n", 
		"help": "Its main attack plus side jobs (raids, recon, counter-attacks) running at the same time.", 
		"where": "RtsSettings.ai_max_ops / RtsForce, RtsOps"}, 
	{"id": "ai_support_cap", "group": "commander · decisions", "label": "Most of its army on side jobs", 
		"lo": 0.0, "hi": 0.5, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "%", 
		"help": "The main attack gets the rest. Keeps it from splitting its army everywhere.", 
		"where": "RtsSettings.ai_support_cap / RtsOps"}, 
	{"id": "ai_pit_hold", "group": "commander · army", "label": "Tanks kept dug in", 
		"lo": 0.0, "hi": 1.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "%", 
		"help": "The share of its tanks it keeps hull-down in its tank pits while it attacks somewhere else. A tank whose gun reaches the fight always stays in its pit and fires from there.", 
		"where": "RtsSettings.ai_pit_hold / RtsArmour.plan"}, 
	{"id": "ai_reserve", "group": "commander · decisions", "label": "Kept back in reserve", 
		"lo": 0.0, "hi": 0.5, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "%", 
		"help": "Share of its men kept home to answer an attack.", 
		"where": "RtsSettings.ai_reserve / RtsWar.command"}, 
	{"id": "ai_recon_below", "group": "commander · decisions", "label": "Scouts first when it knows less than", 
		"lo": 0.0, "hi": 1.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "%", 
		"help": "If its picture of a target is weaker than this, it sends a probe before the attack.", 
		"where": "RtsSettings.ai_recon_below / RtsBrain"}, 
	{"id": "ai_w_points", "group": "commander · targets", "label": "Capture points", 
		"lo": 0.0, "hi": 3.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "How much it wants the capture points.", 
		"where": "RtsSettings.ai_w_points / RtsBrain"}, 
	{"id": "ai_w_bases", "group": "commander · targets", "label": "Your bases", 
		"lo": 0.0, "hi": 3.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "How much it wants to attack your bases and buildings.", 
		"where": "RtsSettings.ai_w_bases / RtsBrain"}, 
	{"id": "ai_w_logistics", "group": "commander · targets", "label": "Your supply lorries", 
		"lo": 0.0, "hi": 3.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "How much it goes after your lorries and supply roads.", 
		"where": "RtsSettings.ai_w_logistics / RtsOps"}, 
	{"id": "ai_w_defend", "group": "commander · targets", "label": "Defending its own", 
		"lo": 0.0, "hi": 3.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "How much it answers an attack on its bases and points.", 
		"where": "RtsSettings.ai_w_defend / RtsBrain"}, 
	{"id": "ai_w_counter", "group": "commander · targets", "label": "Counter-attacks", 
		"lo": 0.0, "hi": 3.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "How much it hits back right after your attack fails.", 
		"where": "RtsSettings.ai_w_counter / RtsBrain"}, 
	{"id": "ai_hl_men", "group": "commander · intel", "label": "Remembers your men for", 
		"lo": 5.0, "hi": 300.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "s", 
		"help": "Half-life of a sighting of your infantry. It only knows what its men have seen.", 
		"where": "RtsSettings.ai_hl_men / RtsIntel"}, 
	{"id": "ai_hl_hulls", "group": "commander · intel", "label": "Remembers your vehicles for", 
		"lo": 5.0, "hi": 600.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "s", 
		"help": "Half-life of a sighting of your vehicles.", 
		"where": "RtsSettings.ai_hl_hulls / RtsIntel"}, 
	{"id": "ai_hl_static", "group": "commander · intel", "label": "Remembers your defences for", 
		"lo": 30.0, "hi": 3600.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "s", 
		"help": "Half-life of a sighting of your gun positions, towers and minefields.", 
		"where": "RtsSettings.ai_hl_static / RtsIntel"}, 
	{"id": "ai_hl_post", "group": "commander · intel", "label": "Remembers your dug-in men for", 
		"lo": 30.0, "hi": 900.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "s", 
		"help": "Half-life of a sighting of your men who stay put: a village, a trench, a point.", 
		"where": "RtsSettings.ai_hl_post / RtsIntel"}, 
	{"id": "ai_rescout", "group": "commander · intel", "label": "Looks again every", 
		"lo": 20.0, "hi": 600.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "s", 
		"help": "How often it sends another look at what it has not seen lately.", 
		"where": "RtsSettings.ai_rescout / RtsForce._probe_cool"}, 
	{"id": "ai_prior_scale", "group": "commander · intel", "label": "Unseen enemy sized by", 
		"lo": 0.0, "hi": 3.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "What it assumes of a side it has not seen: its own purchases times this, less the men it has seen die. 0 trusts its eyes alone.", 
		"where": "RtsSettings.ai_prior_scale / RtsBrain.prior_men"}, 
	{"id": "ai_scout_pairs", "group": "commander · intel", "label": "Pairs out looking", 
		"lo": 0.0, "hi": 2.0, "kind": Kind.INT, "live": true, "cmd": true, "fmt": "n", 
		"help": "Two-man pairs it keeps out on their half of the map from the second minute, never recruited, sent again when lost. 0 = none.", 
		"where": "RtsSettings.ai_scout_pairs / RtsScout"}, 
	{"id": "ai_preserve_thin", "group": "commander · economy", "label": "Preserves ammo when crates run thin", 
		"lo": 0.0, "hi": 1.0, "kind": Kind.INT, "live": true, "cmd": true, "fmt": "n", 
		"help": "1: while every base of its is short of crates, its sections and hulls that are not attacking fire sparingly (the cards' PRESERVE AMMO). 0: never.", 
		"where": "RtsSettings.ai_preserve_thin / RtsAmmoOrders"}, 
	{"id": "ai_danger_life", "group": "commander · danger", "label": "Remembers a kill zone for", 
		"lo": 30.0, "hi": 1800.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "s", 
		"help": "Half-life of the memory of where its men died to mines or to fire it never saw.", 
		"where": "RtsSettings.ai_danger_life / RtsDanger"}, 
	{"id": "ai_danger_avoid", "group": "commander · danger", "label": "Avoids kill zones", 
		"lo": 0.0, "hi": 10.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "f", 
		"help": "How hard it routes attacks and staging round places that cost it men. 0 = walks straight back in.", 
		"where": "RtsSettings.ai_danger_avoid / RtsDanger"}, 
	{"id": "ai_danger_radius", "group": "commander · danger", "label": "Kill-zone size", 
		"lo": 5.0, "hi": 40.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "m", 
		"help": "How far round each loss it marks as dangerous.", 
		"where": "RtsSettings.ai_danger_radius / RtsDanger"}, 
	{"id": "ai_danger_men", "group": "commander · danger", "label": "Men counted where its men died", 
		"lo": 0.0, "hi": 3.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "Unseen defenders it counts at ground that killed its men lately, per man lost there; 0 trusts its eyes alone.", 
		"where": "RtsSettings.ai_danger_men / RtsBrain.defence"}, 
	{"id": "ai_director", "group": "commander · pacing", "label": "Pacing", 
		"lo": 0.0, "hi": 1.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "%", 
		"help": "Breathers after big fights and a push when nothing happens. 0 = relentless.", 
		"where": "RtsSettings.ai_director / RtsBrain"}, 
	{"id": "ai_quiet_push", "group": "commander · pacing", "label": "Pushes after a quiet spell of", 
		"lo": 30.0, "hi": 900.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "s", 
		"help": "With nothing happening for this long, it accepts slightly worse odds to make something happen.", 
		"where": "RtsSettings.ai_quiet_push / RtsBrain"}, 
	{"id": "ai_rest", "group": "commander · pacing", "label": "Breather after a big fight", 
		"lo": 0.0, "hi": 300.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "s", 
		"help": "How long it rebuilds and re-stages before the next big attack.", 
		"where": "RtsSettings.ai_rest / RtsBrain"}, 
	{"id": "ai_counterattack", "group": "commander · pacing", "label": "Counter-attacks a failed push", 
		"lo": 0.0, "hi": 1.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "%", 
		"help": "When your attack on it fails, it hits back at once with easier odds.", 
		"where": "RtsSettings.ai_counterattack / RtsBrain"}, 
	{"id": "ai_counter_odds", "group": "commander · pacing", "label": "Odds a counter-attack needs", 
		"lo": 0.0, "hi": 3.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "A hit on its base is answered only at these odds against what it believes is there; a base being taken is answered whatever they are.", 
		"where": "RtsSettings.ai_counter_odds / RtsOps"}, 
	{"id": "ai_rescue_odds", "group": "commander · pacing", "label": "Odds a prisoner raid needs", 
		"lo": 0.0, "hi": 3.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "It goes for a pen holding its men only at these odds against what it believes guards the pen.", 
		"where": "RtsSettings.ai_rescue_odds / RtsOps"}, 
	{"id": "ai_counter_window", "group": "commander · pacing", "label": "...for", 
		"lo": 0.0, "hi": 240.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "s", 
		"help": "How long that chance stays open.", 
		"where": "RtsSettings.ai_counter_window / RtsBrain"}, 
	{"id": "ai_exploit", "group": "commander · pacing", "label": "Pushes on after a win", 
		"lo": 0.0, "hi": 1.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "%", 
		"help": "After winning a fight it goes for the next objective before you rebuild.", 
		"where": "RtsSettings.ai_exploit / RtsBrain"}, 
	{"id": "ai_tilt", "group": "commander · pacing", "label": "Takes a defeat to heart", 
		"lo": 0.0, "hi": 0.6, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "f", 
		"help": "After a failed attack a careful general gets more careful and an aggressive one angrier, for two minutes.", 
		"where": "RtsSettings.ai_tilt / RtsBrain"}, 
	{"id": "ai_feint", "group": "commander · pacing", "label": "Feints before a big attack", 
		"lo": 0.0, "hi": 1.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "%", 
		"help": "Chance it sends a small decoy at another place first.", 
		"where": "RtsSettings.ai_feint / RtsForce"}, 
	{"id": "ai_route_spread", "group": "commander · pacing", "label": "Varies its routes", 
		"lo": 0.0, "hi": 1.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "%", 
		"help": "How much it varies the direction its attacks come from.", 
		"where": "RtsSettings.ai_route_spread / RtsForce"}, 
	{"id": "ai_barks", "group": "commander · pacing", "label": "Radio chatter", 
		"lo": 0.0, "hi": 1.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "%", 
		"help": "How often its men call out what the commander is doing, where you can see them.", 
		"where": "RtsSettings.ai_barks / RtsBrain.bark"}, 
	{"id": "ai_blue_fires", "group": "commander · factions", "label": "BLUE: artillery, drones and air", 
		"lo": 0.0, "hi": 3.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "BLUE fights combined arms: how much it leans on mortars, drones, batteries and the Hind.", 
		"where": "RtsSettings.ai_blue_fires / RtsBrain.doctrine"}, 
	{"id": "ai_blue_care", "group": "commander · factions", "label": "BLUE: caution", 
		"lo": 0.5, "hi": 2.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "BLUE is a small professional army: how much better odds it wants than the others.", 
		"where": "RtsSettings.ai_blue_care / RtsBrain.doctrine"}, 
	{"id": "ai_red_armour", "group": "commander · factions", "label": "RED: armour", 
		"lo": 0.0, "hi": 3.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "RED's armoured fist: how much it leans on tanks and carriers.", 
		"where": "RtsSettings.ai_red_armour / RtsBrain.doctrine"}, 
	{"id": "ai_red_mass", "group": "commander · factions", "label": "RED: bigger attacks", 
		"lo": 0.5, "hi": 2.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "RED attacks in mass: how much bigger its attacks are.", 
		"where": "RtsSettings.ai_red_mass / RtsBrain.doctrine"}, 
	{"id": "ai_reb_raids", "group": "commander · factions", "label": "REBELS: raids and ambushes", 
		"lo": 0.0, "hi": 3.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "The rebels' guerrilla war: how much they raid your lorries and lie in ambush.", 
		"where": "RtsSettings.ai_reb_raids / RtsBrain.doctrine"}, 
	{"id": "ai_reb_tunnels", "group": "commander · factions", "label": "REBELS: tunnels", 
		"lo": 0.0, "hi": 3.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "How much the rebels put into their tunnels.", 
		"where": "RtsSettings.ai_reb_tunnels / RtsBrain.doctrine"}, 
	{"id": "ai_reb_technicals", "group": "commander · factions", "label": "REBELS: technicals", 
		"lo": 0.0, "hi": 3.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "How much the rebels swarm with technicals.", 
		"where": "RtsSettings.ai_reb_technicals / RtsBrain.doctrine"}, 


	{"id": "map_sprawl", "group": "the map", "label": "countryside  x", 
		"lo": 1.0, "hi": 3.0, "kind": Kind.FLOAT, "live": false, 
		"where": "RtsSettings.map_sprawl"}, 
	{"id": "sprawl_thinning", "group": "the map", "label": "outer cover thinning", 
		"lo": 0.0, "hi": 1.0, "kind": Kind.FLOAT, "live": false, 
		"where": "RtsSettings.sprawl_thinning"}, 
	{"id": "open_cover", "group": "the map", "label": "open country cover  x", 
		"lo": 0.0, "hi": 1.0, "kind": Kind.FLOAT, "live": false, 
		"where": "RtsSettings.open_cover / Arena.OPEN_COVER"}, 



	{"id": "ai_rate", "group": "performance tests", "label": "AI thinking speed", 
		"lo": 0.25, "hi": 2.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "How often every soldier looks around and decides. 1.00x is the game as it was; lower is lighter on the CPU and slower to react.", 
		"where": "RtsSettings.ai_rate / SoldierBrain._rate_div"}, 
	{"id": "ai_rate_offscreen", "group": "performance tests", "label": "AI speed off screen", 
		"lo": 0.25, "hi": 1.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "The same again for soldiers you cannot see. 1.00x = no difference.", 
		"where": "RtsSettings.ai_rate_offscreen / SoldierBrain._rate_div"}, 
	{"id": "ai_think_ms", "group": "performance tests", "label": "AI time each frame", 
		"lo": 0.0, "hi": 16.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "ms", 
		"help": "How much of every frame the soldiers' decisions may use. AUTO is the game's own (about 2 ms in a big battle). More = sharper AI, fewer frames.", 
		"where": "RtsSettings.ai_think_ms / Game._ai_budget_us"}, 
	{"id": "squad_hz", "group": "performance tests", "label": "Squad orders a second", 
		"lo": 2.0, "hi": 8.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "n", 
		"help": "How often each squad leader updates his section's orders. 8 is the game as it was.", 
		"where": "RtsSettings.squad_hz / Squad._coord_interval"}, 
	{"id": "hull_rate", "group": "performance tests", "label": "Tank thinking speed", 
		"lo": 0.25, "hi": 1.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "x", 
		"help": "How often tanks and other vehicles pick targets and re-plan their routes. 1.00x is the game as it was.", 
		"where": "RtsSettings.hull_rate / Vehicle._hull_dt"}, 
	{"id": "far_anim_zoom", "group": "performance tests", "label": "Slower animation past zoom", 
		"lo": 0.0, "hi": 176.0, "kind": Kind.FLOAT, "live": true, "cmd": true, "fmt": "zoom", 
		"help": "Zoomed out past this, soldiers' animation plays at half rate, and at a third past half as far again. OFF = never. A match starts at about 33; fully out is 176.", 
		"where": "RtsSettings.far_anim_zoom / Soldier._update_anim_lod"}, 
]





static var _code: Dictionary = {}


static func code_value(id: String) -> Variant:
	if _code.is_empty():
		var fresh: = RtsSettings.new()
		for e in SPEC:
			_code[e.id] = fresh.get(e.id)
		_code["tool_cost"] = fresh.tool_cost.duplicate()
	return _code.get(id)


func _init() -> void :



	tool_cost.resize(CommandLayer.TOOL_COST.size())
	for t in CommandLayer.TOOL_COST.size():
		tool_cost[t] = float(CommandLayer.TOOL_COST[t])

	if UserArgs.args.has("--oldtrenchcost"):
		tool_cost[CommandLayer.Tool.TRENCH] = 3.0
