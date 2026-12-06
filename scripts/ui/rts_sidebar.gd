class_name RtsSidebar
extends CanvasLayer

















signal tool_requested(tool: int)

signal help_requested()



signal cancel_requested(tool: int)

const RADAR_SCRIPT: = "res://scripts/ui/rts_radar.gd"


const SQUAD_CARDS: = preload("res://scripts/logistics/squad_cards.gd")

const PANEL_W: = 300.0
const EDGE_PAD: = 16.0


const HUD_LOOK: = preload("res://scripts/ui/hud_look.gd")


static func _edge_pad() -> float:
	return HUD_LOOK.EDGE if HUD_LOOK.on else EDGE_PAD
const REFRESH_TIME: = 0.1
const TRAIN_TICK_TIME: = 0.92
const REQUEST_TICK_GAP_MS: = 42

const CAT_DEFENCES: = 0
const CAT_BUILDINGS: = 1
const CAT_INFANTRY: = 2
const CAT_VEHICLES: = 3
const CAT_ORDER: = [CAT_BUILDINGS, CAT_DEFENCES, CAT_INFANTRY, CAT_VEHICLES]

const UNIT_TEXTURES: = {
	9: "res://Assets/units UI/Infantry.png", 
	10: "res://Assets/units UI/RPG.png", 
	11: "res://Assets/units UI/Infantry.png", 
	12: "res://Assets/units UI/Infantry.png", 
	13: "res://Assets/units UI/Infantry.png", 
	14: "res://Assets/units UI/APC.png", 
	15: "res://Assets/units UI/TANK.png", 

	16: "res://Assets/UI/cards/red/grad.png", 
	17: "res://Assets/units UI/TECHNICAL.png", 

	18: "res://Assets/UI/cards/blue/artillery.png", 


	27: "res://Assets/units UI/RPG.png", 


	34: "res://Assets/units UI/TANK.png", 
	35: "res://Assets/units UI/APC.png", 
	36: "res://Assets/units UI/APC.png", 


	47: "res://Assets/units UI/TANK.png", 


	48: "res://Assets/units UI/TANK.png", 
	49: "res://Assets/units UI/RPG.png", 

	67: "res://Assets/units UI/Infantry.png", 69: "res://Assets/units UI/RPG.png", 
	70: "res://Assets/units UI/Infantry.png", 74: "res://Assets/units UI/Infantry.png", 
}




const BUILDING_TEXTURES: = {
	5: "res://Assets/UI/buildings/fob.png", 
	6: "res://Assets/UI/buildings/barracks.png", 
	7: "res://Assets/UI/buildings/factory.png", 
	8: "res://Assets/UI/buildings/research.png", 
	22: "res://Assets/UI/buildings/helipad.png", 


	28: "res://Assets/UI/buildings/medic_tent.png", 

	CommandLayer.Tool.DOCKS: "res://Assets/UI/buildings/docks.png", 
}






const FACTION_FOB_TEXTURES: = {
	Faction.Kind.REBELS: "res://Assets/UI/buildings/fob_rebels.png", 


	Faction.Kind.RED: "res://Assets/UI/buildings/fob_red.png", 

	Faction.Kind.BLUE: "res://Assets/UI/buildings/fob_blue.png", 
}













class Strip:
	extends Control

	signal help_pressed()

	var look: ConsoleLook = null
	var supply: = "--"

	var town: = ""


	var net_words: = ""
	var net_state: = &"ok"
	var net_all: = ""
	var men: = 0.0
	var cap: = 40.0
	var rate: = 0.0
	var pts_rate: = 0.0


	var pays: = true

	var pts: Array = []
	var team: = 0
	var on: = true


	var hover: = &""
	var hits: = {}

	var _shown: = -1.0
	var _flash: = 0.0
	var _sig: Array = []


	var income: = ""
	var supply_flash: = 0.0
	var _deliveries: = -1

	func set_income(words: String, delivered: int) -> void :
		if _deliveries >= 0 and delivered > _deliveries:
			supply_flash = 1.0
			set_process(true)
		_deliveries = delivered
		if words != income:
			income = words
			queue_redraw()

	func _ready() -> void :
		mouse_filter = Control.MOUSE_FILTER_STOP
		resized.connect(queue_redraw)
		set_process(false)

	func set_stock(s: String, town_add: String, words: String, state: StringName, 
			all: String) -> void :
		supply = s
		town = town_add
		net_words = words
		net_state = state
		net_all = all
		_changed()

	func set_manpower(m: float, c: float, r: float, pr: float, points: Array, 
			for_team: int, enabled: = true) -> void :
		if enabled and _shown >= 0.0 and m >= men + 0.95:
			_flash = 1.0
		men = m
		cap = maxf(c, 1.0)
		rate = r
		pts_rate = pr
		pts = points
		team = for_team
		on = enabled
		if _shown < 0.0:
			_shown = men
		if absf(_shown - men) > 0.01 or _flash > 0.0:
			set_process(true)
		_changed()

	func _changed() -> void :
		var sig: = [supply, town, net_words, net_state, net_all, int(men), int(cap), snappedf(rate, 0.1), 
			snappedf(pts_rate, 0.1), pts, team, on]
		if sig != _sig:
			_sig = sig
			queue_redraw()

	func _process(delta: float) -> void :
		var k: = 7.0 if men < _shown else 3.0
		_shown = lerpf(_shown, men, clampf(delta * k, 0.0, 1.0))
		if absf(_shown - men) < 0.01:
			_shown = men
		_flash = maxf(_flash - delta * 1.6, 0.0)
		supply_flash = maxf(supply_flash - delta * 1.6, 0.0)
		queue_redraw()
		if _shown == men and _flash <= 0.0 and supply_flash <= 0.0:
			set_process(false)

	func _gui_input(e: InputEvent) -> void :
		if e is InputEventMouseMotion:
			var h: StringName = look.strip_hit(self, (e as InputEventMouseMotion).position)\
			if look != null else &""
			if h != hover:
				hover = h
				mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if h == &"supply"\
				else Control.CURSOR_ARROW
				queue_redraw()
		elif e is InputEventMouseButton:
			var mb: = e as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and hover == &"supply":
				help_pressed.emit()
			accept_event()

	func _notification(what: int) -> void :
		if what == NOTIFICATION_MOUSE_EXIT and hover != &"":
			hover = &""
			queue_redraw()

	func _draw() -> void :
		if look != null:
			look.draw_strip(self)





class ClockSweep:
	extends Control

	var look: ConsoleLook = null
	var amount: = 0.0
	var queued: = false
	var running: = false


	var rate: = 0.0
	const CLOCK_NEAR: = 0.08
	static var old_joiner_clock: bool = UserArgs.args.has("--oldjoinerclock")

	func set_state(progress: float, is_front: bool, is_running: bool, 
			per_second: = 0.0) -> void :
		var next: = clampf(progress, 0.0, 1.0)
		rate = per_second if is_running else 0.0




		if not old_joiner_clock and Net.puppet() and is_front and is_running and queued and running\
		and absf(next - amount) < CLOCK_NEAR:
			next = minf(amount + maxf(next - amount, 0.0) * 0.1, 1.0)
		if is_equal_approx(amount, next) and queued == is_front and running == is_running:
			return
		amount = next
		queued = is_front
		running = is_running
		queue_redraw()







	func _process(delta: float) -> void :
		if not queued or not running or rate <= 0.0 or amount >= 1.0:
			return
		if get_tree().paused:
			return
		amount = minf(amount + rate * delta, 1.0)
		queue_redraw()

	func _draw() -> void :
		if look != null:
			look.draw_clock(self, amount, queued, running)












class ProductionCard:
	extends Button





	signal cancel_pressed()

	var tool: = -1


	var has_queue: = false
	var label: = ""


	var cost: = 0


	var men: = 0
	var texture: Texture2D = null
	var ok: = false

	var why: = ""





	var short_supply: = false
	static var price_short_on: bool = not UserArgs.args.has("--oldpricewhite")

	var state: = "ready"
	var queued_count: = 0
	var is_front: = false
	var running: = false
	var progress: = 0.0
	var seconds: = 0


	var roll: = ""

	var current_words: = ""
	var is_unit: = false


	var men_line: = ""
	var _image: TextureRect
	var _clock: ClockSweep
	var _face: Control
	var _look: ConsoleLook
	var _sig: Array = []

	func initialise(look: ConsoleLook) -> void :
		_look = look
		custom_minimum_size = Vector2(0, look.card_h())
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		focus_mode = Control.FOCUS_NONE
		mouse_filter = Control.MOUSE_FILTER_STOP
		clip_contents = true
		_image = TextureRect.new()
		_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		add_child(_image)
		_clock = ClockSweep.new()
		_clock.look = look
		_clock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_clock)
		_face = ConsoleLook.Painter.new(_paint_face)
		_face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(_face)
		for s: StringName in [&"mouse_entered", &"mouse_exited", &"button_down", &"button_up"]:
			connect(s, _face.queue_redraw)
		look.dress_card(self)

	func _paint_face(c: Control) -> void :
		_look.draw_card(c, self)



		if men_line != "" and is_hovered() and not has_queue:
			_draw_men(c)

	func _draw_men(c: Control) -> void :
		var size: = c.size


		var waiting: = state == "paused"
		var right: = ""
		if has_queue and seconds > 0 and not waiting:
			right = ConsoleLook.GLASS.clock(float(seconds))
		var rw: = Dossier.width(Dossier.time_font, right, 9) + 6.0 if right != "" else 0.0
		var room: = size.x - 12.0 - rw
		var word: = label
		if why != "" and not has_queue:
			word = why
		elif waiting:
			word = "WAITING"
		var px: = 9 if Dossier.width(Dossier.caps_font, word, 9) <= room else 8
		var foot_lines: int = ConsoleLook._foot_lines(word, px, room).size()
		var foot_top: = size.y - 17.0 - 10.0 * float(foot_lines - 1)
		var top: = 34.0
		var most: = int(floor((foot_top - top) / 8.0))
		if most <= 0:
			return

		var text: = men_line
		var cut: = text.find(" · ")
		if text.ends_with(" MEN") or (cut >= 0 and text.substr(0, cut).ends_with("MEN")):
			text = text.substr(cut + 3) if cut >= 0 else ""
		if text == "":
			return
		var lines: = _wrap_men(text, 7, size.x - 10.0, most)
		var h: = 8.0 * float(lines.size())
		c.draw_rect(Rect2(0.0, top, size.x, h + 3.0), Color(0.03, 0.035, 0.04, 0.74))
		for i in lines.size():
			Dossier.words(c, Dossier.caps_font, Vector2(5.0, top + 8.0 + 8.0 * float(i)), 
				String(lines[i]), 7, Dossier.DIM)



	static func _wrap_men(s: String, px: int, room: float, most: int) -> Array:
		for sep in [" · ", " "]:
			var out: Array = []
			var line: = ""
			var parts: PackedStringArray = s.split(" · ") if sep == " · " else s.replace(" · ", " ").split(" ")
			for part in parts:
				var longer: String = part if line == "" else line + sep + part
				if line != "" and Dossier.width(Dossier.caps_font, longer, px) > room:
					out.append(line)
					line = part
				else:
					line = longer
			if line != "":
				out.append(line)
			if out.size() <= most:
				return out
			if sep == " ":
				var cut: Array = out.slice(0, most)
				cut[most - 1] = Dossier.fit(Dossier.caps_font, String(cut[most - 1]) + " " + " ".join(out.slice(most)), px, room)
				return cut
		return []

	func update_view(item: Dictionary, tex: Texture2D, queue_state: Dictionary, 
			unit: bool) -> void :
		tool = int(item.get("tool", -1))
		label = String(item.get("name", "UNKNOWN")).to_upper()
		why = String(item.get("why", ""))
		ok = bool(item.get("ok", false))
		cost = int(item.get("cost", 0))
		men = SupplyNet.men_for_tool(tool) if SupplyNet.manpower_enabled() else 0
		texture = tex
		roll = String(item.get("roll", ""))
		current_words = String(item.get("current_words", ""))
		is_unit = unit
		queued_count = int(queue_state.get("count", 0))
		is_front = bool(queue_state.get("front", false))
		running = bool(queue_state.get("running", false))
		progress = float(queue_state.get("progress", 0.0))
		seconds = int(queue_state.get("seconds", 0))
		has_queue = is_front or queued_count > 0
		state = "ready"
		if bool(item.get("current", false)):
			state = "current"
		elif is_front:
			state = "training" if running else "paused"
		elif queued_count > 0:
			state = "queued"
		elif not ok:
			state = "locked"
		_image.texture = tex
		_clock.set_state(progress, is_front, running, float(queue_state.get("rate", 0.0)))
		disabled = not ok


		tooltip_text = ""


		var sig: = [label, cost, men, tex, ok, why, state, queued_count, is_front, 
			running, seconds, roll, current_words, is_unit, men_line, short_supply]
		if sig != _sig:
			_sig = sig
			_look.update_card(self)

	func _gui_input(e: InputEvent) -> void :
		var b: = e as InputEventMouseButton
		if b == null or b.button_index != MOUSE_BUTTON_RIGHT:
			return
		if b.pressed and has_queue:
			cancel_pressed.emit()
		accept_event()


var _game: Node = null
var _command: Node = null
var _team: = 0

var _look: ConsoleLook = null
var _ui_root: Control
var _panel: PanelContainer

var _column: VBoxContainer
var _strip: Strip = null
var _bay: PanelContainer
var _radar_host: PanelContainer
var _radar_placeholder: Label
var _compact_radar: Node = null
var _expanded_overlay: Control
var _expanded_radar: Node = null
var _tab_buttons: = {}
var _grid: GridContainer
var _cards: = {}
var _items: Array = []
var _category: = CAT_BUILDINGS
var _texture_cache: = {}


var preview_faction: = -1
var _refresh_t: = 0.0
var _train_tick_t: = TRAIN_TICK_TIME
var _last_request_tick_ms: = -1000
var _built: = false
var _hud_was_visible: = true
var _foot_seen: = 0.0

func _ready() -> void :
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	if _game != null:
		_bind_radar()
		_refresh(true)






func setup(game: Node, command: Node, team: = -1) -> void :
	_game = game
	_command = command
	if team < 0:
		var v = game.get("player_team") if game != null else null
		team = v if v is int else 0
	_team = team
	if _built:
		_bind_radar()
		_refresh(true)


func _build_ui() -> void :
	if _built:
		return
	_built = true
	_look = ConsoleLook.current()
	_ui_root = Control.new()
	_ui_root.name = "RtsSidebarRoot"
	_ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ui_root)

	_panel = PanelContainer.new()
	_panel.name = "ProductionSidebar"
	_panel.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	_panel.offset_left = - PANEL_W - _edge_pad()
	_panel.offset_right = - _edge_pad()
	_panel.offset_top = _edge_pad()
	_panel.offset_bottom = - _edge_pad()


	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_theme_stylebox_override("panel", _look.panel_box())
	_ui_root.add_child(_panel)

	_column = VBoxContainer.new()
	_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_column.add_theme_constant_override("separation", _look.panel_gap())
	_panel.add_child(_column)

	_column.add_child(_look.build_header(self))
	_strip.help_pressed.connect( func() -> void : help_requested.emit())
	_column.add_child(_make_radar_host())
	_column.add_child(_make_tabs())


	_bay = PanelContainer.new()
	_bay.name = "ProductionBay"
	_bay.mouse_filter = Control.MOUSE_FILTER_STOP
	_bay.add_theme_stylebox_override("panel", _look.bay_box())
	_column.add_child(_bay)

	var scroll: = ScrollContainer.new()
	scroll.name = "ProductionScroll"
	scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_bay.add_child(scroll)
	_look.dress_scroll(scroll)

	_grid = GridContainer.new()
	_grid.name = "ProductionCards"
	_grid.columns = _look.card_cols()
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", _look.card_gap())
	_grid.add_theme_constant_override("v_separation", _look.card_gap())
	scroll.add_child(_grid)
	_look.dress_bay(self, _bay)

	var rest: = Control.new()
	rest.name = "Rest"
	rest.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rest.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_column.add_child(rest)

	_build_expanded_overlay()
	_select_category(_category)


func _make_radar_host() -> Control:
	_radar_host = PanelContainer.new()
	_radar_host.name = "CompactRadarHost"
	_radar_host.custom_minimum_size = Vector2(0, _look.radar_host_h())
	_radar_host.mouse_filter = Control.MOUSE_FILTER_STOP
	_radar_host.add_theme_stylebox_override("panel", _look.radar_host_box())

	_radar_placeholder = Label.new()
	_radar_placeholder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_radar_host.add_child(_radar_placeholder)
	return _radar_host


func _make_tabs() -> Control:
	var tabs: = HBoxContainer.new()
	tabs.custom_minimum_size.y = _look.tabs_h()
	tabs.add_theme_constant_override("separation", _look.tabs_gap())
	var group: = ButtonGroup.new()
	for cat in CAT_ORDER:
		var button: = Button.new()
		button.toggle_mode = true
		button.button_group = group
		button.focus_mode = Control.FOCUS_NONE
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.alignment = HORIZONTAL_ALIGNMENT_CENTER
		_look.dress_tab(self, button, cat)
		button.pressed.connect(_select_category.bind(cat))
		tabs.add_child(button)
		_tab_buttons[cat] = button
	return tabs


func _build_expanded_overlay() -> void :
	_expanded_overlay = Control.new()
	_expanded_overlay.name = "ExpandedRadarOverlay"
	_expanded_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_expanded_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_expanded_overlay.visible = false
	_ui_root.add_child(_expanded_overlay)
	var curtain: = ColorRect.new()
	curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	curtain.color = _look.curtain_color()
	curtain.mouse_filter = Control.MOUSE_FILTER_STOP
	curtain.gui_input.connect( func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			curtain.accept_event())
	_expanded_overlay.add_child(curtain)


func _bind_radar() -> void :
	if _game == null or not ResourceLoader.exists(RADAR_SCRIPT):
		return
	if _compact_radar != null and is_instance_valid(_compact_radar):
		return
	var script: = ResourceLoader.load(RADAR_SCRIPT)
	if script == null or not script.has_method("new"):
		return
	_compact_radar = script.new()
	_compact_radar.name = "CompactRadar"



	_compact_radar.set("steer", true)

	if HUD_LOOK.on:
		_compact_radar.set("follow_view", true)
	_radar_host.add_child(_compact_radar)
	if _compact_radar is Control:
		(_compact_radar as Control).set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_compact_radar.call("setup", _game, _team, false)
	if _compact_radar.has_signal("expand_requested"):
		_compact_radar.connect("expand_requested", _open_expanded_radar)
	_radar_placeholder.visible = false


func _open_expanded_radar() -> void :
	if _expanded_overlay == null or _game == null:
		return
	if _expanded_radar == null or not is_instance_valid(_expanded_radar):
		if not ResourceLoader.exists(RADAR_SCRIPT):
			return
		var script: = ResourceLoader.load(RADAR_SCRIPT)
		if script == null or not script.has_method("new"):
			return
		_expanded_radar = script.new()
		_expanded_radar.name = "ExpandedRadar"
		_expanded_overlay.add_child(_expanded_radar)
		if _expanded_radar is Control:
			(_expanded_radar as Control).set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_expanded_radar.call("setup", _game, _team, true)
		if _compact_radar != null and is_instance_valid(_compact_radar)\
		and _expanded_radar.has_method("copy_intel_from"):
			_expanded_radar.call("copy_intel_from", _compact_radar)
		if _expanded_radar.has_signal("close_requested"):
			_expanded_radar.connect("close_requested", _close_expanded_radar)
	_expanded_overlay.visible = true
	_panel.visible = false



	if _game.get("hud") != null:
		_hud_was_visible = bool(_game.hud.visible)
		_game.hud.visible = false


func _close_expanded_radar() -> void :
	if _expanded_overlay == null:
		return
	_expanded_overlay.visible = false
	_panel.visible = true
	if _game != null and _game.get("hud") != null:
		_game.hud.visible = _hud_was_visible


func _input(event: InputEvent) -> void :
	if _expanded_overlay != null and _expanded_overlay.visible\
	and event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_close_expanded_radar()
		get_viewport().set_input_as_handled()
		return


func _process(delta: float) -> void :
	if not _built:
		return




	var text_is_on: = true
	var tucked: = false
	if _game != null and _game.get("hud") != null:
		text_is_on = bool(_game.hud.ui_on)
		tucked = bool(_game.hud.get("panels_tucked"))





	if visible == tucked:
		visible = not tucked
		if _compact_radar != null and is_instance_valid(_compact_radar):
			_compact_radar.set("scan_hidden", tucked)
		if not tucked:
			_refresh_t = 0.0
	_ui_root.visible = text_is_on
	if not text_is_on or tucked:
		if _expanded_overlay.visible:
			_close_expanded_radar()
		train_tab = -1
		console_up = false
		return
	_refresh_t -= delta
	_train_tick_t -= delta
	if _refresh_t <= 0.0:
		_refresh_t = REFRESH_TIME
		_refresh(false)
	if _train_tick_t <= 0.0:
		_train_tick_t = TRAIN_TICK_TIME
		var facility = _active_training_facility()
		if facility != null:
			_play_tick(facility, -15.0)




func used_rect() -> Rect2:
	if not _built or not visible or not _ui_root.visible:
		return Rect2()
	var r: = _panel.get_global_rect()
	var foot: = r.position.y
	for n: Node in _column.get_children():
		var k: = n as Control
		if k != null and k.visible:
			foot = maxf(foot, k.get_global_rect().end.y)

	if train_tab >= 0:
		foot = maxf(foot, train_slot.position.y + train_h + train_under)
	return Rect2(r.position, Vector2(r.size.x, foot - r.position.y))


func _refresh(force_rebuild: bool) -> void :
	if _game == null or _command == null or not is_instance_valid(_command):
		return
	if not _command.has_method("ring_items"):
		return
	_items = _command.call("ring_items")

	if not is_equal_approx(foot_room + reserve_foot, _foot_seen):
		_foot_seen = foot_room + reserve_foot
		_fit_bay()
	_update_header()
	_update_tab_availability()
	if force_rebuild or _cards_need_rebuild():
		_rebuild_cards()
	else:
		_refresh_cards()
	_train_state()



func _update_manpower(net) -> void :


	var sur = _game.get("survival")
	if sur != null:
		_strip.set_manpower(float(sur.ours_left()), float(maxi(int(sur.fielded), 1)), 
			0.0, 0.0, [], _team, true)
		return
	if not net.has_method(&"men"):
		return
	var pts: Array = []
	if net.points != null:
		for p in net.points.points:

			var taker: int = p.capture_team if (p.sees(_team) or p.holder == _team) else -1
			pts.append([p.holder, taker, p.contested(), String(p.letter)])
	_strip.pays = not net.campaign_rules()
	_strip.set_manpower(net.men(_team), net.men_max(_team), net.men_rate(_team), 
		net.point_rate(_team), pts, _team, SupplyNet.manpower_enabled())



func _my_force() -> int:
	if _command != null and is_instance_valid(_command):
		return int(_command.force)
	return -1


func _update_header() -> void :
	var net = _game.get("supply")
	if net == null:
		_strip.set_stock("--", "", "OFFLINE", &"bad", "OFFLINE")
		_strip.set_manpower(0.0, 1.0, 0.0, 0.0, [], _team, false)
		return


	var supply: = _format_number(int(net.balance(_team, _my_force())))
	if DefendCards.console():
		_strip.set_stock(supply, "", "", &"ok", "")
		DefendCards.manpower(_strip, _team)
		return


	var bottomless: bool = net.has_method("survival_rules") and net.survival_rules()
	if bottomless:
		supply = "∞"

	var town: = ""
	if net.has_method("towns_held") and int(net.towns_held(_team)) > 0:
		town = "+%d%%" % roundi((float(net.town_mul(_team)) - 1.0) * 100.0)
	var total: = 0
	var built: = 0
	var live: = 0
	for f in net.fobs:
		if not is_instance_valid(f) or f.team != _team or f.hp <= 0.0:
			continue
		total += 1
		if f.built:
			built += 1
			if net.is_live(f):
				live += 1


	var said: Array = _look.network_words(total, built, live)
	var state: = StringName(said[1])
	var wrong: = state != &"ok" and not bottomless
	_strip.set_stock(supply, town, String(said[0]) if wrong else "", state, 
		"" if bottomless else String(said[0]))

	if BaseWorth.on:
		var per_min: = 0.0 if bottomless else BaseWorth.side_rate(net, _team, _my_force())
		_strip.set_income("+%d/MIN" % roundi(per_min) if per_min >= 0.5 else "", BaseWorth.deliveries)
	elif _strip.income != "":
		_strip.set_income("", BaseWorth.deliveries)
	_update_manpower(net)


func _update_tab_availability() -> void :
	var present: = {}
	for item: Dictionary in _items:
		present[int(item.get("cat", -1))] = true

	if train_on:
		present[CAT_INFANTRY] = true
		present[CAT_VEHICLES] = true
	for cat in _tab_buttons:
		var button: Button = _tab_buttons[cat]
		button.disabled = not present.has(cat)
		button.visible = present.has(cat)
	if not present.has(_category):
		for cat in CAT_ORDER:
			if present.has(cat):
				_select_category(cat)
				break


func _select_category(cat: int) -> void :
	_category = cat
	if _tab_buttons.has(cat):
		(_tab_buttons[cat] as Button).button_pressed = true
	if _grid != null:
		_rebuild_cards()
		_train_state()



func show_category(cat: int) -> void :
	if _built and cat >= 0 and cat < CAT_ORDER.size():
		_select_category(cat)








func tutorial_control(key: String) -> Control:
	match key:
		"supply", "help":
			return _strip
		"radar":
			return _radar_host
		"tab_base":
			return _tab_buttons.get(CAT_BUILDINGS)
		"tab_inf":
			return _tab_buttons.get(CAT_INFANTRY)
		"tab_armor":
			return _tab_buttons.get(CAT_VEHICLES)
		"tab_def":
			return _tab_buttons.get(CAT_DEFENCES)
	if key.begins_with("card_"):
		var tools: = {"fob": CommandLayer.Tool.FOB, "barracks": CommandLayer.Tool.BARRACKS, 
			"factory": CommandLayer.Tool.FACTORY, "research": CommandLayer.Tool.RESEARCH, 
			"helipad": CommandLayer.Tool.HELIPAD}
		var t = tools.get(key.substr(5), -1)
		return _cards.get(t)
	return null


func _cards_need_rebuild() -> bool:
	var expected: = []
	for item: Dictionary in _items:
		if int(item.get("cat", -1)) == _category:
			expected.append(int(item.get("tool", -1)))
	if expected.size() != _cards.size():
		return true
	for t in expected:
		if not _cards.has(t):
			return true
	return false


func _rebuild_cards() -> void :
	if _grid == null:
		return
	for child in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	_cards.clear()
	for item: Dictionary in _items:
		if int(item.get("cat", -1)) != _category:
			continue
		var card: = ProductionCard.new()
		card.initialise(_look)
		var t: = int(item.get("tool", -1))
		card.name = "Tool%d" % t
		card.pressed.connect(_on_card_pressed.bind(t))
		card.cancel_pressed.connect( func(): cancel_requested.emit(t))
		_grid.add_child(card)
		_cards[t] = card
	_fit_bay()
	_refresh_cards()








static var train_on: = false
static var train_tab: = -1
static var train_slot: = Rect2()
static var train_h: = 0.0


static var train_least: = 0.0


static var train_under: = 0.0
static var reserve_n: = 0



static var console_up: = false
static var reserve_foot: = 0.0
var _reserve_seen: = -1



func _train_state() -> void :
	var tab: = -1

	if train_on and visible and _ui_root.visible and not _expanded_overlay.visible:
		if _category == CAT_INFANTRY:
			tab = 0
		elif _category == CAT_VEHICLES:
			tab = 1
	train_tab = tab
	console_up = train_on and visible and _ui_root.visible and not _expanded_overlay.visible
	var inf: Button = _tab_buttons.get(CAT_INFANTRY)
	if inf != null and is_instance_valid(inf):
		if not inf.draw.is_connected(_tab_note):
			inf.draw.connect(_tab_note.bind(inf))
		var shown: = reserve_n if tab != 0 else 0
		if shown != _reserve_seen:
			_reserve_seen = shown
			inf.queue_redraw()
	var any: Button = _tab_buttons.get(CAT_BUILDINGS)
	if any == null or not is_instance_valid(any) or not (any.get_parent() is Control):
		return
	var row: Rect2 = (any.get_parent() as Control).get_global_rect()
	var top: = row.end.y + float(_look.panel_gap())
	train_slot = Rect2(_panel.get_global_rect().position.x, top, PANEL_W, 
		maxf(get_viewport().get_visible_rect().size.y - _edge_pad() - top, 0.0))



func _tab_note(b: Button) -> void :
	if _reserve_seen <= 0 or not train_on:
		return
	var m: = Vector2(b.size.x - 9.0, 8.0)
	b.draw_circle(m, 6.5, Color(0.05, 0.06, 0.07, 0.85))
	b.draw_circle(m, 5.5, Color(1.0, 0.82, 0.48))
	Dossier.type()
	var fig: = str(mini(_reserve_seen, 9))
	var fw: = Dossier.width(Dossier.num_font, fig, 9)
	Dossier.words(b, Dossier.num_font, Vector2(m.x - fw * 0.5, m.y + 3.5), fig, 9, Color(0.07, 0.08, 0.09))




static var foot_room: = 0.0





func _fit_bay() -> void :
	if _bay == null or _grid == null:
		return
	var cols: = maxi(_grid.columns, 1)
	var rows: = int(ceil(float(_cards.size()) / float(cols)))
	var pad: = _look.bay_pad()
	var want: = pad.y + pad.w + float(rows) * _look.card_h()\
	+ float(maxi(rows - 1, 0)) * float(_look.card_gap())
	var gap: = float(_look.panel_gap())
	var above: = _look.strip_h() + _look.radar_host_h() + _look.tabs_h() + gap * 3.0
	var room: = get_viewport().get_visible_rect().size.y - _edge_pad() * 2.0 - above - foot_room - reserve_foot
	want = maxf(minf(want, room), 0.0)
	_bay.visible = rows > 0
	if not is_equal_approx(_bay.custom_minimum_size.y, want):
		_bay.custom_minimum_size.y = want


func _refresh_cards() -> void :
	for item: Dictionary in _items:
		var t: = int(item.get("tool", -1))
		if not _cards.has(t):
			continue
		var card: ProductionCard = _cards[t]

		card.men_line = SQUAD_CARDS.men_line(_game, int(_command.team) if _command != null else _team, t)

		card.short_supply = ProductionCard.price_short_on and _command != null and _command.has_method("budget")\
		and int(item.get("cost", 0)) > int(_command.budget()) and not CommandLayer.is_free_tool(t)
		card.update_view(item, _texture_for(t), _queue_state(t), _is_unit_tool(t))


func _on_card_pressed(tool: int) -> void :
	var selected_item: = {}
	for item: Dictionary in _items:
		if int(item.get("tool", -1)) == tool:
			selected_item = item
			break
	if selected_item.is_empty() or not bool(selected_item.get("ok", false)):
		return
	tool_requested.emit(tool)
	_refresh(false)





func purchase_accepted(tool: int) -> void :
	var now: = Time.get_ticks_msec()
	if now - _last_request_tick_ms >= REQUEST_TICK_GAP_MS:
		_last_request_tick_ms = now
		_play_tick(_producer_for(tool), -9.0)
	_refresh(false)




func cancel_accepted(tool: int) -> void :
	var now: = Time.get_ticks_msec()
	if now - _last_request_tick_ms >= REQUEST_TICK_GAP_MS:
		_last_request_tick_ms = now
		_play_tick(_producer_for(tool), -13.0)
	_refresh(false)



static var old_call_count: bool = UserArgs.args.has("--oldcallcount")


func _queue_state(tool: int) -> Dictionary:
	var out: = {"count": 0, "front": false, "running": false, 
		"progress": 0.0, "seconds": 0}
	if not _is_unit_tool(tool) or _game == null or _command == null:
		return out
	if DefendCards.sells(_team, tool):
		return DefendCards.queue(tool)
	var net = _game.get("supply")
	if net == null:
		return out

	if tool == CommandLayer.Tool.EXCAVATOR:
		DiggerBook.queue_into(net, _team, out)


	if int(CommandLayer.TOOL_TRAINER[tool]) == Facility.Kind.FACTORY\
	and Faction.calls_in(Game.faction_of(_team), int(CommandLayer.TOOL_UNIT[tool])):



		var own_n: int = -1 if old_call_count else int(net.pending_calls_of(_team, int(CommandLayer.TOOL_UNIT[tool])))
		var head: int = -1 if own_n < 0 else int(net.call_head_kind(_team))
		out.count = own_n if own_n >= 0 else int(net.pending_calls(_team))
		if out.count > 0:
			out.front = own_n < 0 or head == int(CommandLayer.TOOL_UNIT[tool])
			out.running = out.front
			out.progress = float(net.call_progress(_team)) if out.front else 0.0
			out.seconds = int(ceil((1.0 - float(out.progress)) * SupplyNet.call_lead()))
			out["rate"] = 1.0 / SupplyNet.call_lead() if out.front else 0.0
		else:
			out["rate"] = 0.0
		return out


	if tool == CommandLayer.Tool.TRUCK and BaseComing.on:
		BaseComing.card_into(net, BaseComing.card_base(_command), out)
		if not out.has("rate"):
			out["rate"] = 0.0
		return out



	if tool == CommandLayer.Tool.AMMO_TRUCK:
		for f in net.fobs:
			if not is_instance_valid(f) or f.team != _team or not f.training_ammo_truck():
				continue
			out.count += 1
			var fp: = float(f.ammo_train_progress())
			var live: = bool(net.is_live(f))
			if not out.front or fp > float(out.progress) + 0.0001:
				out.front = true
				out.progress = fp
				out.running = live
				out.seconds = int(ceil(f.ammo_train_left()))
				var fc: = float(f.ammo_train_cycle())
				out["rate"] = 1.0 / fc if live and fc > 0.0 else 0.0
		if not out.has("rate"):
			out["rate"] = 0.0
		return out
	var trainer: = int(CommandLayer.TOOL_TRAINER[tool])
	var unit: = int(CommandLayer.TOOL_UNIT[tool])


	var mine: int = net.shed_force(_team, _my_force()) if net.has_method("shed_force") else -1
	for f in net.facilities:
		if not is_instance_valid(f) or f.team != _team or f.kind != trainer:
			continue
		if mine >= 0 and int(f.force) >= 0 and int(f.force) != mine:
			continue
		for queued_unit in f.queue:
			if int(queued_unit) == unit:
				out.count += 1
		if f.queue.is_empty() or int(f.queue.front()) != unit:
			continue
		out.front = true
		var p: = float(f.progress())
		var is_running: = bool(f.supplied())
		if p > float(out.progress) + 0.0001:
			out.progress = p
			out.running = is_running
			out.seconds = int(ceil(float(f.cycle_time()) * (1.0 - p)))
		elif absf(p - float(out.progress)) <= 0.0001 and is_running:


			out.running = true
			out.seconds = int(ceil(float(f.cycle_time()) * (1.0 - p)))


	var cyc: = float(net.cycle_of(_team, trainer)) * float(SQUAD_CARDS.cycle_factor(unit))
	out["rate"] = 1.0 / cyc if bool(out.running) and cyc > 0.0 else 0.0
	return out


func _producer_for(tool: int):
	if _game == null or _command == null or not _is_unit_tool(tool):
		return null
	var net = _game.get("supply")
	if net == null:
		return null
	var mine: int = net.shed_force(_team, _my_force()) if net.has_method("shed_force") else -1
	return net.producer(_team, int(CommandLayer.TOOL_TRAINER[tool]), true, false, mine, mine >= 0)


func _active_training_facility():
	if _game == null:
		return null
	var net = _game.get("supply")
	if net == null:
		return null
	for f in net.facilities:
		if not is_instance_valid(f) or f.team != _team or not f.built or f.hp <= 0.0:
			continue
		if not f.queue.is_empty() and f.supplied():
			return f
	return null


func _play_tick(source, db: float) -> void :
	if _game == null or not _game.has_method("on_sound"):
		return
	var at: = Vector3.ZERO
	if _game.has_method("camera_focus"):


		at = _game.camera_focus()
	elif source != null and is_instance_valid(source):
		at = source.global_position
	_game.call("on_sound", null, at, Game.Sfx.TALLY, false, db)






const HULL_TEXTURES: = {
	0: "res://Assets/units UI/TANK.png", 
	1: "res://Assets/units UI/APC.png", 
	7: "res://Assets/UI/cards/leopard.png", 
	8: "res://Assets/UI/cards/bmp.png", 
	9: "res://Assets/UI/cards/bradley.png", 


	12: "res://Assets/UI/cards/t90.png", 

	Vehicle.Kind.T72: "res://Assets/UI/cards/rebels/t72.png", 
}











const FACTION_CARD: = {
	CommandLayer.Tool.TRENCH: "trench", CommandLayer.Tool.WIRE: "wire", 
	CommandLayer.Tool.MINE: "mines", CommandLayer.Tool.NETTING: "camo_net", 
	CommandLayer.Tool.IED: "ied", 
	CommandLayer.Tool.TANKPIT: "tank_pit", CommandLayer.Tool.FOB: "fob", 
	CommandLayer.Tool.BARRACKS: "barracks", CommandLayer.Tool.FACTORY: "factory", 
	CommandLayer.Tool.RESEARCH: "research", CommandLayer.Tool.RIFLEMAN: "rifleman", 
	CommandLayer.Tool.GUNNER: "gunner", CommandLayer.Tool.MEDIC: "medic", 
	CommandLayer.Tool.MARKSMAN: "marksman", CommandLayer.Tool.DRONE: "drone_op", 
	CommandLayer.Tool.APC: "apc", CommandLayer.Tool.TANK: "tank", 
	CommandLayer.Tool.GRAD: "grad", CommandLayer.Tool.TECHNICAL: "technical", 
	CommandLayer.Tool.ARTILLERY: "artillery", CommandLayer.Tool.TRUCK: "supply_lorry", 
	CommandLayer.Tool.CWALL: "concrete_wall", CommandLayer.Tool.MORTAR: "mortar_team", 
	CommandLayer.Tool.HELIPAD: "helipad", CommandLayer.Tool.HIND: "hind", 
	CommandLayer.Tool.TANKTRAP: "tank_traps", CommandLayer.Tool.HMG: "machine_gun", 
	CommandLayer.Tool.TOWER: "tower", CommandLayer.Tool.ROCKET: "rpg", 
	CommandLayer.Tool.MEDIC_TENT: "medic_tent", CommandLayer.Tool.MEDEVAC: "medevac", 
	CommandLayer.Tool.AMMO_TRUCK: "ammo_truck", CommandLayer.Tool.ENGINEER: "engineer", 
	CommandLayer.Tool.SHAFT: "hatch", CommandLayer.Tool.TUNNEL: "tunnel", 
	CommandLayer.Tool.LEOPARD: "leopard", CommandLayer.Tool.BMP: "bmp", 
	CommandLayer.Tool.BRADLEY: "bradley", CommandLayer.Tool.RADAR: "radar_truck", 
	CommandLayer.Tool.DUMP: "supply_dump", CommandLayer.Tool.CHARGE: "charge", 
	CommandLayer.Tool.AID_POST: "aid_post", CommandLayer.Tool.QUARTERS: "tunnel_barracks", 
	CommandLayer.Tool.AIRSTRIKE: "airstrike", CommandLayer.Tool.T90: "t90", 

	CommandLayer.Tool.T72: "t72", 

	CommandLayer.Tool.BM13: "katyusha", 

	CommandLayer.Tool.SCUD: "scud", 
	CommandLayer.Tool.SAM: "air_defence", CommandLayer.Tool.MANPADS: "manpads", 
	CommandLayer.Tool.DOCKS: "docks", CommandLayer.Tool.BRIDGE_TANK: "bridge_tank", 
	CommandLayer.Tool.BLACKHAWK: "blackhawk", 

	CommandLayer.Tool.BUNKER: "bunker", 
	CommandLayer.Tool.BUNKER_FORT: "bunker", 

	CommandLayer.Tool.OUTPOST: "outpost", 

	CommandLayer.Tool.SILO: "silo", 


	CommandLayer.Tool.ATGM: "atgm", 


	CommandLayer.Tool.RECON: "recon", 


	CommandLayer.Tool.MECH: "mech_squad", 

	CommandLayer.Tool.TOS: "tos", 

	CommandLayer.Tool.KOZAK: "kozak", CommandLayer.Tool.MAXXPRO: "maxxpro", 

	CommandLayer.Tool.STRYKER: "stryker", CommandLayer.Tool.BTR: "btr", 

	CommandLayer.Tool.JEEP: "jeep", 

	CommandLayer.Tool.EXCAVATOR: "excavator", 

	CommandLayer.Tool.UGV: "ugv", 




	CommandLayer.Tool.SQ_RIFLES: "sq_rifles", CommandLayer.Tool.SQ_MG: "sq_mg", 
	CommandLayer.Tool.SQ_AT: "sq_at", CommandLayer.Tool.SQ_RECON: "sq_recon", 
	CommandLayer.Tool.SQ_SAPPERS: "sq_sappers", CommandLayer.Tool.SQ_MANPADS: "sq_manpads", 
	CommandLayer.Tool.SQ_MORTARS: "sq_mortars", CommandLayer.Tool.SQ_SNIPERS: "sq_snipers", 

	CommandLayer.Tool.SQ_ATGM: "sq_atgm", 

	CommandLayer.Tool.SQ_SUPPORT: "sq_support", 

	CommandLayer.Tool.SQ_SF: "sq_sf", 
}
const FACTION_CARD_DIR: = "res://Assets/UI/cards/"









static func faction_card_path(f: int, tool: int) -> String:
	if f < 0 or f >= Faction.NAME.size() or not FACTION_CARD.has(tool):
		return ""
	var dir: = FACTION_CARD_DIR + String(Faction.NAME[f]).to_lower() + "/"
	var file: = "%s.png" % FACTION_CARD[tool]



	if M35Truck.on and (tool == CommandLayer.Tool.ARTILLERY or tool == CommandLayer.Tool.TRUCK):
		var m35: = "howitzer.png" if tool == CommandLayer.Tool.ARTILLERY else "m35_lorry.png"
		if ResourceLoader.exists(dir + m35):
			return dir + m35
	var season: = "snow/" if Game.winter else ("grass/" if Game.grass else "")
	if season != "" and ResourceLoader.exists(dir + season + file):
		return dir + season + file
	return dir + file if ResourceLoader.exists(dir + file) else ""










static func card_path(tool: int, f: = -1) -> String:
	var own: = faction_card_path(f, tool)
	if own != "":
		return own
	match tool:

		CommandLayer.Tool.GUNNER: return "res://Assets/UI/cards/gunner.png"
		CommandLayer.Tool.TRUCK: return "res://Assets/UI/cards/supply_lorry.png"
		CommandLayer.Tool.CWALL: return "res://Assets/UI/cards/concrete_wall.png"
		CommandLayer.Tool.MORTAR: return "res://Assets/UI/cards/mortar_team.png"
		CommandLayer.Tool.HIND: return "res://Assets/UI/cards/hind.png"
		CommandLayer.Tool.TANKTRAP: return "res://Assets/UI/cards/tank_traps.png"
		CommandLayer.Tool.HMG: return "res://Assets/UI/cards/machine_gun.png"
		CommandLayer.Tool.TOWER: return "res://Assets/UI/cards/tower.png"
		CommandLayer.Tool.MEDEVAC: return "res://Assets/UI/cards/medevac.png"
		CommandLayer.Tool.AMMO_TRUCK: return "res://Assets/UI/cards/ammo_truck.png"
		CommandLayer.Tool.ENGINEER: return "res://Assets/UI/cards/engineer.png"
		CommandLayer.Tool.RADAR: return "res://Assets/UI/cards/radar_truck.png"

		CommandLayer.Tool.AIRSTRIKE: return "res://Assets/UI/cards/airstrike.png"


		CommandLayer.Tool.NUKE: return "res://Assets/UI/cards/nuke.png"



		CommandLayer.Tool.SQ_MG: return "res://Assets/UI/cards/gunner.png"
		CommandLayer.Tool.SQ_MORTARS: return "res://Assets/UI/cards/mortar_team.png"
		CommandLayer.Tool.SQ_SAPPERS: return "res://Assets/UI/cards/engineer.png"
		CommandLayer.Tool.SQ_MANPADS: return "res://Assets/UI/cards/rebels/sq_manpads.png"
	return ""


func _texture_for(tool: int) -> Texture2D:



	if _command != null or preview_faction >= 0:
		var fc: int = Game.faction_of(int(_command.team)) if _command != null\
		else preview_faction



		var key: = 1000000 + fc * 1000 + tool\
		+ (100000 if Game.winter else (200000 if Game.grass else 0))
		if not _texture_cache.has(key):
			var own: = faction_card_path(fc, tool)
			_texture_cache[key] = ResourceLoader.load(own) as Texture2D if own != "" else null
		if _texture_cache[key] != null:
			return _texture_cache[key]



	if tool == CommandLayer.Tool.FOB and _command != null:
		var f: int = Game.faction_of(int(_command.team))
		if FACTION_FOB_TEXTURES.has(f) and Faction.fob_row(f) == f:
			var key: = "fob:%d" % f
			if not _texture_cache.has(key):
				var path: String = FACTION_FOB_TEXTURES[f]
				_texture_cache[key] = ResourceLoader.load(path) as Texture2D\
				if ResourceLoader.exists(path) else null
			if _texture_cache[key] != null:
				return _texture_cache[key]
	if _texture_cache.has(tool):
		return _texture_cache[tool]
	var texture: Texture2D = null
	var hull: int = _command.tool_hull(tool)\
	if _command != null and _command.has_method("tool_hull") else -1
	var card: = card_path(tool)
	if hull >= 0 and HULL_TEXTURES.has(hull) and ResourceLoader.exists(HULL_TEXTURES[hull]):
		texture = ResourceLoader.load(HULL_TEXTURES[hull]) as Texture2D
	elif card != "" and ResourceLoader.exists(card):
		texture = ResourceLoader.load(card) as Texture2D
	elif BUILDING_TEXTURES.has(tool) and ResourceLoader.exists(BUILDING_TEXTURES[tool]):
		texture = ResourceLoader.load(BUILDING_TEXTURES[tool]) as Texture2D
	elif UNIT_TEXTURES.has(tool):
		var path: = String(UNIT_TEXTURES[tool])
		if ResourceLoader.exists(path):
			texture = ResourceLoader.load(path) as Texture2D
	_texture_cache[tool] = texture
	return texture


func _is_unit_tool(tool: int) -> bool:



	return CommandLayer.unit_tool(tool)


func _format_number(value: int) -> String:
	var source: = str(absi(value))
	var out: = ""
	while source.length() > 3:
		out = "," + source.right(3) + out
		source = source.left(source.length() - 3)
	out = source + out
	return "-" + out if value < 0 else out
