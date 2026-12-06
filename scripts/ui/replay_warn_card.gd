class_name ReplayWarnCard
extends CanvasLayer

















signal chosen(yes: bool)

const W: = 520.0

const LAYER: = 73

const DROP_PCT: = 20
const LINES: = [
	"Recording a replay costs frames while you play. In big battles it can take up to about %d%% of them, around one in five." % DROP_PCT, 
	"In small battles you will hardly notice it. You can switch it off again here whenever you like.", 
]

static var enabled: = not UserArgs.args.has("--noreplaywarn")
static var _open: ReplayWarnCard = null


var menu: Node = null

var then: = Callable()

var _root: Control
var _panel: PanelContainer
var _buttons: Array[Button] = []
var _focus: = 0
var _answered: = false


static func is_open() -> bool:
	return _open != null and is_instance_valid(_open)



static func put_up(over: Node, on_answer: Callable) -> ReplayWarnCard:
	if is_open():
		_open.queue_free()
	var c: = ReplayWarnCard.new()
	c.name = "ReplayWarnCard"
	c.menu = over
	c.then = on_answer
	_open = c
	over.get_tree().root.add_child(c)
	return c


func _ready() -> void :
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	_root.add_child(MenuStyle.vignette(0.6))
	var centre: = CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(centre)
	_panel = PanelContainer.new()
	MenuStyle.pane_panel(_panel, 30.0, Color(MenuStyle.ACCENT, 0.32))
	centre.add_child(_panel)
	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	col.custom_minimum_size = Vector2(W, 0)
	_panel.add_child(col)


	var name_row: = HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 10)
	name_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_row.add_child(_word("RECORD", 700, MenuStyle.INK))
	name_row.add_child(_word("REPLAYS", 300, MenuStyle.DIM))
	col.add_child(_inset(name_row))
	col.add_child(MenuStyle.gap(8))
	for k in LINES.size():
		col.add_child(_inset(MenuStyle.note(String(LINES[k]), MenuStyle.INK if k == 0 else MenuStyle.DIM, W - 28.0)))
		col.add_child(MenuStyle.gap(6))
	col.add_child(MenuStyle.gap(8))
	col.add_child(MenuStyle.rule(0.0, Color(1, 1, 1, 0.1)))
	col.add_child(MenuStyle.gap(8))
	_item(col, "RECORD REPLAYS", func() -> void : answer(true))
	_item(col, "LEAVE IT OFF", func() -> void : answer(false))
	_grab.call_deferred(0)


func _exit_tree() -> void :
	if _open == self:
		_open = null



func answer(yes: bool) -> void :
	if _answered:
		return
	_answered = true
	chosen.emit(yes)
	if then.is_valid():
		then.call(yes)
	if menu != null and is_instance_valid(menu) and menu.has_method(&"_grab"):
		menu.call(&"_grab", int(menu.get(&"_focus")))
	queue_free()


func _word(text: String, weight: int, colour: Color) -> Label:
	var l: = Label.new()
	l.text = text
	l.add_theme_font_override("font", MenuStyle.font(weight, 34, -0.7))
	l.add_theme_font_size_override("font_size", 34)
	l.add_theme_color_override("font_color", colour)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l



func _inset(c: Control) -> Control:
	var m: = MarginContainer.new()
	m.add_theme_constant_override("margin_left", 14)
	m.add_theme_constant_override("margin_right", 14)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(c)
	return m


func _item(col: Control, text: String, cb: Callable) -> Button:
	var b: = MenuStyle.item(text, W, true)
	b.pressed.connect(cb)
	b.focus_entered.connect( func() -> void : _focus = _buttons.find(b))
	b.mouse_entered.connect( func() -> void : b.grab_focus())
	col.add_child(b)
	_buttons.append(b)
	return b


func _grab(k: int) -> void :
	if _buttons.is_empty():
		return
	_focus = wrapi(k, 0, _buttons.size())
	_buttons[_focus].grab_focus()


func _input(e: InputEvent) -> void :
	if not (e is InputEventKey):
		return
	var k: = e as InputEventKey

	get_viewport().set_input_as_handled()
	if not k.pressed or k.echo:
		return
	if k.keycode == KEY_ESCAPE:
		answer(false)
	elif k.keycode == KEY_UP or k.keycode == KEY_W:
		_grab(_focus - 1)
	elif k.keycode == KEY_DOWN or k.keycode == KEY_S or k.keycode == KEY_TAB:
		_grab(_focus + 1)
	elif k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER or k.keycode == KEY_SPACE:
		if _focus >= 0 and _focus < _buttons.size():
			_buttons[_focus].pressed.emit()
