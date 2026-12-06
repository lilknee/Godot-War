extends RefCounted




















static var on: = UserArgs.args.has("--nettest-mrap")

const MEN: = 4


static var _t: = 0.0
static var _stage: = 0
static var _hulls: Array[Vehicle] = []
static var host_kind: = {}
static var host_crates: = {}
static var host_aboard: = {}
static var host_rounds: = {}
static var _said: = PackedStringArray()

static var _kinds_seen: = {}
static var _crates_seen: = {}
static var _door_seen: = {}
static var _flash_seen: = {}
static var _yaw_seen: = {}
static var _gunner_seen: = {}
static var _hidden: = {}
static var _shown: = {}



static func host_tick(game: Node, delta: float) -> void :
	if game.arena == null:
		return
	_t += delta
	match _stage:
		0:
			if _t < 5.0:
				return
			for team in 2:
				var none: Array[Vector3] = []
				var at: Vector3 = game._free_vehicle_spot(game._home(team) + game._inward(team) * 45.0, none)
				var kind: = Faction.hull_for(Game.faction_of(team), Vehicle.Kind.TECHNICAL, 0, true)
				var v: Vehicle = game.spawn_rts_vehicle(team, at, kind)
				if v == null or v.bay == null:
					_said.append("no technical could be put down for side %d" % team)
					continue
				v.hp = 100000.0
				v.cancel_orders()
				_hulls.append(v)
				var back: = v.global_transform.basis.z
				back.y = 0.0
				back = back.normalized()
				for i in MEN:
					var b: SoldierBrain = game.spawn_rts_infantry(team, v.global_position
						+ back * (Vehicle.HULL[v.kind].z * 0.5 + 2.0) + Vector3(float(i) - 1.5, 0.0, 0.0), 
						SoldierClass.Kind.RIFLEMAN)
					if b != null:
						b.body.hp = 100000.0
						v.bay.embark(b.body, false, false)

				var foe: SoldierBrain = game.spawn_rts_infantry(1 - team, v.global_position
					- back.rotated(Vector3.UP, 0.6) * 40.0, SoldierClass.Kind.RIFLEMAN)
				if foe != null:
					foe.body.hp = 100000.0
					foe.suspended = true
			_stage = 1 if _said.is_empty() else 9
			_t = 0.0
		1:

			for v in _hulls:
				if is_instance_valid(v):
					host_aboard[v.team] = maxi(int(host_aboard.get(v.team, 0)), v.bay.aboard())
			if _t < 8.0:
				return
			for v in _hulls:
				if not is_instance_valid(v):
					continue
				host_kind[v.team] = v.kind
				host_crates[v.team] = v.crates.stock if v.crates != null else -1
				host_rounds[v.team] = v._mg_rounds
				v.bay.unload(v.global_position - v.global_transform.basis.z * 20.0)
			_stage = 2
			_t = 0.0
		2:
			if _t < 10.0:
				return
			print("[nettest] host: technicals staged: kinds %s, crates %s, aboard %s, rounds %s, then out of the back"
				%[str(host_kind), str(host_crates), str(host_aboard), str(host_rounds)])
			_stage = 5



static func client_tick(game: Node) -> void :
	var near: Array[Vehicle] = []
	for v in game.vehicles:
		if not is_instance_valid(v) or not v.net_puppet or v.dead or not v.is_mrap():
			continue
		_kinds_seen[v.team] = v.kind
		if v.crates != null:
			_crates_seen[v.team] = maxi(int(_crates_seen.get(v.team, 0)), v.crates.stock)
		if v.bay != null:
			_door_seen[v.team] = maxf(float(_door_seen.get(v.team, 0.0)), v.bay.door)
		if v._mg_flash > 0.5:
			_flash_seen[v.team] = true
		_yaw_seen[v.team] = maxf(float(_yaw_seen.get(v.team, 0.0)), absf(v._mg_yaw))
		if v.hatch != null and v.hatch.state == v.hatch.UP:
			_gunner_seen[v.team] = true
		near.append(v)
	if near.is_empty():
		return
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead or s.team != game.player_team:
			continue
		var by: = false
		for v in near:
			if v.team == s.team and s.global_position.distance_to(v.global_position) < 14.0:
				by = true
				break
		if not by:
			continue
		if s.bay_hidden:
			_hidden[s.get_instance_id()] = true
		elif _hidden.has(s.get_instance_id()):
			_shown[s.get_instance_id()] = true


static func report(game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["mr_team"] = game.player_team
	r["mr_kind"] = int(_kinds_seen.get(game.player_team, -1))
	r["mr_crates"] = int(_crates_seen.get(game.player_team, -1))
	r["mr_door"] = float(_door_seen.get(game.player_team, 0.0))
	r["mr_flash"] = bool(_flash_seen.get(game.player_team, false))
	r["mr_yaw"] = float(_yaw_seen.get(game.player_team, 0.0))
	r["mr_gunner"] = bool(_gunner_seen.get(game.player_team, false))
	r["mr_out"] = _shown.size()



static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	var fails: = 0
	for s in _said:
		print("[nettest] FAIL  technicals: %s" % s)
		fails += 1
	if not _said.is_empty():
		return fails
	if _stage < 5:
		print("[nettest] SKIP  technicals: the stage did not finish (step %d) -- a longer --nettest=" % _stage)
		return 0
	var team: = int(last.get("mr_team", 0))
	var hk: = int(host_kind.get(team, -1))
	var jk: = int(last.get("mr_kind", -2))
	var ok_k: = Vehicle.MRAP.is_kind(hk) and jk == hk
	print("[nettest] %s  the joiner's side's technical drawn as the host's: %s there, %s on the host" % [
		"PASS" if ok_k else "FAIL", _kind_name(jk), _kind_name(hk)])
	fails += 0 if ok_k else 1
	var hc: = int(host_crates.get(team, -1))
	var jc: = int(last.get("mr_crates", -1))
	var ok_c: = hc > 0 and jc == hc
	print("[nettest] %s  ...its crates inside: %d there, %d on the host" % ["PASS" if ok_c else "FAIL", jc, hc])
	fails += 0 if ok_c else 1
	var hr: = int(host_rounds.get(team, 0))
	var ok_f: = hr > 0 and bool(last.get("mr_flash", false)) and float(last.get("mr_yaw", 0.0)) > 0.05
	print("[nettest] %s  ...its gun firing and laid off the nose: %d rounds on the host, flash %s, yaw %.2f there" % [
		"PASS" if ok_f else "FAIL", hr, str(last.get("mr_flash", false)), float(last.get("mr_yaw", 0.0))])
	fails += 0 if ok_f else 1
	var ok_g: = bool(last.get("mr_gunner", false)) or not HatchGunner.enabled
	print("[nettest] %s  ...its gunner up at the gun on the joiner" % ("PASS" if ok_g else "FAIL"))
	fails += 0 if ok_g else 1
	var jd: = float(last.get("mr_door", 0.0))
	var ok_d: = jd >= TroopBay.DOOR_CLEAR
	print("[nettest] %s  ...its rear door opened on the joiner (to %.2f)" % ["PASS" if ok_d else "FAIL", jd])
	fails += 0 if ok_d else 1
	var ha: = int(host_aboard.get(team, 0))
	var jo: = int(last.get("mr_out", 0))
	var ok_o: = ha == MEN and jo >= ha
	print("[nettest] %s  ...its %d men out of the back, each seen hidden under the roof first: %d on the joiner"
		%["PASS" if ok_o else "FAIL", ha, jo])
	fails += 0 if ok_o else 1
	return fails


static func _kind_name(k: int) -> String:
	if k >= 0 and k < Vehicle.KIND_NAME.size():
		return "the " + String(Vehicle.KIND_NAME[k])
	return "kind %d" % k
