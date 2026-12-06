class_name ClipSharePanel
extends CanvasLayer





















const W: = 560.0
const LAYER: = 49

const RELOOK_S: = 5.0

static var _open: ClipSharePanel = null

var game: Node = null
var share: ClipShare = null

var _root: Control
var _col: VBoxContainer
var _buttons: Array[Button] = []
var _focus: = 0

var _view: = ""
var _picked: = {}

var _title: = ""
var _field: LineEdit = null
var _fill: ColorRect = null
var _line: Label = null
var _rate: Label = null
var _relook: = 0.0
var _list_stamp: = ""



static func open(from: Node) -> void :
	if _open != null and is_instance_valid(_open):
		return
	var p: = ClipSharePanel.new()
	p.name = "ClipSharePanel"
	p.game = from.get_tree().current_scene
	_open = p
	from.get_tree().root.add_child(p)


static func is_open() -> bool:
	return _open != null and is_instance_valid(_open)





static func stage(game: Node) -> void :
	if game == null or not ClipShare.usable():
		print("[clips] --cliptest: no wall named (give --clipswall=URL)")
		return
	await game.get_tree().create_timer(3.0).timeout
	if not is_instance_valid(game) or is_open():
		return
	var card: Variant = game.get("pause_menu")
	if card == null or not is_instance_valid(card):
		game.call("_open_pause_menu")
		card = game.get("pause_menu")
	card.call("open")
	open(card as Node)
	print("[clips] --cliptest: the share card is up")


func _ready() -> void :
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	share = ClipShare.new()
	share.name = "ClipShare"
	share.game = game
	add_child(share)
	share.changed.connect(_on_changed)

	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	_root.add_child(MenuStyle.vignette(0.55))
	var centre: = CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(centre)
	var panel: = PanelContainer.new()
	MenuStyle.pane_panel(panel, 30.0, Color(MenuStyle.ACCENT, 0.32))
	centre.add_child(panel)
	_col = VBoxContainer.new()
	_col.add_theme_constant_override("separation", 4)
	_col.custom_minimum_size = Vector2(W, 0)
	panel.add_child(_col)

	var why: = ClipShare.refused_now(game)
	if why != "":
		_show_refused(why)
	else:
		_show_list()


func _exit_tree() -> void :
	PlayLog.typing = false
	if _open == self:
		_open = null


func close() -> void :
	if share != null:
		share.stop()
	queue_free()




func _clear(title: String) -> void :
	for c in _col.get_children():
		_col.remove_child(c)
		c.queue_free()
	_buttons.clear()
	_field = null
	_fill = null
	_line = null
	_rate = null
	var head: = MenuStyle.heading(title, MenuStyle.INK)
	head.add_theme_font_override("font", MenuStyle.font(650, 14, 3.0))
	_col.add_child(_inset(head))
	_col.add_child(MenuStyle.gap(8))
	_col.add_child(MenuStyle.rule(0.0, Color(1, 1, 1, 0.1)))
	_col.add_child(MenuStyle.gap(10))



func _inset(c: Control) -> Control:
	var m: = MarginContainer.new()
	m.add_theme_constant_override("margin_left", 14)
	m.add_theme_constant_override("margin_right", 14)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(c)
	return m


func _say(text: String, colour: = MenuStyle.DIM) -> Label:
	var l: = MenuStyle.note(text, colour, W - 28.0)
	_col.add_child(_inset(l))
	return l


func _wire(b: Button, cb: Callable) -> void :
	b.pressed.connect(cb)
	b.focus_entered.connect( func() -> void : _focus = _buttons.find(b))
	b.mouse_entered.connect( func() -> void : b.grab_focus())
	_col.add_child(b)
	_buttons.append(b)


func _item(text: String, cb: Callable) -> Button:
	var b: = MenuStyle.item(text, W, true)
	_wire(b, cb)
	return b


func _grab(k: int) -> void :
	if _buttons.is_empty():
		return
	_focus = wrapi(k, 0, _buttons.size())
	_buttons[_focus].grab_focus()


static func _size_words(bytes: int) -> String:
	if bytes >= 1000000000:
		return "%.1f GB" % (float(bytes) / 1000000000.0)
	return "%d MB" % maxi(1, roundi(float(bytes) / 1000000.0))


static func _age_words(at: int) -> String:
	var s: int = maxi(0, int(Time.get_unix_time_from_system()) - at)
	if s < 90:
		return "just now"
	if s < 3600:
		return "%d min ago" % (s / 60)
	if s < 86400:
		var hrs: int = s / 3600
		return "%d hour%s ago" % [hrs, "" if hrs == 1 else "s"]
	var days: int = s / 86400
	return "%d day%s ago" % [days, "" if days == 1 else "s"]


static func _short(name: String, most: = 34) -> String:
	return name if name.length() <= most else name.left(most - 1) + "…"




func _show_refused(why: String) -> void :
	_view = "refused"
	_clear("Share a clip")
	_say(why)
	_col.add_child(MenuStyle.gap(10))
	_item("CLOSE", close)
	_grab(0)


func _show_list() -> void :
	_view = "list"
	_relook = RELOOK_S
	var found: = ClipShare.recent()
	_list_stamp = _stamp(found)
	_clear("Share a clip")
	if found.is_empty():
		_say("No recordings found on this computer yet. Record a match with any recorder and it shows up here, or pick a file.")
	else:
		_say("Your newest recordings. Pick one and it goes on Defilade Clips at full quality.")
	_col.add_child(MenuStyle.gap(6))
	for rec in found:
		var row: = MenuStyle.option_row(_short(String(rec["name"])), "%s  ·  %s" % [_size_words(int(rec["bytes"])), _age_words(int(rec["at"]))], W)
		_wire(row, _pick.bind(rec))
	_col.add_child(MenuStyle.gap(8))
	_col.add_child(MenuStyle.rule(0.0, Color(1, 1, 1, 0.07)))
	_col.add_child(MenuStyle.gap(8))
	if DisplayServer.has_feature(DisplayServer.FEATURE_NATIVE_DIALOG_FILE):
		_item("BROWSE FOR A FILE", _choose)
	_item("CLOSE", close)
	_grab(0)


func _stamp(found: Array[Dictionary]) -> String:
	var parts: = PackedStringArray()
	for rec in found:
		parts.append("%s:%d" % [String(rec["path"]), int(rec["bytes"])])
	return "|".join(parts)


func _choose() -> void :
	var start: = OS.get_system_dir(OS.SYSTEM_DIR_MOVIES)
	DisplayServer.file_dialog_show("Choose a recording", start, "", false, DisplayServer.FILE_DIALOG_MODE_OPEN_FILE, 
		PackedStringArray(["*.mp4,*.mov,*.webm,*.mkv,*.m4v;Videos"]), _chosen)


func _chosen(ok: bool, paths: PackedStringArray, _filter: int) -> void :
	if not ok or paths.is_empty() or not is_inside_tree() or _view != "list":
		return
	var path: = paths[0]
	if not ClipShare.EXTS.has(path.get_extension().to_lower()):
		return
	_pick({"path": path, "name": path.get_file(), "at": FileAccess.get_modified_time(path), "bytes": FileAccess.get_size(path)})


func _pick(rec: Dictionary) -> void :
	_picked = rec
	_view = "name"
	_clear("Share a clip")
	_say("%s  ·  %s" % [_short(String(rec["name"]), 46), _size_words(int(rec["bytes"]))], MenuStyle.MUTE)
	_col.add_child(MenuStyle.gap(8))
	_col.add_child(_inset(MenuStyle.heading("Title", MenuStyle.SECTION_INK)))
	_col.add_child(MenuStyle.gap(4))
	_field = MenuStyle.field("what happens in it?", W)
	_field.max_length = 90
	_field.text = ClipShare.title_of(String(rec["name"]))
	_field.focus_entered.connect( func() -> void : PlayLog.typing = true)
	_field.focus_exited.connect( func() -> void : PlayLog.typing = false)
	_col.add_child(_field)
	_col.add_child(MenuStyle.gap(12))
	_item("UPLOAD", _upload)
	_item("BACK", _show_list)
	_field.grab_focus()
	_field.select_all()


func _upload() -> void :
	if _picked.is_empty() or share.busy():
		return
	_title = _field.text.strip_edges() if _field != null and is_instance_valid(_field) else ClipShare.title_of(String(_picked["name"]))
	PlayLog.typing = false
	share.send(String(_picked["path"]), _title)


func _on_changed() -> void :
	var s: = share.state
	var want: = "linking" if s == ClipShare.State.LINKING else ("done" if s == ClipShare.State.DONE else ("failed" if s == ClipShare.State.FAILED else "sending"))
	if s == ClipShare.State.IDLE:

		if _view == "linking" or _view == "sending":
			_show_list()
		return
	if want != _view:
		_view = want
		if want == "linking":
			_show_linking()
		elif want == "sending":
			_show_sending()
		elif want == "done":
			_show_done()
		else:
			_show_failed()
	_progress()


func _show_linking() -> void :
	_clear("Link the game, once")
	var c: = Label.new()
	c.text = share.code
	c.add_theme_font_override("font", MenuStyle.font(700, 32, 8.0))
	c.add_theme_font_size_override("font_size", 38)
	c.add_theme_color_override("font_color", MenuStyle.ACCENT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_col.add_child(_inset(c))
	_col.add_child(MenuStyle.gap(6))
	_say("A page of Defilade Clips has opened with this code. Sign in through Steam there and press LINK THIS GAME. It is asked once: after this, sharing is one press.")
	_col.add_child(MenuStyle.gap(10))
	_item("OPEN THE PAGE AGAIN", func() -> void : share.open_url(share.link_url))
	_item("CANCEL", func() -> void : share.stop())
	_grab(1)


func _show_sending() -> void :
	_clear("Uploading")
	_say(_title if _title != "" else _short(String(_picked.get("name", "")), 46), MenuStyle.INK)
	_col.add_child(MenuStyle.gap(10))
	var track: = Control.new()
	track.custom_minimum_size = Vector2(W - 28.0, 3)
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back: = ColorRect.new()
	back.color = Color(1, 1, 1, 0.09)
	back.set_anchors_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_child(back)
	_fill = ColorRect.new()
	_fill.color = MenuStyle.ACCENT
	_fill.size = Vector2(0, 3)
	_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_child(_fill)
	_col.add_child(_inset(track))
	_col.add_child(MenuStyle.gap(8))
	var words: = HBoxContainer.new()
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_line = MenuStyle.note("Starting", MenuStyle.DIM)
	_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_child(_line)
	_rate = MenuStyle.note("", MenuStyle.MUTE)
	words.add_child(_rate)
	_col.add_child(_inset(words))
	_col.add_child(MenuStyle.gap(12))
	_item("CANCEL", func() -> void : share.stop())
	_grab(0)


func _show_done() -> void :
	_clear("On Defilade Clips")
	_say("Your clip is on Defilade Clips%s." % ((" as " + share.who) if share.who != "" else ""), MenuStyle.INK)
	_col.add_child(MenuStyle.gap(10))
	_item("WATCH IT", func() -> void : share.open_page(share.clip_path))
	var copy: = _item("COPY THE LINK", func() -> void : pass)
	copy.pressed.connect(_copy_link.bind(copy))
	_item("SHARE ANOTHER", _show_list)
	_item("CLOSE", close)
	_grab(0)


func _show_failed() -> void :
	_clear("Not sent")
	_say(share.error if share.error != "" else "The clip did not go up.", MenuStyle.WARN)
	_col.add_child(MenuStyle.gap(10))
	if not _picked.is_empty():
		_item("TRY AGAIN", _upload_again)
	_item("BACK", _show_list)
	_item("CLOSE", close)
	_grab(0)


func _upload_again() -> void :
	share.send(String(_picked["path"]), _title)


func _copy_link(b: Button) -> void :
	DisplayServer.clipboard_set(share.clip_url)
	b.text = "LINK COPIED"


func _progress() -> void :
	if _fill == null or not is_instance_valid(_fill) or share.state != ClipShare.State.SENDING or share.total <= 0:
		return
	var gone: int = share.sent_shown()
	var part: float = clampf(float(gone) / maxf(1.0, float(share.total)), 0.0, 1.0)
	_fill.size = Vector2((W - 28.0) * part, 3)
	_line.text = "%d%%   %s of %s" % [int(part * 100.0), _size_words(gone), _size_words(share.total)]
	if share.speed > 0.0:
		var left: float = float(share.total - gone) / share.speed
		_rate.text = "%.1f MB/s%s" % [share.speed / 1000000.0, ("   about %d min left" % ceili(left / 60.0)) if left > 90.0 else (("   about %d s left" % ceili(left)) if left > 1.0 else "")]


func _process(delta: float) -> void :
	if share == null:
		return
	if share.state == ClipShare.State.SENDING:
		_progress()
	elif _view == "list":

		_relook -= delta
		if _relook <= 0.0:
			_relook = RELOOK_S
			if _stamp(ClipShare.recent()) != _list_stamp:
				_show_list()


func _input(e: InputEvent) -> void :
	if not (e is InputEventKey):
		return
	var k: = e as InputEventKey
	var typing: bool = _field != null and is_instance_valid(_field) and _field.has_focus()
	if k.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if k.pressed and not k.echo:
			_escape()
		return
	if typing:
		if k.pressed and not k.echo and (k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER):
			get_viewport().set_input_as_handled()
			_upload()
		elif k.pressed and not k.echo and (k.keycode == KEY_UP or k.keycode == KEY_DOWN or k.keycode == KEY_TAB):
			get_viewport().set_input_as_handled()
			_grab(0)
		return

	get_viewport().set_input_as_handled()
	if not k.pressed or k.echo:
		return
	if k.keycode == KEY_UP or k.keycode == KEY_W:
		_grab(_focus - 1)
	elif k.keycode == KEY_DOWN or k.keycode == KEY_S or k.keycode == KEY_TAB:
		_grab(_focus + 1)
	elif k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER or k.keycode == KEY_SPACE:
		if _focus >= 0 and _focus < _buttons.size():
			_buttons[_focus].pressed.emit()


func _escape() -> void :
	if share.busy():
		share.stop()
	elif _view == "name":
		_show_list()
	else:
		close()
