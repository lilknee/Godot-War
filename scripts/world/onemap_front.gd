class_name OneMapFront
extends RefCounted





















static var on: = false


const CAPITAL: = preload("res://scripts/world/capital.gd")







const AUTUMN_TOWNS: = [
	[Vector2i(-1, 1), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, -1)], 
	[Vector2i(0, 1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(0, -1)], 
	[Vector2i(-1, 1), Vector2i(1, 1), Vector2i(0, -1), Vector2i(1, -1)], 
	[Vector2i(1, 1), Vector2i(0, 1), Vector2i(-1, -1), Vector2i(1, -1)], 
]
const AUTUMN_TOWNS_OLD: = [
	[Vector2i(-2, 1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(2, -2)], 
	[Vector2i(2, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-2, -2)], 
	[Vector2i(-1, 2), Vector2i(2, 1), Vector2i(-2, -1), Vector2i(1, -2)], 
	[Vector2i(1, 2), Vector2i(-2, 1), Vector2i(2, -1), Vector2i(-1, -2)], 
]
static var old_autumn_towns: = UserArgs.args.has("--oldautumntowns")


const AUTUMN_DEPOT: = 0.17

const GRID: = 5

const TOWNS: = [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]











const CROP: = 0.8
static var crop_on: = not UserArgs.args.has("--oldonemapsize")










const SKIRMISH_CROP: = 0.65
static var skirmish_small: = false
static var skirmish_crop_on: = not UserArgs.args.has("--oldskirmishsize")



static func small() -> bool:
	return skirmish_small and skirmish_crop_on and DesertMap.on and not CityAssault.on



static func grid() -> int:
	return CityAssault.GRID if CityAssault.on else GRID



static func centre_sector(front) -> int:
	return front.sector_index(front.cols / 2, front.rows / 2)



static func crop() -> float:

	if MapGen.active != null:
		return MapGen.crop()
	var c: = CROP if crop_on and not CityAssault.on else 1.0
	return c * SKIRMISH_CROP if small() else c




static func band() -> float:
	return CampaignBorder.snap(crop() * (float(grid() / 2) + 0.5) * CampaignFront.SECTOR - CampaignFront.SECTOR * 0.5)



static func half() -> float:
	return CampaignFront.SECTOR * 0.5 + band()




static func margin(front) -> float:
	if not on or front == null:
		return 0.0
	var e: Vector2 = front.extent()
	return maxf(0.0, minf(e.x, e.y) * 0.5 - half())



static func map_rect(front) -> Rect2:
	var e: Vector2 = front.extent()
	var m: = margin(front)
	return Rect2(Vector2(m, m), e - Vector2(m, m) * 2.0)




static func place_towns(front, rng: RandomNumberGenerator) -> void :

	if MapGen.active != null:
		MapGen.place_towns(front, rng)
		return
	for sc in front.sectors:
		sc.town = ""
		sc.city = false
	var used: = {}
	var mid: = Vector2i(front.cols / 2, front.rows / 2)
	var spots: Array = [Vector2i.ZERO]
	spots.append_array(town_spots(front))
	for k in spots.size():
		var d: Vector2i = spots[k]
		var i: int = front.sector_index(mid.x + d.x, mid.y + d.y)
		if i < 0:
			continue
		var name: = ""
		for _try in 8:
			name = CampaignFront.TOWN_HEAD[rng.randi() % CampaignFront.TOWN_HEAD.size()]\
			+ CampaignFront.TOWN_TAIL[rng.randi() % CampaignFront.TOWN_TAIL.size()]

			if DesertMap.on:
				name = DesertMap.town_name(rng)
			if not used.has(name):
				break
		used[name] = true
		front.sectors[i].town = name
		front.sectors[i].city = k == 0

	if CAPITAL.on:
		CAPITAL.mark_works(front)



static func town_spots(front) -> Array:

	if CityAssault.on and not Royale.on:
		return []

	if CAPITAL.on:
		return CAPITAL.town_spots(front)
	var sets: Array = AUTUMN_TOWNS_OLD if old_autumn_towns else AUTUMN_TOWNS

	if DesertMap.on:
		return DesertMap.town_spots(front.seed)
	return sets[absi(hash(front.seed ^ 31249)) % sets.size()] if Autumn.on else TOWNS



static func shift_depots(front) -> void :
	var e: Vector2 = front.extent()
	var sgn: = 1.0 if (absi(hash(front.seed ^ 978)) & 1) == 0 else -1.0

	var k: = SKIRMISH_CROP if small() else 1.0
	front.depots[0].x = e.x * (0.5 + AUTUMN_DEPOT * sgn * k)
	front.depots[1].x = e.x * (0.5 - AUTUMN_DEPOT * sgn * k)







static func pull_towns(front) -> void :

	if CAPITAL.on:
		CAPITAL.pull(front)
	if not small():
		return
	var ci: = centre_sector(front)
	if ci < 0:
		return
	var mid: Vector2 = front.sectors[ci].centre
	for sc in front.sectors:
		if sc.town == "" or sc.city or sc.i == ci:
			continue
		sc.centre = mid + (sc.centre - mid) * SKIRMISH_CROP





static var third_start: = false


static var starts_wanted: = 2

const MOST_STARTS: = 6









static func third_depot(front) -> void :
	if not third_start or front == null or front.depots.size() != 2:
		return
	if starts_wanted > 3:
		_more_depots(front, mini(starts_wanted, MOST_STARTS))
		return
	var e: Vector2 = front.extent()
	var mid: Vector2 = e * 0.5
	var d0: Vector2 = front.depots[0]
	var d1: Vector2 = front.depots[1]
	var axis: = d0 - d1
	if axis.length() < 1.0:
		return
	var perp: = Vector2( - axis.y, axis.x).normalized()
	var reach: = (d0.distance_to(mid) + d1.distance_to(mid)) * 0.5
	var r: Rect2 = map_rect(front).grow( - CampaignFront.SECTOR * 0.3)
	var first: = 1.0 if (absi(hash(front.seed ^ 14877)) & 1) == 0 else -1.0
	var best: = Vector2.INF
	var best_room: = - INF
	for sgn: float in [first, - first]:
		var p: = mid + perp * sgn * reach
		p = Vector2(clampf(p.x, r.position.x, r.end.x), clampf(p.y, r.position.y, r.end.y))

		p = WildFlank.keep_out(front, p, 150.0)
		var room: = INF
		for sc in front.sectors:
			if sc.town != "":
				room = minf(room, p.distance_to(sc.centre))
		if room > best_room + 20.0:
			best_room = room
			best = p
	if best != Vector2.INF:
		front.depots.append(best)









static func _more_depots(front, want: int) -> void :
	var e: Vector2 = front.extent()
	var mid: Vector2 = e * 0.5
	var d0: Vector2 = front.depots[0]
	var d1: Vector2 = front.depots[1]
	var arm: = d0 - mid
	if arm.length() < 1.0 or (d0 - d1).length() < 1.0:
		return
	var reach: = (d0.distance_to(mid) + d1.distance_to(mid)) * 0.5
	var r: Rect2 = map_rect(front).grow( - CampaignFront.SECTOR * 0.3)

	var slots: = want + (want % 2)
	var spots: Array = []
	for j in range(1, slots):
		if j * 2 == slots:
			continue
		var p: = mid + arm.normalized().rotated(TAU * float(j) / float(slots)) * reach
		p = Vector2(clampf(p.x, r.position.x, r.end.x), clampf(p.y, r.position.y, r.end.y))
		p = WildFlank.keep_out(front, p, 150.0)
		var room: = INF
		for sc in front.sectors:
			if sc.town != "":
				room = minf(room, p.distance_to(sc.centre))
		spots.append([p, room, j])

	while spots.size() > want - 2:
		var worst: = 0
		var first: = absi(hash(front.seed ^ 14877)) % spots.size()
		for i in spots.size():
			var k: = (first + i) % spots.size()
			if float(spots[k][1]) < float(spots[worst][1]) - 20.0 or i == 0:
				worst = k
		spots.remove_at(worst)
	for sp: Array in spots:
		front.depots.append(sp[0])




static func _third_road(front, nature: FrontNature, city: Vector2, out: Array[PackedVector2Array], wander: float) -> void :
	for i in range(2, front.depots.size()):
		out.append(nature.road_between(front, front.depots[i], city, wander, 2000 + i))




static func _more_roads_gen(front, nature: FrontNature, out: Array[PackedVector2Array]) -> void :
	for i in range(2, front.depots.size()):
		var home: Vector2 = front.depots[i]
		var best: = Vector2.INF
		for sc in front.sectors:
			if sc.town != "" and (best == Vector2.INF or home.distance_to(sc.centre) < home.distance_to(best)):
				best = sc.centre
		if best != Vector2.INF:
			out.append(nature.road_between(front, home, best, 0.5, 2000 + i))



static func is_whole(front, i: int, half: float) -> bool:
	return on and i == centre_sector(front) and half > CampaignFront.SECTOR * 0.5 + 1.0
















static var roads_on: bool = not UserArgs.args.has("--oldonemaproads")

const RING: = [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1)]





static func lay_roads(front, nature: FrontNature) -> Array[PackedVector2Array]:

	if MapGen.active != null:
		var gen_roads: Array[PackedVector2Array] = MapGen.lay_roads(front, nature)
		_more_roads_gen(front, nature, gen_roads)
		return gen_roads
	var out: Array[PackedVector2Array] = []
	var ci: = centre_sector(front)
	if ci < 0:
		return out
	var city: Vector2 = front.centre_of(ci)
	if Autumn.on or DesertMap.on:
		return _organic_roads(front, nature, city)
	if CityAssault.on:
		return _assault_roads(front, nature, city)
	var mid: = Vector2i(front.cols / 2, front.rows / 2)


	var own: Array = [[], []]
	var ring: Array[int] = []
	for d: Vector2i in RING:
		var i: int = front.sector_index(mid.x + d.x, mid.y + d.y)
		if i < 0 or front.sectors[i].town == "":
			continue
		ring.append(i)
		(own[0 if d.y > 0 else 1] as Array).append(i)
	for side in 2:
		var home: Vector2 = front.depots[side]

		out.append(nature.road_between(front, home, city, 0.5, 2000 + side))
		for i: int in own[side]:
			out.append(nature.road_between(front, home, front.centre_of(i), 1.0, 2100 + side * 10 + i))
			out.append(nature.road_between(front, front.centre_of(i), city, 1.0, 2200 + i))
	_third_road(front, nature, city, out, 0.5)
	for k in ring.size():
		if ring.size() < 2:
			break
		var a: int = ring[k]
		var b: int = ring[(k + 1) % ring.size()]
		if a == b:
			continue
		out.append(nature.road_between(front, front.centre_of(a), front.centre_of(b), 1.0, 2300 + k))
	return out





static func _assault_roads(front, nature: FrontNature, city: Vector2) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	var r: = CityPlan.radius_for(CampaignFront.SECTOR * 0.5 + band())
	for side in 2:
		var home: Vector2 = front.depots[side]
		var sgn: = 1.0 if side == 0 else -1.0
		out.append(nature.road_between(front, home, city, 0.5, 2000 + side))
		for k in 2:
			var edge: = city + Vector2((float(k) * 2.0 - 1.0) * r * CityAssault.ROAD_ACROSS, sgn * r * CityAssault.ROAD_OUT)
			out.append(nature.road_between(front, home, edge, 1.0, 2100 + side * 10 + k))
			out.append(nature.road_between(front, edge, city, 0.3, 2200 + side * 10 + k))
	_third_road(front, nature, city, out, 0.5)
	return out




static func pull_depots(front) -> void :
	var e: Vector2 = front.extent()
	front.depots[0] = Vector2(e.x * 0.5, e.y * 0.5 + CityAssault.BASE_OFF)
	front.depots[1] = Vector2(e.x * 0.5, e.y * 0.5 - CityAssault.BASE_OFF)







static func _organic_roads(front, nature: FrontNature, city: Vector2) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	var town_at: Array[Vector2] = []
	var e: Vector2 = front.extent()
	for i: int in front.towns():
		if not front.is_city(i) and front.sectors[i].town != "":
			town_at.append(front.centre_of(i))
	var salt: = 2100
	for side in 2:
		var home: Vector2 = front.depots[side]
		out.append(nature.road_between(front, home, city, 1.5, 2000 + side))
		for p: Vector2 in town_at:

			if (p.y > e.y * 0.5) == (side == 0):
				out.append(nature.road_between(front, home, p, 1.3, salt))
				salt += 1
	for p: Vector2 in town_at:
		out.append(nature.road_between(front, p, city, 1.25, salt))
		salt += 1
	_third_road(front, nature, city, out, 1.5)

	var k_small: = SKIRMISH_CROP if small() else 1.0
	for i in town_at.size():
		for j in range(i + 1, town_at.size()):
			if town_at[i].distance_to(town_at[j]) < 1150.0 * k_small:
				out.append(nature.road_between(front, town_at[i], town_at[j], 1.4, salt))
				salt += 1

	var edgeward: = town_at.duplicate()
	edgeward.sort_custom( func(a: Vector2, b: Vector2) -> bool:
		return minf(minf(a.x, e.x - a.x), minf(a.y, e.y - a.y)) < minf(minf(b.x, e.x - b.x), minf(b.y, e.y - b.y)))
	for k in mini(2, edgeward.size()):
		var p: Vector2 = edgeward[k]
		var to: = Vector2(0.0 if p.x < e.x * 0.5 else e.x, p.y) if minf(p.x, e.x - p.x) < minf(p.y, e.y - p.y)\
		else Vector2(p.x, 0.0 if p.y < e.y * 0.5 else e.y)
		to += Vector2(to.y - p.y, to.x - p.x).normalized() * 180.0 * k_small * (1.0 if k == 0 else -1.0)
		to = to.clamp(Vector2(4.0, 4.0), e - Vector2(4.0, 4.0))
		out.append(nature.road_between(front, p, to, 1.0, salt))
		salt += 1
	return out
