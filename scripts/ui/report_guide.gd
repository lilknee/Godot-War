class_name ReportGuide
extends CanvasLayer












































static var enabled: = not UserArgs.args.has("--noreportguide")
static var test: = UserArgs.args.has("--reportguidetest")


static var write_prefs: = not UserArgs.args.has("--reportguidetest")

const GLASS: = preload("res://scripts/ui/campaign_glass.gd")

const AUTO_AFTER: = 2.5

const SIDE_AFTER: = 0.3


const SIDE_LOOK: = 0.25
const MOVE_OVER: = 0.04
const GIVE_OUT: = 0.12
const GIVE_IN: = 0.25


const GAP: = 8.0
const W: = 520.0
const SIDE_W: = 316.0
const PAD: = 20.0
const TITLE_PX: = 12
const BODY_PX: = 13
const BODY_H: = 20.0
const SIDE_BODY_PX: = 12
const SIDE_BODY_H: = 18.0
const KEY_PX: = 9
const ROW_H: = 23.0
const NAME_H: = 40.0
const FOOT: = 46.0
const TITLE: = "FOUND A BUG? PRESS L"
const NAME_ASK: = "YOUR DISCORD NAME"
const AGAIN: = "THE TUTORIAL SHOWS THIS AGAIN"
const KEYS: = [["L", "write a note"], ["ENTER", "send it"], ["ESC", "put it away"]]

var note: CampaignNote = null
var game: Node = null
var card: _Card = null
var name_edit: LineEdit = null

var mode: = ""
var asking: = false
var _pending: = false
var _clear_t: = 0.0
var _was_paused: = false

var _side_t: = -1.0

var _look_t: = 0.0
var _moving: = false
var _move_to: = Vector2.ZERO



static func arm(n: CampaignNote) -> void :
	if not enabled or n == null:
		return
	var r: = ReportGuide.new()
	r.name = "ReportGuide"
	r.note = n
	n.add_child(r)



static func of(g: Node) -> ReportGuide:
	var n: = note_of(g)
	if n == null:
		return null
	return n.get_node_or_null(^"ReportGuide") as ReportGuide


static func note_of(g: Node) -> CampaignNote:
	if g == null or not is_instance_valid(g):
		return null
	for mode_name in ["campaign", "sandbox"]:
		var m = g.get(mode_name)
		if m != null and is_instance_valid(m):
			var n = m.get("note")
			if n != null and is_instance_valid(n):
				return n as CampaignNote
	var s: = SkirmishNote.of(g as Game) if g is Game else null
	return s if s != null and is_instance_valid(s) else null



static func tutorial(g: Node, on: bool) -> void :
	var r: = of(g)
	if r != null and is_instance_valid(r):
		r.show_side(on)



static func seen() -> bool:
	var prefs: = ConfigFile.new()
	return PlainVar.load_config(prefs, Game.DISPLAY_PREFS) == OK and bool(prefs.get_value("reports", "guide_seen", false))


func _ready() -> void :
	layer = 46
	process_mode = Node.PROCESS_MODE_ALWAYS
	game = note.c.game if note.c != null else null
	card = _Card.new()
	card.guide = self
	card.visible = false
	add_child(card)

	name_edit = LineEdit.new()
	name_edit.name = "Who"
	name_edit.placeholder_text = "so we know who sent it"
	name_edit.max_length = 40
	name_edit.add_theme_font_override("font", Dossier.body_font)
	name_edit.add_theme_font_size_override("font_size", 14)
	name_edit.add_theme_color_override("font_color", Dossier.INK)
	name_edit.add_theme_color_override("font_placeholder_color", Color(Dossier.MUTE, 0.85))
	name_edit.add_theme_color_override("caret_color", Dossier.GOLD)
	name_edit.add_theme_color_override("selection_color", Color(Dossier.GOLD, 0.26))
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(0.0, 0.0, 0.0, 0.24)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 5.0
	sb.content_margin_bottom = 5.0
	name_edit.add_theme_stylebox_override("normal", sb)
	name_edit.add_theme_stylebox_override("focus", sb)

	if HudLook.on and HudLook.u2_rest:
		var tile: = HudLook.tile_box(HudLook.PLAIN).duplicate() as StyleBoxFlat
		var lit: = HudLook.tile_box(HudLook.ON).duplicate() as StyleBoxFlat
		for b: StyleBoxFlat in [tile, lit]:
			b.content_margin_left = sb.content_margin_left
			b.content_margin_right = sb.content_margin_right
			b.content_margin_top = sb.content_margin_top
			b.content_margin_bottom = sb.content_margin_bottom
		name_edit.add_theme_stylebox_override("normal", tile)
		name_edit.add_theme_stylebox_override("focus", lit)
	name_edit.visible = false
	card.add_child(name_edit)
	_pending = _first_time()
	set_process(_pending)




func _first_time() -> bool:
	if test:
		return true

	if game == null or not bool(game.get("locked")) or (TesterMenu.demo() and not ReportBudget.closed_demo):
		return false

	if OS.has_feature("editor") and OS.get_environment("DEFILADE_PLAY") != "1":
		return false
	return not seen()


func _process(delta: float) -> void :
	if _side_t >= 0.0:
		_side_t -= delta
		if _side_t < 0.0 and mode == "side":
			card.show_card()
			_look_t = SIDE_LOOK
			_side_watch(0.0, true)
	elif mode == "side" and card.visible:
		_side_watch(delta)
	if _pending:
		if _clear():
			_clear_t += delta
			if _clear_t >= AUTO_AFTER:
				_pending = false
				show_first()
		else:
			_clear_t = 0.0
	if not _pending and _side_t < 0.0 and mode != "side":
		set_process(false)




func _clear() -> bool:
	if game == null or not is_instance_valid(game) or bool(game.get("_menu_backdrop"))\
	or bool(game.get("match_over")):
		return false
	if game.get_node_or_null(^"Loading") != null or get_tree().paused or note.is_open():
		return false
	var pm = game.get("pause_menu")
	if pm != null and is_instance_valid(pm) and bool(pm.get("is_open")):
		return false
	var focus: = get_viewport().gui_get_focus_owner()
	if focus is LineEdit or focus is TextEdit:
		return false
	if ChatBox.typing or PlayLog.typing or RtsPanel.typing or DevPanel.typing:
		return false

	if preload("res://scripts/modes/first_battle_gate.gd").on_in(game):
		return false
	var cl = game.get("command")
	if cl != null and is_instance_valid(cl):
		var hp = cl.get("_help_panel")
		if hp != null and is_instance_valid(hp) and (hp.is_open() or float(hp.get("_auto_t")) >= 0.0):
			return false
		var gd = cl.get("_guide")
		if gd != null and is_instance_valid(gd) and bool(gd.get("on")):
			return false
	return true




func words() -> Array:
	var out: = ["If something breaks, gets stuck or looks wrong, press L right then."]
	if Net.role == Net.Role.OFF:
		out.append("The game stops while you write. Tell us what happened and hit ENTER.")
	else:
		out.append("Tell us what happened and hit ENTER. The match keeps going while you write.")
	if mode == "side":
		return out
	if SentryReport.on:
		out.append("Your note comes to us with a picture of your screen and the match so far.")
	else:
		out.append("Reports are off in OPTIONS, so your notes stay on this computer for now.")
	return out




func show_first() -> void :
	if mode == "first":
		return
	mode = "first"
	asking = note._asks_name()
	_was_paused = get_tree().paused
	if Net.role == Net.Role.OFF:
		get_tree().paused = true
	name_edit.text = ""
	name_edit.visible = asking
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.show_card()
	if asking:
		name_edit.grab_focus()
	PlayLog.note("GUIDE", "the bug note's card, the first time%s" % ("  (asking the name)" if asking else ""))



func put_away() -> void :
	if mode != "first":
		return
	var who: = name_edit.text.strip_edges()
	if write_prefs:
		if asking:
			if who != "" and game.has_method("set_reports_name"):
				game.set_reports_name(who)
			if game.has_method("set_reports_asked"):
				game.set_reports_asked()
		var prefs: = ConfigFile.new()
		PlainVar.load_config(prefs, Game.DISPLAY_PREFS)
		prefs.set_value("reports", "guide_seen", true)
		prefs.save(Game.DISPLAY_PREFS)
	asking = false
	if name_edit.has_focus():
		name_edit.release_focus()
	name_edit.visible = false
	card.visible = false
	mode = ""
	if Net.role == Net.Role.OFF:
		get_tree().paused = _was_paused
	PlayLog.note("GUIDE", "put away%s" % ("  (a name given)" if who != "" else ""))
	var gd = game.get("command").get("_guide") if game.get("command") != null else null
	if gd != null and is_instance_valid(gd) and bool(gd.get("on")):
		show_side(true)




func show_side(on: bool) -> void :
	if mode == "first":
		return
	if not on:
		_side_t = -1.0
		if mode == "side":
			card.visible = false
			mode = ""
		return
	mode = "side"
	asking = false
	name_edit.visible = false
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.visible = false
	_moving = false
	_side_t = SIDE_AFTER
	set_process(true)







func side_spot(sz: Vector2) -> Vector2:
	var vp: = get_viewport().get_visible_rect().size

	var col_right: = (UnitRoster.LEFT + UnitRoster.ROOM) if UnitMarks.on else (SquadBar.MARGIN + SquadBar.TILE.x)
	var tries: Array = [Vector2(col_right + 14.0, SquadBar.LEFT_TOP), 
		Vector2(16.0, SquadBar.LEFT_TOP), Vector2((vp.x - sz.x) * 0.5, vp.y - sz.y - 96.0), 
		Vector2((vp.x - sz.x) * 0.5, 64.0), Vector2(vp.x - sz.x - 22.0, vp.y * 0.22), 
		Vector2(16.0, (vp.y - sz.y) * 0.5), Vector2((vp.x - sz.x) * 0.5, vp.y - sz.y - 24.0)]
	var lit: = _lit()
	var keys: = _keys_rect()
	var stand: = _standing()
	var best: Vector2 = tries[0]
	var best_cost: = INF
	for i in tries.size():
		var at: Vector2 = tries[i]
		at.x = clampf(at.x, 12.0, vp.x - 12.0 - sz.x)
		at.y = clampf(at.y, 12.0, vp.y - 12.0 - sz.y)
		var cost: = float(i) * 40.0 + _cover(Rect2(at, sz), lit, keys) + _on_parts(Rect2(at, sz), stand)
		if cost < best_cost:
			best_cost = cost
			best = at
	return best.round()





static func _cover(r: Rect2, lit: Array, keys: Rect2) -> float:
	var cost: = 0.0
	for l in lit:
		if l is Dictionary and (l as Dictionary).has("g"):
			cost += r.intersection(l.g).get_area()
	if keys.size.x > 0.0:
		cost += r.intersection(keys.grow(GAP)).get_area() * 4.0
	return cost






static var stand_on: bool = not UserArgs.args.has("--oldnotespot")


func _standing() -> Array[Rect2]:
	if not stand_on or not is_inside_tree():
		return []
	return ScreenFit.standing(get_tree().root, get_viewport().get_visible_rect(), self)


static func _on_parts(r: Rect2, stand: Array[Rect2]) -> float:
	var cost: = 0.0
	for s in stand:
		cost += r.intersection(s.grow(GAP)).get_area()


	return cost * 8.0



func _tutorial() -> UiGuide:
	var cl = game.get("command") if game != null and is_instance_valid(game) else null
	var gd = cl.get("_guide") if cl != null and is_instance_valid(cl) else null
	return gd as UiGuide if gd != null and is_instance_valid(gd) else null



func _lit() -> Array:
	var gd: = _tutorial()
	return gd._live if gd != null else []



func _keys_rect() -> Rect2:
	var gd: = _tutorial()
	return gd.controls_rect() if gd != null else Rect2()




func side_rect() -> Rect2:
	if mode != "side" or card == null or not card.visible:
		return Rect2()
	return Rect2(card.position, card.size)







func _side_watch(delta: float, snap: = false) -> void :
	var here: = Rect2(card.position, card.size)
	_look_t -= delta
	if _look_t <= 0.0 and not _moving:
		_look_t = SIDE_LOOK
		var lit: = _lit()
		var keys: = _keys_rect()
		var stand: = _standing()
		var now: = _cover(here, lit, keys) + _on_parts(here, stand)
		if now > here.get_area() * MOVE_OVER:
			var to: = side_spot(card.size)
			if to != card.position and _cover(Rect2(to, card.size), lit, keys) + _on_parts(Rect2(to, card.size), stand) < now * 0.5:
				_moving = true
				_move_to = to
	var gd: = _tutorial()
	var over: = false
	if gd != null:
		var tc: = gd.card_rect()
		over = tc.size.x > 0.0 and tc.grow(GAP).intersects(here)
	var want: = 0.0 if over or _moving else 1.0
	if snap:
		card.give = want
	else:
		card.give = move_toward(card.give, want, delta / (GIVE_OUT if want < card.give else GIVE_IN))
	if _moving and card.give <= 0.0:
		card.position = _move_to
		_moving = false
	card.shade()


func _input(e: InputEvent) -> void :
	if mode != "first" or not (e is InputEventKey):
		return
	var k: = e as InputEventKey
	if not k.pressed or k.echo:
		return
	if k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER or k.keycode == KEY_ESCAPE:
		put_away()
		get_viewport().set_input_as_handled()




class _Card extends Control:
	var guide: ReportGuide = null
	var age: = 99.0
	var hover: = false
	var lines: Array = []
	var wide: = W
	var body_px: = BODY_PX
	var body_h: = BODY_H
	var keys_y: = 0.0
	var name_y: = 0.0

	var give: = 1.0

	func _ready() -> void :
		mouse_filter = Control.MOUSE_FILTER_STOP
		focus_mode = Control.FOCUS_NONE
		set_process(false)


	func show_card() -> void :
		Dossier.type()
		var side: = guide.mode == "side"
		wide = SIDE_W if side else W
		body_px = SIDE_BODY_PX if side else BODY_PX
		body_h = SIDE_BODY_H if side else BODY_H
		var inner: = wide - PAD * 2.0
		lines = []
		for say in guide.words():
			var para: = _wrap(String(say), inner)
			for i in para.size():
				lines.append([para[i], i == 0 and not lines.is_empty()])
		var h: = 50.0
		for l in lines:
			h += body_h + (6.0 if bool(l[1]) else 0.0)
		h += 12.0
		keys_y = h
		h += ROW_H * float(KEYS.size()) + 4.0
		name_y = h + 6.0
		if guide.asking:
			h += NAME_H + 6.0
		if not side:
			h += FOOT
		else:
			h += PAD - 8.0
		custom_minimum_size = Vector2(wide, roundf(h))
		size = custom_minimum_size
		var room: = get_viewport().get_visible_rect().size
		if side:
			position = guide.side_spot(size)
		else:
			position = Vector2(roundf((room.x - wide) * 0.5), roundf(room.y * 0.22))
		var nx: = PAD + Dossier.width(Dossier.caps_font, NAME_ASK, 9) + 14.0
		guide.name_edit.position = Vector2(nx, name_y)
		guide.name_edit.size = Vector2(wide - PAD + 6.0 - nx, 30.0)
		visible = true
		age = 0.0
		hover = false
		give = 1.0
		shade()
		set_process(true)
		queue_redraw()



	func shade() -> void :
		var a: = GLASS.arrive(age) * give
		if modulate.a != a:
			modulate.a = a

	func _wrap(s: String, w: float) -> PackedStringArray:
		var out: = PackedStringArray()
		var line: = ""
		for word in s.split(" ", false):
			var t: = word if line == "" else line + " " + word
			if line != "" and Dossier.width(Dossier.body_font, t, body_px) > w:
				out.append(line)
				line = word
			else:
				line = t
		if line != "":
			out.append(line)
		return out

	func _process(delta: float) -> void :
		age += delta
		shade()
		guide.name_edit.position.y = name_y + GLASS.rise(age)
		queue_redraw()
		if age >= Dossier.ARRIVE:
			guide.name_edit.position.y = name_y
			set_process(false)

	func _ok_rect() -> Rect2:
		return Rect2(size.x - PAD - 84.0, size.y - FOOT + 10.0, 84.0, 26.0)

	func _gui_input(e: InputEvent) -> void :
		if guide.mode != "first":
			return
		if e is InputEventMouseMotion:
			var h: = _ok_rect().has_point((e as InputEventMouseMotion).position)
			if h != hover:
				hover = h
				mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if h else Control.CURSOR_ARROW
				queue_redraw()
		elif e is InputEventMouseButton and (e as InputEventMouseButton).pressed\
		and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			if _ok_rect().has_point((e as InputEventMouseButton).position):
				guide.put_away()
			accept_event()

	func _notification(what: int) -> void :
		if what == NOTIFICATION_MOUSE_EXIT and hover:
			hover = false
			mouse_default_cursor_shape = Control.CURSOR_ARROW
			queue_redraw()

	func _draw() -> void :
		Dossier.type()
		draw_set_transform(Vector2(0.0, GLASS.rise(age)))
		var side: = guide.mode == "side"
		var w: = size.x
		Dossier.glass(self, Rect2(Vector2.ZERO, size), Dossier.GOLD)
		GLASS.glyph(self, &"note", Vector2(PAD + 7.0, 22.5), 6.5, Dossier.DIM, 1.3)
		Dossier.words(self, Dossier.title_font, Vector2(PAD + 24.0, 28.0), TITLE, TITLE_PX, Dossier.INK)
		draw_line(Vector2(PAD, 40.5), Vector2(w - PAD, 40.5), Dossier.HAIR, 1.0)
		var y: = 50.0
		for l in lines:
			y += body_h + (6.0 if bool(l[1]) else 0.0)
			Dossier.words(self, Dossier.body_font, Vector2(PAD, y - 5.0), String(l[0]), body_px, Dossier.DIM)

		var kx: = PAD
		var col: = 0.0
		for k in KEYS:
			col = maxf(col, maxf(Dossier.width(Dossier.caps_font, String(k[0]), KEY_PX) + 12.0, 18.0))
		y = keys_y
		for k in KEYS:
			y += ROW_H
			var tw: = Dossier.width(Dossier.caps_font, String(k[0]), KEY_PX)
			var kw: = maxf(tw + 12.0, 18.0)
			var box: = Rect2(kx, y - 14.0, kw, 18.0)
			draw_rect(box, Color(1.0, 1.0, 1.0, 0.05))
			draw_rect(box.grow(-0.5), Color(1.0, 1.0, 1.0, 0.24), false, 1.0)
			Dossier.words(self, Dossier.caps_font, Vector2(kx + (kw - tw) * 0.5, y - 1.5), String(k[0]), KEY_PX, 
				Dossier.INK)
			Dossier.words(self, Dossier.body_font, Vector2(kx + col + 12.0, y - 1.0), String(k[1]), 
				body_px - 1, Dossier.MUTE)

		if guide.asking:
			Dossier.words(self, Dossier.caps_font, Vector2(PAD, name_y + 19.0), NAME_ASK, 9, Dossier.DIM)
		if side:
			return

		draw_line(Vector2(PAD, size.y - FOOT + 0.5), Vector2(w - PAD, size.y - FOOT + 0.5), Dossier.HAIR, 1.0)
		var r: = _ok_rect()
		var fb: = roundf(r.get_center().y + 3.5)
		Dossier.words(self, Dossier.caps_font, Vector2(PAD, fb), AGAIN, 8, Dossier.FAINT)
		Dossier.tab_glass(self, r, hover)
		var ow: = Dossier.width(Dossier.caps_font, "GOT IT", 9)
		Dossier.words(self, Dossier.caps_font, Vector2(roundf(r.get_center().x - ow * 0.5), fb), "GOT IT", 9, 
			Dossier.INK if hover else Dossier.DIM)
