class_name FobMenu
extends Control









































signal buy_requested(f: Fob)


signal ammo_requested(f: Fob)

signal digger_requested(f: Fob)
signal dismissed

const WIDTH: = 264.0
const EDGE_KEEP: = 8.0


const LIFT: = 9.0



const REFRESH: = 0.2

var game: Node = null
var fob: Fob = null

var _panel: PanelContainer = null
var _state: Array = []
var _ammo: Array = []
var _lorries: Array = []
var _each: Array = []

var _worth: Array = []
var _meter: BaseWorth.Meter = null

var _pips: BaseComing.Pips = null
var _buy: Button = null
var _buy_ammo: Button = null
var _buy_digger: Button = null


var _rally: Button = null
var _t: = 0.0


func _init() -> void :
	name = "FobMenu"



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
	var title: = _label("FORWARD BASE", Dossier.title_font, 11, Dossier.INK)
	_title = title
	col.add_child(title)
	col.add_child(_gap(3.0))
	_state = _row(col, "SUPPLY LINE")
	_ammo = _row(col, "AMMUNITION")
	_lorries = _row(col, "LORRIES")

	_pips = BaseComing.Pips.new()
	_pips.visible = false
	((_lorries[0] as Label).get_parent() as Control).add_child(_pips)
	((_lorries[0] as Label).get_parent() as Control).move_child(_pips, 1)

	_worth = _row(col, "SUPPLY A MINUTE")
	((_worth[0] as Label).get_parent() as Control).visible = false
	_meter = BaseWorth.Meter.new()
	_meter.visible = false
	col.add_child(_meter)

	_each = _row(col, "EACH LORRY")
	col.add_child(_gap(4.0))
	var rule: = ColorRect.new()
	rule.color = Dossier.HAIR
	rule.custom_minimum_size = Vector2(0.0, 1.0)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(rule)
	_buy = _buy_row(col, "SUPPLY LORRY")
	_buy.pressed.connect(_on_buy)
	_buy_ammo = _buy_row(col, "AMMO TRUCK")
	_buy_ammo.pressed.connect(_on_buy_ammo)
	_buy_ammo.visible = AmmoTruck.enabled
	_buy_digger = _buy_row(col, "DIGGER")
	_buy_digger.pressed.connect(_on_buy_digger)

	for b: Button in [_buy_ammo, _buy_digger]:
		var bar: = BaseComing.Bar.new()
		b.add_child(bar)
		b.set_meta("bar", bar)
	_rally = _buy_row(col, "RALLY POINT")
	_rally.pressed.connect(_on_rally)
	_rally.visible = false
	_rally.tooltip_text = "Every unit you train goes here by road as it comes out of the main base"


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



func _offer(b: Button, cost: int, why: String) -> void :
	b.disabled = why != ""
	(b.get_meta("price") as Label).text = str(cost) if why == "" else why
	(b.get_meta("price") as Label).add_theme_color_override("font_color", 
		Dossier.DIM if why == "" else Dossier.MUTE)
	(b.get_meta("name") as Label).add_theme_color_override("font_color", 
		Dossier.INK if why == "" else Dossier.MUTE)




var _title: Label = null


func open_on(g: Node, f: Fob) -> void :
	game = g
	fob = f
	if _title != null:
		_title.text = "HQ" if f != null and is_instance_valid(f) and f.og else "FORWARD BASE"
	visible = true
	_t = 0.0
	refresh()


func close() -> void :
	visible = false
	fob = null


func is_open() -> bool:
	return visible




func tutorial_control(key: String) -> Control:
	if key == "ammo":
		return _buy_ammo
	return _buy


func _process(delta: float) -> void :
	if not visible:
		return
	if fob == null or not is_instance_valid(fob) or fob.hp <= 0.0:


		close()
		dismissed.emit()
		return
	_place()
	_t -= delta
	if _t <= 0.0:
		_t = REFRESH
		refresh()



func refresh() -> void :
	if fob == null or not is_instance_valid(fob) or game == null\
	or game.get("supply") == null:
		return
	var net: SupplyNet = game.supply
	if not fob.built:

		var words: Array = fob.site_words()
		var halted: bool = String(words[0]).begins_with("WORK STOPPED")
		_say(_state, String(words[0]).replace("\n", ", ").replace("BUILDING  ", ""), 
			Dossier.Tone.BAD if halted else Dossier.Tone.WARN)
	elif net.no_road(fob):

		_say(_state, "NO ROAD", Dossier.Tone.BAD)
	elif net.is_live(fob):
		_say(_state, "LIVE", Dossier.Tone.CALM)
	else:
		_say(_state, "ROAD CUT", Dossier.Tone.BAD)
	_rally_refresh()
	_say(_ammo, "%d / %d" % [fob.crates(), int(fob.ammo_max())])




	var front: bool = net.campaign_rules() and SupplyNet.front_lorry_off
	((_lorries[0] as Label).get_parent() as Control).visible = not front

	var worth_on: = BaseWorth.on and not front and not net.campaign_rules() and fob.built
	((_worth[0] as Label).get_parent() as Control).visible = worth_on
	_meter.visible = worth_on
	_pips.visible = BaseComing.on and not front and fob.built and not net.no_road(fob)

	if front:
		_zone_line()
	((_each[0] as Label).get_parent() as Control).visible = not front or not fob.invulnerable
	_buy.visible = not front
	if front:
		(((_each[0] as Label).get_parent() as Control).get_child(0) as Label).text = "A LOAD OF AMMUNITION"
		_say(_each, "%d SUPPLY" % roundi(CampaignLogistics.LOAD * CampaignEconomy.SUPPLY_PER_STOCK))
		if _buy_ammo != null and _buy_ammo.visible:
			_offer(_buy_ammo, int(RtsSettings.cost(CommandLayer.Tool.AMMO_TRUCK)), net.ammo_truck_error(fob.team, fob))
		if _buy_digger != null:
			_buy_digger.visible = _digger_offered()
			if _buy_digger.visible:
				_offer(_buy_digger, int(net.unit_price(fob.team, CommandLayer.Tool.EXCAVATOR)), DiggerBook.error(net, fob.team, fob))
		_training_rows()
		_place()
		return
	(((_each[0] as Label).get_parent() as Control).get_child(0) as Label).text = "SUPPLY A DELIVERY" if BaseWorth.on\
	else "EACH LORRY"
	(((_lorries[0] as Label).get_parent() as Control).get_child(0) as Label).text = "LORRIES"
	var per: int = SupplyNet.extra_lorries()
	var extra: int = net.fob_trucks(fob)


	if net.own_lorry_lost(fob) and net.main_lorry_due(fob) >= 0.0:

		_say(_lorries, "%d / %d, NEW ONE IN %ds" % [extra, 1 + per, 
			int(ceil(net.main_lorry_due(fob)))], Dossier.Tone.WARN)
	elif net.own_lorry_lost(fob):
		_say(_lorries, "%d / %d, ONE DESTROYED" % [extra, 1 + per], Dossier.Tone.WARN)
	elif net.no_road(fob):

		_say(_lorries, "WAITING FOR A ROAD", Dossier.Tone.WARN)
	elif BaseComing.on and fob.built:

		var coming: Array = BaseComing.state_of(net, fob).coming
		_say(_lorries, ("COMING " + BaseComing.secs_words(float(coming[0][1]))) if not coming.is_empty() else "")
	else:
		_say(_lorries, "%d / %d" % [1 + extra if fob.built else 0, 1 + per])
	if _pips.visible:
		_pips.show_slots(BaseComing.state_of(net, fob).slots)


	_say(_each, ("+%d" if BaseWorth.on else "+%d SUPPLY") % int(round(net.delivery_value(fob))))
	if worth_on:
		BaseWorth.scan(net, fob.team)
		var fig: = BaseWorth.of_base(net, fob)
		var n: = net.lorries_of(fob)
		(((_worth[0] as Label).get_parent() as Control).get_child(0) as Label).text = \
		"A MINUTE, %d LORR%s" % [n, "Y" if n == 1 else "IES"]
		_say(_worth, "+%d" % roundi(BaseWorth.base_rate(net, fob)))
		_meter.show_road(float(fig.metres), float(fig.k))
	_offer(_buy, int(RtsSettings.i().truck_cost), net.truck_error(fob.team, fob))

	if _buy_ammo != null and _buy_ammo.visible:
		_offer(_buy_ammo, int(RtsSettings.cost(CommandLayer.Tool.AMMO_TRUCK)), 
			net.ammo_truck_error(fob.team, fob))

	if _buy_digger != null:
		_buy_digger.visible = _digger_offered()
		if _buy_digger.visible:

			var dig_why: String = net.own_base_error(fob.team, fob)
			_offer(_buy_digger, int(net.unit_price(fob.team, CommandLayer.Tool.EXCAVATOR)), 
				dig_why if dig_why != "" else DiggerBook.error(net, fob.team, fob))
	_training_rows()
	_place()




func _training_rows() -> void :
	var t: Array = BaseComing.training(fob) if BaseComing.on else []
	for pair in [[_buy_ammo, "AMMO TRUCK"], [_buy_digger, "DIGGER"]]:
		var b: Button = pair[0]
		if b == null or not b.has_meta("bar"):
			continue
		var bar: = b.get_meta("bar") as BaseComing.Bar
		var row: Array = []
		for k: Array in t:
			if String(k[0]) == String(pair[1]):
				row = k
		if row.is_empty() or not b.visible:
			bar.show_frac(-1.0)
			continue
		bar.show_frac(float(row[1]))
		var price: = b.get_meta("price") as Label
		price.text = "TRAINING  " + BaseComing.secs_words(float(row[2]))
		price.add_theme_color_override("font_color", Dossier.DIM)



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


func _on_buy() -> void :
	if fob != null and is_instance_valid(fob):
		buy_requested.emit(fob)
	refresh()



func _campaign_fob() -> int:
	if fob == null or not is_instance_valid(fob) or not fob.has_meta(&"campaign_fob"):
		return -1
	return int(fob.get_meta(&"campaign_fob"))





func _rally_refresh() -> void :
	if _rally == null:
		return
	var c = game.get("campaign") if game != null else null
	_rally.visible = c != null and fob != null and is_instance_valid(fob) and fob.built and c.snap.has("rally")\
	and int(fob.team) == int(c.player_side) and (_campaign_fob() >= 0 or int(c.live) >= 0)
	if not _rally.visible:
		return
	var on: = _rally_here(c)
	(_rally.get_meta("price") as Label).text = "ON" if on else "MAKE"
	(_rally.get_meta("price") as Label).add_theme_color_override("font_color", 
		Dossier.GOLD_HI if on else Dossier.DIM)


func _on_rally() -> void :
	var c = game.get("campaign") if game != null else null
	if c == null or fob == null or not is_instance_valid(fob):
		return
	var on: = _rally_here(c)
	var id: = _campaign_fob()
	if id >= 0:
		c.set_rally(id, not on)
	elif int(c.live) >= 0:
		c.set_rally_at(c.front.front_of(c.live, fob.global_position), not on)
	refresh()




func _rally_here(c) -> bool:
	var map = c.get("map")
	var mine: int = int(map._my_rally()) if map != null and map.has_method("_my_rally") else -1
	var id: = _campaign_fob()
	if id >= 0:
		return mine == id
	if int(c.live) < 0:
		return false
	var p: = Vector2.INF
	if mine >= 0:
		for f in c.snap.get("fobs", []):
			if int(f.get("id", -1)) == mine:
				p = f.pos
				break
	elif mine == CampaignRally.BASE:
		var ra = c.snap.get("rally_at", [])
		var side: = clampi(int(c.player_side), 0, 1)
		var force: = clampi(int(c.player_force), 0, CampaignRally.MOST - 1)
		if ra is Array and (ra as Array).size() > side and ra[side] is Array and (ra[side] as Array).size() > force:
			p = ra[side][force]
	return p != Vector2.INF and p.distance_to(c.front.front_of(c.live, fob.global_position)) < CampaignRally.SNAP_R


func _on_buy_ammo() -> void :
	if fob != null and is_instance_valid(fob):
		ammo_requested.emit(fob)
	refresh()


func _digger_offered() -> bool:
	var cl = game.get("command") if game != null else null
	return cl != null and cl.tool_available(CommandLayer.Tool.EXCAVATOR)


func _on_buy_digger() -> void :
	if fob != null and is_instance_valid(fob):
		digger_requested.emit(fob)
	refresh()







func _unhandled_input(e: InputEvent) -> void :
	if visible and e is InputEventKey and e.pressed and not e.echo\
	and e.keycode == KEY_ESCAPE:
		close()
		dismissed.emit()
		get_viewport().set_input_as_handled()




func _zone_line() -> void :
	var row: = (_lorries[0] as Label).get_parent() as Control
	var cg = game.get("campaign") if game != null and is_instance_valid(game) else null
	var z: = {}
	if cg != null and is_instance_valid(cg) and int(cg.live) >= 0 and fob != null and not fob.invulnerable:
		z = FrontZones.row_at(FrontZones.view(cg.snap), cg.front.front_of(int(cg.live), fob.global_position))
	row.visible = not z.is_empty()
	if z.is_empty():
		return
	var t: = clampi(int(fob.team), 0, 1)
	(row.get_child(0) as Label).text = "ZONE %s" % String(z.letter)
	var pay: = roundi(float((z.pay as Array)[t]))
	var why: = String((z.get("why", ["", ""]) as Array)[t])
	if bool(z.get("grey", false)):
		_say(_lorries, "CONTESTED, PAYS NOBODY", Dossier.Tone.WARN)
	elif int(z.holder) == t and why == "":
		_say(_lorries, "+%d SUPPLY A MINUTE" % pay)
	elif int(z.holder) == t:
		_say(_lorries, "%s, PAYS NOTHING" % why, Dossier.Tone.WARN)
	else:
		_say(_lorries, "+%d A MINUTE ONCE IT STANDS" % pay)
