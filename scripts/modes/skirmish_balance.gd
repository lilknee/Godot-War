class_name SkirmishBalance
extends RefCounted

































static var allowed: bool = not UserArgs.args.has("--oldskirmishbalance")

static var on: = false


const TOW_MISS: = 0.25

const TOW_REACH_K: = 0.9

const SIGHT_K: = 0.85


const WIDE: = Vector2(1.2, 4.0)


static var tow_laid: = 0
static var tow_wide: = 0


















static var economy: bool = not UserArgs.args.has("--oldskirmisheconomy")

const MEN_K: = 2.0

const MEN_EARLY: = 3.0

const MEN_EARLY_HOLD: = 300.0
const MEN_EARLY_END: = 600.0

const SUPPLY_K: = 1.15























static var list2: bool = not UserArgs.args.has("--oldskirmishlist")

const MEN_START_K: = 3.0

const HULL_BUILD_K: = 2.0

const RIFLE_BUILD_K: = 0.7



const FOB_APART_K: = 2.0

























static var list3: bool = not UserArgs.args.has("--oldskirmishlist3")
const GUN_DAMAGE_K: = 1.3
const GUN_BLAST_K: = 1.25
const GUN_ROUNDS_K: = 1.2
const GRAD_REARM_K: = 2.0
const GRAD_SPREAD_K: = 1.2
const GRAD_REACH_K: = 0.8
const TOS_REACH_K: = 0.85
const TOS_DAMAGE_K: = 0.8
const ATGM_HIT: = 0.8
const SF_TOUGH: = 1.5


static var sf_tough_on: = false



static func list3_on() -> bool:
	return on and list3



static func gun_rounds(base: int) -> int:
	return roundi(float(base) * GUN_ROUNDS_K) if list3_on() else base



static func gun_damage_k() -> float:
	return GUN_DAMAGE_K if list3_on() else 1.0



static func gun_blast_k() -> float:
	return GUN_BLAST_K if list3_on() else 1.0



static func grad_rearm_k() -> float:
	return GRAD_REARM_K if list3_on() else 1.0


static func grad_spread_k() -> float:
	return GRAD_SPREAD_K if list3_on() else 1.0


static func grad_reach_k() -> float:
	return GRAD_REACH_K if list3_on() else 1.0



static func tos_reach_k() -> float:
	return TOS_REACH_K if list3_on() else 1.0


static func tos_damage_k() -> float:
	return TOS_DAMAGE_K if list3_on() else 1.0



static func atgm_hit(base: float) -> float:
	return ATGM_HIT if list3_on() else base



static func list_on() -> bool:
	return on and list2



static func men_start_k() -> float:
	return MEN_START_K if list_on() else 1.0



static func hull_build_k() -> float:
	return HULL_BUILD_K if list_on() else 1.0



static func rifle_build_k() -> float:
	return RIFLE_BUILD_K if list_on() else 1.0



static func fob_apart_k() -> float:
	return FOB_APART_K if list_on() else 1.0



static func economy_on() -> bool:
	return on and economy




static func men_rate(rate: float, share: float, match_s: float) -> float:
	if not economy_on():
		return rate
	var doubled: = rate * MEN_K
	var early: = maxf(MEN_EARLY * maxf(share, 1.0), doubled)
	if match_s <= MEN_EARLY_HOLD:
		return early
	if match_s >= MEN_EARLY_END:
		return doubled
	return lerpf(early, doubled, (match_s - MEN_EARLY_HOLD) / (MEN_EARLY_END - MEN_EARLY_HOLD))



static func supply_k() -> float:
	return SUPPLY_K if economy_on() else 1.0



static func begin(skirmish: bool) -> void :
	on = allowed and skirmish
	sf_tough_on = list3_on()
	tow_laid = 0
	tow_wide = 0



static func tow_reach_k() -> float:
	return TOW_REACH_K if on else 1.0






static func sight_k(v) -> float:
	if not on or v == null or not is_instance_valid(v) or not v.has_method("is_ifv"):
		return 1.0
	return SIGHT_K if v.is_tank() or v.is_ifv() else 1.0





static func tow_lay(from: Vector3, at: Vector3, tgt, dims: Vector3) -> Vector3:
	if not on:
		return at
	tow_laid += 1
	if randf() >= TOW_MISS:
		return at
	var line: = at - from
	line.y = 0.0
	if line.length_squared() < 0.01:
		return at
	tow_wide += 1
	var side: = Vector3( - line.z, 0.0, line.x).normalized()
	return at + side * ((wide_half(tgt, dims, side) + randf_range(WIDE.x, WIDE.y)) * (1.0 if randf() < 0.5 else -1.0))



static func wide_half(tgt, dims: Vector3, side: Vector3) -> float:
	if tgt == null or not is_instance_valid(tgt) or not (tgt is Node3D):
		return maxf(dims.x, dims.z) * 0.5
	var b: = (tgt as Node3D).global_transform.basis
	return absf(b.x.normalized().dot(side)) * dims.x * 0.5 + absf(b.z.normalized().dot(side)) * dims.z * 0.5
