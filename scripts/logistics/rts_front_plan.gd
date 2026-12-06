class_name RtsFrontPlan
extends RefCounted







































































static var on: bool = not UserArgs.args.has("--oldfrontplan")



const MID_LEAN: = 0.2

const COVER_NEAR: = 0.55
const COVER_FAR: = 0.9
const W_COVER: = 1.3

const AHEAD_SLACK: = 0.1
const W_AHEAD: = 2.5
const BAND_NEAR: = 0.35
const W_CLOSE: = 1.5
const BAND_IDEAL: = 0.5
const BAND_FAR: = 0.95
const W_DEEP: = 2.0


const W_SIDE: = 0.6
const SIDE_SOFT: = 0.4
const W_SIDE_FAR: = 2.0
const FLANK: = 0.8
const W_LANE: = 2.0





const W_BAND: = 0.5
const BAND_SIDE: = 0.5
const W_FORE: = 1.5

const RIM: = 45.0
const RIM_HALF: = 0.18
const W_RIM: = 2.5
const RIM_HARD: = 24.0

const FLAG_KEEP: = 12.0



const POST_BACK: = 14.0
const SHOULDER: = 0.17
const FLANK_POST: = 0.42

const VIEW_MIN: = 9.0
const VIEW_FLOOR: = 7.0

const VIEW_BEARINGS: Array[float] = [-0.9, -0.6, -0.3, 0.0, 0.3, 0.6, 0.9]
const VIEW_STEPS: Array[float] = [45.0, 80.0, 115.0]


const POST_TESTS: = 24
const POST_ENOUGH: = 3
const VIEW_GOOD: = 14.0

const CHAIN_GAP: = 40.0

const POST_AHEAD: = 10.0
const POST_RIM: = 30.0



const POST_SPREAD: Array[float] = [0.0, 0.08, -0.08, 0.17, -0.17, 0.27, -0.27, 0.36, -0.36]
const POST_BACK_STEPS: Array[float] = [0.0, 14.0, 28.0, 42.0, 56.0, 70.0]

const SEE_R: = 60.0



const FAIL_HOLD_MS: = 40000
const WATCH_R: = 0.25

static var _failed: = {}

static var _last_site: = Vector3.INF
static var _last_front: = Vector2.ZERO






static var give_up_on: bool = not UserArgs.args.has("--oldsitegiveup")
const GIVE_UP_S: = 150.0

static var _works: = {}
static var given_up_n: = 0








static var coming_on: bool = not UserArgs.args.has("--oldsitecoming")
const COMING_GAIN: = 3.0
const COMING_S: = 25.0

static var _coming: = {}
static var comings_n: = 0


static func _crew_coming(cmd, team: int, f) -> bool:
	var at: Vector3 = f.global_position
	var d: = INF
	var war = cmd.get("war")
	if war != null:
		var sq = war.pad_crew_of(f)
		if sq != null:
			for m in sq.alive():
				if m.body != null:
					d = minf(d, Vector2(m.body.global_position.x - at.x, m.body.global_position.z - at.z).length())
	for v in cmd.game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and v.digger != null and v.digger.key == f.site_cell:
			d = minf(d, Vector2(v.global_position.x - at.x, v.global_position.z - at.z).length())
	if d == INF:
		return false
	var id: int = f.get_instance_id()
	var now: float = cmd._now()
	var rec: Array = _coming.get(id, [])
	if rec.is_empty() or d < float(rec[0]) - COMING_GAIN:
		_coming[id] = [d, now]
		comings_n += 1
		return true
	return now - float(rec[1]) < COMING_S


static var sited_n: = 0
static var posts_n: = 0
static var blind_n: = 0
static var chained_n: = 0


static func reset() -> void :
	sited_n = 0
	posts_n = 0
	blind_n = 0
	chained_n = 0
	given_up_n = 0
	waited_n = 0
	_failed.clear()
	_works.clear()
	_full.clear()
	_last_site = Vector3.INF






static func frame(g: Node, net, team: int, force: = false) -> Dictionary:
	if ( not on and not force) or g == null or net == null or not is_instance_valid(g):
		return {}
	var arena = g.get("arena")
	var cfg = g.get("cfg")
	var pts = net.get("points")
	if arena == null or cfg == null or pts == null or not is_instance_valid(pts):
		return {}
	var others: Array = []
	for t in cfg.teams:
		if int(t) != team and not ThreeSides.is_out(int(t)):
			others.append(int(t))
	if others.size() != 1:
		return {}
	var gate: = _gate(g, net, team)
	var away: = _gate(g, net, others[0])
	var u: = Vector3(away.x - gate.x, 0.0, away.z - gate.z)
	if u.length_squared() < 400.0:
		return {}
	u = u.normalized()
	var s: = Vector3(u.z, 0.0, - u.x)

	var s0: = gate
	var s1: = away
	if arena.spawns.size() > maxi(team, others[0]):
		s0 = arena.spawns[team]
		s1 = arena.spawns[others[0]]
	var flags: Array = []
	for p in pts.points:
		var at: = Vector3(p.at.x, 0.0, p.at.z)
		var d0: = Vector2(at.x - s0.x, at.z - s0.z).length()
		var d1: = Vector2(at.x - s1.x, at.z - s1.z).length()
		if absf(d0 - d1) / maxf(d0 + d1, 1.0) > MID_LEAN:
			continue
		var rel: = at - gate
		flags.append({"at": at, "lat": rel.dot(s), "dep": rel.dot(u), "letter": String(p.letter)})
	if flags.size() < 2:
		return {}
	flags.sort_custom( func(a, b) -> bool: return float(a.lat) < float(b.lat))
	var sp: float = maxf(float(net.min_spacing()), 40.0)
	var fr: = {"team": team, "gate": gate, "away": away, "u": u, "s": s, "flags": flags, "sp": sp, 
		"half": float(arena.half), "lat_lo": float(flags[0].lat), "lat_hi": float(flags[flags.size() - 1].lat)}
	fr["k"] = _pack(fr)
	return fr





const K_SP: = 0
const K_HALF: = 1
const K_GX: = 2
const K_GZ: = 3
const K_UX: = 4
const K_UZ: = 5
const K_SX: = 6
const K_SZ: = 7
const K_LO: = 8
const K_HI: = 9
const K_N: = 10
const K_FLAGS: = 11
const K_FLAG: = 5


static func _pack(fr: Dictionary) -> PackedFloat32Array:
	var k: = PackedFloat32Array()
	var g: Vector3 = fr.gate
	var u: Vector3 = fr.u
	var s: Vector3 = fr.s
	var fl: Array = fr.flags
	for v: float in [float(fr.sp), float(fr.half), g.x, g.z, u.x, u.z, s.x, s.z, float(fr.lat_lo), float(fr.lat_hi), 
			float(fl.size())]:
		k.append(v)
	for f: Dictionary in fl:
		var a: Vector3 = f.at
		k.append(a.x)
		k.append(a.z)
		k.append(float(f.lat))
		k.append(float(f.dep))
		k.append(0.0)
	return k



static func _line_k(k: PackedFloat32Array, lat: float) -> float:
	var n: = int(k[K_N])
	var b0: = K_FLAGS
	if lat <= k[b0 + 2]:
		return k[b0 + 3]
	for i in range(1, n):
		var a: = K_FLAGS + (i - 1) * K_FLAG
		var b: = K_FLAGS + i * K_FLAG
		if lat <= k[b + 2]:
			return lerpf(k[a + 3], k[b + 3], (lat - k[a + 2]) / maxf(k[b + 2] - k[a + 2], 0.01))
	return k[K_FLAGS + (n - 1) * K_FLAG + 3]



static func _gate(g: Node, net, team: int) -> Vector3:
	if net != null and team < net.gates.size() and net.gates[team] != Vector3.INF:
		var v: Vector3 = net.gates[team]
		return Vector3(v.x, 0.0, v.z)
	var arena = g.get("arena")
	if arena != null and team < arena.spawns.size():
		var w: Vector3 = arena.spawns[team]
		return Vector3(w.x, 0.0, w.z)
	return Vector3.ZERO



static func line_dep(fr: Dictionary, lat: float) -> float:
	var fl: Array = fr.flags
	if lat <= float(fl[0].lat):
		return float(fl[0].dep)
	for i in range(1, fl.size()):
		var a: Dictionary = fl[i - 1]
		var b: Dictionary = fl[i]
		if lat <= float(b.lat):
			var w: = (lat - float(a.lat)) / maxf(float(b.lat) - float(a.lat), 0.01)
			return lerpf(float(a.dep), float(b.dep), w)
	return float(fl[fl.size() - 1].dep)


static func lat_of(fr: Dictionary, at: Vector3) -> float:
	return (Vector3(at.x, 0.0, at.z) - (fr.gate as Vector3)).dot(fr.s as Vector3)


static func dep_of(fr: Dictionary, at: Vector3) -> float:
	return (Vector3(at.x, 0.0, at.z) - (fr.gate as Vector3)).dot(fr.u as Vector3)



static func behind(fr: Dictionary, at: Vector3) -> float:
	return line_dep(fr, lat_of(fr, at)) - dep_of(fr, at)




static func cover(fr: Dictionary, at: Vector3, flag: Dictionary) -> float:
	var f: Vector3 = flag.at
	var sp: float = fr.sp
	var rel: = Vector3(at.x - f.x, 0.0, at.z - f.z)
	if rel.dot(fr.u as Vector3) > AHEAD_SLACK * sp:
		return 0.0
	var d: = rel.length()
	return clampf((COVER_FAR * sp - d) / ((COVER_FAR - COVER_NEAR) * sp), 0.0, 1.0)



static func edge(fr: Dictionary, at: Vector3) -> float:
	return float(fr.half) - maxf(absf(at.x), absf(at.z))



static func past_flanks(fr: Dictionary, at: Vector3) -> float:
	var lat: = lat_of(fr, at)
	return maxf(float(fr.lat_lo) - lat, lat - float(fr.lat_hi))






static func scan(cmd, team: int, but: Fob = null) -> Dictionary:
	if cmd == null:
		return {}
	var g: Node = cmd.game
	var net = cmd.net
	var fr: = frame(g, net, team)
	if fr.is_empty():
		return {}
	var mine: Array = []
	for f in net.fobs:
		if not is_instance_valid(f) or f == but or f.team != team or f.hp <= 0.0 or f.post:
			continue
		mine.append(Vector3(f.global_position.x, 0.0, f.global_position.z))
	if cmd.has_method("stake_point"):
		var sp_at: Vector3 = cmd.stake_point(team)
		if sp_at != Vector3.INF:
			mine.append(Vector3(sp_at.x, 0.0, sp_at.z))
	var have: = PackedFloat32Array()
	var k: PackedFloat32Array = fr.k
	var i: = 0
	for fl: Dictionary in fr.flags:
		var best: = 0.0
		for b: Vector3 in mine:
			best = maxf(best, cover(fr, b, fl))
		have.append(best)
		k[K_FLAGS + i * K_FLAG + 4] = best
		i += 1
	fr["have"] = have
	fr["k"] = k
	fr["bg"] = _built_grid(g)
	fr["wn"] = _water(g, net)
	return fr






static func _water(g: Node, net):
	if net == null or net.get("river") == null or g == null or g.get("arena") == null:
		return null
	var wn = g.arena.get("water")
	if wn == null or not wn.has_method("has_water") or not bool(wn.has_water()):
		return null
	return wn







const BG_CELL: = 6.0



static var _bg_of: = 0
static var _bg_standing: = -1
static var _bg: = {}


static func _built_grid(g: Node) -> Dictionary:
	var arena = g.get("arena") if g != null else null
	if arena == null:
		return {}
	var standing: = 0
	for b in arena.buildings:
		if b != null and not bool(b.fallen):
			standing += 1
	var aid: int = (arena as Object).get_instance_id()
	if aid == _bg_of and standing == _bg_standing and not _bg.is_empty():
		return _bg
	_bg_of = aid
	_bg_standing = standing
	_bg = _make_grid(arena)
	return _bg


static func _make_grid(arena) -> Dictionary:
	var half: float = float(arena.half)
	var n: = maxi(int(ceil(half * 2.0 / BG_CELL)), 1)
	var grid: = PackedByteArray()
	grid.resize(n * n)
	var fh: = Fob.foot_half(false) + 1.0
	for b in arena.buildings:
		if b == null or bool(b.fallen):
			continue
		var r: Rect2 = (b.rect as Rect2).grow(fh)
		var i0: = clampi(int(floor((r.position.x + half) / BG_CELL)), 0, n - 1)
		var i1: = clampi(int(floor((r.end.x + half) / BG_CELL)), 0, n - 1)
		var j0: = clampi(int(floor((r.position.y + half) / BG_CELL)), 0, n - 1)
		var j1: = clampi(int(floor((r.end.y + half) / BG_CELL)), 0, n - 1)
		for j in range(j0, j1 + 1):
			for i in range(i0, i1 + 1):
				grid[j * n + i] = 1
	return {"n": n, "half": half, "grid": grid}




static func legal(pl: Dictionary, at: Vector3) -> bool:
	if pl.is_empty():
		return true
	var bg: Dictionary = pl.get("bg", {})
	if not bg.is_empty():
		var n: int = bg.n
		var h: float = bg.half
		var i: = clampi(int(floor((at.x + h) / BG_CELL)), 0, n - 1)
		var j: = clampi(int(floor((at.z + h) / BG_CELL)), 0, n - 1)
		if (bg.grid as PackedByteArray)[j * n + i] == 1:
			return false
	var k: PackedFloat32Array = pl.k
	var keep: = FLAG_KEEP + Fob.PAD * 0.5
	var keep2: = keep * keep
	var n: = int(k[K_N])
	for i in n:
		var b: = K_FLAGS + i * K_FLAG
		var dx: = at.x - k[b]
		var dz: = at.z - k[b + 1]
		if dx * dx + dz * dz < keep2:
			return false
	if k[K_HALF] - maxf(absf(at.x), absf(at.z)) < RIM_HARD:
		var gx: = at.x - k[K_GX]
		var gz: = at.z - k[K_GZ]
		if gx * gx + gz * gz > k[K_SP] * k[K_SP]:
			return false
	var wn = pl.get("wn")
	if wn != null:
		var fh: = Fob.foot_half(false)
		if not bool(wn.rect_dry(Rect2(Vector2(at.x - fh, at.z - fh), Vector2(fh * 2.0, fh * 2.0)), 0.0)):
			return false
	return true






static func house_ok(pl: Dictionary, chosen: Vector3, at: Vector3) -> bool:
	if pl.is_empty():
		return true
	if not legal(pl, at):
		return false
	var near_at: = INF
	var near_ch: = INF
	for fl: Dictionary in pl.flags:
		var f: Vector3 = fl.at
		near_at = minf(near_at, Vector2(at.x - f.x, at.z - f.z).length())
		near_ch = minf(near_ch, Vector2(chosen.x - f.x, chosen.z - f.z).length())
	return not (near_at < BAND_NEAR * float(pl.sp) and near_at < near_ch - 5.0)



static func band_point(pl: Dictionary, at: Vector3) -> Vector3:
	var k: PackedFloat32Array = pl.k
	var rx: = at.x - k[K_GX]
	var rz: = at.z - k[K_GZ]
	var lat: = rx * k[K_SX] + rz * k[K_SZ]
	var d: = _line_k(k, lat) - BAND_IDEAL * k[K_SP]
	return Vector3(k[K_GX] + k[K_SX] * lat + k[K_UX] * d, 0.0, k[K_GZ] + k[K_SZ] * lat + k[K_UZ] * d)



static func site_term(pl: Dictionary, at: Vector3) -> float:
	if pl.is_empty():
		return 0.0
	var k: PackedFloat32Array = pl.k
	var sp: = k[K_SP]
	var ux: = k[K_UX]
	var uz: = k[K_UZ]
	var rx: = at.x - k[K_GX]
	var rz: = at.z - k[K_GZ]
	var lat: = rx * k[K_SX] + rz * k[K_SZ]
	var dep: = rx * ux + rz * uz
	var cf: = COVER_FAR * sp
	var cw: = (COVER_FAR - COVER_NEAR) * sp
	var slack: = AHEAD_SLACK * sp
	var gain: = 0.0
	var near2: = INF
	var n: = int(k[K_N])
	for i in n:
		var b: = K_FLAGS + i * K_FLAG
		var dx: = at.x - k[b]
		var dz: = at.z - k[b + 1]
		var d2: = dx * dx + dz * dz
		near2 = minf(near2, d2)
		if dx * ux + dz * uz > slack:
			continue
		var c: = clampf((cf - sqrt(d2)) / cw, 0.0, 1.0)
		gain += maxf(c - k[b + 4], 0.0)
	var t: = gain * W_COVER
	var bh: = _line_k(k, lat) - dep
	if bh < - slack:
		t -= W_AHEAD * ( - bh - slack) / sp
	elif bh > BAND_FAR * sp:
		t -= W_DEEP * (bh - BAND_FAR * sp) / sp
	if bh < BAND_NEAR * sp:
		t -= W_FORE * (BAND_NEAR * sp - maxf(bh, - slack)) / sp
	var near: = sqrt(near2)
	if near < BAND_NEAR * sp:
		t -= W_CLOSE * (1.0 - near / (BAND_NEAR * sp))
	var past: = maxf(k[K_LO] - lat, lat - k[K_HI])
	if past > 0.0:
		t -= W_SIDE * past / sp
		if past > SIDE_SOFT * sp:
			t -= W_SIDE_FAR * (past - SIDE_SOFT * sp) / sp
		if past > FLANK * sp:
			t -= W_LANE * (past - FLANK * sp) / sp
	if bh >= BAND_NEAR * sp and bh <= BAND_FAR * sp and past <= BAND_SIDE * sp:
		t += W_BAND
	var rim: = maxf(RIM, RIM_HALF * k[K_HALF])
	var e: = k[K_HALF] - maxf(absf(at.x), absf(at.z))
	if e < rim:
		var gx: = at.x - k[K_GX]
		var gz: = at.z - k[K_GZ]
		if gx * gx + gz * gz > sp * sp:
			t -= W_RIM * (1.0 - maxf(e, 0.0) / rim)
	return t






static func rim_pack(cmd, team: int) -> Dictionary:
	if not on or cmd == null or cmd.net == null or cmd.game == null or cmd.game.get("arena") == null:
		return {}
	var g: Node = cmd.game
	var gate: = _gate(g, cmd.net, team)
	var k: = PackedFloat32Array()
	for v: float in [maxf(float(cmd.net.min_spacing()), 40.0), float(g.arena.half), gate.x, gate.z, 0.0, 1.0, 1.0, 0.0, 
			0.0, 0.0, 0.0]:
		k.append(v)
	return {"k": k, "bg": _built_grid(g), "wn": _water(g, cmd.net)}



static func rim_term(pl: Dictionary, at: Vector3) -> float:
	if pl.is_empty():
		return 0.0
	var k: PackedFloat32Array = pl.k
	var sp: = k[K_SP]
	var rim: = maxf(RIM, RIM_HALF * k[K_HALF])
	var e: = k[K_HALF] - maxf(absf(at.x), absf(at.z))
	if e >= rim:
		return 0.0
	var gx: = at.x - k[K_GX]
	var gz: = at.z - k[K_GZ]
	if gx * gx + gz * gz <= sp * sp:
		return 0.0
	return - W_RIM * (1.0 - maxf(e, 0.0) / rim)





static func stands(g: Node, net, team: int) -> bool:
	return not frame(g, net, team).is_empty()



static func forward(g: Node, net, team: int) -> Vector3:
	var fr: = frame(g, net, team)
	return fr.u if not fr.is_empty() else Vector3.ZERO



static func _bases(net, team: int) -> Array:
	var out: Array = []
	for f in net.fobs:
		if not is_instance_valid(f) or f.team != team or f.hp <= 0.0 or f.post or f.og or f.invulnerable:
			continue
		out.append(f)
	return out







static func marks(g: Node, net, team: int, f: Fob) -> Array:
	var fr: = frame(g, net, team)
	if fr.is_empty() or f == null or not is_instance_valid(f):
		return []
	var sp: float = fr.sp
	var u: Vector3 = fr.u
	var s: Vector3 = fr.s
	var bases: = _bases(net, team)
	if not bases.has(f):
		bases.append(f)
	var fp: = Vector3(f.global_position.x, 0.0, f.global_position.z)

	var kept: Array = []
	for fl: Dictionary in fr.flags:
		var best: Fob = null
		var best_c: = 0.12
		var best_d: = INF
		for b: Fob in bases:
			var bp: = Vector3(b.global_position.x, 0.0, b.global_position.z)
			var c: = cover(fr, bp, fl)
			var d: = bp.distance_to(fl.at as Vector3)
			if c > best_c + 0.001 or (best != null and absf(c - best_c) <= 0.001 and d < best_d):
				best = b
				best_c = c
				best_d = d
		if best == f:
			kept.append(fl)
	kept.sort_custom( func(a, b) -> bool:
		return fp.distance_to(a.at as Vector3) < fp.distance_to(b.at as Vector3))
	var mid: = (float(fr.lat_lo) + float(fr.lat_hi)) * 0.5
	var f_lat: = lat_of(fr, fp)

	var out_side: = 1.0 if f_lat > mid else -1.0
	var outer: = true
	for b: Fob in bases:
		if b == f:
			continue
		if (lat_of(fr, b.global_position) - f_lat) * out_side > 0.0:
			outer = false
	var out: Array = []
	if kept.is_empty():
		var go: = clampf(behind(fr, fp) - 20.0, 50.0, 95.0)
		for side: float in [1.0, -1.0]:
			out.append({"mark": fp + u * go + s * (side * 30.0), "look": u, "flag": Vector3.INF, "kind": "DEPTH"})
		return out
	var outer_flag: Vector3 = (kept[0] as Dictionary).at
	for fl: Dictionary in kept:
		if (lat_of(fr, fl.at) - lat_of(fr, outer_flag)) * out_side > 0.0:
			outer_flag = fl.at
	var flank: = {"mark": outer_flag - u * POST_BACK + s * (out_side * FLANK_POST * sp), 
		"look": (u + s * (out_side * 0.35)).normalized(), "flag": outer_flag, "kind": "FLANK"}
	if kept.size() >= 2:
		var a0: Vector3 = (kept[0] as Dictionary).at
		var a1: Vector3 = (kept[1] as Dictionary).at
		out.append({"mark": a0 - u * POST_BACK, "look": u, "flag": a0, "kind": "FLAG"})
		out.append({"mark": a1 - u * POST_BACK, "look": u, "flag": a1, "kind": "FLAG"})
		if outer:
			out.append(flank)
		out.append({"mark": (a0 + a1) * 0.5 - u * (POST_BACK + 10.0), "look": u, "flag": Vector3.INF, "kind": "LINE"})
		for a: Vector3 in [a0, a1]:
			for side: float in [1.0, -1.0]:
				out.append({"mark": a - u * POST_BACK + s * (side * SHOULDER * sp), "look": u, "flag": a, "kind": "SHOULDER"})
		return out
	var a: Vector3 = (kept[0] as Dictionary).at


	var inward: = - out_side
	out.append({"mark": a - u * POST_BACK + s * (inward * SHOULDER * sp), "look": u, "flag": a, "kind": "SHOULDER"})
	if outer:
		out.append(flank)
	else:
		out.append({"mark": a - u * POST_BACK - s * (inward * SHOULDER * sp), "look": u, "flag": a, "kind": "SHOULDER"})
	out.append({"mark": a - u * POST_BACK, "look": u, "flag": a, "kind": "FLAG"})
	var go2: = clampf(behind(fr, fp) - 20.0, 50.0, 95.0)
	out.append({"mark": fp + u * go2, "look": u, "flag": Vector3.INF, "kind": "DEPTH"})
	return out




static func post_site(g: Node, net, team: int, f: Fob) -> Vector3:
	var ms: = marks(g, net, team, f)
	if ms.is_empty():
		return Vector3.INF
	var fr: = frame(g, net, team)
	var held: = _held(g, team)
	var fp: = Vector3(f.global_position.x, 0.0, f.global_position.z)
	var now: = SimClock.ms()
	for m: Dictionary in ms:
		if _watched(m, held, float(fr.sp)):
			continue
		var key: = _key(f, m)
		if now - int(_failed.get(key, -1000000)) < FAIL_HOLD_MS:
			continue
		var at: = _post_spot(g, net, team, fr, f, fp, m)
		if at != Vector3.INF:
			sited_n += 1
			return at
		_failed[key] = now
	return Vector3.INF



static func _held(g: Node, team: int) -> Array:
	var held: Array = []
	for o in Outpost.live:
		if o == null or o.game != g or o.team != team or o.ruin:
			continue
		held.append(Vector3(o.centre.x, 0.0, o.centre.z))
	return held



static func _watched(m: Dictionary, held: Array, sp: float) -> bool:
	var r: = WATCH_R * sp
	var mk: Vector3 = m.mark
	for h: Vector3 in held:
		if Vector2(h.x - mk.x, h.z - mk.z).length() < r:
			return true
	return false



static func _key(f: Object, m: Dictionary) -> String:
	var mk: Vector3 = m.mark
	return "%d:%d,%d" % [f.get_instance_id(), roundi(mk.x / 10.0), roundi(mk.z / 10.0)]




static func chain_site(g: Node, net, team: int, post: Outpost) -> Vector3:
	if post == null or post.fob == null or post.link == null or post.link.to == null\
	or not is_instance_valid(post.link.to):
		return Vector3.INF
	var base: Fob = post.link.to
	var ms: = marks(g, net, team, base)
	if ms.is_empty():
		return Vector3.INF
	var fr: = frame(g, net, team)
	var held: = _held(g, team)
	var c: = Vector3(post.centre.x, 0.0, post.centre.z)
	var now: = SimClock.ms()
	var best: Dictionary = {}
	var bd: = INF
	for m: Dictionary in ms:
		if _watched(m, held, float(fr.sp)):
			continue
		if now - int(_failed.get(_key(post, m), -1000000)) < FAIL_HOLD_MS:
			continue
		var d: = c.distance_to(m.mark as Vector3)
		if d < bd:
			bd = d
			best = m
	if best.is_empty() or bd < CHAIN_GAP:
		return Vector3.INF
	var at: = _post_spot(g, net, team, fr, post.fob, c, best)
	if at != Vector3.INF and at.distance_to(best.mark as Vector3) < bd - 15.0:
		chained_n += 1
		return at
	_failed[_key(post, best)] = now
	return Vector3.INF





static func _post_spot(g: Node, net, team: int, fr: Dictionary, feed: Fob, from: Vector3, m: Dictionary) -> Vector3:
	var mark: Vector3 = m.mark
	var look: Vector3 = m.look
	var sp: float = fr.sp
	var near_m: = OutpostLink.nearest_m(feed)
	var to: = mark - from
	to.y = 0.0


	if to.length() < near_m + 8.0:
		mark += look * (near_m + 8.0 - to.length())
		to = mark - from
		to.y = 0.0
	var dist: = to.length()
	if dist < 1.0:
		return Vector3.INF
	var dir: = to / dist
	var across: = Vector3(dir.z, 0.0, - dir.x)
	var reach: = OutpostLink.reach(feed)
	var mp = g.get("map")
	var sees: bool = mp != null and mp.has_method("sight_clear")
	var best: = Vector3.INF
	var best_s: = - INF
	var seen_best: = Vector3.INF
	var seen_v: = - INF
	var flag_keep: = CapturePoints.REACH + 6.0
	var keep2: = flag_keep * flag_keep


	var cands: Array = []
	var last_d: = - INF
	for back: float in POST_BACK_STEPS:
		var d: = clampf(dist - back, near_m + 3.0, reach - 4.0)

		if absf(d - last_d) < 1.0:
			continue
		last_d = d
		for k: float in POST_SPREAD:
			var p: = from + dir * d + across * (k * sp)
			p.y = 0.0
			if edge(fr, p) < POST_RIM:
				continue
			if behind(fr, p) < - POST_AHEAD:
				continue
			var too_near: = false
			for fl: Dictionary in fr.flags:
				var fa: Vector3 = fl.at
				var fx: = p.x - fa.x
				var fz: = p.z - fa.z
				if fx * fx + fz * fz < keep2:
					too_near = true
					break
			if too_near:
				continue
			var lp: = Vector2(p.x - from.x, p.z - from.z).length()
			if lp < near_m or lp > reach:
				continue
			cands.append([p.distance_squared_to(mark), p])
	cands.sort_custom( func(a, b) -> bool: return float(a[0]) < float(b[0]))
	var tests: = 0
	var good: = 0
	for c: Array in cands:
		if tests >= POST_TESTS:
			break
		tests += 1
		var p: Vector3 = c[1]
		if net.outpost_error(p, team) != "":
			continue
		if OutpostLink.why_not(g, p, team, feed) != "":
			continue
		if _hot(g, team, p):
			continue
		var v: = view(mp, p, look, float(fr.half)) if sees else VIEW_MIN
		if v > seen_v:
			seen_v = v
			seen_best = p
		if v < VIEW_MIN:
			continue
		var sc: = - sqrt(float(c[0])) / 30.0 + v / 6.0
		if sc > best_s:
			best_s = sc
			best = p
		good += 1
		if good >= POST_ENOUGH or v >= VIEW_GOOD:
			break
	if best == Vector3.INF and seen_best != Vector3.INF and seen_v >= VIEW_FLOOR:
		best = seen_best
	if best == Vector3.INF:
		blind_n += 1
		return Vector3.INF
	posts_n += 1


	var face: = look
	var fa: Vector3 = m.get("flag", Vector3.INF)
	if String(m.get("kind", "")) != "FLANK" and fa != Vector3.INF:
		var aim: = fa + (fr.u as Vector3) * 50.0 - best
		aim.y = 0.0
		if aim.length_squared() > 1.0:
			face = aim.normalized()
	_last_site = best
	_last_front = Vector2(face.x, face.z)
	return best




static func view(mp, p: Vector3, out: Vector3, half: float) -> float:
	var o: = Vector3(out.x, 0.0, out.z)
	if o.length_squared() < 0.0001 or mp == null:
		return 0.0
	o = o.normalized()
	var eye: = Vector3(p.x, 1.5, p.z)
	var score: = 0.0
	for a: float in VIEW_BEARINGS:
		var d: = o.rotated(Vector3.UP, a)
		var w: = 1.0 if absf(a) < 0.45 else 0.7
		for r: float in VIEW_STEPS:
			var q: = Vector3(p.x + d.x * r, 1.5, p.z + d.z * r)
			if absf(q.x) > half - 2.0 or absf(q.z) > half - 2.0:
				break
			if not bool(mp.sight_clear(eye, q)):
				break
			score += w
	return score



static func _hot(g: Node, team: int, p: Vector3) -> bool:
	if not g.has_method("near"):
		return false
	var foe: Soldier = null
	for x in g.call("near", p, 45.0):
		if x == null or not is_instance_valid(x):
			continue
		var s: Soldier = x
		if s.team != team and not s.dead and not s.downed and not s.surrendered:
			foe = s
			break
	if foe == null:
		return false
	for x in g.call("near", foe.global_position, SEE_R):
		if x == null or not is_instance_valid(x):
			continue
		var s2: Soldier = x
		if s2.team == team and not s2.dead and not s2.downed:
			return true
	return false



static func post_front(g: Node, net, team: int, at: Vector3) -> Vector2:
	var fr: = frame(g, net, team)
	if fr.is_empty():
		return Vector2.ZERO

	if _last_site != Vector3.INF and Vector2(at.x - _last_site.x, at.z - _last_site.z).length() < 0.5\
	and _last_front.length_squared() > 1e-06:
		return _last_front.normalized()
	var u: Vector3 = fr.u
	var best: = Vector3.INF
	var bd: = float(fr.sp)
	for fl: Dictionary in fr.flags:
		var fa: Vector3 = fl.at
		var d: = Vector2(at.x - fa.x, at.z - fa.z).length()
		if d < bd:
			bd = d
			best = fa
	var look: = u
	if best != Vector3.INF:
		var aim: = best + u * 50.0 - at
		aim.y = 0.0
		if aim.length_squared() > 1.0:
			look = aim.normalized()
	return Vector2(look.x, look.z)




static func give_up_stalled(cmd, team: int) -> void :
	if not give_up_on or cmd == null or cmd.net == null or cmd.game == null:
		return
	var net = cmd.net
	var tr = cmd.game.get("trench")
	var now: float = cmd._now()
	for f in net.fobs.duplicate():
		if not is_instance_valid(f) or f.team != team or f.built or f.hp <= 0.0 or f.post or f.og:
			continue
		var id: int = f.get_instance_id()
		var done: = 0.0
		if tr != null and f.site_cell.x > -9000 and tr.works.has(f.site_cell):
			done = float((tr.works[f.site_cell] as Dictionary).get("done", 0.0))
		var rec: Array = _works.get(id, [])


		var worked: bool = f.count_builders() > 0 and not bool(f.halted)

		if not worked and coming_on and not bool(f.halted) and _crew_coming(cmd, team, f):
			worked = true
		if rec.is_empty() or done > float(rec[0]) + 0.001 or worked:
			_works[id] = [done, now]
			continue
		if now - float(rec[1]) >= GIVE_UP_S:
			_works.erase(id)
			given_up_n += 1
			print("[front] %s gives up its site at (%d,%d): no work on it for %d s" % ["BLUE" if team == 0 else "RED", 
				roundi(f.global_position.x), roundi(f.global_position.z), roundi(now - float(rec[1]))])
			net.call_off_site(f)






const FULL_HOLD: = 120.0

static var _full: = {}


static func note_refused(cmd, team: int) -> void :
	if not on or cmd == null:
		return
	var pl: = scan(cmd, team)
	if pl.is_empty():
		return
	for c: float in (pl.get("have", PackedFloat32Array()) as PackedFloat32Array):
		if c < 0.5:
			return
	_full[team] = [float(cmd._now()), int(cmd.net.fobs_owned(team))]


static func full(cmd, team: int) -> bool:
	if not on or cmd == null or not _full.has(team):
		return false
	var r: Array = _full[team]
	if float(cmd._now()) - float(r[0]) > FULL_HOLD or int(cmd.net.fobs_owned(team)) < int(r[1]):
		_full.erase(team)
		return false
	return true











static var pace_on: bool = not UserArgs.args.has("--oldfrontpace")
const FRONT_MEN: = 20

static var waited_n: = 0




static func _forward_count(fr: Dictionary, net, team: int) -> int:
	var n: = 0
	var sp: float = fr.sp
	var gate: Vector3 = fr.gate
	for f in net.fobs:
		if not is_instance_valid(f) or f.team != team or f.hp <= 0.0 or f.post or f.og or f.invulnerable:
			continue
		if Vector2(f.global_position.x - gate.x, f.global_position.z - gate.z).length() <= sp:
			continue
		n += 1
	return n



static func waits(cmd, team: int) -> bool:
	if not on or not pace_on or cmd == null or cmd.net == null or cmd.game == null:
		return false
	var fr: = frame(cmd.game, cmd.net, team)
	if fr.is_empty():
		return false
	var fwd: = _forward_count(fr, cmd.net, team)
	if fwd < 1:
		return false
	var need: int = RtsSettings.i().ai_core_men + FRONT_MEN * fwd
	var capf: float = float(cmd.net.force_cap(team))
	if capf < INF:
		need = mini(need, maxi(int(capf) - 4, RtsSettings.i().ai_core_men))
	var men: int = int(cmd._men(team))
	if men >= need:
		return false
	waited_n += 1
	cmd._last_why[team] = "the front waits for the army (%d of %d men)" % [men, need]
	return true









static var crew_on: bool = not UserArgs.args.has("--oldfrontcrew")




static func crews(cmd, team: int) -> Array:
	var out: Array = []
	if not on or not crew_on or cmd == null or cmd.net == null or cmd.game == null:
		return out
	if frame(cmd.game, cmd.net, team).is_empty():
		return out
	var stakes = cmd.get("_stakes")
	if stakes is Dictionary and (stakes as Dictionary).has(team):
		var ssq = ((stakes as Dictionary)[team] as Dictionary).get("sq")
		if ssq != null and is_instance_valid(ssq):
			out.append(ssq)
	var war = cmd.get("war")
	var pc = war.get("_pad_crew") if war != null else null
	if pc is Dictionary:
		for f in cmd.net.fobs:
			if not is_instance_valid(f) or f.team != team or f.built or f.post or f.hp <= 0.0:
				continue
			var sq = (pc as Dictionary).get(f.get_instance_id())
			if sq != null and is_instance_valid(sq) and not out.has(sq):
				out.append(sq)
	return out



static func among(kept: Array, pool: Array) -> int:
	var n: = 0
	for q in kept:
		if pool.has(q):
			n += 1
	return n



static func words() -> String:
	return " front=%s posts=%d/%d blind=%d chained=%d gave_up=%d waited=%d" % ["on" if on else "OFF", sited_n, posts_n, 
		blind_n, chained_n, given_up_n, waited_n]
