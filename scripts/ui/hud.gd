extends CanvasLayer






var game: Node




























var text_on: = false









var ui_on: = true









var panels_tucked: = false

var _left: RichTextLabel
var _right: RichTextLabel
var _banner: Label



const REFRESH_INTERVAL: = 0.1
var _refresh_t: = 0.0
var _rts_readout_styled: = false


var _radar: FieldRadar = null

var _town: TownBanner = null

var _end: MatchEndScreen = null

var _tuck: PanelTuck = null


func _ready() -> void :
	layer = 10

	_left = _panel(Vector2(16, 14), Vector2(470, 520))
	_left.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

	_right = _panel(Vector2(-320, 14), Vector2(300, 230))




	_right.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_right.offset_left = -318
	_right.offset_right = -18
	_right.offset_top = 14
	_right.offset_bottom = 244
	_right.text = """[b]CONTROLS[/b]
""" + "[color=#9aa]2 fingers[/color] pan\n"\
	+ "[color=#9aa]pinch[/color]     zoom\n"\
	+ "[color=#9aa]⇧ drag[/color]    grab the map\n"\
	+ "[color=#9aa]Q / E[/color]     rotate view\n"\
	+ "[color=#9aa]WASD[/color]      pan\n"\
	+ "[color=#9aa]TAB[/color]       debug overlay\n"\
	+ "[color=#9aa]SPACE[/color]     pause\n"\
	+ "[color=#9aa]R[/color]         restart round\n"\
	+ "[color=#9aa]ESC[/color]       menu"

	_banner = Label.new()
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_banner.position = Vector2(-300, 60)
	_banner.size = Vector2(600, 60)
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.add_theme_font_size_override("font_size", 34)
	_banner.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.65))
	_banner.add_theme_constant_override("outline_size", 8)
	_banner.visible = false
	add_child(_banner)

	_radar = FieldRadar.new()
	_radar.game = game
	add_child(_radar)

	_town = TownBanner.new()
	_town.game = game
	add_child(_town)

	_tuck = PanelTuck.new()
	_tuck.game = game
	add_child(_tuck)

	_end = MatchEndScreen.new()
	_end.game = game
	add_child(_end)
	_end.restart_pressed.connect( func() -> void : game.restart_match())
	_end.menu_pressed.connect( func() -> void : game.leave_match())
	_end.armies_pressed.connect( func() -> void : game.new_auto_battle())



func set_panels_tucked(on: bool) -> void :
	panels_tucked = on and PanelTuck.enabled


func _panel(pos: Vector2, size: Vector2) -> RichTextLabel:
	var r: = RichTextLabel.new()








	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.position = pos
	r.size = size
	r.add_theme_font_size_override("normal_font_size", 15)
	r.add_theme_font_size_override("bold_font_size", 15)
	r.add_theme_color_override("default_color", Color(0.13, 0.14, 0.16))
	r.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.85))
	r.add_theme_constant_override("outline_size", 5)
	add_child(r)
	return r


func _hex(c: Color) -> String:
	return "#" + c.to_html(false)


func _process(delta: float) -> void :

	if _radar != null:
		_radar.sync(self)
	if _town != null:
		_town.sync(self, delta)
	if _tuck != null:
		_tuck.sync(self)
	if not text_on or not ui_on or game == null or game.cover == null:
		_left.visible = false
		_right.visible = false
		_banner.visible = false
		_refresh_t = 0.0
		return
	_refresh_t -= delta
	if _refresh_t > 0.0:
		return
	_refresh_t = REFRESH_INTERVAL
	_left.visible = true




	_right.visible = not game.cfg.spectator and game.supply == null

	var top: = _radar.bottom() + 8.0 if _radar != null and _radar.visible else 14.0
	_right.offset_top = top
	_right.offset_bottom = top + 230.0

	if game.supply != null and not _rts_readout_styled:
		_rts_readout_styled = true
		_left.position = Vector2(12, 12)
		_left.size = Vector2(285, 0)
		_left.add_theme_constant_override("outline_size", 0)
		_left.add_theme_font_size_override("normal_font_size", 12)
		_left.add_theme_font_size_override("bold_font_size", 12)
		_left.add_theme_color_override("default_color", Color(0.78, 0.78, 0.72))
		var plate: = StyleBoxFlat.new()
		plate.bg_color = Color(0.065, 0.07, 0.068, 0.94)
		plate.border_color = Color(0.34, 0.35, 0.32)
		plate.set_border_width_all(1)
		plate.content_margin_left = 12
		plate.content_margin_right = 12
		plate.content_margin_top = 9
		plate.content_margin_bottom = 9
		_left.add_theme_stylebox_override("normal", plate)
	var s: = "[b]AI COVER SYSTEM[/b]   [color=#666]%s · round %d[/color]\n" % [
		MatchConfig.MODE_NAME[game.cfg.mode], game.round_no]
	s += _scoreboard()
	if game.trench_mode != null:
		s += _trench_view()
		_right.text = _trench_controls()
	if game.operation != null:
		s += _operation_view()
		if not game.cfg.spectator:
			_right.text = _operation_controls()
	if game.supply != null:
		s += _rts_view()
		if not game.cfg.spectator:
			_right.text = _rts_controls()


	if game.sandbox != null and game.command != null and not game.cfg.spectator:
		s += _sandbox_view(game.command)
		_right.text = _sandbox_controls()
	if not game.cfg.spectator:
		s += "[color=#666]%d cover slots · %s[/color]\n" % [
			game.cover.points.size(), 
			"debug on" if game.debug_view else "TAB for debug"]
	if game.debug_view and not game.cfg.spectator:
		s += _command_view()
	if game.supply != null:
		s = s.replace("[b]AI COVER SYSTEM[/b]", "[b]FIELD STATUS[/b]")
		s = s.replace("#666", "#999b90").replace("#8a6a1c", "#b8a47c")
		if not game.debug_view:
			var lines: = s.split("\n")
			s = ""
			for line in lines:
				if "cover slots" not in line:
					s += line + "\n"
	_left.text = s

	_update_banner()









func _rts_view() -> String:
	var net: SupplyNet = game.supply
	var pt: = _ours()
	var s: = "\n[b][color=#e8c65a]SUPPLY %d[/color][/b]" % int(net.balance(pt))

	var mine: = 0
	var building: = 0
	var cut: = 0
	var dry: = 0
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != pt:
			continue
		mine += 1
		if not f.built:
			building += 1
		elif not net.is_live(f):
			cut += 1
		if f.built and f.ammo < Fob.ammo_low():
			dry += 1
	s += "   [color=#666]%d base%s[/color]" % [mine, "" if mine == 1 else "s"]

	var towns: = net.town_note(pt)
	if towns != "":
		s += "   [color=#ffa34d]%s[/color]" % towns
	if building > 0:
		s += "   [color=#8a6a1c]%d building[/color]" % building
	if cut > 0:
		s += "   [color=#e05040][b]%d CUT OFF[/b][/color]" % cut
	if dry > 0:
		s += "   [color=#e05040]%d dry[/color]" % dry
	s += "\n"



	if game.trench != null and not game.trench.works.is_empty():
		var crews: = 0
		for c in game.trench.works:
			if not (game.trench.works[c].crew as Array).is_empty():
				crews += 1
		s += """[color=#666]%d staked · %d being worked[/color]
""" %[game.trench.works.size(), crews]
	return s




func _ours() -> int:
	var v = game.get("player_team") if game != null else null
	return v if v is int else 0


func _rts_controls() -> String:
	var cmd: CommandLayer = game.command
	if cmd == null:
		return ""
	var s: = "[b]SUPPLY[/b] %d\n" % int(game.supply.balance(_ours()))
	if cmd.build_mode and cmd.stroke_active():

		s += "[color=#8a6a1c]BUILD · %s[/color]\n" % cmd.brush_status()
	elif cmd.build_mode:
		s += """[color=#8a6a1c]BUILD · %s[/color]  %s
""" %[CommandLayer.name_of(cmd.tool), "FREE" if CommandLayer.is_free_tool(cmd.tool) else str(int(RtsSettings.cost(cmd.tool)))]
		if cmd.area_tool():





			s += "[color=#666]click to site it · your men build it[/color]\n"
		elif cmd.tool == CommandLayer.Tool.HMG and MgNest.aim_on():

			s += """[color=#666]press on a trench's edge or open ground · drag to aim it[/color]
""" if MgNest.lip_on else "[color=#666]press where it goes · drag to aim it[/color]\n"
		s += "[color=#666]LMB place · RMB or double-tap cancel · right-drag erase · B menu[/color]\n"
	else:
		s += "[color=#666]B build menu · LMB select · RMB order[/color]\n"
		s += "[color=#666]RMB a site to put your men on it[/color]\n"
	s += _training_line()
	return s










func _training_line() -> String:
	var net: SupplyNet = game.supply
	var pt: = _ours()
	var out: = ""
	for k in Facility.KIND_NAME.size():
		var queued: = 0
		var best: = 0.0
		for f: Facility in net.facilities:
			if not is_instance_valid(f) or f.team != pt or f.kind != k:
				continue
			queued += f.queued()
			best = maxf(best, f.progress())
		if queued <= 0:
			continue


		var left: float = float(net.cycle_of(pt, k)) * (1.0 - best)
		out += """[color=#9fd27a]%s[/color] %d queued  [color=#666]%ds[/color]
""" %[Facility.KIND_NAME[k], queued, int(ceil(left))]
	return out








func _trench_view() -> String:
	var m: TrenchMode = game.trench_mode
	var cmd: CommandLayer = game.command
	var s: = "\n[b]%s[/b]" % TrenchMode.PHASE_NAME[m.phase]
	if m.phase == TrenchMode.Phase.BUILD:
		s += "   [color=#666]wave %d in[/color] %ds" % [m.wave + 1, int(m.time_left())]





		s += "   [color=#8ac16a][b]ENTER[/b] ready[/color]"
	else:
		s += "   [color=#666]wave[/color] %d" % m.wave
	s += "\n"

	if cmd != null:
		s += "[color=#8a6a1c]supplies[/color] %d   [color=#666]%d m line"\
		%[cmd.sandbags, int(game.trench.cells.size() * TrenchNet.CELL)]
		if not game.trench.netting.is_empty():
			s += " · %d net" % game.trench.netting.size()
		if not game.trench.wire.is_empty():
			s += " · %d wire" % game.trench.wire.size()
		if not game.trench.mines.is_empty():
			s += " · %d mines" % game.trench.mines.size()
		if not game.trench.traps.is_empty():
			s += " · %d traps" % game.trench.traps.size()
		if not game.trench.nests.is_empty():
			s += " · %d guns" % game.trench.nests.size()
		s += "[/color]\n"





	if not game.trench.works.is_empty():
		var hands: = 0
		var idle: = 0
		for c in game.trench.works:
			var on: int = (game.trench.works[c].crew as Array).size()
			hands += on
			if on == 0:
				idle += 1
		s += "[color=#8a6a1c]digging[/color] %d staked · %d men"\
		%[game.trench.works.size(), hands]
		if idle > 0:
			s += "   [color=#a4441c]%d unmanned -- send infantry[/color]" % idle
		s += "\n"

	if m.phase == TrenchMode.Phase.ASSAULT and m.breach_fraction() > 0.0:
		s += """[color=#a4441c][b]OBJECTIVE CONTESTED %d%%[/b][/color]
""" %int(m.breach_fraction() * 100.0)

	if cmd != null:
		var sq: Squad = cmd.selected_squad()
		if cmd.build_mode and cmd.stroke_active():


			s += "[color=#1c5f8a][b]BUILD · %s[/b][/color]   " % cmd.brush_status()
			s += "[color=#666]TAB cycles[/color]\n"
			if cmd.line_tool_active():

				s += """[color=#6f7780]draw the line · click for one · right-click or double-tap cancels · right-drag takes it back%s[/color]
""" %(" · , . one row or two" if cmd.tool == CommandLayer.Tool.TANKTRAP else "")
			else:
				s += "[color=#6f7780]paint the line · right-click or double-tap cancels · right-drag takes it back · , . kind · [ ] pattern · ; turn the parapet[/color]\n"
		elif cmd.build_mode:
			s += "[color=#1c5f8a][b]BUILD · %s[/b][/color]  [color=#8a6a1c]%s[/color]   "\
			%[CommandLayer.name_of(cmd.tool), "FREE" if CommandLayer.is_free_tool(cmd.tool) else "%d each" % int(RtsSettings.cost(cmd.tool))]
			s += "[color=#666]TAB cycles[/color]\n"
			s += "[color=#6f7780]%s[/color]\n" % CommandLayer.tool_note(cmd.tool)
		elif sq != null:
			s += "[color=#1c5f8a]squad %d[/color] %s   [color=#666]order[/color] %s   "\
			%[cmd.selected + 1, sq.plan_name(), Squad.CMD_NAME[sq.cmd]]
			s += "[color=#666]next[/color] %s\n" % Squad.CMD_NAME[cmd.verb]
		s += _selection_line(cmd)
	return s




func _sandbox_view(cmd: CommandLayer) -> String:
	var s: = ""
	var sq: Squad = cmd.selected_squad()
	if sq != null:
		s += "[color=#1c5f8a]squad %d[/color] %s   [color=#666]order[/color] %s   "\
		%[cmd.selected + 1, sq.plan_name(), Squad.CMD_NAME[sq.cmd]]
		s += "[color=#666]next[/color] %s\n" % Squad.CMD_NAME[cmd.verb]
	return s + _selection_line(cmd)



const STRIKE_CLICKS: = preload("res://scripts/ui/strike_clicks.gd")


func _sandbox_controls() -> String:
	var cmd: CommandLayer = game.command
	var n: = cmd.my_squads().size() if cmd != null else 0

	var keys: = "1" if n <= 1 else "1-%d" % mini(n, 4)



	var k: = "[color=#1c5f8a]"


	var strike: = ""
	if cmd != null and cmd.strikes_ready() > 0:

		strike = k + """P[/color] air strike: click where the first bombs fall, then which way
""" if STRIKE_CLICKS.on else k + "P[/color] air strike: press, drag up the screen\n"

	if cmd != null and not cmd.orders_only:
		strike += k + "B[/color] build: trenches, wire, guns, free\n"
	return "[b]YOU COMMAND %s[/b]\n" % Game.TEAM_NAME[_ours()]\
	+ """[color=#3a4048]unordered units fight on their own[/color]

""" + k + "drag[/color] select men and armour\n"\
	+ k + "click[/color] one man   " + k + "dbl[/color] his squad\n"\
	+ k + "RMB[/color] send them   " + k + "RMB enemy[/color] attack\n"\
	+ k + keys + "[/color] pick squad   " + k + "RMB[/color] order\n"\
	+ k + "M[/color] move  " + k + "F[/color] hold  " + k + "V[/color] suppress\n"\
	+ k + "Z[/color]/" + k + "X[/color] flank L/R  " + k + "C[/color] follow / assault\n"\
	+ k + "T[/color] take that house   " + k + "U[/color] fetch casualty\n"\
	+ strike\
	+ k + "BKSP[/color] hand back to the AI\n"\
	+ k + "TAB[/color] debug   " + k + "SPACE[/color] pause   " + k + "ESC[/color] menu"








func _selection_line(cmd: CommandLayer) -> String:
	if cmd == null or (cmd.selected_men.is_empty() and cmd.selected_vehicles.is_empty()):
		return ""
	var held: = 0
	for m in cmd.selected_men:
		if m.has_order():
			held += 1
	var s: = "[color=#4fbf5f][b]%d selected[/b][/color]" % cmd.selected_men.size()



	if not cmd.selected_vehicles.is_empty():
		s += "  [color=#e6c73d][b]+%d armour[/b][/color]" % cmd.selected_vehicles.size()
	if held > 0:
		s += "   [color=#666]%d under orders[/color]" % held
	s += "   [color=#666]C follow cam · RMB send · ⌫ release[/color]\n"
	return s


func _trench_controls() -> String:
	var cmd: CommandLayer = game.command
	var n: = cmd.my_squads().size() if cmd != null else 0
	return """[b]MEN[/b]
""" + "[color=#9aa]drag[/color]      box-select (men and armour)\n"\
	+ "[color=#9aa]click[/color]     one man   [color=#9aa]⌘/^ click[/color] add\n"\
	+ "[color=#9aa]double[/color]    his whole squad\n"\
	+ "[color=#9aa]right-click[/color] send them (they take cover there)\n"\
	+ "[color=#9aa]⌫[/color]         hand them back\n\n"\
	+ "[b]COMMAND[/b]\n"\
	+ "[color=#9aa]1-%d[/color]       select squad\n" % maxi(n, 1)\
	+ "[color=#9aa]right-click[/color] give the order\n"\
	+ "[color=#9aa]M F V[/color]     move / hold / suppress\n"\
	+ "[color=#9aa]Z X[/color]       flank L / flank R\n"\
	+ "[color=#9aa]C[/color]         follow unit / assault squad\n"\
	+ "[color=#9aa]U[/color]         get him (spends the squad)\n"\
	+ "[color=#9aa]⌫[/color]         release the squad\n\n"\
	+ "[b]BUILD[/b]\n"\
	+ "[color=#9aa]B[/color]         toggle build mode\n"\
	+ "[color=#9aa]5 6 7 8[/color]   trench / wire / mines / camo net\n"\
	+ "[color=#9aa]TAB[/color]       cycle tool\n"\
	+ "[color=#9aa]drag[/color]      stake out a run\n"\
	+ "[color=#9aa]right-click[/color] put the tool down (or double-tap)\n"\
	+ "[color=#9aa]right-drag[/color] call it off\n"\
	+ "[color=#666]nearby men dig it; send some if none are[/color]\n\n"\
	+ "[color=#9aa]2 fingers[/color] pan   [color=#9aa]pinch[/color] zoom\n"\
	+ "[color=#9aa]Q / E[/color] rotate   [color=#9aa]TAB[/color] debug\n"\
	+ "[color=#9aa]SPACE[/color] pause   [color=#9aa]ESC[/color] menu"









func _operation_view() -> String:
	var op: Operation = game.operation
	var t: = op.time_left()
	var s: = "\n[b]OPERATION[/b]   [color=#666]%d:%02d left[/color]\n" % [
		int(t) / 60, int(t) % 60]





	for team in game.cfg.teams:
		var col: = _hex(Game.TEAM_ACCENT[team])
		var tk: int = int(op.tickets[team])
		var tcol: = "#666"
		if tk < 25:
			tcol = "#c33"
		elif tk < 60:
			tcol = "#c92"
		s += "[color=%s]%-6s[/color] %s  [color=%s]%3d men[/color]%s\n" % [
			col, Game.TEAM_NAME[team], _op_flag_strip(team), tcol, tk, 
			_bleed_mark(team)]

	if game.cfg.spectator:
		return s

	var pt: = _ours()
	var inbound: = op.inbound_left(pt)
	if inbound > 0.0:




		s += "[color=#9fd27a][b]REINFORCEMENTS INBOUND[/b][/color]  %ds  " % int(inbound)\
		+ "[color=#9fd27a]%s corner[/color]  [color=#666]Y look[/color]\n"\
		%op.landing_name(pt)
	elif op.tickets[pt] < float(op.call_cost()):
		s += "[color=#c33]NO RESERVES LEFT[/color]  what you have is what you have\n"
	elif op.cooldown_left(pt) > 0.0:
		s += "[color=#666]next call-in in[/color] %ds\n" % int(op.cooldown_left(pt))
	else:
		s += "[color=#9fd27a][b]R[/b] call a section[/color]  "\
		+ "[color=#666]%d men, lands %s[/color]\n" % [
			op.call_cost(), op.landing_name(pt)]
	s += _contest_line(op)
	s += _selection_line(game.command)
	return s



func _bleed_mark(team: int) -> String:
	var op: Operation = game.operation
	var best: = 0
	for t in game.cfg.teams:
		best = maxi(best, op.held_by(t))
	var behind: int = best - op.held_by(team)
	if behind <= 0:
		return ""
	return "  [color=#c33]%s bleeding[/color]" % "▼".repeat(behind)








func _contest_line(op: Operation) -> String:
	var out: = ""
	for f in op.conquest.flags:
		if f.present.size() < 2 and f.contender < 0:
			continue
		var parts: Array[String] = []
		for team in f.present:
			parts.append("[color=%s]%d[/color]" % [
				_hex(Game.TEAM_ACCENT[team]), int(f.present[team])])
		if parts.is_empty():
			continue
		var tag: = "[b]%s[/b] %s" % [f.name, " v ".join(parts)]
		if f.contender >= 0 and f.progress > 0.01:
			tag += " [color=#c92]%d%%[/color]" % int(f.progress * 100.0)
		elif f.present.size() > 1:
			tag += " [color=#666]deadlocked[/color]"
		out += "   " + tag
	if out == "":
		return ""
	return "[color=#888]contested[/color]%s\n" % out



func _op_flag_strip(team: int) -> String:
	var out: = ""
	for f in game.operation.conquest.flags:
		if f.owner == team:
			out += "[color=%s][b]%s[/b][/color] " % [_hex(Game.TEAM_ACCENT[team]), f.name]
		elif f.owner >= 0:
			out += "[color=#444]%s[/color] " % f.name
		else:
			out += "[color=#888]%s[/color] " % f.name
	return out


func _operation_controls() -> String:
	return """[b]CONTROLS[/b]
""" + "[color=#9aa]drag[/color] select men   [color=#9aa]dbl[/color] whole squad\n"\
	+ "[color=#9aa]RMB[/color] send them   [color=#9aa]BKSP[/color] hand back\n"\
	+ "[color=#9aa]1-4[/color] pick squad   [color=#9aa]RMB[/color] order\n"\
	+ "[color=#9aa]M[/color] move  [color=#9aa]F[/color] hold  "\
	+ "[color=#9aa]V[/color] suppress\n"\
	+ "[color=#9aa]Z[/color]/[color=#9aa]X[/color] flank L/R  "\
	+ "[color=#9aa]C[/color] follow selected / assault squad\n"\
	+ "[color=#9aa]P[/color] capture   [color=#666]stand on the point and hold it[/color]\n"\
	+ "[color=#9aa]U[/color] fetch casualty   [color=#9aa]BKSP[/color] stand down\n"\
	+ "[color=#9aa]R[/color] call a section   [color=#9aa]Y[/color] look at the LZ\n"\
	+ "[color=#9aa]B[/color] build   [color=#9aa]5-8[/color] trench/wire/mine/net\n"\
	+ "[color=#9aa]TAB[/color] debug   [color=#9aa]SPACE[/color] pause   "\
	+ "[color=#9aa]ESC[/color] menu\n"\
	+ "[color=#666]enemies are shown only while your men can see them[/color]"



func _scoreboard() -> String:
	var s: = ""
	for t in game.cfg.teams:
		var col: = _hex(Game.TEAM_ACCENT[t])
		s += "[color=%s][b]%-6s[/b][/color] %2d up" % [col, Game.TEAM_NAME[t], _standing(t)]
		var d: = _downed(t)
		if d > 0:
			s += " [color=#c33]+%d down[/color]" % d
		if game.conquest != null:
			s += "   [color=#444]%3d tickets[/color]   %s" % [
				int(game.conquest.tickets[t]), _flag_strip(t)]
		s += "\n"
	if game.conquest == null:
		s += "[color=#666]score %s[/color]\n" % str(game.score)
	return s




func _flag_strip(team: int) -> String:
	var out: = ""
	for f in game.conquest.flags:
		if f.owner == team:
			out += "[color=%s][b]%s[/b][/color] " % [_hex(Game.TEAM_ACCENT[team]), f.name]
		elif f.owner >= 0:
			out += "[color=#bbb]%s[/color] " % f.name
		else:
			out += "[color=#888]%s[/color] " % f.name
	return out


func _command_view() -> String:
	var s: = "\n"
	for team in game.cfg.teams:
		var col: = _hex(Game.TEAM_ACCENT[team])
		for sq in game.squads:
			if sq.team != team:
				continue



			var ammo: float = sq.ammo_state()
			s += "[color=%s][b]%s[/b][/color]  [color=#555]%s[/color]  [color=%s]ammo %d%%[/color]\n" % [
				col, sq.name, sq.plan_name(), 
				"#2a8" if ammo > 0.45 else ("#c92" if ammo > 0.18 else "#c33"), 
				int(ammo * 100.0)]
			for m in sq.members:
				if not is_instance_valid(m):
					continue
				s += _soldier_line(m, sq)
	return s


func _soldier_line(brain, sq) -> String:
	var sol = brain.body
	var cls: SoldierClass = sol.cls


	var kit: = "[color=%s]%s[/color]" % [SoldierClass.COLOUR[cls.kind], cls.tag()]
	if sol.dead:
		return "  [color=#999]%s KIA[/color]\n" % cls.tag()
	if sol.downed:
		var left: = int(sol.bleed_limit() - sol.downed_t)
		return "  [color=#c33]%s DOWN[/color] bleeding %2ds%s\n" % [
			cls.tag(), left, 
			"  [color=#2a8]MEDIC[/color]" if sol.being_healed
			else ("  [color=#c92]dragged[/color]" if sol.being_dragged else "")]

	var role: = ""
	match sq.order_of(brain):
		Squad.Order.BASE_OF_FIRE: role = "[color=#c60]fire[/color]"
		Squad.Order.MANOEUVRE: role = "[color=#06c]flank[/color]"
		_: role = "[color=#888]----[/color]"

	var lead: = "[color=#fc0]≣[/color]" if sq.leader == brain else " "

	var tgt: = "-"
	if brain.has_target():
		tgt = "SEEN" if brain.target_visible() else "memory"




	var ammo: = "[color=%s]%3d[/color]/%d" % [
		"#c33" if sol.dry() else ("#c92" if brain.husbanding() else "#666"), 
		sol.ammo, sol.spare_mags]






	var doing: String = brain.state_name()
	var drone: = ""
	if sol.drone_op != null and is_instance_valid(sol.drone_op):
		if sol.drone_op.busy():
			doing = sol.drone_op.status()
		drone = "  [color=#2aa]fpv%d[/color]" % sol.drone_op.drones_left
	return "  %s%s %-5s %-9s hp[color=%s]%3d[/color] %s %s%s%s%s\n" % [
		lead, kit, role, doing, _hp_col(sol.hp), int(sol.hp), 
		ammo, tgt, 
		"  [color=#c33]SUPP[/color]" if sol.suppression > 0.5 else "", 
		"  [color=#666]nade%d[/color]" % sol.grenades if sol.grenades > 0 else "", 
		drone]


func _update_banner() -> void :
	var over: bool = game.match_over or game._round_over_t > 0.0
	if not over or game.winner < 0:
		_banner.visible = false
		return
	_banner.visible = true



	var rts: bool = game.supply != null
	_banner.text = "%s %s" % [Game.TEAM_NAME[game.winner], 
		"WINS" if game.conquest != null or game.operation != null or rts
		else "WINS THE ROUND"]
	if rts and String(game.win_reason) != "":
		_banner.text += "\n" + String(game.win_reason).to_upper()
	_banner.add_theme_color_override("font_color", Game.TEAM_ACCENT[game.winner])


func _hp_col(hp: float) -> String:
	if hp > 66.0:
		return "#2a8"
	if hp > 33.0:
		return "#c92"
	return "#c33"


func _standing(team: int) -> int:
	var n: = 0
	for s in game.soldiers:
		if s.team == team and not s.dead and not s.downed:
			n += 1
	return n


func _downed(team: int) -> int:
	var n: = 0
	for s in game.soldiers:
		if s.team == team and not s.dead and s.downed:
			n += 1
	return n
