class_name DesertVillages
extends Node3D























const COURT_H: = Vector2(2.15, 2.55)
const COURT_T: = 0.56


const LOW_H: = Vector2(1.12, 1.21)
const LOW_T: = 0.52

const GATE_W: = Vector2(2.9, 3.5)
const PIER: = 0.62
const PIER_UP: = 0.3

const STORE: = Vector2(3.2, 5.2)
const STORE_H: = Vector2(2.4, 2.9)

const HOUSE_WALL: = 0.25

const FACE_SET: = 0.008






const ROCK_SHAPES: = 8

var arena: Node = null
var plan: VillagesPlan = null
var walls: MudWalls = null
var style: int = MatchConfig.Style.DESERT
var houses: = 0
var refused: = 0
var ruins: = 0
var pens: = 0
var stores: = 0
var gardens: = 0
var wells: = 0
var rocks: = 0
var rooms: = 0
var awnings: = 0
var stalls: = 0
var clutter: = 0
var house_ms: = 0.0



var plantable: Array = []


func build(a: Node, vp: VillagesPlan, map_seed: int) -> void :
	arena = a
	plan = vp
	style = int(a.get("style"))
	walls = MudWalls.new()
	walls.name = "MudWalls"
	add_child(walls)
	walls.setup(a, style)


	for s in vp.sites:
		a.reserve(s.square)
	for c in vp.compounds:
		_compound(c)
	for g in vp.gardens:
		_garden(g)
	for i in vp.wells.size():
		_well(vp.wells[i], map_seed + i)
	for i in vp.stalls.size():
		_stall(vp.stalls[i][0], vp.stalls[i][1], map_seed ^ (i * 977))
	_outcrops(map_seed)
	_pebbles(map_seed)
	walls.commit()
	_commit_dressing()




func begin(a: Node) -> void :
	arena = a
	style = int(a.get("style"))
	walls = MudWalls.new()
	walls.name = "MudWalls"
	add_child(walls)
	walls.setup(a, style)


func finish() -> void :
	walls.commit()
	_commit_dressing()




func bind_field() -> void :
	var skin = arena.get("skin")
	if walls != null and skin != null and skin.get("destruction") != null:
		walls.bind_field(skin.destruction)
		if awning_material != null:
			(skin.destruction as DestructionField).bind(awning_material, true)




func _compound(c: VillagesPlan.Compound) -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = c.seed_v
	_clutter_placed.clear()
	match c.kind:
		VillagesPlan.Kind.HOUSE, VillagesPlan.Kind.SHOP:
			_house_compound(c, rng)
		VillagesPlan.Kind.RUIN:
			_ruin_compound(c, rng)
			ruins += 1
		VillagesPlan.Kind.PEN:
			_perimeter(c.rect, Rect2(), c.front, rng.randf_range(LOW_H.x, LOW_H.y), 
				LOW_T, MudWalls.Kind.PEN, rng, true)
			pens += 1
			_pen_shelter(c.rect.grow(-1.2), gate_at, rng)
			plantable.append([c.rect.grow(-1.0), 1, gate_at])
		VillagesPlan.Kind.STORE:
			_store_compound(c, rng)
			stores += 1
	arena.reserve(c.rect)


func _house_compound(c: VillagesPlan.Compound, rng: RandomNumberGenerator) -> void :
	var h: = c.house
	var built: = false
	if h.size.x > 0.0:
		var centre: = Vector3(h.get_center().x, 0.0, h.get_center().y)
		if arena.building_fits(centre, h.size, false):
			var t0: = Time.get_ticks_usec()





			if not UserArgs.args.has("--oldvillageroofs") and DesertMap.batch_on():
				arena.next_house_look = {"terrace": true, "plot": c.rect}
			arena.spawn_building(centre, h.size, c.seed_v & 2147483647, 
				arena.front_face(c.front), c.storeys)
			arena.next_house_look = {}

			_clutter_placed.append_array(RoofTerrace.take_laid())
			house_ms += (Time.get_ticks_usec() - t0) / 1000.0
			houses += 1
			built = true
		else:
			refused += 1
	var hh: = rng.randf_range(COURT_H.x, COURT_H.y)
	_perimeter(c.rect, h if built else Rect2(), c.front, hh, COURT_T, 
		MudWalls.Kind.COMPOUND, rng, false)
	var gate: = gate_at




	var court: = _courtyard(c.rect, h if built else Rect2(), c.front)
	if court.size.x > 3.0 and court.size.y > 3.0:
		var left: = _side_room(court, h if built else Rect2(), gate, rng)
		if built and rng.randf() < 0.82:
			_porch(h, court, rng)
		_yard_clutter(left, gate, rng, rng.randi_range(2, 6))
		plantable.append([left, 1, gate])


	if c.kind == VillagesPlan.Kind.SHOP or (c.house_front and rng.randf() < 0.45):
		_shop_front(c, rng)




func _perimeter(rect: Rect2, house: Rect2, front: Vector2, h: float, t: float, 
		kind: int, rng: RandomNumberGenerator, low: bool) -> void :
	var ht: = t * 0.5
	var r: = rect


	var sides: = _sides(r, front)
	var per_side: Array = []
	for k in 4:
		var side: Array = sides[k]
		var a: Vector2 = side[0]
		var b: Vector2 = side[1]
		var out: Vector2 = side[2]
		var along: = (b - a).normalized()



		a -= out * (ht + FACE_SET)
		b -= out * (ht + FACE_SET)



		var ext_a: = 0.0
		var ext_b: = 0.0
		if k == 1 or k == 2:
			a += along * t
			b -= along * t
			ext_a = ht
			ext_b = ht


		var pieces: = [[a, b, ext_a, ext_b]]
		if house.size.x > 0.0:
			pieces = _minus_house(a, b, along, house, t, ext_a, ext_b)

		pieces = _minus_neighbours(pieces, along, house, t)
		per_side.append([pieces, along])


	var gw_need: = GATE_W.y * (0.8 if low else 1.0) + 2.2
	var gate_k: = 0
	if _longest(per_side[0][0]) < gw_need:
		gate_k = 1 if _longest(per_side[1][0]) >= _longest(per_side[2][0]) else 2
	gate_at = Vector2.INF
	per_side[gate_k][0] = _cut_gate(per_side[gate_k][0], per_side[gate_k][1], rng, low, 
		h, t, kind)
	if house.size.x > 0.0:
		_back_gate(per_side, _outside_foot(house))
	for k in 4:
		for pc: Array in per_side[k][0]:
			var pa: Vector2 = pc[0]
			var pb: Vector2 = pc[1]
			if pa.distance_to(pb) < 0.4:
				continue
			walls.add_run(pa, pb, h, t, kind, rng.randi(), 0.0, 
				float(pc[2]) <= 0.001, float(pc[3]) <= 0.001, float(pc[2]), float(pc[3]))




var gate_at: = Vector2.INF











const NEIGHBOUR_REACH: = 2.0
static var old_neighbour_walls: = UserArgs.args.has("--oldneighbourwalls")

static var neighbour_cuts: = 0




func _minus_neighbours(pieces: Array, along: Vector2, own: Rect2, t: float) -> Array:
	if old_neighbour_walls or arena == null or pieces.is_empty():
		return pieces
	var axis_x: = absf(along.x) > 0.5
	var p0: Vector2 = pieces[0][0]
	var line_c: float = p0.y if axis_x else p0.x
	var result: Array = pieces
	for b in arena.buildings:
		if b == null or b.fallen:
			continue
		var r: Rect2 = b.rect
		if own.size.x > 0.0 and r.grow(0.1).intersects(own):
			continue
		var lo_c: float = r.position.y if axis_x else r.position.x
		var hi_c: float = r.end.y if axis_x else r.end.x

		var gap: float = maxf(lo_c - line_c, line_c - hi_c)
		if gap > NEIGHBOUR_REACH + t * 0.5:
			continue
		var next: Array = []
		for pc: Array in result:
			var pa: Vector2 = pc[0]
			var pb: Vector2 = pc[1]
			var len: = pa.distance_to(pb)
			var s0: float
			var s1: float
			if axis_x:
				s0 = (r.position.x - HOUSE_WALL - pa.x) * signf(along.x)
				s1 = (r.end.x + HOUSE_WALL - pa.x) * signf(along.x)
			else:
				s0 = (r.position.y - HOUSE_WALL - pa.y) * signf(along.y)
				s1 = (r.end.y + HOUSE_WALL - pa.y) * signf(along.y)
			var lo: = minf(s0, s1)
			var hi: = maxf(s0, s1)
			if hi <= 0.0 or lo >= len:
				next.append(pc)
				continue
			neighbour_cuts += 1

			if lo > 0.4:
				next.append([pa, pa + along * lo, pc[2], 0.0])
			if hi < len - 0.4:
				next.append([pa + along * hi, pb, 0.0, pc[3]])
		result = next
	return result



static func _longest(pieces: Array) -> float:
	var best: = 0.0
	for pc: Array in pieces:
		best = maxf(best, (pc[0] as Vector2).distance_to(pc[1]))
	return best




static func _sides(r: Rect2, front: Vector2) -> Array:
	var nw: = r.position
	var ne: = Vector2(r.end.x, r.position.y)
	var sw: = Vector2(r.position.x, r.end.y)
	var se: = r.end
	var north: = [nw, ne, Vector2(0.0, -1.0)]
	var south: = [sw, se, Vector2(0.0, 1.0)]
	var west: = [nw, sw, Vector2(-1.0, 0.0)]
	var east: = [ne, se, Vector2(1.0, 0.0)]
	if absf(front.y) > 0.5:
		return [south, west, east, north] if front.y > 0.0 else [north, west, east, south]
	return [east, north, south, west] if front.x > 0.0 else [west, north, south, east]





func _minus_house(a: Vector2, b: Vector2, along: Vector2, house: Rect2, t: float, 
		ext_a: float, ext_b: float) -> Array:


	var hr: = house.grow(HOUSE_WALL)
	var len: = a.distance_to(b)


	var across_ok: = false
	var lo: = INF
	var hi: = - INF
	if absf(along.x) > 0.5:
		across_ok = a.y > hr.position.y - t * 0.5 and a.y < hr.end.y + t * 0.5
		var s0: = (hr.position.x - a.x) * signf(along.x)
		var s1: = (hr.end.x - a.x) * signf(along.x)
		lo = minf(s0, s1)
		hi = maxf(s0, s1)
	else:
		across_ok = a.x > hr.position.x - t * 0.5 and a.x < hr.end.x + t * 0.5
		var s0: = (hr.position.y - a.y) * signf(along.y)
		var s1: = (hr.end.y - a.y) * signf(along.y)
		lo = minf(s0, s1)
		hi = maxf(s0, s1)
	if not across_ok or hi < 0.0 or lo > len:
		return [[a, b, ext_a, ext_b]]
	var out: Array = []
	var gap: = 0.03
	if lo > 0.3:
		out.append([a, a + along * (lo - gap), ext_a, 0.12])
	if hi < len - 0.3:
		out.append([a + along * (hi + gap), b, 0.12, ext_b])
	return out







const BACK_GATE_W: = 1.5

const BACK_GATE_NEAR: = 7.0

const BACK_GATE_REACH: = 7.0
var back_gates: = 0



func _outside_foot(house: Rect2) -> Vector2:
	if RoofWalk.off or arena == null:
		return Vector2.INF
	var c: = house.get_center()
	var b = arena.building_at(Vector3(c.x, 0.0, c.y))
	if b == null or b.stair_line.size() < 4:
		return Vector2.INF
	var f: = Vector2(b.stair_foot.x, b.stair_foot.z)
	return Vector2.INF if house.grow(0.3).has_point(f) else f


func _back_gate(per_side: Array, foot: Vector2) -> void :
	if foot == Vector2.INF or (gate_at != Vector2.INF and gate_at.distance_to(foot) < BACK_GATE_NEAR):
		return
	var best_k: = -1
	var best_i: = -1
	var best_d: = BACK_GATE_REACH
	var best_c: = Vector2.ZERO
	for k in 4:
		var along: Vector2 = per_side[k][1]
		var pieces: Array = per_side[k][0]
		for i in pieces.size():
			var a: Vector2 = pieces[i][0]
			var b: Vector2 = pieces[i][1]
			var l: = a.distance_to(b)
			if l < BACK_GATE_W + 1.2:
				continue

			var s: = clampf(a.distance_to(Geometry2D.get_closest_point_to_segment(foot, a, b)), 
				BACK_GATE_W * 0.5 + 0.6, l - BACK_GATE_W * 0.5 - 0.6)
			var c: = a + along * s
			var d: = c.distance_to(foot)
			if d < best_d:
				best_d = d
				best_k = k
				best_i = i
				best_c = c
	if best_k < 0:
		return
	var al: Vector2 = per_side[best_k][1]
	var pc: Array = per_side[best_k][0][best_i]
	var g0: = best_c - al * (BACK_GATE_W * 0.5)
	var g1: = best_c + al * (BACK_GATE_W * 0.5)
	var out: Array = (per_side[best_k][0] as Array).duplicate()
	out.remove_at(best_i)
	out.append([pc[0], g0, pc[2], 0.0])
	out.append([g1, pc[1], 0.0, pc[3]])
	per_side[best_k][0] = out

	_clutter_placed.append(Rect2(best_c - Vector2(1.6, 1.6), Vector2(3.2, 3.2)))
	back_gates += 1




func _cut_gate(pieces: Array, along: Vector2, rng: RandomNumberGenerator, low: bool, 
		h: float, t: float, kind: int) -> Array:
	var best: = -1
	var best_l: = 0.0
	for i in pieces.size():
		var l: = (pieces[i][0] as Vector2).distance_to(pieces[i][1])
		if l > best_l:
			best_l = l
			best = i
	var gw: = rng.randf_range(GATE_W.x, GATE_W.y) * (0.8 if low else 1.0)
	if best < 0 or best_l < gw + 2.2:
		return pieces
	var pc: Array = pieces[best]
	var a: Vector2 = pc[0]
	var b: Vector2 = pc[1]
	var lead: = (best_l - gw) * rng.randf_range(0.25, 0.75)
	var g0: = a + along * lead
	var g1: = g0 + along * gw
	gate_at = (g0 + g1) * 0.5
	var out: Array = pieces.duplicate()
	out.remove_at(best)
	out.append([a, g0, pc[2], 0.0])
	out.append([g1, b, 0.0, pc[3]])
	if not low:



		for k in 2:
			var gp: Vector2 = g0 if k == 0 else g1
			var into: = - along if k == 0 else along
			walls.add_post(gp + into * (PIER * 0.5 - 0.04), along, PIER, h + PIER_UP, kind, 
				rng.randi())
	return out



static func _courtyard(rect: Rect2, house: Rect2, front: Vector2) -> Rect2:
	if house.size.x <= 0.0:
		return rect.grow(-1.0)
	var r: = rect
	var a: = Rect2()
	var b: = Rect2()
	if front.y != 0.0:
		a = Rect2(r.position.x, r.position.y, r.size.x, house.position.y - r.position.y)
		b = Rect2(r.position.x, house.end.y, r.size.x, r.end.y - house.end.y)
	else:
		a = Rect2(r.position.x, r.position.y, house.position.x - r.position.x, r.size.y)
		b = Rect2(house.end.x, r.position.y, r.end.x - house.end.x, r.size.y)
	return (a if a.get_area() >= b.get_area() else b).grow(-1.2)




func _ruin_compound(c: VillagesPlan.Compound, rng: RandomNumberGenerator) -> void :
	var sides: = _sides(c.rect, c.front)
	var decay: = rng.randf_range(0.35, 0.85)
	var t: = COURT_T
	for k in 4:
		var side: Array = sides[k]
		var a: Vector2 = side[0] - (side[2] as Vector2) * (t * 0.5)
		var b: Vector2 = side[1] - (side[2] as Vector2) * (t * 0.5)
		var along: = (b - a).normalized()
		if k == 1 or k == 2:
			a += along * t
			b -= along * t
		var len: = a.distance_to(b)


		var heap_t: = t * 1.8
		var keep: = (heap_t - t) * 0.5 + 0.08
		var heap_lo: = t + keep if (k == 0 or k == 3) else keep
		var heap_hi: = len - heap_lo





		var pieces: Array = []
		var at: = 0.0
		while len - at > 0.3:
			var run: = minf(rng.randf_range(1.6, 6.0), len - at)
			if len - (at + run) < 0.8:
				run = len - at
			if rng.randf() < decay * 0.55:


				var h0: = clampf(at + 0.2, heap_lo, heap_hi)
				var h1: = clampf(at + run - 0.2, heap_lo, heap_hi)
				if rng.randf() < 0.7 and h1 - h0 > 1.0:
					if h0 > at + 0.001:
						pieces.append([at, h0, 0.0, MudWalls.Piece.GAP])
					pieces.append([h0, h1, rng.randf_range(0.45, 0.8), MudWalls.Piece.HEAP])
					if h1 < at + run - 0.001:
						pieces.append([h1, at + run, 0.0, MudWalls.Piece.GAP])
				else:
					pieces.append([at, at + run, 0.0, MudWalls.Piece.GAP])
			else:
				var tall: = rng.randf() > decay * 0.8 and run >= 2.4
				var hh: = rng.randf_range(COURT_H.x * 0.8, COURT_H.y) if tall\
				else rng.randf_range(0.7, 1.25)
				pieces.append([at, at + run, hh, MudWalls.Piece.STAND])
			at += run


		var joined: = k == 1 or k == 2
		walls.add_broken(a, b, pieces, t, MudWalls.Kind.RUIN, rng.randi(), decay * 0.8, 
			not joined, not joined, t * 0.5 if joined else 0.0, t * 0.5 if joined else 0.0)







	var shell: = c.house
	if shell.size.x <= 0.0:
		shell = _back_band(c.rect, c.front, clampf(minf(c.rect.size.x, c.rect.size.y) * 0.55, 9.0, 13.0))
	_mud_house_ruin(shell, c, rng, decay)
	var yard: = c.rect.grow( - (COURT_T + 1.0))
	for _k in rng.randi_range(1, 3):
		var q: = Vector2(rng.randf_range(yard.position.x + 1.2, yard.end.x - 1.2), 
			rng.randf_range(yard.position.y + 1.2, yard.end.y - 1.2))

		if shell.grow(4.0).has_point(q):
			continue
		var l: = rng.randf_range(1.4, 2.6)
		var dir: = Vector2.RIGHT if rng.randf() < 0.5 else Vector2.DOWN
		var hw: = rng.randf_range(1.1, 1.7)
		if walls.add_run(q - dir * (l * 0.5), q + dir * (l * 0.5), rng.randf_range(0.45, 0.85), 
				hw, MudWalls.Kind.RUIN, rng.randi(), 0.9, true, true, 0.0, 0.0, true, true) >= 0:
			walls.scatter_heap(q - dir * (l * 0.5), q + dir * (l * 0.5), hw, rng.randi())










func _mud_house_ruin(shell: Rect2, c: VillagesPlan.Compound, rng: RandomNumberGenerator, 
		decay: float) -> void :
	var t: = COURT_T + 0.04
	var sides: = _sides(shell, c.front)
	var front_side: Array = sides[0]
	var n_out: Vector2 = front_side[2]
	var along: = ((front_side[1] as Vector2) - (front_side[0] as Vector2)).normalized()


	var a: Vector2 = (front_side[0] as Vector2) - n_out * (t * 0.5)
	var b: Vector2 = (front_side[1] as Vector2) - n_out * (t * 0.5)



	var clear: = COURT_T * 0.5 + COURT_T * 0.9 + 0.03
	var crect: = c.rect
	if _on_edge(a, crect):
		a += along * clear
	if _on_edge(b, crect):
		b -= along * clear
	var len: = a.distance_to(b)
	if len < 3.0:
		return


	var depth: = (shell.size.y if absf(n_out.y) > 0.5 else shell.size.x) - t * 0.5 - clear
	var door: = rng.randf_range(len * 0.3, len * 0.7)
	_broken_run(a, b, door, 1.1, t, decay, rng)

	var rooms: = clampi(int(len / 5.0), 1, 3)
	for i in range(1, rooms):
		var at: = a + along * (len * float(i) / float(rooms) + rng.randf_range(-0.6, 0.6))

		var pa: = at - n_out * (t * 0.9 + 0.03)
		var pb: = at - n_out * depth
		if pa.distance_to(pb) < 2.0:
			continue
		_broken_run(pa, pb, pa.distance_to(pb) * rng.randf_range(0.35, 0.65), 0.9, t, 
			decay, rng)

	var inner: = shell.grow( - (COURT_T + 0.8))
	if inner.size.x > 1.5 and inner.size.y > 1.5:
		for _k in rng.randi_range(2, 4):
			var q: = Vector2(rng.randf_range(inner.position.x, inner.end.x), 
				rng.randf_range(inner.position.y, inner.end.y))
			var l: = rng.randf_range(2.2, 3.6)
			var bx: = Vector3(l, 0.14, 0.14) if rng.randf() < 0.5 else Vector3(0.14, 0.14, l)
			_wood_box(Vector3(q.x, 0.07 + rng.randf_range(0.0, 0.35), q.y), bx)






func _broken_run(a: Vector2, b: Vector2, door: float, door_w: float, t: float, 
		decay: float, rng: RandomNumberGenerator) -> void :
	var len: = a.distance_to(b)
	var d0: = clampf(door - door_w * 0.5, 0.0, len)
	var d1: = clampf(door + door_w * 0.5, 0.0, len)
	var pieces: Array = []
	_ruin_pieces(pieces, 0.0, d0, decay, rng)
	if d1 > d0 + 0.001:
		pieces.append([d0, d1, 0.0, MudWalls.Piece.GAP])
	_ruin_pieces(pieces, d1, len, decay, rng)
	walls.add_broken(a, b, pieces, t, MudWalls.Kind.RUIN, rng.randi(), decay * 0.8)




func _ruin_pieces(pieces: Array, x0: float, x1: float, decay: float, 
		rng: RandomNumberGenerator) -> void :
	var at: = x0
	while x1 - at > 0.05:
		var l: = minf(rng.randf_range(1.4, 4.2), x1 - at)
		if x1 - (at + l) < 0.6:
			l = x1 - at
		if rng.randf() < decay * 0.5 and l > 1.0:

			pieces.append([at, at + l, rng.randf_range(0.5, 0.95), MudWalls.Piece.HEAP])
		else:


			var tall: = rng.randf() > decay * 0.7 and l >= 2.4
			var h: = rng.randf_range(2.3, 3.1) if tall else rng.randf_range(0.9, 1.6)
			pieces.append([at, at + l, h, MudWalls.Piece.STAND])
		at += l


static func _on_edge(p: Vector2, r: Rect2) -> bool:
	return absf(p.x - r.position.x) < 0.3 or absf(p.x - r.end.x) < 0.3\
	or absf(p.y - r.position.y) < 0.3 or absf(p.y - r.end.y) < 0.3




static func _back_band(r: Rect2, front: Vector2, depth: float) -> Rect2:
	if front.y > 0.0:
		return Rect2(r.position.x, r.position.y, r.size.x, depth)
	if front.y < 0.0:
		return Rect2(r.position.x, r.end.y - depth, r.size.x, depth)
	if front.x > 0.0:
		return Rect2(r.position.x, r.position.y, depth, r.size.y)
	return Rect2(r.end.x - depth, r.position.y, depth, r.size.y)





func _pen_shelter(r: Rect2, gate: Vector2, rng: RandomNumberGenerator) -> void :
	if r.size.x < 4.0 or r.size.y < 4.0:
		return

	var c: = r.get_center()
	var out: = Vector2(0, 1)
	if gate != Vector2.INF:
		var to: = c - gate
		out = Vector2(signf(to.x), 0.0) if absf(to.x) > absf(to.y) else Vector2(0.0, signf(to.y))
	var along: = Vector2(absf(out.y), absf(out.x))
	var span: float = r.size.x if out.y != 0.0 else r.size.y
	var deep: float = r.size.y if out.y != 0.0 else r.size.x
	var w: = minf(rng.randf_range(3.5, 6.0), span - 0.6)
	var d: = minf(rng.randf_range(2.2, 3.0), deep - 1.8)
	if d < 1.6:
		return
	var back: = c + out * (deep * 0.5)

	_awning(back, - out, along, d, w, 2.05, 1.85, rng, false)
	var q: = back - out * (d * 0.55)
	_yard_clutter(Rect2(q - Vector2(1.6, 1.6), Vector2(3.2, 3.2)), gate, rng, 2)


func _store_compound(c: VillagesPlan.Compound, rng: RandomNumberGenerator) -> void :
	var hh: = rng.randf_range(COURT_H.x, COURT_H.y) * 0.92
	_perimeter(c.rect, Rect2(), c.front, hh, COURT_T, MudWalls.Kind.COMPOUND, rng, false)

	var sz: = Vector2(rng.randf_range(STORE.x, STORE.y), rng.randf_range(STORE.x, STORE.y * 0.8))
	var r: = c.rect.grow( - (COURT_T + 1.1))
	if r.size.x < sz.x + 1.0 or r.size.y < sz.y + 1.0:
		return
	var back: = - c.front
	var cx: = r.get_center().x + (r.size.x - sz.x) * 0.5 * (back.x if back.x != 0.0 else (1.0 if rng.randf() < 0.5 else -1.0))
	var cz: = r.get_center().y + (r.size.y - sz.y) * 0.5 * (back.y if back.y != 0.0 else (1.0 if rng.randf() < 0.5 else -1.0))
	var along_x: = sz.x >= sz.y
	var half_len: = (sz.x if along_x else sz.y) * 0.5
	var thick: = sz.y if along_x else sz.x
	var a: = Vector2(cx - half_len, cz) if along_x else Vector2(cx, cz - half_len)
	var b: = Vector2(cx + half_len, cz) if along_x else Vector2(cx, cz + half_len)
	walls.add_run(a, b, rng.randf_range(STORE_H.x, STORE_H.y), thick, 
		MudWalls.Kind.STORE, rng.randi())


	var gate: = gate_at
	_last_room = Rect2(Vector2(cx, cz) - sz * 0.5, sz)
	_pen_shelter(r, gate, rng)
	_yard_clutter(r, gate, rng, 5)






func _garden(g: VillagesPlan.Garden) -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = g.seed_v
	_perimeter(g.rect, Rect2(), g.gate, rng.randf_range(LOW_H.x, LOW_H.y), LOW_T, 
		MudWalls.Kind.GARDEN, rng, true)
	arena.reserve(g.rect)
	plantable.append([g.rect.grow(-1.4), 0, gate_at])
	gardens += 1






func _well(p: Vector2, seed_v: int) -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed_v ^ 41745
	var r: = rng.randf_range(0.85, 1.05)
	var h: = rng.randf_range(0.82, 0.95)
	if arena.add_box(Vector3(p.x, 0.0, p.y), Vector3(r * 1.8, h, r * 1.8), null, 
			{"dress": false, "fixed": true}) < 0:
		return
	wells += 1
	var node: = Node3D.new()
	node.name = "Well%d" % wells
	node.position = Vector3(p.x, 0.0, p.y)
	add_child(node)
	var kerb: = CylinderMesh.new()
	kerb.top_radius = r
	kerb.bottom_radius = r * 1.06
	kerb.height = h
	kerb.radial_segments = 20
	kerb.rings = 1
	var km: = MeshInstance3D.new()
	km.mesh = kerb
	km.position.y = h * 0.5
	km.material_override = walls.material
	node.add_child(km)

	if walls.shadow_material != null:
		km.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var ks: = MeshInstance3D.new()
		ks.mesh = kerb
		ks.position.y = h * 0.5
		ks.material_override = walls.shadow_material
		ks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		node.add_child(ks)
	var hole: = CylinderMesh.new()
	hole.top_radius = r * 0.72
	hole.bottom_radius = r * 0.72
	hole.height = 0.04
	hole.radial_segments = 16
	var hm: = MeshInstance3D.new()
	hm.mesh = hole
	hm.position.y = h + 0.005
	var dark: = StandardMaterial3D.new()
	dark.albedo_color = Color(0.05, 0.045, 0.04)
	dark.roughness = 1.0
	hm.material_override = dark
	node.add_child(hm)

	var wood: = StandardMaterial3D.new()
	wood.albedo_color = Color(0.3, 0.22, 0.15)
	wood.roughness = 0.9
	for s: float in [-1.0, 1.0]:
		var post: = MeshInstance3D.new()
		var pm: = BoxMesh.new()
		pm.size = Vector3(0.12, 1.55, 0.12)
		post.mesh = pm
		post.position = Vector3(s * r * 0.92, h + 0.62, 0.0)
		post.material_override = wood
		node.add_child(post)
	var beam: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = Vector3(r * 2.1, 0.11, 0.11)
	beam.mesh = bm
	beam.position = Vector3(0.0, h + 1.36, 0.0)
	beam.material_override = wood
	node.add_child(beam)
	node.rotation.y = rng.randf() * PI







func _outcrops(map_seed: int) -> void :
	var meshes: Array[Mesh] = []
	for i in ROCK_SHAPES:
		meshes.append(_block_mesh(45265 + i * 7919))
	if plan.outcrops.is_empty():
		return
	var mat: = ShaderMaterial.new()
	mat.shader = load("res://shaders/river_rock.gdshader")
	match style:
		MatchConfig.Style.SNOW:
			mat.set_shader_parameter("rock_colour", Color(0.44, 0.41, 0.37))
			mat.set_shader_parameter("rock_shade", Color(0.22, 0.2, 0.19))
			mat.set_shader_parameter("sand_colour", Color(0.93, 0.95, 0.98))
			mat.set_shader_parameter("sand_catch", 0.85)
			mat.set_shader_parameter("sand_face", 0.55)
		_:








			mat.set_shader_parameter("rock_colour", Color(0.8, 0.66, 0.5))
			mat.set_shader_parameter("rock_shade", Color(0.45, 0.34, 0.24))
			mat.set_shader_parameter("sand_colour", Color(0.86, 0.72, 0.54))
			mat.set_shader_parameter("sand_catch", 0.3)
			mat.set_shader_parameter("sand_face", 0.2)
			mat.set_shader_parameter("grain_relief", 1.1)
			mat.set_shader_parameter("blotch_relief", 0.8)
			mat.set_shader_parameter("wet_amount", 0.0)



	var xfs: Array = []
	for i in meshes.size():
		xfs.append({})
	var half: float = arena.half
	for o: Array in plan.outcrops:
		var c: Vector2 = o[0]
		var rad: float = o[1]
		var rng: = RandomNumberGenerator.new()
		rng.seed = int(o[2]) ^ map_seed









		var n: = int(clampf(rad * 4.0, 14.0, 56.0))
		var placed: Array = []
		for k in n:
			var big: = k < clampi(int(rad / 1.2), 4, 12)
			var sz: = rng.randf_range(2.0, 4.4) if big else rng.randf_range(0.5, 2.0)
			var ang: = rng.randf() * TAU
			var p: = c + Vector2(cos(ang), sin(ang)) * rng.randf_range(0.0, rad * 0.8) * sqrt(rng.randf())


			if not big and not placed.is_empty():
				var host: Array = placed[rng.randi() % placed.size()]
				p = (host[0] as Vector2) + Vector2(cos(ang), sin(ang))\
				* ((float(host[1]) + sz) * rng.randf_range(0.4, 0.55))



			var foot: = Rect2(p - Vector2(sz * 0.37, sz * 0.35), Vector2(sz * 0.74, sz * 0.7))


			if arena.water != null and not arena.water.rect_dry(foot, 3.0):
				continue
			var clash: = false
			for q: Array in placed:
				if (q[0] as Vector2).distance_to(p) < (float(q[1]) + sz) * 0.36:
					clash = true
					break
				if sz > 1.05 and float(q[1]) > 1.05 and (q[2] as Rect2).grow(0.03).intersects(foot):
					clash = true
					break
			if clash or absf(p.x) > half - 6.0 or absf(p.y) > half - 6.0:
				continue

			var hgt: = sz * rng.randf_range(0.42, 0.8)
			if sz > 1.05:


				if arena.add_box(Vector3(p.x, 0.0, p.y), Vector3(sz * 0.74, hgt * 0.92, sz * 0.7), 
						null, {"dress": false, "fixed": true}) < 0:
					continue
				rocks += 1
			placed.append([p, sz, foot])


			var b: = Basis(Vector3.UP, rng.randf() * TAU)\
			* Basis(Vector3(1, 0, 0), rng.randf_range(-0.16, 0.16))\
			* Basis(Vector3(0, 0, 1), rng.randf_range(-0.12, 0.12))\
			* Basis.from_scale(Vector3(sz, hgt, sz * rng.randf_range(0.72, 1.0)))
			var per: Dictionary = xfs[rng.randi() % meshes.size()]
			var key: = _chunk_key(p)
			var list: Array = per.get(key, [])
			list.append(Transform3D(b, Vector3(p.x, -0.14 * hgt, p.y)))
			per[key] = list
	var tone: = RandomNumberGenerator.new()
	tone.seed = map_seed ^ 1806
	for i in meshes.size():
		var per: Dictionary = xfs[i]
		for key: Vector2i in per:
			var list: Array = per[key]
			var mm: = MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = true
			mm.mesh = meshes[i]
			mm.instance_count = list.size()
			for k in list.size():
				mm.set_instance_transform(k, list[k])


				var v: = tone.randf_range(0.86, 1.1)
				mm.set_instance_color(k, Color(v * tone.randf_range(0.97, 1.04), v, 
					v * tone.randf_range(0.92, 1.0)))


			var box: = AABB(Vector3(float(key.x) * CHUNK - 5.0, -1.0, float(key.y) * CHUNK - 5.0), 
				Vector3(CHUNK + 10.0, 7.0, CHUNK + 10.0))
			mm.custom_aabb = box
			var mi: = MultiMeshInstance3D.new()
			mi.name = "Outcrop%d_%d_%d" % [i, key.x, key.y]
			mi.multimesh = mm
			mi.custom_aabb = box
			mi.material_override = mat
			add_child(mi)















const PEBBLE_PER_R: = 5.0
const PEBBLE_PER_TRACK_M: = 0.12
const PEBBLE_LOOSE_PER: = 900.0


func _pebbles(map_seed: int) -> void :
	if not MatchConfig.is_dressed(style):
		return
	var rng: = RandomNumberGenerator.new()
	rng.seed = map_seed ^ 10402590
	var half: float = arena.half
	var per: = {}
	var placed: = 0


	var spots: Array[Vector2] = []
	for o: Array in plan.outcrops:

		for _k in int(float(o[1]) * PEBBLE_PER_R):
			spots.append((o[0] as Vector2) + Vector2.from_angle(rng.randf() * TAU)\
			* (float(o[1]) * lerpf(0.6, 1.9, pow(rng.randf(), 1.6))))
	for rd in plan.roads:
		if rd.kind != TownPlan.Road.Kind.HIGHWAY:
			continue

		var len: float = rd.a.distance_to(rd.b)
		var u: Vector2 = (rd.b - rd.a) / maxf(len, 0.01)
		for _k in int(len * PEBBLE_PER_TRACK_M + rng.randf()):
			spots.append(rd.a.lerp(rd.b, rng.randf()) + Vector2( - u.y, u.x)\
			* (1.0 if rng.randf() < 0.5 else -1.0) * (rd.width * 0.5 + rng.randf_range(0.8, 3.5)))

	for _k in int(half * half * 4.0 / PEBBLE_LOOSE_PER):
		spots.append(Vector2(rng.randf_range( - half + 4.0, half - 4.0), 
			rng.randf_range( - half + 4.0, half - 4.0)))
	for p: Vector2 in spots:
		if absf(p.x) > half - 4.0 or absf(p.y) > half - 4.0:
			continue
		if plan.site_at(p) >= 0:
			continue
		if not arena.plan.off_road(p, 0.8):
			continue
		var s: = lerpf(0.13, 0.55, pow(rng.randf(), 2.0))
		var b: = Basis(Vector3.UP, rng.randf() * TAU)\
		* Basis.from_scale(Vector3(s, s * rng.randf_range(0.45, 0.8), s * rng.randf_range(0.7, 1.0)))
		var key: = _chunk_key(p)
		var list: Array = per.get(key, [])
		list.append(Transform3D(b, Vector3(p.x, -0.03 * s, p.y)))
		per[key] = list
		placed += 1
	var mesh: = _boulder_mesh(2539, 1)
	var mat: = ShaderMaterial.new()
	mat.shader = load("res://shaders/river_rock.gdshader")


	mat.set_shader_parameter("rock_colour", Color(0.42, 0.34, 0.26))
	mat.set_shader_parameter("rock_shade", Color(0.24, 0.19, 0.14))
	mat.set_shader_parameter("sand_colour", Color(0.92, 0.8, 0.61))
	mat.set_shader_parameter("sand_catch", 0.15)
	mat.set_shader_parameter("wet_amount", 0.0)
	if style == MatchConfig.Style.SNOW:
		mat.set_shader_parameter("rock_colour", Color(0.42, 0.4, 0.37))
		mat.set_shader_parameter("sand_colour", Color(0.93, 0.95, 0.98))
		mat.set_shader_parameter("sand_catch", 0.8)
	var tone: = RandomNumberGenerator.new()
	tone.seed = map_seed ^ 1807
	for key: Vector2i in per:
		var list: Array = per[key]
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = mesh
		mm.instance_count = list.size()
		for k in list.size():
			mm.set_instance_transform(k, list[k])
			var v: = tone.randf_range(0.8, 1.15) if tone.randf() < 0.66\
			else tone.randf_range(1.6, 1.9)
			mm.set_instance_color(k, Color(v, v * tone.randf_range(0.95, 1.0), v * tone.randf_range(0.88, 1.0)))
		var box: = AABB(Vector3(float(key.x) * CHUNK - 1.0, -0.5, float(key.y) * CHUNK - 1.0), 
			Vector3(CHUNK + 2.0, 1.5, CHUNK + 2.0))
		mm.custom_aabb = box
		var mi: = MultiMeshInstance3D.new()
		mi.name = "Pebbles_%d_%d" % [key.x, key.y]
		mi.multimesh = mm
		mi.custom_aabb = box
		mi.material_override = mat
		add_child(mi)
	pebbles = placed


var pebbles: = 0










static func _block_mesh(seed_v: int) -> ArrayMesh:
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed_v
	var ext: = Vector3(0.5, 0.5, 0.5)
	var planes: Array[Plane] = Geometry3D.build_box_planes(ext)
	for k in rng.randi_range(6, 10):
		var nrm: = Vector3(rng.randf_range(-1.0, 1.0), rng.randf_range(-0.2, 1.0), 
			rng.randf_range(-1.0, 1.0)).normalized()
		var support: = absf(nrm.x) * ext.x + absf(nrm.y) * ext.y + absf(nrm.z) * ext.z
		planes.append(Plane(nrm, support * rng.randf_range(0.64, 0.9)))
	var raw: = Geometry3D.compute_convex_mesh_points(planes)

	var pts: Array[Vector3] = []
	for p in raw:
		var dup: = false
		for q in pts:
			if q.distance_squared_to(p) < 1e-08:
				dup = true
				break
		if not dup:
			pts.append(p)
	var lo: = Vector3(INF, INF, INF)
	var hi: = Vector3( - INF, - INF, - INF)
	for p in pts:
		lo = lo.min(p)
		hi = hi.max(p)
	var size: = hi - lo
	var mid: = (lo + hi) * 0.5
	var unit: = func(p: Vector3) -> Vector3:
		return Vector3((p.x - mid.x) / size.x, (p.y - lo.y) / size.y, (p.z - mid.z) / size.z)
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for pl: Plane in planes:
		var on: Array[Vector3] = []
		for p in pts:
			if absf(pl.distance_to(p)) < 0.0001:
				on.append(p)
		if on.size() < 3:
			continue
		var c: = Vector3.ZERO
		for p in on:
			c += p
		c /= float(on.size())
		var u: = (on[0] - c).normalized()
		var w: = pl.normal.cross(u)
		on.sort_custom( func(a: Vector3, b: Vector3) -> bool:
			return atan2((a - c).dot(w), (a - c).dot(u)) < atan2((b - c).dot(w), (b - c).dot(u)))
		for k in range(1, on.size() - 1):
			var a: Vector3 = unit.call(on[0])
			var b: Vector3 = unit.call(on[k])
			var d: Vector3 = unit.call(on[k + 1])
			var fn: = (b - a).cross(d - a)
			if fn.length_squared() < 1e-12:
				continue




			var out_n: = (pl.normal * size).normalized()
			if fn.dot(out_n) > 0.0:
				var t: = b
				b = d
				d = t
			for v: Vector3 in [a, b, d]:
				st.set_normal(out_n)
				st.add_vertex(v)
	return st.commit()


static func _boulder_mesh(seed_v: int, levels: = 2) -> ArrayMesh:
	var noise: = FastNoiseLite.new()
	noise.seed = seed_v
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 1.3
	noise.fractal_octaves = 3

	var t: = (1.0 + sqrt(5.0)) * 0.5
	var verts: Array[Vector3] = [
		Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, - t, 0), Vector3(1, - t, 0), 
		Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, - t), Vector3(0, 1, - t), 
		Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3( - t, 0, -1), Vector3( - t, 0, 1)]
	for i in verts.size():
		verts[i] = verts[i].normalized()
	var faces: Array = [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], 
		[1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8], 
		[3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], 
		[4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]
	for _level in levels:
		var mid: = {}
		var next: Array = []
		for f: Array in faces:
			var m: = []
			for e in 3:
				var a: int = f[e]
				var b: int = f[(e + 1) % 3]
				var key: = Vector2i(mini(a, b), maxi(a, b))
				if not mid.has(key):
					verts.append(((verts[a] + verts[b]) * 0.5).normalized())
					mid[key] = verts.size() - 1
				m.append(mid[key])
			next.append([f[0], m[0], m[2]])
			next.append([f[1], m[1], m[0]])
			next.append([f[2], m[2], m[1]])
			next.append([m[0], m[1], m[2]])
		faces = next


	var squash: = 0.76
	for i in verts.size():
		var v: Vector3 = verts[i]
		var r: = 1.0 + noise.get_noise_3dv(v * 0.9) * 0.36 + noise.get_noise_3dv(v * 3.1) * 0.1
		var p: = v * r
		p.y = maxf(p.y * squash, -0.35)
		verts[i] = p

	var lo: = Vector3(INF, INF, INF)
	var hi: = Vector3( - INF, - INF, - INF)
	for v in verts:
		lo = lo.min(v)
		hi = hi.max(v)
	var size: = hi - lo
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for f: Array in faces:
		for k in [0, 2, 1]:
			var v: Vector3 = verts[f[k]]
			st.add_vertex(Vector3((v.x - (lo.x + hi.x) * 0.5) / size.x, 
				(v.y - lo.y) / size.y, (v.z - (lo.z + hi.z) * 0.5) / size.z))
	st.index()
	st.generate_normals()
	return st.commit()








const ROOM_D: = Vector2(2.9, 4.1)
const ROOM_L: = Vector2(3.4, 6.2)
const ROOM_H: = Vector2(2.35, 2.75)
var _last_room: = Rect2()



var _clutter_placed: Array[Rect2] = []


func _side_room(court: Rect2, house: Rect2, gate: Vector2, rng: RandomNumberGenerator) -> Rect2:
	_last_room = Rect2()
	if rng.randf() > 0.68:
		return court

	var edges: = [[Vector2(-1, 0), court.size.y, court.size.x], 
		[Vector2(1, 0), court.size.y, court.size.x], 
		[Vector2(0, -1), court.size.x, court.size.y], 
		[Vector2(0, 1), court.size.x, court.size.y]]
	var start: = rng.randi() % 4
	for k in 4:
		var e: Array = edges[(start + k) % 4]
		var out: Vector2 = e[0]
		var run: float = e[1]
		var across: float = e[2]
		var d: = rng.randf_range(ROOM_D.x, ROOM_D.y)
		var l: = minf(rng.randf_range(ROOM_L.x, ROOM_L.y), run)

		if across < d + 3.2 or l < ROOM_L.x:
			continue


		var reach: = 1.2 - COURT_T - 0.02
		var r: = Rect2()
		var at_end: = rng.randf() < 0.5
		if out.x != 0.0:
			var x0: float = court.end.x - d if out.x > 0.0 else court.position.x - reach
			var z0: float = court.position.y if at_end else court.end.y - l
			r = Rect2(x0, z0, d + reach, l)
		else:
			var z0: float = court.end.y - d if out.y > 0.0 else court.position.y - reach
			var w: float = d + reach
			var x0: float = court.position.x if at_end else court.end.x - l
			r = Rect2(x0, z0, l, w)
		if gate != Vector2.INF and r.grow(2.6).has_point(gate):
			continue
		if house.size.x > 0.0 and r.grow(2.4).intersects(house):
			continue



		if not RoofTerrace.old_landing and _on_stair(r.grow(0.6)):
			continue

		var along_x: = r.size.x >= r.size.y
		var mid: = r.get_center()
		var half_l: = (r.size.x if along_x else r.size.y) * 0.5
		var a: = Vector2(mid.x - half_l, mid.y) if along_x else Vector2(mid.x, mid.y - half_l)
		var b: = Vector2(mid.x + half_l, mid.y) if along_x else Vector2(mid.x, mid.y + half_l)
		if walls.add_run(a, b, rng.randf_range(ROOM_H.x, ROOM_H.y), 
				r.size.y if along_x else r.size.x, MudWalls.Kind.STORE, rng.randi()) < 0:
			continue
		rooms += 1
		_last_room = r

		var face: = - out


		var door_c: = r.get_center() + face * ((r.size.x if face.x != 0.0 else r.size.y) * 0.5 - 0.02)
		_door(door_c, face, rng.randf_range(0.85, 1.05), rng.randf_range(1.75, 1.95))

		var left: = court
		if out.x > 0.0:
			left = Rect2(court.position, Vector2(court.size.x - d - 0.4, court.size.y))
		elif out.x < 0.0:
			left = Rect2(court.position.x + d + 0.4, court.position.y, 
				court.size.x - d - 0.4, court.size.y)
		elif out.y > 0.0:
			left = Rect2(court.position, Vector2(court.size.x, court.size.y - d - 0.4))
		else:
			left = Rect2(court.position.x, court.position.y + d + 0.4, 
				court.size.x, court.size.y - d - 0.4)
		return left
	return court



func _porch(house: Rect2, court: Rect2, rng: RandomNumberGenerator) -> void :

	var out: = Vector2.ZERO
	if court.position.y >= house.end.y - 0.5:
		out = Vector2(0, 1)
	elif court.end.y <= house.position.y + 0.5:
		out = Vector2(0, -1)
	elif court.position.x >= house.end.x - 0.5:
		out = Vector2(1, 0)
	else:
		out = Vector2(-1, 0)
	var room: float = court.size.y if out.y != 0.0 else court.size.x
	var depth: = minf(rng.randf_range(2.3, 3.3), room - 1.2)
	if depth < 1.8:
		return
	var along: = Vector2(absf(out.y), absf(out.x))
	var span: float = house.size.x if out.y != 0.0 else house.size.y
	var w: = minf(rng.randf_range(3.2, 6.5), span - 1.0)
	if w < 2.4:
		return
	var face_c: = house.get_center() + out * ((house.size.y if out.y != 0.0 else house.size.x) * 0.5 + 0.28)
	var slide: = rng.randf_range(-0.5, 0.5) * (span - w - 0.6)
	var hi_mid: = face_c + along * slide
	var r: = _awning_rect(hi_mid, out, along, depth, w)




	if not old_porch and _on_stair(r):
		var room_along: = span - 0.6
		var tries: Array = [[ - slide, w], [(room_along - w) * 0.5, w], [ - (room_along - w) * 0.5, w], 
			[(room_along - 2.4) * 0.5, 2.4], [ - (room_along - 2.4) * 0.5, 2.4]]
		var fitted: = false
		for t: Array in tries:
			var hm: Vector2 = face_c + along * float(t[0])
			var rr: = _awning_rect(hm, out, along, depth, float(t[1]))
			if not _on_stair(rr) and not (_last_room.size.x > 0.0 and rr.intersects(_last_room.grow(0.3))):
				hi_mid = hm
				w = float(t[1])
				r = rr
				fitted = true
				break
		if not fitted:
			porches_off_stair += 1
			return
	if _last_room.size.x > 0.0 and r.intersects(_last_room.grow(0.3)):
		return
	_awning(hi_mid, out, along, depth, w, rng.randf_range(2.55, 2.8), 
		rng.randf_range(2.1, 2.3), rng, false)


static var old_porch: = UserArgs.args.has("--oldporch")

var porches_off_stair: = 0




func _on_stair(r: Rect2) -> bool:
	for q: Rect2 in _clutter_placed:
		if q.grow(0.3).intersects(r):
			return true
	return false




var awning_edges: Array = []

var awning_rects: Array[Rect2] = []




func awnings_against(r: Rect2) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for e: Array in awning_edges:
		if r.has_point(e[0]):
			out.append(e[1])
	return out



func _shop_front(c: VillagesPlan.Compound, rng: RandomNumberGenerator) -> void :
	var out: = c.front
	var along: = Vector2(absf(out.y), absf(out.x))
	var edge_c: = c.rect.get_center() + out * ((c.rect.size.y if out.y != 0.0 else c.rect.size.x) * 0.5)

	var free: float = arena.plan.distance_to_road(edge_c + out * 0.2) - VillagesPlan.LANE_W * 0.5
	var depth: = clampf(free - 0.3, 0.0, 2.8)
	if depth < 1.3:
		return
	var span: float = c.rect.size.x if out.y != 0.0 else c.rect.size.y
	var w: = minf(rng.randf_range(4.0, 8.0), span - 1.0)
	var hi_mid: = edge_c + along * rng.randf_range(-0.3, 0.3) * (span - w)
	_awning(hi_mid, out, along, depth, w, rng.randf_range(2.45, 2.65), 
		rng.randf_range(2.05, 2.2), rng, rng.randf() < 0.45)

	var n: = rng.randi_range(1, 3)
	for i in n:
		var p: = hi_mid + along * rng.randf_range( - w * 0.4, w * 0.4) + out * rng.randf_range(0.5, depth * 0.7)
		_prop([&"crate", &"barrel", &"gas_bottle"][rng.randi() % 3], p, rng.randf() * TAU)





func _stall(at: Vector2, u: Vector2, seed_v: int) -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed_v
	var along: = u.normalized()
	var out: = Vector2( - along.y, along.x)
	var w: = rng.randf_range(3.0, 4.0)
	var d: = rng.randf_range(2.4, 3.0)
	var counter: = Vector3(w * 0.8 if along.x != 0.0 else 0.8, 0.95, 0.8 if along.x != 0.0 else w * 0.8)
	if arena.add_box(Vector3(at.x, 0.0, at.y), counter, null, {"dress": false, "fixed": true}) < 0:
		return
	stalls += 1

	_wood_box(Vector3(at.x, 0.88, at.y), Vector3(counter.x, 0.08, counter.z))
	for s: float in [-0.42, 0.42]:
		var leg: = Vector2(at.x, at.y) + along * (w * 0.8 * s)
		_wood_box(Vector3(leg.x, 0.42, leg.y), Vector3(0.08, 0.84, 0.08))



	var hi_mid: = at - out * (d * 0.5)
	_awning(hi_mid, out, along, d, w, rng.randf_range(2.35, 2.55), rng.randf_range(2.05, 2.2), 
		rng, rng.randf() < 0.5, true, STALL_COLS)


	var goods: = _tool(_cloth, at, true)
	var anchor: = Color(at.x, at.y, 0.0, 0.0)
	var n_goods: = rng.randi_range(3, 5)
	for i in n_goods:
		var t: = (float(i) + 0.5) / float(n_goods) - 0.5
		var p: = at + along * (t * w * 0.72) + out * rng.randf_range(-0.12, 0.12)
		var gs: = Vector3(rng.randf_range(0.42, 0.62), rng.randf_range(0.16, 0.3), 
			rng.randf_range(0.36, 0.5))
		if along.x == 0.0:
			gs = Vector3(gs.z, gs.y, gs.x)
		_goods_box(goods, Vector3(p.x, 0.92 + gs.y * 0.5, p.y), gs, 
			GOODS_COLS[rng.randi() % GOODS_COLS.size()] * rng.randf_range(0.9, 1.08), anchor)


	for i in rng.randi_range(1, 2):
		var p: = at + along * ((-0.25 if i == 0 else 0.25) * w + rng.randf_range(-0.04, 0.04) * w) - out * 0.75
		_prop([&"crate", &"bucket", &"jerrycan"][rng.randi() % 3], 
			Vector2(p.x, p.y), rng.randf() * TAU, 0.0)





func _yard_clutter(r: Rect2, gate: Vector2, rng: RandomNumberGenerator, n: int) -> void :
	if r.size.x < 2.0 or r.size.y < 2.0:
		return
	var groups: = 0
	var tries: = 0
	var placed: = _clutter_placed
	while groups < n / 2 + 1 and tries < 10:
		tries += 1

		var side: = rng.randi() % 4
		var p: = Vector2.ZERO
		var along: = Vector2.ZERO
		match side:
			0:
				p = Vector2(r.position.x + 0.5, rng.randf_range(r.position.y + 1.0, r.end.y - 1.0))
				along = Vector2(0, 1)
			1:
				p = Vector2(r.end.x - 0.5, rng.randf_range(r.position.y + 1.0, r.end.y - 1.0))
				along = Vector2(0, 1)
			2:
				p = Vector2(rng.randf_range(r.position.x + 1.0, r.end.x - 1.0), r.position.y + 0.5)
				along = Vector2(1, 0)
			_:
				p = Vector2(rng.randf_range(r.position.x + 1.0, r.end.x - 1.0), r.end.y - 0.5)
				along = Vector2(1, 0)
		if gate != Vector2.INF and p.distance_to(gate) < 3.0:
			continue
		if _last_room.size.x > 0.0 and _last_room.grow(0.6).has_point(p):
			continue
		var k: = rng.randi_range(2, 3)
		var foot: = Vector2(1.3 if along.x != 0.0 else 0.75, 0.75 if along.x != 0.0 else 1.3)
		var fr: = Rect2(p - foot * 0.5, foot)
		var clash: = false
		for q: Rect2 in placed:
			if q.grow(0.35).intersects(fr):
				clash = true
				break
		if clash:
			continue
		if arena.add_box(Vector3(p.x, 0.0, p.y), Vector3(foot.x, 0.9, foot.y), null, 
				{"dress": false, "fixed": true}) < 0:
			continue
		placed.append(fr)
		groups += 1
		for i in k:
			var q: = p + along * (float(i) - float(k - 1) * 0.5) * 0.42
			var id: StringName = [&"barrel", &"barrel", &"crate", &"jerrycan", &"gas_bottle", 
				&"bucket"][rng.randi() % 6]
			_prop(id, q, rng.randf() * TAU)









const CHUNK: = 64.0
const AWNING_COLS: = [
	Color(0.55, 0.16, 0.1), 
	Color(0.62, 0.3, 0.12), 
	Color(0.7, 0.63, 0.5), 
	Color(0.3, 0.4, 0.48), 
	Color(0.4, 0.4, 0.26), 
	Color(0.7, 0.5, 0.22), 
	Color(0.44, 0.16, 0.14), 
	Color(0.72, 0.68, 0.58), 
]

const STALL_COLS: = [
	Color(0.58, 0.14, 0.09), 
	Color(0.64, 0.3, 0.11), 
	Color(0.3, 0.4, 0.5), 
	Color(0.72, 0.48, 0.18), 
	Color(0.46, 0.14, 0.14), 
	Color(0.62, 0.22, 0.3), 
]

const GOODS_COLS: = [
	Color(0.86, 0.46, 0.1), 
	Color(0.36, 0.48, 0.16), 
	Color(0.7, 0.15, 0.1), 
	Color(0.44, 0.24, 0.12), 
	Color(0.8, 0.7, 0.46), 
	Color(0.85, 0.68, 0.18), 
]
var _cloth: = {}
var _wood: = {}
var _dark: = {}
var _props: = {}
var _prop_parts: = {}


func _chunk_key(at: Vector2) -> Vector2i:
	return Vector2i(floori(at.x / CHUNK), floori(at.y / CHUNK))


func _tool(dict: Dictionary, at: Vector2, custom: = false) -> SurfaceTool:
	var key: = _chunk_key(at)
	var st: SurfaceTool = dict.get(key)
	if st == null:
		st = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		if custom:
			st.set_custom_format(0, SurfaceTool.CUSTOM_RGBA_FLOAT)
		dict[key] = st
	return st





static func _awning_rect(hi_mid: Vector2, out: Vector2, along: Vector2, depth: float, 
		w: float) -> Rect2:
	var a: = hi_mid - along * (w * 0.5)
	var b: = hi_mid + along * (w * 0.5) + out * depth
	return Rect2(Vector2(minf(a.x, b.x), minf(a.y, b.y)), (a - b).abs())





func _awning(hi_mid: Vector2, out: Vector2, along: Vector2, depth: float, w: float, 
		h_hi: float, h_lo: float, rng: RandomNumberGenerator, stripe: bool, 
		free: = false, cols: Array = AWNING_COLS) -> void :
	awnings += 1
	awning_edges.append([hi_mid, hi_mid + out * (depth * 0.5)])
	awning_rects.append(_awning_rect(hi_mid, out, along, depth, w))
	var col: Color = cols[rng.randi() % cols.size()]
	col = col * rng.randf_range(0.9, 1.08)
	var sag: = rng.randf_range(0.07, 0.16)
	var nu: = 5
	var nv: = maxi(3, int(w / 0.8))
	var centre: = hi_mid + out * (depth * 0.5)
	var st: = _tool(_cloth, centre, true)
	var anchor: = Color(centre.x, centre.y, 1.0 if stripe else 0.0, 0.0)

	var n: = Vector3(out.x * (h_hi - h_lo) / depth, 1.0, out.y * (h_hi - h_lo) / depth).normalized()
	var pts: = []
	for i in nu + 1:
		var row: = []
		var u: = float(i) / float(nu)
		for j in nv + 1:
			var v: = float(j) / float(nv)
			var p: = hi_mid + out * (u * depth) + along * ((v - 0.5) * w)
			var y: = lerpf(h_hi, h_lo, u) - sag * sin(PI * u) * sin(PI * v) - sag * 0.4 * u * sin(PI * v)
			var slack: = sin(PI * v) * pow(u, 0.7) * 0.95
			row.append([Vector3(p.x, y, p.y), slack, Vector2(u * depth, v * w)])
		pts.append(row)
	for i in nu:
		for j in nv:
			var q: = [pts[i][j], pts[i][j + 1], pts[i + 1][j + 1], pts[i + 1][j]]
			for k in [0, 1, 2, 0, 2, 3]:
				var e: Array = q[k]
				var c: = col
				c.a = float(e[1])
				st.set_color(c)
				st.set_normal(n)
				st.set_uv(e[2])
				st.set_custom(0, anchor)
				st.add_vertex(e[0])


	var pole_vs: = [0.0, 1.0] if w < 4.6 else [0.0, 0.5, 1.0]
	for v: float in pole_vs:
		var foot: = hi_mid + out * (depth - 0.06) + along * ((v - 0.5) * w * 0.98)
		_wood_box(Vector3(foot.x, h_lo * 0.5, foot.y), Vector3(0.075, h_lo, 0.075))
		if free:
			var back: = hi_mid + out * 0.06 + along * ((v - 0.5) * w * 0.98)
			_wood_box(Vector3(back.x, h_hi * 0.5, back.y), Vector3(0.075, h_hi, 0.075))






static func _goods_box(st: SurfaceTool, c: Vector3, s: Vector3, col: Color, 
		anchor: Color) -> void :
	col.a = 0.0
	var h: = s * 0.5
	var faces: = [
		[Vector3.UP, [Vector3( - h.x, h.y, - h.z), Vector3(h.x, h.y, - h.z), Vector3(h.x, h.y, h.z), Vector3( - h.x, h.y, h.z)]], 
		[Vector3.RIGHT, [Vector3(h.x, - h.y, - h.z), Vector3(h.x, - h.y, h.z), Vector3(h.x, h.y, h.z), Vector3(h.x, h.y, - h.z)]], 
		[Vector3.LEFT, [Vector3( - h.x, - h.y, h.z), Vector3( - h.x, - h.y, - h.z), Vector3( - h.x, h.y, - h.z), Vector3( - h.x, h.y, h.z)]], 
		[Vector3.BACK, [Vector3(h.x, - h.y, h.z), Vector3( - h.x, - h.y, h.z), Vector3( - h.x, h.y, h.z), Vector3(h.x, h.y, h.z)]], 
		[Vector3.FORWARD, [Vector3( - h.x, - h.y, - h.z), Vector3(h.x, - h.y, - h.z), Vector3(h.x, h.y, - h.z), Vector3( - h.x, h.y, - h.z)]], 
	]
	for f: Array in faces:
		var nrm: Vector3 = f[0]
		var q: Array = f[1]
		var fn: = ((q[1] as Vector3) - (q[0] as Vector3)).cross((q[3] as Vector3) - (q[0] as Vector3))
		var order: = [0, 1, 2, 0, 2, 3] if fn.dot(nrm) < 0.0 else [0, 2, 1, 0, 3, 2]
		for k: int in order:
			var v: Vector3 = q[k]
			st.set_color(col)
			st.set_normal(nrm)
			st.set_uv(Vector2(v.x + v.z, v.y))
			st.set_custom(0, anchor)
			st.add_vertex(c + v)


func _wood_box(c: Vector3, size: Vector3) -> void :
	_box_into(_tool(_wood, Vector2(c.x, c.z)), c, size)




func _door(at: Vector2, face: Vector2, w: float, h: float) -> void :
	var size: = Vector3(w if face.y != 0.0 else 0.13, h, 0.13 if face.y != 0.0 else w)
	_box_into(_tool(_dark, at), Vector3(at.x, h * 0.5, at.y), size)


static func _box_into(st: SurfaceTool, c: Vector3, s: Vector3) -> void :
	var h: = s * 0.5
	var faces: = [
		[Vector3.UP, [Vector3( - h.x, h.y, - h.z), Vector3(h.x, h.y, - h.z), Vector3(h.x, h.y, h.z), Vector3( - h.x, h.y, h.z)]], 
		[Vector3.RIGHT, [Vector3(h.x, - h.y, - h.z), Vector3(h.x, - h.y, h.z), Vector3(h.x, h.y, h.z), Vector3(h.x, h.y, - h.z)]], 
		[Vector3.LEFT, [Vector3( - h.x, - h.y, h.z), Vector3( - h.x, - h.y, - h.z), Vector3( - h.x, h.y, - h.z), Vector3( - h.x, h.y, h.z)]], 
		[Vector3.BACK, [Vector3(h.x, - h.y, h.z), Vector3( - h.x, - h.y, h.z), Vector3( - h.x, h.y, h.z), Vector3(h.x, h.y, h.z)]], 
		[Vector3.FORWARD, [Vector3( - h.x, - h.y, - h.z), Vector3(h.x, - h.y, - h.z), Vector3(h.x, h.y, - h.z), Vector3( - h.x, h.y, - h.z)]], 
	]
	for f: Array in faces:
		var nrm: Vector3 = f[0]
		var q: Array = f[1]
		var fn: = ((q[1] as Vector3) - (q[0] as Vector3)).cross((q[3] as Vector3) - (q[0] as Vector3))
		var order: = [0, 1, 2, 0, 2, 3] if fn.dot(nrm) < 0.0 else [0, 2, 1, 0, 3, 2]
		for k in order:
			st.set_normal(nrm)
			st.add_vertex(c + (q[k] as Vector3))



func _prop(id: StringName, at: Vector2, yaw: float, lift: = 0.0) -> void :
	if not BuildingProps.CATALOG.has(id):
		return
	clutter += 1
	var key: = _chunk_key(at)
	var per: Dictionary = _props.get(id, {})
	var list: Array = per.get(key, [])
	var g: = BuildingProps.geom(id)
	var sc: float = g["scale"]
	var basis: = Basis(Vector3.UP, yaw)
	var anchor: Vector3 = g["anchor"]
	var origin: = Vector3(at.x, lift, at.y) - basis * (anchor * sc)
	list.append(Transform3D(basis.scaled(Vector3.ONE * sc), origin))
	per[key] = list
	_props[id] = per




func _parts(id: StringName) -> Array:
	if _prop_parts.has(id):
		return _prop_parts[id]
	var out: Array = []
	var spec: Dictionary = BuildingProps.CATALOG[id]
	var ps: = load(BuildingProps.scene_path(String(spec["file"]))) as PackedScene
	if ps != null:
		var root: = ps.instantiate() as Node3D
		if root != null:
			var stack: Array = [root]
			while not stack.is_empty():
				var nd: Node = stack.pop_back()
				for ch in nd.get_children():
					stack.append(ch)
				if nd is MeshInstance3D and (nd as MeshInstance3D).mesh != null:
					var mesh: = ((nd as MeshInstance3D).mesh as Mesh).duplicate() as Mesh
					BuildingProps.tame_mesh(mesh)
					var xf: = Transform3D.IDENTITY
					var walk: Node = nd
					while walk != null and walk != root:
						if walk is Node3D:
							xf = (walk as Node3D).transform * xf
						walk = walk.get_parent()
					out.append([mesh, xf])
			root.free()
	_prop_parts[id] = out
	return out


func _commit_dressing() -> void :
	if not MatchConfig.is_dressed(style):
		return
	var cloth: = ShaderMaterial.new()
	cloth.shader = load("res://shaders/awning.gdshader")

	cloth.set_shader_parameter("far_aa", 0.0 if UserArgs.args.has("--oldclothaa") else 1.0)
	cloth.set_shader_parameter("wind_dir", Weather.dir() if Weather.dir() != Vector2.ZERO else Vector2(0.82, 0.57))
	awning_material = cloth
	var wood: = StandardMaterial3D.new()
	wood.albedo_color = Color(0.3, 0.23, 0.16)
	wood.roughness = 0.92
	var dark: = StandardMaterial3D.new()
	dark.albedo_color = Color(0.045, 0.04, 0.035)
	dark.roughness = 1.0
	for pair: Array in [[_cloth, cloth, "Awnings"], [_wood, wood, "Timber"], [_dark, dark, "Doors"]]:
		var dict: Dictionary = pair[0]
		for key: Vector2i in dict:
			var mesh: ArrayMesh = (dict[key] as SurfaceTool).commit()
			if mesh.get_surface_count() == 0:
				continue
			var mi: = MeshInstance3D.new()
			mi.name = "%s_%d_%d" % [pair[2], key.x, key.y]
			mi.mesh = mesh
			mi.material_override = pair[1]
			add_child(mi)
	var half: float = arena.half
	for id: StringName in _props:
		var parts: = _parts(id)
		var per: Dictionary = _props[id]
		for key: Vector2i in per:
			var list: Array = per[key]
			for part: Array in parts:
				var mm: = MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				mm.mesh = part[0]
				mm.instance_count = list.size()
				for k in list.size():
					mm.set_instance_transform(k, (list[k] as Transform3D) * (part[1] as Transform3D))
				var box: = AABB(Vector3(float(key.x) * CHUNK - 2.0, -1.0, float(key.y) * CHUNK - 2.0), 
					Vector3(CHUNK + 4.0, 6.0, CHUNK + 4.0))
				mm.custom_aabb = box
				var mi: = MultiMeshInstance3D.new()
				mi.name = "%s_%d_%d" % [id, key.x, key.y]
				mi.multimesh = mm
				mi.custom_aabb = box
				add_child(mi)



var awning_material: ShaderMaterial = null


func summary() -> String:
	return "villages: %d houses (%d refused, %.0f ms), %d rooms, %d ruins, %d pens, %d stores, %d gardens, %d wells, %d stalls, %d awnings, %d clutter, %d boulders · %s" % [
		houses, refused, house_ms, rooms, ruins, pens, stores, gardens, wells, stalls, 
		awnings, clutter, rocks, walls.summary() if walls != null else "no walls"]
