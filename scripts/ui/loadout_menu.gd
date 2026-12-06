class_name LoadoutMenu
extends CanvasLayer




















signal deployed(loadout: Loadout)
signal cancelled()

static var BG: = Color(0.06, 0.07, 0.09, 0.96)







const VEHICLE_ROWS: = [
	["TANK", "tanks", Loadout.TANK_COST], 
	["APC", "apcs", Loadout.APC_COST], 
	["GRAD", "grads", Loadout.GRAD_COST], 
	["TECHNICAL", "technicals", Loadout.TECHNICAL_COST], 
	["2S35 HEAVY", "artillery", Loadout.ARTILLERY_COST], 
	["HIND GUNSHIP", "hinds", Loadout.HIND_COST], 




	["LEOPARD 2A7V", "leopards", Loadout.LEOPARD_COST], 
	["BMP-3", "bmps", Loadout.BMP_COST], 
	["M2 BRADLEY", "bradleys", Loadout.BRADLEY_COST], 

	["T-90", "t90s", Loadout.T90_COST], 

	["AIR DEFENCE", "sams", Loadout.SAM_COST], 

	["BLACK HAWK", "blackhawks", Loadout.BLACKHAWK_COST], 


	["TOS-1A", "tos", Loadout.TOS_COST], 

	["KOZAK-5", "kozaks", Loadout.KOZAK_COST], 
	["MAXXPRO", "maxxpros", Loadout.MAXXPRO_COST], 

	["UTILITY VEHICLE", "utilities", Loadout.UTILITY_COST], 

	["JEEP", "jeeps", Loadout.JEEP_COST], 

	["DIGGER", "diggers", Loadout.DIGGER_COST], 

	["LAND DRONE", "ugvs", Loadout.UGV_COST], 
]

const KIND_ROWS: = [SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.SUPPORT, 
	SoldierClass.Kind.LMG, SoldierClass.Kind.MARKSMAN, SoldierClass.Kind.MEDIC, 
	SoldierClass.Kind.ROCKET, SoldierClass.Kind.DRONE, 
	SoldierClass.Kind.MORTAR, SoldierClass.Kind.ENGINEER, 

	SoldierClass.Kind.MANPADS, 

	SoldierClass.Kind.ATGM, 

	SoldierClass.Kind.SNIPER]












const PAIRED: = {
	SoldierClass.Kind.MORTAR: SoldierClass.Kind.MORTAR_AMMO, 
	SoldierClass.Kind.ATGM: SoldierClass.Kind.ATGM_AMMO, 
	SoldierClass.Kind.SNIPER: SoldierClass.Kind.SPOTTER, 
}


static func row_cost(kind: int) -> int:
	var c: int = Loadout.COST[kind]
	if PAIRED.has(kind):
		c += Loadout.COST[PAIRED[kind]]
	return c



static func row_slots(kind: int) -> int:
	return 2 if PAIRED.has(kind) else 1






static func row_name(kind: int) -> String:
	return "MORTAR TEAM" if kind == SoldierClass.Kind.MORTAR\
	else SoldierClass.NAME[kind]



const KIND_NOTE: = {
	SoldierClass.Kind.RIFLEMAN:
		"the baseline, and two grenades for the man behind the wall. "
		+ "Everything else is priced against him, so a squad that is "
		+ "short of bodies is always short because you chose something else.", 
	SoldierClass.Kind.SUPPORT:
		"carries the squad's ammunition and puts a crate on the ground. Without "
		+ "him a squad has about two minutes of firing in it and then walks.", 
	SoldierClass.Kind.LMG:
		"a hundred rounds at 800 rpm. He does not kill people so much as stop "
		+ "them looking up, which is what lets everybody else move at all. The "
		+ "first one is the most valuable thing you will buy.", 
	SoldierClass.Kind.MARKSMAN:
		"58 damage at 74 m through a third of anyone else's group. He is the "
		+ "reason the enemy has to time his peeks instead of leaning out on a "
		+ "metronome -- and he is nearly useless inside a building.", 
	SoldierClass.Kind.MEDIC:
		"puts a casualty back on his feet in half the time anyone else can. "
		+ "Dear on purpose: he is the difference between a man down and a man "
		+ "dead, and a force without one is a force that only ever shrinks.", 
	SoldierClass.Kind.ROCKET:
		"four warheads and a rifle worse than everybody's. He deletes a hull, a "
		+ "wall or a room. Buy him for what you expect to find in the towns, "
		+ "not for the firefight on the way there.", 
	SoldierClass.Kind.ENGINEER:
		"a fitter with a bag of tools. The one man who puts a thrown track back "
		+ "on and changes a blown tyre: he walks to any hull of yours that "
		+ "cannot drive and works at it, or right-click the hull with him held. "
		+ "Buy him with the armour, not instead of it.", 
	SoldierClass.Kind.MORTAR:
		"two men and a 60 mm tube -- one lays it, the other posts the bombs "
		+ "down it. Eighteen rounds, out to 210 m and over anything in the way. "
		+ "Wherever they stop they set it up and shell what your own men can "
		+ "see; with them selected, right-click an enemy to shell it, or hold "
		+ "right and drag on the ground to shell an area. Bought as a pair and "
		+ "worth two squad slots, because while they are serving it neither of "
		+ "them is in the fight at all.", 
	SoldierClass.Kind.DRONE:
		"four FPV aircraft, one in the air at a time. Right-click him and draw "
		+ "the ground you want worked: he sits down behind the nearest wall and "
		+ "flies one into whoever is standing on it -- through a window, down a "
		+ "trench, anywhere you can see. Roughly half of them arrive, and half "
		+ "of those kill. While he is flying he is not a rifleman.", 
}

const TANK_NOTE: = "a gun that reloads slowly and a burst half again a "\
+ "grenade's, and a piece of cover that moves. It cannot take a point on "\
+ "its own -- somebody still has to walk into the square."
const APC_NOTE: = "BLUE's M1130 Stryker with a remote .50 cal, or RED's BTR-80 with a 14.5 mm and a "\
+ "machine gun beside it in a turret. Ten men inside and six on the roof, and a gun that "\
+ "keeps heads down the whole way in."
const UTILITY_NOTE: = "BLUE's M113 or RED's MT-LB, unarmed. It takes your wounded back, your prisoners "\
+ "to the pen and ammunition up to the line."
const GRAD_NOTE: = "thirty rockets at two a second onto a circle you draw, out "\
+ "to 340 m. Select it and press A, or right-click it, then pick the "\
+ "ground. It is wildly inaccurate and that is the weapon -- it does not "\
+ "kill a position so much as make it untenable for a quarter of a "\
+ "minute. Then it is an unarmoured lorry driving to the rear to reload."

const KATYUSHA_NOTE: = "seven rockets off eight rails on an old Studebaker, four fifths of a Grad's reach. Select it and "\
+ "press A, or right-click it, then pick the ground. It throws them all over the circle and well past it, "\
+ "drives faster than a Grad and is loaded again in twelve seconds at a base or beside an ammo truck."
const TECHNICAL_NOTE: = "the fastest vehicle in the force, with a crewed twin "\
+ "heavy gun that lays down more suppression than any other automatic weapon. "\
+ "Its long bursts, constant tracers and muzzle fire own open ground; it is "\
+ "still an unarmoured pickup and has to survive by moving."
const ARTILLERY_NOTE: = "the heaviest gun in the force. It unfolds four "\
+ "stabilisers, raises its turret almost vertical, and sends one wildly "\
+ "inaccurate 152 mm shell onto a wide circle. The firing shockwave and "\
+ "smoke announce it to the whole map; four rounds and very long reloads "\
+ "mean every shot has to deserve the wait."

const HOWITZER_NOTE: = "the West's 105 mm howitzer, towed behind its truck. "\
+ "Right-click the truck to put it down: its two men jump out, push the gun "\
+ "off the hook, swing it round and lay it by hand at the wheels. Then pick "\
+ "the ground. Eight rounds ride on the truck and the loader carries every "\
+ "one from the tailgate; a move order and they pack it up and drive."




static func vehicle_label(field: String, faction: int) -> String:
	if field == "hinds" and faction >= 0:
		return Helicopter.gunship_label(faction)
	if field == "artillery" and M35Truck.on:
		return "M119 HOWITZER"

	if field == "grads" and _bm13_side(faction):
		return String(Vehicle.KIND_NAME[Vehicle.Kind.BM13])
	for row in VEHICLE_ROWS:
		if String(row[1]) == field:
			return String(row[0])
	return field.to_upper()





static func row_fielded(field: String, faction: int) -> bool:
	match field:
		"tos": return Faction.fields(faction, Vehicle.Kind.TOS)
		"kozaks": return Faction.fields(faction, Vehicle.Kind.KOZAK)
		"maxxpros": return Faction.fields(faction, Vehicle.Kind.MAXXPRO)
		"jeeps": return Faction.fields(faction, Vehicle.Kind.JEEP)
		"diggers": return Faction.fields(faction, Vehicle.Kind.EXCAVATOR)
		"ugvs": return Faction.fields(faction, Vehicle.Kind.UGV)
		"artillery":
			return not M35Truck.on or Faction.fields(faction, Vehicle.Kind.ARTILLERY)
		"grads":
			return not M35Truck.on or Faction.fields(faction, Vehicle.Kind.GRAD) or _bm13_side(faction)
	return true




static func _bm13_side(faction: int) -> bool:
	return faction >= 0 and Faction.fields(faction, Vehicle.Kind.BM13) and not Faction.fields(faction, Vehicle.Kind.GRAD)



static func vehicle_row_cost(field: String, cost: int, faction: int) -> int:
	if field == "grads":
		return Loadout.grad_cost(faction)
	return cost



const HIND_NOTE: = "the only thing in the force that ignores the ground. "\
+ "Sixteen rockets and a chin gun, over any point on the map in seconds, "\
+ "and it comes with the pad it needs. It takes six seconds of rotor "\
+ "wind-up before it will go anywhere, one rocket brings it "\
+ "down, and it has to fly home and re-arm."
const LEOPARD_NOTE: = "the tank's gun, drive and armour on a Leopard 2A7V -- "\
+ "BLUE's tank in RTS. A bigger hull to hide behind and to hit, and its "\
+ "turret comes off the same way when the rack goes up."
const BMP_NOTE: = "the BMP-3. A 30 mm cannon in short bursts, a 100 mm gun for men bunched or dug in, "\
+ "a missile out of the same barrel for a tank, and a machine gun beside them; "\
+ "ten in the back and six on the roof. RED's carrier in RTS."
const BRADLEY_NOTE: = "the BMP's job with a TOW beside the cannon: one missile, "\
+ "two into a tank's front or one into its flank, then forty-five seconds "\
+ "before the next. Ten inside, four on the roof. BLUE's carrier in RTS."
const T90_NOTE: = "the tank's gun, drive and armour on a T-90 -- RED's tank in "\
+ "RTS. Every round it fires rocks it up off its tracks on the side "\
+ "under the gun, and its turret comes off the same way when the rack goes up."

const SAM_NOTE: = "an air-defence vehicle -- BLUE's Gepard, twin 35 mm guns; RED's missile "\
+ "tank, guided missiles. Its radar finds enemy gunships and bombers and it shoots them down; "\
+ "it does nothing about anything on the ground."
const KOZAK_NOTE: = "RED's Kozak-5: an armoured truck with a heavy machine gun and a gunner in its "\
+ "turret. Eight men and four crates in the back, quicker than a carrier, and it takes more than one rocket."
const MAXXPRO_NOTE: = "BLUE's MaxxPro: a mine-resistant truck with a .50 cal and a gunner in its turret. "\
+ "Seven men and four crates in the back, heavier than the Kozak, and it takes three rockets from the front."
const JEEP_NOTE: = "The REBELS' jeep: the fastest thing on the ground, off the road as well as on it. "\
+ "A driver and three riflemen aboard, two of them standing in the back, and all three shoot on the move."
const UGV_NOTE: = "The REBELS' land drone: a robot with two mortar bombs strapped on. Drive it in close and "\
+ "detonate it: a blast twice a TOS rocket's. One rocket stops it, and its bombs go up where it is."
const DIGGER_NOTE: = "The digger: no gun and no armour, but it cuts a trench or a tank pit far faster than men "\
+ "and helps put up anything staked near it. It waits at home until there is digging to do."
const TOS_NOTE: = "RED's TOS-1A: twenty-four thermobaric rockets at short range. "\
+ "Right-click it, click a place for each rocket, then FIRE. Killed with rockets "\
+ "aboard, it goes up with everything round it."
const BLACKHAWK_NOTE: = "BLUE's Black Hawk: twelve men in the back, put down on "\
+ "ropes anywhere on the map, and a door gunner on a minigun in each window. "\
+ "No rockets -- it shoots men, not tanks -- and like the gunship it brings "\
+ "its own pad and goes home to re-arm."

var cfg: MatchConfig = null

var _l: Loadout = null
var _row: = 0
var _squad: = 0
var _list: RichTextLabel
var _aside: RichTextLabel
var _hint: Label
var _title: Label


func _ready() -> void :
	layer = 41
	process_mode = Node.PROCESS_MODE_ALWAYS

	var panel: = ColorRect.new()
	panel.color = BG
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(panel)

	_title = Label.new()
	_title.text = "REQUISITION"
	_title.position = Vector2(64, 50)
	_title.add_theme_font_size_override("font_size", 46)
	_title.add_theme_color_override("font_color", Color(0.9, 0.92, 0.95))
	add_child(_title)

	var sub: = Label.new()
	sub.text = "what you are taking in. Nothing replaces the specialists you lose."
	sub.position = Vector2(66, 106)
	sub.add_theme_font_size_override("font_size", 17)
	sub.add_theme_color_override("font_color", Color(0.55, 0.6, 0.66))
	add_child(sub)

	_list = RichTextLabel.new()
	_list.bbcode_enabled = true
	_list.scroll_active = false
	_list.position = Vector2(64, 150)






	_list.size = Vector2(640, 680)
	_list.add_theme_font_size_override("normal_font_size", 19)
	_list.add_theme_font_size_override("bold_font_size", 19)
	add_child(_list)

	_aside = RichTextLabel.new()
	_aside.bbcode_enabled = true
	_aside.scroll_active = false
	_aside.position = Vector2(720, 212)
	_aside.size = Vector2(800, 618)
	_aside.add_theme_font_size_override("normal_font_size", 19)
	_aside.add_theme_font_size_override("bold_font_size", 19)
	add_child(_aside)

	_hint = Label.new()
	_hint.position = Vector2(64, 838)
	_hint.add_theme_font_size_override("font_size", 16)
	_hint.add_theme_color_override("font_color", Color(0.55, 0.6, 0.66))
	add_child(_hint)





func open(c: MatchConfig) -> void :
	cfg = c
	if cfg.loadout != null and cfg.loadout.cost(Game.faction_of(0)) <= cfg.credits:
		_l = cfg.loadout.duplicate_loadout()
	else:
		_l = Loadout.standard(cfg.credits)
	_squad = clampi(_squad, 0, maxi(_l.squads.size() - 1, 0))
	_row = 0
	visible = true
	_refresh()


func _left() -> int:
	return cfg.credits - _l.cost(Game.faction_of(0))





func _unlimited() -> bool:
	return cfg.credits >= MatchConfig.UNLIMITED_CREDITS






func _step(d: int) -> void :
	if _row < KIND_ROWS.size():
		_step_man(KIND_ROWS[_row], d)
	else:
		_step_vehicle(_row - KIND_ROWS.size(), d)


func _step_man(kind: int, d: int) -> void :
	if _l.squads.is_empty():
		_l.squads.append([])
		_squad = 0
	var sq: Array = _l.squads[_squad]
	var mate: int = PAIRED.get(kind, -1)
	if d > 0:
		if sq.size() + row_slots(kind) > Loadout.SQUAD_MAX\
		or _left() < row_cost(kind):
			return
		sq.append(kind)
		if mate >= 0:
			sq.append(mate)
		return




	for i in range(sq.size() - 1, -1, -1):
		if sq[i] == kind:
			sq.remove_at(i)
			break
	if mate < 0:
		return
	for i in range(sq.size() - 1, -1, -1):
		if sq[i] == mate:
			sq.remove_at(i)
			return






func _step_vehicle(row: int, d: int) -> void :
	var field: String = VEHICLE_ROWS[row][1]
	var cost: int = vehicle_row_cost(field, int(VEHICLE_ROWS[row][2]), Game.faction_of(0))
	var have: int = _l.get(field)
	if d > 0:
		if _left() < cost:
			return



		if not row_fielded(field, Game.faction_of(0)):
			return
		_l.set(field, have + 1)
		return
	_l.set(field, maxi(have - 1, 0))


func _new_squad() -> void :
	if _l.squads.size() >= Loadout.SQUADS_MAX:
		return
	_l.squads.append([])
	_squad = _l.squads.size() - 1


func _drop_squad() -> void :
	if _l.squads.is_empty():
		return
	_l.squads.remove_at(_squad)
	_squad = clampi(_squad, 0, maxi(_l.squads.size() - 1, 0))




func _refresh() -> void :
	var s: = ""
	var left: = _left()
	var col: = "#9fd27a" if left > 0 else "#7d848c"
	if _unlimited():
		s += "[color=#9fd27a][b]unlimited[/b] credits[/color]"
		s += "   [color=#7d848c]%d men · %d vehicles[/color]\n\n" % [
			_l.men(), _l.vehicles()]
	else:
		s += "[color=%s][b]%d[/b] credits left[/color]" % [col, left]
		s += "   [color=#7d848c]of %d · %d men · %d vehicles[/color]\n\n" % [
			cfg.credits, _l.men(), _l.vehicles()]

	s += _buy_table(left)
	_list.text = s





	s = _force_table()
	s += "\n[color=#6f7780]%s[/color]\n" % _note()
	var why: = _l.blocker()
	if why == "":
		s += "\n[color=#9fd27a][b]ENTER[/b]  deploy[/color]"
	else:
		s += "\n[color=#c05a4a][b]%s[/b] before you can deploy[/color]" % why
	s += "        [color=#7d848c][b]ESC[/b]  back[/color]"
	_aside.text = s

	_hint.text = "↑↓ choose     ←→ buy / sell     TAB next squad     "\
	+ "N new squad     X disband     R reset     ENTER deploy"
	if cfg.mode == MatchConfig.Mode.OPERATION and cfg.op_mirror_force:
		_hint.text += "        the enemy fields this same force"






func _buy_table(left: int) -> String:
	var s: = "[color=#7d848c]      %-11s %6s %8s %8s[/color]\n" % [
		"", "cost", "squad", "force"]
	var here: Array = _l.squads[_squad] if not _l.squads.is_empty() else []

	for i in KIND_ROWS.size():
		var kind: int = KIND_ROWS[i]
		var cost: int = row_cost(kind)
		var in_squad: = 0
		for k in here:
			if k == kind:
				in_squad += 1


		s += _row_line(i, row_name(kind), cost, in_squad, 
			_l.count_of(kind), left >= cost
				and here.size() + row_slots(kind) <= Loadout.SQUAD_MAX)

	for i in VEHICLE_ROWS.size():
		var row: Array = VEHICLE_ROWS[i]
		var price: int = vehicle_row_cost(String(row[1]), int(row[2]), Game.faction_of(0))


		var label: String = vehicle_label(String(row[1]), Game.faction_of(0))
		s += _row_line(KIND_ROWS.size() + i, label, price, -1, 
			_l.get(row[1]), left >= price)








	if _row < KIND_ROWS.size():
		var kind: int = KIND_ROWS[_row]
		if here.size() + row_slots(kind) > Loadout.SQUAD_MAX:




			s += "[color=#c05a4a]squad %d has no room for %d more at %d men. "\
			%[_squad + 1, row_slots(kind), Loadout.SQUAD_MAX]\
			+ "Sell somebody, TAB to another squad, or N to start one.[/color]\n"
		elif left < row_cost(kind):
			s += """[color=#c05a4a]%d credits short.[/color]
""" %(row_cost(kind) - left)

	return s


func _row_line(i: int, name: String, cost: int, in_squad: int, in_force: int, 
		afford: bool) -> String:
	var sel: bool = i == _row


	var c: = "#ffffff" if sel else ("#7d848c" if afford else "#4a5058")
	var sq_txt: = "-" if in_squad < 0 else str(in_squad)
	return "[color=%s]%s %-11s %6d %8s %8d[/color]\n" % [
		c, "▸" if sel else " ", name, cost, sq_txt, in_force]





func _note() -> String:
	if _row < KIND_ROWS.size():
		return KIND_NOTE[KIND_ROWS[_row]]
	return vehicle_note(String(VEHICLE_ROWS[_row - KIND_ROWS.size()][1]), Game.faction_of(0))


static func vehicle_note(field: String, faction: = -1) -> String:
	if field == "grads" and _bm13_side(faction):
		return KATYUSHA_NOTE
	match field:
		"tanks": return TANK_NOTE
		"apcs": return APC_NOTE
		"utilities": return UTILITY_NOTE
		"grads": return GRAD_NOTE
		"technicals": return TECHNICAL_NOTE
		"artillery": return HOWITZER_NOTE if M35Truck.on else ARTILLERY_NOTE
		"hinds": return HIND_NOTE
		"leopards": return LEOPARD_NOTE
		"bmps": return BMP_NOTE
		"bradleys": return BRADLEY_NOTE
		"t90s": return T90_NOTE
		"sams": return SAM_NOTE
		"blackhawks": return BLACKHAWK_NOTE
		"tos": return TOS_NOTE
		"kozaks": return KOZAK_NOTE
		"maxxpros": return MAXXPRO_NOTE
		"jeeps": return JEEP_NOTE
		"diggers": return DIGGER_NOTE
		"ugvs": return UGV_NOTE
	return ""





func _force_table() -> String:
	if _l.squads.is_empty():
		return "[color=#c05a4a]no squads. N starts one.[/color]\n"

	var s: = "[color=#7d848c]YOUR FORCE[/color]\n"
	for i in _l.squads.size():
		var sq: Array = _l.squads[i]
		var sel: bool = i == _squad
		var tags: = ""
		for k in sq:
			tags += "[color=%s]%s[/color] " % [
				SoldierClass.COLOUR[k], SoldierClass.TAG[k]]
		if sq.is_empty():
			tags = "[color=#4a5058]empty[/color]"
		var cost: = 0
		for k in sq:
			cost += Loadout.COST[k]
		var thin: bool = sq.size() < Loadout.SQUAD_MIN
		s += "[color=%s]%s squad %d[/color]  %s [color=%s]%s[/color]\n" % [
			"#ffffff" if sel else "#7d848c", "▸" if sel else " ", i + 1, tags, 
			"#c05a4a" if thin else "#4a5058", 
			"needs %d" % Loadout.SQUAD_MIN if thin else str(cost)]

	if _l.vehicles() > 0:
		var v: = ""
		if _l.tanks > 0:
			v += "[color=#c9a227]%d tank%s[/color]  " % [_l.tanks, 
				"" if _l.tanks == 1 else "s"]
		if _l.apcs > 0:
			v += "[color=#c9a227]%d APC%s[/color]  " % [_l.apcs, 
				"" if _l.apcs == 1 else "s"]
		if _l.grads > 0:
			v += "[color=#c9a227]%d Grad%s[/color]  " % [_l.grads, 
				"" if _l.grads == 1 else "s"]
		if _l.technicals > 0:
			v += "[color=#c9a227]%d technical%s[/color]  " % [_l.technicals, 
				"" if _l.technicals == 1 else "s"]
		if _l.artillery > 0:
			v += "[color=#c9a227]%d %s%s[/color]  " % [_l.artillery, "M119" if M35Truck.on else "2S35", 
				"" if _l.artillery == 1 else "s"]
		if _l.leopards > 0:
			v += "[color=#c9a227]%d Leopard%s[/color]  " % [_l.leopards, 
				"" if _l.leopards == 1 else "s"]
		if _l.bmps > 0:
			v += "[color=#c9a227]%d BMP%s[/color]  " % [_l.bmps, 
				"" if _l.bmps == 1 else "s"]
		if _l.bradleys > 0:
			v += "[color=#c9a227]%d Bradley%s[/color]  " % [_l.bradleys, 
				"" if _l.bradleys == 1 else "s"]
		if _l.t90s > 0:
			v += "[color=#c9a227]%d T-90%s[/color]  " % [_l.t90s, 
				"" if _l.t90s == 1 else "s"]
		if _l.sams > 0:
			v += "[color=#c9a227]%d air defence[/color]" % _l.sams
		s += "[color=#7d848c]  motor pool[/color]  %s\n" % v
	return s




func _input(e: InputEvent) -> void :
	if not visible or not (e is InputEventKey) or not e.pressed or e.echo:
		return
	var rows: = KIND_ROWS.size() + VEHICLE_ROWS.size()
	match e.keycode:
		KEY_UP, KEY_W: _row = wrapi(_row - 1, 0, rows)
		KEY_DOWN, KEY_S: _row = wrapi(_row + 1, 0, rows)
		KEY_LEFT, KEY_A: _step(-1)
		KEY_RIGHT, KEY_D: _step(1)
		KEY_TAB:
			if not _l.squads.is_empty():
				_squad = wrapi(_squad + 1, 0, _l.squads.size())
		KEY_N: _new_squad()
		KEY_X: _drop_squad()
		KEY_R: _l = Loadout.standard(cfg.credits)
		KEY_ENTER, KEY_KP_ENTER:
			if not _l.deployable():
				_refresh()
				get_viewport().set_input_as_handled()
				return
			visible = false
			cfg.loadout = _l.duplicate_loadout()
			deployed.emit(cfg.loadout)
			get_viewport().set_input_as_handled()
			return
		KEY_ESCAPE:
			visible = false
			cancelled.emit()
			get_viewport().set_input_as_handled()
			return
		_:
			return
	_refresh()
	get_viewport().set_input_as_handled()
