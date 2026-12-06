class_name LorryBack
extends RefCounted























static var on: bool = not UserArgs.args.has("--oldlorryorder")

const IDLE: = 8.0

const JOIN_NEAR: = 9.0

const CLEAR: = 30.0

const ASKED: = 45.0

const RETRY: = 6.0

static var sent_back: = 0
static var rejoined: = 0




static func tick(net, f, run: Dictionary, delta: float) -> void :
	if not on or Net.puppet():
		return
	var st: = int(run.state)
	if st != SupplyNet.Run.INBOUND and st != SupplyNet.Run.RETURNING:
		return
	var truck = run.get("truck")
	if truck == null or not is_instance_valid(truck):
		return
	var v: Vehicle = truck
	if v.dead or not v.off_run:
		if run.has("off_t"):
			run.erase("off_t")
			run.erase("back")
		return

	if bool(run.get("stranded", false)) or not net.is_live(f):
		return
	var road: PackedVector3Array = net.haul_path(f)
	if road.size() < 2:
		return
	var at: Vector3 = _rejoin_at(road, v.global_position)
	var near: bool = Vector2(v.global_position.x - at.x, v.global_position.z - at.z).length() <= JOIN_NEAR
	if v.has_orders():

		run["off_t"] = 0.0
		if bool(run.get("back", false)) and near:
			_join(net, f, run, v, st, road)
		return
	run["off_t"] = float(run.get("off_t", 0.0)) + delta
	var back: bool = bool(run.get("back", false))
	if near and (back or float(run.off_t) >= IDLE):
		_join(net, f, run, v, st, road)
		return
	if float(run.off_t) >= (RETRY if back else IDLE):
		_send(run, v, at)




static func asked_back(net, v: Vehicle, at: Vector3) -> bool:
	if not on or Net.puppet() or net == null or v == null or not v.off_run and not v.railed:
		return false
	for f in net.fobs:
		if not is_instance_valid(f) or f.team != v.team:
			continue
		for run: Dictionary in net._runs.get(f.get_instance_id(), []):
			if run.get("truck") != v:
				continue
			var st: = int(run.state)
			if st != SupplyNet.Run.INBOUND and st != SupplyNet.Run.RETURNING:
				return false
			var drop: Vector3 = f.delivery_point()
			var gate: Vector3 = net.gates[f.team] if f.team < net.gates.size() else Vector3.INF

			var to_base: bool = Vector2(at.x - drop.x, at.z - drop.z).length() <= ASKED or SupplyNet.FOB_DOORS.gap(f, at) <= ASKED
			var to_gate: = gate != Vector3.INF and Vector2(at.x - gate.x, at.z - gate.z).length() <= ASKED
			if not to_base and not to_gate:
				return false
			if v.railed:

				return true
			var road: PackedVector3Array = net.haul_path(f)
			if road.size() < 2:
				return false
			_send(run, v, _rejoin_at(road, v.global_position))
			return true
	return false



static func _send(run: Dictionary, v: Vehicle, at: Vector3) -> void :
	run["back"] = true
	run["off_t"] = 0.0
	v._back_issuing = true
	v.order_to(at)
	v._back_issuing = false
	sent_back += 1



static func _join(net, f, run: Dictionary, v: Vehicle, st: int, road: PackedVector3Array) -> void :
	v.follow_path(road if st == SupplyNet.Run.INBOUND else net._haul_home(f))
	run.erase("off_t")
	run.erase("back")
	rejoined += 1



static func _rejoin_at(road: PackedVector3Array, p: Vector3) -> Vector3:
	var total: = 0.0
	for i in range(1, road.size()):
		total += Vector2(road[i].x - road[i - 1].x, road[i].z - road[i - 1].z).length()
	var best_s: = 0.0
	var best_d: = INF
	var run_s: = 0.0
	var p2: = Vector2(p.x, p.z)
	for i in range(1, road.size()):
		var a: = Vector2(road[i - 1].x, road[i - 1].z)
		var b: = Vector2(road[i].x, road[i].z)
		var ab: = b - a
		var len: = ab.length()
		if len < 0.01:
			continue
		var t: = clampf((p2 - a).dot(ab) / (len * len), 0.0, 1.0)
		var d: = (a + ab * t).distance_to(p2)
		if d < best_d:
			best_d = d
			best_s = run_s + len * t
		run_s += len
	var most: = maxf(total - CLEAR, total * 0.5)
	return _at_length(road, minf(best_s, most))


static func _at_length(road: PackedVector3Array, s: float) -> Vector3:
	var run_s: = 0.0
	for i in range(1, road.size()):
		var a: = road[i - 1]
		var b: = road[i]
		var len: = Vector2(b.x - a.x, b.z - a.z).length()
		if run_s + len >= s and len > 0.01:
			var q: = a.lerp(b, (s - run_s) / len)
			return Vector3(q.x, 0.0, q.z)
		run_s += len
	var e: = road[road.size() - 1]
	return Vector3(e.x, 0.0, e.z)
