class_name ExpBaseWatch
extends RefCounted




















const EXP: = preload("res://scripts/logistics/exp_general.gd")


const SHARE: = 0.34

const MEN_AT: = 3
const REACH: = 45.0

const FAR: = 340.0

const THREAT_R: = 160.0


static var _keep: = {}

static var watching: = {}




static func step(war: Object, team: int, free: Array, home: Object) -> int:
	if not EXP.has(team, "base_watch"):
		return 0
	if not bool(war.call("_enemy_force_seen", team)):
		watching[team] = 0
		return 0
	var cmd: Object = war.get("cmd")
	var net: Object = war.get("net")
	if cmd == null or net == null:
		return 0
	var bases: Array = []
	for f in net.get("fobs"):
		if is_instance_valid(f) and int(f.team) == team and bool(f.built) and float(f.hp) > 0.0:
			bases.append(f)
	if bases.is_empty():
		watching[team] = 0
		return 0
	var pic: Array = cmd.call("intel", team)
	var gate: Vector3 = cmd.call("_gate_of", cmd.call("_enemy_of", team))
	var rows: Array = []
	for f in bases:
		var at: Vector3 = f.global_position
		rows.append({"f": f, "threat": float(cmd.call("threat_at", pic, at, THREAT_R)), "d": at.distance_to(gate)})
	rows.sort_custom( func(a: Dictionary, b: Dictionary) -> bool:
		if (float(a.threat) > 0.5) != (float(b.threat) > 0.5):
			return float(a.threat) > 0.5
		return float(a.d) < float(b.d))
	var all_secs: int = (cmd.call("_my_squads", team) as Array).size()
	var cap: int = maxi(1, int(floor(float(all_secs) * SHARE)))
	var keep: Dictionary = _keep.get(team, {})
	var now_keep: = {}
	var n: = 0
	var committed: = 0
	var men_at: = _men_by_base(cmd, team, bases)
	for row: Dictionary in rows:
		if n >= cap:
			break
		var f: Object = row.f
		var fid: int = f.get_instance_id()
		var at: Vector3 = f.global_position
		var loose: Array = war.call("_loose", free)
		if loose.size() <= 1:
			break

		var pick: Object = null
		var was: int = int(keep.get(fid, 0))
		for q in loose:
			if q.get_instance_id() == was:
				pick = q
				break
		if pick == null and int(men_at.get(fid, 0)) >= MEN_AT:
			continue
		if pick == null:
			var best_d: = FAR
			for q in loose:
				if q.in_contact() or (q.alive() as Array).size() < 3:
					continue
				var d: float = (q.centre() as Vector3).distance_to(at)
				if d < best_d:
					best_d = d
					pick = q
		if pick == null:
			continue
		free.erase(pick)
		var force: Object = war.get("force")
		if force != null:
			force.call("release", pick)
		cmd.call("_assign", pick, {"at": cmd.call("_garrison_point", team, f), "task": RtsCommander.Task.GARRISON, 
			"score": 1.0, "ref": f})
		now_keep[fid] = pick.get_instance_id()
		n += 1
		committed += 1
	_keep[team] = now_keep
	watching[team] = n
	return committed



static func _men_by_base(cmd: Object, team: int, bases: Array) -> Dictionary:
	var out: = {}
	var game: Object = cmd.get("game")
	if game == null:
		return out
	var r2: = REACH * REACH
	for s in game.get("soldiers"):
		if not is_instance_valid(s) or s.dead or int(s.team) != team:
			continue
		var p: Vector3 = s.global_position
		for f in bases:
			var fp: Vector3 = f.global_position
			var dx: = p.x - fp.x
			var dz: = p.z - fp.z
			if dx * dx + dz * dz <= r2:
				var fid: int = f.get_instance_id()
				out[fid] = int(out.get(fid, 0)) + 1
	return out



static func reset() -> void :
	_keep.clear()
	watching.clear()
