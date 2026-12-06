class_name NetAlerts
extends NetPart

















const KIND: = 74

const SEND_MS: = 2500
const HIGH_COMMAND: = preload("res://scripts/logistics/high_command.gd")
const HC_ALERTS: = preload("res://scripts/ui/high_command_alerts.gd")

static var stage: = UserArgs.args.has("--nettest-alerts")

var _staged: = 0
var _stage_t: = 0.0
var _side: = -1

var _put: = false


func kinds() -> Array[int]:
	return [KIND]


func reset_host() -> void :
	_staged = 0
	_stage_t = 0.0
	_put = false


func reset_client() -> void :
	HIGH_COMMAND.reset()




func host_pack(b: StreamPeerBuffer) -> int:
	if not HIGH_COMMAND.enabled or HIGH_COMMAND.board.is_empty():
		return 0
	var now: = Time.get_ticks_msec()
	var n: = 0
	for e: Dictionary in HIGH_COMMAND.board:
		var age: = now - int(e.born)
		if age > SEND_MS:
			continue
		var s = e.get("subj")
		var sid: = 0
		if s != null and is_instance_valid(s):
			sid = ng.assign_id(s)
		var at: Vector3 = e.get("at", Vector3.ZERO)
		b.put_u32(int(e.seq))
		b.put_u8(KIND)
		b.put_u8(int(e.kind))
		b.put_u8(clampi(int(e.team), 0, 255))
		b.put_float(at.x)
		b.put_float(at.y)
		b.put_float(at.z)
		b.put_u32(sid)
		b.put_u16(clampi(int(e.code), 0, 65535))
		b.put_half(clampf(float(e.secs), 0.0, 600.0))
		b.put_u16(clampi(age, 0, 65535))
		n += 1
	return n




func client_unpack(kind: int, id: int, _t: int, b: StreamPeerBuffer) -> void :
	if kind != KIND:
		return
	var k: = b.get_u8()
	var team: = b.get_u8()
	var at: = Vector3(b.get_float(), b.get_float(), b.get_float())
	var sid: = b.get_u32()
	var code: = b.get_u16()
	var secs: = b.get_half()
	var age: = b.get_u16()
	var subj = ng.obj(sid) if sid > 0 else null
	if subj != null and not is_instance_valid(subj):
		subj = null
	HIGH_COMMAND.take({"seq": id, "kind": k, "team": team, "at": at, "subj": subj, "sid": sid, "code": code, 
		"secs": secs, "born": Time.get_ticks_msec() - age})






func host_physics(delta: float) -> void :


	if Net.is_host():
		HIGH_COMMAND.watch(game, delta)
	if not stage or game.get("arena") == null:
		return
	var t0: int = int(ng.get("_test_t0")) if ng.get("_test_t0") != null else -1
	if t0 < 0 or Time.get_ticks_msec() - t0 < 8000:
		return
	_side = 1 if game.cfg != null and game.cfg.versus else 0
	_stage_t -= delta
	if _stage_t > 0.0 or _staged >= 2:
		return
	_stage_t = 4.0
	if _staged == 0:
		_staged = 1
		var foe: = (_side + 1) % 2
		var home: Vector3 = game._home(_side)
		var across: Vector3 = (game._inward(_side) as Vector3).cross(Vector3.UP).normalized()
		var b = game.spawn_bomber(foe, home - across * 60.0, home + across * 60.0)
		print("[netalerts] staged a strike of side %d over side %d's home %v: %s" % [foe, _side, home, str(b)])
		return
	_staged = 2
	var sn = game.get("supply")
	if sn == null:
		print("[netalerts] no supply net: no base to shell")
		return
	for f in sn.fobs:
		if is_instance_valid(f) and f.built and f.hp > 0.0 and f.team == _side and not f.invulnerable:
			f.take_blast(f.max_hp() * 0.04, f.global_position + Vector3(9.0, 0.0, 0.0))
			print("[netalerts] shelled side %d's base at %v (hp %.0f)" % [_side, f.global_position, f.hp])
			return


	if not _put:
		_put = true
		var b = _put_base(sn)
		if b != null:
			print("[netalerts] side %d had no base to shell: one put down at %v, shelled next" % [_side, b.global_position])
			_staged = 1
			return
	print("[netalerts] side %d has no base to shell" % _side)



func _put_base(sn) -> Variant:
	var near: Vector3 = game._home(_side)
	sn.credit(_side, 6000.0)
	for r: float in [70.0, 100.0, 140.0, 180.0, 230.0, 290.0]:
		for k in 16:
			var q: Vector3 = near + Vector3(cos(TAU * float(k) / 16.0), 0.0, sin(TAU * float(k) / 16.0)) * r
			if sn.placement_error(q, _side, true) == "":
				return _raised(sn, q)


	var half: float = float(game.arena.half) if game.get("arena") != null else 600.0
	var best: = Vector3.INF
	var bd: = INF
	var x: = - half + 20.0
	while x < half - 20.0:
		var z: = - half + 20.0
		while z < half - 20.0:
			var q: = Vector3(x, 0.0, z)
			var d: = q.distance_squared_to(near)
			if d < bd and sn.placement_error(q, _side, true) == "":
				bd = d
				best = q
			z += 40.0
		x += 40.0
	return _raised(sn, best) if best != Vector3.INF else null





func _raised(sn, q: Vector3) -> Variant:
	var b = sn.build_fob(q, _side, true)
	if b != null and not b.built:
		game._medic_finish(b.site_cell, b)
	return b



func test_report(r: Dictionary) -> void :
	if not stage:
		return
	var mine: int = int(game.player_team)
	var took: Array = []
	for e: Dictionary in HIGH_COMMAND.board:
		took.append([int(e.seq), int(e.kind), int(e.team), 1 if e.get("subj") != null else 0])
	var seen: Array = []
	var cmd = game.get("command")
	if cmd != null and is_instance_valid(cmd):
		var hc = cmd.get("_hc_alerts")
		if hc != null and is_instance_valid(hc):
			seen = (hc.shown as Array).duplicate()
	r["alerts"] = [mine, took, seen]


func test_finish(last: Dictionary) -> int:
	if not stage:
		return 0
	var rep = last.get("alerts")
	if not (rep is Array) or (rep as Array).size() < 3:
		print("[nettest] FAIL  HIGH COMMAND'S ALERTS: the joiner sent no report")
		return 1
	var side: = int(rep[0])
	var took: = {}
	for x in rep[1]:
		took[int(x[0])] = x
	var shown: = {}
	for x in rep[2]:
		shown[int(x[0])] = x
	var want: Array = []
	for e: Dictionary in HIGH_COMMAND.board:
		if int(e.team) == side:
			want.append(e)
	var kinds: = {}
	for e: Dictionary in want:
		kinds[int(e.kind)] = true
	var missing: = 0
	var unshown: = 0
	var wrong: = 0
	var unbound: = 0
	var front: = game.get("campaign") != null
	for e: Dictionary in want:
		var x = took.get(int(e.seq))
		if x == null:
			missing += 1
			continue
		if int(x[1]) != int(e.kind) or int(x[2]) != int(e.team):
			wrong += 1
		if int(x[3]) == 0 and e.get("subj") != null and is_instance_valid(e.subj):
			unbound += 1
		if HC_ALERTS.shows(int(e.kind), front) and not shown.has(int(e.seq)):
			unshown += 1
	var others: = 0
	for k in shown:
		if int(shown[k][2]) != side:
			others += 1
	var lines: = [
		[kinds.has(HIGH_COMMAND.Kind.AIR_STRIKE), "HIGH COMMAND'S ALERTS: the strike over side %d raised AIR STRIKE INBOUND on the host's board" % side], 
		[kinds.has(HIGH_COMMAND.Kind.BASE_HIT), "...the shelled base raised BASE UNDER ATTACK on the host's board"], 
		[missing == 0 and want.size() >= 2, "...every alert of side %d reached the joiner's board (%d of %d, none missing)" % [side, want.size() - missing, want.size()]], 
		[wrong == 0, "...each with the host's kind and side (%d wrong)" % wrong], 
		[unbound == 0, "...each with its thing found on the joiner (%d not found)" % unbound], 
		[unshown == 0, "...each shown on the joiner's screen (%d not shown)" % unshown], 
		[others == 0, "...and nothing of another side's shown there (%d)" % others], 
	]
	var fails: = 0
	for l in lines:
		print("[nettest] %s  %s" % ["PASS" if bool(l[0]) else "FAIL", String(l[1])])
		if not bool(l[0]):
			fails += 1
	return fails
