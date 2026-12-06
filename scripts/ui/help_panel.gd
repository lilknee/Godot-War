class_name HelpPanel
extends CanvasLayer


















const UNIT_MARKS: = preload("res://scripts/ui/unit_marks.gd")
signal closed()

const PREFS: = "user://help.cfg"
const AUTO_AFTER: = 3.0


const WIDTH: = 1180.0
const COLS: = 3

const START_BASE: = preload("res://scripts/logistics/start_base.gd")
const COL_GAP: = 30.0
const COL_W: = (WIDTH - 52.0 - COL_GAP * float(COLS - 1)) / float(COLS)

static var TEXT: Color:
	get: return Dossier.DIM
static var HEAD: Color:
	get: return Dossier.INK
static var MUTE: Color:
	get: return Dossier.MUTE

var _root: Control
var _body: VBoxContainer

var _paras: Array = []
var _auto_t: = -1.0



var keys_hint: = ""


func _ready() -> void :
	layer = 37
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	var shade: = ColorRect.new()
	shade.color = Color(0.0, 0.0, 0.0, 0.35)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	shade.gui_input.connect( func(e: InputEvent) -> void :
		if e is InputEventMouseButton and e.pressed:
			close())
	_root.add_child(shade)

	var panel: = PanelContainer.new()
	var sb: = StyleBoxEmpty.new()
	sb.content_margin_left = 26
	sb.content_margin_right = 26
	sb.content_margin_top = 20
	sb.content_margin_bottom = 20
	panel.add_theme_stylebox_override("panel", sb)
	panel.draw.connect( func() -> void : Dossier.glass(panel, Rect2(Vector2.ZERO, panel.size)))
	panel.custom_minimum_size = Vector2(WIDTH, 0.0)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	_root.add_child(panel)

	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 9)
	panel.add_child(_body)
	_root.visible = false


func is_open() -> bool:
	return _root != null and _root.visible


func open() -> void :
	_auto_t = -1.0
	_fill()
	_root.visible = true


func close() -> void :
	if not is_open():
		return
	_root.visible = false
	var prefs: = ConfigFile.new()
	PlainVar.load_config(prefs, PREFS)
	prefs.set_value("help", "supply_seen", true)
	prefs.save(PREFS)
	closed.emit()



func arm_first_time() -> void :
	var prefs: = ConfigFile.new()
	if PlainVar.load_config(prefs, PREFS) == OK and bool(prefs.get_value("help", "supply_seen", false)):
		return
	_auto_t = AUTO_AFTER




func disarm() -> void :
	_auto_t = -1.0


func _process(delta: float) -> void :
	if _auto_t < 0.0:
		return
	_auto_t -= delta
	if _auto_t <= 0.0:
		_auto_t = -1.0
		open()


func _unhandled_input(e: InputEvent) -> void :
	if not is_open() or not (e is InputEventKey) or not e.pressed or e.echo:
		return
	if e.keycode in [KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_SLASH]:
		close()
		get_viewport().set_input_as_handled()


func _fill() -> void :
	for c in _body.get_children():
		c.queue_free()
	var s: = RtsSettings.i()
	var per_load: = int(round(s.truck_load))
	var per: = SupplyNet.extra_lorries()
	Dossier.type()
	var head: = Label.new()
	head.text = "HOW SUPPLY WORKS"
	head.add_theme_font_override("font", Dossier.title_font)
	head.add_theme_font_size_override("font_size", 13)
	head.add_theme_color_override("font_color", HEAD)
	_body.add_child(head)
	_paras.clear()
	_para("SUPPLY", "Your one currency. It pays for bases, buildings, men and vehicles; "\
	+ "the counter at the top of the console is what you have.")
	_para("LORRIES", ("Every finished forward base gets a free supply lorry. It "\
	+ "drives from your map edge down the base's road, drops %d supply and goes back "\
	+ "for more. A base near an objective flag earns up to %.1fx a load; far from the "\
	+ "flags, %.2fx.") % [per_load, SupplyNet.VALUE_NEAR, SupplyNet.VALUE_FAR])
	_para("HOLD THE TOWNS", ("Put men on the square of a town or village with none of "\
	+ "the enemy's on it, and in %d seconds it is yours. It stays yours until they "\
	+ "do the same. Your first town adds %d%% to every delivery your lorries make, the "\
	+ "second %d%% more, and every one after that %d%%.")\
	%[int(round(s.capture_time)), int(round(s.town_bonus * 100.0)), 
		int(round(s.town_bonus * 100.0 * float(SupplyNet.TOWN_STEPS[1]))), 
		int(round(s.town_bonus * 100.0 * float(SupplyNet.TOWN_STEPS[2])))])


	if SupplyNet.manpower_enabled():
		_para("MANPOWER", ("Every man you buy also takes one from your "\
		+ "manpower, MEN at the top of the console, and a vehicle takes "\
		+ "its whole crew. It refills by itself, slowly, whatever your supply; bases do "\
		+ "not raise it, and most of your men come from the capture points. Out of men, "\
		+ "a card says NO MEN and how long until you have them. A tank crew that gets "\
		+ "out of a wreck alive comes back into it."))
		if CapturePoints.enabled():
			_para("HOLD THE CAPTURE POINTS", ("Three sandbagged posts, A B C, lie across "\
			+ "the middle of the map. Men on foot standing on one for %d seconds, with "\
			+ "none of the enemy's there, take it. Each you hold adds %d men a minute "\
			+ "to your manpower, shown beside MEN at the top of the console.")\
			%[int(round(s.point_capture_time)), int(round(s.mp_point_bonus))])
	_para("BUY MORE LORRIES AT A BASE", ("Click one of your bases and press SUPPLY "\
	+ "LORRY (%d). Each extra lorry is one more delivery on that base's road, up to %d "\
	+ "lorries a base. Lorries can be shot on the road: a lorry that is destroyed is gone "\
	+ "with its load, and that base runs one fewer until you buy another for it.")\
	%[int(s.truck_cost), per + 1])

	var cap_words: = ("raises your unit cap by %d (a vehicle counts as %d men) "\
	%[s.unit_cap_per_fob, int(s.hull_cap_weight)]) if s.unit_cap_on else ""

	var mend_words: = " until you finish a new base near them"\
	if SupplyNet.rule_on("--nofobrelink") else ""
	_para("FORWARD BASES", ("Each finished base brings its own lorry, %s"\
	+ "and stocks ammunition. A base is fed by road from your map edge: cut the road, "\
	+ "or lose a base behind it, and its lorries stop%s.") % [cap_words, mend_words])


	var limit_words: = ("You can own %d bases on a standard map, %d on large and %d "\
	+ "on huge, sites included; taking one of theirs can put you over, but you build "\
	+ "no more until you are back under. ") % [s.base_cap_standard, s.base_cap_large, 
		s.base_cap_huge] if SupplyNet.rule_on("--nofobcap") else ""
	var site_words: = "You can only stake a base where your men are standing, and a "\
	+ "site holds no ground until it is finished: the first base up takes it. "
	_para("BUILDING A BASE", ("%s%sEach base you own makes the next one cost more, and no "\
	+ "two of your bases may stand close together, a site still being dug included. "\
	+ "One man builds a base very slowly; a whole section is far quicker, and work "\
	+ "stops while the enemy is close. Keep men on a base's ground: while any of them "\
	+ "are there it cannot be taken, and an empty base is taken in %d seconds.")\
	%[limit_words, site_words, int(round(SupplyNet.base_capture_time()))])
	_para("AMMUNITION", ("Men carry their own magazines and refill from a "\
	+ "base's crates; the lorries restock the crates (%d a base). Mortars and Grads "\
	+ "re-arm from the same crates, %d and %d a reload, in the order they reach the base, "\
	+ "and wait at one that is short. A base whose road is cut runs dry in about %d minutes.")\
	%[int(s.fob_ammo_max), int(MortarTeam.rearm_crates()), 
		int(GradLauncher.REARM_CRATES), int(round(s.fob_ammo_drain_time / 60.0))])


	var crew_words: = " Only the men you send build a base or a building: have them selected when you "\
	+ "place it, or select men later and right-click it."
	_para("BUILDINGS", ("Barracks, factory, research and helipad go up on the green "\
	+ "ground around a finished base, and men have to build them.%s Lose the base and "\
	+ "its buildings go offline until another base stands nearby.") % crew_words)




	if SoldierBrain.orders_on and SoldierBrain.stances_on:
		_para("ORDERS", "A right-click on the ground moves the men you have selected: "\
		+ "they go there. Right-click one of them for ATTACK MOVE, then click where: "\
		+ "they fight their way there and take it, a base, a capture point, a house or "\
		+ "a trench. Or SECURE AREA: scroll or right-drag the circle, click, and they "\
		+ "clear it, then hold it until you give them another order. Alt and right-click "\
		+ "adds a waypoint to a move; Shift and click adds a man or a vehicle to your "\
		+ "selection, or takes him out.")
	elif SoldierBrain.stances_on:
		_para("HOW YOUR MEN MOVE", "Right-click one of the men you have selected to "\
		+ "choose ATTACK MOVE (they advance and fight as they see fit) or DEFEND (each "\
		+ "man holds the exact spot you give him). With DEFEND, green ghosts show where "\
		+ "every man will stand before you click; hold the right button and drag to turn "\
		+ "the line to face the enemy.")

	if CommandLayer.squads_on:
		_para("SQUADS", "Select some men and press CREATE SQUAD in the bottom left, or "\
		+ "Shift+S. A squad moves in formation, picking its shape for the ground unless "\
		+ "you choose one in its panel, and works better the longer its men stay together. "\
		+ "Click one man and you have the whole squad; Shift-click takes just him. "\
\
		+ (("Every squad and vehicle is listed at the top left: click one to select it, "\
		+ "again to go to it. Press a squad's number to select it, twice to jump to it. "\
\
\
		+ "Ctrl and a number remembers what you have selected as a group; nobody "\
		+ "changes squad. CREATE SQUAD adds men or a vehicle to a squad, DETACH takes it out. ")
			if UNIT_MARKS.on else ("Press a "\
			+ "squad's number to select it, twice to jump to it; Ctrl and a number puts what "\
			+ "you have selected into that squad, vehicles too. "))\
			+ "A squad's vehicle drives with it, and carries the men on a long move.")
	_lay_paras()
	var foot: = Label.new()

	var cl = get_parent()
	var first: = "You start with a FORWARD BASE. Build a BARRACKS next, from the BASE tab.   "\
	if cl != null and START_BASE.wanted(cl.get("game"))\
	else "Start with a FORWARD BASE (%s), then a BARRACKS.   " % ("B, or the BASE tab"

		if cl == null or not cl.has_method(&"ring_on_b") or cl.ring_on_b() else "the BASE tab")
	foot.text = first + "? or a click on SUPPLY shows this again.   ESC or click to close."
	if keys_hint != "":
		foot.text += "\n" + keys_hint
	foot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	foot.custom_minimum_size = Vector2(WIDTH - 52.0, 0.0)
	foot.add_theme_font_override("font", Dossier.body_font)
	foot.add_theme_font_size_override("font_size", 11)
	foot.add_theme_color_override("font_color", MUTE)
	_body.add_child(foot)


func _para(title: String, text: String) -> void :
	_paras.append([title, text])




func _lay_paras() -> void :
	var h: Array = []
	for pr in _paras:
		h.append(2.0 + ceilf(float(String(pr[1]).length()) * 6.4 / COL_W))
	var best_i: = 0
	var best_j: = 0
	var best: = INF
	for i in range(1, _paras.size() + 1):
		for j in range(i, _paras.size() + 1):
			var a: = _sum(h, 0, i)
			var b: = _sum(h, i, j)
			var c: = _sum(h, j, _paras.size())
			var tall: = maxf(a, maxf(b, c))
			if tall < best:
				best = tall
				best_i = i
				best_j = j
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", int(COL_GAP))
	_body.add_child(row)
	var cols: Array = []
	for k in COLS:
		var c: = VBoxContainer.new()
		c.add_theme_constant_override("separation", 6)
		c.custom_minimum_size.x = COL_W
		row.add_child(c)
		cols.append(c)
	for n in _paras.size():
		var into: VBoxContainer = cols[0] if n < best_i else (cols[1] if n < best_j else cols[2])
		_para_into(into, String(_paras[n][0]), String(_paras[n][1]))


static func _sum(h: Array, from: int, to: int) -> float:
	var s: = 0.0
	for k in range(from, to):
		s += float(h[k])
	return s


func _para_into(into: VBoxContainer, title: String, text: String) -> void :
	var t: = Label.new()
	t.text = title
	t.add_theme_font_override("font", Dossier.caps_font)
	t.add_theme_font_size_override("font_size", 10)
	t.add_theme_color_override("font_color", HEAD)
	into.add_child(t)
	var b: = Label.new()
	b.text = text
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size = Vector2(COL_W, 0.0)
	b.add_theme_font_override("font", Dossier.body_font)
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_color_override("font_color", TEXT)
	into.add_child(b)
