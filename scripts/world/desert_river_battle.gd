class_name DesertRiverBattle
extends RefCounted
















static var next_crossings: Array = []
static var next_kinds: Array = []
static var _armed: = false


static var no_water: = UserArgs.args.has("--nodesertriverwater")


static var by_crossing: Array = []




static func prepare(front, i: int) -> void :
	next_crossings = []
	next_kinds = []
	_armed = false
	if front == null or front.river_net == null or no_water:
		return
	var o: Vector2 = front.sectors[i].centre
	WaterNet.next_net = front.river_net.local(o)
	next_crossings = front.river_net.crossings_local(o)
	for c in front.river_net.courses:
		next_kinds.append(c.kind)
	_armed = true



static func armed() -> bool:
	return _armed



static func disarm() -> void :
	next_crossings = []
	next_kinds = []
	_armed = false




const ALONG: = 24.0

const APART: = 30.0

static func site_bridges(a, map_seed: int) -> void :
	_armed = false
	var want: Array = []
	for x: Array in next_crossings:
		want.append([x[0], -1])
	next_crossings = []
	var farm = a.plan.get("farm") if a.plan != null else null
	if farm is CityPlan:
		for bb: Array in (farm as CityPlan).bridges_at:
			want.append([bb[0], Bridge.Kind.ARCH])
	var taken: Array[Vector2] = []
	var ring_n: = 0
	var raised: = 0
	var fronts: = want.size() - (((farm as CityPlan).bridges_at.size()) if farm is CityPlan else 0)
	by_crossing.clear()
	for wi in want.size():
		var w: Array = want[wi]
		if wi < fronts:
			by_crossing.append(null)
		var site: Dictionary = a.water.site_at(w[0], ALONG)
		if site.is_empty():
			push_warning("[desertriver] no reach to carry a bridge near (%.0f, %.0f)" % [(w[0] as Vector2).x, 
				(w[0] as Vector2).y])
			continue
		var near: = false
		for t in taken:
			if t.distance_to(site.at) < APART:
				near = true
				break
		if near:
			continue
		var kind: int = w[1]
		if kind < 0:
			var ck: int = next_kinds[int(site.river)] if int(site.river) < next_kinds.size() else DesertRiver.Kind.ARM
			match ck:
				DesertRiver.Kind.RING:

					kind = Bridge.Kind.ARCH if ring_n % 2 == 0 else Bridge.Kind.BEAM
					ring_n += 1
				DesertRiver.Kind.CITY:
					kind = Bridge.Kind.ARCH
				_:
					kind = Bridge.Kind.BEAM
		if a._raise_bridge(site, map_seed, 0, taken, kind):
			raised += 1
			if wi < fronts:
				by_crossing[wi] = weakref(a.bridges[a.bridges.size() - 1])
	next_kinds = []
	print("[desertriver] %d bridges raised of %d wanted" % [raised, want.size()])
	cut_roads(a)





static func board_state() -> Dictionary:
	var down: Array = []
	for k in by_crossing.size():
		var ref = by_crossing[k]
		var bn = ref.get_ref() if ref != null else null
		down.append(bn == null or not is_instance_valid(bn) or not CampaignRivers.passable(bn))
	return {"net": true, "blown": down}





static var _board_key: = ""
static var _board: Dictionary = {}

static func board_of(rv: Dictionary, front) -> Dictionary:
	if not bool(rv.get("net", false)) or front == null or front.river_net == null:
		return rv
	var down: Array = rv.get("blown", [])
	var key: = "%d|%s" % [front.river_net.get_instance_id(), str(down)]
	if key == _board_key:
		return _board
	var net: DesertRiver.Waters = front.river_net
	var rs: = []
	for c in net.courses:
		rs.append({"pts": c.pts, "w": float(c.hw[c.hw.size() / 2]), "name": ""})
	var bs: = []
	for k in net.crossings.size():
		var x: Dictionary = net.crossings[k]
		bs.append({"at": x.at, "dir": x.dir, "blown": k < down.size() and bool(down[k]), "mend": -1.0})
	_board_key = key
	_board = {"rivers": rs, "bridges": bs}
	return _board




static func cut_roads(a) -> void :
	if a.plan == null or a.water == null:
		return
	var w: WaterNet = a.water
	var out: Array[TownPlan.Road] = []
	var cut: = 0
	for r: TownPlan.Road in a.plan.roads:
		var len: = r.a.distance_to(r.b)
		var mid: = (r.a + r.b) * 0.5

		var clear: = w.edge_at(mid) >= Arena.ROAD_WATER_KEEP + len * 0.5 + 1.0
		if clear:
			for b in a.bridges:
				if Vector2(b.origin.x, b.origin.z).distance_to(mid) < b.ramp_end() + len * 0.5 + 4.0:
					clear = false
					break
		if clear:
			out.append(r)
			continue
		var pieces: = _off_bridges(r.a, r.b, a.bridges)
		var kept: Array = []
		for pc: Array in pieces:
			kept.append_array(_dry_runs(pc[0], pc[1], w))
		if kept.size() == 1 and (kept[0][0] as Vector2).distance_to(r.a) < 0.01\
		and (kept[0][1] as Vector2).distance_to(r.b) < 0.01:
			out.append(r)
			continue
		cut += 1
		for k: Array in kept:
			var nr: = TownPlan.Road.new(k[0], k[1], r.width, r.highway, r.link, r.kind)
			nr.reach = r.reach
			nr.drawn = r.drawn
			out.append(nr)








	var bare: = 0
	if not old_bare_ends:
		bare = _bare_end_roads(a, out)
	var up: = 0
	if not old_ramp_road:
		up = _ramp_roads(a, out)
	a.plan.roads = out
	print("[desertriver] roads: %d pieces cut at the bridges and the banks, %d kept, %d carried up a ramp, %d laid to a bridge's bare end" % [
		cut, out.size(), up, bare])














static var old_bare_ends: = UserArgs.args.has("--oldbareends")
const BARE_NEAR: = 8.0
const BARE_END_REACH: = 120.0
const BARE_ROAD_REACH: = 260.0
const BARE_OUT: = 12.0

const BARE_FOOT: = 4.0

static var bare_laid: Array = []


static func _bare_end_roads(a, out: Array[TownPlan.Road]) -> int:
	bare_laid.clear()
	var w: WaterNet = a.water
	var farm = a.plan.get("farm") if a.plan != null else null
	var occupied_all: Array = []
	if farm != null and farm.get("_occupied") is Array:
		occupied_all = farm.get("_occupied")
	var path_kind: = int(TownPlan.Road.Kind.PATH)
	var tell: = UserArgs.args.has("--bareendlog")
	var laid: = 0
	for b in a.bridges:
		if not is_instance_valid(b) or not b.built:
			continue
		for sgn: float in [-1.0, 1.0]:
			var foot3: Vector3 = b.origin + b.ax * (sgn * b.ramp_end())
			var foot: = Vector2(foot3.x, foot3.z)
			var away: = Vector2(b.ax.x, b.ax.z).normalized() * sgn
			var side: = Vector2( - away.y, away.x)

			var has: = false
			for r: TownPlan.Road in out:
				if r.drawn and Geometry2D.get_closest_point_to_segment(foot, r.a, r.b).distance_to(foot) < BARE_NEAR:
					has = true
					break
			if has:
				continue

			var occupied: Array = []
			for rc in occupied_all:
				if rc is Rect2 and (rc as Rect2).grow(BARE_ROAD_REACH + 40.0).has_point(foot):
					occupied.append(rc)






			var turns: Array = [foot + away * BARE_OUT, foot + away * (BARE_OUT * 2.0), foot + away * (BARE_OUT * 3.0), foot]
			for sk: float in [1.0, -1.0, 2.0, -2.0]:
				turns.append(foot + away * BARE_FOOT + side * (BARE_OUT * sk))
			var best: TownPlan.Road = null
			var best_at: = Vector2.INF
			var best_d: = INF
			var turn: = foot
			for tp: Vector2 in turns:
				if absf(tp.x) > a.half - 6.0 or absf(tp.y) > a.half - 6.0:
					continue
				var direct: = tp.distance_to(foot) < 0.5
				if not direct and not _bare_way(w, occupied, foot + (tp - foot).normalized() * BARE_FOOT, tp):
					continue
				for pass_k in 4:
					var ends: = pass_k % 2 == 0
					var tracks: = pass_k >= 2
					best_d = BARE_END_REACH if ends else BARE_ROAD_REACH
					for r: TownPlan.Road in out:
						if not r.drawn or (int(r.kind) == path_kind) != tracks:
							continue
						var cands: Array = [r.a, r.b] if ends else [Geometry2D.get_closest_point_to_segment(tp, r.a, r.b)]
						for e: Vector2 in cands:
							var d: = e.distance_to(tp)

							if d >= best_d or d < 1.0:
								continue
							var from: = (tp + (e - tp).normalized() * BARE_FOOT) if direct else tp
							if _bare_way(w, occupied, from, e):
								best_d = d
								best = r
								best_at = e
					if best != null:
						break
				if best != null:
					turn = tp
					break
			if best == null:

				if tell:
					_tell_bare(b, sgn, foot, foot + away * BARE_OUT, out, w, occupied)
				continue
			var wd: = clampf(best.width, 3.2, 6.0)

			var kind: int = mini(int(best.kind), int(TownPlan.Road.Kind.STREET))
			var segs: Array = [[turn, best_at]] if turn.distance_to(foot) < 0.5 else [[foot, turn], [turn, best_at]]
			for seg: Array in segs:
				var nr: = TownPlan.Road.new(seg[0], seg[1], wd, false, -1, kind)
				nr.reach = best.reach
				out.append(nr)
			bare_laid.append([String(b.name), sgn, foot.distance_to(turn) + best_d])
			laid += 1
	return laid




static func _tell_bare(b, sgn: float, foot: Vector2, outp: Vector2, out: Array[TownPlan.Road], w: WaterNet, 
		occupied: Array) -> void :
	var c: Array = []
	for r: TownPlan.Road in out:
		if not r.drawn:
			continue
		for e: Vector2 in [r.a, r.b]:
			c.append([e.distance_to(outp), e, int(r.kind)])
	c.sort_custom( func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
	var away: = (outp - foot).normalized()
	print("[bareend] %s %s end bare: foot (%.0f, %.0f) %.1f m off the water; out along its line at 4 / 12 / 24 / 36 m: %.1f / %.1f / %.1f / %.1f m off it, the way out %s" % [
		b.name, "+" if sgn > 0.0 else "-", foot.x, foot.y, w.edge_at(foot) if w != null else -1.0, 
		w.edge_at(foot + away * 4.0) if w != null else -1.0, w.edge_at(foot + away * 12.0) if w != null else -1.0, 
		w.edge_at(foot + away * 24.0) if w != null else -1.0, w.edge_at(foot + away * 36.0) if w != null else -1.0, 
		"clear" if _bare_way(w, occupied, foot + away * BARE_FOOT, outp) else "BLOCKED (the water or a yard)"])
	for k in mini(c.size(), 5):
		var e: Vector2 = c[k][1]
		var why: = "clear"
		var n: = maxi(int(ceil(outp.distance_to(e) / 2.0)), 1)
		for j in n + 1:
			var x: = outp.lerp(e, float(j) / float(n))
			if w != null and w.edge_at(x) < Arena.ROAD_WATER_KEEP:
				why = "%.1f m off the water at (%.0f, %.0f)" % [w.edge_at(x), x.x, x.y]
				break
			var in_yard: = false
			for rc in occupied:
				if rc is Rect2 and (rc as Rect2).grow(2.2).has_point(x):
					in_yard = true
			if in_yard:
				why = "a yard at (%.0f, %.0f)" % [x.x, x.y]
				break
		print("[bareend]    a road's end (kind %d) %.1f m from out at (%.0f, %.0f): %s" % [int(c[k][2]), float(c[k][0]), 
			e.x, e.y, why])





static func _bare_way(w: WaterNet, occupied: Array, p: Vector2, q: Vector2) -> bool:
	var n: = maxi(int(ceil(p.distance_to(q) / 2.0)), 1)
	for k in n + 1:
		var x: = p.lerp(q, float(k) / float(n))

		if w != null and w.edge_at(x) < Arena.ROAD_WATER_KEEP:
			return false
		for rc in occupied:
			if rc is Rect2 and (rc as Rect2).grow(2.2).has_point(x):
				return false
	return true



static var old_ramp_road: = UserArgs.args.has("--oldbridgeroad")

const RAMP_JOIN: = 6.0





static func _ramp_roads(a, out: Array[TownPlan.Road]) -> int:
	var laid: = 0
	for b in a.bridges:
		if not is_instance_valid(b) or not b.built:
			continue
		for sgn: float in [-1.0, 1.0]:
			var foot3: Vector3 = b.origin + b.ax * (sgn * b.ramp_end())
			var top3: Vector3 = b.origin + b.ax * (sgn * b.deck_end())
			var foot: = Vector2(foot3.x, foot3.z)
			var top: = Vector2(top3.x, top3.z)
			var best: TownPlan.Road = null
			var best_at: = Vector2.ZERO
			var best_d: = RAMP_JOIN
			for r: TownPlan.Road in out:
				if not r.drawn:
					continue
				for e: Vector2 in [r.a, r.b]:
					var d: = e.distance_to(foot)
					if d < best_d:
						best_d = d
						best = r
						best_at = e
			if best == null:
				continue
			var nr: = TownPlan.Road.new(top, best_at, best.width, best.highway, best.link, best.kind)
			nr.reach = best.reach
			out.append(nr)
			laid += 1
	return laid




static func _off_bridges(p: Vector2, q: Vector2, bridges: Array) -> Array:
	var segs: Array = [[p, q]]
	for b in bridges:
		if not is_instance_valid(b) or not b.built:
			continue
		var o: = Vector2(b.origin.x, b.origin.z)
		var reach: float = b.ramp_end() + 2.0
		var next: Array = []
		for sg: Array in segs:
			var a0: Vector2 = sg[0]
			var a1: Vector2 = sg[1]
			if Geometry2D.get_closest_point_to_segment(o, a0, a1).distance_to(o) > reach + b.deck_w:
				next.append(sg)
				continue
			next.append_array(_clip_out(a0, a1, b))
		segs = next
	return segs




static func _clip_out(a0: Vector2, a1: Vector2, b) -> Array:
	var l0: Vector2 = b.local(Vector3(a0.x, 0.0, a0.y))
	var l1: Vector2 = b.local(Vector3(a1.x, 0.0, a1.y))
	var ex: float = b.ramp_end()
	var ey: float = b.deck_w * 0.5 + 1.0
	var d: = l1 - l0
	var t0: = 0.0
	var t1: = 1.0
	for e: Array in [[ - d.x, l0.x + ex], [d.x, ex - l0.x], [ - d.y, l0.y + ey], [d.y, ey - l0.y]]:
		var pp: float = e[0]
		var qq: float = e[1]
		if absf(pp) < 1e-09:
			if qq < 0.0:
				return [[a0, a1]]
			continue
		var r: = qq / pp
		if pp < 0.0:
			t0 = maxf(t0, r)
		else:
			t1 = minf(t1, r)
		if t0 > t1:
			return [[a0, a1]]
	var out: Array = []
	if t0 > 0.0001:
		out.append([a0, a0.lerp(a1, t0)])
	if t1 < 1.0 - 0.0001:
		out.append([a0.lerp(a1, t1), a1])
	return out



static func _dry_runs(p: Vector2, q: Vector2, w: WaterNet) -> Array:
	var len: = p.distance_to(q)
	if len < 0.05:
		return []
	var n: = maxi(1, int(ceil(len / 1.0)))
	var out: Array = []
	var start: = -1
	for k in n + 1:
		var f: = float(k) / float(n)
		var ok: = w.edge_at(p.lerp(q, f)) >= Arena.ROAD_WATER_KEEP
		if ok and start < 0:
			start = k
		elif not ok and start >= 0:
			if k - 1 > start:
				out.append([p.lerp(q, float(start) / float(n)), p.lerp(q, float(k - 1) / float(n))])
			start = -1
	if start >= 0 and n > start:
		out.append([p.lerp(q, float(start) / float(n)), q])
	return out
