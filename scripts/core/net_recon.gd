class_name NetRecon
extends NetPart



















const RECON_TEAM: = preload("res://scripts/units/recon_team.gd")

static var stage: = UserArgs.args.has("--nettest-recon")


const STAGE_AFTER: = 2.0


var _t: = STAGE_AFTER
var _staged: = false
var _brain = null

var _step: = 0
var _next_ms: = 0
var _first_ms: = 0
var _sent_stealth: = false
var _sent_scope: = false
var _sent_fire: = false


func host_physics(delta: float) -> void :
	if not stage or _staged or game.get("arena") == null or (game.soldiers as Array).is_empty():
		return
	_t -= delta
	if _t > 0.0:
		return
	_staged = true
	var side: int = ng.team_of_peer(0)
	var home: Vector3 = game._home(side)
	var at: Vector3 = game._free_spot(home + game._inward(side) * 14.0)
	_brain = game.spawn_recon(side, at)
	print("[nettest] host: a recon pair of side %d by its home: %s" % [side, 
		"put down" if _brain != null else "could not be put down"])


func client_physics(_rt: int) -> void :
	if not stage or _step >= 4:
		return
	var now: = Time.get_ticks_msec()
	if _first_ms == 0:
		_first_ms = now
	if now < _next_ms:
		return
	_next_ms = now + 1500
	var cl = game.get("command")
	if cl == null or not is_instance_valid(cl) or cl.spectating:
		if now - _first_ms > 40000:
			_step = 4
			print("[nettest] child: no command layer of the joiner's own in 40 s, so no recon orders")
		return
	var t = null
	for s in game.soldiers:
		if is_instance_valid(s) and not s.dead and s.team == int(cl.team) and s.recon_team != null\
		and is_instance_valid(s.recon_team) and s.recon_team.sniper == s:
			t = s.recon_team
			break
	if t == null:
		return
	var held: Array = []
	for m in [t.sniper, t.spotter]:
		if m != null and is_instance_valid(m) and m.brain is SoldierBrain:
			held.append(m.brain)
	if held.size() < 2:
		return
	var keep: Array = cl.selected_men
	cl.selected_men = held
	var at: Vector3 = t.sniper.global_position + Vector3(0.0, 1.2, 0.0)\
	+ game._inward(int(cl.team)) * 60.0
	match _step:
		0:
			_sent_stealth = cl.recon_order(true)
			print("[nettest] child: STEALTH for the recon pair of side %d: %s" % [t.team, 
				"sent" if _sent_stealth else "not sent"])
		1:
			_sent_scope = cl.scope_net(0, Vector3.INF) and cl.scope_net(1, at)
			print("[nettest] child: the scope taken and laid: %s" % ("sent" if _sent_scope else "not sent"))
		2:
			_sent_fire = cl.scope_net(2, at)
			print("[nettest] child: the scope's round: %s" % ("sent" if _sent_fire else "not sent"))
		3:
			cl.scope_net(3, Vector3.INF)
	cl.selected_men = keep
	_step += 1


func test_report(r: Dictionary) -> void :
	var pairs: Array = []
	for t in RECON_TEAM.teams:
		if not is_instance_valid(t) or t.sniper == null or not is_instance_valid(t.sniper):
			continue
		pairs.append([int(ng.id_of(t.sniper)), int(t.stealth), int(t.sniper.concealed), 
			int(t.spotter.concealed) if t.spotter != null and is_instance_valid(t.spotter) else -1])
	r["recon_pairs"] = pairs
	r["recon_sent"] = [int(_sent_stealth), int(_sent_scope), int(_sent_fire)]


func test_finish(last: Dictionary) -> int:
	var theirs: = {}
	for e in last.get("recon_pairs", []):
		if e is Array and (e as Array).size() >= 4:
			theirs[int(e[0])] = e
	var mine: Array = []
	for t in RECON_TEAM.teams:
		if is_instance_valid(t) and not t.net_copy and t.sniper != null and is_instance_valid(t.sniper):
			mine.append(t)
	if mine.is_empty() and theirs.is_empty():
		print("[nettest] SKIP  the recon squad: no pair on either screen (--nettest-recon stages one)")
		return 0
	var fails: = 0
	var seen: = 0
	var same: = 0
	var bad: Array = []
	for t in mine:
		var id: = int(ng.id_of(t.sniper))
		var e = theirs.get(id)
		if e == null:
			bad.append("%d not there" % id)
			continue
		seen += 1
		if int(e[1]) == int(t.stealth) and int(e[2]) == int(t.sniper.concealed):
			same += 1
		else:
			bad.append("%d host stealth %d hidden %d, joiner %d %d" % [id, int(t.stealth), 
				int(t.sniper.concealed), int(e[1]), int(e[2])])
	var ok: = seen == mine.size() and same == seen
	print("[nettest] %s  the recon squad: the joiner's screen has %d of the host's %d pairs, %d alike (stealth, hidden)%s" % [
		"PASS" if ok else "FAIL", seen, mine.size(), same, 
		"" if bad.is_empty() else ": " + "; ".join(PackedStringArray(bad.slice(0, 4)))])
	if not ok:
		fails += 1
	if not stage:
		return fails
	var sent: Array = last.get("recon_sent", [0, 0, 0])
	var host = RECON_TEAM.of(_brain.body) if _brain != null and is_instance_valid(_brain)\
	and is_instance_valid(_brain.body) else null
	var hidden_ok: bool = int(sent[0]) == 1 and host != null and host.stealth
	print("[nettest] %s  the recon squad: the joiner's STEALTH was %s and the host's pair %s" % [
		"PASS" if hidden_ok else "FAIL", "sent" if int(sent[0]) == 1 else "never sent", 
		"in stealth" if host != null and host.stealth else "not in stealth"])
	if not hidden_ok:
		fails += 1
	var shots: int = int(host.shots) if host != null else 0
	var fire_ok: bool = int(sent[1]) == 1 and int(sent[2]) == 1 and shots >= 1 and not host.scoped
	print("[nettest] %s  the recon squad's scope: taken %s, fired %s, the host's sniper %d round(s) through it, %s" % [
		"PASS" if fire_ok else "FAIL", "yes" if int(sent[1]) == 1 else "no", 
		"yes" if int(sent[2]) == 1 else "no", shots, 
		"given back" if host != null and not host.scoped else "still on it"])
	if not fire_ok:
		fails += 1
	return fails
