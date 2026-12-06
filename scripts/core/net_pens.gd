class_name NetPens
extends NetPart































enum K{PENS = 35}
enum Ev{TAKEN_IN = 254}
const EVERY_MS: = 500

const NOTES: = 6

var _sent_at: = -1000000
var _sent_n: = -1


var _view: Array = []
var _view_at: = 0
var _note_last: = -1
var applied: = 0
var notes_applied: = 0



var _stage: = UserArgs.args.has("--nettest-pens")
var _staged: = -1


var _stage_taken: = UserArgs.args.has("--nettest-taken")
var _taken_staged: = -1
var _taken_man: Soldier = null
var taken_sent: = 0
var taken_applied: = 0
var taken_fig: = -1
var taken_captor: = -1


func kinds() -> Array[int]:
	return [K.PENS]


func event_range() -> Vector2i:
	return Vector2i(Ev.TAKEN_IN, Ev.TAKEN_IN)



static func of(g: Node) -> NetPens:
	var n = g.get("net_game") if g != null else null
	if n == null or not is_instance_valid(n):
		return null
	for p in n.parts:
		if p is NetPens:
			return p
	return null




func reset_host() -> void :
	_sent_at = -1000000
	_sent_n = -1
	taken_sent = 0




func ev_taken_in(captor: int, lost: int, base_at: Vector3, fig: int, who: String, rv_at: Vector3, 
		rv_r: float, secs: float) -> void :
	if not ng.is_live():
		return
	taken_sent += 1
	ng.rec([Ev.TAKEN_IN, captor, lost, base_at, fig, who, rv_at, rv_r, secs])


func apply_event(ev: Array) -> void :
	if int(ev[0]) != Ev.TAKEN_IN:
		return
	taken_applied += 1
	taken_fig = int(ev[4])
	taken_captor = int(ev[1])
	var intel = PrisonerIntel.of(game)
	if intel != null:
		intel.taken_in(int(ev[1]), int(ev[2]), ev[3], int(ev[4]), String(ev[5]), ev[6], 
			float(ev[7]), float(ev[8]))


func put_event(b: StreamPeerBuffer, ev: Array) -> void :
	if int(ev[0]) != Ev.TAKEN_IN:
		return
	b.put_u8(int(ev[1]))
	b.put_u8(int(ev[2]))
	NetGame._v3(b, ev[3])
	b.put_u16(clampi(int(ev[4]), 0, 65535))
	b.put_utf8_string(String(ev[5]))
	NetGame._v3(b, ev[6])
	b.put_float(float(ev[7]))
	b.put_float(float(ev[8]))


func get_event(code: int, b: StreamPeerBuffer) -> Array:
	if code != Ev.TAKEN_IN:
		return []
	var captor: = b.get_u8()
	var lost: = b.get_u8()
	var base_at: = NetGame._gv3(b)
	var fig: = b.get_u16()
	var who: = b.get_utf8_string()
	var rv_at: = NetGame._gv3(b)
	var r: = b.get_float()
	var secs: = b.get_float()
	return [code, captor, lost, base_at, fig, who, rv_at, r, secs]


func _live_pens() -> Array:
	var out: Array = []
	var sur = game.get("surrender")
	if sur == null or sur.pens == null:
		return out
	for p in sur.pens.pens:
		if not (p as PrisonerPens.Pen).members.is_empty():
			out.append(p)
	return out


func host_pack(b: StreamPeerBuffer) -> int:
	var sur = game.get("surrender")
	if sur == null or sur.pens == null:
		return 0
	var pens: PrisonerPens = sur.pens
	var live: = _live_pens()
	var now: = Time.get_ticks_msec()
	if live.size() == _sent_n and now - _sent_at < EVERY_MS:
		return 0
	_sent_at = now
	_sent_n = live.size()
	b.put_u32(0)
	b.put_u8(K.PENS)
	var n: = mini(live.size(), 255)
	b.put_u8(n)
	var teams: = Game.TEAM_NAME.size()
	for i in n:
		var pen: PrisonerPens.Pen = live[i]
		b.put_u16(pen.id & 65535)
		b.put_u8(pen.team)
		b.put_float(pen.at.x)
		b.put_float(pen.at.z)
		b.put_u8(mini(pen.members.size(), 255))
		b.put_u8((1 if pen.holds else 0) | (2 if pens._raid_on(pen) else 0))
		b.put_float(0.0 if pen.holds else clampf(pen.leave_at - sur._clock, 0.0, 9999.0))
		for t in teams:
			var at_t: float = float(pen.seen_t.get(t, - INF))
			b.put_float(clampf(sur._clock - at_t, 0.0, 99999.0) if at_t > - INF else -1.0)
			b.put_u8(mini(int(pen.seen_n.get(t, 0)), 255))
	var notes: Array = pens.notes
	var k: = mini(notes.size(), NOTES)
	b.put_u8(k)
	for j in range(notes.size() - k, notes.size()):
		var e: Dictionary = notes[j]
		b.put_u32(int(e.n))
		b.put_u8(int(e.team))
		b.put_u8(int(e.kind))
		b.put_utf8_string(String(e.text))
	return 1


func host_physics(_delta: float) -> void :


	if _stage_taken and _taken_staged < 0 and ng.test_running() and ng._test_t0 >= 0\
	and Time.get_ticks_msec() - ng._test_t0 >= 12000:
		_taken_staged = 0
		_stage_walk_in()
	if not _stage or _staged >= 0 or not ng.test_running():
		return
	if ng._test_t0 < 0 or Time.get_ticks_msec() - ng._test_t0 < 4000:
		return
	_staged = 0
	var sur = game.get("surrender")
	if sur == null or sur.pens == null or not PrisonerPens.enabled:
		print("[nettest] host: no pens to stage them in (--nopens?)")
		return
	var at: = Vector3.INF
	for o in game.soldiers:
		var s: = o as Soldier
		if s != null and is_instance_valid(s) and s.team == 0 and not s.dead and not s.downed\
		and not s.below and not s.stowed() and not s.surrendered:
			at = s.global_position + Vector3(5.0, 0.0, 5.0)
			break
	if at == Vector3.INF:
		return
	for o in game.soldiers:
		if _staged >= 3:
			break
		var s: = o as Soldier
		if s == null or not is_instance_valid(s) or s.team != 1 or s.dead or s.downed or s.below\
		or s.stowed() or s.surrendered:
			continue
		s.global_position = sur._free(at + Vector3(float(_staged) * 1.8, 0.0, 0.0))
		s.reset_physics_interpolation()
		if not sur.force(s):
			continue
		var c = sur.record_of(s)
		if c != null:
			sur.pens.hand_in(c, sur.pens.field_pen(c))
			_staged += 1
	print("[nettest] host: %d of side 1's men put in a pen of side 0's" % _staged)






const STAGE_OUT: = 24.0


func _stage_walk_in() -> void :
	var sur = game.get("surrender")
	if sur == null or sur.get("walk") == null or game.map == null or ng.command == null:
		print("[nettest] host: no surrender layer to stage a walk in with")
		return
	if not PrisonerWalk.enabled:
		print("[nettest] host: the simple road is off (--oldprisoners): nothing to stage")
		return
	var jt: int = ng.command._joiner_team()
	var home: Vector3 = game._home(jt)
	var base = sur.pens._nearest_base(jt, home) if sur.pens != null else null
	if base == null:



		base = _stake_base(jt, home)
	if base == null:
		print("[nettest] host: the joiner's side has no built base to walk a prisoner into")
		return
	var bp: Vector3 = base.global_position
	var spot: = Vector3.INF
	var w = game.arena.water if game.arena != null else null
	for d in [STAGE_OUT, STAGE_OUT + 12.0, STAGE_OUT + 24.0]:
		for k in 12:
			var dir: = Vector3(cos(float(k) * TAU / 12.0), 0.0, sin(float(k) * TAU / 12.0))
			var p: Vector3 = bp + dir * float(d)
			p.y = 0.0
			if not game.map.covers(p) or game.map.is_solid_world(p):
				continue
			if w != null and w.wet(Vector2(p.x, p.z), 2.0):
				continue
			if game.trench != null and game.trench.contains_point(p):
				continue
			var clear: = true
			for s in game.soldiers:
				if not is_instance_valid(s) or s.dead or s.retired:
					continue
				if Vector2(s.global_position.x - p.x, s.global_position.z - p.z).length() < 6.0:
					clear = false
					break
			if clear:
				spot = p
				break
		if spot != Vector3.INF:
			break
	if spot == Vector3.INF:
		print("[nettest] host: no open ground near the joiner's base to stage a prisoner on")
		return


	var mb = game._spawn_rts_man(1 - jt if jt >= 0 else 1, Vector3(spot.x, 0.0, spot.z), 
		SoldierClass.Kind.RIFLEMAN)
	var man: Soldier = mb.body if mb != null else null
	if man == null:
		print("[nettest] host: no rifleman of the joiner's enemy could be stood up as a prisoner")
		return
	man.brain.clear_order(true)
	man.halt()

	var to_base: = bp - spot
	to_base.y = 0.0
	to_base = to_base.normalized() if to_base.length_squared() > 0.01 else Vector3.FORWARD
	var side: = Vector3(to_base.z, 0.0, - to_base.x)
	var stood: = 0
	for k in 2:
		var at: Vector3 = spot + to_base * 6.0 + side * (float(k) - 0.5) * 3.0
		var b = game._spawn_rts_man(jt, Vector3(at.x, 0.0, at.z), SoldierClass.Kind.RIFLEMAN)
		if b != null:
			b.clear_order(true)
			stood += 1
	var gave: bool = sur.force(man)
	var c = sur.record_of(man)
	_taken_man = man
	print("[nettest] host: a man of side %d put %.0f m out from the joiner's base, his hands up: %s; %d of the joiner's men beside him; %s"
		%[man.team, Vector2(bp.x - spot.x, bp.z - spot.z).length(), 
			"yes" if gave and c != null else "could not be made to give up", stood, 
			("walking in" if c != null and c.phase == Surrender.Phase.WALK else "not yet walking")])



func _stake_base(team: int, near: Vector3) -> Node:
	var net = game.get("supply")
	if net == null or not is_instance_valid(net):
		return null
	net.credit(team, float(net.fob_price(team)))



	for r: float in [120.0, 140.0, 100.0, 160.0, 180.0]:
		for k in 24:
			var a: = TAU * float(k) / 24.0
			var at: Vector3 = near + Vector3(cos(a), 0.0, sin(a)) * r
			if String(net.placement_error(at, team, true)) != "":
				continue
			var f = net.build_fob(at, team, true)
			if f != null:
				f._raise()
				print("[nettest] host: a base staked for the joiner's side at (%.0f, %.0f) and raised" % [at.x, at.z])
				return f
	return null




func reset_client() -> void :
	_view.clear()
	_note_last = -1
	applied = 0
	notes_applied = 0
	taken_applied = 0
	taken_fig = -1
	taken_captor = -1


func client_unpack(kind: int, _id: int, _t: int, b: StreamPeerBuffer) -> void :
	if kind != K.PENS:
		return
	var n: = b.get_u8()
	var teams: = Game.TEAM_NAME.size()
	var out: Array = []
	for i in n:
		var e: = {"id": b.get_u16(), "team": b.get_u8()}
		var x: = b.get_float()
		var z: = b.get_float()
		e["at"] = Vector3(x, 0.0, z)
		e["n"] = b.get_u8()
		var fl: = b.get_u8()
		e["holds"] = (fl & 1) != 0
		e["fight"] = (fl & 2) != 0
		e["left"] = b.get_float()
		var seen: = {}
		for t in teams:
			var ago: = b.get_float()
			var sn: = b.get_u8()
			if ago >= 0.0:
				seen[t] = [ago, sn]
		e["seen"] = seen
		out.append(e)
	_view = out
	_view_at = Time.get_ticks_msec()
	applied += 1
	var k: = b.get_u8()
	var first: = _note_last < 0
	var top: = maxi(_note_last, 0)
	var book = Veterancy.book(game)
	for j in k:
		var serial: = int(b.get_u32())
		var team: = b.get_u8()
		var nk: = b.get_u8()
		var text: = b.get_utf8_string()
		if not first and serial > _note_last and book != null:
			book.note(team, text, nk)
			notes_applied += 1
		top = maxi(top, serial)
	_note_last = top



static func view(g: Node, team: int) -> Array:
	var me: = of(g)
	return me._view_for(team) if me != null else []


func _view_for(team: int) -> Array:
	var out: Array = []
	var since: = float(Time.get_ticks_msec() - _view_at) * 0.001
	var sh = game.get("shroud")
	for e in _view:
		if int(e.n) <= 0:
			continue
		if int(e.team) == team:
			out.append({"at": e.at, "n": int(e.n), "own": true, "moving": false, 
				"left": 0.0 if bool(e.holds) else maxf(float(e.left) - since, 0.0), 
				"holds": bool(e.holds), "fight": bool(e.fight)})
			continue
		if sh == null or not is_instance_valid(sh):
			out.append({"at": e.at, "n": int(e.n), "own": false, "moving": false, "stale": false, 
				"ago": 0.0})
			continue
		var s: Array = (e.seen as Dictionary).get(team, [])
		if s.is_empty() or sh.explored_at(e.at) < FogOfWar.EXPLORED_SHOW:
			continue
		var ago: float = float(s[0]) + since
		out.append({"at": e.at, "n": int(s[1]), "own": false, "moving": false, 
			"stale": ago > 3.0 and ago > PrisonerPens.WINDOW, "ago": ago})
	return out




func test_report(r: Dictionary) -> void :
	var men: = 0
	for e in _view:
		men += int(e.n)
	r["pens"] = _view.size()
	r["pens_men"] = men
	r["pens_applied"] = applied
	r["pens_notes"] = notes_applied


	var sup = game.get("supply")
	var bal: float = float(sup.balance(int(game.get("player_team"))))\
	if sup != null and is_instance_valid(sup) and sup.has_method("balance") else -1.0
	r["taken"] = [taken_applied, taken_fig, taken_captor, PrisonerIntel.reveals_applied, PrisonerIntel.plates_shown, bal]




func _test_finish_taken(last: Dictionary) -> int:
	var sur = game.get("surrender")
	var walk = sur.get("walk") if sur != null else null
	var host_in: int = int(walk.taken_in) if walk != null else 0
	var t: Array = last.get("taken", [0, -1, -1, 0, 0, -1.0])
	var j_in: = int(t[0])
	var j_fig: = int(t[1])
	var j_rev: = int(t[3])
	var j_bal: = float(t[5])
	if host_in == 0:
		if _stage_taken:
			var why: = "the staged man never arrived"
			if _taken_man == null:
				why = "nothing was staged (see the host's line above)"
			elif is_instance_valid(_taken_man) and _taken_man.surrendered and not _taken_man.retired:
				var c = sur.record_of(_taken_man)
				why = "the staged man is still on his way (%s, %.0f m to go)" % [
					Surrender.PHASE_NAME[int(c.phase)] if c != null else "no record", 
					Vector2(_taken_man.global_position.x - c.dest.x, _taken_man.global_position.z - c.dest.z).length()
						if c != null and c.dest != Vector3.INF else -1.0]
			elif is_instance_valid(_taken_man) and not _taken_man.surrendered:
				why = "the staged man was freed or let go before he got there"
			print("[nettest] FAIL  taken in: none on the host: %s (joiner applied %d)" % [why, j_in])
			return 1
		print("[nettest] SKIP  taken in: none on the host (joiner applied %d)" % j_in)
		return 0
	var fails: = 0
	var ok1: bool = j_in >= 1 and j_in <= host_in and j_fig == int(walk.last_paid)
	print("[nettest] %s  taken in: the joiner got TAKEN_IN %d of the host's %d, the figure %d as the host paid %d%s" % [
		"PASS" if ok1 else "FAIL", j_in, host_in, j_fig, int(walk.last_paid), 
		", staged" if _stage_taken else ""])
	fails += 0 if ok1 else 1
	var jt: int = ng.command._joiner_team() if ng.command != null else -1
	var j_cap: = int(t[2])
	if j_cap == jt:
		var ok2: bool = j_rev >= 1
		print("[nettest] %s  intel leaked: the joiner's reveal ran %d (its side took him)" % [
			"PASS" if ok2 else "FAIL", j_rev])
		fails += 0 if ok2 else 1
	else:
		print("[nettest] SKIP  intel leaked: the joiner's side (%d) did not take him (side %d did); its screen owes no reveal" % [
			jt, j_cap])
	var cfg = game.get("cfg")
	var sup = game.get("supply")
	if cfg != null and cfg.mode == MatchConfig.Mode.CAMPAIGN:
		print("[nettest] SKIP  taken in, the purse: ONE MAP's bounty is the paper's (CampaignPrisoners._book), carried by the campaign's own snapshots")
	elif sup == null or not is_instance_valid(sup) or jt < 0 or j_bal < 0.0:
		print("[nettest] SKIP  taken in, the purse: no economy on the wire to read")
	else:
		var h_bal: float = float(sup.balance(jt))
		var tol: float = maxf(40.0, h_bal * 0.1)
		var ok3: bool = absf(h_bal - j_bal) <= tol
		print("[nettest] %s  taken in, the purse: the joiner's side reads %d on the joiner, %d on the host (within %d)" % [
			"PASS" if ok3 else "FAIL", int(j_bal), int(h_bal), int(tol)])
		fails += 0 if ok3 else 1
	return fails


func test_finish(last: Dictionary) -> int:
	var taken_fails: = _test_finish_taken(last)
	var live: = _live_pens()
	var men: = 0
	for p in live:
		men += (p as PrisonerPens.Pen).members.size()
	var jp: = int(last.get("pens", 0))
	var jm: = int(last.get("pens_men", 0))
	var jn: = int(last.get("pens_notes", 0))
	if live.is_empty() and jp == 0 and not _stage:
		print("[nettest] SKIP  pens: none held on the host (joiner %d, %d entries applied)" % [
			jp, int(last.get("pens_applied", 0))])
		return taken_fails

	var ok: = absi(live.size() - jp) <= 1 and absi(men - jm) <= 2 and int(last.get("pens_applied", 0)) > 0

	if _stage:
		ok = ok and _staged > 0 and not live.is_empty() and jp > 0 and jn > 0
	print("[nettest] %s  pens host %d (%d men) joiner %d (%d men), the bounty's lines read on the joiner %d%s" % [
		"PASS" if ok else "FAIL", live.size(), men, jp, jm, jn, 
		", %d staged" % _staged if _stage else ""])
	return (0 if ok else 1) + taken_fails
