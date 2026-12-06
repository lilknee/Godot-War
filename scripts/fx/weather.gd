class_name Weather
extends RefCounted


























































static var wind: = Vector2(0.82, -0.57)




static var strength: = 0.0





const STYLE_STRENGTH: = {
	MatchConfig.Style.PROTOTYPE: 0.0, 





	MatchConfig.Style.DESERT: 0.6, 
	MatchConfig.Style.GRASS: 0.46, 







	MatchConfig.Style.SNOW: 0.539, 
}










const STYLE_BEARING: = {
	MatchConfig.Style.PROTOTYPE: -35.0, 
	MatchConfig.Style.DESERT: -35.0, 
	MatchConfig.Style.GRASS: -52.0, 








	MatchConfig.Style.SNOW: 122.8, 
}







static var _mats: Array[ShaderMaterial] = []











static var _forced_deg: = NAN
static var _forced_str: = NAN


static func force(deg: float, s: float) -> void :
	_forced_deg = deg
	_forced_str = s









static func setup(style: int) -> void :
	strength = float(STYLE_STRENGTH.get(style, 0.0))


	if Autumn.on:
		strength = 0.0
	var deg: float = float(STYLE_BEARING.get(style, -35.0))
	if not is_nan(_forced_str):
		strength = clampf(_forced_str, 0.0, 1.0)
	if not is_nan(_forced_deg):
		deg = _forced_deg
	wind = Vector2(cos(deg_to_rad(deg)), sin(deg_to_rad(deg)))
	push()











static func set_wind(deg: float, s: float) -> void :
	wind = Vector2(cos(deg_to_rad(deg)), sin(deg_to_rad(deg)))
	strength = clampf(s, 0.0, 1.0)
	push()


static func dir() -> Vector2:
	var l: = wind.length()
	return wind / l if l > 0.0001 else Vector2(1.0, 0.0)



static func bearing() -> float:
	return rad_to_deg(atan2(wind.y, wind.x))




static func bind(mat: ShaderMaterial) -> void :
	if mat == null:
		return
	if not _mats.has(mat):
		_mats.append(mat)
	_write(mat)




static func clear() -> void :
	_mats.clear()




static func push() -> void :
	for m: ShaderMaterial in _mats:
		if is_instance_valid(m):
			_write(m)
	_sync_consumers()


static func _write(mat: ShaderMaterial) -> void :
	var d: = dir()
	mat.set_shader_parameter("wind_dir", d)
	mat.set_shader_parameter("wind_amount", strength)





static func gust(t: float, surge: float = 0.28) -> float:
	return 1.0 - surge * 0.5 * (1.0 - sin(t * 0.37) * sin(t * 0.113 + 1.7))









static func _sync_consumers() -> void :
	var d: = dir()


	var sl: float = Vector2(SmokeCloud.wind.x, SmokeCloud.wind.z).length()
	if sl < 0.001:
		sl = 0.65
	SmokeCloud.wind = Vector3(d.x * sl, SmokeCloud.wind.y, d.y * sl)
