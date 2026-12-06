class_name MenuSnow
extends ColorRect











const SHADER: = "res://shaders/menu_snow.gdshader"

const FADE_IN: = 2.5

static var enabled: = not UserArgs.args.has("--nomenusnow")


var up_s: = 0.0



static func make() -> MenuSnow:
	if not enabled or not MenuPicture.enabled or not ResourceLoader.exists(SHADER):
		return null
	return MenuSnow.new()


func _ready() -> void :
	name = "MenuSnow"
	color = Color.WHITE
	var mat: = ShaderMaterial.new()
	mat.shader = load(SHADER) as Shader
	material = mat


	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	modulate.a = 0.0
	resized.connect(_shape)
	_shape()



func _shape() -> void :
	if size.y > 0.0:
		(material as ShaderMaterial).set_shader_parameter(&"aspect", size.x / size.y)


func _process(delta: float) -> void :
	up_s += delta
	(material as ShaderMaterial).set_shader_parameter(&"clock", up_s)
	if modulate.a < 1.0:
		modulate.a = clampf(up_s / FADE_IN, 0.0, 1.0)
