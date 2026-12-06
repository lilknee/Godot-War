class_name HescoPlan
extends RefCounted










































const FOOT: = 1.5
const TALL_H: = 1.52
const MED_H: = 1.08

const HALF_MAIN: = 11.25
const HALF_SMALL: = 8.25

const WIRE_OUT: = 2.3

const WIRE_LANE: = 4.6

const GATE_BLOCKS: = 2

const CHICANE_IN: = 3.2
const CHICANE_BLOCKS_MAIN: = 3

const CHICANE_IN_SMALL: = 2.55

enum Kind{TALL, MED}



class Spot:
	var at: = Vector3.ZERO
	var yaw: = 0.0
	var kind: = Kind.TALL
	var tex: = 0
	var wire: = false

	var wall: = 0

	var slot: = 0

	var lean: = Vector2.ZERO
	var nudge: = Vector2.ZERO
	var turn: = 0.0
	var rise: = 1.0
	var seed: = 0.0




class Bags:
	var line: = PackedVector3Array()
	var courses: = 5
	var rows: = 2
	var closed: = false
	var seed: = 0



	var job: = ""

	var cover: = true


	func legs() -> Array:
		var out: Array = []
		var n: = line.size()
		for i in (n if closed else n - 1):
			out.append([line[i], line[(i + 1) % n]])
		return out


var big: = false
var half: = HALF_SMALL

var line: = HALF_SMALL - FOOT * 0.5
var per_side: = 10
var mirror: = false
var spots: Array[Spot] = []
var bags: Array[Bags] = []

var nets: Array = []

var pallets: Array = []

var store: = Rect2()
var antenna: = Vector3.ZERO
var antenna_k: = 1.0
var mast: = Vector3.ZERO

var wire_lines: Array = []



var pits: Array = []
var pit_crates: Array = []
var drums: Array = []
var boards: Array = []
var coils: Array = []
var small_nets: Array = []
var gates: Array[Vector3] = []

var ways: Array = []
var dropoff: = Vector3.ZERO



var paths: Array = []

const CRATES_A_PALLET: = 6


const PALLET_X: = 1.24
const PALLET_Z: = 1.16
const STORE_GAP: = 0.05
const STORE_COLS: = 2
const STORE_COLS_MAIN: = 4
const BAY_WALK: = 0.8


const NET_POLE: = Vector2(1.764, 1.759)
const NET_CANOPY: = Vector2(2.09, 1.972)
const NET_POLE_CLEAR: = 0.3


static func make(big_: bool, centre: Vector3) -> HescoPlan:
	var p: = HescoPlan.new()
	p.big = big_
	p.half = HALF_MAIN if big_ else HALF_SMALL
	p.line = p.half - FOOT * 0.5
	p.per_side = int(round(2.0 * p.line / FOOT))
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(roundi(centre.x * 10.0), roundi(centre.z * 10.0))) ^ (7 if big_ else 3)
	p.mirror = rng.randf() < 0.5
	p._ring(rng)
	p._chicanes(rng)
	p._inside(rng)
	p._wire()
	p._paths()
	return p



func side_frame(k: int) -> Array:
	var c: = line
	match k:
		0:
			return [Vector3( - c, 0.0, c), Vector3(1.0, 0.0, 0.0)]
		1:
			return [Vector3(c, 0.0, c), Vector3(0.0, 0.0, -1.0)]
		2:
			return [Vector3(c, 0.0, - c), Vector3(-1.0, 0.0, 0.0)]
		_:
			return [Vector3( - c, 0.0, - c), Vector3(0.0, 0.0, 1.0)]



static func side_out(k: int) -> Vector3:
	return [Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(-1, 0, 0)][k]



func gate_slots() -> Array[int]:
	var m: = per_side / 2
	var out: Array[int] = []
	for i in GATE_BLOCKS:
		out.append(m - 1 + i)
	return out


func _ring(rng: RandomNumberGenerator) -> void :
	var gate: = gate_slots()
	for k in 4:
		var fr: = side_frame(k)
		var start: Vector3 = fr[0]
		var along: Vector3 = fr[1]
		var has_gate: = k == 0 or k == 2
		var kinds: Array = []
		var wired: Array = []
		kinds.resize(per_side)
		wired.resize(per_side)

		var fixed: = {0: true, 1: true, per_side - 1: true}
		if has_gate:
			fixed[gate[0] - 1] = true
			fixed[gate[gate.size() - 1] + 1] = true
		for i in per_side:
			kinds[i] = Kind.TALL if fixed.has(i) else -1
			wired[i] = fixed.has(i)
		if has_gate:
			for g in gate:
				kinds[g] = -2

		var i: = 0
		var want_tall: = rng.randf() < 0.35
		while i < per_side:
			if kinds[i] != -1:
				i += 1
				continue
			var run: = 0
			while i + run < per_side and kinds[i + run] == -1:
				run += 1
			var left: = run
			var j: = i
			while left > 0:
				var n: = mini(left, rng.randi_range(2, 3) if want_tall else rng.randi_range(2, 4))

				if left - n == 1:
					n += 1
				var wire_it: = want_tall and rng.randf() < 0.4
				for q in n:
					kinds[j + q] = Kind.TALL if want_tall else Kind.MED
					wired[j + q] = wire_it
				j += n
				left -= n
				want_tall = not want_tall
			i += run
		for s in per_side:
			if kinds[s] == -2:
				continue
			var sp: = Spot.new()
			sp.at = start + along * (float(s) * FOOT)
			sp.yaw = atan2(along.x, along.z)
			sp.kind = kinds[s]
			sp.wire = wired[s]
			sp.wall = k
			sp.slot = s
			_look(sp, rng)
			spots.append(sp)
		if has_gate:
			var mid: Vector3 = start + along * (float(gate[0]) + float(GATE_BLOCKS - 1) * 0.5) * FOOT
			gates.append(mid)


	var south: Vector3 = gates[0]
	dropoff = Vector3(south.x, 0.0, door_z(big))


func _look(sp: Spot, rng: RandomNumberGenerator) -> void :

	sp.tex = 1 if rng.randf() < 0.3 else 0
	sp.lean = Vector2(rng.randf_range(-0.02, 0.02), rng.randf_range(-0.02, 0.02))
	sp.nudge = Vector2(rng.randf_range(-0.015, 0.015), rng.randf_range(-0.05, 0.05))
	sp.turn = rng.randf_range(-0.035, 0.035)
	sp.rise = rng.randf_range(0.975, 1.03)
	sp.seed = rng.randf()


func _chicanes(rng: RandomNumberGenerator) -> void :
	for gi in gates.size():
		var g: Vector3 = gates[gi]
		var k: = 0 if gi == 0 else 2
		var out: = side_out(k)
		var along: = Vector3(1.0, 0.0, 0.0)

		var sgn: = 1.0 if (gi == 0) != mirror else -1.0
		var gate_lo: = g.x - FOOT * float(GATE_BLOCKS) * 0.5
		var gate_hi: = g.x + FOOT * float(GATE_BLOCKS) * 0.5
		var z: = g.z - out.z * (CHICANE_IN if big else CHICANE_IN_SMALL)
		var open_x: float
		if big:
			var n: = CHICANE_BLOCKS_MAIN
			var mid: = g - out * CHICANE_IN + along * sgn * FOOT * 0.75
			for i in n:
				var sp: = Spot.new()
				sp.at = mid + along * ((float(i) - float(n - 1) * 0.5) * FOOT)
				sp.yaw = PI * 0.5
				sp.kind = Kind.MED
				sp.wall = 4 + gi
				sp.slot = i
				_look(sp, rng)
				spots.append(sp)
			open_x = mid.x - sgn * float(n) * FOOT * 0.5
		else:



			open_x = (gate_lo - 0.15) if sgn > 0.0 else (gate_hi + 0.15)
			var shut_x: = (gate_hi + 0.6) if sgn > 0.0 else (gate_lo - 0.6)
			_wall([Vector3(open_x, 0.0, z), Vector3(shut_x, 0.0, z)], 7, 2, "baffle", rng)

		ways.append(Vector3(open_x - sgn * (0.9 if big else 0.75), 0.0, z))



func _wall(pts: Array, courses: int, rows: int, job: String, rng: RandomNumberGenerator, cover: = true, 
		closed: = false) -> Bags:
	var bg: = Bags.new()
	for q: Vector3 in pts:
		bg.line.append(q)
	bg.courses = courses
	bg.rows = rows
	bg.job = job
	bg.cover = cover
	bg.closed = closed
	bg.seed = rng.randi()
	bags.append(bg)
	return bg









func _inside(rng: RandomNumberGenerator) -> void :
	var sx: = -1.0 if mirror else 1.0
	var inner: = line - FOOT * 0.5
	var half_t: = BagWall.thick(2) * 0.5





	var cols: = STORE_COLS_MAIN if big else STORE_COLS
	var net_z: = -0.6 if big else -0.5
	var store_hx: = (float(cols) * PALLET_X + float(cols - 1) * STORE_GAP) * 0.5
	var store_hz: = (3.0 * PALLET_Z + 2.0 * STORE_GAP) * 0.5
	for r in 3:
		var z: = net_z + (float(r) - 1.0) * (PALLET_Z + STORE_GAP)
		for c in cols:
			var x: = (float(c) - float(cols - 1) * 0.5) * (PALLET_X + STORE_GAP)
			pallets.append([Vector3(x + rng.randf_range(-0.015, 0.015), 0.0, z + rng.randf_range(-0.015, 0.015)), 
				rng.randf_range(-0.012, 0.012), r == 2])
	store = Rect2( - store_hx, net_z - store_hz, 2.0 * store_hx, 2.0 * store_hz)


	var k_x: = (store_hx + NET_POLE_CLEAR) / NET_POLE.x
	var k_z: = (store_hz + NET_POLE_CLEAR) / NET_POLE.y
	nets.append([Vector3(0.0, 0.0, net_z), Vector2(NET_CANOPY.x * k_x, NET_CANOPY.y * k_z)])
	var span_x: = NET_CANOPY.x * k_x





	var bay_x: = store_hx + BAY_WALK + half_t
	var bay_z: = store_hz + BAY_WALK + half_t
	if big:
		for zs in [-1.0, 1.0]:
			_wall([Vector3( - bay_x, 0.0, net_z + zs * 0.95), Vector3( - bay_x, 0.0, net_z + zs * bay_z), 
				Vector3(bay_x, 0.0, net_z + zs * bay_z), Vector3(bay_x, 0.0, net_z + zs * 0.95)], 4, 2, "bay", rng)

	var east: = (bay_x + half_t) if big else maxf(span_x, store_hx + 0.9)
	var walk_x: = east + (0.75 if big else 0.55)






	var lane_x: = inner - 0.75 - 0.35
	var works_x: = (walk_x + 0.5 + lane_x) * 0.5
	antenna = Vector3(sx * works_x, 0.0, net_z - (0.9 if big else 1.6))
	antenna_k = 1.0 if big else 0.78

	mast = Vector3(sx * (inner - 0.95), 0.0, - (inner - 0.95))

	for e: Array in [[mast, 0.55], [antenna, 0.75 * antenna_k + 0.1]]:
		var c: Vector3 = e[0]
		var h: float = e[1]
		_wall([c + Vector3( - h, 0.0, - h), c + Vector3(h, 0.0, - h), c + Vector3(h, 0.0, h), c + Vector3( - h, 0.0, h)], 2, 1, 
			"ballast", rng, false, true)
	var gen: = Vector3(sx * works_x, 0.0, antenna.z - 2.6) if big else Vector3(sx * works_x, 0.0, antenna.z + 2.35)
	drums.append([gen, PI * 0.5 + rng.randf_range(-0.03, 0.03), 3])
	var gx0: = sx * (works_x - 0.85)
	var gx1: = sx * (works_x + 0.85)
	_wall([Vector3(gx0, 0.0, gen.z - 1.15), Vector3(gx1, 0.0, gen.z - 1.15), Vector3(gx1, 0.0, gen.z + 1.15), 
		Vector3(gx0, 0.0, gen.z + 1.15)], 5 if big else 4, 1, "gen", rng)
	var fuel: = Vector3(sx * works_x, 0.0, (antenna.z + 2.45) if big else (gen.z + 2.1))
	var n_fuel: = 4 if big else 2
	var bz: = 0.72 if big else 0.42
	for i in n_fuel:
		var o: = Vector3(sx * (float(i % 2) * 0.64 - 0.32), 0.0, (float(i / 2) * 0.64 - 0.32) if big else 0.0)
		drums.append([fuel + o + Vector3(rng.randf_range(-0.02, 0.02), 0.0, rng.randf_range(-0.02, 0.02)), 
			rng.randf() * TAU, 0])
	_wall([Vector3(fuel.x - 0.72, 0.0, fuel.z - bz), Vector3(fuel.x + 0.72, 0.0, fuel.z - bz), 
		Vector3(fuel.x + 0.72, 0.0, fuel.z + bz), Vector3(fuel.x - 0.72, 0.0, fuel.z + bz)], 2, 1, "bund", rng, 
		false, true)
	for i in (3 if big else 2):
		drums.append([fuel + Vector3(sx * (-0.3 + float(i) * 0.3), 0.0, bz + 0.48), rng.randf_range(-0.05, 0.05), 1])



	var corners: Array = [[sx, 1.0], [ - sx, 1.0], [ - sx, -1.0]] if big else [[sx, 1.0], [ - sx, -1.0]]
	var room: = 2.6 if big else 2.35
	for c in corners:
		var cx: float = c[0]
		var cz: float = c[1]
		var v: = Vector3(cx * (inner - room), 0.0, cz * (inner - room))
		_wall([Vector3(v.x, 0.0, cz * (inner - 0.95)), v, Vector3(cx * (inner - 0.02), 0.0, v.z)], 5, 2, "pit", rng)
		var mid: = Vector3(cx * (inner - room * 0.5 + 0.15), 0.0, cz * (inner - room * 0.5 + 0.15))
		pit_crates.append([Vector3(cx * (inner - 0.32), 0.0, cz * (inner - room * 0.5)), PI * 0.5 + rng.randf_range(-0.04, 0.04)])

		pit_crates.append([Vector3(cx * (inner - room * 0.5 + 0.18), 0.0, cz * (inner - room + half_t + 0.3)), 
			rng.randf_range(-0.03, 0.03)])
		drums.append([Vector3(cx * (inner - 0.25), 0.0, cz * (inner - 0.25)), rng.randf() * TAU, 1])
		pits.append(mid)




	if big:
		var c0: Array = corners[0]
		var k: = 0.72
		var pole: = 1.764 * k
		var at: = Vector3(float(c0[0]) * (inner - pole), 0.0, float(c0[1]) * (inner - pole))
		small_nets.append([at, 0.0, Vector3(k, 1.6, k)])


	var west: = - sx * works_x
	var cart_at: = Vector3(west, 0.0, net_z - (2.2 if big else 2.4))

	for i in (9 if big else 6):
		var o2: = Vector3(sx * (float(i % 3) * 0.49 - 0.49), 0.0, float(i / 3) * 0.36 - 0.36)
		drums.append([cart_at + o2 + Vector3(rng.randf_range(-0.012, 0.012), 0.0, rng.randf_range(-0.012, 0.012)), 
			rng.randf_range(-0.03, 0.03), 4])
		if i % 3 != 1:
			drums.append([cart_at + o2 + Vector3(rng.randf_range(-0.012, 0.012), 0.3, rng.randf_range(-0.012, 0.012)), 
				rng.randf_range(-0.04, 0.04), 4])
	if big:
		for i in 4:
			drums.append([cart_at + Vector3( - sx * (0.95 + float(i % 2) * 0.22), 0.0, -0.3 + float(i / 2) * 0.4), 
				rng.randf_range(-0.06, 0.06), 1])
		for i in 2:
			drums.append([cart_at + Vector3(sx * (-0.3 + float(i) * 0.64), 0.0, 1.05), rng.randf() * TAU, 0])


	if big:
		for i in 3:
			coils.append([Vector3(west - sx * 0.05, 0.0, net_z + 2.4 + float(i) * 0.75), rng.randf_range(-0.04, 0.04)])
	else:
		for i in 2:
			coils.append([Vector3(west + sx * 0.38 - sx * float(i) * 0.7, 0.0, net_z + 2.8), PI * 0.5 + rng.randf_range(-0.04, 0.04)])
	if big:
		var stock: = Vector3(west, 0.0, net_z - 4.3)
		_wall([stock - Vector3(0.53, 0.0, 0.0), stock + Vector3(0.53, 0.0, 0.0)], 3, 2, "stock", rng, false)

	for gi in gates.size():
		var w: Vector3 = ways[gi]
		var end_x: = signf(w.x) if absf(w.x) > 0.01 else (1.0 if gi == 1 else -1.0)
		var wx: = end_x * walk_x
		boards.append([w, Vector3(wx, 0.0, w.z)])


		var down: = signf(net_z - w.z)
		boards.append([Vector3(wx, 0.0, w.z + down * 0.52), Vector3(wx, 0.0, net_z)])


func _wire() -> void :
	var r: = half + WIRE_OUT
	var lane: = WIRE_LANE * 0.5


	var cut: = -0.5
	var sides: Array = [
		[Vector3( - r + cut, 0, r), Vector3(r - cut, 0, r)], 
		[Vector3(r, 0, r - cut), Vector3(r, 0, - r + cut)], 
		[Vector3(r - cut, 0, - r), Vector3( - r + cut, 0, - r)], 
		[Vector3( - r, 0, - r + cut), Vector3( - r, 0, r - cut)], 
	]
	for k in 4:
		var a: Vector3 = sides[k][0]
		var b: Vector3 = sides[k][1]
		if k == 0 or k == 2:
			var g: Vector3 = gates[0 if k == 0 else 1]
			var lo: = minf(a.x, b.x)
			var hi: = maxf(a.x, b.x)
			var z: = a.z
			wire_lines.append([Vector3(lo, 0, z), Vector3(g.x - lane, 0, z)])
			wire_lines.append([Vector3(g.x + lane, 0, z), Vector3(hi, 0, z)])
		else:
			wire_lines.append([a, b])






func _paths() -> void :
	var inner: = line - FOOT * 0.5
	var lane: = inner - 0.75
	var net_z: = store.get_center().y


	for gi in gates.size():
		var g: Vector3 = gates[gi]
		var zs: = 1.0 if gi == 0 else -1.0
		var outside: = Vector3(g.x, 0.0, zs * (half + WIRE_OUT + 2.6))
		var mouth: = Vector3(g.x, 0.0, zs * (inner - 0.4))
		paths.append([outside, mouth])
		if gi < ways.size():
			var w: Vector3 = ways[gi]
			paths.append([mouth, Vector3(w.x, 0.0, mouth.z)])
			paths.append([Vector3(w.x, 0.0, mouth.z), w])
	for bd: Array in boards:
		paths.append([bd[0], bd[1]])

	if not gates.is_empty():
		paths.append([Vector3(gates[0].x, 0.0, half + WIRE_OUT + 2.6), dropoff])


	paths.append([Vector3( - lane, 0.0, lane), Vector3(lane, 0.0, lane)])
	paths.append([Vector3( - lane, 0.0, - lane), Vector3(lane, 0.0, - lane)])
	var stop: = inner - 3.3
	paths.append([Vector3(lane, 0.0, - stop), Vector3(lane, 0.0, stop)])
	paths.append([Vector3( - lane, 0.0, - stop), Vector3( - lane, 0.0, stop)])


	var r: = store.grow(0.42)
	var c0: = Vector3(r.position.x, 0.0, r.position.y)
	var c1: = Vector3(r.end.x, 0.0, r.position.y)
	var c2: = Vector3(r.end.x, 0.0, r.end.y)
	var c3: = Vector3(r.position.x, 0.0, r.end.y)
	paths.append([c0, c1])
	paths.append([c1, c2])
	paths.append([c2, c3])
	paths.append([c3, c0])
	var end: = Vector3(signf(antenna.x) * (r.end.x + 0.3), 0.0, net_z)
	paths.append([end, antenna])
	for e: Array in drums:
		if int(e[2]) == 3:
			paths.append([antenna, e[0]])



func wall_spots(k: int) -> Array[Spot]:
	var out: Array[Spot] = []
	for sp in spots:
		if sp.wall == k:
			out.append(sp)
	return out



static func door_z(main: bool) -> float:
	return (HALF_MAIN if main else HALF_SMALL) + WIRE_OUT + 0.6 + SupplyNet.GRADE_W * 0.5 + 1.0



static func gate_x(main: bool) -> float:
	var ln: = (HALF_MAIN if main else HALF_SMALL) - FOOT * 0.5
	var n: = int(round(2.0 * ln / FOOT))
	var m: = n / 2
	return - ln + (float(m - 1) + float(GATE_BLOCKS - 1) * 0.5) * FOOT



static func height_of(kind: int) -> float:
	return TALL_H if kind == Kind.TALL else MED_H



func reach() -> float:
	return half + WIRE_OUT + 0.6
