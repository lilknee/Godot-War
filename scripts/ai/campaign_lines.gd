class_name CampaignLines
extends RefCounted










































enum Rank{FORWARD, MAIN, FALLBACK}

const RANK_NAME: = ["forward", "main", "fall-back"]

const RANK_BACK: = [170.0, 850.0, 2000.0]

const STAGE_WORK: = [0.0, 1500.0, 2100.0, 2700.0, 3300.0]

const STAGE_STORES: = [0.0, 0.0, 0.06, 0.08, 0.12]



const DITCH_OUT: = 34.0
const DITCH_WORK: = 1800.0
const DITCH_NEAR: = 30.0
const STAGE_NAME: = ["", "fire trench", "wire and pits", "dugouts and MG nests", 
	"mines and tank traps"]
const LAST: = 4


const BUNKER_GAP: = 150.0
const PIT_GAP: = 120.0
const PIT_BACK: = 28.0


const WORK_R: = 380.0
const UNDER_FIRE: = 0.5




const ENGINEERS: = 1.0
const RATE: = {CampaignUnit.Kind.RIFLES: 1.0, CampaignUnit.Kind.MG: 0.6, 
	CampaignUnit.Kind.AT: 0.6, CampaignUnit.Kind.MORTAR: 0.4, CampaignUnit.Kind.RECON: 0.3, 
	CampaignUnit.Kind.TANKS: 0.0, CampaignUnit.Kind.IFV: 0.2, CampaignUnit.Kind.AA: 0.6, 
	CampaignUnit.Kind.APC: 0.0, CampaignUnit.Kind.HELI: 0.0}

const SITE_GAP: = 280.0

const SITE_AT_ONCE: = 2


const SAME_LINE: = 600.0

const DIGGERS_NEAR: = 450.0

const UNBEGUN: = 7200.0


const HOLD_R: = 140.0
const BELT: = 75.0

const TRENCH_NEAR: = 45.0











const LIVE_OPEN: = 36
const LIVE_TOP_UP: = 2.0

var war: CampaignWar = null
var front: CampaignFront = null
var positions: Array = []







const SNAP_LINE: = 400.0
const SNAP_TREES: = 150.0

const HELD_MIN: = 60.0
const HELD_MAX: = 420.0
static var hold_on: bool = not UserArgs.args.has("--oldholdline")





func hold_spot(side: int, want: Vector2, uid: int, lp: = Vector2.INF, back: = Vector2.ZERO) -> Vector2:
	if not hold_on:
		return want
	var aim: = want + Vector2(float(uid % 5 - 2) * 70.0, 0.0)
	var best: = Vector2.INF
	var best_d: = SNAP_LINE
	for p in positions:
		if int(p.side) != side or bool(p.lost) or int(p.rank) > 1 or int(p.stage) < 1:
			continue
		for line in p.trace:
			var pts: PackedVector2Array = line
			for k in range(1, pts.size()):
				var q: = Geometry2D.get_closest_point_to_segment(aim, pts[k - 1], pts[k])
				var d: = q.distance_to(want)
				if d < best_d:
					best_d = d
					best = q
	if best != Vector2.INF:
		return best


	if lp == Vector2.INF:
		var cy: = contact_y(want.x)
		if cy == INF:
			return want
		lp = Vector2(want.x, cy)
		back = Vector2(0.0, 1.0 if side == 0 else -1.0)
	return tree_line_behind(want, lp, back)






static func tree_line_behind(want: Vector2, lp: Vector2, back: Vector2) -> Vector2:
	for shift: float in [0.0, FarmPlan.F_PRIMARY * FarmPlan.grain() * 0.5, FarmPlan.F_PRIMARY * FarmPlan.grain()]:
		var from: = want + back * shift
		var q: = tree_line_spot(from)
		var off: = (q - lp).dot(back)
		if q != from and off >= HELD_MIN and off <= HELD_MAX:
			return q
	return want











func add_player_line(side: int, pts: PackedVector2Array, face: Vector2, kit: int, ai: = false) -> String:
	made.clear()
	if pts.size() < 2 or TrenchBrush.length_of(pts) < DefenceLine.MIN_LEN:
		return "draw it longer"
	if face.length_squared() < 1e-06:
		return "hold and drag the way it faces first"
	var f: = face.normalized()


	var pieces: Array = []
	var cur_s: = -2
	var cur: = PackedVector2Array()
	for q in TrenchBrush.resample(pts, 4.0):
		var s: = front.sector_at(q)
		if s < 0:
			continue
		if s != cur_s:
			if cur.size() > 0:
				pieces.append([cur_s, cur])
			cur_s = s
			cur = PackedVector2Array()
		cur.append(q)
	if cur.size() > 0:
		pieces.append([cur_s, cur])
	for pc: Array in pieces:
		var s: int = pc[0]
		var line: PackedVector2Array = pc[1]
		if TrenchBrush.length_of(line) < DefenceLine.MIN_LEN:
			continue
		var c: = front.centre_of(s)
		var local: = PackedVector2Array()
		for q in line:
			local.append(q - c)
		var key: = "defence:%d:%d:%d" % [side, s, _next_id]


		var plan: Dictionary = ColdCode.alone(&"defence line", DefenceLine.plan.bind(local, f, key, kit))
		if plan.is_empty():
			continue
		var mid: = TrenchBrush.point_at(line, TrenchBrush.arc_of(line), TrenchBrush.length_of(line) * 0.5, 0.0)

		if war.own_at(mid) * (1.0 if side == 0 else -1.0) < -0.5:
			continue
		var id: = _next_id
		_site(side, Rank.MAIN, s, mid, true)


		positions[positions.size() - 1]["player"] = not ai
		if ai:
			positions[positions.size() - 1]["ai"] = true
		take_layout(id, DefenceLine.paper_stages(plan, side, c))
		made.append(id)
	if made.is_empty():
		return "draw it on ground you hold"
	if not ai:
		war.say(side, "Your defence line is marked out: the men near it will dig it.", pts[0])
	return ""




static func tree_line_spot(want: Vector2) -> Vector2:
	if not hold_on:
		return want
	var a: float = FarmPlan.campaign_angle if FarmPlan.campaign_angle != INF else 0.0
	var nrm: = Vector2( - sin(a), cos(a))

	if FarmPlan.campaign_warp != null:
		var q: Vector2 = FarmPlan.campaign_warp.inv(want)
		var on: Vector2 = FarmPlan.campaign_warp.f(q + nrm * (FarmPlan._f_prim(FarmPlan.front_primary_near(want)) - q.dot(nrm)))
		return on if on.distance_to(want) <= SNAP_TREES else want

	if absf(nrm.y) < 0.85:
		return want
	var k: = FarmPlan.front_primary_near(want)
	var off: float = FarmPlan._f_prim(k) - want.dot(nrm)
	return want + nrm * off if absf(off) <= SNAP_TREES else want
var _next_id: = 1

var made: Array = []

var laid_n: = 0


var _by_sector: = {}
var _near_cache: = {}



var _rec_fort: = {}


var _live_queue: Array = [[], []]


func setup(w: CampaignWar) -> void :
	war = w
	front = w.front


func next_id() -> int:
	return _next_id


func set_next_id(n: int) -> void :
	_next_id = maxi(n, _next_id)





func think(side: int, a: int, pressed: bool) -> void :
	var span: = front.area_span(a, side)
	var sgn: = 1.0 if side == 0 else -1.0
	var sited: = 0
	var c0: = int(span.x / CampaignFront.SECTOR)
	var c1: = int(ceil(span.y / CampaignFront.SECTOR))


	var plan: = war.plan_of(side, a, CampaignWar.PLAN_LINE)
	if not plan.is_empty():
		for c in range(c0, c1):
			if sited >= SITE_AT_ONCE:
				return
			var x: = (float(c) + 0.5) * CampaignFront.SECTOR
			var y: = _plan_y(plan.pts, x)
			if y == INF:
				continue
			var want: = Vector2(x, y)
			var s: = front.sector_at(want)
			if s < 0 or war.own_at(want) * sgn < 0.0:
				continue
			if _line_near(side, Rank.FORWARD, c, y, SAME_LINE / 3.0) or _crowded(side, s, y, SITE_GAP / 2.0):
				continue
			_site(side, Rank.FORWARD, s, want, true)
			sited += 1
	for c in range(c0, c1):
		var x: = (float(c) + 0.5) * CampaignFront.SECTOR
		var y_line: = _contact_y(x, side)
		if y_line == INF:
			continue


		if war.grand and not _in_contact(x, side):
			continue
		for rank in [Rank.FORWARD, Rank.MAIN, Rank.FALLBACK]:
			if sited >= SITE_AT_ONCE:
				return
			if rank == Rank.FALLBACK and not pressed and not _ready_for_depth(side, c):
				continue
			var want: = Vector2(x, y_line + sgn * float(RANK_BACK[rank]))
			var s: = front.sector_at(want)
			if s < 0 or war.own_at(want) * sgn < 0.3:
				continue
			if _line_near(side, rank, c, want.y) or _crowded(side, s, want.y):
				continue
			if rank == Rank.FORWARD and not _diggers(side, want):
				continue
			_site(side, rank, s, want)
			sited += 1




func _site(side: int, rank: int, s: int, want: Vector2, drawn: = false) -> void :
	positions.append({"id": _next_id, "side": side, "rank": rank, "sector": s, 
		"k": FarmPlan.front_primary_near(want), "y": want.y, "stage": 0, "work": 0.0, 
		"layout": {}, "trace": [], "wire": [], "mines": PackedVector2Array(), "traps": [], 
		"lost": false, "asked": false, "said": "", "at": war.clock, "drawn": drawn})
	_next_id += 1




func site_opening(side: int, rank: int, s: int, want: Vector2, stage: int) -> void :
	_site(side, rank, s, want)
	positions[positions.size() - 1]["open_to"] = clampi(stage, 1, LAST)



static func _plan_y(pts: PackedVector2Array, x: float) -> float:
	for k in range(1, pts.size()):
		var a: = pts[k - 1]
		var b: = pts[k]
		if (x >= a.x and x <= b.x) or (x >= b.x and x <= a.x):
			if absf(b.x - a.x) < 0.01:
				return (a.y + b.y) * 0.5
			return lerpf(a.y, b.y, (x - a.x) / (b.x - a.x))
	return INF





func _contact_y(x: float, side: = -1) -> float:
	if war.grand:
		if side < 0:
			return contact_y(x)
		return _mean_y(war.line_pts_of(side), x)

	return _mean_y(war.line_pts, x)





func contact_ys(xs: PackedFloat64Array) -> PackedFloat64Array:
	if not war.grand:
		return _mean_ys(war.line_pts, xs)
	var y0: = _mean_ys(war.line_pts_of(0), xs)
	var y1: = _mean_ys(war.line_pts_of(1), xs)
	var gap: = float(CampaignBook.i().rule("grand.contact_gap", 1400.0))
	var out: = PackedFloat64Array()
	out.resize(xs.size())
	for i in xs.size():
		if y0[i] == INF or y1[i] == INF or absf(y0[i] - y1[i]) > gap:
			out[i] = INF
		else:
			out[i] = (y0[i] + y1[i]) * 0.5
	return out






func contact_y(x: float) -> float:
	if not war.grand:
		return _contact_y(x)
	var y0: = _mean_y(war.line_pts_of(0), x)
	var y1: = _mean_y(war.line_pts_of(1), x)
	if y0 == INF or y1 == INF:
		return INF
	if absf(y0 - y1) > float(CampaignBook.i().rule("grand.contact_gap", 1400.0)):
		return INF
	return (y0 + y1) * 0.5




func _in_contact(x: float, side: int) -> bool:
	var ya: = _mean_y(war.line_pts_of(side), x)
	var yb: = _mean_y(war.line_pts_of(1 - side), x)
	return ya != INF and yb != INF and absf(ya - yb) <= float(CampaignBook.i().rule("grand.line_contact", 2200.0))



static func _mean_y(pts: PackedVector2Array, x: float) -> float:
	var sum: = 0.0
	var n: = 0
	var half: = CampaignFront.SECTOR * 0.5
	for k in range(0, pts.size() - 1, 2):
		var m: = (pts[k] + pts[k + 1]) * 0.5
		if absf(m.x - x) < half:
			sum += m.y
			n += 1
	return sum / float(n) if n > 0 else INF





static func _mean_ys(pts: PackedVector2Array, xs: PackedFloat64Array) -> PackedFloat64Array:
	var n: = xs.size()
	var sum: = PackedFloat64Array()
	sum.resize(n)
	sum.fill(0.0)
	var cnt: = PackedInt32Array()
	cnt.resize(n)
	cnt.fill(0)
	var order: Array = range(n)
	order.sort_custom( func(i: int, j: int) -> bool: return xs[i] < xs[j] or (xs[i] == xs[j] and i < j))
	var sx: = PackedFloat64Array()
	for i: int in order:
		sx.append(xs[i])
	var half: = CampaignFront.SECTOR * 0.5
	for k in range(0, pts.size() - 1, 2):
		var m: = (pts[k] + pts[k + 1]) * 0.5
		var j: = sx.bsearch(m.x - half - 1.0)
		while j < n and sx[j] < m.x + half + 1.0:
			var i: int = order[j]
			if absf(m.x - xs[i]) < half:
				sum[i] += m.y
				cnt[i] += 1
			j += 1
	var out: = PackedFloat64Array()
	out.resize(n)
	for i in n:
		out[i] = sum[i] / float(cnt[i]) if cnt[i] > 0 else INF
	return out




func _line_near(side: int, rank: int, c: int, y: float, tol: = SAME_LINE) -> bool:
	for p in positions:
		if int(p.side) == side and int(p.rank) == rank and not bool(p.lost)\
		and front.sectors[int(p.sector)].c == c and absf(float(p.y) - y) < tol:
			return true
	return false



func _held_by(side: int, p: Dictionary) -> bool:
	var r2: = (HOLD_R * 1.5) * (HOLD_R * 1.5)
	for u in war.units:
		if u.side != side or u.empty() or u.live:
			continue
		if not (p.get("box", Rect2()) as Rect2).grow(HOLD_R * 1.5).has_point(u.pos):
			continue
		for line: PackedVector2Array in p.trace:
			for k in range(1, line.size()):
				if Geometry2D.get_closest_point_to_segment(u.pos, line[k - 1], line[k]).distance_squared_to(u.pos) < r2:
					return true
	return false




func ours_near(side: int, at: Vector2, r: float, since: float) -> bool:
	var r2: = r * r
	for p in _near_positions(at):
		if int(p.side) != side or int(p.stage) < 1:
			continue
		if bool(p.lost) and float(p.get("lost_t", - INF)) < since:
			continue
		if not (p.get("box", Rect2()) as Rect2).grow(r).has_point(at):
			continue
		for line: PackedVector2Array in p.trace:
			for k in range(1, line.size()):
				if Geometry2D.get_closest_point_to_segment(at, line[k - 1], line[k]).distance_squared_to(at) < r2:
					return true
	return false



func _diggers(side: int, at: Vector2) -> bool:
	for u in war.units:
		if u.side == side and not u.empty() and not u.is_hull() and u.pos.distance_to(at) < DIGGERS_NEAR:
			return true
	return false


func _index() -> void :
	_by_sector.clear()
	_near_cache.clear()
	for p in positions:
		if (p.trace as Array).is_empty():
			continue
		var s: = int(p.sector)
		if not _by_sector.has(s):
			_by_sector[s] = []
		_by_sector[s].append(p)



func _near_positions(at: Vector2) -> Array:
	var s: = front.sector_at(at)
	if s < 0:
		return []
	if _near_cache.has(s):
		return _near_cache[s]
	var out: Array = []
	out.append_array(_by_sector.get(s, []))
	for nb in front.neighbours(s):
		out.append_array(_by_sector.get(nb, []))
	_near_cache[s] = out
	return out


func _crowded(side: int, s: int, y: float, gap: = SITE_GAP) -> bool:
	for p in positions:
		if int(p.side) == side and int(p.sector) == s and absf(float(p.y) - y) < gap:
			return true
	return false



func _ready_for_depth(side: int, c: int) -> bool:
	var got: = 0
	for p in positions:
		if int(p.side) != side or bool(p.lost) or int(p.rank) == Rank.FALLBACK:
			continue
		if front.sectors[int(p.sector)].c == c and int(p.stage) >= 2:
			got += 1
	return got >= 2






func work(dt: float) -> void :

	for k in range(positions.size() - 1, -1, -1):
		var q: Dictionary = positions[k]

		if int(q.rank) == Rank.FORWARD and not bool(q.get("drawn", false)) and int(q.stage) == 0\
		and float(q.work) <= 0.0 and war.clock - float(q.get("at", 0.0)) > UNBEGUN:
			positions.remove_at(k)
	fortify()
	var helped: = _engineers()
	for p in positions:
		if bool(p.lost):
			continue
		var s: = int(p.sector)
		var mid: = _mid(p)
		var sgn: = 1.0 if int(p.side) == 0 else -1.0


		if war.own_at(mid) * sgn < -0.5 and not _held_by(int(p.side), p):
			p.lost = true
			p.lost_t = war.clock
			war.say(int(p.side), "The %s line at %s is lost." % [RANK_NAME[int(p.rank)], 
				front.sectors[s].name], mid)
			continue






		if int(p.stage) >= _last(p) or (s == war.live_sector and not OneMapFront.on):
			continue



		var drawn_om: = onemap_drawn(p)
		if drawn_om and int(p.stage) == 0:
			continue
		var rate: = 0.0
		for u in war._near(mid, WORK_R):
			if u.side != int(p.side) or (u.live and not drawn_om) or u.empty() or u.is_hull():
				continue
			if u.order != CampaignUnit.Order.HOLD or u.goal != Vector2.INF\
			or u.pos.distance_to(mid) > WORK_R:
				continue
			rate += float(RATE.get(u.kind, 0.3)) * float(u.men.size()) / 8.0\
			* (UNDER_FIRE if war.clock - u.engaged_t < 60.0 else 1.0)
		if helped.has(int(p.id)):
			rate += ENGINEERS

		for hq in war.hqs:
			if int(hq.side) == int(p.side):
				rate *= float(hq.dig_bonus(front.area_of(front.sectors[s].centre, int(p.side))))

		if drawn_om and int(p.stage) >= 1:
			rate *= CampaignEconomy.pace()
		p.work = float(p.work) + rate * dt
		var next: = int(p.stage) + 1

		var need: = float(STAGE_WORK[next]) + (DITCH_WORK if next == LAST and int(p.rank) != Rank.FORWARD
			and not bool(p.get("player", false)) else 0.0)
		if float(p.work) < need or (p.layout as Dictionary).is_empty():
			continue
		var stores: = float(STAGE_STORES[next])
		if stores > 0.0:
			var f: = war.logistics.open_near(int(p.side), mid, CampaignLogistics.REACH)
			if f.is_empty() or (int(f.kind) != CampaignLogistics.Kind.MAIN and float(f.stock) < stores):
				if String(p.said) != "stores%d" % next:
					p.said = "stores%d" % next
					war.say(int(p.side), "The %s line at %s is waiting on stores for its %s." % [
						RANK_NAME[int(p.rank)], front.sectors[s].name, STAGE_NAME[next]], mid)
				continue
			if int(f.kind) != CampaignLogistics.Kind.MAIN:
				f.stock = float(f.stock) - stores
		p.stage = next
		p.work = 0.0
		_write(p, next)
		_skip_empty(p)
		if next == 1 or next == LAST:
			war.say(int(p.side), "The %s line at %s: %s %s." % [RANK_NAME[int(p.rank)], 
				front.sectors[s].name, STAGE_NAME[next], "dug" if next == 1 else "laid"], mid)





func fortify() -> void :
	_index()

	if war.trench != null:
		war.trench.fortify()
		return
	for u in war.units:
		u.fort = 0

		if u.empty() or u.goal != Vector2.INF:
			continue
		var own: = int(works_at(u.side, u.pos, HOLD_R).stage)
		var taken: = _taken_at(u.side, u.pos)
		u.fort = maxi(maxi(own, taken), _record_fort_at(u))







func _record_fort_at(u: CampaignUnit) -> int:
	var s: = front.sector_at(u.pos)
	if s < 0:
		return 0
	var rec: Dictionary = front.sectors[s].works
	if rec.is_empty():
		return 0
	var rf: Dictionary = _record_fort(s, rec)
	var r2: = TRENCH_NEAR * TRENCH_NEAR
	var best: = 0
	for team in [u.side, 1 - u.side]:
		for q in (rf.pts[team] as PackedVector2Array):
			if q.distance_squared_to(u.pos) < r2:
				if team != u.side:
					best = maxi(best, 1)
				else:
					var g: Dictionary = rf.gear[team]
					best = maxi(best, 4 if bool(g.mines) else (3 if bool(g.nests) else (2 if bool(g.wire) else 1)))
				break
	return best


func _record_fort(s: int, rec: Dictionary) -> Dictionary:
	var key: = "%d/%d/%d/%d" % [(rec.get("strokes", []) as Array).size(), 
		(rec.get("lines", []) as Array).size(), (rec.get("mines", []) as Array).size(), 
		(rec.get("nests", []) as Array).size()]
	var had: Dictionary = _rec_fort.get(s, {})
	if String(had.get("key", "")) == key:
		return had
	var c: Vector2 = front.sectors[s].centre
	var pts: = [PackedVector2Array(), PackedVector2Array()]
	var gear: = [{"wire": false, "nests": false, "mines": false}, 
		{"wire": false, "nests": false, "mines": false}]
	for e in rec.get("strokes", []):
		var team: = int(e[1])
		if team < 0 or team > 1:
			continue
		var line: PackedVector2Array = e[3]
		var dug: PackedByteArray = e[4]
		var any: = false
		for d in dug:
			if d == 1:
				any = true
				break
		if not any:
			continue
		for i in range(0, line.size(), 3):
			pts[team].append(line[i] + c)
	for e in rec.get("lines", []):
		if String(e[0]) == TrenchNet.JOB_WIRE and int(e[1]) >= 0 and int(e[1]) <= 1:
			gear[int(e[1])].wire = true
	for e in rec.get("nests", []):
		if int(e[1]) >= 0 and int(e[1]) <= 1:
			gear[int(e[1])].nests = true
	for e in rec.get("mines", []):
		if int(e[1]) >= 0 and int(e[1]) <= 1:
			gear[int(e[1])].mines = true
	var got: = {"key": key, "pts": pts, "gear": gear}
	_rec_fort[s] = got
	return got


func _taken_at(side: int, at: Vector2) -> int:
	var best: = 0
	var r2: = HOLD_R * HOLD_R
	for p in _near_positions(at):
		if int(p.side) == side or not bool(p.lost) or int(p.stage) / 2 <= best:
			continue
		if not (p.get("box", Rect2()) as Rect2).grow(HOLD_R).has_point(at):
			continue
		for line: PackedVector2Array in p.trace:
			for k in range(1, line.size()):
				if Geometry2D.get_closest_point_to_segment(at, line[k - 1], line[k]).distance_squared_to(at) < r2:
					best = maxi(best, int(p.stage) / 2)
					break
	return best





func belt_at(side: int, at: Vector2) -> int:


	if war.trench != null and war.trench.in_belt(side, at):
		return LAST
	var best: = 0
	var r2: = BELT * BELT
	for p in _near_positions(at):
		if int(p.side) != side or bool(p.lost) or int(p.stage) < 2 or int(p.stage) <= best:
			continue
		if not (p.get("box", Rect2()) as Rect2).grow(BELT).has_point(at):
			continue
		for line: PackedVector2Array in p.trace:
			for k in range(1, line.size()):
				if Geometry2D.get_closest_point_to_segment(at, line[k - 1], line[k]).distance_squared_to(at) < r2:
					best = int(p.stage)
					break
	return best





func _engineers() -> Dictionary:
	var best: = {}
	for p in positions:
		if bool(p.lost) or (int(p.rank) == Rank.FORWARD and not bool(p.get("drawn", false)))\
		or int(p.stage) >= _last(p):
			continue
		if int(p.sector) == war.live_sector and not OneMapFront.on:
			continue
		var key: = Vector2i(int(p.side), front.area_of(front.sectors[int(p.sector)].centre, int(p.side)))
		var score: = int(p.stage) * 4 + int(p.rank)
		if not best.has(key) or score < int(best[key][0]):
			best[key] = [score, int(p.id)]
	var out: = {}
	for key in best:
		out[int(best[key][1])] = true
	return out








func _write(p: Dictionary, n: int, unstaked: = false) -> void :
	var st: Dictionary = (p.layout as Dictionary).get("stages", {}).get(n, {})
	var rec: Dictionary = front.sectors[int(p.sector)].works


	var keys: = ["nests"] if unstaked else ["strokes", "lines", "mines", "nests"]

	if int(p.rank) != Rank.FORWARD:
		keys.append_array(["pits", "bunker_sites"])
	var lanes: = _lanes_through(p)
	for key in keys:
		var add: Array = st.get(key, [])

		if key == "lines" and int(p.rank) != Rank.FORWARD and not (st.get("ditches", []) as Array).is_empty():
			add = add + (st.ditches as Array)
		if not lanes.is_empty() and (key == "lines" or key == "mines"):



			if key == "lines":
				var whole: Array = rec.get("lines", [])
				for e in add:
					for i in range(whole.size() - 1, -1, -1):
						if (whole[i][2] as PackedVector2Array) == (e[2] as PackedVector2Array):
							whole.remove_at(i)
				rec["lines"] = whole
			add = _out_of_lanes(add, key == "mines", lanes)
		if add.is_empty():
			continue
		var have: Array = rec.get(key, [])
		for e in add:
			var at: = -1
			if key == "strokes" or key == "lines":
				var pi: = 3 if key == "strokes" else 2
				for i in have.size():
					if (have[i][pi] as PackedVector2Array) == (e[pi] as PackedVector2Array):
						at = i
						break
			if at >= 0:
				have[at] = (e as Array).duplicate(true)
			else:
				have.append((e as Array).duplicate(true))
		rec[key] = have
	front.sectors[int(p.sector)].works = rec




func _lanes_through(p: Dictionary) -> PackedVector2Array:
	var out: = PackedVector2Array()
	var br: = war.system("breach") as CampaignBreach
	if br == null:
		return out
	var s: = int(p.sector)
	for l in br.lanes:
		if int(l.sector) != s or int(l.side) == int(p.side) or float(l.done) < 1.0\
		or String(l.get("kind", "")) != "":
			continue
		var at: Vector3 = front.local_of(s, l.pos)
		out.append(Vector2(at.x, at.z))
	return out





static func _out_of_lanes(add: Array, mines: bool, lanes: PackedVector2Array) -> Array:
	var r2: = (CampaignBreach.LANE_R + 4.0) * (CampaignBreach.LANE_R + 4.0)
	var out: Array = []
	for e in add:
		if mines:
			var clear: = true
			if e[0] is Vector2:
				for c: Vector2 in lanes:
					if (e[0] as Vector2).distance_squared_to(c) < r2:
						clear = false
						break
			if clear:
				out.append(e)
			continue
		var parts: Array = [e]
		for c: Vector2 in lanes:
			var cut: Array = []
			for L in parts:
				var line: PackedVector2Array = L[2]
				if line.size() < 2 or not CampaignBreach._crosses(line, c, r2):
					cut.append(L)
					continue
				var arc: = TrenchBrush.arc_of(line)
				for run: Vector2 in CampaignBreach._outside(line, arc, c, r2):
					var part: Array = (L as Array).duplicate(true)
					part[2] = TrenchBrush.piece(line, arc, run.x, run.y)
					cut.append(part)
			parts = cut
		out.append_array(parts)
	return out







func stake_live(g: Node, s: int, belts: Array = []) -> int:
	var tr: TrenchNet = g.trench
	_live_queue = [[], []]
	if tr == null:
		return 0
	var have: = _on_map(tr, belts)


	var mids: = [Vector3.ZERO, Vector3.ZERO]
	var counts: = [0, 0]
	for sd in g.soldiers:
		if is_instance_valid(sd) and not sd.dead and sd.team >= 0 and sd.team < 2:
			mids[sd.team] += sd.global_position
			counts[sd.team] += 1
	var mine: Array = []
	for p in positions:

		if (int(p.sector) != s and not OneMapFront.on) or bool(p.lost) or int(p.stage) >= _last(p):
			continue
		var team: = int(p.side)
		var men_at: = front.front_of(s, mids[team] / float(counts[team])) if counts[team] > 0\
		else front.sectors[s].centre
		mine.append([int(p.rank), _mid(p).distance_to(men_at), p])
	mine.sort_custom( func(a, b): return a[0] < b[0] or (a[0] == b[0] and a[1] < b[1]))
	for m in mine:
		_queue_stage(m[2], have)
	var n: = 0
	for team in 2:
		n += _stake_from_queue(tr, team)
	return n




static func _on_map(tr: TrenchNet, belts: Array) -> Dictionary:
	var have: = {}
	for id in tr.strokes:
		var sl: PackedVector2Array = (tr.strokes[id] as TrenchNet.Stroke).line
		if sl.size() >= 2:
			have[[sl[0], sl[sl.size() - 1]]] = int(id)
	for id in tr.lines:
		var ll: PackedVector2Array = (tr.lines[id] as TrenchNet.Line).line
		if ll.size() >= 2:
			have[[ll[0], ll[ll.size() - 1]]] = int(id)
	for e in belts:
		var bl: PackedVector2Array = e[3]
		if bl.size() >= 2:
			have[[bl[0], bl[bl.size() - 1]]] = -1
	return have



func _queue_stage(p: Dictionary, have: Dictionary) -> void :
	var next: = int(p.stage) + 1
	var st: Dictionary = _in_map(p, (p.layout as Dictionary).get("stages", {}).get(next, {}))
	if st.is_empty():
		return
	var team: = int(p.side)
	var ids: Array = []
	var queued: = 0
	for e in st.get("strokes", []):
		var line: PackedVector2Array = e[3]
		var key: = [line[0], line[line.size() - 1]]
		if have.has(key):
			if int(have[key]) > 0:
				ids.append(int(have[key]))
			continue
		_live_queue[team].append({"pid": int(p.id), "what": "stroke", "e": e})
		queued += TrenchBrush.sections(line).size() if TrenchBrush.is_line(int(e[0])) else 1
	var lines_st: Array = st.get("lines", [])

	if int(p.rank) != Rank.FORWARD:
		lines_st = lines_st + (st.get("ditches", []) as Array)
	for e in lines_st:
		var line: PackedVector2Array = e[2]
		if have.has([line[0], line[line.size() - 1]]):
			continue
		_live_queue[team].append({"pid": int(p.id), "what": "line", "e": e})
	for e in st.get("mines", []):
		_live_queue[team].append({"pid": int(p.id), "what": "mine", "e": e})
	p.staked_live = {"stage": next, "ids": ids, "queued": queued}





func stake_one_live(g: Node, p: Dictionary, belts: Array = []) -> int:
	var tr: TrenchNet = g.trench
	if tr == null or (int(p.sector) != war.live_sector and not OneMapFront.on) or bool(p.lost)\
	or int(p.stage) >= _last(p):
		return 0
	_queue_stage(p, _on_map(tr, belts))
	return _stake_from_queue(tr, int(p.side))






func _in_map(p: Dictionary, st: Dictionary) -> Dictionary:
	if st.is_empty() or not OneMapFront.on or war.live_sector < 0 or int(p.sector) == war.live_sector:
		return st
	var d: Vector2 = front.centre_of(int(p.sector)) - front.centre_of(war.live_sector)
	var off: = Vector3(d.x, 0.0, d.y)
	var out: = CampaignBorder._moved(st, off, CampaignFront.SECTOR * 0.5, CampaignBorder.map_half(), 
		func(_q) -> bool: return true)
	var ditches: Array = []
	for e in st.get("ditches", []):
		var l: Array = (e as Array).duplicate(true)
		l[2] = CampaignBorder._shift2(e[2], off)
		ditches.append(l)
	out["ditches"] = ditches
	for k in st:
		if not out.has(k):
			out[k] = st[k]
	return out




static func _last(p: Dictionary) -> int:
	return int((p.layout as Dictionary).get("last", LAST))




func _skip_empty(p: Dictionary) -> void :
	if not DefenceLine.presets_on or (p.get("layout", {}) as Dictionary).is_empty():
		return
	var stages: Dictionary = p.layout.get("stages", {})
	while int(p.stage) < _last(p):
		var st: Dictionary = stages.get(int(p.stage) + 1, {})
		for key in st:
			if not (st[key] as Array).is_empty():
				return
		p.stage = int(p.stage) + 1
		p.work = 0.0
		if p.has("map_stage") and int(p.map_stage) == int(p.stage) - 1:
			p.map_stage = int(p.stage)
		_write(p, int(p.stage))







func catch_up_map(g: Node, s: int) -> int:
	var tr: TrenchNet = g.trench
	if tr == null:
		return 0

	if onemap_work_on and OneMapFront.on and OneMap.lod_off:
		var cg = g.get("campaign")
		_read_live(g, cg._belts if cg != null and cg.get("_belts") != null else [])
	var n: = 0
	for p in positions:
		if (int(p.sector) != s and not OneMapFront.on) or bool(p.lost) or not p.has("map_stage"):
			continue
		for k in range(int(p.map_stage) + 1, int(p.stage) + 1):
			_lay_stage_on_map(g, tr, p, k)
			n += 1
		p.map_stage = int(p.stage)
	return n




func mark_map(s: int) -> void :
	for p in positions:
		if int(p.sector) == s or OneMapFront.on:
			p.map_stage = int(p.stage)


func _lay_stage_on_map(g: Node, tr: TrenchNet, p: Dictionary, n: int) -> void :
	var st: Dictionary = _in_map(p, (p.layout as Dictionary).get("stages", {}).get(n, {}))
	if st.is_empty() or tr == null:
		return
	put_stage(g, st.duplicate(), int(p.rank) == Rank.FORWARD)





static func put_stage(g: Node, st: Dictionary, forward: bool) -> void :
	if not CampaignWorks.old_paper_wire and NetWorks.outer(g):
		NetWorks.root(g, put_stage.bind(g, st, forward), [NetWorks.Ev.PAPER, st, 1 if forward else 0])
		return
	var tr: TrenchNet = g.trench
	if tr == null:
		return
	var have: = _on_map(tr, [])
	var fresh: = {"strokes": [], "lines": [], "mines": st.get("mines", [])}
	var keys: Array = []
	var undug: = Rect2()
	var any: = false
	for e in st.get("strokes", []):
		var line: PackedVector2Array = e[3]
		var id: = int(have.get([line[0], line[line.size() - 1]], 0))
		var sk: TrenchNet.Stroke = tr.strokes.get(id) if id > 0 else null
		if sk == null:
			(fresh.strokes as Array).append(e)
			continue
		for k in sk.spans.size():
			var key: = TrenchNet.section_key(sk.id, k)
			if tr.works.has(key):
				keys.append(key)
			elif sk.dug[k] == 0:
				var r: = tr._dig_section(sk, k)
				undug = r if not any else undug.merge(r)
				any = true
	var lines_st: Array = st.get("lines", [])
	if not forward:
		lines_st = lines_st + (st.get("ditches", []) as Array)
	for e in lines_st:
		var line: PackedVector2Array = e[2]
		var id: = int(have.get([line[0], line[line.size() - 1]], 0))
		var L: TrenchNet.Line = tr.lines.get(id) if id > 0 else null
		if L == null:
			(fresh.lines as Array).append(e)
			continue
		for k in L.spans.size():
			if tr.works.has(TrenchNet.line_key(L.id, k)):
				keys.append(TrenchNet.line_key(L.id, k))
	if not keys.is_empty():
		tr.finish_works(keys)
	if any:
		tr._cut_stroke_ground(undug, true)
	CampaignWorks.lay(g, fresh)
	var raising: = {"nests": st.get("nests", []), 
		"pits": st.get("pits", []) if not forward else [], 
		"bunker_sites": st.get("bunker_sites", []) if not forward else [], 
		"bunkers": st.get("bunkers", []) if not forward else []}
	CampaignWorks.raise(g, raising)
	st["bunkers"] = raising.get("bunkers", [])
	st.erase("bunker_sites")

	var box: = Rect2()
	var first: = true
	for e in (fresh.strokes as Array):
		for q in (e[3] as PackedVector2Array):
			box = Rect2(q, Vector2.ZERO) if first else box.expand(q)
			first = false
	for e in (fresh.lines as Array):
		for q in (e[2] as PackedVector2Array):
			box = Rect2(q, Vector2.ZERO) if first else box.expand(q)
			first = false
	if not first and g.has_method("rebuild_terrain_near"):
		g.rebuild_terrain_near(box.grow(TrenchNet.CELL * 2.0), true)




func top_up_live(g: Node) -> int:
	var tr: TrenchNet = g.trench
	if tr == null:
		return 0
	var n: = 0
	for team in 2:
		if not (_live_queue[team] as Array).is_empty():
			n += _stake_from_queue(tr, team)
	return n



func _stake_from_queue(tr: TrenchNet, team: int) -> int:
	var q: Array = _live_queue[team]
	if q.is_empty():
		return 0
	var open: = 0
	for key in tr.works:
		if int(tr.works[key].get("team", -1)) == team:
			open += 1
	var by_id: = {}
	for p in positions:
		by_id[int(p.id)] = p
	var n: = 0
	while open < LIVE_OPEN and not q.is_empty():
		var it: Dictionary = q.pop_front()
		var p: Dictionary = by_id.get(int(it.pid), {})
		var sl: Dictionary = p.get("staked_live", {}) if not p.is_empty() else {}
		var e: Array = it.e
		match String(it.what):
			"stroke":
				var line: PackedVector2Array = e[3]
				var sections: int = TrenchBrush.sections(line).size() if TrenchBrush.is_line(int(e[0])) else 1
				var id: int = tr.plan_stroke(line, int(e[0]), e[2], team)
				if not sl.is_empty():
					sl.queued = maxi(0, int(sl.queued) - sections)
				if id != 0:
					if not sl.is_empty():
						(sl.ids as Array).append(id)
					open += sections
					n += 1
			"line":
				var line: PackedVector2Array = e[2]
				if tr.plan_line(line, String(e[0]), team) != 0:
					open += 1
					n += 1
			"mine":
				var mq: Vector2 = e[0] if e[0] is Vector2 else Vector2.ZERO
				if tr.plan_job(tr.cell_of(Vector3(mq.x, 0.0, mq.y)), TrenchNet.JOB_MINE, team):
					open += 1
					n += 1
	return n





func fold_live(g: Node) -> void :
	var tr: TrenchNet = g.trench
	_folded.clear()
	if tr == null:
		return
	_live_queue = [[], []]
	for p in positions:
		var sl: Dictionary = p.get("staked_live", {})
		if sl.is_empty():
			continue
		p.staked_live = {}
		var dug: = 0


		var total: = int(sl.get("queued", 0))
		for id in sl.ids:
			var st: TrenchNet.Stroke = tr.strokes.get(int(id))
			if st == null:
				continue
			dug += st.dug_count()
			total += st.spans.size()
		var next: = int(sl.stage)
		if next != int(p.stage) + 1 or total == 0:
			continue
		var frac: = float(dug) / float(total)
		if frac >= 0.8:
			p.stage = next
			p.work = 0.0
			_folded.append([p, next])
			war.say(int(p.side), "The %s line at %s: %s, dug in the battle." % [RANK_NAME[int(p.rank)], 
				front.sectors[int(p.sector)].name, STAGE_NAME[next]], _mid(p))
		else:
			p.work = maxf(float(p.work), frac * float(STAGE_WORK[next]))



var _folded: Array = []











static var onemap_work_on: bool = not UserArgs.args.has("--oldonemapwork")

const READ_DONE: = 0.8

var read_n: = 0



static func onemap_drawn(p: Dictionary) -> bool:
	return onemap_work_on and OneMapFront.on and OneMap.lod_off and bool(p.get("drawn", false))






func _read_live(g: Node, belts: Array) -> void :
	var tr: TrenchNet = g.trench
	if tr == null:
		return
	for p in positions:
		if bool(p.lost) or not onemap_drawn(p) or (p.layout as Dictionary).is_empty():
			continue


		if not p.has("map_stage"):
			p.map_stage = 0
		if int(p.stage) >= _last(p):
			continue
		var sl: Dictionary = p.get("staked_live", {})
		if not sl.is_empty():
			var next: = int(sl.get("stage", 0))
			if next <= int(p.stage):

				p.staked_live = {}
			elif next == int(p.stage) + 1:
				var dug: = 0
				var total: = int(sl.get("queued", 0))
				for id in sl.get("ids", []):
					var st: TrenchNet.Stroke = tr.strokes.get(int(id))
					if st == null:
						continue
					dug += st.dug_count()
					total += st.spans.size()
				if total == 0 or float(dug) / float(total) < READ_DONE:
					continue
				p.stage = next
				p.work = 0.0
				p.staked_live = {}



				p.map_stage = maxi(int(p.get("map_stage", 0)), next)
				_write(p, next)
				_skip_empty(p)
				read_n += 1
				war.say(int(p.side), "The %s line at %s: %s, dug in the battle." % [RANK_NAME[int(p.rank)], 
					front.sectors[int(p.sector)].name, STAGE_NAME[next]], _mid(p))
			else:
				continue
		if int(p.stage) < _last(p):
			stake_one_live(g, p, belts)









func save_view(g: Node, s: int, rec: Dictionary) -> Dictionary:
	var tr: TrenchNet = g.trench if g != null else null
	var out: Array = []
	var done: Array = []
	for p in positions:
		var sl: Dictionary = p.get("staked_live", {})
		if sl.is_empty() or tr == null or int(p.sector) != s:
			out.append(p)
			continue
		var q: Dictionary = p.duplicate()
		q.staked_live = {}
		var dug: = 0
		var total: = int(sl.get("queued", 0))
		for id in sl.ids:
			var st: TrenchNet.Stroke = tr.strokes.get(int(id))
			if st == null:
				continue
			dug += st.dug_count()
			total += st.spans.size()
		var next: = int(sl.stage)
		if next == int(p.stage) + 1 and total > 0:
			var frac: = float(dug) / float(total)
			if frac >= 0.8:
				q.stage = next
				q.work = 0.0
				done.append([q, next])
			else:
				q.work = maxf(float(q.work), frac * float(STAGE_WORK[next]))
		out.append(q)
	var works: = rec
	if not done.is_empty():

		var keep: Dictionary = front.sectors[s].works
		front.sectors[s].works = rec.duplicate(true)
		for e in done:
			_write(e[0], int(e[1]), true)
		works = front.sectors[s].works
		front.sectors[s].works = keep
	return {"positions": out, "works": works, "done": done.size()}







func write_folded() -> void :
	for f in _folded:
		_write(f[0], int(f[1]), true)
	_folded.clear()



func _mid(p: Dictionary) -> Vector2:
	var tr: Array = p.trace
	if tr.is_empty():
		return Vector2(front.sectors[int(p.sector)].centre.x, float(p.y))
	var sum: = Vector2.ZERO
	var n: = 0
	for line: PackedVector2Array in tr:
		for q in line:
			sum += q
			n += 1
	return sum / float(maxi(n, 1))



func wanting_layout() -> Array:
	var out: Array = []
	for p in positions:
		if (p.layout as Dictionary).is_empty() and not bool(p.asked) and not bool(p.lost):
			out.append(p)
	return out



func take_layout(id: int, got: Dictionary) -> void :
	for p in positions:
		if int(p.id) != id:
			continue
		p.layout = got
		laid_n += 1
		p.trace = got.get("trace", [])
		var box: = Rect2()
		var first: = true
		for line: PackedVector2Array in p.trace:
			for q in line:
				box = Rect2(q, Vector2.ZERO) if first else box.expand(q)
				first = false
		p.box = box
		_index()
		p.wire = got.get("wire", [])
		p.mines = got.get("mines", PackedVector2Array())
		p.traps = got.get("traps", [])
		p.ditch = got.get("ditch", []) if int(p.rank) != Rank.FORWARD else []

		_skip_empty(p)

		var to: = int(p.get("open_to", 0))
		if to > int(p.stage):
			while int(p.stage) < to:
				p.stage = int(p.stage) + 1
				_write(p, int(p.stage))
			p.work = 0.0
			if war.trench != null:
				war.trench.laid(p)
		return




func lay_out_now() -> void :
	for p in wanting_layout():
		var sc: CampaignFront.Sector = front.sectors[int(p.sector)]
		take_layout(int(p.id), layout_on(front, sc.i, int(p.k), int(p.side)))





func works_at(side: int, at: Vector2, r: = 140.0) -> Dictionary:
	var best: = {"stage": 0, "rank": -1}
	var r2: = r * r
	for p in _near_positions(at):
		if int(p.side) != side or bool(p.lost) or int(p.stage) <= int(best.stage):
			continue
		if not (p.get("box", Rect2()) as Rect2).grow(r).has_point(at):
			continue
		for line: PackedVector2Array in p.trace:
			for k in range(1, line.size()):
				var q: = Geometry2D.get_closest_point_to_segment(at, line[k - 1], line[k])
				if q.distance_squared_to(at) < r2:
					best = {"stage": int(p.stage), "rank": int(p.rank)}
					break
			if int(best.rank) == int(p.rank) and int(best.stage) == int(p.stage):
				break
	return best



func for_map() -> Array:
	var out: Array = []
	for p in positions:
		if (p.trace as Array).is_empty():
			continue
		out.append({"id": p.id, "side": p.side, "rank": p.rank, "stage": p.stage, "lost": p.lost, 
			"player": bool(p.get("player", false)), 
			"trace": p.trace, "wire": p.wire, "mines": p.mines, "traps": p.traps, 
			"ditch": p.get("ditch", []), "box": p.get("box", Rect2())})
	return out











static func layout_for(sector_seed: int, centre: Vector2, k: int, side: int) -> Dictionary:
	if _old_layouts:
		return _layout(sector_seed, centre, k, side)
	return ColdCode.alone(ColdCode.FARM_PLAN, _layout.bind(sector_seed, centre, k, side))


static var _old_layouts: = UserArgs.args.has("--oldlayouts")




static var strongpoints: = false


static func _layout(sector_seed: int, centre: Vector2, k: int, side: int) -> Dictionary:
	var plan: = FarmPlan.new()
	plan.no_textures = true
	plan.layout_only = true
	plan.origin = centre


	plan.belts_wanted = {k: 1 - side}
	plan.generate(sector_seed, CampaignFront.SECTOR * 0.5, Autumn.campaign_style())
	return _layout_of(plan, centre, sector_seed, k, side)





static func layout_on(front: CampaignFront, s: int, k: int, side: int) -> Dictionary:

	if _old_layouts:
		return _layout_on(front, s, k, side)
	return ColdCode.alone(ColdCode.FARM_PLAN, _layout_on.bind(front, s, k, side))


static func _layout_on(front: CampaignFront, s: int, k: int, side: int) -> Dictionary:
	var plan: = front.plan_for(s, CampaignFront.Purpose.LAYOUT, {k: 1 - side})
	return _layout_of(plan, front.centre_of(s), front.sectors[s].seed, k, side)


static func _layout_of(plan: FarmPlan, centre: Vector2, sector_seed: int, k: int, side: int) -> Dictionary:
	var ft: = 1 - side
	var w: FrontWorks = plan.works
	var runs: Array = w.runs
	if strongpoints:
		runs = _strongpoints(w.runs, ft, sector_seed ^ (k * 7907) ^ (side * 131))
	var stages: = {}
	for n in range(1, LAST + 1):
		stages[n] = {"strokes": [], "lines": [], "mines": [], "nests": [], "pits": [], "bunker_sites": [], 
			"ditches": []}
	var trace: Array = []
	var fires: Array = []
	var fire_fronts: Array = []
	for r in runs:
		if int(r.team) != ft or r.pts.size() < 2:
			continue
		var n: = 1
		match int(r.kind):
			FrontWorks.Kind.SAP, FrontWorks.Kind.PIT:
				n = 2
			FrontWorks.Kind.COMMS, FrontWorks.Kind.DUGOUT:
				n = 3
		var spans: = TrenchBrush.sections(r.pts).size() if TrenchBrush.is_line(int(r.kind)) else 1
		var dug: = PackedByteArray()
		dug.resize(spans)
		dug.fill(1)
		var done: = PackedFloat32Array()
		done.resize(spans)
		done.fill(-1.0)
		stages[n].strokes.append([int(r.kind), side, r.front, r.pts, dug, done, -1, -1])
		if int(r.kind) == FrontWorks.Kind.FIRE:
			fires.append(r.pts)
			fire_fronts.append(r.front)
			trace.append(_decimate(r.pts, centre, 4))
	var wires: Array = []
	for pts: PackedVector2Array in w.wire_lines:
		stages[2].lines.append([TrenchNet.JOB_WIRE, side, pts, PackedByteArray(), {"gen": true}, 
			PackedFloat32Array()])
		wires.append(_decimate(pts, centre, 3))
	for s in w.nest_sites:
		var at: Vector2 = s[0]
		var fwd: Vector2 = s[1]
		stages[3].nests.append([Vector3(at.x, 0.0, at.y), side, Vector3(fwd.x, 0.0, fwd.y), 
			Vector3.ZERO])
	var mines: = PackedVector2Array()
	for q in w.mine_pts:
		stages[4].mines.append([q, side, false])
		if mines.size() < 24 and (mines.is_empty() or (q + centre).distance_to(mines[mines.size() - 1]) > 22.0):
			mines.append(q + centre)
	var traps: Array = []
	for pts: PackedVector2Array in w.trap_lines:
		stages[4].lines.append([TrenchNet.JOB_TRAPS, side, pts, PackedByteArray(), {"gen": true}, 
			PackedFloat32Array()])
		traps.append(_decimate(pts, centre, 3))
	for pts: PackedVector2Array in w.net_lines:
		stages[4].lines.append([TrenchNet.JOB_NET, side, pts, PackedByteArray(), {"gen": true}, 
			PackedFloat32Array()])


	var rng: = RandomNumberGenerator.new()
	rng.seed = sector_seed ^ (k * 7919) ^ side




	for r in runs:
		if int(r.team) != ft or int(r.kind) != FrontWorks.Kind.FIRE or r.pts.size() < 2:
			continue
		var arc: = TrenchBrush.arc_of(r.pts)
		var total: float = arc[arc.size() - 1] if not arc.is_empty() else 0.0
		var fwd: Vector2 = r.front
		var d: = rng.randf_range(30.0, 60.0)
		while d < total - 25.0:
			var q: = _point_on(r.pts, arc, d)
			stages[3].bunker_sites.append([Vector3(q.x, 0.0, q.y), side])
			d += rng.randf_range(BUNKER_GAP * 0.8, BUNKER_GAP * 1.2)
		d = rng.randf_range(40.0, 80.0)
		while d < total - 30.0:
			var q: = _point_on(r.pts, arc, d) - fwd * PIT_BACK
			stages[3].pits.append([Vector3(q.x, 0.0, q.y), side, atan2(fwd.x, fwd.y), -1, true])
			d += rng.randf_range(PIT_GAP * 0.8, PIT_GAP * 1.2)
	for pts: PackedVector2Array in fires:
		var arc: = TrenchBrush.arc_of(pts)
		var total: float = arc[arc.size() - 1] if not arc.is_empty() else 0.0
		var d: = rng.randf_range(10.0, 30.0)
		while d < total - 30.0:
			var len_net: = rng.randf_range(16.0, 28.0)
			var piece: = TrenchBrush.piece(pts, arc, d, d + len_net)
			if piece.size() >= 2:
				stages[4].lines.append([TrenchNet.JOB_NET, side, piece, PackedByteArray(), 
					{"gen": true}, PackedFloat32Array()])
			d += len_net + rng.randf_range(45.0, 90.0)


	var ditch: Array = []
	for i in fires.size():
		var dpts: = ditch_of(fires[i], fire_fronts[i])
		if dpts.size() >= 2:
			stages[4].ditches.append([DitchLine.JOB, side, dpts, PackedByteArray(), {"gen": true}, 
				PackedFloat32Array()])
			ditch.append(_decimate(dpts, centre, 2))
	plan.release()
	return {"stages": stages, "trace": trace, "wire": wires, "mines": mines, "traps": traps, 
		"ditch": ditch}






static func _strongpoints(runs: Array, team: int, seed: int) -> Array:
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed
	var bk: = CampaignBook.i()
	var sp: Array = bk.rule("trench.strongpoint", [110, 160])
	var gp: Array = bk.rule("trench.gap", [26, 38])
	var lo: = float(sp[0])
	var hi: = float(sp[1])
	var out: Array = []
	var gaps: Array = []
	for r in runs:
		if int(r.team) != team or int(r.kind) != FrontWorks.Kind.FIRE or r.pts.size() < 2:
			out.append(r)
			continue
		var arc: = TrenchBrush.arc_of(r.pts)
		var total: float = arc[arc.size() - 1] if not arc.is_empty() else 0.0
		if total <= hi + float(gp[0]):
			out.append(r)
			continue
		var d: = 0.0
		while d < total:
			var e: = minf(total, d + rng.randf_range(lo, hi))

			if total - e < lo * 0.5:
				e = total
			var piece: = TrenchBrush.piece(r.pts, arc, d, e)
			if piece.size() >= 2:
				var nr: = FrontWorks.Run.new()
				nr.pts = piece
				nr.width = r.width
				nr.kind = r.kind
				nr.team = r.team
				nr.front = r.front
				nr.closed = r.closed
				out.append(nr)
			if e >= total:
				break
			var g: = rng.randf_range(float(gp[0]), float(gp[1]))
			var gap: = TrenchBrush.piece(r.pts, arc, e, minf(total, e + g))
			if gap.size() >= 2:
				gaps.append(gap)
			d = e + g
	if gaps.is_empty():
		return out
	var kept: Array = []
	for r in out:
		var kd: = int(r.kind)
		if int(r.team) == team and (kd == FrontWorks.Kind.COMMS or kd == FrontWorks.Kind.SAP) and r.pts.size() >= 2:
			if _near_gap(r.pts[0], gaps) or _near_gap(r.pts[r.pts.size() - 1], gaps):
				continue
		kept.append(r)
	return kept


static func _near_gap(p: Vector2, gaps: Array) -> bool:
	for g: PackedVector2Array in gaps:
		for k in range(1, g.size()):
			if Geometry2D.get_closest_point_to_segment(p, g[k - 1], g[k]).distance_squared_to(p) < 9.0:
				return true
	return false





static func ditch_of(pts: PackedVector2Array, fwd: Vector2, lim: = CampaignFront.SECTOR * 0.5 - 14.0, 
		out_m: = DITCH_OUT) -> PackedVector2Array:
	if pts.size() < 2 or fwd.length_squared() < 1e-06:
		return PackedVector2Array()
	var f: = fwd.normalized()
	var coarse: = TrenchBrush.resample(pts, 12.0)
	var out: = PackedVector2Array()
	for q in coarse:
		out.append(q + f * out_m)

	for _r in 2:
		if out.size() < 3:
			break
		var sm: = PackedVector2Array([out[0]])
		for i in range(out.size() - 1):
			sm.append(out[i].lerp(out[i + 1], 0.25))
			sm.append(out[i].lerp(out[i + 1], 0.75))
		sm.append(out[out.size() - 1])
		out = sm
	out = TrenchBrush.resample(out, 1.0)

	var best: = PackedVector2Array()
	var run: = PackedVector2Array()
	for q in out:
		if absf(q.x) <= lim and absf(q.y) <= lim:
			run.append(q)
		else:
			if run.size() > best.size():
				best = run
			run = PackedVector2Array()
	if run.size() > best.size():
		best = run
	return best if TrenchBrush.length_of(best) >= DitchLine.SECTION * 2.0 else PackedVector2Array()





func ditch_across(side: int, a: Vector2, b: Vector2) -> Vector2:
	var r2: = DITCH_NEAR * DITCH_NEAR
	for p in _near_positions(a):
		if int(p.side) != side or bool(p.lost) or int(p.stage) < LAST or int(p.rank) == Rank.FORWARD:
			continue
		for line: PackedVector2Array in p.get("ditch", []):
			for k in range(1, line.size()):
				var q: = Geometry2D.get_closest_point_to_segment(a, line[k - 1], line[k])
				if q.distance_squared_to(a) > r2:
					continue
				var x = Geometry2D.segment_intersects_segment(a, b, line[k - 1], line[k])
				if x != null:
					return x
	return Vector2.INF



static func _point_on(pts: PackedVector2Array, arc: PackedFloat32Array, d: float) -> Vector2:
	for i in range(1, pts.size()):
		if arc[i] >= d:
			var seg: float = arc[i] - arc[i - 1]
			return pts[i - 1].lerp(pts[i], (d - arc[i - 1]) / maxf(seg, 0.001))
	return pts[pts.size() - 1]


static func _decimate(pts: PackedVector2Array, centre: Vector2, every: int) -> PackedVector2Array:
	var out: = PackedVector2Array()
	for i in pts.size():
		if i % every == 0 or i == pts.size() - 1:
			out.append(pts[i] + centre)
	return out
