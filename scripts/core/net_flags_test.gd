class_name NetFlagsTest
extends RefCounted














static var on: = UserArgs.args.has("--nettest-flags")


static var _t: = 0.0
static var _staged: = false
static var _host: = {}


static var _half: = -1
static var _half_t: = 0.0

static var _seen: = {}




static func _read(game: Node) -> Dictionary:
	var out: = {"n": 0, "letters": "", "at": [], "holders": [], "taking": [], "rings": 0, "dug": 0}
	var cp = game.supply.points if game.get("supply") != null and game.supply != null else null
	if cp == null:
		return out
	out.n = (cp.points as Array).size()
	for bp in cp.points:
		out.letters += String(bp.letter)
		(out.at as Array).append([snappedf(bp.at.x, 0.01), snappedf(bp.at.z, 0.01)])
		(out.holders as Array).append(int(bp.holder))
		(out.taking as Array).append([int(bp.capture_team), snappedf(float(bp.capture_t), 0.5)])
	var p: = OneMapFlags.plan_of(game)
	var tr = game.get("trench")
	if p != null and tr != null and tr.runs != null:
		for s: OneMapFlags.Site in p.flag_sites:
			if s.dug <= 0.0:
				continue
			out.dug += 1


			var pts: = s.trench_points()
			var hit: = 0
			for q in pts:
				if float(tr.runs.sdf(q.x, q.y)) < 0.6:
					hit += 1
			if not pts.is_empty() and hit * 10 >= pts.size() * 9:
				out.rings += 1
	return out



static func host_tick(game: Node, delta: float) -> void :
	_t += delta
	var cp = game.supply.points if game.get("supply") != null and game.supply != null else null
	if cp == null or (cp.points as Array).size() < 3:
		return
	if _staged:
		var hp = cp.points[_half]
		hp.holder = -1
		hp.capture_team = 1
		hp.capture_t = _half_t
		return
	if _t < 6.0:
		return
	_staged = true
	_half = 2
	_half_t = OneMapFlags.capture_s(game) * 0.5
	cp.points[0].holder = 1
	cp.points[0].capture_team = -1
	cp.points[0].capture_t = 0.0
	cp.points[1].holder = 0
	cp.points[1].capture_team = -1
	cp.points[1].capture_t = 0.0
	cp.points[2].holder = -1
	cp.points[2].capture_team = 1
	cp.points[2].capture_t = _half_t
	cp._sync_flags()
	_host = _read(game)
	print("[nettest] host: ONE MAP's flags staged: %s held by 1, %s by 0, %s half taken by 1" % [
		String(cp.points[0].letter), String(cp.points[1].letter), String(cp.points[2].letter)])



static func client_tick(game: Node) -> void :
	_seen = _read(game)


static func report(_game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["flags"] = _seen



static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	if not _staged:
		print("[nettest] SKIP  ONE MAP's flags: no flags staged on the host (not ONE MAP, or --noonemapflags)")
		return 0
	var j: Dictionary = last.get("flags", {})
	var near: = int(j.get("n", 0)) == int(_host.n)
	if near:
		for i in int(_host.n):
			var a: Array = _host.at[i]
			var b: Array = (j.get("at", []) as Array)[i] if i < (j.get("at", []) as Array).size() else [INF, INF]
			if Vector2(float(a[0]), float(a[1])).distance_to(Vector2(float(b[0]), float(b[1]))) > 0.5:
				near = false
	var hj: Array = j.get("holders", [])
	var tj: Array = j.get("taking", [])
	var held: = hj.size() > 2 and int(hj[0]) == 1 and int(hj[1]) == 0 and int(hj[2]) == -1
	var taking: = tj.size() > 2 and int((tj[2] as Array)[0]) == 1\
	and absf(float((tj[2] as Array)[1]) - _half_t) <= 1.0
	var lines: = [
		[int(j.get("n", 0)) == int(_host.n) and String(j.get("letters", "")) == String(_host.letters), 
			"the joiner built the host's flags (%d, %s; host %d, %s)" % [int(j.get("n", 0)), 
				String(j.get("letters", "")), int(_host.n), String(_host.letters)]], 
		[near, "...each where the host's stands"], 
		[int(j.get("rings", 0)) == int(_host.rings) and int(_host.rings) > 0, 
			"...the same rings of trench carved round them (%d; host %d of %d dug)" % [int(j.get("rings", 0)), 
				int(_host.rings), int(_host.dug)]], 
		[held, "the holders the host gave them drawn on the joiner (%s)" % str(hj.slice(0, 3))], 
		[taking, "...and a flag half taken, taking (%s; host %.0f s)" % [str(tj[2]) if tj.size() > 2 else "none", 
			_half_t]], 
	]
	var fails: = 0
	for l in lines:
		print("[nettest] %s  ONE MAP's flags: %s" % ["PASS" if bool(l[0]) else "FAIL", String(l[1])])
		if not bool(l[0]):
			fails += 1
	return fails
