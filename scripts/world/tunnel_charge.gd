class_name TunnelCharge
extends Node3D





















const BUILD_WORK: = 30.0
const BUILD_CREW: = 1


const LETHAL: = 4.2
const BLAST: = 8.0
const DAMAGE: = 320.0
const REACH: = 1

const TROUGH_R: = 2.4

const WINK_EVERY: = 2.2

var game: Node = null
var net: TunnelNet = null
var team: = 0
var cell: = Vector2i(-9999, -9999)
var built: = false
var blown: = false
var _mesh: MeshInstance3D = null
var _lamp: MeshInstance3D = null
var _lamp_mat: StandardMaterial3D = null
var _anchor: = {}
var _t: = 0.0


func setup(g: Node, n: TunnelNet, in_team: int, c: Vector2i) -> void :
	game = g
	net = n
	team = in_team
	cell = c
	_anchor = n.fixture_anchor(c)
	global_position = _anchor.at
	name = "Charge_%d_%d" % [c.x, c.y]



func raise() -> void :
	if built:
		return
	built = true
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var cl: = PackedColorArray()
	var dir: Vector3 = _anchor.dir
	var across: = Vector3( - dir.z, 0.0, dir.x)
	var basis: = Basis(across, Vector3.UP, - dir)

	TunnelNet.push_box(v, n, cl, Vector3(0.0, 1.15, 0.3), Vector3(0.26, 0.09, 0.12), 
		Color(0.62, 0.58, 0.4), TrenchNet.KIND_TIMBER, basis)
	for x in [-0.07, 0.07]:
		TunnelNet.push_box(v, n, cl, Vector3(x, 1.15, 0.3), Vector3(0.03, 0.1, 0.13), 
			Color(0.12, 0.12, 0.12), TrenchNet.KIND_TIMBER, basis)

	TunnelNet.push_box(v, n, cl, Vector3(0.0, 0.58, 0.37), Vector3(0.015, 1.1, 0.015), 
		Color(0.1, 0.09, 0.08), TrenchNet.KIND_TIMBER, basis)
	TunnelNet.push_box(v, n, cl, Vector3(0.9, 0.03, 0.37), Vector3(1.8, 0.015, 0.015), 
		Color(0.1, 0.09, 0.08), TrenchNet.KIND_TIMBER, basis)
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = cl
	var am: = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_mesh = MeshInstance3D.new()
	_mesh.name = "Block"
	_mesh.mesh = am
	_mesh.material_override = net.material() if net != null else null
	_mesh.layers = TunnelNet.LAYER
	_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mesh)
	_lamp = MeshInstance3D.new()
	_lamp.name = "Lamp"
	var sm: = SphereMesh.new()
	sm.radius = 0.018
	sm.height = 0.036
	sm.radial_segments = 6
	sm.rings = 3
	_lamp.mesh = sm
	_lamp_mat = StandardMaterial3D.new()
	_lamp_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_lamp_mat.albedo_color = Color(0.5, 0.05, 0.03)
	_lamp_mat.emission_enabled = true
	_lamp_mat.emission = Color(1.0, 0.1, 0.05)
	_lamp_mat.emission_energy_multiplier = 0.0
	_lamp.material_override = _lamp_mat
	_lamp.transform = Transform3D(basis, basis * Vector3(0.1, 1.2, 0.245))
	_lamp.layers = TunnelNet.LAYER
	_lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_lamp)
	set_process(true)


func _process(delta: float) -> void :
	if not built or blown or _lamp_mat == null:
		return
	if net != null and not net.view_below:
		return
	_t += delta
	var ph: = fmod(_t, WINK_EVERY)
	_lamp_mat.emission_energy_multiplier = 4.0 if ph < 0.12 else 0.0



func tab_point() -> Vector3:
	return global_position + Vector3.UP * 1.3



func shutdown() -> void :
	set_process(false)
