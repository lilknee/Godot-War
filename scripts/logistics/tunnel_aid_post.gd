class_name TunnelAidPost
extends Node3D








































const BUILD_WORK: = 100.0
const BUILD_CREW: = 2

const BEDS: = 3
const BEARERS: = 2


const BED_GAP: = 0.72
const DOCTOR_OFF: = 0.62
const LAMP_COL: = Color(1.0, 0.92, 0.8)

const ROUTE_EVERY: = 1.2
const ARRIVE: = 0.5

var game: Node = null
var net: TunnelNet = null
var team: = 0
var cell: = Vector2i(-9999, -9999)
var built: = false

var hp: = 1.0
var medics: Array = []

var doctor: SoldierBrain = null
var _doc_goal: = Vector3.INF
var _doc_route_t: = 0.0

var tent: MedicTent = null
var _squad: Squad = null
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
	name = "AidPost_%d_%d" % [c.x, c.y]





func door_point() -> Vector3:
	return global_position - _dir * 1.15


func spawn_point() -> Vector3:
	return door_point()


func medic_count() -> int:
	var k: = 0
	for m in medics:
		if is_instance_valid(m) and m.body != null and is_instance_valid(m.body)\
		and not m.body.dead and not m.body.retired:
			k += 1
	return k



func bed_xf(i: int) -> Transform3D:
	var at: Vector3 = global_position + _along * (float(i) - float(BEDS - 1) * 0.5) * BED_GAP\
	- _dir * 0.28


	var b: = Basis(_along, Vector3.UP, - _dir)
	return Transform3D(b, at)




func patient_count() -> int:
	if tent != null and is_instance_valid(tent):
		return tent.patients.size()
	var n: = 0
	if game != null and "stretchers" in game:
		for st in game.stretchers:
			if st != null and is_instance_valid(st) and st.mode == Stretcher.Mode.GROUND\
			and st.casualty != null and is_instance_valid(st.casualty)\
			and st.rest.origin.distance_to(global_position) < BED_GAP * float(BEDS) + 1.0:
				n += 1
	return n




func idle_point(i: int) -> Vector3:
	return door_point() + _along * ( - (float(BEDS - 1) * 0.5 + 0.9) * BED_GAP + float(i) * 0.8)\
	- _dir * 0.2



func squad() -> Squad:
	if _squad == null or not is_instance_valid(_squad):
		_squad = Squad.new()
		_squad.name = "AidPostSection"
		_squad.team = team
		_squad.game = game
		_squad.medical = true
		_squad.objective = door_point()
		add_child(_squad)
	return _squad




func raise() -> void :
	if built:
		return
	built = true
	_build_meshes()
	if Net.puppet():
		return
	tent = MedicTent.new()
	add_child(tent)
	tent.init(game, self)
	if game != null and game.has_method("spawn_aid_post_men"):
		var men: Array = game.spawn_aid_post_men(self)
		for i in men.size():
			var b: SoldierBrain = men[i]
			if b == null:
				continue
			b.lend_body()
			if i < BEARERS:
				medics.append(b)
			else:
				doctor = b



const CROSS_INK: = Color(0.05, 0.5, 0.26)
const CROSS_FIELD: = Color(0.82, 0.8, 0.74)


func _build_meshes() -> void :
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var cl: = PackedColorArray()
	var basis: = Basis(_along, Vector3.UP, - _dir)
	var timber: = TunnelNet.COL_TIMBER





	var cx: float = (float(BEDS - 1) * 0.5 + 0.9) * BED_GAP
	TunnelNet.push_box(v, n, cl, Vector3(cx, 0.21, 0.16), Vector3(0.52, 0.42, 0.4), 
		Color(0.36, 0.4, 0.3), TrenchNet.KIND_TIMBER, basis)
	TunnelNet.push_box(v, n, cl, Vector3(cx, 0.426, 0.16), Vector3(0.36, 0.014, 0.34), 
		CROSS_FIELD, TrenchNet.KIND_TIMBER, basis)
	TunnelNet.push_box(v, n, cl, Vector3(cx, 0.437, 0.16), Vector3(0.28, 0.03, 0.08), 
		CROSS_INK, TrenchNet.KIND_TIMBER, basis)
	TunnelNet.push_box(v, n, cl, Vector3(cx, 0.437, 0.16), Vector3(0.08, 0.03, 0.28), 
		CROSS_INK, TrenchNet.KIND_TIMBER, basis)
	TunnelNet.push_box(v, n, cl, Vector3(cx + 0.42, 0.17, 0.12), Vector3(0.18, 0.34, 0.3), 
		Color(0.3, 0.33, 0.24), TrenchNet.KIND_TIMBER, basis)
	TunnelNet.push_box(v, n, cl, Vector3(cx + 0.1, 1.1, 0.36), Vector3(0.9, 0.04, 0.22), 
		timber, TrenchNet.KIND_TIMBER, basis)
	for k in 4:
		TunnelNet.push_box(v, n, cl, Vector3(cx - 0.3 + float(k) * 0.2, 1.21, 0.36), 
			Vector3(0.07, 0.18, 0.07), Color(0.55, 0.62, 0.6), TrenchNet.KIND_TIMBER, basis)

	TunnelNet.push_box(v, n, cl, Vector3(0.0, 1.48, 0.44), Vector3(0.62, 0.42, 0.03), 
		CROSS_FIELD, TrenchNet.KIND_TIMBER, basis)
	TunnelNet.push_box(v, n, cl, Vector3(0.0, 1.48, 0.46), Vector3(0.36, 0.09, 0.01), 
		CROSS_INK, TrenchNet.KIND_TIMBER, basis)
	TunnelNet.push_box(v, n, cl, Vector3(0.0, 1.48, 0.46), Vector3(0.09, 0.36, 0.01), 
		CROSS_INK, TrenchNet.KIND_TIMBER, basis)
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = cl
	var am: = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_mesh = MeshInstance3D.new()
	_mesh.name = "Ward"
	_mesh.mesh = am
	_mesh.material_override = net.material() if net != null else null
	_mesh.layers = TunnelNet.LAYER
	_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mesh)
	_light = OmniLight3D.new()
	_light.name = "Light"
	_light.set_script(TunnelNet.DOUSED)
	_light.light_color = LAMP_COL
	_light.light_energy = 1.7
	_light.omni_range = 5.2
	_light.omni_attenuation = 1.3
	_light.shadow_enabled = false
	_light.light_cull_mask = TunnelNet.LAYER
	_light.layers = TunnelNet.LAYER
	_light.position = Vector3(0.0, TunnelNet.WALL_H - 0.45, 0.0) - _dir * 0.2
	add_child(_light)
	if net != null:
		net.register_light(_light)






func _physics_process(delta: float) -> void :
	if Net.puppet() or not built or game == null or doctor == null or not is_instance_valid(doctor):
		return
	var s: Soldier = doctor.body
	if s == null or not is_instance_valid(s) or s.dead:
		doctor = null
		return
	if s.downed:


		if doctor.suspended:
			doctor.suspended = false
		return
	if not doctor.suspended:
		doctor.lend_body()
	var goal: = door_point() + _along * (float(BEDS - 1) * 0.5 + 0.9) * BED_GAP
	var face: = Vector3.INF
	var kneel: = false
	if tent != null and not tent.patients.is_empty():
		var pt: Dictionary = tent.patients[0]
		var bed: Transform3D = bed_xf(int(pt.get("bed", 0)))
		goal = bed.origin - _dir * DOCTOR_OFF + _along * 0.0
		face = bed.origin
		kneel = true
	_doc_route_t -= delta
	var flat: = Vector2(s.global_position.x - goal.x, s.global_position.z - goal.z).length()
	if flat > ARRIVE:
		if _doc_goal.distance_to(goal) > 0.4 or _doc_route_t <= 0.0 or not s.is_moving():
			_doc_goal = goal
			_doc_route_t = ROUTE_EVERY
			doctor.errand_path(goal, 1.4)
		s.set_stance(0.0)
		return
	if s.is_moving():
		s.halt()
	s.set_stance(1.0 if kneel else 0.0)
	if face != Vector3.INF:
		var look: = face - s.global_position
		look.y = 0.0
		if look.length_squared() > 0.01:
			s.face(look.normalized())



func shutdown() -> void :
	if tent != null and is_instance_valid(tent):
		tent.shutdown()
	for m in medics:
		if is_instance_valid(m) and m.suspended:
			m.take_body_back()
	medics.clear()
	if doctor != null and is_instance_valid(doctor) and doctor.suspended:
		doctor.take_body_back()
	doctor = null



func words() -> String:
	var out: = "aid post beds %d/%d bearers %d doctor %s" % [patient_count(), BEDS, 
		medic_count(), "yes" if doctor != null and is_instance_valid(doctor) else "no"]
	if tent != null and is_instance_valid(tent):
		out += " | in %d out %d jobs %d" % [tent.admitted, tent.restored, tent.jobs.size()]
	return out
