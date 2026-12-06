class_name TunnelQuarters
extends Node3D









































const BUILD_WORK: = 120.0
const BUILD_CREW: = 2
const LAMP_COL: = Color(1.0, 0.86, 0.62)

const BUNK_L: = 1.9
const BUNK_W: = 0.72
const BUNK_H: = 0.42

signal produced(who, kind, unit)

var game: Node = null
var net: TunnelNet = null
var team: = 0
var cell: = Vector2i(-9999, -9999)
var built: = false

var kind: int = Facility.Kind.BARRACKS
var hp: = 1.0
var queue: Array[int] = []

var queue_paid: = PackedVector2Array()

var queue_force: = PackedInt32Array()
var last_force: = -1
var cancel_force: = -1
var auto: = false
var rally: = Vector3.INF
var rally_sent: = 0
var _cycle_t: = 0.0
var _clock_on: = false

var net_queued: = -1
var net_progress: = -1.0
var made: = 0
var _mesh: MeshInstance3D = null
var _light: OmniLight3D = null
var _anchor: = {}
var _along: = Vector3.RIGHT
var _dir: = Vector3.FORWARD


func setup(g: Node, n: TunnelNet, in_team: int, c: Vector2i) -> void :
	game = g
	net = n
	team = in_team
	cell = c
	_anchor = n.fixture_anchor(c)
	global_position = _anchor.at
	_dir = _anchor.dir
	_along = Vector3( - _dir.z, 0.0, _dir.x)
	name = "Quarters_%d_%d" % [c.x, c.y]



	var human: bool = g != null and g.has_method("human_team") and bool(g.human_team(in_team))
	auto = not human




func order(unit: = -1, paid: = -1.0, men: = -1, by_force: = -1) -> void :
	if not built or hp <= 0.0:
		return
	queue.append(unit)
	queue_paid.append(Vector2(paid, float(men)))
	queue_force.append(by_force)



func cancel_at(i: int) -> Vector2:
	if i < 0 or i >= queue.size():
		return Vector2(-1.0, -1.0)
	queue.remove_at(i)
	var paid: = Vector2(-1.0, -1.0)
	if i < queue_paid.size():
		paid = queue_paid[i]
		queue_paid.remove_at(i)
	cancel_force = -1
	if i < queue_force.size():
		cancel_force = queue_force[i]
		queue_force.remove_at(i)
	if i == 0:
		_cycle_t = 0.0
	return paid


func queued() -> int:
	if net_queued >= 0 and Net.puppet():
		return net_queued
	return queue.size()




func supplied() -> bool:
	if game == null or game.get("supply") == null:
		return built
	for f in game.supply.fobs:
		if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0\
		and game.supply.is_live(f):
			return true
	return false


func orphaned() -> bool:
	return not supplied()


func medic_room() -> int:
	return 1 << 20


func medic_count() -> int:
	return 0


func patient_count() -> int:
	return 0


func cycle_time() -> float:
	if game != null and game.get("supply") != null and game.supply.has_method(&"cycle_of"):
		return float(game.supply.cycle_of(team, kind))
	return Facility.CYCLE[kind]


func progress() -> float:
	if net_progress >= 0.0 and Net.puppet():
		return net_progress
	if not auto and queue.is_empty():
		return 0.0
	var t: = _cycle_t
	if _clock_on and game != null and game.get("supply") != null\
	and game.supply.has_method("since_tick"):
		t += float(game.supply.since_tick())
	return clampf(t / cycle_time(), 0.0, 1.0)



func spawn_point() -> Vector3:
	return global_position - _dir * 1.2


func door_point() -> Vector3:
	return spawn_point()


func integrity() -> float:
	return hp


func take_blast(_amount: float, _from: = Vector3.INF) -> void :
	pass



func tick(delta: float) -> void :
	_clock_on = false
	if not built or hp <= 0.0 or Net.puppet():
		return
	if not supplied():
		return
	var sup = game.supply
	if auto:
		if sup.balance(team) < _own_unit_cost():
			return

		if sup.has_method(&"has_force_room") and not sup.has_force_room(team, 1.0):
			return

		if sup.has_method(&"has_men") and not sup.has_men(team, 1):
			return
	elif queue.is_empty():
		_cycle_t = 0.0
		return


	if not room_below():
		_cycle_t = minf(_cycle_t, cycle_time())
		return
	_cycle_t += delta
	_clock_on = true
	if _cycle_t < cycle_time():
		return
	_cycle_t = 0.0
	var unit: = -1
	if auto:
		if sup.has_method(&"has_men") and not sup.has_men(team, 1):
			return
		if not sup.spend(team, _own_unit_cost()):
			return
		if sup.has_method(&"spend_men"):
			sup.spend_men(team, 1)
	else:
		unit = queue.pop_front()
		if not queue_paid.is_empty():
			queue_paid.remove_at(0)
		last_force = -1
		if not queue_force.is_empty():
			last_force = queue_force[0]
			queue_force.remove_at(0)
	made += 1
	produced.emit(self, kind, unit)








func room_below() -> bool:
	if net == null or not is_instance_valid(net) or game == null:
		return true
	var e = net.entrance_for(cell)
	if e == null:
		return false
	var cap: int = net.capacity_for(e)
	var below_n: = 0
	for s in game.soldiers:
		if is_instance_valid(s) and s.team == team and s.below and not s.dead:
			below_n += 1
	return below_n < cap


func _own_unit_cost() -> float:
	var sup = game.supply if game != null else null
	if sup != null and sup.has_method(&"unit_price"):
		return float(sup.unit_price(team, CommandLayer.Tool.RIFLEMAN))
	return Facility.unit_cost(kind)




func raise() -> void :
	if built:
		return
	built = true
	_build_meshes()


func _build_meshes() -> void :
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var cl: = PackedColorArray()
	var basis: = Basis(_along, Vector3.UP, - _dir)
	var timber: = TunnelNet.COL_TIMBER
	var blanket: = Color(0.3, 0.34, 0.26)
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(cell)


	for k in 2:
		var bx: float = (float(k) - 0.5) * (BUNK_L + 0.18)
		for sx in [ - BUNK_L * 0.5 + 0.08, BUNK_L * 0.5 - 0.08]:
			for sz in [ - BUNK_W * 0.5 + 0.06, BUNK_W * 0.5 - 0.06]:
				TunnelNet.push_box(v, n, cl, Vector3(bx + sx, BUNK_H * 0.5, sz + 0.14), 
					Vector3(0.07, BUNK_H, 0.07), timber * 0.9, TrenchNet.KIND_TIMBER, basis)
		TunnelNet.push_box(v, n, cl, Vector3(bx, BUNK_H + 0.02, 0.14), Vector3(BUNK_L, 0.05, BUNK_W), 
			timber, TrenchNet.KIND_TIMBER, basis)
		TunnelNet.push_box(v, n, cl, Vector3(bx, BUNK_H + 0.09, 0.14), Vector3(BUNK_L - 0.2, 0.09, BUNK_W - 0.1), 
			blanket.lerp(Color(0.42, 0.36, 0.28), rng.randf_range(0.0, 0.5)), TrenchNet.KIND_TIMBER, basis)
		TunnelNet.push_box(v, n, cl, Vector3(bx + (BUNK_L * 0.5 - 0.22) * (1.0 if k == 0 else -1.0), 
			BUNK_H + 0.19, 0.14), Vector3(0.3, 0.13, 0.36), Color(0.36, 0.33, 0.27), 
			TrenchNet.KIND_TIMBER, basis)

	TunnelNet.push_box(v, n, cl, Vector3(0.0, 1.05, 0.44), Vector3(1.3, 0.05, 0.05), 
		timber, TrenchNet.KIND_TIMBER, basis)
	for k in 4:
		TunnelNet.push_box(v, n, cl, Vector3(-0.45 + float(k) * 0.3, 0.55, 0.4), 
			Vector3(0.05, 1.05, 0.05), Color(0.22, 0.19, 0.15), TrenchNet.KIND_TIMBER, basis)

	var tx: float = BUNK_L + 0.75
	TunnelNet.push_box(v, n, cl, Vector3(tx, 0.62, 0.1), Vector3(0.6, 0.04, 0.5), 
		timber, TrenchNet.KIND_TIMBER, basis)
	for sx in [-0.25, 0.25]:
		TunnelNet.push_box(v, n, cl, Vector3(tx + sx, 0.3, 0.1), Vector3(0.05, 0.6, 0.05), 
			timber * 0.9, TrenchNet.KIND_TIMBER, basis)
	TunnelNet.push_box(v, n, cl, Vector3(tx + 0.12, 0.69, 0.02), Vector3(0.09, 0.1, 0.09), 
		Color(0.55, 0.58, 0.55), TrenchNet.KIND_TIMBER, basis)
	TunnelNet.push_box(v, n, cl, Vector3(tx - 0.1, 0.645, 0.16), Vector3(0.22, 0.01, 0.3), 
		Color(0.78, 0.76, 0.68), TrenchNet.KIND_TIMBER, basis)
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = cl
	var am: = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_mesh = MeshInstance3D.new()
	_mesh.name = "Bunks"
	_mesh.mesh = am
	_mesh.material_override = net.material() if net != null else null
	_mesh.layers = TunnelNet.LAYER
	_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mesh)
	_light = OmniLight3D.new()
	_light.name = "Light"
	_light.set_script(TunnelNet.DOUSED)
	_light.light_color = LAMP_COL
	_light.light_energy = 1.5
	_light.omni_range = 5.0
	_light.omni_attenuation = 1.3
	_light.shadow_enabled = false
	_light.light_cull_mask = TunnelNet.LAYER
	_light.layers = TunnelNet.LAYER
	_light.position = Vector3(0.0, TunnelNet.WALL_H - 0.45, 0.0) - _dir * 0.2 + _along * (BUNK_L * 0.5)
	add_child(_light)
	if net != null:
		net.register_light(_light)


func shutdown() -> void :
	queue.clear()
	queue_paid.clear()
	queue_force.clear()



func words() -> String:
	return "tunnel barracks book %d clock %.0f%% made %d%s" % [queued(), progress() * 100.0, made, 
		"" if supplied() else " (no base)"]
