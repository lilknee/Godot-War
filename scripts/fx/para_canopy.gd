class_name ParaCanopy
extends Node3D



























enum Stage{FALL, OPENING, FLY, FLARE, DOWN, LYING, GONE}

signal landed(c: ParaCanopy)

const CANOPY: = "res://Assets/SpecialForces/para_canopy.res"
const LINES: = "res://Assets/SpecialForces/para_lines.res"
const SEAMS: = "res://Assets/SpecialForces/canopy_normal.png"

const SHEET: = {"woodland": "res://Assets/SpecialForces/canopy_woodland.png", 
	"dark": "res://Assets/SpecialForces/canopy_dark.png", "snow": "res://Assets/SpecialForces/canopy_snow.png", 
	"desert": "res://Assets/SpecialForces/canopy_desert.png"}
const CANOPY_SHADER: = preload("res://shaders/para_canopy.gdshader")
const LINES_SHADER: = preload("res://shaders/para_lines.gdshader")

const G: = 9.8

const FALL_S: = 2.2
const FALL_MAX: = 48.0

const OPEN_S: = 1.7
const SNATCH_S: = 0.4


const AIRSPEED: = 8.6
const BRAKES: = 4.6
const SINK: = 4.3
const SINK_BRAKES: = 3.1
const TURN: = 0.9
const BANK_K: = 0.42



const FINAL_MARGIN: = 16.0
const HOLD_R: = 22.0
const HOLD_STEP: = 6.0

const FLARE_H: = 4.0
const FLARE_S: = 0.9
const FLARE_SPEED: = 1.4
const FLARE_SINK: = 0.65

const SHOULDER: = 1.42

const COLLAPSE_S: = 1.9
const LYING_S: = 40.0
const AWAY_S: = 3.0


const LIE_AHEAD: = 4.6
const LIE_SPAN: = 0.62
const LIE_CHORD: = 0.72

var stage: = Stage.FALL

var spot: = Vector3.INF
var land_y: = 0.0

var pos: = Vector3.ZERO
var vel: = Vector3.ZERO
var yaw: = 0.0
var yaw_rate: = 0.0
var bank: = 0.0

var lean: = 0.0
var t: = 0.0
var stage_t: = 0.0
var wind: = Vector3.ZERO
var seed_v: = 0

var hold_r: = HOLD_R
var hold_dir: = 1.0

var down_at: = Vector3.ZERO

var body: Soldier = null

var figure: Node3D = null

var sheet: = "woodland"

var game: Node = null

var _rig: Node3D = null
var _canopy: MeshInstance3D = null
var _lines: MeshInstance3D = null
var _cmat: ShaderMaterial = null
var _lmat: ShaderMaterial = null
var _open: = 0.0
var _flare: = 0.0
var _lying: = 0.0
var _snatch: = 0.0
var _posed_hang: = false
var _lie_xf: = Transform3D.IDENTITY
var _lie_over: = 1.0
var _trace: = false
var _air_xf: = Transform3D.IDENTITY
var _prev: = Transform3D.IDENTITY
var _cur: = Transform3D.IDENTITY
var _was_mode: = Node.PHYSICS_INTERPOLATION_MODE_INHERIT

static var _canopy_mesh: Mesh = null
static var _lines_mesh: Mesh = null




static func sheet_for(game: Node) -> String:
	if Game.winter:
		return "snow"
	var cfg = game.get("cfg") if game != null else null
	if cfg != null and int(cfg.get("style")) == MatchConfig.Style.DESERT:
		return "desert"
	if cfg != null and bool(cfg.get("autumn")):
		return "dark"
	return "woodland"


static func meshes() -> bool:
	if _canopy_mesh == null and ResourceLoader.exists(CANOPY):
		_canopy_mesh = load(CANOPY) as Mesh
	if _lines_mesh == null and ResourceLoader.exists(LINES):
		_lines_mesh = load(LINES) as Mesh
	return _canopy_mesh != null and _lines_mesh != null


func _ready() -> void :
	_build()


func _build() -> void :
	if _rig != null:
		return
	_rig = Node3D.new()
	_rig.name = "Rig"
	_rig.top_level = true
	add_child(_rig)
	if not meshes():
		push_warning("%s missing -- run tools/bake_para_canopy.gd" % CANOPY)
		return
	_cmat = ShaderMaterial.new()
	_cmat.shader = CANOPY_SHADER
	var tex: Texture2D = load(String(SHEET.get(sheet, SHEET["woodland"]))) as Texture2D
	_cmat.set_shader_parameter(&"sheet", tex)
	_cmat.set_shader_parameter(&"seams", load(SEAMS) as Texture2D)
	_cmat.set_shader_parameter(&"phase", float(seed_v % 997) / 997.0)
	for k: StringName in [&"half_span", &"half_chord"]:
		if _canopy_mesh.has_meta(k):
			_cmat.set_shader_parameter(k, float(_canopy_mesh.get_meta(k)))
	if _canopy_mesh.has_meta(&"hi"):
		_cmat.set_shader_parameter(&"top", float(_canopy_mesh.get_meta(&"hi")))
	_canopy = MeshInstance3D.new()
	_canopy.name = "Canopy"
	_canopy.mesh = _canopy_mesh
	_canopy.material_override = _cmat
	_canopy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_canopy.extra_cull_margin = 8.0
	_canopy.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_rig.add_child(_canopy)
	_lmat = ShaderMaterial.new()
	_lmat.shader = LINES_SHADER
	if _canopy_mesh.has_meta(&"hi"):
		_lmat.set_shader_parameter(&"top", float(_canopy_mesh.get_meta(&"hi")))
	if _canopy_mesh.has_meta(&"half_chord"):
		_lmat.set_shader_parameter(&"half_chord", float(_canopy_mesh.get_meta(&"half_chord")))
	_lines = MeshInstance3D.new()
	_lines.name = "Lines"
	_lines.mesh = _lines_mesh
	_lines.material_override = _lmat
	_lines.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_lines.extra_cull_margin = 8.0
	_lines.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_rig.add_child(_lines)
	_rig.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_rig.visible = false





func carry(s: Soldier) -> void :
	body = s
	if s == null:
		return
	RoyaleDrop.hang(s)
	arch(s.get("_skel") as Skeleton3D)
	_posed_hang = false
	_was_mode = s.physics_interpolation_mode
	s.visible = true



func carry_figure(f: int, look: int) -> void :
	var path: = Faction.model_path(f, look)
	if path == "" or not ResourceLoader.exists(path):
		return
	var scene: = load(path) as PackedScene
	if scene == null:
		return
	figure = scene.instantiate() as Node3D
	figure.name = "Figure"
	figure.top_level = true
	_cast_all(figure)
	add_child(figure)
	arch(RoyaleDrop._skeleton_in(figure))
	_posed_hang = false


static func _cast_all(n: Node) -> void :
	if n is GeometryInstance3D:
		(n as GeometryInstance3D).physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		(n as GeometryInstance3D).extra_cull_margin = 4.0
	for c in n.get_children():
		_cast_all(c)




static func arch(sk: Skeleton3D) -> void :
	if sk == null:
		return
	for side: String in ["Left", "Right"]:
		var o: = 1.0 if side == "Left" else -1.0
		RoyaleDrop._aim_chain(sk, [side + "UpperArm", side + "LowerArm", side + "Hand"], 
			[Vector3(o * 0.88, 0.3, -0.36).normalized(), Vector3(o * 0.2, 0.93, -0.3).normalized()])
		RoyaleDrop._aim_chain(sk, [side + "UpperLeg", side + "LowerLeg", side + "Foot"], 
			[Vector3(o * 0.3, -0.92, -0.24).normalized(), Vector3(o * 0.14, -0.3, -0.94).normalized()])



static func hang_pose(sk: Skeleton3D) -> void :
	if sk == null:
		return
	for side: String in ["Left", "Right"]:
		var o: = 1.0 if side == "Left" else -1.0
		RoyaleDrop._aim_chain(sk, [side + "UpperArm", side + "LowerArm", side + "Hand"], 
			[Vector3(o * 0.34, 0.9, 0.2).normalized(), Vector3( - o * 0.16, 0.96, 0.05).normalized()])
		RoyaleDrop._aim_chain(sk, [side + "UpperLeg", side + "LowerLeg", side + "Foot"], 
			[Vector3(o * 0.06, -0.93, 0.34).normalized(), Vector3(o * 0.02, -0.96, -0.24).normalized()])



func release_body() -> Soldier:
	var s: = body
	body = null
	if s != null and is_instance_valid(s):
		s.physics_interpolation_mode = _was_mode
		s.reset_physics_interpolation()
	return s



func drop_figure() -> void :
	if figure != null and is_instance_valid(figure):
		figure.queue_free()
	figure = null






func start(from: Vector3, v: Vector3, at: Vector3, wind_v: Vector3, seed: int, age: = 0.0) -> void :
	_build()
	pos = from
	vel = v
	spot = at
	land_y = at.y
	wind = wind_v
	seed_v = seed
	var h: = Vector3(v.x, 0.0, v.z)
	yaw = atan2( - h.x, - h.z) if h.length() > 0.5 else 0.0
	stage = Stage.FALL
	t = 0.0
	stage_t = 0.0
	var dt: = 1.0 / 30.0
	var left: = age
	while left > 0.0 and stage < Stage.LYING:
		var step: = minf(dt, left)
		_step(step)
		left -= step
	_cur = _body_xf()
	_prev = _cur
	_place_body(_cur, true)





static func throw_of(v: Vector3, wind_v: Vector3) -> Vector3:
	var c: = ParaCanopy.new()
	c.vel = v
	c.wind = wind_v
	var h: = Vector3(v.x, 0.0, v.z)
	c.yaw = atan2( - h.x, - h.z) if h.length() > 0.5 else 0.0
	c.pos = Vector3(0.0, 500.0, 0.0)
	var dt: = 1.0 / 30.0
	while c.stage < Stage.FLY and c.t < 10.0:
		c._step(dt)
	var out: = Vector3(c.pos.x, 0.0, c.pos.z)
	c.free()
	return out



func place_down(at: Vector3, wind_v: Vector3, seed: int) -> void :
	_build()
	seed_v = seed
	wind = wind_v
	pos = at
	land_y = at.y
	down_at = at
	yaw = float(seed % 628) / 100.0
	stage = Stage.LYING
	stage_t = 0.0
	_open = 1.0
	_lying = 1.0
	_lie_xf = _lie_at()
	_air_xf = _lie_xf
	if _rig != null:
		_rig.global_transform = _lie_xf
		_rig.visible = true
	_set_cloth()


func _physics_process(delta: float) -> void :
	if stage == Stage.GONE:
		return
	_prev = _cur
	_step(delta)
	_cur = _body_xf()
	_place_body(_cur, false)



func _step(dt: float) -> void :
	t += dt
	stage_t += dt
	match stage:
		Stage.FALL:
			vel.y = maxf(vel.y - G * dt, - FALL_MAX)
			var hv: = Vector2(vel.x, vel.z).move_toward(Vector2(wind.x, wind.z), 5.5 * dt)
			vel.x = hv.x
			vel.z = hv.y
			lean = move_toward(lean, -1.3, dt * 2.4)
			pos += vel * dt
			if stage_t >= FALL_S:
				_go(Stage.OPENING)
		Stage.OPENING:
			_snatch = clampf(stage_t / SNATCH_S, 0.0, 1.0)
			_open = clampf((stage_t - SNATCH_S * 0.5) / (OPEN_S - SNATCH_S * 0.5), 0.0, 1.0)

			var k: = 1.0 - exp(-3.2 * dt)
			var fwd: = _heading() * AIRSPEED * _open
			vel = vel.lerp(Vector3(fwd.x + wind.x, - lerpf(14.0, SINK, _open), fwd.z + wind.z), k)

			var u: = clampf(stage_t / 0.9, 0.0, 1.0)
			lean = lerpf(-1.3, 0.0, u) + sin(u * PI) * 0.25 * (1.0 - u)
			pos += vel * dt
			if stage_t >= OPEN_S:
				_go(Stage.FLY)
		Stage.FLY, Stage.FLARE:
			_fly(dt)
		Stage.DOWN:
			var u: = clampf(stage_t / COLLAPSE_S, 0.0, 1.0)
			_lying = smoothstep(0.3, 1.0, u)
			_flare = maxf(_flare - dt * 2.0, 0.0)
			if u >= 1.0:
				_go(Stage.LYING)
		Stage.LYING:
			_lying = 1.0
			if stage_t >= LYING_S + AWAY_S:
				_go(Stage.GONE)


func _go(s: int) -> void :
	stage = s
	stage_t = 0.0
	if s == Stage.FLY:
		_open = 1.0
		_snatch = 1.0
	elif s == Stage.GONE:
		queue_free()


func _heading() -> Vector3:
	return Vector3( - sin(yaw), 0.0, - cos(yaw))



func _fly(dt: float) -> void :
	var h: = pos.y - land_y
	var to: = Vector2(spot.x - pos.x, spot.z - pos.z)
	var d: = to.length()
	var speed: = AIRSPEED
	var sink: = SINK
	var want: = to / maxf(d, 0.01)



	var budget: = maxf(h, 0.0) / SINK * AIRSPEED
	var final: = stage == Stage.FLARE or budget <= d + FINAL_MARGIN
	if not final and d < hold_r * 1.25:
		var rad: = Vector2(pos.x - spot.x, pos.z - spot.z)
		var r: = rad.length()
		if r < 1.0:
			rad = Vector2(1.0, 0.0)
			r = 1.0
		var tang: = Vector2( - rad.y, rad.x) / r * hold_dir
		var pull: = - rad / r * clampf((r - hold_r) / hold_r, -1.0, 1.0)
		want = (tang + pull * 1.3).normalized()
	elif final:

		var t_down: = maxf(h, 0.0) / SINK_BRAKES
		for k in 2:
			speed = clampf(d / maxf(t_down, 0.4), BRAKES, AIRSPEED)
			sink = lerpf(SINK_BRAKES, SINK, (speed - BRAKES) / (AIRSPEED - BRAKES))
			t_down = maxf(h, 0.0) / sink
	if _trace and fmod(t, 1.0) < dt:
		print("[sftrace] t %.1f h %.1f d %.1f budget %.0f final %s ring %.0f speed %.1f yaw %.2f want %.2f" % [t, h, d, 
			budget, final, hold_r, speed, yaw, atan2( - want.x, - want.y)])
	if stage == Stage.FLY and h <= FLARE_H:
		_go(Stage.FLARE)
	if stage == Stage.FLARE:
		_flare = minf(_flare + dt / FLARE_S, 1.0)
		var e: = _flare * _flare * (3.0 - 2.0 * _flare)
		speed = lerpf(speed, FLARE_SPEED, e)
		sink = lerpf(sink, FLARE_SINK, e)

	var want_yaw: = atan2( - want.x, - want.y)
	var turn: = wrapf(want_yaw - yaw, - PI, PI)
	var rate: = clampf(turn * 1.5, - TURN, TURN) * (0.35 if stage == Stage.FLARE else 1.0)
	yaw_rate = move_toward(yaw_rate, rate, dt * 1.8)
	yaw = wrapf(yaw + yaw_rate * dt, - PI, PI)
	bank = lerpf(bank, - yaw_rate * BANK_K, minf(dt * 3.0, 1.0))
	var air: = _heading() * speed
	var ground: = Vector2(air.x + wind.x, air.z + wind.z)

	if h < 12.0:
		var need_v: = to / maxf(h / maxf(sink, 0.5), 0.45)
		if need_v.length() > 9.0:
			need_v = need_v.normalized() * 9.0
		ground = ground.lerp(need_v, clampf(1.0 - h / 12.0, 0.0, 1.0) * 0.85)
	vel = Vector3(ground.x, - sink, ground.y)
	lean = move_toward(lean, -0.1 * _flare, dt)
	pos += vel * dt
	if pos.y <= land_y:
		pos.y = land_y
		down_at = pos
		_touch_down()


func _touch_down() -> void :
	_go(Stage.DOWN)
	_air_xf = _rig_xf(_cur if _cur != Transform3D.IDENTITY else _body_xf())
	_lie_xf = _lie_at()
	landed.emit(self)





func _lie_at() -> Transform3D:
	var w: = Vector3(wind.x, 0.0, wind.z)
	var drift: = w.normalized() * minf(w.length() * 1.2, 2.5) if w.length() > 0.05 else Vector3.ZERO
	var foot: = Vector3(down_at.x, land_y, down_at.z)
	var at: = foot + _heading() * LIE_AHEAD + drift
	var turn: = 0.0
	for a: float in [0.0, PI, PI * 0.5, - PI * 0.5]:
		var d: = Basis(Vector3.UP, a) * _heading()
		var q: = foot + d * LIE_AHEAD + drift
		if clear_ground(game, q, 2.0, 4.0):
			at = q
			turn = a
			break
		at = foot + _heading() * 1.6

	_lie_over = cos(turn)
	var lift: = 0.012 * float(seed_v % 5)
	return Transform3D(Basis(Vector3.UP, yaw), at + Vector3.UP * lift)




static func clear_ground(g: Node, p: Vector3, tree_r: float, trench_r: float) -> bool:
	if g == null:
		return true
	var ar = g.get("arena")
	if ar != null and ar.get("growth") != null and ar.growth != null\
	and not (ar.growth.trees_near(p, tree_r) as Array).is_empty():
		return false
	var tr = g.get("trench")
	if tr != null and tr.has_method(&"near_dug") and bool(tr.near_dug(p, trench_r)):
		return false
	var m = g.get("map")
	if m != null and m.has_method(&"world_to_fine") and m.get("solid") != null:
		var c: Vector2i = m.world_to_fine(p)
		if c.x >= 0 and c.y >= 0 and c.x < int(m.N) and c.y < int(m.N) and int(m.solid[c.y * int(m.N) + c.x]) != 0:
			return false
	return true



func _body_xf() -> Transform3D:
	var b: = Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, bank * 0.85) * Basis(Vector3.RIGHT, lean)

	var mid: = Vector3.UP * 0.95
	return Transform3D(b, pos + mid - b * mid)



func _rig_xf(xf: Transform3D) -> Transform3D:
	var b: = Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, bank) * Basis(Vector3.RIGHT, -0.08 + 0.16 * _flare)
	return Transform3D(b, xf.origin + xf.basis.y * SHOULDER)


func _place_body(xf: Transform3D, snap: bool) -> void :
	if stage >= Stage.DOWN:
		return
	if body != null and is_instance_valid(body):
		body.global_transform = xf
		if snap:
			body.reset_physics_interpolation()
		if not _posed_hang and stage >= Stage.OPENING:
			_posed_hang = true
			hang_pose(body.get("_skel") as Skeleton3D)
	if figure != null and is_instance_valid(figure):
		if not _posed_hang and stage >= Stage.OPENING:
			_posed_hang = true
			hang_pose(RoyaleDrop._skeleton_in(figure))


func _process(_delta: float) -> void :
	if _rig == null or stage == Stage.GONE:
		return
	if stage >= Stage.DOWN:
		var u: = clampf(stage_t / COLLAPSE_S, 0.0, 1.0) if stage == Stage.DOWN else 1.0
		var e: = u * u * (3.0 - 2.0 * u)

		var over: = sin(e * PI) * 0.95 * _lie_over
		var turn: Basis = _air_xf.basis.orthonormalized().slerp(_lie_xf.basis.orthonormalized(), e)
		var bunch: = Vector3.ONE.lerp(Vector3(LIE_SPAN, 1.0, LIE_CHORD), e)
		var b: = turn * Basis(Vector3.RIGHT, - over) * Basis.from_scale(bunch)
		var at: = _air_xf.origin.lerp(_lie_xf.origin, e)
		at.y = lerpf(_air_xf.origin.y, _lie_xf.origin.y, e * e)
		if stage == Stage.LYING and stage_t > LYING_S:
			at.y -= clampf((stage_t - LYING_S) / AWAY_S, 0.0, 1.0) * 0.6
		_rig.global_transform = Transform3D(b, at)
		_rig.visible = true
		_set_cloth()
		if figure != null and is_instance_valid(figure):
			figure.global_transform = Transform3D(Basis(Vector3.UP, yaw), down_at)
		return
	var f: = Engine.get_physics_interpolation_fraction()
	var xf: = _prev.interpolate_with(_cur, f)
	if figure != null and is_instance_valid(figure):
		figure.global_transform = xf
	_rig.visible = stage >= Stage.OPENING
	if stage >= Stage.OPENING:
		var rx: = _rig_xf(xf)

		rx.basis = rx.basis * Basis.from_scale(Vector3(1.0, lerpf(0.12, 1.0, _snatch), 1.0))
		_rig.global_transform = rx
		_set_cloth()


func _set_cloth() -> void :
	if _cmat != null:
		_cmat.set_shader_parameter(&"open", _open)
		_cmat.set_shader_parameter(&"flare", _flare)
		_cmat.set_shader_parameter(&"lying", _lying)
	if _lmat != null:
		_lmat.set_shader_parameter(&"open", _open)
		_lmat.set_shader_parameter(&"flare", _flare)
		_lmat.set_shader_parameter(&"lying", _lying)




func show_open(at: Vector3, yaw_v: float) -> void :
	_build()
	pos = at
	yaw = yaw_v
	stage = Stage.FLY
	_open = 1.0
	_snatch = 1.0
	bank = 0.18
	_cur = _body_xf()
	_prev = _cur
	set_physics_process(false)
	if _rig != null:
		_rig.visible = true
		_rig.global_transform = _rig_xf(_cur)
	_set_cloth()
	set_process(false)




func show_falling(at: Vector3, yaw_v: float, u: float) -> void :
	_build()
	pos = at
	land_y = at.y
	down_at = at
	yaw = yaw_v
	_open = 1.0
	_snatch = 1.0
	_cur = _body_xf()
	_prev = _cur
	_air_xf = _rig_xf(_cur)
	_lie_xf = _lie_at()
	stage = Stage.DOWN
	stage_t = clampf(u, 0.0, 1.0) * COLLAPSE_S
	_lying = smoothstep(0.3, 1.0, clampf(u, 0.0, 1.0))
	set_physics_process(false)
	_process(0.0)
	set_process(false)



func top_y() -> float:
	if stage >= Stage.DOWN:
		return land_y + 1.0
	return pos.y + SHOULDER + 7.4


func _exit_tree() -> void :
	if body != null and is_instance_valid(body):
		release_body()
