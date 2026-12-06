class_name BloodBurstFX
extends MuzzleBlastFX


























static var on: = not UserArgs.args.has("--nobloodburst")
const BLOOD_DIR: = "res://Assets/Blood/xg/"
const SHADER_PATH: = "res://shaders/blood_burst.gdshader"

const SAME_BEARING: = 0.03


func _init() -> void :
	kind = &"blood"

	shader_path = SHADER_PATH
	shadows = false
	drifts = true
	tints = true
	pool = 64
	lanes = 2
	end_from = 0.72
	end_to = 1.0





func set_style(s: String) -> bool:
	var p: = ""
	for a: String in UserArgs.args:
		if a.begins_with("--bloodatlas="):
			p = a.substr(13)
	if p == "" or not FileAccess.file_exists(p):
		p = BLOOD_DIR + "blood_%s.json" % s
	if not FileAccess.file_exists(p):
		p = BLOOD_DIR + "blood_snow.json"
	if not FileAccess.file_exists(p):
		style = s
		enabled = false
		return false
	atlas_override = p
	return super (s)





func fire(at: Vector3, bore: Vector3, scale: = 1.0, tint: = Color(1.0, 1.0, 1.0)) -> bool:
	if not enabled or _batch == null or _bore.is_empty():
		return false
	var cam: = get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam == null:
		return false
	var b: = bore.normalized() if bore.length_squared() > 1e-06 else Vector3.FORWARD
	var seen: = atan2(b.dot(cam.global_transform.basis.y), b.dot(cam.global_transform.basis.x))
	var best: = INF
	for i in _bore.size():
		best = minf(best, absf(wrapf(seen - _bore[i], - PI, PI)))
	var pick: Array[int] = []
	for i in _bore.size():
		if absf(wrapf(seen - _bore[i], - PI, PI)) <= best + SAME_BEARING:
			pick.append(i)
	var ti: int = pick[_rng.randi() % pick.size()]
	var turn: = clampf(wrapf(seen - _bore[ti], - PI, PI), - MAX_TURN, MAX_TURN)
	return _fire_take(at, b, scale, ti, turn, tint)





func warm_at(at: Vector3) -> void :
	if not enabled or _lane_nodes.is_empty() or not is_inside_tree():
		return
	var now: = _now()
	for k in _lane_nodes.size():
		var lane: = _lane_nodes[k]
		if now < _lane_until[k] and _lane_lo[k] != Vector3.INF:
			continue
		lane.custom_aabb = AABB(at - Vector3.ONE, Vector3.ONE * 2.0)
		lane.visible = true
		_lane_until[k] = maxf(_lane_until[k], now + 0.5)
