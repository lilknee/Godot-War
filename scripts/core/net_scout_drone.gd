class_name NetScoutDrone
extends NetPart




















enum K{STATE = 112}
const EVERY_MS: = 1000
const RECON_TEAM: = preload("res://scripts/units/recon_team.gd")
const SCOUT_DRONE: = preload("res://scripts/weapons/scout_drone.gd")
const STRIKE_EYES: = preload("res://scripts/logistics/strike_eyes.gd")

static var stage: = UserArgs.args.has("--nettest-scoutdrone")

const STAGE_AFTER: = 2.0

var _sent_at: = -1000000
var applied: = 0
var made: = 0

var _t: = STAGE_AFTER
var _staged: = false
var _brain = null

var _sent: = false
var _next_ms: = 0
var _first_ms: = 0
var _sent_at_point: = Vector3.INF


func kinds() -> Array[int]:
	return [K.STATE]


func reset_host() -> void :
	_sent_at = -1000000


func reset_client() -> void :
	applied = 0


func host_pack(b: StreamPeerBuffer) -> int:
	if SCOUT_DRONE.live_all.is_empty():
		return 0
	var rows: Array = []
	var any_out: = false
	for d in SCOUT_DRONE.live_all:
		if not is_instance_valid(d) or d.net_puppet or d.pair == null or not is_instance_valid(d.pair):
			continue
		var sn = d.pair.sniper
		if sn == null or not is_instance_valid(sn):
			continue
		var id: = int(ng.id_of(sn))
		if id <= 0:
			continue
		rows.append([id, d])
		if d.state != SCOUT_DRONE.State.STOWED:
			any_out = true
	if rows.is_empty():
		return 0
	var now: = Time.get_ticks_msec()
	if not any_out and now - _sent_at < EVERY_MS:
		return 0
	_sent_at = now
	var n: = mini(rows.size(), 32)
	b.put_u32(0)
	b.put_u8(K.STATE)
	b.put_u8(n)
	for i in n:
		var d = rows[i][1]
		var p: Vector3 = d.global_position
		b.put_u32(int(rows[i][0]))
		b.put_u8(int(d.state))
		b.put_float(p.x)
		b.put_float(p.y)
		b.put_float(p.z)
		b.put_u8(int(round(fposmod(float(d._yaw), TAU) / TAU * 255.0)) & 255)
		b.put_u16(clampi(int(round(float(d.battery) * 10.0)), 0, 65535))
		b.put_u16(clampi(int(round(float(d.ready_in) * 10.0)), 0, 65535))
	return 1


func client_unpack(kind: int, _id: int, _t: int, b: StreamPeerBuffer) -> void :
	if kind != K.STATE:
		return
	applied += 1
	var n: = b.get_u8()
	for i in n:
		var id: = b.get_u32()
		var st: = b.get_u8()
		var p: = Vector3(b.get_float(), b.get_float(), b.get_float())
		var yaw: = float(b.get_u8()) / 255.0 * TAU
		var batt: = float(b.get_u16()) / 10.0
		var ready: = float(b.get_u16()) / 10.0
		var sn = ng.obj(id)
		if not (sn is Soldier) or not is_instance_valid(sn):
			continue
		var t = RECON_TEAM.of(sn)
		if t == null:
			continue
		var had: bool = t.drone != null and is_instance_valid(t.drone)
		var d = t.the_drone(st != SCOUT_DRONE.State.STOWED or had)
		if d == null:
			continue
		if not had:
			made += 1
		d.net_apply(p, yaw, st, batt)
		d.ready_in = ready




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
	print("[nettest] host: a recon pair of side %d by its home, for its drone: %s" % [side, 
		"put down" if _brain != null else "could not be put down"])


func client_physics(_rt: int) -> void :
	if not stage or _sent:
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
			_sent = true
			print("[nettest] child: no command layer of the joiner's own in 40 s, so no drone order")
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
	_sent_at_point = t.spotter.global_position + game._inward(int(cl.team)) * 70.0
	_sent_at_point.y = 0.0
	_sent = cl.recon_drone(0, _sent_at_point)
	cl.selected_men = keep
	print("[nettest] child: DRONE for the recon pair of side %d to (%.0f, %.0f): %s" % [t.team, _sent_at_point.x, 
		_sent_at_point.z, "sent" if _sent else "not sent"])


func test_report(r: Dictionary) -> void :
	var rows: Array = []
	var cl = game.get("command")
	var my_team: int = int(cl.team) if cl != null and is_instance_valid(cl) else -1
	for d in SCOUT_DRONE.live_all:
		if not is_instance_valid(d) or not d.net_puppet or d.pair == null or not is_instance_valid(d.pair):
			continue
		var sn = d.pair.sniper
		if sn == null or not is_instance_valid(sn):
			continue
		var p: Vector3 = d.global_position
		var lit: = -1
		if int(d.team) == my_team and d.airborne:
			lit = 1 if STRIKE_EYES.sees(game, my_team, Vector3(p.x, 0.0, p.z)) else 0
		rows.append([int(ng.id_of(sn)), int(d.state), p.x, p.y, p.z, lit])
	r["scout_drones"] = rows
	r["scout_sent"] = 1 if _sent else 0
	r["scout_made"] = made


func test_finish(last: Dictionary) -> int:
	var theirs: = {}
	for e in last.get("scout_drones", []):
		if e is Array and (e as Array).size() >= 6:
			theirs[int(e[0])] = e
	var mine: Array = []
	for d in SCOUT_DRONE.live_all:
		if is_instance_valid(d) and not d.net_puppet and d.pair != null and is_instance_valid(d.pair)\
		and d.state != SCOUT_DRONE.State.STOWED:
			mine.append(d)
	if not stage and mine.is_empty() and theirs.is_empty():
		print("[nettest] SKIP  the scout drone: none up on either screen (--nettest-scoutdrone stages one)")
		return 0
	var fails: = 0
	var host_team: = -1
	var host_d = null
	if _brain != null and is_instance_valid(_brain) and is_instance_valid(_brain.body):
		var t = RECON_TEAM.of(_brain.body)
		if t != null and t.drone != null and is_instance_valid(t.drone):
			host_d = t.drone
			host_team = int(t.team)
	if stage:
		var up: bool = host_d != null and int(host_d.flights) >= 1
		print("[nettest] %s  the scout drone: the joiner's DRONE was %s and the host's pair's drone %s" % [
			"PASS" if up and int(last.get("scout_sent", 0)) == 1 else "FAIL", 
			"sent" if int(last.get("scout_sent", 0)) == 1 else "never sent", 
			("up, %s" % SCOUT_DRONE.STATE_NAME[int(host_d.state)]) if up else "never went up"])
		if not (up and int(last.get("scout_sent", 0)) == 1):
			fails += 1
	var near: = 0
	var copies: = 0
	var worst: = 0.0
	for d in mine:
		var id: = int(ng.id_of(d.pair.sniper))
		var e = theirs.get(id)
		if e == null:
			continue
		copies += 1
		var gap: = Vector3(float(e[2]), float(e[3]), float(e[4])).distance_to(d.global_position)
		worst = maxf(worst, gap)

		if gap < 25.0:
			near += 1
	var ok: = not mine.is_empty() and copies == mine.size() and near == copies
	print("[nettest] %s  the scout drone: the joiner's screen has %d of the host's %d drones up, %d where the host's are (worst %.1f m)" % [
		"PASS" if ok else "FAIL", copies, mine.size(), near, worst])
	if not ok:
		fails += 1
	if stage and host_team >= 0:
		var lit_ok: = false
		for e in last.get("scout_drones", []):
			if e is Array and (e as Array).size() >= 6 and int(e[5]) == 1:
				lit_ok = true
		print("[nettest] %s  the scout drone: the joiner's screen has the ground under its own drone in sight" % [
			"PASS" if lit_ok else "FAIL"])
		if not lit_ok:
			fails += 1
	return fails
