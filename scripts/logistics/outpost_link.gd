class_name OutpostLink
extends RefCounted










































const MIN_M: = 40.0
const MAX_M: = 120.0
const PER_BASE: = 2

const POST_MIN_M: = 35.0
const PER_POST: = 1

const ENEMY_M: = 80.0
const KIND: = FrontWorks.Kind.COMMS

const ROAD_PLANKS: = preload("res://scripts/world/road_planks.gd")


const CELL: = 2.5
const WINDOW: = 28.0
const LONGER: = 2.3
const ROAD_COST: = 3.4
const BAND_COST: = 2.2

const ROOM: = 0.95

const END_IN: = 0.35

const PLANK_PAST: = 0.85
const PLANK_MIN: = 2.0

var post: Outpost = null
var to: Fob = null
var to_at: = Vector3.ZERO

var sid: = 0
var line: = PackedVector2Array()
var arc: = PackedFloat32Array()

var planks: Array[Vector2] = []

var through: = false

var kept: = 0
var _laid: = {}





static func feeds(f) -> bool:
	if f == null or not is_instance_valid(f) or not (f is Fob) or not f.built or f.hp <= 0.0:
		return false
	if f.outpost != null:
		return not f.outpost.ruin
	return not f.post and not f.og and not f.invulnerable



static func reach(_f: Fob) -> float:
	return MAX_M


static func nearest_m(f: Fob) -> float:
	return POST_MIN_M if f.outpost != null else MIN_M


static func room(f: Fob) -> int:
	return PER_POST if f.outpost != null else PER_BASE



static func hangs_off(o: Outpost, from: Outpost) -> bool:
	var at: = o
	for _i in 16:
		if at == null or at.link == null or at.link.to == null or not is_instance_valid(at.link.to):
			return false
		at = at.link.to.outpost
		if at == from:
			return true
	return false



static func why_not(g: Node, at: Vector3, team: int, f: Fob, skip: Outpost = null) -> String:
	if f == null or not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0:
		return "NO FOB THERE"
	var what: = "OUTPOST" if f.outpost != null else "FOB"
	if f.outpost != null:
		if f.outpost.ruin or f.outpost == skip:
			return "NO FOB THERE"
		if skip != null and hangs_off(f.outpost, skip):
			return "THAT OUTPOST HANGS OFF THIS ONE"
	elif f.og or f.invulnerable or f.post:
		return "LINKS TO A FOB, NOT THE HQ" if not f.post else "NO FOB THERE"
	var d: = Vector2(f.global_position.x - at.x, f.global_position.z - at.z).length()
	if d > reach(f):
		return "TOO FAR FROM THE %s  %d M, %d AT MOST" % [what, roundi(d), roundi(reach(f))]
	if d < nearest_m(f):
		return "TOO CLOSE TO THE %s  %d M, %d AT LEAST" % [what, roundi(d), roundi(nearest_m(f))]
	if posts_of(g, f, skip) >= room(f):
		return "THAT FOB FEEDS %d OUTPOSTS" % PER_BASE if f.outpost == null else "THAT OUTPOST FEEDS ONE ALREADY"
	return ""



static func posts_of(g: Node, f: Fob, skip: Outpost = null) -> int:
	var n: = 0
	for o in Outpost.live:
		if o == null or o.game != g or o == skip or o.ruin or o.fob == null:
			continue
		if o.link != null and o.link.to == f:
			n += 1
	return n



static func candidates(g: Node, at: Vector3, team: int, skip: Outpost = null) -> Array:
	var out: Array = []
	var net = g.get("supply")
	if net == null:
		return out
	var mine: int = net.ally_force(team)
	for list: Array in [net.fobs, net.posts]:
		for f in list:
			if not feeds(f) or f.team != team or not net.counts_for(int(f.force), mine):
				continue
			if skip != null and f.outpost == skip:
				continue
			var d: = Vector2(f.global_position.x - at.x, f.global_position.z - at.z).length()
			out.append([f, d, why_not(g, at, team, f, skip)])
	out.sort_custom( func(a: Array, b: Array) -> bool: return float(a[1]) < float(b[1]))
	return out



static func pick(g: Node, at: Vector3, team: int, skip: Outpost = null) -> Fob:
	for e: Array in candidates(g, at, team, skip):
		if String(e[2]) == "":
			return e[0]
	return null



static func pick_why(g: Node, at: Vector3, team: int, skip: Outpost = null) -> String:
	var c: = candidates(g, at, team, skip)
	if c.is_empty():
		return "NEEDS A FORWARD BASE"
	for e: Array in c:
		if String(e[2]) == "":
			return ""
	return String(c[0][2])










static var sites_on: bool = not UserArgs.args.has("--oldlinksites")












static var thin_on: bool = not UserArgs.args.has("--oldlinkthin")


const THIN_M: = 1.0

const THIN_LOW: = 0.3


const LEG_R: = 0.6


const SHORT_RUN: = 3.0



class Ground extends RefCounted:
	var g: Node = null
	var tr: TrenchNet = null
	var arena = null
	var rects: Array[Rect2] = []
	var half: = 0.0

	var own: = Vector2.INF



	const FINE: = 2.0
	const REACH: = 1.0
	var _thin_cells: = {}
	var _thin_seen: = {}
	var _fine: = {}

	func _gather(r: Rect2) -> void :
		var bc: float = Arena.BOX_CELL
		for cx in range(floori(r.position.x / bc), floori(r.end.x / bc) + 1):
			for cz in range(floori(r.position.y / bc), floori(r.end.y / bc) + 1):
				var k: = Vector2i(cx, cz)
				if _thin_cells.has(k):
					continue
				_thin_cells[k] = true
				for i in arena.box_indices_in(Rect2(float(cx) * bc + 0.5, float(cz) * bc + 0.5, bc - 1.0, bc - 1.0)):
					if _thin_seen.has(i):
						continue
					_thin_seen[i] = true
					var bx: Dictionary = arena.boxes[i]
					if bx.get("dead", false):
						continue
					var s: Vector3 = bx.size
					if minf(s.x, s.z) >= OutpostLink.THIN_M:
						continue
					var c: Vector3 = bx.center

					if c.y + s.y * 0.5 < OutpostLink.THIN_LOW:
						continue
					var t: = Rect2(c.x - s.x * 0.5, c.z - s.z * 0.5, s.x, s.z)
					var gr: = t.grow(REACH)
					for fx in range(floori(gr.position.x / FINE), floori(gr.end.x / FINE) + 1):
						for fz in range(floori(gr.position.y / FINE), floori(gr.end.y / FINE) + 1):
							var fk: = Vector2i(fx, fz)
							if not _fine.has(fk):
								_fine[fk] = []
							(_fine[fk] as Array).append(t)



	static func _own(t: Rect2, skips: Array) -> bool:
		for k in skips:
			if k is Rect2:
				if (k as Rect2).size.x > 0.0 and (k as Rect2).encloses(t):
					return true
			elif k is Vector3:
				var ring: Vector3 = k
				if ring.z > 0.0 and (t.get_center() - Vector2(ring.x, ring.y)).length() < ring.z:
					return true
		return false



	func blocks(a: Vector2, b: Vector2, r: float, skips: Array = []) -> bool:
		if arena == null:
			return false
		var rr: = Vector2(r, r)
		var mid: = (a + b) * 0.5
		for i in arena._near_boxes(Vector3(mid.x, 0.0, mid.y), a.distance_to(b) * 0.5 + r + 1.0, arena.boxes.size()):
			var bx: Dictionary = arena.boxes[i]
			if bx.get("dead", false):
				continue
			var c: Vector3 = bx.center
			var s: Vector3 = bx.size
			if c.y + s.y * 0.5 < OutpostLink.THIN_LOW:
				continue
			var t: = Rect2(c.x - s.x * 0.5, c.z - s.z * 0.5, s.x, s.z)
			if _own(t, skips):
				continue
			if Arena._seg_hits_rect(a, b, t.position - rr, t.end + rr):
				return true
		return false



	func cuts(a: Vector2, b: Vector2, r: float, skips: Array = []) -> bool:
		if arena == null:
			return false
		var rr: = Vector2(r, r)
		var lo: = Vector2(minf(a.x, b.x), minf(a.y, b.y)) - rr
		var hi: = Vector2(maxf(a.x, b.x), maxf(a.y, b.y)) + rr
		_gather(Rect2(lo, hi - lo).grow(REACH + 0.1))
		for fx in range(floori(lo.x / FINE), floori(hi.x / FINE) + 1):
			for fz in range(floori(lo.y / FINE), floori(hi.y / FINE) + 1):
				var list = _fine.get(Vector2i(fx, fz))
				if list == null:
					continue
				for t: Rect2 in list:
					if t.position.x > hi.x or t.end.x < lo.x or t.position.y > hi.y or t.end.y < lo.y:
						continue
					if not skips.is_empty() and _own(t, skips):
						continue
					if Arena._seg_hits_rect(a, b, t.position - rr, t.end + rr):
						return true
		return false

	func _init(game: Node, box: Rect2) -> void :
		g = game
		tr = game.get("trench") as TrenchNet
		arena = game.get("arena")
		half = float(arena.half) if arena != null else 0.0
		if arena != null:
			for b in arena.buildings:
				if b != null and not b.fallen and (b.rect as Rect2).intersects(box):
					rects.append(b.rect)


		var net = game.get("supply")
		if OutpostLink.sites_on and net != null:
			for fa in net.facilities:
				if fa != null and is_instance_valid(fa) and not fa.built and fa.hp > 0.0:
					var pad: Rect2 = fa.footprint_rect()
					if pad.intersects(box):
						rects.append(pad)
			for fb in net.fobs:
				if fb != null and is_instance_valid(fb) and not fb.built and fb.hp > 0.0 and fb.outpost == null:
					var ground: Rect2 = fb.traffic_rect()
					if ground.intersects(box):
						rects.append(ground)


	func shut(p: Vector2, r: float) -> bool:
		if absf(p.x) > half - TrenchBrush.EDGE or absf(p.y) > half - TrenchBrush.EDGE:
			return true
		var w: = Vector3(p.x, 0.0, p.y)
		if tr._carve_near(w, r):
			return true
		if Terraces.on and Terraces.rock_near(w, r):
			return true
		for h: Rect2 in tr.holes:
			if h.grow(r).has_point(p):
				return true

		for o in Outpost.live:
			if o != null and o.game == g and o.plan != null and o.plan.keeps_off(p)\
			and own.distance_squared_to(Vector2(o.centre.x, o.centre.z)) > 0.25:
				return true
		for b in rects:
			if b.grow(r).has_point(p):
				return true
		return tr._box_near(w, r) or tr._on_point(w, r)


	func road(p: Vector2, pad: float) -> bool:
		if arena == null:
			return false
		var way = arena.get("way")
		if way != null and way.live() and way.covers(p, pad - TrenchNet.WAY_SHOULDER):
			return true
		var plan = arena.get("plan")
		return plan != null and not plan.off_road(p, pad)


	func band(p: Vector2) -> bool:
		if tr.runs == null:
			return false
		var d: float = tr.runs.sdf(p.x, p.y)
		return d > 0.3 and d < 1.9








static var pit_ground_on: bool = not UserArgs.args.has("--oldpitground")


static func pit_blocked(g: Node, at: Vector3) -> bool:
	if not pit_ground_on or g == null:
		return false
	var arena = g.get("arena")
	if arena == null:
		return false
	var r: = OutpostPlan.PIT_MAX
	for i in arena.box_indices_in(Rect2(at.x - r, at.z - r, r * 2.0, r * 2.0)):
		var bx: Dictionary = arena.boxes[i]
		if bx.get("dead", false) or bx.get("phantom", false):
			continue
		var c: Vector3 = bx.center
		var s: Vector3 = bx.size
		if c.y + s.y * 0.5 < THIN_LOW:
			continue
		var dx: = maxf(absf(at.x - c.x) - s.x * 0.5, 0.0)
		var dz: = maxf(absf(at.z - c.z) - s.z * 0.5, 0.0)
		if dx * dx + dz * dz < r * r:
			return true
	return false






static func home_ground(f: Fob) -> Variant:
	if f == null or not is_instance_valid(f):
		return Rect2()
	if f.outpost != null and f.outpost.plan != null:
		return pit_ring(f.outpost.plan)
	if f.house != null and f.house.b != null:
		return (f.house.b.rect as Rect2).grow(1.2)
	return f.traffic_rect().grow(0.3)



static func pit_ring(p: OutpostPlan) -> Vector3:
	var far: = 0.0
	for k in 24:
		far = maxf(far, p.radius(-180.0 + 15.0 * float(k)))
	var c: = p.w2(Vector2.ZERO)
	return Vector3(c.x, c.y, far + OutpostPlan.WIRE_OUT + 0.6)




static func heads(f: Fob) -> Array:
	var out: Array = []
	var c: = Vector2(f.global_position.x, f.global_position.z)

	if f.outpost != null:
		var op: OutpostPlan = f.outpost.plan
		for deg in [140.0, -140.0, 158.0, -158.0, 128.0, -128.0, 180.0]:
			if f.outpost._open_at(float(deg), 2.2):
				continue
			var d: = OutpostPlan.dir_at(float(deg))
			var rr: = op.radius(float(deg))
			out.append([op.w2(d * (rr - END_IN)), (op.right * d.x + op.front * d.y).normalized(), op.w2(d * (rr + 3.6)), 0.0])
		return out
	if f.hesco != null:
		var plan: HescoPlan = f.hesco.plan
		for k in plan.gates.size():
			var gt: Vector3 = plan.gates[k]
			var o3: = HescoPlan.side_out(0 if k == 0 else 2)
			var o: = Vector2(o3.x, o3.z)
			var q: = c + Vector2(gt.x, gt.z)
			out.append([q + o * 1.55, o, q + o * (HescoPlan.WIRE_OUT + 2.6), 14.0 if k == 0 else 0.0])
		return out
	if f.house != null:
		for m: Dictionary in f.house.get("mouths"):
			var n: Vector2 = m.n
			var at: Vector2 = m.at
			var reach: float = float(m.reach)
			out.append([at + n * maxf(reach - 0.3, 0.4), n, at + n * (reach + 2.2), 0.0])
		if not out.is_empty():
			return out
	if f.dug != null:
		for k in range(4, 8):
			var e: Array = FobBunker.parts(f.global_position)[k]
			var ln: PackedVector2Array = e[0]
			var tip: = ln[ln.size() - 1]
			var o2: = (tip - c).normalized()
			out.append([tip - o2 * 0.4, o2, tip + o2 * 2.2, 0.0])
		return out
	var r: = f.traffic_rect()
	var hx: = r.size.x * 0.5
	for k in 8:
		var d: = Vector2.from_angle(TAU * float(k) / 8.0)
		var reach2: = hx / maxf(absf(d.x), absf(d.y)) + 0.9
		out.append([c + d * reach2, d, c + d * (reach2 + 2.0), 0.0])
	return out





class Search extends RefCounted:
	var game: Node = null
	var at: = Vector3.ZERO
	var plan: OutpostPlan = null
	var base: Fob = null
	var done: = false
	var ok: = false
	var why: = ""

	var way: = PackedVector2Array()
	var line: = PackedVector2Array()
	var planks: Array[Vector2] = []
	var us: = 0
	var _g: Ground = null
	var _o: = Vector2.ZERO
	var _w: = 0
	var _h: = 0
	var _cost: = PackedFloat32Array()
	var _came: = PackedInt32Array()
	var _st: = PackedByteArray()
	var _mul: = PackedFloat32Array()
	var _hk: = PackedFloat32Array()
	var _hv: = PackedInt32Array()
	var _heads: Array = []
	var _from: = {}
	var _gates: Array = []
	var _goal: = -1
	var _limit: = INF


	var _skips: Array = []


	var _at_of: = {}

	var _start_of: = {}

	func _init(g: Node, p: OutpostPlan, f: Fob) -> void :
		game = g
		plan = p
		at = p.centre
		base = f
		var a: = Vector2(at.x, at.z)
		var b: = Vector2(f.global_position.x, f.global_position.z)
		var box: = Rect2(a, Vector2.ZERO).expand(b).grow(WINDOW)
		_g = Ground.new(g, box)
		_g.own = a
		_o = box.position
		_w = int(ceil(box.size.x / CELL)) + 1
		_h = int(ceil(box.size.y / CELL)) + 1
		var n: = _w * _h
		_cost.resize(n)
		_cost.fill(INF)
		_came.resize(n)
		_came.fill(-1)
		_st.resize(n)
		_mul.resize(n)
		_limit = maxf(a.distance_to(b) * LONGER, a.distance_to(b) + 40.0)
		var thin: = OutpostLink.thin_on
		if thin:
			_skips.append(OutpostLink.home_ground(f))

			var ru: = Outpost.ruin_at(g, at, f.team)
			if ru != null and ru.plan != null and ru.centre.distance_to(at) <= Outpost.RUIN_SNAP + 0.5:
				_skips.append(OutpostLink.pit_ring(ru.plan))

		for deg in [180.0, 165.0, -165.0, 150.0, -150.0, 135.0, -135.0, 120.0, -120.0]:
			var d: = OutpostPlan.dir_at(float(deg))
			var r: = p.radius(float(deg))
			var out: = p.w2(d * (r + 3.4))
			if _g.shut(out, ROOM) or _g.shut(p.w2(d * (r + 1.6)), ROOM * 0.8):
				continue
			var inside: = p.w2(d * (r - END_IN))

			if thin:
				if _cell(out) < 0 or _g.blocks(out, inside, OutpostLink.LEG_R, _skips):
					continue
				if not _at_of.has(_cell(out)):
					_at_of[_cell(out)] = out

			_gates.append([_cell(out), inside, out])
		if _gates.is_empty():
			_fail("NO ROOM FOR ITS TRENCH")
			return
		_heads = OutpostLink.heads(f)
		for k in _heads.size():
			var h: Array = _heads[k]



			for fr: float in ([1.0, 0.6, 0.3, 0.0] if thin else [1.0]):
				var start: Vector2 = h[2]
				if fr < 1.0:
					start = (h[0] as Vector2).lerp(h[2], fr)
				if _g.shut(start, ROOM * 0.8):
					continue
				var i: = _cell(start)
				if i < 0:
					continue
				if thin and fr > 0.0 and _g.blocks(h[0], start, OutpostLink.LEG_R, _skips):
					continue
				var c0: = float(h[3]) + (1.0 - fr) * OutpostLink.SHORT_RUN
				if c0 < _cost[i]:
					_cost[i] = c0
					_st[i] = 1
					_from[i] = k
					if thin:
						_at_of[i] = start
						_start_of[k] = start
					_push(c0 + _est(i), i)
				break
		if _hv.is_empty():
			_fail("NO WAY OUT OF THE FOB")

	func _fail(w: String) -> void :
		done = true
		ok = false
		why = w

	func _cell(p: Vector2) -> int:
		var x: = int(round((p.x - _o.x) / CELL))
		var y: = int(round((p.y - _o.y) / CELL))
		if x < 0 or y < 0 or x >= _w or y >= _h:
			return -1
		return y * _w + x

	func _pt(i: int) -> Vector2:
		return _o + Vector2(float(i % _w), float(i / _w)) * CELL

	func _est(i: int) -> float:
		return maxf(_pt(i).distance_to(Vector2(at.x, at.z)) - 7.5, 0.0)

	func _push(k: float, v: int) -> void :
		_hk.append(k)
		_hv.append(v)
		var i: = _hk.size() - 1
		while i > 0:
			var p: = (i - 1) >> 1
			if _hk[p] <= _hk[i]:
				break
			var tk: = _hk[p]
			_hk[p] = _hk[i]
			_hk[i] = tk
			var tv: = _hv[p]
			_hv[p] = _hv[i]
			_hv[i] = tv
			i = p

	func _pop() -> int:
		var top: = _hv[0]
		var last: = _hk.size() - 1
		_hk[0] = _hk[last]
		_hv[0] = _hv[last]
		_hk.resize(last)
		_hv.resize(last)
		var i: = 0
		while true:
			var l: = i * 2 + 1
			if l >= last:
				break
			var r: = l + 1
			var m: = r if r < last and _hk[r] < _hk[l] else l
			if _hk[i] <= _hk[m]:
				break
			var tk: = _hk[m]
			_hk[m] = _hk[i]
			_hk[i] = tk
			var tv: = _hv[m]
			_hv[m] = _hv[i]
			_hv[i] = tv
			i = m
		return top



	func step(budget_us: = INF) -> void :
		if done:
			return
		var tp = _g.arena.get("plan") if _g.arena != null else null
		var batch: bool = tp != null and tp.has_method("batch_begin") and not bool(tp.get("_batch_on"))
		if batch:
			tp.batch_begin()
		_walk(budget_us)
		if batch:
			tp.batch_end()

	func _walk(budget_us: float) -> void :
		var t0: = Time.get_ticks_usec()
		var n: = 0
		var thin: = OutpostLink.thin_on
		while not _hv.is_empty():
			n += 1
			if n % 24 == 0 and float(Time.get_ticks_usec() - t0) > budget_us:
				us += Time.get_ticks_usec() - t0
				return
			var i: = _pop()
			if _st[i] == 3:
				continue
			_st[i] = 3
			for gt: Array in _gates:
				if int(gt[0]) == i:
					_goal = i
					_finish(gt)
					us += Time.get_ticks_usec() - t0
					return
			if _cost[i] > _limit:
				break
			var p: = _pt(i)
			if thin:
				p = _at_of.get(i, p)
			var ix: = i % _w
			var iy: = i / _w
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					if dx == 0 and dy == 0:
						continue
					var x: = ix + dx
					var y: = iy + dy
					if x < 0 or y < 0 or x >= _w or y >= _h:
						continue
					var j: = y * _w + x
					if _st[j] >= 2:
						continue
					var q: = _o + Vector2(float(x), float(y)) * CELL
					if thin:
						q = _at_of.get(j, q)
					if _st[j] == 0:

						if _g.shut(q, ROOM) or plan.sdf(plan.local_of(Vector3(q.x, 0.0, q.y))) < 1.6:
							_st[j] = 2
							continue
						var m: = 1.0
						if _g.road(q, 0.3):
							m = ROAD_COST
						elif _g.band(q):
							m = BAND_COST

						elif plan.sdf(plan.local_of(Vector3(q.x, 0.0, q.y))) < 5.0\
						and absf(OutpostPlan.angle_of(plan.local_of(Vector3(q.x, 0.0, q.y)))) < OutpostPlan.MOUTH_FROM:
							m = 6.0
						_mul[j] = m
						_st[j] = 1
					var c: = _cost[i] + p.distance_to(q) * _mul[j]
					if c < _cost[j]:


						if dx != 0 and dy != 0 and _g.shut((p + q) * 0.5, ROOM):
							continue



						if thin:
							if _at_of.has(i) or _at_of.has(j):
								if _g.blocks(p, q, OutpostLink.LEG_R, _skips):
									continue
							elif _g.cuts(p, q, OutpostLink.LEG_R):
								continue
						_cost[j] = c
						_came[j] = i
						_push(c + _est(j), j)
		us += Time.get_ticks_usec() - t0
		_fail("NO WAY FOR ITS TRENCH")

	func _finish(gt: Array) -> void :
		var cells: Array[int] = []
		var i: = _goal
		while i >= 0:
			cells.append(i)
			i = _came[i]
		cells.reverse()
		var k0: = int(_from.get(cells[0], 0))
		var h: Array = _heads[k0]
		var pts: = PackedVector2Array([_start_of.get(k0, h[2])])
		for k in range(1, cells.size() - 1):

			pts.append(_at_of.get(cells[k], _pt(cells[k])) if OutpostLink.thin_on else _pt(cells[k]))
		pts.append(gt[2])
		pts = _pull(pts)
		way = PackedVector2Array([h[0]])

		way.append_array(pts.slice(1) if pts[0].distance_to(h[0]) < 0.05 else pts)
		way.append(gt[1])
		_lay()
		done = true
		ok = line.size() >= 2
		if not ok:
			why = "NO WAY FOR ITS TRENCH"


	func _pull(pts: PackedVector2Array) -> PackedVector2Array:
		var out: = PackedVector2Array([pts[0]])
		var i: = 0
		var n: = pts.size()
		while i < n - 1:
			var j: = mini(i + 14, n - 1)
			while j > i + 1 and not _leg(pts[i], pts[j]):
				j -= 1
			out.append(pts[j])
			i = j
		return out

	func _leg(a: Vector2, b: Vector2) -> bool:
		if OutpostLink.thin_on and _g.cuts(a, b, OutpostLink.LEG_R):
			return false
		var d: = a.distance_to(b)
		var n: = maxi(1, int(ceil(d / 0.8)))
		var road: = 0
		for k in range(1, n):
			var q: = a.lerp(b, float(k) / float(n))
			if _g.shut(q, ROOM):
				return false
			if plan.sdf(plan.local_of(Vector3(q.x, 0.0, q.y))) < 1.2:
				return false
			if _g.band(q):
				return false
			if _g.road(q, 0.2):
				road += 1

		return float(road) * 0.8 < 16.0



	func _lay() -> void :
		var stroke: = TrenchBrush.resample(way, TrenchBrush.STEP)
		var arc: = TrenchBrush.arc_of(stroke)
		var roads: Array[float] = []
		var tight: Array[float] = []
		for k in stroke.size():
			if _g.road(stroke[k], 0.6):
				roads.append(arc[k])
			elif _g.shut(stroke[k], ROOM + 1.6):
				tight.append(arc[k])
		var rng: = RandomNumberGenerator.new()
		rng.seed = plan.seed ^ 4471
		var damp: = func(d: float) -> float:
			var k: = 1.0
			for r in roads:
				k = minf(k, clampf((absf(r - d) - 1.5) / 5.0, 0.0, 1.0))
			for r in tight:
				k = minf(k, clampf((absf(r - d) - 0.5) / 4.0, 0.0, 1.0))
			return k * 0.85
		var tries: Array = []
		tries.append(TrenchBrush.lay_line(stroke, FrontWorks.Style.SNAKE, plan.front, rng, stroke[0], stroke[stroke.size() - 1], damp))
		tries.append(FrontWorks.naturalise(way, 3.0, 3.0))
		tries.append(way.duplicate())
		for t: PackedVector2Array in tries:
			line = t
			if _clear(t):
				break
		planks = OutpostLink.roads_under(_g, line)

	func _clear(t: PackedVector2Array) -> bool:
		var dn: = TrenchBrush.walk(t, 0.7)
		for k in range(2, dn.size() - 2):
			if _g.shut(dn[k], 0.8):
				return false

		if OutpostLink.thin_on:
			for k in t.size() - 1:
				if _g.cuts(t[k], t[k + 1], OutpostLink.LEG_R, _skips):
					return false
		return true



static func roads_under(gr: Ground, ln: PackedVector2Array) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var arc: = TrenchBrush.arc_of(ln)
	var total: = arc[arc.size() - 1]
	var from: = -1.0
	var d: = 0.0
	while d <= total + 0.01:
		var on: bool = gr.road(TrenchBrush.point_at(ln, arc, minf(d, total), 0.0), 0.15)
		if on and from < 0.0:
			from = d
		if ( not on or d + 0.4 > total) and from >= 0.0:
			var a: = maxf(from - PLANK_PAST, 0.0)
			var b: = minf(d + PLANK_PAST, total)
			if not out.is_empty() and a - out[out.size() - 1].y < 1.6:
				out[out.size() - 1] = Vector2(out[out.size() - 1].x, b)
			elif b - a >= PLANK_MIN:
				out.append(Vector2(a, b))
			from = -1.0
		d += 0.4
	return out






static func lay(p: Outpost, base: Fob = null, found: Search = null) -> bool:
	if p == null or p.game == null or Net.puppet():
		return false
	var g: = p.game

	if base == null and p.link != null and p.link.sid != 0 and p.link.fed():
		return true
	var f: = base
	if f == null or why_not(g, p.centre, p.team, f, p) != "":
		f = pick(g, p.centre, p.team, p)
	if f == null:
		return false
	if p.link != null and p.link.to == f and p.link.sid != 0:
		return true
	var s: = found if found != null and found.done and found.ok and found.base == f\
	and found.at.distance_to(Vector3(p.centre.x, 0.0, p.centre.z)) < 0.05 and found.plan.front.dot(p.plan.front) > 0.9999\
	else Search.new(g, p.plan, f)
	s.step()
	if not s.ok:
		return false
	var tr: = g.get("trench") as TrenchNet
	if tr == null or tr.runs == null:
		return false
	if p.link != null:
		p.link.drop()
	var flat: = PackedVector2Array()
	for k in s.planks:
		flat.append(k)
	var id: int = tr.plan_stroke(s.line, KIND, p.plan.front, p.team, {"op_at": Vector2(p.centre.x, p.centre.z), 
		"op_base": Vector2(f.global_position.x, f.global_position.z), "op_planks": flat})
	return id != 0



static func attach(g: Node, s: TrenchNet.Stroke, meta: Dictionary) -> void :
	var at: Vector2 = meta.get("op_at", Vector2.INF)
	var post: Outpost = null
	for o in Outpost.live:
		if o != null and o.game == g and not o.ruin and Vector2(o.centre.x, o.centre.z).distance_to(at) < 0.2:
			post = o
	if post == null:
		return
	var l: = OutpostLink.new()
	l.post = post
	l.sid = s.id
	l.line = s.line
	l.arc = s.arc
	var b: Vector2 = meta.get("op_base", Vector2.INF)
	l.to_at = Vector3(b.x, 0.0, b.y)
	var net = g.get("supply")
	if net != null:
		for list: Array in [net.fobs, net.posts]:
			for f in list:
				if is_instance_valid(f) and Vector2(f.global_position.x, f.global_position.z).distance_to(b) < 1.0\
				and ( not f.post or f.outpost != null) and f.outpost != post:
					l.to = f
	for k: Vector2 in meta.get("op_planks", PackedVector2Array()):
		l.planks.append(k)
	post.link = l
	if not Net.puppet() and post.runners != null and post.runners.has_method("staked"):
		post.runners.call("staked", l)





func drop(replayed: = false) -> void :
	var tr: = _trench()
	if tr != null and sid != 0 and tr.strokes.has(sid) and (replayed or not Net.puppet()):
		tr.unplan_stroke(sid)
	sid = 0



func post_gone() -> void :
	kept = sid if done() else 0
	drop(true)
	post = null


func _trench() -> TrenchNet:
	return post.game.get("trench") as TrenchNet if post != null and post.game != null else null


func stroke() -> TrenchNet.Stroke:
	var tr: = _trench()
	return tr.strokes.get(sid) if tr != null and sid != 0 else null



func progress() -> float:
	var s: = stroke()
	if s == null or s.spans.is_empty():
		return 0.0
	return float(s.dug_count()) / float(s.spans.size())


func done() -> bool:
	var s: = stroke()
	return s != null and s.dug_count() == s.spans.size()



func fed(depth: = 0) -> bool:
	if to == null or not is_instance_valid(to) or to.hp <= 0.0 or not to.built or post == null or to.team != post.team:
		return false
	if to.outpost == null:
		return true
	return depth < 16 and to.outpost.link != null and to.outpost.link.fed(depth + 1)



func base() -> Fob:
	var f: = to
	for _i in 16:
		if f == null or not is_instance_valid(f) or f.outpost == null:
			return f if f != null and is_instance_valid(f) else null
		f = f.outpost.link.to if f.outpost.link != null else null
	return null


func words() -> String:
	if not fed():
		return "CUT OFF"
	var p: = progress()
	return "LINKED" if p >= 1.0 else "TRENCH %d%%" % int(p * 100.0)


func length() -> float:
	return arc[arc.size() - 1] if not arc.is_empty() else 0.0



func off_line(p: Vector2) -> float:
	var best: = INF
	for i in line.size() - 1:
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, line[i], line[i + 1])))
	return best



func point(d: float) -> Vector2:
	return TrenchBrush.point_at(line, arc, clampf(d, 0.0, length()), 0.0)



func dig_now() -> void :
	var tr: = _trench()
	if tr != null and sid != 0:
		tr.dig_stroke_now(sid)






static func on_cut(g: Node, r: Rect2) -> void :
	for o in Outpost.live:
		if o == null or o.game != g or o.link == null:
			continue
		if not o.link.planks.is_empty():
			o.link.lay_planks(r)
		o.link.clear_plants(r)






static var plants_off: bool = not UserArgs.args.has("--oldlinkplants")


func clear_plants(r: Rect2) -> void :

	if not plants_off or post == null:
		return
	var g = post.game
	var arena = g.get("arena") if g != null else null
	var tr: = _trench()
	if arena == null or tr == null or tr.runs == null or sid == 0 or not arena.has_method("_planting_ready")\
	or not arena._planting_ready():
		return
	var near: = r.grow(0.5)
	var d: = 0.3
	var total: = length()
	var any: = false
	while d < total:
		var q: = point(d)
		if near.has_point(q) and tr.runs.sdf(q.x, q.y) < -0.2:
			any = true
			if arena.growth != null:
				arena.growth._flatten_scrub(Vector3(q.x, 0.0, q.y), TrenchBrush.width_of(KIND) * 0.5 + 0.3)
		d += 0.7
	if any:
		arena.skin.cull_shrubs_within(near, func(p: Vector3) -> bool: return tr.runs.sdf(p.x, p.z) < 0.2)
		arena.skin.cull_shrubs_flush()


func lay_planks(r: Rect2) -> void :
	var s: = stroke()
	if s == null:
		return
	for pi in planks.size():
		var pk: = planks[pi]
		for k in s.spans.size():
			if s.dug[k] != 1:
				continue
			var sp: = s.spans[k]
			var a: = maxf(pk.x, sp.x)
			var b: = minf(pk.y, sp.y)
			if b - a < 0.2:
				continue
			var key: = Vector2i(pi, k)
			if _laid.has(key):
				continue
			if not r.grow(3.0).has_point(point((a + b) * 0.5)):
				continue
			_laid[key] = true
			ROAD_PLANKS.lay(post.game, self, a, b, absf(a - pk.x) < 0.01, absf(b - pk.y) < 0.01)
