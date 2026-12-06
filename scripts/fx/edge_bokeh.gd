class_name EdgeBokeh
extends CanvasLayer


































const SHADER: = "res://shaders/edge_bokeh.gdshader"


const LAYER: = 8





const FULL_ZOOM: = 9.0
const EASE_ZOOM: = 48.0







const FADE_FLOOR: = 0.12


static var enabled: = not UserArgs.args.has("--nobokeh")

var mat: ShaderMaterial = null

var amount: = 0.0

var taps: = 28

var px_per_cm: = 0.0

var _rect: ColorRect = null


func _ready() -> void :
	layer = LAYER
	_rect = ColorRect.new()
	_rect.name = "Bokeh"


	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.color = Color.WHITE
	mat = ShaderMaterial.new()
	mat.shader = load(SHADER)
	_rect.material = mat
	ScreenFit.picture(_rect)
	add_child(_rect)


	get_viewport().size_changed.connect(refresh_scale)
	refresh_scale()
	mat.set_shader_parameter("amount", amount)
	mat.set_shader_parameter("taps", taps)
	_sync()





func set_zoom(cam_zoom: float) -> void :
	amount = zoom_amount(cam_zoom)
	if mat != null:
		mat.set_shader_parameter("amount", amount)
	_sync()


static func zoom_amount(cam_zoom: float) -> float:
	var z: = maxf(cam_zoom, 0.01)
	var t: = clampf(log(EASE_ZOOM / z) / log(EASE_ZOOM / FULL_ZOOM), 0.0, 1.0)
	var e: = t * t * (3.0 - 2.0 * t)
	return clampf((e - FADE_FLOOR) / (1.0 - FADE_FLOOR), 0.0, 1.0)



func set_taps(n: int) -> void :
	taps = 0 if Quality.is_compat() else maxi(n, 0)
	if mat != null and taps > 0:
		mat.set_shader_parameter("taps", taps)
	_sync()










func refresh_scale() -> void :
	var screen: = DisplayServer.window_get_current_screen()
	var dpi: = float(DisplayServer.screen_get_dpi(screen))
	if dpi < 50.0 or dpi > 1000.0:
		dpi = 96.0 * maxf(DisplayServer.screen_get_scale(screen), 1.0)
	px_per_cm = dpi / 2.54
	if mat != null:
		mat.set_shader_parameter("px_per_cm", px_per_cm)


func is_drawing() -> bool:
	return _rect != null and _rect.visible


func _sync() -> void :
	if _rect != null:


		_rect.visible = enabled and taps > 0 and amount > 0.002
