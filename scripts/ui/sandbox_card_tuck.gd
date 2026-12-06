class_name SandboxCardTuck
extends Button



















static var enabled: = not UserArgs.args.has("--nocardtuck")

static var away: = false

const TAB_W: = PanelTuck.TAB_W
const TAB_H: = PanelTuck.TAB_H

const GAP: = 8.0


signal flipped


var _look_version: = -1


func _init() -> void :
	name = "SandboxCardTuck"
	focus_mode = Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	flat = false
	ScreenFit.resize(self, Vector2(TAB_W, TAB_H))
	add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	pressed.connect(_on_pressed)
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)


func _ready() -> void :
	dress()



func dress() -> void :
	if _look_version == ConsoleLook.version:
		return
	_look_version = ConsoleLook.version
	var look: = ConsoleLook.current()
	for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		add_theme_stylebox_override(state, look.tuck_box(state))
	queue_redraw()


func _on_pressed() -> void :
	away = not away
	queue_redraw()
	flipped.emit()





func _draw() -> void :
	ConsoleLook.current().draw_tuck(self, not away, is_hovered())
