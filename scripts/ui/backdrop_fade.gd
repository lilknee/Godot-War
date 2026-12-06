class_name BackdropFade
extends CanvasLayer






















const LAYER: = 49
const OUT_S: = 0.6
const IN_S: = 0.8

static var enabled: = not UserArgs.args.has("--oldbackdropround")

var game: Node = null
var _rect: ColorRect = null
var _tween: Tween = null



static func of(g: Node) -> BackdropFade:
	var f: = g.get_node_or_null(^"BackdropFade") as BackdropFade
	if f == null or f.is_queued_for_deletion():
		f = BackdropFade.new()
		f.name = "BackdropFade"
		f.game = g
		g.add_child(f)
	return f


func _ready() -> void :
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rect = ColorRect.new()
	_rect.name = "Black"
	_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_rect)



func set_black(a: float) -> void :
	if _tween != null:
		_tween.kill()
		_tween = null
	_rect.color.a = clampf(a, 0.0, 1.0)


func black() -> float:
	return _rect.color.a if _rect != null else 0.0



func reveal() -> void :
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_rect, "color:a", 0.0, IN_S)
	_tween.tween_callback(queue_free)


func _process(_delta: float) -> void :
	if game == null or not is_instance_valid(game) or not bool(game.get("_menu_backdrop")):
		queue_free()
