class_name ShellScatter
extends RefCounted














static var on: bool = not UserArgs.args.has("--noshellscatter")
const NEAR_M: = 30.0
const HITS: = 2
const WINDOW_S: = 10.0
const MOVE_M: = 60.0
const AGAIN_S: = 15.0
const KEEP: = 64


static var _fell: Array = []

static var _moved: = {}

static var moves: = 0



static func _fighting(v: Vehicle) -> bool:
	if v.engaging():
		return true
	for k in [&"attack_man", &"attack_hull", &"attack_wall", &"_auto_hull"]:
		var t = v.get(k)
		if t != null and ( not (t is Object) or is_instance_valid(t)):
			return true
	return false


static func note(at: Vector3) -> void :
	if not on:
		return
	_fell.append([at.x, at.z, SimClock.ms()])
	if _fell.size() > KEEP:
		_fell.pop_front()


static func clear() -> void :
	_fell.clear()
	_moved.clear()



static func out_of(v: Vehicle) -> Vector3:
	if not on or v == null or not is_instance_valid(v) or v.dead or v.heli != null:
		return Vector3.INF
	var now: = SimClock.ms()
	var id: = v.get_instance_id()
	if now - int(_moved.get(id, -1000000)) < int(AGAIN_S * 1000.0):
		return Vector3.INF
	var p: = v.global_position
	var n: = 0
	var cx: = 0.0
	var cz: = 0.0
	for f in _fell:
		if now - int(f[2]) > int(WINDOW_S * 1000.0):
			continue
		var dx: float = float(f[0]) - p.x
		var dz: float = float(f[1]) - p.z
		if dx * dx + dz * dz <= NEAR_M * NEAR_M:
			n += 1
			cx += float(f[0])
			cz += float(f[1])
	if n < HITS:
		return Vector3.INF
	var away: = Vector3(p.x - cx / float(n), 0.0, p.z - cz / float(n))
	if away.length_squared() < 1.0:
		away = v.global_transform.basis.z
		away.y = 0.0
	return p + away.normalized() * MOVE_M



static func pass_for(g, team: int) -> int:
	if not on or g == null or _fell.is_empty():
		return 0
	var n: = 0
	for v in g.vehicles:
		if not is_instance_valid(v) or v.dead or int(v.team) != team or v.player or v.heli != null:
			continue

		if v.dest != Vector3.INF and Vector2(v.dest.x - v.global_position.x, v.dest.z - v.global_position.z).length() > 8.0:
			continue


		if _fighting(v):
			continue
		var to: = out_of(v)
		if to == Vector3.INF:
			continue
		_moved[v.get_instance_id()] = SimClock.ms()
		v.order_to(to)
		moves += 1
		n += 1
	return n
