class_name CommanderPersonality
extends RefCounted



























































const DEFAULT_UP: = preload("res://scripts/logistics/default_up.gd")
enum Kind{BALANCED, CREATIVE, TURTLE, AGGRESSOR, ANY}

const KIND_NAME: = ["BALANCED", "CREATIVE", "TURTLE", "AGGRESSOR", "ANY"]


const KIND_NOTE: = [
	"plays the mode straight: expand, produce, hold what it has.", 
	"goes for the supply graph, digs ambushes forward, feints and shells ahead of its assaults.", 
	"fortifies everything, expands late, and makes taking a base expensive.", 
	"expands toward you, builds armour early, and digs almost nothing.", 
	"one of the four, drawn for this match and never quite the same twice.", 
]


const JITTER: = 0.25


const _GONE_DRAWS: = {"wire_ratio": 1, "op_escort": 1}

var kind: int = Kind.BALANCED
var title: = "BALANCED"


var archetype: int = Kind.BALANCED


var drift: = 0.0





var replan: = 3.5





var reserve: = 60.0







var expand_threshold: = 0.0



var expand_gap: = 0.0


var max_bases: = 5


var factory_at_bases: = 2
var research_at_bases: = 2













var helipad_at_bases: = 4
var wants_helipad: = true




var medic_tent_at_bases: = 2


var barracks_per_base: = 0.5


var factory_per_base: = 0.34






var w_value: = 1.0
var w_forward: = 0.55
var w_threat: = 1.3
var w_chain: = 0.55
var w_labour: = 2.2
var w_road: = 2.4


















var dig_budget: = 0.3



var belt_arc: = 0.42






var belts_after_factory: = false







var share_army: = 0.45
var share_ground: = 0.3
var share_industry: = 0.3
var share_works: = 0.1



var wave_men: = 14

var wave_break: = 0.35


var guard_per_base: = 0.25






var plan_raid: = 1.0
var plan_assault: = 1.0
var plan_armour: = 1.0
var plan_air: = 1.0
var plan_combined: = 1.0
var force_size: = 1.0
var form_max: = 150.0
var early_bases: = 3









var core_men: = 20

var core_men_before: = 14


var wire_ratio: = 0.55





var net_every: = 5








var wall_cells: = 8















var ambush_lines: = 1










var wants_grads: = 1













var wants_drones: = 2














var wants_mortars: = 1


var prep_fire: = false

var counter_battery: = false


var grad_hold: = 0



















var storm_appetite: = 1.0
var raid_appetite: = 1.0


var raid_cut_bonus: = 1.6


var interdict: = 0.0

var feint: = false



























var assault_sections: = 2
















var assault_score: = 0.6



var assault_max: = 3



var commit: = 0.72


var armour_post: = 1.0




















var infantry_mix: Array[float] = [1.0, 0.55, 0.3, 0.2, 0.0, 0.0, 0.18, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]


var armour_mix: Array[float] = [0.38, 0.32, 0.0, 0.14, 0.16, 0.0]





var thin_ammo: = 0.35







var attack_ammo: = 0.34












var withdraw_at: = 0.5



var reserve_at: = 3


var op_recon: = 1.0
var op_air_assault: = 1.0
var op_road_raid: = 1.0
var op_counter: = 1.0
var op_escort: = 0.8









var op_tunnel_clear: = 1.0
var op_tunnel_raid: = 1.0



var op_ambush: = 1.0
var tunnel_share: = 0.55


var riders: = true



var towers: = 1
var nests: = 2
var pits: = 1






var pit_hold: = 1.0
var trap_cells: = 8


var mines_defile: = 4




var dumps: = 1



var bunkers: = 1
var houses: = true


var temperature: = 0.5






















var flags_first: = 0.0
var post_appetite: = 1.0
var medic_rebuy: = 0.0
var medic_most: = 0
var medic_care: = 0.0
var stake_patience: = 1.0
var w_haul: = 0.0
var plan_rush: = 0.0
var flank_wide: = 0.0
var adapt: = 0.0
var squad_save: = 0.0
var press_on: = 0.0


var plan_smoke: = 0.0

const STRATEGY: = ["flags_first", "post_appetite", "medic_rebuy", "medic_most", "medic_care", "stake_patience", 
	"w_haul", "plan_rush", "flank_wide", "adapt", "squad_save", "press_on", "plan_smoke"]




func copy() -> CommanderPersonality:
	var p: = CommanderPersonality.new()
	for prop in get_property_list():
		if int(prop.usage) & PROPERTY_USAGE_SCRIPT_VARIABLE == 0:
			continue
		var name: String = prop.name
		var v = get(name)
		if v is Array:
			p.set(name, (v as Array).duplicate())
		else:
			p.set(name, v)
	return p



func label() -> String:
	if kind == Kind.ANY:
		return "%s~%.2f" % [KIND_NAME[archetype].to_lower(), drift]
	return title.to_lower()









static func make(of_kind: int, seed_v: int = -1) -> CommanderPersonality:
	var p: = CommanderPersonality.new()
	p.kind = clampi(of_kind, 0, KIND_NAME.size() - 1)
	p.title = KIND_NAME[p.kind]
	if p.kind == Kind.ANY:
		var rng: = RandomNumberGenerator.new()
		if seed_v >= 0:
			rng.seed = seed_v * 7919 + 13
		else:
			rng.randomize()
		var arch: = rng.randi_range(0, Kind.ANY - 1)
		var base: = make(arch)
		base.kind = Kind.ANY
		base.title = KIND_NAME[Kind.ANY]
		base.archetype = arch
		base._jitter(rng)
		return base
	p.archetype = p.kind
	match p.kind:
		Kind.CREATIVE:





			p.replan = 3.0
			p.reserve = 45.0



			p.expand_threshold = -0.35
			p.expand_gap = 26.0
			p.max_bases = 6
			p.factory_at_bases = 2
			p.research_at_bases = 2



			p.helipad_at_bases = 3
			p.barracks_per_base = 0.55
			p.factory_per_base = 0.4




			p.w_forward = 0.95
			p.w_labour = 1.75
			p.w_threat = 1.05
			p.dig_budget = 0.38
			p.belt_arc = 0.46


			p.wall_cells = 10
			p.wire_ratio = 0.7
			p.net_every = 4
			p.ambush_lines = 2
			p.wants_grads = 2




			p.wants_drones = 3


			p.wants_mortars = 2
			p.prep_fire = true
			p.counter_battery = true
			p.grad_hold = 12
			p.raid_appetite = 1.15
			p.raid_cut_bonus = 2.6




			p.storm_appetite = 0.85
			p.interdict = 1.35
			p.feint = true



			p.commit = 0.62
			p.armour_post = 0.92





			p.assault_sections = 2
			p.assault_max = 2






			p.infantry_mix = [1.0, 0.7, 0.42, 0.34, 0.0, 0.0, 0.34, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
			p.armour_mix = [0.27, 0.33, 0.0, 0.25, 0.15, 0.0]
			p.attack_ammo = 0.4


			p.op_air_assault = 1.4
			p.op_road_raid = 1.3
			p.op_ambush = 1.4
			p.temperature = 0.7
			p.nests = 2
			p.towers = 1
			p.mines_defile = 6




			p.share_army = 0.45
			p.share_ground = 0.35
			p.share_industry = 0.3
			p.share_works = 0.12
			p.wave_men = 12
			p.wave_break = 0.35
			p.guard_per_base = 0.2


			p.plan_raid = 1.3
			p.plan_assault = 0.8
			p.plan_armour = 0.9
			p.plan_air = 1.6
			p.plan_combined = 1.1
			p.early_bases = 4


			p.core_men = 18
			p.core_men_before = 12
		Kind.TURTLE:
			p.reserve = 95.0
			p.expand_threshold = 0.25
			p.expand_gap = 55.0
			p.max_bases = 4
			p.factory_at_bases = 2
			p.research_at_bases = 1













			p.wants_helipad = true
			p.helipad_at_bases = 4
			p.w_forward = 0.15
			p.w_threat = 1.85
			p.w_labour = 2.4
			p.dig_budget = 0.5
			p.belt_arc = 0.72
			p.wire_ratio = 0.85


			p.wall_cells = 16
			p.net_every = 3




			p.ambush_lines = 2
			p.wants_grads = 2



			p.wants_mortars = 2


			p.wants_drones = 2
			p.grad_hold = 18
			p.counter_battery = true
			p.raid_appetite = 0.45
			p.interdict = 0.0




			p.storm_appetite = 1.35
			p.commit = 0.55
			p.armour_post = 1.25



			p.assault_sections = 4
			p.assault_score = 1.0
			p.assault_max = 4



			p.infantry_mix = [1.0, 0.9, 0.2, 0.45, 0.0, 0.0, 0.26, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
			p.armour_mix = [0.28, 0.22, 0.0, 0.38, 0.12, 0.0]


			p.withdraw_at = 0.6
			p.reserve_at = 2
			p.op_air_assault = 0.0
			p.op_road_raid = 0.5
			p.op_counter = 1.4

			p.op_ambush = 1.3
			p.temperature = 0.25
			p.towers = 2
			p.nests = 3
			p.pits = 2
			p.pit_hold = 1.8
			p.trap_cells = 14
			p.mines_defile = 8
			p.dumps = 2
			p.bunkers = 2



			p.share_army = 0.35
			p.share_ground = 0.25
			p.share_industry = 0.25
			p.share_works = 0.3
			p.wave_men = 22
			p.wave_break = 0.5
			p.guard_per_base = 0.5


			p.plan_raid = 0.5
			p.plan_assault = 1.3
			p.plan_armour = 0.9
			p.plan_air = 0.5
			p.plan_combined = 1.5
			p.force_size = 1.35
			p.form_max = 220.0


			p.core_men = 22
			p.core_men_before = 16
		Kind.AGGRESSOR:
			p.reserve = 30.0
			p.expand_threshold = -0.2
			p.expand_gap = 18.0
			p.max_bases = 6
			p.factory_at_bases = 1
			p.research_at_bases = 3
			p.helipad_at_bases = 3
			p.barracks_per_base = 0.7
			p.factory_per_base = 0.5
			p.w_forward = 1.3
			p.w_threat = 0.7
			p.w_labour = 1.6




			p.dig_budget = 0.12


			p.wall_cells = 3
			p.belt_arc = 0.24
			p.belts_after_factory = true



			p.share_army = 0.55
			p.share_ground = 0.25
			p.share_industry = 0.35
			p.share_works = 0.04
			p.wave_men = 9
			p.wave_break = 0.25
			p.guard_per_base = 0.0


			p.plan_raid = 1.4
			p.plan_assault = 0.9
			p.plan_armour = 1.5
			p.plan_air = 1.3
			p.plan_combined = 0.9
			p.force_size = 0.85
			p.form_max = 110.0

			p.core_men = 24
			p.core_men_before = 16
			p.net_every = 0
			p.ambush_lines = 0




			p.wants_grads = 1
			p.wants_mortars = 1


			p.wants_drones = 2
			p.raid_appetite = 1.5
			p.interdict = 0.0
			p.storm_appetite = 1.25
			p.commit = 0.9
			p.armour_post = 0.8




			p.assault_sections = 3
			p.assault_score = 0.25
			p.assault_max = 4


			p.infantry_mix = [1.0, 0.6, 0.15, 0.1, 0.0, 0.0, 0.1, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
			p.armour_mix = [0.42, 0.3, 0.0, 0.0, 0.28, 0.0]

			p.withdraw_at = 0.3
			p.reserve_at = 5
			p.op_road_raid = 1.5
			p.op_air_assault = 1.2
			p.op_counter = 0.8
			p.op_ambush = 0.6
			p.temperature = 0.9
			p.towers = 0
			p.nests = 1
			p.pits = 0
			p.pit_hold = 0.3
			p.trap_cells = 0
			p.mines_defile = 0
			p.dumps = 0
			p.bunkers = 0
			p.houses = false
		_:
			pass

	DEFAULT_UP.apply(p)
	return p







func _jitter(rng: RandomNumberGenerator) -> void :
	var total: = 0.0
	var n: = 0
	for prop in get_property_list():
		if int(prop.usage) & PROPERTY_USAGE_SCRIPT_VARIABLE == 0:
			continue
		var name: String = prop.name
		if name in ["kind", "title", "archetype", "drift", "temperature"]:
			continue

		if name in STRATEGY:
			continue
		var v = get(name)
		if v is float:
			var k: = 1.0 + rng.randf_range( - JITTER, JITTER)
			set(name, float(v) * k)
			total += absf(k - 1.0)
			n += 1
		elif v is int and int(v) > 1 and not name.begins_with("wants_"):


			var d: = rng.randi_range(-1, 1)
			set(name, maxi(int(v) + d, 0))
		elif v is Array:
			var arr: Array = (v as Array).duplicate()
			for i in arr.size():
				if arr[i] is float and float(arr[i]) > 0.0:
					arr[i] = float(arr[i]) * (1.0 + rng.randf_range( - JITTER, JITTER))
			set(name, arr)
		for _i in int(_GONE_DRAWS.get(name, 0)):
			var gone: = 1.0 + rng.randf_range( - JITTER, JITTER)
			total += absf(gone - 1.0)
			n += 1
	temperature = clampf(temperature * (1.0 + rng.randf_range( - JITTER, JITTER)), 
		0.15, 1.5)
	drift = total / maxf(float(n), 1.0)




static func from_name(s: String) -> int:
	var want: = s.strip_edges().to_upper()
	for i in KIND_NAME.size():
		if KIND_NAME[i] == want:
			return i
	return -1
