class_name ZuFire
extends Node3D































const SHADER: = preload("res://shaders/zu_flash.gdshader")

const FLASH_LIFE: = 0.05

const FLASH_SIZE: = 1.0
const SIZE_VARY: = 0.22


const LIGHT_COL: = Color(1.0, 0.64, 0.31)
const LIGHT_RANGE: = 7.5
const LIGHT_KICK: = 5.0
const LIGHT_MAX: = 7.5
const LIGHT_DECAY: = 55.0
const LIGHT_CULL: = 95.0

const SMOKE_EVERY: = 3
const PLUME_EVERY: = 0



const PLUME_KIND: = &"hmg"
const PLUME_SCALE: = 1.05
const HOT_WISPS: = 2.5

const HEAT_SMOKE: = 0.6

const SPARK_SHARE: = 0.28

const CASE_LEN: = 0.17
const CASE_R: = 0.0155
const CASES: = 22


static var flames: = 0
static var plumes: = 0
static var knots: = 0

static var _mesh: ArrayMesh = null
static var _brass_mat: StandardMaterial3D = null


var mount = null
var game = null
var _flash: Array[MeshInstance3D] = []
var _mat: Array[ShaderMaterial] = []
var _age: = PackedFloat32Array([9.0, 9.0])

var _born: = PackedByteArray([0, 0])
var _brass: Array[GPUParticles3D] = []
var _light: OmniLight3D = null
var _light_e: = 0.0
var _rounds: = PackedInt32Array([0, 0])
var _all: = 0
var _rng: = RandomNumberGenerator.new()


func setup(m) -> void :
	mount = m
	game = m.v.game
	_rng.seed = hash(String(m.v.name)) ^ 143698
	if _mesh == null:
		_mesh = _flash_mesh()
	for g in m.muzzles.size():
		var mi: = MeshInstance3D.new()
		mi.name = "Flash%d" % g
		mi.mesh = _mesh
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		mi.custom_aabb = AABB(Vector3(-2.0, -2.0, -3.0), Vector3(4.0, 4.0, 5.0))
		var mat: = ShaderMaterial.new()
		mat.shader = SHADER
		mat.set_shader_parameter(&"age", 1.0)
		mi.material_override = mat
		mi.visible = false


		var mz: = m.muzzles[g] as Node3D
		var bar: = mz.get_parent() as Node3D
		mi.position = (bar.transform * mz.position) if bar != m.gun else mz.position
		(m.gun as Node3D).add_child(mi)
		_flash.append(mi)
		_mat.append(mat)
		_brass.append(_make_brass(m.ejects[g] as Node3D, 1.0 if g == 0 else -1.0))
	_light = OmniLight3D.new()
	_light.name = "FireLight"
	_light.light_color = LIGHT_COL
	_light.omni_range = LIGHT_RANGE
	_light.omni_attenuation = 1.4
	_light.shadow_enabled = false
	_light.light_energy = 0.0
	_light.visible = false
	m.gun.add_child(_light)


	var mid: = Vector3.ZERO
	for g in m.muzzles.size():
		var mz: = m.muzzles[g] as Node3D
		var b: = mz.get_parent() as Node3D
		mid += (b.transform * mz.position) if b != m.gun else mz.position
	if not m.muzzles.is_empty():
		mid /= float(m.muzzles.size())
	_light.position = mid + Vector3(0.0, 0.1, -0.4)




static func _flash_mesh() -> ArrayMesh:
	var verts: = PackedVector3Array()
	var uvs: = PackedVector2Array()
	var cols: = PackedColorArray()
	var c0: = PackedFloat32Array()
	var c1: = PackedFloat32Array()
	var idx: = PackedInt32Array()
	var quads: Array = []


	quads.append([3, Vector3(0.0, 0.0, -1.0), 0.0, Vector3(0.0, 0.0, -0.26), 0.34, 0.11, 0.0])
	quads.append([0, Vector3(0.0, 0.0, -1.0), 1.3, Vector3(0.0, 0.0, -0.01), 0.3, 0.37, 0.0])
	quads.append([0, Vector3(0.0, 0.0, -1.0), 0.7, Vector3(0.0, 0.0, -0.01), 0.24, 0.71, 0.0])


	for k in 5:
		var a: = TAU * float(k) / 5.0
		var dir: = Vector3(cos(a), sin(a), -0.8).normalized()
		quads.append([1, dir, 0.52, Vector3(0.0, 0.0, 0.07), 0.085, 0.13 + 0.17 * float(k), float(k) / 5.0])
	quads.append([2, Vector3(0.0, 0.0, -1.0), 0.0, Vector3(0.0, 0.0, -0.07), 0.15, 0.93, 0.0])
	for q in quads:
		var base: = verts.size()
		for corner in [Vector2(-1.0, 0.0), Vector2(1.0, 0.0), Vector2(1.0, 1.0), Vector2(-1.0, 1.0)]:
			verts.append(Vector3(corner.x, corner.y, 0.0))
			uvs.append(Vector2(corner.x * 0.5 + 0.5, corner.y))
			cols.append(Color(float(q[0]) / 8.0, float(q[5]), float(q[6]), 1.0))
			var ax: Vector3 = q[1]
			var st: Vector3 = q[3]
			c0.append_array([ax.x, ax.y, ax.z, float(q[2])])
			c1.append_array([st.x, st.y, st.z, float(q[4])])
		idx.append_array([base, base + 1, base + 2, base, base + 2, base + 3])
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_CUSTOM0] = c0
	arr[Mesh.ARRAY_CUSTOM1] = c1
	arr[Mesh.ARRAY_INDEX] = idx
	var fmt: = (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)\
	| (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
	var m: = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, fmt)
	return m




func _make_brass(at: Node3D, side: float) -> GPUParticles3D:
	if _brass_mat == null:
		_brass_mat = StandardMaterial3D.new()
		_brass_mat.albedo_color = Color(0.7, 0.5, 0.19)
		_brass_mat.metallic = 0.75
		_brass_mat.roughness = 0.36
	var p: = GPUParticles3D.new()
	p.name = "Cases"
	p.amount = CASES
	p.lifetime = 1.1
	p.randomness = 0.4
	p.local_coords = false
	p.emitting = false
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_aabb = AABB(Vector3(-4.0, -4.0, -4.0), Vector3(8.0, 7.0, 8.0))
	var pm: = ParticleProcessMaterial.new()
	pm.direction = Vector3(0.45 * side, -0.55, -0.35)
	pm.spread = 24.0
	pm.initial_velocity_min = 1.6
	pm.initial_velocity_max = 3.1
	pm.angular_velocity_min = -720.0
	pm.angular_velocity_max = 720.0
	pm.gravity = Vector3(0.0, -9.8, 0.0)
	pm.scale_min = 0.9
	pm.scale_max = 1.1
	p.process_material = pm
	var cm: = CylinderMesh.new()
	cm.top_radius = CASE_R * 0.82
	cm.bottom_radius = CASE_R
	cm.height = CASE_LEN
	cm.radial_segments = 6
	cm.rings = 1
	cm.material = _brass_mat
	p.draw_pass_1 = cm
	p.position = at.position
	at.get_parent().add_child(p)
	return p



func burst_start() -> void :
	for b in _brass:
		if is_instance_valid(b):
			b.emitting = true
	_rounds[0] = 0
	_rounds[1] = 0



func burst_end() -> void :
	for b in _brass:
		if is_instance_valid(b):
			b.emitting = false



func round(g: int, late: float, heat: float) -> void :
	if g >= _flash.size():
		return
	_rounds[g] += 1
	_all += 1
	flames += 1
	var mz: = mount.muzzles[g] as Node3D
	var at: = mz.global_position
	var bore: Vector3 = mount.bore()

	_age[g] = late
	_born[g] = 1
	var mat: = _mat[g]
	mat.set_shader_parameter(&"seed", _rng.randf() * 64.0)
	mat.set_shader_parameter(&"roll", _rng.randf() * TAU)
	mat.set_shader_parameter(&"size", FLASH_SIZE * _rng.randf_range(1.0 - SIZE_VARY, 1.0 + SIZE_VARY))


	var kind: = _rng.randf()
	mat.set_shader_parameter(&"jet_len", _rng.randf_range(0.55, 1.35) if kind > 0.18 else _rng.randf_range(0.3, 0.6))
	mat.set_shader_parameter(&"petal_len", _rng.randf_range(0.6, 1.0) if kind > 0.18 else _rng.randf_range(1.0, 1.45))
	mat.set_shader_parameter(&"jet_w", 1.0 if kind > 0.18 else 0.55)
	mat.set_shader_parameter(&"star_w", _rng.randf_range(0.55, 1.0) if kind > 0.18 else 1.0)
	mat.set_shader_parameter(&"ball_w", _rng.randf_range(0.6, 1.0) if kind > 0.78 else 0.0)
	mat.set_shader_parameter(&"age", clampf(late / FLASH_LIFE, 0.0, 1.0))
	_flash[g].visible = true

	_light_e = minf(LIGHT_MAX, _light_e + LIGHT_KICK * _rng.randf_range(0.75, 1.15))
	if game == null:
		return

	if _rounds[g] %SMOKE_EVERY == 0 and game.has_method("spawn_barrel_smoke"):
		game.spawn_barrel_smoke(at + bore * 0.12, bore, 2.2)
		knots += 1

	if PLUME_EVERY > 0 and _all % PLUME_EVERY == 0 and game.has_method("spawn_muzzle_blast"):
		var mid: Vector3 = mount.muzzle_mid()
		if game.spawn_muzzle_blast(mid + bore * 0.1, bore, PLUME_SCALE * _rng.randf_range(0.9, 1.1), PLUME_KIND):
			plumes += 1

	if _rng.randf() < SPARK_SHARE and game.get("_ricochets") != null\
	and game.has_method("_combat_fx_visible") and game._combat_fx_visible(at):
		game._ricochets.muzzle(at, bore, 1.7 + heat)



func tick(delta: float) -> void :
	for g in _flash.size():
		if not _flash[g].visible:
			continue
		if _born[g] == 1:
			_born[g] = 0
		else:
			_age[g] += delta
		var u: = _age[g] / FLASH_LIFE
		if u >= 1.0:
			_flash[g].visible = false
		else:
			_mat[g].set_shader_parameter(&"age", u)

	_light_e = maxf(0.0, _light_e - LIGHT_DECAY * delta)
	var lit: = _light_e > 0.05 and _near_camera()
	if _light.visible != lit:
		_light.visible = lit
	if lit:
		_light.light_energy = _light_e

	if game != null and game.has_method("spawn_barrel_smoke") and not mount.firing:
		for g in mount.muzzles.size():
			if float(mount._heat[g]) > HEAT_SMOKE and _rng.randf() < delta * HOT_WISPS:
				game.spawn_barrel_smoke((mount.muzzles[g] as Node3D).global_position, Vector3.UP, 0.9)


func _near_camera() -> bool:
	if game == null or not (game is Node):
		return true
	var pivot = game.get("_cam_pivot")
	if pivot == null or not is_instance_valid(pivot):
		return true
	var d: Vector3 = (pivot as Node3D).global_position - global_position
	return Vector2(d.x, d.z).length_squared() < LIGHT_CULL * LIGHT_CULL
