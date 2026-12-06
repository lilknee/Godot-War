class_name TerraceSet
extends RefCounted


































const DICE: = 791039

const STEP: = 5.6


const RAMP_RUN: = 10.5



const SLOPE_DEG: = Vector2(9.0, 14.0)
const SUMMIT_SLOPE_DEG: = Vector2(16.0, 24.0)
const RAMP_WIDTHS: = [[0.2, 8.0, 10.0], [0.5, 14.0, 20.0], [0.3, 22.0, 30.0]]
const RAMP_FAN: = Vector2(1.15, 1.45)

const ROAD_SHARE: = 0.3



const RAMP_W: = 6.0
const NOTCH_OUT: = 1.2
const LANDING: = 1.6

const FOOT_OUT: = 2.6


const CELL: = 2.0

const EDGE_R: = 8.5
const B_LEVEL: = 3
const B_EDGE: = 4
const B_RAMP: = 8



const B_LIP: = 16
const B_FLANK: = 32

const LIP_R: = 3.0

enum Kind{RIDGE, MESA, SUMMIT}




const RIDGE_AT: = Vector2(0.3, 0.36)
const RIDGE_HALF: = Vector2(860.0, 1080.0)
const RIDGE_W: = Vector2(22.0, 52.0)
const SAMPLE: = 6.0
const PASS_MIN: = 56.0
const PASS_MAX: = 120.0


const ROAD_PAD: = 14.0

const SEG_MIN: = 36.0

const NARROW: = 9.0

const SUMMIT_INSET: = 16.0
const SUMMIT_MIN_W: = 13.0





const RING: = Vector2i(6, 9)
const RING_R: = Vector2(80.0, 135.0)
const RING_OUT: = Vector2(10.0, 120.0)
const RING_GAP: = 40.0

const RING_CITY_PAD: = 60.0
const RING_SUMMIT: = 0.65
const RING_SUMMIT_R: = 90.0

const MESAS: = Vector2i(2, 3)
const MESA_R: = Vector2(46.0, 92.0)
const MESA_RING: = Vector2(470.0, 930.0)

const RIM: = 150.0
const CITY_PAD: = 110.0
const TOWN_PAD: = 120.0
const BASE_KEEP: = 260.0
const APART: = 70.0
const RAMP_APART: = 26.0


const WATER_KEEP: = 26.0


class Terrace:
	var id: = 0
	var kind: = 0
	var level: = 1

	var parent: = -1

	var outline: = PackedVector2Array()

	var open: = PackedByteArray()
	var ramps: Array[int] = []
	var bounds: = Rect2()
	var name: = ""

	func base_y() -> float:
		return float(level - 1) * STEP

	func top_y() -> float:
		return float(level) * STEP


class Ramp:
	var id: = 0
	var terrace: = 0





	var mouth: = Vector2.ZERO
	var head: = Vector2.ZERO
	var axis: = Vector2.ZERO
	var run: = 28.0
	var t_ch: = Vector2.RIGHT
	var n_out: = Vector2.DOWN
	var shear: = 0.0
	var run_perp: = 28.0

	var hw: = 8.0
	var hw_foot: = 10.0
	var lo: = 0.0
	var hi: = STEP


	var i0: = 0
	var i1: = 0
	var lip: = PackedVector2Array()



	var lip_uv: = PackedVector2Array()
	var lip_v_min: = 0.0

	func frame_lip() -> void :
		lip_uv = PackedVector2Array()
		lip_v_min = 0.0
		for q in lip:
			var uv: = Vector2(u_of(q), v_of(q))
			lip_uv.append(uv)
			lip_v_min = minf(lip_v_min, uv.y)
		var arr: = Array(lip_uv)
		arr.sort_custom( func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
		lip_uv = PackedVector2Array(arr)


	func lip_v_at(u: float) -> float:
		var n: = lip_uv.size()
		if n == 0:
			return 0.0
		if u <= lip_uv[0].x:
			return lip_uv[0].y
		for i in range(1, n):
			if u <= lip_uv[i].x:
				var a: = lip_uv[i - 1]
				var b: = lip_uv[i]
				return lerpf(a.y, b.y, (u - a.x) / maxf(b.x - a.x, 0.001))
		return lip_uv[n - 1].y




	func fw(p: Vector2) -> Vector2:
		var u: = u_of(p)
		var v: = v_of(p)
		var w: = clampf(v / maxf(run_perp, 0.01), 0.0, 1.0)
		var f: = 0.5
		for _i in 3:
			f = clampf((u / maxf(lerpf(hw, hw_foot, w), 0.01) + 1.0) * 0.5, 0.0, 1.0)
			var d: = lip_v_at(lerpf( - hw, hw, f))
			w = clampf((v - d) / maxf(run_perp - d, 0.01), 0.0, 1.0)
		return Vector2(f, w)



	func v_of(p: Vector2) -> float:
		return (p - head).dot(n_out)

	func u_of(p: Vector2) -> float:
		return (p - head).dot(t_ch) - v_of(p) * shear


	func along(p: Vector2) -> float:
		return (1.0 - v_of(p) / maxf(run_perp, 0.01)) * run

	func across(p: Vector2) -> float:
		return absf(u_of(p))


	func half_at(a: float) -> float:
		return lerpf(hw_foot, hw, clampf(a / run, 0.0, 1.0))


	func at(a: float, u: float) -> Vector2:
		var v: = (1.0 - a / run) * run_perp
		return head + n_out * v + t_ch * (u + v * shear)


	func contains(p: Vector2, pad: = 0.0) -> bool:
		var v: = v_of(p)
		if v < lip_v_min - pad or v > run_perp + pad:
			return false
		return absf(u_of(p)) <= half_at(along(p)) + pad





	func rise(a: float) -> float:
		return (hi - lo) * smoothstep(0.0, 1.0, clampf(a / maxf(run, 0.01), 0.0, 1.0))


	func a_at_rise(h: float) -> float:
		var a0: = 0.0
		var a1: = run
		for _i in 12:
			var mid: = (a0 + a1) * 0.5
			if rise(mid) < h:
				a0 = mid
			else:
				a1 = mid
		return (a0 + a1) * 0.5





	func y_at(p: Vector2) -> float:
		return lo + rise((1.0 - fw(p).y) * run) + relief(p)






	const CROWN: = 0.07
	const CROWN_M: = Vector2(0.4, 1.3)
	const LUMP: = 0.3

	func relief(p: Vector2) -> float:
		var a: = clampf(along(p), 0.0, run)
		var hwa: = maxf(half_at(a), 0.01)
		var f: = clampf((u_of(p) + hwa) / (2.0 * hwa), 0.0, 1.0)
		var inner: = sin(PI * a / maxf(run, 0.01)) * sin(PI * f)
		var crown: = clampf(CROWN * hwa, CROWN_M.x, CROWN_M.y) * lerpf(1.0, 0.45, clampf(absf(shear), 0.0, 1.0))
		var lump: = (_vn(p.x / 9.0, p.y / 9.0) - 0.5) * 2.0 * LUMP + (_vn(p.x / 3.0 + 7.0, p.y / 3.0) - 0.5) * 0.12
		return (crown + lump) * inner


	static func _vn(x: float, y: float) -> float:
		var ix: = floorf(x)
		var iy: = floorf(y)
		var fx: = x - ix
		var fy: = y - iy
		fx = fx * fx * (3.0 - 2.0 * fx)
		fy = fy * fy * (3.0 - 2.0 * fy)
		return lerpf(lerpf(_h(ix, iy), _h(ix + 1.0, iy), fx), lerpf(_h(ix, iy + 1.0), _h(ix + 1.0, iy + 1.0), fx), fy)

	static func _h(x: float, y: float) -> float:
		return float(absi(hash(Vector2i(int(x), int(y)))) % 10007) / 10007.0


	func foot() -> Vector2:
		return mouth - axis * FOOT_OUT


	func top() -> Vector2:
		return head - n_out * (LANDING + 3.0)


	func slot(_out: = 0.0) -> PackedVector2Array:
		return PackedVector2Array([at(0.0, - hw_foot), at(run, - hw), at(run, hw), at(0.0, hw_foot)])


var terraces: Array[Terrace] = []
var ramps: Array[Ramp] = []

var passes: Array = []


var ridges: Array = []

var origin: = Vector2.ZERO


var sites: Array = []
var tracks: Array = []

var hamlets: Array = []




var shut: Array[PackedVector2Array] = []
const B_SHUT: = 64

var _px: = 0
var _lo: = Vector2.ZERO
var _r: = PackedByteArray()


const CCELL: = 16.0
var _cpx: = 0
var _c: = PackedByteArray()







var water: DesertRiver.Waters = null



static var old_gen_rock_keep: bool = UserArgs.args.has("--oldgenrockkeep")


class _Keep:
	var e: = Vector2.ZERO


	var lo: = Vector2.ZERO
	var hi: = Vector2.ZERO
	var city: = Vector2.ZERO
	var city_r: = 0.0
	var towns: Array = []
	var depots: Array = []
	var roads: Array = []
	var road_rects: Array[Rect2] = []


	var water: DesertRiver.Waters = null




	var s: = 1.0

	func clear_of(p: Vector2, pad: float) -> bool:
		var rim: = RIM * s
		if p.x < lo.x + rim + pad or p.y < lo.y + rim + pad or p.x > hi.x - rim - pad or p.y > hi.y - rim - pad:
			return false
		if water != null and not water.clear(p, pad + WATER_KEEP):
			return false
		if p.distance_to(city) < city_r + pad:
			return false
		for t: Array in towns:
			if p.distance_to(t[0]) < float(t[1]) + pad:
				return false
		for d: Vector2 in depots:
			if p.distance_to(d) < BASE_KEEP * s + pad:
				return false
		return true

	func road_d(p: Vector2, reach: float) -> float:
		var best: = INF
		for k in roads.size():
			if not road_rects[k].grow(reach).has_point(p):
				continue
			var line: PackedVector2Array = roads[k]
			for i in range(1, line.size()):
				best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, line[i - 1], line[i])))
		return best





static func lay_front(front, nat) -> TerraceSet:
	var ts: = TerraceSet.new()
	var rng: = RandomNumberGenerator.new()
	rng.seed = int(front.seed) ^ DICE
	var k: = _Keep.new()
	k.e = front.extent()
	var mr: Rect2 = OneMapFront.map_rect(front)
	k.lo = mr.position
	k.hi = mr.end
	k.s = OneMapFront.SKIRMISH_CROP if OneMapFront.small() else 1.0
	var ci: int = OneMapFront.centre_sector(front)
	k.city = front.centre_of(ci)
	k.city_r = CityPlan.radius_for(CampaignFront.SECTOR * 0.5 + OneMapFront.band()) + CITY_PAD * k.s
	for i: int in front.towns():
		if front.is_city(i):







			if i != ci and (front.sectors[i].industrial or not old_gen_rock_keep):
				k.towns.append([front.centre_of(i), k.city_r])
			continue
		var r: = 64.0
		if nat != null:
			r = float(nat.town_of(i).get("radius", 64.0))


		var rk: float = float(preload("res://scripts/world/map_gen_look.gd").REACH_K) if bool(preload("res://scripts/world/map_gen_look.gd").linear()) else 1.0
		k.towns.append([front.centre_of(i), r * rk + TOWN_PAD * k.s])
	for d: Vector2 in front.depots:
		k.depots.append(d)
	k.water = front.river_net
	ts.water = front.river_net
	var lines: Array = nat.roads if nat != null else front.roads
	for line: PackedVector2Array in lines:
		if line.size() < 2:
			continue
		var rr: = Rect2(line[0], Vector2.ZERO)
		for q in line:
			rr = rr.expand(q)
		k.roads.append(line)
		k.road_rects.append(rr)
	for side in 2:
		ts._lay_ridge(k, side, rng)

	if MapGen.active == null or (MapGen.active.high >= 2 and MapGen.active.cities > 0):
		ts._lay_city_ring(k, rng)
	ts._lay_mesas(k, rng)
	ts._finish()

	ts.build_raster_over(Vector2.ZERO, maxf(k.e.x, k.e.y))

	HillSites.lay(ts, k.roads, int(front.seed))


	ts.hamlets = DesertHamlets.sites_for(ts, k, int(front.seed)) if DesertMap.on else []
	return ts



func _lay_ridge(k: _Keep, side: int, rng: RandomNumberGenerator) -> void :
	var home: Vector2 = k.depots[side]
	var to_city: = k.city - home
	var axis: = to_city.normalized()
	var at: = home + to_city * rng.randf_range(RIDGE_AT.x, RIDGE_AT.y)
	var dir: = Vector2( - axis.y, axis.x).rotated(rng.randf_range(-0.2, 0.2))
	var nrm: = Vector2( - dir.y, dir.x)
	var half_len: = rng.randf_range(RIDGE_HALF.x, RIDGE_HALF.y) * k.s
	var ph: = PackedFloat32Array()
	for _i in 6:
		ph.append(rng.randf() * TAU)
	var a1: = rng.randf_range(40.0, 85.0)
	var l1: = rng.randf_range(480.0, 760.0)
	var a2: = rng.randf_range(10.0, 26.0)
	var l2: = rng.randf_range(150.0, 250.0)
	var pts: = PackedVector2Array()
	var tng: = PackedVector2Array()
	var ws: = PackedFloat32Array()
	var ok: = PackedByteArray()
	var t: = - half_len
	while t <= half_len + 0.01:
		var off: = a1 * sin(t / l1 + ph[0]) + a2 * sin(t / l2 + ph[1])
		var slope: = a1 / l1 * cos(t / l1 + ph[0]) + a2 / l2 * cos(t / l2 + ph[1])
		var p: = at + dir * t + nrm * off
		var w: = lerpf(RIDGE_W.x, RIDGE_W.y, clampf(0.5 + 0.5 * sin(t / 230.0 + ph[2]) * cos(t / 97.0 + ph[3])
			+ 0.18 * sin(t / 61.0 + ph[4]), 0.0, 1.0))
		w *= lerpf(0.42, 1.0, clampf((half_len - absf(t)) / 140.0, 0.0, 1.0))
		pts.append(p)
		tng.append((dir + nrm * slope).normalized())



		var clear: = k.clear_of(p, w + 10.0)
		if clear:
			var room: = k.road_d(p, w + ROAD_PAD + 4.0) - ROAD_PAD
			if room < w:
				w = maxf(room, 0.0)
			clear = w >= NARROW
		ws.append(w)
		ok.append(1 if clear else 0)
		t += SAMPLE
	var n: = pts.size()

	var cap: = ws.duplicate()
	for i in range(1, n - 1):
		ws[i] = minf(cap[i], (cap[i - 1] + cap[i] * 2.0 + cap[i + 1]) * 0.25)
	if n < 20:
		return

	_widen_gaps(ok)

	for _try in 3:
		if _gap_count(ok) >= 2:
			break
		var best: = -1
		var best_run: = 0
		var run: = 0
		var start: = 0
		for i in n:
			if ok[i] == 1:
				if run == 0:
					start = i
				run += 1
				if run > best_run:
					best_run = run
					best = start + run / 2
			else:
				run = 0
		if best < 0 or best_run * SAMPLE < SEG_MIN * 2.0 + PASS_MIN:
			break
		var hw: = int(ceil(rng.randf_range(PASS_MIN, PASS_MIN * 1.3) * 0.5 / SAMPLE))
		for i in range(maxi(0, best - hw), mini(n, best + hw + 1)):
			ok[i] = 0
	var ridge: = {"line": pts, "side": side, "climbs": [], "tng": tng}
	var ri: = ridges.size()
	ridges.append(ridge)

	var segs: Array = []
	var i0: = -1
	for i in n + 1:
		var on: = i < n and ok[i] == 1
		if on and i0 < 0:
			i0 = i
		elif not on and i0 >= 0:
			if float(i - 1 - i0) * SAMPLE >= SEG_MIN:
				segs.append(Vector2i(i0, i - 1))
			i0 = -1

	for s in range(1, segs.size()):
		var g0: int = (segs[s - 1] as Vector2i).y + 1
		var g1: int = (segs[s] as Vector2i).x - 1
		var mid: = (g0 + g1) / 2
		passes.append({"at": pts[mid], "hw": float(g1 - g0 + 2) * SAMPLE * 0.5, "along": tng[mid], "ridge": ri})
	var widest: = -1
	var widest_w: = 0.0
	var seg_tid: Array[int] = []
	for s in segs.size():
		var sg: Vector2i = segs[s]
		var tid: = _ridge_plateau(pts, tng, ws, sg, rng)
		seg_tid.append(tid)
		if tid < 0:
			continue
		var mean: = 0.0
		for i in range(sg.x, sg.y + 1):
			mean += ws[i]
		mean /= float(sg.y - sg.x + 1)
		var len: = float(sg.y - sg.x) * SAMPLE

		var ends: Array[int] = []
		if s > 0:
			ends.append(sg.x + mini(9, (sg.y - sg.x) / 4))
		if s < segs.size() - 1:
			ends.append(sg.y - mini(9, (sg.y - sg.x) / 4))
		if len > 420.0 or ends.is_empty():
			ends.append((sg.x + sg.y) / 2)



		var face: = 1.0 if rng.randf() < 0.5 else -1.0
		var laid: = 0
		var most: = 1 if len < 90.0 else 99
		var max_w: = maxf(8.0, len * 0.25)
		var mouths: Array = []
		for e_i: int in ends:
			if laid >= most:
				break
			var want: Vector2 = pts[e_i] + Vector2( - tng[e_i].y, tng[e_i].x) * face * ws[e_i]
			var r: = _lay_slope(tid, want, rng, k, max_w)
			if r < 0:
				r = _lay_slope(tid, pts[e_i] - Vector2( - tng[e_i].y, tng[e_i].x) * face * ws[e_i], rng, k, max_w)
			if r >= 0:
				laid += 1
				mouths.append(ramps[r].mouth)
			face = - face
		if mouths.size() >= 2:
			(ridge.climbs as Array).append([mouths[0], mouths[1]])
		if not _way_or_none(tid, rng, k):
			seg_tid[s] = -1
			continue
		if mean > widest_w and len >= 250.0:
			widest_w = mean
			widest = s

	if widest >= 0 and rng.randf() < 0.85:
		_summit(pts, tng, ws, segs[widest], seg_tid[widest], rng)



static func _widen_gaps(ok: PackedByteArray) -> void :
	var n: = ok.size()
	var i: = 0
	while i < n:
		if ok[i] == 1:
			i += 1
			continue
		var j: = i
		while j < n and ok[j] == 0:
			j += 1

		if i > 0 and j < n:
			var have: = float(j - i) * SAMPLE
			if have < PASS_MIN:
				var more: = int(ceil((PASS_MIN - have) * 0.5 / SAMPLE))
				for q in range(maxi(0, i - more), i):
					ok[q] = 0
				for q in range(j, mini(n, j + more)):
					ok[q] = 0
				j = mini(n, j + more)
		i = j + 1


static func _gap_count(ok: PackedByteArray) -> int:
	var n: = ok.size()
	var gaps: = 0
	var seen_on: = false
	var i: = 0
	while i < n:
		if ok[i] == 1:
			seen_on = true
			i += 1
			continue
		var j: = i
		while j < n and ok[j] == 0:
			j += 1
		if seen_on and j < n:
			gaps += 1
		i = j
	return gaps



func _ridge_plateau(pts: PackedVector2Array, tng: PackedVector2Array, ws: PackedFloat32Array, sg: Vector2i, 
		rng: RandomNumberGenerator) -> int:
	var left: = PackedVector2Array()
	var right: = PackedVector2Array()
	var ph: = PackedFloat32Array([rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU])
	var bites: = _bites(float(sg.y - sg.x) * SAMPLE, rng)
	var bites_r: = _bites(float(sg.y - sg.x) * SAMPLE, rng)
	for i in range(sg.x, sg.y + 1):
		var s: = float(i - sg.x) * SAMPLE
		var nr: = Vector2( - tng[i].y, tng[i].x)
		var w: = ws[i]
		var jl: = 1.0 + 0.11 * sin(s / 41.0 + ph[0]) + 0.05 * sin(s / 13.0 + ph[1])
		var jr: = 1.0 + 0.11 * sin(s / 37.0 + ph[2]) + 0.05 * sin(s / 11.0 + ph[3])
		left.append(pts[i] + nr * maxf(w * jl - _bite_at(bites, s), w * 0.45))
		right.append(pts[i] - nr * maxf(w * jr - _bite_at(bites_r, s), w * 0.45))
	var poly: = PackedVector2Array()
	poly.append_array(left)

	poly.append_array(_cap(pts[sg.y], tng[sg.y], ws[sg.y], true, rng))
	for i in range(right.size() - 1, -1, -1):
		poly.append(right[i])
	poly.append_array(_cap(pts[sg.x], tng[sg.x], ws[sg.x], false, rng))
	return _add(poly, Kind.RIDGE, 1, -1)



static func _bites(len: float, rng: RandomNumberGenerator) -> Array:
	var out: Array = []
	var s: = rng.randf_range(20.0, 60.0)
	while s < len - 20.0:
		out.append([s, rng.randf_range(6.0, 14.0), rng.randf_range(2.5, 8.0)])
		s += rng.randf_range(45.0, 120.0)
	return out


static func _bite_at(bites: Array, s: float) -> float:
	var d: = 0.0
	for b: Array in bites:
		var x: = absf(s - float(b[0])) / float(b[1])
		if x < 1.0:
			d = maxf(d, float(b[2]) * (0.5 + 0.5 * cos(x * PI)))
	return d




static func _cap(c: Vector2, tng: Vector2, w: float, far: bool, rng: RandomNumberGenerator) -> PackedVector2Array:
	var out: = PackedVector2Array()
	var nr: = Vector2( - tng.y, tng.x)
	var steps: = 7
	var sgn: = 1.0 if far else -1.0
	for k in range(1, steps):
		var a: = PI * float(k) / float(steps)
		out.append(c + (nr * cos(a) + tng * sin(a)) * sgn * w * rng.randf_range(0.82, 1.06))
	return out



func _summit(pts: PackedVector2Array, tng: PackedVector2Array, ws: PackedFloat32Array, sg: Vector2i, parent: int, 
		rng: RandomNumberGenerator) -> void :
	var n: = sg.y - sg.x
	var share: = rng.randf_range(0.34, 0.5)
	var mid: = sg.x + int(float(n) * rng.randf_range(0.38, 0.62))
	var h: = int(float(n) * share * 0.5)
	var a: = maxi(sg.x + 6, mid - h)
	var b: = mini(sg.y - 6, mid + h)
	if b - a < 10:
		return
	var left: = PackedVector2Array()
	var right: = PackedVector2Array()
	var ph: = rng.randf() * TAU
	for i in range(a, b + 1):
		var w: = ws[i] - SUMMIT_INSET
		if w < SUMMIT_MIN_W:
			return
		var s: = float(i - a) * SAMPLE
		var nr: = Vector2( - tng[i].y, tng[i].x)
		left.append(pts[i] + nr * w * (1.0 + 0.1 * sin(s / 29.0 + ph)))
		right.append(pts[i] - nr * w * (1.0 + 0.1 * sin(s / 23.0 + ph * 1.7)))
	var poly: = PackedVector2Array()
	poly.append_array(left)
	poly.append_array(_cap(pts[b], tng[b], ws[b] - SUMMIT_INSET, true, rng))
	for i in range(right.size() - 1, -1, -1):
		poly.append(right[i])
	poly.append_array(_cap(pts[a], tng[a], ws[a] - SUMMIT_INSET, false, rng))
	var tid: = _add(poly, Kind.SUMMIT, 2, parent)
	if tid < 0:
		return

	_lay_slope(tid, pts[a] - tng[a] * 4.0, rng)
	_lay_slope(tid, pts[b] + tng[b] * 4.0, rng)
	_way_or_none(tid, rng, null)



func _lay_mesas(k: _Keep, rng: RandomNumberGenerator) -> void :
	var want: = rng.randi_range(MESAS.x, MESAS.y)
	var placed: Array[Vector2] = []
	var summit_done: = false
	for _try in 260:
		if placed.size() >= want:
			break
		var a: = rng.randf() * TAU
		var c: = k.city + Vector2.from_angle(a) * rng.randf_range(MESA_RING.x, MESA_RING.y) * k.s
		var r: = rng.randf_range(MESA_R.x, MESA_R.y)
		if not k.clear_of(c, r + 30.0) or k.road_d(c, r + 60.0) < r + ROAD_PAD + 8.0:
			continue
		var near: = false
		for p: Vector2 in placed:
			if p.distance_to(c) < 420.0 * k.s:
				near = true
				break
		if near or _near_rock(c, r + APART):
			continue
		var poly: = _blob(c, r, rng)
		var tid: = _add(poly, Kind.MESA, 1, -1)
		if tid < 0:
			continue
		placed.append(c)

		var a0: = rng.randf() * TAU
		var nq: = 2 if r < 60.0 else 3
		for q in nq:
			var aq: = a0 + TAU * float(q) / float(nq) + rng.randf_range(-0.35, 0.35)
			_lay_slope(tid, c + Vector2.from_angle(aq) * r, rng, k, r * 0.45)
		if not _way_or_none(tid, rng, k):
			placed.pop_back()
			continue
		if not summit_done and r > 62.0 and rng.randf() < 0.8:
			var sp: = _blob(c + Vector2.from_angle(rng.randf() * TAU) * r * 0.12, r - SUMMIT_INSET - 12.0, rng)
			var sid: = _add(sp, Kind.SUMMIT, 2, tid)
			if sid >= 0:
				var b0: = rng.randf() * TAU
				for q in 2:
					_lay_slope(sid, c + Vector2.from_angle(b0 + PI * float(q)) * (r - SUMMIT_INSET - 12.0), rng)
				summit_done = _way_or_none(sid, rng, null)






func _lay_city_ring(k: _Keep, rng: RandomNumberGenerator) -> void :
	var want: = rng.randi_range(RING.x, RING.y)
	var placed: = 0
	var a0: = rng.randf() * TAU
	var steps: = 44
	var built: = k.city_r - CITY_PAD * k.s
	for st in steps * 3:
		if placed >= want:
			break
		var a: = a0 + TAU * float(st) / float(steps) + rng.randf_range(-0.05, 0.05)
		var r: = rng.randf_range(RING_R.x, RING_R.y)
		var c: = k.city + Vector2.from_angle(a) * (built + RING_CITY_PAD * k.s + r * 1.15
			+ rng.randf_range(RING_OUT.x, RING_OUT.y) * k.s)

		if _near_rock(c, r * 0.8 + RING_GAP) or k.road_d(c, r + 60.0) < r * 0.7:
			continue
		var poly: = _blob(c, r, rng)
		if not _ring_fits(k, poly, built):
			continue
		var tid: = _add(poly, Kind.MESA, 1, -1)
		if tid < 0:
			continue
		placed += 1

		var to_city: = (k.city - c).angle()
		var nq: = 2 if r < 100.0 else 3
		for q in nq:
			var aq: = to_city + TAU * float(q) / float(nq) + rng.randf_range(-0.3, 0.3)
			_lay_slope(tid, c + Vector2.from_angle(aq) * r, rng, k, r * 0.42)
		if not _way_or_none(tid, rng, k):
			placed -= 1
			continue
		if r > RING_SUMMIT_R and rng.randf() < RING_SUMMIT:
			var sr: = r - SUMMIT_INSET - 14.0
			var sid: = _add(_blob(c + Vector2.from_angle(rng.randf() * TAU) * r * 0.1, sr, rng), Kind.SUMMIT, 2, tid)
			if sid >= 0:
				var b0: = rng.randf() * TAU
				for q in 2:
					_lay_slope(sid, c + Vector2.from_angle(b0 + PI * float(q)) * sr, rng)
				_way_or_none(sid, rng, null)





func _ring_fits(k: _Keep, poly: PackedVector2Array, built: float) -> bool:
	for i in range(0, poly.size(), 3):
		var q: = poly[i]
		if q.distance_to(k.city) < built + RING_CITY_PAD * k.s:
			return false

		var rim: = RIM * k.s
		if q.x < k.lo.x + rim or q.y < k.lo.y + rim or q.x > k.hi.x - rim or q.y > k.hi.y - rim:
			return false
		for t: Array in k.towns:
			if q.distance_to(t[0]) < float(t[1]):
				return false
		for d: Vector2 in k.depots:
			if q.distance_to(d) < BASE_KEEP * k.s:
				return false
		if k.road_d(q, ROAD_PAD + 4.0) < ROAD_PAD:
			return false
		if _near_rock(q, RING_GAP):
			return false
		if k.water != null and not k.water.clear(q, WATER_KEEP):
			return false
	return true



static func _blob(c: Vector2, r: float, rng: RandomNumberGenerator) -> PackedVector2Array:
	var out: = PackedVector2Array()
	var ph: = PackedFloat32Array([rng.randf() * TAU, rng.randf() * TAU, rng.randf() * TAU])
	var am: = PackedFloat32Array([rng.randf_range(0.1, 0.2), rng.randf_range(0.05, 0.12), rng.randf_range(0.02, 0.05)])
	var steps: = maxi(40, int(TAU * r / 5.0))
	var bites: = _bites(TAU * r, rng)
	for i in steps:
		var a: = TAU * float(i) / float(steps)
		var rr: = r * (1.0 + am[0] * sin(2.0 * a + ph[0]) + am[1] * sin(3.0 * a + ph[1]) + am[2] * sin(7.0 * a + ph[2]))
		rr -= _bite_at(bites, a * r)
		out.append(c + Vector2.from_angle(a) * maxf(rr, r * 0.5))
	return out



func _near_rock(p: Vector2, pad: float) -> bool:
	for t in terraces:
		if not t.bounds.grow(pad).has_point(p):
			continue
		if Geometry2D.is_point_in_polygon(p, t.outline):
			return true
		for i in t.outline.size():
			var a: = t.outline[i]
			var b: = t.outline[(i + 1) % t.outline.size()]
			if p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) < pad:
				return true
	return false



func _add(poly: PackedVector2Array, kind: int, level: int, parent: int) -> int:
	if poly.size() < 6:
		return -1
	if _area(poly) < 0.0:
		poly.reverse()
	if Geometry2D.triangulate_polygon(poly).is_empty():
		return -1
	if kind == Kind.SUMMIT:
		poly = _clear_landings(poly, parent)



		if MapGen.active != null and _crowds_a_head(poly, parent):
			return -1
		if MapGen.active != null and not old_gen_tops:
			poly = _keep_ledge(poly, parent)
			if poly.is_empty() or _crowds_a_head(poly, parent):
				return -1
	var t: = Terrace.new()
	t.id = terraces.size()
	t.kind = kind
	t.level = level
	t.parent = parent
	t.outline = poly
	t.open.resize(poly.size())
	t.open.fill(0)
	t.bounds = _bounds_of(poly)
	terraces.append(t)
	return t.id


















static var old_gen_tops: = UserArgs.args.has("--oldgentops")




const LEDGE: = 30.0
const LEDGE_STRIDE: = 2.5
const HULL_LANDING: = 12.0

const LEDGE_KEEP: = 0.35
const LEDGE_AREA: = 450.0




func _way_or_none(tid: int, rng: RandomNumberGenerator, k: _Keep) -> bool:
	if tid < 0 or MapGen.active == null or old_gen_tops:
		return tid >= 0
	var t: = terraces[tid]
	if not t.ramps.is_empty():
		return true
	var n: = t.outline.size()
	var step: = maxi(1, n / 28)
	for i in range(0, n, step):
		if _lay_slope(tid, t.outline[i], rng, k if t.parent < 0 else null, 10.0) >= 0:
			return true
	if tid == terraces.size() - 1:
		terraces.remove_at(tid)
		return false
	return true










func _keep_ledge(poly: PackedVector2Array, parent: int) -> PackedVector2Array:
	if parent < 0 or parent >= terraces.size():
		return poly
	var host: = terraces[parent].outline
	var near: = false
	for q in poly:
		if not Geometry2D.is_point_in_polygon(q, host) or _edge_d(q, host) < LEDGE:
			near = true
			break
	if not near:
		return poly
	var best: = PackedVector2Array()
	var ba: = 0.0
	for inner: PackedVector2Array in Geometry2D.offset_polygon(host, - LEDGE, Geometry2D.JOIN_ROUND):
		for part: PackedVector2Array in Geometry2D.intersect_polygons(poly, inner):
			var a: = absf(_area(part))
			if a > ba:
				ba = a
				best = part
	if best.size() < 6 or ba < maxf(absf(_area(poly)) * LEDGE_KEEP, LEDGE_AREA):
		return PackedVector2Array()

	var out: = PackedVector2Array()
	for q in best:
		if out.is_empty() or out[out.size() - 1].distance_to(q) >= LEDGE_STRIDE:
			out.append(q)
	if out.size() >= 2 and out[0].distance_to(out[out.size() - 1]) < LEDGE_STRIDE:
		out.remove_at(out.size() - 1)
	if out.size() < 6:
		return PackedVector2Array()
	if _area(out) < 0.0:
		out.reverse()
	if absf(_area(out)) < maxf(absf(_area(poly)) * LEDGE_KEEP, LEDGE_AREA) or Geometry2D.triangulate_polygon(out).is_empty():
		return PackedVector2Array()
	return out








const LANDING_CLEAR: = 20.0


const LANDING_EASE: = 7.0



func _crowds_a_head(poly: PackedVector2Array, parent: int) -> bool:
	if parent < 0 or parent >= terraces.size():
		return false
	var keep: = LANDING_CLEAR - LANDING_EASE - 0.5
	for ri in terraces[parent].ramps:
		var rp: = ramps[ri]
		var a: = rp.head - rp.t_ch * rp.hw
		var b: = rp.head + rp.t_ch * rp.hw
		for i in poly.size():
			var q0: = poly[i]
			var q1: = poly[(i + 1) % poly.size()]

			if q0.distance_to(Geometry2D.get_closest_point_to_segment(q0, a, b)) < keep\
			or a.distance_to(Geometry2D.get_closest_point_to_segment(a, q0, q1)) < keep\
			or b.distance_to(Geometry2D.get_closest_point_to_segment(b, q0, q1)) < keep:
				return true
	return false


func _clear_landings(poly: PackedVector2Array, parent: int) -> PackedVector2Array:
	if parent < 0 or parent >= terraces.size() or UserArgs.args.has("--oldlandings"):
		return poly
	var out: = poly.duplicate()
	var moved: = false
	var host: = terraces[parent].outline
	var r0: = LANDING_CLEAR - LANDING_EASE
	var r1: = LANDING_CLEAR + LANDING_EASE
	for ri in terraces[parent].ramps:
		var rp: = ramps[ri]
		var a: = rp.head - rp.t_ch * rp.hw
		var b: = rp.head + rp.t_ch * rp.hw
		for i in out.size():
			var q: = out[i]
			var c: = Geometry2D.get_closest_point_to_segment(q, a, b)
			var d: = q.distance_to(c)
			if d >= r1:
				continue
			var dir: = (q - c) / d if d > 0.01 else - rp.n_out


			var want: = LANDING_CLEAR if d <= r0 else d + (r1 - d) * (r1 - d) / (4.0 * LANDING_EASE)
			var p: = c + dir * want


			if not Geometry2D.is_point_in_polygon(p, host):
				p = q + ( - rp.n_out) * maxf(want - d, 0.0)
				if not Geometry2D.is_point_in_polygon(p, host):
					continue
			out[i] = p
			moved = true
	if not moved:
		return poly
	if _area(out) < absf(_area(poly)) * 0.5 or Geometry2D.triangulate_polygon(out).is_empty():
		return poly
	return out


static func _area(poly: PackedVector2Array) -> float:
	var s: = 0.0
	var n: = poly.size()
	for i in n:
		var a: = poly[i]
		var b: = poly[(i + 1) % n]
		s += a.x * b.y - b.x * a.y
	return s * 0.5


static func _bounds_of(poly: PackedVector2Array) -> Rect2:
	var r: = Rect2(poly[0], Vector2.ZERO)
	for q in poly:
		r = r.expand(q)
	return r







func _lay_slope(tid: int, want: Vector2, rng: RandomNumberGenerator, k: _Keep = null, max_w: = 99.0) -> int:
	var t: = terraces[tid]
	var n: = t.outline.size()
	if n < 6:
		return -1
	var c: = 0
	var best_d: = INF
	for i in n:
		var d: = t.outline[i].distance_squared_to(want)
		if d < best_d:
			best_d = d
			c = i
	for attempt in 8:
		var width: = minf(_ramp_width(rng), max_w)
		if t.parent >= 0:
			width = minf(width, 14.0)
		var i0: = c
		var i1: = c
		var guard: = 0
		while t.outline[i0].distance_to(t.outline[i1]) < width and guard < n / 3:
			i0 = (i0 - 1 + n) % n
			i1 = (i1 + 1) % n
			guard += 1
		var h0: = t.outline[i0]
		var h1: = t.outline[i1]
		var chord: = h1 - h0
		var next_c: = (c + (attempt / 2 + 2) * (1 if attempt % 2 == 0 else -1) + n) % n
		if chord.length() < width * 0.75:
			c = next_c
			continue
		var head: = (h0 + h1) * 0.5
		var out: = Vector2(chord.y, - chord.x).normalized()
		if Geometry2D.is_point_in_polygon(head + out * 2.5, t.outline):
			out = - out
		var deg: = rng.randf_range(SLOPE_DEG.x, SLOPE_DEG.y) if t.parent < 0\
		else rng.randf_range(SUMMIT_SLOPE_DEG.x, SUMMIT_SLOPE_DEG.y)
		var rp: = Ramp.new()
		rp.terrace = tid
		rp.lo = t.base_y()
		rp.hi = t.top_y()
		rp.run = (rp.hi - rp.lo) / tan(deg_to_rad(deg))

		var ang: = rng.randf_range(-0.42, 0.42)
		if t.parent < 0 and chord.length() <= 16.0 and rng.randf() < ROAD_SHARE:
			ang = rng.randf_range(0.75, 1.0) * (1.0 if rng.randf() < 0.5 else -1.0)
		rp.head = head
		rp.t_ch = chord.normalized()
		rp.n_out = out
		rp.shear = tan(ang)
		rp.run_perp = rp.run * cos(ang)
		rp.mouth = head + out * rp.run_perp + rp.t_ch * (rp.run_perp * rp.shear)
		rp.axis = (head - rp.mouth).normalized()
		rp.hw = chord.length() * 0.5
		rp.hw_foot = rp.hw * rng.randf_range(RAMP_FAN.x, RAMP_FAN.y)
		rp.i0 = i0
		rp.i1 = i1
		if not _slope_fits(rp, t, k):
			c = next_c
			continue
		var e: = i0
		rp.lip.append(t.outline[e])
		while e != i1:
			t.open[e] = 1
			e = (e + 1) % n
			rp.lip.append(t.outline[e])
		rp.frame_lip()
		rp.id = ramps.size()
		ramps.append(rp)
		t.ramps.append(rp.id)
		return rp.id
	return -1



static func _ramp_width(rng: RandomNumberGenerator) -> float:
	var r: = rng.randf()
	for w: Array in RAMP_WIDTHS:
		r -= float(w[0])
		if r <= 0.0:
			return rng.randf_range(float(w[1]), float(w[2]))
	return 16.0





func _slope_fits(rp: Ramp, t: Terrace, k: _Keep) -> bool:
	for ia in 6:
		var a: = rp.run * float(ia) / 6.0
		var h: = rp.half_at(a) + 1.5
		for ib in 5:
			var q: = rp.at(a, h * (float(ib) * 0.5 - 1.0))
			for o in ramps:
				if o.contains(q, 5.0):
					return false
			if t.parent < 0:
				for o in terraces:
					if o.bounds.grow(2.0).has_point(q) and Geometry2D.is_point_in_polygon(q, o.outline):
						return false
				if k != null:
					if not k.clear_of(q, 4.0):
						return false
					if k.road_d(q, 9.0) < 7.0:
						return false
			else:
				var pt: = terraces[t.parent]
				if not Geometry2D.is_point_in_polygon(q, pt.outline) or _edge_d(q, pt.outline) < 3.0:
					return false
				if Geometry2D.is_point_in_polygon(q, t.outline):
					return false





	if MapGen.active != null and not old_gen_tops:
		for dv: float in [4.0, Terraces.LANE_ON + 2.5]:
			for du: float in [ - (rp.hw + 0.5), 0.0, rp.hw + 0.5]:
				var q3: = rp.head - rp.n_out * dv + rp.t_ch * du
				if not Geometry2D.is_point_in_polygon(q3, t.outline) or _edge_d(q3, t.outline) < 2.0:
					return false

	if t.parent >= 0 and MapGen.active != null and not old_gen_tops:
		var pt2: = terraces[t.parent]
		var hf: = rp.half_at(0.0)
		for a2: float in [ - HULL_LANDING * 0.5, - HULL_LANDING]:
			for u2: float in [ - hf, 0.0, hf]:
				var q2: = rp.at(a2, u2)
				if not Geometry2D.is_point_in_polygon(q2, pt2.outline) or _edge_d(q2, pt2.outline) < 3.0:
					return false
				if Geometry2D.is_point_in_polygon(q2, t.outline):
					return false
				for o in ramps:
					if o.contains(q2, 4.0):
						return false
	return true



static func _edge_d(q: Vector2, poly: PackedVector2Array) -> float:
	var best: = INF
	var n: = poly.size()
	for i in n:
		best = minf(best, q.distance_to(Geometry2D.get_closest_point_to_segment(q, poly[i], poly[(i + 1) % n])))
	return best



func _finish() -> void :
	for t in terraces:
		t.bounds = _bounds_of(t.outline)





func localize(o: Vector2) -> TerraceSet:
	var c: = TerraceSet.new()
	c.origin = origin + o
	for t in terraces:
		var u: = Terrace.new()
		u.id = t.id
		u.kind = t.kind
		u.level = t.level
		u.parent = t.parent
		u.name = t.name
		for q in t.outline:
			u.outline.append(q - o)
		u.open = t.open.duplicate()
		u.ramps = t.ramps.duplicate()
		u.bounds = Rect2(t.bounds.position - o, t.bounds.size)
		c.terraces.append(u)
	for r in ramps:
		var v: = Ramp.new()
		v.id = r.id
		v.terrace = r.terrace
		v.mouth = r.mouth - o
		v.head = r.head - o
		v.axis = r.axis
		v.run = r.run
		v.t_ch = r.t_ch
		v.n_out = r.n_out
		v.shear = r.shear
		v.run_perp = r.run_perp
		v.hw = r.hw
		v.hw_foot = r.hw_foot
		v.lo = r.lo
		v.hi = r.hi
		v.i0 = r.i0
		v.i1 = r.i1
		for q in r.lip:
			v.lip.append(q - o)
		v.lip_uv = r.lip_uv
		v.lip_v_min = r.lip_v_min
		c.ramps.append(v)
	for p: Dictionary in passes:
		var q: = p.duplicate()
		q.at = (p.at as Vector2) - o
		c.passes.append(q)
	for rd: Dictionary in ridges:
		var line: = PackedVector2Array()
		for q in (rd.line as PackedVector2Array):
			line.append(q - o)
		var climbs: Array = []
		for pr: Array in rd.climbs:
			climbs.append([(pr[0] as Vector2) - o, (pr[1] as Vector2) - o])
		c.ridges.append({"line": line, "side": rd.side, "climbs": climbs, "tng": rd.tng})
	for st: HillSites.Site in sites:
		c.sites.append(st.copy_less(o))
	for tr: HillSites.Track in tracks:
		c.tracks.append(tr.copy_less(o))
	for hs: DesertHamlets.Site in hamlets:
		c.hamlets.append(hs.copy_less(o))
	for poly: PackedVector2Array in shut:
		var moved: = PackedVector2Array()
		for q in poly:
			moved.append(q - o)
		c.shut.append(moved)

	for key: StringName in [&"no_sites", &"wild"]:
		if has_meta(key):
			c.set_meta(key, get_meta(key))
	return c




func build_raster(half: float) -> void :


	if _px > 0 and _lo == Vector2( - half, - half) and _px == int(ceil(half * 2.0 / CELL)):
		return
	build_raster_over(Vector2( - half, - half), half * 2.0)




func build_raster_over(lo: Vector2, size: float) -> void :
	_lo = lo
	_px = int(ceil(size / CELL))
	_r = PackedByteArray()
	_r.resize(_px * _px)
	_r.fill(0)

	var order: = terraces.duplicate()
	order.sort_custom( func(a: Terrace, b: Terrace) -> bool: return a.level < b.level)
	for t: Terrace in order:
		_fill(t)
	for t in terraces:
		var n: = t.outline.size()
		for i in n:
			_mark_seg(t.outline[i], t.outline[(i + 1) % n], EDGE_R, B_EDGE)
			if t.open.size() == n and t.open[i] == 0:
				_mark_seg(t.outline[i], t.outline[(i + 1) % n], LIP_R, B_LIP)
	for r in ramps:
		var sl: = r.slot()

		_mark_seg(sl[0], sl[1], EDGE_R, B_EDGE | B_FLANK)
		_mark_seg(sl[3], sl[2], EDGE_R, B_EDGE | B_FLANK)
		var lo2: = Vector2i(_ci(minf(minf(sl[0].x, sl[1].x), minf(sl[2].x, sl[3].x)) - 1.0), 
			_cj(minf(minf(sl[0].y, sl[1].y), minf(sl[2].y, sl[3].y)) - 1.0))
		var hi2: = Vector2i(_ci(maxf(maxf(sl[0].x, sl[1].x), maxf(sl[2].x, sl[3].x)) + 1.0), 
			_cj(maxf(maxf(sl[0].y, sl[1].y), maxf(sl[2].y, sl[3].y)) + 1.0))
		for j in range(lo2.y, hi2.y + 1):
			for i in range(lo2.x, hi2.x + 1):
				if r.contains(_centre(i, j), 1.0):
					_r[j * _px + i] |= B_RAMP

	_cpx = int(ceil(size / CCELL))
	_c = PackedByteArray()
	_c.resize(_cpx * _cpx)
	_c.fill(0)
	for t in terraces:
		_mark_coarse(t.bounds.grow(EDGE_R + CELL))
	for r in ramps:
		var sl2: = r.slot()
		var rb: = Rect2(sl2[0], Vector2.ZERO)
		for q in sl2:
			rb = rb.expand(q)
		_mark_coarse(rb.grow(EDGE_R + CELL))

	for poly: PackedVector2Array in shut:
		_fill_bit(poly, B_SHUT)
		_mark_coarse(_bounds_of(poly).grow(CELL))


func _mark_coarse(r: Rect2) -> void :
	var i0: = clampi(int(floor((r.position.x - _lo.x) / CCELL)), 0, _cpx - 1)
	var i1: = clampi(int(floor((r.end.x - _lo.x) / CCELL)), 0, _cpx - 1)
	var j0: = clampi(int(floor((r.position.y - _lo.y) / CCELL)), 0, _cpx - 1)
	var j1: = clampi(int(floor((r.end.y - _lo.y) / CCELL)), 0, _cpx - 1)
	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			_c[j * _cpx + i] = 1


func _ci(x: float) -> int:
	return clampi(int(floor((x - _lo.x) / CELL)), 0, _px - 1)


func _cj(y: float) -> int:
	return clampi(int(floor((y - _lo.y) / CELL)), 0, _px - 1)


func _centre(i: int, j: int) -> Vector2:
	return Vector2(_lo.x + (float(i) + 0.5) * CELL, _lo.y + (float(j) + 0.5) * CELL)



func _fill(t: Terrace) -> void :
	var n: = t.outline.size()
	var j0: = _cj(t.bounds.position.y)
	var j1: = _cj(t.bounds.end.y)
	var xs: = PackedFloat32Array()
	for j in range(j0, j1 + 1):
		var y: = _lo.y + (float(j) + 0.5) * CELL
		xs.clear()
		for i in n:
			var a: = t.outline[i]
			var b: = t.outline[(i + 1) % n]
			if (a.y <= y and b.y > y) or (b.y <= y and a.y > y):
				xs.append(a.x + (y - a.y) / (b.y - a.y) * (b.x - a.x))
		xs.sort()
		var k: = 0
		while k + 1 < xs.size():
			var i0: = int(ceil((xs[k] - _lo.x) / CELL - 0.5))
			var i1: = int(floor((xs[k + 1] - _lo.x) / CELL - 0.5))
			for i in range(maxi(i0, 0), mini(i1, _px - 1) + 1):
				var c: = j * _px + i
				var have: = int(_r[c]) & B_LEVEL
				if t.level > have:
					_r[c] = (int(_r[c]) & ~ B_LEVEL) | t.level
			k += 2



func _fill_bit(poly: PackedVector2Array, bit: int) -> void :
	var n: = poly.size()
	if n < 3:
		return
	var box: = _bounds_of(poly)
	var j0: = _cj(box.position.y)
	var j1: = _cj(box.end.y)
	var xs: = PackedFloat32Array()
	for j in range(j0, j1 + 1):
		var y: = _lo.y + (float(j) + 0.5) * CELL
		xs.clear()
		for i in n:
			var a: = poly[i]
			var b: = poly[(i + 1) % n]
			if (a.y <= y and b.y > y) or (b.y <= y and a.y > y):
				xs.append(a.x + (y - a.y) / (b.y - a.y) * (b.x - a.x))
		xs.sort()
		var k: = 0
		while k + 1 < xs.size():
			var i0: = int(ceil((xs[k] - _lo.x) / CELL - 0.5))
			var i1: = int(floor((xs[k + 1] - _lo.x) / CELL - 0.5))
			for i in range(maxi(i0, 0), mini(i1, _px - 1) + 1):
				_r[j * _px + i] = int(_r[j * _px + i]) | bit
			k += 2


func _mark_seg(a: Vector2, b: Vector2, reach: float, bit: int) -> void :
	var i0: = _ci(minf(a.x, b.x) - reach)
	var i1: = _ci(maxf(a.x, b.x) + reach)
	var j0: = _cj(minf(a.y, b.y) - reach)
	var j1: = _cj(maxf(a.y, b.y) + reach)
	var r2: = (reach + CELL * 0.71) * (reach + CELL * 0.71)
	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			var c: = _centre(i, j)
			if c.distance_squared_to(Geometry2D.get_closest_point_to_segment(c, a, b)) <= r2:
				_r[j * _px + i] |= bit


func _byte(p: Vector2) -> int:
	if _px == 0:
		return 0
	var i: = int(floor((p.x - _lo.x) / CELL))
	var j: = int(floor((p.y - _lo.y) / CELL))
	if i < 0 or j < 0 or i >= _px or j >= _px:
		return 0
	return _r[j * _px + i]



func byte_at(p: Vector2) -> int:
	return _byte(p)




func top_roomy(p: Vector2) -> bool:
	var b: = _byte(p)
	return b & B_LEVEL > 0 and b & (B_LIP | B_FLANK | B_RAMP) == 0



func ramp_at(p: Vector2) -> Ramp:
	if _byte(p) & B_RAMP == 0:
		return null
	for r in ramps:
		if r.contains(p):
			return r
	return null




func ramp_near(p: Vector2, pad: float) -> bool:
	if _cpx == 0:
		return false
	var ci: = clampi(int(floor((p.x - _lo.x) / CCELL)), 0, _cpx - 1)
	var cj: = clampi(int(floor((p.y - _lo.y) / CCELL)), 0, _cpx - 1)
	if _c[cj * _cpx + ci] == 0:
		return false
	for r in ramps:
		if r.contains(p, pad):
			return true
	return false



func top_clear(p: Vector2) -> bool:
	var b: = _byte(p)
	return b & (B_EDGE | B_RAMP) == 0 and b & B_LEVEL > 0






const HULL_RAMP_HW: = 4.0




func reachable(t: Terrace) -> bool:
	if t == null:
		return false
	if hull_tops.size() == terraces.size() and t.id >= 0 and t.id < hull_tops.size():
		return hull_tops[t.id] == 1
	return wide_way(t)



func wide_way(t: Terrace) -> bool:
	if t == null:
		return false
	var wide: = false
	for ri in t.ramps:
		wide = wide or ramps[ri].hw >= HULL_RAMP_HW
	if not wide:
		return false
	return t.parent < 0 or wide_way(terraces[t.parent])










var hull_tops: = PackedByteArray()

func mark_hull_tops(map, from: Vector3) -> void :
	hull_tops = PackedByteArray()
	if map == null or map.get("_hull_graph") == null or int(map.get("VN")) <= 0:
		return
	var a: int = map._hull_entry(map.nearest_free_vehicle(from))
	if a < 0:
		return
	var ca: int = map._hull_comp_of(a)
	var out: = PackedByteArray()
	out.resize(terraces.size())
	out.fill(0)
	for t in terraces:
		if t.id < 0 or t.id >= out.size() or not wide_way(t):
			continue



		var got: = 0
		var seen: = 0
		var r: = t.bounds
		for roomy: bool in [true, false]:
			for j in 9:
				for i in 9:
					var p: = r.position + Vector2((float(i) + 0.5) / 9.0, (float(j) + 0.5) / 9.0) * r.size
					if level_at(p) != t.level or (roomy and not top_clear(p)) or ( not roomy and ramp_at(p) != null):
						continue
					var b: int = map._hull_entry(Vector3(p.x, 0.0, p.y))
					if b < 0:
						continue
					seen += 1
					if map._hull_comp_of(b) == ca:
						got += 1
			if seen > 0:
				break


		out[t.id] = 1 if got > 0 or seen == 0 else 0
	hull_tops = out



func clear_at(p: Vector2) -> bool:
	return _byte(p) == 0





func in_raster(p: Vector2) -> bool:
	if _px == 0:
		return true
	var side: = float(_px) * CELL
	return p.x >= _lo.x and p.y >= _lo.y and p.x < _lo.x + side and p.y < _lo.y + side



func y_at(p: Vector2) -> float:
	var b: = _byte(p)
	if b & (B_EDGE | B_RAMP) == 0:
		return float(b & B_LEVEL) * STEP
	if b & B_RAMP:
		for r in ramps:
			if r.contains(p):
				return r.y_at(p)
	var y: = 0.0
	for t in terraces:
		if t.top_y() > y and t.bounds.has_point(p) and Geometry2D.is_point_in_polygon(p, t.outline):
			y = t.top_y()






	if not old_head_wedge:
		for r in ramps:
			if r.hi > y:
				var v: = r.v_of(p)


				if v < HEAD_FWD and v >= - HEAD_BACK and absf(r.u_of(p)) <= r.hw + 1.0:
					y = r.hi
	return y


const HEAD_BACK: = 6.0
const HEAD_FWD: = 3.0
static var old_head_wedge: = UserArgs.args.has("--oldheadwedge")






func storey_waypoints(from: Vector2, to: Vector2) -> PackedVector2Array:
	var out: = PackedVector2Array()
	var down: Array = _chain(terrace_at(from))
	var up: Array = _chain(terrace_at(to))
	while not down.is_empty() and not up.is_empty() and down[down.size() - 1] == up[up.size() - 1]:
		down.pop_back()
		up.pop_back()
	if down.is_empty() and up.is_empty():
		return out
	var cur: = from
	for t: Terrace in down:
		var r: = _best_way(t, cur, to, true)
		if r == null:
			return PackedVector2Array()
		var o: = (r.mouth - r.head).normalized()
		out.append(r.head - o * WAY_IN)
		out.append(r.mouth + o * WAY_OUT)
		cur = r.mouth + o * WAY_OUT
	up.reverse()
	for t: Terrace in up:
		var r: = _best_way(t, cur, to, false)
		if r == null:
			return PackedVector2Array()
		var o: = (r.mouth - r.head).normalized()
		out.append(r.mouth + o * WAY_OUT)
		out.append(r.head - o * WAY_IN)
		cur = r.head - o * WAY_IN
	return out


const WAY_IN: = 5.0
const WAY_OUT: = 4.0



func _chain(t: Terrace) -> Array:
	var out: Array = []
	var guard: = 0
	while t != null and guard < 4:
		out.append(t)
		t = terraces[t.parent] if t.parent >= 0 and t.parent < terraces.size() else null
		guard += 1
	return out



func _best_way(t: Terrace, cur: Vector2, to: Vector2, leaving: bool) -> Ramp:
	var best: Ramp = null
	var bd: = INF
	for ri: int in t.ramps:
		var r: = ramps[ri]
		var d: = (cur.distance_to(r.head) + r.mouth.distance_to(to)) if leaving\
		else (cur.distance_to(r.mouth) + r.head.distance_to(to))
		if d < bd:
			bd = d
			best = r
	return best




func level_at(p: Vector2) -> int:
	var b: = _byte(p)
	if b & (B_EDGE | B_RAMP) == 0:
		return b & B_LEVEL
	return int(floor(y_at(p) / STEP + 0.02))





func rock_near(p: Vector2, pad: = 0.0) -> bool:
	if _px == 0:
		return false
	var cr: = pad + CELL
	var ci0: = clampi(int(floor((p.x - cr - _lo.x) / CCELL)), 0, _cpx - 1)
	var ci1: = clampi(int(floor((p.x + cr - _lo.x) / CCELL)), 0, _cpx - 1)
	var cj0: = clampi(int(floor((p.y - cr - _lo.y) / CCELL)), 0, _cpx - 1)
	var cj1: = clampi(int(floor((p.y + cr - _lo.y) / CCELL)), 0, _cpx - 1)
	var near: = false
	for cj in range(cj0, cj1 + 1):
		for cc in range(ci0, ci1 + 1):
			if _c[cj * _cpx + cc] != 0:
				near = true
				break
		if near:
			break
	if not near:
		return false

	var reach: = int(ceil(pad / CELL)) + 1
	if reach <= 4:
		var ci: = int(floor((p.x - _lo.x) / CELL))
		var cj: = int(floor((p.y - _lo.y) / CELL))
		var any: = false
		for dj in range( - reach, reach + 1):
			var j: = cj + dj
			if j < 0 or j >= _px:
				continue
			for di in range( - reach, reach + 1):
				var i: = ci + di
				if i < 0 or i >= _px:
					continue
				if _r[j * _px + i] != 0:
					any = true
					break
			if any:
				break
		if not any:
			return false
	for t in terraces:
		if not t.bounds.grow(pad + 1.0).has_point(p):
			continue
		if Geometry2D.is_point_in_polygon(p, t.outline):
			return true
		if pad > 0.0:
			var n: = t.outline.size()
			for i in n:
				var q: = Geometry2D.get_closest_point_to_segment(p, t.outline[i], t.outline[(i + 1) % n])
				if p.distance_squared_to(q) < pad * pad:
					return true
	for r in ramps:
		if r.contains(p, pad):
			return true

	for poly: PackedVector2Array in shut:
		if Geometry2D.is_point_in_polygon(p, poly):
			return true
	return false




func nearest_clear(p: Vector2, pad: float) -> Vector2:
	if not rock_near(p, pad):
		return p
	var best: = p
	var best_r: = INF
	for k in 8:
		var d: = Vector2.from_angle(TAU * float(k) / 8.0)
		var r: = 6.0
		while r < best_r and r < 420.0:
			var q: = p + d * r
			if not rock_near(q, pad):
				best_r = r
				best = q
				break
			r += 6.0
	return best



func terrace_at(p: Vector2) -> Terrace:
	var best: Terrace = null
	for t in terraces:
		if t.bounds.has_point(p) and Geometry2D.is_point_in_polygon(p, t.outline):
			if best == null or t.level > best.level:
				best = t
	return best




func face_runs() -> Array:
	var out: Array = []
	for t in terraces:
		var n: = t.outline.size()
		var first: = -1
		for i in n:
			if t.open[i] == 1:
				first = i
				break
		if first < 0:
			var whole: = t.outline.duplicate()
			whole.append(t.outline[0])
			out.append([whole, t.id])
			continue
		var run: = PackedVector2Array()
		for k in range(1, n + 1):
			var i: = (first + k) % n
			if run.is_empty():
				run.append(t.outline[i])
			if t.open[i] == 1:
				if run.size() >= 2:
					out.append([run, t.id])
				run = PackedVector2Array()
				continue
			run.append(t.outline[(i + 1) % n])
		if run.size() >= 2:
			out.append([run, t.id])
	return out



static func _hash01(n: int) -> float:
	return float(absi(hash(n * 2654435761 + 23505)) % 65521) / 65521.0




static func stage(half: float, seed_v: = 4242) -> TerraceSet:
	var ts: = TerraceSet.new()
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed_v ^ DICE
	var c: = Vector2(clampf(half * 0.18, 24.0, 60.0), - clampf(half * 0.12, 16.0, 40.0))
	var r: = clampf(half * 0.16, 30.0, 52.0)
	var tid: = ts._add(_blob(c, r, rng), Kind.MESA, 1, -1)
	if tid < 0:
		return ts
	var a0: = rng.randf() * TAU
	for q in 3:
		ts._lay_slope(tid, c + Vector2.from_angle(a0 + TAU * float(q) / 3.0) * r, rng)
	var sid: = ts._add(_blob(c, r - SUMMIT_INSET - 18.0, rng), Kind.SUMMIT, 2, tid)
	if sid >= 0:
		for q2 in 2:
			ts._lay_slope(sid, c + Vector2.from_angle(a0 + PI / 3.0 + PI * float(q2)) * (r - SUMMIT_INSET - 18.0), rng)
	ts._finish()
	return ts


func summary() -> String:
	var lv: = [0, 0, 0]
	for t in terraces:
		lv[t.level] += 1
	return "%d terraces (%d tops, %d summits), %d paths up, %d passes, %d ridges" % [terraces.size(), lv[1], lv[2], 
		ramps.size(), passes.size(), ridges.size()]
