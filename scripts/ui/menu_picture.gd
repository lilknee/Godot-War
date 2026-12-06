class_name MenuPicture
extends CanvasLayer















































const PATH: = "res://Assets/UI/menu_picture.png"

const COVER: = "res://Assets/UI/boot_cover.png"
const LAYER: = 48

const ZOOM_IN: = 1.05
const ZOOM_OUT: = 1.0
const PERIOD: = 80.0

const ZOOM_SHADER: = "res://shaders/menu_picture.gdshader"

static var enabled: = not UserArgs.args.has("--livemenu")
static var zoom_on: = not UserArgs.args.has("--nomenuzoom")

var _rect: TextureRect = null
var _zoom_mat: ShaderMaterial = null

var up_s: = 0.0



static func show_on(game: Node) -> void :
	var p: = game.get_node_or_null(^"MenuPicture") as MenuPicture
	if p == null or p.is_queued_for_deletion():
		p = MenuPicture.new()
		p.name = "MenuPicture"
		game.add_child(p)
	game.get_tree().root.disable_3d = true



static func clear(game: Node) -> void :
	var p: = game.get_node_or_null(^"MenuPicture")
	if p == null:
		return
	p.name = "MenuPictureGone"
	p.queue_free()
	game.get_tree().root.disable_3d = false



static func texture() -> Texture2D:
	if ResourceLoader.exists(PATH):
		var t: = load(PATH) as Texture2D
		if t != null:
			return t
	var img: = Image.load_from_file(PATH)
	if img == null or img.is_empty():
		return null
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)



static func zoom_at(t: float) -> float:
	return ZOOM_OUT + (ZOOM_IN - ZOOM_OUT) * (0.5 + 0.5 * cos(TAU * t / PERIOD))


func _ready() -> void :
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	var rect: = TextureRect.new()
	rect.texture = texture()
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists(ZOOM_SHADER):
		_zoom_mat = ShaderMaterial.new()
		_zoom_mat.shader = load(ZOOM_SHADER) as Shader
		rect.material = _zoom_mat
	add_child(rect)
	_rect = rect
	_breathe()


func _process(delta: float) -> void :
	up_s += delta
	_breathe()



func _breathe() -> void :
	if _zoom_mat != null:
		_zoom_mat.set_shader_parameter(&"zoom", zoom_at(up_s) if zoom_on else ZOOM_IN)
