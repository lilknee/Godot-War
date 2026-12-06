class_name SoldierClass
extends RefCounted
















































enum Kind{RIFLEMAN, LMG, MARKSMAN, MEDIC, SUPPORT, ROCKET, DRONE, 
	MORTAR, MORTAR_AMMO, MEDEVAC, ENGINEER, CREW, PORTER, MANPADS, 
	ATGM, ATGM_AMMO, SNIPER, SPOTTER}

const NAME: = ["RIFLEMAN", "GUNNER", "MARKSMAN", "MEDIC", "SUPPORT", "ROCKET", 
	"DRONE OP", "MORTAR NO.1", "MORTAR NO.2", "MEDEVAC", "ENGINEER", "TANK CREW", 
	"PORTER", "MANPADS", "ATGM GUNNER", "ATGM NO.2", "SNIPER", "SPOTTER"]
const TAG: = ["RFL", "LMG", "DMR", "MED", "SUP", "RPG", "FPV", "MTR", "AMM", "EVC", 
	"ENG", "CRW", "PTR", "SAM", "ATG", "AT2", "SNP", "SPT"]








const COLOUR: = ["#555", "#a4441c", "#1c5f8a", "#1c7a4a", "#6a5a1c", "#7a3a8a", 
	"#1c7a7a", "#8a6a1c", "#6a4a2a", "#8a2a2a", "#5a6a2a", "#3a3a3a", "#7a5a3a", 
	"#2a6a8a", "#6a2a3a", "#5a3a2a", "#4a5a32", "#5a6440"]


















const MORTAR_PAIR: = [Kind.MORTAR, Kind.MORTAR_AMMO]








const LMG_AIR_HIT: = 1.3




const SQUAD_TEMPLATE: = [Kind.LMG, Kind.MEDIC, Kind.RIFLEMAN, Kind.MARKSMAN, 
	Kind.SUPPORT]

var kind: = Kind.RIFLEMAN



const OLD_MAGS: = [4, 4, 4, 4, 4, 3, 2, 2, 3, 2, 3, 2, 2, 3, 2, 3, 4, 3]
static var old_mags: = UserArgs.args.has("--oldmags")










const SPARES: = 8
const GUNNER_SPARES: = 12
static var old_spares: = UserArgs.args.has("--oldspares")






const FRONT_SPARES: = 5
const FRONT_GUNNER_SPARES: = 8
static var front_mags_on: bool = not UserArgs.args.has("--oldfrontmags")
static var front_load: = false




static var reach_scale: = 1.0







const SIGHT_K: = 1.4
static var old_sight: = UserArgs.args.has("--oldsight")



static var old_rifle_rockets: = UserArgs.args.has("--oldriflerockets")




static var old_gunner_sight: = UserArgs.args.has("--oldgunnersight") or UserArgs.args.has("--oldinfantryfight")









const GUNNER_DAMAGE_K: = 1.4
const MARKSMAN_SIGHT: = 74.0
static var old_gunner_damage: bool = UserArgs.args.has("--oldgunner") or UserArgs.args.has("--oldgunnerdamage")
static var old_gunner_reach: bool = UserArgs.args.has("--oldgunner") or UserArgs.args.has("--oldgunnerreach")
static var old_rifle_squad: bool = UserArgs.args.has("--oldgunner") or UserArgs.args.has("--oldriflesquad")

const OLD_RIFLE_SQUAD: = ["RIFLEMAN", "LMG", "ROCKET", "RIFLEMAN", "MEDIC", "LMG", "MARKSMAN", "RIFLEMAN", "SUPPORT"]


var damage: = 15.0
var fire_interval: = 0.115
var mag_size: = 30


















var mags: = 2
var reload_time: = 2.3


var spread: = 1.0


var settle_time: = 1.6
var settle_gain: = 0.48
var burst_lo: = 3
var burst_hi: = 5


var suppression_weight: = 1.0
var suppress_radius: = 1.9







var mounted_suppression_weight: = 0.0
var mounted_suppress_radius: = 0.0


var sight_range: = 46.0
var ideal_range: = 15.0
var move_scale: = 1.0
var grenades: = 1


var heal_scale: = 1.0
var crates: = 0









var rockets: = 0


var tracer_color: = Color(1.0, 0.86, 0.45)
var tracer_width: = 0.03
var tracer_len: = 1.8



var tracer_every: = 3


var tracer_burns: = true



var foot_gunner: = false



var heavy_gun: = false
var muzzle_energy: = 2.2





var muzzle_scale: = 1.0


var sound_stem: = "shot_rifleman"


var barrel_len: = 0.42
var barrel_radius: = 0.017
var stock_len: = 0.6
var has_bipod: = false







var recoil: = 0.3
var has_scope: = false



var ballistic: = false
var has_drum: = false
var has_pack: = false
var pack_color: = Color(0.24, 0.24, 0.22)


var repairs: = false


var plain_kit: = false






var air_damage: = 0.0




var shoots_aircraft: = false











static var long_rifles_back: bool = not UserArgs.args.has("--oldlongrifles")
const SNIPER_INTERVAL: = 3.0
const SNIPER_MAGS: = 3
const MARKSMAN_INTERVAL: = 1.6






static var old_recon_eyes: bool = UserArgs.args.has("--oldreconeyes")
const RECON_SIGHT: = MARKSMAN_SIGHT


static func make(k: int) -> SoldierClass:
	var c: = SoldierClass.new()
	c.kind = k
	match k:
		Kind.LMG:





			c.damage = 12.0 if old_gunner_damage else 12.0 * GUNNER_DAMAGE_K
			c.foot_gunner = true
			c.fire_interval = 0.075
			c.mag_size = 100




			c.mags = 1
			c.reload_time = 6.2
			c.spread = 1.85
			c.settle_time = 2.4
			c.settle_gain = 0.72
			c.burst_lo = 9
			c.burst_hi = 16
			c.suppression_weight = 2.4
			c.suppress_radius = 2.9




			c.mounted_suppression_weight = 5.05
			c.mounted_suppress_radius = 7.15


			c.sight_range = (42.0 if old_gunner_sight else 46.0) if old_gunner_reach else MARKSMAN_SIGHT
			c.ideal_range = 19.0
			c.move_scale = 0.84
			c.grenades = 1
			c.tracer_color = Color(1.0, 0.55, 0.18)
			c.tracer_width = 0.04
			c.tracer_len = 2.3
			c.tracer_every = 2
			c.muzzle_energy = 3.4
			c.muzzle_scale = 1.45
			c.barrel_len = 0.56
			c.barrel_radius = 0.023
			c.has_bipod = true
			c.has_drum = true
			c.recoil = 0.95
			c.sound_stem = "shot_lmg"



			c.air_damage = LMG_AIR_HIT
			c.shoots_aircraft = true
		Kind.MARKSMAN:


			c.damage = 58.0
			c.fire_interval = 1.3
			c.recoil = 0.48
			c.mag_size = 5
			c.mags = 2
			c.reload_time = 3.4
			c.spread = 0.3
			c.settle_time = 2.6
			c.settle_gain = 0.22
			c.burst_lo = 1
			c.burst_hi = 2
			c.suppression_weight = 1.5
			c.suppress_radius = 2.2
			c.sight_range = MARKSMAN_SIGHT
			c.ideal_range = 30.0
			c.move_scale = 0.96
			c.grenades = 1
			c.tracer_color = Color(0.85, 0.95, 1.0)
			c.tracer_width = 0.024
			c.tracer_len = 4.0
			c.tracer_every = 1
			c.muzzle_energy = 3.0
			c.muzzle_scale = 0.8
			c.barrel_len = 0.66
			c.barrel_radius = 0.015
			c.stock_len = 0.72
			c.has_scope = true
			c.sound_stem = "shot_marksman"
		Kind.MEDIC:
			c.damage = 13.0
			c.fire_interval = 0.128
			c.mag_size = 30
			c.mags = 2
			c.reload_time = 2.2
			c.spread = 1.15
			c.sight_range = 44.0
			c.ideal_range = 13.0
			c.grenades = 1
			c.heal_scale = 0.52
			c.has_pack = true




			c.pack_color = Color(0.47, 0.45, 0.41)
			c.barrel_len = 0.33
			c.stock_len = 0.48
			c.tracer_color = Color(1.0, 0.88, 0.52)
			c.muzzle_scale = 0.86
			c.sound_stem = "shot_medic"
		Kind.MEDEVAC:






			c.damage = 12.0
			c.fire_interval = 0.13
			c.mag_size = 30
			c.mags = 1
			c.reload_time = 2.2
			c.spread = 1.2
			c.sight_range = 40.0
			c.ideal_range = 12.0
			c.grenades = 0
			c.heal_scale = 0.52
			c.move_scale = 1.04
			c.has_pack = true

			c.pack_color = Color(0.47, 0.45, 0.41)
			c.barrel_len = 0.3
			c.stock_len = 0.44
			c.tracer_color = Color(1.0, 0.88, 0.52)
			c.muzzle_scale = 0.84
			c.sound_stem = "shot_medic"
		Kind.SUPPORT:



			c.damage = 14.0
			c.fire_interval = 0.12
			c.mag_size = 30



			c.mags = 3
			c.reload_time = 2.0
			c.spread = 1.1
			c.sight_range = 44.0
			c.ideal_range = 14.0
			c.move_scale = 0.92
			c.grenades = 1
			c.crates = 1
			c.has_pack = true
			c.pack_color = Color(0.3, 0.33, 0.24)
			c.tracer_color = Color(1.0, 0.82, 0.4)
			c.muzzle_scale = 0.95
			c.sound_stem = "shot_support"
		Kind.ROCKET:









			c.damage = 11.0
			c.fire_interval = 0.15
			c.mag_size = 30
			c.mags = 2
			c.reload_time = 2.6
			c.spread = 1.55
			c.settle_time = 2.0
			c.settle_gain = 0.62
			c.sight_range = 40.0
			c.ideal_range = 17.0


			c.move_scale = 0.8
			c.grenades = 1
			c.rockets = 4
			c.has_pack = true
			c.pack_color = Color(0.26, 0.28, 0.22)
			c.tracer_color = Color(1.0, 0.8, 0.42)
			c.muzzle_scale = 0.92
			c.barrel_len = 0.36
			c.stock_len = 0.52
			c.sound_stem = "shot_support"
		Kind.DRONE:












			c.damage = 10.0
			c.fire_interval = 0.16
			c.mag_size = 30
			c.mags = 1
			c.reload_time = 2.7
			c.spread = 1.7
			c.settle_time = 2.2
			c.settle_gain = 0.66
			c.sight_range = 38.0
			c.ideal_range = 16.0
			c.move_scale = 0.86
			c.grenades = 0
			c.has_pack = true
			c.pack_color = Color(0.2, 0.22, 0.2)
			c.tracer_color = Color(1.0, 0.78, 0.44)
			c.muzzle_scale = 0.88
			c.barrel_len = 0.32
			c.stock_len = 0.5
			c.sound_stem = "shot_support"
		Kind.MORTAR:











			c.damage = 10.0
			c.fire_interval = 0.165
			c.mag_size = 30
			c.mags = 1
			c.reload_time = 2.8
			c.spread = 1.8
			c.settle_time = 2.4
			c.settle_gain = 0.7
			c.sight_range = 78.0
			c.ideal_range = 34.0
			c.move_scale = 0.74
			c.grenades = 0
			c.has_pack = true
			c.pack_color = Color(0.22, 0.25, 0.2)
			c.tracer_color = Color(1.0, 0.8, 0.44)
			c.muzzle_scale = 0.88
			c.barrel_len = 0.32
			c.stock_len = 0.5
			c.sound_stem = "shot_support"
		Kind.ENGINEER:





			c.damage = 13.0
			c.fire_interval = 0.125
			c.mag_size = 30
			c.mags = 2
			c.reload_time = 2.3
			c.spread = 1.25
			c.settle_time = 1.9
			c.settle_gain = 0.58
			c.sight_range = 42.0
			c.ideal_range = 14.0
			c.move_scale = 0.9
			c.grenades = 1
			c.has_pack = true
			c.pack_color = Color(0.33, 0.3, 0.22)
			c.repairs = true
			c.barrel_len = 0.34
			c.stock_len = 0.5
			c.tracer_color = Color(1.0, 0.84, 0.46)
			c.muzzle_scale = 0.88
			c.sound_stem = "shot_support"
		Kind.CREW:




			c.damage = 12.0
			c.fire_interval = 0.13
			c.mag_size = 30
			c.mags = 1
			c.reload_time = 2.2
			c.spread = 1.35
			c.sight_range = 38.0
			c.ideal_range = 12.0
			c.move_scale = 1.02
			c.grenades = 0
			c.plain_kit = true
			c.barrel_len = 0.28
			c.stock_len = 0.42
			c.tracer_color = Color(1.0, 0.86, 0.5)
			c.muzzle_scale = 0.8
			c.sound_stem = "shot_medic"
		Kind.MANPADS:





			c.damage = 11.0
			c.fire_interval = 0.15
			c.mag_size = 30
			c.mags = 2
			c.reload_time = 2.6
			c.spread = 1.55
			c.settle_time = 2.0
			c.settle_gain = 0.62
			c.sight_range = 40.0
			c.ideal_range = 17.0
			c.move_scale = 0.82
			c.grenades = 1
			c.rockets = ManpadsGunner.MISSILES
			c.has_pack = true
			c.pack_color = Color(0.25, 0.27, 0.2)
			c.tracer_color = Color(1.0, 0.8, 0.42)
			c.muzzle_scale = 0.92
			c.barrel_len = 0.36
			c.stock_len = 0.52
			c.sound_stem = "shot_support"
		Kind.PORTER:





			c.damage = 12.0
			c.fire_interval = 0.13
			c.mag_size = 30
			c.mags = 1
			c.reload_time = 2.2
			c.spread = 1.3
			c.sight_range = 38.0
			c.ideal_range = 12.0
			c.grenades = 0
			c.move_scale = 0.96
			c.barrel_len = 0.3
			c.stock_len = 0.44
			c.tracer_color = Color(1.0, 0.88, 0.52)
			c.muzzle_scale = 0.84
			c.sound_stem = "shot_medic"
		Kind.MORTAR_AMMO:





			c.damage = 12.0
			c.fire_interval = 0.14
			c.mag_size = 30
			c.mags = 2
			c.reload_time = 2.4
			c.spread = 1.45
			c.settle_time = 2.0
			c.settle_gain = 0.64
			c.sight_range = 42.0
			c.ideal_range = 15.0
			c.move_scale = 0.72
			c.grenades = 1
			c.crates = 1
			c.has_pack = true
			c.pack_color = Color(0.28, 0.26, 0.19)
			c.tracer_color = Color(1.0, 0.82, 0.42)
			c.muzzle_scale = 0.92
			c.barrel_len = 0.33
			c.stock_len = 0.5
			c.sound_stem = "shot_support"
		Kind.ATGM:




			c.damage = 11.0
			c.fire_interval = 0.15
			c.mag_size = 30
			c.mags = 1
			c.reload_time = 2.7
			c.spread = 1.6
			c.settle_time = 2.2
			c.settle_gain = 0.64
			c.sight_range = 46.0
			c.ideal_range = 30.0
			c.move_scale = 0.74
			c.grenades = 0
			c.has_pack = true
			c.pack_color = Color(0.22, 0.24, 0.19)
			c.tracer_color = Color(1.0, 0.8, 0.44)
			c.muzzle_scale = 0.88
			c.barrel_len = 0.32
			c.stock_len = 0.5
			c.sound_stem = "shot_support"
		Kind.ATGM_AMMO:


			c.damage = 12.0
			c.fire_interval = 0.14
			c.mag_size = 30
			c.mags = 2
			c.reload_time = 2.4
			c.spread = 1.45
			c.settle_time = 2.0
			c.settle_gain = 0.64
			c.sight_range = 42.0
			c.ideal_range = 18.0
			c.move_scale = 0.76
			c.grenades = 1
			c.has_pack = true
			c.pack_color = Color(0.26, 0.25, 0.19)
			c.tracer_color = Color(1.0, 0.82, 0.42)
			c.muzzle_scale = 0.92
			c.barrel_len = 0.33
			c.stock_len = 0.5
			c.sound_stem = "shot_support"
		Kind.SNIPER:





			c.damage = 140.0
			c.ballistic = true
			c.fire_interval = 2.2
			c.recoil = 0.9
			c.mag_size = 5
			c.mags = 4



			c.reload_time = 4.6
			c.spread = 0.1


			c.settle_time = 1.5
			c.settle_gain = 0.12
			c.burst_lo = 1
			c.burst_hi = 1

			c.suppression_weight = 2.6
			c.suppress_radius = 3.4
			c.sight_range = 140.0 if old_recon_eyes else RECON_SIGHT
			c.ideal_range = 70.0
			c.move_scale = 0.88
			c.grenades = 1


			c.tracer_color = Color(0.8, 0.82, 0.8)
			c.tracer_width = 0.012
			c.tracer_len = 5.0
			c.tracer_every = 1
			c.tracer_burns = false
			c.muzzle_energy = 3.8
			c.muzzle_scale = 1.15
			c.barrel_len = 0.8
			c.barrel_radius = 0.016
			c.stock_len = 0.74
			c.has_scope = true
			c.sound_stem = "shot_marksman"
		Kind.SPOTTER:




			c.damage = 24.0
			c.fire_interval = 0.16
			c.mag_size = 30
			c.mags = 3
			c.reload_time = 2.2
			c.spread = 0.42
			c.settle_time = 1.4
			c.settle_gain = 0.3
			c.burst_lo = 1
			c.burst_hi = 2
			c.suppression_weight = 0.6
			c.suppress_radius = 1.5
			c.sight_range = 150.0 if old_recon_eyes else RECON_SIGHT
			c.ideal_range = 60.0
			c.move_scale = 0.94
			c.grenades = 2

			c.tracer_color = Color(0.86, 0.86, 0.82)
			c.tracer_width = 0.01
			c.tracer_len = 3.0
			c.tracer_every = 1000
			c.tracer_burns = false
			c.muzzle_energy = 0.35
			c.muzzle_scale = 0.12
			c.barrel_len = 0.42
			c.stock_len = 0.56
			c.has_scope = true
			c.sound_stem = "shot_medic"
		_:





			c.grenades = 2
			if old_rifle_rockets:
				c.rockets = 2


	if not old_spares:
		c.mags = GUNNER_SPARES if k == Kind.LMG else SPARES

		if front_load and front_mags_on:
			c.mags = FRONT_GUNNER_SPARES if k == Kind.LMG else FRONT_SPARES

	if old_mags:
		c.mags = int(OLD_MAGS[clampi(k, 0, OLD_MAGS.size() - 1)])

	if long_rifles_back:
		if k == Kind.SNIPER:
			c.fire_interval = SNIPER_INTERVAL
			c.mags = mini(c.mags, SNIPER_MAGS)
		elif k == Kind.MARKSMAN:
			c.fire_interval = MARKSMAN_INTERVAL






	var mul: float = RtsSettings.i().ammo_mags_mul
	if not is_equal_approx(mul, 1.0):
		c.mags = maxi(1, int(round(float(c.mags) * mul)))


	if not old_sight:
		c.sight_range *= SIGHT_K




	if reach_scale != 1.0:
		c.sight_range *= reach_scale
		c.ideal_range *= reach_scale
	return c


func name_of() -> String:
	return NAME[kind]


func tag() -> String:
	return TAG[kind]




func suppressor_score() -> float:
	return suppression_weight * (1.0 / maxf(fire_interval, 0.01)) * 0.01





func suppression_weight_for(mounted: bool) -> float:
	return mounted_suppression_weight if mounted\
	and mounted_suppression_weight > 0.0 else suppression_weight


func suppress_radius_for(mounted: bool) -> float:
	return mounted_suppress_radius if mounted\
	and mounted_suppress_radius > 0.0 else suppress_radius



static func is_recon(k: int) -> bool:
	return k == Kind.SNIPER or k == Kind.SPOTTER




func total_rounds() -> int:
	return mag_size * (mags + 1)















func worth_inheriting() -> bool:
	return kind == Kind.LMG or kind == Kind.MARKSMAN or kind == Kind.ROCKET





func legacy_value() -> float:
	match kind:
		Kind.LMG:
			return 1.0
		Kind.ROCKET:
			return 0.8
		Kind.MARKSMAN:
			return 0.6
	return 0.0










static var kit_on: bool = not UserArgs.args.has("--oldassaultkit")
const KIT_GRENADES: = 3



func grenade_kit() -> int:
	return grenades * KIT_GRENADES if kit_on else grenades





static var kit_for_all: bool = UserArgs.args.has("--kitforall")


func kit_extra() -> int:
	return grenades * (KIT_GRENADES - 1) if kit_on else 0
