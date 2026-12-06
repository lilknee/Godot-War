class_name RtsIntel
extends RefCounted
























const CELL: = 16.0

const PACE_MAN: = 1.4
const PACE_HULL: = 5.0
const UNC_CAP: = 120.0

const FORGET: = 0.1

const PEAK_HALF: = 240.0

const STAMP_R_MAN: = 40.0
const STAMP_R_HULL: = 60.0








const POST_R: = 8.0
const POST_T: = 20.0
static var post_memory: = not UserArgs.args.has("--nopostmemory")

var cmd: RtsCommander = null
var game: Node = null
var net: SupplyNet = null


var _rec: = {}

var _peak: = {}

var _seen: = {}
var _n: = 0
var _half: = 0.0


func setup(c: RtsCommander) -> void :
	cmd = c
	game = c.game
	net = c.net
	var half: float = 400.0
	if game != null and game.get("arena") != null and game.arena != null:
		half = float(game.arena.get("half")) if game.arena.get("half") != null else 400.0
	_half = half
	_n = maxi(int(ceil(half * 2.0 / CELL)), 4)


func _now() -> float:
	return cmd._now()


static func half_life(kind: String) -> float:
	var s: = RtsSettings.i()
	match kind:
		"hull":
			return maxf(s.ai_hl_hulls, 1.0)
		"work":
			return maxf(s.ai_hl_static, 1.0)
		"post":
			return maxf(s.ai_hl_post, 1.0)
	return maxf(s.ai_hl_men, 1.0)


static func conf_of(r: Dictionary, now: float) -> float:
	var age: = maxf(now - float(r.t), 0.0)
	return pow(0.5, age / half_life(String(r.kind)))



func update(team: int) -> void :
	var pic: RtsPicture = cmd._pic(team)
	var now: = _now()
	var rec: Dictionary = _rec.get(team, {})
	for id in pic.contacts:
		var k: Dictionary = pic.contacts[id]
		var e = k.get("enemy")
		if e == null or not is_instance_valid(e) or e.dead:
			continue
		var r: Dictionary = rec.get(id, {})
		if r.is_empty() or float(r.t) < float(k.time):


			var t0: = float(k.time)
			var kind: = "man"
			if post_memory and not r.is_empty()\
			and (r.pos as Vector3).distance_to(k.pos) < POST_R:
				t0 = float(r.get("t0", r.t))
				if float(k.time) - t0 >= POST_T:
					kind = "post"
			rec[id] = {"role": RtsEstimator.role_of_class(int(e.cls.kind)), "pos": k.pos, 
				"t": float(k.time), "t0": t0, "kind": kind}
	for id in pic.hulls:
		var h: Dictionary = pic.hulls[id]
		var r2: Dictionary = rec.get(id, {})
		if r2.is_empty() or float(r2.t) < float(h. when ):
			rec[id] = {"role": RtsEstimator.role_of_hull(int(h.kind)), "pos": h.at, 
				"t": float(h. when ), "kind": "hull"}
	for id in pic.works:
		var w: Dictionary = pic.works[id]
		if int(w.get("team", -1)) == team:
			continue
		rec[id] = {"role": RtsEstimator.Role.MG, "pos": w.at, 
			"t": float(w.get("when", now)), "kind": "work"}

	var peak: Dictionary = _peak.get(team, {})
	var live: = {}
	for id in rec.keys():
		var r3: Dictionary = rec[id]
		var o = instance_from_id(int(id))
		if o == null or not is_instance_valid(o):
			rec.erase(id)
			continue

		var dd = o.get("dead")
		if dd != null and bool(dd):
			rec.erase(id)
			continue



		if String(r3.kind) == "post" and staleness(team, r3.pos) + 8.0 < now - float(r3.t):
			r3.kind = "man"
		var c: = conf_of(r3, now)
		if c < FORGET * 0.25:
			rec.erase(id)
			continue
		if String(r3.kind) != "work":
			live[int(r3.role)] = float(live.get(int(r3.role), 0.0)) + 1.0
	for role in live:
		var pk: Dictionary = peak.get(role, {"n": 0.0, "t": now})
		var dec: float = float(pk.n) * pow(0.5, (now - float(pk.t)) / PEAK_HALF)
		if float(live[role]) >= dec:
			peak[role] = {"n": float(live[role]), "t": now}
	_rec[team] = rec
	_peak[team] = peak
	_stamp(team, now)


func _stamp(team: int, now: float) -> void :
	var g: PackedFloat32Array = _seen.get(team, PackedFloat32Array())
	if g.size() != _n * _n:
		g.resize(_n * _n)
		g.fill(-1.0)
	for s in game.soldiers:


		if s.team != team or s.dead or s.downed or s.surrendered:
			continue
		_stamp_at(g, s.global_position, STAMP_R_MAN, now)
	for v in game.vehicles:
		if is_instance_valid(v) and v.team == team and not v.dead:
			_stamp_at(g, v.global_position, STAMP_R_HULL, now)
	_seen[team] = g


func _stamp_at(g: PackedFloat32Array, at: Vector3, r: float, now: float) -> void :
	var cx: = int(floor((at.x + _half) / CELL))
	var cz: = int(floor((at.z + _half) / CELL))
	var k: = int(ceil(r / CELL))
	for dz in range( - k, k + 1):
		var z: = cz + dz
		if z < 0 or z >= _n:
			continue
		for dx in range( - k, k + 1):
			var x: = cx + dx
			if x < 0 or x >= _n:
				continue
			g[z * _n + x] = now



func staleness(team: int, at: Vector3) -> float:

	if GeneralSight.on:
		return 0.0
	var g: PackedFloat32Array = _seen.get(team, PackedFloat32Array())
	if g.is_empty():
		return INF
	var cx: = clampi(int(floor((at.x + _half) / CELL)), 0, _n - 1)
	var cz: = clampi(int(floor((at.z + _half) / CELL)), 0, _n - 1)
	var t: = g[cz * _n + cx]
	return INF if t < 0.0 else _now() - t






func near(team: int, at: Vector3, r: float) -> Dictionary:
	var rec: Dictionary = _rec.get(team, {})
	var now: = _now()
	var mix: = {}
	var csum: = 0.0
	var n: = 0
	var works: = 0.0
	for id in rec:
		var e: Dictionary = rec[id]
		var c: = conf_of(e, now)
		if c < FORGET:
			continue
		var age: = now - float(e.t)
		var pace: = PACE_HULL if String(e.kind) == "hull" else (0.0 if String(e.kind) == "work"
			else (PACE_MAN * 0.3 if String(e.kind) == "post" else PACE_MAN))
		var u: = minf(age * pace, UNC_CAP)
		var d: float = (e.pos as Vector3).distance_to(at)
		var w: = 0.0
		if d <= r:
			w = 1.0
		elif u > 1.0 and d <= r + u:
			w = clampf((r + u - d) / u, 0.0, 1.0) * 0.6
		if w <= 0.0:
			continue
		if String(e.kind) == "work":
			works += c
			RtsEstimator.add(mix, int(e.role), c * w)
		else:
			RtsEstimator.add(mix, int(e.role), c * w * _dug_k(e.pos as Vector3))
		csum += c
		n += 1
	var mean: = csum / float(n) if n > 0 else 0.0
	var s: = RtsSettings.i()
	var fort: = minf(works * 0.6 + float(cmd._known_line_near(team, at, 40.0)) * 0.05, 3.0)

	var seen: = staleness(team, at)
	var fresh: = 0.0 if is_inf(seen) else pow(0.5, seen / half_life("man"))
	var known: = maxf(mean if n > 0 else 0.0, fresh)
	var unc: float = s.ai_fog_weight * (1.0 - known)
	if is_inf(seen) and n == 0:
		unc += s.ai_unscouted
	return {"mix": mix, "conf": known, "n": n, "fort": fort, "unc": unc}







const DUG_MAN: = 1.45
static var dug_on: = not UserArgs.args.has("--oldtrenchodds")


func _dug_k(p: Vector3) -> float:
	if not dug_on or game == null or game.trench == null:
		return 1.0
	if p.y > -0.5 or p.y < TunnelNet.BELOW_Y or not game.trench.contains_point(p):
		return 1.0
	return DUG_MAN




func mix_all(team: int, of: = -1) -> Dictionary:
	var now: = _now()
	var out: = {}
	var rec: Dictionary = _rec.get(team, {})
	for id in rec:
		var e: Dictionary = rec[id]
		if String(e.kind) == "work":
			continue


		if of >= 0:
			var o = instance_from_id(int(id))
			if o == null or not is_instance_valid(o):
				continue
			var tm = o.get("team")
			if tm == null or int(tm) != of:
				continue
		var c: = conf_of(e, now)
		if c >= FORGET:
			RtsEstimator.add(out, int(e.role), c)

	if of >= 0:
		return out
	var peak: Dictionary = _peak.get(team, {})
	for role in peak:
		var pk: Dictionary = peak[role]
		var dec: float = float(pk.n) * pow(0.5, (now - float(pk.t)) / PEAK_HALF)
		if dec > float(out.get(role, 0.0)):
			out[role] = dec
	return out








func hulls_near(team: int, path: PackedVector3Array, r: float, min_conf: float, 
		roles: Array) -> Dictionary:
	var rec: Dictionary = _rec.get(team, {})
	var now: = _now()
	var n: = 0
	var best: = Vector3.INF
	var best_d: = INF
	for id in rec:
		var e: Dictionary = rec[id]
		if String(e.kind) != "hull" or not roles.has(int(e.role)):
			continue
		if conf_of(e, now) < min_conf:
			continue
		var p: Vector3 = e.pos
		var d: = _path_dist(p, path)
		if d <= r:
			n += 1
			if d < best_d:
				best_d = d
				best = p
	return {"n": n, "at": best}



static func _path_dist(p: Vector3, path: PackedVector3Array) -> float:
	if path.is_empty():
		return INF
	var q: = Vector2(p.x, p.z)
	if path.size() == 1:
		return q.distance_to(Vector2(path[0].x, path[0].z))
	var best: = INF
	for i in path.size() - 1:
		var a: = Vector2(path[i].x, path[i].z)
		var b: = Vector2(path[i + 1].x, path[i + 1].z)
		var ab: = b - a
		var t: = 0.0
		if ab.length_squared() > 0.0001:
			t = clampf((q - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		best = minf(best, q.distance_to(a + ab * t))
	return best



func believed(team: int, roles: Array) -> float:
	var m: = mix_all(team)
	var n: = 0.0
	for r in roles:
		n += float(m.get(r, 0.0))
	return n






func knot(team: int, roles: Array, r: float) -> Dictionary:
	var rec: Dictionary = _rec.get(team, {})
	var now: = _now()
	var pts: Array = []
	for id in rec:
		var e: Dictionary = rec[id]
		if not (int(e.role) in roles) or String(e.kind) == "work" or conf_of(e, now) < FORGET:
			continue
		pts.append(e.pos as Vector3)
	var best_n: = 0
	var best: = Vector3.INF
	var r2: = r * r
	for a: Vector3 in pts:
		var n: = 0
		var sum: = Vector3.ZERO
		for b: Vector3 in pts:
			if a.distance_squared_to(b) <= r2:
				n += 1
				sum += b
		if n > best_n:
			best_n = n
			best = sum / float(n)
	return {"at": best, "n": best_n}


func records(team: int) -> int:
	return (_rec.get(team, {}) as Dictionary).size()


func summary(team: int) -> String:
	var posts: = 0
	for id in _rec.get(team, {}):
		if String(_rec[team][id].kind) == "post":
			posts += 1
	return "%d rec%s, believe %s" % [records(team), 
		(" (%d posts)" % posts) if posts > 0 else "", RtsEstimator.describe(mix_all(team))]
