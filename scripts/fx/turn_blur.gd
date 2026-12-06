class_name TurnBlur
extends CanvasLayer























const SHADER: = "res://shaders/turn_blur.gdshader"


const LAYER: = 3






const SHUTTER: = 1.0 / 150.0


const MIN_SWEEP: = 0.004


const MAX_SWEEP: = 0.12


static var enabled: = not UserArgs.args.has("--noturnblur")

var mat: ShaderMaterial = null

var taps: = 12

var sweep: = 0.0

var _rect: ColorRect = null
var _seed: = 0.0


func _ready() -> void :
	layer = LAYER



	process_mode = Node.PROCESS_MODE_ALWAYS
	_rect = ColorRect.new()
	_rect.name = "TurnBlur"


	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.color = Color.WHITE
	_rect.visible = false
	mat = ShaderMaterial.new()
	mat.shader = load(SHADER)
	_rect.material = mat
	ScreenFit.picture(_rect)
	add_child(_rect)
	mat.set_shader_parameter("taps", taps)
	set_process(false)





func set_turn(rate: float, centre: Vector2, pitch: float) -> void :
	sweep = minf(absf(deg_to_rad(rate)) * SHUTTER, MAX_SWEEP)
	var on: = enabled and taps > 0 and sweep >= MIN_SWEEP
	if not on:
		sweep = 0.0
	if _rect == null:
		return
	_rect.visible = on
	set_process(on)
	if not on:
		return
	_seed = fmod(_seed + 1.0, 4096.0)
	mat.set_shader_parameter("sweep", sweep)
	mat.set_shader_parameter("centre", centre)
	mat.set_shader_parameter("squash", clampf(sin(deg_to_rad(pitch)), 0.1, 1.0))
	mat.set_shader_parameter("seed", _seed)




func set_taps(n: int) -> void :
	taps = 0 if Quality.is_compat() else maxi(n, 0)
	if mat != null and taps > 0:
		mat.set_shader_parameter("taps", taps)
	if taps == 0:
		set_turn(0.0, Vector2(0.5, 0.5), 35.264)


func is_drawing() -> bool:
	return _rect != null and _rect.visible


func _process(_delta: float) -> void :
	if get_tree().paused:
		set_turn(0.0, Vector2(0.5, 0.5), 35.264)
