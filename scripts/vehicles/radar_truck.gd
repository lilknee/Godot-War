class_name RadarTruck
extends Node3D














































enum State{ARRIVING, SETTING_UP, DEPLOYED, PACKING, MOVING}
const STATE_NAME: = ["ARRIVING", "SETTING UP", "DEPLOYED", "PACKING UP", "ON THE MOVE"]


const JACK_T: = 2.2
const LIFT_T: = 2.6
const FOLD_T: = 5.4
const SPIN_UP_T: = 3.2
const SETUP_T: = JACK_T + LIFT_T + FOLD_T


const MAST_DROP: = 0.9
const JACK_RUN: = 0.86

const FOLD_ANGLE: = deg_to_rad(90.0)

const FOLD_HZ: = 1.35
const FOLD_ZETA: = 0.38


const SEARCH_RPM: = 6.0
const PACK_YAW_RATE: = 0.7

const WHEEL_R: = 0.5614
const WHEELBASE: = 4.826
const STEER_MAX: = deg_to_rad(30.0)


const AT_SPOT: = 6.0




const PAD: = 5.5


const RALLY_OUT: = 13.0
const RALLY_STEP: = 5.5

const DEAD_SAG: = deg_to_rad(38.0)

static var enabled: = not UserArgs.args.has("--noradar")

var veh: Vehicle = null
var game: Node = null
var model: Node3D = null
var state: int = State.ARRIVING

var spot: = Vector3.INF



var calls: = 0
var pending: = 0
var arrived: = 0






var rally: = Vector3.INF
var rally_sent: = 0

var up_t: = 0.0

var setups: = 0


var _jack: = 0.0
var _lift: = 0.0
var _fold: = 0.0

var _fold_x: = 0.0
var _fold_v: = 0.0
var _rpm: = 0.0
var _yaw: = 0.0
var _t: = 0.0
var _packing_to: = Vector3.INF
var _self_order: = false
var _wait_t: = 0.0
var _said_up: = false

var _roll: = 0.0
var _steer: = 0.0
var _prev_pos: = Vector3.INF
var _prev_yaw: = 0.0
var _dead_sag: = 0.0

var _sprung: Node3D = null
var _fold_node: Node3D = null
var _turn_node: Node3D = null
var _antenna: MeshInstance3D = null
var _wheels: Array[MeshInstance3D] = []
var _jacks: Array[MeshInstance3D] = []
var _jack_rest: Array[Vector3] = []
var _fold_rest: = Vector3.ZERO


func setup(v: Vehicle, g: Node, m: Node3D) -> void :
	veh = v
	game = g
	model = m




	_sprung = Node3D.new()
	_sprung.name = "Sprung"
	m.add_child(_sprung)
	for child in m.get_children():
		if child == _sprung:
			continue
		if child is MeshInstance3D and String(child.name).begins_with("Wheel"):
			_wheels.append(child)
			continue
		child.owner = null
		m.remove_child(child)
		_sprung.add_child(child)
	_antenna = _sprung.get_node_or_null("Antenna") as MeshInstance3D
	for nm in ["JackFL", "JackFR", "JackRL", "JackRR"]:
		var j: = _sprung.get_node_or_null(nm) as MeshInstance3D
		if j != null:
			_jacks.append(j)
			_jack_rest.append(j.position)


	if _antenna != null:
		_fold_rest = _antenna.position
		_fold_node = Node3D.new()
		_fold_node.name = "Fold"
		_fold_node.position = _fold_rest
		_sprung.add_child(_fold_node)
		_turn_node = Node3D.new()
		_turn_node.name = "Turn"
		_fold_node.add_child(_turn_node)
		_antenna.owner = null
		_sprung.remove_child(_antenna)
		_turn_node.add_child(_antenna)
		_antenna.position = Vector3.ZERO
	_dress()

	v._ride_body = _sprung
	v._ride_k = 1.0
	v._ride_axles = [-2.474, 1.203, 2.352]
	v._ride_half = 0.912
	v._ride_base = 4.826
	v._ride_pivot = Vector3(0.0, 1.1, 0.0)


	_yaw = 0.0
	_apply_pose()






func _dress() -> void :
	for mi in Vehicle._all_meshes(model):
		for i in mi.mesh.get_surface_count():
			var sm: = mi.mesh.surface_get_material(i) as StandardMaterial3D
			if sm == null:
				continue
			if sm.resource_name == "radar_mesh":
				if sm.transparency != BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR:
					sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
					sm.alpha_scissor_threshold = 0.5
					sm.cull_mode = BaseMaterial3D.CULL_DISABLED
			elif sm.cull_mode != BaseMaterial3D.CULL_BACK:
				sm.cull_mode = BaseMaterial3D.CULL_BACK





func send_to(at: Vector3) -> void :
	if veh == null or veh.dead:
		return
	spot = Vector3(at.x, 0.0, at.z)
	_self_order = true
	veh.order_to(spot)
	_self_order = false
	_set_state(State.ARRIVING)




func on_order(at: Vector3) -> void :
	if _self_order or veh == null or veh.dead:
		return
	spot = Vector3(at.x, 0.0, at.z)
	if state == State.SETTING_UP or state == State.DEPLOYED or state == State.PACKING:


		_packing_to = spot
		veh.stop()
		_set_state(State.PACKING)
		return
	_set_state(State.ARRIVING)


func _set_state(s: int) -> void :
	if state == s:
		return
	state = s
	_t = 0.0
	_wait_t = 0.0
	if s == State.DEPLOYED:
		up_t = 0.0
		setups += 1
		_said_up = false


func deployed() -> bool:
	return state == State.DEPLOYED and veh != null and not veh.dead




func standing() -> bool:
	return veh != null and not veh.dead\
	and (state == State.DEPLOYED or state == State.SETTING_UP)






func rally_point(nth: int) -> Vector3:
	if veh == null:
		return Vector3.INF
	if rally != Vector3.INF:
		var k: int = rally_sent % 9
		rally_sent += 1
		var fan: = Vector3.RIGHT.rotated(Vector3.UP, TAU * float(k) / 8.0) if k > 0\
		else Vector3.ZERO
		return rally + fan * 8.0
	var here: = veh.global_position
	var inward: = - Vector3(here.x, 0.0, here.z)
	inward = inward.normalized() if inward.length_squared() > 1.0 else Vector3.FORWARD
	var side: = Vector3(inward.z, 0.0, - inward.x)
	var k: = (nth % 5) - 2
	return here + inward * RALLY_OUT + side * (RALLY_STEP * k)




func setup_fraction() -> float:
	return clampf((_jack * JACK_T + _lift * LIFT_T + _fold * FOLD_T) / SETUP_T, 0.0, 1.0)



func tick(delta: float) -> void :
	if veh == null or game == null:
		return
	if veh.dead:
		_tick_dead(delta)
		_tick_visual(delta)
		return
	_t += delta
	match state:
		State.ARRIVING:
			if not veh.has_orders():


				if spot == Vector3.INF or veh.global_position.distance_to(spot) > AT_SPOT * 3.0:
					spot = Vector3(veh.global_position.x, 0.0, veh.global_position.z)
				_set_state(State.SETTING_UP)
		State.SETTING_UP:

			if _jack < 1.0:
				_jack = minf(_jack + delta / JACK_T, 1.0)
			elif _lift < 1.0:
				_lift = minf(_lift + delta / LIFT_T, 1.0)
			elif _fold < 1.0:
				_fold = minf(_fold + delta / FOLD_T, 1.0)
			else:
				_set_state(State.DEPLOYED)
				if game.has_method("on_sound"):
					game.on_sound(null, veh.global_position, Game.Sfx.RADIO, false)
		State.DEPLOYED:
			up_t += delta
			_rpm = move_toward(_rpm, SEARCH_RPM, SEARCH_RPM * delta / SPIN_UP_T)
		State.PACKING:




			if _rpm > 0.05:
				_rpm = move_toward(_rpm, 0.0, SEARCH_RPM * delta / SPIN_UP_T)
			elif absf(wrapf(_yaw, - PI, PI)) > 0.01:
				_rpm = 0.0
				var err: = wrapf( - _yaw, - PI, PI)
				_yaw = wrapf(_yaw + clampf(err, - PACK_YAW_RATE * delta, PACK_YAW_RATE * delta), 0.0, TAU)
			elif _fold > 0.0:
				_yaw = 0.0
				_fold = maxf(_fold - delta / FOLD_T, 0.0)
			elif _lift > 0.0:
				_lift = maxf(_lift - delta / LIFT_T, 0.0)
			elif _jack > 0.0:
				_jack = maxf(_jack - delta / JACK_T, 0.0)
			else:
				_set_state(State.MOVING)
				if _packing_to != Vector3.INF:
					_self_order = true
					veh.order_to(_packing_to)
					_self_order = false
					_packing_to = Vector3.INF
		State.MOVING:
			if not veh.has_orders():
				spot = Vector3(veh.global_position.x, 0.0, veh.global_position.z)
				_set_state(State.SETTING_UP)
	_tick_visual(delta)



func _tick_dead(delta: float) -> void :
	_rpm = move_toward(_rpm, 0.0, delta * 1.5)
	if _fold > 0.5:
		_dead_sag = minf(_dead_sag + delta * 0.35, 1.0)






func _tick_fold_spring(delta: float) -> void :
	var u: = _fold
	u = u * u * (3.0 - 2.0 * u)
	var w: = FOLD_HZ * TAU
	var acc: = w * w * (u - _fold_x) - 2.0 * FOLD_ZETA * w * _fold_v
	_fold_v += acc * delta
	_fold_x = clampf(_fold_x + _fold_v * delta, -0.05, 1.08)


func _apply_pose() -> void :
	if _fold_node != null:
		var sag: = _dead_sag * _dead_sag * (3.0 - 2.0 * _dead_sag)
		var pitch: = FOLD_ANGLE * (1.0 - _fold_x) + DEAD_SAG * sag
		_fold_node.rotation.x = pitch
		var lu: = _lift * _lift * (3.0 - 2.0 * _lift)
		_fold_node.position = _fold_rest - Vector3(0.0, MAST_DROP * (1.0 - lu), 0.0)
	if _turn_node != null:
		_turn_node.rotation.y = _yaw
	for i in _jacks.size():
		var ju: = _jack * _jack * (3.0 - 2.0 * _jack)
		_jacks[i].position = _jack_rest[i] + Vector3(0.0, JACK_RUN * (1.0 - ju), 0.0)


func _tick_visual(delta: float) -> void :
	_tick_fold_spring(delta)
	_yaw = wrapf(_yaw + _rpm / 60.0 * TAU * delta, 0.0, TAU)
	_apply_pose()

	var pos: = veh.global_position
	var yaw: = veh.global_rotation.y
	if _prev_pos == Vector3.INF or delta <= 0.0:
		_prev_pos = pos
		_prev_yaw = yaw
		return
	var fwd: Vector3 = - veh.global_transform.basis.z
	fwd.y = 0.0
	var moved: = Vector3(pos.x - _prev_pos.x, 0.0, pos.z - _prev_pos.z)
	var cap: float = Vehicle.TOP_SPEED[Vehicle.Kind.RADAR] * 2.0
	var v: = clampf(moved.dot(fwd.normalized()) / delta, - cap, cap)
	var rate: = clampf(wrapf(yaw - _prev_yaw, - PI, PI) / delta, -3.0, 3.0)
	_prev_pos = pos
	_prev_yaw = yaw
	_roll = wrapf(_roll - v / WHEEL_R * delta, - PI, PI)
	var want_steer: = 0.0
	if absf(v) > 0.3:
		want_steer = clampf(atan(rate * WHEELBASE / absf(v)), - STEER_MAX, STEER_MAX)
	_steer = lerpf(_steer, want_steer, minf(1.0, delta * 6.0))
	for wh in _wheels:
		var front: bool = wh.position.z < 0.0
		wh.rotation = Vector3(_roll, _steer if front else 0.0, 0.0)






func net_pack(b: StreamPeerBuffer) -> void :
	b.put_u8(clampi(state, 0, 255))
	b.put_u8(clampi(roundi(_jack * 255.0), 0, 255))
	b.put_u8(clampi(roundi(_lift * 255.0), 0, 255))
	b.put_u8(clampi(roundi(_fold * 255.0), 0, 255))
	b.put_u8(clampi(roundi(_dead_sag * 255.0), 0, 255))
	b.put_u16(int(fposmod(_yaw, TAU) / TAU * 65536.0) & 65535)
	b.put_u8(clampi(calls, 0, 255))
	b.put_u8(clampi(pending, 0, 255))
	b.put_u8(clampi(arrived, 0, 255))

	var has_rally: = rally != Vector3.INF and rally.is_finite()
	b.put_u8(1 if has_rally else 0)
	if has_rally:
		NetGame.put_v3(b, rally)


static func net_unpack(b: StreamPeerBuffer) -> Dictionary:
	var d: = {&"rstate": b.get_u8(), &"rjack": b.get_u8() / 255.0, &"rlift": b.get_u8() / 255.0, 
		&"rfold": b.get_u8() / 255.0, &"rsag": b.get_u8() / 255.0, 
		&"ryaw": b.get_u16() / 65536.0 * TAU, &"rcalls": b.get_u8(), &"rpending": b.get_u8(), 
		&"rarrived": b.get_u8()}
	d[&"rrally"] = NetGame.get_v3(b) if b.get_u8() == 1 else Vector3.INF
	return d


var _net_yaw: = -1.0
var _net_rpm: = 0.0





func net_apply(d: Dictionary) -> void :
	state = int(d.get(&"rstate", state))
	_jack = float(d.get(&"rjack", _jack))
	_lift = float(d.get(&"rlift", _lift))
	_fold = float(d.get(&"rfold", _fold))
	_dead_sag = float(d.get(&"rsag", _dead_sag))
	_net_yaw = float(d.get(&"ryaw", _yaw))
	calls = int(d.get(&"rcalls", calls))
	pending = int(d.get(&"rpending", pending))
	arrived = int(d.get(&"rarrived", arrived))
	rally = d.get(&"rrally", rally)
	_net_rpm = SEARCH_RPM if state == State.DEPLOYED else 0.0



func net_tick(delta: float) -> void :
	_rpm = move_toward(_rpm, _net_rpm, SEARCH_RPM * delta / SPIN_UP_T)
	if _net_yaw >= 0.0:

		var err: = wrapf(_net_yaw - _yaw, - PI, PI)
		_yaw = wrapf(_yaw + err * minf(1.0, delta * 1.5), 0.0, TAU)
	_tick_visual(delta)



func words() -> String:
	var s: String = STATE_NAME[clampi(state, 0, STATE_NAME.size() - 1)]
	if state == State.SETTING_UP:
		s += " %d%%" % int(setup_fraction() * 100.0)
	return "%s · tanks called %d · arrived %d" % [s, calls, arrived]










static func placement_error(g: Node, at: Vector3, in_team: int) -> String:
	if not enabled:
		return "NOT IN THIS BUILD"
	if g == null or g.arena == null or g.trench == null:
		return "NO GROUND"
	var net = g.get("supply")
	if net == null:
		return "NO SUPPLY"
	if in_team >= net.gates.size() or net.gates[in_team] == Vector3.INF:
		return "NO SUPPLY ROUTE"
	if net.has_method("radar_of") and net.radar_of(in_team) != null:
		return "THE RADAR IS ALREADY ON THE MAP"
	var half: float = g.arena.half - 6.0
	if absf(at.x) > half or absf(at.z) > half:
		return "OFF MAP"
	var r: = Rect2(at.x - PAD * 0.5, at.z - PAD * 0.5, PAD, PAD)




	if not g.arena.ground_free(r, 0.0, true):
		return "NO ROOM"
	if not net.rect_clear_of_supply_roads(r, 0.0):
		return "ON THE SUPPLY ROAD"
	if not net.off_supply_road(at, SupplyNet.ROAD_CLEAR):
		return "ON THE SUPPLY ROAD"
	if g.trench.on_carve(at):
		return "TOO NEAR A PIT"
	var pits = g.get("pits")
	for p in (pits if pits != null else []):
		if is_instance_valid(p) and (p as TankPit).carve.grow(2.0).intersects(r):
			return "TOO NEAR A PIT"
	var live: = r.grow(-1.2)
	for b in g.arena.boxes:
		if b.dead:
			continue
		var bc: Vector3 = b.center
		var bs: Vector3 = b.size
		if live.intersects(Rect2(bc.x - bs.x * 0.5, bc.z - bs.z * 0.5, bs.x, bs.z)):
			return "SOMETHING IN THE WAY"
	return ""
