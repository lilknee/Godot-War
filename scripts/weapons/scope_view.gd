class_name ScopeView
extends Node













































































const LAYER: = 35
const SHADER: = "res://shaders/thermal_scope.gdshader"
const HEAT_SHADER: = "res://shaders/thermal_heat.gdshader"

const RASTER_H: = 576


const MAGS: = [4.0, 8.0, 16.0]
const FOV_1X: = 44.0
const FAR: = 900.0

const REACH: = 650.0


const LOOK: = 0.0024
const SWIPE: = 0.01
const PITCH_MIN: = -0.9
const PITCH_MAX: = 0.5

const SWAY: = 0.003

const BREATH: = 4.0
const BREATH_BACK: = 2.5




const KICK_PITCH: = 0.014
const KICK_BACK: = 6.0

const KICK_JUMP: = 0.03

const STRIKE_EYES: = preload("res://scripts/logistics/strike_eyes.gd")

const BOLT_AT: = 0.75
const BOLT_LEN: = 0.7
const RANGE_EVERY: = 0.08
const REVEAL_EVERY: = 0.2


const SEE: = 420.0


const CUT_ZOOM: = 30.0

const RETICLE: = Color(0.96, 0.12, 0.08, 0.94)

const BALLISTICS: = preload("res://scripts/weapons/sniper_ballistics.gd")

const MIL_SCALE: = 10


const CALL_HOLD: = 4.5
const WIND_EVERY: = 0.5

const TRACE_MAX: = 2.0





const STRIKE_HOLD: = 0.2
const TRACE_TAIL: = 0.07

const RING_R: = 1.02




const RL_OFF: = 0.1
const RL_OUT: = 0.2
const RL_IN: = 0.32
const RL_HOME: = 0.62
const RL_BOLT: = 0.8
const RL_ON: = 0.88


const RL_RING: = 0.6
const RL_SWING: = Vector2(0.055, 0.085)
const RL_CANT: = 0.075
const RL_DIP: = 0.01

const EJECT: = 0.38
const GLINT: = 0.5


static var current = null



const GHILLIE: = preload("res://scripts/units/ghillie_suit.gd")
const PATH: = "res://scripts/weapons/scope_view.gd"

var game: Node = null

var team = null
var sniper: Soldier = null

var _cam_vp: SubViewport = null
var _cam: Camera3D = null
var _attrs: CameraAttributesPractical = null
var _view: CanvasLayer = null
var _screen: TextureRect = null
var _osd: Control = null
var _mat: ShaderMaterial = null
var _listener: AudioListener3D = null
var _raster: = Vector2i(1024, RASTER_H)
var _font: Font = null

var _yaw: = 0.0
var _pitch: = 0.0
var _mag_i: = 1
var _fov: = 0.0
var _t: = 0.0
var _kick: = 0.0
var _kick_p: = 0.0
var _blast: = 0.0
var _shot_t: = -100.0
var _want_fire: = 0.0
var _breath: = BREATH
var _holding: = false
var _range: = 120.0
var _focus: = 120.0
var _range_t: = 0.0
var _reveal_t: = 0.0
var _shown: Array = []
var _net_t: = 0.0
var _mouse0: int = Input.MOUSE_MODE_VISIBLE
var _had_3d_off: = false
var _ui_was: = true
var _zoom0: = -1.0
var _mark_layers: = -1
var _heat: ShaderMaterial = null
var _suit_heat: ShaderMaterial = null
var _heat_t: = 0.0

var _zero: = 100.0
var _lased: = -1.0

var _call: = ""
var _call_t: = -100.0
var _wind_call: = ""
var _wind_t: = 0.0


var _trace_o: = Vector3.ZERO
var _trace_d: = Vector3.FORWARD
var _trace_w: = Vector3.ZERO
var _trace_t: = -1.0
var _shot_aim: = Vector3.ZERO


var _strike_at: = Vector3.INF
var _strike_t: = -1.0
var _land_t: = 0.0




var _rl_total: = 0.0
var _rl_p: = -1.0
var _rl_beat: = 0
var _ammo_was: = -1
var _spent_t: = {}
var _home_t: = -1.0




static func open(g: Node, t) -> bool:
	if g == null or t == null or not is_instance_valid(t) or not t.can_scope():
		return false
	if FpvPilot.current != null:
		return false
	if current != null and is_instance_valid(current):
		if current.team == t:
			return true
		current.close()
	var sv = load(PATH).new()
	sv.name = "ScopeView"
	sv.game = g
	sv.team = t
	sv.sniper = t.sniper
	g.add_child(sv)
	if not sv._take():
		sv.queue_free()
		return false
	current = sv
	return true


static func active() -> bool:
	return current != null and is_instance_valid(current)


func _take() -> bool:
	if Net.puppet():
		if game.command == null or not game.command.scope_net(0, Vector3.INF):
			return false
	elif not team.scope_on():
		return false
	var f: = - sniper.global_transform.basis.z
	if sniper.desired_facing.length_squared() > 0.01:
		f = sniper.desired_facing


	var w = team.get("watch")
	if w is Vector3 and (w as Vector3).length_squared() > 0.01:
		f = w
	_yaw = atan2(f.x, f.z)
	_pitch = 0.0

	_zero = clampf(float(team.get("scope_zero")) if team.get("scope_zero") != null else 100.0, 
		BALLISTICS.ZERO_MIN, BALLISTICS.ZERO_MAX)
	_build()
	return true



func close() -> void :
	if Net.puppet():
		if game != null and game.command != null:
			game.command.scope_net(3, Vector3.INF)
	elif team != null and is_instance_valid(team):
		team.scope_off()
	_drop()
	if current == self:
		current = null
	queue_free()


func _exit_tree() -> void :
	if _view != null:
		_drop()
	if current == self:
		current = null




func _build() -> void :
	var root: = get_viewport()
	var vs: = root.get_visible_rect().size
	_raster = Vector2i(int(round(float(RASTER_H) * vs.x / maxf(vs.y, 1.0))), RASTER_H)
	_cam_vp = SubViewport.new()
	_cam_vp.name = "ScopeCamera"
	_cam_vp.size = _raster
	_cam_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_cam_vp)
	_cam = Camera3D.new()
	_cam.near = 0.2
	_cam.far = FAR
	_cam.cull_mask = Game._surface_cull_mask()
	_cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_cam.environment = _cold()
	_attrs = CameraAttributesPractical.new()
	_attrs.dof_blur_far_enabled = true
	_attrs.dof_blur_near_enabled = true
	_attrs.dof_blur_amount = 0.14
	_cam.attributes = _attrs
	_cam_vp.add_child(_cam)
	_cam.make_current()
	_fov = FOV_1X / float(MAGS[_mag_i])
	_cam.fov = _fov


	RenderingServer.camera_attributes_set_dof_blur_bokeh_shape(
		RenderingServer.DOF_BOKEH_CIRCLE)
	RenderingServer.camera_attributes_set_dof_blur_quality(
		RenderingServer.DOF_BLUR_QUALITY_MEDIUM, true)

	_view = CanvasLayer.new()
	_view.layer = LAYER
	add_child(_view)
	_screen = TextureRect.new()
	_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	_screen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_screen.stretch_mode = TextureRect.STRETCH_SCALE
	_screen.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.texture = _cam_vp.get_texture()
	_mat = ShaderMaterial.new()
	_mat.shader = load(SHADER)
	_mat.set_shader_parameter("raster", Vector2(_raster))
	_screen.material = _mat
	_view.add_child(_screen)
	_osd = Control.new()
	_osd.set_anchors_preset(Control.PRESET_FULL_RECT)
	_osd.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_osd.draw.connect(_draw_osd)
	_view.add_child(_osd)
	_font = MenuStyle.font(600, 12, 0.1)


	_had_3d_off = root.disable_3d
	root.disable_3d = true

	if game.hud != null:
		_ui_was = bool(game.hud.get("ui_on"))
		game.hud.set("ui_on", false)


	var marks = game.command.get("_marks") if game.command != null else null
	if marks is MeshInstance3D:
		_mark_layers = (marks as MeshInstance3D).layers
		(marks as MeshInstance3D).layers = TunnelNet.LAYER
		var ghost = game.command.get("_ghost")
		if ghost is MeshInstance3D:
			(ghost as MeshInstance3D).layers = TunnelNet.LAYER
	var uc = game.get("_unit_cam")
	if uc != null and is_instance_valid(uc):
		uc.stop()
	if game.view_below:
		game.set_view_below(false)
	_zoom0 = game.camera_zoom()
	if _zoom0 > CUT_ZOOM:
		game.set_showcase_view(CUT_ZOOM, float(game.get("_cam_yaw")))
	else:
		_zoom0 = -1.0
	sniper.set_view_hidden(true)

	_listener = AudioListener3D.new()
	_listener.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_listener)
	_listener.make_current()

	_heat = ShaderMaterial.new()
	_heat.shader = load(HEAT_SHADER)
	_suit_heat = ShaderMaterial.new()
	_suit_heat.shader = _heat.shader
	_suit_heat.set_shader_parameter("use_alpha", true)
	_suit_heat.set_shader_parameter("suit_heat", 0.55)
	var suit_tex: Texture2D = GHILLIE.alpha_texture(game)
	if suit_tex != null:
		_suit_heat.set_shader_parameter("alpha_tex", suit_tex)
	Soldier.thermal_mat = _heat
	Soldier.thermal_suit_mat = _suit_heat
	_heat_all()
	_mouse0 = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED





func _cold() -> Environment:
	var base: Environment = null
	var w: World3D = game.get_world_3d()
	if w != null:
		base = w.environment
	var env: Environment = base.duplicate() as Environment if base != null\
	else Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.035, 0.036, 0.04)
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.tonemap_exposure = 1.0
	env.tonemap_white = 1.0
	env.glow_enabled = false
	env.adjustment_enabled = false
	env.ssao_enabled = false
	env.ssr_enabled = false
	env.sdfgi_enabled = false
	env.volumetric_fog_enabled = false
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_density = 0.0016
	env.fog_light_color = Color(0.3, 0.3, 0.3)
	env.fog_sky_affect = 0.0
	return env


func _drop() -> void :
	if _view == null:
		return
	var root: = get_viewport()
	if root != null:
		root.disable_3d = _had_3d_off
	if game != null:
		if game.hud != null:
			game.hud.set("ui_on", _ui_was)
		var marks = game.command.get("_marks") if game.command != null else null
		if marks is MeshInstance3D and _mark_layers >= 0:
			(marks as MeshInstance3D).layers = _mark_layers
			var ghost = game.command.get("_ghost")
			if ghost is MeshInstance3D:
				(ghost as MeshInstance3D).layers = _mark_layers
		var ear = game.get("_listener")
		if ear is AudioListener3D and is_instance_valid(ear):
			(ear as AudioListener3D).make_current()
		if _zoom0 > 0.0:
			game.set_showcase_view(_zoom0, float(game.get("_cam_yaw")))
	if sniper != null and is_instance_valid(sniper):
		sniper.set_view_hidden(false)
	RenderingServer.camera_attributes_set_dof_blur_bokeh_shape(
		RenderingServer.DOF_BOKEH_HEXAGON)
	RenderingServer.camera_attributes_set_dof_blur_quality(
		RenderingServer.DOF_BLUR_QUALITY_LOW, false)
	Soldier.thermal_mat = null
	Soldier.thermal_suit_mat = null
	_heat_all()
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = _mouse0
	for n in [_view, _cam_vp, _listener]:
		if n != null and is_instance_valid(n):
			n.queue_free()
	_view = null
	_cam_vp = null
	_cam = null
	_screen = null
	_osd = null
	_listener = null



func _heat_all() -> void :
	if game == null:
		return
	for list in [game.soldiers, game.get("retired")]:
		if list == null:
			continue
		for s in list:
			if is_instance_valid(s) and s is Soldier:
				(s as Soldier)._apply_overlay()




func _process(delta: float) -> void :
	if _view == null:
		return
	if get_tree().paused:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = _mouse0
		return
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and DisplayServer.window_is_focused():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if sniper == null or not is_instance_valid(sniper) or sniper.dead or sniper.downed\
	or team == null or not is_instance_valid(team)\
	or ( not Net.puppet() and not team.scoped):
		close()
		return
	_t += delta
	_breathe(delta)
	_kick = maxf(_kick - delta * 2.4, 0.0)
	_kick_p = _kick_p * exp( - KICK_BACK * delta)
	_blast = maxf(_blast - delta * 6.0, 0.0)
	var want_fov: float = FOV_1X / float(MAGS[_mag_i])
	_fov = lerpf(_fov, want_fov, 1.0 - exp(-12.0 * delta))
	var mag: = FOV_1X / _fov


	_reload_tick(delta)
	var off: = _off_glass()



	var sw: = SWAY * _sway_k() * (0.18 if _holding else (1.0 + maxf(0.0, - _breath) * 0.5))
	var sway: = Vector2(sin(_t * 1.17) * 0.8 + sin(_t * 2.9) * 0.2, 
		sin(_t * 0.83 + 1.3) * 0.7 + sin(_t * 7.3) * 0.12) * sw

	var since: = _t - _shot_t
	var bolt: = 0.0
	if since > BOLT_AT and since < BOLT_AT + BOLT_LEN:
		bolt = sin((since - BOLT_AT) / BOLT_LEN * PI)

	if _rl_p >= RL_BOLT and _rl_p < RL_ON + 0.06:
		bolt = maxf(bolt, sin(clampf((_rl_p - RL_BOLT) / (RL_ON + 0.06 - RL_BOLT), 0.0, 1.0) * PI))


	var work: = Vector2(sin(_t * 5.3) * 0.6 + sin(_t * 8.9) * 0.4, 
		sin(_t * 4.1 + 0.7) * 0.7 + sin(_t * 11.0) * 0.3) * 0.0016 * off
	var pitch: = clampf(_pitch + _kick_p + sway.y - bolt * 0.008 - off * RL_DIP + work.y, 
		PITCH_MIN, PITCH_MAX)
	var yaw: = _yaw + sway.x + bolt * 0.005 + work.x
	var cp: = cos(pitch)
	var fwd: = Vector3(sin(yaw) * cp, sin(pitch), cos(yaw) * cp)
	var eye: = _eye(fwd)
	var view: = Basis.looking_at(fwd, Vector3.UP)
	if off > 0.0:
		view = Basis(fwd.normalized(), off * RL_CANT + work.x * 6.0) * view
	_cam.global_transform = Transform3D(view, eye)
	_cam.fov = _fov * (1.0 - _kick * 0.03)
	_listener.global_position = eye
	game.look_at_ground(Vector3(eye.x, 0.0, eye.z))


	_range_t -= delta
	if _range_t <= 0.0:
		_range_t = RANGE_EVERY
		_range = _measure(eye, fwd)
	_focus = lerpf(_focus, _range, 1.0 - exp(-5.0 * delta))
	_attrs.dof_blur_near_distance = maxf(_focus * 0.7, 1.5)
	_attrs.dof_blur_near_transition = maxf(_focus * 0.18, 1.0)
	_attrs.dof_blur_far_distance = _focus * 1.12 + 3.0
	_attrs.dof_blur_far_transition = _focus * 0.45 + 6.0
	_attrs.dof_blur_amount = 0.1 + 0.012 * mag


	var at: = eye + fwd * _range
	_aim(at, delta)
	if _want_fire > 0.0:
		_want_fire -= delta
		_try_fire(at, eye, fwd)
	if _trace_t >= 0.0:
		_trace_t += delta
		if _trace_t > TRACE_MAX:
			_trace_t = -1.0
	if _strike_t >= 0.0:
		_strike_t += delta
		if _strike_t > STRIKE_HOLD:
			_strike_t = -1.0
	_wind_t -= delta
	if _wind_t <= 0.0:
		_wind_t = WIND_EVERY
		_wind_call = _read_wind(fwd)
	_reveal(eye, fwd, delta)
	_heat_t -= delta
	if _heat_t <= 0.0:
		_heat_t = 0.5
		_heat_new()

	_mat.set_shader_parameter("kick", _kick)
	_mat.set_shader_parameter("kick_jump", KICK_JUMP)
	_mat.set_shader_parameter("blast", _blast)




	_mat.set_shader_parameter("eye_off", Vector2(sway.x * 1.6 + _kick * 0.01, 
		- sway.y * 1.6 + _kick * 0.045) + RL_SWING * off)
	_mat.set_shader_parameter("ring_r", lerpf(RING_R, RL_RING, off))
	_mat.set_shader_parameter("time_s", _t)
	_osd.queue_redraw()




func _breathe(delta: float) -> void :
	var want: = Input.is_key_pressed(KEY_SHIFT)
	if want and _breath > 0.0:
		_holding = true
		_breath -= delta
	else:
		_holding = false
		if _breath <= 0.0 and want:
			_breath -= delta
		_breath = minf(_breath + delta * BREATH / BREATH_BACK, BREATH)






func _reload_tick(delta: float) -> void :
	if sniper.reloading:
		var left: = maxf(sniper._reload_t, 0.0)
		if _rl_total <= 0.0:
			_rl_beat = 0
		_rl_total = maxf(_rl_total, maxf(left, 0.1))
		_rl_p = clampf(1.0 - left / _rl_total, 0.0, 1.0)
		if _rl_p >= RL_HOME and (_rl_beat & 1) == 0:
			_rl_beat |= 1
			_hear("mag_slap", 0.86)
			_kick = maxf(_kick, 0.22)
		if _rl_p >= RL_BOLT and (_rl_beat & 2) == 0:
			_rl_beat |= 2
			_hear("rack", 0.74)
	else:
		if _rl_total > 0.0 and sniper.ammo > 0:
			_home_t = 0.0
		_rl_total = 0.0
		_rl_p = -1.0
	if _home_t >= 0.0:
		_home_t += delta
		if _home_t > GLINT:
			_home_t = -1.0
	var a: int = sniper.ammo
	if _ammo_was >= 0 and a < _ammo_was and not sniper.reloading:
		for i in range(a, _ammo_was):
			_spent_t[i] = 0.0
	_ammo_was = a
	for k in _spent_t.keys():
		_spent_t[k] = float(_spent_t[k]) + delta
		if float(_spent_t[k]) > EJECT:
			_spent_t.erase(k)




func _off_glass() -> float:
	if _rl_p < 0.0:
		return 0.0
	return smoothstep(0.0, RL_OFF, _rl_p) * (1.0 - smoothstep(RL_ON, 1.0, _rl_p))



func _hear(stem: String, pitch: float) -> void :
	var au = game.get("audio") if game != null else null
	if au != null and _listener != null:
		au.play(stem, _listener.global_position, pitch, 1.5)




func _sway_k() -> float:
	if sniper.prone != null and sniper.prone.lying():
		return 0.35
	var b = sniper.brain
	if b != null and is_instance_valid(b) and b.cp != null:
		return 0.5
	return lerpf(1.0, 0.65, clampf(sniper.crouch_amount, 0.0, 1.0))



func _eye(fwd: Vector3) -> Vector3:
	var e: = sniper.eye_position()
	var space: = sniper.get_world_3d().direct_space_state
	var q: = PhysicsRayQueryParameters3D.create(e, e + fwd * 0.4, Soldier.LAYER_WORLD, 
		[sniper.get_rid()])
	var hit: = space.intersect_ray(q)
	if not hit.is_empty():
		return e + fwd * maxf(e.distance_to(hit.position) - 0.08, 0.0)
	return e + fwd * 0.4



func _measure(eye: Vector3, fwd: Vector3) -> float:
	var space: = sniper.get_world_3d().direct_space_state
	var q: = PhysicsRayQueryParameters3D.create(eye, eye + fwd * FAR, 
		Soldier.LAYER_WORLD | Soldier.LAYER_SOLDIER, [sniper.get_rid()])
	q.collide_with_areas = false
	var hit: = space.intersect_ray(q)
	if hit.is_empty():
		return FAR
	return eye.distance_to(hit.position)


func _aim(at: Vector3, delta: float) -> void :
	if Net.puppet():
		_net_t -= delta
		if _net_t <= 0.0:
			_net_t = 0.12
			game.command.scope_net(1, at)
		return
	team.scope_aim(at, delta)


func _try_fire(at: Vector3, eye: Vector3, fwd: Vector3) -> void :
	if Net.puppet():


		if _t - _shot_t < sniper.cls.fire_interval:
			return
		_want_fire = 0.0
		if game.command.scope_net(2, at, _zero):
			_fired(at, eye, fwd)
		return
	if team.scope_fire(at, REACH, _zero):
		_want_fire = 0.0
		_fired(at, eye, fwd)




func _fired(at: Vector3, eye: Vector3, fwd: Vector3) -> void :
	_kick = 1.0
	_kick_p += KICK_PITCH * (0.6 if sniper.prone != null and sniper.prone.lying() else 1.0)
	_blast = 1.0
	_shot_t = _t
	_trace_o = eye
	_trace_d = BALLISTICS.raise(fwd, BALLISTICS.zero_angle(_zero))
	_trace_w = BALLISTICS.wind_now()
	_trace_t = 0.0
	_shot_aim = at
	_call = ""





static func sees(at: Vector3) -> bool:
	var sv = current
	if sv == null or not is_instance_valid(sv) or sv._cam == null:
		return false
	return (sv._cam as Camera3D).is_position_in_frustum(at)







static func behind(s) -> bool:
	var sv = current
	if s == null or sv == null or not is_instance_valid(sv) or sv._cam == null:
		return false
	if s == sv.sniper:
		return true
	var t = sv.team
	return t != null and is_instance_valid(t) and s == t.spotter





static func reloads_here(s) -> bool:
	var sv = current
	return s != null and sv != null and is_instance_valid(sv) and sv._view != null\
	and s == sv.sniper





static func round_landed(s: Soldier, at: Vector3, hit: bool) -> void :
	var sv = current
	if sv == null or not is_instance_valid(sv) or sv.sniper != s or sv._view == null:
		return
	sv._landed(at, hit)




func _landed(at: Vector3, hit: bool) -> void :
	_land_t = maxf(_trace_t, 0.0)
	var fl: Dictionary = BALLISTICS.flight_of(sniper)
	if not fl.is_empty():
		_land_t = float(fl.t)
	_trace_t = -1.0
	_strike_at = at
	_strike_t = 0.0
	_call_t = _t
	if hit:
		_call = "HIT"
		return
	var line: = _shot_aim - _trace_o
	var r: = line.length()
	if r < 2.0:
		_call = "MISS"
		return
	var crossed: Vector3 = BALLISTICS.at_time(_trace_o, _trace_d, _trace_w, BALLISTICS.tof(r))
	var f: = Vector3(line.x, 0.0, line.z).normalized()
	var right: = f.cross(Vector3.UP).normalized()
	var off: = crossed - _shot_aim
	var v: = off.y / r * 1000.0
	var h: = off.dot(right) / r * 1000.0
	var parts: = PackedStringArray(["MISS"])


	if (at - _trace_o).length() < r - 3.0:
		parts.append("STRUCK SHORT")
		_call = "  ·  ".join(parts)
		return
	if v <= -0.1:
		parts.append("LOW %.1f" % - v)
	elif v >= 0.1:
		parts.append("HIGH %.1f" % v)
	if h <= -0.1:
		parts.append("LEFT %.1f" % - h)
	elif h >= 0.1:
		parts.append("RIGHT %.1f" % h)
	_call = "  ·  ".join(parts)




func _read_wind(fwd: Vector3) -> String:
	var w: Vector3 = BALLISTICS.wind_now()
	var f: = Vector3(fwd.x, 0.0, fwd.z).normalized()
	var right: = f.cross(Vector3.UP).normalized()
	var across: = w.dot(right)
	if absf(across) < 0.4:
		return "NO WIND ACROSS"
	var r: = _lased if _lased > 0.0 else _zero
	var hold: = absf(across) * BALLISTICS.lag(r) / r * 1000.0

	return "WIND %d M/S FROM THE %s  ·  HOLD %.1f %s" % [int(round(absf(across))), 
		"LEFT" if across > 0.0 else "RIGHT", hold, "LEFT" if across > 0.0 else "RIGHT"]



func _lase() -> void :
	if _range >= FAR - 1.0:
		_lased = -1.0
		return
	_lased = _range
	_zero = clampf(round(_range), BALLISTICS.ZERO_MIN, BALLISTICS.ZERO_MAX)
	_wind_t = 0.0
	_keep_zero()



func _keep_zero() -> void :
	if team != null and is_instance_valid(team):
		team.set("scope_zero", _zero)






func _reveal(eye: Vector3, fwd: Vector3, delta: float) -> void :
	_reveal_t -= delta
	if _reveal_t <= 0.0:
		_reveal_t = REVEAL_EVERY
		_shown.clear()
		var cone: = cos(deg_to_rad(_fov * 0.9))
		var space: = sniper.get_world_3d().direct_space_state
		for s in game.soldiers:
			if not is_instance_valid(s) or s.team == sniper.team or s.dead or s.stowed():
				continue
			var to: Vector3 = s.global_position + Vector3.UP * 1.2 - eye
			var d: = to.length()
			if d > SEE or d < 1.0 or fwd.dot(to / d) < cone:
				continue
			if s.concealed and d > s.spot_r * 2.0:
				continue


			if BlackFog.on and BlackFog.sight_at(s.global_position) < BlackFog.KEEP_AT:
				continue



			if not BlackFog.on and not SoldierClass.old_recon_eyes and game.get("fog") != null\
			and not STRIKE_EYES.sees(game, sniper.team, s.global_position):
				continue
			var q: = PhysicsRayQueryParameters3D.create(eye, eye + to, Soldier.LAYER_WORLD)
			if not space.intersect_ray(q).is_empty():
				continue
			_shown.append(s)
	for s in _shown:
		if is_instance_valid(s):
			s.visible = true



func _heat_new() -> void :
	for s in game.soldiers:
		if is_instance_valid(s) and not s.thermal_on:
			s._apply_overlay()




func _input(e: InputEvent) -> void :
	if _view == null or get_tree().paused:
		return
	var mag: = FOV_1X / maxf(_fov, 0.01)
	var k: = 1.0 / pow(mag, 0.85)
	if e is InputEventMouseMotion:
		var r: Vector2 = (e as InputEventMouseMotion).relative.limit_length(260.0)
		_yaw = wrapf(_yaw - r.x * LOOK * k, - PI, PI)
		_pitch = clampf(_pitch - r.y * LOOK * k, PITCH_MIN, PITCH_MAX)
	elif e is InputEventPanGesture:
		var g: Vector2 = (e as InputEventPanGesture).delta
		_yaw = wrapf(_yaw - g.x * SWIPE * k, - PI, PI)
		_pitch = clampf(_pitch - g.y * SWIPE * k, PITCH_MIN, PITCH_MAX)
	elif e is InputEventMagnifyGesture:
		var f: = (e as InputEventMagnifyGesture).factor
		if f > 1.08:
			_mag_i = mini(_mag_i + 1, MAGS.size() - 1)
		elif f < 0.92:
			_mag_i = maxi(_mag_i - 1, 0)
	elif e is InputEventMouseButton:
		var b: = e as InputEventMouseButton
		if b.pressed:
			match b.button_index:
				MOUSE_BUTTON_LEFT:
					_want_fire = 0.5
				MOUSE_BUTTON_RIGHT:
					get_viewport().set_input_as_handled()
					close()
					return
				MOUSE_BUTTON_WHEEL_UP:
					_mag_i = mini(_mag_i + 1, MAGS.size() - 1)
				MOUSE_BUTTON_WHEEL_DOWN:
					_mag_i = maxi(_mag_i - 1, 0)
	elif e is InputEventKey:
		var key: = e as InputEventKey

		if key.keycode == KEY_F3 or key.alt_pressed or key.meta_pressed:
			return
		if key.pressed and not key.echo and key.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			close()
			return

		if key.pressed:
			match key.keycode:
				KEY_W, KEY_UP:
					_zero = minf(floorf(_zero / BALLISTICS.ZERO_STEP + 0.01) * BALLISTICS.ZERO_STEP
						+ BALLISTICS.ZERO_STEP, BALLISTICS.ZERO_MAX)
					_keep_zero()
				KEY_S, KEY_DOWN:
					_zero = maxf(ceilf(_zero / BALLISTICS.ZERO_STEP - 0.01) * BALLISTICS.ZERO_STEP
						- BALLISTICS.ZERO_STEP, BALLISTICS.ZERO_MIN)
					_keep_zero()
				KEY_R:
					if not key.echo:
						_lase()
	elif not (e is InputEventGesture):
		return

	get_viewport().set_input_as_handled()








func _draw_osd() -> void :
	var c: = _osd
	var sz: = c.size
	var m: = sz * 0.5
	var h: = sz.y
	var col: = RETICLE
	var glow: = Color(col, 0.16)
	var thin: = maxf(1.2, h / 760.0)
	var thick: = maxf(3.0, h / 210.0)

	var mil: = h * 0.001 / (2.0 * tan(deg_to_rad(_cam.fov if _cam != null else _fov) * 0.5))
	var gap: = maxf(h * 0.006, mil * 0.35)
	var inner: = mil * float(MIL_SCALE)
	var outer: = h * 0.62
	for d: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:

		c.draw_line(m + d * inner, m + d * outer, glow, thick * 2.6, true)
		c.draw_line(m + d * inner, m + d * outer, col, thick, true)
		c.draw_line(m + d * gap, m + d * inner, glow, thin * 3.0, true)
		c.draw_line(m + d * gap, m + d * inner, col, thin, true)
		var side: = Vector2( - d.y, d.x)
		for i in range(1, MIL_SCALE):
			var p: = m + d * mil * float(i)
			var tl: = h * (0.011 if i % 5 == 0 else 0.0065)
			c.draw_line(p - side * tl, p + side * tl, col, thin, true)

			if mil > 9.0:
				var q: = m + d * mil * (float(i) - 0.5)
				c.draw_line(q - side * tl * 0.5, q + side * tl * 0.5, col, thin, true)
	c.draw_circle(m, maxf(1.4, h / 620.0), col)
	_draw_trace(c, sz)
	if _font == null:
		return
	var fs: = int(clampf(h / 64.0, 11.0, 18.0))
	var ink: = Color(0.92, 0.92, 0.9, 0.62)

	var ty: = h * 0.075
	if _wind_call != "":
		c.draw_string(_font, Vector2(0.0, ty), _wind_call, HORIZONTAL_ALIGNMENT_CENTER, 
			sz.x, fs, Color(ink, 0.5))
	if _call != "" and _t - _call_t < CALL_HOLD:
		var fade: = clampf((CALL_HOLD - (_t - _call_t)) / 0.6, 0.0, 1.0)
		var hit: = _call == "HIT"
		c.draw_string(_font, Vector2(0.0, ty + fs * 1.9), _call, HORIZONTAL_ALIGNMENT_CENTER, 
			sz.x, fs + 2, Color(Color(1.0, 0.86, 0.8) if hit else ink, ink.a * fade * (1.4 if hit else 1.0)))

	var y: = sz.y - h * 0.085
	var mag: float = MAGS[_mag_i]
	var words: = PackedStringArray(["%dx" % int(mag), "ZERO %d" % int(round(_zero))])
	if _lased > 0.0:
		words.append("%d M" % int(round(_lased)))
		var hold: float = BALLISTICS.hold_mils(_lased, _zero)
		if absf(hold) >= 0.1:
			words.append("HOLD %.1f %s" % [absf(hold), "OVER" if hold > 0.0 else "UNDER"])
	else:
		words.append("R  LASE")
	c.draw_string(_font, Vector2(0.0, y), "     ".join(words), HORIZONTAL_ALIGNMENT_CENTER, 
		sz.x, fs, ink)

	if sniper != null and is_instance_valid(sniper):
		_draw_mag(c, sz, y, fs, ink)
	if _holding or _breath < BREATH * 0.98:
		var bw: = h * 0.12
		var bx: = m.x - bw * 0.5
		var frac: = clampf(_breath / BREATH, 0.0, 1.0)
		c.draw_line(Vector2(bx, y + 8.0), Vector2(bx + bw, y + 8.0), Color(ink, 0.18), 2.0)
		c.draw_line(Vector2(bx, y + 8.0), Vector2(bx + bw * frac, y + 8.0), Color(ink, 0.55), 2.0)




const ROUND_SIDE: = [Vector2(0.5, 0.0), Vector2(0.5, -0.03), Vector2(0.41, -0.045), 
	Vector2(0.48, -0.07), Vector2(0.46, -0.6), Vector2(0.31, -0.67), Vector2(0.31, -0.74), 
	Vector2(0.29, -0.8), Vector2(0.24, -0.87), Vector2(0.16, -0.93), Vector2(0.07, -0.98), 
	Vector2(0.0, -1.0)]








func _draw_mag(c: Control, sz: Vector2, y: float, fs: int, ink: Color) -> void :
	var h: = sz.y
	var n: int = maxi(sniper.cls.mag_size, 1)
	var gh: = h * 0.04
	var gw: = gh * 0.21
	var gap: = gw * 1.05
	var row: = float(n) * gw + float(n - 1) * gap

	var right: = minf(sz.x * 0.5 + h * 0.66, sz.x - h * 0.07)
	var x0: = right - row
	var base: = y + fs * 0.22
	var reloading: = _rl_p >= 0.0
	var p: = _rl_p
	var glint: = 0.0
	if _home_t >= 0.0:
		glint = 1.0 - _home_t / GLINT
	for i in n:
		var cx: = x0 + gw * 0.5 + float(i) * (gw + gap)
		if reloading:
			if p < RL_OUT:

				var q: = p / RL_OUT
				_round(c, Vector2(cx, base + gh * 0.75 * q * q), gw, gh, 
					Color(ink, 0.24 * (1.0 - q)), false)
			elif p >= RL_IN:

				var stagger: = 0.035 * float(n - 1 - i)
				var q: = clampf((p - RL_IN - stagger) / maxf(RL_HOME - RL_IN - 0.035 * float(n - 1), 0.05), 
					0.0, 1.0)
				var e: = 1.0 - (1.0 - q) * (1.0 - q)
				var flash: = 0.0
				if p >= RL_HOME:
					flash = maxf(0.0, 1.0 - (p - RL_HOME) / 0.12)
				_round(c, Vector2(cx, base + gh * 0.85 * (1.0 - e)), gw, gh, 
					Color(ink, minf(0.82 * e + 0.18 * flash, 1.0)), true)
			continue
		var live: = i < sniper.ammo
		if live:
			_round(c, Vector2(cx, base), gw, gh, Color(ink, minf(0.8 + 0.2 * glint, 1.0)), true)
		else:
			_round(c, Vector2(cx, base), gw, gh, Color(ink, 0.2), false)

			if _spent_t.has(i):
				var q: = clampf(float(_spent_t[i]) / EJECT, 0.0, 1.0)
				_round(c, Vector2(cx, base - gh * 0.45 * (1.0 - (1.0 - q) * (1.0 - q))), gw, gh, 
					Color(ink, 0.8 * (1.0 - q)), true)


	var spare: int = (sniper.spare_mags - (1 if reloading and p >= RL_IN else 0))\
	* sniper.cls.mag_size
	var sfs: = maxi(fs - 1, 9)
	var tx: = "%d" % spare
	var tw: = _font.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, sfs).x
	c.draw_string(_font, Vector2(x0 - gw * 2.2 - tw, base), tx, HORIZONTAL_ALIGNMENT_LEFT, 
		-1, sfs, Color(ink, 0.36 if spare > 0 else 0.5))

	var word: = ""
	var shown: = 1.0
	if reloading:
		word = "RELOADING"
		shown = clampf(p / 0.1, 0.0, 1.0) * (1.0 - smoothstep(0.92, 1.0, p))
	elif sniper.dry():
		word = "NO AMMO"
	if word != "":
		var wfs: = maxi(fs - 2, 9)
		var ww: = _font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, wfs).x
		var wx: = right - ww
		var wy: = base - gh - wfs * 0.6

		var letters: = int(ceil(shown * float(word.length())))
		var typed: = word.substr(0, letters)
		c.draw_string(_font, Vector2(wx, wy), typed, HORIZONTAL_ALIGNMENT_LEFT, -1, wfs, 
			Color(ink, 0.62 * (shown if reloading else 1.0)))
	if reloading:
		var ly: = base + maxf(4.0, h * 0.006)
		var lw: = maxf(1.0, h / 760.0)
		c.draw_line(Vector2(x0, ly), Vector2(right, ly), Color(ink, 0.12), lw)
		c.draw_line(Vector2(x0, ly), Vector2(x0 + row * p, ly), Color(ink, 0.6), lw)




func _round(c: Control, at: Vector2, w: float, h: float, col: Color, filled: bool) -> void :
	if col.a <= 0.003:
		return
	var pts: = PackedVector2Array()
	for v: Vector2 in ROUND_SIDE:
		pts.append(at + Vector2(v.x * w, v.y * h))
	for i in range(ROUND_SIDE.size() - 2, -1, -1):
		var v: Vector2 = ROUND_SIDE[i]
		pts.append(at + Vector2( - v.x * w, v.y * h))
	if filled:
		c.draw_colored_polygon(pts, col)
	var ring: = pts.duplicate()
	ring.append(pts[0])
	c.draw_polyline(ring, col, 1.0, true)









func _draw_trace(c: Control, sz: Vector2) -> void :
	if _cam == null:
		return
	var p0: = Vector3.INF
	var p1: = Vector3.INF
	if _trace_t >= 0.0:
		var f: Dictionary = BALLISTICS.flight_of(sniper)
		if not f.is_empty():
			p1 = f.at
			p0 = BALLISTICS.at_time(f.o, f.d, f.w, maxf(float(f.t) - 0.035, 0.0))
		else:
			p1 = BALLISTICS.at_time(_trace_o, _trace_d, _trace_w, _trace_t)
			p0 = BALLISTICS.at_time(_trace_o, _trace_d, _trace_w, maxf(_trace_t - 0.035, 0.0))
	elif _strike_t >= 0.0 and _strike_t < TRACE_TAIL:
		p1 = _strike_at
		p0 = BALLISTICS.at_time(_trace_o, _trace_d, _trace_w, maxf(_land_t - 0.035, 0.0))

		if p0.distance_to(p1) > 40.0:
			p0 = p1 + (p0 - p1).normalized() * 40.0
	else:
		return


	var eye: = _cam.global_position
	if p1.distance_to(eye) < 25.0:
		return
	if p0.distance_to(eye) < 20.0:
		p0 = p1 + (p0 - p1).normalized() * maxf(p1.distance_to(eye) - 20.0, 0.5)
	if _cam.is_position_behind(p1) or _cam.is_position_behind(p0):
		return
	var k: = sz / Vector2(_raster)
	var lift: = Vector2(0.0, _kick * KICK_JUMP * sz.y)
	var a: = _cam.unproject_position(p0) * k + lift
	var b: = _cam.unproject_position(p1) * k + lift
	var hot: = Color(1.0, 0.97, 0.92, 0.85)
	c.draw_line(a, b, Color(hot, 0.22), maxf(5.0, sz.y / 150.0), true)
	c.draw_line(a, b, hot, maxf(1.6, sz.y / 520.0), true)
