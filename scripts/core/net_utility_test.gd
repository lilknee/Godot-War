extends RefCounted




















static var on: = UserArgs.args.has("--nettest-utility")

const MEN: = 4


static var _t: = 0.0
static var _stage: = 0
static var _hulls: Array[Vehicle] = []
static var host_kind: = {}
static var host_crates: = {}
static var host_aboard: = {}
static var _said: = PackedStringArray()

static var _kinds_seen: = {}
static var _crates_seen: = {}
static var _door_seen: = {}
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
				var v: Vehicle = game.spawn_rts_vehicle(team, at, Vehicle.Kind.APC)
				if v == null or v.bay == null:
					_said.append("no utility vehicle could be put down for side %d" % team)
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
			_stage = 1 if _said.is_empty() else 9
			_t = 0.0
		1:
			if _t < 4.0:
				return
			for v in _hulls:
				if not is_instance_valid(v):
					continue
				host_kind[v.team] = v.kind
				host_crates[v.team] = v.crates.stock if v.crates != null else -1
				host_aboard[v.team] = v.bay.aboard()
				v.bay.unload(v.global_position - v.global_transform.basis.z * 20.0)
			_stage = 2
			_t = 0.0
		2:
			if _t < 10.0:
				return
			print("[nettest] host: utility vehicles staged: kinds %s, crates %s, aboard %s, then walked out"
				%[str(host_kind), str(host_crates), str(host_aboard)])
			_stage = 5



static func client_tick(game: Node) -> void :
	var near: Array[Vehicle] = []
	for v in game.vehicles:
		if not is_instance_valid(v) or not v.net_puppet or v.dead or not v.is_utility():
			continue
		_kinds_seen[v.team] = v.kind
		if v.crates != null:
			_crates_seen[v.team] = maxi(int(_crates_seen.get(v.team, 0)), v.crates.stock)
		if v.bay != null:
			_door_seen[v.team] = maxf(float(_door_seen.get(v.team, 0.0)), v.bay.door)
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
	r["ut_team"] = game.player_team
	r["ut_kind"] = int(_kinds_seen.get(game.player_team, -1))
	r["ut_crates"] = int(_crates_seen.get(game.player_team, -1))
	r["ut_door"] = float(_door_seen.get(game.player_team, 0.0))
	r["ut_out"] = _shown.size()



static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	var fails: = 0
	for s in _said:
		print("[nettest] FAIL  utility vehicles: %s" % s)
		fails += 1
	if not _said.is_empty():
		return fails
	if _stage < 5:
		print("[nettest] SKIP  utility vehicles: the stage did not finish (step %d) -- a longer --nettest=" % _stage)
		return 0
	var team: = int(last.get("ut_team", 0))
	var hk: = int(host_kind.get(team, -1))
	var jk: = int(last.get("ut_kind", -2))
	var ok_k: = hk == Faction.utility_kind(Game.faction_of(team)) and jk == hk
	print("[nettest] %s  the joiner's side's UTILITY VEHICLE drawn as the host's: %s there, %s on the host" % [
		"PASS" if ok_k else "FAIL", _kind_name(jk), _kind_name(hk)])
	fails += 0 if ok_k else 1
	var hc: = int(host_crates.get(team, -1))
	var jc: = int(last.get("ut_crates", -1))
	var ok_c: = hc > 0 and jc == hc
	print("[nettest] %s  ...its crates inside: %d there, %d on the host" % ["PASS" if ok_c else "FAIL", jc, hc])
	fails += 0 if ok_c else 1
	var jd: = float(last.get("ut_door", 0.0))
	var ok_d: = jd >= TroopBay.DOOR_CLEAR
	print("[nettest] %s  ...its doors opened on the joiner (to %.2f)" % ["PASS" if ok_d else "FAIL", jd])
	fails += 0 if ok_d else 1
	var ha: = int(host_aboard.get(team, 0))
	var jo: = int(last.get("ut_out", 0))
	var ok_o: = ha == MEN and jo >= ha
	print("[nettest] %s  ...its %d men out of the back, each seen hidden under the roof first: %d on the joiner"
		%["PASS" if ok_o else "FAIL", ha, jo])
	fails += 0 if ok_o else 1
	return fails


static func _kind_name(k: int) -> String:
	if k == Vehicle.Kind.APC:
		return "the M113"
	if k == Vehicle.Kind.MTLB:
		return "the MT-LB"
	return "kind %d" % k
