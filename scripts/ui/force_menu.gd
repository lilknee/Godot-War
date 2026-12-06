class_name ForceMenu
extends CanvasLayer





























signal done()

static var BG: = Color(0.06, 0.07, 0.09, 0.96)

enum Col{DEFENCE, ATTACK}




const KIND_ROWS: = [SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.SUPPORT, 
	SoldierClass.Kind.LMG, SoldierClass.Kind.MARKSMAN, SoldierClass.Kind.MEDIC, 
	SoldierClass.Kind.ROCKET, SoldierClass.Kind.DRONE, 
	SoldierClass.Kind.MORTAR, SoldierClass.Kind.ENGINEER]










const PAIRED: = {
	SoldierClass.Kind.MORTAR: SoldierClass.Kind.MORTAR_AMMO, 
	SoldierClass.Kind.ATGM: SoldierClass.Kind.ATGM_AMMO, 
	SoldierClass.Kind.SNIPER: SoldierClass.Kind.SPOTTER, 
}

















const VEHICLE_ROWS: = [
	["TANK", "trench_attack_tanks", true], 
	["APC", "trench_attack_apcs", true], 
	["GRAD", "trench_attack_grads", true], 
	["TECHNICAL", "trench_attack_techs", false], 
]





const DEF_NOTE: = {
	SoldierClass.Kind.RIFLEMAN:
		"the body that holds a bay. Two grenades for whoever gets close; a hull "
		+ "that has parked up and started shooting into your line is the rocket "
		+ "man's.", 
	SoldierClass.Kind.SUPPORT:
		"the crate. A trench is the one position nobody can walk back from "
		+ "under fire, so a line with no support in it goes quiet in about two "
		+ "minutes and stays quiet for the rest of the wave.", 
	SoldierClass.Kind.LMG:
		"a hundred rounds at 800 rpm down a fixed line of approach. This is the "
		+ "single most valuable man on a defence and it is not close -- an "
		+ "assault that cannot look up cannot cross the last forty metres.", 
	SoldierClass.Kind.MARKSMAN:
		"58 damage at 74 m. He punishes the standoff and the recce -- the "
		+ "attack spends seven seconds looking at your line before it moves, "
		+ "and he is what makes that expensive.", 
	SoldierClass.Kind.MEDIC:
		"a casualty in a trench is on a floor nobody can see into, which is the "
		+ "best place in the game to be picked up. He is worth more here than "
		+ "anywhere else on the map.", 
	SoldierClass.Kind.ROCKET:
		"four warheads. For the hull that comes with the wave, and for the "
		+ "compound the attack forms up behind.", 
	SoldierClass.Kind.ENGINEER:
		"puts a track back on. The defence's own hulls sit in their pits and "
		+ "take hits on the flank; with him behind the line one of them loses a "
		+ "track for a minute rather than for the match.", 
	SoldierClass.Kind.MORTAR:
		"two men and a 60 mm tube, and the one weapon a fixed line owns that "
		+ "shoots over its own parapet. They come into action behind the "
		+ "position -- in a bay if there is one, which is what they will pick "
		+ "-- and drop rounds on the standoff and on the forming-up ground "
		+ "before the wave has committed. Bought as a pair; while they are "
		+ "serving it neither of them is holding a bay.", 
	SoldierClass.Kind.DRONE:
		"four aircraft that reach the standoff. He is the only thing a fixed "
		+ "position has that touches the enemy before the enemy has committed "
		+ "-- and while he is flying he is not holding a bay.", 
}

const ATK_NOTE: = {
	SoldierClass.Kind.RIFLEMAN:
		"the wave's bodies. Cheap in every sense: what makes an assault work "
		+ "here is that the line has to shoot all of them.", 
	SoldierClass.Kind.SUPPORT:
		"keeps the attack firing through a long approach. Take him out and a "
		+ "wave that gets fixed at the standoff runs dry and stops being a wave.", 
	SoldierClass.Kind.LMG:
		"the base of fire. The wave's plan puts one squad on your line while "
		+ "the rest go round -- gunners are what make that pin actually hold, "
		+ "and a wave with none of them flanks into a position that is still "
		+ "looking at it.", 
	SoldierClass.Kind.MARKSMAN:
		"punishes a peek. He is what stops a trench being free: with none in "
		+ "the wave your men can stand up on a metronome, and with three you "
		+ "have to time it.", 
	SoldierClass.Kind.MEDIC:
		"puts the attack's casualties back up. Waves end when the last attacker "
		+ "is down, so a medic in one is directly more wave.", 
	SoldierClass.Kind.ROCKET:
		"four warheads into your parapet. The one thing in an infantry wave "
		+ "that goes [i]through[/i] what you dug rather than over it -- if your line "
		+ "keeps holding for free, this is the row.", 
	SoldierClass.Kind.ENGINEER:
		"keeps the wave's hull moving. A rocket into its flank throws a track; "
		+ "with him in the wave it is back on the road a minute later, without "
		+ "him it is a pillbox where it stopped.", 
	SoldierClass.Kind.MORTAR:
		"two men and a 60 mm tube behind the forming-up point. A trench is the "
		+ "one position in this game a flat trajectory cannot reach into, and "
		+ "this is the answer: the rounds come down [i]on[/i] the bay rather "
		+ "than at the parapet in front of it. Slow, and it has to come into "
		+ "action inside 210 m of the line to reach at all.", 
	SoldierClass.Kind.DRONE:
		"flies one into the floor of a bay, where every metre of earth you dug "
		+ "is behind the warhead. Camouflage netting over a bay is the only "
		+ "answer there is -- see the build phase.", 
}

const VEH_NOTE: = [
	"a gun that reloads slowly and a burst half again a grenade's, and it "
		+ "arrives with the wave and leads it in. Rockets or a good deep bay; "
		+ "there is no third answer.", 
	"no main gun, ten men inside and six on the roof. It is how a wave crosses "
		+ "the open ground in front of your line instead of walking it.", 
	"thirty rockets onto a circle it picks itself, out to 340 m, from ground "
		+ "you will never reach. It does not kill a trench so much as make one "
		+ "unbearable for a quarter of a minute -- which is exactly as long as "
		+ "the assault behind it needs.", 
]





const DEF_VEH_NOTE: = [
	"parked behind your line it is a gun that reaches the standoff and a piece "
		+ "of cover that moves, and it is the only thing you own that answers "
		+ "the wave's own armour before it is on the parapet. It is also the "
		+ "loudest target on the map: park it on the objective and every rocket "
		+ "in the wave is already aimed.", 
	"no main gun, and in a fixed defence that makes it a wall you can put where "
		+ "the trench is thin -- across the open flank, or in front of the bay "
		+ "you ran out of supplies to dig.", 
	"thirty rockets onto a circle you draw, out to 340 m, from behind your own "
		+ "line. It reaches the standoff and the recce -- the seven seconds the "
		+ "wave spends looking at your position before it commits -- which is "
		+ "the one moment every attacker is stood still and grouped up.", 
]




const OPTION_NOTE: = [
	"MOUNTED puts the wave on its own vehicles: the compartments first, then "
		+ "the decks of whatever is left. They ride to about 26 m and debus "
		+ "toward you, so a carrier crosses the ground the walking version "
		+ "dies on. What it costs the attack is real -- men in a box are not "
		+ "shooting, and a hull killed on the way in takes the section with "
		+ "it. ON FOOT is the old behaviour: everybody walks, the hulls "
		+ "advance beside them. With no transport in the wave the two are the "
		+ "same thing.", 
	"How long you get between waves, as a multiplier on the build phase. "
		+ "Under one is the relentless end, and it is the clock that moves "
		+ "rather than the size of the wave -- what makes a defence feel "
		+ "pressed is not being allowed to finish anything, and a bigger wave "
		+ "is the row above. It will not go below one bay's worth of digging: "
		+ "a defence that cannot build is not a hard defence, it is a "
		+ "different game.", 
]

var cfg: MatchConfig = null

var _row: = 0
var _col: int = Col.DEFENCE
var _list: RichTextLabel
var _hint: Label


func _ready() -> void :
	layer = 41
	process_mode = Node.PROCESS_MODE_ALWAYS

	var panel: = ColorRect.new()
	panel.color = BG
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(panel)

	var title: = Label.new()
	title.text = "ORDER OF BATTLE"
	title.position = Vector2(64, 50)
	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", Color(0.9, 0.92, 0.95))
	add_child(title)

	var sub: = Label.new()
	sub.text = "who holds the line, and what comes at it. No budget, no ceiling."
	sub.position = Vector2(66, 106)
	sub.add_theme_font_size_override("font_size", 17)
	sub.add_theme_color_override("font_color", Color(0.55, 0.6, 0.66))
	add_child(sub)

	_list = RichTextLabel.new()
	_list.bbcode_enabled = true
	_list.scroll_active = false
	_list.position = Vector2(64, 150)
	_list.size = Vector2(1080, 680)
	_list.add_theme_font_size_override("normal_font_size", 19)
	_list.add_theme_font_size_override("bold_font_size", 19)
	add_child(_list)

	_hint = Label.new()
	_hint.position = Vector2(64, 838)
	_hint.add_theme_font_size_override("font_size", 16)
	_hint.add_theme_color_override("font_color", Color(0.55, 0.6, 0.66))
	add_child(_hint)









func open(c: MatchConfig) -> void :
	cfg = c






	if cfg.trench_defence.size() != SoldierClass.NAME.size():
		cfg.trench_defence = cfg.defence_force()
	if cfg.trench_attack.size() != SoldierClass.NAME.size():
		cfg.trench_attack = cfg.attack_force()




	if cfg.trench_defence_hulls.size() != 3:
		cfg.trench_defence_hulls = cfg.defence_hulls()
	visible = true
	_refresh()





const OPTION_ROWS: = 2

func _rows() -> int:
	return KIND_ROWS.size() + VEHICLE_ROWS.size() + OPTION_ROWS


func _step(d: int) -> void :
	if _row < KIND_ROWS.size():
		var arr: Array = cfg.trench_defence if _col == Col.DEFENCE\
		else cfg.trench_attack
		var k: int = KIND_ROWS[_row]



		arr[k] = maxi(int(arr[k]) + d, 0)


		if PAIRED.has(k):
			arr[PAIRED[k]] = arr[k]
		return
	var i: int = _row - KIND_ROWS.size()
	if i >= VEHICLE_ROWS.size():
		_step_option(i - VEHICLE_ROWS.size(), d)
		return
	if _col == Col.DEFENCE:

		if not bool(VEHICLE_ROWS[i][2]):
			return
		cfg.trench_defence_hulls[i] = maxi(
			int(cfg.trench_defence_hulls[i]) + d, 0)
		return
	var field: String = VEHICLE_ROWS[i][1]
	cfg.set(field, maxi(int(cfg.get(field)) + d, 0))











func _step_option(i: int, d: int) -> void :
	if i == 0:
		cfg.trench_mounted = not cfg.trench_mounted
		return



	cfg.trench_pressure = clampf(
		snappedf(cfg.trench_pressure - float(d) * 0.125, 0.125), 0.25, 1.6)



func _reset_col() -> void :
	if _col == Col.DEFENCE:
		cfg.trench_defence = MatchConfig.template_force(
			cfg.squads_per_team * cfg.units_per_squad)


		cfg.trench_defence_hulls = [1, 0, 0]
		return
	cfg.trench_attack = MatchConfig.template_force(cfg.units_per_squad)
	cfg.trench_attack_tanks = 0
	cfg.trench_attack_apcs = 0
	cfg.trench_attack_grads = 0
	cfg.trench_attack_techs = 0
	cfg.trench_mounted = true
	cfg.trench_pressure = 1.0


func _clear_col() -> void :
	if _col == Col.DEFENCE:
		cfg.trench_defence = MatchConfig.zero_force()
		cfg.trench_defence_hulls = [0, 0, 0]
		return
	cfg.trench_attack = MatchConfig.zero_force()
	cfg.trench_attack_tanks = 0
	cfg.trench_attack_apcs = 0
	cfg.trench_attack_grads = 0
	cfg.trench_attack_techs = 0






func _wave_squads(wave: int) -> int:
	return maxi(1, int(round((1.0 + floor(float(wave) / 2.0)) * cfg.wave_scale())))


func _refresh() -> void :
	var s: = _headline()
	s += _table()
	s += "\n[color=#6f7780]%s[/color]\n" % _note()
	s += "\n[color=#9fd27a][b]ENTER[/b]  back to the match[/color]"
	s += "        [color=#7d848c][b]ESC[/b]  back[/color]"
	_list.text = s
	_hint.text = "↑↓ choose     ←→ one     SHIFT+←→ ten     TAB defence / attack"\
	+ "     R template     X none     ENTER back"




func _headline() -> String:
	var d_men: = cfg.defence_men()
	var d_secs: int = cfg.defence_squads().size()
	var a_men: = cfg.attack_men()
	var first: = _wave_squads(1)
	var fifth: = _wave_squads(5)

	var s: = "[color=%s]DEFENCE[/color]  [b]%d[/b] men in %d section%s" % [
		"#ffffff" if _col == Col.DEFENCE else "#7d848c", d_men, d_secs, 
		"" if d_secs == 1 else "s"]



	var mine: = cfg.defence_hull_count()
	if mine > 0:
		s += " [color=#c9a227]+ %d hull%s[/color]" % [
			mine, "" if mine == 1 else "s"]
	s += "        [color=%s]ATTACK[/color]  [b]%d[/b] a squad" % [
		"#ffffff" if _col == Col.ATTACK else "#7d848c", a_men]
	s += " · [b]%d[/b] squad%s in wave 1, %d by wave 5" % [
		first, "" if first == 1 else "s", fifth]
	var hulls: = cfg.attack_hulls()
	if hulls > 0:
		s += " · [color=#c9a227]%d hull%s a wave[/color]" % [
			hulls, "" if hulls == 1 else "s"]
	s += "\n[color=#7d848c]   wave 1 puts %d men and %d hulls on the map[/color]\n\n"\
	%[a_men * first, hulls]




	if d_men <= 0:
		s += "[color=#c05a4a]nobody on the defence: the position is lost the "\
		+ "moment the first wave reaches it.[/color]\n"
	if a_men <= 0 and hulls <= 0:
		s += "[color=#c05a4a]nothing on the attack: every wave is beaten the "\
		+ "instant it starts, and the match is a build phase on a loop.[/color]\n"
	elif a_men <= 0:
		s += "[color=#c9a227]armour only: no infantry in the wave, so nothing "\
		+ "can take the objective -- the hulls have to kill the position.[/color]\n"
	if a_men * first + d_men > 220:
		s += "[color=#c9a227]that is a lot of men. Nothing here will stop you; "\
		+ "the frame rate might.[/color]\n"
	if d_men > 0 or a_men > 0:
		s += "\n"
	return s











func _table() -> String:
	var s: = "[table=3]"
	s += _cell("[color=#7d848c]         [/color]")\
	+ _cell("[color=#7d848c]   DEFENCE[/color]")\
	+ _cell("[color=#7d848c]   ATTACK[/color]")
	for i in KIND_ROWS.size():
		var k: int = KIND_ROWS[i]
		s += _line(i, _row_name(k), SoldierClass.COLOUR[k], 
			str(int(cfg.trench_defence[k])), str(int(cfg.trench_attack[k])))
	s += _cell(" ") + _cell("[color=#7d848c]   on the map[/color]")\
	+ _cell("[color=#7d848c]   per wave[/color]")
	for i in VEHICLE_ROWS.size():
		var row: Array = VEHICLE_ROWS[i]
		var d_txt: = "-"
		if bool(row[2]):
			d_txt = str(int(cfg.trench_defence_hulls[i]))
		s += _line(KIND_ROWS.size() + i, row[0], "#c9a227", 
			d_txt, str(int(cfg.get(row[1]))))
	s += _cell(" ") + _cell(" ") + _cell(" ")
	var base: = KIND_ROWS.size() + VEHICLE_ROWS.size()
	s += _line(base, "ARRIVE", "#8fbcd4", 
		"", "MOUNTED" if cfg.trench_mounted else "ON FOOT")
	s += _line(base + 1, "PRESSURE", "#8fbcd4", "", _pressure_text())
	return s + "[/table]\n"





func _pressure_text() -> String:
	var mid: float = cfg.build_seconds_for(
		maxf(float(cfg.build_seconds) * 0.5, 25.0))
	return "%.2fx  (%d s to dig)" % [cfg.trench_pressure, int(round(mid))]





func _row_name(k: int) -> String:
	return "MORTAR TEAM" if k == SoldierClass.Kind.MORTAR\
	else SoldierClass.NAME[k]


func _cell(body: String) -> String:
	return "[cell]%s[/cell]" % body





func _line(i: int, name: String, tint: String, d_txt: String, 
		a_txt: String) -> String:
	var sel: bool = i == _row
	var lead: = "#ffffff" if sel else "#7d848c"
	var dead: = "#4a5058"
	var d_col: = dead
	var a_col: = dead
	if _col == Col.DEFENCE:
		d_col = "#ffffff" if sel else "#a9b0b8"
	else:
		a_col = "#ffffff" if sel else "#a9b0b8"



	return _cell("[color=%s]%s [/color][color=%s]%s[/color]" % [
		lead, "▸" if sel else "  ", "#ffffff" if sel else tint, name])\
		+ _cell("[color=%s]   %s[/color]" % [d_col, d_txt])\
		+ _cell("[color=%s]   %s[/color]" % [a_col, a_txt])


func _note() -> String:
	if _row >= KIND_ROWS.size():
		var i: int = _row - KIND_ROWS.size()
		if i >= VEHICLE_ROWS.size():
			return OPTION_NOTE[i - VEHICLE_ROWS.size()]
		if _col == Col.DEFENCE:
			return DEF_VEH_NOTE[i] if i < DEF_VEH_NOTE.size()\
			else "no defence version of this one -- see `VEHICLE_ROWS`."
		return VEH_NOTE[i]
	var k: int = KIND_ROWS[_row]
	return DEF_NOTE[k] if _col == Col.DEFENCE else ATK_NOTE[k]




func _input(e: InputEvent) -> void :
	if not visible or not (e is InputEventKey) or not e.pressed or e.echo:
		return



	var d: int = 10 if e.shift_pressed else 1
	match e.keycode:
		KEY_UP, KEY_W: _row = wrapi(_row - 1, 0, _rows())
		KEY_DOWN, KEY_S: _row = wrapi(_row + 1, 0, _rows())
		KEY_LEFT, KEY_A: _step( - d)
		KEY_RIGHT, KEY_D: _step(d)
		KEY_TAB: _col = Col.ATTACK if _col == Col.DEFENCE else Col.DEFENCE
		KEY_R: _reset_col()
		KEY_X: _clear_col()
		KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE:
			visible = false
			done.emit()
			get_viewport().set_input_as_handled()
			return
		_:
			return
	_refresh()
	get_viewport().set_input_as_handled()
