class_name CargoChute
extends Node3D



















signal landed(chute: CargoChute)

const GORES: = 20
const COLS: = 2
const RINGS: = 8


const R: = 5.4
const H: = 3.0
const VENT: = 0.06
const LINES_L: = 6.0

const RISER: = 1.7

const CRATE_W: = 1.42
const CRATE_D: = 1.08
const CRATE_TOP: = 1.19
const FALL_S: = 0.8
const OPEN_S: = 1.4
const SINK: = 6.0
const COLLAPSE_S: = 2.6
const LYING_S: = 14.0
const FADE_S: = 2.4
const LET_GO_S: = 0.9

const LIE_ALONG: = 1.05
const LIE_ACROSS: = 0.6
const LIE_FLAT: = 0.07

const LIE_TIP: = 0.95

const SWING_BIG: = deg_to_rad(20.0)
const SWING_REST: = deg_to_rad(5.0)
const SWING_SETTLE: = 3.2
const SWING_A: = 3.7
const SWING_B: = 4.6
const SPIN: = deg_to_rad(7.0)

enum Stage{FALL, OPEN, DOWN, COLLAPSE, LYING, FADE, GONE}

var stage: = Stage.FALL
var land_y: = 0.0
var wind: = Vector3.ZERO

var down_at: = Vector3.INF
var _t: = 0.0
var _vel: = Vector3.ZERO
var _yaw: = 0.0
var _spin_dir: = 1.0
var _seed: = 0.0
var _swing: Node3D = null
var _canopy: MeshInstance3D = null
var _risers: MeshInstance3D = null
var _crate: MeshInstance3D = null
var _mat: ShaderMaterial = null
var _stage_t: = 0.0
var _lay_from: = Transform3D.IDENTITY
var _lay_dir: = Vector3.FORWARD
var _squash: = 1.0
var _let_go: = -1.0
var _puffs: Array = []
var _crate_yaw: = 0.0

var ground_col: = Color(0.56, 0.51, 0.42, 0.55)

var crate_scale: = 1.0

var puff_on: = true

static var _canopy_mesh: ArrayMesh = null
static var _riser_mesh: ArrayMesh = null
static var _crate_mesh: ArrayMesh = null
static var _crate_mat: StandardMaterial3D = null
static var _puff_mat: StandardMaterial3D = null
static var _puff_quad: QuadMesh = null

static var made: = 0
static var touched: = 0




func start(from: Vector3, vel: Vector3, ground_y: float, wind_v: Vector3, seed_v: int, age: = 0.0) -> void :
	made += 1
	land_y = ground_y
	wind = wind_v
	_vel = vel
	_seed = float(seed_v % 997) * 0.731
	_yaw = fmod(float(seed_v) * 2.399963, TAU)
	_spin_dir = 1.0 if seed_v % 2 == 0 else -1.0
	_build()
	global_position = from
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_pose()
	if age > 0.0:
		var left: = age
		while left > 0.0 and stage <= Stage.DOWN:
			var dt: = minf(left, 1.0 / 30.0)
			_step(dt)
			left -= dt





static func predict(alt: float, vel: Vector3, wind_v: Vector3) -> Vector3:
	var p: = Vector3(0.0, alt, 0.0)
	var v: = vel
	var t: = 0.0
	var dt: = 1.0 / 30.0
	while p.y - (RISER + CRATE_TOP) > 0.0 and t < 120.0:
		if t < FALL_S:
			v.y -= 9.8 * dt
			v.x = move_toward(v.x, wind_v.x, 14.0 * dt)
			v.z = move_toward(v.z, wind_v.z, 14.0 * dt)
		else:
			var k: = 1.0 - exp( - (7.0 if t < FALL_S + OPEN_S else 3.0) * dt)
			v = v.lerp(Vector3(wind_v.x, - SINK, wind_v.z), k)
		p += v * dt
		t += dt
	return Vector3(p.x, 0.0, p.z)




func place_down(at: Vector3, wind_v: Vector3, seed_v: int) -> void :
	if _swing == null:
		made += 1
		wind = wind_v
		_seed = float(seed_v % 997) * 0.731
		_yaw = fmod(float(seed_v) * 2.399963, TAU)
		_build()
		physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	if stage >= Stage.COLLAPSE:
		return
	land_y = at.y
	puff_on = false

	global_position = at + Vector3.UP * (RISER + CRATE_TOP * crate_scale)
	_pose()
	set_block_signals(true)
	_touch_down()
	set_block_signals(false)
	down_at = Vector3(at.x, at.y, at.z)
	_crate.global_transform = Transform3D(Basis(Vector3.UP, _crate_yaw), down_at)
	var left: = COLLAPSE_S
	while left > 0.0 and stage == Stage.COLLAPSE:
		_step(1.0 / 30.0)
		left -= 1.0 / 30.0



func let_go() -> void :
	if _let_go < 0.0:
		_let_go = 0.0


func _build() -> void :
	_swing = Node3D.new()
	_swing.name = "Swing"
	add_child(_swing)
	_canopy = MeshInstance3D.new()
	_canopy.name = "Canopy"
	_canopy.mesh = canopy_mesh()
	_mat = ShaderMaterial.new()
	_mat.shader = preload("res://shaders/cargo_chute.gdshader")
	_mat.set_shader_parameter(&"phase", _seed)
	_mat.set_shader_parameter(&"hem_floor", LINES_L)
	_canopy.material_override = _mat
	_canopy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_swing.add_child(_canopy)
	_risers = MeshInstance3D.new()
	_risers.name = "Risers"
	_risers.mesh = riser_mesh()
	_risers.material_override = _mat
	_risers.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_swing.add_child(_risers)
	_crate = MeshInstance3D.new()
	_crate.name = "Crate"
	_crate.mesh = crate_mesh()
	_crate.material_override = crate_material()
	_crate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_crate.position = Vector3(0.0, - RISER - CRATE_TOP * crate_scale, 0.0)
	_crate.scale = Vector3.ONE * crate_scale
	_swing.add_child(_crate)
	for n: GeometryInstance3D in [_canopy, _risers, _crate]:
		n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

		n.extra_cull_margin = 8.0


func _process(delta: float) -> void :
	_step(minf(delta, 0.1))


func _step(dt: float) -> void :
	_t += dt
	_stage_t += dt
	match stage:
		Stage.FALL:
			_vel.y -= 9.8 * dt
			_vel.x = move_toward(_vel.x, wind.x, 14.0 * dt)
			_vel.z = move_toward(_vel.z, wind.z, 14.0 * dt)
			global_position += _vel * dt
			if _stage_t >= FALL_S:
				_go(Stage.OPEN)
		Stage.OPEN, Stage.DOWN:

			var k: = 1.0 - exp( - (7.0 if stage == Stage.OPEN else 3.0) * dt)
			_vel = _vel.lerp(Vector3(wind.x, - SINK, wind.z), k)
			global_position += _vel * dt
			_yaw += SPIN * _spin_dir * dt
			if stage == Stage.OPEN and _stage_t >= OPEN_S:
				_go(Stage.DOWN)
			if _crate_foot().y <= land_y + 0.02:
				_touch_down()
		Stage.COLLAPSE:
			var u: = clampf(_stage_t / COLLAPSE_S, 0.0, 1.0)
			var e: = u * u * (3.0 - 2.0 * u)

			var flat: = down_at + _lay_dir * (R * LIE_ALONG + 1.0) + Vector3.UP * 0.06
			global_position = _lay_from.origin.lerp(flat, e)
			_mat.set_shader_parameter(&"lying", e)
			if _stage_t >= COLLAPSE_S:
				_go(Stage.LYING)
		Stage.LYING:
			if _stage_t >= LYING_S:
				_go(Stage.FADE)
		Stage.FADE:
			if _stage_t >= FADE_S:
				_go(Stage.GONE)
				_canopy.visible = false
	_squash = move_toward(_squash, 1.0, dt / 0.32)
	_tick_puffs(dt)
	if _let_go >= 0.0:
		_let_go += dt
		if _let_go >= LET_GO_S and _crate != null and _crate.visible:
			_crate.visible = false
		if _let_go >= LET_GO_S and stage == Stage.GONE:
			queue_free()
			return
	_pose()


func _go(s: Stage) -> void :
	stage = s
	_stage_t = 0.0



func _crate_foot() -> Vector3:
	if _crate == null:
		return global_position
	return _crate.global_position


func _touch_down() -> void :
	var foot: = _crate_foot()
	down_at = Vector3(foot.x, land_y, foot.z)

	var yaw: = _yaw
	_crate_yaw = yaw
	_crate.top_level = true
	_crate.global_transform = Transform3D(Basis(Vector3.UP, yaw), down_at)
	_risers.visible = false
	_squash = 0.86
	if puff_on:
		_puff(down_at)

	_lay_from = global_transform
	var w: = Vector3(wind.x, 0.0, wind.z)
	_lay_dir = w.normalized() if w.length() > 0.2 else Basis(Vector3.UP, yaw) * Vector3.FORWARD
	touched += 1
	_go(Stage.COLLAPSE)
	landed.emit(self)



func _pose() -> void :
	if _swing == null:
		return
	var sx: = 1.0
	var sy: = 1.0
	var tip: = Vector3.ZERO
	match stage:
		Stage.FALL:

			var g: = clampf(_stage_t / FALL_S, 0.0, 1.0)
			sx = lerpf(0.05, 0.1, g)
			sy = lerpf(0.35, 1.25, g)

			var hv: = Vector3(_vel.x, 0.0, _vel.z)
			if hv.length() > 0.5:
				tip = hv.normalized().cross(Vector3.UP) * -0.35
		Stage.OPEN, Stage.DOWN:
			var u: = _t - FALL_S
			if stage == Stage.OPEN:
				var o: = clampf(_stage_t / OPEN_S, 0.0, 1.0)

				sx = 1.0 - (1.0 - 0.1) * exp(-5.2 * o) * cos(8.6 * o)
				sy = 1.0 + 0.25 * exp(-4.6 * o) * cos(7.8 * o)
			var breathe: = sin(TAU * 0.72 * _t + _seed)
			sx *= 1.0 + 0.035 * breathe
			sy *= 1.0 - 0.03 * sin(TAU * 0.72 * _t + _seed + 0.8)
			var amp: = lerpf(SWING_REST, SWING_BIG, exp( - maxf(u, 0.0) / SWING_SETTLE))
			tip = Vector3(sin(TAU * _t / SWING_A + _seed) * amp, 0.0, sin(TAU * _t / SWING_B + _seed * 1.7 + 1.1) * amp * 0.65)
		Stage.COLLAPSE, Stage.LYING, Stage.FADE, Stage.GONE:
			var e: = 1.0
			if stage == Stage.COLLAPSE:
				var u: = clampf(_stage_t / COLLAPSE_S, 0.0, 1.0)
				e = u * u * (3.0 - 2.0 * u)

			var along: = lerpf(1.0, LIE_ALONG, e)
			var across: = lerpf(1.0, LIE_ACROSS, e)
			var flat: = lerpf(1.0, LIE_FLAT, e)
			if stage == Stage.FADE:
				var f: = clampf(_stage_t / FADE_S, 0.0, 1.0)
				along *= lerpf(1.0, 0.75, f)
				across *= lerpf(1.0, 0.75, f)
				flat *= lerpf(1.0, 0.3, f)
				global_position.y = land_y + 0.06 - 0.4 * f
			var side: = _lay_dir.cross(Vector3.UP).normalized()
			_swing.global_basis = Basis(_lay_dir, Vector3.UP, side) * Basis(Vector3.BACK, - LIE_TIP * sin(PI * e))
			_canopy.scale = Vector3(along, flat, across)

			_canopy.position = Vector3(0.0, - LINES_L * flat * e, 0.0)
			_crate_settle()
			return
	_swing.basis = Basis(Vector3.RIGHT, tip.x) * Basis(Vector3.FORWARD, tip.z) * Basis(Vector3.UP, _yaw)
	_canopy.scale = Vector3(sx, sy, sx)


func _crate_settle() -> void :
	if _crate == null or not _crate.top_level:
		return
	var k: = 1.0
	if _let_go >= 0.0:
		k = clampf(1.0 - _let_go / LET_GO_S, 0.0, 1.0)
	var b: = Basis(Vector3.UP, _crate_yaw)
	_crate.global_transform = Transform3D(b.scaled(Vector3(2.0 - _squash, _squash, 2.0 - _squash) * lerpf(0.85, 1.0, k)
		* crate_scale), 
		Vector3(down_at.x, land_y - 0.35 * (1.0 - k), down_at.z))




func _puff(at: Vector3) -> void :
	if DisplayServer.get_name() == "headless":
		return
	if _puff_mat == null:
		_puff_mat = StandardMaterial3D.new()
		_puff_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_puff_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		_puff_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_puff_mat.vertex_color_use_as_albedo = true
		var g: = Gradient.new()
		g.set_color(0, Color(1, 1, 1, 0.85))
		g.set_color(1, Color(1, 1, 1, 0.0))
		var tex: = GradientTexture2D.new()
		tex.gradient = g
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5, 0.5)
		tex.fill_to = Vector2(1.0, 0.5)
		tex.width = 64
		tex.height = 64
		_puff_mat.albedo_texture = tex
		_puff_quad = QuadMesh.new()
		_puff_quad.size = Vector2.ONE
	var col: = ground_col
	for k in 7:
		var q: = MeshInstance3D.new()
		q.mesh = _puff_quad
		var m: = _puff_mat.duplicate() as StandardMaterial3D
		m.albedo_color = col
		q.material_override = m
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		q.top_level = true
		add_child(q)
		var a: = TAU * float(k) / 7.0 + _seed
		var off: = Vector3(cos(a), 0.0, sin(a)) * 0.6
		q.global_position = at + off + Vector3.UP * 0.35
		_puffs.append({"node": q, "t": 0.0, "dir": off * 2.2 + Vector3.UP * 0.5, "m": m})


func _tick_puffs(dt: float) -> void :
	for i in range(_puffs.size() - 1, -1, -1):
		var p: Dictionary = _puffs[i]
		var n: MeshInstance3D = p.node
		p.t = float(p.t) + dt
		var u: = float(p.t) / 1.5
		if u >= 1.0 or not is_instance_valid(n):
			if is_instance_valid(n):
				n.queue_free()
			_puffs.remove_at(i)
			continue
		n.global_position += (p.dir as Vector3) * dt * (1.0 - u)
		n.scale = Vector3.ONE * lerpf(0.8, 3.2, sqrt(u))
		var m: StandardMaterial3D = p.m
		var c: = m.albedo_color
		c.a = 0.55 * (1.0 - u) * (1.0 - u)
		m.albedo_color = c








static func canopy_mesh() -> ArrayMesh:
	if _canopy_mesh != null:
		return _canopy_mesh
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dark: = Color(0.29, 0.32, 0.22).srgb_to_linear()
	var pale: = Color(0.41, 0.43, 0.31).srgb_to_linear()
	var seam: = Color(0.22, 0.24, 0.17).srgb_to_linear()
	var band: = Color(0.23, 0.25, 0.18).srgb_to_linear()
	var n_cols: = GORES * COLS
	var pts: Array = []
	for ring in RINGS + 1:
		var row: Array = []
		var v: = lerpf(VENT, 1.0, float(ring) / float(RINGS))
		for c in n_cols + 1:
			var g: = float(c) / float(COLS)
			var frac: = fmod(g, 1.0)
			var belly: = sin(PI * frac)
			var a: = TAU * g / float(GORES)
			var rr: = sin(v * PI * 0.5) * R * (1.0 + 0.045 * belly * v)
			var y: = LINES_L + H * cos(v * PI * 0.5) - 0.24 * v * v * v * belly
			row.append(Vector3(cos(a) * rr, y, sin(a) * rr))
		pts.append(row)
	for ring in RINGS:
		var v0: = float(ring) / float(RINGS)
		var v1: = float(ring + 1) / float(RINGS)
		for c in n_cols:
			var gore: = c / COLS
			var base_col: Color = dark if gore % 2 == 0 else pale
			var p00: Vector3 = pts[ring][c]
			var p01: Vector3 = pts[ring][c + 1]
			var p10: Vector3 = pts[ring + 1][c]
			var p11: Vector3 = pts[ring + 1][c + 1]
			var cols_at: = func(col_i: int, vv: float) -> Color:
				var on_seam: = col_i % COLS == 0
				var cc: Color = base_col.lerp(seam, 0.55) if on_seam else base_col
				if vv > 0.86:
					cc = cc.lerp(band, 0.7)
				if vv < 0.06:
					cc = cc.lerp(band, 0.5)
				return cc
			var c00: Color = cols_at.call(c, v0)
			var c01: Color = cols_at.call(c + 1, v0)
			var c10: Color = cols_at.call(c, v1)
			var c11: Color = cols_at.call(c + 1, v1)
			var u0: = float(c) / float(n_cols)
			var u1: = float(c + 1) / float(n_cols)
			var quad: = [[p00, u0, v0, c00], [p01, u1, v0, c01], [p11, u1, v1, c11], 
				[p00, u0, v0, c00], [p11, u1, v1, c11], [p10, u0, v1, c10]]
			for e: Array in quad:
				var p: Vector3 = e[0]
				var nrm: = (p - Vector3(0.0, LINES_L - 1.5, 0.0)).normalized()
				st.set_color(e[3])
				st.set_uv(Vector2(float(e[1]), float(e[2])))
				st.set_normal(nrm)
				st.add_vertex(p)

	var line: = Color(0.33, 0.32, 0.25).srgb_to_linear()
	for g in GORES:
		var top: Vector3 = pts[RINGS][g * COLS]
		_strip(st, top, Vector3.ZERO, 0.012, line, float(g) / float(GORES))
	_canopy_mesh = st.commit()
	return _canopy_mesh



static func riser_mesh() -> ArrayMesh:
	if _riser_mesh != null:
		return _riser_mesh
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var col: = Color(0.42, 0.38, 0.27).srgb_to_linear()
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var corner: = Vector3(sx * CRATE_W * 0.44, - RISER, sz * CRATE_D * 0.42)
			_strip(st, Vector3.ZERO, corner, 0.035, col, 0.0)
	_riser_mesh = st.commit()
	return _riser_mesh



static func _strip(st: SurfaceTool, a: Vector3, b: Vector3, w: float, col: Color, ux: float) -> void :
	var along: = (b - a).normalized()
	var s1: = along.cross(Vector3.UP)
	if s1.length() < 0.01:
		s1 = Vector3.RIGHT
	s1 = s1.normalized() * w
	var s2: = along.cross(s1).normalized() * w
	for s: Vector3 in [s1, s2]:
		for p: Vector3 in [a - s, a + s, b + s, a - s, b + s, b - s]:
			st.set_color(col)
			st.set_uv(Vector2(ux, 2.0))
			st.set_normal(Vector3.UP)
			st.add_vertex(p)





static func crate_mesh() -> ArrayMesh:
	if _crate_mesh != null:
		return _crate_mesh
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wood: = Color(0.36, 0.28, 0.19)
	var wood_dk: = Color(0.27, 0.21, 0.15)
	var olive: = Color(0.3, 0.33, 0.22)
	var olive_dk: = Color(0.22, 0.24, 0.17)
	var webbing: = Color(0.54, 0.49, 0.35)
	var stencil: = Color(0.72, 0.71, 0.64)
	var w: = CRATE_W
	var d: = CRATE_D

	for z: float in [ - d * 0.38, 0.0, d * 0.38]:
		_box(st, Vector3(0.0, 0.04, z), Vector3(w + 0.16, 0.08, 0.12), wood_dk)
	_box(st, Vector3(0.0, 0.12, 0.0), Vector3(w + 0.18, 0.075, d + 0.16), wood)

	var body_h: = 0.93
	var foot: = 0.155
	_box(st, Vector3(0.0, foot + body_h * 0.5, 0.0), Vector3(w, body_h, d), olive)

	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_box(st, Vector3(sx * (w * 0.5 - 0.025), foot + body_h * 0.5, sz * (d * 0.5 - 0.025)), 
				Vector3(0.075, body_h + 0.01, 0.075), olive_dk)

	_box(st, Vector3(0.0, foot + body_h + 0.03, 0.0), Vector3(w + 0.05, 0.07, d + 0.05), olive_dk)

	var top: = foot + body_h + 0.065
	for z: float in [ - d * 0.26, d * 0.26]:
		_box(st, Vector3(0.0, top + 0.007, z), Vector3(w + 0.08, 0.014, 0.085), webbing)
		for sx: float in [-1.0, 1.0]:
			_box(st, Vector3(sx * (w * 0.5 + 0.047), foot + body_h * 0.5 + 0.03, z), Vector3(0.014, body_h + 0.09, 0.085), 
				webbing)
	for x: float in [ - w * 0.3, w * 0.3]:
		_box(st, Vector3(x, top + 0.021, 0.0), Vector3(0.085, 0.014, d + 0.08), webbing)
		for sz: float in [-1.0, 1.0]:
			_box(st, Vector3(x, foot + body_h * 0.5 + 0.03, sz * (d * 0.5 + 0.047)), Vector3(0.085, body_h + 0.09, 0.014), 
				webbing)

	for sz: float in [-1.0, 1.0]:
		_box(st, Vector3(0.0, foot + body_h * 0.56, sz * (d * 0.5 + 0.004)), Vector3(w * 0.34, 0.2, 0.006), stencil)
	_crate_mesh = st.commit()
	return _crate_mesh


static func crate_material() -> StandardMaterial3D:
	if _crate_mat == null:
		_crate_mat = StandardMaterial3D.new()
		_crate_mat.vertex_color_use_as_albedo = true
		_crate_mat.vertex_color_is_srgb = true
		_crate_mat.roughness = 0.9
	return _crate_mat




static func _box(st: SurfaceTool, c: Vector3, size: Vector3, col: Color) -> void :
	var h: = size * 0.5

	var faces: = [
		[Vector3.UP, Vector3(h.x, 0, 0), Vector3(0, 0, - h.z), h.y], 
		[Vector3.DOWN, Vector3(h.x, 0, 0), Vector3(0, 0, h.z), h.y], 
		[Vector3.RIGHT, Vector3(0, 0, - h.z), Vector3(0, h.y, 0), h.x], 
		[Vector3.LEFT, Vector3(0, 0, h.z), Vector3(0, h.y, 0), h.x], 
		[Vector3.BACK, Vector3(h.x, 0, 0), Vector3(0, h.y, 0), h.z], 
		[Vector3.FORWARD, Vector3( - h.x, 0, 0), Vector3(0, h.y, 0), h.z], 
	]
	for f: Array in faces:
		var n: Vector3 = f[0]
		var u: Vector3 = f[1]
		var v: Vector3 = f[2]
		var fc: Vector3 = c + n * float(f[3])
		var q0: = fc - u - v
		var q1: = fc + u - v
		var q2: = fc + u + v
		var q3: = fc - u + v
		for p: Vector3 in [q0, q2, q1, q0, q3, q2]:
			st.set_color(col)
			st.set_normal(n)
			st.set_uv(Vector2.ZERO)
			st.add_vertex(p)
