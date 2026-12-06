class_name NightSight
extends RefCounted






















const NIGHT_K: = 0.45

const THERMAL_CUT: = 0.15

const FIRED_MS: = 1600


const THERMAL_HULL_R: = 230.0

static var enabled: bool = not UserArgs.args.has("--nonightsight")

static var dark: = 0.0

static var k: = 1.0
static var thermal_k: = 1.0

static var flares: Array = []


static func set_dark(d: float) -> void :
	dark = clampf(d, 0.0, 1.0) if enabled else 0.0
	k = lerpf(1.0, NIGHT_K, dark)
	thermal_k = 1.0 - (1.0 - k) * THERMAL_CUT




static func thermal_class(cls_kind: int) -> bool:
	return cls_kind == SoldierClass.Kind.ATGM or cls_kind == SoldierClass.Kind.ATGM_AMMO\
	or cls_kind == SoldierClass.Kind.SNIPER or cls_kind == SoldierClass.Kind.SPOTTER




static func thermal_hull(kind: int) -> bool:
	match kind:
		Vehicle.Kind.TANK, Vehicle.Kind.LEOPARD, Vehicle.Kind.T90, Vehicle.Kind.T72, Vehicle.Kind.BMP, \
		Vehicle.Kind.BRADLEY, Vehicle.Kind.APC, Vehicle.Kind.STRYKER, Vehicle.Kind.HIND, Vehicle.Kind.APACHE:
			return true
	return false




static func dark_reach(cls_kind: int, sight: float) -> float:
	if k >= 1.0:
		return INF
	return sight * (thermal_k if thermal_class(cls_kind) else k)



static func shown(e) -> bool:
	if SimClock.ms() - int(e.fired_ms) < FIRED_MS:
		return true
	return lit(e.global_position)



static func lit(p: Vector3) -> bool:
	for f in flares:
		if f.lights(p):
			return true
	return false



static func light_at(p: Vector3) -> float:
	var best: = 0.0
	for f in flares:
		best = maxf(best, float(f.light_on(p)))
	return best




static func hull_sees(v, from: Vector3, who) -> bool:
	if k >= 1.0:
		return true
	var d: = from.distance_to(who.global_position)
	if thermal_hull(int(v.kind)):
		return d <= THERMAL_HULL_R or shown(who)
	if d <= SoldierBrain.SIGHT_RANGE * SoldierClass.reach_scale * k:
		return true
	return shown(who)
