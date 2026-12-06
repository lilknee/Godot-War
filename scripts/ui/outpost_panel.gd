class_name OutpostPanel
extends Control















signal runner_requested(f: Fob)
signal medevacs_requested(f: Fob)
signal dismissed



const OG: = preload("res://scripts/logistics/outpost_garrison.gd")
const WIDTH: = 264.0
const EDGE_KEEP: = 8.0

const LIFT: = 5.5
const REFRESH: = 0.2

var game: Node = null
var fob: Fob = null

var _panel: PanelContainer = null
var _fed: Array = []
var _trench: Array = []

var _health: Array = []
var _ammo: Array = []
var _runners: Array = []
var _medics: Array = []
var _buy_runner: Button = null

var _train: Array[Button] = []
var _buy_medics: Button = null
var _t: = 0.0


func _init() -> void :
	name = "OutpostPanel"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	Dossier.type()

	_panel = PanelContainer.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var sb: = StyleBoxEmpty.new()
	sb.content_margin_left = 16.0
	sb.content_margin_right = 16.0
	sb.content_margin_top = 12.0
	sb.content_margin_bottom = 10.0
	_panel.add_theme_stylebox_override("panel", sb)
	_panel.draw.connect( func() -> void :
		Dossier.glass(_panel, Rect2(Vector2.ZERO, _panel.size)))
	add_child(_panel)

	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 5)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.custom_minimum_size = Vector2(WIDTH, 0.0)
	_panel.add_child(col)
	col.add_child(_label("OUTPOST", Dossier.title_font, 11, Dossier.INK))
	col.add_child(_gap(3.0))
	_fed = _row(col, "FED FROM")
	_trench = _row(col, "TRENCH")
	_health = _row(col, "HEALTH")
	_ammo = _row(col, "AMMUNITION")
	_runners = _row(col, "RUNNERS")
	_medics = _row(col, "MEDEVACS")
	col.add_child(_gap(4.0))
	var rule: = ColorRect.new()
	rule.color = Dossier.HAIR
	rule.custom_minimum_size = Vector2(0.0, 1.0)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(rule)
	_buy_runner = _buy_row(col, "RUNNER")
	_buy_runner.pressed.connect(_on_runner)
	_buy_runner.tooltip_text = "Comes from the base this outpost is tied to, down its trench. Carries two crates a run; one of them always keeps watch"
	_buy_medics = _buy_row(col, "MEDEVACS")
	_buy_medics.pressed.connect(_on_medics)
	_buy_medics.tooltip_text = "A pair who keep to the trenches: they fetch a man down in one, and haul in on a rope a man lying just outside"


	for role in OG.ROLES:
		var bt: = _buy_row(col, OG.ROLE_NAME[role])
		bt.pressed.connect(_on_train.bind(role))
		bt.tooltip_text = OG.ROLE_GIVES[role]
		_train.append(bt)


func _label(text: String, font: Font, px: int, c: Color) -> Label:
	var l: = Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", c)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _gap(h: float) -> Control:
	var g: = Control.new()
	g.custom_minimum_size = Vector2(0.0, h)
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return g



func _row(col: VBoxContainer, words: String) -> Array:
	var row: = HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 6)
	var name_l: = _label(words, Dossier.caps_font, 9, Dossier.MUTE)
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name_l)
	var dot: = Control.new()
	dot.custom_minimum_size = Vector2(8.0, 8.0)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dot.visible = false
	dot.set_meta("tone", Dossier.Tone.CALM)
	dot.draw.connect( func() -> void :
		Dossier.dot(dot, dot.size * 0.5, int(dot.get_meta("tone"))))
	row.add_child(dot)
	var value: = _label("", Dossier.num_font, 12, Dossier.INK)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(value)
	col.add_child(row)
	return [value, dot]


func _say(row: Array, text: String, tone: = -1) -> void :
	var value: = row[0] as Label
	var dot: = row[1] as Control
	if value.text != text:
		value.text = text
	dot.visible = tone >= 0
	if tone >= 0 and int(dot.get_meta("tone")) != tone:
		dot.set_meta("tone", tone)
		dot.queue_redraw()
	value.add_theme_color_override("font_color", 
		Dossier.WARN if tone == Dossier.Tone.WARN else (Dossier.BAD if tone == Dossier.Tone.BAD
			else Dossier.INK))


func _buy_row(col: VBoxContainer, words: String) -> Button:
	var b: = Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(WIDTH, 26.0)
	var flat: = StyleBoxEmpty.new()
	var lit: = StyleBoxFlat.new()
	lit.bg_color = Color(1.0, 1.0, 1.0, 0.06)
	lit.border_width_left = 2
	lit.border_color = Dossier.GOLD
	for st in ["normal", "disabled", "focus"]:
		b.add_theme_stylebox_override(st, flat)
	for st in ["hover", "pressed", "hover_pressed"]:
		b.add_theme_stylebox_override(st, lit)
	var row: = HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 8.0
	row.offset_right = -2.0
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var name_l: = _label(words, Dossier.caps_font, 10, Dossier.INK)
	name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(name_l)
	var price: = _label("", Dossier.num_font, 12, Dossier.DIM)
	price.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(price)
	b.add_child(row)
	b.set_meta("name", name_l)
	b.set_meta("price", price)
	col.add_child(b)
	return b



func _offer(b: Button, price: String, why: String) -> void :
	b.disabled = why != ""
	(b.get_meta("price") as Label).text = price if why == "" else why
	(b.get_meta("price") as Label).add_theme_color_override("font_color", 
		Dossier.DIM if why == "" else Dossier.MUTE)
	(b.get_meta("name") as Label).add_theme_color_override("font_color", 
		Dossier.INK if why == "" else Dossier.MUTE)


func open_on(g: Node, f: Fob) -> void :
	game = g
	fob = f
	visible = true
	_t = 0.0
	refresh()


func close() -> void :
	visible = false
	fob = null


func is_open() -> bool:
	return visible


func _process(delta: float) -> void :
	if not visible:
		return
	if fob == null or not is_instance_valid(fob) or fob.hp <= 0.0 or fob.outpost == null:
		close()
		dismissed.emit()
		return
	_place()
	_t -= delta
	if _t <= 0.0:
		_t = REFRESH
		refresh()




static func men_of(post: Outpost) -> Dictionary:
	var out: = {"runners": 0, "coming": 0, "medevacs": 0, "medevacs_coming": 0, "why_runner": "", "why_medevacs": "", 
		"price": RtsSettings.cost(CommandLayer.Tool.MEDEVAC)}
	if post == null:
		return out
	var r = post.runners
	if r != null:
		out.runners = (r.men as Array).size()
		out.coming = maxi(int(r.count()) - int(out.runners), 0)
		out.why_runner = String(r.can_buy())
		var md = r.medevacs()
		if md != null:
			out.medevacs = (md.men as Array).size()
			out.medevacs_coming = maxi(int(md.count()) - int(out.medevacs), 0)
			out.why_medevacs = String(md.can_buy())
			out.price = float(md.price())
		return out
	var sent: Array = post.get_meta(&"op_men", []) if post.has_meta(&"op_men") else []
	if sent.size() >= 6:
		out.runners = int(sent[0])
		out.coming = int(sent[1])
		out.medevacs = int(sent[2])
		out.medevacs_coming = int(sent[3])
		out.why_runner = String(sent[4])
		out.why_medevacs = String(sent[5])
	return out



func refresh() -> void :
	if fob == null or not is_instance_valid(fob) or fob.outpost == null:
		return
	var post: Outpost = fob.outpost
	var l: = post.link
	if l == null or l.sid == 0:
		_say(_fed, "NO TRENCH", Dossier.Tone.WARN)
		_say(_trench, "-")
	elif not l.fed():


		var theirs: bool = l.to != null and is_instance_valid(l.to) and l.to.hp > 0.0 and l.to.team != post.team
		_say(_fed, "CUT OFF  ·  TAKE ITS FOB" if theirs else "CUT OFF", Dossier.Tone.BAD)
		_say(_trench, "%d M" % roundi(l.length()))
	else:
		_say(_fed, "AN OUTPOST" if l.to.outpost != null else "FOB", Dossier.Tone.CALM)
		var p: = l.progress()
		if p >= 1.0:
			_say(_trench, "%d M  DUG" % roundi(l.length()))
		else:
			_say(_trench, "%d M  %d%%" % [roundi(l.length()), int(p * 100.0)], Dossier.Tone.QUIET)
	var sound: = fob.integrity()
	_say(_health, "%d%%" % roundi(sound * 100.0), Dossier.Tone.BAD if sound < 0.34 else (Dossier.Tone.WARN if sound < 0.67 else -1))
	var crates: = int(floor(fob.ammo + 0.001))
	_say(_ammo, "%d / %d" % [crates, Outpost.MAX_CRATES], Dossier.Tone.WARN if crates <= 1 else -1)
	var m: = men_of(post)
	var runners: = int(m.runners)
	var coming: = int(m.coming)
	_say(_runners, "%d / %d%s" % [runners, OutpostRunners.MAX_MEN, "  +%d COMING" % coming if coming > 0 else ""], 
		Dossier.Tone.WARN if runners + coming == 0 else -1)
	var med: = int(m.medevacs)
	var med_c: = int(m.medevacs_coming)
	_say(_medics, "%d / %d%s" % [med, OutpostMedics.PAIR, "  COMING" if med_c > 0 else ""])
	_offer(_buy_runner, "%d MAN" % OutpostRunners.MEN_COST, String(m.why_runner))
	_offer(_buy_medics, "%d  ·  %d MEN" % [roundi(float(m.price)), OutpostMedics.PAIR * OutpostMedics.MEN_COST], 
		String(m.why_medevacs))
	var gar: = garrison_of(post)
	for role in _train.size():
		var r: Array = gar[role]

		var nm: = "%s  %d / %d" % [OG.ROLE_NAME[role], int(r[0]), OG.MAX[role]]
		var name_l: = _train[role].get_meta("name") as Label
		if name_l.text != nm:
			name_l.text = nm
		var men: = int(OG.men_cost(role))
		_offer(_train[role], "%d  ·  %d %s" % [roundi(float(OG.price(role))), men, "MAN" if men == 1 else "MEN"], String(r[2]))


func _place() -> void :
	if fob == null or not is_instance_valid(fob) or game == null\
	or not game.has_method("view_camera"):
		return
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return
	var at: Vector3 = fob.global_position + Vector3.UP * LIFT
	var behind: = cam.is_position_behind(at)
	if _panel.visible == behind:
		_panel.visible = not behind
	if behind:
		return
	_panel.reset_size()
	var box: = _panel.get_combined_minimum_size()
	var screen: = get_viewport_rect().size
	var p: = cam.unproject_position(at) - Vector2(box.x * 0.5, box.y)
	p.x = clampf(p.x, EDGE_KEEP, maxf(screen.x - box.x - EDGE_KEEP, EDGE_KEEP))
	p.y = clampf(p.y, EDGE_KEEP, maxf(screen.y - box.y - EDGE_KEEP, EDGE_KEEP))
	if ScreenFit.menus_clear and is_inside_tree():
		var view: = Rect2(Vector2.ZERO, screen)
		p = ScreenFit.clear_of(Rect2(p, box), ScreenFit.standing(get_tree().root, view, self), view, 8.0, EDGE_KEEP)
	_panel.position = p
	_panel.size = box




static func garrison_of(post: Outpost) -> Array:
	var out: Array = []
	if post != null and post.runners != null:
		var gr = post.runners.call("garrison_of")
		if gr != null:
			for role in OG.ROLES:
				out.append(gr.call("row", role))
			return out
	var sent: Array = post.get_meta(&"op_garrison", []) if post != null and post.has_meta(&"op_garrison") else []
	for role in OG.ROLES:
		out.append(sent[role] if role < sent.size() else [0, 0, ""])
	return out


func _on_train(role: int) -> void :
	if fob != null and is_instance_valid(fob) and game != null and game.get("command") != null:
		game.command.call("_post_train", fob, role)
	refresh()


func _on_runner() -> void :
	if fob != null and is_instance_valid(fob):
		runner_requested.emit(fob)
	refresh()


func _on_medics() -> void :
	if fob != null and is_instance_valid(fob):
		medevacs_requested.emit(fob)
	refresh()


func _unhandled_input(e: InputEvent) -> void :
	if visible and e is InputEventKey and e.pressed and not e.echo\
	and e.keycode == KEY_ESCAPE:
		close()
		dismissed.emit()
		get_viewport().set_input_as_handled()
