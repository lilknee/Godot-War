class_name CampaignLogistics
extends RefCounted







































enum Kind{MAIN, FORWARD}


const CAP: = 1.0
const LOAD: = 0.2

const LORRY_SPEED: = 8.5


const ORDER_BELOW: = 0.8
const EN_ROUTE: = 2

const SEND_GAP: = 45.0







const LORRY_TURN: = 20.0
static var one_lorry_on: bool = not UserArgs.args.has("--oldfoblorries")

const REACH: = 900.0
const BESIDE: = 160.0


const KILL_ZONE: = 900.0
const LOSS_PER_KM: = 0.05

const BUILD_LOAD: = 0.3
const BUILD_SECONDS: = 900.0





const APART: = 450.0
const FRONT_KEEP: = 300.0
const CLOSE: = 100.0
static var close_on: = not UserArgs.args.has("--oldfobapart")


static var site_check: = Callable()

static func apart() -> float:
	if close_on:
		return CLOSE
	return CityAssault.FOB_APART if CityAssault.on else APART



static func keep() -> float:
	if close_on:
		return CLOSE
	return CityAssault.FOB_KEEP if CityAssault.on else FRONT_KEEP



const FRONT_WORTH: = preload("res://scripts/logistics/front_worth.gd")
const FRONT_HOLD: = preload("res://scripts/logistics/front_hold.gd")

var war: CampaignWar = null
var front: CampaignFront = null
var _next_id: = 1

var lost_n: = [0, 0]

var lorries_lost: = [0, 0]

var taken_n: = [0, 0]

var _nodes: = PackedVector2Array()
var _adj: Array = []

var _depth: Array = [PackedFloat32Array(), PackedFloat32Array()]


var _zone: = PackedInt32Array()
const ZONE_MAX: = 12



var _zone0: = PackedInt32Array()
var _zone1: = PackedInt32Array()
var _steps: = 0


func setup(w: CampaignWar) -> void :
	war = w
	front = w.front
	_build_graph()


	var forward: Array = w.fobs.duplicate()
	w.fobs.clear()
	for side in 2:
		_depth[side] = _spread(_nearest_node(front.depots[side]), -1)
	_zone_grid()
	for side in 2:
		var at: Vector2 = front.depots[side]
		w.fobs.append({"id": _take_id(), "side": side, "kind": Kind.MAIN, "pos": at, "stock": CAP, 
			"parent": -1, "route": PackedVector2Array(), "length": 0.0, "built": 1.0, 
			"delivered": BUILD_LOAD, "cut": false, "sector": front.sector_at(at), 
			"name": "MAIN FOB", "sent": - INF})

	forward.sort_custom( func(a, b): return int(a.get("tier", 1)) < int(b.get("tier", 1)))
	for f in forward:
		var fob: = _new_fob(int(f.side), f.pos, 1.0, int(f.get("tier", 0)))
		fob.stock = float(f.stock)
		w.fobs.append(fob)


func _take_id() -> int:
	_next_id += 1
	return _next_id - 1


func next_id() -> int:
	return _next_id


func set_next_id(n: int) -> void :
	_next_id = maxi(n, _next_id)




func _new_fob(side: int, at: Vector2, built: float, want_tier: = 0, id: = -1) -> Dictionary:
	var s: = front.sector_at(at)

	var name: = "FOB %s" % (front.sectors[s].name if s >= 0 else "?")
	var same: = 0
	for o in war.fobs:
		if String(o.name).begins_with(name):
			same += 1
	if same > 0:
		name += "-%d" % (same + 1)
	var f: = {"id": _take_id() if id < 0 else id, "side": side, "kind": Kind.FORWARD, "tier": 1, "pos": at, "stock": 0.0, 
		"parent": -1, "route": PackedVector2Array(), "length": 0.0, "built": built, 
		"delivered": BUILD_LOAD if built >= 1.0 else 0.0, "cut": false, "sector": s, 
		"name": name, "sent": - INF, 


		"flow": false, "lorry_lost": false}
	_link(f, want_tier)
	return f



static func support_limit() -> int:
	return int(CampaignBook.i().structure("fob_support").get("limit", 5))


static func front_limit() -> int:
	return int(CampaignBook.i().structure("fob_front").get("limit_per_parent", 3))



func tier_of(f: Dictionary) -> int:
	if int(f.kind) == Kind.MAIN:
		return 0
	if f.has("tier"):
		return int(f.tier)
	var p: = fob(int(f.parent))
	return 1 if p.is_empty() or int(p.kind) == Kind.MAIN else 2



func supporting_count(side: int, exclude: = -1) -> int:
	var n: = 0
	for f in war.fobs:
		if int(f.side) == side and int(f.id) != exclude and int(f.kind) == Kind.FORWARD and tier_of(f) == 1:
			n += 1
	return n



func children_of(id: int, exclude: = -1) -> int:
	var n: = 0
	for f in war.fobs:
		if int(f.parent) == id and int(f.id) != exclude and int(f.kind) == Kind.FORWARD:
			n += 1
	return n







func _parent_for(side: int, at: Vector2, want_tier: = 0, exclude: = -1) -> Dictionary:
	var main: = main_of(side)
	if main.is_empty():
		return {}
	var depth_f: = depth(side, at)
	var best: = {}
	var best_cost: = INF
	if want_tier != 2 and supporting_count(side, exclude) < support_limit():
		best = {"parent": main, "tier": 1}
		best_cost = depth_f
	if want_tier != 1:
		for p in war.fobs:
			if int(p.id) == exclude or int(p.side) != side or int(p.kind) != Kind.FORWARD:
				continue
			if tier_of(p) != 1 or float(p.built) < 1.0 or bool(p.cut):
				continue
			if children_of(int(p.id), exclude) >= front_limit():
				continue
			var dp: = depth(side, p.pos)
			if dp >= depth_f - 100.0:
				continue
			var cost: = maxf(depth_f - dp, (p.pos as Vector2).distance_to(at))
			if best.is_empty() or cost < best_cost * 0.8:
				best = {"parent": p, "tier": 2}
				best_cost = cost
	return best





func _link(f: Dictionary, want_tier: = 0) -> void :
	f.linked = war.clock if war != null else 0.0
	var got: = _parent_for(int(f.side), f.pos, want_tier, int(f.id))
	if got.is_empty() and want_tier != 0:
		got = _parent_for(int(f.side), f.pos, 0, int(f.id))
	if got.is_empty():

		f.parent = -1
		f.route = PackedVector2Array()
		f.length = 0.0
		return
	var best: Dictionary = got.parent
	f.tier = int(got.tier)
	f.parent = int(best.id)

	f.route = route(best.pos, f.pos, true)
	f.length = _length(f.route)



func depth(side: int, p: Vector2) -> float:
	var k: = _nearest_node(p)
	var d: PackedFloat32Array = _depth[side]
	if k < 0 or d.is_empty():
		return p.distance_to(front.depots[side])
	return d[k] + p.distance_to(_nodes[k])


func main_of(side: int) -> Dictionary:
	for f in war.fobs:
		if int(f.side) == side and int(f.kind) == Kind.MAIN:
			return f
	return {}


func fob(id: int) -> Dictionary:
	for f in war.fobs:
		if int(f.id) == id:
			return f
	return {}




func _build_graph() -> void :
	_nodes = PackedVector2Array()
	_adj = []
	_spans = []
	_fine_at = []
	var ends: Array = []
	for line in front.roads:
		var first: = _nodes.size()

		var idx: = PackedInt32Array()
		var acc: = 0
		for k in line.size():
			_nodes.append(line[k])
			_adj.append([])
			if k > 0:
				_join(first + k - 1, first + k)
			idx.append(acc)
			if k < line.size() - 1:
				acc += maxi(1, int(ceil(line[k].distance_to(line[k + 1]) / FrontNature.ROAD_STEP)))
		ends.append([first, _nodes.size() - 1])
		_fine_at.append(idx)
	_spans = ends


	for e in ends:
		for end in [int(e[0]), int(e[1])]:
			var best: = -1
			var best_d: = 320.0
			for k in _nodes.size():
				if k >= int(e[0]) and k <= int(e[1]):
					continue
				var d: = _nodes[end].distance_to(_nodes[k])
				if d < best_d:
					best_d = d
					best = k
			if best >= 0:
				_join(end, best)









var _spans: Array = []
var _fine_at: Array = []

static var road_run_on: bool = not UserArgs.args.has("--noroadrun")




func road_nodes() -> PackedVector2Array:
	return _nodes


func road_links() -> Array:
	return _adj


func _join(a: int, b: int) -> void :
	var d: = _nodes[a].distance_to(_nodes[b])
	_adj[a].append([b, d])
	_adj[b].append([a, d])


func _nearest_node(p: Vector2) -> int:
	var best: = -1
	var best_d: = INF
	for k in _nodes.size():
		var d: = p.distance_squared_to(_nodes[k])
		if d < best_d:
			best_d = d
			best = k
	return best





var _prev: = PackedInt32Array()


func _spread(from: int, to: int) -> PackedFloat32Array:
	var dist: = PackedFloat32Array()
	dist.resize(_nodes.size())
	dist.fill(INF)
	_prev = PackedInt32Array()
	_prev.resize(_nodes.size())
	_prev.fill(-1)
	if from < 0:
		return dist
	var done: = PackedByteArray()
	done.resize(_nodes.size())
	dist[from] = 0.0
	var frontier: Array[int] = [from]
	while not frontier.is_empty():
		var bi: = 0
		for i in range(1, frontier.size()):
			if dist[frontier[i]] < dist[frontier[bi]]:
				bi = i
		var u: int = frontier[bi]
		frontier.remove_at(bi)
		if done[u] == 1:
			continue
		done[u] = 1
		if u == to:
			break
		for e in _adj[u]:
			var v: = int(e[0])
			var nd: = dist[u] + float(e[1])
			if nd < dist[v]:
				dist[v] = nd
				_prev[v] = u
				frontier.append(v)
	return dist








func route(a: Vector2, b: Vector2, fine: = false, quick: = false) -> PackedVector2Array:
	var direct: = PackedVector2Array([a, b])
	if not road_run_on or _spans.is_empty():
		return _route_nodes(a, b)
	if quick and not old_road_join:
		return _route_quick(a, b, fine)
	var sa: = _nearest_seg(a)
	var sb: = _nearest_seg(b)
	if sa.is_empty() or sb.is_empty():
		return direct
	var qa: Vector2 = sa[2]
	var qb: Vector2 = sb[2]
	var out: = PackedVector2Array([a])
	if int(sa[0]) == int(sb[0]):

		out.append(qa)
		if fine:
			out.append_array(_fine_along(int(sa[0]), float(sa[3]), float(sb[3])))
		out.append(qb)
	else:
		var dist: = _spread2(int(sa[0]), qa.distance_to(_nodes[int(sa[0])]), int(sa[1]), qa.distance_to(_nodes[int(sa[1])]), 
			int(sb[0]), int(sb[1]))
		var e: = -1
		var best: = INF
		for cand in [int(sb[0]), int(sb[1])]:
			var dd: float = dist[cand] + _nodes[cand].distance_to(qb)
			if dd < best:
				best = dd
				e = cand
		if e < 0 or best == INF:
			return direct
		var path: = PackedInt32Array()
		var k: = e
		while k >= 0:
			path.append(k)
			k = _prev[k]
		path.reverse()
		var s: = path[0]
		out.append(qa)
		if fine:

			out.append_array(_fine_along(int(sa[0]), float(sa[3]), float(_node_fine(s))))
		if _nodes[s].distance_to(out[out.size() - 1]) > 0.5:
			out.append(_nodes[s])
		for i in range(1, path.size()):
			var n0: = path[i - 1]
			var n1: = path[i]
			if fine and absi(n1 - n0) == 1 and _road_of(n0) == _road_of(n1):
				out.append_array(_fine_along(n0, float(_node_fine(n0)), float(_node_fine(n1))))
			out.append(_nodes[n1])
		if fine:
			out.append_array(_fine_along(int(sb[0]), float(_node_fine(e)), float(sb[3])))
		out.append(qb)
	out.append(b)
	var by_road: = _length(out)
	return out if by_road < a.distance_to(b) * 2.2 + 400.0 else direct












const OFF_ROAD: = 2.0
static var old_road_join: bool = UserArgs.args.has("--oldroadjoin")


func _route_quick(a: Vector2, b: Vector2, fine: bool) -> PackedVector2Array:
	var direct: = PackedVector2Array([a, b])
	var nn: = _nodes.size()


	var dist: = PackedFloat32Array()
	dist.resize(nn)
	var nxt: = PackedInt32Array()
	nxt.resize(nn)
	nxt.fill(-1)
	var done: = PackedByteArray()
	done.resize(nn)
	for ki in nn:
		dist[ki] = _nodes[ki].distance_to(b) * OFF_ROAD
	for _r in nn:
		var u: = -1
		var low: = INF
		for ki in nn:
			if done[ki] == 0 and dist[ki] < low:
				low = dist[ki]
				u = ki
		if u < 0:
			break
		done[u] = 1
		for ed in _adj[u]:
			var v: = int(ed[0])
			var nd: = dist[u] + float(ed[1])
			if nd < dist[v]:
				dist[v] = nd
				nxt[v] = u



	var lean: = 1.0 / sqrt(OFF_ROAD * OFF_ROAD - 1.0)
	var direct_cost: = a.distance_to(b) * OFF_ROAD
	var cands: Array = []
	for s in _spans:
		for i in range(int(s[0]), int(s[1])):
			var f: = Geometry2D.get_closest_point_to_segment(a, _nodes[i], _nodes[i + 1])
			var across: = a.distance_to(f)
			for j: int in [i, i + 1]:
				var to: = _nodes[j]
				var along: = f.distance_to(to)
				var q: = f
				if along > 0.001:
					q = f + (to - f) / along * minf(across * lean, along)
				var cost: = a.distance_to(q) * OFF_ROAD + q.distance_to(to) + dist[j]
				if cost < direct_cost:
					cands.append([cost, i, j, q])
	cands.sort_custom( func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))


	for c in cands.slice(0, QUICK_TRIES):
		var way: = _quick_way(a, b, fine, int(c[1]), int(c[2]), c[3], nxt, lean)
		if _back_from(way, b) <= QUICK_BACK:
			return way
	return direct




const QUICK_BACK: = 30.0
const QUICK_TRIES: = 12




static func _back_from(r: PackedVector2Array, b: Vector2) -> float:
	if r.size() < 2:
		return 0.0
	var start: = r[0].distance_to(b)
	var worst: = 0.0
	for i in r.size() - 1:
		var n: = maxi(1, int(ceil(r[i].distance_to(r[i + 1]) / 5.0)))
		for k in n + 1:
			worst = maxf(worst, r[i].lerp(r[i + 1], float(k) / float(n)).distance_to(b) - start)
	return worst




func _quick_way(a: Vector2, b: Vector2, fine: bool, bi: int, bj: int, bq: Vector2, 
		nxt: PackedInt32Array, lean: float) -> PackedVector2Array:
	var nn: = _nodes.size()
	var path: = PackedInt32Array([bj])
	var k: = bj
	while nxt[k] >= 0 and path.size() <= nn:
		k = nxt[k]
		path.append(k)
	var e: = path[path.size() - 1]


	var from_pt: Vector2 = bq if path.size() == 1 else _nodes[path[path.size() - 2]]
	var cut: = _leave_on(from_pt, _nodes[e], b, lean)
	var on_v: = -1
	var on_q: = Vector2.INF
	if cut == Vector2.INF:
		var stay: = _nodes[e].distance_to(b) * OFF_ROAD
		var came: = path[path.size() - 2] if path.size() > 1 else (bi if bj == bi + 1 else bi + 1)
		for v: int in [e - 1, e + 1]:
			if v == came or _seg_of(e, v) < 0:
				continue
			var q: = _leave_on(_nodes[e], _nodes[v], b, lean)
			if q == Vector2.INF:
				continue
			var cost: = _nodes[e].distance_to(q) + q.distance_to(b) * OFF_ROAD
			if cost < stay - 0.5:
				stay = cost
				on_v = v
				on_q = q

	var out: = PackedVector2Array([a])
	var dq: Array = _drawn_at(bi, bq)
	out.append(dq[0])
	if path.size() == 1 and cut != Vector2.INF:
		var dc: Array = _drawn_at(bi, cut)
		if fine:
			out.append_array(_fine_along(bi, float(dq[1]), float(dc[1])))
		out.append(dc[0])
		out.append(b)
		return out
	if fine:
		out.append_array(_fine_along(bi, float(dq[1]), float(_node_fine(bj))))
	if _nodes[bj].distance_to(out[out.size() - 1]) > 0.5:
		out.append(_nodes[bj])
	for idx in range(1, path.size()):
		var n0: = path[idx - 1]
		var n1: = path[idx]
		var seg: = _seg_of(n0, n1)
		if idx == path.size() - 1 and cut != Vector2.INF:
			if seg >= 0:
				var dc: Array = _drawn_at(seg, cut)
				if fine:
					out.append_array(_fine_along(n0, float(_node_fine(n0)), float(dc[1])))
				out.append(dc[0])
			else:
				out.append(cut)
			break
		if fine and seg >= 0:
			out.append_array(_fine_along(n0, float(_node_fine(n0)), float(_node_fine(n1))))
		out.append(_nodes[n1])
	if on_v >= 0:
		var dc: Array = _drawn_at(_seg_of(e, on_v), on_q)
		if fine:
			out.append_array(_fine_along(e, float(_node_fine(e)), float(dc[1])))
		out.append(dc[0])
	out.append(b)
	return out





func _leave_on(p: Vector2, q: Vector2, b: Vector2, lean: float) -> Vector2:
	var foot: = Geometry2D.get_closest_point_to_segment(b, p, q)
	if foot.distance_to(q) < 0.5:
		return Vector2.INF
	var back: = foot.distance_to(p)
	var off: = foot
	if back > 0.001:
		off = foot + (p - foot) / back * minf(b.distance_to(foot) * lean, back)
	var via: = p.distance_to(off) + off.distance_to(b) * OFF_ROAD
	var full: = p.distance_to(q) + q.distance_to(b) * OFF_ROAD
	return off if via < full - 0.5 else Vector2.INF




func _seg_of(x: int, y: int) -> int:
	if absi(x - y) != 1 or x < 0 or y < 0 or x >= _nodes.size() or y >= _nodes.size():
		return -1
	if _road_of(x) != _road_of(y):
		return -1
	return mini(x, y)




func _drawn_at(i: int, p: Vector2) -> Array:
	var q: = Geometry2D.get_closest_point_to_segment(p, _nodes[i], _nodes[i + 1])
	var line: = _fine_line(_road_of(i))
	if line.is_empty():
		return [q, float(_node_fine(i))]
	var f0: = _node_fine(i)
	var f1: = _node_fine(i + 1)
	var bd: = INF
	var bq: = q
	var bpos: = float(f0)
	for f in range(f0, f1):
		if f + 1 >= line.size():
			break
		var c: = Geometry2D.get_closest_point_to_segment(p, line[f], line[f + 1])
		var d: = c.distance_squared_to(p)
		if d < bd:
			bd = d
			bq = c
			var sl: = line[f].distance_to(line[f + 1])
			bpos = float(f) + (line[f].distance_to(c) / sl if sl > 0.001 else 0.0)
	return [bq, bpos]



func _route_nodes(a: Vector2, b: Vector2) -> PackedVector2Array:
	var direct: = PackedVector2Array([a, b])
	var na: = _nearest_node(a)
	var nb: = _nearest_node(b)
	if na < 0 or nb < 0 or na == nb:
		return direct
	var dist: = _spread(na, nb)
	if dist[nb] == INF:
		return direct
	var path: = PackedVector2Array()
	var k: = nb
	while k >= 0:
		path.append(_nodes[k])
		k = _prev[k]
	path.reverse()
	var out: = PackedVector2Array([a])
	out.append_array(path)
	out.append(b)
	var by_road: = _length(out)
	return out if by_road < a.distance_to(b) * 2.2 + 400.0 else direct




func _nearest_seg(p: Vector2) -> Array:
	var best_d: = INF
	var out: Array = []
	for s in _spans:
		var a0: = int(s[0])
		var a1: = int(s[1])
		for i in range(a0, a1):
			var q: = Geometry2D.get_closest_point_to_segment(p, _nodes[i], _nodes[i + 1])
			var d: = q.distance_squared_to(p)
			if d < best_d:
				best_d = d
				out = [i, i + 1, q, 0.0]
	if out.is_empty():
		return out

	var i: = int(out[0])
	var r: = _road_of(i)
	var line: = _fine_line(r)
	if line.is_empty():
		out[3] = float(_node_fine(i))
		return out
	var f0: = _node_fine(i)
	var f1: = _node_fine(i + 1)
	var bq: Vector2 = out[2]
	var bd: = INF
	var bpos: = float(f0)
	for f in range(f0, f1):
		if f + 1 >= line.size():
			break
		var q: = Geometry2D.get_closest_point_to_segment(p, line[f], line[f + 1])
		var d: = q.distance_squared_to(p)
		if d < bd:
			bd = d
			bq = q
			var seg: = line[f].distance_to(line[f + 1])
			bpos = float(f) + (line[f].distance_to(q) / seg if seg > 0.001 else 0.0)
	out[2] = bq
	out[3] = bpos
	return out



func _road_of(n: int) -> int:
	for r in _spans.size():
		if n >= int(_spans[r][0]) and n <= int(_spans[r][1]):
			return r
	return -1



func _node_fine(n: int) -> int:
	var r: = _road_of(n)
	if r < 0 or r >= _fine_at.size():
		return 0
	return int((_fine_at[r] as PackedInt32Array)[n - int(_spans[r][0])])



func _fine_line(r: int) -> PackedVector2Array:
	if front == null or front.nature == null or r < 0 or r >= front.nature.roads.size():
		return PackedVector2Array()
	return front.nature.roads[r]





func _fine_along(n: int, f0: float, f1: float) -> PackedVector2Array:
	var out: = PackedVector2Array()
	var line: = _fine_line(_road_of(n))
	if line.is_empty():
		return out
	if f1 >= f0:
		var i: = int(floor(f0)) + 1
		while float(i) < f1 - 0.001 and i < line.size():
			out.append(line[i])
			i += 1
	else:
		var i: = int(ceil(f0)) - 1
		while float(i) > f1 + 0.001 and i >= 0:
			if i < line.size():
				out.append(line[i])
			i -= 1
	return out




func _spread2(a: int, da: float, b: int, db: float, ta: int, tb: int) -> PackedFloat32Array:
	var dist: = PackedFloat32Array()
	dist.resize(_nodes.size())
	dist.fill(INF)
	_prev = PackedInt32Array()
	_prev.resize(_nodes.size())
	_prev.fill(-1)
	if a < 0 or b < 0:
		return dist
	var done: = PackedByteArray()
	done.resize(_nodes.size())
	dist[a] = da
	dist[b] = db
	var frontier: Array[int] = [a, b]
	var left: = 2
	while not frontier.is_empty():
		var bi: = 0
		for i in range(1, frontier.size()):
			if dist[frontier[i]] < dist[frontier[bi]]:
				bi = i
		var u: int = frontier[bi]
		frontier.remove_at(bi)
		if done[u] == 1:
			continue
		done[u] = 1
		if u == ta or u == tb:
			left -= 1
			if left <= 0:
				break
		for e in _adj[u]:
			var v: = int(e[0])
			var nd: = dist[u] + float(e[1])
			if nd < dist[v]:
				dist[v] = nd
				_prev[v] = u
				frontier.append(v)
	return dist


static func _length(r: PackedVector2Array) -> float:
	var l: = 0.0
	for k in range(1, r.size()):
		l += r[k].distance_to(r[k - 1])
	return l



static func point_along(r: PackedVector2Array, d: float) -> Vector2:
	if r.is_empty():
		return Vector2.ZERO
	var left: = d
	for k in range(1, r.size()):
		var seg: = r[k].distance_to(r[k - 1])
		if left <= seg:
			return r[k - 1].lerp(r[k], left / maxf(seg, 0.001))
		left -= seg
	return r[r.size() - 1]






func step(dt: float) -> void :

	_steps += 1
	if _steps % 4 == 1 or (_zone0.is_empty() if war.grand else _zone.is_empty()):
		_zone_grid()
	_overrun()

	for f in war.fobs:
		if not f.has("flow"):
			f["flow"] = float(f.get("stock", 0.0)) >= 0.03
			f["lorry_lost"] = false


	for f in war.fobs:
		if int(f.kind) == Kind.MAIN:
			f.stock = CAP
			continue
		if bool(f.cut):
			continue
		if float(f.built) < 1.0 and float(f.delivered) >= BUILD_LOAD:
			f.built = minf(1.0, float(f.built) + dt * CampaignEconomy.pace() / BUILD_SECONDS)
			if float(f.built) >= 1.0:
				war.say(int(f.side), "%s is up." % f.name, f.pos)
		_order(f)



func _order(f: Dictionary) -> void :
	if war.clock - float(f.sent) < SEND_GAP:
		return
	var coming: = 0.0
	var n: = 0
	for c in war.convoys:
		if int(c.to) == int(f.id):
			coming += float(c.load)
			n += 1
	var one: bool = one_lorry_on and CampaignVictory.onemap() and FrontReserve.of(war) != null
	if n >= (1 if one else EN_ROUTE):
		return
	if one and war.clock < float(f.get("lorry_home", - INF)):
		return

	if war.clock < float(f.get("sweep_until", - INF)):
		return
	var want: float = (BUILD_LOAD - float(f.delivered)) if float(f.built) < 1.0\
	else (ORDER_BELOW - float(f.stock))
	want -= coming


	var flow_run: bool = want <= 0.02 and FrontZones.flow_on and FrontZones.of(war) != null and float(f.built) >= 1.0\
	and not bool(f.get("flow", false))
	if want <= 0.02 and not flow_run:
		return
	var p: = fob(int(f.parent))
	if p.is_empty() or bool(p.cut) or float(p.built) < 1.0 or int(p.side) != int(f.side):
		return
	var load: = 0.0 if flow_run else minf(LOAD, want + (CAP - ORDER_BELOW))


	var fu = war._fuel_on()
	if fu != null and not fu.can_run(int(f.side), float(f.length)):
		fu.held[clampi(int(f.side), 0, 1)] += 1
		return
	if flow_run:
		pass
	elif int(p.kind) != Kind.MAIN:
		if float(p.stock) < load + 0.15:
			return
		p.stock = float(p.stock) - load
	else:


		var eco = war.system("economy")

		if eco != null and not eco.charge_load(int(f.side), load, int(f.get("force", -1)), true):
			return
	if fu != null:
		fu.pay_run(int(f.side), float(f.length))
	war.convoys.append({"side": int(f.side), "from": int(p.id), "to": int(f.id), 
		"route": f.route, "length": float(f.length), "d": 0.0, "load": load})
	f.sent = war.clock
	if one:
		f["lorry_home"] = war.clock + float(f.length) * 2.0 / LORRY_SPEED + LORRY_TURN




func move(dt: float) -> void :
	var rd = war._roads
	var amb = war.system("ambush")
	for k in range(war.convoys.size() - 1, -1, -1):
		var c: Dictionary = war.convoys[k]

		if bool(c.get("live", false)):
			continue
		var to: = fob(int(c.to))
		if to.is_empty() or bool(to.cut):

			var back: = fob(int(c.from))
			if not back.is_empty() and int(back.kind) != Kind.MAIN:
				back.stock = minf(CAP, float(back.stock) + float(c.load))
			war.convoys.remove_at(k)
			continue
		var step_m: = LORRY_SPEED * dt

		if rd != null and c.has("at"):
			step_m *= rd.pace_at(c.at)
		c.d = float(c.d) + step_m
		var at: = along(c)
		c["at"] = at


		c.erase("off_map")
		var risk: float = amb.risk(int(c.side), at, c.has("escort")) if amb != null\
		else (LOSS_PER_KM if _near_line(at, int(c.side), KILL_ZONE) else 0.0)
		if risk > 0.0 and war.rng.randf() < risk * step_m / 1000.0:
			lorry_lost(c)
			if amb != null:
				amb.hit_convoy(c, to, at)
			else:
				war.say(int(c.side), "A supply lorry bound for %s was hit on the road." % to.name, at)
			war.convoys.remove_at(k)
			continue
		if float(c.d) >= float(c.length):
			if float(to.built) < 1.0:
				to.delivered = float(to.delivered) + float(c.load)
			else:
				to.stock = minf(CAP, float(to.stock) + float(c.load))

			to["flow"] = true
			to["lorry_lost"] = false
			war.convoys.remove_at(k)





func lorry_lost(cv: Dictionary, at: = Vector2.INF) -> void :
	var side: = clampi(int(cv.get("side", 0)), 0, 1)
	lorries_lost[side] += 1
	war.worth_lost[side] = float(war.worth_lost[side]) + FRONT_WORTH.LORRY
	var to: = fob(int(cv.get("to", -1)))
	if not to.is_empty() and int(to.kind) != Kind.MAIN:
		to["flow"] = false
		to["lorry_lost"] = true

		var where: = at
		if where == Vector2.INF:
			where = (cv["at"] as Vector2) if cv.has("at") else ((along(cv) if cv.has("route") else (to.pos as Vector2)))
		to["lost_at"] = where
		to["lost_t"] = war.clock
		to["lost_n"] = int(to.get("lost_n", 0)) + 1





func road_risk(side: int, p: Vector2, escorted: = false) -> float:
	var amb = war.system("ambush")
	if amb != null:
		return amb.risk(side, p, escorted)
	return LOSS_PER_KM if _near_line(p, side, KILL_ZONE) else 0.0





static func along(c: Dictionary) -> Vector2:
	var r: PackedVector2Array = c.route
	if r.is_empty():
		return Vector2.ZERO
	var d: = float(c.d)
	var k: = int(c.get("k", 1))
	var kd: = float(c.get("kd", 0.0))
	if k < 1 or kd > d:
		k = 1
		kd = 0.0
	while k < r.size():
		var seg: = r[k].distance_to(r[k - 1])
		if d - kd <= seg:
			c["k"] = k
			c["kd"] = kd
			return r[k - 1].lerp(r[k], (d - kd) / maxf(seg, 0.001))
		kd += seg
		k += 1
	c["k"] = r.size() - 1
	c["kd"] = kd - r[r.size() - 1].distance_to(r[r.size() - 2]) if r.size() >= 2 else 0.0
	return r[r.size() - 1]




func _near_line(p: Vector2, side: int, r: float) -> bool:
	var mine: = war.own_at(p) * (1.0 if side == 0 else -1.0)
	if war.grand:
		if mine < - CampaignWar.OWN_T:
			return true
		var z: PackedInt32Array = _zone0 if side == 0 else _zone1
		if z.is_empty():
			return false
		var zi: = clampi(int(p.x / CampaignWar.CELL), 0, war.ccols - 1)
		var zj: = clampi(int(p.y / CampaignWar.CELL), 0, war.crows - 1)
		return float(z[zj * war.ccols + zi]) * CampaignWar.CELL < r
	if mine < 0.0:
		return true
	if _zone.is_empty():
		return false
	var i: = clampi(int(p.x / CampaignWar.CELL), 0, war.ccols - 1)
	var j: = clampi(int(p.y / CampaignWar.CELL), 0, war.crows - 1)
	return float(_zone[j * war.ccols + i]) * CampaignWar.CELL < r





func _zone_grid() -> void :
	if war.grand:
		_zone0 = _zone_side(0)
		_zone1 = _zone_side(1)
		return
	var nc: = war.ccols * war.crows
	if _zone.size() != nc:
		_zone.resize(nc)
	_zone.fill(ZONE_MAX)
	var queue: Array[int] = []
	for j in war.crows:
		for i in war.ccols:
			var k: = j * war.ccols + i
			var s: = signf(war.own[k])
			if (i + 1 < war.ccols and signf(war.own[k + 1]) != s)\
			or (j + 1 < war.crows and signf(war.own[k + war.ccols]) != s)\
			or (i > 0 and signf(war.own[k - 1]) != s)\
			or (j > 0 and signf(war.own[k - war.ccols]) != s):
				_zone[k] = 0
				queue.append(k)
	var h: = 0
	while h < queue.size():
		var k: int = queue[h]
		h += 1
		var d: = _zone[k] + 1
		if d >= ZONE_MAX:
			continue
		var i: = k % war.ccols
		var j: = k / war.ccols
		for n in [k - 1 if i > 0 else -1, k + 1 if i + 1 < war.ccols else -1, 
				k - war.ccols if j > 0 else -1, k + war.ccols if j + 1 < war.crows else -1]:
			if n >= 0 and _zone[n] > d:
				_zone[n] = d
				queue.append(n)




func _zone_side(side: int) -> PackedInt32Array:
	var nc: = war.ccols * war.crows
	var z: = PackedInt32Array()
	z.resize(nc)
	z.fill(ZONE_MAX)
	var sgn: = 1.0 if side == 0 else -1.0
	var t: = CampaignWar.OWN_T
	var queue: Array[int] = []
	for k in nc:
		if war.own[k] * sgn < - t:
			z[k] = 0
			queue.append(k)
	var h: = 0
	while h < queue.size():
		var k: int = queue[h]
		h += 1
		var d: = z[k] + 1
		if d >= ZONE_MAX:
			continue
		var i: = k % war.ccols
		var j: = k / war.ccols
		for n in [k - 1 if i > 0 else -1, k + 1 if i + 1 < war.ccols else -1, 
				k - war.ccols if j > 0 else -1, k + war.ccols if j + 1 < war.crows else -1]:
			if n >= 0 and z[n] > d:
				z[n] = d
				queue.append(n)
	return z





func to_line(p: Vector2, side: = -1) -> float:
	if war.grand:
		if side >= 0:
			return _to(p, war.line_pts_of(side))
		return minf(_to(p, war.line_pts_of(0)), _to(p, war.line_pts_of(1)))
	var best: = INF
	for k in range(0, war.line_pts.size() - 1, 2):
		var q: = Geometry2D.get_closest_point_to_segment(p, war.line_pts[k], war.line_pts[k + 1])
		best = minf(best, q.distance_to(p))
	return best


static func _to(p: Vector2, pts: PackedVector2Array) -> float:
	var best: = INF
	for k in range(0, pts.size() - 1, 2):
		best = minf(best, Geometry2D.get_closest_point_to_segment(p, pts[k], pts[k + 1]).distance_to(p))
	return best




func _overrun() -> void :


	if FrontZones.of(war) != null:
		return
	for k in range(war.fobs.size() - 1, -1, -1):
		var f: Dictionary = war.fobs[k]
		if int(f.kind) == Kind.MAIN:
			continue
		var mine: = war.own_at(f.pos) * (1.0 if int(f.side) == 0 else -1.0)
		if mine < -0.5:
			war.say(int(f.side), "%s has been overrun." % f.name, f.pos)
			_free_pen(f)
			war.fobs.remove_at(k)
			lost_n[clampi(int(f.side), 0, 1)] += 1




func trace_cuts() -> void :
	for f in war.fobs:
		if int(f.kind) == Kind.MAIN:
			continue
		var p: = fob(int(f.parent))
		if (p.is_empty() or int(p.side) != int(f.side) or (bool(p.cut) and int(p.kind) != Kind.MAIN))\
		and war.clock - float(f.get("linked", - INF)) > 60.0:
			_link(f)


	var was: = {}
	var road: = {}



	var fz: FrontZones = FrontZones.of(war) if FrontZones.road_men_on else null
	for f in war.fobs:
		if int(f.kind) == Kind.MAIN:
			continue
		was[int(f.id)] = bool(f.cut)
		road[int(f.id)] = fz.road_cut(f) if fz != null else _road_cut(f.route, int(f.side))
		f.cut = bool(road[int(f.id)])
	for _pass in 4:
		for f in war.fobs:
			if int(f.kind) == Kind.MAIN or bool(f.cut):
				continue
			var p: = fob(int(f.parent))
			if p.is_empty() or bool(p.cut) or int(p.side) != int(f.side):
				f.cut = true
	for f in war.fobs:
		if int(f.kind) == Kind.MAIN or bool(f.cut) == bool(was.get(int(f.id), false)):
			continue



		if float(f.built) < 1.0:
			continue
		if bool(f.cut):

			var on_road: Vector2 = f.get("cut_at", Vector2.INF) if fz != null and bool(f.get("road_cut", false))\
			else Vector2.INF
			if on_road != Vector2.INF:
				war.say(int(f.side), "%s is cut off: the enemy is on its road." % f.name, on_road)
			else:
				war.say(int(f.side), "%s is cut off." % f.name, f.pos)
		else:
			war.say(int(f.side), "The road to %s is open again." % f.name, f.pos)




func _road_cut(r: PackedVector2Array, side: int) -> bool:

	var rv = war.system("rivers")
	if rv != null and rv.route_cut(r):
		return true
	var sgn: = 1.0 if side == 0 else -1.0
	var stride: = CampaignWar.CELL * 0.8
	for k in range(1, r.size()):
		var a: = r[k - 1]
		var seg: = r[k].distance_to(a)
		var n: = maxi(1, int(ceil(seg / stride)))
		for i in n + 1:
			if war.own_at(a.lerp(r[k], float(i) / float(n))) * sgn < -0.35:
				return true
	return false






func resupply(dt: float) -> void :



	var standing: = [[], []]
	for f in war.fobs:
		if float(f.built) >= 1.0 and not bool(f.cut):
			standing[clampi(int(f.side), 0, 1)].append(f)
	for u in war.units:
		if u.live or u.empty() or u.ammo >= 1.0:
			continue
		var f: = {}
		var best_d: = REACH
		for o in standing[clampi(u.side, 0, 1)]:
			if int(o.kind) != Kind.MAIN and float(o.stock) < 0.05:
				continue
			var d0: float = u.pos.distance_to(o.pos)
			if d0 < best_d:
				best_d = d0
				f = o
		if f.is_empty():
			continue
		var d: = u.pos.distance_to(f.pos)
		var rate: = dt / 90.0 if d < BESIDE else dt / 900.0
		var take: = minf(rate, 1.0 - u.ammo)
		var have: = 1.0 if int(f.kind) == Kind.MAIN else minf(1.0, float(f.stock) * 4.0)
		u.ammo += take * have
		if int(f.kind) != Kind.MAIN:
			f.stock = maxf(0.0, float(f.stock) - take * 0.12)
		if u.order == CampaignUnit.Order.RESUPPLY and u.ammo >= 0.95:
			u.order = CampaignUnit.Order.HOLD
			u.goal = Vector2.INF




func open_near(side: int, p: Vector2, reach: = INF) -> Dictionary:
	var best: = {}
	var best_d: = reach
	for f in war.fobs:
		if int(f.side) != side or float(f.built) < 1.0 or bool(f.cut):
			continue
		if int(f.kind) != Kind.MAIN and float(f.stock) < 0.05:
			continue
		var d: float = p.distance_to(f.pos)
		if d < best_d:
			best_d = d
			best = f
	return best




func cover_of(side: int, p: Vector2) -> float:
	var best: = INF
	for f in war.fobs:
		if int(f.side) != side or bool(f.cut):
			continue
		best = minf(best, p.distance_to(f.pos))
	return best





const FOB_OWN_MIN: = 0.05
static var old_fob_ground: bool = UserArgs.args.has("--oldfobground")





func why_not_on_paint(side: int, at: Vector2, picture: Dictionary) -> String:
	var e: = front.extent()
	var rim: = 20.0 + front.map_margin()
	if at.x < rim or at.y < rim or at.x > e.x - rim or at.y > e.y - rim:
		return "off the front"
	if front.terraces != null and front.terraces.rock_near(at, 45.0):
		return "on the high ground"
	if site_check.is_valid():
		var w_site: String = site_check.call(side, at)
		if w_site != "":
			return w_site

	var zw: = FrontZones.why_not_on(picture, side, at)
	if zw != "":
		return zw
	var own: PackedFloat32Array = picture.get("own", PackedFloat32Array())
	var cols: = int(picture.get("cols", 0))
	var rows: = int(picture.get("rows", 0))
	if own.is_empty() or cols <= 0 or rows <= 0:
		return ""
	var k: int = clampi(int(at.y / CampaignWar.CELL), 0, rows - 1) * cols + clampi(int(at.x / CampaignWar.CELL), 0, cols - 1)


	if FRONT_HOLD.applies(war):
		if k < own.size() and own[k] * (1.0 if side == 0 else -1.0) < - CampaignWar.OWN_T:
			return "the enemy holds this ground"
	elif k < own.size() and own[k] * (1.0 if side == 0 else -1.0) < FOB_OWN_MIN:
		return "not your ground"


	if not Campaign.old_wire_said:
		for f in picture.get("fobs", []):
			if int(f.get("side", -1)) == side and f.get("pos") is Vector2 and (f.pos as Vector2).distance_to(at) < apart():
				return "too near %s" % String(f.get("name", "a base"))
	return ""


func why_not(side: int, at: Vector2, want_tier: = 0) -> String:
	var e: = front.extent()

	var rim: = 20.0 + front.map_margin()
	if at.x < rim or at.y < rim or at.x > e.x - rim or at.y > e.y - rim:
		return "off the front"

	if front.terraces != null and front.terraces.rock_near(at, 45.0):
		return "on the high ground"

	if site_check.is_valid():
		var w_site: String = site_check.call(side, at)
		if w_site != "":
			return w_site

	var fz: = FrontZones.of(war)
	if fz != null:
		var zw: = fz.why_not(side, at)
		if zw != "":
			return zw
	var sgn: = 1.0 if side == 0 else -1.0




	if FRONT_HOLD.applies(war) and war.hold_live():





		if war.rule_at(at) * sgn < - CampaignWar.OWN_T:
			return "the enemy holds this ground"
		if war.ai_buys(side) and war.own_at(at) * sgn < 0.3:
			return "not your ground"
	else:
		if war.own_at(at) * sgn < (0.3 if old_fob_ground or war.ai_buys(side) else FOB_OWN_MIN):
			return "not your ground"
		if _near_line(at, side, keep()):
			return "too near the enemy"
	for f in war.fobs:
		if int(f.side) == side and (f.pos as Vector2).distance_to(at) < apart():
			return "too near %s" % f.name
	if _parent_for(side, at, want_tier).is_empty():
		return "no FOB has room to feed it (%d supporting, %d off each)" % [support_limit(), front_limit()]
	return ""




func lose(f: Dictionary, why: String) -> void :
	_free_pen(f)
	war.fobs.erase(f)
	lost_n[clampi(int(f.side), 0, 1)] += 1
	war.say(int(f.side), why, f.pos)









func take_over(f: Dictionary, side: int) -> void :
	var was: = int(f.side)
	if was == side or int(f.kind) == Kind.MAIN or side < 0 or side > 1:
		return
	_free_pen(f)
	lost_n[clampi(was, 0, 1)] += 1
	for k in range(war.convoys.size() - 1, -1, -1):
		if int(war.convoys[k].to) == int(f.id) or int(war.convoys[k].from) == int(f.id):
			war.convoys.remove_at(k)
	f.side = side
	f.cut = false
	f.sent = - INF

	f["flow"] = false
	f["lorry_lost"] = false

	f.erase("force")
	f.erase("take_side")
	f.erase("take_k")
	_link(f)
	taken_n[clampi(side, 0, 1)] += 1
	war.say(side, "%s is ours, with what was in it." % f.name, f.pos)
	war.say(was, "%s has been taken." % f.name, f.pos)
	war.post("fob_taken", side, f.pos, {"id": int(f.id), "from": was})




func _free_pen(f: Dictionary) -> void :
	if war.system("prisoners") == null:
		return
	var n: = CampaignPow.free_at_fob(war, int(f.id), "Freed when %s fell" % String(f.name))
	for side in 2:
		if int(n[side]) > 0:
			war.say(side, "%d of ours freed at %s." % [int(n[side]), String(f.name)], f.pos)

			war.say(1 - side, "%d %s freed when %s fell." % [int(n[side]), "prisoner" if int(n[side]) == 1
				else "prisoners", String(f.name)], f.pos)
			war.post("freed", side, f.pos, {"n": int(n[side]), "fob": int(f.id)})













static var adopt_reach_on: bool = not UserArgs.args.has("--oldfobadopt")


func adopt(side: int, at: Vector2, stock: float) -> Dictionary:
	var reach: = apart() if adopt_reach_on else APART
	for f in war.fobs:
		if int(f.side) == side and (f.pos as Vector2).distance_to(at) < reach:
			if int(f.kind) != Kind.MAIN:
				f.stock = minf(CAP, float(f.stock) + stock)
			return f
	var f: = _new_fob(side, at, 1.0)
	f.stock = stock
	war.fobs.append(f)
	war.say(side, "%s is up, built in the battle." % f.name, at)
	return f





func adopt_view(side: int, at: Vector2, stock: float, id: int) -> Dictionary:
	var f: = _new_fob(side, at, 1.0, 0, id)
	f.stock = stock
	return f





func opening_place(side: int, at: Vector2) -> String:
	var why: = why_not(side, at)
	if why != "":
		return why
	var f: = _new_fob(side, at, 1.0)
	f.stock = CAP

	f["flow"] = true
	war.fobs.append(f)
	war.say(side, "%s is up." % f.name, at)
	return ""




func place(side: int, at: Vector2, want_tier: = 0) -> Dictionary:
	if why_not(side, at, want_tier) != "":
		return {}
	var f: = _new_fob(side, at, 0.0, want_tier)
	war.fobs.append(f)
	war.say(side, "%s: stores on their way up." % f.name, at)
	return f
