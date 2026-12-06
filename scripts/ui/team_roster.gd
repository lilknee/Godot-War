class_name TeamRoster
extends CanvasLayer


















static var on: bool = not UserArgs.args.has("--noteamroster")


static var test_rows: Array = []


const LAYER: = 45

const AT: = Vector2(PauseMenu.ICON_INSET, PauseMenu.ICON_INSET)
const CHIP_H: = PauseMenu.ICON_SIZE
const PANEL_W: = 300.0
const HEAD_H: = 30.0
const ROW_H: = 26.0
const PAD: = 14.0
const INTRO_S: = 10.0

const GAP: = 6.0
const SEATS: Array[String] = ["w1", "w2", "e1", "e2"]

var game: Game = null
var _root: Control = null
var _chip: _Chip = null
var _panel: _Panel = null
var _t: = 0.0
var _intro_left: = -1.0
var _was_live: = false


func _ready() -> void :
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_chip = _Chip.new()
	_chip.position = AT
	_chip.pressed.connect(_toggle)
	_root.add_child(_chip)
	_panel = _Panel.new()
	_panel.position = AT + Vector2(0.0, CHIP_H + 6.0)
	_panel.visible = false

	ScreenFit.allow_over(_panel, "TEAMS' dropdown under its chip: opened by a click, and by itself for ten seconds as an online match goes live")
	_root.add_child(_panel)
	visible = false


func _process(delta: float) -> void :
	_t -= delta
	if _intro_left > 0.0:
		_intro_left -= delta
		if _intro_left <= 0.0:
			_panel.visible = false
	if _t > 0.0:
		return
	_t = 0.25
	var up: = wanted()
	if up != visible:
		visible = up
	if not up:
		_was_live = false
		return
	_place()
	var rows: = rows_now()
	_chip.show_rows(rows)
	_panel.show_rows(rows, _versus())

	var live: = game != null and game.net_game != null and (Net.is_client() and Net.session != null\
	and Net.session.stage == Net.Stage.LIVE or Net.is_host() and game.net_game.is_live())
	if live and not _was_live:
		_panel.visible = true
		_intro_left = INTRO_S
	_was_live = live




func wanted() -> bool:
	if not on or game == null or not is_instance_valid(game)\
	or (Net.role == Net.Role.OFF and test_rows.is_empty() and not Hunt.on):
		return false
	if game.arena == null or bool(game.get("_menu_backdrop")) or game.get("tester_menu") != null:
		return false
	return true




func _place() -> void :


	if TopRow.on:
		TopRow.join(_chip, TopRow.TEAMS, _under_chip)
		_under_chip()
		return
	var x: = AT.x
	var corner: Array = []
	var pm = game.get("pause_menu") if game != null else null
	if pm != null and is_instance_valid(pm):
		corner.append(pm.get("_icon"))
	var cl = game.get("command") if game != null else null
	if cl != null and is_instance_valid(cl):
		var tut = cl.get("_tutorial")
		if tut != null and is_instance_valid(tut):
			corner.append(tut.get("_button"))

		var guide = cl.get("_guide")
		if guide != null and is_instance_valid(guide):
			corner.append(guide.get("chip"))
			corner.append(guide.get("keys_chip"))
	for b in corner:
		if b is Control and is_instance_valid(b) and (b as Control).is_visible_in_tree():
			x = maxf(x, (b as Control).get_global_rect().end.x + GAP)
	if _chip.position.x != x:
		_chip.position = Vector2(x, AT.y)
		_panel.position = Vector2(x, AT.y + CHIP_H + 6.0)



func chip() -> Control:
	return _chip



func _under_chip() -> void :
	var at: = Vector2(_chip.position.x, _chip.position.y + CHIP_H + 6.0)
	if _panel.position != at:
		_panel.position = at


func _toggle() -> void :
	_panel.visible = not _panel.visible
	_intro_left = -1.0


func _versus() -> bool:
	if Hunt.on and Hunt.i != null:
		return Hunt.i.enemy_has_person(game.player_team)
	return game != null and game.cfg != null and bool(game.cfg.versus)




func rows_now() -> Array:
	if not test_rows.is_empty():
		return test_rows

	if Hunt.on and Hunt.i != null:
		return Hunt.i.roster_rows()
	var out: Array = []
	var lob: NetLobby = NetLobby.i
	if lob != null and is_instance_valid(lob) and lob.in_lobby():
		var my_id: int = lob.link.my_id if lob.link != null else 0
		var host_id: int = lob.host_id if lob.host_id != 0 else lob.owner_id
		for s: String in lob.seats_now():
			var id: = int(lob.seats.get(s, 0))
			var side: = NetLobby.side_of(s)
			var force: = NetLobby.force_of(s)
			out.append({"seat": s, "side": side, "force": force, "open": id == 0, 
				"name": lob.name_of(id) if id != 0 else "", "me": id != 0 and id == my_id, 
				"host": id != 0 and id == host_id, "col": colour_of(side, force)})

		NetRoster.fill(out, game, colour_of)
		if RoyaleRoster.wanted():
			RoyaleRoster.mark_out(out, game)
		return out

	var me_side: int = game.player_team if game != null else 0
	var me_force: int = int(game.get("player_force")) if game != null and game.get("player_force") != null else 0
	out.append({"seat": "", "side": me_side, "force": me_force, "open": false, 
		"name": Net.session.my_name if Net.session != null else "you", "me": true, "host": Net.is_host(), 
		"col": colour_of(me_side, me_force)})
	if Net.is_client() and Net.session != null:
		var hs: = 1 - me_side if _versus() else me_side
		out.append({"seat": "", "side": hs, "force": 0, "open": false, "name": Net.session.host_name, 
			"me": false, "host": true, "col": colour_of(hs, 0)})


	if Net.is_host() and Net.session != null and game != null and game.net_game != null:
		for id: int in Net.session.clients:
			var c: Dictionary = Net.session.clients[id]
			var t: int = game.net_game.team_of_peer(id)
			if int(c.get("stage", -1)) != Net.Stage.LIVE or t < 0:
				continue
			var f: int = game.net_game.force_of_peer(id)
			out.append({"seat": "", "side": t, "force": f, "open": false, "name": str(c.get("name", "a player")), 
				"me": false, "host": false, "col": colour_of(t, f)})
	if RoyaleRoster.wanted():
		RoyaleRoster.mark_out(out, game)
	return out



func colour_of(side: int, force: int) -> Color:
	var lob: NetLobby = NetLobby.i
	var two: = false
	if lob != null and is_instance_valid(lob) and lob.in_lobby():
		two = lob.side_members(side).size() > 1
	return _colour(side, force, two)



static func seat_colour(lob: NetLobby, seat: String) -> Color:
	var side: = NetLobby.side_of(seat)
	if lob != null and lob.royale():
		return Royale.SQUAD_COLORS[clampi(side, 0, Royale.SIDES - 1)]

	if lob != null and lob.colour_at(seat) >= 0:
		return PlayerColour.palette(lob.colour_at(seat))
	return _colour(side, NetLobby.force_of(seat), lob != null and lob.side_members(side).size() > 1)


static func _colour(side: int, force: int, two: bool) -> Color:

	if Hunt.on or (NetLobby.i != null and is_instance_valid(NetLobby.i) and NetLobby.i.hunt()):
		return PlayerColour.of(side, force)

	if Game.force_colours_on and PlayerColour.pick_of(side, force) >= 0:
		return PlayerColour.of(side, force)
	if force > 0 and two and Game.force_colours_on:
		return PlayerColour.of(side, force)


	if Game.force_colours_on and not PlayerColour.seats_deal.is_empty():
		return PlayerColour.of(side, force)
	return Game.TEAM_ACCENT[clampi(side, 0, Game.TEAM_ACCENT.size() - 1)]



static func colour_word(c: Color) -> String:



	for q in PlayerColour.PALETTE:
		if c.is_equal_approx(PlayerColour.palette(q)):
			return PlayerColour.palette_word(q)
	for side in 2:
		for f in PlayerColour.SEATS:
			if c.is_equal_approx(PlayerColour.of(side, f)):
				return PlayerColour.word(side, f)
	var h: = c.h
	if c.s < 0.2:
		return "WHITE" if c.v > 0.85 else "GREY"
	if h < 0.035 or h >= 0.965:
		return "RED"
	if h < 0.11:
		return "ORANGE"
	if h < 0.19:
		return "YELLOW"
	if h < 0.5:
		return "GREEN"
	if h < 0.72:
		return "BLUE"
	if h < 0.85:
		return "PURPLE"
	return "PINK"



static func side_name(side: int) -> String:
	var army: = String(Game.TEAM_NAME[clampi(side, 0, Game.TEAM_NAME.size() - 1)])

	if side >= 2:
		return army
	return ("WEST" if side == 0 else "EAST") + "  ·  " + army





class _Chip:
	extends Control
	signal pressed
	var _rows: Array = []
	var _hot: = false

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		ScreenFit.resize(self, Vector2(118.0, CHIP_H))
		tooltip_text = "Who is in which team, and each player's colour"

	func show_rows(rows: Array) -> void :
		if RoyaleRoster.wanted():
			rows = RoyaleRoster.people(rows)
		if rows == _rows:
			return
		_rows = rows.duplicate(true)
		if RoyaleRoster.wanted():
			ScreenFit.resize(self, Vector2(RoyaleRoster.chip_width(_rows.size()), CHIP_H))
		elif Hunt.on or _rows.size() > 4:
			ScreenFit.resize(self, Vector2(maxf(118.0, 14.0 + 13.0 * float(_rows.size()) + 56.0), CHIP_H))
		else:
			ScreenFit.resize(self, Vector2(118.0, CHIP_H))
		queue_redraw()

	func _gui_input(e: InputEvent) -> void :
		if e is InputEventMouseButton and (e as InputEventMouseButton).pressed\
		and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			pressed.emit()
			accept_event()

	func _notification(what: int) -> void :
		if what == NOTIFICATION_MOUSE_ENTER:
			_hot = true
			queue_redraw()
		elif what == NOTIFICATION_MOUSE_EXIT:
			_hot = false
			queue_redraw()

	func _draw() -> void :
		Dossier.type()
		var r: = Rect2(Vector2.ZERO, size)
		Dossier.tab_glass(self, r, _hot)
		var x: = 14.0
		var mid: = size.y * 0.5
		var step: = RoyaleRoster.dot_step(_rows.size()) if RoyaleRoster.wanted() else 13.0
		for row in _rows:
			var col: Color = row.col
			if bool(row.open):
				draw_arc(Vector2(x, mid), 3.6, 0.0, TAU, 16, Color(Dossier.FAINT, 0.8), 1.2, true)
			else:
				draw_circle(Vector2(x, mid), 4.2, col)
				if bool(row.me):
					draw_arc(Vector2(x, mid), 6.4 if step > 12.0 else 5.4, 0.0, TAU, 20, Color(Dossier.INK, 0.9), 1.2, true)
			x += step
		var word: = "PLAYERS" if RoyaleRoster.wanted() else "TEAMS"
		Dossier.words(self, Dossier.caps_font, Vector2(x + 6.0, mid + 3.5), word, 9, 
			Dossier.INK if _hot else Dossier.DIM)



class _Panel:
	extends Control
	var _rows: Array = []
	var _versus: = false

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_STOP

	func show_rows(rows: Array, versus: bool) -> void :
		if rows == _rows and versus == _versus:
			return
		_rows = rows.duplicate(true)
		_versus = versus
		if RoyaleRoster.wanted():
			ScreenFit.resize(self, RoyaleRoster.panel_size(_rows))
			queue_redraw()
			return
		var n: = 0
		var heads: = _sides()
		for side in heads:
			n += maxi(1, _shown(side).size())
		ScreenFit.resize(self, Vector2(PANEL_W, PAD * 2.0 + HEAD_H * float(heads.size()) + ROW_H * float(n) + 6.0 * float(heads.size()) + 18.0))
		queue_redraw()


	func _sides() -> Array:
		if Hunt.on and Hunt.i != null:
			return range(Hunt.i.teams)


		if Game.three_sides:
			return range(maxi(Game.factions.size(), 3))
		return [0, 1]


	func _shown(side: int) -> Array:
		var out: Array = []
		var seated: = false
		for row in _rows:
			if int(row.side) == side:
				out.append(row)
				if not bool(row.open):
					seated = true
		return out if seated else []

	func _my_side() -> int:
		for row in _rows:
			if bool(row.me):
				return int(row.side)
		return 0

	func _draw() -> void :
		if RoyaleRoster.wanted():
			RoyaleRoster.draw_panel(self, _rows)
			return
		Dossier.type()

		Dossier.glass(self, Rect2(Vector2.ZERO, size), Dossier.GOLD, 1.25)
		var y: = PAD
		var mine: = _my_side()
		for side in _sides():
			var head: String = TeamRoster.side_name(int(side))
			var with_us: bool = int(side) == mine
			var rel: = "YOUR SIDE" if with_us else ("ENEMY" if _versus else "AI ENEMY")

			if Game.three_sides and not with_us:
				rel = "ENEMY" if not _shown(int(side)).is_empty() else "AI ENEMY"
			if Game.three_sides and ThreeSides.is_out(int(side)):
				rel = "OUT"
			if Hunt.on and Hunt.i != null:
				head = Hunt.i.team_word(int(side))
				rel = "YOUR TEAM" if with_us else "ENEMY"
			Dossier.words(self, Dossier.caps_font, Vector2(PAD, y + 18.0), head, 10, Dossier.INK)
			Dossier.words(self, Dossier.caps_font, Vector2(size.x - PAD, y + 18.0), rel, 9, 
				Dossier.CALM if with_us else Dossier.BAD, true)
			draw_line(Vector2(PAD, y + HEAD_H - 4.0), Vector2(size.x - PAD, y + HEAD_H - 4.0), Dossier.HAIR, 1.0)
			y += HEAD_H
			var shown: Array = _shown(int(side))
			for row in shown:
				var mid: = y + ROW_H * 0.5
				if bool(row.open):
					draw_arc(Vector2(PAD + 6.0, mid), 4.0, 0.0, TAU, 16, Color(Dossier.FAINT, 0.8), 1.2, true)
					Dossier.words(self, Dossier.caps_font, Vector2(PAD + 20.0, mid + 3.5), "OPEN SEAT", 9, 
						Dossier.FAINT)
				else:
					var col: Color = row.col
					draw_rect(Rect2(PAD, mid - 6.0, 12.0, 12.0), col)
					var nm: = String(row.name)
					var tags: = PackedStringArray()
					if bool(row.me):
						tags.append("YOU")
					if bool(row.host):
						tags.append("HOST")
					if bool(row.get("out", false)):
						tags.append("OUT")
					var word: = TeamRoster.colour_word(col)
					var right: = size.x - PAD
					Dossier.words(self, Dossier.caps_font, Vector2(right, mid + 3.5), word, 9, col, true)
					right -= Dossier.width(Dossier.caps_font, word, 9) + 10.0
					if not tags.is_empty():
						var tw: = "  ·  ".join(tags)
						Dossier.words(self, Dossier.caps_font, Vector2(right, mid + 3.5), tw, 9, 
							Dossier.GOLD if bool(row.me) else Dossier.MUTE, true)
						right -= Dossier.width(Dossier.caps_font, tw, 9) + 10.0
					var fit: = Dossier.fit(Dossier.name_font, nm, 12, right - (PAD + 20.0))
					Dossier.words(self, Dossier.name_font, Vector2(PAD + 20.0, mid + 4.5), fit, 12, 
						Color.WHITE if bool(row.me) else Dossier.INK)
				y += ROW_H
			if shown.is_empty():
				Dossier.words(self, Dossier.caps_font, Vector2(PAD + 20.0, y + ROW_H * 0.5 + 3.5), 
					"THE AI GENERAL", 9, Dossier.MUTE)
				y += ROW_H
			y += 6.0
		Dossier.words(self, Dossier.caps_font, Vector2(PAD, size.y - PAD + 2.0), 
			"YOUR UNITS WEAR YOUR COLOUR", 8, Dossier.FAINT)
