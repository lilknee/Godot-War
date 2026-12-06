class_name GenRuins
extends RefCounted
























static var on: = not UserArgs.args.has("--nogenruins")


const HOLES_TOWN: = Vector2i(6, 11)
const HOLES_CITY: = Vector2i(16, 26)
const HOLE_R: = Vector2(2.4, 5.2)
const HOLE_WIDE: = Vector2(5.6, 7.4)
const HOLE_WIDE_SHARE: = 0.22

const HOLES_COUNTRY: = Vector2i(10, 18)



static var tell: = UserArgs.args.has("--genruinslog")

static var _told: = ""


static func active() -> bool:
	return on and MapGen.active != null and not EastTowns.active()






static func holes_on() -> bool:
	return on and MapGen.active != null





static func no_old_ruins() -> bool:
	return holes_on() and MapGen.active.biome != MapGen.Biome.DESERT



static func blocks_for(rng: RandomNumberGenerator) -> int:
	return [1, 2, 2, 3][rng.randi() % 4]



static func storeys_for(rng: RandomNumberGenerator) -> int:
	return [2, 2, 3, 3, 4][rng.randi() % 5]



static func wreck_for(seed_v: int) -> float:
	var h: = float(absi(hash(seed_v * 2654435761 + 40503)) % 10007) / 10007.0

	return 0.12 if h < 0.2 else lerpf(0.4, 0.95, (h - 0.2) / 0.8)



static func city_war() -> float:
	return 0.7



static func scar(game) -> void :
	if not holes_on() or game == null or game.arena == null or game.arena.craters == null:
		return
	var f = FrontStage.front
	if f == null or FrontStage.sector < 0:
		return
	var arena = game.arena
	var rng: = RandomNumberGenerator.new()
	rng.seed = int(MapGen.active.seed) ^ 23714
	var org: Vector2 = f.sectors[FrontStage.sector].centre
	var laid: = 0
	for i: int in f.towns():
		var c: Vector2 = f.centre_of(i) - org
		var city: bool = f.is_city(i)
		var r: = MapGen.CITY_R if city else MapGen.TOWN_R * 1.5
		var n: = rng.randi_range(HOLES_CITY.x, HOLES_CITY.y) if city else rng.randi_range(HOLES_TOWN.x, HOLES_TOWN.y)
		for _k in n:

			var d: = r * 1.25 * sqrt(rng.randf())
			laid += _hole(arena, c + Vector2.from_angle(rng.randf() * TAU) * d, rng)

	var a: Vector2 = f.depots[0] - org
	var b: Vector2 = f.depots[1] - org
	for _k in rng.randi_range(HOLES_COUNTRY.x, HOLES_COUNTRY.y):
		var t: = rng.randf_range(0.2, 0.8)
		var side: Vector2 = Vector2( - (b - a).y, (b - a).x).normalized() * rng.randf_range(-0.42, 0.42) * float(arena.half)
		laid += _hole(arena, a.lerp(b, t) + side, rng)
	print("[genruins] %d shell holes laid%s" % [laid, _told])
	_told = ""



static func _hole(arena, p: Vector2, rng: RandomNumberGenerator) -> int:
	var r: = rng.randf_range(HOLE_WIDE.x, HOLE_WIDE.y) if rng.randf() < HOLE_WIDE_SHARE\
	else rng.randf_range(HOLE_R.x, HOLE_R.y)
	if not arena.ground_free(Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), 1.0, true):
		return 0

	if EastTowns.active():
		var plan = arena.get("plan")
		var farm = plan.get("farm") if plan != null else null
		if farm is VillagePlan and (farm as VillagePlan).village_gap(p) < r * 1.65 + 6.0:
			return 0
	arena.craters.stamp(Vector3(p.x, 0.0, p.y), r, clampf((r - 1.6) / 3.6, 0.2, 1.0))
	if _told.length() < 160:
		_told += " (%.0f, %.0f r %.1f)" % [p.x, p.y, r]
	return 1
