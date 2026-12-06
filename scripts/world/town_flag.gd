class_name TownFlag
extends Node3D



























const POLE_H: = 10.0
const POLE_R0: = 0.075
const POLE_R1: = 0.042
const FLAG_W: = 2.6
const FLAG_H: = 1.6


const LOW: = 1.2
const TOP_GAP: = 0.3

const HOIST_SPEED: = 2.2


const FOLLOW: = 3.0

const PLINTH: = 1.2
const PLINTH_H: = 0.42
const CLEAT_Y: = 1.3
const SEGS: = 12

static var enabled: = not UserArgs.args.has("--notownflag")

static var _mats: = {}


var team: = -1
var height: = 0.0

var want_team: = -1
var want_height: = 0.0

var _fly: Node3D
var _cloth: MeshInstance3D



func build(wind: Vector2, snow: bool) -> void :
	name = "TownFlag"


	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var body: = MeshInstance3D.new()
	body.name = "Pole"
	body.mesh = _pole_mesh(snow)
	add_child(body)

	_fly = Node3D.new()
	_fly.name = "Fly"
	var w: = wind if wind.length_squared() > 0.0001 else Vector2(1.0, 0.0)
	w = w.normalized()


	_fly.rotation.y = atan2( - w.y, w.x)
	add_child(_fly)

	_cloth = MeshInstance3D.new()
	_cloth.name = "Cloth"
	_cloth.mesh = ShapedMesh.flag_cloth(24, 10)
	_cloth.scale = Vector3(FLAG_W, FLAG_H, 1.0)


	_cloth.custom_aabb = AABB(Vector3(-0.15, -0.15, -0.6), Vector3(1.3, 1.3, 1.2))
	_cloth.visible = false
	_fly.add_child(_cloth)
	set_process(false)
	_place()



func set_state(t: int, h: float) -> void :
	want_team = t
	want_height = clampf(h, 0.0, 1.0) if t >= 0 else 0.0
	if want_team != team or absf(want_height - height) > 0.0005:
		set_process(true)



func snap(t: int, h: float) -> void :
	set_state(t, h)
	team = want_team
	height = want_height
	_apply_team()
	_place()
	set_process(false)


func _process(delta: float) -> void :
	var step: = HOIST_SPEED * delta / _travel()
	if want_team != team:

		if team < 0 or height <= 0.0005:
			team = want_team
			height = 0.0
			_apply_team()
		else:
			height = maxf(height - step, 0.0)
	else:
		var d: = want_height - height
		if absf(d) <= 0.0005:
			height = want_height
			set_process(false)
		else:
			var mv: = absf(d) * (1.0 - exp( - FOLLOW * delta))
			mv = clampf(maxf(mv, 0.02 * delta), 0.0, minf(step, absf(d)))
			height += signf(d) * mv
	_place()


func _travel() -> float:
	return maxf(POLE_H - TOP_GAP - FLAG_H - LOW, 0.5)


func _place() -> void :
	if _cloth == null:
		return

	_cloth.position = Vector3(POLE_R1 + 0.035, LOW + height * _travel(), 0.0)


func _apply_team() -> void :
	if _cloth == null:
		return
	_cloth.visible = team >= 0
	if team >= 0:
		_cloth.material_override = _mat_for(team)





static func _mat_for(t: int) -> ShaderMaterial:
	var col: Color = Game.TEAM_ACCENT[t % Game.TEAM_ACCENT.size()]


	var key = t if StructureMat.old_team_cache else [t, col.to_html()]
	var have: ShaderMaterial = _mats.get(key)
	if have != null:
		return have
	var m: = StructureMat.flag(t, col).duplicate() as ShaderMaterial
	m.set_shader_parameter("amp", 0.22)
	m.set_shader_parameter("waves", 1.75)
	m.set_shader_parameter("speed", 3.1)
	_mats[key] = m
	return m






func _pole_mesh(snow: bool) -> ArrayMesh:
	var mesh: = ArrayMesh.new()

	var paint: = SurfaceTool.new()
	paint.begin(Mesh.PRIMITIVE_TRIANGLES)
	var white: = Color(0.86, 0.87, 0.84)
	var iron: = Color(0.16, 0.16, 0.17)
	_cyl(paint, Vector3.ZERO, PLINTH_H - 0.02, POLE_H - 0.06, POLE_R0, POLE_R1, white)

	_cyl(paint, Vector3.ZERO, PLINTH_H - 0.02, PLINTH_H + 0.14, POLE_R0 + 0.03, 
		POLE_R0 + 0.022, iron)

	_box(paint, Vector3(POLE_R1 + 0.04, POLE_H - 0.17, 0.0), 
		Vector3(0.06, 0.1, 0.05), iron)

	_box(paint, Vector3(POLE_R0 + 0.025, CLEAT_Y, 0.0), Vector3(0.03, 0.04, 0.16), iron)


	var rope: = Color(0.62, 0.6, 0.55)
	for dz in [-0.022, 0.022]:
		var top: = Vector3(POLE_R1 + 0.06, POLE_H - 0.2, dz)
		var foot: = Vector3(POLE_R0 + 0.035, CLEAT_Y + 0.03, dz * 0.5)
		_strand(paint, foot, top, 0.009, rope)
	paint.generate_normals()
	var pm: = StandardMaterial3D.new()
	pm.vertex_color_use_as_albedo = true
	pm.roughness = 0.46
	pm.metallic = 0.3
	paint.commit(mesh)
	mesh.surface_set_material(mesh.get_surface_count() - 1, pm)

	var stone: = SurfaceTool.new()
	stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grey: = Color(0.5, 0.49, 0.46)
	var tread: = Color(0.93, 0.95, 0.98) if snow else grey.lightened(0.06)
	_box(stone, Vector3(0.0, 0.13, 0.0), Vector3(PLINTH, 0.26, PLINTH), grey, tread)
	_box(stone, Vector3(0.0, 0.26 + (PLINTH_H - 0.26) * 0.5, 0.0), 
		Vector3(PLINTH * 0.72, PLINTH_H - 0.26, PLINTH * 0.72), grey.darkened(0.04), tread)
	stone.generate_normals()
	var sm: = StandardMaterial3D.new()
	sm.vertex_color_use_as_albedo = true
	sm.roughness = 0.93
	stone.commit(mesh)
	mesh.surface_set_material(mesh.get_surface_count() - 1, sm)

	var gilt: = SurfaceTool.new()
	gilt.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gold: = Color(0.8, 0.6, 0.22)
	_cyl(gilt, Vector3.ZERO, POLE_H - 0.07, POLE_H, 0.075, 0.07, gold)
	_ball(gilt, Vector3(0.0, POLE_H + 0.08, 0.0), 0.085, gold)
	gilt.generate_normals()
	var gm: = StandardMaterial3D.new()
	gm.vertex_color_use_as_albedo = true
	gm.metallic = 0.85
	gm.roughness = 0.32
	gilt.commit(mesh)
	mesh.surface_set_material(mesh.get_surface_count() - 1, gm)
	return mesh



static func _cyl(st: SurfaceTool, at: Vector3, y0: float, y1: float, r0: float, 
		r1: float, col: Color) -> void :
	st.set_color(col)
	for i in SEGS:
		var a0: = TAU * float(i) / float(SEGS)
		var a1: = TAU * float(i + 1) / float(SEGS)
		var c0: = Vector3(cos(a0), 0.0, sin(a0))
		var c1: = Vector3(cos(a1), 0.0, sin(a1))
		var b0: = at + c0 * r0 + Vector3(0, y0, 0)
		var b1: = at + c1 * r0 + Vector3(0, y0, 0)
		var t0: = at + c0 * r1 + Vector3(0, y1, 0)
		var t1: = at + c1 * r1 + Vector3(0, y1, 0)
		for v in [b0, t1, t0, b0, b1, t1]:
			st.add_vertex(v)
		var top: = at + Vector3(0, y1, 0)
		for v in [top, t0, t1]:
			st.add_vertex(v)














static func _box(st: SurfaceTool, c: Vector3, size: Vector3, col: Color, 
		top_col: = Color(-1, 0, 0)) -> void :
	st.set_smooth_group(-1)
	var h: = size * 0.5
	var faces: = [
		[Vector3(0, 1, 0), [Vector3(-1, 1, -1), Vector3(1, 1, -1), Vector3(1, 1, 1), Vector3(-1, 1, 1)]], 
		[Vector3(0, -1, 0), [Vector3(-1, -1, 1), Vector3(1, -1, 1), Vector3(1, -1, -1), Vector3(-1, -1, -1)]], 
		[Vector3(1, 0, 0), [Vector3(1, -1, -1), Vector3(1, -1, 1), Vector3(1, 1, 1), Vector3(1, 1, -1)]], 
		[Vector3(-1, 0, 0), [Vector3(-1, -1, 1), Vector3(-1, -1, -1), Vector3(-1, 1, -1), Vector3(-1, 1, 1)]], 
		[Vector3(0, 0, 1), [Vector3(1, -1, 1), Vector3(-1, -1, 1), Vector3(-1, 1, 1), Vector3(1, 1, 1)]], 
		[Vector3(0, 0, -1), [Vector3(-1, -1, -1), Vector3(1, -1, -1), Vector3(1, 1, -1), Vector3(-1, 1, -1)]], 
	]
	for f in faces:
		var n: Vector3 = f[0]
		st.set_color(top_col if n.y > 0.5 and top_col.r >= 0.0 else col)
		var q: Array = f[1]
		var p: = []
		for k in q:
			p.append(c + (k as Vector3) * h)
		for idx in ([0, 2, 1, 0, 3, 2] if FaceFix.old else [0, 1, 2, 0, 2, 3]):
			st.add_vertex(p[idx])
	st.set_smooth_group(0)



static func _strand(st: SurfaceTool, a: Vector3, b: Vector3, w: float, col: Color) -> void :
	st.set_color(col)
	var d: = (b - a).normalized()
	var s: = d.cross(Vector3.RIGHT if absf(d.x) < 0.9 else Vector3.FORWARD).normalized() * w
	var u: = d.cross(s).normalized() * w
	var ring: = [s + u, s - u, - s - u, - s + u]
	for i in 4:
		var p0: Vector3 = ring[i]
		var p1: Vector3 = ring[(i + 1) % 4]
		for v in [a + p0, b + p1, b + p0, a + p0, a + p1, b + p1]:
			st.add_vertex(v)



static func _ball(st: SurfaceTool, c: Vector3, r: float, col: Color) -> void :
	st.set_color(col)
	var rings: = 6
	for j in rings:
		var v0: = PI * float(j) / float(rings)
		var v1: = PI * float(j + 1) / float(rings)
		for i in SEGS:
			var u0: = TAU * float(i) / float(SEGS)
			var u1: = TAU * float(i + 1) / float(SEGS)
			var p00: = c + r * Vector3(sin(v0) * cos(u0), cos(v0), sin(v0) * sin(u0))
			var p01: = c + r * Vector3(sin(v0) * cos(u1), cos(v0), sin(v0) * sin(u1))
			var p10: = c + r * Vector3(sin(v1) * cos(u0), cos(v1), sin(v1) * sin(u0))
			var p11: = c + r * Vector3(sin(v1) * cos(u1), cos(v1), sin(v1) * sin(u1))


			for v in ([p00, p11, p10, p00, p01, p11] if FaceFix.old else [p00, p10, p11, p00, p11, p01]):
				st.add_vertex(v)
