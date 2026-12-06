class_name SiloVisual
extends KitVisual

































const MODEL = preload("res://Assets/Buildings/Silo/silo_complex.glb")
const LAYOUT_PATH: = "res://Assets/Buildings/Silo/silo_complex_layout.json"
const SHAFT_SHADER: = preload("res://shaders/kit_shaft.gdshader")

const NUKE_SILO: = preload("res://scripts/logistics/nuke_silo.gd")

const ALARM_RED: = Color(1.0, 0.09, 0.05)
const BEACON_RATE: = 6.2
const RADAR_RATE: = 1.4


const DLEAF_RATE: = 0.45



const ALARM_ZOOM: = Vector2(26.0, 52.0)
const ALARM_NEAR: = 45.0



const VAPOUR: = {
	1: [28, 3.2, 0.7, 1.1, 8.0, 0.45, 0.8, 0.3, 4.0, 0.12], 
	2: [48, 3.8, 1.6, 2.4, 6.0, 0.7, 1.1, 0.26, 4.5, 0.14], 
	3: [16, 3.0, 0.6, 0.9, 6.0, 0.3, 0.55, 0.3, 4.0, 0.1], 
	4: [30, 2.2, 4.5, 6.5, 5.0, 0.25, 0.5, 0.4, 5.0, 0.0], 
	5: [10, 3.2, 0.8, 1.2, 8.0, 0.3, 0.6, 0.26, 4.0, 0.08], 
	6: [64, 2.8, 0.5, 0.9, 6.0, 0.45, 0.75, 0.24, 4.0, 0.12], 
	7: [130, 4.2, 1.3, 2.1, 9.0, 0.9, 1.6, 0.2, 3.6, 0.16], 
}

var _steam: Array[GPUParticles3D] = []
var _seam: GPUParticles3D = null
var _pour: GPUParticles3D = null
var _shaft_light: OmniLight3D = null
var _shaft_mat: ShaderMaterial = null
var _missile: MeshInstance3D = null
var _missile_mesh: Mesh = null
var _missile_rest: = Transform3D.IDENTITY
var _beacon: = 0.0
var _beacon_on: = 0.0
var _radar: = 0.0
var _dleaf: = 0.0
var _jolt: = 0.0
var _doors_was: = 0.0
var _vent_t: = 0.0
var _alarm_bed: = -1
var _motor_bed: = -1
var _armed_was: = false
var _hole_set: = false
static var _puffs: ImageTexture = null


static func layout() -> Dictionary:
	return KitVisual.layout_of(LAYOUT_PATH)


func _init(fac: Node3D) -> void :
	super (fac, MODEL, LAYOUT_PATH)
	material.set_shader_parameter("beacon_color", ALARM_RED)
	material.set_shader_parameter("beacon_on", 0.0)

	_shaft_mat = material.duplicate() as ShaderMaterial
	_shaft_mat.shader = SHAFT_SHADER
	_shaft_mat.set_shader_parameter("hole_r", float(lay.get("open_r", 2.95)))
	for part in parts:
		var key: = String(part.key)
		var mi: = part.node as MeshInstance3D
		if mi == null:
			continue
		if key == "Shaft" or key == "Missile":
			mi.material_override = _shaft_mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if key == "Shaft"\
			else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if key == "Missile":
			_missile = mi
			_missile_mesh = mi.mesh
			_missile_rest = mi.transform
	raise_flag(fac)
	make_construction(fac)
	_make_shaft_light(fac)
	set_build_progress(1.0)


func set_build_progress(progress: float) -> void :
	super (progress)
	if _shaft_mat != null and material != null:
		_shaft_mat.set_shader_parameter("build", material.get_shader_parameter("build"))
		_shaft_mat.set_shader_parameter("lamps", _lamps)


func push_parts() -> void :
	super ()
	if _shaft_mat != null:
		_shaft_mat.set_shader_parameter("grp_q", _q)
		_shaft_mat.set_shader_parameter("grp_t", _t)




func _place_hole() -> void :
	if _hole_set or _shaft_mat == null or not is_instance_valid(f) or not f.is_inside_tree():
		return
	var s: Array = lay.get("silo", [1.5, 1.0, 4.8])
	_shaft_mat.set_shader_parameter("hole_centre", 
		f.global_transform * Vector3(float(s[0]), float(s[1]), float(s[2])))
	_hole_set = true


func _make_shaft_light(fac: Node3D) -> void :
	var s: Array = lay.get("silo", [1.5, 1.0, 4.8])
	_shaft_light = OmniLight3D.new()
	_shaft_light.name = "ShaftLight"
	_shaft_light.light_color = Color(1.0, 0.82, 0.62)
	_shaft_light.omni_range = 5.5
	_shaft_light.light_energy = 0.0
	_shaft_light.shadow_enabled = false
	_shaft_light.position = Vector3(float(s[0]) + 0.6, float(s[1]) - 0.4, float(s[2]) + 1.2)
	_shaft_light.visible = false
	fac._band_node("low").add_child(_shaft_light)



func _clock() -> RefCounted:
	return f.get("silo") as RefCounted if is_instance_valid(f) else null


func process(delta: float, running: bool) -> void :
	if _last_progress < 1.0:
		return
	_place_hole()
	var c: = _clock()
	var armed: = c != null and bool(c.counting())
	var spent: = c != null and bool(c.launched())
	var doors: = float(c.doors()) if c != null else 0.0
	var lift: = float(c.lift()) if c != null else 0.0

	if doors > 0.0 and _doors_was <= 0.0 and armed:
		_jolt = 1.0
		_unlock_puff()
	_jolt = move_toward(_jolt, 0.0, delta * 1.6)
	_doors_was = doors
	_pose_doors(doors)

	var building: = false
	if is_instance_valid(f):
		for u in (f.queue as Array):
			if int(u) == SupplyNet.NUKE_UNIT:
				building = true
	_dleaf = move_toward(_dleaf, 1.0 if building and running else 0.0, DLEAF_RATE * delta / 2.75)
	_pose_hangar_door(_dleaf)

	if is_instance_valid(_missile) and _missile.get_parent() != null:
		var up: = lift * lift * (3.0 - 2.0 * lift) * float(lay.get("missile", {}).get("lift", 2.9))
		var shake: = sin(SimClock.ms() * 0.031) * 0.004 if lift > 0.0 and lift < 1.0 else 0.0
		_missile.transform = _missile_rest.translated(Vector3(0.0, up + shake, 0.0))
		_missile.visible = not spent

	_beacon_on = move_toward(_beacon_on, 1.0 if armed else 0.0, delta * 2.0)
	if _beacon_on > 0.0:
		_beacon = wrapf(_beacon + BEACON_RATE * delta, 0.0, TAU)
	for gi in parts_of("beacon"):
		spin_part(gi, _beacon + float(gi) * 1.3)
	_radar = wrapf(_radar + RADAR_RATE * delta * (1.0 if running else 0.2), 0.0, TAU)
	for gi in parts_of("radar"):
		spin_part(gi, _radar)
	push_parts()
	material.set_shader_parameter("beacon_on", _beacon_on)

	if _shaft_light != null:
		_shaft_light.visible = doors > 0.02
		_shaft_light.light_energy = 1.6 * doors
	_tick_vapour(delta, armed, spent, doors, c)
	_tick_sound(armed, doors, c)
	if armed != _armed_was:
		_armed_was = armed
		if armed:
			restock()



func _pose_doors(k: float) -> void :
	var e: = k * k * (3.0 - 2.0 * k)


	var th: = deg_to_rad(float(lay.get("door_open_deg", 104.0))) * e
	th += sin(SimClock.ms() * 0.06) * 0.004 * _jolt
	var axis: = Vector3(0.70711, 0.0, 0.70711)
	var n_a: = Vector3(-0.70711, 0.0, 0.70711)
	var na: Array = lay.get("n_a", [])
	if na.size() == 3:
		n_a = Vector3(float(na[0]), float(na[1]), float(na[2]))
	for d: Dictionary in lay.get("doors", []):
		var h: Array = d.hinge
		var a: Array = d.axis
		axis = Vector3(float(a[0]), float(a[1]), float(a[2]))
		var hinge: = Vector3(float(h[0]), float(h[1]), float(h[2]))
		var b: = Basis(axis, float(d.sign) * th)
		set_part(int(d.grp), Transform3D(b, hinge - b * hinge))



	var hv: = float(lay.ram_hinge[0])
	var hy: = float(lay.ram_hinge[1])
	var pv: = float(lay.ram_pin[0])
	var py: = float(lay.ram_pin[1])
	var fv: = float(lay.ram_foot[0])
	var fy: = float(lay.ram_foot[1])
	var rv: = pv - hv
	var ry: = py - hy
	var cs: = cos(th)
	var sn: = sin(th)
	var av: = hv + rv * cs + ry * sn
	var ay: = hy - rv * sn + ry * cs
	var turn: = atan2(ay - fy, av - fv) - atan2(py - fy, pv - fv)
	var ext: = Vector2(av - fv, ay - fy).length() - Vector2(pv - fv, py - fy).length()
	var rams: Array = lay.get("rams", [])
	for i in rams.size():
		var r: Dictionary = rams[i]
		var sg: = 1.0 if i == 0 else -1.0
		var feet: Array = r.foot
		var f0: Array = feet[0]
		var foot: = Vector3(float(f0[0]), float(f0[1]), float(f0[2]))
		var ang: = - turn if sg > 0.0 else turn
		var b: = Basis(axis, ang)
		var xf: = Transform3D(b, foot - b * foot)
		set_part(int(r.cyl), xf)
		var dir: = (n_a * sg * (av - fv) + Vector3.UP * (ay - fy)).normalized()
		set_part(int(r.rod), Transform3D(b, xf.origin + dir * ext))



func _pose_hangar_door(k: float) -> void :
	var hd: Dictionary = lay.get("hangar_doors", {})
	var travel: = float(hd.get("travel", 2.75))
	var e: = k * k * (3.0 - 2.0 * k)
	for l: Dictionary in hd.get("leaves", []):
		move_part(int(l.grp), Vector3(float(l.dir) * travel * e, 0.0, 0.0))




func take_missile() -> MeshInstance3D:
	if not is_instance_valid(_missile) or _missile.get_parent() == null:
		return null
	var m: = _missile
	var xf: = m.global_transform
	m.get_parent().remove_child(m)
	m.transform = xf
	_missile = null
	return m



func restock() -> void :
	if is_instance_valid(_missile) or _missile_mesh == null or not is_instance_valid(f):
		return
	var m: = MeshInstance3D.new()
	m.name = "Missile"
	m.mesh = _missile_mesh
	m.material_override = _shaft_mat
	m.transform = _missile_rest
	f._band_node("low").add_child(m)
	_missile = m





func _tick_vapour(delta: float, armed: bool, spent: bool, doors: float, c: RefCounted) -> void :
	var want: = armed or (spent and float(c.since) < NUKE_SILO.CLOSE_AFTER + NUKE_SILO.CLOSE_TIME)
	if want and _steam.is_empty() and _seam == null:
		_make_vapour()
	for p in _steam:
		if not is_instance_valid(p):
			continue
		var kind: = int(p.get_meta(&"kind", 1))
		var on: = armed
		if kind == 4:

			on = armed and fmod(_vent_t + float(p.get_meta(&"phase", 0.0)), 7.0) < 2.4
		elif kind == 2:
			on = armed or (spent and float(c.since) < 20.0)
		if p.emitting != on:
			p.emitting = on
	_vent_t += delta
	if is_instance_valid(_seam):
		var seep: = armed and doors < 0.05
		if _seam.emitting != seep:
			_seam.emitting = seep
	if is_instance_valid(_pour):
		var pour: = armed and doors > 0.08
		if _pour.emitting != pour:
			_pour.emitting = pour


func _make_vapour() -> void :
	var host: Node3D = f._structure if f.get("_structure") != null else f
	for s: Array in lay.get("steam", []):
		var at: = Vector3(float(s[0]), float(s[1]), float(s[2]))
		var kind: = int(s[3])
		var p: = vapour(at, kind)
		p.set_meta(&"kind", kind)
		p.set_meta(&"phase", _rng.randf_range(0.0, 7.0))
		host.add_child(p)
		_steam.append(p)

	var sv: Array = lay.get("silo", [1.5, 1.0, 4.8])
	var c: = Vector3(float(sv[0]), 1.9, float(sv[2]))
	_seam = vapour(c, 6)
	_seam.rotation.y = PI * 0.25
	host.add_child(_seam)

	_pour = vapour(Vector3(c.x, float(sv[1]) + 0.2, c.z), 7)
	host.add_child(_pour)










func vapour(at: Vector3, kind: int) -> GPUParticles3D:
	return vapour_of(at, kind, style)








static func prewarm_resources(look_style: int) -> void :
	if _warmed_style == look_style:
		return
	_warmed_style = look_style
	for kind: int in VAPOUR:
		vapour_of(Vector3.ZERO, kind, look_style).free()


static var _warmed_style: = -1



static func vapour_of(at: Vector3, kind: int, look_style: int) -> GPUParticles3D:
	var p: = GPUParticles3D.new()
	p.name = "SiloVapour%d" % kind
	p.position = at
	p.draw_order = GPUParticles3D.DRAW_ORDER_VIEW_DEPTH
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.emitting = false
	var k: Array = VAPOUR.get(kind, VAPOUR[1])
	var pm: = ParticleProcessMaterial.new()
	pm.direction = Vector3.UP
	var d: = Weather.dir()
	var drift: = Vector3(d.x, 0.0, d.y) * (0.25 + 0.5 * Weather.strength)


	var col: = Color(0.84, 0.86, 0.9) if look_style == 2 else Color(0.9, 0.91, 0.93)
	if kind == 5:
		col = Color(0.42, 0.42, 0.42)
	col.a = float(k[7])
	p.amount = int(k[0])
	p.lifetime = float(k[1])
	pm.initial_velocity_min = float(k[2])
	pm.initial_velocity_max = float(k[3])
	pm.spread = float(k[4])
	match kind:
		2:
			pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
			pm.emission_box_extents = Vector3(0.7, 0.05, 0.45)
		4:
			pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
			pm.emission_sphere_radius = 0.06
			pm.damping_min = 2.2
			pm.damping_max = 3.0
		6:
			pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
			pm.emission_box_extents = Vector3(0.06, 0.02, 3.3)
		7:


			pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
			pm.emission_ring_axis = Vector3.UP
			pm.emission_ring_radius = 2.75
			pm.emission_ring_inner_radius = 1.2
			pm.emission_ring_height = 0.1
		_:
			pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
			pm.emission_sphere_radius = 0.3 if kind == 1 else 0.12
	pm.gravity = drift * 0.45 + Vector3(0.0, 0.12, 0.0)
	pm.damping_min = maxf(pm.damping_min, 0.15)
	pm.damping_max = maxf(pm.damping_max, 0.35)
	pm.scale_min = float(k[5])
	pm.scale_max = float(k[6])


	pm.scale_curve = ExplosionFX.ramp_curve(1.0, float(k[8]), 0.3, 0.6)
	pm.lifetime_randomness = 0.25
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	pm.angular_velocity_min = -14.0
	pm.angular_velocity_max = 14.0

	if float(k[9]) > 0.0:
		pm.turbulence_enabled = true
		pm.turbulence_noise_strength = 0.6
		pm.turbulence_noise_scale = 2.2
		pm.turbulence_noise_speed_random = 0.35
		pm.turbulence_influence_min = float(k[9]) * 0.5
		pm.turbulence_influence_max = float(k[9])

	var ramp: = GradientTexture1D.new()
	var g: = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.07, 0.4, 1.0])
	g.colors = PackedColorArray([Color(col, 0.0), col, Color(col, col.a * 0.55), Color(col, 0.0)])
	ramp.gradient = g
	pm.color_ramp = ramp
	pm.color_initial_ramp = ExplosionFX.spread_ramp(0.9, 1.04)
	p.process_material = pm
	p.visibility_aabb = AABB(Vector3(-7.0, -2.0, -7.0), Vector3(14.0, 18.0, 14.0))

	pm.anim_offset_min = 0.0
	pm.anim_offset_max = 1.0
	if _puffs == null:
		_puffs = ExplosionFX.puff_atlas(128, 6113)
	var sm: = ExplosionFX.puff_material(_puffs)
	sm.proximity_fade_distance = 0.8


	sm.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	sm.disable_receive_shadows = true
	sm.roughness = 1.0
	sm.metallic_specular = 0.0
	sm.backlight_enabled = true
	sm.backlight = Color(0.35, 0.35, 0.35)
	p.draw_pass_1 = ExplosionFX.puff_quad()
	p.material_override = sm
	return p



func _unlock_puff() -> void :
	var g = f.game if is_instance_valid(f) else null
	if g == null or not g.has_method(&"spawn_dust"):
		return
	var sv: Array = lay.get("silo", [1.5, 1.0, 4.8])
	var c: = f.to_global(Vector3(float(sv[0]), float(sv[1]) + 0.8, float(sv[2])))
	var tint: = Color(0.92, 0.93, 0.95, 0.0)
	for k in 3:
		var off: = Vector3(0.70711, 0.0, 0.70711) * (float(k) - 1.0) * 2.2
		g.spawn_dust(c + off, Vector3.UP, 2, 1.4, 2.8, tint)






func _tick_sound(armed: bool, doors: float, _c: RefCounted) -> void :
	var g = f.game if is_instance_valid(f) else null
	var audio: Audio = g.get("audio") as Audio if g != null else null
	if audio == null or not is_instance_valid(audio):
		return
	var horns: Array = lay.get("horns", [])
	var at: = f.to_global(Vector3(float(horns[0][0]), float(horns[0][1]), float(horns[0][2])))\
	if not horns.is_empty() else f.global_position
	if armed:
		if _alarm_bed < 0:
			_alarm_bed = audio.bed_start("silo_alarm")
		if _alarm_bed >= 0:
			audio.bed_set(_alarm_bed, at, alarm_db(audio.zoom, audio.listener_at, at))
	elif _alarm_bed >= 0:
		audio.bed_stop(_alarm_bed, 1.2)
		_alarm_bed = -1
	var moving: = doors > 0.001 and doors < 0.999 and absf(doors - _doors_was) >= 0.0
	if moving and armed:
		if _motor_bed < 0:
			_motor_bed = audio.bed_start("silo_doors")
		if _motor_bed >= 0:
			audio.bed_set(_motor_bed, f.to_global(Vector3(1.5, 1.2, 4.8)), 
				alarm_db(audio.zoom, audio.listener_at, at) + 2.0)
	elif _motor_bed >= 0:
		audio.bed_stop(_motor_bed, 0.8)
		_motor_bed = -1




static func alarm_db(zoom: float, listener: Vector3, at: Vector3) -> float:
	var z: = clampf((ALARM_ZOOM.y - zoom) / (ALARM_ZOOM.y - ALARM_ZOOM.x), 0.0, 1.0)
	var d: = Vector2(listener.x - at.x, listener.z - at.z).length()
	var near: = clampf((ALARM_NEAR - d) / (ALARM_NEAR * 0.5), 0.0, 1.0)
	var k: = z * near
	return -60.0 if k <= 0.001 else 20.0 * log(k) / log(10.0)



func shutdown() -> void :
	var g = f.game if is_instance_valid(f) else null
	var audio: Audio = g.get("audio") as Audio if g != null else null
	if audio != null and is_instance_valid(audio):
		if _alarm_bed >= 0:
			audio.bed_stop(_alarm_bed, 0.4)
		if _motor_bed >= 0:
			audio.bed_stop(_motor_bed, 0.4)
	_alarm_bed = -1
	_motor_bed = -1



func door_degrees() -> float:
	var q: Vector4 = _q[1]
	return rad_to_deg(2.0 * acos(clampf(absf(q.w), 0.0, 1.0)))






func pose(doors: float, lift: float, beacons: = true) -> void :
	_place_hole()
	_pose_doors(doors)
	if is_instance_valid(_missile):
		var up: = lift * lift * (3.0 - 2.0 * lift) * float(lay.get("missile", {}).get("lift", 2.9))
		_missile.transform = _missile_rest.translated(Vector3(0.0, up, 0.0))
	_beacon_on = 1.0 if beacons else 0.0
	material.set_shader_parameter("beacon_on", _beacon_on)
	if _shaft_light != null:
		_shaft_light.visible = doors > 0.02
		_shaft_light.light_energy = 1.6 * doors
	push_parts()



func missile_up() -> float:
	if not is_instance_valid(_missile):
		return -1.0
	return _missile.transform.origin.y - _missile_rest.origin.y
