class_name DiggerRig
extends Node
































const BONES: Array[String] = ["upper", "boom", "boom_cyl", "boom_rod", "arm_cyl", "arm_rod", "stick", "bkt_cyl", 
	"bkt_rod", "link", "hlink", "bucket"]
enum B{UPPER, BOOM, BOOM_CYL, BOOM_ROD, ARM_CYL, ARM_ROD, STICK, BKT_CYL, BKT_ROD, LINK, HLINK, BUCKET}


const P_BOOM: = Vector2(0.0, 2.0171)
const P_STICK: = Vector2(3.0249, 6.9697)
const P_BUCKET: = Vector2(3.7071, 4.0281)
const P_HLINK: = Vector2(4.0156, 3.6879)
const P_LINK: = Vector2(3.6459, 4.4224)
const P_APEX: = Vector2(4.2603, 4.2551)
const P_BOOM_CYL: = Vector2(0.5931, 1.5485)
const P_BOOM_ROD: = Vector2(0.2047, 4.3304)
const P_ARM_CYL: = Vector2(0.608, 5.3498)
const P_ARM_ROD: = Vector2(3.1192, 7.8164)
const P_BKT_CYL: = Vector2(3.8934, 6.7412)

const P_TEETH: = Vector2(2.4997, 3.5039)
const P_MOUTH: = Vector2(3.2541, 3.55)

const EXHAUST: = Vector3(1.05, 3.72, 1.55)

const LOAD_TILT: = deg_to_rad(-62.0)

const SEAT: = Vector3(-1.26, 2.28, -0.5)




const LIMIT_BOOM: = Vector2(-1.08, 0.42)
const LIMIT_STICK: = Vector2(-0.75, 1.55)
const LIMIT_BUCKET: = Vector2(-1.25, 1.12)

const SPEED_SLEW: = 1.9
const SPEED_BOOM: = 1.25
const SPEED_STICK: = 1.7
const SPEED_BUCKET: = 2.9
const LAG_SLEW: = 0.3
const LAG_BOOM: = 0.2
const LAG_STICK: = 0.16
const LAG_BUCKET: = 0.12


const TRAVEL_R: = 5.0
const TRAVEL_H: = 1.05
const TRAVEL_TOOL: = deg_to_rad(-205.0)



enum Ph{REST, SWING_IN, LOWER, RAKE, LIFT, SWING_OUT, DUMP, SET_DOWN, TAMP}


static var L_BOOM: = P_STICK.distance_to(P_BOOM)
static var L_STICK: = P_BUCKET.distance_to(P_STICK)
static var L_TOOL: = P_TEETH.distance_to(P_BUCKET)
static var L_LINK: = P_APEX.distance_to(P_LINK)
static var L_HLINK: = P_APEX.distance_to(P_HLINK)

static var A0_BOOM: = (P_STICK - P_BOOM).angle()
static var A0_STICK: = (P_BUCKET - P_STICK).angle()
static var A0_TOOL: = (P_TEETH - P_BUCKET).angle()

var v: Vehicle = null
var skel: Skeleton3D = null
var mesh: MeshInstance3D = null


var slew: = 0.0
var boom: = 0.0
var stick: = 0.0
var bucket: = 0.0
var slew_t: = 0.0
var boom_t: = 0.0
var stick_t: = 0.0
var bucket_t: = 0.0
var _vs: = 0.0
var _vb: = 0.0
var _vt: = 0.0
var _vk: = 0.0

var strain: = 0.0
var _posed: = false

var _apex: = P_APEX
var _idle_frames: = 0

var phase: = Ph.REST
var phase_t: = 0.0
var load_k: = 0.0
var _load: MeshInstance3D = null
var _fx_t: = 0.0
var _fx_i: = 0
var _stack_t: = 0.0

var _landed: = false

var _hyd: = -1



static func make(veh: Vehicle, model: Node3D) -> DiggerRig:
	var sk: = model.get_node_or_null("Arm") as Skeleton3D
	if sk == null:
		sk = model.find_child("Arm", true, false) as Skeleton3D
	if sk == null:
		push_warning("the digger has no Arm: run tools/bake_excavator.gd")
		return null
	var r: = DiggerRig.new()
	r.name = "DiggerRig"
	r.v = veh
	r.skel = sk
	r.mesh = sk.get_node_or_null("Mesh") as MeshInstance3D

	if r.mesh != null:
		r.mesh.custom_aabb = AABB(Vector3(-13.0, -4.0, -13.0), Vector3(26.0, 17.0, 26.0))
	veh.add_child(r)
	r.travel_pose()
	r.snap()
	return r



func snap() -> void :
	slew = slew_t
	boom = boom_t
	stick = stick_t
	bucket = bucket_t
	_vs = 0.0
	_vb = 0.0
	_vt = 0.0
	_vk = 0.0
	apply()



func travel_pose() -> void :
	goal(0.0, TRAVEL_R, TRAVEL_H, TRAVEL_TOOL)




func goal(q: float, r: float, h: float, tool: float) -> void :
	slew_t = q
	var pin: = Vector2(r, h) - Vector2.from_angle(tool) * L_TOOL
	var j: = solve(pin, tool)
	boom_t = j.x
	stick_t = j.y
	bucket_t = j.z




static func solve(pin: Vector2, tool: float) -> Vector3:
	var to: = pin - P_BOOM
	var d: = clampf(to.length(), absf(L_BOOM - L_STICK) + 0.02, L_BOOM + L_STICK - 0.02)
	var base: = to.angle()
	var cosb: = clampf((L_BOOM * L_BOOM + d * d - L_STICK * L_STICK) / (2.0 * L_BOOM * d), -1.0, 1.0)
	var boom_line: = base + acos(cosb)
	var a: = clampf(wrapf(boom_line - A0_BOOM, - PI, PI), LIMIT_BOOM.x, LIMIT_BOOM.y)

	var tip: = P_BOOM + Vector2.from_angle(A0_BOOM + a) * L_BOOM
	var s: = clampf(wrapf((pin - tip).angle() - A0_STICK - a, - PI, PI), LIMIT_STICK.x, LIMIT_STICK.y)
	var k: = clampf(wrapf(tool - A0_TOOL - a - s, - PI, PI), LIMIT_BUCKET.x, LIMIT_BUCKET.y)
	return Vector3(a, s, k)



func teeth_local() -> Vector3:
	var uv: = _bucket_pin() + Vector2.from_angle(A0_TOOL + boom + stick + bucket) * L_TOOL
	return Basis(Vector3.UP, slew) * Vector3(0.0, uv.y, - uv.x)



func teeth_world() -> Vector3:
	return v.global_transform * teeth_local()



func mouth_world() -> Vector3:
	var k0: = P_MOUTH - P_BUCKET
	var uv: = _bucket_pin() + k0.rotated(boom + stick + bucket)
	return v.global_transform * (Basis(Vector3.UP, slew) * Vector3(0.0, uv.y, - uv.x))



func load_transform() -> Transform3D:
	var k0: = P_MOUTH - P_BUCKET
	var uv: = _bucket_pin() + k0.rotated(boom + stick + bucket)
	var b: = Basis(Vector3.UP, slew) * Basis(Vector3.RIGHT, boom + stick + bucket)
	return v.global_transform * Transform3D(b, Basis(Vector3.UP, slew) * Vector3(0.0, uv.y, - uv.x))



func exhaust_world() -> Vector3:
	return v.global_transform * (Basis(Vector3.UP, slew) * EXHAUST)


func _bucket_pin() -> Vector2:
	var tip: = P_BOOM + Vector2.from_angle(A0_BOOM + boom) * L_BOOM
	return tip + Vector2.from_angle(A0_STICK + boom + stick) * L_STICK


func _process(delta: float) -> void :
	if skel == null or v == null or v.dead:
		return
	var moved: = _ease_joints(delta)
	if phase != Ph.REST or load_k > 0.0:
		_tick_soil(delta)
	if moved:
		_idle_frames = 0
	else:
		_idle_frames += 1

		if _idle_frames > 3:
			return

	if _posed and v.game != null and v.game.has_method("view_camera") and not _in_view():
		return
	apply()


func _in_view() -> bool:
	var cam: Camera3D = v.game.view_camera()
	if cam == null:
		return true
	return cam.is_position_in_frustum(v.global_position)\
	or cam.is_position_in_frustum(teeth_world())\
	or cam.is_position_in_frustum(v.global_position + Vector3.UP * 4.0)



func _ease_joints(delta: float) -> bool:
	var q: = slew
	var a: = boom
	var s: = stick
	var k: = bucket

	var ds: = wrapf(slew_t - slew, - PI, PI)
	var r: = _ease(0.0, _vs, ds, LAG_SLEW, SPEED_SLEW, delta)
	slew = wrapf(slew + r.x, - PI, PI)
	_vs = r.y
	r = _ease(boom, _vb, boom_t, LAG_BOOM, SPEED_BOOM, delta)
	boom = r.x
	_vb = r.y
	r = _ease(stick, _vt, stick_t, LAG_STICK, SPEED_STICK, delta)
	stick = r.x
	_vt = r.y
	r = _ease(bucket, _vk, bucket_t, LAG_BUCKET, SPEED_BUCKET, delta)
	bucket = r.x
	_vk = r.y
	return absf(slew - q) + absf(boom - a) + absf(stick - s) + absf(bucket - k) > 1e-05



func moving() -> bool:
	return absf(_vs) + absf(_vb) + absf(_vt) + absf(_vk) > 0.002 or absf(wrapf(slew_t - slew, - PI, PI)) > 0.002



func working() -> float:
	return clampf((absf(_vs) / SPEED_SLEW + absf(_vb) / SPEED_BOOM + absf(_vt) / SPEED_STICK) * 0.7 + strain, 0.0, 1.0)




static func _ease(x: float, vel: float, to: float, lag: float, top: float, dt: float) -> Vector2:
	var w: = 2.0 / maxf(lag, 0.0001)
	var e: = w * dt
	var d: = 1.0 / (1.0 + e + 0.48 * e * e + 0.235 * e * e * e)
	var change: = clampf(x - to, - top * lag, top * lag)
	var to2: = x - change
	var temp: = (vel + w * change) * dt
	var nv: = (vel - w * temp) * d
	var out: = to2 + (change + temp) * d

	if (to - x > 0.0) == (out > to):
		out = to
		nv = 0.0
	return Vector2(out, nv)



func apply() -> void :
	if skel == null:
		return
	_posed = true
	var up: = Basis(Vector3.UP, slew)
	skel.set_bone_pose(B.UPPER, Transform3D(up, Vector3.ZERO))
	var a: = boom
	var ast: = a + stick
	var ak: = ast + bucket

	_pose_part(B.BOOM, up, a, P_BOOM, P_BOOM)
	var tip: = P_BOOM + Vector2.from_angle(A0_BOOM + a) * L_BOOM

	var head: = P_BOOM + (P_BOOM_ROD - P_BOOM).rotated(a)
	_cyl(up, B.BOOM_CYL, B.BOOM_ROD, P_BOOM_CYL, head, P_BOOM_CYL, P_BOOM_ROD)

	_pose_part(B.STICK, up, ast, tip, P_STICK)

	var foot2: = P_BOOM + (P_ARM_CYL - P_BOOM).rotated(a)
	var head2: = tip + (P_ARM_ROD - P_STICK).rotated(ast)
	_cyl(up, B.ARM_CYL, B.ARM_ROD, foot2, head2, P_ARM_CYL, P_ARM_ROD)

	var kp: = tip + Vector2.from_angle(A0_STICK + ast) * L_STICK
	_pose_part(B.BUCKET, up, ak, kp, P_BUCKET)

	var hl: = P_BUCKET + (P_HLINK - P_BUCKET).rotated(bucket)
	_apex = _cross(P_LINK, L_LINK, hl, L_HLINK, _apex)
	var from_stick: = func(p: Vector2) -> Vector2: return tip + (p - P_STICK).rotated(ast)
	var ln: Vector2 = from_stick.call(P_LINK)
	var apex: Vector2 = from_stick.call(_apex)
	var hlw: Vector2 = from_stick.call(hl)

	var a_link: = (_apex - P_LINK).angle() - (P_APEX - P_LINK).angle()
	_pose_part(B.LINK, up, ast + a_link, ln, P_LINK)

	var a_hl: = (_apex - hl).angle() - (P_APEX - P_HLINK).angle()
	_pose_part(B.HLINK, up, ast + a_hl, hlw, P_HLINK)

	var foot3: Vector2 = from_stick.call(P_BKT_CYL)
	_cyl(up, B.BKT_CYL, B.BKT_ROD, foot3, apex, P_BKT_CYL, P_APEX)



func _pose_part(bone: int, up: Basis, ang: float, now: Vector2, rest: Vector2) -> void :
	var b: = Basis(Vector3.RIGHT, ang)
	var o: = Vector3(0.0, now.y, - now.x) - b * Vector3(0.0, rest.y, - rest.x)
	skel.set_bone_pose(bone, Transform3D(up * b, up * o))



func _cyl(up: Basis, barrel: int, rod: int, foot: Vector2, head: Vector2, foot0: Vector2, head0: Vector2) -> void :
	var ang: = (head - foot).angle() - (head0 - foot0).angle()
	_pose_part(barrel, up, ang, foot, foot0)
	_pose_part(rod, up, ang, head, head0)




static func _cross(a: Vector2, ra: float, b: Vector2, rb: float, near: Vector2) -> Vector2:
	var ab: = b - a
	var d: = maxf(ab.length(), 0.0001)
	var x: = (ra * ra - rb * rb + d * d) / (2.0 * d)
	var h: = sqrt(maxf(ra * ra - x * x, 0.0))
	var m: = a + ab / d * x
	var n: = Vector2( - ab.y, ab.x) / d
	var p: = m + n * h
	var q: = m - n * h
	return p if p.distance_squared_to(near) <= q.distance_squared_to(near) else q





func set_phase(p: int) -> void :
	if p == phase:
		return
	var was: = phase
	phase = p as Ph
	phase_t = 0.0
	_fx_t = 0.0
	_landed = false
	if p == Ph.RAKE and _on_screen():
		_bite_fx()
	elif p == Ph.REST and was != Ph.REST:
		load_k = 0.0
		_show_load()
		_hyd_stop()
	if was == Ph.REST and p != Ph.REST:
		_hyd_start()

	if (p == Ph.LIFT or p == Ph.SWING_IN) and _on_screen():
		_sound("digger_clank", teeth_world(), randf_range(0.9, 1.1))
	if p == Ph.RAKE and v.game != null and v.game.get("audio") != null and v.game.audio != null\
	and v.game.audio.get("vehicles") != null and v.game.audio.vehicles != null:
		v.game.audio.vehicles.strain(v)


func _on_screen() -> bool:
	return v.visible and v.game != null and v.game.has_method("view_camera") and _in_view() and DiggerSoil.enabled



func _tick_soil(delta: float) -> void :
	phase_t += delta * DiggerWork.rate()
	var was_load: = load_k
	match phase:
		Ph.RAKE:
			load_k = minf(load_k + delta * DiggerWork.rate() * 0.9, 1.0)
		Ph.DUMP, Ph.SET_DOWN:
			if phase_t > 0.16:
				load_k = maxf(load_k - delta * DiggerWork.rate() * 1.9, 0.0)
	if load_k != was_load or load_k > 0.0:
		_show_load()
	if _hyd >= 0 and v.game != null and v.game.audio != null:
		var w: = working()
		v.game.audio.bed_set(_hyd, v.global_position + Vector3.UP * 2.0, lerpf(-16.0, 0.0, w), lerpf(0.82, 1.18, w))
	if not _on_screen():
		return
	var soil: = DiggerSoil.of(v.game)
	if soil == null:
		return
	_fx_t -= delta
	var gy: = v.global_position.y

	_stack_t -= delta
	var pull: = working()
	if _stack_t <= 0.0 and pull > 0.3:
		_stack_t = lerpf(0.42, 0.17, pull)
		if not v.fog_hid():
			v.game.spawn_dust(exhaust_world(), Vector3.UP, 1, 0.34 + 0.34 * pull, 0.8, Color(0.12, 0.11, 0.1, 0.0))
	match phase:
		Ph.RAKE:
			if _fx_t <= 0.0:
				_fx_t = 0.055
				_fx_i += 1
				var at: = teeth_world()
				if at.y < gy + 0.4:

					var fy: = _soil_ground(at, gy)
					at.y = fy + 0.05
					var away: = at - v.global_position
					away.y = 0.0
					away = away.normalized()
					soil.spray(at, away, 2, 2.6, 0.26, fy)

					if _fx_i % 4 == 0 and not v.fog_hid()\
					and not _dust_burst(soil, at, away, 1, 0.9, 0.35, 0.75, 3.0, 3.0, 0.42, 2.0, 0.14, 0.6):
						v.game.spawn_dust(at, away, 2, 1.25, 1.1, _dust())
		Ph.LIFT, Ph.SWING_OUT:

			if _fx_t <= 0.0 and load_k > 0.2:
				_fx_t = 0.13 if phase == Ph.LIFT else 0.24
				var m: = mouth_world()
				soil.clod(m + Vector3(randf_range(-0.5, 0.5), -0.1, randf_range(-0.5, 0.5)), 
					Vector3(randf_range(-0.2, 0.2), randf_range(-0.6, 0.0), randf_range(-0.2, 0.2)), randf_range(0.1, 0.2), 
					_soil_ground(m, gy))

				_fx_i += 1
				if _fx_i % 2 == 0 and not v.fog_hid():
					_dust_burst(soil, m, Vector3.ZERO, 1, 0.0, -0.5, 0.45, 2.6, 2.0, 0.14, 1.5, 0.04, PI)
		Ph.DUMP, Ph.SET_DOWN:
			if _fx_t <= 0.0 and phase_t > 0.14 and load_k > 0.02:
				_fx_t = 0.035
				var m: = mouth_world()
				soil.clod(m + Vector3(randf_range(-0.55, 0.55), randf_range(-0.3, 0.0), randf_range(-0.55, 0.55)), 
					Vector3(randf_range(-0.5, 0.5), randf_range(-1.2, 0.2), randf_range(-0.5, 0.5)), randf_range(0.14, 0.34), 
					_soil_ground(m, gy))

				_fx_i += 1
				if _fx_i % 4 == 0 and not v.fog_hid():
					_dust_burst(soil, m - Vector3(0.0, 0.6, 0.0), Vector3.ZERO, 1, 0.3, -1.1, 0.6, 3.0, 2.6, 0.24, 2.2, 0.08, PI)

			if not _landed and phase_t > 0.62:
				_landed = true
				var g: = mouth_world()
				g.y = _soil_ground(g, gy)
				if phase == Ph.DUMP:
					soil.land(g, g.y)
				if not v.fog_hid():


					var big: = phase == Ph.DUMP
					if _dust_burst(soil, g, Vector3.ZERO, 6 if big else 4, 2.6, 0.25, 1.0, 4.0, 4.8, 0.55, 1.8, 0.08, PI):
						_dust_burst(soil, g, Vector3.ZERO, 2 if big else 1, 0.2, 1.3, 1.1, 3.2, 4.4, 0.36, 1.2, 0.22, PI)
					else:
						v.game.spawn_dust(g, Vector3.UP, 5, 1.7, 1.5, _dust())
				_sound("digger_soil", g, randf_range(0.9, 1.1))








static var soil_floor_on: bool = not UserArgs.args.has("--oldsoilfloor")


func _soil_ground(at: Vector3, gy: float) -> float:
	if not soil_floor_on or v == null or v.game == null:
		return gy
	var tr = v.game.get("trench")
	if tr == null or not is_instance_valid(tr):
		return gy
	return gy - TrenchNet.DEPTH if tr.contains_point(Vector3(at.x, 0.0, at.z)) else gy


func _sound(stem: String, at: Vector3, pitch: = 1.0) -> void :
	if v.game != null and v.game.get("audio") != null and v.game.audio != null:
		v.game.audio.play(stem, at, pitch)



func _hyd_start() -> void :
	if _hyd < 0 and v.game != null and v.game.get("audio") != null and v.game.audio != null:
		_hyd = v.game.audio.bed_start("digger_hyd")


func _hyd_stop() -> void :
	if _hyd >= 0 and v.game != null and v.game.get("audio") != null and v.game.audio != null:
		v.game.audio.bed_stop(_hyd)
	_hyd = -1


func _bite_fx() -> void :
	var soil: = DiggerSoil.of(v.game)
	if soil == null:
		return
	var at: = teeth_world()
	var fy: = _soil_ground(at, v.global_position.y)
	at.y = fy + 0.05
	_sound("digger_bite", at, randf_range(0.92, 1.08))
	var away: = at - v.global_position
	away.y = 0.0
	away = away.normalized()
	soil.spray(at, away, 9, 3.0, 0.3, fy)

	if not v.fog_hid() and not _dust_burst(soil, at, away, 3, 1.6, 0.4, 0.8, 3.6, 3.4, 0.5, 2.5, 0.12, 0.8):
		v.game.spawn_dust(at, away, 4, 1.5, 1.2, _dust())



func tapped() -> void :
	if not _on_screen():
		return
	var at: = mouth_world()
	_sound("digger_clank", at, randf_range(0.75, 0.9))

	if not v.fog_hid() and not _dust_burst(DiggerSoil.of(v.game), at, Vector3.ZERO, 3, 1.4, 0.3, 0.6, 3.0, 2.6, 0.45, 2.6, 0.1, PI):
		v.game.spawn_dust(at, Vector3.UP, 3, 1.1, 0.9, _dust())






func _dust_burst(soil: DiggerSoil, at: Vector3, away: Vector3, n: int, speed: float, up: float, size: float, grow: float, 
		life: float, alpha: float, drag: float, rise: float, spread: float) -> bool:
	if soil == null or not soil.has_dust():
		return false
	var flat: = Vector3(away.x, 0.0, away.z)
	var side: = Vector3( - flat.z, 0.0, flat.x).normalized() if flat.length_squared() > 0.0001 else Vector3.RIGHT
	for _k in n:
		var a: = flat.normalized().rotated(Vector3.UP, randf_range( - spread, spread)) if flat.length_squared() > 0.0001\
		else Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU)
		var vel: = a * speed * randf_range(0.6, 1.2) + Vector3.UP * up * randf_range(0.6, 1.3)
		var p: = at + side * randf_range(-0.35, 0.35) + a * randf_range(0.0, 0.3) + Vector3.UP * randf_range(0.05, 0.3)
		soil.dust(p, vel, size * randf_range(0.8, 1.2), grow * randf_range(0.85, 1.15), life * randf_range(0.85, 1.15), 
			alpha * randf_range(0.8, 1.1), drag, maxf(rise * randf_range(0.6, 1.4), 0.0))
	return true


func _dust() -> Color:
	var style: int = int(v.game.cfg.style) if v.game.get("cfg") != null else -1

	if style != MatchConfig.Style.SNOW and style != MatchConfig.Style.DESERT:
		return Color(0.4, 0.33, 0.24, 0.0)
	return v.game.ground_dust_tint() if v.game.has_method("ground_dust_tint") else Color(0.62, 0.57, 0.46, 0.0)



func _show_load() -> void :
	if load_k <= 0.01:
		if _load != null:
			_load.visible = false
		return
	var soil: = DiggerSoil.of(v.game)
	if soil == null:
		return
	if _load == null:
		_load = MeshInstance3D.new()
		_load.name = "Load"
		_load.mesh = soil.load_mesh()
		_load.material_override = soil.load_material()
		_load.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		skel.add_child(_load)
	_load.visible = true
	var a: = boom + stick + bucket
	var uv: = _bucket_pin() + (P_MOUTH - P_BUCKET).rotated(a)
	var up: = Basis(Vector3.UP, slew)
	var k: = 0.36 + 0.36 * load_k
	var b: = up * Basis(Vector3.RIGHT, a + LOAD_TILT)
	_load.transform = Transform3D(b.scaled(Vector3(k * 1.05, k * 1.0, k * 1.2)), up * Vector3(0.0, uv.y, - uv.x))



func net_state(q: float, a: float, s: float, k: float, p: int, l: float) -> void :
	slew_t = q
	boom_t = a
	stick_t = s
	bucket_t = k
	set_phase(p)
	if absf(load_k - l) > 0.25:
		load_k = l
