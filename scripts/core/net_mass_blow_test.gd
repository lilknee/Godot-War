class_name NetMassBlowTest
extends RefCounted




















static var on: = UserArgs.args.has("--nettest-massblow")


const AFTER: = 20.0
const AGAIN: = 10.0

const MOST: = 8

const NEAR: = 300.0


static var _t: = 0.0
static var _next: = AFTER
static var _set: = false
static var _asks: = 0
static var _why: = ""
static var _host: = {}

static var _seen: = {}




static func read(snap: Dictionary, mine: int, name: = "") -> Dictionary:
	for op in snap.get("ops", []):
		var arrows: Array = op.get("arrows", [])
		if int(op.side) == mine or arrows.is_empty() or (name != "" and String(op.name) != name):
			continue
		var mid: = Vector2.ZERO
		var deep_ok: = true
		for arr in arrows:
			mid += arr[0] as Vector2
			if String(arr[3]) != "flank" and String(arr[3]) != "reserve"\
			and (arr[2] as Vector2).distance_to(arr[1] as Vector2) > 1.0:
				deep_ok = false
		mid /= float(arrows.size())
		var goal: Vector2 = arrows[0][1]
		var att: = 0
		for u in snap.get("units", []):
			if int(u.side) != mine and int(u.order) == CampaignUnit.Order.ATTACK and u.goal is Vector2\
			and (u.goal as Vector2).distance_to(goal) <= NEAR:
				att += 1
		return {"name": String(op.name), "kind": int(op.kind), "phase": int(op.phase), "arrows": arrows.size(), 
			"mid": [mid.x, mid.y], "goal": [goal.x, goal.y], "deep": deep_ok, "att": att}
	return {}




static func host_tick(game: Node, delta: float) -> void :
	var c = game.get("campaign")
	if c == null or c.get("war") == null or c.war == null:
		return
	var war = c.war
	if not _set:
		_set = true
		war.ai_runs_player = true
		print("[nettest] host: the massed blow's staging: the players' side played by its commanders")
	_t += delta
	var ai: int = 1 - int(c.player_side)
	if ai < 0 or ai >= (war.hqs as Array).size():
		return
	var hq = war.hqs[ai]
	if not _host.is_empty():
		for op in hq.ops:
			if int(op.get("key", 0)) != int(_host.key):
				continue
			if int(op.phase) != CampaignHQ.Phase.DONE:
				_host["peak"] = maxi(int(_host.peak), int(op.phase))
				var now: = read(c.snap, int(c.player_side), String(_host.name)) if c.get("snap") != null else {}
				if not now.is_empty():
					_host["map"] = now
		return
	if _t < _next:
		return
	_next = _t + AGAIN

	for op in hq.ops:
		if int(op.phase) != CampaignHQ.Phase.DONE:
			_take(op, war, false)
			return
	_asks += 1
	_why = stage(war, ai)
	if _why == "" and not (hq.ops as Array).is_empty():
		_take(hq.ops[-1], war, true)


static func _take(op: Dictionary, war, staged: bool) -> void :
	var n: = 0
	for g in op.groups:
		n += (g.units as Array).size()
	_host = {"key": int(op.get("key", 0)), "name": String(op.name), "kind": int(op.kind), "peak": int(op.phase), 
		"groups": (op.groups as Array).size(), "units": n, "mass": bool(op.get("mass", false)), "staged": staged, 
		"t": float(war.clock), "map": {}}
	print("[nettest] host: Operation %s taken %.0f s into the war (%s%s, %d units in %d groups)" % [String(op.name), 
		float(war.clock), "staged" if staged else "the general's own", ", a massed blow" if bool(_host.mass) else "", 
		n, int(_host.groups)])





static func stage(war, ai: int) -> String:
	var m = war.mind
	var hq = war.hqs[ai] if ai < (war.hqs as Array).size() else null
	var ops_f = m.faculty(ai, "ops") if m != null else null
	var mp = m.pic(ai) if m != null else null
	var tw = war.system("towns")
	if hq == null or ops_f == null or mp == null or tw == null:
		return "no mind, no front command or no flags to stage it with"
	var pool: Array = ops_f._mass_pool(mp)
	if pool.is_empty():
		return "its pool is empty"
	var mid: = Vector2.ZERO
	for u in pool:
		mid += u.pos
	mid /= float(pool.size())
	var best: = {}
	var best_d: = INF
	for pnt in tw.get("points"):
		if int(pnt.holder) != 1 - ai:
			continue
		var d: float = (pnt.pos as Vector2).distance_to(mid)
		if d < best_d:
			best_d = d
			best = pnt
	if best.is_empty():
		return "no flag of the players' to go for"
	var at: Vector2 = best.pos
	pool.sort_custom( func(x, y): return x.pos.distance_to(at) < y.pos.distance_to(at))
	var ids: Array = []
	for u in pool.slice(0, MOST):
		ids.append(int(u.id))
	return hq.launch({"style": "main", "kind": "breakthrough", "areas": [war.front.area_of(at, ai)], "units": ids, 
		"town": int(best.sector), "go_t": float(war.clock) + 1.0, "barrage_t": 40.0, "aim": at, "mass": true})



static func client_tick(game: Node) -> void :
	var c = game.get("campaign")
	if c == null or c.get("snap") == null or (c.snap as Dictionary).is_empty():
		return
	var mine: = int(c.player_side)
	for op in (c.snap as Dictionary).get("ops", []):
		if int(op.side) == mine or (op.get("arrows", []) as Array).is_empty():
			continue
		var name: = String(op.name)
		var now: = read(c.snap, mine, name)
		if now.is_empty():
			continue
		if not _seen.has(name):
			now["first"] = int(now.phase)
			now["peak"] = int(now.phase)
			now["massing"] = 0
			now["arrowed"] = 0
			_seen[name] = now
			print("[nettest] joiner: the enemy's Operation %s on its map: %s" % [name, str(now)])
		var e: Dictionary = _seen[name]
		e["phase"] = int(now.phase)
		e["peak"] = maxi(int(e.peak), int(now.phase))
		e["att"] = int(now.att)


		if int(now.phase) <= CampaignHQ.Phase.PREPARE:
			e["massing"] = int(e.massing) + 1
		if int(now.phase) >= CampaignHQ.Phase.PREPARE:
			e["arrowed"] = int(e.arrowed) + 1


static func report(_game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["massblow"] = _seen



static func finish(game: Node, last: Dictionary) -> int:
	if not on:
		return 0
	var c = game.get("campaign")
	if c == null or c.get("war") == null or c.war == null:
		print("[nettest] SKIP  the general's operation on a joiner's map: not a campaign")
		return 0
	var what: = "the general's operation on a joiner's map"
	if _host.is_empty():
		print("[nettest] FAIL  %s: the enemy launched none and took none in %.0f s (asked %d times; the last answer: %s) -- run it longer" % [
			what, _t, _asks, _why if _why != "" else "-"])
		return 1
	var h: Dictionary = _host
	var hm: Dictionary = h.get("map", {})
	var all: Dictionary = last.get("massblow", {})
	var j: Dictionary = all.get(String(h.name), {})
	var names: = CampaignHQ.PHASE_NAME
	var d_mid: = INF
	var d_goal: = INF
	if not j.is_empty() and not hm.is_empty():
		d_mid = Vector2(float(j.mid[0]), float(j.mid[1])).distance_to(Vector2(float(hm.mid[0]), float(hm.mid[1])))
		d_goal = Vector2(float(j.goal[0]), float(j.goal[1])).distance_to(Vector2(float(hm.goal[0]), float(hm.goal[1])))
	var jp: = int(j.get("peak", -1))
	var hp: = int(h.peak)
	var lines: = [
		[true, "the host's general has Operation %s, %s%s: %d units in %d groups, taken %.0f s into the war (asked %d times)" % [
			String(h.name), "staged" if bool(h.staged) else "launched by itself", ", a massed blow" if bool(h.mass) else "", 
			int(h.units), int(h.groups), float(h.t), _asks]], 
		[ not j.is_empty() and int(j.get("kind", -1)) == int(h.kind), 
			"...and the joiner's map carries it by its name and kind (%s; it has been given %d of the enemy's: %s)" % [
				str(j.get("name", "none")), all.size(), str(all.keys())]], 
		[ not hm.is_empty() and int(j.get("arrows", -1)) == int(hm.get("arrows", -2)), 
			"...with the host's map's arrows (%d, the host's %d)" % [int(j.get("arrows", -1)), int(hm.get("arrows", -2))]], 
		[d_mid <= 1.0 and d_goal <= 1.0, 
			"...massing where the host's map has it and aimed where the host's is (%.1f m and %.1f m off)" % [d_mid, d_goal]], 
		[ not bool(h.mass) or (bool(j.get("deep", false)) and bool(hm.get("deep", false))), 
			"...its depth its flag on both maps: a massed blow stands on what it takes" if bool(h.mass)
				else "...(not a massed blow: its depth is the front command's own)"], 
		[jp >= 0 and jp <= hp and jp >= hp - 1, 
			"...its phase the host's: the joiner saw it as far as %s, the host has it as far as %s" % [
				names[jp] if jp >= 0 and jp < names.size() else "nothing", names[hp] if hp < names.size() else "?"]], 
		[int(j.get("massing", 0)) > 0 or int(j.get("first", 0)) > CampaignHQ.Phase.PREPARE, 
			"...shown MASSING on the joiner's map while it formed up (%d looks; its arrows shown %d looks)" % [
				int(j.get("massing", 0)), int(j.get("arrowed", 0))]], 
	]
	if hp >= CampaignHQ.Phase.ASSAULT and jp >= CampaignHQ.Phase.ASSAULT:
		var ja: = int(j.get("att", 0))
		var ha: = int(hm.get("att", 0))
		lines.append([absi(ja - ha) <= 2 and (ja > 0 or ha == 0), 
			"...and from H-hour the enemy's units ordered to attack at that flag are on the joiner's map as on the host's (%d and %d)" % [ja, ha]])
	else:
		print("[nettest] SKIP  %s: the test ended before H-hour reached the joiner (the host's phase %s) -- run it longer for the attack's units" % [
			what, names[hp] if hp < names.size() else "?"])
	var fails: = 0
	for l in lines:
		print("[nettest] %s  %s: %s" % ["PASS" if bool(l[0]) else "FAIL", what, String(l[1])])
		if not bool(l[0]):
			fails += 1
	return fails
