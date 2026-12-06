class_name LorryBudget
extends RefCounted





























static var on: bool = not UserArgs.args.has("--nolorrybudget")

const LEVELS: = [[12, 9], [24, 19], [40, 33]]
const FAR_STRIDE: = [1, 2, 3, 4]


const REACH: = [[100.0, 80.0], [130.0, 115.0]]
const REACH_STEP: = [0, 2, 3]
const NEAR_PAD: = 45.0
const EVERY_S: = 1.0

static var level: = 0
static var lorries: = 0

static var forced: int = _forced_arg()
static var _reach: = 0
static var _t: = 0.0

static var _cx: = 0.0
static var _cz: = 0.0
static var _r2: = -1.0

static var skipped: = 0


static func _forced_arg() -> int:
	for a in UserArgs.args:
		if String(a).begins_with("--lorrybudget="):
			return clampi(int(String(a).get_slice("=", 1)), 0, LEVELS.size())
	return -1




static func tick(g: Game, delta: float) -> void :
	if not on:
		_r2 = -1.0
		if level != 0:
			level = 0
			_apply(g)
		return
	if g._cam_pivot != null and is_instance_valid(g._cam_pivot):
		var piv: Vector3 = g._cam_pivot.global_position
		var r: = QuietUnits.view_r(g) + NEAR_PAD
		_cx = piv.x
		_cz = piv.z
		_r2 = r * r
	else:
		_r2 = -1.0
	_t -= delta
	if _t > 0.0:
		return
	_t = EVERY_S

	var tp: int = g._prof_begin()
	var n: = 0
	for v in g.vehicles:
		if is_instance_valid(v) and not v.dead and v.kind == Vehicle.Kind.TRUCK:
			n += 1
	lorries = n
	var lv: = level
	if forced >= 0:
		lv = forced
	else:
		while lv < LEVELS.size() and n > int(LEVELS[lv][0]):
			lv += 1
		while lv > 0 and n <= int(LEVELS[lv - 1][1]):
			lv -= 1
	level = lv
	var z: float = g._cam_zoom
	while _reach < REACH.size() and z > float(REACH[_reach][0]):
		_reach += 1
	while _reach > 0 and z < float(REACH[_reach - 1][1]):
		_reach -= 1
	LorryFar.refresh()
	_apply(g)
	g._prof_end(&"lorry_budget", tp)



static func step_wanted() -> int:
	return mini(level, int(REACH_STEP[_reach]))




static func _apply(g: Game) -> void :
	var live: = step_wanted()
	for v in g.vehicles:
		if not is_instance_valid(v) or v.kind != Vehicle.Kind.TRUCK:
			continue
		if not is_instance_valid(v._lb_body):
			v._lb_body = v.get_node_or_null(^"Model/Body") as MeshInstance3D
			v.lb_want = 0
			v.lb_step = 0
			if v._lb_body == null:
				continue

			LorryFar.steps_for((v._lb_body as MeshInstance3D).mesh)
		var want: = 0 if v.dead else live
		if v.lb_want == want:
			continue
		v.lb_want = want
		v.lb_step = LorryFar.apply(v._lb_body, want)




static func far_delta(v: Vehicle, delta: float) -> float:
	var st: int = FAR_STRIDE[level] if on else 1
	if st <= 1 or v.dead or _r2 < 0.0:
		return _take(v, delta)
	var p: Vector3 = v.global_position
	var dx: = p.x - _cx
	var dz: = p.z - _cz
	if dx * dx + dz * dz <= _r2:
		return _take(v, delta)
	v._lb_acc += delta
	if (Engine.get_physics_frames() + v.get_instance_id()) % st != 0:
		skipped += 1
		return 0.0
	return _take(v, 0.0)


static func _take(v: Vehicle, delta: float) -> float:
	if v._lb_acc > 0.0:
		delta += v._lb_acc
		v._lb_acc = 0.0
	return delta




static func far_turn(v: Vehicle) -> bool:
	var st: int = FAR_STRIDE[level] if on else 1
	if st <= 1 or v.dead or _r2 < 0.0:
		return true
	if (Engine.get_physics_frames() + v.get_instance_id()) % st == 0:
		return true
	var p: Vector3 = v.global_position
	var dx: = p.x - _cx
	var dz: = p.z - _cz
	return dx * dx + dz * dz <= _r2
