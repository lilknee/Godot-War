class_name ArmyMenu
extends CanvasLayer
























signal done()

static var BG: = Color(0.06, 0.07, 0.09, 0.96)


enum Extra{SECTIONS, PRESET, SAVE}
const EXTRA_ROWS: = 3

const EXTRA_NAME: = ["SECTIONS", "PRESET", "SAVE AS"]

const EXTRA_NOTE: = [
	"how many sections this side's men are dealt into. Interleaved rather than "
		+ "grouped, so every section gets a gunner before any section gets a "
		+ "second one -- grouped, the first section takes all of them and the "
		+ "last one is eight riflemen. It is also what the spawn lanes are "
		+ "spaced off, so a side in one section arrives as one body of men.", 
	"a saved matchup: every side's army under one name. ←→ walks the list, "
		+ "ENTER loads it over both columns, DELETE throws it away. Presets "
		+ "live on this machine only -- nothing headless can read one, so a "
		+ "value you want a benchmark to see belongs in the source.", 
	"ENTER, then type a name. It saves every side at once, because the thing "
		+ "worth keeping is the fight rather than half of it -- eight gunners "
		+ "in a village against three tanks is a matchup, and either column on "
		+ "its own is a list.", 
]

var cfg: MatchConfig = null

var _row: = 0
var _side: = 0
var _list: RichTextLabel
var _aside: RichTextLabel
var _hint: Label
var _name: LineEdit
var _naming: = false
var _presets: Array = []
var _preset: = 0
var _said: = ""


func _ready() -> void :
	layer = 41
	process_mode = Node.PROCESS_MODE_ALWAYS

	var panel: = ColorRect.new()
	panel.color = BG
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(panel)

	var title: = Label.new()
	title.text = "ARMIES"
	title.position = Vector2(64, 42)
	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", Color(0.9, 0.92, 0.95))
	add_child(title)

	var sub: = Label.new()
	sub.text = "what each side brings. No budget, no ceiling -- and it can be saved under a name."
	sub.position = Vector2(66, 98)
	sub.add_theme_font_size_override("font_size", 17)
	sub.add_theme_color_override("font_color", Color(0.55, 0.6, 0.66))
	add_child(sub)

	_list = RichTextLabel.new()
	_list.bbcode_enabled = true
	_list.scroll_active = false
	_list.position = Vector2(64, 142)








	_list.size = Vector2(640, 712)
	_list.add_theme_font_size_override("normal_font_size", 17)
	_list.add_theme_font_size_override("bold_font_size", 17)
	add_child(_list)

	_aside = RichTextLabel.new()
	_aside.bbcode_enabled = true
	_aside.scroll_active = false
	_aside.position = Vector2(720, 230)
	_aside.size = Vector2(800, 624)
	_aside.add_theme_font_size_override("normal_font_size", 17)
	_aside.add_theme_font_size_override("bold_font_size", 17)
	add_child(_aside)

	_name = LineEdit.new()
	_name.position = Vector2(64, 858)
	_name.size = Vector2(420, 34)
	_name.max_length = ArmyPreset.NAME_MAX
	_name.placeholder_text = "name this matchup"
	_name.visible = false
	_name.text_submitted.connect(_on_named)
	add_child(_name)

	_hint = Label.new()
	_hint.position = Vector2(64, 866)
	_hint.add_theme_font_size_override("font_size", 16)
	_hint.add_theme_color_override("font_color", Color(0.55, 0.6, 0.66))
	add_child(_hint)









func open(c: MatchConfig) -> void :
	cfg = c




	cfg.seed_armies()
	_presets = ArmyPreset.list()
	_preset = clampi(_preset, 0, maxi(_presets.size() - 1, 0))
	_side = clampi(_side, 0, cfg.teams - 1)
	_said = ""
	visible = true
	_refresh()




func _rows() -> int:
	return LoadoutMenu.KIND_ROWS.size() + LoadoutMenu.VEHICLE_ROWS.size()\
	+ EXTRA_ROWS


func _army() -> Army:
	return cfg.sandbox_army(_side)







func _hull_slot(i: int) -> int:
	return Army.HULL_FIELDS.find(String(LoadoutMenu.VEHICLE_ROWS[i][1]))


func _step(d: int) -> void :
	var kinds: int = LoadoutMenu.KIND_ROWS.size()
	var vehs: int = LoadoutMenu.VEHICLE_ROWS.size()
	if _row < kinds:
		var k: int = LoadoutMenu.KIND_ROWS[_row]
		_army().set_men(k, int(_army().men[k]) + d)
		return
	if _row < kinds + vehs:
		var slot: = _hull_slot(_row - kinds)

		if slot >= 0 and d > 0 and int(Army.HULL_KIND[slot]) == Vehicle.Kind.TOS\
		and not Faction.fields(Game.faction_of(_side), Vehicle.Kind.TOS):
			return

		if slot >= 0 and d > 0 and not LoadoutMenu.row_fielded(
				String(LoadoutMenu.VEHICLE_ROWS[_row - kinds][1]), Game.faction_of(_side)):
			return

		if slot >= 0 and d > 0 and Vehicle.MRAP.is_kind(int(Army.HULL_KIND[slot]))\
		and not Faction.fields(Game.faction_of(_side), int(Army.HULL_KIND[slot])):
			return

		if slot >= 0 and d > 0 and int(Army.HULL_KIND[slot]) == Vehicle.Kind.JEEP\
		and not Faction.fields(Game.faction_of(_side), Vehicle.Kind.JEEP):
			return
		if slot >= 0:
			_army().set_hulls(slot, int(_army().hulls[slot]) + d)
		return
	match _row - kinds - vehs:
		Extra.SECTIONS:
			_army().sections = maxi(_army().sections + (1 if d > 0 else -1), 1)
		Extra.PRESET:
			if not _presets.is_empty():
				_preset = wrapi(_preset + (1 if d > 0 else -1), 0, 
					_presets.size())
				_said = ""
		_:
			pass



func _reset_side() -> void :
	cfg.sandbox_armies[_side] = cfg.default_army()
	_said = "%s back to the battle-size force" % Game.TEAM_NAME[_side]


func _clear_side() -> void :
	cfg.sandbox_armies[_side] = Army.new()
	_said = "%s is empty" % Game.TEAM_NAME[_side]


func _load_preset() -> void :
	if _presets.is_empty():
		return
	var name: String = _presets[_preset]
	var got: = ArmyPreset.read(name, cfg.teams)
	if got.is_empty():
		_said = "could not read %s" % name
		return




	for t in cfg.teams:
		if t < got.size():
			cfg.sandbox_armies[t] = got[t]
	_said = "loaded %s" % name


func _delete_preset() -> void :
	if _presets.is_empty():
		return
	var name: String = _presets[_preset]
	if ArmyPreset.erase(name):
		_said = "deleted %s" % name
	_presets = ArmyPreset.list()
	_preset = clampi(_preset, 0, maxi(_presets.size() - 1, 0))


func _begin_naming() -> void :
	_naming = true
	_name.visible = true
	_name.text = _presets[_preset] if not _presets.is_empty() else ""
	_name.grab_focus()
	_name.select_all()
	_refresh()


func _end_naming() -> void :
	_naming = false
	_name.visible = false
	_name.release_focus()
	_refresh()


func _on_named(text: String) -> void :
	var armies: Array = []
	for t in cfg.teams:
		armies.append(cfg.sandbox_army(t))
	if ArmyPreset.write(text, armies):
		_presets = ArmyPreset.list()
		var i: int = _presets.find(text.strip_edges())
		_preset = maxi(i, 0)
		_said = "saved %s" % text.strip_edges()
	else:
		_said = "that name will not do -- letters and digits, please"
	_end_naming()




func _refresh() -> void :
	if cfg == null:
		return
	_list.text = _headline() + _table()


	var s: = "[color=#6f7780]%s[/color]\n" % _note()
	if not _said.is_empty():
		s += "\n[color=#9fd27a]%s[/color]\n" % _said
	s += "\n[color=#9fd27a][b]ENTER[/b]  %s[/color]" % (
		"type a name, then ENTER" if _naming else "back to the match")
	_aside.text = s
	_hint.text = "↑↓ choose     ←→ one     SHIFT+←→ ten     TAB side"\
	+ "     R battle-size force     X empty     DELETE remove preset     ESC back"


func _headline() -> String:
	var s: = ""
	var empty: Array = []
	for t in cfg.teams:
		var a: Army = cfg.sandbox_army(t)
		var col: String = "#%s" % Game.TEAM_ACCENT[t % Game.TEAM_ACCENT.size()].to_html(false)
		if t > 0:
			s += "        "
		s += "[color=%s]%s[/color]  [b]%d[/b] men" % [
			col if t == _side else "#7d848c", Game.TEAM_NAME[t], a.total_men()]
		if a.total_hulls() > 0:
			s += " [color=#c9a227]+ %d hull%s[/color]" % [a.total_hulls(), 
				"" if a.total_hulls() == 1 else "s"]
		if a.total_men() <= 0 and a.total_hulls() <= 0:
			empty.append(Game.TEAM_NAME[t])
	s += "\n\n"
	if not empty.is_empty():
		s += "[color=#c05a4a]%s has nobody in it: the round is over the " %\
		" and ".join(empty)\
		+ "moment it starts.[/color]\n\n"
	return s









func _table() -> String:
	var s: = "[table=%d]" % (cfg.teams + 1)
	s += _cell("[color=#7d848c]         [/color]")
	for t in cfg.teams:
		s += _cell("[color=#7d848c]   %s[/color]" % Game.TEAM_NAME[t])
	for i in LoadoutMenu.KIND_ROWS.size():
		var k: int = LoadoutMenu.KIND_ROWS[i]
		var vals: Array = []
		for t in cfg.teams:
			vals.append(str(int(cfg.sandbox_army(t).men[k])))
		s += _line(i, LoadoutMenu.row_name(k), SoldierClass.COLOUR[k], vals)
	s += _cell(" ")
	for _t in cfg.teams:
		s += _cell(" ")
	for i in LoadoutMenu.VEHICLE_ROWS.size():
		var slot: = _hull_slot(i)
		var vals: Array = []
		for t in cfg.teams:
			vals.append(str(int(cfg.sandbox_army(t).hulls[slot])) if slot >= 0 else "-")
		s += _line(LoadoutMenu.KIND_ROWS.size() + i, 
			LoadoutMenu.vehicle_label(String(LoadoutMenu.VEHICLE_ROWS[i][1]), -1), "#c9a227", vals)
	s += _cell(" ")
	for _t in cfg.teams:
		s += _cell(" ")
	var base: int = LoadoutMenu.KIND_ROWS.size() + LoadoutMenu.VEHICLE_ROWS.size()
	var secs: Array = []
	for t in cfg.teams:
		secs.append(str(cfg.sandbox_army(t).section_count()))
	s += _line(base + Extra.SECTIONS, EXTRA_NAME[Extra.SECTIONS], "#8fbcd4", secs)



	s += _wide(base + Extra.PRESET, EXTRA_NAME[Extra.PRESET], 
		_presets[_preset] if not _presets.is_empty() else "none saved yet")
	s += _wide(base + Extra.SAVE, EXTRA_NAME[Extra.SAVE], 
		"typing..." if _naming else "ENTER to name this matchup")
	return s + "[/table]\n"


func _cell(body: String) -> String:
	return "[cell]%s[/cell]" % body


func _line(i: int, name: String, tint: String, vals: Array) -> String:
	var sel: bool = i == _row
	var lead: = "#ffffff" if sel else "#7d848c"
	var s: = _cell("[color=%s]%s [/color][color=%s]%s[/color]" % [
		lead, "▸" if sel else "  ", "#ffffff" if sel else tint, name])
	for t in vals.size():
		var live: bool = t == _side
		var col: = "#4a5058"
		if live:
			col = "#ffffff" if sel else "#a9b0b8"
		s += _cell("[color=%s]   %s[/color]" % [col, vals[t]])
	return s


func _wide(i: int, name: String, value: String) -> String:
	var sel: bool = i == _row
	var lead: = "#ffffff" if sel else "#7d848c"
	var s: = _cell("[color=%s]%s [/color][color=%s]%s[/color]" % [
		lead, "▸" if sel else "  ", "#ffffff" if sel else "#8fbcd4", name])
	s += _cell("[color=%s]   %s[/color]" % [
		"#ffffff" if sel else "#a9b0b8", value])
	for _t in maxi(cfg.teams - 1, 0):
		s += _cell(" ")
	return s


func _note() -> String:
	var kinds: int = LoadoutMenu.KIND_ROWS.size()
	var vehs: int = LoadoutMenu.VEHICLE_ROWS.size()
	if _row < kinds:
		var k: int = LoadoutMenu.KIND_ROWS[_row]
		return String(LoadoutMenu.KIND_NOTE.get(k, ""))
	if _row < kinds + vehs:
		return _veh_note(_row - kinds)
	return EXTRA_NOTE[_row - kinds - vehs]









func _veh_note(i: int) -> String:
	if i < 0 or i >= LoadoutMenu.VEHICLE_ROWS.size():
		return ""
	return LoadoutMenu.vehicle_note(String(LoadoutMenu.VEHICLE_ROWS[i][1]), Game.faction_of(_side))




func _input(e: InputEvent) -> void :
	if not visible or not (e is InputEventKey) or not e.pressed or e.echo:
		return



	if _naming:
		if e.keycode == KEY_ESCAPE:
			_end_naming()
			get_viewport().set_input_as_handled()
		return
	var d: int = 10 if e.shift_pressed else 1
	var base: int = LoadoutMenu.KIND_ROWS.size()\
	+ LoadoutMenu.VEHICLE_ROWS.size()
	match e.keycode:
		KEY_UP, KEY_W: _row = wrapi(_row - 1, 0, _rows())
		KEY_DOWN, KEY_S: _row = wrapi(_row + 1, 0, _rows())
		KEY_LEFT, KEY_A: _step( - d)
		KEY_RIGHT, KEY_D: _step(d)
		KEY_TAB: _side = wrapi(_side + 1, 0, cfg.teams)
		KEY_R: _reset_side()
		KEY_X: _clear_side()
		KEY_DELETE:
			if _row == base + Extra.PRESET:
				_delete_preset()
		KEY_ENTER, KEY_KP_ENTER:
			if _row == base + Extra.PRESET:
				_load_preset()
			elif _row == base + Extra.SAVE:
				_begin_naming()
				get_viewport().set_input_as_handled()
				return
			else:
				visible = false
				done.emit()
				get_viewport().set_input_as_handled()
				return
		KEY_ESCAPE:
			visible = false
			done.emit()
			get_viewport().set_input_as_handled()
			return
		_:
			return
	_refresh()
	get_viewport().set_input_as_handled()
