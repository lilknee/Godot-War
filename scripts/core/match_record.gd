class_name MatchRecord
extends RefCounted

































const AI_SUPPLY: = preload("res://scripts/logistics/ai_supply.gd")
const MIND_S: = 5.0

var game: Node = null
var path: = ""
var _file: FileAccess = null
var _mind_t: = INF
var _ids: = {}
var _next: = 1
var _lines: = PackedStringArray()


static var enabled: = not UserArgs.args.has("--norecord")


func open(g: Node, file_path: String) -> bool:
	game = g
	path = file_path
	_file = FileAccess.open(path, FileAccess.WRITE)
	if _file == null:
		return false
	_head()
	return true


func close() -> void :
	if _file == null:
		return
	flush()
	_file.close()
	_file = null


func flush() -> void :
	if _file == null or _lines.is_empty():
		return
	_file.store_string("\n".join(_lines) + "\n")
	_file.flush()
	_lines = PackedStringArray()




func take() -> String:
	if _file == null or _lines.is_empty():
		return ""
	var s: = "\n".join(_lines) + "\n"
	_lines = PackedStringArray()
	return s



func file() -> FileAccess:
	return _file



static func now_t() -> float:
	return float(Time.get_ticks_usec() - PlayLog._t0) / 1000000.0


func _match_t() -> float:
	return float(game.get("_round_t"))


func _id(o: Object) -> int:
	var k: = o.get_instance_id()
	var v = _ids.get(k)
	if v == null:
		v = _next
		_next += 1
		_ids[k] = v
	return int(v)


func _head() -> void :
	var c = game.get("cfg")
	var net = game.get("supply")
	var arena = game.get("arena")
	var pts: Array = []
	if net != null and net.points != null:
		for pt in net.points.points:
			pts.append([String(pt.letter), snappedf((pt.at as Vector3).x, 0.1), 
				snappedf((pt.at as Vector3).z, 0.1)])
	var sides: Array = []
	var teams: int = int(c.teams) if c != null else 2
	for t in teams:
		sides.append({"team": t, "name": PlayLog.side(t), 
			"faction": String(Faction.NAME[clampi(Game.faction_of(t), 0, Faction.NAME.size() - 1)]), 
			"human": bool(game.human_team(t)) if game.has_method(&"human_team") else t == 0, 
			"general": _general_label(t)})
	var h: = {"k": "head", "v": 1, "t": snappedf(now_t(), 0.01), 
		"started": Time.get_datetime_string_from_system(false, true), 
		"log": PlayLog.path.get_file(), "build": BuildStamp.label(), 
		"map_seed": int(c.map_seed) if c != null else 0, 
		"mode": c.mode_word() if c != null else "", 
		"layout": String(MatchConfig.LAYOUT_NAME[clampi(int(c.layout), 0, MatchConfig.LAYOUT_NAME.size() - 1)]) if c != null else "", 
		"style": String(MatchConfig.STYLE_NAME[clampi(int(c.style), 0, MatchConfig.STYLE_NAME.size() - 1)]) if c != null else "", 
		"size": String(c.scale_label()) if c != null else "", 
		"half": float(arena.half) if arena != null else 0.0, 
		"player": int(game.get("player_team")), "sides": sides, "points": pts, 
		"classes": SoldierClass.NAME, "hulls": Vehicle.KIND_NAME, "sheds": Facility.KIND_NAME}


	h["ai_supply"] = AI_SUPPLY.acting(game)
	_lines.append(JSON.stringify(h))


func _general_label(t: int) -> String:
	var cmd = game.get("rts_commander")
	if cmd == null or (game.has_method(&"human_team") and bool(game.human_team(t))):
		return ""
	return String(cmd.general(t).label())



func tick() -> void :
	if _file == null:
		return
	var t: = now_t()
	var m: = _match_t()
	var men: = PackedStringArray()
	for s in game.get("soldiers"):
		if not is_instance_valid(s) or s.dead:
			continue
		var p: Vector3 = s.global_position
		var fl: = (1 if s.downed else 0) | (2 if s.below else 0) | (4 if s.surrendered else 0)
		men.append("[%d,%d,%d,%.1f,%.1f,%d,%d]" % [_id(s), int(s.team), int(s.cls.kind), 
			p.x, p.z, int(ceil(float(s.hp))), fl])
	var hulls: = PackedStringArray()
	for v in game.get("vehicles"):
		if not is_instance_valid(v):
			continue
		var p: Vector3 = v.global_position
		hulls.append("[%d,%d,%d,%.1f,%.1f,%d,%d]" % [_id(v), int(v.team), int(v.kind), 
			p.x, p.z, int(round(100.0 * float(v.hp) / maxf(float(v.max_hp()), 1.0))), 
			1 if v.dead else 0])
	var structs: = PackedStringArray()
	var net = game.get("supply")
	var eco: = PackedStringArray()
	var held: = PackedStringArray()
	if net != null:
		for f in net.fobs:
			if is_instance_valid(f):
				structs.append(_struct(f, -1))
		for f in net.facilities:
			if is_instance_valid(f):
				structs.append(_struct(f, int(f.kind)))
		for i in (net.supply as Array).size():
			eco.append("[%d,%d]" % [int(net.balance(i)), int(net.men(i))])
		if net.points != null:
			for pt in net.points.points:
				held.append(str(int(pt.holder)))
	_lines.append("{\"k\":\"S\",\"t\":%.2f,\"m\":%.1f,\"men\":[%s],\"veh\":[%s],\"str\":[%s],\"pts\":[%s],\"eco\":[%s]}" % [
		t, m, ",".join(men), ",".join(hulls), ",".join(structs), ",".join(held), ",".join(eco)])
	if t >= _mind_t or _mind_t == INF:
		_mind_t = t + MIND_S
		_minds(t, m)


func _struct(f: Node, kind: int) -> String:
	var p: Vector3 = (f as Node3D).global_position
	return "[%d,%d,%d,%.1f,%.1f,%d,%d]" % [_id(f), int(f.team), kind, p.x, p.z, 
		int(round(100.0 * float(f.hp) / maxf(float(f.max_hp()), 1.0))), 1 if f.built else 0]


func _minds(t: float, m: float) -> void :


	if BenchBattles.holding:
		return
	var cmd = game.get("rts_commander")
	var c = game.get("cfg")
	if cmd == null or c == null:
		return
	for team in int(c.teams):
		if game.has_method(&"human_team") and bool(game.human_team(team)):
			continue
		var d: = {"k": "M", "t": snappedf(t, 0.01), "m": snappedf(m, 0.1), "team": team, 
			"rts": String(cmd.summary(team)), "mind": String(cmd.mind_summary(team)), 
			"groups": _groups(cmd, team), "believes": _belief(cmd, team)}
		_lines.append(JSON.stringify(d))


func _groups(cmd, team: int) -> Array:
	var out: Array = []
	var force = cmd.war.force if cmd.war != null else null
	if force == null:
		return out
	for g: Dictionary in force._groups.get(team, []):
		var tg: Dictionary = g.target
		var at: Vector3 = tg.get("at", Vector3.ZERO)
		var asm: Vector3 = g.assembly
		var secs: Array = []
		for sq in g.secs:
			if is_instance_valid(sq):
				var c: Vector3 = sq.centre()
				secs.append([(sq.alive() as Array).size(), snappedf(c.x, 0.1), snappedf(c.z, 0.1), 
					1 if sq.in_contact() else 0])
		out.append({"id": int(g.id), "plan": RtsForce.PLAN_NAME[int(g.plan)], 
			"phase": RtsForce.PHASE_NAME[int(g.phase)], "target": String(tg.get("kind", "")), 
			"at": [snappedf(at.x, 0.1), snappedf(at.z, 0.1)], 
			"asm": [snappedf(asm.x, 0.1), snappedf(asm.z, 0.1)], 
			"age": snappedf(force._sim() - float(g.t0), 0.1), "want": int(g.men_want), 
			"men": force._men(g), "secs": secs, "hulls": (g.hulls as Array).size(), 
			"gathered": snappedf(force._gathered(g, asm), 0.01), 
			"gate": String(g.get("gate", "")), "ratio": snappedf(float(g.get("ratio", 0.0)), 0.01)})
	return out



func _belief(cmd, team: int) -> Dictionary:
	var pic = cmd._pic(team)
	if pic == null:
		return {}
	var now: float = cmd._now()
	var men: Array = []
	for id in pic.contacts:
		var k: Dictionary = pic.contacts[id]
		var p: Vector3 = k.pos
		men.append([snappedf(p.x, 0.1), snappedf(p.z, 0.1), roundi(now - float(k.time))])
	var hulls: Array = []
	for id in pic.hulls:
		var k: Dictionary = pic.hulls[id]
		var p: Vector3 = k.at
		hulls.append([int(k.get("kind", -1)), snappedf(p.x, 0.1), snappedf(p.z, 0.1), 
			roundi(now - float(k. when ))])
	var bases: Array = []
	for id in pic.bases:
		var k: Dictionary = pic.bases[id]
		var p: Vector3 = k.at
		bases.append([snappedf(p.x, 0.1), snappedf(p.z, 0.1), roundi(now - float(k. when )), 
			snappedf(float(k.get("conf", 1.0)), 0.01)])
	return {"men": men, "hulls": hulls, "bases": bases}



func mark(cam: Vector3, zoom: float) -> void :
	if _file == null:
		return
	_lines.append("{\"k\":\"MARK\",\"t\":%.2f,\"m\":%.1f,\"cam\":[%.1f,%.1f,%.0f]}" % [now_t(), _match_t(), 
		cam.x, cam.z, zoom])



func mark_note(n: int, text: String) -> void :
	if _file == null:
		return
	_lines.append(JSON.stringify({"k": "NOTE", "t": snappedf(now_t(), 0.01), 
		"m": snappedf(_match_t(), 0.1), "mark": n, "text": text}))
