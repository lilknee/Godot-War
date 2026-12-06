class_name NightLight
extends RefCounted





































const DAY_FROM: = 7.0
const DAY_TO: = 18.0
const NIGHT_FROM: = 21.0
const NIGHT_TO: = 4.0


const MOON_COLOR: = Color(0.58, 0.68, 1.0)
const MOON_ENERGY: = 0.11
const MOON_ELEV: = -44.0
const MOON_AZIM_OFF: = 105.0

const FILMIC_LIFT: = 1.7

const NIGHT_AMBIENT: = Color(0.26, 0.34, 0.58)
const NIGHT_AMBIENT_ENERGY: = 0.026
const NIGHT_FILL: = Color(0.45, 0.55, 0.95)
const NIGHT_FILL_ENERGY: = 0.02

const NIGHT_HAZE: = Color(0.03, 0.038, 0.062)

const NIGHT_SATURATION: = 0.62

const NIGHT_GLOW: = 0.7

const NIGHT_EXPOSURE: = 1.0

const DUSK_SUN: = Color(1.0, 0.74, 0.54)
const DUSK_ELEV: = -12.0
const DUSK_AMBIENT: = Color(0.5, 0.56, 0.74)
const DUSK_HAZE: = Color(0.4, 0.42, 0.5)


const NIGHT_FLAKE: = 0.16





const NIGHT_SMOKE: = 0.13


static var smoke_k: = 1.0

static var hour_now: = -1.0

static var dark_now: = 0.0


static var campaign_hour: = -1.0

static var _base: = {}
static var _flag: = -2.0



static func flag_hour() -> float:
	if _flag < -1.5:
		_flag = -1.0
		for a in UserArgs.args:
			if String(a).begins_with("--hour="):
				_flag = fmod(float(String(a).substr(7)) + 24.0, 24.0)
	return _flag



static func dark_of(h: float) -> float:
	if h < 0.0:
		return 0.0
	var x: = fmod(h + 24.0, 24.0)
	if x >= DAY_FROM and x <= DAY_TO:
		return 0.0
	if x >= NIGHT_FROM or x <= NIGHT_TO:
		return 1.0
	if x > DAY_TO:
		return (x - DAY_TO) / (NIGHT_FROM - DAY_TO)
	return 1.0 - (x - NIGHT_TO) / (DAY_FROM - NIGHT_TO)




static func twilight_of(h: float) -> float:
	var d: = dark_of(h)
	if d <= 0.0 or d >= 1.0:
		return 0.0
	return sin(d * PI)




static func hour_for(g) -> float:
	if g != null and g.get("campaign") != null:
		return campaign_hour

	if flag_hour() >= 0.0:
		return flag_hour()
	return float(preload("res://scripts/world/map_gen_look.gd").hour())




static func after_style(g) -> void :
	_base.clear()
	if g == null or g._sun == null or g._env == null:
		return
	var env: Environment = g._env
	var sun: DirectionalLight3D = g._sun
	var fill: DirectionalLight3D = g._fill
	_base = {
		"sun_c": sun.light_color, "sun_e": sun.light_energy, "sun_spec": sun.light_specular, 
		"sun_ind": sun.light_indirect_energy, "elev": float(g._sun_elev), 
		"azim": float(g._sun_azim), 
		"fill_c": fill.light_color if fill != null else Color.WHITE, 
		"fill_e": fill.light_energy if fill != null else 0.0, 
		"fill_rot": fill.rotation_degrees if fill != null else Vector3.ZERO, 
		"amb_c": env.ambient_light_color, "amb_e": env.ambient_light_energy, 
		"amb_sky": env.ambient_light_sky_contribution, 
		"bg": env.background_color, "sat": env.adjustment_saturation, 
		"glow": env.glow_intensity, "exp": env.tonemap_exposure, 
	}
	hour_now = -1.0
	dark_now = 0.0

	for f in IllumFlare.live.duplicate():
		if is_instance_valid(f):
			f._put_out()
	apply(g, hour_for(g), true)




static func apply(g, h: float, force: = false) -> void :
	if _base.is_empty() or g == null or g._sun == null or g._env == null:
		return
	if not force and absf(h - hour_now) < 0.01:
		return
	var d: = dark_of(h)
	var tw: = twilight_of(h)
	hour_now = h
	dark_now = d
	NightSight.set_dark(d)
	var env: Environment = g._env
	var sun: DirectionalLight3D = g._sun
	var fill: DirectionalLight3D = g._fill
	var b: = _base

	var warm: Color = (b.sun_c as Color).lerp(DUSK_SUN, clampf(tw * 0.7, 0.0, 1.0))
	var moon: = smoothstep(0.55, 0.9, d)
	sun.light_color = warm.lerp(MOON_COLOR, moon)

	var sun_left: = pow(1.0 - clampf(d / 0.8, 0.0, 1.0), 1.6)


	var lift: = 1.0 if env.tonemap_mode == Environment.TONE_MAPPER_LINEAR else FILMIC_LIFT
	sun.light_energy = maxf(float(b.sun_e) * sun_left, MOON_ENERGY * lift * smoothstep(0.35, 1.0, d))
	sun.light_specular = lerpf(float(b.sun_spec), 0.25, d)
	sun.light_indirect_energy = lerpf(float(b.sun_ind), float(b.sun_ind) * 0.3, d)



	var elev: float = float(b.elev)
	var azim: float = float(b.azim)
	if d > 0.0:
		if moon < 0.5:
			elev = lerpf(float(b.elev), DUSK_ELEV, smoothstep(0.0, 0.6, d))
		else:
			elev = MOON_ELEV
			azim = float(b.azim) + MOON_AZIM_OFF
	_point(g, elev, azim)
	if fill != null:
		fill.light_color = (b.fill_c as Color).lerp(NIGHT_FILL, d)
		fill.light_energy = lerpf(float(b.fill_e), NIGHT_FILL_ENERGY, d)

	var amb: Color = (b.amb_c as Color).lerp(DUSK_AMBIENT, tw * 0.42)
	env.ambient_light_color = amb.lerp(NIGHT_AMBIENT, d)
	env.ambient_light_energy = lerpf(float(b.amb_e), NIGHT_AMBIENT_ENERGY * lift, d)

	env.ambient_light_sky_contribution = lerpf(float(b.amb_sky), 0.0, d)
	var bg: Color = (b.bg as Color).lerp(DUSK_HAZE, tw * 0.55)
	env.background_color = bg.lerp(NIGHT_HAZE, smoothstep(0.0, 0.85, d))
	env.adjustment_saturation = lerpf(float(b.sat), float(b.sat) * NIGHT_SATURATION, d)
	env.glow_intensity = lerpf(float(b.glow), maxf(float(b.glow), NIGHT_GLOW), d)
	env.tonemap_exposure = lerpf(float(b.exp), float(b.exp) * NIGHT_EXPOSURE, d)

	var ar = g.get("arena")
	if ar != null and is_instance_valid(ar) and ar.far != null and is_instance_valid(ar.far):
		ar.far.set_haze(env.background_color)
	if g.has_method("_push_water_sun"):
		g._push_water_sun()
	var sf = g.get("snowfall")
	if sf != null and is_instance_valid(sf) and sf.has_method("set_tint"):
		sf.set_tint(flake_k())
	smoke_k = lerpf(1.0, NIGHT_SMOKE, d)
	RenderingServer.global_shader_parameter_set(&"night_k", smoke_k)
	for pn in [&"_puffs", &"_puffs_below"]:
		var pb = g.get(pn)
		if pb != null and is_instance_valid(pb) and pb.material_override is StandardMaterial3D:
			(pb.material_override as StandardMaterial3D).albedo_color = Color(smoke_k, smoke_k, smoke_k, 1.0)






static var old_water_night: bool = UserArgs.args.has("--oldwaternight")


static func shade_left(g) -> Color:
	if old_water_night or _base.is_empty() or g == null or g._env == null or hour_now < 0.0:
		return Color.WHITE
	var env: Environment = g._env
	var day: Color = (_base.amb_c as Color) * float(_base.amb_e)
	var now: Color = env.ambient_light_color * env.ambient_light_energy
	return Color(clampf(now.r / maxf(day.r, 0.001), 0.0, 1.5), clampf(now.g / maxf(day.g, 0.001), 0.0, 1.5), 
		clampf(now.b / maxf(day.b, 0.001), 0.0, 1.5))




static func set_hour(g, h: float) -> void :
	campaign_hour = h
	if absf(h - hour_now) >= 0.02 or (h < 0.0) != (hour_now < 0.0):
		apply(g, h)




static func smoke_at(p: Vector3) -> float:
	if smoke_k >= 1.0:
		return 1.0
	return lerpf(smoke_k, 1.0, NightSight.light_at(p) * 0.75)



static func flake_k() -> float:
	return lerpf(1.0, NIGHT_FLAKE, dark_now)


static func _point(g, elev: float, azim: float) -> void :


	var fill_rot: Vector3 = _base.get("fill_rot", Vector3.ZERO)
	if g.has_method("_set_light_angles"):
		g._set_light_angles(elev, fill_rot.x, azim, fill_rot.y)
