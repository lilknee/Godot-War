class_name HeliFlares
extends Node3D





























const COUNT: = 8
const GAP: = 0.085



const DISPENSER: = Vector3(0.78, 1.85, 5.4)


const EJECT: = Vector3(0.78, -0.52, 0.34)
const EJECT_V: = 18.0
const EJECT_SPREAD: = 0.22


const DRAG: = 0.85
const GRAV: = 9.81
const TERMINAL: = 12.0

const BURN: = 4.2


const HEAT: = 6.0


static var live: Array[HeliFlares] = []

static var salvos_fired: = 0

static var _glow_mat: StandardMaterial3D = null
static var _halo_mat: StandardMaterial3D = null
static var _quad: QuadMesh = null

var aircraft: Vehicle = null
var team: = -1
var salvo_seed: = 0
var _t: = 0.0
var _emitted: = 0
var _pos: = PackedVector3Array()

var _prev: = PackedVector3Array()
var _vel: = PackedVector3Array()
var _born: = PackedFloat32Array()
var _glows: Array[MeshInstance3D] = []
var _ribbons: Array[SmokeRibbon] = []
var _light: OmniLight3D = null
var _rng: = RandomNumberGenerator.new()
var _game: Node = null


static func prewarm_resources() -> void :
	_shared()


static func _shared() -> void :
	if _glow_mat != null:
		return
	var g: = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.1, 0.28, 0.6, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1.0, 0.96, 0.88, 0.95), 
		Color(1.0, 0.72, 0.45, 0.38), Color(1.0, 0.45, 0.25, 0.08), Color(1, 0.4, 0.2, 0)])
	var tex: = GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 64
	tex.height = 64


	_glow_mat = _billboard(tex, Color(11.0, 10.2, 9.0, 1.0))
	_halo_mat = _billboard(tex, Color(2.4, 1.6, 1.05, 0.6))
	_quad = QuadMesh.new()
	_quad.size = Vector2.ONE


static func _billboard(tex: Texture2D, col: Color) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.no_depth_test = false
	m.disable_fog = true
	m.albedo_texture = tex
	m.albedo_color = col
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	return m




static func fire(g: Node, hind: Vehicle, s: int) -> HeliFlares:
	_shared()
	var f: = HeliFlares.new()
	f.aircraft = hind
	f.team = hind.team if hind != null else -1
	f.salvo_seed = s
	f._game = g
	f._rng.seed = s
	g.add_child(f)
	salvos_fired += 1
	return f


func _ready() -> void :
	live.append(self)
	top_level = true
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.9, 0.76)
	_light.light_energy = 0.0
	_light.omni_range = 34.0
	_light.omni_attenuation = 1.6
	_light.shadow_enabled = false
	add_child(_light)
	if aircraft != null and is_instance_valid(aircraft):
		global_position = aircraft.global_position

	if _game != null and "audio" in _game and _game.audio != null:
		_game.audio.play("flares", global_position)


func _exit_tree() -> void :
	live.erase(self)



func heat_of(i: int) -> float:
	if i >= _emitted:
		return 0.0
	var age: = _t - _born[i]
	if age < 0.0 or age > BURN:
		return 0.0
	return HEAT * smoothstep(0.0, 0.12, age) * (1.0 - smoothstep(BURN - 0.8, BURN, age))


func position_of(i: int) -> Vector3:
	return _pos[i] if i < _emitted else Vector3.INF


func velocity_of(i: int) -> Vector3:
	return _vel[i] if i < _emitted else Vector3.ZERO


func count() -> int:
	return _emitted




func hottest(eye: Vector3, look: Vector3, fov: float, reach: float) -> int:
	var best: = -1
	var best_h: = 0.0
	var cosf: = cos(fov)
	for i in _emitted:
		var h: = heat_of(i)
		if h <= 0.0:
			continue
		var d: = _pos[i] - eye
		var dl: = d.length()
		if dl > reach or dl < 0.5:
			continue
		if look.dot(d / dl) < cosf:
			continue

		var seen: = h / maxf(dl * dl, 25.0)
		if seen > best_h:
			best_h = seen
			best = i
	return best



func burning() -> bool:
	if _emitted < COUNT:
		return true
	for i in _emitted:
		if heat_of(i) > 0.0:
			return true
	return false





static var tick_usec: = 0


func _physics_process(delta: float) -> void :
	if Game.prof_statics:
		var t0: = Time.get_ticks_usec()
		_tick(delta)
		tick_usec += Time.get_ticks_usec() - t0
		return
	_tick(delta)


func _tick(delta: float) -> void :
	_t += delta



	while _emitted < COUNT and _t >= float(_emitted) * GAP:
		_emit(_emitted)
		_emitted += 1
	var centre: = Vector3.ZERO
	var lit: = 0.0
	for i in _emitted:
		var age: = _t - _born[i]
		var v: = _vel[i]

		v.x -= v.x * DRAG * delta
		v.z -= v.z * DRAG * delta
		v.y = move_toward(v.y, - TERMINAL, GRAV * delta)
		_vel[i] = v
		_prev[i] = _pos[i]
		_pos[i] += v * delta
		var h: = heat_of(i)
		if h > 0.0:
			if i < _ribbons.size() and is_instance_valid(_ribbons[i]):
				_ribbons[i].add(_pos[i], clampf(h / HEAT, 0.2, 1.0))
			centre += _pos[i] * h
			lit += h
		elif age > BURN and i < _ribbons.size() and is_instance_valid(_ribbons[i])\
		and _ribbons[i].open:
			_ribbons[i].close()
	if lit > 0.0:
		_light.global_position = centre / lit + Vector3.UP * 1.5
	var burn_share: = lit / (HEAT * float(COUNT))
	_light.light_energy = 9.0 * sqrt(clampf(burn_share * 2.0, 0.0, 1.0))\
	* (0.82 + 0.18 * sin(_t * 47.0) * sin(_t * 23.0))
	if _emitted >= COUNT and _t > float(COUNT) * GAP + BURN + 0.3:
		for r in _ribbons:
			if is_instance_valid(r) and r.open:
				r.close()
		queue_free()


func _process(_delta: float) -> void :
	if Game.prof_statics:
		var t0: = Time.get_ticks_usec()
		_draw_frame()
		tick_usec += Time.get_ticks_usec() - t0
		return
	_draw_frame()


func _draw_frame() -> void :


	var f: = Engine.get_physics_interpolation_fraction()
	for i in _glows.size():
		var gl: = _glows[i]
		var h: = heat_of(i)
		gl.visible = h > 0.0
		if not gl.visible:
			continue
		var at: = _prev[i].lerp(_pos[i], f)
		gl.global_position = at
		var k: = h / HEAT
		var fl: = 0.8 + 0.2 * sin(_t * 53.0 + float(i) * 1.7) * sin(_t * 31.0 + float(i))
		gl.scale = Vector3.ONE * (1.3 + 1.9 * k) * fl
		if i < _ribbons.size() and is_instance_valid(_ribbons[i]) and _ribbons[i].open:
			_ribbons[i].head(at)


func _emit(i: int) -> void :
	var side: = 1.0 if i % 2 == 0 else -1.0
	var src: = global_position
	var xf: = Transform3D(Basis.IDENTITY, src)
	var vel0: = Vector3.ZERO
	if aircraft != null and is_instance_valid(aircraft):
		xf = aircraft.global_transform
		if aircraft.heli != null:
			vel0 = aircraft.heli.velocity()
	var at: Vector3 = xf * Vector3(DISPENSER.x * side, DISPENSER.y, DISPENSER.z)
	var out: = xf.basis * Vector3(EJECT.x * side, EJECT.y, EJECT.z)
	out = out.normalized()
	out += Vector3(_rng.randf_range(-1.0, 1.0), _rng.randf_range(-1.0, 1.0), 
		_rng.randf_range(-1.0, 1.0)) * EJECT_SPREAD
	var v: = vel0 + out.normalized() * EJECT_V * _rng.randf_range(0.85, 1.15)
	_pos.append(at)
	_prev.append(at)
	_vel.append(v)
	_born.append(_t)

	var gl: = MeshInstance3D.new()
	gl.mesh = _quad
	gl.material_override = _glow_mat
	gl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gl.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	gl.top_level = true
	var halo: = MeshInstance3D.new()
	halo.mesh = _quad
	halo.material_override = _halo_mat
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	halo.scale = Vector3.ONE * 3.2
	gl.add_child(halo)
	add_child(gl)
	gl.global_position = at
	_glows.append(gl)
	var parent: Node = _game if _game != null else get_parent()
	var r: = SmokeRibbon.make(parent, SmokeRibbon.Kind.FLARE, 0.55, 0.85, 3.2, 9.0)
	r.add(at, 1.0)
	_ribbons.append(r)
