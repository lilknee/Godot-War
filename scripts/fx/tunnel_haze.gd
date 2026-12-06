class_name TunnelHaze
extends RefCounted


















static var on: = not UserArgs.args.has("--notunnelhaze")



const EVERY: = 3
const MOST: = 36
const LIFE: = Vector2(5.5, 8.0)
const SIZE: = Vector2(1.0, 1.5)


const PEAK: = 0.13
const TINT: = Color(0.56, 0.53, 0.48, 0.0)

static var _n: = 0
static var _made: PackedFloat32Array = PackedFloat32Array()
static var hazes: = 0



static func shot(game: Node, from: Vector3, dir: Vector3) -> void :
	if not on or game == null or from.y >= TunnelNet.BELOW_Y or not bool(game.get("view_below")):
		return
	_n += 1
	if _n % EVERY != 0:
		return
	var now: = float(Time.get_ticks_msec()) * 0.001

	while not _made.is_empty() and now - _made[0] > LIFE.y:
		_made.remove_at(0)
	if _made.size() >= MOST:
		return
	_made.append(now)
	hazes += 1
	var flat: = Vector3(dir.x, 0.0, dir.z)
	if flat.length_squared() > 0.0001:
		flat = flat.normalized()
	var at: = from + flat * randf_range(0.5, 1.4) + Vector3(randf_range(-0.3, 0.3), 
		randf_range(0.15, 0.55), randf_range(-0.3, 0.3))



	var tn = game.get("tunnels")
	if tn != null and tn.has_method("nearest_channel_point"):
		var inside: Vector3 = tn.nearest_channel_point(Vector3(at.x, TunnelNet.FLOOR, at.z), 0.75)
		at.x = inside.x
		at.z = inside.z
	var batch = game._puff_batch(at)
	var i: int = batch.claim(game._puff_cap)
	var size: = randf_range(SIZE.x, SIZE.y)
	var vel: = flat * randf_range(0.03, 0.1) + Vector3(randf_range(-0.02, 0.02), 
		randf_range(0.02, 0.07), randf_range(-0.02, 0.02))
	batch.configure(i, at, size, randf_range(LIFE.x, LIFE.y), PEAK, 0.12, vel, TINT, size * 0.45)
