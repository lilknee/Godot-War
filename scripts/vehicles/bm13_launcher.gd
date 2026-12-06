class_name Bm13Launcher
extends GradLauncher



































const BM_ROUNDS: = 7
const BM_CADENCE: = 0.45


const FIRE_ORDER: = [0, 6, 1, 5, 2, 4, 3]




const BM_REACH_K: = 0.8
const BM_MIN_K: = 0.85





const BM_ERROR_K: = 2.2




const BM_TRAVERSE_LIMIT: = deg_to_rad(5.0)

const BM_ELEV_MIN: = deg_to_rad(24.0)
const BM_ELEV_MAX: = deg_to_rad(45.0)


const BM_ELEV_RATE: = deg_to_rad(30.0)

const BM_REST_ELEV: = 0.0




const BM_REARM_TIME: = 12.0
const BM_REARM_CRATES: = 2.0

const BM_AUTO_REST: = 12.0


static func bm_min_range() -> float:
	return RtsSettings.i().grad_min_range * BM_MIN_K


static func bm_lay_max() -> float:
	return maxf(RtsSettings.i().grad_max_range * BM_REACH_K, bm_min_range() + 1.0)




static func bm_max_range() -> float:
	if IndirectReach.grad > 0.0:
		return IndirectReach.grad * BM_REACH_K
	return bm_lay_max() * IndirectReach.k


var _rails: Array[Marker3D] = []
var _rockets: Array[Node3D] = []
var _screw: Node3D = null
var _screw_head: Node3D = null
var _screw_rest: = Vector3.ZERO


var _screw_elev: = INF

var _shown: = -1


var _load_full: = -1.0


func setup(v: Vehicle, g: Node, rack: Node3D) -> void :
	rounds = BM_ROUNDS
	_yaw = REST_YAW
	_want_yaw = REST_YAW
	_elev = BM_REST_ELEV
	_want_elev = BM_REST_ELEV
	super.setup(v, g, rack)
	_rails.clear()
	_rockets.clear()
	if _cradle != null:
		for k in BM_ROUNDS:
			var m: = _cradle.get_node_or_null("Rail%d" % k) as Marker3D
			var r: = _cradle.get_node_or_null("Rocket%d" % k) as Node3D
			if m == null or r == null:
				push_warning("BM-13 has no Rail%d / Rocket%d -- re-run %s" % [k, k, Bm13Hull.BAKE])
				_rails.clear()
				_rockets.clear()
				break
			_rails.append(m)
			_rockets.append(r)
	_screw = rack.get_node_or_null("Screw") as Node3D if rack != null else null
	_screw_head = _cradle.get_node_or_null("ScrewHead") as Node3D if _cradle != null else null
	if _screw != null and _screw.has_meta(&"rest_head"):
		_screw_rest = (_screw.get_meta(&"rest_head") as Vector3) - _screw.position
	else:
		_screw = null
	_apply_lay()
	_sync_rockets()





func min_sheaf() -> float:
	return SHEAF_MIN


func _rack_rounds() -> int:
	return BM_ROUNDS


func _rack_cadence() -> float:
	return BM_CADENCE


func _rack_aim_error() -> float:
	return AIM_ERROR * BM_ERROR_K


func _rack_spread_error() -> float:
	return SPREAD_ERROR * BM_ERROR_K


func _rack_rearm_time() -> float:
	return BM_REARM_TIME


func _rack_rearm_crates() -> float:
	return BM_REARM_CRATES


func _rack_traverse_limit() -> float:
	return BM_TRAVERSE_LIMIT


func _rack_elev_rate() -> float:
	return BM_ELEV_RATE


func _rack_elev_min() -> float:
	return BM_ELEV_MIN


func _rack_elev_max() -> float:
	return BM_ELEV_MAX


func _rack_rest_elev() -> float:
	return BM_REST_ELEV


func _rack_auto_rest() -> float:
	return BM_AUTO_REST


func _rack_min_range() -> float:
	return bm_min_range()


func _rack_max_range() -> float:
	return bm_max_range()


func _rack_lay_max() -> float:
	return bm_lay_max()



func full_rounds() -> int:
	return BM_ROUNDS


func round_gap() -> float:
	return BM_CADENCE




func _physics_process(delta: float) -> void :
	super._physics_process(delta)

	if state == State.REARM_LOAD and _load_full < 0.0:
		_load_full = maxf(_rearm_t, 0.01)
	elif state != State.REARM_LOAD:
		_load_full = -1.0
	_sync_rockets()




func _sync_rockets() -> void :
	if _rockets.size() != BM_ROUNDS:
		return
	var n: = rounds
	if state == State.REARM_LOAD and _load_full > 0.0 and _rearm_t > 0.0:
		var done: = clampf(1.0 - _rearm_t / _load_full, 0.0, 1.0)
		n = rounds + int(floor(done * float(BM_ROUNDS - rounds)))
	n = clampi(n, 0, BM_ROUNDS)
	if n == _shown:
		return
	_shown = n

	for k in BM_ROUNDS:
		_rockets[int(FIRE_ORDER[k])].visible = k >= BM_ROUNDS - n



func net_rounds(n: int) -> void :
	rounds = clampi(n, 0, BM_ROUNDS)
	_sync_rockets()



func emptied() -> void :
	rounds = 0
	_sync_rockets()







func _apply_lay() -> void :
	if _cradle != null:
		_cradle.rotation.x = _elev
	_drag_screw()
	_net_back(_elev - BM_REST_ELEV)




func _drag_screw() -> void :
	if _screw == null or _screw_head == null or _cradle == null:
		return
	if _cradle.rotation.x == _screw_elev:
		return
	_screw_elev = _cradle.rotation.x
	var now: Vector3 = (_cradle.transform * _screw_head.position) - _screw.position
	var rest_len: = _screw_rest.length()
	if rest_len < 0.001 or now.length_squared() < 1e-06:
		return
	var d: = _screw_rest / rest_len
	var s: = now.length() / rest_len
	var stretch: = Basis(Vector3(1, 0, 0) + d * (d.x * (s - 1.0)), Vector3(0, 1, 0) + d * (d.y * (s - 1.0)), 
		Vector3(0, 0, 1) + d * (d.z * (s - 1.0)))
	_screw.basis = Basis(Quaternion(d, now.normalized())) * stretch







func _tube_point() -> Vector3:
	if _rails.size() != BM_ROUNDS:
		return super._tube_point()
	var k: = clampi(BM_ROUNDS - rounds, 0, BM_ROUNDS - 1)
	return _rails[int(FIRE_ORDER[k])].global_position



func _fire_one() -> bool:
	if not super._fire_one():
		return false
	if _rockets.size() == BM_ROUNDS:
		var k: = clampi(BM_ROUNDS - rounds, 0, BM_ROUNDS - 1)
		_rockets[int(FIRE_ORDER[k])].visible = false
		_shown = -1
	return true
