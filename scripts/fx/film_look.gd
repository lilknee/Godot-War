class_name FilmLook
extends CanvasLayer
















































const SHADER: = "res://shaders/film_look.gdshader"


const LAYER: = 5

enum Look{OFF, NEWSREEL, WAR_TAPE, KODACHROME, BLEACH, COLD_FRONT}




const LOOK_NAME: = ["OFF", "NEWSREEL 16MM", "WAR TAPE", "KODACHROME 64", 
	"BLEACH BYPASS", "COLD FRONT"]










const PUNCH_NEAR: = 9.0
const PUNCH_FAR: = 26.0






static var _base: = {}

var mat: ShaderMaterial = null

var look: int = Look.OFF

var _rect: ColorRect = null
var _zoom: = 1.0


func _ready() -> void :
	layer = LAYER
	_rect = ColorRect.new()
	_rect.name = "Film"







	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.color = Color.WHITE
	mat = ShaderMaterial.new()
	mat.shader = load(SHADER)
	_rect.material = mat
	ScreenFit.picture(_rect)
	add_child(_rect)
	_apply()


func setup(_game: Node) -> void :
	pass









static func _identity() -> Dictionary:
	if not _base.is_empty():
		return _base
	for u in DevPanel.parse_uniforms(SHADER):
		_base[u["name"]] = u["default"]
	return _base









func set_look(which: int) -> void :
	look = clampi(which, 0, Look.size() - 1)
	_apply()


func _apply() -> void :
	if mat == null:
		return
	for name in _identity():



		if name == "film_zoom":
			continue
		mat.set_shader_parameter(name, _base[name])
	var p: Dictionary = PRESET[look] if look < PRESET.size() else {}
	for k in p:
		mat.set_shader_parameter(k, p[k])
	mat.set_shader_parameter("film_zoom", _zoom)
	if _rect != null:




		_rect.visible = look != Look.OFF







func set_zoom(cam_zoom: float) -> void :
	var t: = clampf(inverse_lerp(PUNCH_FAR, PUNCH_NEAR, cam_zoom), 0.0, 1.0)



	_zoom = t * t * (3.0 - 2.0 * t)
	if mat != null:
		mat.set_shader_parameter("film_zoom", _zoom)




static func look_from_name(want: String) -> int:
	var w: = want.strip_edges().to_upper()
	if w == "":
		return -1
	var i: = LOOK_NAME.find(w)
	if i >= 0:
		return i
	for k in LOOK_NAME.size():
		if String(LOOK_NAME[k]).begins_with(w):
			return k
	return -1












const PRESET: = [




	{}, 















	{
		"film_amount": 1.0, 
		"exposure": 1.04, 
		"contrast": 1.3, 
		"pivot": 0.4, 
		"film_gamma": 0.96, 
		"saturation": 0.3, 
		"lift_col": Color(0.545, 0.52, 0.47), 
		"lift_amt": 0.32, 
		"gain_col": Color(0.52, 0.505, 0.47), 
		"gain_amt": 0.3, 
		"crush": 0.02, 
		"fade": 0.175, 
		"fade_col": Color(0.36, 0.33, 0.284), 
		"halation": 0.38, 
		"halation_at": 0.34, 
		"veil": 0.14, 
		"grain": 0.78, 
		"grain_size": 2.1, 
		"grain_shadow": 2.1, 
		"grain_chroma": 0.04, 
		"grain_hz": 24.0, 
		"dust": 0.5, 
		"vignette": 0.8, 
		"vignette_soft": 0.72, 
		"aberration": 0.75, 
		"weave": 2.3, 
		"edge_soft": 1.05, 
		"sharpen": 0.3, 
		"film_punch": 1.95, 
	}, 













	{
		"film_amount": 1.0, 
		"exposure": 1.01, 
		"contrast": 1.18, 
		"pivot": 0.42, 
		"saturation": 0.88, 
		"lift_col": Color(0.47, 0.545, 0.48), 
		"lift_amt": 0.34, 
		"gain_col": Color(0.505, 0.52, 0.545), 
		"gain_amt": 0.22, 
		"crush": 0.01, 
		"halation": 0.46, 
		"halation_at": 0.28, 
		"halation_tint": Color(0.86, 0.9, 1.0), 
		"veil": 0.22, 
		"grain": 0.3, 
		"grain_size": 1.1, 
		"grain_shadow": 1.7, 
		"grain_chroma": 0.72, 
		"grain_hz": 30.0, 
		"scan": 0.66, 
		"scan_lines": 486.0, 
		"smear": 0.55, 
		"vignette": 0.44, 
		"vignette_soft": 1.05, 
		"aberration": 1.55, 
		"edge_soft": 1.0, 
		"sharpen": 0.95, 
		"film_punch": 1.7, 
	}, 












	{
		"film_amount": 1.0, 
		"exposure": 1.02, 
		"contrast": 1.26, 
		"pivot": 0.44, 
		"film_gamma": 1.02, 
		"saturation": 1.16, 
		"lift_col": Color(0.43, 0.462, 0.56), 
		"lift_amt": 0.4, 
		"mid_col": Color(0.52, 0.5, 0.478), 
		"mid_amt": 0.3, 
		"gain_col": Color(0.545, 0.508, 0.47), 
		"gain_amt": 0.27, 
		"crush": 0.05, 
		"halation": 0.6, 
		"halation_tint": Color(1.0, 0.55, 0.28), 
		"halation_at": 0.3, 
		"veil": 0.1, 
		"grain": 0.32, 
		"grain_size": 1.3, 
		"grain_shadow": 1.2, 
		"grain_chroma": 0.2, 
		"dust": 0.16, 
		"vignette": 0.58, 
		"vignette_soft": 0.9, 
		"aberration": 0.55, 
		"weave": 1.15, 
		"edge_soft": 0.55, 
		"sharpen": 0.45, 
		"film_punch": 1.9, 
	}, 















	{
		"film_amount": 1.0, 
		"exposure": 1.0, 
		"contrast": 1.26, 
		"pivot": 0.37, 
		"film_gamma": 0.97, 
		"saturation": 0.64, 
		"bleach": 0.74, 
		"lift_col": Color(0.478, 0.492, 0.52), 
		"lift_amt": 0.3, 
		"gain_col": Color(0.508, 0.512, 0.528), 
		"gain_amt": 0.24, 
		"crush": 0.042, 
		"halation": 0.46, 
		"halation_tint": Color(1.0, 0.74, 0.52), 
		"halation_at": 0.32, 
		"streak": 0.38, 
		"streak_at": 0.84, 
		"streak_len": 0.06, 
		"streak_tint": Color(0.84, 0.88, 0.96), 
		"veil": 0.12, 
		"grain": 0.46, 
		"grain_size": 1.5, 
		"grain_shadow": 1.7, 
		"grain_chroma": 0.12, 
		"dust": 0.07, 
		"vignette": 0.66, 
		"vignette_soft": 0.84, 
		"aberration": 0.6, 
		"weave": 0.95, 
		"edge_soft": 0.7, 
		"sharpen": 0.55, 
		"film_punch": 2.0, 
	}, 
















	{
		"film_amount": 1.0, 
		"exposure": 1.0, 
		"contrast": 1.2, 
		"pivot": 0.4, 
		"film_gamma": 1.03, 
		"saturation": 0.82, 
		"lift_col": Color(0.432, 0.488, 0.56), 
		"lift_amt": 0.44, 
		"mid_col": Color(0.492, 0.5, 0.512), 
		"mid_amt": 0.22, 
		"gain_col": Color(0.535, 0.508, 0.474), 
		"gain_amt": 0.3, 
		"crush": 0.03, 
		"fade": 0.055, 
		"fade_col": Color(0.24, 0.286, 0.33), 
		"halation": 0.55, 
		"halation_tint": Color(1.0, 0.68, 0.42), 
		"halation_at": 0.34, 
		"streak": 0.62, 
		"streak_at": 0.86, 
		"streak_len": 0.085, 
		"streak_tint": Color(0.7, 0.84, 1.0), 
		"veil": 0.16, 
		"grain": 0.28, 
		"grain_size": 1.2, 
		"grain_shadow": 1.3, 
		"grain_chroma": 0.16, 
		"vignette": 0.7, 
		"vignette_soft": 0.92, 
		"aberration": 0.95, 
		"weave": 0.35, 
		"edge_soft": 1.25, 
		"sharpen": 0.4, 
		"film_punch": 2.2, 
	}, 
]
