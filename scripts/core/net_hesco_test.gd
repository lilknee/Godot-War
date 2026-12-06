class_name NetHescoTest
extends RefCounted


















static var on: = UserArgs.args.has("--nettest-hesco")

static var _t: = 0.0
static var _stage: = 0
static var _team: = 0
static var _base: Fob = null
static var _site: = Vector3.INF
static var _said: = PackedStringArray()
static var host_mid: Dictionary = {}
static var host_ruin: Dictionary = {}
static var host_main: Dictionary = {}
static var _post: Fob = null
static var host_post: Array = []

static var _j_mid: Dictionary = {}
static var _j_ruin: Dictionary = {}
static var _j_main: Dictionary = {}
static var _j_burst_ms: = -1
static var _j_post: Array = []



static func picture(h: HescoFob) -> Dictionary:
	if h == null:
		return {}
	var s: = ""
	for i in h.plan.spots.size():
		s += str(h.state_of(i))
	return {"big": h.big, "counts": h.counts(), "states": s, "wire": h.ground_wire_left(), "crates": h.crates_shown(), 
		"ruin": h.ruin, "antenna": h.antenna_down, "net": h.net_down, "built": h.built, 
		"at": Vector2(snappedf(h.centre.x, 0.1), snappedf(h.centre.z, 0.1))}


static func _find(game: Node, at: Vector3) -> HescoFob:
	for h in HescoFob.live:
		var hf: = h as HescoFob
		if hf != null and hf.game == game and Vector2(hf.centre.x - at.x, hf.centre.z - at.z).length() < 0.5:
			return hf
	return null


static func _main_of(game: Node, team: int) -> HescoFob:
	var sn = game.get("supply")
	if sn == null:
		return null
	for f: Fob in sn.fobs:
		if is_instance_valid(f) and f.team == team and f.og and f.hesco != null:
			return f.hesco
	return null



static func _open_site(game: Node, sn: SupplyNet, near: Vector3) -> Vector3:
	for r: float in [0.0, 14.0, 24.0, 36.0, 50.0, 66.0, 84.0, 104.0, 128.0]:
		for k in 16:
			var a: = TAU * float(k) / 16.0
			var p: = near + Vector3(cos(a), 0.0, sin(a)) * r
			p.y = 0.0
			if FobHouse.site_of(game, p) != null:
				continue
			if sn.placement_error(p, _team, true, true) == "":
				return p


	for r in range(140, 1300, 20):
		for k in 32:
			var a2: = TAU * float(k) / 32.0
			var q: = near + Vector3(cos(a2), 0.0, sin(a2)) * float(r)
			q.y = 0.0
			if FobHouse.site_of(game, q) != null:
				continue
			if sn.placement_error(q, _team, true, true) == "":
				return q
	return Vector3.INF



static func host_tick(game: Node, delta: float) -> void :
	if game.arena == null or game.supply == null:
		return
	_t += delta
	match _stage:
		0:
			if _t < 6.0:
				return
			_team = int(game.player_team)
			var sn: SupplyNet = game.supply
			sn.credit(_team, 20000.0)



			var at: = _open_site(game, sn, game._home(_team) + game._inward(_team) * 95.0)
			var f: Fob = sn.build_fob(at, _team, true) if at != Vector3.INF else null
			if f == null:
				_said.append("no base could be staked for side %d" % _team)
				_stage = 9
				return
			if not f.built:
				var done: = [f.site_cell]
				NetWorks.root(game, game.trench.finish_works.bind(done), [NetWorks.Ev.DONE, done])
			_base = f
			_site = f.global_position
			_stage = 1
			_t = 0.0
		1:
			if _t < 1.5:
				return
			if not is_instance_valid(_base) or not _base.built or _base.hesco == null:
				var why: = "gone" if not is_instance_valid(_base) else "built %s, a house %s, dug in %s" % [
					str(_base.built), str(_base.house != null), str(_base.dug != null)]
				_said.append("the staged base never stood as a HESCO compound (%s)" % why)
				_stage = 9
				return
			_base.ammo = Fob.ammo_max() * 0.66
			_stage = 2
			_t = 0.0
		2:
			if _t < 2.0:
				return
			var h: HescoFob = _base.hesco
			var target: = -1
			for i in h.plan.spots.size():
				var sp: HescoPlan.Spot = h.plan.spots[i]
				if sp.wall == 1 and sp.kind == HescoPlan.Kind.TALL and sp.slot >= 2:
					target = i
					break
			if target < 0:
				target = 5
			var tsp: HescoPlan.Spot = h.plan.spots[target]
			var face: = _site + tsp.at + Vector3(HescoPlan.FOOT * 0.5 + 0.05, 0.9, 0.0)
			game.on_explosion(face, 1 - _team, Vector3.RIGHT, 1.0, ExplosionFX.Kind.SHELL)
			game.on_explosion(face + Vector3(0.9, -0.6, 2.6), 1 - _team, Vector3.UP, 1.0, ExplosionFX.Kind.SHELL)
			game.on_explosion(face + Vector3(1.2, -0.7, -3.4), 1 - _team, Vector3.UP, 1.0, ExplosionFX.Kind.SHELL)
			var wl: Array = h.plan.wire_lines[3]
			var wmid: = _site + ((wl[0] as Vector3) + (wl[1] as Vector3)) * 0.5
			game.on_explosion(wmid + Vector3(-1.0, 0.1, 0.0), 1 - _team, Vector3.UP, 1.0, ExplosionFX.Kind.SHELL)
			_stage = 3
			_t = 0.0
		3:
			if _t < 4.0:
				return
			host_mid = picture(_base.hesco)
			host_main = picture(_main_of(game, _team))
			print("[nettest] host: hesco: blocks %s, coils %d, crates %d" % [str(host_mid.get("counts")), 
				int(host_mid.get("wire", 0)), int(host_mid.get("crates", 0))])
			_base.take_blast(_base.hp - _base.max_hp() * 0.3)
			_stage = 4
			_t = 0.0
		4:
			if _t < 3.0:
				return
			_base.take_blast(_base.max_hp() * 20.0)
			_stage = 5
			_t = 0.0
		5:
			if _t < 6.0:
				return
			host_ruin = picture(_find(game, _site))
			print("[nettest] host: hesco: the ruin %s" % str(host_ruin.get("counts")))

			var sn2: SupplyNet = game.supply
			sn2.credit(_team, 2000.0)
			var p_at: = Vector3.INF
			var home: Vector3 = game._home(_team) + game._inward(_team) * 70.0
			for r: float in [0.0, 12.0, 24.0, 36.0, 48.0]:
				for k in 8:
					var q: Vector3 = home + Vector3(cos(TAU * k / 8.0), 0.0, sin(TAU * k / 8.0)) * r
					q.y = 0.0
					if sn2.post_error(q, _team) == "":
						p_at = q
						break
				if p_at != Vector3.INF:
					break
			_post = sn2.build_post(p_at, _team) if p_at != Vector3.INF else null
			if _post == null:
				_said.append("no concrete bunker could be built for side %d" % _team)
				_stage = 9
				return
			if not _post.built:
				var done2: = [_post.site_cell]
				NetWorks.root(game, game.trench.finish_works.bind(done2), [NetWorks.Ev.DONE, done2])
			_stage = 6
			_t = 0.0
		6:
			if _t < 4.0:
				return
			host_post = [game.supply.posts.size(), is_instance_valid(_post) and _post.built and _post.dug != null
				and _post.dug.built, game.supply.fobs.has(_post)]
			print("[nettest] host: the concrete bunker: %d defences, built %s, a base %s" % host_post)
			_stage = 7



static func client_tick(game: Node) -> void :
	var sn = game.get("supply")
	if sn == null:
		return
	for f: Fob in sn.fobs:
		if not is_instance_valid(f) or f.hesco == null or f.og or not f.built:
			continue
		var p: = picture(f.hesco)

		var burst: = int((p.counts as Array)[2]) > 0
		if burst and _j_burst_ms < 0:
			_j_burst_ms = Time.get_ticks_msec()
		if burst and Time.get_ticks_msec() - _j_burst_ms <= 4000:
			_j_mid = p
		if _j_main.is_empty():
			_j_main = picture(_main_of(game, f.team))
	for h in HescoFob.live:
		var hf: = h as HescoFob
		if hf != null and hf.game == game and hf.ruin:
			_j_ruin = picture(hf)
	var built: = 0
	for p in sn.posts:
		if is_instance_valid(p) and p.built and p.dug != null and p.dug.built:
			built += 1
	_j_post = [sn.posts.size(), built, sn.fobs.size()]


static func report(game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["hs_mid"] = _j_mid
	r["hs_ruin"] = _j_ruin
	r["hs_main"] = _j_main
	r["hs_post"] = _j_post


static func _same(a: Dictionary, b: Dictionary, crates: = true) -> bool:
	if a.is_empty() or b.is_empty():
		return false
	if String(a.states) != String(b.states) or int(a.wire) != int(b.wire) or bool(a.big) != bool(b.big):
		return false
	return not crates or int(a.crates) == int(b.crates)



static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	var fails: = 0
	for s in _said:
		print("[nettest] FAIL  hesco: %s" % s)
		fails += 1
	if not _said.is_empty():
		return fails
	if _stage < 7:
		print("[nettest] SKIP  hesco: the stage did not finish (step %d) -- a longer --nettest=" % _stage)
		return 0
	var jm: Dictionary = last.get("hs_mid", {})
	var jr: Dictionary = last.get("hs_ruin", {})
	var jmain: Dictionary = last.get("hs_main", {})
	var lines: Array = []
	if not HescoFob.on:
		lines = [[jm.is_empty() and jr.is_empty(), "control (--nohescofob): no HESCO compound on the joiner"]]
	else:
		lines = [
			[ not host_main.is_empty() and bool(host_main.big), "hesco: the host's start base is a main compound"], 
			[_same(host_main, jmain, false), "...the joiner's the same blocks (%s)" % str(jmain.get("counts"))], 
			[int((host_mid.get("counts", [0, 0, 0]) as Array)[2]) >= 1, "hesco: a tank round burst a block on the host (%s)" % str(host_mid.get("counts"))], 
			[_same(host_mid, jm, false), "...the joiner broke the same blocks the same way off the replay (%s)" % str(jm.get("counts"))], 
			[int(jm.get("wire", -1)) == int(host_mid.get("wire", -2)), "...the same coils cut (%d)" % int(jm.get("wire", -1))], 
			[absi(int(jm.get("crates", -9)) - int(host_mid.get("crates", -1))) <= 1, "...the crates the store shows (%d, the host %d)" % [int(jm.get("crates", -9)), int(host_mid.get("crates", -1))]], 
			[bool(host_ruin.get("ruin", false)) and bool(jr.get("ruin", false)), "hesco: destroyed, a ruin on both machines"], 
			[_same(host_ruin, jr, false) and bool(jr.get("antenna", false)) and bool(jr.get("net", false)), "...the same ruin: blocks, antenna over, net down (%s)" % str(jr.get("counts"))], 
			[host_post.size() == 3 and int(host_post[0]) == 1 and bool(host_post[1]) and not bool(host_post[2]), 
				"the concrete bunker built on the host as a defence, not a base (%s)" % str(host_post)], 
			[(last.get("hs_post", []) as Array).size() == 3 and int(last.hs_post[0]) == 1 and int(last.hs_post[1]) == 1, 
				"...and on the joiner, built, among its defences (%s)" % str(last.get("hs_post", []))], 
		]
	for e in lines:
		print("[nettest] %s  %s" % ["PASS" if bool(e[0]) else "FAIL", String(e[1])])
		fails += 0 if bool(e[0]) else 1
	return fails
