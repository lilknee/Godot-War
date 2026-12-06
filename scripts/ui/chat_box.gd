class_name ChatBox
extends CanvasLayer































static var typing: = false















static var clear_on: bool = not UserArgs.args.has("--oldchatplace")

static var test_on: = false


const LANES: Array[float] = [0.0, 328.0]
const EDGE: Array[float] = [0.0]

const CLEAR_TOP: = 44.0











static var quiet: bool = not UserArgs.args.has("--oldchatlook")
static var _band: StyleBoxTexture = null



static func wide() -> float:
	return 420.0 if quiet else WIDTH


static func line_px() -> int:
	return 13 if quiet else 18



static func line_font() -> Font:
	return MenuStyle.font(560, 14, 0.2)



static func band() -> StyleBoxTexture:
	if _band != null:
		return _band
	var g: = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.02, 0.56, 0.95, 1.0])
	var shade: = Color(0.02, 0.03, 0.04)
	g.colors = PackedColorArray([Color(shade, 0.0), Color(shade, 0.8), Color(shade, 0.72), Color(shade, 0.0), Color(shade, 0.0)])
	var t: = GradientTexture2D.new()
	t.gradient = g
	t.width = 256
	t.height = 4
	t.fill_from = Vector2(0.0, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	_band = StyleBoxTexture.new()
	_band.texture = t

	_band.content_margin_left = 15.0
	_band.content_margin_right = 12.0
	_band.content_margin_top = 3.0
	_band.content_margin_bottom = 4.0
	return _band

const TEAM_TAG: = "§t "
const MARK_TAG: = "§m "
const HELP: = ["/fps  your frame rate and card, to everybody", "/ping  your connection to the host", 
	"/who  who is in", "/here  mark where you are looking", "/report <words>  send RBGames a report", 
	"/clear  empty this box", "TAB  everybody or your team"]

const FADE_AT: = 9.0
const FADE_S: = 1.5
const KEEP: = 200
const IDLE_LINES: = 6
const OPEN_LINES: = 10
const WIDTH: = 520.0
static var TEAM_COLOUR: = [Color(0.5, 0.72, 1.0), Color(1.0, 0.52, 0.44)]



static var FORCE_COLOUR: = [Color(0.6, 0.96, 0.82), Color(1.0, 0.7, 0.86)]
static var TEXT_COLOUR: = Color(0.94, 0.95, 0.96)
static var HINT_COLOUR: = Color(0.7, 0.74, 0.8)

var game: Game = null

var _root: Control
var _panel: PanelContainer
var _list: VBoxContainer
var _input_row: HBoxContainer
var _edit: LineEdit
var _hint: Label

var _lines: Array = []
var _rows: Array[RichTextLabel] = []
var _open: = false
var _dirty: = true
var _connected: Net = null
var _team_only: = false
var _say: Label = null

var _scroll: = 0
var _unread: = 0
var _chip: Button = null
var _chip_word: = ""

var _seen: = {}

var _lift: = Vector2.ZERO

var _squeezed: = false

var _open_most: = OPEN_LINES

var _idle_most: = IDLE_LINES

const LINE_H: = 24.0
var _per: = LINE_H












static var search_on_change: bool = not UserArgs.args.has("--oldchatsearch")

static var looks: = 0
static var searches: = 0
var _room_taken: Array[Rect2] = []
var _room_state: Array = []








static var late_look: bool = not UserArgs.args.has("--oldchatlate")

static var late_moves: = 0


func _ready() -> void :
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	name = "ChatBox"
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)


	_panel = PanelContainer.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.offset_left = 16.0
	_panel.offset_bottom = -200.0
	_panel.offset_top = -200.0
	_panel.custom_minimum_size = Vector2(wide(), 0)
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.02, 0.03, 0.04, 0.0)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	sb.corner_radius_top_left = 4
	sb.corner_radius_top_right = 4
	sb.corner_radius_bottom_left = 4
	sb.corner_radius_bottom_right = 4
	_panel.add_theme_stylebox_override("panel", sb)
	_root.add_child(_panel)

	var col: = VBoxContainer.new()
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_theme_constant_override("separation", 4)
	_panel.add_child(col)

	_list = VBoxContainer.new()
	_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_list.add_theme_constant_override("separation", 2 if quiet else 1)
	col.add_child(_list)

	_input_row = HBoxContainer.new()
	_input_row.add_theme_constant_override("separation", 8)
	_input_row.visible = false
	col.add_child(_input_row)
	var say: = Label.new()
	say.text = "ALL"
	say.add_theme_font_size_override("font_size", 11 if quiet else 17)
	say.add_theme_color_override("font_color", Color(0.83, 0.68, 0.36))
	say.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_input_row.add_child(say)
	_say = say
	_edit = LineEdit.new()
	_edit.max_length = Net.CHAT_MAX
	_edit.custom_minimum_size = Vector2(wide() - 70.0, 26 if quiet else 36)
	_edit.add_theme_font_size_override("font_size", 13 if quiet else 18)
	_edit.placeholder_text = "ENTER sends   ESC cancels   TAB team   /help"
	_edit.context_menu_enabled = false
	_edit.emoji_menu_enabled = false
	_edit.text_submitted.connect(_submit)
	_input_row.add_child(_edit)

	_hint = Label.new()
	_hint.add_theme_font_size_override("font_size", 11 if quiet else 14)
	_hint.add_theme_color_override("font_color", HINT_COLOUR)
	_hint.add_theme_constant_override("outline_size", 5)
	_hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_hint.visible = false
	col.add_child(_hint)

	_chip = Button.new()
	_chip.name = "ChatChip"
	MenuStyle.chip(_chip, "CHAT   T")
	_chip.pressed.connect(open)
	_root.add_child(_chip)
	visible = false


func _enter_tree() -> void :
	if late_look and not RenderingServer.frame_pre_draw.is_connected(_late):
		RenderingServer.frame_pre_draw.connect(_late)





func _late() -> void :
	if not visible or not clear_on or not _in_match():
		return
	var vp: = get_viewport().get_visible_rect().size
	var was: = _lift
	_find_room(Vector2(16.0, vp.y - 200.0), vp)
	if not _open:
		if _squeezed:
			_list.visible = false
		else:
			for i in maxi(_rows.size() - _idle_most, 0):
				(_rows[i] as Control).visible = false
	if _lift == was:
		return
	late_moves += 1
	_panel.offset_left = 16.0 + _lift.x
	_panel.offset_bottom = -200.0 + _lift.y
	_panel.offset_top = _panel.offset_bottom
	var at: = Vector2(_panel.offset_left, vp.y + _panel.offset_bottom + 8.0)
	if _chip.position != at:
		_chip.position = at


func _exit_tree() -> void :
	typing = false
	if RenderingServer.frame_pre_draw.is_connected(_late):
		RenderingServer.frame_pre_draw.disconnect(_late)




func add_line(from_id: int, who: String, team: int, text: String) -> void :
	ChatLog.line(from_id, who, team, text, false, _mode_word())
	if text.begins_with(TEAM_TAG) and (team & 15) != _my_side():
		return
	_lines.append([Time.get_ticks_msec(), from_id, who, team, text])
	while _lines.size() > KEEP:
		_lines.pop_front()
	if not _open:
		_unread += 1
	_dirty = true



func add_system(text: String) -> void :
	ChatLog.line(0, "", 0, text, true, _mode_word())
	_lines.append([Time.get_ticks_msec(), 0, "", 0, text])
	while _lines.size() > KEEP:
		_lines.pop_front()
	_dirty = true


func _my_side() -> int:
	return int(game.player_team) if game != null else 0


func _mode_word() -> String:
	if game == null or game.cfg == null:
		return ""
	return String(MatchConfig.MODE_NAME[clampi(int(game.cfg.mode), 0, MatchConfig.MODE_NAME.size() - 1)])



func active() -> bool:
	if test_on:
		return true
	var s: = Net.session
	if s == null or Net.role == Net.Role.OFF:
		return false
	if Net.is_host():
		for id in s.clients:
			if s.clients[id].stage >= Net.Stage.WAITING:
				return true
		return false
	return s.stage >= Net.Stage.WAITING


func _in_match() -> bool:
	return game != null and game.arena != null and not game._menu_backdrop\
	and game.tester_menu == null and not (game.menu != null and game.menu.visible)


func _on_menu() -> bool:
	return game != null and game.tester_menu != null and is_instance_valid(game.tester_menu)


func open() -> void :
	if _open:
		return
	_open = true
	_unread = 0
	_scroll = 0
	typing = true
	_input_row.visible = true
	_edit.text = ""
	_edit.grab_focus()
	_edit.edit()
	_dirty = true


func close() -> void :
	if not _open:
		return
	_open = false
	typing = false
	_edit.text = ""
	if _edit.has_focus():
		_edit.unedit()
		_edit.release_focus()
	_input_row.visible = false
	_dirty = true


func is_open() -> bool:
	return _open


func _submit(text: String) -> void :
	var t: = text.strip_edges()
	if t.begins_with("/"):
		_command(t)
		close()
		return
	if Net.session != null and t != "":
		Net.session.send_chat((TEAM_TAG + t) if _team_only else t)
	close()



func _command(t: String) -> void :
	var word: = t.get_slice(" ", 0).to_lower()
	var rest: = t.substr(word.length()).strip_edges()
	match word:
		"/help", "/?":
			for h in HELP:
				add_system(h)
		"/fps":

			var q = game.get("quality") if game != null else null
			var fps: = Engine.get_frames_per_second()
			var line: = "%d fps   %.1f ms a frame   %s   %s" % [fps, 1000.0 / maxf(fps, 1.0), 
				String(q.label()) if q != null else "", RenderingServer.get_video_adapter_name()]
			if Net.session != null:
				Net.session.send_chat(line)
		"/ping":
			if Net.is_host():
				add_system("you are the host")
			elif Net.session != null:
				add_system("%d ms to the host" % roundi(float(Net.session.rtt_ms)))
		"/who":
			add_system("in this game: %s" % ", ".join(_people()))
		"/here", "/mark":
			if game != null and game.get("_cam_pivot") != null:
				var p: Vector3 = game._cam_pivot.global_position
				if Net.session != null:
					Net.session.send_chat("%s%d %d" % [MARK_TAG, roundi(p.x), roundi(p.z)])
		"/report":
			if rest == "":
				add_system("/report and your words: what happened, what felt wrong")
			else:
				var shot: = get_viewport().get_texture().get_image()
				var sent: = SentryReport.send_report("CHAT REPORT: %s" % rest, [], shot)
				add_system("report sent to RBGames" if sent else "report saved (reports are off in OPTIONS)")
				PlayLog.note("REPORT", "from the chat: " + rest)
		"/clear":
			_lines.clear()
			_dirty = true
		_:
			add_system("no such command: %s   (/help)" % word)



func _people() -> Array[String]:
	var out: Array[String] = []
	var s: = Net.session
	if s == null:
		return out
	out.append(Net.clean_name(s.my_name) if Net.is_host() else Net.clean_name(s.host_name))
	if Net.is_host():
		for id in s.clients:
			if s.clients[id].stage >= Net.Stage.WAITING:
				out.append(Net.clean_name(str(s.clients[id].name)))
	elif NetLobby.i != null and is_instance_valid(NetLobby.i) and NetLobby.i.lobby != 0:
		for id in NetLobby.i.members:
			var n: = NetLobby.i.name_of(int(id))
			if not out.has(n):
				out.append(n)
	else:

		out.append(Net.clean_name(s.my_name))
	return out



func _note_people() -> void :
	var s: = Net.session
	if s == null or not Net.is_host():
		return
	var now: = {}
	for id in s.clients:
		if s.clients[id].stage >= Net.Stage.WAITING:
			now[id] = Net.clean_name(str(s.clients[id].name))
	for id in now:
		if not _seen.has(id):
			add_system("%s joined" % now[id])
	for id in _seen:
		if not now.has(id):
			add_system("%s left" % _seen[id])
	_seen = now


func _process(_delta: float) -> void :
	if Net.session != null and _connected != Net.session:
		_connected = Net.session
		Net.session.chat.connect(add_line)
	var up: = active() and (_in_match() or _on_menu())
	if not up:
		if _open:
			close()
		visible = false
		return
	visible = true
	if Engine.get_process_frames() % 30 == 0:
		_note_people()


	var vp: = get_viewport().get_visible_rect().size
	var sandbox_fight: bool = game != null and game.get("sandbox") != null and game.sandbox.fighting()
	var left: = 640.0 if _on_menu() else (560.0 if sandbox_fight else 16.0)
	var foot: = -64.0 if sandbox_fight else -200.0

	if clear_on and _in_match():

		left = 16.0
		foot = -200.0




		_find_room(Vector2(left, vp.y + foot), vp)
		left += _lift.x
		foot += _lift.y
	else:
		_lift = Vector2.ZERO
		_squeezed = false
	_panel.offset_left = left
	_panel.offset_bottom = foot
	_panel.offset_top = _panel.offset_bottom
	_chip.visible = not _open
	var word: = "CHAT   T" if _unread == 0 else "CHAT   %d NEW" % _unread
	if _chip_word != word:

		_chip_word = word
		_chip.text = word
		_chip.size = Vector2(_chip.get_minimum_size().x + 6.0, 24.0)
	var at: = Vector2(_panel.offset_left, vp.y + _panel.offset_bottom + 8.0)
	if _chip.position != at:
		_chip.position = at

	if _open and game != null and game.pause_menu != null and is_instance_valid(game.pause_menu)\
	and game.pause_menu.is_open:
		close()

	if not _open and not _dirty and _rows.is_empty():
		return
	_redraw()





func _find_room(home: Vector2, vp: Vector2) -> void :
	var view: = Rect2(Vector2.ZERO, vp)
	var taken: = ScreenFit.standing(get_tree().root, view, self)


	var state: = [home, vp, _chip.size.x, _open, _panel.size.y, _open_most, _rows.size(), _list.visible, _idle_most, 
		_squeezed]
	looks += 1
	if search_on_change and state == _room_state and taken == _room_taken:
		return
	_room_state = state
	_room_taken = taken
	searches += 1
	var span: = wide() + 20.0
	var lanes: = PackedFloat32Array(LANES)
	var edge: = PackedFloat32Array(EDGE)
	var chip: = Rect2(home.x, home.y + 8.0, maxf(_chip.size.x, 40.0), 24.0)
	if _open:


		var tall: = _panel.size.y
		var box: = Rect2(home.x, home.y - tall, span, tall)
		var at: = ScreenFit.room_for(box, taken, edge, CLEAR_TOP)
		_squeezed = false
		if at != Vector2.INF:
			_lift = at
		elif _open_most > 0:
			_open_most = 3 if _open_most > 3 else 0
			_dirty = true
		else:
			at = ScreenFit.room_for(box, taken, lanes, CLEAR_TOP)
			_lift = at if at != Vector2.INF else Vector2.ZERO
		return
	_open_most = OPEN_LINES







	if _rows.is_empty():
		_per = LINE_H
	elif _list.visible:
		_per = maxf(_per, (_panel.size.y - 16.0) / float(_rows.size()))
	var was_most: = _idle_most
	var was_squeezed: = _squeezed
	var found: = false
	for n: int in [IDLE_LINES, 3, 1]:
		var tall: = 16.0 + _per * float(n)
		var at: = ScreenFit.room_for(Rect2(home.x, home.y - tall, span, tall).merge(chip), taken, edge, CLEAR_TOP)
		if at != Vector2.INF:
			_idle_most = n
			_squeezed = false
			_lift = at
			found = true
			break
	if not found:
		_squeezed = true
		var alone: = ScreenFit.room_for(chip, taken, lanes, CLEAR_TOP)
		_lift = alone if alone != Vector2.INF else Vector2.ZERO
	if _idle_most != was_most or _squeezed != was_squeezed:
		_dirty = true





func room_said() -> String:
	var vp: = get_viewport().get_visible_rect().size
	var view: = Rect2(Vector2.ZERO, vp)
	var taken: = ScreenFit.standing(get_tree().root, view, self)
	var home: = Vector2(16.0, vp.y - 200.0)
	var state: = [home, vp, _chip.size.x, _open, _panel.size.y, _open_most, _rows.size(), _list.visible, _idle_most, 
		_squeezed]
	var lines: = lines_rect()
	var met: = 0
	for t in taken:
		if lines.has_area() and t.intersects(lines):
			met += 1
	return "chat: lift %s, squeezed %s, most %d, open %s, rows %d, a line %.1f px, lines %s, chip %s; its last search's state is %s now and the rects it read are %s (%d now, %d then, %d of them under its lines); %d looks, %d searches, the search %s; in a match %s" % [
		str(_lift), str(_squeezed), _idle_most, str(_open), _rows.size(), _per, str(lines), str(chip_rect()), 
		"the same" if state == _room_state else "NOT the same", "the same" if taken == _room_taken else "NOT the same", 
		taken.size(), _room_taken.size(), met, looks, searches, 
		"only on a change" if search_on_change else "every look", str(_in_match())]



func chip_rect() -> Rect2:
	return _chip.get_global_rect()



func lines_rect() -> Rect2:
	return _panel.get_global_rect() if (_open or (_list.visible and not _rows.is_empty())) else Rect2()



func squeezed() -> bool:
	return _squeezed


func _redraw() -> void :
	var now: = Time.get_ticks_msec()
	var show: Array = []
	var alpha: Array = []
	var last: = maxi(_lines.size() - (_scroll if _open else 0), 0)
	var first: = maxi(last - (_open_most if _open else _idle_most), 0)
	for i in range(first, last):
		var age: = float(now - int(_lines[i][0])) / 1000.0
		var a: = 1.0 if _open else clampf(1.0 - (age - FADE_AT) / FADE_S, 0.0, 1.0)
		if a > 0.0:
			show.append(_lines[i])
			alpha.append(a)
	if _dirty or show.size() != _rows.size():
		_dirty = false
		for r in _rows:
			_list.remove_child(r)
			r.queue_free()
		_rows.clear()
		for l in show:
			var r: = RichTextLabel.new()
			r.bbcode_enabled = false
			r.fit_content = true
			r.scroll_active = false
			r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			r.custom_minimum_size = Vector2(wide(), 0)
			r.mouse_filter = Control.MOUSE_FILTER_PASS if _open else Control.MOUSE_FILTER_IGNORE
			r.meta_clicked.connect(_on_meta)
			r.add_theme_font_size_override("normal_font_size", line_px())
			r.add_theme_constant_override("outline_size", 0 if quiet else 6)
			if quiet:

				r.add_theme_font_override("normal_font", line_font())
				r.add_theme_stylebox_override("normal", band())
				r.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
				r.add_theme_constant_override("shadow_offset_x", 0)
				r.add_theme_constant_override("shadow_offset_y", 1)
				r.add_theme_constant_override("shadow_outline_size", 0)
			r.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
			var tf: = int(l[3])
			var text: = str(l[4])
			if _open:
				var age: = int((Time.get_ticks_msec() - int(l[0])) / 1000)
				r.push_color(Color(HINT_COLOUR, 0.7))
				r.add_text("%d:%02d  " % [age / 60, age % 60] if age < 3600 else "%dh  " % (age / 3600))
				r.pop()
			if int(l[1]) == 0:

				r.push_color(HINT_COLOUR)
				r.add_text(text)
				r.pop()
			else:

				var name_col: Color = TEAM_COLOUR[clampi(tf & 15, 0, 1)]
				if Game.three_sides:
					name_col = (Game.TEAM_ACCENT[clampi(tf & 15, 0, Game.TEAM_ACCENT.size() - 1)] as Color).lerp(Color.WHITE, 0.3)
				r.push_color(PlayerColour.of(tf & 15, tf >> 4).lerp(Color.WHITE, 0.3) if (tf >> 4) > 0 or Hunt.on else name_col)
				if text.begins_with(TEAM_TAG):
					r.add_text("(team) ")
					text = text.trim_prefix(TEAM_TAG)
				r.add_text(str(l[2]) + ": ")
				r.pop()
				if text.begins_with(MARK_TAG):
					var xz: = text.trim_prefix(MARK_TAG).split(" ")
					r.push_color(TEXT_COLOUR)
					r.add_text("marked a spot  ")
					r.pop()
					r.push_meta("%s,%s" % [xz[0], xz[1] if xz.size() > 1 else "0"])
					r.push_color(Color(0.83, 0.68, 0.36))
					r.add_text("LOOK")
					r.pop()
					r.pop()
				else:
					r.push_color(TEXT_COLOUR)
					r.add_text(text)
					r.pop()
			_list.add_child(r)
			_rows.append(r)
	for i in _rows.size():

		var up: = 1.0
		if quiet and not _open and _rows.size() > 1:
			up = 0.76 + 0.24 * float(i) / float(_rows.size() - 1)
		_rows[i].modulate.a = float(alpha[i]) * up
	var sb: = _panel.get_theme_stylebox("panel") as StyleBoxFlat
	if sb != null:
		sb.bg_color.a = 0.55 if _open else 0.0
		if quiet:

			sb.content_margin_left = 10.0 if _open else 0.0
			sb.content_margin_right = 10.0 if _open else 0.0
	_hint.visible = _open
	if _open:
		_hint.text = ("to your side" if _team_only else "to %s" % _audience())\
		+ ("      reading back, PAGE DOWN for the newest" if _scroll > 0 else "")
		_say.text = "TEAM" if _team_only else "ALL"
	_list.visible = not _rows.is_empty() and (_open or not _squeezed)


func _audience() -> String:
	var s: = Net.session
	if s == null:
		return "everybody"
	if Net.is_host():
		var names: Array[String] = []
		for id in s.clients:
			if s.clients[id].stage >= Net.Stage.WAITING:
				names.append(Net.clean_name(str(s.clients[id].name)))
		return ", ".join(names)
	return Net.clean_name(s.host_name)




func _input(e: InputEvent) -> void :
	if not (e is InputEventKey) or not visible:
		return
	var k: = e as InputEventKey
	if _open:
		if k.pressed and k.keycode == KEY_ESCAPE:
			close()
			get_viewport().set_input_as_handled()
		elif k.pressed and k.keycode == KEY_TAB:
			_team_only = not _team_only
			_dirty = true
			get_viewport().set_input_as_handled()
		elif k.pressed and (k.keycode == KEY_PAGEUP or k.keycode == KEY_PAGEDOWN):
			_scroll = clampi(_scroll + (OPEN_LINES - 2) * (1 if k.keycode == KEY_PAGEUP else -1), 0, 
				maxi(_lines.size() - OPEN_LINES, 0))
			_dirty = true
			get_viewport().set_input_as_handled()
		return
	if not k.pressed or k.echo or k.alt_pressed or k.ctrl_pressed or k.meta_pressed:
		return
	var f: = get_viewport().gui_get_focus_owner()
	if f is LineEdit or f is TextEdit:
		return
	var want: = false
	if _in_match():
		if game.pause_menu != null and is_instance_valid(game.pause_menu) and game.pause_menu.is_open:
			return
		if game.match_over:
			return
		want = k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER\
		or (k.keycode == KEY_T and game.locked)
	elif _on_menu():
		want = k.keycode == KEY_T
	if want:
		open()
		get_viewport().set_input_as_handled()




func _unhandled_key_input(_e: InputEvent) -> void :
	if _open:
		get_viewport().set_input_as_handled()


func _unhandled_input(e: InputEvent) -> void :
	if _open and e is InputEventKey:
		get_viewport().set_input_as_handled()

	if _open and e is InputEventMouseButton and e.pressed and _panel.get_global_rect().has_point(
			get_viewport().get_mouse_position()):
		var mb: = e as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_scroll = clampi(_scroll + (1 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else -1), 0, 
				maxi(_lines.size() - OPEN_LINES, 0))
			_dirty = true
			get_viewport().set_input_as_handled()



func _on_meta(meta) -> void :
	var xz: = String(meta).split(",")
	if game != null and xz.size() == 2 and game.has_method("look_at_ground"):
		game.look_at_ground(Vector3(float(xz[0]), 0.0, float(xz[1])))
