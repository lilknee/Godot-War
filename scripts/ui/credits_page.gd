class_name CreditsPage
extends VBoxContainer
















const W: = 860.0
const WHO_W: = 260.0


const PROSE_W: = 720.0
const INSET: = 14.0
const NAME_COLS: = 4

const STEP: = 60.0

const HINT: = "↑↓ scroll      ←→ choose      ENTER select      ESC back      F11 fullscreen"

var make_button: Callable
var back: Callable
var on_licences: = false
var _heading: Label = null
var _scroll: ScrollContainer = null
var _body: VBoxContainer = null
var _credits: VBoxContainer = null
var _licences: VBoxContainer = null
var _swap_btn: Button = null
var _back_btn: Button = null


func _init(factory: Callable, back_cb: Callable) -> void :
	make_button = factory
	back = back_cb
	add_theme_constant_override("separation", 2)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void :
	_heading = MenuStyle.heading("Credits")
	add_child(_heading)
	add_child(MenuStyle.gap(12))
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_scroll.clip_contents = true
	_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_scroll)
	_body = _column(0)
	_scroll.add_child(_body)
	_credits = _column(0)
	_body.add_child(_credits)
	fill_credits(_credits)
	add_child(MenuStyle.gap(12))
	make_button.call(self, "THIRD-PARTY LICENCES", swap, true)
	_swap_btn = get_child(get_child_count() - 1) as Button
	make_button.call(self, "BACK", back, true)
	_back_btn = get_child(get_child_count() - 1) as Button

	for b in [_swap_btn, _back_btn]:
		if b != null:
			(b as Button).size_flags_horizontal = Control.SIZE_SHRINK_BEGIN



func opened() -> void :
	if on_licences:
		swap()
	if _scroll != null:
		_scroll.scroll_vertical = 0
	if _back_btn != null:
		_back_btn.grab_focus.call_deferred()



func swap() -> void :
	on_licences = not on_licences
	if on_licences and _licences == null:
		_licences = _column(0)
		fill_licences(_licences)
		_body.add_child(_licences)
	_credits.visible = not on_licences
	if _licences != null:
		_licences.visible = on_licences
	_heading.text = ("Third-party licences" if on_licences else "Credits").to_upper()
	if _swap_btn != null:
		_swap_btn.text = "CREDITS" if on_licences else "THIRD-PARTY LICENCES"
	_scroll.scroll_vertical = 0



func key(e: InputEventKey) -> bool:
	if _scroll == null:
		return false
	match e.keycode:
		KEY_UP, KEY_W:
			_scroll.scroll_vertical -= int(STEP)
		KEY_DOWN, KEY_S:
			_scroll.scroll_vertical += int(STEP)
		KEY_PAGEUP:
			_scroll.scroll_vertical -= int(maxf(STEP, _scroll.size.y - STEP))
		KEY_PAGEDOWN:
			_scroll.scroll_vertical += int(maxf(STEP, _scroll.size.y - STEP))
		KEY_HOME:
			_scroll.scroll_vertical = 0
		KEY_END:
			_scroll.scroll_vertical = int(_body.get_combined_minimum_size().y)
		KEY_LEFT, KEY_A, KEY_RIGHT, KEY_D:
			if _back_btn != null and _swap_btn != null:
				(_swap_btn if _back_btn.has_focus() else _back_btn).grab_focus()
		_:
			return false
	return true



func fit(room: float) -> void :
	if _scroll == null or _body == null:
		return
	var others: = 0.0
	var n: = 0
	for c in get_children():
		if c == _scroll or not (c is Control) or not (c as Control).visible:
			continue
		others += (c as Control).get_combined_minimum_size().y
		n += 1
	others += float(get_theme_constant("separation")) * float(n)
	var want: = _body.get_combined_minimum_size().y
	ScreenFit.resize(_scroll, Vector2(W + INSET, clampf(want, 0.0, maxf(80.0, room - others))))




func fill_credits(box: VBoxContainer) -> void :
	_section(box, "A game by", true)
	_big(box, CreditsRoll.MAKER)
	_section(box, "Voices")
	for r in CreditsRoll.VOICES:
		_row(box, String(r[0]), String(r[1]))

	_section(box, "Lead testers")
	if CreditsRoll.LEAD_BACKER != "":
		_row(box, CreditsRoll.LEAD_BACKER, "lead backer")
	_names(box, CreditsRoll.LEAD_TESTERS, MenuStyle.INK)
	_section(box, "Playtesters")
	_names(box, CreditsRoll.PLAYTESTERS)
	_section(box, "Patreon supporters")
	_names(box, CreditsPatrons.NAMES)
	_section(box, "Ko-fi supporters")
	_names(box, CreditsRoll.KOFI)



	if CreditsRoll.models_on or CreditsRoll.assets_on:
		_section(box, "Models under Creative Commons")
		for r in CreditsRoll.CC_BY:
			_row(box, String(r[0]), "\"%s\"" % String(r[1]).replace(", ", "\", \""))
		_foot(box, CreditsRoll.CC_BY_FOOT)
	for w in CreditsRoll.WORKS:
		if not CreditsRoll.shown(w):
			continue
		_section(box, String(w["head"]))
		for r in w["rows"]:
			_row(box, String(r[0]), String(r[1]))
		if w.has("foot"):
			_foot(box, String(w["foot"]))
	box.add_child(MenuStyle.gap(18))




func fill_licences(box: VBoxContainer) -> void :
	_section(box, "Godot Engine", true)
	_text(box, "This game uses Godot Engine, available under the following license:", MenuStyle.DIM)
	_text(box, Engine.get_license_text(), MenuStyle.MUTE)
	_section(box, "The engine's parts")
	_text(box, "Godot Engine is built with these, each under the licence named. The texts of the licences follow.", MenuStyle.DIM)
	for comp in Engine.get_copyright_info():
		var title: = String(comp.get("name", ""))
		if title == "Godot Engine":
			continue
		_part(box, title, comp.get("parts", []))
	_section(box, "The game's other parts")
	for c in CreditsRoll.COMPONENTS:
		_part(box, String(c[0]), [{"copyright": [String(c[1])], "license": String(c[2])}])
	var texts: = Engine.get_license_info()
	var keys: Array = texts.keys()
	keys.sort()
	for k in keys:
		_section(box, String(k))
		_text(box, String(texts[k]), MenuStyle.MUTE)
	box.add_child(MenuStyle.gap(18))




func _column(sep: int) -> VBoxContainer:
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.custom_minimum_size = Vector2(W + INSET, 0)
	return v



func _section(box: VBoxContainer, text: String, first: = false) -> void :
	if not first:
		box.add_child(MenuStyle.gap(22))
	box.add_child(MenuStyle.section(text))
	box.add_child(MenuStyle.gap(2))


func _in(c: Control) -> MarginContainer:
	var m: = MarginContainer.new()
	m.add_theme_constant_override("margin_left", int(INSET))
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(c)
	return m


func _label(text: String, weight: int, size: int, colour: Color, width: float) -> Label:
	var l: = Label.new()
	l.text = text
	l.add_theme_font_override("font", MenuStyle.font(weight, 14))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", colour)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if width > 0.0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(width, 0)
	return l



func _prose(l: Label) -> Label:
	l.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return l


func _big(box: VBoxContainer, text: String) -> void :
	box.add_child(_in(_label(text, 550, 19, MenuStyle.INK, W)))



func _row(box: VBoxContainer, who: String, what: String) -> void :
	var h: = HBoxContainer.new()
	h.add_theme_constant_override("separation", int(INSET))
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(_label(who, 520, 14, MenuStyle.INK, WHO_W))
	if what != "":
		h.add_child(_label(what, 430, 13, MenuStyle.DIM, W - WHO_W - INSET))
	box.add_child(_in(h))
	box.add_child(MenuStyle.gap(3))



func _names(box: VBoxContainer, names: Array, colour: = MenuStyle.DIM) -> void :
	var g: = GridContainer.new()
	g.columns = NAME_COLS
	g.add_theme_constant_override("h_separation", 0)
	g.add_theme_constant_override("v_separation", 4)
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cell: = W / float(NAME_COLS)
	for n in names:
		var l: = _label(String(n), 450, 14, colour, 0.0)
		l.custom_minimum_size = Vector2(cell, 0)
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		l.clip_text = true
		g.add_child(l)
	box.add_child(_in(g))


func _foot(box: VBoxContainer, text: String) -> void :
	box.add_child(MenuStyle.gap(6))
	box.add_child(_in(_prose(_label(text, 430, 13, MenuStyle.MUTE, PROSE_W))))



func _text(box: VBoxContainer, text: String, colour: Color) -> void :
	for para in text.strip_edges().split("\n\n", false):
		var p: = String(para).strip_edges(false, true)
		if p.strip_edges() == "":
			continue
		box.add_child(_in(_prose(_label(p, 430, 12, colour, PROSE_W))))
		box.add_child(MenuStyle.gap(8))



func _part(box: VBoxContainer, title: String, parts: Array) -> void :
	box.add_child(MenuStyle.gap(6))
	box.add_child(_in(_label(title, 520, 13, MenuStyle.INK, W)))
	for p in parts:
		var who: Array = (p as Dictionary).get("copyright", [])
		var lines: = PackedStringArray()
		for c in who:
			lines.append("© " + String(c))
		lines.append(String((p as Dictionary).get("license", "")))
		box.add_child(_in(_label("\n".join(lines), 430, 12, MenuStyle.MUTE, W)))
