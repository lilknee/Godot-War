class_name MatchEndScreen
extends CanvasLayer




































signal restart_pressed()

signal menu_pressed()

signal armies_pressed()


const DELAY: = 2.2

const FADE: = 0.6
static var COL_DEFEAT: = Color(0.92, 0.42, 0.36)
static var COL_VICTORY: = Color(0.58, 0.86, 0.56)
static var COL_DRAW: = Color(0.87, 0.73, 0.44)

static var enabled: = not UserArgs.args.has("--noendscreen")





static var new_card: = not UserArgs.args.has("--oldendcard") and not UserArgs.args.has("--oldhud")

var game: Node = null

var shown: = false

var outcome: = ""

var _over_t: = 0.0
var _root: Control
var _panel: PanelContainer
var _rule: ColorRect
var _title: Label
var _reason: Label
var _stats: Label
var _buttons: Array[Button] = []
var _problem_btn: Button
var _problem_field: LineEdit
var _send_btn: Button
var _problem_note: Label

var _shot: Image = null

var _restart_btn: Button
var _menu_btn: Button
var _armies_btn: Button
var _report_btn: Button
var _report_note: Label
var _focus: = 0


func _ready() -> void :
	name = "MatchEnd"


	layer = 47
	process_mode = Node.PROCESS_MODE_ALWAYS


	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.visible = false
	add_child(_root)

	_root.add_child(MenuStyle.vignette(0.52))

	var centre: = CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(centre)

	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", MenuStyle.panel_box(34.0))
	if new_card and HudLook.u2_rest:
		var bare: = StyleBoxEmpty.new()
		bare.set_content_margin_all(34.0)
		_panel.add_theme_stylebox_override("panel", bare)
		_panel.draw.connect(_draw_sheet)
		_panel.resized.connect(_panel.queue_redraw)
	centre.add_child(_panel)

	var col: = VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	col.custom_minimum_size = Vector2(440, 0)
	_panel.add_child(col)



	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_override("font", MenuStyle.font(700, 32, 6.0))
	_title.add_theme_font_size_override("font_size", 46)
	col.add_child(_title)

	_rule = ColorRect.new()
	_rule.custom_minimum_size = Vector2(0, 1)
	_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(_rule)
	col.add_child(MenuStyle.gap(6))

	_reason = MenuStyle.heading("", MenuStyle.DIM)
	_reason.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_reason.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_reason.custom_minimum_size = Vector2(440, 0)
	col.add_child(_reason)

	_stats = MenuStyle.note("", MenuStyle.MUTE, 440.0)
	_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_stats)

	col.add_child(MenuStyle.gap(18))

	_make_button(col, "RESTART", func() -> void : restart_pressed.emit())
	_restart_btn = _buttons[_buttons.size() - 1]
	_make_button(col, "CHANGE ARMIES", func() -> void : armies_pressed.emit())
	_armies_btn = _buttons[_buttons.size() - 1]
	_make_button(col, "MAIN MENU", func() -> void : menu_pressed.emit())
	_menu_btn = _buttons[_buttons.size() - 1]


	_make_button(col, "SAVE MATCH REPORT", _save_report)
	_report_btn = _buttons[_buttons.size() - 1]
	_report_note = MenuStyle.note("", MenuStyle.MUTE, 440.0)
	_report_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_report_note.visible = false
	col.add_child(_report_note)


	if ClipShare.usable():
		_make_button(col, "SHARE A CLIP", func() -> void : ClipSharePanel.open(self))


	_make_button(col, "REPORT A PROBLEM", _report_problem)
	_problem_btn = _buttons[_buttons.size() - 1]
	_problem_field = MenuStyle.field("what happened?", 440.0)
	_problem_field.max_length = 300
	_problem_field.visible = false
	_problem_field.text_submitted.connect( func(_t: String) -> void : _send_problem())
	_problem_field.focus_entered.connect( func() -> void : PlayLog.typing = true)
	_problem_field.focus_exited.connect( func() -> void : PlayLog.typing = false)
	col.add_child(_problem_field)
	_make_button(col, "SEND", _send_problem)
	_send_btn = _buttons[_buttons.size() - 1]
	_send_btn.visible = false
	_problem_note = MenuStyle.note("", MenuStyle.DIM, 440.0)
	_problem_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_problem_note.visible = false
	col.add_child(_problem_note)

	col.add_child(MenuStyle.gap(10))
	var hint: = MenuStyle.hint("↑↓ choose      ENTER select")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(hint)


func _process(delta: float) -> void :
	if not _wanted():
		_over_t = 0.0
		if shown:
			_hide()
		return
	_over_t += delta
	if not shown and _over_t >= DELAY:
		_show()
	if shown and _root.modulate.a < 1.0:
		_root.modulate.a = minf(_root.modulate.a + delta / FADE, 1.0)



func _wanted() -> bool:
	if not enabled or game == null or not is_instance_valid(game):
		return false
	if not bool(game.get("match_over")):
		return false
	var cfg = game.get("cfg")
	if cfg == null or bool(cfg.get("backdrop")):
		return false

	if game.get("supply") == null and not bool(cfg.get("auto_battle"))\
	and game.get("royale") == null and game.get("hunt") == null:
		return false
	for key: String in ["menu", "loadout_menu", "tester_menu"]:
		var m = game.get(key)
		if m != null and is_instance_valid(m) and bool(m.get("visible")):
			return false
	return true


func _show() -> void :
	shown = true
	_read()
	if new_card and HudLook.u2_rest:
		_verdict_ink()




	var joiner: = Net.is_client()
	var auto: = _auto()
	if _restart_btn != null:
		_restart_btn.visible = not joiner

		_restart_btn.text = "NEW WAR" if _campaign() != null else "RESTART"
	if _armies_btn != null:
		_armies_btn.visible = auto and not joiner
	if _menu_btn != null:
		_menu_btn.text = "LEAVE THE GAME" if joiner else "MAIN MENU"
	if _report_btn != null:
		_report_btn.visible = PlayLog.on
		_report_btn.text = "SAVE MATCH REPORT"
		_report_note.visible = false
	if _problem_btn != null:
		_problem_btn.visible = SentryReport.on
		_problem_btn.text = "REPORT A PROBLEM"
		_problem_field.visible = false
		_problem_field.text = ""
		_send_btn.visible = false
		_problem_note.visible = false
		if SentryReport.on and DisplayServer.get_name() != "headless":
			_shot = get_viewport().get_texture().get_image()
	_buttons.clear()
	for b: Button in [_restart_btn, _armies_btn, _menu_btn, _report_btn, _problem_btn]:
		if b != null and b.visible:
			_buttons.append(b)
	if joiner and Net.session != null:
		_stats.text += "\nwaiting for %s to restart or go back to the menu" % Net.session.host_name
	_root.modulate.a = 0.0
	_root.visible = true
	_grab(0)


	if DisplayServer.get_name() != "headless":
		get_tree().paused = true





func _save_report() -> void :
	var at: = PlayLog.save_report()
	_report_note.visible = true
	if at != "":
		_report_btn.text = "REPORT SAVED"
		_report_note.text = "on your desktop: %s" % at.get_file()
		if not SentryReport.on:
			_report_note.text += "\nsend it to RBGames on Discord"
		_report_note.add_theme_color_override("font_color", MenuStyle.DIM)
	else:
		_report_note.text = "could not save it: %s" % PlayLog.last_report_error
		_report_note.add_theme_color_override("font_color", MenuStyle.WARN)


func _hide() -> void :
	_shot = null
	shown = false
	_root.visible = false
	var f: = get_viewport().gui_get_focus_owner()
	if f != null and _root.is_ancestor_of(f):
		f.release_focus()




func _read() -> void :
	var winner: = int(game.get("winner"))
	var net = game.get("supply")
	var me: = _ours()
	var col: = COL_DRAW



	var reason: = String(game.get("win_reason"))
	var forfeited: = reason.ends_with("forfeited the match")
	var left: = reason.ends_with("left the match")
	var mine: = forfeited and reason.begins_with(String(Game.TEAM_NAME[me]))
	var cfg = game.get("cfg")

	if _campaign() != null:
		_read_campaign()
		return
	if _auto():
		_read_auto(winner, me, cfg)
		return
	if game.get("survival") != null:
		_read_survival(game.survival, forfeited)
		return
	if game.get("royale") != null:
		_read_royale(game.royale)
		return
	if game.get("hunt") != null:
		_read_hunt(game.hunt)
		return
	if cfg != null and bool(cfg.get("spectator")):


		if winner >= 0:
			outcome = "%s WINS" % String(Game.TEAM_NAME[winner])
			col = Game.TEAM_ACCENT[winner] if winner < Game.TEAM_ACCENT.size() else COL_VICTORY
			var loser: = _enemy_of(winner)
			_reason.text = ("THE %s'S LAST BASE HAS FALLEN" if net != null and _had_base(net, loser)
				else "THE %s HAVE NOBODY LEFT") % String(Game.TEAM_NAME[loser])
		else:
			outcome = "MATCH OVER"
			_reason.text = "NO SIDE IS LEFT STANDING"
	elif winner == me:
		outcome = "VICTORY"
		col = COL_VICTORY
		if forfeited:
			_reason.text = "THE ENEMY FORFEITED THE MATCH"
		elif left:
			_reason.text = reason.to_upper()
		else:
			_reason.text = "THE ENEMY'S LAST BASE HAS FALLEN"\
			if net != null and _had_base(net, _enemy_of(me))\
			else "THE ENEMY HAS NOBODY LEFT"
	elif winner >= 0:
		outcome = "DEFEAT"
		col = COL_DEFEAT
		if mine:
			_reason.text = "YOU FORFEITED THE MATCH"
		elif forfeited:
			_reason.text = "YOUR SIDE FORFEITED THE MATCH"
		else:
			_reason.text = "YOUR LAST BASE HAS FALLEN"\
			if net != null and _had_base(net, me)\
			else "YOUR INFANTRY ARE GONE AND YOU HAVE NO BASE"
	else:
		outcome = "MATCH OVER"
		_reason.text = "NO SIDE IS LEFT STANDING"
	_title.text = outcome
	_title.add_theme_color_override("font_color", col)
	_rule.color = Color(col, 0.6)
	var sb: = _panel.get_theme_stylebox("panel") as StyleBoxFlat
	if sb != null:
		sb.border_color = Color(col, 0.28)
	var secs: = int(float(game.get("_round_t")))
	_stats.text = "match time  %d:%02d" % [secs / 60, secs % 60]



func _campaign():
	var c = game.get("campaign")
	if c == null or not is_instance_valid(c):
		return null
	return c




func _read_campaign() -> void :
	var c = _campaign()
	var vic = c.war.system("victory") if c != null and c.war != null else null
	var w: Dictionary = CampaignEnd.words(c, vic) if vic != null else {}
	var won: = bool(w.get("won", false))
	var col: Color = COL_VICTORY if won else COL_DEFEAT
	_title.text = String(w.get("outcome", "THE WAR IS OVER"))
	_title.add_theme_color_override("font_color", col)
	_rule.color = Color(col, 0.6)
	var sb: = _panel.get_theme_stylebox("panel") as StyleBoxFlat
	if sb != null:
		sb.border_color = Color(col, 0.28)
	_reason.text = String(w.get("reason", ""))
	_stats.text = String(w.get("stats", ""))





func _read_survival(s, forfeited: bool) -> void :
	var held: = int(s.held)
	var best: = int(s.best)
	outcome = "HELD %d WAVE%s" % [held, "" if held == 1 else "S"]
	var record: = held > 0 and held >= best
	var col: Color = Dossier.GOLD if record else COL_DRAW
	_reason.text = "YOU GAVE UP THE TOWN" if forfeited else String(game.get("win_reason"))
	_title.text = outcome
	_title.add_theme_color_override("font_color", col)
	_rule.color = Color(col, 0.6)
	var sb: = _panel.get_theme_stylebox("panel") as StyleBoxFlat
	if sb != null:
		sb.border_color = Color(col, 0.28)
	var secs: = int(float(game.get("_round_t")))
	_stats.text = "%s    match time  %d:%02d" % ["a new best" if record else "best  %d" % best, 
		secs / 60, secs % 60]



func _read_royale(r) -> void :
	var me_s = r.me()
	var won: bool = r.winner == me_s.team
	outcome = "LAST SQUAD STANDING" if won else "YOU CAME %d" % maxi(int(me_s.place), 2)
	var col: Color = Dossier.GOLD if won else COL_DRAW
	_reason.text = "" if won else "SQUAD %d WON" % (r.winner + 1)
	_title.text = outcome
	_title.add_theme_color_override("font_color", col)
	_rule.color = Color(col, 0.6)
	var sb: = _panel.get_theme_stylebox("panel") as StyleBoxFlat
	if sb != null:
		sb.border_color = Color(col, 0.28)
	var secs: = int(float(r.clock))
	var lines: Array[String] = ["%d put down    %d turned    %d:%02d" % [int(me_s.kills), int(me_s.turned), secs / 60, secs % 60]]
	var story: Array = me_s.story
	for i in range(maxi(story.size() - 6, 0), story.size()):
		lines.append(String(story[i]))
	_stats.text = "\n".join(lines)



func _read_hunt(h) -> void :
	var me: int = _ours()
	var watching: bool = bool(game.cfg.spectator)
	var w: int = int(h.winner)
	var col: = COL_DRAW
	if w < 0:
		outcome = "NOBODY LEFT"
		_reason.text = "EVERY TEAM WAS DESTROYED"
	elif watching:
		outcome = "THE %s WINS" % h.team_word(w)
		_reason.text = "NO OTHER TEAM HAS ANYTHING LEFT IN THE FIGHT"
	elif w == me:
		outcome = "VICTORY"
		col = COL_VICTORY
		_reason.text = "EVERY ENEMY PLAYER IS DESTROYED"
		if int(h.get("forfeited")) >= 0:
			_reason.text = "THE ENEMY FORFEITED THE MATCH"
	else:
		outcome = "DEFEAT"
		col = COL_DEFEAT
		_reason.text = "YOUR TEAM HAS NOTHING LEFT IN THE FIGHT"
		if int(h.get("forfeited")) == me:
			_reason.text = "YOUR TEAM FORFEITED THE MATCH"
	_title.text = outcome
	_title.add_theme_color_override("font_color", col)
	_rule.color = Color(col, 0.6)
	var sb: = _panel.get_theme_stylebox("panel") as StyleBoxFlat
	if sb != null:
		sb.border_color = Color(col, 0.28)
	var lines: Array[String] = []
	for p in h.players:
		var tag: = "  ·  OUT" if p.out else ""
		lines.append("%s %s  %s   %d of %d men, %d of %d hulls%s" % [h.team_word(p.side), 
			PlayerColour.word(p.side, p.force), p.label(), p.standing, p.start_men, p.hulls_left, p.start_hulls, tag])
	var secs: = int(float(h.clock))
	lines.append("match time  %d:%02d" % [secs / 60, secs % 60])
	_stats.text = "\n".join(lines)
	if h.get("defend") != null:
		_reason.text = h.defend.reason_for(me if not watching else 0) if String(h.defend.reason) != "" else _reason.text
		_stats.text = h.defend.end_lines(me if not watching else 0)



func _auto() -> bool:
	var cfg = game.get("cfg") if game != null else null
	return cfg != null and bool(cfg.get("auto_battle"))





func _read_auto(winner: int, me: int, cfg) -> void :
	var col: = COL_DRAW
	var spectating: bool = cfg != null and bool(cfg.get("spectator"))
	var reason: = String(game.get("win_reason"))
	var ended: = reason.ends_with("ended the battle")


	var ended_by: = "YOU ENDED THE BATTLE"
	if not reason.begins_with(String(Game.TEAM_NAME[me])):
		ended_by = "THE ENEMY ENDED THE BATTLE"
	elif Net.is_client() and not (cfg != null and bool(cfg.get("versus"))):
		ended_by = "YOUR SIDE ENDED THE BATTLE"
	var nothing_left: = false
	if winner >= 0 and game.has_method("auto_tally"):
		nothing_left = (game.auto_tally(_enemy_of(winner)) as Vector2i).x <= 0
	if winner < 0:
		outcome = "DRAW"
		_reason.text = ended_by if ended else "NOTHING IS LEFT STANDING ON EITHER SIDE"
	elif ended and not nothing_left:
		if spectating:
			outcome = "%s HOLDS THE FIELD" % String(Game.TEAM_NAME[winner])
			col = Game.TEAM_ACCENT[winner] if winner < Game.TEAM_ACCENT.size() else COL_VICTORY
		elif winner == me:
			outcome = "VICTORY"
			col = COL_VICTORY
		else:
			outcome = "DEFEAT"
			col = COL_DEFEAT
		_reason.text = ended_by
	else:
		var loser: = _enemy_of(winner)
		if spectating:
			outcome = "%s WINS" % String(Game.TEAM_NAME[winner])
			col = Game.TEAM_ACCENT[winner] if winner < Game.TEAM_ACCENT.size() else COL_VICTORY
		elif winner == me:
			outcome = "VICTORY"
			col = COL_VICTORY
		else:
			outcome = "DEFEAT"
			col = COL_DEFEAT
		if spectating:
			_reason.text = "%s HAS NOTHING LEFT IN THE FIGHT" % String(Game.TEAM_NAME[loser])
		elif winner == me:
			_reason.text = "THE ENEMY HAS NOTHING LEFT IN THE FIGHT"
		else:
			_reason.text = "YOUR ARMY HAS NOTHING LEFT IN THE FIGHT"
	_title.text = outcome
	_title.add_theme_color_override("font_color", col)
	_rule.color = Color(col, 0.6)
	var sb: = _panel.get_theme_stylebox("panel") as StyleBoxFlat
	if sb != null:
		sb.border_color = Color(col, 0.28)
	var secs: = int(float(game.get("_round_t")))
	var left: = PackedStringArray()
	var teams: = int(cfg.get("teams")) if cfg != null else 2
	for t in teams:
		var tally: Vector2i = game.auto_tally(t) if game.has_method("auto_tally") else Vector2i.ZERO
		left.append("%s  %d of %d left" % [String(Game.TEAM_NAME[t]), tally.x, tally.y])
	_stats.text = "%s\nbattle time  %d:%02d" % ["       ".join(left), secs / 60, secs % 60]



func _ours() -> int:
	var v = game.get("player_team") if game != null else null
	return v if v is int else 0


func _had_base(net: Object, team: int) -> bool:
	return net.has_method("had_base") and bool(net.had_base(team))




func _enemy_of(team: int) -> int:
	var cfg = game.get("cfg")
	var teams: = int(cfg.get("teams")) if cfg != null else 2

	if teams > 2 and ThreeSides.last_out() >= 0 and ThreeSides.last_out() != team:
		return ThreeSides.last_out()
	for t in teams:
		if t != team:
			return t
	return 1






func _draw_sheet() -> void :
	var sz: = _panel.size
	var c: = Dossier.CUT
	_panel.draw_colored_polygon(PackedVector2Array([Vector2.ZERO, Vector2(sz.x - c, 0.0), Vector2(sz.x, c), sz, 
		Vector2(0.0, sz.y)]), Color(Dossier.GLASS, 0.62))
	Dossier.glass(_panel, Rect2(Vector2.ZERO, sz), Dossier.GOLD, TesterMenu.SHEET_DENSITY)




func _verdict_ink() -> void :
	var c: Color = _title.get_theme_color("font_color")
	var k: = c
	if c.is_equal_approx(COL_VICTORY):
		k = HudLook.GOLD
	elif c.is_equal_approx(COL_DEFEAT):
		k = Dossier.BAD
	elif c.is_equal_approx(COL_DRAW):
		k = Dossier.DIM
	_title.add_theme_color_override("font_color", k)
	_rule.color = Color(k, 0.6)


func _make_button(into: Node, text: String, cb: Callable) -> void :
	var b: = MenuStyle.item(text, 440.0)
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.pressed.connect(cb)
	b.focus_entered.connect( func() -> void : _focus = _buttons.find(b))
	b.mouse_entered.connect( func() -> void : b.grab_focus())
	into.add_child(b)
	_buttons.append(b)


func _grab(i: int) -> void :
	if _buttons.is_empty():
		return
	_focus = wrapi(i, 0, _buttons.size())
	_buttons[_focus].grab_focus()


func _unhandled_input(e: InputEvent) -> void :
	if not shown or not (e is InputEventKey) or not e.pressed or e.echo:
		return
	match (e as InputEventKey).keycode:
		KEY_UP, KEY_W:
			_grab(_focus - 1)
		KEY_DOWN, KEY_S:
			_grab(_focus + 1)
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:




			if get_viewport().gui_get_focus_owner() is Button:
				return
			if not _buttons.is_empty():
				_buttons[_focus].pressed.emit()
		_:
			pass

	get_viewport().set_input_as_handled()



func _report_problem() -> void :
	_problem_field.visible = true
	_send_btn.visible = true
	_problem_note.visible = false
	_problem_field.grab_focus()


func _send_problem() -> void :
	var words: = _problem_field.text.strip_edges()
	if words == "":
		words = "(no words)"
	var went: = SentryReport.send_report(words, Array(PlayLog.record_paths()), _shot)
	_problem_field.visible = false
	_send_btn.visible = false
	_problem_note.visible = true
	if went:
		_problem_btn.text = "REPORTED"
		_problem_note.text = "sent to RBGames"
		_problem_note.add_theme_color_override("font_color", MenuStyle.DIM)
	else:
		_problem_note.text = "could not send it"
		_problem_note.add_theme_color_override("font_color", MenuStyle.WARN)
	_grab(0)
