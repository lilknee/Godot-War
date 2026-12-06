class_name StrikeEyes
extends RefCounted
























static var on: bool = not UserArgs.args.has("--oldstrikeeyes")
static var first_only: bool = not UserArgs.args.has("--oldstrikeclick")



static var _eyes_team: = -1
static var _eyes_frame: = -1
static var _eyes_at: = PackedVector3Array()
static var _eyes_r: = PackedFloat32Array()

static var refused: = {}


const SCOUT_DRONE: = preload("res://scripts/weapons/scout_drone.gd")




static func required(game) -> bool:
	if not on or game == null:
		return false
	if game.has_method("free_strikes") and game.free_strikes():
		return false
	var cfg = game.get("cfg")
	if cfg == null:
		return false
	if game.get("hunt") != null:
		return bool(cfg.fog)
	if game.get("supply") != null:
		var camp = game.get("campaign")
		return bool(cfg.rts_fog) and (camp == null or bool(camp.get("fog")))
	return bool(cfg.fog)




static func _gather(game, team: int) -> void :
	var f: = Engine.get_physics_frames()
	if f == _eyes_frame and team == _eyes_team:
		return
	_eyes_frame = f
	_eyes_team = team
	_eyes_at.clear()
	_eyes_r.clear()
	if game == null:
		return
	for s in game.soldiers:
		if not is_instance_valid(s) or s.team != team or s.dead or s.downed or s.surrendered:
			continue
		if s.get("below") == true:
			continue
		_eyes_at.append(s.global_position)
		_eyes_r.append(FogEyes.man(s))
	for v in game.vehicles:
		if not is_instance_valid(v) or v.team != team or v.dead:
			continue
		_eyes_at.append(v.global_position)
		_eyes_r.append(FogEyes.hull(v))
	var net = game.get("supply")
	if net != null:
		for fb in net.fobs:
			if is_instance_valid(fb) and fb.team == team and fb.hp > 0.0:
				_eyes_at.append(fb.global_position)
				_eyes_r.append(FogEyes.BASE)
		for fac in net.facilities:
			if is_instance_valid(fac) and fac.team == team and fac.hp > 0.0:
				_eyes_at.append(fac.global_position)
				_eyes_r.append(FogEyes.FACILITY)
	for d in BlackFog.drones_of(game, team):
		_eyes_at.append((d as Node3D).global_position)
		_eyes_r.append(FogEyes.DRONE)
	for d in SCOUT_DRONE.eyes_of(team):
		_eyes_at.append((d as Node3D).global_position)
		_eyes_r.append(float(d.sight_r))



static func sees(game, team: int, p: Vector3) -> bool:
	_gather(game, team)
	for i in _eyes_at.size():
		var e: Vector3 = _eyes_at[i]
		var r: float = _eyes_r[i]
		var dx: = e.x - p.x
		var dz: = e.z - p.z
		if dx * dx + dz * dz <= r * r:
			return true
	return false



static func aims_of(from: Vector3, to: Vector3) -> Array[Vector3]:
	return Bomber.lane_points(from, to, Vector3.FORWARD)



static func blind(game, team: int, aims: Array) -> Array[bool]:
	var out: Array[bool] = []
	for p in aims:
		out.append( not sees(game, team, p))
	return out



static func all_seen(game, team: int, aims: Array) -> bool:
	for p in aims:
		if not sees(game, team, p):
			return false
	return true




static func asked_of(from: Vector3, to: Vector3) -> Array[Vector3]:
	var aims: = aims_of(from, to)
	if first_only and not aims.is_empty():
		var one: Array[Vector3] = [aims[0]]
		return one
	return aims




static func point_ok(game, team: int, p: Vector3) -> bool:
	return not required(game) or sees(game, team, p)




static func lane_ok(game, team: int, from: Vector3, to: Vector3) -> bool:
	if not required(game):
		return true
	if all_seen(game, team, asked_of(from, to)):
		return true
	refused[team] = int(refused.get(team, 0)) + 1
	return false
