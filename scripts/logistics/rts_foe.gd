class_name RtsFoe
extends RefCounted








































const DWELL: = 150.0

const KEEP: = 0.3
const W_NEAR: = 0.2
const W_PRESS: = 0.9
const W_LEAD: = 0.55
const W_WEAK: = 0.25

const PRESS_R: = 130.0
const PRESS_FULL: = 8.0

const HULL_MEN: = 4.0





const TIE: = 0.08

static var on: bool = not UserArgs.args.has("--oldfoe")

var cmd = null

var _foe: = {}
var _since: = {}
var _why: = {}


func setup(c) -> void :
	cmd = c



static func pick(g, team: int) -> int:
	if g == null or g.get("cfg") == null:
		return 0
	if on and int(g.cfg.teams) > 2:
		var c = g.get("rts_commander")
		if c != null and is_instance_valid(c) and c.get("foe") != null:
			return (c.foe as RtsFoe).foe(team)
	return first_other(g, team)



static func first_other(g, team: int) -> int:
	var n: int = int(g.cfg.teams)
	for t in n:
		if t != team and not ThreeSides.is_out(t):
			return t
	for t in n:
		if t != team:
			return t
	return 0



func foe(team: int) -> int:
	var cur: = int(_foe.get(team, -1))
	if cur >= 0 and cur != team and not ThreeSides.is_out(cur):
		return cur
	return _choose(team, true)



func update(team: int) -> void :
	if cmd == null or cmd.game == null or int(cmd.game.cfg.teams) <= 2:
		return
	_choose(team, false)



func on_side_out(team: int) -> void :
	for t in _foe.keys():
		if int(_foe[t]) == team:
			_foe.erase(t)


func _choose(team: int, forced: bool) -> int:
	var g = cmd.game
	var n: int = int(g.cfg.teams)
	var cands: Array[int] = []
	for t in n:
		if t != team and not ThreeSides.is_out(t):
			cands.append(t)
	if cands.is_empty():
		return first_other(g, team)
	var cur: = int(_foe.get(team, -1))
	var cur_ok: bool = cur >= 0 and cands.has(cur)
	if cands.size() == 1:
		_take(team, cands[0], "the last side in")
		return cands[0]
	var best: = -1
	var best_s: = - INF
	var said: = PackedStringArray()





	var seat: = {}
	if n > 3 and g.get("arena") != null and (g.arena.spawns as Array).size() >= n:
		var ring: Array = CapturePoints.ring_order(g)
		for i in ring.size():
			seat[int(ring[i])] = i
	for t in cands:
		var parts: Dictionary = score(team, t)
		var s: float = float(parts.total)
		if cur_ok and t == cur:
			s += KEEP
		said.append("%s %.2f(n%.2f p%.2f l%.2f w%.2f)" % [ThreeSides.name_of(t), s, float(parts.near), 
			float(parts.press), float(parts.lead), float(parts.weak)])

		var better: bool = s > best_s + TIE
		if not better and absf(s - best_s) <= TIE and best >= 0\
		and posmod(int(seat.get(t, t)) - int(seat.get(team, team)), n)\
		< posmod(int(seat.get(best, best)) - int(seat.get(team, team)), n):
			better = true
		if better:
			best_s = s
			best = t
	if best < 0:
		best = cands[0]
	if cur_ok and best != cur and not forced\
	and cmd._now() - float(_since.get(team, -1000000000.0)) < DWELL:
		_why[team] = "%s | holding" % " ".join(said)
		return cur
	_take(team, best, " ".join(said))
	return best


func _take(team: int, t: int, words: String) -> void :
	if int(_foe.get(team, -1)) != t:
		if _foe.has(team) or int(cmd.game.cfg.teams) > 2:
			print("[rts] %s turns on %s: %s" % [ThreeSides.name_of(team), ThreeSides.name_of(t), words])
		_since[team] = cmd._now()
	_foe[team] = t
	_why[team] = words




func score(team: int, t: int) -> Dictionary:
	var g = cmd.game
	var pic = cmd._pic(team)
	var half: float = maxf(float(g.arena.half) if g.arena != null else 200.0, 1.0)
	var mine: Array[Vector3] = []
	for f in cmd.net.fobs:
		if is_instance_valid(f) and int(f.team) == team and f.built and float(f.hp) > 0.0:
			mine.append(f.global_position)
	if mine.is_empty():
		mine.append(cmd._gate_of(team))
	var theirs: Array[Vector3] = [cmd._gate_of(t)]
	for id in pic.bases:
		var m: Dictionary = pic.bases[id]
		if int(m.get("team", -1)) == t:
			theirs.append(m.at)
	var d: = INF
	for a in mine:
		for b in theirs:
			d = minf(d, _flat(a, b))
	var near: = clampf(1.0 - d / (half * 2.0), 0.0, 1.0)

	var pressing: = 0.0
	var seen: = 0.0
	var now: float = pic._now()
	for id in pic.contacts:
		var k: Dictionary = pic.contacts[id]
		var e = k.get("enemy")
		if e == null or not is_instance_valid(e) or e.dead or int(e.team) != t\
		or now - float(k.time) > RtsPicture.CONTACT_LIFE:
			continue
		seen += 1.0
		if _within(k.pos, mine, PRESS_R):
			pressing += 1.0
	for id in pic.hulls:
		var h: Dictionary = pic.hulls[id]
		if int(h.get("team", -1)) != t or now - float(h. when ) > RtsPicture.HULL_LIFE\
		or int(h.get("kind", -1)) == Vehicle.Kind.TRUCK:
			continue
		seen += HULL_MEN
		if _within(h.at, mine, PRESS_R):
			pressing += HULL_MEN
	var press: = clampf(pressing / PRESS_FULL, 0.0, 1.0)
	var lead: = 0.0
	var pts = cmd.net.get("points")
	if pts != null and is_instance_valid(pts) and not pts.points.is_empty():
		lead = clampf(float(pts.held(t) - pts.held(team)) / float(pts.points.size()), 0.0, 1.0)
	var weak: = 0.0
	if seen > 0.0:
		weak = clampf(1.0 - seen / maxf(float(cmd._strength_of(team)), 1.0), 0.0, 1.0)
	return {"near": near, "press": press, "lead": lead, "weak": weak, 
		"total": W_NEAR * near + W_PRESS * press + W_LEAD * lead + W_WEAK * weak}


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


static func _within(p: Vector3, of: Array[Vector3], r: float) -> bool:
	for q in of:
		if _flat(p, q) < r:
			return true
	return false



func summary(team: int) -> String:
	if cmd == null or cmd.game == null or int(cmd.game.cfg.teams) <= 2 or not _foe.has(team):
		return ""
	return "foe=%s[%s]" % [ThreeSides.name_of(int(_foe[team])), String(_why.get(team, ""))]
