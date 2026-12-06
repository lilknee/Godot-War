class_name ParlBuild
extends RefCounted
























const K: = ParlMesh.Kind
const P_SCRIPT: = preload("res://scripts/world/parliament.gd")

const P_ROUTE: = preload("res://scripts/ai/parl_route.gd")

const HL: = 48.0
const D: = 30.0
const T: = 1.1
const TI: = 0.7
const TP: = 0.5
const Y2: = 5.6
const SLAB: = 0.45
const EAVE: = 13.0
const PAR_H: = 1.3


const TIERS: = [0.0, 2.4, 5.6, 8.8, 13.0]
const BAY: = 4.0
const Z_HF: = -8.45
const Z_HB: = -21.55
const RZ: = -15.0
const RR: = 8.2
const DRUM_TOP: = 23.0
const DOME_TOP: = 35.0
const LANTERN_TOP: = 39.0
const SPIRE_TOP: = 47.5
const ROOF_PITCH: = 36.0

const STAIR_HW: = 8.0
const PAV_Z: = 5.0
const STEPS: = 35
const GOING: = 0.32


const IS_X0: = 19.0
const IS_X1: = 30.2
const IS_Z0: = -16.2
const IS_Z1: = -13.8
const IS_STEPS: = 35


const TOUGH_WALL: = 7.0
const TOUGH_UP: = 8.0
const TOUGH_BUTT: = 11.0
const TOUGH_IWALL: = 5.0
const TOUGH_IPIER: = 14.0
const TOUGH_ROTUNDA: = 22.0

var P = null
var M: ParlMesh = null
var L: = {}
var sentinel = null

var runs: = {}

var bearing1: Array = []


var _iwall_low: = {}

var floors: Array = []
var _rng: = RandomNumberGenerator.new()


static var solid_stairs: = not UserArgs.args.has("--oldparlstair")


class Run:
	var name: = ""
	var a: = Vector2.ZERO
	var d: = Vector2.ZERO
	var n: = Vector2.ZERO
	var length: = 0.0
	var bays: = 1
	var bw: = 4.0
	var t: = 1.1

	var ops: Array = [[], []]

	var tiers: Array = [[], [], [], []]
	var wins: Array = [[], []]
	var buts: Array = [[], []]
	var paras: Array = []

	var podium: = false

	var storeys: = 2
	var plain: = false
	var no_parapet: = false
	var paint: = 3

	func pt(t_: float, off: float, y: float) -> Vector3:
		return Vector3(a.x + d.x * t_ + n.x * off, y, a.y + d.y * t_ + n.y * off)

	func nv() -> Vector3:
		return Vector3(n.x, 0.0, n.y)

	func dv() -> Vector3:
		return Vector3(d.x, 0.0, d.y)

	func u_at(t_: float) -> float:
		return a.dot(d) + t_


func _init(parl) -> void :
	P = parl
	_rng.seed = parl.seed_v * 7 + 11
	for nm in ["ashlar", "rustic", "floor_stone", "plaster", "plaster_off", "copper", "roof_tile", "slate", "wood", 
			"wood_dark", "rubble", "debris", "iron"]:
		L[nm] = ParlTiles.layer(nm)


func make() -> void :
	var t: = Time.get_ticks_usec()
	var times: = {}
	var lap: = func(nm: String) -> void :
		var now: = Time.get_ticks_usec()
		times[nm] = int((now - t) / 1000)
		t = now
	M = ParlMesh.new(PackedFloat32Array(P_SCRIPT.CUTS))

	M.set_chunks( - HL - 2.0, HL + 2.0, 6)




	var mm = M
	if "shatter" in mm and "rubble" in P:
		mm.shatter = load("res://scripts/world/parl_shatter.gd").new(P, M, L)

	sentinel = P.piece(P_SCRIPT.Role.WALL, AABB(Vector3(0, -1000, 0), Vector3(0.1, 0.1, 0.1)), 1000000000.0, P_SCRIPT.Fall.NONE)
	_plan_runs()
	for nm: String in runs:
		_raise_run(runs[nm])
	lap.call("walls")
	_corner_turrets()
	_inner_walls()
	_rotunda()
	lap.call("inside")
	_floors()
	_thresholds()
	_inner_stair()
	_tie_upper()
	_roofs()
	lap.call("floors_roofs")
	_drum_and_dome()
	lap.call("dome")
	_loggia()
	_flank_towers()
	_grand_stair()
	_ground_floor()
	_furnish()
	lap.call("front_things")
	_commit()
	lap.call("commit")
	_record()
	P.set_meta("build_ms", times)




func _run(nm: String, a: Vector2, b: Vector2, n: Vector2, bays: int) -> Run:
	var r: = Run.new()
	r.name = nm
	r.a = a
	r.d = (b - a).normalized()
	r.n = n
	r.length = a.distance_to(b)
	r.bays = bays
	r.bw = r.length / float(bays)
	r.t = T
	for s in 2:
		var ops: Array = []
		for i in bays:
			ops.append({})
		r.ops[s] = ops
	runs[nm] = r
	return r



func _op(r: Run, s: int, i: int, kind: String, w: = 0.0) -> void :
	var c: = (float(i) + 0.5) * r.bw
	var o: = {"c": c, "kind": kind, "glass": true, "lights": 1}
	match kind:
		"win1":
			o["w"] = 1.7
			o["sill"] = 1.05
			o["spring"] = 3.3
		"win2":
			o["w"] = 2.0
			o["sill"] = Y2 + 1.0
			o["spring"] = 10.0
			o["lights"] = 2
		"door1":
			o["w"] = 2.8
			o["sill"] = 0.0
			o["spring"] = 3.1
			o["glass"] = false
		"door2":
			o["w"] = 3.0
			o["sill"] = Y2
			o["spring"] = Y2 + 3.4
			o["glass"] = false
	if w > 0.0:
		o["w"] = w
	o["arch"] = _arch(float(o.c), float(o.w), float(o.spring))
	o["apex"] = (o.arch[o.arch.size() / 2] as Vector2).y
	r.ops[s][i] = o


func _plan_runs() -> void :

	var fl: = _run("front_l", Vector2( - HL, 0.0), Vector2(-12.0, 0.0), Vector2(0, 1), 9)
	var fr: = _run("front_r", Vector2(12.0, 0.0), Vector2(HL, 0.0), Vector2(0, 1), 9)
	for r: Run in [fl, fr]:
		for i in r.bays:
			if (r == fl and i == 0) or (r == fr and i == r.bays - 1):
				continue
			_op(r, 0, i, "win1")
			_op(r, 1, i, "win2")
	_op(fr, 0, 0, "door1")

	var pf: = _run("pav_front", Vector2(-12.0, PAV_Z), Vector2(12.0, PAV_Z), Vector2(0, 1), 6)
	pf.podium = true
	pf.no_parapet = true
	pf.plain = true
	pf.storeys = 1
	var pl: = _run("pav_l", Vector2(-12.0, 0.0), Vector2(-12.0, PAV_Z), Vector2(-1, 0), 1)
	var pr: = _run("pav_r", Vector2(12.0, PAV_Z), Vector2(12.0, 0.0), Vector2(1, 0), 1)
	for r: Run in [pl, pr]:
		r.podium = true
		r.plain = true
		r.no_parapet = true
		r.storeys = 1

	var bk: = _run("back", Vector2(HL, - D), Vector2( - HL, - D), Vector2(0, -1), 24)
	for i in range(1, bk.bays - 1):
		_op(bk, 0, i, "win1")
		_op(bk, 1, i, "win2")

	var er: = _run("end_r", Vector2(HL, 0.0), Vector2(HL, - D), Vector2(1, 0), 7)
	var el: = _run("end_l", Vector2( - HL, - D), Vector2( - HL, 0.0), Vector2(-1, 0), 7)
	for r: Run in [er, el]:
		for i in range(1, r.bays - 1):
			_op(r, 0, i, "win1")
			_op(r, 1, i, "win2")
		r.paint = 4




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




func _raise_run(r: Run) -> void :
	var nb: = r.bays
	for k in 4:
		r.tiers[k] = []
		r.tiers[k].resize(nb)
	for s in 2:
		r.wins[s] = []
		r.wins[s].resize(nb)
		r.buts[s] = []
		r.buts[s].resize(nb + 1)
	r.paras.resize(nb)
	var out: = Vector2(r.n.x, r.n.y)

	var nk: = r.storeys * 2
	for k in nk:
		var y0: float = TIERS[k]
		var y1: float = TIERS[k + 1]
		for i in nb:
			var a: = _run_box(r, i * r.bw, (i + 1) * r.bw, - r.t, 0.0, y0, y1)
			var tough: = TOUGH_WALL if k == 0 else TOUGH_UP
			if r.podium and k < 2:
				tough *= 1.6
			var how: int = P_SCRIPT.Fall.DROP if k < 2 else P_SCRIPT.Fall.TOPPLE
			var p = P.piece(P_SCRIPT.Role.WALL, a, tough, how, out)
			p.storey = k / 2
			p.tier = k
			p.drop = y0 + 0.4
			r.tiers[k][i] = p
	for k in range(1, nk):
		for i in nb:
			var under = r.tiers[k - 1][i]
			var lft = r.tiers[k - 1][i - 1] if i > 0 else sentinel
			var rgt = r.tiers[k - 1][i + 1] if i < nb - 1 else sentinel
			P.held(r.tiers[k][i], [under, lft, rgt], P_SCRIPT.Rule.ARCH)

	for s in r.storeys:
		for i in nb:
			var o: Dictionary = r.ops[s][i]
			if o.is_empty():
				continue
			var hl: = float(o.c) - float(o.w) * 0.5
			var hr: = float(o.c) + float(o.w) * 0.5
			var a: = _run_box(r, hl, hr, - r.t * 0.6, -0.2, float(o.sill), float(o.apex))
			var role: int = P_SCRIPT.Role.WINDOW if bool(o.glass) else P_SCRIPT.Role.DOOR
			var wp = P.piece(role, a, 1.2 if bool(o.glass) else 0.9, P_SCRIPT.Fall.BURST, out)
			P.held(wp, [r.tiers[s * 2][i], r.tiers[s * 2 + 1][i]], P_SCRIPT.Rule.ANY)
			r.wins[s][i] = wp


	if not r.plain:
		for j in range(1, nb):
			var t: = j * r.bw
			var b0 = P.piece(P_SCRIPT.Role.BUTTRESS, _run_box(r, t - 0.5, t + 0.5, 0.0, 0.75, 0.0, Y2), 
				TOUGH_BUTT, P_SCRIPT.Fall.DROP, out)
			P.held(b0, [r.tiers[1][j - 1], r.tiers[1][j]], P_SCRIPT.Rule.ALL)
			r.buts[0][j] = b0


			P.ground_box(b0, b0.aabb, {})
			if r.podium:
				continue
			var b1 = P.piece(P_SCRIPT.Role.BUTTRESS, _run_box(r, t - 0.42, t + 0.42, 0.0, 0.5, Y2, EAVE), 
				TOUGH_BUTT, P_SCRIPT.Fall.TOPPLE, out)
			P.held(b1, [b0], P_SCRIPT.Rule.ANY)
			b1.drop = Y2
			r.buts[1][j] = b1
	if not r.no_parapet and r.storeys == 2:
		for i in nb:
			var pp = P.piece(P_SCRIPT.Role.PARAPET, _run_box(r, i * r.bw, (i + 1) * r.bw, -0.5, 0.1, EAVE, 
				EAVE + PAR_H + 0.2), 3.0, P_SCRIPT.Fall.TOPPLE, out)
			P.held(pp, [r.tiers[3][i]], P_SCRIPT.Rule.ANY)
			pp.drop = EAVE
			r.paras[i] = pp

	for k in nk:
		var s: = k / 2
		for i in nb:
			var p = r.tiers[k][i]
			_begin(p)
			M.clip_lo = TIERS[k]
			M.clip_hi = TIERS[k + 1]
			_draw_bay(r, s, i)
			M.clip_lo = - INF
			M.clip_hi = INF
			_wreck_tier(r, k, i, p)
			_ground_tier(r, k, i, p)
			_body_tier(r, k, i, p)
	for s in r.storeys:
		for i in nb:
			var wp = r.wins[s][i]
			if wp != null:
				_begin(wp)
				_draw_window(r, r.ops[s][i])

	if r.storeys == 2 and not r.podium:
		for i in nb:
			var o: Dictionary = r.ops[1][i]
			if o.is_empty() or not bool(o.glass):
				continue
			for sg: float in [-0.45, 0.45]:
				var t: = float(o.c) + sg
				var inward: = - r.nv()
				var pos: = r.pt(t, - r.t - CoverSystem.STANDOFF, Y2)
				var lip: = r.pt(t, - r.t + 0.05, float(o.sill))
				var cp: = _upper_slot(pos, inward, CoverPoint.Kind.LOW, lip)
				cp.half_width = float(o.w) * 0.25
				cp.window = true
				r.tiers[2][i].slots.append(cp)
	for j in range(1, nb):
		for s in r.storeys:
			var b = r.buts[s][j]
			if b != null:
				_begin(b)
				_draw_buttress(r, j * r.bw, s)
				_wreck_lump(b, 0.8)
				P.shape(b, b.aabb)
		if r.buts[1][j] != null and not r.no_parapet:
			var pin = P.piece(P_SCRIPT.Role.PINNACLE, _run_box(r, j * r.bw - 0.32, j * r.bw + 0.32, -0.12, 0.52, 
				EAVE, EAVE + 4.8), 2.0, P_SCRIPT.Fall.TOPPLE, out)
			P.held(pin, [r.buts[1][j]], P_SCRIPT.Rule.ANY)
			pin.drop = EAVE
			_begin(pin)
			_draw_pinnacle(r.pt(j * r.bw, 0.2, EAVE), r.dv(), r.nv(), 0.62, 4.8)
	for i in nb:
		var pp = r.paras[i]
		if pp != null:
			_begin(pp)
			_draw_parapet(r, i * r.bw, (i + 1) * r.bw)
			P.shape(pp, pp.aabb)
	if r.podium:
		for k in 2:
			for i in nb:
				bearing1.append(r.tiers[k][i])
	else:
		for i in nb:
			bearing1.append(r.tiers[1][i])




func _run_box(r: Run, t0: float, t1: float, o0: float, o1: float, y0: float, y1: float) -> AABB:
	var a: = r.pt(t0, o0, y0)
	var b: = r.pt(t1, o1, y1)
	return AABB(a.min(b), (b - a).abs())


func _begin(p) -> void :
	M.piece(p.id, P_SCRIPT.hinge_of(p), ParlMesh.WHOLE)
	M.shade = 1.0


func _begin_broken(p) -> void :
	M.piece(p.id, P_SCRIPT.hinge_of(p), ParlMesh.BROKEN)



func _rect(r: Run, t0: float, t1: float, y0: float, y1: float, off: float, fn: Vector3, layer: int, kind: int) -> void :
	if t1 - t0 < 0.001 or y1 - y0 < 0.001:
		return
	var a: = r.pt(t0, off, y0)
	var b: = r.pt(t1, off, y0)
	var c: = r.pt(t1, off, y1)
	var d: = r.pt(t0, off, y1)
	M.quad(a, b, c, d, fn, Vector2(r.u_at(t0), y0), Vector2(r.u_at(t1), y0), Vector2(r.u_at(t1), y1), 
		Vector2(r.u_at(t0), y1), r.dv(), layer, kind)



func _holed(r: Run, t0: float, t1: float, y0: float, y1: float, off: float, fn: Vector3, o: Dictionary, layer: int, 
		kind: int) -> void :
	if o.is_empty():
		_rect(r, t0, t1, y0, y1, off, fn, layer, kind)
		return
	var hl: = float(o.c) - float(o.w) * 0.5
	var hr: = float(o.c) + float(o.w) * 0.5
	_rect(r, t0, hl, y0, y1, off, fn, layer, kind)
	_rect(r, hr, t1, y0, y1, off, fn, layer, kind)
	if float(o.sill) > y0:
		_rect(r, hl, hr, y0, minf(float(o.sill), y1), off, fn, layer, kind)
	var pts: Array = o.arch
	for i in pts.size() - 1:
		var p: Vector2 = pts[i]
		var q: Vector2 = pts[i + 1]
		var py: = minf(p.y, y1)
		var qy: = minf(q.y, y1)
		if py >= y1 - 0.001 and qy >= y1 - 0.001:
			continue
		var a: = r.pt(p.x, off, py)
		var b: = r.pt(q.x, off, qy)
		var c: = r.pt(q.x, off, y1)
		var d: = r.pt(p.x, off, y1)
		M.quad(a, b, c, d, fn, Vector2(r.u_at(p.x), py), Vector2(r.u_at(q.x), qy), Vector2(r.u_at(q.x), y1), 
			Vector2(r.u_at(p.x), y1), r.dv(), layer, kind)



func _reveal(r: Run, o: Dictionary, o0: float, o1: float, layer: int, kind: int) -> void :
	var hl: = float(o.c) - float(o.w) * 0.5
	var hr: = float(o.c) + float(o.w) * 0.5
	var sill: = float(o.sill)
	var spring: = float(o.spring)
	var dvec: = r.dv()

	_jamb(r, hl, sill, spring, o0, o1, dvec, layer, kind)
	_jamb(r, hr, sill, spring, o0, o1, - dvec, layer, kind)
	if sill > 0.01:
		var a: = r.pt(hl, o0, sill)
		var b: = r.pt(hr, o0, sill)
		var c: = r.pt(hr, o1, sill)
		var d: = r.pt(hl, o1, sill)
		M.quad(a, b, c, d, Vector3.UP, Vector2(r.u_at(hl), o0), Vector2(r.u_at(hr), o0), Vector2(r.u_at(hr), o1), 
			Vector2(r.u_at(hl), o1), dvec, layer, kind)
	var pts: Array = o.arch
	for i in pts.size() - 1:
		var p: Vector2 = pts[i]
		var q: Vector2 = pts[i + 1]
		var seg: = (q - p)

		var nn2: = Vector2(seg.y, - seg.x).normalized()
		if nn2.y > 0.0:
			nn2 = - nn2
		var nn: = dvec * nn2.x + Vector3(0.0, nn2.y, 0.0)
		var a: = r.pt(p.x, o0, p.y)
		var b: = r.pt(q.x, o0, q.y)
		var c: = r.pt(q.x, o1, q.y)
		var d: = r.pt(p.x, o1, p.y)
		var la: = seg.length()
		M.quad(a, b, c, d, nn.normalized(), Vector2(0.0, o0), Vector2(la, o0), Vector2(la, o1), Vector2(0.0, o1), 
			(b - a).normalized(), layer, kind)


func _jamb(r: Run, t: float, y0: float, y1: float, o0: float, o1: float, fn: Vector3, layer: int, kind: int) -> void :
	if y1 - y0 < 0.001:
		return
	var a: = r.pt(t, o0, y0)
	var b: = r.pt(t, o1, y0)
	var c: = r.pt(t, o1, y1)
	var d: = r.pt(t, o0, y1)
	M.quad(a, b, c, d, fn, Vector2(o0, y0), Vector2(o1, y0), Vector2(o1, y1), Vector2(o0, y1), r.nv(), layer, kind)




func _draw_bay(r: Run, s: int, i: int) -> void :
	var t0: = i * r.bw
	var t1: = (i + 1) * r.bw
	var y0: float = TIERS[s * 2]
	var y1: float = TIERS[s * 2 + 2]
	var o: Dictionary = r.ops[s][i]
	var nv: = r.nv()
	var stone: int = L.ashlar

	if s == 0:
		_holed(r, t0, t1, 1.15, y1, 0.0, nv, o, stone, K.STONE)
		_plinth(r, t0, t1, o)
	else:
		_holed(r, t0, t1, y0, y1, 0.0, nv, o, stone, K.STONE)

	if not r.podium or s == 1:
		M.shelter = true
		var y_in0: = 0.0 if s == 0 else Y2
		var y_in1: = Y2 - SLAB if s == 0 else EAVE
		_holed(r, t0, t1, y_in0, y_in1, - r.t, - nv, o, L.plaster, r.paint + (1 if s == 1 else 0))

		_dado(r, t0, t1, y_in0, o)
		M.shelter = false
	if not o.is_empty():
		_reveal(r, o, 0.0, - r.t, stone, K.TRIM)
		_surround(r, o)

	if s == 0:
		var sc: = _run_box(r, t0, t1, 0.0, 0.16, Y2 - 0.22, Y2 + 0.14)
		M.box(sc.position, sc.end, stone, K.TRIM, _face_out(r) | 16 | 32)
	else:
		var cb: = _run_box(r, t0, t1, 0.0, 0.34, EAVE - 0.36, EAVE)
		M.box(cb.position, cb.end, stone, K.TRIM, _face_out(r) | 16 | 32)
		var nc: = int(floor((t1 - t0) / 0.66))
		for c in nc:
			var tc: = t0 + (float(c) + 0.5) * (t1 - t0) / float(nc)
			var kb: = _run_box(r, tc - 0.12, tc + 0.12, 0.0, 0.22, EAVE - 0.72, EAVE - 0.36)
			M.box(kb.position, kb.end, stone, K.TRIM, _faces_out(r) | 1 | 2 | 4 | 8 | 32)



func _face_out(r: Run) -> int:
	if r.n.x > 0.5:
		return 1
	elif r.n.x < -0.5:
		return 2
	elif r.n.y > 0.5:
		return 4
	return 8



func _faces_out(r: Run) -> int:
	var m: = 0
	if r.n.x > 0.5:
		m |= 1
	elif r.n.x < -0.5:
		m |= 2
	elif r.n.y > 0.5:
		m |= 4
	else:
		m |= 8
	if absf(r.d.x) > 0.5:
		m |= 1 | 2
	else:
		m |= 4 | 8
	return m



func _plinth(r: Run, t0: float, t1: float, o: Dictionary) -> void :
	var rus: int = L.rustic
	var nv: = r.nv()


	var segs: Array = [[t0, t1]]
	if not o.is_empty() and float(o.sill) < 1.15:
		var cut_l: = float(o.c) - float(o.w) * 0.5
		var cut_r: = float(o.c) + float(o.w) * 0.5
		segs = [[t0, minf(t1, cut_l)], [maxf(t0, cut_r), t1]]
	for seg: Array in segs:
		var a: float = seg[0]
		var b: float = seg[1]
		if b - a < 0.01:
			continue
		_rect(r, a, b, 0.0, 1.05, 0.1, nv, rus, K.RUSTIC)

		var p0: = r.pt(a, 0.1, 1.05)
		var p1: = r.pt(b, 0.1, 1.05)
		var p2: = r.pt(b, 0.0, 1.18)
		var p3: = r.pt(a, 0.0, 1.18)
		var cn: = (nv * 0.13 + Vector3.UP * 0.1).normalized()
		M.quad(p0, p1, p2, p3, cn, Vector2(r.u_at(a), 0.0), Vector2(r.u_at(b), 0.0), Vector2(r.u_at(b), 0.16), 
			Vector2(r.u_at(a), 0.16), r.dv(), L.ashlar, K.TRIM)
		_rect(r, a, b, 1.05, 1.15, 0.0, nv, L.ashlar, K.STONE)



func _dado(r: Run, t0: float, t1: float, y0: float, o: Dictionary) -> void :
	var top: = y0 + 1.1
	var segs: Array = [[t0, t1]]
	if not o.is_empty() and float(o.sill) < top:
		segs = [[t0, float(o.c) - float(o.w) * 0.5], [float(o.c) + float(o.w) * 0.5, t1]]
	for sg: Array in segs:
		var a: float = sg[0]
		var b: float = sg[1]
		if b - a < 0.05:
			continue
		_rect(r, a, b, y0, top, - r.t - 0.03, - r.nv(), L.wood_dark, K.DADO)
		var rb: = _run_box(r, a, b, - r.t - 0.07, - r.t, top - 0.06, top + 0.04)
		M.box(rb.position, rb.end, L.wood_dark, K.DADO, 16 | 32 | _faces_in_back(r))



func _faces_in_back(r: Run) -> int:
	if r.n.x > 0.5:
		return 1
	elif r.n.x < -0.5:
		return 2
	elif r.n.y > 0.5:
		return 4
	return 8



func _surround(r: Run, o: Dictionary) -> void :
	var stone: int = L.ashlar
	var pts: Array = o.arch
	var hl: = float(o.c) - float(o.w) * 0.5
	var hr: = float(o.c) + float(o.w) * 0.5

	var prev: = Vector3.INF
	for i in pts.size():
		var p: Vector2 = pts[i]
		var cdir: = Vector2(p.x - float(o.c), p.y - float(o.spring)).normalized()
		var q: = p + cdir * 0.16
		var w3: = r.pt(q.x, 0.07, q.y)
		if prev != Vector3.INF:
			M.beam(prev, w3, 0.13, 0.13, stone, K.TRIM)
		prev = w3
	for t: float in [hl - 0.16, hr + 0.16]:
		var ls: = _run_box(r, t - 0.18, t + 0.18, 0.0, 0.14, float(o.spring) - 0.28, float(o.spring) - 0.02)
		M.box(ls.position, ls.end, stone, K.TRIM, _faces_out(r) | 16 | 32)
	if float(o.sill) > 0.3:
		var sb: = _run_box(r, hl - 0.18, hr + 0.18, -0.05, 0.18, float(o.sill) - 0.16, float(o.sill))
		M.box(sb.position, sb.end, stone, K.TRIM, _faces_out(r) | 16 | 32)




func _draw_window(r: Run, o: Dictionary) -> void :
	var stone: int = L.ashlar
	var c: = float(o.c)
	var w: = float(o.w)
	var sill: = float(o.sill)
	var spring: = float(o.spring)
	var apex: = float(o.apex)
	var pts: Array = o.arch
	var nv: = r.nv()
	if not bool(o.glass):

		var lw: = w * 0.5
		for sgn: float in [-1.0, 1.0]:
			var hinge_t: = c + sgn * w * 0.5
			var a: = r.pt(hinge_t, -0.35, sill)
			var leaf_dir: = ( - r.nv() * 0.86 + r.dv() * ( - sgn) * 0.5).normalized()
			var b: = a + leaf_dir * lw
			var basis: = Basis(leaf_dir.cross(Vector3.UP).normalized(), Vector3.UP, leaf_dir)
			M.box_turned((a + b) * 0.5 + Vector3(0, (spring - sill) * 0.5, 0), Vector3(0.09, spring - sill, lw), 
				basis, L.wood_dark, K.WOOD)
		return

	var gl: = -0.38
	var ring: Array = []
	ring.append(r.pt(c - w * 0.5, gl, sill))
	ring.append(r.pt(c + w * 0.5, gl, sill))
	for i in range(pts.size() - 1, -1, -1):
		var p: Vector2 = pts[i]
		ring.append(r.pt(p.x, gl, p.y))
	if P.glass != null:


		P.glass.add_window(M.pid, ring, nv, r.d)
	else:
		_glass(ring, nv, r)
		var ring_in: Array = []
		for p3: Vector3 in ring:
			ring_in.append(p3 - nv * 0.02)
		ring_in.reverse()
		_glass(ring_in, - nv, r)
	var tw: = 0.13
	var td: = 0.2
	var off: = -0.28
	if int(o.lights) >= 2:
		var rise: = apex - spring
		M.beam(r.pt(c, off, sill), r.pt(c, off, spring + rise * 0.18), tw, td, stone, K.TRIM)
		var sub_w: = (w - tw) * 0.5
		for sgn: float in [-1.0, 1.0]:
			var sc: = c + sgn * (tw * 0.5 + sub_w * 0.5)
			var sub: = _arch(sc, sub_w, spring, 0.78, 4)
			var prev: = Vector3.INF
			for p: Vector2 in sub:
				var w3: = r.pt(p.x, off, p.y)
				if prev != Vector3.INF:
					M.beam(prev, w3, tw * 0.8, td, stone, K.TRIM)
				prev = w3


		var rc: = Vector2(c, spring + rise * 0.74)
		var rr: = minf(w * 0.15, rise * 0.2)
		var prev2: = Vector3.INF
		for j in 11:
			var ang: = TAU * float(j) / 10.0
			var w3: = r.pt(rc.x + cos(ang) * rr, off, rc.y + sin(ang) * rr)
			if prev2 != Vector3.INF:
				M.beam(prev2, w3, tw * 0.75, td, stone, K.TRIM)
			prev2 = w3

		M.beam(r.pt(c - w * 0.5, off, sill + (spring - sill) * 0.55), r.pt(c + w * 0.5, off, sill + (spring - sill) * 0.55), 
			tw * 0.8, td, stone, K.TRIM)
	else:
		M.beam(r.pt(c - w * 0.5, off, sill + (spring - sill) * 0.62), r.pt(c + w * 0.5, off, sill + (spring - sill) * 0.62), 
			tw, td, stone, K.TRIM)
		M.beam(r.pt(c, off, sill), r.pt(c, off, sill + (spring - sill) * 0.62), tw * 0.8, td, stone, K.TRIM)


func _glass(ring: Array, fn: Vector3, r: Run) -> void :
	var c: = Vector3.ZERO
	for p: Vector3 in ring:
		c += p
	c /= float(ring.size())
	for i in ring.size():
		var a: Vector3 = ring[i]
		var b: Vector3 = ring[(i + 1) % ring.size()]
		var ua: = Vector2(Vector2(a.x, a.z).dot(r.d), a.y)
		var ub: = Vector2(Vector2(b.x, b.z).dot(r.d), b.y)
		var uc: = Vector2(Vector2(c.x, c.z).dot(r.d), c.y)
		M.tri(c, a, b, fn, uc, ua, ub, r.dv(), L.slate, K.GLASS)



func _draw_buttress(r: Run, t: float, s: int) -> void :
	var stone: int = L.ashlar
	var w: = 1.0 if s == 0 else 0.84
	var dep: = 0.75 if s == 0 else 0.5
	var y0: = 0.0 if s == 0 else Y2
	var y1: = Y2 - 0.35 if s == 0 else EAVE - 0.4
	var bx: = _run_box(r, t - w * 0.5, t + w * 0.5, 0.0, dep, y0, y1)
	M.box(bx.position, bx.end, L.rustic if s == 0 else stone, K.RUSTIC if s == 0 else K.STONE, _faces_out(r))
	if s == 0:
		var pb: = _run_box(r, t - w * 0.5 - 0.06, t + w * 0.5 + 0.06, 0.0, dep + 0.08, 0.0, 1.05)
		M.box(pb.position, pb.end, L.rustic, K.RUSTIC, _faces_out(r) | 16)

	var top: = y1 + 0.5
	var a: = r.pt(t - w * 0.5, dep, y1)
	var b: = r.pt(t + w * 0.5, dep, y1)
	var c: = r.pt(t + w * 0.5, 0.0, top)
	var d: = r.pt(t - w * 0.5, 0.0, top)
	var sn: = (r.nv() * 0.5 + Vector3.UP * dep).normalized()
	M.quad(a, b, c, d, sn, Vector2(r.u_at(t - w * 0.5), 0.0), Vector2(r.u_at(t + w * 0.5), 0.0), 
		Vector2(r.u_at(t + w * 0.5), 0.6), Vector2(r.u_at(t - w * 0.5), 0.6), r.dv(), stone, K.TRIM)
	for sgn: float in [-1.0, 1.0]:
		var tt: = t + sgn * w * 0.5
		var p0: = r.pt(tt, dep, y1)
		var p1: = r.pt(tt, 0.0, y1)
		var p2: = r.pt(tt, 0.0, top)
		M.tri(p0, p1, p2, r.dv() * sgn, Vector2(dep, y1), Vector2(0.0, y1), Vector2(0.0, top), r.nv(), stone, K.TRIM)




func _draw_pinnacle(base: Vector3, along: Vector3, outv: Vector3, w: float, h: float) -> void :
	var stone: int = L.ashlar
	var hw: = w * 0.5
	var shaft_h: = h * 0.42
	var ring: Array = []
	for k in 4:
		var sx: = -1.0 if k == 0 or k == 3 else 1.0
		var sz: = -1.0 if k < 2 else 1.0
		ring.append(base + along * hw * sx + outv * hw * sz)
	M.prism(ring, base.y, base.y + shaft_h, stone, K.TRIM, false)

	var gy: = base.y + shaft_h
	for k in 4:
		var a: Vector3 = ring[k]
		var b: Vector3 = ring[(k + 1) % 4]
		var mid: = (a + b) * 0.5
		var nn: = Vector3(mid.x - base.x, 0.0, mid.z - base.z).normalized()
		M.tri(Vector3(a.x, gy, a.z), Vector3(b.x, gy, b.z), Vector3(mid.x, gy + w * 0.55, mid.z), nn, 
			Vector2(0, 0), Vector2(w, 0), Vector2(w * 0.5, w * 0.55), (b - a).normalized(), stone, K.TRIM)
	var ring2: Array = []
	for p: Vector3 in ring:
		ring2.append(base + (p - base) * 0.82)
	M.pyramid(ring2, gy, base + Vector3(0, h - 0.25, 0), stone, K.TRIM)
	M.box(base + Vector3(-0.07, h - 0.3, -0.07), base + Vector3(0.07, h, 0.07), stone, K.TRIM, 63)



func _draw_parapet(r: Run, t0: float, t1: float) -> void :
	var stone: int = L.ashlar
	var y0: = EAVE
	var y1: = EAVE + PAR_H
	_rect(r, t0, t1, y0, y1, 0.0, r.nv(), stone, K.TRIM)
	_rect(r, t1, t0, y0, y1, -0.45, - r.nv(), stone, K.TRIM)
	var cp: = _run_box(r, t0, t1, -0.52, 0.08, y1, y1 + 0.16)
	M.box(cp.position, cp.end, stone, K.TRIM, 16 | _face_out(r) | _faces_in_back(r))
	var nl: = maxi(1, int(round((t1 - t0) / 0.62)))
	for k in nl:
		var c: = t0 + (float(k) + 0.5) * (t1 - t0) / float(nl)
		var arch: = _arch(c, 0.34, y0 + 0.75, 0.9, 3)
		var ring: Array = [r.pt(c - 0.17, 0.012, y0 + 0.28), r.pt(c + 0.17, 0.012, y0 + 0.28)]
		for i in range(arch.size() - 1, -1, -1):
			var p: Vector2 = arch[i]
			ring.append(r.pt(p.x, 0.012, p.y))
		ring.reverse()
		M.poly(ring, r.nv(), r.dv(), Vector3.UP, stone, K.CORE)




func _wreck_tier(r: Run, k: int, i: int, p) -> void :
	_begin_broken(p)
	var t0: = i * r.bw
	var t1: = (i + 1) * r.bw
	if k == 0:

		var n_st: = 5
		for s in n_st:
			var a: = t0 + (t1 - t0) * float(s) / float(n_st)
			var b: = t0 + (t1 - t0) * float(s + 1) / float(n_st)
			var h: = _rng.randf_range(0.15, 0.75)
			var bx: = _run_box(r, a + 0.02, b - 0.02, - r.t + 0.05 + 0.01 * float(s % 2), -0.05, 0.0, h)
			M.box(bx.position, bx.end, L.ashlar, K.CORE, 31)
		_heap(r, t0, t1, 0.0, 2.6, 0.9)
	elif k == 1:
		_heap(r, t0, t1, 0.4, 3.2, 0.8)
	else:
		_heap(r, t0, t1, 0.8, 4.2 + float(k) * 0.4, 0.55 + 0.2 * float(k - 2))
	M.piece(0, Vector4.ZERO, ParlMesh.ALWAYS)




func _heap(r: Run, t0: float, t1: float, o0: float, o1: float, h: float) -> void :
	var nu: = 4
	var nv: = 2
	var pts: Array = []
	for a in nu + 1:
		var row: Array = []
		for b in nv + 1:
			var fu: = float(a) / float(nu)
			var fv: = float(b) / float(nv)
			var edge: = minf(minf(fu, 1.0 - fu) * 3.0, 1.0)
			var y: = h * sin(PI * (0.15 + 0.85 * (1.0 - fv)) * 0.5 + 0.0) * edge * _rng.randf_range(0.7, 1.15)
			if b == nv:
				y = 0.02
			var tt: = lerpf(t0 - 0.3, t1 + 0.3, fu) + _rng.randf_range(-0.15, 0.15)
			var oo: = lerpf(o0, o1, fv) + _rng.randf_range(-0.2, 0.2) * fv
			row.append(r.pt(tt, oo, maxf(y, 0.02)))
		pts.append(row)
	var up_side: = 1.0 if o1 > o0 else -1.0
	for a in nu:
		for b in nv:
			var p00: Vector3 = pts[a][b]
			var p10: Vector3 = pts[a + 1][b]
			var p11: Vector3 = pts[a + 1][b + 1]
			var p01: Vector3 = pts[a][b + 1]
			var nn: = (p10 - p00).cross(p01 - p00).normalized()
			if nn.y < 0.0:
				nn = - nn
			M.quad(p00, p10, p11, p01, nn, Vector2(p00.x, p00.z), Vector2(p10.x, p10.z), Vector2(p11.x, p11.z), 
				Vector2(p01.x, p01.z), Vector3.RIGHT, L.rubble, K.RUBBLE)

	var lumps: = 2 + _rng.randi() % 2
	for j in lumps:
		var tt: = _rng.randf_range(t0, t1)
		var oo: = lerpf(o0, o1, _rng.randf_range(0.1, 0.8))
		var c: = r.pt(tt, oo, _rng.randf_range(0.1, h * 0.7))
		var sz: = Vector3(_rng.randf_range(0.4, 1.0), _rng.randf_range(0.3, 0.55), _rng.randf_range(0.3, 0.6))
		var basis: = Basis.from_euler(Vector3(_rng.randf_range(-0.5, 0.5), _rng.randf() * TAU, _rng.randf_range(-0.5, 0.5)))
		M.box_turned(c, sz, basis, L.ashlar, K.STONE)
	var _u: = up_side



func _wreck_lump(p, h: float) -> void :
	_begin_broken(p)
	var c: Vector3 = p.aabb.get_center()
	var base: = Vector3(c.x, 0.0, c.z) + Vector3(p.out.x, 0.0, p.out.y) * 1.2
	var ring: = ParlMesh.ring_of(base, maxf(p.aabb.size.x, p.aabb.size.z) * 0.7 + 0.4, 6, _rng.randf() * TAU)
	M.pyramid(ring, 0.02, base + Vector3(0, h, 0), L.rubble, K.RUBBLE)
	for j in 2:
		var basis: = Basis.from_euler(Vector3(_rng.randf_range(-0.6, 0.6), _rng.randf() * TAU, _rng.randf_range(-0.6, 0.6)))
		M.box_turned(base + Vector3(_rng.randf_range(-0.6, 0.6), 0.25, _rng.randf_range(-0.6, 0.6)), 
			Vector3(0.6, 0.35, 0.45), basis, L.ashlar, K.STONE)
	M.piece(0, Vector4.ZERO, ParlMesh.ALWAYS)





func _ground_tier(r: Run, k: int, i: int, p) -> void :
	if k > 1:
		return
	var t0: = i * r.bw
	var t1: = (i + 1) * r.bw
	var o: Dictionary = r.ops[0][i]
	var inward: = - r.nv()
	if k == 0:
		var y1: float = TIERS[1]
		if r.podium:
			P.ground_box(p, _run_box(r, t0, t1, - r.t, 0.0, 0.0, y1), {"dry": inward})
			return
		if o.is_empty():
			P.ground_box(p, _run_box(r, t0, t1, - r.t, 0.0, 0.0, y1), {"dry": inward})
			return
		var hl: = float(o.c) - float(o.w) * 0.5
		var hr: = float(o.c) + float(o.w) * 0.5
		P.ground_box(p, _run_box(r, t0, hl, - r.t, 0.0, 0.0, y1), {"dry": inward})
		P.ground_box(p, _run_box(r, hr, t1, - r.t, 0.0, 0.0, y1), {"dry": inward})
		if float(o.sill) > 0.3:
			var sid: int = P.ground_box(p, _run_box(r, hl, hr, - r.t, 0.0, 0.0, float(o.sill)), 
				{"dry": inward, "window": inward})
			o["sill_id"] = sid
	else:
		if o.is_empty() or r.podium:
			return
		var hl: = float(o.c) - float(o.w) * 0.5
		var hr: = float(o.c) + float(o.w) * 0.5
		var hid: int = P.ground_box(p, _run_box(r, hl, hr, - r.t, 0.0, float(o.spring), Y2), 
			{"walk": false, "slots": false, "sight": false})
		o["head_id"] = hid



func _body_tier(r: Run, k: int, i: int, p) -> void :
	if k == 0:
		return
	var t0: = i * r.bw
	var t1: = (i + 1) * r.bw
	var y0: float = TIERS[k]
	var y1: float = TIERS[k + 1]
	var o: Dictionary = r.ops[k / 2][i]
	if o.is_empty():
		P.shape(p, _run_box(r, t0, t1, - r.t, 0.0, y0, y1))
		return
	var hl: = float(o.c) - float(o.w) * 0.5
	var hr: = float(o.c) + float(o.w) * 0.5
	P.shape(p, _run_box(r, t0, hl, - r.t, 0.0, y0, y1))
	P.shape(p, _run_box(r, hr, t1, - r.t, 0.0, y0, y1))
	if float(o.sill) > y0:
		P.shape(p, _run_box(r, hl, hr, - r.t, 0.0, y0, minf(float(o.sill), y1)))
	if float(o.spring) < y1:
		P.shape(p, _run_box(r, hl, hr, - r.t, 0.0, maxf(float(o.spring), y0), y1))




func _corner_turrets() -> void :
	for c: Vector2 in [Vector2( - HL, 0.0), Vector2(HL, 0.0), Vector2( - HL, - D), Vector2(HL, - D)]:
		var out: = Vector2(signf(c.x), 1.0 if c.y > -1.0 else -1.0).normalized()
		var cc: = Vector3(c.x + out.x * 0.55, 0.0, c.y + out.y * 0.55)
		_turret(cc, 1.95, 18.0, 26.0, out)



func _turret(c: Vector3, rad: float, top: float, spire_top: float, out: Vector2) -> void :
	var stone: int = L.ashlar
	var stages: = [0.0, Y2, EAVE, top]
	var prev = null
	for s in 3:
		var y0: float = stages[s]
		var y1: float = stages[s + 1]
		var a: = AABB(c + Vector3( - rad, y0, - rad), Vector3(rad * 2.0, y1 - y0, rad * 2.0))
		var p = P.piece(P_SCRIPT.Role.TURRET, a, TOUGH_BUTT * (1.6 if s == 0 else 1.0), 
			P_SCRIPT.Fall.TOPPLE if s > 0 else P_SCRIPT.Fall.DROP, out)
		p.drop = y0
		if prev != null:
			P.held(p, [prev], P_SCRIPT.Rule.ANY)
		_begin(p)
		var ring: = ParlMesh.ring_of(c, rad, 8, PI / 8.0)
		M.prism(ring, y0, y1, L.rustic if s == 0 else stone, K.RUSTIC if s == 0 else K.STONE, false)

		var ring_b: = ParlMesh.ring_of(c, rad + 0.12, 8, PI / 8.0)
		M.prism(ring_b, y1 - 0.3, y1, stone, K.TRIM, s == 2)
		if s > 0:
			for k in 8:
				if k % 2 == 1:
					continue
				var ang: = PI / 8.0 + TAU * (float(k) + 0.5) / 8.0
				var fc: = c + Vector3(cos(ang), 0.0, sin(ang)) * (rad * 0.93)
				var fn: = Vector3(cos(ang), 0.0, sin(ang))
				var side: = fn.cross(Vector3.UP)
				var ly0: = y0 + 1.2
				var ly1: = y1 - 1.0
				M.quad(fc - side * 0.22 + Vector3(0, ly0, 0), fc + side * 0.22 + Vector3(0, ly0, 0), 
					fc + side * 0.22 + Vector3(0, ly1, 0), fc - side * 0.22 + Vector3(0, ly1, 0), fn, 
					Vector2(0, ly0), Vector2(0.44, ly0), Vector2(0.44, ly1), Vector2(0, ly1), side, L.slate, K.GLASS)
		_wreck_lump(p, 1.0 + float(s) * 0.5)
		P.shape(p, a)
		if s == 0:
			bearing1.append(p)


			P.ground_box(p, a, {})
		prev = p

	var sp_a: = AABB(c + Vector3( - rad, top, - rad), Vector3(rad * 2.0, spire_top - top, rad * 2.0))
	var sp = P.piece(P_SCRIPT.Role.SPIRE, sp_a, 2.5, P_SCRIPT.Fall.TOPPLE, out)
	P.held(sp, [prev], P_SCRIPT.Rule.ANY)
	sp.drop = top
	_begin(sp)
	var ring2: = ParlMesh.ring_of(c, rad + 0.1, 8, PI / 8.0)
	M.pyramid(ring2, top, c + Vector3(0, spire_top, 0), L.slate, K.SLATE)
	M.box(c + Vector3(-0.12, spire_top - 0.1, -0.12), c + Vector3(0.12, spire_top + 0.6, 0.12), L.copper, K.GILT, 63)
	P.shape(sp, AABB(c + Vector3( - rad * 0.6, top, - rad * 0.6), Vector3(rad * 1.2, spire_top - top, rad * 1.2)), 
		P.roof_body)





func _inner_walls() -> void :
	var walls: Array = []
	for s: float in [-1.0, 1.0]:
		var x0: = 12.7 * s
		var x1: = (HL - T) * s
		var doors: Array = []
		for dx: float in [14.35, 20.0, 28.0, 36.0, 43.4]:
			doors.append(absf(dx * s - x0))
		walls.append([Vector2(x0, Z_HF), Vector2(x1, Z_HF), TI, doors, 3])
		walls.append([Vector2(x0, Z_HB), Vector2(x1, Z_HB), TI, doors, 3])

		for cx: float in [16.0, 24.0, 32.0, 40.0]:
			var tw: = TI if cx == 40.0 else TP
			walls.append([Vector2(cx * s, - T), Vector2(cx * s, Z_HF + TI * 0.5), tw, [3.5], 4])
			walls.append([Vector2(cx * s, Z_HB - TI * 0.5), Vector2(cx * s, - D + T), tw, [3.5], 4])

		walls.append([Vector2(40.0 * s, Z_HF - TI * 0.5), Vector2(40.0 * s, Z_HB + TI * 0.5), TI, [6.35], 5])

		walls.append([Vector2(12.35 * s, - T), Vector2(12.35 * s, Z_HF + TI * 0.5), TI, [3.5], 6])
		walls.append([Vector2(12.35 * s, Z_HB - TI * 0.5), Vector2(12.35 * s, - D + T), TI, [3.5], 6])

		walls.append([Vector2(4.4 * s, - T), Vector2(4.4 * s, Z_HF + TI * 0.5), TP, [3.5], 3])
		walls.append([Vector2(4.2 * s, Z_HB), Vector2(12.0 * s, Z_HB), TI, [], 5])
		walls.append([Vector2(4.2 * s, Z_HF), Vector2(12.0 * s, Z_HF), TI, [4.0], 3])
	for w: Array in walls:
		for st in 2:
			_inner_wall(w[0], w[1], float(w[2]), w[3], int(w[4]), st)

	_walls_plan = walls




var _walls_plan: Array = []

const DOOR_W_LOW: = 2.6


func _inner_wall(a: Vector2, b: Vector2, tw: float, doors: Array, paint: int, st: int) -> void :
	var length: = a.distance_to(b)
	var d: = (b - a) / length
	var n: = Vector2( - d.y, d.x)
	var y0: = 0.0 if st == 0 else Y2
	var y1: = Y2 - SLAB if st == 0 else EAVE
	var key: = Vector4(a.x, a.y, b.x, b.y)
	if st == 0 and not _iwall_low.has(key):
		_iwall_low[key] = []
	var dw: = 2.6 if st == 0 else 2.1
	var head: = 3.4 if st == 0 else Y2 + 3.0

	var cuts: Array = [0.0]
	var gaps: Array = []
	for dd in doors:
		var c: = float(dd)
		if c - dw * 0.5 < 0.3 or c + dw * 0.5 > length - 0.3:
			continue
		gaps.append([c - dw * 0.5, c + dw * 0.5])
	gaps.sort_custom( func(x, y): return x[0] < y[0])
	var segs: Array = []
	var at: = 0.0
	for g: Array in gaps:
		segs.append([at, g[0]])
		at = g[1]
	segs.append([at, length])
	var made: Array = []
	for sg: Array in segs:
		var s0: float = sg[0]
		var s1: float = sg[1]
		if s1 - s0 < 0.05:
			continue

		var np: = maxi(1, int(ceil((s1 - s0) / 4.5)))
		for j in np:
			var u0: = lerpf(s0, s1, float(j) / float(np))
			var u1: = lerpf(s0, s1, float(j + 1) / float(np))
			var pa: = a + d * u0
			var pb: = a + d * u1
			var lo: = Vector3(minf(pa.x, pb.x) - absf(n.x) * tw * 0.5, y0, minf(pa.y, pb.y) - absf(n.y) * tw * 0.5)
			var hi: = Vector3(maxf(pa.x, pb.x) + absf(n.x) * tw * 0.5, y1, maxf(pa.y, pb.y) + absf(n.y) * tw * 0.5)
			var bx: = AABB(lo, hi - lo)
			var p = P.piece(P_SCRIPT.Role.IWALL, bx, TOUGH_IWALL, P_SCRIPT.Fall.DROP)
			p.inner = true
			p.storey = st
			p.drop = 0.5 if st == 0 else Y2 + 0.3
			_begin(p)
			M.shelter = true


			var mask: = 12 if absf(d.x) > 0.5 else 3
			var start_bit: = (2 if d.x > 0.0 else 1) if absf(d.x) > 0.5 else (8 if d.y > 0.0 else 4)
			var stop_bit: = (1 if d.x > 0.0 else 2) if absf(d.x) > 0.5 else (4 if d.y > 0.0 else 8)
			if j == 0:
				mask |= start_bit
			if j == np - 1:
				mask |= stop_bit
			M.box(lo, hi, L.plaster, paint + (1 if st == 1 else 0), mask)

			M.box(lo + Vector3( - absf(n.x) * 0.03, 0.0, - absf(n.y) * 0.03), 
				Vector3(hi.x + absf(n.x) * 0.03, y0 + 1.1, hi.z + absf(n.y) * 0.03), L.wood_dark, K.DADO, 
				(3 if absf(n.x) > 0.5 else 12))
			M.shelter = false
			_begin_broken(p)
			var c3: = bx.get_center()
			var ring: = [Vector3(lo.x - 0.6, 0, lo.z - 0.6), Vector3(hi.x + 0.6, 0, lo.z - 0.6), 
				Vector3(hi.x + 0.6, 0, hi.z + 0.6), Vector3(lo.x - 0.6, 0, hi.z + 0.6)]
			M.pyramid(ring, y0 + 0.02, Vector3(c3.x, y0 + 0.7, c3.z), L.rubble, K.RUBBLE)
			M.piece(0, Vector4.ZERO, ParlMesh.ALWAYS)
			if st == 0:
				P.ground_box(p, bx, {"dry": Vector3.UP})
				bearing1.append(p)
				_iwall_low[key].append(p)
			else:
				P.shape(p, bx)
				_on_low(p, key)
			made.append(p)

	for g: Array in gaps:
		var c: = (float(g[0]) + float(g[1])) * 0.5
		var pa: = a + d * float(g[0])
		var pb: = a + d * float(g[1])
		var lo: = Vector3(minf(pa.x, pb.x) - absf(n.x) * tw * 0.5, head, minf(pa.y, pb.y) - absf(n.y) * tw * 0.5)
		var hi: = Vector3(maxf(pa.x, pb.x) + absf(n.x) * tw * 0.5, y1, maxf(pa.y, pb.y) + absf(n.y) * tw * 0.5)
		var p = P.piece(P_SCRIPT.Role.IWALL, AABB(lo, hi - lo), TOUGH_IWALL, P_SCRIPT.Fall.DROP)
		p.inner = true
		p.storey = st
		p.drop = head
		var by: Array = []
		for m in made:
			var mc: Vector3 = m.aabb.get_center()
			if Vector2(mc.x, mc.z).distance_to(a + d * c) < dw * 0.5 + 4.6:
				by.append(m)
		P.held(p, by, P_SCRIPT.Rule.HALF)
		_begin(p)
		M.shelter = true
		M.box(lo, hi, L.plaster, paint + (1 if st == 1 else 0), (12 if absf(d.x) > 0.5 else 3) | 32)
		M.shelter = false
		if st == 0:
			P.ground_box(p, AABB(lo, hi - lo), {"walk": false, "slots": false, "sight": false})
			_iwall_low[key].append(p)
		else:
			P.shape(p, AABB(lo, hi - lo))






func _lamp_plan() -> void :
	var lit: Array = []
	for s: float in [-1.0, 1.0]:
		var xs: = [12.7, 16.0, 24.0, 32.0, 40.0, HL - T]
		for j in xs.size() - 1:
			lit.append([xs[j] * s, xs[j + 1] * s, - T, Z_HF + TI * 0.5])
			lit.append([xs[j] * s, xs[j + 1] * s, Z_HB - TI * 0.5, - D + T])
		lit.append([12.7 * s, 40.0 * s, Z_HF - TI * 0.5, Z_HB + TI * 0.5, true])
		lit.append([40.0 * s, (HL - T) * s, Z_HF - TI * 0.5, Z_HB + TI * 0.5, true])
		lit.append([4.4 * s, 12.35 * s, - T, Z_HF + TI * 0.5])
	lit.append([-4.4, 4.4, - T, Z_HF + TI * 0.5, true])
	lit.append([-6.0, 6.0, RZ - 6.0, RZ + 6.0, true])
	lit.append([-12.0, 12.0, Z_HB - TI * 0.5, - D + T, true])
	var n: = 0
	for st in 2:
		for e: Array in lit:
			var x0: = minf(float(e[0]), float(e[1]))
			var x1: = maxf(float(e[0]), float(e[1]))
			var z0: = minf(float(e[2]), float(e[3]))
			var z1: = maxf(float(e[2]), float(e[3]))
			P.lamp_plan.append([Rect2(x0 + 0.3, z0 + 0.3, x1 - x0 - 0.6, z1 - z0 - 0.6), st, n, e.size() > 4])
			n += 1





func _on_low(p, key: Vector4) -> void :
	var r: = Rect2(p.aabb.position.x, p.aabb.position.z, p.aabb.size.x, p.aabb.size.z).grow(-0.05)
	var by: Array = []
	for lo in _iwall_low.get(key, []):
		var lr: = Rect2(lo.aabb.position.x, lo.aabb.position.z, lo.aabb.size.x, lo.aabb.size.z)
		if lr.intersects(r):
			by.append(lo)
	if not by.is_empty():
		P.held(p, by, P_SCRIPT.Rule.ALL)




func _rotunda() -> void :
	var stone: int = L.ashlar
	var ang0: = PI / 8.0
	var ring_c: = Vector3(0.0, 0.0, RZ)
	var piers: Array = [[], []]
	for k in 8:
		var a: = ang0 + TAU * float(k) / 8.0
		var c: = ring_c + Vector3(cos(a), 0.0, sin(a)) * RR
		for st in 2:
			var y0: = 0.0 if st == 0 else Y2
			var y1: = Y2 if st == 0 else EAVE
			var bx: = AABB(c + Vector3(-1.0, y0, -1.0), Vector3(2.0, y1 - y0, 2.0))
			var p = P.piece(P_SCRIPT.Role.IPIER, bx, TOUGH_ROTUNDA, P_SCRIPT.Fall.DROP)
			p.inner = true
			p.storey = st
			if st == 1:
				P.held(p, [piers[0][k]], P_SCRIPT.Rule.ANY)
			_begin(p)
			M.shelter = true
			var ring: = ParlMesh.ring_of(c, 1.05, 8, PI / 8.0)
			M.prism(ring, y0, y1, stone, K.STONE, false)
			M.prism(ParlMesh.ring_of(c, 1.2, 8, PI / 8.0), y0, y0 + 0.5, stone, K.TRIM, true)
			M.prism(ParlMesh.ring_of(c, 1.22, 8, PI / 8.0), y1 - 0.6, y1 - 0.3, stone, K.TRIM, true)
			M.shelter = false
			_wreck_lump(p, 1.2)
			if st == 0:
				P.ground_box(p, AABB(c + Vector3(-0.95, 0.0, -0.95), Vector3(1.9, Y2 - SLAB, 1.9)), {"dry": Vector3.UP})
				bearing1.append(p)
			else:
				P.shape(p, bx)
			piers[st].append(p)
	P.set_meta("rotunda_piers", piers)

	for k in [0, 2, 4, 6]:
		var a0: = ang0 + TAU * float(k) / 8.0
		var a1: = ang0 + TAU * float(k + 1) / 8.0
		var p0: = ring_c + Vector3(cos(a0), 0.0, sin(a0)) * RR
		var p1: = ring_c + Vector3(cos(a1), 0.0, sin(a1)) * RR
		for st in 2:
			var y0: = 0.0 if st == 0 else Y2
			var y1: = Y2 - SLAB if st == 0 else EAVE
			var mid: = (p0 + p1) * 0.5
			var bx: = AABB(Vector3(mid.x - 1.6, y0, mid.z - 1.6), Vector3(3.2, y1 - y0, 3.2))
			var p = P.piece(P_SCRIPT.Role.IWALL, bx, TOUGH_IWALL * 1.6, P_SCRIPT.Fall.DROP)
			p.inner = true
			p.storey = st
			P.held(p, [piers[st][k], piers[st][(k + 1) % 8]], P_SCRIPT.Rule.ALL)
			_begin(p)
			M.shelter = true
			var dirv: = (p1 - p0).normalized()
			var nn: = dirv.cross(Vector3.UP).normalized()
			var e0: = p0 + dirv * 1.0
			var e1: = p1 - dirv * 1.0
			var ring: = [e0 + nn * 0.5, e1 + nn * 0.5, e1 - nn * 0.5, e0 - nn * 0.5]
			M.prism(ring, y0, y1, L.plaster, 6 if st == 0 else 4, false)

			var inward: = (ring_c - mid).normalized()
			inward.y = 0.0
			var fig: = mid + inward * 0.65 + Vector3(0, y0 + 0.9, 0)
			M.box(fig + Vector3(-0.5, -0.9, -0.5), fig + Vector3(0.5, -0.5, 0.5), stone, K.TRIM, 31)
			M.box(fig + Vector3(-0.28, -0.5, -0.22), fig + Vector3(0.28, 1.35, 0.22), stone, K.TRIM, 31)
			M.box(fig + Vector3(-0.14, 1.35, -0.14), fig + Vector3(0.14, 1.7, 0.14), stone, K.TRIM, 31)
			M.shelter = false
			_wreck_lump(p, 0.9)
			if st == 0:
				for f in 4:
					var q: = e0.lerp(e1, (float(f) + 0.5) / 4.0)
					P.ground_box(p, AABB(Vector3(q.x - 0.7, 0.0, q.z - 0.7), Vector3(1.4, y1, 1.4)), {"dry": Vector3.UP})
				bearing1.append(p)
			else:

				var ln: = (e1 - e0).length()
				P.shape(p, AABB(Vector3(mid.x - 0.5, y0, mid.z - ln * 0.5), Vector3(1.0, y1 - y0, ln)), null, 
					Basis.looking_at(dirv, Vector3.UP))






func _floors() -> void :
	var xs_w: = [12.7, 16.0, 24.0, 32.0, 40.0, HL - T]
	for s: float in [-1.0, 1.0]:
		for j in xs_w.size() - 1:
			var x0: float = xs_w[j] * s
			var x1: float = xs_w[j + 1] * s
			var lo_x: = minf(x0, x1)
			var hi_x: = maxf(x0, x1)

			_floor_bay(lo_x, hi_x, - T, Z_HF + TI * 0.5, K.PARQUET, L.wood)
			if s > 0.0 and (j == 1 or j == 2):
				continue
			_floor_bay(lo_x, hi_x, Z_HF - TI * 0.5, RZ, K.CHECKER, L.floor_stone)
			_floor_bay(lo_x, hi_x, RZ, Z_HB + TI * 0.5, K.CHECKER, L.floor_stone)
			_floor_bay(lo_x, hi_x, Z_HB - TI * 0.5, - D + T, K.PARQUET, L.wood)

		if s > 0.0:
			for j in [1, 2]:
				_floor_bay(xs_w[j], xs_w[j + 1], Z_HB - TI * 0.5, - D + T, K.PARQUET, L.wood)
			_floor_bay(16.0, 32.0, Z_HF - TI * 0.5, IS_Z1, K.CHECKER, L.floor_stone)
			_floor_bay(16.0, 32.0, IS_Z0, Z_HB + TI * 0.5, K.CHECKER, L.floor_stone)
			_floor_bay(16.0, IS_X0, IS_Z1, IS_Z0, K.CHECKER, L.floor_stone)
			_floor_bay(IS_X1, 32.0, IS_Z1, IS_Z0, K.CHECKER, L.floor_stone)

	_floor_bay(-12.0, 12.0, - T, Z_HF + TI * 0.5, K.CHECKER, L.floor_stone)
	_floor_bay(-12.7, 0.0, Z_HF - TI * 0.5, RZ, K.CHECKER, L.floor_stone)
	_floor_bay(0.0, 12.7, Z_HF - TI * 0.5, RZ, K.CHECKER, L.floor_stone)
	_floor_bay(-12.7, 0.0, RZ, Z_HB + TI * 0.5, K.CHECKER, L.floor_stone)
	_floor_bay(0.0, 12.7, RZ, Z_HB + TI * 0.5, K.CHECKER, L.floor_stone)
	_floor_bay(-12.0, 12.0, Z_HB - TI * 0.5, - D + T, K.PARQUET, L.wood)


func _floor_bay(x0: float, x1: float, z0: float, z1: float, kind: int, layer: int) -> void :
	var lo: = Vector3(minf(x0, x1), Y2 - SLAB, minf(z0, z1))
	var hi: = Vector3(maxf(x0, x1), Y2, maxf(z0, z1))
	var bx: = AABB(lo, hi - lo)
	var p = P.piece(P_SCRIPT.Role.FLOOR, bx, 6.0, P_SCRIPT.Fall.DROP)
	p.inner = true
	p.storey = 1
	p.drop = Y2 - SLAB - 0.35

	var edge: = AABB(lo - Vector3(0.9, 1.5, 0.9), (hi - lo) + Vector3(1.8, 1.5, 1.8))
	var by: Array = []
	for b in bearing1:
		if b.aabb.intersects(edge) and not AABB(bx.position + Vector3(0.5, -1.0, 0.5), bx.size + Vector3(-1.0, 2.0, -1.0)).intersects(b.aabb):
			by.append(b)
	if by.is_empty():
		for b in bearing1:
			if b.aabb.intersects(edge):
				by.append(b)
	P.held(p, by, P_SCRIPT.Rule.HALF)
	_begin(p)
	M.shelter = true
	M.level(lo.x, lo.z, hi.x, hi.z, hi.y, layer, kind)
	M.level(lo.x, lo.z, hi.x, hi.z, lo.y, L.plaster, K.CEILING, true)
	M.shelter = false
	_begin_broken(p)

	var c: = bx.get_center()
	var ring: = [Vector3(lo.x + 0.4, 0, lo.z + 0.4), Vector3(hi.x - 0.4, 0, lo.z + 0.4), Vector3(hi.x - 0.4, 0, hi.z - 0.4), 
		Vector3(lo.x + 0.4, 0, hi.z - 0.4)]
	M.pyramid(ring, 0.03, Vector3(c.x + _rng.randf_range(-1.0, 1.0), 1.1, c.z + _rng.randf_range(-1.0, 1.0)), L.rubble, 
		K.RUBBLE)
	for j in 6:
		var basis: = Basis.from_euler(Vector3(_rng.randf_range(-0.7, 0.7), _rng.randf() * TAU, _rng.randf_range(-0.7, 0.7)))
		var q: = Vector3(_rng.randf_range(lo.x + 0.8, hi.x - 0.8), _rng.randf_range(0.3, 0.9), _rng.randf_range(lo.z + 0.8, hi.z - 0.8))
		M.box_turned(q, Vector3(_rng.randf_range(1.0, 2.4), 0.4, _rng.randf_range(0.8, 1.8)), basis, layer, kind)
	M.piece(0, Vector4.ZERO, ParlMesh.ALWAYS)
	P.shape(p, bx)
	floors.append(p)













func _thresholds() -> void :
	if not P_ROUTE.front_on:
		return
	var n: = 0
	for i in floors.size():
		var aa: AABB = floors[i].aabb
		for j in range(i + 1, floors.size()):
			var bb: AABB = floors[j].aabb

			var ox0: = maxf(aa.position.x, bb.position.x)
			var ox1: = minf(aa.end.x, bb.end.x)
			var gz0: = minf(aa.end.z, bb.end.z)
			var gz1: = maxf(aa.position.z, bb.position.z)
			if ox1 - ox0 > 0.3 and gz1 - gz0 > 0.02 and gz1 - gz0 <= 1.2:
				_strip(floors[i], ox0, gz0, ox1, gz1)
				n += 1
				continue

			var oz0: = maxf(aa.position.z, bb.position.z)
			var oz1: = minf(aa.end.z, bb.end.z)
			var gx0: = minf(aa.end.x, bb.end.x)
			var gx1: = maxf(aa.position.x, bb.position.x)
			if oz1 - oz0 > 0.3 and gx1 - gx0 > 0.02 and gx1 - gx0 <= 1.2:
				_strip(floors[i], gx0, oz0, gx1, oz1)
				n += 1


	for f in floors:
		if f.aabb.has_point(Vector3(0.0, Y2 - 0.1, - T - 0.5)):
			_strip(f, -12.0, - T, 12.0, 0.0, false)
			n += 1
			break
	M.piece(0, Vector4.ZERO, ParlMesh.ALWAYS)
	P.set_meta("thresholds", n)





func _strip(owner, x0: float, z0: float, x1: float, z1: float, drawn: = true) -> void :
	P.shape(owner, AABB(Vector3(x0, Y2 - SLAB, z0), Vector3(x1 - x0, SLAB, z1 - z0)))
	if not drawn:
		return
	_begin(owner)
	M.shelter = true
	M.level(x0, z0, x1, z1, Y2, L.floor_stone, K.CHECKER)
	M.shelter = false






func _inner_stair() -> void :
	var stone: int = L.ashlar
	var rise: = Y2 / float(IS_STEPS)
	var go: = (IS_X1 - IS_X0) / float(IS_STEPS)
	M.piece(0, Vector4.ZERO, ParlMesh.ALWAYS)
	M.shelter = true
	for k in IS_STEPS:
		var x0: = IS_X0 + float(k) * go
		var x1: = x0 + go
		var y1: = float(k + 1) * rise
		M.level(x0, IS_Z0, x1, IS_Z1, y1, L.floor_stone, K.FLOOR)
		M.shade = 0.68
		M.wall(Vector3(x0, 0, IS_Z0), Vector3(x0, 0, IS_Z1), y1 - rise, y1, Vector3.LEFT, stone, K.TRIM)
		M.shade = 1.0

	for zz: float in [IS_Z0, IS_Z1]:
		var nn: = Vector3(0, 0, -1) if zz == IS_Z0 else Vector3(0, 0, 1)
		var pts: = [Vector3(IS_X0, 0.0, zz), Vector3(IS_X1, 0.0, zz), Vector3(IS_X1, Y2 - SLAB, zz), Vector3(IS_X0, rise, zz)]
		M.poly(pts, nn, Vector3.RIGHT, Vector3.UP, L.plaster, K.PAINT_PALE)
		M.beam(Vector3(IS_X0, rise + 0.5, zz + nn.z * 0.0), Vector3(IS_X1, Y2 + 0.5, zz), 0.16, 1.0, stone, K.TRIM, true)

	if solid_stairs:
		M.quad(Vector3(IS_X1 - 0.03, 0.0, IS_Z0), Vector3(IS_X1 - 0.03, 0.0, IS_Z1), Vector3(IS_X1 - 0.03, Y2 - SLAB, IS_Z1), 
			Vector3(IS_X1 - 0.03, Y2 - SLAB, IS_Z0), Vector3.RIGHT, Vector2(IS_Z0, 0.0), Vector2(IS_Z1, 0.0), 
			Vector2(IS_Z1, Y2 - SLAB), Vector2(IS_Z0, Y2 - SLAB), Vector3.BACK, L.plaster, K.PAINT_PALE)
	M.shelter = false

	var run: = IS_X1 - IS_X0
	var length: = sqrt(run * run + Y2 * Y2)
	var ang: = atan2(Y2, run)
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = Vector3(length, 0.4, IS_Z1 - IS_Z0)
	cs.shape = bs
	cs.transform = Transform3D(Basis(Vector3.BACK, ang), Vector3((IS_X0 + IS_X1) * 0.5, Y2 * 0.5 - 0.2 * cos(ang), 
		(IS_Z0 + IS_Z1) * 0.5))
	P.body.add_child(cs)
	P.ground_box(null, AABB(Vector3(IS_X0, 0.0, IS_Z0), Vector3(run - 0.4, 1.2, IS_Z1 - IS_Z0)), {"phantom": true, "walk": true})

	var well_floor = null
	for f in floors:
		if f.aabb.has_point(Vector3((IS_X0 + IS_X1) * 0.5, Y2 - 0.1, IS_Z1 + 0.5)):
			well_floor = f
	var rails: = [[Vector3(IS_X0, Y2, IS_Z1), Vector3(IS_X1, Y2, IS_Z1)], [Vector3(IS_X0, Y2, IS_Z0), Vector3(IS_X1, Y2, IS_Z0)], 
		[Vector3(IS_X0, Y2, IS_Z0), Vector3(IS_X0, Y2, IS_Z1)]]
	for rl: Array in rails:
		var a: Vector3 = rl[0]
		var b: Vector3 = rl[1]
		var lo: = a.min(b) - Vector3(0.12, 0.0, 0.12)
		var hi: = a.max(b) + Vector3(0.12, 1.0, 0.12)
		var p = P.piece(P_SCRIPT.Role.WALL, AABB(lo, hi - lo), 2.5, P_SCRIPT.Fall.BURST)
		p.inner = true
		p.storey = 1
		p.drop = Y2
		if well_floor != null:
			P.held(p, [well_floor], P_SCRIPT.Rule.ANY)
		_begin(p)
		M.shelter = true
		M.box(lo + Vector3(0, 0.88, 0), hi, stone, K.TRIM, 31)
		var nb: = int(a.distance_to(b) / 0.4)
		for k in nb:
			var q: = a.lerp(b, (float(k) + 0.5) / float(nb))
			M.prism(ParlMesh.ring_of(q, 0.08, 6, 0.0), Y2, Y2 + 0.88, stone, K.TRIM, false)
		M.shelter = false
		P.shape(p, AABB(lo, hi - lo))

	var zc: = (IS_Z0 + IS_Z1) * 0.5
	P.flights.append({"lanes": [[P.wp(Vector3(IS_X0 - 1.3, 0.0, zc)), P.wp(Vector3(IS_X0 + 0.1, 0.0, zc)), 
		P.wp(Vector3(IS_X1 - 0.1, Y2, zc)), P.wp(Vector3(IS_X1 + 1.3, Y2, zc))]], "grand": false})



func _tie_upper() -> void :
	for p in P.pieces:
		if p.storey != 1 or not (p.role == P_SCRIPT.Role.IWALL or p.role == P_SCRIPT.Role.IPIER):
			continue
		if not p.held_by.is_empty():
			continue
		var foot: AABB = AABB(p.aabb.position - Vector3(0.2, 0.6, 0.2), Vector3(p.aabb.size.x + 0.4, 0.8, p.aabb.size.z + 0.4))
		var by: Array = []
		for f in floors:
			if f.aabb.intersects(foot):
				by.append(f)
		if not by.is_empty():
			P.held(p, by, P_SCRIPT.Rule.HALF)




func _roofs() -> void :
	var rise: = tan(deg_to_rad(ROOF_PITCH))
	var ridge: = EAVE + 0.25 + (D * 0.5 - T * 0.5) * rise
	P.set_meta("ridge", ridge)
	for s: float in [-1.0, 1.0]:
		var fr: Run = runs["front_r" if s > 0.0 else "front_l"]
		var bk: Run = runs["back"]

		for i in 9:
			var x0: = (12.0 + 4.0 * float(i)) * s
			var x1: = (16.0 + 4.0 * float(i)) * s
			var lo_x: = minf(x0, x1)
			var hi_x: = maxf(x0, x1)
			var mid_x: = (lo_x + hi_x) * 0.5
			for side in 2:
				var z_e: = - T * 0.5 if side == 0 else - D + T * 0.5
				var z_r: = - D * 0.5
				var a: = AABB(Vector3(lo_x, EAVE, minf(z_e, z_r)), Vector3(hi_x - lo_x, ridge - EAVE, absf(z_r - z_e)))
				var out: = Vector2(0.0, 1.0 if side == 0 else -1.0)
				var p = P.piece(P_SCRIPT.Role.ROOF, a, 1.8, P_SCRIPT.Fall.DROP, out)
				p.drop = EAVE - Y2 + 1.0

				var se: = Vector3((lo_x + hi_x) * 0.5, EAVE + 0.25, z_e)
				var sr: = Vector3((lo_x + hi_x) * 0.5, ridge, z_r)
				var s_up: = (sr - se).normalized()
				var s_n: = Vector3.RIGHT.cross(s_up).normalized()
				if s_n.y < 0.0:
					s_n = - s_n
				p.set_meta("slab", [(se + sr) * 0.5 - s_n * 0.05, Vector3(hi_x - lo_x, (sr - se).length(), 0.1), 
					Basis(Vector3.RIGHT, s_up, s_n)])

				var under = _tier3_at(fr if side == 0 else bk, mid_x)
				if under != null:
					P.held(p, [under], P_SCRIPT.Rule.ANY)
				_begin(p)
				_slope(lo_x, hi_x, z_e, z_r, ridge, side == 0)
				_begin_broken(p)
				_rafters(lo_x, hi_x, z_e, z_r, ridge)
				M.piece(0, Vector4.ZERO, ParlMesh.ALWAYS)

				var mid_z: = (z_e + z_r) * 0.5
				var run: = Vector3(0.0, ridge - EAVE - 0.25, z_r - z_e)
				var rn: = run.normalized()
				var basis: = Basis(Vector3.RIGHT, rn.cross(Vector3.RIGHT).normalized(), rn)
				var mid_y: = (EAVE + 0.25 + ridge) * 0.5
				P.shape(p, AABB(Vector3(mid_x - (hi_x - lo_x) * 0.5, mid_y - 0.15, mid_z - run.length() * 0.5), 
					Vector3(hi_x - lo_x, 0.3, run.length())), P.roof_body, basis)

		_gable(12.0 * s, s, ridge, false)
		_gable((HL - 0.55) * s, s, ridge, true)

	var deck_y: = EAVE + 0.18
	var deck = P.piece(P_SCRIPT.Role.ROOF, AABB(Vector3(-12.0, EAVE - 0.2, - D + T), Vector3(24.0, 0.4, D - T * 2.0)), 
		2.5, P_SCRIPT.Fall.DROP)
	deck.drop = EAVE - Y2 + 1.0
	var piers: Array = P.get_meta("rotunda_piers")
	P.held(deck, piers[1], P_SCRIPT.Rule.HALF)
	_begin(deck)
	M.level(-12.0, - D + T, 12.0, - T, deck_y, L.floor_stone, K.FLOOR)
	P.shape(deck, AABB(Vector3(-12.0, EAVE - 0.2, - D + T), Vector3(24.0, 0.4, D - T * 2.0)), P.roof_body)



func _tier3_at(r: Run, x: float):
	for i in r.bays:
		var p = r.tiers[3][i]
		if x >= p.aabb.position.x - 0.01 and x <= p.aabb.end.x + 0.01:
			return p
	return null




func _slope(x0: float, x1: float, z_e: float, z_r: float, ridge: float, front: bool) -> void :
	var y_e: = EAVE + 0.25
	var a: = Vector3(x0, y_e, z_e)
	var b: = Vector3(x1, y_e, z_e)
	var c: = Vector3(x1, ridge, z_r)
	var d: = Vector3(x0, ridge, z_r)
	var up: = (d - a)
	var nn: = Vector3.RIGHT.cross(up).normalized()
	if nn.y < 0.0:
		nn = - nn
	var sl: = up.length()
	M.quad(a, b, c, d, nn, Vector2(x0, 0.0), Vector2(x1, 0.0), Vector2(x1, sl), Vector2(x0, sl), Vector3.RIGHT, 
		L.roof_tile, K.ROOF)

	M.shelter = true
	M.quad(a + Vector3(0, -0.12, 0), b + Vector3(0, -0.12, 0), c + Vector3(0, -0.12, 0), d + Vector3(0, -0.12, 0), - nn, 
		Vector2(x0, 0.0), Vector2(x1, 0.0), Vector2(x1, sl), Vector2(x0, sl), Vector3.RIGHT, L.wood_dark, K.WOOD)
	M.shelter = false

	if front:
		M.box(Vector3(x0, ridge - 0.1, z_r - 0.16), Vector3(x1, ridge + 0.18, z_r + 0.16), L.roof_tile, K.ROOF, 4 | 8 | 16)

		var n: = int((x1 - x0) / 1.0)
		for k in n:
			var x: = x0 + (float(k) + 0.5) * (x1 - x0) / float(n)
			M.box(Vector3(x - 0.03, ridge + 0.18, z_r - 0.03), Vector3(x + 0.03, ridge + 0.62, z_r + 0.03), L.iron, 
				K.IRON, 15 | 16)

	if int(absf(x0 + x1) * 0.5 / 4.0) % 2 == 0:
		var mx: = (x0 + x1) * 0.5
		var f: = 0.3
		var base: = a.lerp(d, f) + Vector3(mx - x0, 0, 0)
		var dz: = signf(z_e - z_r)
		var hw: = 0.75
		var dh: = 1.7
		var face_z: = base.z + dz * 0.0
		var top: = base.y + dh
		var fn: = Vector3(0, 0, dz)
		var bz: = base.z - dz * 1.6
		M.quad(Vector3(mx - hw, base.y, face_z), Vector3(mx + hw, base.y, face_z), Vector3(mx + hw, top, face_z), 
			Vector3(mx - hw, top, face_z), fn, Vector2( - hw, 0), Vector2(hw, 0), Vector2(hw, dh), Vector2( - hw, dh), 
			Vector3.RIGHT, L.ashlar, K.TRIM)
		M.tri(Vector3(mx - hw - 0.1, top, face_z), Vector3(mx + hw + 0.1, top, face_z), Vector3(mx, top + 0.9, face_z), 
			fn, Vector2( - hw, 0), Vector2(hw, 0), Vector2(0, 0.9), Vector3.RIGHT, L.ashlar, K.TRIM)
		M.quad(Vector3(mx - hw * 0.55, base.y + 0.3, face_z + dz * 0.02), Vector3(mx + hw * 0.55, base.y + 0.3, 
			face_z + dz * 0.02), Vector3(mx + hw * 0.55, top - 0.15, face_z + dz * 0.02), Vector3(mx - hw * 0.55, 
			top - 0.15, face_z + dz * 0.02), fn, Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1), 
			Vector3.RIGHT, L.slate, K.GLASS)
		for sgn: float in [-1.0, 1.0]:
			var p0: = Vector3(mx + sgn * (hw + 0.1), top, face_z)
			var p1: = Vector3(mx, top + 0.9, face_z)
			var p2: = Vector3(mx, top + 0.9, bz)
			var p3: = Vector3(mx + sgn * (hw + 0.1), top - 0.3, bz)
			var rn: = (p1 - p0).cross(p3 - p0).normalized()
			if rn.y < 0.0:
				rn = - rn
			M.quad(p0, p1, p2, p3, rn, Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1), Vector3.RIGHT, 
				L.roof_tile, K.ROOF)
			M.quad(Vector3(mx + sgn * hw, base.y, face_z), Vector3(mx + sgn * hw, base.y - 0.4, bz), 
				Vector3(mx + sgn * hw, top - 0.3, bz), Vector3(mx + sgn * hw, top, face_z), Vector3(sgn, 0, 0), 
				Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1), Vector3.BACK, L.slate, K.SLATE)



func _rafters(x0: float, x1: float, z_e: float, z_r: float, ridge: float) -> void :
	var y_e: = EAVE + 0.25
	for k in 3:
		var x: = lerpf(x0 + 0.3, x1 - 0.3, float(k) / 2.0)
		var cut: = _rng.randf_range(0.25, 0.7)
		var a: = Vector3(x, y_e, z_e)
		var b: = Vector3(x, lerpf(y_e, ridge, cut), lerpf(z_e, z_r, cut))
		M.beam(a, b, 0.16, 0.22, L.wood_dark, K.CORE, true)
	M.beam(Vector3(x0, ridge, z_r), Vector3(x1, ridge - _rng.randf_range(0.2, 1.2), z_r), 0.22, 0.26, L.wood_dark, K.CORE, 
		true)




func _gable(x: float, s: float, ridge: float, end: bool) -> void :
	var stone: int = L.ashlar
	var t: = 0.8
	var top: = ridge + 0.9
	var a: = AABB(Vector3(x - t * 0.5, EAVE, - D), Vector3(t, top - EAVE, D))
	var p = P.piece(P_SCRIPT.Role.GABLE, a, 6.0, P_SCRIPT.Fall.TOPPLE, Vector2(s, 0.0))
	p.drop = EAVE

	p.set_meta("tri", [Vector3(x, EAVE, - T * 0.4), Vector3(x, EAVE, - D + T * 0.4), Vector3(x, top, - D * 0.5)])
	var under: Array = []
	var r: Run = runs["end_r" if s > 0.0 else "end_l"]
	if end:
		for i in r.bays:
			under.append(r.tiers[3][i])
	else:
		for f in floors:
			if absf(f.aabb.get_center().x - x) < 3.0:
				under.append(f)
	P.held(p, under, P_SCRIPT.Rule.HALF)
	_begin(p)
	var face_x: = x + s * t * 0.5 if end else x - s * t * 0.5
	var fn: = Vector3(s if end else - s, 0.0, 0.0)
	for side: float in [1.0, -1.0]:
		var fx: = x + side * t * 0.5
		var nn: = Vector3(side, 0.0, 0.0)
		var pts: = [Vector3(fx, EAVE, - T * 0.4), Vector3(fx, EAVE, - D + T * 0.4), Vector3(fx, top, - D * 0.5)]
		if side < 0.0:
			pts.reverse()
		M.poly(pts, nn, Vector3.BACK, Vector3.UP, stone, K.STONE)

	for zz: float in [ - T * 0.2, - D + T * 0.2]:
		M.beam(Vector3(x, EAVE + 0.3, zz), Vector3(x, top + 0.2, - D * 0.5), t + 0.24, 0.3, stone, K.TRIM, true)
	if end:

		var gw: = 3.2
		var g0: = EAVE + 0.9
		var g1: = EAVE + 5.4
		var arch: = _arch( - D * 0.5, gw, g1, 0.78, 6)
		var ring: Array = [Vector3(face_x + s * 0.01, g0, - D * 0.5 - gw * 0.5), Vector3(face_x + s * 0.01, g0, - D * 0.5 + gw * 0.5)]
		for i in range(arch.size() - 1, -1, -1):
			var q: Vector2 = arch[i]
			ring.append(Vector3(face_x + s * 0.01, q.y, q.x))
		if s < 0.0:
			ring.reverse()
		M.poly(ring, fn, Vector3.BACK, Vector3.UP, L.slate, K.GLASS)
		var prev: = Vector3.INF
		for q: Vector2 in arch:
			var w3: = Vector3(face_x + s * 0.06, q.y, q.x)
			if prev != Vector3.INF:
				M.beam(prev, w3, 0.16, 0.16, stone, K.TRIM)
			prev = w3
		M.beam(Vector3(face_x + s * 0.05, g0, - D * 0.5), Vector3(face_x + s * 0.05, g1 + 1.2, - D * 0.5), 0.14, 0.14, 
			stone, K.TRIM)
	_draw_pinnacle(Vector3(x, top, - D * 0.5), Vector3.BACK, Vector3.RIGHT, 0.7, 3.6)
	_wreck_lump(p, 1.4)
	P.shape(p, a)




func _drum_and_dome() -> void :
	var stone: int = L.ashlar
	var c: = Vector3(0.0, 0.0, RZ)
	var ang0: = PI / 8.0
	var piers: Array = P.get_meta("rotunda_piers")
	var corners: Array = []
	var faces: Array = []

	for k in 8:
		var a: = ang0 + TAU * float(k) / 8.0
		var q: = c + Vector3(cos(a), 0.0, sin(a)) * RR
		var bx: = AABB(q + Vector3(-1.1, EAVE, -1.1), Vector3(2.2, DRUM_TOP - EAVE, 2.2))
		var out: = Vector2(cos(a), sin(a))
		var p = P.piece(P_SCRIPT.Role.DRUM_CORNER, bx, TOUGH_ROTUNDA, P_SCRIPT.Fall.TOPPLE, out)
		p.drop = EAVE
		P.held(p, [piers[1][k]], P_SCRIPT.Rule.ANY)
		_begin(p)
		var ring: = ParlMesh.ring_of(q + Vector3(cos(a), 0, sin(a)) * 0.35, 0.95, 4, a + PI / 4.0)
		M.prism(ring, EAVE, DRUM_TOP - 0.6, stone, K.STONE, false)
		_draw_pinnacle(q + Vector3(cos(a), 0, sin(a)) * 0.35 + Vector3(0, DRUM_TOP - 0.6, 0), Vector3( - sin(a), 0, cos(a)), 
			Vector3(cos(a), 0, sin(a)), 1.0, 5.0)
		_wreck_lump(p, 1.6)
		P.shape(p, bx)
		corners.append(p)

	for k in 8:
		var a0: = ang0 + TAU * float(k) / 8.0
		var a1: = ang0 + TAU * float(k + 1) / 8.0
		var q0: = c + Vector3(cos(a0), 0.0, sin(a0)) * RR
		var q1: = c + Vector3(cos(a1), 0.0, sin(a1)) * RR
		var r: = Run.new()
		r.a = Vector2(q0.x, q0.z)
		var dd: = Vector2(q1.x - q0.x, q1.z - q0.z)
		r.length = dd.length()
		r.d = dd / r.length
		r.n = Vector2(r.d.y, - r.d.x)
		if r.n.dot(Vector2(q0.x - c.x, q0.z - c.z)) < 0.0:
			r.n = - r.n
		r.t = 0.9
		r.bays = 1
		r.bw = r.length
		var mid: = (q0 + q1) * 0.5
		var bx: = AABB(mid + Vector3(-2.6, EAVE, -2.6), Vector3(5.2, DRUM_TOP - EAVE, 5.2))
		var p = P.piece(P_SCRIPT.Role.DRUM, bx, 9.0, P_SCRIPT.Fall.TOPPLE, r.n)
		p.drop = EAVE

		p.set_meta("slab", [r.pt(r.length * 0.5, - r.t * 0.5, (EAVE + DRUM_TOP) * 0.5), Vector3(r.length, DRUM_TOP - EAVE, r.t), 
			Basis(r.dv(), Vector3.UP, r.nv())])
		P.held(p, [corners[k], corners[(k + 1) % 8]], P_SCRIPT.Rule.ANY)
		var o: = {"c": r.length * 0.5, "w": 2.2, "sill": EAVE + 1.6, "spring": DRUM_TOP - 3.6, "glass": true, "lights": 2}
		o["arch"] = _arch(float(o.c), float(o.w), float(o.spring))
		o["apex"] = (o.arch[o.arch.size() / 2] as Vector2).y
		_begin(p)
		_holed(r, 0.0, r.length, EAVE, DRUM_TOP, 0.0, r.nv(), o, stone, K.STONE)
		M.shelter = true
		_holed(r, 0.0, r.length, EAVE, DRUM_TOP, - r.t, - r.nv(), o, L.plaster, K.PAINT_BLUE)
		M.shelter = false
		_reveal(r, o, 0.0, - r.t, stone, K.TRIM)
		_surround(r, o)
		_draw_window(r, o)

		var cb0: = r.pt(0.0, 0.0, DRUM_TOP - 0.5)
		var cb1: = r.pt(r.length, 0.0, DRUM_TOP - 0.5)
		M.beam(cb0 + r.nv() * 0.15, cb1 + r.nv() * 0.15, 0.4, 0.5, stone, K.TRIM)
		_wreck_lump(p, 1.2)
		P.shape(p, AABB(mid + Vector3(-1.5, EAVE, -1.5), Vector3(3.0, DRUM_TOP - EAVE, 3.0)))
		faces.append(p)

	var rings: = 9
	var prof: Array = []
	for j in rings + 1:
		var f: = float(j) / float(rings)

		var rad: = RR + 0.4
		var k2: = 1.25
		var e: = k2 * rad - rad
		var ta: = acos( - e / (k2 * rad))
		var th: = lerpf(PI, ta, f)
		var xr: = e + k2 * rad * cos(th)
		var yy: = k2 * rad * sin(th) * ((DOME_TOP - DRUM_TOP) / (k2 * rad * sin(ta)))
		prof.append(Vector2(absf(xr), DRUM_TOP + yy))
	var segs_lower: Array = []
	var segs_upper: Array = []


	var dome_ring = P.piece(P_SCRIPT.Role.DOME, AABB(c + Vector3(-0.5, DRUM_TOP - 0.2, -0.5), Vector3(1.0, 0.2, 1.0)), 1000000.0, 
		P_SCRIPT.Fall.NONE)
	P.held(dome_ring, corners, P_SCRIPT.Rule.COUNT, 3)
	for k in 8:
		for half in 2:
			var j0: = 0 if half == 0 else 5
			var j1: = 5 if half == 0 else rings
			var a0: = ang0 + TAU * float(k) / 8.0
			var a1: = ang0 + TAU * float(k + 1) / 8.0
			var am: = (a0 + a1) * 0.5
			var rmax: float = (prof[j0] as Vector2).x
			var bx: = AABB(c + Vector3(minf(cos(a0), cos(a1)) * rmax - 0.5, (prof[j0] as Vector2).y, 
				minf(sin(a0), sin(a1)) * rmax - 0.5), Vector3(absf(cos(a1) - cos(a0)) * rmax + 1.0, 
				(prof[j1] as Vector2).y - (prof[j0] as Vector2).y, absf(sin(a1) - sin(a0)) * rmax + 1.0))
			var p = P.piece(P_SCRIPT.Role.DOME, bx, 3.2, P_SCRIPT.Fall.DROP, Vector2(cos(am), sin(am)))
			p.drop = (prof[j0] as Vector2).y - Y2 + 0.5
			if half == 0:
				P.held(p, [corners[k], corners[(k + 1) % 8], faces[k]], P_SCRIPT.Rule.HALF)
				P.needs(p, [dome_ring])
				segs_lower.append(p)
			else:
				P.needs(p, [segs_lower[k], dome_ring])
				segs_upper.append(p)
			_begin(p)
			for j in range(j0, j1):
				var r0: float = (prof[j] as Vector2).x
				var r1: float = (prof[j + 1] as Vector2).x
				var y0: float = (prof[j] as Vector2).y
				var y1: float = (prof[j + 1] as Vector2).y
				var p00: = c + Vector3(cos(a0) * r0, y0, sin(a0) * r0)
				var p10: = c + Vector3(cos(a1) * r0, y0, sin(a1) * r0)
				var p11: = c + Vector3(cos(a1) * r1, y1, sin(a1) * r1)
				var p01: = c + Vector3(cos(a0) * r1, y1, sin(a0) * r1)
				var nn: = (p10 - p00).cross(p01 - p00).normalized()
				if nn.dot(Vector3(cos(am), 0, sin(am))) < 0.0 and nn.y < 0.9:
					nn = - nn
				if nn.y < 0.0 and j > j0:
					nn = - nn
				var sl: = (p01 - p00).length()
				var w0: = (p10 - p00).length()
				var w1: = (p11 - p01).length()
				var acc: = float(j) * sl
				M.quad(p00, p10, p11, p01, nn, Vector2( - w0 * 0.5, acc), Vector2(w0 * 0.5, acc), Vector2(w1 * 0.5, acc + sl), 
					Vector2( - w1 * 0.5, acc + sl), (p10 - p00).normalized(), L.copper, K.COPPER)

				M.shelter = true
				M.quad(p00 - nn * 0.2, p10 - nn * 0.2, p11 - nn * 0.2, p01 - nn * 0.2, - nn, Vector2(0, 0), Vector2(1, 0), 
					Vector2(1, 1), Vector2(0, 1), (p10 - p00).normalized(), L.plaster, K.PAINT_BLUE)
				M.shelter = false

				M.beam(p00 + Vector3(cos(a0), 0, sin(a0)) * 0.12, p01 + Vector3(cos(a0), 0, sin(a0)) * 0.12, 0.34, 0.3, 
					stone, K.TRIM)

			if half == 0 and k % 2 == 0:
				var j: = 2
				var rr: float = (prof[j] as Vector2).x
				var yy: float = (prof[j] as Vector2).y
				var lc: = c + Vector3(cos(am) * (rr + 0.2), yy, sin(am) * (rr + 0.2))
				var fn: = Vector3(cos(am), 0, sin(am))
				var side: = fn.cross(Vector3.UP)
				M.quad(lc - side * 0.5, lc + side * 0.5, lc + side * 0.5 + Vector3(0, 1.4, 0), lc - side * 0.5 + Vector3(0, 1.4, 0), 
					fn, Vector2(0, 0), Vector2(1, 0), Vector2(1, 1.4), Vector2(0, 1.4), side, L.ashlar, K.TRIM)
				M.tri(lc - side * 0.6 + Vector3(0, 1.4, 0), lc + side * 0.6 + Vector3(0, 1.4, 0), lc + Vector3(0, 2.2, 0), fn, 
					Vector2(0, 0), Vector2(1.2, 0), Vector2(0.6, 0.8), side, L.ashlar, K.TRIM)
				M.quad(lc - side * 0.3 + fn * 0.02 + Vector3(0, 0.2, 0), lc + side * 0.3 + fn * 0.02 + Vector3(0, 0.2, 0), 
					lc + side * 0.3 + fn * 0.02 + Vector3(0, 1.25, 0), lc - side * 0.3 + fn * 0.02 + Vector3(0, 1.25, 0), fn, 
					Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1), side, L.slate, K.GLASS)
			_begin_broken(p)

			var fl: = c + Vector3(cos(am), 0, sin(am)) * 4.0
			var ring: = ParlMesh.ring_of(fl, 2.4, 6, am)
			M.pyramid(ring, Y2 + 0.02, fl + Vector3(0, Y2 + 1.3, 0), L.rubble, K.RUBBLE)
			for jj in 3:
				var basis: = Basis.from_euler(Vector3(_rng.randf_range(-0.8, 0.8), _rng.randf() * TAU, _rng.randf_range(-0.8, 0.8)))
				M.box_turned(fl + Vector3(_rng.randf_range(-1.5, 1.5), Y2 + 0.5, _rng.randf_range(-1.5, 1.5)), 
					Vector3(2.2, 0.08, 1.4), basis, L.copper, K.COPPER)
			M.piece(0, Vector4.ZERO, ParlMesh.ALWAYS)
			P.shape(p, AABB(bx.get_center() - Vector3(1.0, 0.3, 1.0), Vector3(2.0, 0.6, 2.0)), P.roof_body)

	for k in 8:
		var lo_k = segs_lower[k]
		lo_k.held_by.append(segs_lower[(k + 7) % 8].id)
		lo_k.held_by.append(segs_lower[(k + 1) % 8].id)
		P.held(segs_upper[k], [segs_upper[(k + 7) % 8], segs_upper[(k + 1) % 8]], P_SCRIPT.Rule.HALF)

	var lt: = AABB(c + Vector3(-2.2, DOME_TOP - 0.5, -2.2), Vector3(4.4, LANTERN_TOP - DOME_TOP + 0.5, 4.4))
	var lan = P.piece(P_SCRIPT.Role.LANTERN, lt, 3.0, P_SCRIPT.Fall.TOPPLE, Vector2(1, 0))
	lan.drop = DOME_TOP - Y2
	P.held(lan, segs_upper, P_SCRIPT.Rule.COUNT, 3)
	_begin(lan)
	var lr: = 1.9
	M.prism(ParlMesh.ring_of(c + Vector3(0, 0, 0), lr + 0.2, 8, ang0), DOME_TOP - 0.6, DOME_TOP, stone, K.TRIM, true)
	for k in 8:
		var a: = ang0 + TAU * float(k) / 8.0
		var q: = c + Vector3(cos(a), 0, sin(a)) * lr
		M.box(q + Vector3(-0.2, DOME_TOP, -0.2), q + Vector3(0.2, LANTERN_TOP - 1.0, 0.2), stone, K.TRIM, 15)
	M.prism(ParlMesh.ring_of(c, lr + 0.25, 8, ang0), LANTERN_TOP - 1.0, LANTERN_TOP - 0.6, stone, K.TRIM, true)
	M.pyramid(ParlMesh.ring_of(c, lr + 0.1, 8, ang0), LANTERN_TOP - 0.6, c + Vector3(0, LANTERN_TOP, 0), L.copper, K.COPPER)
	P.shape(lan, lt, P.roof_body)
	_wreck_lump(lan, 1.0)

	var sa: = AABB(c + Vector3(-1.4, LANTERN_TOP - 0.4, -1.4), Vector3(2.8, SPIRE_TOP - LANTERN_TOP + 3.6, 2.8))
	var sp = P.piece(P_SCRIPT.Role.SPIRE, sa, 2.0, P_SCRIPT.Fall.TOPPLE, Vector2(0.7, 0.7).normalized())
	sp.drop = LANTERN_TOP - Y2
	P.held(sp, [lan], P_SCRIPT.Rule.ANY)
	_begin(sp)
	M.pyramid(ParlMesh.ring_of(c, 1.2, 8, ang0), LANTERN_TOP - 0.4, c + Vector3(0, SPIRE_TOP, 0), L.copper, K.COPPER)
	M.prism(ParlMesh.ring_of(c + Vector3(0, 0, 0), 0.38, 8, 0.0), SPIRE_TOP - 0.4, SPIRE_TOP + 0.3, L.copper, K.GILT, true)
	M.box(c + Vector3(-0.05, SPIRE_TOP + 0.3, -0.05), c + Vector3(0.05, SPIRE_TOP + 3.4, 0.05), L.iron, K.IRON, 15 | 16)
	var fl0: = c + Vector3(0.05, SPIRE_TOP + 2.2, 0)
	M.quad(fl0, fl0 + Vector3(1.9, -0.12, 0.08), fl0 + Vector3(1.9, 1.0, 0.1), fl0 + Vector3(0, 1.15, 0), Vector3.BACK, 
		Vector2(0, 0), Vector2(1.9, 0), Vector2(1.9, 1.1), Vector2(0, 1.1), Vector3.RIGHT, L.plaster, K.CLOTH)
	P.shape(sp, AABB(c + Vector3(-0.5, LANTERN_TOP, -0.5), Vector3(1.0, SPIRE_TOP - LANTERN_TOP, 1.0)), P.roof_body)








func _loggia() -> void :
	var stone: int = L.ashlar

	M.piece(0, Vector4.ZERO, ParlMesh.ALWAYS)
	M.level(-12.0, 0.0, 12.0, PAV_Z, Y2, L.floor_stone, K.CHECKER)
	P.shape(null, AABB(Vector3(-12.0, Y2 - 0.45, 0.0), Vector3(24.0, 0.45, PAV_Z)))
	P.set_meta("loggia", AABB(Vector3(-11.2, Y2, 0.3), Vector3(22.4, 0.1, PAV_Z - 0.6)))
	var pillars: Array = []
	for px: float in [-7.6, -3.6, 3.6, 7.6]:
		var c: = Vector3(px, 0.0, PAV_Z - 0.6)
		var bx: = AABB(c + Vector3(-0.6, Y2, -0.6), Vector3(1.2, EAVE - 1.4 - Y2, 1.2))
		var p = P.piece(P_SCRIPT.Role.PILLAR, bx, 12.0, P_SCRIPT.Fall.TOPPLE, Vector2(0, 1))
		p.drop = Y2
		_begin(p)

		M.prism(ParlMesh.ring_of(c, 0.5, 8, PI / 8.0), Y2 + 0.45, EAVE - 2.4, stone, K.TRIM, false)
		for k in 4:
			var a: = TAU * float(k) / 4.0
			var sc: = c + Vector3(cos(a), 0, sin(a)) * 0.42
			M.prism(ParlMesh.ring_of(sc, 0.16, 6, 0.0), Y2 + 0.45, EAVE - 2.4, stone, K.TRIM, false)
		M.prism(ParlMesh.ring_of(c, 0.72, 8, PI / 8.0), Y2, Y2 + 0.45, stone, K.TRIM, true)
		M.prism(ParlMesh.ring_of(c, 0.78, 8, PI / 8.0), EAVE - 2.4, EAVE - 1.9, stone, K.TRIM, true)
		_wreck_lump(p, 1.0)
		P.shape(p, AABB(c + Vector3(-0.55, Y2, -0.55), Vector3(1.1, EAVE - 1.9 - Y2, 1.1)))
		pillars.append(p)



	P.set_meta("loggia_open_hw", 3.6 - 0.55)

	var r: = Run.new()
	r.a = Vector2(-12.0, PAV_Z)
	r.d = Vector2(1, 0)
	r.n = Vector2(0, 1)
	r.t = 1.2
	r.length = 24.0
	r.bays = 1
	r.bw = 24.0
	var spans: = [[-7.0, -4.2, -1], [-3.0, 3.0, -1], [4.2, 7.0, -1]]
	var arcade = P.piece(P_SCRIPT.Role.ARCADE, AABB(Vector3(-12.0, EAVE - 1.9, PAV_Z - 1.2), Vector3(24.0, 1.9 + 7.5, 1.2)), 
		8.0, P_SCRIPT.Fall.TOPPLE, Vector2(0, 1))
	arcade.drop = Y2
	P.held(arcade, pillars, P_SCRIPT.Rule.COUNT, 2)
	_begin(arcade)

	var y_sp: = EAVE - 1.9
	var prev_t: = 0.0
	for sp: Array in spans:
		var t0: float = float(sp[0]) + 12.0
		var t1: float = float(sp[1]) + 12.0
		var w: = t1 - t0
		var arch: = _arch((t0 + t1) * 0.5, w, y_sp, 0.62 if w > 4.0 else 0.75, 7)
		var o: = {"c": (t0 + t1) * 0.5, "w": w, "sill": y_sp, "spring": y_sp, "arch": arch, "glass": false}
		o["apex"] = (arch[arch.size() / 2] as Vector2).y
		_holed(r, t0, t1, y_sp, EAVE, 0.0, r.nv(), o, stone, K.STONE)
		_holed(r, t0, t1, y_sp, EAVE, - r.t, - r.nv(), o, stone, K.STONE)
		_reveal(r, o, 0.0, - r.t, stone, K.TRIM)
		_surround(r, o)
		_rect(r, prev_t, t0, y_sp, EAVE, 0.0, r.nv(), stone, K.STONE)
		_rect(r, t0, prev_t, y_sp, EAVE, - r.t, - r.nv(), stone, K.STONE)
		prev_t = t1
	_rect(r, prev_t, 24.0, y_sp, EAVE, 0.0, r.nv(), stone, K.STONE)
	_rect(r, 24.0, prev_t, y_sp, EAVE, - r.t, - r.nv(), stone, K.STONE)

	M.box(Vector3(-12.0, EAVE - 0.36, PAV_Z - 0.1), Vector3(12.0, EAVE, PAV_Z + 0.34), stone, K.TRIM, 1 | 2 | 4 | 16 | 32)

	M.level(-8.05, - T, 8.05, PAV_Z - 0.12, EAVE + 0.17, L.floor_stone, K.FLOOR)
	M.shelter = true
	M.level(-8.05, - T, 8.05, PAV_Z - 1.2, EAVE - 0.5, L.plaster, K.CEILING, true)
	M.shelter = false
	P.shape(arcade, AABB(Vector3(-8.05, EAVE - 0.5, - T), Vector3(16.1, 0.67, PAV_Z - 0.12 + T)), P.roof_body)

	for sx: float in [-1.0, 1.0]:
		var t0: = 0.0 if sx < 0.0 else 19.8
		var t1: = 4.2 if sx < 0.0 else 24.0
		var pp = P.piece(P_SCRIPT.Role.WALL, AABB(Vector3(minf(sx * 12.0, sx * 7.8), Y2, PAV_Z - 1.2), Vector3(4.2, y_sp - Y2, 
			1.2)), TOUGH_UP, P_SCRIPT.Fall.TOPPLE, Vector2(0, 1))
		pp.drop = Y2
		_begin(pp)
		_rect(r, t0, t1, Y2, y_sp, 0.0, r.nv(), stone, K.STONE)
		_rect(r, t1, t0, Y2, y_sp, - r.t, - r.nv(), stone, K.STONE)
		var nc: = (t0 + t1) * 0.5
		var niche: = _arch(nc, 1.3, Y2 + 3.6, 0.75, 4)
		var ring: Array = [r.pt(nc - 0.65, 0.015, Y2 + 0.9), r.pt(nc + 0.65, 0.015, Y2 + 0.9)]
		for i in range(niche.size() - 1, -1, -1):
			var q: Vector2 = niche[i]
			ring.append(r.pt(q.x, 0.015, q.y))
		ring.reverse()
		M.poly(ring, r.nv(), r.dv(), Vector3.UP, L.ashlar, K.CORE)
		var fc: = r.pt(nc, 0.3, Y2 + 0.9)
		M.box(fc + Vector3(-0.3, 0, -0.2), fc + Vector3(0.3, 2.0, 0.2), stone, K.TRIM, 31)
		M.box(fc + Vector3(-0.15, 2.0, -0.13), fc + Vector3(0.15, 2.35, 0.13), stone, K.TRIM, 31)
		_wreck_lump(pp, 0.8)
		P.shape(pp, pp.aabb)

	var bal_spans: = [[-7.0, -4.2], [4.2, 7.0]]
	for bs: Array in bal_spans:
		var x0: float = bs[0]
		var x1: float = bs[1]
		var bx: = AABB(Vector3(x0, Y2, PAV_Z - 0.85), Vector3(x1 - x0, 1.05, 0.4))
		var p = P.piece(P_SCRIPT.Role.WALL, bx, 3.0, P_SCRIPT.Fall.BURST, Vector2(0, 1))
		p.drop = Y2
		_begin(p)
		M.box(bx.position + Vector3(0, 0.9, -0.05), bx.end + Vector3(0, 0.0, 0.05), stone, K.TRIM, 31)
		var nb: = int((x1 - x0) / 0.42)
		for k in nb:
			var x: = x0 + (float(k) + 0.5) * (x1 - x0) / float(nb)
			M.prism(ParlMesh.ring_of(Vector3(x, 0, PAV_Z - 0.65), 0.11, 6, 0.0), Y2 + 0.12, Y2 + 0.9, stone, K.TRIM, false)
		M.box(bx.position, Vector3(x1, Y2 + 0.12, bx.end.z), stone, K.TRIM, 31)
		P.shape(p, bx)

		var n_pl: = maxi(1, int((x1 - x0) / 1.4))
		for k in n_pl:
			var x: = x0 + (float(k) + 0.5) * (x1 - x0) / float(n_pl)
			var cp: = _upper_slot(Vector3(x, Y2, PAV_Z - 0.85 - CoverSystem.STANDOFF - 0.05), Vector3(0, 0, -1), 
				CoverPoint.Kind.LOW, Vector3(x, Y2 + 1.05, PAV_Z - 0.65))
			cp.half_width = 0.6
			p.slots.append(cp)

	_loggia_back()

	var gx0: = -8.2
	var gx1: = 8.2
	var g_top: = EAVE + (gx1 - gx0) * 0.5 * tan(deg_to_rad(52.0))
	var ga: = AABB(Vector3(gx0, EAVE, PAV_Z - 0.9), Vector3(gx1 - gx0, g_top - EAVE + 1.0, 0.9))
	var gp = P.piece(P_SCRIPT.Role.GABLE, ga, 6.0, P_SCRIPT.Fall.TOPPLE, Vector2(0, 1))
	gp.drop = EAVE
	gp.set_meta("tri", [Vector3(gx0, EAVE, PAV_Z - 0.5), Vector3(gx1, EAVE, PAV_Z - 0.5), Vector3(0.0, g_top, PAV_Z - 0.5)])
	P.held(gp, [arcade], P_SCRIPT.Rule.ANY)
	_begin(gp)
	var gz: = PAV_Z - 0.1
	M.tri(Vector3(gx0, EAVE, gz), Vector3(gx1, EAVE, gz), Vector3(0, g_top, gz), Vector3.BACK, Vector2(gx0, EAVE), 
		Vector2(gx1, EAVE), Vector2(0, g_top), Vector3.RIGHT, stone, K.STONE)
	M.tri(Vector3(gx1, EAVE, gz - 0.8), Vector3(gx0, EAVE, gz - 0.8), Vector3(0, g_top, gz - 0.8), Vector3.FORWARD, 
		Vector2(gx1, EAVE), Vector2(gx0, EAVE), Vector2(0, g_top), Vector3.LEFT, stone, K.STONE)
	for sx: float in [-1.0, 1.0]:
		var foot: = Vector3(sx * (gx1 + 0.2), EAVE + 0.2, gz - 0.4)
		var head: = Vector3(0, g_top + 0.3, gz - 0.4)
		M.beam(foot, head, 0.5, 1.2, stone, K.TRIM, true)

		for k in 6:
			var f: = (float(k) + 0.5) / 6.0
			var q: = foot.lerp(head, f) + Vector3(0, 0.35, 0.0)
			M.box(q + Vector3(-0.14, -0.1, -0.12), q + Vector3(0.14, 0.22, 0.12), stone, K.TRIM, 31)

	var rc: = Vector3(0, EAVE + (g_top - EAVE) * 0.42, gz + 0.02)
	var rr: = 2.3
	var ring_g: Array = []
	for k in 16:
		var a: = TAU * float(k) / 16.0
		ring_g.append(rc + Vector3(cos(a) * rr, sin(a) * rr, 0.0))
	ring_g.reverse()
	M.poly(ring_g, Vector3.BACK, Vector3.RIGHT, Vector3.UP, L.slate, K.GLASS)
	for k in 16:
		var a0: = TAU * float(k) / 16.0
		var a1: = TAU * float(k + 1) / 16.0
		M.beam(rc + Vector3(cos(a0) * rr, sin(a0) * rr, 0.08), rc + Vector3(cos(a1) * rr, sin(a1) * rr, 0.08), 0.22, 0.2, 
			stone, K.TRIM)
		if k % 2 == 0:
			M.beam(rc + Vector3(0, 0, 0.06), rc + Vector3(cos(a0) * rr, sin(a0) * rr, 0.06), 0.1, 0.14, stone, K.TRIM)
	_draw_pinnacle(Vector3(0, g_top + 0.5, gz - 0.4), Vector3.RIGHT, Vector3.BACK, 0.8, 4.2)
	_wreck_lump(gp, 1.4)
	P.shape(gp, ga)


func _loggia_back() -> void :
	var stone: int = L.ashlar

	var r: = Run.new()
	r.name = "loggia_back"
	r.a = Vector2(-12.0, 0.0)
	r.d = Vector2(1, 0)
	r.n = Vector2(0, 1)
	r.t = T
	r.length = 24.0
	r.bays = 3
	r.bw = 8.0
	r.ops = [[{}, {}, {}], [{}, {}, {}]]
	_op(r, 1, 0, "win2")
	_op(r, 1, 1, "door2")
	_op(r, 1, 2, "win2")
	r.tiers = [[], [], [], []]
	for k in [2, 3]:
		r.tiers[k] = []
		for i in 3:
			var a: = _run_box(r, i * r.bw, (i + 1) * r.bw, - r.t, 0.0, TIERS[k], TIERS[k + 1])
			var p = P.piece(P_SCRIPT.Role.WALL, a, TOUGH_UP, P_SCRIPT.Fall.DROP, Vector2(0, 1))
			p.tier = k
			p.storey = 1
			p.inner = true
			p.drop = TIERS[k]
			r.tiers[k].append(p)
	for i in 3:
		P.held(r.tiers[3][i], [r.tiers[2][i]], P_SCRIPT.Rule.ANY)
	for k in [2, 3]:
		for i in 3:
			var p = r.tiers[k][i]
			_begin(p)
			M.clip_lo = TIERS[k]
			M.clip_hi = TIERS[k + 1]
			var o: Dictionary = r.ops[1][i]
			_holed(r, i * r.bw, (i + 1) * r.bw, Y2, EAVE, 0.0, r.nv(), o, stone, K.STONE)
			M.shelter = true
			_holed(r, i * r.bw, (i + 1) * r.bw, Y2, EAVE, - r.t, - r.nv(), o, L.plaster, K.PAINT_RED)
			M.shelter = false
			if not o.is_empty():
				_reveal(r, o, 0.0, - r.t, stone, K.TRIM)
				_surround(r, o)
			M.clip_lo = - INF
			M.clip_hi = INF
			_body_tier(r, k, i, p)
	for i in 3:
		var o: Dictionary = r.ops[1][i]
		var wp = P.piece(P_SCRIPT.Role.WINDOW if bool(o.glass) else P_SCRIPT.Role.DOOR, 
			_run_box(r, float(o.c) - float(o.w) * 0.5, float(o.c) + float(o.w) * 0.5, - r.t * 0.6, -0.2, float(o.sill), 
			float(o.apex)), 1.2, P_SCRIPT.Fall.BURST, Vector2(0, 1))
		P.held(wp, [r.tiers[2][i], r.tiers[3][i]], P_SCRIPT.Rule.ANY)
		_begin(wp)
		_draw_window(r, o)
	runs["loggia_back"] = r

	var md: Dictionary = r.ops[1][1]
	P.set_meta("upper_doors", [Rect2(float(md.c) - 12.0 - float(md.w) * 0.5, - T, float(md.w), T)])

	M.piece(0, Vector4.ZERO, ParlMesh.ALWAYS)
	M.shelter = true
	_rect(r, 24.0, 0.0, 0.0, Y2 - SLAB, - r.t, - r.nv(), L.plaster, K.PAINT_PALE)
	M.shelter = false
	P.ground_box(null, _run_box(r, 0.0, 24.0, - r.t, 0.0, 0.0, Y2 - SLAB), {"dry": Vector3(0, 0, -1)})

	for sx: float in [-1.0, 1.0]:
		var rs: = Run.new()
		rs.a = Vector2(sx * 12.0, 0.0 if sx < 0.0 else PAV_Z)
		rs.d = Vector2(0, 1) if sx < 0.0 else Vector2(0, -1)
		rs.n = Vector2(sx, 0)
		rs.t = T
		rs.length = PAV_Z
		rs.bays = 1
		rs.bw = PAV_Z
		var a: = _run_box(rs, 0.0, PAV_Z, - rs.t, 0.0, Y2, EAVE)
		var p = P.piece(P_SCRIPT.Role.WALL, a, TOUGH_UP, P_SCRIPT.Fall.TOPPLE, Vector2(sx, 0))
		p.drop = Y2
		_begin(p)
		var o: = {"c": PAV_Z * 0.5, "w": 1.6, "sill": Y2 + 1.0, "spring": Y2 + 4.0, "glass": true, "lights": 1}
		o["arch"] = _arch(float(o.c), float(o.w), float(o.spring))
		o["apex"] = (o.arch[o.arch.size() / 2] as Vector2).y
		_holed(rs, 0.0, PAV_Z, Y2, EAVE, 0.0, rs.nv(), o, stone, K.STONE)
		_holed(rs, 0.0, PAV_Z, Y2, EAVE, - rs.t, - rs.nv(), o, stone, K.STONE)
		_reveal(rs, o, 0.0, - rs.t, stone, K.TRIM)
		_surround(rs, o)
		_draw_window(rs, o)
		var cb: = _run_box(rs, 0.0, PAV_Z, 0.0, 0.34, EAVE - 0.36, EAVE)
		M.box(cb.position, cb.end, stone, K.TRIM, _faces_out(rs) | 16 | 32)
		_wreck_lump(p, 1.0)
		P.shape(p, a)



func _upper_slot(pos: Vector3, normal: Vector3, kind: int, lip: = Vector3.INF) -> CoverPoint:
	var cp: = CoverPoint.new()
	cp.position = P.wp(pos)
	cp.normal = P.wdir(normal).normalized()
	cp.kind = kind
	cp.upper = true
	cp.access = P.wp(Vector3(0.0, 0.0, PAV_Z + STEPS * GOING + 1.2))
	cp.climb = 12.0
	if lip != Vector3.INF:
		cp.brace_at = P.wp(lip)
		cp.mount_at = P.wp(lip)
		cp.set_mass_slab(P.wp(lip))
	P.slots.append(cp)
	return cp




func _flank_towers() -> void :
	for sx: float in [-1.0, 1.0]:
		var cx: = sx * 10.1
		var cz: = PAV_Z - 1.8
		var hw: = 2.05
		var stages: = [0.0, Y2, EAVE, 21.0, 28.5]
		var prev = null
		for s in 4:
			var y0: float = stages[s]
			var y1: float = stages[s + 1]
			var a: = AABB(Vector3(cx - hw, y0, cz - hw), Vector3(hw * 2.0, y1 - y0, hw * 2.0))
			var p = P.piece(P_SCRIPT.Role.TOWER, a, TOUGH_BUTT * (1.5 if s < 2 else 1.0), 
				P_SCRIPT.Fall.TOPPLE if s >= 2 else P_SCRIPT.Fall.DROP, Vector2(sx * 0.5, 1.0).normalized())
			p.drop = y0
			if prev != null:
				P.held(p, [prev], P_SCRIPT.Rule.ANY)
			_begin(p)
			_tower_stage(Vector3(cx, 0, cz), hw, y0, y1, s)
			_wreck_lump(p, 1.2)
			P.shape(p, a)
			if s == 0:
				bearing1.append(p)
				P.ground_box(p, AABB(Vector3(cx - hw, 0.0, cz - hw), Vector3(hw * 2.0, 2.4, hw * 2.0)), {"dry": Vector3.UP})
			prev = p
		var top: float = stages[4]
		var sa: = AABB(Vector3(cx - hw, top, cz - hw), Vector3(hw * 2.0, 11.0, hw * 2.0))
		var sp = P.piece(P_SCRIPT.Role.SPIRE, sa, 2.5, P_SCRIPT.Fall.TOPPLE, Vector2(sx * 0.5, 1.0).normalized())
		sp.drop = top
		P.held(sp, [prev], P_SCRIPT.Rule.ANY)
		_begin(sp)
		var c: = Vector3(cx, 0, cz)
		M.prism(ParlMesh.ring_of(c, hw + 0.25, 4, PI / 4.0), top, top + 0.45, L.ashlar, K.TRIM, true)
		M.pyramid(ParlMesh.ring_of(c, hw * 0.92, 8, PI / 8.0), top + 0.45, c + Vector3(0, top + 10.5, 0), L.slate, K.SLATE)
		for k in 4:
			var a: = PI / 4.0 + TAU * float(k) / 4.0
			_draw_pinnacle(c + Vector3(cos(a), 0, sin(a)) * (hw * 1.15) + Vector3(0, top + 0.45, 0), Vector3.RIGHT, 
				Vector3.BACK, 0.5, 3.2)
		M.box(c + Vector3(-0.1, top + 10.4, -0.1), c + Vector3(0.1, top + 11.2, 0.1), L.copper, K.GILT, 63)
		_wreck_lump(sp, 1.0)
		P.shape(sp, AABB(Vector3(cx - 1.0, top, cz - 1.0), Vector3(2.0, 10.0, 2.0)), P.roof_body)




func _tower_stage(c: Vector3, hw: float, y0: float, y1: float, s: int) -> void :
	var stone: int = L.ashlar
	for k in 4:
		var r: = Run.new()
		var a: = PI * 0.5 * float(k)
		var n2: = Vector2(cos(a), sin(a))
		var d2: = Vector2( - n2.y, n2.x)
		r.n = n2
		r.d = d2
		r.a = Vector2(c.x, c.z) + n2 * hw - d2 * hw
		r.length = hw * 2.0
		r.t = 0.7
		r.bays = 1
		r.bw = r.length
		var o: = {}
		if s >= 1:
			var sill: = y0 + (1.0 if s < 3 else 0.6)
			var spring: = y1 - (1.9 if s < 3 else 1.6)
			o = {"c": hw, "w": 1.1 if s < 3 else 1.9, "sill": sill, "spring": spring, "glass": s < 3, "lights": 1}
			o["arch"] = _arch(float(o.c), float(o.w), float(o.spring))
			o["apex"] = (o.arch[o.arch.size() / 2] as Vector2).y
		_holed(r, 0.0, r.length, y0, y1, 0.0, r.nv(), o, L.rustic if s == 0 else stone, K.RUSTIC if s == 0 else K.STONE)
		if not o.is_empty():
			_reveal(r, o, 0.0, - r.t, stone, K.TRIM)
			_surround(r, o)
			if bool(o.glass):
				_draw_window(r, o)
			else:
				M.shelter = true
				_holed(r, 0.0, r.length, y0, y1, - r.t, - r.nv(), o, stone, K.STONE)
				M.shelter = false
		var band: = _run_box(r, -0.1, r.length + 0.1, 0.0, 0.22, y1 - 0.32, y1)
		M.box(band.position, band.end, stone, K.TRIM, _faces_out(r) | 16 | 32)

	for k in 4:
		var a: = PI / 4.0 + PI * 0.5 * float(k)
		var q: = c + Vector3(cos(a), 0, sin(a)) * hw * 1.414
		M.box(q + Vector3(-0.32, y0, -0.32), q + Vector3(0.32, y1 - 0.4, 0.32), stone, K.STONE, 15 | 16)







func _grand_stair() -> void :
	var stone: int = L.ashlar
	var rise: = Y2 / float(STEPS)
	var foot_z: = PAV_Z + float(STEPS) * GOING
	M.piece(0, Vector4.ZERO, ParlMesh.ALWAYS)
	for k in STEPS:
		var y1: = float(k + 1) * rise
		var z0: = foot_z - float(k + 1) * GOING
		var z1: = foot_z - float(k) * GOING
		M.level( - STAIR_HW, z0, STAIR_HW, z1, y1, L.floor_stone, K.FLOOR)
		M.shade = 0.68
		M.wall(Vector3( - STAIR_HW, 0, z1), Vector3(STAIR_HW, 0, z1), y1 - rise, y1, Vector3.BACK, stone, K.TRIM)
		M.shade = 1.0



		var nose_z0: = z1 if P_ROUTE.front_on else z1 - 0.04
		M.box(Vector3( - STAIR_HW, y1 - 0.05, nose_z0), Vector3(STAIR_HW, y1, z1 + 0.03), stone, K.TRIM, 4 | 16)



		if solid_stairs:
			for sx: float in [-1.0, 1.0]:
				var x: = sx * (STAIR_HW - 0.03)
				M.quad(Vector3(x, 0.0, z0), Vector3(x, 0.0, z1), Vector3(x, y1, z1), Vector3(x, y1, z0), Vector3(sx, 0, 0), 
					Vector2(z0, 0.0), Vector2(z1, 0.0), Vector2(z1, y1), Vector2(z0, y1), Vector3.BACK, stone, K.STONE)
	if solid_stairs:

		M.quad(Vector3( - STAIR_HW, 0.0, PAV_Z + 0.03), Vector3(STAIR_HW, 0.0, PAV_Z + 0.03), Vector3(STAIR_HW, Y2, PAV_Z + 0.03), 
			Vector3( - STAIR_HW, Y2, PAV_Z + 0.03), Vector3.FORWARD, Vector2( - STAIR_HW, 0.0), Vector2(STAIR_HW, 0.0), 
			Vector2(STAIR_HW, Y2), Vector2( - STAIR_HW, Y2), Vector3.RIGHT, stone, K.STONE)

	var cheeks: Array = []
	for sx: float in [-1.0, 1.0]:
		var x0: = sx * STAIR_HW
		var x1: = sx * (STAIR_HW + 0.9)
		var lo_x: = minf(x0, x1)
		var hi_x: = maxf(x0, x1)
		var a: = AABB(Vector3(lo_x, 0.0, PAV_Z), Vector3(0.9, Y2 + 1.1, foot_z - PAV_Z))
		var p = P.piece(P_SCRIPT.Role.CHEEK, a, 9.0, P_SCRIPT.Fall.BURST, Vector2(sx, 0))
		p.drop = 0.0
		_begin(p)

		for side: float in [-1.0, 1.0]:
			var fx: = hi_x if side * sx > 0.0 else lo_x
			var nn: = Vector3(side * sx, 0, 0)
			var pts: = [Vector3(fx, 0.0, foot_z), Vector3(fx, 0.0, PAV_Z), Vector3(fx, Y2 + 1.1, PAV_Z), 
				Vector3(fx, 1.3, foot_z)]
			if nn.x < 0.0:
				pts.reverse()
			M.poly(pts, nn, Vector3.BACK, Vector3.UP, stone, K.STONE)
		M.beam(Vector3((lo_x + hi_x) * 0.5, 1.4, foot_z), Vector3((lo_x + hi_x) * 0.5, Y2 + 1.2, PAV_Z), 1.1, 0.24, stone, 
			K.TRIM, true)
		_wreck_lump(p, 1.0)
		var cs: CollisionShape3D = P.shape(p, AABB(Vector3(-0.45, -0.6, - (foot_z - PAV_Z) * 0.55), Vector3(0.9, 1.2, 
			(foot_z - PAV_Z) * 1.1)))
		cs.transform = Transform3D(Basis(Vector3.RIGHT, atan2(Y2, foot_z - PAV_Z)), Vector3((lo_x + hi_x) * 0.5, 
			(Y2 + 1.1) * 0.5 + 0.3, (foot_z + PAV_Z) * 0.5))
		P.ground_box(p, AABB(Vector3(lo_x, 0.0, PAV_Z), Vector3(0.9, 1.3, foot_z - PAV_Z)), {"dry": Vector3.UP})






		if P_ROUTE.front_on:
			P.ground_box(p, AABB(Vector3(lo_x, 0.0, PAV_Z), Vector3(0.9, Y2 + 1.1, foot_z - PAV_Z)), 
				{"body": false, "slots": false, "sight": false})
		cheeks.append(p)

		var pc: = Vector3(sx * (STAIR_HW + 0.45), 0, foot_z + 0.4)
		var pa: = AABB(pc + Vector3(-1.1, 0.0, -1.1), Vector3(2.2, 1.7, 2.2))
		var pd = P.piece(P_SCRIPT.Role.STATUE, pa, 8.0, P_SCRIPT.Fall.BURST, Vector2(sx, 1).normalized())
		_begin(pd)
		M.box(pa.position, pa.end, L.rustic, K.RUSTIC, 31)
		M.box(pa.position + Vector3(-0.1, 1.55, -0.1), pa.end + Vector3(0.1, 0.15, 0.1), stone, K.TRIM, 31)
		P.ground_box(pd, pa, {"dry": Vector3.ZERO})
		_wreck_lump(pd, 0.8)
		var fa: = AABB(pc + Vector3(-0.8, 1.85, -0.5), Vector3(1.6, 2.4, 1.0))
		var fig = P.piece(P_SCRIPT.Role.STATUE, fa, 2.2, P_SCRIPT.Fall.TOPPLE, Vector2(sx, 1).normalized())
		fig.drop = 1.85
		P.held(fig, [pd], P_SCRIPT.Rule.ANY)
		_begin(fig)
		_figure(pc + Vector3(0, 1.85, 0), sx)
		_wreck_lump(fig, 0.6)

	var run: = foot_z - PAV_Z
	var length: = sqrt(run * run + Y2 * Y2)
	var ramp: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = Vector3(STAIR_HW * 2.0, 0.4, length)
	ramp.shape = bs
	var ang: = atan2(Y2, run)



	var lift: = rise * 0.5 if P_ROUTE.grand_ground_on else 0.0
	ramp.transform = Transform3D(Basis(Vector3.RIGHT, ang), Vector3(0.0, Y2 * 0.5 - 0.2 * cos(ang) + lift, 
		(foot_z + PAV_Z) * 0.5))
	P.body.add_child(ramp)





	P.ground_box(null, AABB(Vector3( - STAIR_HW, 0.0, PAV_Z), Vector3(STAIR_HW * 2.0, 1.2, run - 0.5)), 
		{"phantom": true, "walk": not P_ROUTE.grand_ground_on})





	var lanes: Array = []
	var walk_hw: float = P_ROUTE.open_walk_hw(P)
	for lx: float in [-5.0, 0.0, 5.0]:
		var hx: = clampf(lx * 0.36, - walk_hw, walk_hw) if P_ROUTE.front_on else lx
		lanes.append([P.wp(Vector3(lx, 0.0, foot_z + 1.2)), P.wp(Vector3(lx, lift * 1.6, foot_z - 0.1)), 
			P.wp(Vector3(hx, Y2, PAV_Z + 0.15)), P.wp(Vector3(hx, Y2, PAV_Z - 1.6))])
	P.flights.append({"lanes": lanes, "grand": true})
	P.set_meta("stair_foot_z", foot_z)
	P.set_meta("grand_stair", {"foot_z": foot_z, "top_z": PAV_Z, "hw": STAIR_HW, "rise": rise, "going": GOING, 
		"lift": lift})



func _figure(base: Vector3, sx: float) -> void :
	var stone: int = L.ashlar
	M.box(base + Vector3(-0.55, 0, -0.4), base + Vector3(0.55, 0.25, 0.4), stone, K.TRIM, 31)
	var body_pts: = ParlMesh.ring_of(base, 0.42, 8, 0.0)
	M.prism(body_pts, base.y + 0.25, base.y + 1.55, stone, K.TRIM, false)
	M.prism(ParlMesh.ring_of(base, 0.32, 8, 0.0), base.y + 1.55, base.y + 1.95, stone, K.TRIM, true)
	M.prism(ParlMesh.ring_of(base + Vector3(0, 0, 0.02), 0.16, 6, 0.0), base.y + 1.95, base.y + 2.32, stone, K.TRIM, true)

	var sh: = base + Vector3(sx * 0.3, 1.8, 0.0)
	M.beam(sh, sh + Vector3(sx * 0.35, 0.55, 0.25), 0.15, 0.15, stone, K.TRIM, true)





func _ground_floor() -> void :
	M.piece(0, Vector4.ZERO, ParlMesh.ALWAYS)
	M.shelter = true
	M.level( - HL + T, Z_HF - TI * 0.5, HL - T, Z_HB + TI * 0.5, 0.02, L.floor_stone, K.CHECKER)
	M.level( - HL + T, - T, HL - T, Z_HF + TI * 0.5, 0.02, L.wood, K.PARQUET)
	M.level( - HL + T, Z_HB - TI * 0.5, HL - T, - D + T, 0.02, L.wood, K.PARQUET)
	M.shelter = false

	for s: float in [-1.0, 1.0]:
		for px: float in ([16.0, 24.0, 32.0] if s < 0.0 else [16.0, 32.0]):
			var c: = Vector3(px * s, 0.0, RZ)
			var bx: = AABB(c + Vector3(-0.65, 0.0, -0.65), Vector3(1.3, Y2 - SLAB, 1.3))
			var p = P.piece(P_SCRIPT.Role.IPIER, bx, TOUGH_IPIER, P_SCRIPT.Fall.DROP)
			p.inner = true
			_begin(p)
			M.shelter = true
			M.prism(ParlMesh.ring_of(c, 0.62, 8, PI / 8.0), 0.0, Y2 - SLAB, L.ashlar, K.STONE, false)
			M.prism(ParlMesh.ring_of(c, 0.78, 8, PI / 8.0), 0.0, 0.45, L.ashlar, K.TRIM, true)
			M.prism(ParlMesh.ring_of(c, 0.82, 8, PI / 8.0), Y2 - SLAB - 0.55, Y2 - SLAB - 0.2, L.ashlar, K.TRIM, true)
			M.shelter = false
			_wreck_lump(p, 1.0)
			P.ground_box(p, AABB(c + Vector3(-0.6, 0.0, -0.6), Vector3(1.2, Y2 - SLAB, 1.2)), {"dry": Vector3.UP})
			bearing1.append(p)

	for f in floors:
		var edge: AABB = AABB(f.aabb.position - Vector3(0.9, 1.5, 0.9), f.aabb.size + Vector3(1.8, 1.5, 1.8))
		for b in bearing1:
			if b.role == P_SCRIPT.Role.IPIER and b.aabb.intersects(edge) and not f.held_by.has(b.id):
				f.held_by.append(b.id)









func _furnish() -> void :


	for zb: Array in [[-13.2, -12.2, 1.0], [-17.8, -16.8, -1.0]]:
		for xr: Array in [[-36.0, -30.2], [-28.0, -22.2], [-20.0, -14.6]]:
			_bench(float(xr[0]), float(xr[1]), float(zb[0]), float(zb[1]), Y2, float(zb[2]))

	_thing(AABB(Vector3(-39.2, Y2, -15.7), Vector3(1.4, 2.9, 1.4)), Y2, "chair")

	for q: Vector3 in [Vector3(14.6, Y2, -11.2), Vector3(14.6, Y2, -18.8), Vector3(36.0, Y2, -11.2), Vector3(36.0, Y2, -18.8)]:
		_thing(AABB(q - Vector3(0.7, 0.0, 0.7), Vector3(1.4, 2.6, 1.4)), Y2, "figure")
	for xr: Array in [[20.0, 24.0], [25.0, 29.0]]:
		_bench(float(xr[0]), float(xr[1]), -12.6, -12.0, Y2, 1.0, true)
		_bench(float(xr[0]), float(xr[1]), -18.0, -17.4, Y2, -1.0, true)

	for q: Vector3 in [Vector3(-36.0, 0.0, -11.0), Vector3(-28.0, 0.0, -18.6), Vector3(-20.0, 0.0, -11.4), Vector3(-30.5, 0.0, -11.6), 
			Vector3(36.0, 0.0, -18.6), Vector3(26.0, 0.0, -11.2), Vector3(-44.0, 0.0, -12.0), Vector3(43.6, 0.0, -18.0)]:
		_thing(AABB(q - Vector3(1.0, 0.0, 0.45), Vector3(2.0, 0.95, 0.9)), 0.0, "table")
	_thing(AABB(Vector3(13.6, 0.0, -6.8), Vector3(0.7, 1.1, 3.4)), 0.0, "counter")

	for x: float in [-38.0, -26.0, -18.0, 22.0, 30.0, 42.0]:
		_thing(AABB(Vector3(x - 1.1, 0.0, -2.75), Vector3(2.2, 0.95, 0.8)), 0.0, "bags")
	for x: float in [-42.0, -22.0, 18.0, 34.0]:
		_thing(AABB(Vector3(x - 1.1, 0.0, -28.05), Vector3(2.2, 0.95, 0.8)), 0.0, "bags")





func _bench(x0: float, x1: float, z0: float, z1: float, y: float, back: float, plain: = false) -> void :
	var a: = AABB(Vector3(x0, y, z0), Vector3(x1 - x0, 1.0, z1 - z0))
	var p = P.piece(P_SCRIPT.Role.FURN, a, 2.6, P_SCRIPT.Fall.BURST, Vector2(0, back))
	p.inner = true
	p.storey = 1 if y > 1.0 else 0
	p.keeps_box = true
	p.drop = 0.0
	_held_on_floor(p)
	_begin(p)
	M.shelter = true
	var seat_z0: = z0 if back > 0.0 else z0 + 0.22
	var seat_z1: = z1 - 0.22 if back > 0.0 else z1

	if z1 - z0 > 0.8:
		var dz0: = z0 if back > 0.0 else z1 - 0.38
		var dz1: = z0 + 0.38 if back > 0.0 else z1
		M.box(Vector3(x0, y, dz0), Vector3(x1, y + 0.78, dz1), L.wood_dark, K.WOOD, 31)
		M.box(Vector3(x0 - 0.03, y + 0.78, dz0 - 0.04), Vector3(x1 + 0.03, y + 0.84, dz1 + 0.04), L.wood, K.WOOD, 31)
		if back > 0.0:
			seat_z0 = dz1
		else:
			seat_z1 = dz0
	M.box(Vector3(x0, y, seat_z0), Vector3(x1, y + 0.45, seat_z1), L.wood_dark, K.WOOD, 31)
	M.box(Vector3(x0 + 0.04, y + 0.45, seat_z0 + 0.03), Vector3(x1 - 0.04, y + 0.52, seat_z1 - 0.03), L.plaster, 
		K.CLOTH if not plain else K.WOOD, 31)
	var bz0: = z1 - 0.22 if back > 0.0 else z0
	var bz1: = z1 if back > 0.0 else z0 + 0.22
	M.box(Vector3(x0, y, bz0), Vector3(x1, y + 1.0, bz1), L.wood_dark, K.WOOD, 31)
	if not plain:
		M.box(Vector3(x0 + 0.05, y + 0.55, (bz0 if back > 0.0 else bz1) - 0.02 * back), Vector3(x1 - 0.05, y + 0.95, 
			(bz0 if back > 0.0 else bz1) - 0.06 * back), L.plaster, K.CLOTH, 31)
	M.shelter = false
	_begin_broken(p)
	M.shelter = true

	M.box_turned(Vector3((x0 + x1) * 0.5, y + 0.25, (z0 + z1) * 0.5), Vector3(x1 - x0 - 0.3, 0.2, 0.7), 
		Basis.from_euler(Vector3(0.5 * back, _rng.randf_range(-0.1, 0.1), 0.0)), L.wood_dark, K.WOOD)
	M.shelter = false
	M.piece(0, Vector4.ZERO, ParlMesh.ALWAYS)
	_place_thing(p, a)

	var n: = maxi(1, int((x1 - x0) / 1.5))
	for k in n:
		var x: = x0 + (float(k) + 0.5) * (x1 - x0) / float(n)
		var behind: = z1 + 0.5 if back > 0.0 else z0 - 0.5
		var pos: = Vector3(x, y, behind)
		var cp: CoverPoint = _upper_slot(pos, Vector3(0, 0, back), CoverPoint.Kind.LOW, 
			Vector3(x, y + 1.0, z1 if back > 0.0 else z0)) if y > 1.0 else null
		if cp != null:
			cp.half_width = 0.6
			p.slots.append(cp)



func _thing(a: AABB, y: float, what: String) -> void :
	var p = P.piece(P_SCRIPT.Role.FURN, a, 2.0 if what != "bags" else 3.5, P_SCRIPT.Fall.BURST)
	p.inner = true
	p.storey = 1 if y > 1.0 else 0
	p.keeps_box = what == "bags" or what == "counter" or what == "figure"
	p.drop = 0.0
	_held_on_floor(p)
	_begin(p)
	M.shelter = true
	var lo: = a.position
	var hi: = a.end
	var c: = a.get_center()
	match what:
		"chair":
			M.box(lo, Vector3(hi.x, lo.y + 0.5, hi.z), L.wood_dark, K.WOOD, 31)
			M.box(Vector3(lo.x, lo.y, lo.z), Vector3(lo.x + 0.25, hi.y, hi.z), L.wood_dark, K.WOOD, 31)
			M.box(Vector3(lo.x + 0.1, lo.y + 0.5, lo.z + 0.15), Vector3(hi.x - 0.2, lo.y + 0.62, hi.z - 0.15), L.plaster, K.CLOTH, 31)
			M.pyramid([Vector3(lo.x - 0.1, 0, lo.z - 0.1), Vector3(hi.x + 0.1, 0, lo.z - 0.1), Vector3(hi.x + 0.1, 0, hi.z + 0.1), 
				Vector3(lo.x - 0.1, 0, hi.z + 0.1)], hi.y, Vector3(c.x, hi.y + 1.1, c.z), L.copper, K.GILT)
		"figure":
			M.box(lo, Vector3(hi.x, lo.y + 1.1, hi.z), L.ashlar, K.TRIM, 31)
			M.box(lo + Vector3(-0.08, 1.1, -0.08), Vector3(hi.x + 0.08, lo.y + 1.24, hi.z + 0.08), L.ashlar, K.TRIM, 31)
			M.prism(ParlMesh.ring_of(Vector3(c.x, 0, c.z), 0.32, 8, 0.0), lo.y + 1.24, lo.y + 2.15, L.copper, K.COPPER, false)
			M.prism(ParlMesh.ring_of(Vector3(c.x, 0, c.z), 0.15, 6, 0.0), lo.y + 2.15, hi.y, L.copper, K.COPPER, true)
		"table":

			M.box(Vector3(lo.x, lo.y, c.z - 0.06), Vector3(hi.x, hi.y, c.z + 0.06), L.wood, K.WOOD, 31)
			for sx: float in [lo.x + 0.15, hi.x - 0.25]:
				M.box(Vector3(sx, lo.y + 0.35, c.z + 0.06), Vector3(sx + 0.1, lo.y + 0.45, hi.z), L.wood, K.WOOD, 31)
		"counter":
			M.box(lo, hi, L.wood_dark, K.WOOD, 31)
			M.box(Vector3(lo.x - 0.05, hi.y - 0.06, lo.z - 0.05), Vector3(hi.x + 0.05, hi.y + 0.02, hi.z + 0.05), L.floor_stone, K.FLOOR, 31)
		"bags":

			for k in 3:
				var y0: = lo.y + float(k) * 0.3
				var off: = 0.18 if k % 2 == 1 else 0.0
				var nb: = 4
				for j in nb:
					var x0: = lo.x + off + float(j) * (a.size.x - off) / float(nb)
					var x1: = x0 + (a.size.x - off) / float(nb) - 0.03
					M.box(Vector3(x0, y0, lo.z + 0.02 * float(j % 2)), Vector3(x1, y0 + 0.3, hi.z - 0.02 * float(j % 2)), 
						L.debris, K.DEBRIS, 31)
	M.shelter = false
	_begin_broken(p)
	M.shelter = true
	M.pyramid([Vector3(lo.x, 0, lo.z), Vector3(hi.x, 0, lo.z), Vector3(hi.x, 0, hi.z), Vector3(lo.x, 0, hi.z)], lo.y + 0.02, 
		Vector3(c.x, lo.y + 0.35, c.z), L.debris if what == "bags" else L.wood_dark, K.DEBRIS if what == "bags" else K.WOOD)
	M.shelter = false
	M.piece(0, Vector4.ZERO, ParlMesh.ALWAYS)
	_place_thing(p, a)



func _held_on_floor(p) -> void :
	if p.storey != 1:
		return
	var foot: AABB = AABB(p.aabb.position - Vector3(0.0, 0.6, 0.0), Vector3(p.aabb.size.x, 0.8, p.aabb.size.z))
	var by: Array = []
	for f in floors:
		if f.aabb.intersects(foot):
			by.append(f)
	if not by.is_empty():
		P.held(p, by, P_SCRIPT.Rule.ALL)




func _place_thing(p, a: AABB) -> void :
	if p.storey == 0:
		P.ground_box(p, a, {"dry": Vector3.UP})
	else:
		P.shape(p, a)




func _commit() -> void :
	var mat: = ParlTiles.material(P.style)

	var g: = _rng.randf_range(0.95, 1.04)
	for i in M.bands.size():
		var mesh: = M.commit(i)
		if mesh == null:
			continue
		var mi: = MeshInstance3D.new()
		mi.name = "ParlBand%d_%d" % [M.band_of(i), i % M.chunks]
		mi.mesh = mesh
		mi.material_override = mat
		mi.set_instance_shader_parameter("parl_row", float(P.row))
		mi.set_instance_shader_parameter("parl_tint", Color(g * 1.01, g, g * 0.97))
		mi.set_meta("band", M.band_of(i))


		mi.custom_aabb = mesh.get_aabb().grow(6.0)
		P.add_child(mi)
		P.bands.append(mi)
	P.vertex_count += M.vertex_count()
	_commit_rubble(mat, g)




func _commit_rubble(mat: ShaderMaterial, g: float) -> void :
	var mm = M
	if mm.get("shatter") == null:
		return
	var rm: ArrayMesh = mm.commit_rubble()
	if rm == null:
		return
	var mi: = MeshInstance3D.new()
	mi.name = "ParlRubble"
	mi.mesh = rm
	mi.material_override = mat
	mi.set_instance_shader_parameter("parl_row", float(P.row))
	mi.set_instance_shader_parameter("parl_tint", Color(g * 1.01, g, g * 0.97))
	mi.set_meta("cut", true)
	mi.set_meta("part", 0)

	mi.visible = false
	mi.custom_aabb = rm.get_aabb().grow(18.0)
	P.add_child(mi)
	P.rubble.append(mi)
	P.rubble_verts += mm.rubble_count()



func _record() -> void :
	var b: = BuildingGen.Building.new()
	var lo: Vector3 = P.wp(Vector3( - HL, 0.0, - D))
	var hi: Vector3 = P.wp(Vector3(HL, 0.0, PAV_Z))
	var r: = Rect2(Vector2(minf(lo.x, hi.x), minf(lo.z, hi.z)), Vector2(absf(hi.x - lo.x), absf(hi.z - lo.z)))
	b.rect = r
	b.centre = P.wp(Vector3(0.0, 0.0, RZ))
	b.wings.append(_wrect(Vector2( - HL, - D), Vector2(HL, 0.0)))
	b.wings.append(_wrect(Vector2(-12.0, 0.0), Vector2(12.0, PAV_Z)))
	b.wing_h = PackedFloat32Array([EAVE, EAVE])
	b.has_upper = true
	b.upper_y = Y2
	b.upper_rect = b.wings[0]
	var foot_z: float = P.get_meta("stair_foot_z")
	b.stair_foot = P.wp(Vector3(0.0, 0.0, foot_z + 1.2))
	b.stair_head = P.wp(Vector3(0.0, Y2, PAV_Z - 1.6))
	b.stair_line = PackedVector3Array([b.stair_foot, P.wp(Vector3(0.0, 0.0, foot_z - 0.1)), P.wp(Vector3(0.0, Y2, 
		PAV_Z + 0.15)), b.stair_head])
	b.wall_col = Color(0.78, 0.74, 0.64)
	b.set_meta("parliament", P)





	var zf: = Vector2(Z_HF + TI * 0.5, - T)
	var zm: = Vector2(Z_HB + TI * 0.5, Z_HF - TI * 0.5)
	var zb: = Vector2( - D + T, Z_HB - TI * 0.5)
	var rooms: Array = [[-4.15, 4.15, zf], [-11.9, 11.9, zm], [-12.0, 12.0, zb]]
	for s: float in [-1.0, 1.0]:
		for xr: Vector2 in [Vector2(4.65, 12.0), Vector2(12.7, 15.75), Vector2(16.25, 23.75), Vector2(24.25, 31.75), 
				Vector2(32.25, 39.65), Vector2(40.35, HL - T)]:
			rooms.append([minf(xr.x * s, xr.y * s), maxf(xr.x * s, xr.y * s), zf])

			if xr.x > 4.0 and xr.x < 5.0:
				continue
			rooms.append([minf(xr.x * s, xr.y * s), maxf(xr.x * s, xr.y * s), zb])
		rooms.append([minf(12.0 * s, 39.65 * s), maxf(12.0 * s, 39.65 * s), zm])
		rooms.append([minf(40.35 * s, (HL - T) * s), maxf(40.35 * s, (HL - T) * s), zm])
	_lamp_plan()
	for rr: Array in rooms:
		var zz: Vector2 = rr[2]
		var room: = BuildingGen.Room.new()
		room.rect = _wrect(Vector2(float(rr[0]), zz.x), Vector2(float(rr[1]), zz.y))
		room.centre = Vector3(room.rect.get_center().x, 0.0, room.rect.get_center().y)
		b.rooms.append(room)
	_inner_doors(b)
	_upper_rooms(b)

	for nm: String in runs:
		var rn: Run = runs[nm]
		if rn.podium:
			continue
		for i in rn.bays:
			var o: Dictionary = rn.ops[0][i]
			if o.is_empty():
				continue
			var op: = BuildingGen.Opening.new()
			op.pos = P.wp(rn.pt(float(o.c), 0.0, 0.0))
			op.normal = P.wdir(rn.nv())
			op.exterior = true
			op.wall_h = Y2
			op.sill_id = int(o.get("sill_id", -1))
			op.head_id = int(o.get("head_id", -1))
			if str(o.kind) == "door1":
				op.is_door = true
				b.doors.append(op)
			else:
				b.windows.append(op)
			b.openings.append(op)
	b.upper_slots = P.slots
	P.building = b
	P.rect = r






func _inner_doors(b) -> void :
	var lines: Array = []
	for w: Array in _walls_plan:
		var a: Vector2 = w[0]
		var e: Vector2 = w[1]
		var length: = a.distance_to(e)
		if length < 0.5:
			continue
		var d: = (e - a) / length
		for dd in w[3]:
			var c: = float(dd)
			if c - DOOR_W_LOW * 0.5 < 0.3 or c + DOOR_W_LOW * 0.5 > length - 0.3:
				continue
			lines.append([a + d * c, Vector2( - d.y, d.x), DOOR_W_LOW])
	lines.append([Vector2(0.0, Z_HF), Vector2(0.0, 1.0), 8.3])
	lines.append([Vector2(0.0, Z_HB), Vector2(0.0, 1.0), 8.3])
	for s: float in [-1.0, 1.0]:
		lines.append([Vector2(12.0 * s, RZ), Vector2(1.0, 0.0), Z_HF - Z_HB - TI])
	for ln: Array in lines:
		var q: Vector2 = ln[0]
		var nn: Vector2 = ln[1]
		var op: = BuildingGen.Opening.new()
		op.pos = P.wp(Vector3(q.x, 0.0, q.y))
		op.normal = P.wdir(Vector3(nn.x, 0.0, nn.y))
		op.exterior = false
		op.is_door = true
		op.w = float(ln[2])
		op.wall_h = Y2 - SLAB
		b.openings.append(op)
		for room in b.rooms:
			var r: Rect2 = room.rect.grow(0.2)
			for sg: float in [-1.0, 1.0]:
				var side: Vector3 = op.pos + op.normal * 0.95 * sg
				if r.has_point(Vector2(side.x, side.z)) and not room.doors.has(op):
					room.doors.append(op)







const DOOR_W_UP: = 2.1


func _upper_rooms(b) -> void :
	var zf: = Vector2(Z_HF + TI * 0.5, - T)
	var zm: = Vector2(Z_HB + TI * 0.5, Z_HF - TI * 0.5)
	var zb: = Vector2( - D + T, Z_HB - TI * 0.5)
	var rects: Array = []
	for s: float in [-1.0, 1.0]:
		for xr: Vector2 in [Vector2(12.7, 15.75), Vector2(16.25, 23.75), Vector2(24.25, 31.75), Vector2(32.25, 39.65), 
				Vector2(40.35, HL - T)]:
			rects.append([minf(xr.x * s, xr.y * s), maxf(xr.x * s, xr.y * s), zf])
			rects.append([minf(xr.x * s, xr.y * s), maxf(xr.x * s, xr.y * s), zb])
		rects.append([minf(12.7 * s, 39.65 * s), maxf(12.7 * s, 39.65 * s), zm])
		rects.append([minf(40.35 * s, (HL - T) * s), maxf(40.35 * s, (HL - T) * s), zm])
	var ups: Array = []
	for rr: Array in rects:
		var zz: Vector2 = rr[2]
		var room: = BuildingGen.Room.new()
		room.rect = _wrect(Vector2(float(rr[0]), zz.x), Vector2(float(rr[1]), zz.y))
		room.centre = Vector3(room.rect.get_center().x, P.transform.origin.y + Y2, room.rect.get_center().y)
		ups.append(room)
	var ops: Array = []
	for w: Array in _walls_plan:
		var a: Vector2 = w[0]
		var e: Vector2 = w[1]
		var length: = a.distance_to(e)
		if length < 0.5:
			continue
		var d: = (e - a) / length
		for dd in w[3]:
			var c: = float(dd)
			if c - DOOR_W_UP * 0.5 < 0.3 or c + DOOR_W_UP * 0.5 > length - 0.3:
				continue
			var q: = a + d * c

			var op: = BuildingGen.Opening.new()
			op.pos = P.wp(Vector3(q.x, Y2, q.y))
			op.normal = P.wdir(Vector3( - d.y, 0.0, d.x))
			op.exterior = false
			op.is_door = true
			op.w = DOOR_W_UP
			op.wall_h = EAVE - Y2
			var sides: = 0
			for room in ups:
				var r: Rect2 = room.rect.grow(0.2)
				for sg: float in [-1.0, 1.0]:
					var side: Vector3 = op.pos + op.normal * 0.95 * sg
					if r.has_point(Vector2(side.x, side.z)):
						sides += 1
						if not room.doors.has(op):
							room.doors.append(op)
			if sides >= 2:
				ops.append(op)
			else:
				for room in ups:
					room.doors.erase(op)
	b.set_meta("upper_rooms", ups)
	b.set_meta("upper_openings", ops)


func _wrect(a: Vector2, b: Vector2) -> Rect2:
	var p: Vector3 = P.wp(Vector3(a.x, 0.0, a.y))
	var q: Vector3 = P.wp(Vector3(b.x, 0.0, b.y))
	return Rect2(Vector2(minf(p.x, q.x), minf(p.z, q.z)), Vector2(absf(q.x - p.x), absf(q.z - p.z)))
