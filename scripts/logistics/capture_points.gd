class_name CapturePoints
extends Node
















































const FLANK: = 0.28

const THREE_PULL: = 0.3

const REACH: = 9.0



const PLACE_REACH: = {PointSites.Kind.TRENCH: 14.0, PointSites.Kind.ROCKS: 12.5}

const CLEAR: = 10.5


const SLIDE: = 170.0

const FAIR: = 0.06
const LETTERS: = ["A", "B", "C"]

const ABOARD_PAD: = 10.0


const VILLAGE_LETTERS: = ["A", "B", "C", "D", "E", "F", "G", "H", "J", "K", "L", 
	"M", "N", "P", "R", "S"]


class Point:
	var index: = 0
	var letter: = "B"
	var at: = Vector3.ZERO
	var holder: = -1
	var capture_team: = -1
	var capture_t: = 0.0

	var reach: = REACH



	var town: = -1

	var present: = {}

	var seen: = {}


	var aboard: = {}
	var post: CapturePost = null


	var bags_r: = 0.0

	var word: = ""

	func sees(team: int) -> bool:
		return bool(seen.get(team, false))

	func being_taken() -> bool:
		return capture_team >= 0 and capture_team != holder and capture_t > 0.0

	func contested() -> bool:
		return present.size() >= 2


var net: Node = null
var game: Node = null
var points: Array[Point] = []

signal point_taken(index: int, team: int, from_team: int)

static var _off: = -1



static var campaign_sites: Array = []



static var laying_own: = false











static func ground_error(g: Node, at: Vector3, half: float) -> String:
	if g == null or laying_own:
		return ""
	var net = g.get("supply")
	if net == null:
		return ""
	var cp = net.get("points")
	if cp == null:
		return ""
	for p: Point in cp.points:
		var dx: = maxf(absf(p.at.x - at.x) - half, 0.0)
		var dz: = maxf(absf(p.at.z - at.z) - half, 0.0)
		if dx * dx + dz * dz < CapturePost.FOOT_R * CapturePost.FOOT_R:
			return "ON A CAPTURE POINT"
	return ""




static func enabled() -> bool:
	if _off < 0:
		_off = 1 if UserArgs.args.has("--nopoints") else 0
	return _off == 0 and SupplyNet.manpower_enabled()




func setup(n: Node) -> bool:
	net = n
	game = n.game
	if game == null or game.get("arena") == null:
		return false
	var t_site: = Time.get_ticks_usec()
	var spots: = site(game)
	var site_ms: = (Time.get_ticks_usec() - t_site) / 1000.0
	if spots.is_empty():
		return false
	var post_ms: = PackedFloat32Array()
	var sp: Array = game.arena.spawns
	var toward: Vector3 = sp[0] if sp.size() > 0 else Vector3.FORWARD
	for i in spots.size():
		var p: = Point.new()
		p.index = i
		p.letter = String(spots[i][1])
		p.at = spots[i][0]
		var e: Array = spots[i]
		if e.size() > 2:
			p.town = int(e[2])
		var post: = CapturePost.new()
		post.name = "Point%s" % p.letter


		var parl_here: Node = preload("res://scripts/world/capital.gd").parl_flag_near(p.at)
		if parl_here != null:
			post.plain = true
		add_child(post)



		var kind: = int(e[3]) if e.size() > 3 else -1
		var keep: = float(e[4]) if e.size() > 4 else 0.0
		var t_post: = Time.get_ticks_usec()

		var face_to: Vector3 = toward if parl_here == null else (parl_here.get_meta("gate_at") as Vector3)
		await post.build(game, p.at, face_to - p.at, p.letter, 7919 * (i + 3)
			+ roundi(p.at.x * 13.0) + roundi(p.at.z * 7.0) + FlagWorks.salt, kind, keep)


		CityCars.clear_round(game, p.at, CapturePost.FOOT_R + 1.0)
		post_ms.append((Time.get_ticks_usec() - t_post) / 1000.0)

		if CampaignBuild.timing:
			await CampaignBuild.point(&"post")
		p.post = post
		p.bags_r = post._reach if not post.runs.is_empty() else 0.0
		if post.bare:
			p.reach = float(PLACE_REACH.get(kind, REACH))


		if e.size() > 5 and float(e[5]) >= 0.0:
			p.reach = float(e[5])

		if e.size() > 6:
			p.word = String(e[6])
		points.append(p)
	if UserArgs.args.has("--log"):
		var s: = ""
		for p in points:
			s += " %s@(%d,%d)" % [p.letter, roundi(p.at.x), roundi(p.at.z)]
		print("[points] sited%s; siting %.1f ms, posts %s ms" % [s, site_ms, post_ms])
	_stage()
	_sync_flags()
	return not points.is_empty()










var _shell_every: = 0.0
var _shell_t: = 2.0
var _shell_n: = 0
var _shell_max: = 0


func _stage() -> void :
	for a: String in UserArgs.args:
		if a.begins_with("--pointtest"):
			var which: = a.substr(12) if a.length() > 12 else "B"
			var me = game.get("player_team")
			var t: int = me if me is int else 0
			for p in points:
				if which.contains(p.letter):
					p.holder = t
		elif a.begins_with("--pointshell"):
			var v: = a.substr(13).split(",") if a.length() > 13 else PackedStringArray()
			_shell_every = float(v[0]) if v.size() > 0 else 3.0
			_shell_max = int(v[1]) if v.size() > 1 else 0
	set_process(_shell_every > 0.0)


func _process(delta: float) -> void :
	if _shell_every <= 0.0 or points.size() < 2 or game == null or Net.puppet():
		return
	_shell_t -= delta
	if _shell_t > 0.0 or (_shell_max > 0 and _shell_n >= _shell_max):
		return
	_shell_t = _shell_every
	var post: = points[1].post if points.size() > 1 else points[0].post
	if post == null:
		return

	var ang: = float(_shell_n) * 2.2 + 0.4
	_shell_n += 1
	var at: = post.position + Vector3(sin(ang), 0.0, cos(ang))\
	* (CapturePost.WALL_R + CapturePost.THICK * 0.5 + 0.4)
	if game.has_method(&"on_explosion"):
		game.on_explosion(at, 1, Vector3.UP, 1.0, ExplosionFX.Kind.SHELL)
		print("[points] shell %d at (%.1f,%.1f): post %s integrity %.2f breached %d" % [
			_shell_n, at.x, at.z, post.letter, post.integrity(), post.breached])






static func site(g: Node, plain: = false) -> Array:
	var out: = _site_map(g, plain)

	if home_points_on and three_sided(g) and not out.is_empty():
		_three_fair(g, out)
	return out



static func _site_map(g: Node, plain: = false) -> Array:

	if OneMapFlags.wanted(g):
		return OneMapFlags.sites(g)




	if not plain and RtsConquest.on(g.get("cfg")) and not three_sided(g):


		if RtsConquest.classic(g.get("cfg")):
			return ConquestSites.named(g, _site_map(g, true))
		var cs: = ConquestSites.plain_sites(g)
		if not cs.is_empty():
			return cs
	if not campaign_sites.is_empty() and g.get("cfg") != null and g.cfg.mode == MatchConfig.Mode.CAMPAIGN:
		return _site_campaign(g)
	if bool(g.arena.get("is_villages")) and g.arena.plan != null\
	and g.arena.plan.villages != null:
		return _site_villages(g)
	var out: Array = []
	var sp: Array = g.arena.spawns
	if sp.size() < 2:
		return out
	var a: Vector3 = sp[0]
	var b: Vector3 = sp[1]
	a.y = 0.0
	b.y = 0.0
	var mid: = (a + b) * 0.5
	var along: = b - a
	var dist: = along.length()
	if dist < 60.0:
		return out
	along /= dist
	var across: = Vector3( - along.z, 0.0, along.x)
	var flank: = dist * FLANK
	var ideal: = [mid - across * flank, mid, mid + across * flank]




	var slide: Array = [across, across, across]
	var pair: Array = [[a, b], [a, b], [a, b]]


	var count: = 3
	var letters: Array = LETTERS
	var order: Array = [1, 0, 2]
	if three_sided(g):


		var ring: Array = ring_order(g)
		count = ring.size()
		var centre: = Vector3.ZERO
		for t: int in ring:
			centre += flat(sp[t])
		centre /= float(count)
		var sides: = count
		if count > 3:



			count += 1
			letters = VILLAGE_LETTERS
			ideal.resize(count)
			slide.resize(count)
			pair.resize(count)
			order = range(count)
		for i in sides:
			var p0: Vector3 = flat(sp[ring[i]])
			var p1: Vector3 = flat(sp[ring[(i + 1) % sides]])
			var m: Vector3 = (p0 + p1) * 0.5
			ideal[i] = m.lerp(centre, THREE_PULL)
			var inward: = centre - m
			slide[i] = inward.normalized() if inward.length_squared() > 1.0 else across
			pair[i] = [p0, p1]
		if count > sides:


			var q0: Vector3 = flat(sp[ring[0]])
			var q1: Vector3 = flat(sp[ring[sides / 2]])
			var span: = q1 - q0
			ideal[sides] = centre
			slide[sides] = Vector3( - span.z, 0.0, span.x).normalized() if span.length_squared() > 1.0 else across
			pair[sides] = [q0, q1]
	var found: Array = []
	found.resize(count)
	found.fill(Vector3.INF)
	var taken: Array = []


	var extra: Array = []
	for _i in count:
		extra.append([])
	var ps: = plan_sites(g)
	if ps != null:
		var sup = g.get("supply")
		var n_towns: int = (sup.towns as Array).size() if sup != null else 0
		if count > 3:


			var mid_site: = ps.site(LETTERS[1])
			if mid_site != null:
				found[count - 1] = Vector3(mid_site.at.x, 0.0, mid_site.at.y)
				taken.append(found[count - 1])
				extra[count - 1] = [mid_site.town if mid_site.town >= 0 and mid_site.town < n_towns else -1, 
					mid_site.kind, mid_site.keep]
		for i in (3 if count == 3 else 0):
			var s: = ps.site(LETTERS[i])
			if s == null:
				continue
			found[i] = Vector3(s.at.x, 0.0, s.at.y)
			taken.append(found[i])
			extra[i] = [s.town if s.town >= 0 and s.town < n_towns else -1, s.kind, s.keep]


	for i: int in order:
		if found[i] != Vector3.INF:
			continue
		var p: = _find(g, ideal[i], slide[i], pair[i][0], pair[i][1], taken, true)





		if p == Vector3.INF:
			p = _find(g, ideal[i], slide[i], pair[i][0], pair[i][1], taken, false)
		if p == Vector3.INF:
			continue
		taken.append(p)
		found[i] = p
	for i in count:
		if found[i] != Vector3.INF:
			var e: Array = [found[i], String(letters[i])]
			e.append_array(extra[i])
			out.append(e)
	return out



static func flat(p: Vector3) -> Vector3:
	return Vector3(p.x, 0.0, p.z)





static func ring_order(g: Node) -> Array:
	var sp: Array = g.arena.spawns
	var n: int = mini(int(g.cfg.teams), sp.size())
	var out: Array = range(n)
	if n <= 3:
		return out
	var centre: = Vector3.ZERO
	for t in n:
		centre += flat(sp[t])
	centre /= float(n)
	var a0: = atan2((sp[0] as Vector3).z - centre.z, (sp[0] as Vector3).x - centre.x)
	var turn: = {}
	for t in n:
		turn[t] = fposmod(atan2((sp[t] as Vector3).z - centre.z, (sp[t] as Vector3).x - centre.x) - a0, TAU)
	out.sort_custom( func(x: int, y: int) -> bool:
		return float(turn[x]) < float(turn[y]) or (float(turn[x]) == float(turn[y]) and x < y))
	return out



static func sides_of(g: Node) -> int:
	return mini(int(g.cfg.teams), (g.arena.spawns as Array).size())




static func three_sided(g: Node) -> bool:
	return g != null and g.get("cfg") != null and int(g.cfg.teams) >= 3 and g.get("arena") != null\
	and (g.arena.spawns as Array).size() >= 3

















static var home_points_on: bool = not UserArgs.args.has("--nohomepoints")

const HOME_CLEAR: = 1.2


const HOME_FAIR: = 1.6
const HOME_SLACK: = 40.0

const HOME_MIN: = 90.0
const HOME_MAX: = 0.8

const RACE_TIE: = 1.06
const RACE_TIE_M: = 5.0



static func _walks(g: Node, spots: Array) -> Array:
	var sp: Array = g.arena.spawns
	var out: Array = []
	for e in spots:
		var at: Vector3 = e[0]
		var d: Array = []
		for t in sides_of(g):
			var st: Vector3 = sp[t]
			d.append(Vector2(at.x - st.x, at.z - st.z).length())
		out.append(d)
	return out




static func homes(g: Node, spots: Array) -> Array:
	var n: = sides_of(g)
	var own: Array = []
	own.resize(n)
	own.fill(INF)
	for d: Array in _walks(g, spots):
		for t in n:
			var clear: = true
			for u in n:
				if u != t and float(d[u]) < float(d[t]) * HOME_CLEAR:
					clear = false
			if clear:
				own[t] = minf(float(own[t]), float(d[t]))
	return own




static func race(g: Node, spots: Array) -> Array:
	var n: = sides_of(g)
	var first: Array = []
	first.resize(n)
	first.fill(INF)
	for d: Array in _walks(g, spots):
		var best: = INF
		for t in n:
			best = minf(best, float(d[t]))
		for t in n:
			if float(d[t]) <= best * RACE_TIE + RACE_TIE_M:
				first[t] = minf(float(first[t]), float(d[t]))
	return first


static func _three_fair(g: Node, out: Array) -> void :
	var sp: Array = g.arena.spawns
	var sides: = sides_of(g)
	var centre: = Vector3.ZERO
	for t in sides:
		centre += Vector3((sp[t] as Vector3).x, 0.0, (sp[t] as Vector3).z)
	centre /= float(sides)

	var given: = {}
	for _pass in sides:
		var own: = homes(g, out)
		var lo: = INF
		for t in sides:
			lo = minf(lo, float(own[t]))
		if lo == INF:
			return
		var who: = -1
		for t in sides:
			if not given.has(t) and float(own[t]) > lo * HOME_FAIR + HOME_SLACK\
			and (who < 0 or float(own[t]) > float(own[who])):
				who = t
		if who < 0:
			return
		given[who] = true

		var sum: = 0.0
		var n: = 0
		for t in sides:
			if t != who and float(own[t]) <= lo * HOME_FAIR + HOME_SLACK:
				sum += float(own[t])
				n += 1
		if n == 0:
			return
		var start: = Vector3((sp[who] as Vector3).x, 0.0, (sp[who] as Vector3).z)
		var way: = centre - start
		var far: = way.length()
		if far < HOME_MIN:
			return
		way /= far
		var want: = clampf(sum / float(n), HOME_MIN, maxf(far * HOME_MAX, HOME_MIN))
		var taken: Array = []
		for e in out:
			taken.append(e[0])

		var got: = Vector3.INF
		for strict: bool in [true, false]:
			var k: = 0
			while got == Vector3.INF and float(k) * 3.0 <= want - HOME_MIN * 0.5:
				for sgn: float in ([1.0] if k == 0 else [-1.0, 1.0]):
					var q: Vector3 = start + way * (want + float(k) * 3.0 * sgn)
					if got == Vector3.INF and start.distance_to(q) <= far * HOME_MAX + 1.0 and _ok(g, q, taken, strict):
						got = q
				k += 1
			for ring in range(1, 8):
				for j in 12:
					var ang: = TAU * float(j) / 12.0
					var q2: Vector3 = start + way * want + Vector3(sin(ang), 0.0, cos(ang)) * float(ring) * 6.0
					if got == Vector3.INF and _ok(g, q2, taken, strict):
						got = q2
			if got != Vector3.INF:
				break
		if got == Vector3.INF:
			return
		var letter: = ""
		for l: String in VILLAGE_LETTERS:
			var used: = false
			for e in out:
				if String(e[1]) == l:
					used = true
			if not used:
				letter = l
				break
		if letter == "":
			return
		out.append([got, letter])





const CAMPAIGN_SLIDE: = 60.0


static func _site_campaign(g: Node) -> Array:
	var out: Array = []
	var taken: Array = []
	for e in campaign_sites:
		var got: = slide_to_ground(g, e[0], taken)
		taken.append(got)
		out.append([got, String(e[1])])
	return out




static func slide_to_ground(g: Node, want: Vector3, taken: Array) -> Vector3:
	if _ok(g, want, taken):
		return want
	var r: = 10.0
	while r <= CAMPAIGN_SLIDE:
		for k in 8:
			var a: = TAU * float(k) / 8.0
			var q: = want + Vector3(cos(a), 0.0, sin(a)) * r
			if _ok(g, q, taken):
				return q
		r += 10.0


	if flag_rock_on and Terraces.on and Terraces.cur != null\
	and Terraces.cur.rock_near(Vector2(want.x, want.z), CLEAR):
		var off: Vector2 = Terraces.cur.nearest_clear(Vector2(want.x, want.z), CLEAR)
		var from: = Vector3(off.x, 0.0, off.y)
		if _ok(g, from, taken):
			return from
		r = 10.0
		while r <= CAMPAIGN_SLIDE:
			for k in 8:
				var a: = TAU * float(k) / 8.0
				var q: = from + Vector3(cos(a), 0.0, sin(a)) * r
				if _ok(g, q, taken):
					return q
			r += 10.0
		return from
	return want




static func plan_sites(g: Node) -> PointSites:
	if g == null or g.get("arena") == null or g.arena.plan == null:
		return null
	var v = g.arena.plan.farm
	if v is VillagePlan:
		return (v as VillagePlan).point_sites
	return null






static func posts_take_towns(g: Node) -> bool:
	if not enabled() or g == null or g.get("arena") == null:
		return false
	if bool(g.arena.get("is_villages")):
		return true


	if OneMapFlags.rts_posts(g):
		return true
	var ps: = plan_sites(g)
	return ps != null and ps.site("B") != null and ps.site("B").town >= 0









static func _site_villages(g: Node) -> Array:
	var out: Array = []
	var vp: VillagesPlan = g.arena.plan.villages
	var sp: Array = g.arena.spawns
	var along: = Vector3.RIGHT
	if sp.size() >= 2:
		along = ((sp[1] as Vector3) - (sp[0] as Vector3))
		along.y = 0.0
		along = along.normalized() if along.length() > 0.01 else Vector3.RIGHT
	var order: Array = []
	for s in vp.sites:
		var c: = s.square_centre()
		var at: = Vector3(c.x, 0.0, c.y)
		order.append([at.dot(along), s.index, at])
	order.sort_custom( func(x, y) -> bool: return float(x[0]) < float(y[0]))
	for k in mini(order.size(), VILLAGE_LETTERS.size()):
		out.append([order[k][2], VILLAGE_LETTERS[k], int(order[k][1])])
	return out




static func _find(g: Node, ideal: Vector3, across: Vector3, a: Vector3, b: Vector3, 
		taken: Array, strict: bool) -> Vector3:
	var step: = 3.0
	var k: = 0
	while float(k) * step <= SLIDE:
		for sgn: float in ([1.0] if k == 0 else [1.0, -1.0]):
			var p: Vector3 = ideal + across * float(k) * step * sgn
			if _ok(g, p, taken, strict):
				return p
		k += 1
	var span: = a.distance_to(b)
	for ring in range(1, 8):
		var r: = float(ring) * 6.0
		for j in 12:
			var ang: = TAU * float(j) / 12.0
			var p: Vector3 = ideal + Vector3(sin(ang), 0.0, cos(ang)) * r
			if absf(p.distance_to(a) - p.distance_to(b)) > span * FAIR:
				continue
			if _ok(g, p, taken, strict):
				return p
	return Vector3.INF





static func _ok(g: Node, p: Vector3, taken: Array, strict: = true) -> bool:
	var arena = g.arena
	var half: float = arena.half
	var margin: = CLEAR + 10.0
	if absf(p.x) + margin > half or absf(p.z) + margin > half:
		return false
	for q: Vector3 in taken:
		if q.distance_to(p) < (CLEAR * 3.0 if strict else CLEAR * 2.2):
			return false
	var foot: = Rect2(p.x - CLEAR, p.z - CLEAR, CLEAR * 2.0, CLEAR * 2.0)


	var ring: = CapturePost.WALL_R + CapturePost.THICK * 0.5 + 0.8
	var house_foot: = foot if strict else Rect2(p.x - ring, p.z - ring, ring * 2.0, ring * 2.0)
	for building in arena.buildings:
		if not building.fallen and building.rect.grow(3.0 if strict else 0.6).intersects(house_foot):
			return false
	var sup = g.get("supply")
	if sup != null:
		if strict and not sup.off_road(p, CLEAR):
			return false

		for t in sup.towns:
			if strict and Vector2(p.x - t.centre.x, p.z - t.centre.z).length()\
			< float(t.radius) + CLEAR:
				return false
			if Vector2(p.x - t.at.x, p.z - t.at.z).length() < CLEAR * 2.0:
				return false
	if strict and arena.plan != null and not arena.plan.rect_clear_of_roads(foot, 1.0):
		return false
	if arena.water != null and arena.water.wet(Vector2(p.x, p.z), CLEAR):
		return false
	var tr = g.get("trench")
	if tr != null and tr.has_channels():
		for j in 9:
			var q: = p
			if j > 0:
				var ang: = TAU * float(j) / 8.0
				q = p + Vector3(sin(ang), 0.0, cos(ang)) * (CLEAR - 1.0)
			if tr.contains_point(q):
				return false






	var r_clear: = CLEAR if strict else 3.0
	if not arena.solids_near(p + Vector3(0.0, 0.5, 0.0), r_clear, 0.25).is_empty():
		return false





	if flag_rock_on and Terraces.on and Terraces.cur != null\
	and Terraces.cur.rock_near(Vector2(p.x, p.z), CLEAR):
		return false
	return true



static var flag_rock_on: bool = not UserArgs.args.has("--oldflagrock")


func held(team: int) -> int:
	var n: = 0
	for p in points:
		if p.holder == team:
			n += 1
	return n
















static var old_worth: = not UserArgs.args.has("--flagworth")
const RISK_K: = 0.4




func worth(p: Point, team: int) -> float:
	if old_worth or net == null or team < 0 or team > 1 or three_sided(game):
		return 1.0
	var gates: Array = net.get("gates") if net.get("gates") != null else []
	if gates.size() < 2 or gates[0] == Vector3.INF or gates[1] == Vector3.INF:
		return 1.0
	var home: Vector3 = gates[team]
	var foe: Vector3 = gates[1 - team]
	var axis: = Vector2(foe.x - home.x, foe.z - home.z)
	var len2: = axis.length_squared()
	if len2 < 1.0:
		return 1.0
	var t: = clampf(Vector2(p.at.x - home.x, p.at.z - home.z).dot(axis) / len2, 0.0, 1.0)
	return 1.0 + RISK_K * (t - 0.5)



func held_worth(team: int) -> float:
	var n: = 0.0
	for p in points:
		if p.holder == team:
			n += worth(p, team)
	return n



func all_worth(team: int) -> float:
	var n: = 0.0
	for p in points:
		n += worth(p, team)
	return n





static var tank_capture: = not UserArgs.args.has("--notankcapture")


static var zone_held: = false



static func counts_for_flag(v) -> bool:
	if v == null or not is_instance_valid(v) or v.dead or not (v.is_tank() or v.is_ifv()):
		return false

	if not preload("res://scripts/modes/infantry_mode.gd").hulls_take_flags():
		return false
	if v.has_method("flies") and v.flies():
		return false
	return v.crew == null or v.crew.has(0) or v.crew.has(1)





func tick(step: float) -> void :
	if points.is_empty():
		return
	var men = game.get("soldiers")
	if men == null:
		return
	for p in points:
		p.present = {}
		p.seen = {}
		p.aboard = {}

	var aboard_too: = OneMapFlags.campaign(game)
	for s in men:
		if s.dead or s.downed or s.surrendered or s.below:
			continue
		if s.stowed():
			if not aboard_too:
				continue
			var at: Vector3 = s.global_position
			for p in points:
				var ax: float = at.x - p.at.x
				var az: float = at.z - p.at.z
				if ax * ax + az * az <= (p.reach + ABOARD_PAD) * (p.reach + ABOARD_PAD):
					p.aboard[s.team] = int(p.aboard.get(s.team, 0)) + 1
			continue
		var pos: Vector3 = s.global_position
		var sight: = 60.0
		if s.cls != null:
			sight = float(s.cls.sight_range)
		for p in points:
			var dx: float = pos.x - p.at.x
			var dz: float = pos.z - p.at.z
			var d2: = dx * dx + dz * dz
			if d2 <= p.reach * p.reach:
				p.present[s.team] = int(p.present.get(s.team, 0)) + 1
			if d2 <= sight * sight:
				p.seen[s.team] = true



	if tank_capture:
		var hulls = game.get("vehicles")
		if hulls != null:
			for v in hulls:
				if not counts_for_flag(v):
					continue
				var vp: Vector3 = v.global_position
				for p in points:
					var hx: float = vp.x - p.at.x
					var hz: float = vp.z - p.at.z
					if hx * hx + hz * hz <= p.reach * p.reach:
						p.present[v.team] = int(p.present.get(v.team, 0)) + 1
	if zone_held:
		_sync_flags()
		return
	var need: = OneMapFlags.capture_s(game)


	var conquest: bool = net != null and net.get("rts_conquest") != null\
	and not RtsConquest.classic(game.get("cfg"))
	for p in points:
		var was: = p.holder
		var r: Array = RtsConquest.rule(p.holder, p.capture_team, p.capture_t, p.present, step, need) if conquest\
		else SupplyNet.town_rule(p.holder, p.capture_team, p.capture_t, p.present, step, need)
		p.holder = int(r[0])
		p.capture_team = int(r[1])
		p.capture_t = float(r[2])
		if p.holder != was:
			_on_taken(p, was)
	_sync_flags()


func _sync_flags() -> void :
	var need: = OneMapFlags.capture_s(game)
	for p in points:
		if p.post == null or p.post.flag == null or not is_instance_valid(p.post.flag):
			continue
		var st: = SupplyNet.flag_state(p.holder, p.capture_team, p.capture_t, need)
		p.post.flag.set_state(int(st[0]), float(st[1]))




func _on_taken(p: Point, old: int) -> void :

	if p.holder < 0:
		print("[rts] point %s at (%d,%d) is nobody's%s" % [p.letter, roundi(p.at.x), roundi(p.at.z), 
			(" (was %s)" % Game.TEAM_NAME[old % Game.TEAM_NAME.size()]) if old >= 0 else ""])
		point_taken.emit(p.index, p.holder, old)
		_news(p, old)
		return
	print("[rts] %s took point %s at (%d,%d)%s" % [
		Game.TEAM_NAME[p.holder % Game.TEAM_NAME.size()], p.letter, 
		roundi(p.at.x), roundi(p.at.z), 
		(" from %s" % Game.TEAM_NAME[old % Game.TEAM_NAME.size()]) if old >= 0 else ""])
	point_taken.emit(p.index, p.holder, old)
	_news(p, old)


func _news(p: Point, old: int) -> void :
	if game == null:
		return
	if game.has_method("on_sound"):
		game.on_sound(null, p.at, Game.Sfx.RESUPPLY, false)
	var me = game.get("player_team")
	var ours: int = me if me is int else 0


	if game.get("cfg") != null and game.cfg.mode == MatchConfig.Mode.CAMPAIGN:
		if p.holder == ours:
			net.announce(p.at + Vector3.UP * 3.2, [[p.letter, "POINT TAKEN", COL_MEN]])
		elif old == ours:
			net.announce(p.at + Vector3.UP * 3.2, [[p.letter, "POINT LOST", COL_LOST]])
		return
	var bonus: String = net.point_bonus_text() if net.has_method(&"point_bonus_text")\
	else "%d" % roundi(maxf(RtsSettings.i().mp_point_bonus, 0.0))
	if p.holder == ours:
		net.announce(p.at + Vector3.UP * 3.2, 
			[["+" + bonus, "MEN/MIN  POINT %s" % p.letter, COL_MEN]])
	elif old == ours:
		net.announce(p.at + Vector3.UP * 3.2, 
			[["-" + bonus, "POINT %s LOST" % p.letter, COL_LOST]])



const COL_MEN: = Color(0.98, 0.78, 0.4)
const COL_LOST: = Color(0.96, 0.42, 0.3)





func blast(at: Vector3, radius: float, power: float, ramming: = false) -> Array:
	var out: Array = []
	for p in points:
		if p.post != null and is_instance_valid(p.post):
			p.post.blast(at, radius, power, ramming, out)
	return out





func pack(t: StreamPeerBuffer) -> void :
	t.put_u8(points.size())
	for p in points:
		t.put_8(p.holder)
		t.put_8(p.capture_team)
		t.put_half(p.capture_t)
		var eyes: = 0
		for team in p.seen:
			if p.seen[team]:
				eyes |= 1 << (int(team) & 7)
		t.put_u8(eyes)
		t.put_u8(p.present.size())
		for team in p.present:
			t.put_u8(int(team))
			t.put_u16(clampi(int(p.present[team]), 0, 65535))


static func unpack(b: StreamPeerBuffer) -> Array:
	var out: Array = []
	var n: = b.get_u8()
	for i in n:
		var holder: = b.get_8()
		var taker: = b.get_8()
		var clock: = b.get_half()
		var eyes: = b.get_u8()
		var np: = b.get_u8()
		var present: = {}
		for j in np:
			var team: = b.get_u8()
			present[team] = b.get_u16()
		out.append([holder, taker, clock, eyes, present])
	return out



func apply(arr: Array) -> void :
	var n: = mini(arr.size(), points.size())
	for i in n:
		var p: = points[i]
		var a: Array = arr[i]
		var was: = p.holder
		p.holder = int(a[0])
		p.capture_team = int(a[1])
		p.capture_t = float(a[2])
		var eyes: = int(a[3])
		var seen: = {}
		for team in 8:
			if eyes & (1 << team):
				seen[team] = true
		p.seen = seen
		p.present = a[4]
		if p.holder != was and (p.holder >= 0 or was >= 0):
			point_taken.emit(p.index, p.holder, was)
			_news(p, was)
	if n > 0:
		_sync_flags()
