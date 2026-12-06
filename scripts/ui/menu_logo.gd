class_name MenuLogo
extends RefCounted












const PATH: = "res://Assets/UI/menu_logo.png"

const BAND_TOP: = 133.0
const BAND_BOTTOM: = 180.0

static var enabled: = not UserArgs.args.has("--oldtitle")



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




static func add_to(under: Control, x: float, width: float) -> Control:
	var tex: = texture() if enabled else null
	if tex == null:
		var w: = MenuStyle.wordmark("DEFILADE")
		w.position = Vector2(x - 3.0, 118.0)
		under.add_child(w)
		return w
	var r: = TextureRect.new()
	r.name = "MenuLogo"
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var h: = width * float(tex.get_height()) / float(tex.get_width())
	r.size = Vector2(width, h)
	r.position = Vector2(x, roundf((BAND_TOP + BAND_BOTTOM - h) * 0.5))
	under.add_child(r)
	return r
