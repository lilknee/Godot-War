class_name TacticalPause
extends Node









































static var enabled: bool = not (UserArgs.args.has("--notacticalpause") or UserArgs.args.has("--nosandboxpause"))

static var i: TacticalPause = null


const REFRESH_S: = 0.25

const PLATE_TOP: = 18.0

var game: Game = null

var held: = false

var holds: = 0
var lets: = 0

var hands: PauseHands = null

var _layer: CanvasLayer = null
var _chip: PauseChip = null
var _plate: Control = null
var _t: = 0.0




static func add_to(g: Game) -> TacticalPause:
	if g == null:
		return null
	if i != null and is_instance_valid(i):
		return i
	var p: = TacticalPause.new()
	p.name = "TacticalPause"
	p.game = g
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	if enabled:
		p.hands = PauseHands.make(g)
	g.add_child(p)


	g.move_child(p, 0)
	i = p
	return p




static func held_on(g: Game) -> bool:
	return i != null and is_instance_valid(i) and i.game == g and i.held


func _ready() -> void :
	if not enabled:
		return
	_layer = CanvasLayer.new()
	_layer.name = "PauseChip"


	_layer.layer = 21
	_layer.visible = false
	add_child(_layer)
	_chip = PauseChip.new()
	_chip.name = "Pause"
	_chip.pressed.connect(toggle)
	_layer.add_child(_chip)
	_plate = _make_plate()
	_plate.visible = false
	_layer.add_child(_plate)


	TopRow.follows(_plate, _place)
	get_viewport().size_changed.connect(_place)


func _exit_tree() -> void :
	if hands != null:
		hands.set_awake(false)
	if i == self:
		i = null




func serves() -> bool:
	if not enabled or game == null or not is_instance_valid(game) or game.arena == null or game._menu_backdrop:
		return false
	if ReplayPlay.active or Benchmark.active or PerfLab.live != null:
		return false
	if SimLab.live != null or SkirmishLab.live != null or CqbLab.live != null:
		return false
	if game.cfg != null and int(game.cfg.mode) == MatchConfig.Mode.STUDIO:
		return false
	return true



func live() -> bool:
	if not serves() or game.match_over or game.get_node_or_null(^"Loading") != null:
		return false

	var sb = game.sandbox
	if sb != null and is_instance_valid(sb):
		return bool(sb.fighting())
	return true



static func online() -> bool:
	return Net.role != Net.Role.OFF



func toggle() -> void :
	if not live():
		return
	if online():
		NetPause.ask_local(game, not NetPause.holds())
		_refresh()
		return

	if not held and get_tree().paused:
		return
	hold( not held)



func hold(on: bool) -> void :
	if on == held or online():
		return


	if on and game._intro_t >= 0.0:
		game._end_intro()
	held = on
	get_tree().paused = on
	SimClock.follow(on)
	if on:
		holds += 1
	else:
		lets += 1
	print("[tacticalpause] %s" % ("stopped" if on else "started again"))
	_hands_now()
	_refresh()


func _process(d: float) -> void :

	SimClock.follow(get_tree().paused)
	if not enabled:
		return


	var dt: = clampf(d, 0.0, 0.25)
	if held:


		if not live() or not get_tree().paused:
			held = false
			_refresh()
		elif not _menu_up():
			game.studio_camera_tick(dt)
	_hands_now()
	_t -= dt
	if _t <= 0.0:
		_t = REFRESH_S
		_refresh()


func _input(e: InputEvent) -> void :
	if not serves():
		return
	if e is InputEventKey and e.pressed and not e.echo and (e as InputEventKey).keycode == KEY_SPACE:
		var k: = e as InputEventKey
		if k.ctrl_pressed or k.alt_pressed or k.meta_pressed or k.shift_pressed:
			return
		if _menu_up() or _note_up() or _help_up() or _typing() or game.match_over:
			return

		if FpvPilot.current != null and is_instance_valid(FpvPilot.current):
			return

		if live():
			toggle()
		get_viewport().set_input_as_handled()
		return
	if not held or _menu_up():
		return


	if not _typing() and game.studio_turn_key(e):
		get_viewport().set_input_as_handled()
		return



	if hands_awake():
		return
	_camera(e)



func _unhandled_input(e: InputEvent) -> void :
	if not hands_awake() or not held or not serves() or _menu_up():
		return
	_camera(e)



func hands_awake() -> bool:
	return hands != null and hands.awake



func _hands_now() -> void :
	if hands != null:
		hands.set_awake(held and live() and get_tree().paused and not _menu_up() and not _note_up())



func _camera(e: InputEvent) -> void :
	if e is InputEventMouseButton:
		var mb: = e as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			game.studio_zoom(0.92)
			get_viewport().set_input_as_handled()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			game.studio_zoom(1.0 / 0.92)
			get_viewport().set_input_as_handled()
		return
	if e is InputEventMouseMotion:
		var mm: = e as InputEventMouseMotion
		if mm.button_mask & MOUSE_BUTTON_MASK_MIDDLE\
		or (mm.button_mask & MOUSE_BUTTON_MASK_LEFT and Input.is_key_pressed(KEY_SHIFT)):
			game.studio_drag(mm.relative)
			get_viewport().set_input_as_handled()
		return
	if e is InputEventMagnifyGesture:
		game.studio_zoom(1.0 / maxf((e as InputEventMagnifyGesture).factor, 0.05))
		get_viewport().set_input_as_handled()
		return
	if e is InputEventPanGesture:
		game.studio_gesture_pan((e as InputEventPanGesture).delta)
		get_viewport().set_input_as_handled()
		return

	if e is InputEventKey and e.pressed and not e.echo and (e as InputEventKey).keycode == KEY_ESCAPE:
		if game.locked:
			if game.pause_menu != null and is_instance_valid(game.pause_menu):
				game.pause_menu.open()
		elif game.sandbox != null and is_instance_valid(game.sandbox):

			game.leave_match()
		elif game.menu != null and is_instance_valid(game.menu):

			game._menu_in_match = true
			game.menu.open(true)
		get_viewport().set_input_as_handled()



func _menu_up() -> bool:
	if game.menu != null and is_instance_valid(game.menu) and game.menu.visible:
		return true
	var pm = game.pause_menu
	return pm != null and is_instance_valid(pm) and bool(pm.is_open)




func _note_up() -> bool:
	var n = SkirmishNote.of(game)
	if n != null and is_instance_valid(n) and n.is_open():
		return true
	var c = game.campaign
	if c != null and is_instance_valid(c):
		n = c.get("note")
		if n != null and is_instance_valid(n) and n.is_open():
			return true
	var sb = game.sandbox
	if sb != null and is_instance_valid(sb):
		n = sb.note
		if n != null and is_instance_valid(n) and n.is_open():
			return true
	return false




func _help_up() -> bool:
	var cl = game.command
	if cl == null or not is_instance_valid(cl):
		return false
	var hp = cl.get("_help_panel")
	return hp != null and is_instance_valid(hp) and bool(hp.is_open())



func _typing() -> bool:
	var f: = get_viewport().gui_get_focus_owner()
	return f is LineEdit or f is TextEdit or ChatBox.typing



func _refresh() -> void :
	if _layer == null:
		return
	var ui = game.hud.get("ui_on") if game != null and is_instance_valid(game) and game.hud != null else true
	var net: = online()
	var on: bool = live() and ui != false and ( not net or NetPause.offered(game) or NetPause.holds())
	if _layer.visible != on:
		_layer.visible = on
	if not on:
		return
	_chip.set_paused(held or (net and NetPause.holds()))
	_plate.visible = held
	_place()



func _place() -> void :
	if _chip == null or game == null or not is_instance_valid(game):
		return

	if TopRow.on:
		_chip.size = _chip.measure()
		TopRow.join(_chip, TopRow.PAUSE)
	else:
		var x: = PauseMenu.ICON_INSET + PauseMenu.ICON_W + Tutorial.ICON_GAP
		var sb = game.sandbox
		if sb != null and is_instance_valid(sb) and sb.mind != null and is_instance_valid(sb.mind):
			x = sb.mind.row_end()
		_chip.position = Vector2(x, PauseMenu.ICON_INSET)
		_chip.size = _chip.measure()
	if _plate != null and _plate.visible:
		var vp: = get_viewport().get_visible_rect().size
		ScreenFit.resize(_plate, Vector2(0.0, 0.0))


		var px: = roundf((vp.x - _plate.size.x) * 0.5)
		var top: = PLATE_TOP
		if TopRow.on and TopRow.end() + 8.0 > px:
			top = TopRow.INSET + PauseMenu.ICON_SIZE + 8.0



		if is_inside_tree():
			var off: = ScreenFit.room_for(Rect2(px, top, _plate.size.x, _plate.size.y), 
				ScreenFit.standing(get_tree().root, Rect2(Vector2.ZERO, vp), self), PackedFloat32Array([0.0]), 0.0, 8.0, 
				true, vp.y * 0.5)
			if off != Vector2.INF:
				top += off.y
		_plate.position = Vector2(px, top)



func _make_plate() -> Control:
	var sheet: = TesterMenu.GlassSheet.new()
	sheet.solid = 0.62
	sheet.name = "Paused"
	sheet.add_theme_constant_override("margin_left", 22)
	sheet.add_theme_constant_override("margin_right", 22)
	sheet.add_theme_constant_override("margin_top", 10)
	sheet.add_theme_constant_override("margin_bottom", 10)
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 1)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sheet.add_child(col)
	var title: = Label.new()
	title.text = "PAUSED"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", MenuStyle.font(650, 20, 3.2))
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", MenuStyle.INK)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(title)
	var line: = MenuStyle.note("SPACE to carry on", MenuStyle.DIM)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(line)
	return sheet





class PauseChip:
	extends Button

	const KEY: = "SPACE"

	var paused: = false

	func _init() -> void :
		focus_mode = Control.FOCUS_NONE
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

		for st in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
			add_theme_stylebox_override(st, StyleBoxEmpty.new())
		mouse_entered.connect(queue_redraw)
		mouse_exited.connect(queue_redraw)

	func word() -> String:
		return "RESUME" if paused else "PAUSE"

	func measure() -> Vector2:
		Dossier.type()
		return Vector2(roundf(Dossier.width(Dossier.caps_font, word(), 9) + Dossier.width(Dossier.caps_font, KEY, 9)
			+ 34.0), 24.0)

	func set_paused(on: bool) -> void :
		if on != paused:
			paused = on
			size = measure()
			queue_redraw()

	func _draw() -> void :
		var hot: = is_hovered()
		Dossier.tab_glass(self, Rect2(Vector2.ZERO, size), paused or hot)
		if paused:
			draw_rect(Rect2(0.0, 0.0, size.x - 7.0, 1.0), Color(MenuStyle.ACCENT, 0.9))
		var ink: Color = Dossier.INK if paused or hot else Dossier.DIM
		var w: = Dossier.words(self, Dossier.caps_font, Vector2(10.0, 16.0), word(), 9, ink)
		Dossier.words(self, Dossier.caps_font, Vector2(10.0 + w + 10.0, 16.0), KEY, 9, Dossier.MUTE)
