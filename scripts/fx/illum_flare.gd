class_name IllumFlare
extends Node3D




























enum Kind{HAND, SHELL}



const SPEC: = [
	{"apex": 46.0, "rise": 1.9, "burn": 30.0, "sink": 1.05, "lit_r": 44.0, "glow": 1.0}, 
	{"apex": 72.0, "rise": 0.0, "burn": 48.0, "sink": 1.2, "lit_r": 62.0, "glow": 1.35}, 
]


const POOL_SPREAD: = 1.15


const GROUND_LIGHT: = 0.55
const FALLOFF: = 0.8
const COLOR: = Color(1.0, 0.91, 0.76)

const LIT_FROM: = 0.35

const MAX_LIVE: = 8
const MAX_SHADOWED: = 3

const SWAY: = 1.6
const SWAY_S: = 4.2

const DIE_S: = 2.2

static var enabled: bool = not UserArgs.args.has("--noflares")

static var live: Array[IllumFlare] = []

static var fired: = [0, 0]
static var tick_usec: = 0

static var _glow_mat: StandardMaterial3D = null
static var _halo_mat: StandardMaterial3D = null
static var _quad: QuadMesh = null

var kind: = Kind.HAND
var team: = -1
var from: = Vector3.ZERO
var at: = Vector3.ZERO
var _t: = 0.0
var _burn_t: = -1.0
var _pos: = Vector3.ZERO
var _drift: = Vector3.ZERO
var _phase: = 0.0
var _light: SpotLight3D = null
var _glow: MeshInstance3D = null
var _trail: SmokeRibbon = null
var _smoke: SmokeRibbon = null
var _game: Node = null
var _out: = false


static func _shared() -> void :
	if _glow_mat != null:
		return
	var g: = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.08, 0.25, 0.6, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1.0, 0.99, 0.96, 0.95), 
		Color(1.0, 0.95, 0.84, 0.4), Color(1.0, 0.9, 0.74, 0.08), Color(1, 0.86, 0.7, 0)])
	var tex: = GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 64
	tex.height = 64

	_glow_mat = _billboard(tex, Color(16.0, 15.6, 14.4, 1.0))
	_halo_mat = _billboard(tex, Color(2.4, 2.25, 1.9, 0.5))
	_quad = QuadMesh.new()
	_quad.size = Vector2.ONE


static func _billboard(tex: Texture2D, col: Color) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.disable_fog = true
	m.albedo_texture = tex
	m.albedo_color = col
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	return m


static func prewarm_resources() -> void :
	_shared()




static func launch(g: Node, hand: Vector3, over: Vector3, side: int) -> IllumFlare:
	return _make(g, Kind.HAND, hand, over, side)




static func burst(g: Node, over: Vector3, side: int) -> IllumFlare:
	return _make(g, Kind.SHELL, over, over, side)


static func _make(g: Node, k: int, a: Vector3, b: Vector3, side: int) -> IllumFlare:
	if not enabled or g == null:
		return null
	_shared()
	while live.size() >= MAX_LIVE:
		var old: IllumFlare = live.pop_front()
		if is_instance_valid(old):
			old._put_out()
	var f: = IllumFlare.new()
	f.name = "IllumFlare"
	f.kind = k
	f.team = side
	f.from = a
	f.at = Vector3(b.x, 0.0, b.z)
	f._game = g
	f._phase = randf() * TAU
	g.add_child(f)
	live.append(f)
	fired[k] += 1
	return f




func lights(p: Vector3) -> bool:
	return light_on(p) > 0.0



func light_on(p: Vector3) -> float:
	if _burn_t < 0.0 or _out:
		return 0.0
	var b: = _brightness()
	if b < LIT_FROM:
		return 0.0
	var r: float = float(SPEC[kind].lit_r)
	var d: = Vector2(p.x - _pos.x, p.z - _pos.z).length()
	if d > r:
		return 0.0
	return b * (1.0 - smoothstep(r * 0.7, r, d))



func position_now() -> Vector3:
	return _pos


func burning() -> bool:
	return _burn_t >= 0.0 and not _out


func _ready() -> void :
	top_level = true
	_pos = from
	var spec: Dictionary = SPEC[kind]
	var d: = Weather.dir()
	_drift = Vector3(d.x, 0.0, d.y) * (0.6 + 1.4 * Weather.strength)
	if float(spec.rise) <= 0.0:
		_pos = Vector3(at.x, float(spec.apex), at.z)
		_ignite()
	else:
		_trail = SmokeRibbon.make(_game, SmokeRibbon.Kind.LAUNCH, 0.18, 0.55, 2.6, 7.0)
		_trail.add(_pos, 1.0)
		var lr = _game.get("audio") if _game != null else null
		if lr != null:
			lr.play("flares", _pos, 1.35, -9.0)


func _exit_tree() -> void :
	live.erase(self)
	NightSight.flares.erase(self)


func _ignite() -> void :
	_burn_t = 0.0
	NightSight.flares.append(self)
	_light = SpotLight3D.new()
	_light.light_color = COLOR
	_light.light_energy = 0.0
	_light.spot_attenuation = FALLOFF
	_light.spot_angle_attenuation = 2.4
	_light.light_specular = 0.35
	_light.shadow_enabled = _shadow_ok()
	_light.shadow_blur = 1.6
	_light.shadow_bias = 0.08
	_light.shadow_normal_bias = 1.4

	_light.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	_light.top_level = true
	add_child(_light)
	_glow = MeshInstance3D.new()
	_glow.mesh = _quad
	_glow.material_override = _glow_mat
	_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_glow.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_glow.top_level = true
	var halo: = MeshInstance3D.new()
	halo.mesh = _quad
	halo.material_override = _halo_mat
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	halo.scale = Vector3.ONE * 4.5
	_glow.add_child(halo)
	add_child(_glow)
	_smoke = SmokeRibbon.make(_game, SmokeRibbon.Kind.FLARE, 0.35, 0.9, 6.0, 14.0)
	_smoke.add(_pos, 0.8)
	if _trail != null and is_instance_valid(_trail):
		_trail.close()
	var lr = _game.get("audio") if _game != null else null
	if lr != null:
		lr.play("flares", _pos, 0.8, -6.0)



func _shadow_ok() -> bool:
	if _game == null:
		return false
	var q = _game.get("quality")
	if q == null or not q.flash_shadow():
		return false
	var n: = 0
	for f in live:
		if f != self and is_instance_valid(f) and f._light != null and f._light.shadow_enabled:
			n += 1
	return n < MAX_SHADOWED



func _brightness() -> float:
	if _burn_t < 0.0:
		return 0.0
	var burn: float = float(SPEC[kind].burn)
	var up: = smoothstep(0.0, 0.6, _burn_t)
	var down: = 1.0 - smoothstep(burn - DIE_S, burn, _burn_t)
	return up * down


func _put_out() -> void :
	if _out:
		return
	_out = true
	NightSight.flares.erase(self)
	live.erase(self)
	if _trail != null and is_instance_valid(_trail) and _trail.open:
		_trail.close()
	if _smoke != null and is_instance_valid(_smoke) and _smoke.open:
		_smoke.close()
	queue_free()


func _process(delta: float) -> void :
	if Game.prof_statics:
		var t0: = Time.get_ticks_usec()
		_step(delta)
		tick_usec += Time.get_ticks_usec() - t0
		return
	_step(delta)


func _step(delta: float) -> void :
	if _out:
		return
	_t += delta
	var spec: Dictionary = SPEC[kind]
	if _burn_t < 0.0:


		var u: = clampf(_t / float(spec.rise), 0.0, 1.0)
		var e: = 1.0 - (1.0 - u) * (1.0 - u)
		var top: = Vector3(at.x, float(spec.apex), at.z)
		_pos = from.lerp(top, e)
		_pos.y = lerpf(from.y, float(spec.apex), 1.0 - pow(1.0 - u, 2.6))
		if _trail != null and is_instance_valid(_trail):
			_trail.add(_pos, 1.0)
			_trail.head(_pos)
		if u >= 1.0:
			_ignite()
		return
	_burn_t += delta
	var burn: float = float(spec.burn)
	if _burn_t >= burn:
		_put_out()
		return

	_pos.y = maxf(6.0, _pos.y - float(spec.sink) * delta)
	_pos += _drift * delta
	var sw: = sin(_t * TAU / SWAY_S + _phase)
	var sway: = Vector3(sw, 0.0, cos(_t * TAU / (SWAY_S * 1.37) + _phase) * 0.6) * SWAY
	var p: = _pos + sway
	var b: = _brightness()
	var fl: = 0.86 + 0.08 * sin(_t * 41.0 + _phase) + 0.06 * sin(_t * 17.3)
	if _glow != null:
		_glow.global_position = p
		_glow.scale = Vector3.ONE * (1.6 + 1.6 * b) * fl * float(spec.glow)
		_glow.visible = b > 0.02
	if _smoke != null and is_instance_valid(_smoke) and _smoke.open:
		_smoke.add(p + Vector3.UP * 0.6, 0.55 * b)
		_smoke.head(p + Vector3.UP * 0.6)
	if _light != null:
		_aim_light(p, b * fl, float(spec.lit_r))




func _aim_light(p: Vector3, b: float, lit_r: float) -> void :
	var h: = maxf(p.y, 4.0)
	var r: = lit_r * POOL_SPREAD
	_light.global_position = p
	_light.spot_range = sqrt(h * h + r * r) + 12.0
	_light.spot_angle = clampf(rad_to_deg(atan(r / h)), 10.0, 85.0)
	_light.light_energy = GROUND_LIGHT * pow(h, FALLOFF) * b
	_light.visible = b > 0.01
