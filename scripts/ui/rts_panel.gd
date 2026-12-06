class_name RtsPanel
extends CanvasLayer







































const TOGGLE_KEY: = KEY_R
const TOGGLE_ALT: = KEY_F3





const LAYER: = 38

const WIDTH: = 520
const LABEL_W: = 236
const NUM_W: = 96

const EXPORT_PATH: = "user://rts_settings.txt"






static var typing: = false

var game: Node = null

var _open: = false
var _built: = false
var _panel: PanelContainer
var _list: VBoxContainer
var _scroll: ScrollContainer
var _search: LineEdit
var _status: Label

var _rows: = {}

var _entries: Array[Dictionary] = []


func _ready() -> void :
	layer = LAYER


	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_build_shell()


	if game != null and bool(game.get("locked")):
		set_process_unhandled_key_input(false)


func setup(g: Node) -> void :
	game = g













func _rebuild_registry() -> void :
	_entries.clear()
	for e in RtsSettings.SPEC:
		_entries.append(e)
	for t in CommandLayer.TOOL_NAME.size():
		_entries.append({
			"id": "cost_%d" % t, 
			"tool": t, 
			"group": "prices", 
			"label": CommandLayer.name_of(t).to_lower(), 
			"lo": 0.0, 
			"hi": 800.0, 
			"kind": RtsSettings.Kind.INT, 
			"live": true, 
			"where": "CommandLayer.TOOL_COST[%d]" % t, 
		})


func _value(e: Dictionary) -> float:
	if e.has("tool"):
		return RtsSettings.cost(int(e.tool))
	return float(RtsSettings.i().get(String(e.id)))


func _default(e: Dictionary) -> float:
	if e.has("tool"):
		return float(CommandLayer.TOOL_COST[int(e.tool)])
	return float(RtsSettings.code_value(String(e.id)))


func _set_value(e: Dictionary, v: float) -> void :
	if int(e.kind) == RtsSettings.Kind.INT:
		v = round(v)
	v = clampf(v, float(e.lo), float(e.hi))





	var before: float = _value(e)
	if e.has("tool"):
		var costs: = RtsSettings.i().tool_cost
		costs[int(e.tool)] = v
		RtsSettings.i().tool_cost = costs
	else:
		RtsSettings.i().set(String(e.id), int(v)\
		if int(e.kind) == RtsSettings.Kind.INT else v)
	_on_changed(e, before)










func _on_changed(e: Dictionary, before: = NAN) -> void :
	if game == null or game.cfg == null:
		return
	match String(e.id):
		"start_supply":
			game.cfg.rts_supply = RtsSettings.i().start_supply
		"delivery_interval":
			game.cfg.rts_delivery = RtsSettings.i().delivery_interval





	if not is_nan(before) and not e.has("tool"):
		game.apply_rts_live(String(e.id), before)






func _build_shell() -> void :
	var root: = Control.new()




	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var pan: = PanelContainer.new()




	pan.anchor_left = 0.0
	pan.anchor_right = 0.0
	pan.anchor_top = 0.0
	pan.anchor_bottom = 1.0
	pan.offset_left = 0.0
	pan.offset_right = float(WIDTH)
	pan.mouse_filter = Control.MOUSE_FILTER_STOP
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.075, 0.07, 0.062, 0.94)
	sb.border_color = Color(0.4, 0.34, 0.24, 0.9)
	sb.border_width_right = 1
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	pan.add_theme_stylebox_override("panel", sb)
	root.add_child(pan)
	_panel = pan

	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 3)
	pan.add_child(col)

	var head: = HBoxContainer.new()
	col.add_child(head)
	var title: = Label.new()
	title.text = "RTS · BALANCE"
	title.add_theme_color_override("font_color", Color(0.95, 0.8, 0.46))
	head.add_child(title)
	var gap: = Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(gap)
	for spec in [["EXPORT", _on_export], ["RESET", _on_reset_all], 
			["✕", _on_close]]:
		var b: = Button.new()
		b.text = spec[0]
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(spec[1])
		head.add_child(b)

	_search = LineEdit.new()
	_search.placeholder_text = "filter…"
	_search.text_changed.connect( func(_t: String) -> void : _apply_filter())
	col.add_child(_search)

	_status = Label.new()
	_status.add_theme_font_size_override("font_size", 11)
	_status.add_theme_color_override("font_color", Color(0.66, 0.64, 0.58))
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(_status)

	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(_scroll)

	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 1)
	_scroll.add_child(_list)


func _rebuild() -> void :
	_rebuild_registry()
	for c in _list.get_children():
		c.queue_free()
	_rows.clear()
	var group: = ""
	for e in _entries:
		if String(e.group) != group:
			group = String(e.group)
			_list.add_child(_group_header(group))
		var row: = _make_row(e)
		_list.add_child(row)
		_rows[String(e.id)] = {"row": row, "group": group, 
			"label": String(e.label)}
	_built = true
	_apply_filter()
	_update_status()


func _group_header(g: String) -> Control:
	var l: = Label.new()
	l.text = "  " + g.to_upper()
	l.add_theme_font_size_override("font_size", 11)
	l.add_theme_color_override("font_color", Color(0.95, 0.8, 0.46, 0.85))
	l.custom_minimum_size = Vector2(0, 22)
	l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	return l


func _make_row(e: Dictionary) -> Control:
	var box: = HBoxContainer.new()
	box.add_theme_constant_override("separation", 4)

	var lab: = Label.new()
	lab.text = String(e.label)
	lab.custom_minimum_size = Vector2(LABEL_W, 0)
	lab.clip_text = true
	lab.tooltip_text = "%s\n%s" % [String(e.where), 
		"live" if bool(e.get("live", true)) else "takes effect next match"]




	if not bool(e.get("live", true)):
		lab.add_theme_color_override("font_color", Color(0.62, 0.6, 0.55))
	box.add_child(lab)

	var spin: = SpinBox.new()
	spin.min_value = float(e.lo)
	spin.max_value = float(e.hi)




	spin.step = 1.0 if int(e.kind) == RtsSettings.Kind.INT\
	else DevPanel._nice_step(float(e.lo), float(e.hi), 0.0)
	spin.custom_minimum_size = Vector2(NUM_W, 0)
	spin.value = _value(e)
	spin.value_changed.connect( func(v: float) -> void :
		_set_value(e, v)
		_update_status())
	box.add_child(spin)

	var slide: = HSlider.new()
	slide.min_value = float(e.lo)
	slide.max_value = float(e.hi)
	slide.step = spin.step
	slide.value = _value(e)
	slide.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slide.focus_mode = Control.FOCUS_NONE
	slide.value_changed.connect( func(v: float) -> void :
		spin.value = v)


	spin.value_changed.connect( func(v: float) -> void : slide.value = v)
	box.add_child(slide)






	lab.mouse_filter = Control.MOUSE_FILTER_STOP
	lab.gui_input.connect( func(ev: InputEvent) -> void :
		var mb: = ev as InputEventMouseButton
		if mb != null and mb.double_click and mb.button_index == MOUSE_BUTTON_LEFT:
			spin.value = _default(e))
	return box


func _apply_filter() -> void :
	var q: = _search.text.strip_edges().to_lower()
	var group: = ""
	var shown: = 0
	for c in _list.get_children():
		var lbl: = c as Label
		if lbl != null:
			group = lbl.text.strip_edges().to_lower()
			continue
		var id: = ""
		for k in _rows.keys():
			if _rows[k].row == c:
				id = k
				break
		if id == "":
			continue
		var r: Dictionary = _rows[id]
		var ok: = q == "" or String(r.label).contains(q)\
		or String(r.group).contains(q)
		(c as Control).visible = ok
		if ok:
			shown += 1


	var last_header: Label = null
	var any: = false
	for c in _list.get_children():
		var lbl2: = c as Label
		if lbl2 != null:
			if last_header != null:
				last_header.visible = any
			last_header = lbl2
			any = false
			continue
		if (c as Control).visible:
			any = true
	if last_header != null:
		last_header.visible = any
	_shown = shown
	_update_status()


var _shown: = 0


func _update_status() -> void :
	var changed: = 0
	for e in _entries:
		if absf(_value(e) - _default(e)) > 0.0005:
			changed += 1
	var cap: = "-"
	var trucks: = "-"
	if game != null and game.get("supply") != null:
		var net = game.supply
		var v = game.get("player_team")
		var pt: int = v if v is int else 0
		cap = "%.0f / %.0f" % [net.force_used(pt), net.force_cap(pt)]\
		if RtsSettings.i().unit_cap_on or MenCap.on() else "%.0f (no cap)" % net.force_used(pt)
		trucks = "%d / %d" % [net.trucks_bought(pt), net.truck_cap(pt)]
	_status.text = "%d rows · %d changed · your force %s · extra lorries %s"\
	%[_shown, changed, cap, trucks]










func _export_text() -> String:
	var out: = "# RTS balance -- %s\n" % Time.get_datetime_string_from_system()
	var group: = ""
	var n: = 0
	for e in _entries:
		var v: = _value(e)
		var was: = _default(e)
		if absf(v - was) <= 0.0005:
			continue
		if String(e.group) != group:
			group = String(e.group)
			out += "\n# --- %s ---\n" % group
		var fmt: = "%d" if int(e.kind) == RtsSettings.Kind.INT else "%.4f"
		out += ("%s = " + fmt + "    # was " + fmt + "  ·  %s\n")\
		%[String(e.label), v, was, String(e.where)]
		n += 1
	if n == 0:
		return "# nothing changed from what the source produces\n"
	return out


func _on_export() -> void :
	var txt: = _export_text()
	DisplayServer.clipboard_set(txt)
	var f: = FileAccess.open(EXPORT_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(txt)
	print(txt)
	_status.text = "exported to the clipboard and %s" % EXPORT_PATH


func export_now() -> String:
	if not _built:
		_rebuild()
	return _export_text()


func _on_reset_all() -> void :






	var before: Dictionary = {}
	for e in RtsSettings.SPEC:
		before[String(e.id)] = float(RtsSettings.i().get(String(e.id)))
	RtsSettings.reset_all()
	_on_changed({"id": "start_supply"}, float(before.get("start_supply", NAN)))
	_on_changed({"id": "delivery_interval"}, 
		float(before.get("delivery_interval", NAN)))
	for id in RtsSettings.LIVE_STATE:
		if id == "start_supply":
			continue
		_on_changed({"id": id}, float(before.get(id, NAN)))
	_rebuild()


func _on_close() -> void :
	set_open(false)












func _unhandled_key_input(e: InputEvent) -> void :
	var k: = e as InputEventKey
	if k == null or k.echo or not k.pressed:
		return


	if k.keycode == TOGGLE_KEY and WAY_BACK_DRAG.claims_r(game):
		return
	if k.keycode == TOGGLE_KEY or k.keycode == TOGGLE_ALT:
		set_open( not _open)
		get_viewport().set_input_as_handled()


const WAY_BACK_DRAG: = preload("res://scripts/ui/way_back_drag.gd")


func set_open(on: bool) -> void :
	_open = on
	visible = on
	if not on:
		typing = false
		return
	if not _built:
		_rebuild()
	else:
		_refresh_values()
		_update_status()





func _refresh_values() -> void :
	for e in _entries:
		var r: Dictionary = _rows.get(String(e.id), {})
		var row: = r.get("row") as Control
		if row == null:
			continue
		for c in row.get_children():
			var sp: = c as SpinBox
			if sp != null:
				sp.set_block_signals(true)
				sp.value = _value(e)
				sp.set_block_signals(false)
			var sl: = c as HSlider
			if sl != null:
				sl.set_block_signals(true)
				sl.value = _value(e)
				sl.set_block_signals(false)


func _process(_delta: float) -> void :
	if not _open:
		if typing:
			typing = false
		return


	var f: = get_viewport().gui_get_focus_owner()
	typing = f is LineEdit or f is SpinBox\
	or (f != null and f.get_parent() is SpinBox)
	_status_t -= _delta
	if _status_t <= 0.0:
		_status_t = 0.5
		_update_status()


var _status_t: = 0.0




func focus_group(q: String) -> void :
	if not _built:
		_rebuild()
	_search.text = q
	_apply_filter()
