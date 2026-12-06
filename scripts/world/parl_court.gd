class_name ParlCourt
extends RefCounted















const K: = ParlMesh.Kind
const P_SCRIPT: = preload("res://scripts/world/parliament.gd")

const W_X: = 48.0
const GATE_Z: = 66.0
const WALL_T: = 1.0
const WALL_H: = 4.4
const GATE_HW: = 4.2

const GT_HW: = 3.3
const GT_DECK: = 8.4
const CT_HW: = 3.8
const CT_DECK: = 10.6
const STEP_RISE: = 0.2
const STEP_GO: = 0.28
const STAIR_W: = 1.4







const FLAG_Z: = 42.0
const FLAG_R: = 12.0
const CIRCLE_Y: = 0.18
const RING_W: = 0.42
const RING_TOP: = 0.21
const ROAD_Y: = 0.1
const KERB_W: = 0.3
const KERB_TOP: = 0.19
const STAIR_ROAD_HW: = 6.5
const GATE_ROAD_HW: = 4.6

const GATE_ROAD_END: = 71.0



const BAY_D: = 5.2
const BAY_W: = 2.7
const BAY_Z0: = 4.5
const BAY_N: = 15

const BAY_CARS: = 10

var P = null
var M: ParlMesh = null
var L: = {}
var _rng: = RandomNumberGenerator.new()

static var solid_stairs: = not UserArgs.args.has("--oldparlstair")


func _init(parl) -> void :
	P = parl
	_rng.seed = parl.seed_v * 13 + 5
	for nm in ["ashlar", "rustic", "floor_stone", "plaster", "plaster_off", "copper", "roof_tile", "slate", "wood", 
			"wood_dark", "rubble", "debris", "iron", "cobble"]:
		L[nm] = ParlTiles.layer(nm)


func make() -> void :
	M = ParlMesh.new(PackedFloat32Array())



	var mm = M
	if "shatter" in mm and "rubble" in P:
		mm.shatter = load("res://scripts/world/parl_shatter.gd").new(P, M, L)
	_paving()
	_walls()
	_gate()
	var towers: Array = []
	towers.append(_tower("gate_l", Vector3( - (GATE_HW + GT_HW), 0, GATE_Z - 0.5), GT_HW, GT_DECK, -1.0, true))
	towers.append(_tower("gate_r", Vector3(GATE_HW + GT_HW, 0, GATE_Z - 0.5), GT_HW, GT_DECK, 1.0, true))
	towers.append(_tower("corner_l", Vector3( - W_X, 0, GATE_Z), CT_HW, CT_DECK, -1.0, false))
	towers.append(_tower("corner_r", Vector3(W_X, 0, GATE_Z), CT_HW, CT_DECK, 1.0, false))
	_dressing()
	_commit()
	var lo: Vector3 = P.wp(Vector3( - W_X - CT_HW - 1.0, 0.0, -31.0))
	var hi: Vector3 = P.wp(Vector3(W_X + CT_HW + 1.0, 0.0, GATE_Z + CT_HW + 1.0))
	P.site = Rect2(Vector2(minf(lo.x, hi.x), minf(lo.z, hi.z)), Vector2(absf(hi.x - lo.x), absf(hi.z - lo.z)))
	P.set_meta("flag_at", P.wp(Vector3(0.0, 0.0, FLAG_Z)))
	P.set_meta("gate_at", P.wp(Vector3(0.0, 0.0, GATE_Z + 4.0)))


func _begin(p) -> void :
	M.piece(p.id, P_SCRIPT.hinge_of(p), ParlMesh.WHOLE)


func _begin_broken(p) -> void :
	M.piece(p.id, P_SCRIPT.hinge_of(p), ParlMesh.BROKEN)


func _always() -> void :
	M.piece(0, Vector4.ZERO, ParlMesh.ALWAYS)






func _paving() -> void :
	_always()
	var y: = 0.05
	var foot_z: float = P.get_meta("stair_foot_z", 16.2)
	var wx: = W_X - WALL_T
	var gz: = GATE_Z - WALL_T

	var cz0: = FLAG_Z - FLAG_R + 2.0
	var cz1: = FLAG_Z + FLAG_R - 2.0
	var sk: = STAIR_ROAD_HW + KERB_W
	var gk: = GATE_ROAD_HW + KERB_W


	var bz0: = BAY_Z0 - 0.5
	var bz1: = BAY_Z0 + float(BAY_N) * BAY_W + 1.0
	M.level( - wx, 1.5, -12.0, bz0, y, L.floor_stone, K.PAVING)
	M.level( - wx + BAY_D, bz0, -12.0, bz1, y, L.floor_stone, K.PAVING)
	M.level( - wx, bz1, -12.0, gz, y, L.floor_stone, K.PAVING)
	M.level(12.0, 1.5, wx, bz0, y, L.floor_stone, K.PAVING)
	M.level(12.0, bz0, wx - BAY_D, bz1, y, L.floor_stone, K.PAVING)
	M.level(12.0, bz1, wx, gz, y, L.floor_stone, K.PAVING)
	_bays(wx, bz0, bz1, y)
	M.level(-12.0, PAV_Z_(), -9.0, foot_z, y, L.floor_stone, K.PAVING)
	M.level(9.0, PAV_Z_(), 12.0, foot_z, y, L.floor_stone, K.PAVING)
	M.level(-12.0, foot_z, - sk, cz0, y, L.floor_stone, K.PAVING)
	M.level(sk, foot_z, 12.0, cz0, y, L.floor_stone, K.PAVING)
	M.level(-12.0, cz0, 12.0, cz1, y, L.floor_stone, K.PAVING)
	M.level(-12.0, cz1, - gk, gz, y, L.floor_stone, K.PAVING)
	M.level(gk, cz1, 12.0, gz, y, L.floor_stone, K.PAVING)

	M.level( - STAIR_ROAD_HW, foot_z, STAIR_ROAD_HW, cz0, ROAD_Y, L.cobble, K.COBBLE)
	M.level( - GATE_ROAD_HW, cz1, GATE_ROAD_HW, GATE_ROAD_END, ROAD_Y, L.cobble, K.COBBLE)
	for sx: float in [-1.0, 1.0]:
		var x0: = STAIR_ROAD_HW if sx > 0.0 else - sk
		M.box(Vector3(x0, y, foot_z), Vector3(x0 + KERB_W, KERB_TOP, cz0), L.rustic, K.RUSTIC, 31)
		var g0: = GATE_ROAD_HW if sx > 0.0 else - gk
		M.box(Vector3(g0, y, cz1), Vector3(g0 + KERB_W, KERB_TOP, GATE_Z - 0.5 - GT_HW), L.rustic, K.RUSTIC, 31)

	var c: = Vector3(0.0, 0.0, FLAG_Z)
	var seg: = 64
	var ring_o: = ParlMesh.ring_of(c, FLAG_R, seg, 0.0)
	var ring_i: = ParlMesh.ring_of(c, FLAG_R - RING_W, seg, 0.0)
	for i in seg:
		var a: Vector3 = ring_o[i]
		var b: Vector3 = ring_o[(i + 1) % seg]
		var ai: Vector3 = ring_i[i]
		var bi: Vector3 = ring_i[(i + 1) % seg]
		var nn: = Vector3((a.x + b.x) * 0.5 - c.x, 0, (a.z + b.z) * 0.5 - c.z).normalized()
		M.wall(Vector3(a.x, 0, a.z), Vector3(b.x, 0, b.z), y, RING_TOP, nn, L.rustic, K.RUSTIC)
		M.quad(Vector3(a.x, RING_TOP, a.z), Vector3(b.x, RING_TOP, b.z), Vector3(bi.x, RING_TOP, bi.z), 
			Vector3(ai.x, RING_TOP, ai.z), Vector3.UP, Vector2(a.x, a.z), Vector2(b.x, b.z), Vector2(bi.x, bi.z), 
			Vector2(ai.x, ai.z), Vector3.RIGHT, L.rustic, K.RUSTIC)
		M.wall(Vector3(ai.x, 0, ai.z), Vector3(bi.x, 0, bi.z), CIRCLE_Y, RING_TOP, - nn, L.rustic, K.RUSTIC)
	var inner: Array = []
	for p: Vector3 in ring_i:
		inner.append(Vector3(p.x, CIRCLE_Y, p.z))
	M.poly(inner, Vector3.UP, Vector3.RIGHT, Vector3.BACK, L.cobble, K.COBBLE)


func PAV_Z_() -> float:
	return 5.0





func _bays(wx: float, z0: float, z1: float, y: float) -> void :
	for sx: float in [-1.0, 1.0]:
		var xin: = sx * (wx - BAY_D)
		var xw: = sx * wx
		M.quad(Vector3(xin, y, z0), Vector3(xw, y, z0), Vector3(xw, y, z1), Vector3(xin, y, z1), Vector3.UP, 
			Vector2(0.0, z0 - BAY_Z0), Vector2(BAY_D, z0 - BAY_Z0), Vector2(BAY_D, z1 - BAY_Z0), Vector2(0.0, z1 - BAY_Z0), 
			Vector3(sx, 0.0, 0.0), L.floor_stone, K.PARKING)






func _walls() -> void :
	var spans: Array = []
	for sx: float in [-1.0, 1.0]:

		spans.append([Vector2(sx * (W_X - WALL_T * 0.5), 1.0), Vector2(sx * (W_X - WALL_T * 0.5), GATE_Z - CT_HW + 0.6), sx])

		spans.append([Vector2(sx * (W_X - CT_HW + 0.6), GATE_Z - 0.5), Vector2(sx * (GATE_HW + GT_HW * 2.0 - 0.6), GATE_Z - 0.5), sx])
	for sp: Array in spans:
		var a: Vector2 = sp[0]
		var b: Vector2 = sp[1]
		var length: = a.distance_to(b)
		var d: = (b - a) / length
		var n: = Vector2( - d.y, d.x)
		var np: = maxi(1, int(round(length / 6.0)))
		var mm = M
		if columns_on and "clip_axis" in mm:
			_wall_columns(a, d, n, length, np, Vector2(float(sp[2]), 0.0) if absf(d.y) > 0.5 else Vector2(0.0, 1.0), 
				12 if absf(d.x) > 0.5 else 3)
			continue
		for j in np:
			var t0: = length * float(j) / float(np)
			var t1: = length * float(j + 1) / float(np)
			var p0: = a + d * t0
			var p1: = a + d * t1
			var lo: = Vector3(minf(p0.x, p1.x) - absf(n.x) * WALL_T * 0.5, 0.0, minf(p0.y, p1.y) - absf(n.y) * WALL_T * 0.5)
			var hi: = Vector3(maxf(p0.x, p1.x) + absf(n.x) * WALL_T * 0.5, WALL_H, maxf(p0.y, p1.y) + absf(n.y) * WALL_T * 0.5)
			var bx: = AABB(lo, hi - lo)
			var outv: = Vector2(float(sp[2]), 0.0) if absf(d.y) > 0.5 else Vector2(0.0, 1.0)
			var p = P.piece(P_SCRIPT.Role.COURT_WALL, bx, 8.0, P_SCRIPT.Fall.TOPPLE, outv)
			p.part = 1
			p.drop = 0.0
			_begin(p)

			var mask: = 12 if absf(d.x) > 0.5 else 3
			M.box(lo, Vector3(hi.x, 1.1, hi.z), L.rustic, K.RUSTIC, mask)
			M.box(Vector3(lo.x, 1.1, lo.z), hi, L.ashlar, K.STONE, mask)

			M.box(Vector3(lo.x - absf(n.x) * 0.12, WALL_H, lo.z - absf(n.y) * 0.12), 
				Vector3(hi.x + absf(n.x) * 0.12, WALL_H + 0.22, hi.z + absf(n.y) * 0.12), L.ashlar, K.TRIM, mask | 16 | 32)
			if j < np - 1:
				var pc: = p1
				for side: float in [-1.0, 1.0]:
					var off: = Vector2(n.x, n.y) * side * (WALL_T * 0.5 + 0.18)
					var q: = Vector3(pc.x + off.x, 0.0, pc.y + off.y)
					var hw: = Vector3(absf(d.x) * 0.45 + absf(n.x) * 0.18, 0.0, absf(d.y) * 0.45 + absf(n.y) * 0.18)
					M.box(q - hw, q + hw + Vector3(0, WALL_H + 0.5, 0), L.ashlar, K.STONE, 31)
					M.box(q - hw * 1.2 + Vector3(0, WALL_H + 0.5, 0), q + hw * 1.2 + Vector3(0, WALL_H + 0.75, 0), L.ashlar, 
						K.TRIM, 31)
			_begin_broken(p)
			_heap(bx, Vector3(outv.x, 0, outv.y))
			P.ground_box(p, bx, {"dry": Vector3.ZERO})










static var columns_on: = not UserArgs.args.has("--oldparlcourtwall")
const COL_W: = 2.1
const FOOT_H: = 2.2


func _wall_columns(a: Vector2, d: Vector2, n: Vector2, length: float, np: int, outv: Vector2, mask: int) -> void :
	var mm = M
	var axis: = Vector3(d.x, 0.0, d.y)
	var a0: = Vector3(a.x, 0.0, a.y).dot(axis)
	var cols: Array = []
	for j in np:
		var t0: = length * float(j) / float(np)
		var t1: = length * float(j + 1) / float(np)
		var k: = maxi(2, int(round((t1 - t0) / COL_W)))
		for c in k:
			cols.append([lerpf(t0, t1, float(c) / float(k)), lerpf(t0, t1, float(c + 1) / float(k)), j])
	var feet: Array = []
	var tops: Array = []
	for cc: Array in cols:
		var p0: = a + d * float(cc[0])
		var p1: = a + d * float(cc[1])
		var lo: = Vector3(minf(p0.x, p1.x) - absf(n.x) * WALL_T * 0.5, 0.0, minf(p0.y, p1.y) - absf(n.y) * WALL_T * 0.5)
		var hi: = Vector3(maxf(p0.x, p1.x) + absf(n.x) * WALL_T * 0.5, WALL_H + 0.22, maxf(p0.y, p1.y) + absf(n.y) * WALL_T * 0.5)
		var fb: = AABB(lo, Vector3(hi.x - lo.x, FOOT_H, hi.z - lo.z))
		var tb: = AABB(Vector3(lo.x, FOOT_H, lo.z), Vector3(hi.x - lo.x, hi.y - FOOT_H, hi.z - lo.z))
		var foot = P.piece(P_SCRIPT.Role.COURT_WALL, fb, 8.0, P_SCRIPT.Fall.DROP, outv)
		foot.part = 1
		foot.drop = 0.4
		var top = P.piece(P_SCRIPT.Role.COURT_WALL, tb, 7.0, P_SCRIPT.Fall.TOPPLE, outv)
		top.part = 1
		top.drop = FOOT_H + 0.4
		feet.append(foot)
		tops.append(top)
	for i in cols.size():
		var under = feet[i]
		var lft = feet[i - 1] if i > 0 else under
		var rgt = feet[i + 1] if i < cols.size() - 1 else under
		P.held(tops[i], [under, lft, rgt], P_SCRIPT.Rule.ARCH)
	for i in cols.size():
		var j: int = cols[i][2]
		for tier in 2:
			var p = feet[i] if tier == 0 else tops[i]
			_begin(p)
			mm.clip_axis = axis
			mm.clip_alo = a0 + float(cols[i][0])
			mm.clip_ahi = a0 + float(cols[i][1])
			M.clip_lo = - INF if tier == 0 else FOOT_H
			M.clip_hi = FOOT_H if tier == 0 else INF

			for jj in range(maxi(j - 1, 0), mini(j + 2, np)):
				_panel_draw(a, d, n, length, np, jj, mask)
			mm.clip_axis = Vector3.ZERO
			mm.clip_alo = - INF
			mm.clip_ahi = INF
			M.clip_lo = - INF
			M.clip_hi = INF
			_begin_broken(p)
			_col_wreck(p, tier, Vector3(outv.x, 0.0, outv.y))
			_always()
			if tier == 0:
				P.ground_box(p, p.aabb, {"dry": Vector3.ZERO})
			else:
				P.ground_box(p, AABB(p.aabb.position, Vector3(p.aabb.size.x, WALL_H - FOOT_H, p.aabb.size.z)), 
					{"dry": Vector3.ZERO, "walk": false, "slots": false})



func _panel_draw(a: Vector2, d: Vector2, n: Vector2, length: float, np: int, j: int, mask: int) -> void :
	var t0: = length * float(j) / float(np)
	var t1: = length * float(j + 1) / float(np)
	var p0: = a + d * t0
	var p1: = a + d * t1
	var lo: = Vector3(minf(p0.x, p1.x) - absf(n.x) * WALL_T * 0.5, 0.0, minf(p0.y, p1.y) - absf(n.y) * WALL_T * 0.5)
	var hi: = Vector3(maxf(p0.x, p1.x) + absf(n.x) * WALL_T * 0.5, WALL_H, maxf(p0.y, p1.y) + absf(n.y) * WALL_T * 0.5)
	M.box(lo, Vector3(hi.x, 1.1, hi.z), L.rustic, K.RUSTIC, mask)
	M.box(Vector3(lo.x, 1.1, lo.z), hi, L.ashlar, K.STONE, mask)
	M.box(Vector3(lo.x - absf(n.x) * 0.12, WALL_H, lo.z - absf(n.y) * 0.12), 
		Vector3(hi.x + absf(n.x) * 0.12, WALL_H + 0.22, hi.z + absf(n.y) * 0.12), L.ashlar, K.TRIM, mask | 16 | 32)
	if j < np - 1:
		var pc: = p1
		for side: float in [-1.0, 1.0]:
			var off: = Vector2(n.x, n.y) * side * (WALL_T * 0.5 + 0.18)
			var q: = Vector3(pc.x + off.x, 0.0, pc.y + off.y)
			var hw: = Vector3(absf(d.x) * 0.45 + absf(n.x) * 0.18, 0.0, absf(d.y) * 0.45 + absf(n.y) * 0.18)
			M.box(q - hw, q + hw + Vector3(0, WALL_H + 0.5, 0), L.ashlar, K.STONE, 31)
			M.box(q - hw * 1.2 + Vector3(0, WALL_H + 0.5, 0), q + hw * 1.2 + Vector3(0, WALL_H + 0.75, 0), L.ashlar, 
				K.TRIM, 31)




func _col_wreck(p, tier: int, toward: Vector3) -> void :
	var bx: AABB = p.aabb
	var c: = bx.get_center()
	var along: = Vector3(1, 0, 0) if bx.size.x > bx.size.z else Vector3(0, 0, 1)
	var half: = maxf(bx.size.x, bx.size.z) * 0.5
	var across: = Vector3(0, 0, 1) if along.x > 0.5 else Vector3(1, 0, 0)
	var thick: = minf(bx.size.x, bx.size.z)
	if tier == 0:
		var ns: = 3
		for s in ns:
			var u0: = - half + float(s) * half * 2.0 / float(ns) + 0.02
			var u1: = - half + float(s + 1) * half * 2.0 / float(ns) - 0.02
			var h: = _rng.randf_range(0.18, 0.7)
			var q0: = Vector3(c.x, 0.0, c.z) + along * u0 - across * (thick * 0.5 - 0.04 - 0.01 * float(s % 2))
			var q1: = Vector3(c.x, 0.0, c.z) + along * u1 + across * (thick * 0.5 - 0.04)
			M.box(q0.min(q1), q0.max(q1) + Vector3(0, h, 0), L.ashlar, K.CORE, 31)
		var base: = Vector3(c.x, 0.0, c.z) + toward * _rng.randf_range(-0.3, 0.4)
		var ring: = [base - along * (half + 0.3) - toward * 1.6, base + along * (half + 0.3) - toward * 1.6, 
			base + along * (half + 0.3) + toward * 1.8, base - along * (half + 0.3) + toward * 1.8]
		M.pyramid(ring, 0.04, base + Vector3(_rng.randf_range(-0.3, 0.3), 0.75, 0), L.rubble, K.RUBBLE)
	else:
		var base2: = Vector3(c.x, 0.0, c.z) + toward * (1.3 + _rng.randf_range(0.0, 0.8))
		var ring2: = [base2 - along * (half + 0.2) - toward * 1.0, base2 + along * (half + 0.2) - toward * 1.0, 
			base2 + along * (half + 0.2) + toward * 1.4, base2 - along * (half + 0.2) + toward * 1.4]
		M.pyramid(ring2, 0.03, base2 + Vector3(_rng.randf_range(-0.4, 0.4), 0.55, 0), L.rubble, K.RUBBLE)
		for k in 2:
			var basis: = Basis.from_euler(Vector3(_rng.randf_range(-0.6, 0.6), _rng.randf() * TAU, _rng.randf_range(-0.6, 0.6)))
			M.box_turned(base2 + along * _rng.randf_range( - half, half) + toward * _rng.randf_range(-0.6, 1.0) + Vector3(0, 0.25, 0), 
				Vector3(0.6, 0.35, 0.45), basis, L.ashlar, K.STONE)



func _heap(bx: AABB, toward: Vector3) -> void :
	var c: = bx.get_center()
	var along: = Vector3(1, 0, 0) if bx.size.x > bx.size.z else Vector3(0, 0, 1)
	var half: = maxf(bx.size.x, bx.size.z) * 0.5 + 0.3
	var base: = Vector3(c.x, 0.0, c.z) + toward * 0.9
	var ring: = [base - along * half - toward * 1.4, base + along * half - toward * 1.4, base + along * half + toward * 2.2, 
		base - along * half + toward * 2.2]
	M.pyramid(ring, 0.04, base + Vector3(0, 1.1, 0), L.rubble, K.RUBBLE)
	for k in 4:
		var basis: = Basis.from_euler(Vector3(_rng.randf_range(-0.6, 0.6), _rng.randf() * TAU, _rng.randf_range(-0.6, 0.6)))
		M.box_turned(base + along * _rng.randf_range( - half, half) + toward * _rng.randf_range(-0.8, 1.6) + Vector3(0, 0.3, 0), 
			Vector3(0.7, 0.4, 0.5), basis, L.ashlar, K.STONE)
	_always()






func _gate() -> void :
	var z0: = GATE_Z - 0.5 - 0.75
	var z1: = GATE_Z - 0.5 + 0.75
	var bx: = AABB(Vector3( - GATE_HW, 0.0, z0), Vector3(GATE_HW * 2.0, GT_DECK + 1.2, z1 - z0))
	var p = P.piece(P_SCRIPT.Role.GATE, bx, 10.0, P_SCRIPT.Fall.DROP, Vector2(0, 1))
	p.part = 1
	_begin(p)
	var w: = 6.0
	var spring: = 4.2
	var arch: Array = _arch(0.0, w, spring, 0.66, 8)
	for side: float in [-1.0, 1.0]:
		var z: = z1 if side > 0.0 else z0
		var nn: = Vector3(0, 0, side)

		M.wall(Vector3( - GATE_HW, 0, z), Vector3( - w * 0.5, 0, z), 0.0, GT_DECK, nn, L.ashlar, K.STONE)
		M.wall(Vector3(w * 0.5, 0, z), Vector3(GATE_HW, 0, z), 0.0, GT_DECK, nn, L.ashlar, K.STONE)
		for i in arch.size() - 1:
			var a: Vector2 = arch[i]
			var b: Vector2 = arch[i + 1]
			M.quad(Vector3(a.x, a.y, z), Vector3(b.x, b.y, z), Vector3(b.x, GT_DECK, z), Vector3(a.x, GT_DECK, z), nn, 
				Vector2(a.x, a.y), Vector2(b.x, b.y), Vector2(b.x, GT_DECK), Vector2(a.x, GT_DECK), Vector3.RIGHT, L.ashlar, 
				K.STONE)
		M.wall(Vector3( - w * 0.5, 0, z), Vector3( - w * 0.5, 0, z), 0.0, spring, nn, L.ashlar, K.STONE)

	for sx: float in [-1.0, 1.0]:
		M.wall(Vector3(sx * w * 0.5, 0, z0), Vector3(sx * w * 0.5, 0, z1), 0.0, spring, Vector3( - sx, 0, 0), L.ashlar, K.TRIM)
	for i in arch.size() - 1:
		var a: Vector2 = arch[i]
		var b: Vector2 = arch[i + 1]
		var seg: = b - a
		var nn2: = Vector2(seg.y, - seg.x).normalized()
		if nn2.y > 0.0:
			nn2 = - nn2
		M.quad(Vector3(a.x, a.y, z0), Vector3(b.x, b.y, z0), Vector3(b.x, b.y, z1), Vector3(a.x, a.y, z1), 
			Vector3(nn2.x, nn2.y, 0).normalized(), Vector2(0, 0), Vector2(seg.length(), 0), Vector2(seg.length(), 1.5), 
			Vector2(0, 1.5), Vector3.RIGHT, L.ashlar, K.TRIM)

	_crenels(Vector2( - GATE_HW, z1), Vector2(GATE_HW, z1), GT_DECK, Vector3(0, 0, 1), 0.5)
	_crenels(Vector2(GATE_HW, z0), Vector2( - GATE_HW, z0), GT_DECK, Vector3(0, 0, -1), 0.5)
	M.level( - GATE_HW, z0, GATE_HW, z1, GT_DECK, L.floor_stone, K.FLOOR)

	var leaves: Array = []
	for sx: float in [-1.0, 1.0]:
		var hinge: = Vector3(sx * w * 0.5, 0.0, z0 + 0.1)
		var la: = AABB(hinge + Vector3(-1.6, 0.0, -2.9), Vector3(3.2, 3.9, 3.0))
		var lf = P.piece(P_SCRIPT.Role.LEAF, la, 2.2, P_SCRIPT.Fall.DROP, Vector2(sx, -1).normalized())
		lf.part = 1
		P.held(lf, [p], P_SCRIPT.Rule.ANY)
		_begin(lf)
		var ang: = deg_to_rad(105.0 if sx < 0.0 else 70.0)
		var dirv: = Vector3( - sx * cos(ang), 0.0, - sin(ang))
		var leaf_w: = w * 0.5
		var tilt: = 0.0 if sx < 0.0 else 0.08
		for k in 9:
			var f: = (float(k) + 0.5) / 9.0
			var q: = hinge + dirv * leaf_w * f
			M.box(q + Vector3(-0.035, 0.0, -0.035), q + Vector3(0.035, 3.6 - tilt * f * 8.0, 0.035), L.iron, K.IRON, 15 | 16)
		for yy: float in [0.3, 1.8, 3.4]:
			M.beam(hinge + Vector3(0, yy, 0), hinge + dirv * leaf_w + Vector3(0, yy - tilt * 8.0, 0), 0.06, 0.12, L.iron, 
				K.IRON, true)
		leaves.append(lf)
	_begin_broken(p)
	_heap(bx, Vector3(0, 0, 1))

	for sx: float in [-1.0, 1.0]:
		var cb: = AABB(Vector3(minf(sx * GATE_HW, sx * w * 0.5), 0.0, z0), Vector3(GATE_HW - w * 0.5, GT_DECK, z1 - z0))
		P.ground_box(p, cb, {"dry": Vector3.ZERO})
	P.ground_box(p, AABB(Vector3( - w * 0.5, spring + 0.6, z0), Vector3(w, GT_DECK - spring - 0.6, z1 - z0)), 
		{"walk": false, "slots": false, "sight": false})


static func _arch(c: float, w: float, spring: float, k: = 0.78, segs: = 6) -> Array:
	var r: = k * w
	var e: = r - w * 0.5
	var ta: = acos( - e / r)
	var left: Array = []
	for j in segs + 1:
		var th: = lerpf(PI, ta, float(j) / float(segs))
		left.append(Vector2(c + e + r * cos(th), spring + r * sin(th)))
	var out: Array = left.duplicate()
	for j in range(segs - 1, -1, -1):
		var p: Vector2 = left[j]
		out.append(Vector2(2.0 * c - p.x, p.y))
	return out






func _crenels(a: Vector2, b: Vector2, y: float, out: Vector3, t: float, trim: = false, gap: = Vector2.ZERO) -> void :
	var n: = Vector2(out.x, out.z)
	var full: = a.distance_to(b)
	var d: = (b - a) / full
	var s0: = t if trim else 0.0
	var pieces: Array = []
	if gap.y > gap.x:
		pieces.append([s0, gap.x, true, false])
		pieces.append([gap.y, full, false, true])
	else:
		pieces.append([s0, full, not trim, true])
	for pc: Array in pieces:
		var r0: float = pc[0]
		var r1: float = pc[1]
		if r1 - r0 < 0.3:
			continue
		var nm: = maxi(1, int(round((r1 - r0) / 1.6)))
		var unit: = (r1 - r0) / float(nm)
		for k in nm:
			var t0: = r0 + float(k) * unit
			var t1: = t0 + unit
			var lo: = _box_lo(a, d, n, t0, t1, t, y)
			var hi: = _box_hi(a, d, n, t0, t1, t, y + 0.95)
			var mask: = (12 if absf(d.x) > 0.5 else 3) | 16
			if k == 0 and bool(pc[2]):
				mask |= _end_bit(d, true)
			if k == nm - 1 and bool(pc[3]):
				mask |= _end_bit(d, false)
			M.box(lo, hi, L.ashlar, K.TRIM, mask)
			if k % 2 == 0:
				var m0: = t0 + unit * 0.14
				var m1: = t1 - unit * 0.14
				M.box(_box_lo(a, d, n, m0, m1, t, y + 0.95), _box_hi(a, d, n, m0, m1, t, y + 1.85), L.ashlar, K.TRIM, 31)


func _box_lo(a: Vector2, d: Vector2, n: Vector2, t0: float, t1: float, t: float, y: float) -> Vector3:
	var p0: = a + d * t0
	var p1: = a + d * t1
	var q0: = p0 - n * t
	var q1: = p1 - n * t
	return Vector3(minf(minf(p0.x, p1.x), minf(q0.x, q1.x)), y, minf(minf(p0.y, p1.y), minf(q0.y, q1.y)))


func _box_hi(a: Vector2, d: Vector2, n: Vector2, t0: float, t1: float, t: float, y: float) -> Vector3:
	var p0: = a + d * t0
	var p1: = a + d * t1
	var q0: = p0 - n * t
	var q1: = p1 - n * t
	return Vector3(maxf(maxf(p0.x, p1.x), maxf(q0.x, q1.x)), y, maxf(maxf(p0.y, p1.y), maxf(q0.y, q1.y)))



static func _end_bit(d: Vector2, start: bool) -> int:
	if absf(d.x) > 0.5:
		return (2 if d.x > 0.0 else 1) if start else (1 if d.x > 0.0 else 2)
	return (8 if d.y > 0.0 else 4) if start else (4 if d.y > 0.0 else 8)








func _tower(nm: String, c: Vector3, hw: float, deck: float, sx: float, gate: bool):
	var stone: int = L.ashlar
	var t: = 0.75
	var out: = Vector2(sx, 0.4).normalized() if gate else Vector2(sx, 1.0).normalized()
	var lower: = AABB(c + Vector3( - hw, 0.0, - hw), Vector3(hw * 2.0, deck * 0.5, hw * 2.0))
	var upper: = AABB(c + Vector3( - hw, deck * 0.5, - hw), Vector3(hw * 2.0, deck * 0.5, hw * 2.0))
	var p0 = P.piece(P_SCRIPT.Role.TOWER, lower, 14.0, P_SCRIPT.Fall.DROP, out)
	var p1 = P.piece(P_SCRIPT.Role.TOWER, upper, 11.0, P_SCRIPT.Fall.TOPPLE, out)
	var pp = P.piece(P_SCRIPT.Role.PARAPET, AABB(c + Vector3( - hw - 0.5, deck, - hw - 0.5), Vector3(hw * 2.0 + 1.0, 2.0, 
		hw * 2.0 + 1.0)), 4.0, P_SCRIPT.Fall.TOPPLE, out)
	for q in [p0, p1, pp]:
		q.part = 2
	p1.drop = deck * 0.5
	pp.drop = deck
	P.held(p1, [p0], P_SCRIPT.Rule.ANY)
	P.held(pp, [p1], P_SCRIPT.Rule.ANY)

	var door_face: = Vector3(0, 0, -1) if gate else Vector3( - sx, 0, 0)
	var door_c: = c + door_face * hw
	if not gate:
		door_c = c + door_face * hw + Vector3(0, 0, - hw * 0.45)
	var dw: = 1.6
	var dh: = 2.6

	for stage in 2:
		var pc = p0 if stage == 0 else p1
		var y0: = 0.0 if stage == 0 else deck * 0.5
		var y1: = deck * 0.5 if stage == 0 else deck
		_begin(pc)
		for k in 4:
			var a: = PI * 0.5 * float(k)
			var fn: = Vector3(cos(a), 0, sin(a))
			var side: = fn.cross(Vector3.UP)
			var fc: = c + fn * hw
			var is_door: = stage == 0 and fn.dot(door_face) > 0.9
			var lay: int = L.rustic if stage == 0 else stone
			var kind: int = K.RUSTIC if stage == 0 else K.STONE
			var along_c: = 0.0
			if is_door:
				along_c = (door_c - fc).dot(side)
			var hole_w: = dw if is_door else 0.32
			var hole_y0: = 0.0 if is_door else (y0 + 1.1)
			var hole_y1: = dh if is_door else (y0 + 2.3)

			_face_hole(fc, side, fn, hw, y0, y1, along_c, hole_w, hole_y0, hole_y1, lay, kind)

			for sg: float in [-1.0, 1.0]:
				var jp: = fc + side * (along_c + sg * hole_w * 0.5)
				M.quad(jp + Vector3(0, hole_y0, 0), jp - fn * t + Vector3(0, hole_y0, 0), jp - fn * t + Vector3(0, hole_y1, 0), 
					jp + Vector3(0, hole_y1, 0), - side * sg, Vector2(0, hole_y0), Vector2(t, hole_y0), Vector2(t, hole_y1), 
					Vector2(0, hole_y1), fn, stone, K.TRIM)
			var hp: = fc + side * along_c
			M.quad(hp - side * hole_w * 0.5 + Vector3(0, hole_y1, 0), hp + side * hole_w * 0.5 + Vector3(0, hole_y1, 0), 
				hp + side * hole_w * 0.5 - fn * t + Vector3(0, hole_y1, 0), hp - side * hole_w * 0.5 - fn * t + Vector3(0, hole_y1, 0), 
				Vector3.DOWN, Vector2(0, 0), Vector2(hole_w, 0), Vector2(hole_w, t), Vector2(0, t), side, stone, K.TRIM)
			if not is_door:
				M.quad(hp - side * hole_w * 0.5 + Vector3(0, hole_y0, 0), hp + side * hole_w * 0.5 + Vector3(0, hole_y0, 0), 
					hp + side * hole_w * 0.5 - fn * t + Vector3(0, hole_y0, 0), hp - side * hole_w * 0.5 - fn * t + Vector3(0, hole_y0, 0), 
					Vector3.UP, Vector2(0, 0), Vector2(hole_w, 0), Vector2(hole_w, t), Vector2(0, t), side, stone, K.TRIM)

			if stage == 0:
				M.shelter = true
				_face_hole(c + fn * (hw - t), - side, - fn, hw - t, y0, y1, - along_c, hole_w, hole_y0, hole_y1, L.plaster, 
					K.PAINT_PALE)
				M.shelter = false

		var band: = ParlMesh.ring_of(c, (hw + 0.2) * 1.4142, 4, PI / 4.0)
		M.prism(band, y1 - 0.3, y1, stone, K.TRIM, false)
		_begin_broken(pc)
		var heap_c: = c + Vector3(out.x, 0, out.y) * (hw * 0.8 if stage == 1 else 0.0)
		M.pyramid(ParlMesh.ring_of(heap_c, hw * 1.5, 7, _rng.randf() * TAU), 0.04, heap_c + Vector3(0, 1.6 + 0.8 * stage, 0), 
			L.rubble, K.RUBBLE)
		for j in 4:
			var basis: = Basis.from_euler(Vector3(_rng.randf_range(-0.6, 0.6), _rng.randf() * TAU, _rng.randf_range(-0.6, 0.6)))
			M.box_turned(heap_c + Vector3(_rng.randf_range( - hw, hw), 0.5, _rng.randf_range( - hw, hw)), Vector3(0.9, 0.5, 0.6), 
				basis, stone, K.STONE)
		_always()

	_begin(p1)
	M.level(c.x - hw, c.z - hw, c.x + hw, c.z + hw, deck, L.floor_stone, K.FLOOR)
	M.level(c.x - hw + t, c.z - hw + t, c.x + hw - t, c.z + hw - t, deck * 0.5 - 0.02, L.wood_dark, K.CEILING, true)
	_begin(pp)
	var e: = hw + 0.35
	var corners: = [Vector2(c.x - e, c.z - e), Vector2(c.x + e, c.z - e), Vector2(c.x + e, c.z + e), Vector2(c.x - e, c.z + e)]

	var arrive: = _stair_top(c, hw, sx, gate)
	for k in 4:
		var a2: Vector2 = corners[k]
		var b2: Vector2 = corners[(k + 1) % 4]
		var mid: = (a2 + b2) * 0.5
		var outv: = Vector3(mid.x - c.x, 0, mid.y - c.z).normalized()
		var dd: = (b2 - a2).normalized()
		var gap: = Vector2.ZERO
		var off_line: = absf((arrive - a2).dot(Vector2(outv.x, outv.z)))
		if off_line < 1.2:
			var along: = (arrive - a2).dot(dd)
			gap = Vector2(along - STAIR_W * 0.5 - 0.25, along + STAIR_W * 0.5 + 0.25)
		_crenels(a2, b2, deck, outv, 0.55, true, gap)

	for k in 4:
		var a: = PI * 0.5 * float(k)
		var fn: = Vector3(cos(a), 0, sin(a))
		var side: = fn.cross(Vector3.UP)
		var nc: = int(hw * 2.0 / 0.8)
		for j in nc:
			var q: = c + fn * hw + side * ( - hw + (float(j) + 0.5) * hw * 2.0 / float(nc))
			M.box(q + Vector3(-0.16, deck - 0.75, -0.16) + fn * 0.05 - fn * 0.16, q + Vector3(0.16, deck, 0.16) + fn * 0.35, 
				stone, K.TRIM, 31)
	if not gate:
		for k in 4:
			var a: = PI / 4.0 + PI * 0.5 * float(k)
			var dir: = Vector3(cos(a), 0, sin(a))
			if Vector2(dir.x, dir.z).dot(Vector2(sx, 1.0)) < 0.5:
				continue
			var bc: = c + dir * (hw * 1.414 + 0.2)
			M.prism(ParlMesh.ring_of(bc, 0.9, 8, 0.0), deck - 1.6, deck + 1.4, stone, K.STONE, false)
			M.pyramid(ParlMesh.ring_of(bc, 1.0, 8, 0.0), deck - 1.6, bc + Vector3(0, deck - 2.8, 0), stone, K.TRIM)
			M.pyramid(ParlMesh.ring_of(bc, 1.05, 8, 0.0), deck + 1.4, bc + Vector3(0, deck + 3.8, 0), L.slate, K.SLATE)
	_begin_broken(pp)
	M.pyramid(ParlMesh.ring_of(c + Vector3(out.x, 0, out.y) * (hw + 1.5), 1.6, 6, 0.3), 0.04, 
		c + Vector3(out.x, 0, out.y) * (hw + 1.5) + Vector3(0, 0.9, 0), L.rubble, K.RUBBLE)
	_always()


	for k in 4:
		var a: = PI * 0.5 * float(k)
		var fn: = Vector3(cos(a), 0, sin(a))
		var side: = fn.cross(Vector3.UP)
		var fc: = c + fn * (hw - t * 0.5)
		var is_door: = fn.dot(door_face) > 0.9
		var along_c: = (door_c - (c + fn * hw)).dot(side) if is_door else 0.0
		var hole_w: = dw if is_door else 0.32
		var lo_t: = - hw
		var hi_t: = hw
		for seg: Array in [[lo_t, along_c - hole_w * 0.5], [along_c + hole_w * 0.5, hi_t]]:
			var s0: float = seg[0]
			var s1: float = seg[1]
			if s1 - s0 < 0.05:
				continue
			var q0: = fc + side * s0 - fn * t * 0.5
			var q1: = fc + side * s1 + fn * t * 0.5
			P.ground_box(p0, AABB(q0.min(q1), (q1 - q0).abs() + Vector3(0, deck * 0.5, 0)), {"dry": - fn})
		var hc: = fc + side * along_c
		if is_door:
			var q0: = hc - side * hole_w * 0.5 - fn * t * 0.5 + Vector3(0, dh, 0)
			var q1: = hc + side * hole_w * 0.5 + fn * t * 0.5 + Vector3(0, deck * 0.5, 0)
			P.ground_box(p0, AABB(q0.min(q1), (q1 - q0).abs()), {"walk": false, "slots": false, "sight": false})
		else:
			var q0: = hc - side * hole_w * 0.5 - fn * t * 0.5
			var q1: = hc + side * hole_w * 0.5 + fn * t * 0.5 + Vector3(0, 1.1, 0)
			P.ground_box(p0, AABB(q0.min(q1), (q1 - q0).abs()), {"dry": - fn, "window": - fn})
			var h0: = hc - side * hole_w * 0.5 - fn * t * 0.5 + Vector3(0, 2.3, 0)
			var h1: = hc + side * hole_w * 0.5 + fn * t * 0.5 + Vector3(0, deck * 0.5, 0)
			P.ground_box(p0, AABB(h0.min(h1), (h1 - h0).abs()), {"walk": false, "slots": false, "sight": false})
	P.shape(p1, upper)
	P.shape(p1, AABB(c + Vector3( - hw, deck - 0.3, - hw), Vector3(hw * 2.0, 0.3, hw * 2.0)))
	for k in 4:
		var a2: Vector2 = corners[k]
		var b2: Vector2 = corners[(k + 1) % 4]
		var mid: = (a2 + b2) * 0.5
		var dd: = (b2 - a2).normalized()
		var outn: = Vector2(mid.x - c.x, mid.y - c.z).normalized()
		var off_line: = absf((arrive - a2).dot(outn))
		var spans: Array = [[0.0, a2.distance_to(b2)]]
		if off_line < 1.2:
			var along: = (arrive - a2).dot(dd)
			spans = [[0.0, along - STAIR_W * 0.5 - 0.25], [along + STAIR_W * 0.5 + 0.25, a2.distance_to(b2)]]
		for sp: Array in spans:
			var s0: float = sp[0]
			var s1: float = sp[1]
			if s1 - s0 < 0.2:
				continue
			var lo: = _box_lo(a2, dd, outn, s0, s1, 0.55, deck)
			var hi: = _box_hi(a2, dd, outn, s0, s1, 0.55, deck + 1.0)
			P.shape(pp, AABB(lo, hi - lo))

	var stair: = _tower_stair(c, hw, deck, sx, gate)

	return _tower_record(nm, c, hw, deck, t, door_c, door_face, dw, stair, [p0, p1, pp])




func _face_hole(fc: Vector3, side: Vector3, fn: Vector3, hw: float, y0: float, y1: float, along_c: float, hole_w: float, 
		hole_y0: float, hole_y1: float, layer: int, kind: int) -> void :
	var hl: = along_c - hole_w * 0.5
	var hr: = along_c + hole_w * 0.5
	var hy0: = clampf(hole_y0, y0, y1)
	var hy1: = clampf(hole_y1, y0, y1)
	var u0: = fc.dot(side)
	var rects: Array = [[ - hw, hl, y0, y1], [hr, hw, y0, y1]]
	if hy1 > hy0:
		rects.append([hl, hr, y0, hy0])
		rects.append([hl, hr, hy1, y1])
	else:
		rects.append([hl, hr, y0, y1])
	for rc: Array in rects:
		var a: float = rc[0]
		var b: float = rc[1]
		var ya: float = rc[2]
		var yb: float = rc[3]
		if b - a < 0.005 or yb - ya < 0.005:
			continue
		var p0: = fc + side * a + Vector3(0, ya, 0)
		var p1: = fc + side * b + Vector3(0, ya, 0)
		var p2: = fc + side * b + Vector3(0, yb, 0)
		var p3: = fc + side * a + Vector3(0, yb, 0)
		M.quad(p0, p1, p2, p3, fn, Vector2(u0 + a, ya), Vector2(u0 + b, ya), Vector2(u0 + b, yb), Vector2(u0 + a, yb), side, 
			layer, kind)



func _stair_top(c: Vector3, hw: float, sx: float, gate: bool) -> Vector2:
	if gate:
		return Vector2(c.x + sx * hw, GATE_Z - 0.5 - WALL_T * 0.5 - STAIR_W * 0.5)
	return Vector2(sx * (W_X - WALL_T - STAIR_W * 0.5), c.z - hw)





func _tower_stair(c: Vector3, hw: float, deck: float, sx: float, gate: bool) -> PackedVector3Array:
	var stone: int = L.ashlar
	var steps: = int(ceil(deck / STEP_RISE))
	var rise: = deck / float(steps)
	var run: = float(steps) * STEP_GO


	var top: Vector3
	var dirv: Vector3
	var across: Vector3
	if gate:
		top = Vector3(c.x + sx * hw, 0.0, GATE_Z - 0.5 - WALL_T * 0.5 - STAIR_W * 0.5)
		dirv = Vector3(sx, 0, 0)
		across = Vector3(0, 0, -1)
	else:
		top = Vector3(c.x - sx * (WALL_T * 0.5 + STAIR_W * 0.5) - sx * 0.0, 0.0, c.z - hw)
		top.x = sx * (W_X - WALL_T - STAIR_W * 0.5)
		dirv = Vector3(0, 0, -1)
		across = Vector3( - sx, 0, 0)
	_always()
	var hwid: = STAIR_W * 0.5
	for k in steps:
		var f0: = float(k) * STEP_GO
		var f1: = float(k + 1) * STEP_GO
		var y1: = deck - float(k) * rise
		var q0: = top + dirv * f0
		var q1: = top + dirv * f1
		var lo: = (q0 - across * hwid).min(q1 + across * hwid)
		var hi: = (q0 - across * hwid).max(q1 + across * hwid)
		M.level(lo.x, lo.z, hi.x, hi.z, y1, L.floor_stone, K.FLOOR)
		var riser_n: = dirv
		var rp: = q1
		M.shade = 0.68
		M.quad(rp - across * hwid + Vector3(0, y1 - rise, 0), rp + across * hwid + Vector3(0, y1 - rise, 0), 
			rp + across * hwid + Vector3(0, y1, 0), rp - across * hwid + Vector3(0, y1, 0), riser_n, Vector2(0, y1 - rise), 
			Vector2(STAIR_W, y1 - rise), Vector2(STAIR_W, y1), Vector2(0, y1), across, stone, K.TRIM)
		M.shade = 1.0

	var flank_o: = top + across * hwid
	var foot: = top + dirv * run
	var pts: = [flank_o, foot + across * hwid, foot + across * hwid + Vector3(0, rise, 0), flank_o + Vector3(0, deck, 0)]
	M.poly(pts, across, dirv, Vector3.UP, stone, K.STONE)





	if solid_stairs:
		var wall_side: = top - across * (hwid - 0.03)
		for k in steps:
			var f0: = float(k) * STEP_GO
			var f1: = float(k + 1) * STEP_GO
			var y1: = deck - float(k) * rise
			var q0: = wall_side + dirv * f0
			var q1: = wall_side + dirv * f1
			M.quad(q0, q1, q1 + Vector3(0, y1, 0), q0 + Vector3(0, y1, 0), - across, Vector2(f0, 0.0), Vector2(f1, 0.0), 
				Vector2(f1, y1), Vector2(f0, y1), dirv, stone, K.STONE)
		var top_end: = top + dirv * 0.03
		M.quad(top_end - across * hwid, top_end + across * hwid, top_end + across * hwid + Vector3(0, deck, 0), 
			top_end - across * hwid + Vector3(0, deck, 0), - dirv, Vector2(0.0, 0.0), Vector2(STAIR_W, 0.0), 
			Vector2(STAIR_W, deck), Vector2(0.0, deck), across, stone, K.STONE)
	var ch_a: = flank_o + across * 0.12 + Vector3(0, deck + 0.9, 0)
	var ch_b: = foot + across * (hwid + 0.12) + Vector3(0, rise + 0.9, 0)
	M.beam(ch_a - Vector3(0, 0.45, 0), ch_b - Vector3(0, 0.45, 0), 0.3, 0.9, stone, K.TRIM, true)

	var length: = sqrt(run * run + deck * deck)
	var mid: = top + dirv * run * 0.5 + Vector3(0, deck * 0.5, 0)
	var slope_dir: = ( - dirv * run + Vector3(0, deck, 0)).normalized()
	var side: = across
	var up: = slope_dir.cross(side).normalized()
	if up.y < 0.0:
		up = - up
		side = - side
	var basis: = Basis(side, up, slope_dir)
	P.shape(null, AABB(mid - up * 0.2 - Vector3(STAIR_W * 0.5, 0.2, length * 0.5), Vector3(STAIR_W, 0.4, length)), null, 
		basis)

	var g0: = (top - across * hwid).min(foot + across * hwid)
	var g1: = (top - across * hwid).max(foot + across * hwid)
	P.ground_box(null, AABB(Vector3(g0.x, 0.0, g0.z), Vector3(g1.x - g0.x, 1.2, g1.z - g0.z) + Vector3(0, 0, 0)), 
		{"phantom": true, "walk": true})
	var foot_pt: = foot + dirv * 1.0
	var head: = top - dirv * 1.2 + Vector3(0, deck, 0)
	return PackedVector3Array([P.wp(foot_pt), P.wp(foot + dirv * 0.05), P.wp(top + Vector3(0, deck, 0) - dirv * 0.05), 
		P.wp(head)])


func _tower_record(nm: String, c: Vector3, hw: float, deck: float, t: float, door_c: Vector3, door_face: Vector3, 
		dw: float, stair: PackedVector3Array, pcs: Array):
	var b: = BuildingGen.Building.new()
	var lo: Vector3 = P.wp(c + Vector3( - hw, 0, - hw))
	var hi: Vector3 = P.wp(c + Vector3(hw, 0, hw))
	b.rect = Rect2(Vector2(minf(lo.x, hi.x), minf(lo.z, hi.z)), Vector2(absf(hi.x - lo.x), absf(hi.z - lo.z)))
	b.centre = P.wp(c)
	b.wings.append(b.rect)
	b.wing_h = PackedFloat32Array([deck])
	b.has_upper = true
	b.upper_y = P.wp(Vector3(0, deck, 0)).y
	b.upper_rect = b.rect
	b.stair_foot = stair[0]
	b.stair_head = stair[3]
	b.stair_line = stair
	b.wall_col = Color(0.74, 0.7, 0.62)
	b.set_meta("parliament", P)
	b.set_meta("parl_tower", nm)
	b.set_meta("parl_pieces", pcs)
	var room: = BuildingGen.Room.new()
	var ri: Vector3 = P.wp(c + Vector3( - hw + t, 0, - hw + t))
	var rj: Vector3 = P.wp(c + Vector3(hw - t, 0, hw - t))
	room.rect = Rect2(Vector2(minf(ri.x, rj.x), minf(ri.z, rj.z)), Vector2(absf(rj.x - ri.x), absf(rj.z - ri.z)))
	room.centre = P.wp(c)
	b.rooms.append(room)
	var op: = BuildingGen.Opening.new()
	op.pos = P.wp(Vector3(door_c.x, 0.0, door_c.z))
	op.normal = P.wdir(door_face)
	op.exterior = true
	op.is_door = true
	op.wall_h = deck
	b.doors.append(op)
	b.openings.append(op)
	room.doors.append(op)

	var slots: Array = []
	var e: = hw - 0.25
	for k in 4:
		var a: = PI * 0.5 * float(k)
		var fn: = Vector3(cos(a), 0, sin(a))
		var side: = fn.cross(Vector3.UP)
		var n_pl: = maxi(2, int(hw * 2.0 / 1.6))
		for j in n_pl:
			var along: = - hw + 0.8 + (float(j)) * (hw * 2.0 - 1.6) / float(maxi(n_pl - 1, 1))
			var pos: = c + fn * (e - CoverSystem.STANDOFF) + side * along + Vector3(0, deck, 0)
			var cp: = CoverPoint.new()
			cp.position = P.wp(pos)
			cp.normal = P.wdir( - fn)
			cp.kind = CoverPoint.Kind.LOW
			cp.upper = true
			cp.access = stair[0]
			cp.climb = deck * 1.6
			cp.half_width = 0.6
			var lip: Vector3 = P.wp(c + fn * (hw + 0.1) + side * along + Vector3(0, deck + 0.95, 0))
			cp.brace_at = lip
			cp.mount_at = lip
			cp.set_mass_slab(lip)
			slots.append(cp)
	b.upper_slots = slots
	P.towers.append(b)
	for q in pcs:
		q.set_meta("tower", b)
	P.set_meta("tower_" + nm, b)
	return b






func _dressing() -> void :
	var stone: int = L.ashlar
	var foot_z: float = P.get_meta("stair_foot_z", 16.2)


	var c: = Vector3(0.0, 0.0, FLAG_Z)
	for deg: float in [0.0, 45.0, 135.0, 180.0, 225.0, 315.0]:
		var th: = deg_to_rad(deg)
		var rad: = Vector3(cos(th), 0.0, sin(th))
		_lamp(c + rad * (FLAG_R + 0.9), atan2( - rad.x, rad.z))
	for sx: float in [-1.0, 1.0]:
		for lz: float in [21.0, 27.0]:
			_lamp(Vector3(sx * (STAIR_ROAD_HW + KERB_W + 0.6), 0.0, lz), 0.0)
		_lamp(Vector3(sx * (GATE_ROAD_HW + KERB_W + 0.6), 0.0, 58.0), 0.0)


	var fore: float = P.get_meta("forecourt_m", 0.0)
	if fore > 0.0:
		var fz: = GATE_ROAD_END + 6.0
		while fz < GATE_ROAD_END + fore - 2.0:
			for sx: float in [-1.0, 1.0]:
				_lamp(Vector3(sx * (GATE_ROAD_HW + KERB_W + 0.9), 0.0, fz), 0.0)
			fz += 10.0


	for deg: float in [20.0, 56.0, 124.0, 160.0, 200.0, 228.0, 312.0, 340.0]:
		var th: = deg_to_rad(deg)
		_bench(c + Vector3(cos(th), 0.0, sin(th)) * (FLAG_R - 1.15), th)





	_always()





func _lamp(q: Vector3, turn: float) -> void :
	var d: = Vector3(cos(turn), 0.0, sin(turn))
	var a: = AABB(q + Vector3(-0.85, 0.0, -0.85), Vector3(1.7, 4.85, 1.7))
	var p = P.piece(P_SCRIPT.Role.STATUE, a, 1.4, P_SCRIPT.Fall.TOPPLE, Vector2( - d.z, d.x))
	p.part = 1
	_begin(p)
	M.prism(ParlMesh.ring_of(q, 0.31, 8, PI / 8.0), 0.0, 0.4, L.rustic, K.RUSTIC, true)
	M.prism(ParlMesh.ring_of(q, 0.22, 8, PI / 8.0), 0.4, 0.62, L.iron, K.IRON, true)
	M.prism(ParlMesh.ring_of(q, 0.11, 12, 0.0), 0.62, 2.3, L.iron, K.IRON, true)
	M.prism(ParlMesh.ring_of(q, 0.085, 12, 0.0), 2.3, 3.86, L.iron, K.IRON, false)
	M.prism(ParlMesh.ring_of(q, 0.14, 8, 0.0), 3.8, 3.92, L.iron, K.IRON, true)
	var e0: = q + d * 0.62 + Vector3(0.0, 3.97, 0.0)
	var e1: = q - d * 0.62 + Vector3(0.0, 3.97, 0.0)
	M.beam(e0, e1, 0.07, 0.07, L.iron, K.IRON, true)
	for e: Vector3 in [e0, e1]:
		var base: = Vector3(e.x, 0.0, e.z)
		M.prism(ParlMesh.ring_of(base, 0.09, 6, 0.0), 3.99, 4.07, L.iron, K.IRON, true)
		M.prism(ParlMesh.ring_of(base, 0.16, 6, PI / 6.0), 4.07, 4.48, L.slate, K.GLASS, false)
		M.pyramid(ParlMesh.ring_of(base, 0.21, 6, PI / 6.0), 4.48, base + Vector3(0.0, 4.7, 0.0), L.iron, K.IRON)
		M.prism(ParlMesh.ring_of(base, 0.025, 4, 0.0), 4.7, 4.8, L.iron, K.IRON, true)
	M.pyramid(ParlMesh.ring_of(q, 0.07, 6, 0.0), 3.92, q + Vector3(0.0, 4.35, 0.0), L.iron, K.IRON)
	P.ground_box(p, AABB(q + Vector3(-0.3, 0.0, -0.3), Vector3(0.6, 4.0, 0.6)), {"slots": false})





func _bench(q: Vector3, th: float) -> void :
	var fwd: = - Vector3(cos(th), 0.0, sin(th))
	var along: = Vector3( - sin(th), 0.0, cos(th))
	var b: = Basis(along, Vector3.UP, fwd)
	var y0: = CIRCLE_Y
	var at: = func(x: float, yy: float, z: float) -> Vector3: return q + along * x + Vector3.UP * (y0 + yy) + fwd * z
	var ex: = absf(along.x) * 0.92 + absf(fwd.x) * 0.34
	var ez: = absf(along.z) * 0.92 + absf(fwd.z) * 0.34
	var a: = AABB(Vector3(q.x - ex, y0, q.z - ez), Vector3(ex * 2.0, 0.88, ez * 2.0))
	var p = P.piece(P_SCRIPT.Role.FURN, a, 2.0, P_SCRIPT.Fall.BURST, Vector2(fwd.x, fwd.z))
	p.part = 1
	_begin(p)
	for z: float in [0.17, 0.07, -0.03, -0.13]:
		M.box_turned(at.call(0.0, 0.435, z), Vector3(1.7, 0.035, 0.085), b, L.wood, K.WOOD)
	var lean: = b * Basis(Vector3.RIGHT, deg_to_rad(-12.0))
	for k in 3:
		M.box_turned(at.call(0.0, 0.56 + 0.11 * float(k), -0.2 - 0.024 * float(k)), Vector3(1.7, 0.085, 0.03), lean, L.wood, 
			K.WOOD)
	for sx: float in [-0.8, 0.8]:
		M.box_turned(at.call(sx, 0.21, 0.19), Vector3(0.05, 0.42, 0.05), b, L.iron, K.IRON)
		M.box_turned(at.call(sx, 0.43, -0.22), Vector3(0.05, 0.86, 0.05), lean, L.iron, K.IRON)
		M.box_turned(at.call(sx, 0.4, -0.01), Vector3(0.05, 0.05, 0.42), b, L.iron, K.IRON)
		M.box_turned(at.call(sx, 0.62, 0.0), Vector3(0.05, 0.04, 0.48), b, L.iron, K.IRON)
	P.ground_box(p, a, {"sight": false})









const CARS: = [
	[Vector3(16.5, 0.0, 10.0), false, 0], [Vector3(19.4, 0.0, 10.6), false, 1], 
]




func _car_places() -> Array:
	var out: Array = CARS.duplicate()
	var rng: = RandomNumberGenerator.new()
	rng.seed = int(P.seed_v) * 131 + 17
	for sx: float in [-1.0, 1.0]:
		var bays: Array = range(BAY_N)
		for i in range(bays.size() - 1, 0, -1):
			var j: = rng.randi_range(0, i)
			var t = bays[i]
			bays[i] = bays[j]
			bays[j] = t
		for k in mini(BAY_CARS, BAY_N):
			var z: = BAY_Z0 + (float(bays[k]) + 0.5) * BAY_W
			out.append([Vector3(sx * (W_X - WALL_T - 2.75), 0.0, z), true, rng.randi_range(0, 2)])
	return out


func park_cars() -> int:
	var arena = P.arena
	if arena == null or not is_instance_valid(arena):
		return 0
	var props = arena.get("props")
	if props == null:
		return 0
	var ax: Vector3 = P.wdir(Vector3.RIGHT)
	if absf(ax.x) < 0.999 and absf(ax.z) < 0.999:
		return 0
	var spots: Array = []
	for s: Array in _car_places():
		var w: Vector3 = P.wp(s[0])
		var along_w: Vector3 = P.wdir(Vector3.RIGHT if bool(s[1]) else Vector3.BACK)
		spots.append([Vector2(w.x, w.z), absf(along_w.x) > 0.5, _rng.randf() < 0.5, int(s[2])])
	if UserArgs.args.has("--parlwhat"):
		for sp: Array in spots:
			print("[parlwhat] car spot %s (frame %s)" % [str(sp[0]), str(P.lp(Vector3((sp[0] as Vector2).x, 0.0, (sp[0] as Vector2).y)).snapped(Vector3(0.1, 0.1, 0.1)))])
	return CityCars.park_spots(props, arena, spots, int(P.seed_v) * 31 + 7)




func _commit() -> void :
	var mat: = ParlTiles.material(P.style)
	var mesh: = M.commit(0)
	if mesh == null:
		return
	var mi: = MeshInstance3D.new()
	mi.name = "ParlCourt"
	mi.mesh = mesh
	mi.material_override = mat
	mi.set_instance_shader_parameter("parl_row", float(P.row))
	mi.set_instance_shader_parameter("parl_tint", Color(1.0, 0.99, 0.96))
	P.add_child(mi)
	P.part_meshes.append(mi)
	P.vertex_count += M.vertex_count()

	var mm = M
	var rm: ArrayMesh = mm.commit_rubble() if mm.get("shatter") != null else null
	if rm != null:
		var ri: = MeshInstance3D.new()
		ri.name = "ParlCourtRubble"
		ri.mesh = rm
		ri.material_override = mat
		ri.set_instance_shader_parameter("parl_row", float(P.row))
		ri.set_instance_shader_parameter("parl_tint", Color(1.0, 0.99, 0.96))
		ri.set_meta("part", 1)
		ri.visible = false
		ri.custom_aabb = rm.get_aabb().grow(14.0)
		P.add_child(ri)
		P.rubble.append(ri)
		P.rubble_verts += mm.rubble_count()
