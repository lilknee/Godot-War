class_name NetAtgm
extends NetPart




























const SITE: = preload("res://scripts/units/atgm_site.gd")
static var by_button: = UserArgs.args.has("--nettest-atgm-button")
static var stage: = UserArgs.args.has("--nettest-atgm") or UserArgs.args.has("--nettest-atgm-button")


const STAGE_AFTER: = 2.0


const GUNNER_GRADE: = 2

const DISTS: = [170.0, 140.0, 115.0, 95.0]


var _t: = STAGE_AFTER
var _staged: = false
var _brain = null
var _team = null
var _tank = null
var _tank_put: = false
var _tank_why: = ""
var _trench_mid: = Vector3.INF

var _placed: = false
var _sent: = false
var _tries: = 0



var _site_seen: = {}
var _j_rise: = 0.0
var _j_stand: = false

var _set_ups_seen: = 0
var _next_try: = 0
var _first_ms: = 0


func host_physics(delta: float) -> void :
	if not stage or game.get("arena") == null or (game.soldiers as Array).is_empty():
		return
	if not _staged:
		_t -= delta
		if _t <= 0.0:
			_staged = true
			_stage_team()
		return
	if _team == null and _brain != null and is_instance_valid(_brain)\
	and is_instance_valid(_brain.body):
		_team = AtgmTeam.of(_brain.body)
		if _team != null:
			_veteran(_team.no1)
			print("[nettest] host: an ATGM team of side %d by its home, packed (auto %s), its gunner grade %d" % [
				_team.team, _team.auto_setup, 
				_team.no1.record.grade if _team.no1.record != null else -1])
	if _team != null and is_instance_valid(_team):
		_set_ups_seen = maxi(_set_ups_seen, int(_team.set_ups))
	if _site_seen.is_empty() and _team != null and is_instance_valid(_team) and _team.deployed:
		_site_seen = {"kind": int(_team.site_kind), "rise": float(_team.rise), "stand": bool(_team.stand)}
	if not _tank_put and _team != null and is_instance_valid(_team)\
	and _team.state == AtgmTeam.State.READY:
		_tank_put = true
		_stage_tank()



func _veteran(s: Soldier) -> void :
	var rec = s.record if s != null else null
	if rec == null:
		return
	rec.xp = maxf(rec.xp, float(Veterancy.XP_AT[GUNNER_GRADE]))
	rec.grade = maxi(rec.grade, GUNNER_GRADE)
	Veterancy.apply_body(s)
	var b = Veterancy.book(game)
	if b != null:
		b.dirty[rec.id] = s



func _stage_team() -> void :
	var side: int = ng.team_of_peer(0)
	var home: Vector3 = game._home(side)
	var at: Vector3 = game._free_spot(home + game._inward(side) * 14.0)
	_brain = game.spawn_rts_infantry(side, at, SoldierClass.Kind.ATGM)
	if _brain == null:
		print("[nettest] host: no ATGM team could be put down for side %d" % side)
		return
	if not by_button:
		_stage_trench(side, at)



func _stage_trench(side: int, at: Vector3) -> void :
	var tn = game.get("trench")
	if tn == null or tn.get("runs") == null or tn.runs == null:
		print("[nettest] host: no trench field on this map: the joiner's order will be SET UP where they stand")
		return
	var inward: Vector3 = game._inward(side)
	var across: = Vector3(inward.z, 0.0, - inward.x)
	for o: float in [12.0, 18.0, 8.0, 24.0]:
		var mid: Vector3 = game._free_spot(at + inward * o)
		var line: = PackedVector2Array()
		for k in range(-2, 3):
			line.append(Vector2(mid.x, mid.z) + Vector2(across.x, across.z) * 3.0 * float(k))
		var id: int = tn.plan_stroke(line, FrontWorks.Kind.FIRE, Vector2(inward.x, inward.z), side)
		if id == 0:
			continue
		tn.dig_stroke_now(id, true)
		_trench_mid = Vector3(mid.x, 0.0, mid.z)
		print("[nettest] host: a fire trench dug %.0f m ahead of the team, for the joiner's drag (stroke %d, its middle (%.1f, %.1f), the team at (%.1f, %.1f), the way in (%.2f, %.2f))" % [
			o, id, mid.x, mid.z, at.x, at.z, inward.x, inward.z])
		return
	print("[nettest] host: the ground took no trench ahead of the team: the joiner's order will be SET UP where they stand")




func _stage_tank() -> void :
	var t = _team
	var sp: PhysicsDirectSpaceState3D = game.arena.get_world_3d().direct_space_state
	var eye: Vector3 = t.launcher.eye_point() + Vector3.UP * 0.15
	var half: float = float(game.arena.half) - 6.0
	for d in DISTS:
		for k in 12:
			var dir: Vector3 = t.launcher.facing().rotated(Vector3.UP, deg_to_rad(30.0 * k))
			var p: Vector3 = t.launcher.base.origin + dir * float(d)
			if absf(p.x) > half or absf(p.z) > half:
				continue


			p = game._free_vehicle_spot(p, [])
			if AtgmTeam._flat(p, t.launcher.base.origin) < AtgmTeam.MIN_RANGE + 6.0:
				continue
			var aim: Vector3 = p + Vector3.UP * float(Vehicle.HULL[Vehicle.Kind.TANK].y) * 0.6
			var q: = PhysicsRayQueryParameters3D.create(eye, aim, Soldier.LAYER_WORLD)
			var hit: = sp.intersect_ray(q)
			if not hit.is_empty() and (hit.position as Vector3).distance_to(aim) >= 1.2:
				continue
			var v: Vehicle = game.spawn_rts_vehicle(1 - int(t.team), p, Vehicle.Kind.TANK)
			if v == null:
				continue


			if not t._clear_line(v) or AtgmTeam._flat(v.global_position, t.launcher.base.origin)\
			< AtgmTeam.MIN_RANGE + 6.0:
				game.vehicles.erase(v)
				v.queue_free()
				continue
			v.stop()
			v.set_physics_process(false)
			_tank = v
			AtgmTeam.kill_override = 1.0
			print("[nettest] host: a tank of side %d put %.0f m out in the team's sight" % [
				v.team, AtgmTeam._flat(v.global_position, t.launcher.base.origin)])
			return
	_tank_why = "nowhere a hull can stand in the team's sight"
	print("[nettest] host: %s" % _tank_why)


func client_physics(_rt: int) -> void :
	if not stage or _sent or _tries >= 6:
		return
	var now: = Time.get_ticks_msec()
	if _first_ms == 0:
		_first_ms = now
	if now < _next_try:
		return
	_next_try = now + 1000


	var cl = game.get("command")
	if cl == null or not is_instance_valid(cl) or cl.spectating:
		if now - _first_ms > 40000:
			_tries = 6
			print("[nettest] child: no command layer of the joiner's own in 40 s, so no SET UP for an ATGM team")
		return
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead or s.team != int(cl.team):
			continue
		var t = s.atgm_team
		if t == null or not is_instance_valid(t) or not (t is AtgmTeam) or t.no1 != s:
			continue
		if t.deployed or t.state != AtgmTeam.State.IDLE:
			continue
		var held: Array = []
		for m in [t.no1, t.no2]:
			if m != null and is_instance_valid(m) and m.brain is SoldierBrain:
				held.append(m.brain)
		if held.size() < 2:
			continue
		_tries += 1


		var spot: = Vector3.INF
		var tn = game.get("trench")
		if not by_button and tn != null and tn.get("runs") != null and tn.runs != null:
			var inward: Vector3 = game._inward(int(t.team))
			var across: = Vector3(inward.z, 0.0, - inward.x)





			for lat: float in [0.0, 2.0, -2.0, 4.0, -4.0, 6.0, -6.0, 9.0, -9.0]:
				var o: = 0.0
				while o <= 34.0 and spot == Vector3.INF:
					var p: Vector3 = s.global_position + inward * o + across * lat
					if float(tn.runs.sdf(p.x, p.z)) < 0.4:
						spot = Vector3(p.x, 0.0, p.z)
					o += 0.5
				if spot != Vector3.INF:
					break
		if spot == Vector3.INF and not by_button and tn != null and tn.get("runs") != null and tn.runs != null:

			var near: = INF
			var near_o: = 0.0
			var inw: Vector3 = game._inward(int(t.team))
			var oo: = 0.0
			while oo <= 40.0:
				var pp: Vector3 = s.global_position + inw * oo
				var d: = float(tn.runs.sdf(pp.x, pp.z))
				if d < near:
					near = d
					near_o = oo
				oo += 0.5
			print("[nettest] child: no channel ahead of the gunner (try %d): %d strokes on this field, the nearest channel's edge %.1f m off the line at %.1f m out; the gunner at (%.1f, %.1f, %.1f), the way in (%.2f, %.2f)" % [
				_tries, (tn.strokes as Dictionary).size() if tn.get("strokes") != null else -1, near, near_o, 
				s.global_position.x, s.global_position.y, s.global_position.z, inw.x, inw.z])
		if spot == Vector3.INF and not by_button and _tries < 5 and tn != null and tn.get("runs") != null\
		and tn.runs != null:



			return
		var keep: Array = cl.selected_men
		cl.selected_men = held
		if spot != Vector3.INF:
			_sent = cl.atgm_place(spot, game._inward(int(t.team)))
			_placed = _sent
		else:
			_sent = cl.atgm_order(true)
		cl.selected_men = keep
		print("[nettest] child: %s for the ATGM team of side %d, %d men held: %s" % [
			("the drag's SET UP THERE (a trench %.0f m off)" % AtgmTeam._flat(spot, s.global_position)) if spot != Vector3.INF
				else "SET UP", t.team, held.size(), "sent" if _sent else "not sent"])
		return


func test_report(r: Dictionary) -> void :
	var teams: Array = []
	for t in AtgmTeam.teams:
		if not is_instance_valid(t) or t.no1 == null or not is_instance_valid(t.no1):
			continue
		teams.append([int(ng.id_of(t.no1)), int(t.state), int(t.deployed), int(t.missiles), 
			int(t.rail), int(round(float(t.rise) * 100.0)), int(t.stand)])
		if bool(t.deployed):
			_j_rise = maxf(_j_rise, float(t.rise))
			_j_stand = _j_stand or bool(t.stand)
	r["atgm_teams"] = teams
	r["atgm_site_seen"] = [int(round(_j_rise * 100.0)), int(_j_stand)]
	r["atgm_flown"] = SpikeMissile.net_flown
	r["atgm_sent"] = 1 if _sent else 0
	r["atgm_placed"] = 1 if _placed else 0


func test_finish(last: Dictionary) -> int:
	var theirs: = {}
	for e in last.get("atgm_teams", []):
		if e is Array and (e as Array).size() >= 5:
			theirs[int(e[0])] = e
	var mine: Array = []
	for t in AtgmTeam.teams:
		if is_instance_valid(t) and not t.net_copy and t.no1 != null and is_instance_valid(t.no1):
			mine.append(t)


	var gone: bool = mine.is_empty() and theirs.is_empty()
	if gone and ( not stage or (_site_seen.is_empty() and _set_ups_seen == 0)):
		print("[nettest] SKIP  the ATGM team: no team on either screen (--nettest-atgm stages one)")
		return 0
	var fails: = 0
	if gone:
		print("[nettest] SKIP  the ATGM team on both screens alike: gone from both by the end (the map's own war); what it did before is judged below")
		mine = []

	var seen: = 0
	var same: = 0
	var bad: Array = []
	for t in mine:
		var id: = int(ng.id_of(t.no1))
		var e = theirs.get(id)
		if e == null:
			bad.append("%d not there" % id)
			continue
		seen += 1
		var steady: bool = t.state == AtgmTeam.State.READY or t.state == AtgmTeam.State.IDLE
		if int(e[2]) == int(t.deployed) and int(e[3]) == int(t.missiles)\
		and int(e[4]) == int(t.rail) and ( not steady or int(e[1]) == int(t.state)):
			same += 1
		else:
			bad.append("%d host %s up %d missiles %d rail %d, joiner %s up %d missiles %d rail %d" % [
				id, AtgmTeam.State.keys()[t.state], int(t.deployed), t.missiles, t.rail, 
				AtgmTeam.State.keys()[clampi(int(e[1]), 0, AtgmTeam.State.size() - 1)], 
				int(e[2]), int(e[3]), int(e[4])])
	var ok: = seen == mine.size() and same == seen
	if not gone:
		print("[nettest] %s  the ATGM team: the joiner's screen has %d of the host's %d teams, %d alike (act, up, missiles, rail)%s" % [
			"PASS" if ok else "FAIL", seen, mine.size(), same, 
			"" if bad.is_empty() else ": " + "; ".join(PackedStringArray(bad.slice(0, 4)))])
		if not ok:
			fails += 1
	if not stage:
		return fails

	var tm = _team
	var tm_live: bool = tm != null and is_instance_valid(tm)
	var sent: = int(last.get("atgm_sent", 0)) == 1
	var n_up: int = maxi(_set_ups_seen, int(tm.set_ups) if tm_live else 0)
	var up: bool = n_up >= 1
	var tm_now: String = AtgmTeam.State.keys()[tm.state] if tm_live else "gone"
	print("[nettest] %s  the ATGM team: the joiner's SET UP was %s and the host's team %s" % [
		"PASS" if sent and up else "FAIL", "sent" if sent else "never sent", 
		("set up %d time(s), %s now" % [n_up, tm_now]) if up else ("never set up (%s)" % tm_now)])
	if not (sent and up):
		fails += 1

	if not by_button and _trench_mid != Vector3.INF:
		var placed: = int(last.get("atgm_placed", 0)) == 1
		var live: bool = tm != null and is_instance_valid(tm)
		var now_s: String = AtgmTeam.State.keys()[tm.state] if live else "gone"

		var in_tr: bool = not _site_seen.is_empty() and int(_site_seen.kind) == SITE.Kind.TRENCH and bool(_site_seen.stand)
		print("[nettest] %s  the ATGM site: the joiner's drag (atgm_place) was %s and the host's team %s" % [
			"PASS" if placed and in_tr else "FAIL", "sent" if placed else "never sent", 
			("is put down in the trench, its legs run out %.2f m, both on their feet (%s now)" % [float(_site_seen.rise), now_s]) if in_tr
				else (("was put down on site %d, legs %.2f, on their feet %s (%s now)" % [int(_site_seen.kind), 
					float(_site_seen.rise), str(bool(_site_seen.stand)), now_s]) if not _site_seen.is_empty()
					else ("was never put down (%s now)" % now_s))])
		if not (placed and in_tr):
			fails += 1
		var js: Array = last.get("atgm_site_seen", [])
		var h_rise: float = float(_site_seen.get("rise", 0.0))
		var h_stand: bool = bool(_site_seen.get("stand", false))
		var alike: bool = js.size() >= 2 and not _site_seen.is_empty() and absf(float(js[0]) * 0.01 - h_rise) < 0.03\
		and (int(js[1]) == 1) == h_stand
		print("[nettest] %s  the ATGM site on the joiner's screen: %s" % ["PASS" if alike else "FAIL", 
			("its legs run out %.2f m (the host's %.2f), its men on their feet %s (the host's %s)" % [float(js[0]) * 0.01, 
				h_rise, str(int(js[1]) == 1), str(h_stand)]) if js.size() >= 2 else "no site in its report"])
		if not alike:
			fails += 1

	var fired: int = int(tm.fired) if tm != null and is_instance_valid(tm) else 0
	var flown: = int(last.get("atgm_flown", 0))
	if fired == 0:
		var why: = _tank_why
		if why == "" and not _tank_put:
			why = "the team was not up before the end"
		elif why == "":
			why = "the tank %s, the team %s" % [
				("%.0f m off, its line %s" % [AtgmTeam._flat(_tank.global_position, tm.launcher.base.origin), 
					"clear" if tm._clear_line(_tank) else "blocked"])
					if is_instance_valid(_tank) and tm != null and is_instance_valid(tm) else "gone", 
				AtgmTeam.State.keys()[tm.state] if tm != null and is_instance_valid(tm) else "gone"]
		print("[nettest] SKIP  the ATGM team's missiles: none fired on the host (%s)" % why)
		return fails
	var killed: bool = _tank_put and _tank_why == ""\
	and ( not is_instance_valid(_tank) or _tank.dead)
	var ok_fly: = flown == fired
	print("[nettest] %s  the ATGM team's missiles: the host fired %d, the joiner saw %d fly (the tank %s)" % [
		"PASS" if ok_fly else "FAIL", fired, flown, "killed" if killed else "still standing"])
	if not ok_fly:
		fails += 1
	return fails
