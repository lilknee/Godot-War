class_name TruckFollow
extends RefCounted






















static var on: bool = not UserArgs.args.has("--notruckfollow")
const BACK: = 22.0
const SLACK: = 40.0
const EVERY_MS: = 1500

static var _of: = {}
static var _next_ms: = 0

static var moves: = 0


static func reset() -> void :
	_of.clear()
	_next_ms = 0



static func put(v, sq) -> bool:
	if not on or v == null or not is_instance_valid(v) or v.dead or v.ammo == null\
	or sq == null or not is_instance_valid(sq) or sq.alive().is_empty():
		return false
	_of[v.get_instance_id()] = sq
	_keep(v, sq, true)
	return true



static func clear(v) -> void :
	if v != null and is_instance_valid(v):
		_of.erase(v.get_instance_id())



static func squad_of(v):
	if v == null or not is_instance_valid(v):
		return null
	var sq = _of.get(v.get_instance_id())
	return sq if sq != null and is_instance_valid(sq) else null



static func stand_for(v, sq) -> Vector3:
	var c: Vector3 = sq.centre()
	var away: = Vector3(v.global_position.x - c.x, 0.0, v.global_position.z - c.z)
	away = away.normalized() if away.length_squared() > 1.0 else Vector3.BACK
	return Vector3(c.x, 0.0, c.z) + away * BACK


static func _keep(v, sq, first: = false) -> void :
	var t: AmmoTruck = v.ammo

	if t.state == AmmoTruck.State.TO_BASE or t.state == AmmoTruck.State.LOADING:
		return
	var c: Vector3 = sq.centre()
	var at: Vector3 = t.spot if t.spot != Vector3.INF and t.state != AmmoTruck.State.IDLE else v.global_position
	if not first and Vector2(at.x - c.x, at.z - c.z).length() <= SLACK:
		return
	if first and Vector2(v.global_position.x - c.x, v.global_position.z - c.z).length() <= BACK + 4.0\
	and t.state == AmmoTruck.State.DEPLOYED:
		return
	t.deploy_at(stand_for(v, sq))
	if not first:
		moves += 1



static func pump(game: Node) -> bool:
	if not on or _of.is_empty() or game == null or Net.puppet():
		return false
	var now: = SimClock.ms()
	if now < _next_ms:
		return false
	_next_ms = now + EVERY_MS
	for id in _of.keys():
		var v = instance_from_id(int(id)) if is_instance_id_valid(int(id)) else null
		var sq = _of[id]
		if v == null or v.dead or v.ammo == null or sq == null or not is_instance_valid(sq) or sq.alive().is_empty():
			_of.erase(id)
			continue
		_keep(v, sq)
	return true
