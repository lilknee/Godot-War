class_name SandboxTray
extends Control

































const W: = 268.0
const PAD: = 16.0
const COLS: = 3
const GAP: = 6.0
const TOP: = 84.0

const CARD_ASPECT: = 424.0 / 512.0
const ALL_H: = 34.0
const TAB_GAP: = 20.0

var sandbox: Sandbox = null
var _cards: Array = []
var _side: = -1
var _faction: = -1


var _compact: = false
var _name_y: = 0.0
var _hover_card: Dictionary = {}
var _inf_y: = 0.0
var _veh_y: = 0.0
var _goal_y: = 0.0
var _all_rect: = Rect2()

var _tabs: Array = []
var _clear_rect: = Rect2()

var _sides: Array = []
var _hot: = ""

var squad_on: = false
var picks: Array = []
var _maker_rect: = Rect2()
var _sqclear_rect: = Rect2()


static var men_tab: = false
var _tab_sq: = Rect2()
var _tab_men: = Rect2()

static var _head_font: Font = null


func _ready() -> void :
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	Dossier.type()
	if _head_font == null:
		_head_font = MenuStyle.font(640, 14, 1.8)
	if AutoBattlerPage._shade == null:
		AutoBattlerPage._shade = AutoBattlerPage._corner_shade()
	position = Vector2(24.0, TOP)
	refresh()



func refresh() -> void :
	if sandbox == null or sandbox.game == null:
		return
	position.y = _top()
	var t: int = sandbox.side
	var f: = Game.faction_of(t)
	var compact: bool = sandbox.fighting()
	if t != _side or f != _faction or compact != _compact:

		if f != _faction and not picks.is_empty():
			picks.clear()
			if sandbox.tool.has("squad"):
				sandbox.arm({})
		_side = t
		_faction = f
		_compact = compact
		_build()
	queue_redraw()
	for c in _cards:
		(c as Control).queue_redraw()


func _build() -> void :
	for c in _cards:
		remove_child(c)
		c.queue_free()
	_cards = []

	for card in SandboxSquadCards.cards(_side):
		var q: = _Card.new()
		q.tray = self
		q.card = card
		q.squad = true
		q.tex = SandboxSquadCards.picture(card, _faction)
		add_child(q)
		_cards.append(q)
	for card in AutoBattle.cards(_faction, true):
		var u: = _Card.new()
		u.tray = self
		u.card = card
		u.tex = AutoBattlerPage.picture(card, _faction)
		add_child(u)
		_cards.append(u)
	_layout()


func _layout() -> void :
	var cols: = 5 if _compact else COLS
	var cw: = floorf((W - PAD * 2.0 - GAP * (cols - 1)) / cols)
	var ch: = roundf(cw * CARD_ASPECT)
	var y: = 52.0
	_all_rect = Rect2(PAD, y, W - PAD * 2.0, ALL_H)
	y += (12.0 if _compact else ALL_H) + 26.0
	_inf_y = y
	var ni: = 0
	var ns: = 0
	var nv: = 0
	for u in _cards:
		if bool(u.squad):
			ns += 1
		elif bool(u.card.vehicle):
			nv += 1
		else:
			ni += 1
	var show_sq: = squads_shown()

	var rows_i: = maxi(ceili(ni / float(cols)), ceili(ns / float(cols)))
	var rows_v: = ceili(nv / float(cols))
	_veh_y = _inf_y + rows_i * (ch + GAP) - GAP + 26.0
	var i: = 0
	var j: = 0
	var q: = 0
	for u in _cards:
		var veh: bool = u.card.vehicle
		var sq: bool = u.squad
		var k: int = j if veh else (q if sq else i)
		var top: float = _veh_y if veh else _inf_y
		u.position = Vector2(PAD + (k % cols) * (cw + GAP), top + (k / cols) * (ch + GAP))
		u.size = Vector2(cw, ch)
		u.visible = veh or sq == show_sq
		if veh:
			j += 1
		elif sq:
			q += 1
		else:
			i += 1
	var end: = (_veh_y + rows_v * (ch + GAP) - GAP) if nv > 0 else _veh_y + 14.0
	_name_y = end + 18.0
	if _compact:
		end += 22.0
	_goal_y = end + 22.0
	size = Vector2(W, _goal_y + 92.0)




func _top() -> float:
	var g = sandbox.game if sandbox != null else null
	var po = g.get("perf_overlay") if g != null else null
	if po != null and is_instance_valid(po) and po.visible:
		var bg = po.get("_bg")
		if bg is Control and is_instance_valid(bg):
			return maxf(TOP, (bg as Control).get_global_rect().end.y + 10.0)
	return TOP




func pick(card: Dictionary, by: int) -> void :
	var men: = 0
	for p in picks:
		men += int(p[1]) * maxi(int(p[0].get("men", 1)), 1)
	var at: = -1
	for i in picks.size():
		if int(picks[i][0].kind) == int(card.kind):
			at = i
	if by > 0 and men + maxi(int(card.get("men", 1)), 1) > SquadBook.CAP:
		return
	if at < 0 and by > 0:
		picks.append([card, by])
	elif at >= 0:
		picks[at][1] = int(picks[at][1]) + by
		if int(picks[at][1]) <= 0:
			picks.remove_at(at)
	sandbox.arm({"squad": picks} if not picks.is_empty() else {})
	refresh()



func squad_men() -> int:
	var men: = 0
	for p in picks:
		men += int(p[1]) * maxi(int(p[0].get("men", 1)), 1)
	return men



func picked(card: Dictionary) -> int:
	for p in picks:
		if int(p[0].kind) == int(card.kind):
			return int(p[1])
	return 0


func _maker(on: bool) -> void :
	squad_on = on

	if on:
		men_tab = true
	if on and not picks.is_empty():
		sandbox.arm({"squad": picks})
	elif not on and sandbox.tool.has("squad"):
		sandbox.arm({})
	_layout()
	refresh()



func has_squads() -> bool:
	for u in _cards:
		if bool(u.squad):
			return true
	return false



func squads_shown() -> bool:
	return not men_tab and not squad_on and has_squads()



func _tab(men: bool) -> void :
	if not men and squad_on:
		_maker(false)
	men_tab = men
	var c = sandbox.tool.get("card", null)
	var hull_in_hand: bool = c is Dictionary and bool((c as Dictionary).get("vehicle", false))
	if (sandbox.tool.has("card") and not hull_in_hand) or sandbox.tool.has("preset") or sandbox.tool.has("squad"):
		sandbox.arm({})
	_layout()
	refresh()



func goals() -> Array:
	var out: Array = [SandboxGoals.Kind.ATTACK, SandboxGoals.Kind.HOLD]
	if sandbox != null and sandbox.game != null and not sandbox.game.human_team(_side):
		out.append(SandboxGoals.Kind.ROUTE)
	return out


func _draw() -> void :
	if sandbox == null or sandbox.game == null:
		return
	var g: Game = sandbox.game
	var t: = _side
	var accent: Color = Game.TEAM_ACCENT[t % Game.TEAM_ACCENT.size()]
	var fight: bool = sandbox.fighting()
	Dossier.glass(self, Rect2(Vector2.ZERO, size), accent.lightened(0.15))


	_sides.clear()
	var sx: = PAD
	for o in g.cfg.teams:
		if ( not fight or Net.puppet()) and o != t:
			continue
		var nm: = String(Game.TEAM_NAME[o % Game.TEAM_NAME.size()])
		var on: = o == t
		var w: = Dossier.words(self, _head_font, Vector2(sx, 30.0), nm, 15, 
			Dossier.INK if on else (Dossier.DIM if _hot == "side%d" % o else Dossier.MUTE))
		if on:
			var oc: Color = Game.TEAM_ACCENT[o % Game.TEAM_ACCENT.size()]
			draw_rect(Rect2(sx, 36.5, w, 2.0), oc)
			draw_rect(Rect2(sx, 34.5, w, 6.0), Color(oc, 0.1))
		_sides.append([o, Rect2(sx - 6.0, 10.0, w + 12.0, 32.0)])
		sx += w + 22.0
	Dossier.words(self, Dossier.caps_font, Vector2(size.x - PAD, 30.0), 
		"INTO THE FIGHT" if fight else "TO PLACE", 9, Dossier.MUTE, true)


	if fight:
		_all_rect = Rect2()
	var armed_all: bool = sandbox.tool.get("all", false) and not fight
	var hot_all: = _hot == "all"
	if fight:
		Dossier.words(self, Dossier.body_font, Vector2(PAD, 64.0), 
			"fill the squad card by card, then click the map" if squad_on else "pick a card, then click the map", 11, 
			Dossier.MUTE)

		var c = sandbox.tool.get("card", sandbox.tool.get("preset", null))
		var shown: Dictionary = _hover_card if not _hover_card.is_empty() else (c if c is Dictionary else {})
		if not shown.is_empty():
			Dossier.words(self, Dossier.caps_font, Vector2(PAD, _name_y), String(shown.name), 9, 
				Dossier.INK if c is Dictionary and shown == c else Dossier.DIM)
	else:
		var r: = _all_rect
		Dossier.tab_glass(self, r, armed_all or hot_all)
		if armed_all:
			draw_rect(Rect2(r.position.x, r.position.y, r.size.x - 9.0, 1.0), Color(MenuStyle.ACCENT, 0.9))
		var ink: Color = Dossier.INK if armed_all or hot_all else Dossier.DIM
		Dossier.words(self, Dossier.caps_font, Vector2(r.position.x + 10.0, r.position.y + 21.0), 
			"EVERYTHING LEFT", 10, ink)
		var lm: int = sandbox.hand.left_men(t) if sandbox.hand != null else 0
		var lh: int = sandbox.hand.left_hulls(t) if sandbox.hand != null else 0
		Dossier.words(self, Dossier.caps_font, Vector2(r.end.x - 10.0, r.position.y + 21.0), 
			"%d MEN  %d VEH" % [lm, lh], 9, Dossier.MUTE if lm + lh > 0 else Dossier.FAINT, true)


	_tab_sq = Rect2()
	_tab_men = Rect2()
	if has_squads():
		var sq_on: = squads_shown()
		var w1: = Dossier.words(self, Dossier.caps_font, Vector2(PAD, _inf_y - 9.0), "SQUADS", 9, 
			Dossier.INK if sq_on else (Dossier.DIM if _hot == "tabsq" else Dossier.MUTE))
		_tab_sq = Rect2(PAD - 6.0, _inf_y - 23.0, w1 + 12.0, 20.0)
		var x1: = PAD + w1 + 16.0
		var w2: = Dossier.words(self, Dossier.caps_font, Vector2(x1, _inf_y - 9.0), "MEN", 9, 
			Dossier.INK if not sq_on else (Dossier.DIM if _hot == "tabmen" else Dossier.MUTE))
		_tab_men = Rect2(x1 - 6.0, _inf_y - 23.0, w2 + 12.0, 20.0)
		draw_rect(Rect2(PAD if sq_on else x1, _inf_y - 5.5, w1 if sq_on else w2, 1.5), accent)
	else:
		Dossier.words(self, Dossier.caps_font, Vector2(PAD, _inf_y - 9.0), "INFANTRY", 9, Dossier.FAINT)

	_maker_rect = Rect2()
	if not squads_shown():
		var mword: = "DONE" if squad_on else "MAKE A SQUAD"
		var mw: = Dossier.width(Dossier.caps_font, mword, 9)
		_maker_rect = Rect2(size.x - PAD - mw - 6.0, _inf_y - 23.0, mw + 12.0, 20.0)
		Dossier.words(self, Dossier.caps_font, Vector2(size.x - PAD, _inf_y - 9.0), mword, 9, 
			Dossier.INK if _hot == "maker" else (CommandLayer.MAN_COL if squad_on else Dossier.MUTE), true)
	_sqclear_rect = Rect2()
	if squad_on:
		var n: = squad_men()
		Dossier.words(self, Dossier.caps_font, Vector2(PAD, _veh_y - 9.0), 
			"THE SQUAD   %d MEN" % n if n > 0 else "THE SQUAD   CLICK CARDS TO FILL IT", 9, 
			Dossier.INK if n > 0 else Dossier.MUTE)
		if n > 0:
			var cw: = Dossier.width(Dossier.caps_font, "CLEAR", 9)
			_sqclear_rect = Rect2(size.x - PAD - cw - 6.0, _veh_y - 23.0, cw + 12.0, 20.0)
			Dossier.words(self, Dossier.caps_font, Vector2(size.x - PAD, _veh_y - 9.0), "CLEAR", 9, 
				Dossier.INK if _hot == "sqclear" else Dossier.MUTE, true)
	else:
		Dossier.words(self, Dossier.caps_font, Vector2(PAD, _veh_y - 9.0), "VEHICLES", 9, Dossier.FAINT)
	var any_veh: = false
	for u in _cards:
		any_veh = any_veh or bool(u.card.vehicle)
	if not any_veh:
		Dossier.words(self, Dossier.body_font, Vector2(PAD, _veh_y + 10.0), "this side fields no vehicles", 
			11, Dossier.FAINT)

	draw_line(Vector2(PAD, _goal_y - 10.5), Vector2(size.x - PAD, _goal_y - 10.5), Dossier.HAIR, 1.0)
	Dossier.words(self, Dossier.caps_font, Vector2(PAD, _goal_y + 6.0), "GOAL NOW" if fight else "GOAL AT START", 9, 
		Dossier.FAINT)
	var k: int = SandboxGoals.kind(g.cfg, t)
	_tabs.clear()
	var x: = PAD
	for gk in goals():
		var word: = String(SandboxGoals.WORD[gk])
		var tw: = Dossier.width(_head_font, word, 12)
		var on: bool = int(gk) == k
		var hot: = _hot == "goal%d" % gk
		var col: Color = Dossier.INK if on else (Dossier.DIM if hot else Dossier.MUTE)
		Dossier.words(self, _head_font, Vector2(x, _goal_y + 30.0), word, 12, col)
		if on:
			draw_rect(Rect2(x, _goal_y + 36.0, tw, 2.0), accent)
		_tabs.append([gk, Rect2(x - 6.0, _goal_y + 14.0, tw + 12.0, 28.0)])
		x += tw + TAB_GAP

	_clear_rect = Rect2()
	var line: = ""
	if k == SandboxGoals.Kind.ROUTE:
		var n: = SandboxGoals.route(g.cfg, t).size()
		line = "%d WAYPOINT%s" % [n, "" if n == 1 else "S"] if n > 0 else "CLICK THE GROUND TO ADD ONE"
		if n > 0:
			var cw: = Dossier.width(Dossier.caps_font, "CLEAR", 9)
			_clear_rect = Rect2(size.x - PAD - cw - 8.0, _goal_y + 50.0, cw + 16.0, 22.0)
			Dossier.words(self, Dossier.caps_font, Vector2(size.x - PAD, _goal_y + 65.0), "CLEAR", 9, 
				Dossier.INK if _hot == "clear" else Dossier.MUTE, true)
	elif k == SandboxGoals.Kind.HOLD:
		line = "EVERY SECTION FIGHTS WHERE IT STANDS"
	else:
		line = "FORMS UP AND COMES TO FIND THE ENEMY" if not g.human_team(t) else "MARCHES ON THE ENEMY"
	Dossier.words(self, Dossier.caps_font, Vector2(PAD, _goal_y + 65.0), line, 9, Dossier.MUTE)


func _at(p: Vector2) -> String:
	for e in _sides:
		if (e[1] as Rect2).has_point(p) and int(e[0]) != _side:
			return "side%d" % int(e[0])
	if _all_rect.has_point(p):
		return "all"
	if _tab_sq.size.x > 0.0 and _tab_sq.has_point(p):
		return "tabsq"
	if _tab_men.size.x > 0.0 and _tab_men.has_point(p):
		return "tabmen"
	if _maker_rect.size.x > 0.0 and _maker_rect.has_point(p):
		return "maker"
	if _sqclear_rect.size.x > 0.0 and _sqclear_rect.has_point(p):
		return "sqclear"
	for e in _tabs:
		if (e[1] as Rect2).has_point(p):
			return "goal%d" % int(e[0])
	if _clear_rect.size.x > 0.0 and _clear_rect.has_point(p):
		return "clear"
	return ""


func _gui_input(e: InputEvent) -> void :
	if sandbox == null:
		return
	if e is InputEventMouseMotion:
		var h: = _at((e as InputEventMouseMotion).position)
		if h != _hot:
			_hot = h
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if h != "" else Control.CURSOR_ARROW
			queue_redraw()
		return
	if not (e is InputEventMouseButton) or not e.pressed:
		return
	var mb: = e as InputEventMouseButton
	if mb.button_index == MOUSE_BUTTON_RIGHT:
		sandbox.arm({})
		accept_event()
		return
	if mb.button_index != MOUSE_BUTTON_LEFT:
		return
	var at: = _at(mb.position)
	if at.begins_with("side"):
		sandbox.side = int(at.substr(4))
		sandbox.arm({})
		refresh()
	elif at == "all":
		sandbox.arm({} if sandbox.tool.get("all", false) else {"all": true})
	elif at == "tabsq" or at == "tabmen":
		_tab(at == "tabmen")
	elif at == "maker":
		_maker( not squad_on)
	elif at == "sqclear":
		picks.clear()
		sandbox.arm({})
	elif at.begins_with("goal"):
		sandbox.set_goal(_side, int(at.substr(4)))
	elif at == "clear":
		sandbox.clear_route(_side)
	accept_event()


func _notification(what: int) -> void :
	if what == NOTIFICATION_MOUSE_EXIT and _hot != "":
		_hot = ""
		queue_redraw()



class _Card:
	extends Control

	var tray: SandboxTray = null
	var card: Dictionary = {}
	var tex: Texture2D = null
	var hover: = false
	var _pic: Control = null

	var squad: = false

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		focus_mode = Control.FOCUS_NONE

	func _ready() -> void :
		_pic = AutoBattlerPage.photo(tex)
		add_child(_pic)

	func armed() -> bool:
		if squad:
			var pc = tray.sandbox.tool.get("preset", null)
			return pc is Dictionary and String((pc as Dictionary).get("squad", "")) == String(card.squad)
		if tray.squad_on:
			return not bool(card.vehicle) and tray.picked(card) > 0
		var c = tray.sandbox.tool.get("card", null)
		return c is Dictionary and int(c.kind) == int(card.kind) and int(c.hull) == int(card.hull)

	func _gui_input(e: InputEvent) -> void :
		if not (e is InputEventMouseButton) or not e.pressed:
			return
		var mb: = e as InputEventMouseButton

		if squad:
			if mb.button_index == MOUSE_BUTTON_LEFT:
				tray.sandbox.arm({} if armed() else {"preset": card})
			elif mb.button_index == MOUSE_BUTTON_RIGHT:
				tray.sandbox.arm({})
			accept_event()
			return

		if tray.squad_on:
			if not bool(card.vehicle) and mb.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
				tray.pick(card, 1 if mb.button_index == MOUSE_BUTTON_LEFT else -1)
				queue_redraw()
			accept_event()
			return
		if mb.button_index == MOUSE_BUTTON_LEFT:
			tray.sandbox.arm({} if armed() else {"card": card})
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			tray.sandbox.arm({})
			accept_event()

	func _notification(what: int) -> void :
		if what == NOTIFICATION_MOUSE_ENTER:
			hover = true
			tray._hover_card = card
			tray.queue_redraw()
			queue_redraw()
		elif what == NOTIFICATION_MOUSE_EXIT:
			hover = false
			if tray._hover_card == card:
				tray._hover_card = {}
			tray.queue_redraw()
			queue_redraw()

	func _draw() -> void :
		if tray == null or tray.sandbox == null or tray.sandbox.hand == null:
			return

		if squad:
			var on_s: = armed()
			AutoBattlerPage.tone(_pic, size, 1.0 if on_s else 0.62, (0.14 if hover else 0.0) + (0.1 if on_s else 0.0))
			if on_s:
				AutoBattlerPage.hairline(self, size.x)
			if not tray._compact:
				var nm_s: = Dossier.fit(Dossier.caps_font, String(card.name), 8, size.x - 10.0)
				Dossier.words(self, Dossier.caps_font, Vector2(5.0, size.y - 6.0), nm_s, 8, 
					Dossier.INK if on_s or hover else Dossier.DIM)
			return
		var n: int = tray.sandbox.hand.left_of(tray._side, card)
		var on: = armed()
		if tray.squad_on:

			var k: = tray.picked(card)
			var off: = bool(card.vehicle)
			AutoBattlerPage.tone(_pic, size, 0.0 if off else (1.0 if k > 0 else (0.62 if hover else 0.35)), 
				0.0 if off else (0.14 if hover else 0.0) + (0.1 if k > 0 else 0.0))
			if k > 0:
				AutoBattlerPage.hairline(self, size.x)
				var s2: = str(k)
				var tw2: = Dossier.width(Dossier.num_font, s2, 14)
				draw_texture_rect(AutoBattlerPage._shade, Rect2(0.0, 0.0, 34.0 + tw2, 30.0), false)
				Dossier.words(self, Dossier.num_font, Vector2(6.0, 18.0), s2, 14, CommandLayer.MAN_COL)
			if not tray._compact:
				var nm2: = Dossier.fit(Dossier.caps_font, String(card.name), 8, size.x - 10.0)
				Dossier.words(self, Dossier.caps_font, Vector2(5.0, size.y - 6.0), nm2, 8, 
					Dossier.FAINT if off else (Dossier.INK if k > 0 or hover else Dossier.DIM))
			return
		AutoBattlerPage.tone(_pic, size, 1.0 if on else (0.62 if n > 0 or hover else 0.0), 
			(0.14 if hover else 0.0) + (0.1 if on else 0.0))
		if on:
			AutoBattlerPage.hairline(self, size.x)
		if not tray._compact:
			var nm: = Dossier.fit(Dossier.caps_font, String(card.name), 8, size.x - 10.0)
			Dossier.words(self, Dossier.caps_font, Vector2(5.0, size.y - 6.0), nm, 8, 
				Dossier.INK if on or hover else Dossier.DIM)
		if (n > 0 or on) and not tray.sandbox.fighting():
			var s: = str(n)
			var tw: = Dossier.width(Dossier.num_font, s, 14)
			draw_texture_rect(AutoBattlerPage._shade, Rect2(0.0, 0.0, 34.0 + tw, 30.0), false)
			Dossier.words(self, Dossier.num_font, Vector2(6.0, 18.0), s, 14, 
				Dossier.INK if n > 0 else Dossier.MUTE)
