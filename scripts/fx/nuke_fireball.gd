class_name NukeFireball
extends Node3D































const SHADER: = "res://shaders/nuke_fireball.gdshader"
const HALO_SHADER: = "res://shaders/nuke_halo.gdshader"



















static var T_GROW: = 0.8 if UserArgs.args.has("--oldnukeopen") else 2.4
const GROW_POW: = 0.4

const SWELL: = 0.06



const RISE: = [Vector2(0.0, 0.0), Vector2(0.7, 10.2), Vector2(2.0, 29.1), 
	Vector2(3.58, 43.2), Vector2(6.0, 56.0)]



const K_FLOOR: = 1800.0
const K_SPAN: = 10500.0
static var K_TAU: = 0.7 if UserArgs.args.has("--oldnukeopen") else 0.95



const E_CRACK: = 40.0
static var E_CRACK_TAU: = 0.12 if UserArgs.args.has("--oldnukeopen") else 0.25
const E_GLOW: = 7.0
static var E_GLOW_TAU: = 0.9 if UserArgs.args.has("--oldnukeopen") else 1.3
const E_FLOOR: = 2.2

static var BOIL_FROM: = 0.15 if UserArgs.args.has("--oldnukeopen") else 0.25
static var BOIL_TO: = 1.2 if UserArgs.args.has("--oldnukeopen") else 1.8






static var FADE_FROM: = 1.6 if UserArgs.args.has("--oldnukeopen") else 2.2
static var FADE_TO: = 3.6 if UserArgs.args.has("--oldnukeopen") else 3.2

static var HALO_GONE: = 0.0 if UserArgs.args.has("--oldnukeopen") else 1.0


const HALO_R: = Vector2(3.8, 2.4)
static var HALO_R_S: = 2.5 if UserArgs.args.has("--oldnukeopen") else 4.0
const HALO_E: = 1.2
static var HALO_E_TAU: = 0.4 if UserArgs.args.has("--oldnukeopen") else 0.9
const HALO_TAIL: = 0.35
static var HALO_TAIL_TAU: = 1.7 if UserArgs.args.has("--oldnukeopen") else 2.6


const PRIORITY: = 1

var gz: = Vector3.ZERO
var burst_h: = 40.0
var seed_v: = 1

var r_max: = 16.0

var rise_k: = 1.0


var centre: = Vector3.ZERO

var _ball: MeshInstance3D = null
var _mat: ShaderMaterial = null
var _halo: MeshInstance3D = null
var _halo_mat: ShaderMaterial = null


func build(at_gz: Vector3, height: float, s: int, grown: float, take_scale: float) -> void :
	gz = at_gz
	burst_h = height
	seed_v = s
	r_max = grown
	rise_k = take_scale / 1.125
	centre = gz + Vector3.UP * burst_h
	var sphere: = SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = 48
	sphere.rings = 24
	_mat = ShaderMaterial.new()
	_mat.shader = load(SHADER)
	_mat.render_priority = PRIORITY
	_mat.set_shader_parameter("seed", float(s % 997))
	_ball = MeshInstance3D.new()
	_ball.mesh = sphere
	_ball.material_override = _mat
	_ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ball.extra_cull_margin = 400.0
	add_child(_ball)
	var quad: = QuadMesh.new()
	quad.size = Vector2(2.0, 2.0)
	_halo_mat = ShaderMaterial.new()
	_halo_mat.shader = load(HALO_SHADER)
	_halo_mat.render_priority = PRIORITY
	_halo = MeshInstance3D.new()
	_halo.mesh = quad
	_halo.material_override = _halo_mat
	_halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_halo.extra_cull_margin = 400.0
	add_child(_halo)
	visible = false




static func radius_at(tau: float, grown: float) -> float:
	if tau <= 0.0:
		return 0.0
	var k: = pow(minf(tau / T_GROW, 1.0), GROW_POW)
	return grown * k * (1.0 + SWELL * maxf(tau - T_GROW, 0.0))





static func rise_at(tau: float, k: = 1.0) -> float:
	if tau <= 0.0:
		return 0.0
	tau /= sqrt(maxf(k, 0.01))
	for i in range(1, RISE.size()):
		var b: Vector2 = RISE[i]
		if tau <= b.x:
			var a: Vector2 = RISE[i - 1]
			return lerpf(a.y, b.y, (tau - a.x) / (b.x - a.x)) * k
	var last: Vector2 = RISE[RISE.size() - 1]
	var prev: Vector2 = RISE[RISE.size() - 2]
	return (last.y + (tau - last.x) * (last.y - prev.y) / (last.x - prev.x)) * k



static func kelvin_at(tau: float) -> float:
	return K_FLOOR + K_SPAN * exp( - maxf(tau, 0.0) / K_TAU)



static func energy_at(tau: float) -> float:
	var t: = maxf(tau, 0.0)
	return E_FLOOR + E_CRACK * exp( - t / E_CRACK_TAU) + E_GLOW * exp( - t / E_GLOW_TAU)




static func kelvin(k: float) -> Color:
	var t: = clampf(k, 1000.0, 40000.0) / 100.0
	var r: = 255.0
	var g: = 0.0
	var b: = 255.0
	if t <= 66.0:
		g = 99.4708025861 * log(t) - 161.1195681661
		b = 0.0 if t <= 19.0 else 138.5177312231 * log(t - 10.0) - 305.0447927307
	else:
		r = 329.698727446 * pow(t - 60.0, -0.1332047592)
		g = 288.1221695283 * pow(t - 60.0, -0.0755148492)
	var c: = Color(clampf(r, 0.0, 255.0) / 255.0, clampf(g, 0.0, 255.0) / 255.0, 
		clampf(b, 0.0, 255.0) / 255.0)
	return c.srgb_to_linear()






func tick(tau: float, cam: Camera3D, take_t: = -1.0) -> bool:
	if tau < 0.0:
		visible = false
		return true
	var r: = radius_at(tau, r_max)
	centre = gz + Vector3.UP * (burst_h + rise_at(take_t if take_t >= 0.0 else tau, rise_k))
	var cover: = 1.0 - smoothstep(FADE_FROM, FADE_TO, tau)
	var halo_e: = (HALO_E * exp( - tau / HALO_E_TAU) + HALO_TAIL * exp( - tau / HALO_TAIL_TAU))\
	* lerpf(1.0, cover, HALO_GONE)
	if cover <= 0.0 and halo_e < 0.02:
		visible = false
		return false
	visible = true
	var col: = kelvin(kelvin_at(tau))
	var e: = energy_at(tau)
	_mat.set_shader_parameter("core", Vector3(col.r, col.g, col.b))


	var cc: = kelvin(maxf(kelvin_at(tau) * 0.62, 1100.0))
	_mat.set_shader_parameter("crack_color", Vector3(cc.r, cc.g, cc.b))
	_mat.set_shader_parameter("energy", e)
	_mat.set_shader_parameter("boil", smoothstep(BOIL_FROM, BOIL_TO, tau))
	_mat.set_shader_parameter("cover", cover)
	_mat.set_shader_parameter("t", tau)
	var drawn: = _flat(centre, cam)
	_ball.global_transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * maxf(r, 0.05)), drawn)
	var hr: = r * lerpf(HALO_R.x, HALO_R.y, smoothstep(0.0, HALO_R_S, tau))
	var basis: = cam.global_transform.basis.orthonormalized() if cam != null else Basis.IDENTITY
	_halo.global_transform = Transform3D(basis.scaled(Vector3.ONE * maxf(hr, 0.1)), drawn)
	_halo_mat.set_shader_parameter("color", Vector3(col.r, col.g, col.b))
	_halo_mat.set_shader_parameter("energy", halo_e)
	_halo_mat.set_shader_parameter("spread", 1.0 - smoothstep(0.0, HALO_R_S * 0.6, tau))
	return true




func _flat(p: Vector3, cam: Camera3D) -> Vector3:
	if cam == null:
		return p
	var back: = cam.global_transform.basis.z.normalized()
	return p - back * (p - gz).dot(back)
