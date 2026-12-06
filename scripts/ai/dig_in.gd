class_name DigIn
extends RefCounted


























static var on: = not UserArgs.args.has("--nodigin")



const STILL_S: = 30.0
const QUIET_S: = 30.0
const STILL_R: = 6.0

const MIN_MEN: = 3

const NEAR_TRENCH: = 18.0
const NEAR_WORK: = 25.0


const LEN: = 12.0
const AHEAD: = 2.5
const MIN_LEN: = 6.0


const MAX_OPEN: = 3
const MAX_TOTAL: = 30
const MOVED: = 40.0

const LEAVE: = 35.0

const GOOD: = 9.0

const TRIES: Array[Vector2] = [Vector2(0.0, AHEAD), Vector2(5.0, AHEAD), Vector2(-5.0, AHEAD), 
	Vector2(0.0, AHEAD + 4.0), Vector2(0.0, -2.0), Vector2(8.0, 0.0), Vector2(-8.0, 0.0)]

const PER_CALL: = 6
const EVERY: = 0.5


var total: = [0, 0]

var _open: = {}

var _track: = {}
var _i: = -1
var _t: = 0.0




func pump(g: Node, delta: float) -> void :

	if not on or g == null or Net.puppet() or not OneMapFront.on:
		return
	_t -= delta
	if _t > 0.0:
		return
	_t = EVERY
	var tr = g.get("trench")
	if tr == null or tr.runs == null:
		return
	var now: = SimClock.ms() / 1000.0
	_tidy(tr)
	var list = g.get("squads")
	if list == null or (list as Array).is_empty():
		return
	for n in mini(PER_CALL, (list as Array).size()):
		_i = (_i + 1) % (list as Array).size()
		var sq = list[_i]
		if sq != null and is_instance_valid(sq):
			_look(g, tr, sq, now)




func _look(g: Node, tr, sq, now: float) -> void :
	var id: int = sq.get_instance_id()
	var men: Array = sq.alive()
	if men.size() < MIN_MEN or int(sq.team) < 0 or int(sq.team) > 1:
		_track.erase(id)
		return
	var c: Vector3 = sq.centre()
	var e: Dictionary = _track.get(id, {})
	if e.is_empty():
		e = {"at": c, "still": now, "quiet": now, "dug": Vector3.INF}
		_track[id] = e
	if c.distance_to(e.at) > STILL_R:
		e.at = c
		e.still = now
		e["try"] = 0
	if sq.in_contact():
		e.quiet = now
	if now - float(e.still) < STILL_S or now - float(e.quiet) < QUIET_S:
		if UserArgs.args.has("--log") and now - float(e.get("why_t", -1000000000.0)) >= 10.0:
			e["why_t"] = now
			e["why"] = ""
			_why(sq, e, "waits: still %.0f s, quiet %.0f s (%.1f m off where it stood, %d seen, cmd %d, drill marching %s)" % [
				now - float(e.still), now - float(e.quiet), c.distance_to(e.at), (sq.known as Dictionary).size(), 
				int(sq.cmd), str(sq.drill != null and sq.drill.marching())], true)
		return
	var dug_at: Vector3 = e.dug
	if dug_at != Vector3.INF and c.distance_to(dug_at) < MOVED:
		return
	var team: = int(sq.team)
	if int(total[team]) >= MAX_TOTAL or _open_of(team) >= MAX_OPEN:
		_why(sq, e, "its side's dig-ins full")
		return
	if sq.garrison or sq.marching() or (sq.drill != null and sq.drill.marching()):
		_why(sq, e, "garrison" if sq.garrison else "marching")
		return

	var free: = 0
	for m in men:
		var b = m.body
		if b == null or b.stowed() or b.below:
			_why(sq, e, "a man aboard or below")
			return
		if m.can_dig():
			free += 1
	if free < MIN_MEN:
		_why(sq, e, "%d men free to dig" % free)
		return

	var q: = Vector2(c.x, c.z)
	var p: = OneMapFlags.plan_of(g)
	if p != null and p.village_gap(q) < 0.0:
		e.dug = c
		_why(sq, e, "in a town")
		return
	for bd in g.arena.buildings:
		if not bd.fallen and (bd.rect as Rect2).grow(2.0).has_point(q):
			e.dug = c
			_why(sq, e, "in a house")
			return

	if trench_near(tr.runs, c, NEAR_TRENCH):
		e.dug = c
		_why(sq, e, "a trench near")
		return
	if tr.section_near(c, NEAR_WORK) != TrenchNet.NONE or tr.line_near(q, NEAR_WORK) != TrenchNet.NONE:
		e.dug = c
		_why(sq, e, "a work staked near")
		return
	_stake(g, tr, sq, c, e)




func _why(sq, e: Dictionary, why: String, timers: = false) -> void :
	if not UserArgs.args.has("--log"):
		return
	var key: = why.get_slice(":", 0) if timers else why
	if String(e.get("why", "")) == key:
		return
	e["why"] = key
	print("[digin] %s section %s: %s" % [Game.TEAM_NAME[int(sq.team) % Game.TEAM_NAME.size()], 
		String(sq.name), why])




func _stake(g: Node, tr, sq, c: Vector3, e: Dictionary) -> void :
	var team: = int(sq.team)
	var f: = TrenchBrush.enemy_front(g.arena, team)
	var across: = Vector2( - f.y, f.x)
	var id: int = sq.get_instance_id()
	var style: int = FrontWorks.Style.ZIGZAG if id % 2 == 0 else FrontWorks.Style.BAYS





	var t: = int(e.get("try", 0))
	if t == 0:
		e["best"] = PackedVector2Array()
	var best: PackedVector2Array = e.best
	var off: Vector2 = TRIES[mini(t, TRIES.size() - 1)]
	var mid: = Vector2(c.x, c.z) + f * off.y + across * off.x
	var raw: = PackedVector2Array([mid - across * LEN * 0.5, mid + across * LEN * 0.5])
	var line: = TrenchBrush.lay_planned(raw, style, f, "digin%d,%d,%d" % [id, roundi(mid.x), roundi(mid.y)])
	for run: PackedVector2Array in TrenchBrush.ok_stretches(line, FrontWorks.Kind.FIRE, tr, tr.runs, 
			float(g.arena.half)):
		if TrenchBrush.length_of(run) > TrenchBrush.length_of(best):
			best = run
	e["best"] = best
	e["try"] = t + 1
	if TrenchBrush.length_of(best) < GOOD and t + 1 < TRIES.size():
		return
	e["try"] = 0
	e.dug = c
	if TrenchBrush.length_of(best) < MIN_LEN:
		_why(sq, e, "the ground refuses a trench here (longest %.1f m; %s)" % [
			TrenchBrush.length_of(best), _refusals(g, tr, c, f, across)])
		return
	var sid: int = tr.plan_stroke(best, FrontWorks.Kind.FIRE, f, team, {"digin": true})
	if sid == 0:
		_why(sq, e, "no trench field to stake in")
		return
	_open[sid] = {"team": team, "squad": id, "at": c}
	total[team] += 1
	if UserArgs.args.has("--log"):
		print("[digin] %s section %s dug in at (%d,%d): %.1f m staked, stroke %d (%d this match)" % [
			Game.TEAM_NAME[team % Game.TEAM_NAME.size()], String(sq.name), roundi(c.x), roundi(c.z), 
			TrenchBrush.length_of(best), sid, total[team]])






const SAMPLE_STEP: = 4.5


static func trench_near(runs, c: Vector3, r: float) -> bool:
	if runs == null or float(runs.tile_d(c, r)) == INF:
		return false
	var n: = int(ceil(r / SAMPLE_STEP))
	for i in range( - n, n + 1):
		for j in range( - n, n + 1):
			var dx: = float(i) * SAMPLE_STEP
			var dz: = float(j) * SAMPLE_STEP
			if dx * dx + dz * dz > r * r:
				continue
			if float(runs.sdf(c.x + dx, c.z + dz)) < TrenchRuns.BAND - 0.1:
				return true
	return false



func _refusals(g: Node, tr, c: Vector3, f: Vector2, across: Vector2) -> String:
	var mid: = Vector2(c.x, c.z) + f * AHEAD
	var dn: = TrenchBrush.dense(PackedVector2Array([mid - across * LEN * 0.5, mid + across * LEN * 0.5]))
	var flags: = TrenchBrush.check_line(dn, FrontWorks.Kind.FIRE, tr, tr.runs, float(g.arena.half), true, true)
	var n: = {}
	for k in flags.size():
		var name: String = TrenchBrush.Bad.keys()[int(flags[k])]
		n[name] = int(n.get(name, 0)) + 1
	return str(n)



func _open_of(team: int) -> int:
	var n: = 0
	for sid in _open:
		if int(_open[sid].team) == team:
			n += 1
	return n




func _tidy(tr) -> void :
	for sid: int in _open.keys():
		var s = tr.strokes.get(sid)
		if s == null:
			_open.erase(sid)
			continue
		var left: = 0
		for k in (s.dug as PackedByteArray).size():
			if s.dug[k] == 0:
				left += 1
		if left == 0:
			_open.erase(sid)
			continue
		var o: Dictionary = _open[sid]
		var sq = instance_from_id(int(o.squad))
		var gone: bool = sq == null or not is_instance_valid(sq) or (sq.alive() as Array).is_empty()
		if gone or (sq.centre() as Vector3).distance_to(o.at) > LEAVE:
			tr.unplan_stroke(sid)
			_open.erase(sid)
