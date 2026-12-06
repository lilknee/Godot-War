class_name NetVeterans
extends NetPart

















enum Ev{REC = 216, POOL = 217, HULL = 218}
const HULL_EVERY: = 1.5
const HULL_AGAIN: = 10.0
const HULL_READOUT: = preload("res://scripts/ui/hull_readout.gd")

var sent: = 0
var applied: = 0

var _hull_sig: = {}
var _hull_t: = 0.0

var hulls_applied: = 0


func event_range() -> Vector2i:
	return Vector2i(216, 223)


func reset_host() -> void :
	sent = 0
	_hull_sig.clear()



func host_physics(delta: float) -> void :
	if stage_hullcard:
		_stage_hullcard(delta)
	_hull_t += delta
	if _hull_t < HULL_EVERY:
		return
	_hull_t = 0.0
	if not ng.is_live():
		return
	var now: = Time.get_ticks_msec()
	for v in game.vehicles:
		if v == null or not is_instance_valid(v) or v.dead or not HULL_READOUT.wired(v, game):
			continue
		var id: int = v.get_instance_id()
		var sig: int = HULL_READOUT.crew_sig(v)
		var was: Array = _hull_sig.get(id, [])
		if not was.is_empty() and int(was[0]) == sig and now - int(was[1]) < HULL_AGAIN * 1000.0:
			continue
		var nid: = ng.id_of(v)
		if nid == 0:
			continue
		_hull_sig[id] = [sig, now]
		ng.rec([Ev.HULL, nid, HULL_READOUT.crew_net(v)])
		sent += 1


func reset_client() -> void :
	applied = 0



static func of(g: Node) -> NetVeterans:
	var n = g.get("net_game") if g != null else null
	if n == null or not is_instance_valid(n):
		return null
	for p in n.parts:
		if p is NetVeterans:
			return p
	return null



static func flush(g: Node, book) -> void :
	var p: = of(g)
	if p == null or not Net.tells() or not p.ng.is_live():
		book.dirty.clear()
		return
	for id in book.dirty.keys():
		var who = book.dirty[id]
		if who is Soldier and is_instance_valid(who) and (who as Soldier).record != null:
			var nid: = p.ng.id_of(who)
			if nid != 0:
				p.ng.rec([Ev.REC, nid, (who as Soldier).record.to_net()])
				p.sent += 1
	book.dirty.clear()



static func pool_changed(g: Node, book, team: int) -> void :
	var p: = of(g)
	if p == null or not Net.tells() or not p.ng.is_live():
		return
	p.ng.rec([Ev.POOL, team, _pool_data(book, team)])
	p.sent += 1


static func _pool_data(book, team: int) -> Array:
	var out: Array = []
	for r in book.pooled(team):
		out.append((r as ServiceRecord).to_net())
	return out



func host_join_events() -> Array:
	var out: Array = []
	var b = game.get_node_or_null("VeteranBook")
	if b == null:
		return out
	for team in b.pools.keys():
		out.append([Ev.POOL, int(team), _pool_data(b, int(team))])


	for v in game.vehicles:
		if v != null and is_instance_valid(v) and not v.dead and HULL_READOUT.wired(v, game):
			var nid: = ng.id_of(v)
			if nid != 0:
				out.append([Ev.HULL, nid, HULL_READOUT.crew_net(v)])
	return out


func apply_event(ev: Array) -> void :
	match int(ev[0]):
		Ev.REC:
			var s = ng.obj(int(ev[1]))
			if s != null and is_instance_valid(s) and s is Soldier:
				Veterancy.receive(game, s, ev[2])
			applied += 1
		Ev.POOL:
			Veterancy.receive_pool(game, int(ev[1]), ev[2])
			applied += 1
		Ev.HULL:
			var v = ng.obj(int(ev[1]))
			if v != null and is_instance_valid(v) and v is Vehicle:
				HULL_READOUT.crew_apply(v, ev[2])
				hulls_applied += 1


func put_event(b: StreamPeerBuffer, ev: Array) -> void :
	match int(ev[0]):
		Ev.REC, Ev.HULL:
			b.put_u32(int(ev[1]))
			b.put_var(ev[2], false)
		Ev.POOL:
			b.put_u8(int(ev[1]))
			b.put_var(ev[2], false)


func get_event(code: int, b: StreamPeerBuffer) -> Array:
	match code:
		Ev.REC, Ev.HULL:
			var id: = b.get_u32()
			var d = b.get_var(false)
			return [code, id, d if d is Dictionary else {}]
		Ev.POOL:
			var team: = b.get_u8()
			var d = b.get_var(false)
			return [code, team, d if d is Array else []]
	return []






func test_report(r: Dictionary) -> void :
	var named: = 0
	var men: = 0
	var grades: = 0

	var kitted: = 0
	var unkitted: = 0
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead:
			continue
		men += 1
		if s.record != null:
			named += 1
			grades += s.record.grade
			if not s._ladder.is_empty():
				kitted += 1
				if s._worn != clampi(s.record.grade, 0, s._ladder.size() - 1):
					unkitted += 1
	r["vet_men"] = men
	r["vet_named"] = named
	r["vet_grades"] = grades
	r["vet_applied"] = applied
	r["vet_kitted"] = kitted
	r["vet_unkitted"] = unkitted
	r["hull_card"] = _hull_cards()
	r["hull_applied"] = hulls_applied






func _hull_cards() -> Array:
	var out: Array = []
	for v in game.vehicles:
		if v == null or not is_instance_valid(v) or v.dead:
			continue
		var carded: bool = HULL_READOUT._wire.has(v.get_instance_id()) if v.net_puppet\
		else HULL_READOUT.wired(v, game)
		if not carded:
			continue
		var nid: = ng.id_of(v)
		if nid == 0:
			continue
		var names: Array = []
		for r in HULL_READOUT.crew_of(v):
			names.append((r as ServiceRecord).call_name() if r != null else "-")
		var st: Dictionary = HULL_READOUT.rearm(v)
		var t: Array = HULL_READOUT.tally_of(v)
		out.append([nid, ",".join(PackedStringArray(names)), 
			v.launcher.rounds if v.launcher != null else -1, int(st.phase), 
			snappedf(float(st.frac), 0.01), int(t[0]), int(t[1])])
	return out







static var stage_hullcard: = UserArgs.args.has("--nettest-hullcard")
var _hc_t: = 6.0
var _hc_done: = false


func _stage_hullcard(delta: float) -> void :
	if _hc_done or not ng.is_live() or game.get("supply") == null:
		return
	_hc_t -= delta
	if _hc_t > 0.0:
		return
	_hc_done = true
	var spots: Array[Vector3] = []
	for team in maxi(int(game.cfg.teams), 2):
		if not game.human_team(team):
			continue
		var base: Fob = null
		for f in game.supply.fobs:
			if is_instance_valid(f) and f.team == team and f.built:
				base = f
				break
		var near: Vector3 = base.global_position if base != null else game._home(team)
		var at: Vector3 = game._free_vehicle_spot(near + game._inward(team) * (Fob.PAD * 0.5 + 8.0), 
			spots)
		spots.append(at)
		var grad: Vehicle = game.spawn_rts_vehicle(team, at, Vehicle.Kind.GRAD)
		if grad == null or grad.launcher == null:
			continue
		grad.cancel_orders()
		grad.launcher.rounds = 0
		grad.launcher._begin_rearm()
		if base != null:
			base.ammo = maxf(base.ammo, GradLauncher.REARM_CRATES + 1.0)
		for s in game.soldiers:
			if is_instance_valid(s) and not s.dead and s.team != team and s.record != null:
				Veterancy.credit_casualty(game, s, grad)
				break


func test_finish(last: Dictionary) -> int:
	var named: = 0
	var men: = 0
	var grades: = 0
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead:
			continue
		men += 1
		if s.record != null:
			named += 1
			grades += s.record.grade
	var j_men: = int(last.get("vet_men", 0))
	var j_named: = int(last.get("vet_named", 0))
	var j_grades: = int(last.get("vet_grades", 0))
	var fails: = 0
	var ok_names: = not Veterancy.enabled or (j_men > 0 and j_named >= int(float(j_men) * 0.9))
	print("[nettest] %s  veterans: the joiner's men carry records %d of %d (host %d of %d)" % [
		"PASS" if ok_names else "FAIL", j_named, j_men, named, men])
	if not ok_names:
		fails += 1
	var ok_grades: = not Veterancy.enabled or absi(grades - j_grades) <= maxi(3, grades / 10)
	print("[nettest] %s  veterans: grades summed host %d joiner %d (records sent %d, applied %d)" % [
		"PASS" if ok_grades else "FAIL", grades, j_grades, sent, int(last.get("vet_applied", 0))])
	if not ok_grades:
		fails += 1
	var kitted: = int(last.get("vet_kitted", 0))
	var wrong: = int(last.get("vet_unkitted", 0))
	var ok_kit: = not Veterancy.enabled or not Soldier.rank_kit_on or (kitted > 0 and wrong == 0)
	print("[nettest] %s  veterans: the joiner's men wear their grade's kit, %d wrong of %d" % [
		"PASS" if ok_kit else "FAIL", wrong, kitted])
	if not ok_kit:
		fails += 1
	fails += _hull_finish(last)
	return fails






func _hull_finish(last: Dictionary) -> int:
	if not HULL_READOUT.on and not HULL_READOUT.marks_on:
		print("[nettest] SKIP  the hull card: --nohullcard --norearmmark")
		return 0
	var mine: = {}
	for e in _hull_cards():
		mine[int(e[0])] = e
	var theirs: Array = last.get("hull_card", [])
	if theirs.is_empty() or mine.is_empty():
		print("[nettest] SKIP  the hull card: no hull of a person's side on both screens (host %d, joiner %d; --nettest-hullcard stages two)"
			%[mine.size(), theirs.size()])
		return 0
	var n: = 0
	var crews: = 0
	var rounds: = 0
	var phases: = 0
	var named: = 0
	var rearming: = 0
	var bad: Array = []
	for e in theirs:
		var h = mine.get(int(e[0]))
		if h == null:
			continue
		n += 1
		if String(e[1]) == String(h[1]):
			crews += 1
		else:
			var who = ng.obj(int(e[0]))
			bad.append("crew %s / %s on a %s" % [e[1], h[1], Vehicle.Kind.keys()[int(who.kind)] if who is Vehicle else "?"])
		if String(h[1]).replace("-", "").replace(",", "") != "":
			named += 1
		if int(e[2]) == int(h[2]):
			rounds += 1
		else:
			bad.append("rounds %d / %d" % [int(e[2]), int(h[2])])
		var same: bool = int(e[3]) == int(h[3]) and (int(h[3]) != HULL_READOUT.Phase.LOAD
			or absf(float(e[4]) - float(h[4])) <= 0.2)
		if same and absi(int(e[5]) - int(h[5])) <= 1 and absi(int(e[6]) - int(h[6])) <= 1:
			phases += 1
		else:
			bad.append("re-arm %d %.2f / %d %.2f, tally %d %d / %d %d" % [int(e[3]), float(e[4]), 
				int(h[3]), float(h[4]), int(e[5]), int(e[6]), int(h[5]), int(h[6])])
		if int(h[3]) != HULL_READOUT.Phase.NONE:
			rearming += 1
	var ok: = n > 0 and crews == n and rounds == n and phases == n\
	and (named > 0 or not Veterancy.enabled)
	print("[nettest] %s  the hull card: %d hulls on both screens, crews %d, rounds %d, re-arm and tallies %d alike; %d named, %d re-arming on the host; %d HULL messages applied%s"
		%["PASS" if ok else "FAIL", n, crews, rounds, phases, named, rearming, 
			int(last.get("hull_applied", 0)), ("  (" + "; ".join(PackedStringArray(bad.slice(0, 4))) + ")")
				if not bad.is_empty() else ""])
	return 0 if ok else 1
