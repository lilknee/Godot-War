class_name OneMapFlags
extends RefCounted
















































static var on: = not UserArgs.args.has("--noonemapflags")



const CAPTURE_S: = 60.0

const LETTERS: = ["A", "B", "C", "D", "E", "F", "G", "H", "J", "K", "L", "M", "N", "P", "R", 
	"S"]


const RING_RS: = [14.0, 12.0, 10.5]
const RING_SWING: = 0.75

const GAP: = 7.6

const SLIDE: = 44.0
const SLIDE_STEP: = 4.0
const BEARINGS: = 16


const POST_ROAD: = 5.5
const POST_HOUSE: = 4.0
const ARC_ROAD: = 2.4
const ARC_HOUSE: = 2.0
const ARC_WORKS: = 3.5

const EDGE_IN: = 30.0


const BARE_SHARE: = 0.55
const SLIDE_COST: = 0.012
const RUN_MIN: = 8.0

const SAMPLES: = 28

const REACH_PAD: = 1.5



class Site:
	var at: = Vector2.ZERO
	var letter: = "A"
	var sector: = -1

	var ring_r: = 0.0
	var dug: = 0.0


	var kind: = -1
	var reach: = CapturePoints.REACH


	var slid: = 0.0
	var free: = false


	var town: = -1

	var word: = ""


	var pattern: = -1
	var runs: Array = []
	var extent: = 0.0



	func keep_r() -> float:
		return maxf(ring_r, extent)



	func trench_points(step: = 2.0) -> PackedVector2Array:
		var out: = PackedVector2Array()
		for pts: PackedVector2Array in runs:
			var s: = step
			for i in pts.size():
				if i > 0:
					s += pts[i].distance_to(pts[i - 1])
				if s >= step:
					out.append(pts[i])
					s = 0.0
		return out



static func enabled() -> bool:
	return on and OneMapFront.on





static func live(g: Node) -> bool:
	if not enabled() or g == null:
		return false
	var c = g.get("cfg")
	return c != null and (int(c.mode) == MatchConfig.Mode.CAMPAIGN or SandboxGround.rts_front(c))



static func campaign(g: Node) -> bool:
	if not live(g):
		return false
	var c = g.get("cfg")
	return c != null and int(c.mode) == MatchConfig.Mode.CAMPAIGN



static func rts_posts(g: Node) -> bool:
	return live(g) and not campaign(g) and wanted(g)



static func wanted(g: Node) -> bool:
	var p: = plan_of(g) if live(g) else null
	return p != null and not p.flag_sites.is_empty()



static func plan_of(g: Node) -> OneMapPlan:
	if g == null or g.get("arena") == null or g.arena.plan == null:
		return null
	var f = g.arena.plan.farm
	return f as OneMapPlan if f is OneMapPlan else null



static func capture_s(g: Node) -> float:
	if campaign(g):
		return CAPTURE_S


	if g != null and RtsConquest.on(g.get("cfg")) and not RtsConquest.classic(g.get("cfg")):
		return RtsConquest.CAPTURE_S
	return maxf(RtsSettings.i().point_capture_time, 1.0)




static func letter_for(front: CampaignFront, k: int, i: int) -> String:
	if front.is_city(k):

		return String(LETTERS[clampi(i, 0, 6 if CityAssault.on else 2)])
	var rank: = 0
	for j: int in front.towns():
		if j < k and not front.is_city(j):
			rank += 1
	return String(LETTERS[mini(3 + rank, LETTERS.size() - 1)])







static func lay(p: OneMapPlan, map_seed: int) -> Array:
	var out: Array = []
	if not enabled() or p.works == null:
		return out

	var want: Array = _rts_want(p) if SandboxGround.rts_staged() else _campaign_want(p)

	if SandboxGround.conquest_staged():
		want = ConquestSites.front_want(p)

	elif SandboxGround.classic_staged():
		ConquestSites.name_front(p, want)
	var rng: = RandomNumberGenerator.new()
	rng.seed = map_seed ^ 61862

	if FlagWorks.on and FlagWorks.salt != 0:
		rng.seed = hash(Vector2i(map_seed, FlagWorks.salt))


	var kinds: = FlagWorks.deal(want.size(), rng) if FlagWorks.on else PackedInt32Array()
	for wi in want.size():
		var w: Array = want[wi]
		var s: = _site(p, w[0], rng, kinds[wi] if wi < kinds.size() else FlagWorks.Kind.RING)
		s.letter = String(w[1])
		s.sector = int(w[2])
		s.town = int(w[3])
		s.word = String(w[4]) if w.size() > 4 else ""
		out.append(s)

	p.works._grid.clear()
	p.works.took_runs()
	return out



static func _campaign_want(p: OneMapPlan) -> Array:
	var want: Array = []

	if CampaignTownGround.applies():
		return want
	var city: = p.assault_points() if CityAssault.on else p.front_points()
	for i in mini(city.size(), 7 if CityAssault.on else 3):
		want.append([city[i], String(LETTERS[i]), p.city_sector, -1])
	var towns: Array = p.stamps.duplicate()
	towns.sort_custom( func(x: Array, y: Array) -> bool: return int(x[2]) < int(y[2]))
	for rank in towns.size():
		var st: Array = towns[rank]
		var v: VillagePlan = st[0]


		want.append([v.square_at + (st[1] as Vector2), 
			String(LETTERS[mini(3 + rank, LETTERS.size() - 1)]), int(st[2]), -1])
	return want






static func _rts_want(p: OneMapPlan) -> Array:
	var want: Array = []
	if CityAssault.on:


		var city: = p.rts_flag_points() if CityPlan.rts_flags_here() else p.front_points()
		for i in mini(city.size(), 3):
			want.append([city[i], "", p.city_sector, 0])
	else:
		want.append([p.square_at, "", p.city_sector, 0])
		for k in p.stamps.size():
			var st: Array = p.stamps[k]
			var v: VillagePlan = st[0]
			want.append([v.square_at + (st[1] as Vector2), "", int(st[2]), 1 + k])


	var along: = Vector2(0.0, -1.0)
	var f = FrontStage.front
	if f != null:
		var d: Vector2 = (f.depots[1] as Vector2) - (f.depots[0] as Vector2)
		if d.length() > 1.0:
			along = d.normalized()
	want.sort_custom( func(x: Array, y: Array) -> bool:
		var ax: float = (x[0] as Vector2).dot(along)
		var ay: float = (y[0] as Vector2).dot(along)
		return ax < ay if absf(ax - ay) > 0.5 else (x[0] as Vector2).x < (y[0] as Vector2).x)
	for k in want.size():
		want[k][1] = String(CapturePoints.VILLAGE_LETTERS[mini(k, CapturePoints.VILLAGE_LETTERS.size() - 1)])
	return want



static func _site(p: OneMapPlan, at: Vector2, rng: RandomNumberGenerator, kind: = 0) -> Site:
	var s: = Site.new()


	if p.parl_flag != Vector2.INF and p.parl_flag.distance_to(at) < 0.5:
		s.at = at
		s.kind = PointSites.Kind.TOWN
		return s



	if EastTowns.active() and p.park.size.x > 0.0 and p.park.get_center().distance_to(at) < 0.5:
		s.at = at
		s.kind = PointSites.Kind.TOWN
		return s


	var reach: = SLIDE + float(RING_RS[0]) + RING_SWING * 2.0 + ARC_ROAD + (8.0 if not FlagWorks.on
		else FlagWorks.OUT_PAST + 5.0)
	var near: = _obstacles(p, at, reach)
	var best: = Vector2.INF
	var best_rr: = 0.0
	var best_score: = - INF
	var first: = Vector2.INF
	var r: = 0.0
	while r <= SLIDE + 0.01:
		var n: = 1 if r == 0.0 else BEARINGS
		for k in n:
			var c: = at + Vector2.from_angle(TAU * (float(k) + (0.5 if int(r / SLIDE_STEP) % 2 == 1 else 0.0))
				/ float(n)) * r
			if not _post_ok(p, c, near):
				continue
			if first == Vector2.INF:
				first = c
			for rr: float in RING_RS:
				var score: = _ring_share(p, c, rr, near) - r * SLIDE_COST
				if score > best_score + 0.0001:
					best_score = score
					best = c
					best_rr = rr


		if best_score >= 1.0 - (r + SLIDE_STEP) * SLIDE_COST:
			break
		r += SLIDE_STEP
	if best == Vector2.INF:


		s.at = at
		s.free = true
		s.kind = PointSites.Kind.TOWN
		return s
	var n0: = p.works.runs.size()
	var dug: = 0.0
	if best_score > 0.0:
		if FlagWorks.on and kind != FlagWorks.Kind.RING:
			var got: = FlagWorks.dig(p.works, kind, best, best_rr, rng, 
				func(q: Vector2) -> bool: return _arc_ok(p, q, near))
			dug = float(got.dug)



			if dug <= 0.0 and EastTowns.active():
				dug = _dig(p, best, best_rr, near, rng)
				kind = FlagWorks.Kind.RING
		else:
			dug = _dig(p, best, best_rr, near, rng)

	if dug > 0.0:
		s.pattern = kind if FlagWorks.on else FlagWorks.Kind.RING
		for i in range(n0, p.works.runs.size()):
			var dug_run: FrontWorks.Run = p.works.runs[i]
			if dug_run.closed:
				continue
			s.runs.append(dug_run.pts)
			for q in dug_run.pts:
				s.extent = maxf(s.extent, q.distance_to(best))
	s.at = best
	s.slid = best.distance_to(at)
	s.ring_r = best_rr if dug > 0.0 else 0.0
	s.dug = dug
	if dug >= BARE_SHARE:
		s.kind = PointSites.Kind.TRENCH
	else:


		s.kind = PointSites.Kind.TOWN if p.village_gap(best) < 0.0 else -1
	s.reach = maxf(CapturePoints.REACH, best_rr + REACH_PAD) if dug >= 0.25\
	else CapturePoints.REACH
	return s




static func _obstacles(p: OneMapPlan, at: Vector2, reach: float) -> Dictionary:
	var roads: Array = []
	var box: = Rect2(at - Vector2(reach, reach), Vector2(reach, reach) * 2.0)
	for rd in p.roads:
		var hw: = float(rd.width) * 0.5
		var a: Vector2 = rd.a
		var b: Vector2 = rd.b
		var rb: = Rect2(Vector2(minf(a.x, b.x), minf(a.y, b.y)), Vector2.ZERO)\
		.expand(Vector2(maxf(a.x, b.x), maxf(a.y, b.y))).grow(hw)
		if rb.intersects(box):
			roads.append([a, b, hw])
	var rects: Array[Rect2] = []
	for rc: Rect2 in p._occupied:
		if rc.intersects(box):
			rects.append(rc)
	for b in p.town_blocks:
		if (b.rect as Rect2).intersects(box):
			rects.append(b.rect)
	for b in p.sites:
		if (b.rect as Rect2).intersects(box):
			rects.append(b.rect)
	var marks: Array[Vector2] = []
	var w: FrontWorks = p.works
	for list in [w.wreck_sites, w.nest_sites, w.rock_sites]:
		for e: Array in list:
			if box.has_point(e[0]):
				marks.append(e[0])
	for pts: PackedVector2Array in [w.wire_pts, w.trap_pts]:
		for q in pts:
			if box.has_point(q):
				marks.append(q)
	var park: = p.park if p.park.size.x > 0.0 and p.park.intersects(box) else Rect2()
	return {"roads": roads, "rects": rects, "marks": marks, "park": park}




static func _post_ok(p: OneMapPlan, c: Vector2, near: Dictionary) -> bool:
	var lim: = p.half - EDGE_IN
	if absf(c.x) > lim or absf(c.y) > lim:
		return false

	if p.terraces != null and p.terraces.rock_near(c, CapturePost.FOOT_R + 2.0):
		return false
	if p.water != null and not p.water.clear(c, CapturePost.FOOT_R + 4.0):
		return false
	for e: Array in near.roads:
		if FrontWorks._seg_dist(c, e[0], e[1]) - float(e[2]) < POST_ROAD:
			return false
	for rc: Rect2 in near.rects:
		if rc.grow(POST_HOUSE).has_point(c):
			return false
	for q: Vector2 in near.marks:
		if q.distance_to(c) < CapturePost.FOOT_R + 1.0:
			return false
	return not p.works.near(c, CapturePost.FOOT_R)



static func _arc_ok(p: OneMapPlan, q: Vector2, near: Dictionary) -> bool:
	var lim: = p.half - EDGE_IN
	if absf(q.x) > lim or absf(q.y) > lim:
		return false

	if p.terraces != null and p.terraces.rock_near(q, 2.5):
		return false
	if p.water != null and not p.water.clear(q, 3.0):
		return false
	for e: Array in near.roads:
		if FrontWorks._seg_dist(q, e[0], e[1]) - float(e[2]) < ARC_ROAD:
			return false
	for rc: Rect2 in near.rects:
		if rc.grow(ARC_HOUSE).has_point(q):
			return false

	var park: Rect2 = near.park
	if park.size.x > 0.0 and park.grow(ARC_HOUSE).has_point(q):
		return false
	for m: Vector2 in near.marks:
		if m.distance_to(q) < ARC_WORKS + 1.0:
			return false
	return not p.works.near(q, ARC_WORKS)




static func _ring_share(p: OneMapPlan, c: Vector2, rr: float, near: Dictionary) -> float:
	var ok: = 0
	var sw: = RING_SWING * 1.6
	for k in SAMPLES:
		var d: = Vector2.from_angle(TAU * float(k) / float(SAMPLES))
		if _arc_ok(p, c + d * (rr - sw), near) and _arc_ok(p, c + d * (rr + sw), near):
			ok += 1
	return float(ok) / float(SAMPLES)






static func _dig(p: OneMapPlan, c: Vector2, rr: float, near: Dictionary, 
		rng: RandomNumberGenerator) -> float:
	var w: FrontWorks = p.works
	var arcs: = 4 if TAU / 4.0 * rr - GAP >= 12.5 else 3
	var span: = TAU / float(arcs) - GAP / rr
	var base: = rng.randf() * TAU
	var dug: = 0.0
	for k in arcs:
		var mid_a: = base + TAU * float(k) / float(arcs)
		var a0: = mid_a - span * 0.5
		var got: Array[Vector2] = []
		var put: = func(d: float, lat: float) -> void :
			var q: Vector2 = c + Vector2.from_angle(a0 + d / rr) * (rr + lat * RING_SWING)
			if not got.is_empty() and got[got.size() - 1].distance_to(q) < 0.3:
				return
			got.append(q)
		var styles: Array[int] = [FrontWorks.Style.ZIGZAG, FrontWorks.Style.BAYS, 
			FrontWorks.Style.SNAKE]
		FrontWorks.lay(styles[rng.randi() % styles.size()], rng, put, 0.0, span * rr, 0.0, 1.0)

		var run: = PackedVector2Array()
		for i in got.size() + 1:
			var q: Vector2 = got[i] if i < got.size() else Vector2.INF
			if q != Vector2.INF and _arc_ok(p, q, near):
				run.append(q)
				continue
			if run.size() >= 2 and TrenchBrush.length_of(run) >= RUN_MIN:
				var r: = w._new_run(FrontWorks.Kind.FIRE, FrontWorks.FIRE_W, -1, 
					Vector2.from_angle(mid_a))
				r.pts = run
				w._settle(r)
				w.runs.append(r)
				w._grid.clear()
				dug += TrenchBrush.length_of(run)
			run = PackedVector2Array()
	return dug / (TAU * rr)







static func sites(g: Node) -> Array:
	var out: Array = []
	var taken: Array = []
	for s: Site in plan_of(g).flag_sites:
		var at: = Vector3(s.at.x, 0.0, s.at.y)
		if s.free:
			at = CapturePoints.slide_to_ground(g, at, taken)
		taken.append(at)
		out.append([at, s.letter, s.town, s.kind, maxf(s.ring_r + RING_SWING, s.extent) + 2.0, s.reach, s.word])
	return out



static func site_of(g: Node, letter: String) -> Site:
	var p: = plan_of(g)
	if p == null:
		return null
	for s: Site in p.flag_sites:
		if s.letter == letter:
			return s
	return null
