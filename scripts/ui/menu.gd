class_name Menu
extends CanvasLayer






signal start_requested(cfg: MatchConfig)
signal resume_requested()




signal force_requested(cfg: MatchConfig)



signal armies_requested(cfg: MatchConfig)

enum Row{MODE, MAP, BATTLE, STYLE, LAYOUT, SIZE, TEAMS, SQUADS, UNITS, ARMOUR, GRAPHICS, 
	FPS, VSYNC, SUPPLIES, BUILD_TIME, WAVES, FORCE, CREDITS, OP_ARMOUR, OP_TANKS, 
	OP_BUILD, TICKETS, REINFORCE_GAP, LENGTH, FOG, RTS_SUPPLY, RTS_DELIVERY, 
	SPECTATOR, SEED, TOWN, ARMIES, DRONES, 
	SIDE, ENEMY_SIDE, SOLDIER_UI, MARKERS, MARKS_OPACITY, BUBBLES, BLOOD, MASTER, EFFECTS, SHOUTS, MUSIC, VOICE, 
	HQ, REFLECT, RECORD}


const ROW_NAME: = ["Game mode", "Map", "Battle size", "Map style", "Map layout", 
	"Map size", "Teams", 
	"Squads per team", "Men per squad", "Armour per team", "Graphics", 
	"Frame rate", "Vertical sync", "Build supplies", "Build time", "Wave strength", 
	"Order of battle", 
	"Requisition", "Enemy armour", "Enemy tanks", "Enemy digs in", 
	"Tickets", "Reinforcement gap", "Match length", 
	"Fog of war", 
	"Starting supply", "Delivery interval", 
	"Spectator", "Map seed", "Town to hold", "Armies", 
	"FPV drones", 


	"Your side", "Enemy side", 









	"Unit UI", "Unit markers", "Marker opacity", "Speech bubbles", "Blood", 



	"Master", "Effects", "Shouts", "Music", 



	"Radio", 

	"High command", 


	"Water reflections", 

	"Record replays"]



const TRENCH_ROWS: = [Row.BUILD_TIME, Row.WAVES, Row.FORCE]
const OP_ROWS: = [Row.CREDITS, Row.OP_ARMOUR, Row.OP_TANKS, Row.OP_BUILD, 
	Row.TICKETS, Row.REINFORCE_GAP, Row.LENGTH]



const OP_OR_RTS_ROWS: = [Row.FOG]










const RTS_ROWS: = [Row.RTS_SUPPLY, Row.RTS_DELIVERY]




const NOT_IN_OP: = [Row.BATTLE, Row.SQUADS, Row.UNITS, Row.ARMOUR]


const BUILD_ROWS: = [Row.SUPPLIES]




const NOT_IN_TRENCHES: = [Row.ARMOUR]



const SANDBOX_ROWS: = [Row.ARMIES]




const NOT_IN_SANDBOX: = [Row.ARMOUR]




const NOT_IN_STUDIO: = [Row.BATTLE, Row.SQUADS, Row.UNITS, Row.ARMOUR, 
	Row.SPECTATOR, Row.DRONES]



const NOT_IN_SURVIVAL: = [Row.TEAMS, Row.SPECTATOR]

static var BG: = Color(0.06, 0.07, 0.09, 0.94)

var cfg: = MatchConfig.new()

var _index: = 0
var _rows: Array = []
var _list: RichTextLabel
var _hint: Label
var _in_match: = false

var _gfx_touched: = false




var map_pick: = MapPick.CUSTOM

var map_code: = ""
var infantry_code: = ""

var _map_on_cfg: = false

var _gen_page: MapGenPage = null



func _nearest_battle() -> int:
	var want: = cfg.soldiers_per_team()
	var best: = 0
	var best_d: = 1 << 30
	for i in MatchConfig.BATTLES.size():
		var men: int = MatchConfig.BATTLES[i][0] * MatchConfig.BATTLES[i][1]
		var d: int = absi(men - want)
		if d < best_d:
			best_d = d
			best = i
	return best









func _autoscale_graphics() -> void :
	if _gfx_touched:
		return
	cfg.graphics = Quality.suggest(cfg.scale_m(), cfg.total_soldiers())


func _ready() -> void :
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	cfg.map_seed = randi() % 1000000

	var panel: = ColorRect.new()
	panel.color = BG
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(panel)

	var title: = Label.new()
	title.text = "AI COVER SYSTEM"
	title.position = Vector2(64, 50)
	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", Color(0.9, 0.92, 0.95))
	add_child(title)

	var sub: = Label.new()
	sub.text = "isometric tactical AI sandbox"
	sub.position = Vector2(66, 106)
	sub.add_theme_font_size_override("font_size", 17)
	sub.add_theme_color_override("font_color", Color(0.55, 0.6, 0.66))
	add_child(sub)

	_list = RichTextLabel.new()
	_list.bbcode_enabled = true
	_list.scroll_active = false
	_list.position = Vector2(64, 150)





	_list.size = Vector2(920, 660)
	_list.add_theme_font_size_override("normal_font_size", 19)
	_list.add_theme_font_size_override("bold_font_size", 19)
	add_child(_list)

	_hint = Label.new()
	_hint.position = Vector2(64, 824)
	_hint.add_theme_font_size_override("font_size", 16)
	_hint.add_theme_color_override("font_color", Color(0.55, 0.6, 0.66))
	add_child(_hint)



	_autoscale_graphics()
	_refresh()








func _fog_on() -> bool:
	return cfg.rts_fog if cfg.is_rts_like() else cfg.fog


func _set_fog(on: bool) -> void :
	if cfg.is_rts_like():
		cfg.rts_fog = on
	else:
		cfg.fog = on



func _fog_level() -> int:
	if not _fog_on():
		return 0
	return 2 if cfg.black_fog and not BlackFog.off else 1



func _step_fog() -> void :
	var nx: = (_fog_level() + 1) % (2 if BlackFog.off else 3)
	_set_fog(nx > 0)
	cfg.black_fog = nx == 2






func _map_row_on() -> bool:
	return cfg.mode != MatchConfig.Mode.CAMPAIGN and cfg.mode != MatchConfig.Mode.ROYALE



func _map_named() -> bool:
	return _map_row_on() and map_pick != MapPick.CUSTOM and MapPick.plays(cfg.mode, map_pick)



func _map_code() -> String:
	return infantry_code if MapPick.is_infantry(map_pick) else map_code





func _apply_map(roll: = false) -> void :
	if not _map_named():
		if _map_on_cfg:
			MapPick.clear(cfg)
			_map_on_cfg = false
		return
	var played: = MapPick.configure(cfg, map_pick, MapPick.size_of(cfg, map_pick), _map_code(), roll)
	_map_on_cfg = true
	if MapPick.is_infantry(map_pick):
		infantry_code = played
	elif map_pick == TesterMenu.Map.NEWMAP:
		map_code = played


func _map_value() -> String:
	if map_pick == MapPick.CUSTOM:
		return "CUSTOM  (the style, layout and size below)"
	var w: = MapPick.name_of(map_pick)
	if not MapPick.plays(cfg.mode, map_pick):
		return "%s  (not in this mode)" % w
	if MapPick.is_generated(map_pick):
		var code: = _map_code()
		return "%s  %s" % [w, code if code != "" else "(a new one -- ENTER here for its page)"]
	return w


func _map_note() -> String:
	if map_pick == MapPick.CUSTOM:
		return "the style, layout and size rows below make the map. Step this row for every map by name."
	if not MapPick.plays(cfg.mode, map_pick):
		if MapPick.is_front(map_pick):
			return "this mode does not build it. It is played in %s; the style, layout and size rows below "\
			%MapPick.FRONT_MODES + "make this match's map."
		return "this mode builds no map of this kind: RTS, OPERATION, SURVIVAL, HOLD THE TOWN, BATTLE SANDBOX "\
		+ "and THUMBNAIL STUDIO do. The style, layout and size rows below make this match's map."
	var line: = MapPick.note_of(map_pick)
	if MapPick.is_generated(map_pick):
		line += "  ENTER on this row opens its page -- its size, season and the rest, a new map -- and NEXT "\
		+ "brings it back here; with none made, ENTER on any other row makes a new one."
	elif MapPick.size_field(map_pick) != "":
		line += "  Its size is the row below."
	return line



func _open_gen_page() -> void :
	if _gen_page != null and is_instance_valid(_gen_page):
		return
	var next: = func(code: String) -> void :
		if MapPick.is_infantry(map_pick):
			infantry_code = code
		else:
			map_code = code
		_apply_map()
	if MapPick.is_infantry(map_pick):
		_gen_page = MapGenPage.open_infantry(self, infantry_code, next)
	else:
		_gen_page = MapGenPage.open_in(self, map_code, next)
	_gen_page.tree_exited.connect( func() -> void :
		_gen_page = null
		if is_inside_tree():
			_refresh())



func _visible_rows() -> Array:
	var out: Array = []
	for i in ROW_NAME.size():
		if i in TRENCH_ROWS and not cfg.is_wave_defence():
			continue



		if i == Row.TOWN and cfg.mode != MatchConfig.Mode.SIEGE:
			continue


		if i == Row.SHOUTS and not SoundRows.shown(SoundRows.SHOUTS):
			continue
		if i == Row.HQ and not SoundRows.shown(SoundRows.HQ):
			continue
		if i == Row.RECORD and not ReplayRec.allowed:
			continue


		if i == Row.MAP and not _map_row_on():
			continue
		if (i == Row.STYLE or i == Row.LAYOUT) and _map_named():
			continue
		if i == Row.SIZE and _map_named() and MapPick.size_field(map_pick) == "":
			continue
		if i in OP_ROWS and cfg.mode != MatchConfig.Mode.OPERATION:
			continue
		if i in OP_OR_RTS_ROWS and cfg.mode != MatchConfig.Mode.OPERATION\
		and not cfg.is_rts_like():
			continue






		if i in BUILD_ROWS and not cfg.is_wave_defence()\
		and cfg.mode != MatchConfig.Mode.OPERATION:
			continue




		if i in NOT_IN_OP and (cfg.mode == MatchConfig.Mode.OPERATION
				or cfg.is_rts_like()):
			continue
		if i in RTS_ROWS and cfg.mode != MatchConfig.Mode.RTS:
			continue
		if i in NOT_IN_TRENCHES and cfg.is_wave_defence():
			continue
		if i in SANDBOX_ROWS and cfg.mode != MatchConfig.Mode.SANDBOX:
			continue
		if i in NOT_IN_SANDBOX and cfg.mode == MatchConfig.Mode.SANDBOX:
			continue
		if i in NOT_IN_STUDIO and cfg.mode == MatchConfig.Mode.STUDIO:
			continue
		if i in NOT_IN_SURVIVAL and cfg.mode == MatchConfig.Mode.SURVIVAL:
			continue

		if i == Row.MARKS_OPACITY and UserArgs.args.has("--oldunitmarks"):
			continue
		out.append(i)
	return out


func open(in_match: bool) -> void :
	_in_match = in_match
	visible = true
	_refresh()


	var g: = get_parent()
	var cl = g.get("command") if g != null else null
	if cl != null and is_instance_valid(cl) and cl.has_method("redraw_men_overlay"):
		cl.redraw_men_overlay()







func _op_tanks() -> int:
	return clampi(cfg.op_enemy_tanks, 0, maxi(cfg.op_enemy_armour, 0))


func _value(row: int) -> String:
	match row:
		Row.MODE: return MatchConfig.MODE_NAME[cfg.mode]
		Row.MAP: return _map_value()





		Row.TOWN: return "TOWN %d" % (cfg.siege_town + 1)
		Row.BATTLE:
			var bi: = cfg.battle_index()
			return "%s  (%d v %d)" % [
				MatchConfig.BATTLE_NAME[bi] if bi >= 0 else "CUSTOM", 
				cfg.soldiers_per_team(), cfg.soldiers_per_team()]
		Row.STYLE: return MatchConfig.STYLE_NAME[cfg.style]
		Row.LAYOUT:






			if cfg.layout == MatchConfig.Layout.CITY and not cfg.is_city():
				return "CITY  (no effect in this mode)"
			if cfg.layout == MatchConfig.Layout.RIVERS and not cfg.is_rivers():
				return "RIVERS  (no effect in this mode)"
			if cfg.layout == MatchConfig.Layout.FARMLAND and not cfg.is_farmland():
				return "FARMLAND  (no effect in this mode)"
			if cfg.layout == MatchConfig.Layout.TOWNS and not cfg.is_village():
				return "TOWNS AND TRENCHES  (no effect in this mode)"
			if cfg.layout == MatchConfig.Layout.VILLAGES and not cfg.is_villages():
				return "VILLAGES  (no effect in this mode)"
			return MatchConfig.LAYOUT_NAME[cfg.layout]
		Row.SIZE:

			if map_pick == TesterMenu.Map.REALEAST and EastTowns.is_step(cfg.village_size):
				var ek: = cfg.village_size - EastTowns.STEP_LARGE
				return "%s  (%d m across, %d towns)" % [String(EastTowns.WORD[ek]), roundi(EastTowns.across_km(ek) * 1000.0), 
					int(EastTowns.TOWNS[ek])]
			return "%s  (%d m across)" % [cfg.scale_label(), int(cfg.scale_m() * 2.0)]
		Row.TEAMS: return str(cfg.teams)
		Row.SQUADS: return "%d  (%d men per team)" % [cfg.squads_per_team, 
			cfg.soldiers_per_team()]
		Row.UNITS: return "%d  (%d men on the map)" % [cfg.units_per_squad, 
			cfg.total_soldiers()]
		Row.ARMOUR:
			if cfg.vehicles_per_team <= 0:
				return "none"
			if cfg.vehicles_per_team == 1:
				return "1 tank"
			return "1 tank and %d APC%s" % [cfg.vehicles_per_team - 1, 
				"" if cfg.vehicles_per_team == 2 else "s"]
		Row.OP_ARMOUR:
			if cfg.op_enemy_armour < 0:
				return "as bought  (usually 1 tank)"
			if cfg.op_enemy_armour == 0:
				return "none"
			var t: = _op_tanks()
			var a: int = cfg.op_enemy_armour - t
			var parts: Array = []
			if t > 0:
				parts.append("%d tank%s" % [t, "" if t == 1 else "s"])
			if a > 0:
				parts.append("%d APC%s" % [a, "" if a == 1 else "s"])
			return "%d vehicles  (%s)" % [cfg.op_enemy_armour, " and ".join(parts)]
		Row.OP_TANKS:
			if cfg.op_enemy_armour < 0:
				return "as bought  (1 if he can afford it)"
			return "%d of %d" % [_op_tanks(), cfg.op_enemy_armour]
		Row.OP_BUILD: return "ON" if cfg.op_enemy_build else "OFF"
		Row.GRAPHICS: return Quality.PRESET_NAME[clampi(cfg.graphics, 0, Quality.LEVELS - 1)]
		Row.FPS: return "uncapped" if cfg.fps_cap <= 0 else "%d fps" % cfg.fps_cap
		Row.VSYNC: return "ON" if cfg.vsync else "OFF"
		Row.SUPPLIES: return "%d  (%d m of trench)" % [cfg.supplies, 
			int(cfg.supplies / 3.0 * TrenchNet.CELL)]
		Row.BUILD_TIME: return "%d s before the first wave" % cfg.build_seconds
		Row.WAVES: return cfg.wave_label()
		Row.FORCE:



			var wave1: int = maxi(1, int(round(cfg.wave_scale())))
			var hulls: = cfg.attack_hulls()
			var tail: = ""
			if hulls > 0:
				tail = " and %d hull%s" % [hulls, "" if hulls == 1 else "s"]
			var mine: = cfg.defence_hull_count()
			var own: = "" if mine == 0 else " with %d hull%s" % [
				mine, "" if mine == 1 else "s"]
			return "%d men%s holding, %d%s a wave" % [cfg.defence_men(), own, 
				cfg.attack_men() * wave1, tail]
		Row.CREDITS:
			if cfg.credits >= MatchConfig.UNLIMITED_CREDITS:
				return "unlimited  (buy whatever you want to watch)"
			return "%d credits  (about %d men)" % [cfg.credits, 
				cfg.credits / 16]
		Row.TICKETS: return "%d men a side" % cfg.op_tickets
		Row.REINFORCE_GAP: return "%d s between call-ins" % int(cfg.reinforce_cooldown)
		Row.LENGTH: return "%d minutes" % int(cfg.operation_minutes)
		Row.FOG: return NetLobby.FOG_WORDS[_fog_level()]
		Row.RTS_SUPPLY:




			var bases: = int(cfg.rts_supply / SupplyNet.fob_cost())
			var over: float = cfg.rts_supply - float(bases) * SupplyNet.fob_cost()
			var tail: = ""
			if bases <= 0:
				tail = "not enough for a base"
			elif over >= Facility.cost(Facility.Kind.BARRACKS):
				tail = "%d base%s and a barracks" % [bases, "" if bases == 1 else "s"]
			elif bases == 1:
				tail = "one base and a little over"
			else:
				tail = "%d bases" % bases
			return "%d  (%s)" % [cfg.rts_supply, tail]
		Row.RTS_DELIVERY:
			return "%d s between loads" % int(cfg.rts_delivery)
		Row.ARMIES:



			var parts: Array = []
			for t in cfg.teams:
				var a: Army = cfg.sandbox_army(t)
				var one: = "%d men" % a.total_men()
				if a.total_hulls() > 0:
					one += " + %d hull%s" % [a.total_hulls(), 
						"" if a.total_hulls() == 1 else "s"]
				parts.append(one)
			return "  v  ".join(parts)
		Row.SPECTATOR: return "ON" if cfg.spectator else "OFF"
		Row.DRONES: return "ON" if cfg.drones else "OFF"
		Row.SIDE: return Faction.NAME[cfg.faction_of(0)]
		Row.ENEMY_SIDE: return Faction.NAME[cfg.faction_of(1)]
		Row.SOLDIER_UI: return "ON" if _soldier_ui_on() else "OFF"
		Row.MARKERS: return TesterMenu.markers_value(_game_int("unit_markers", UnitBadge.Markers.ALL))
		Row.MARKS_OPACITY: return MenuStyle.percent(_marks_opacity())
		Row.BUBBLES: return "ON" if SpeechBubbles.enabled else "OFF"
		Row.BLOOD: return "ON" if Blood.enabled else "OFF"
		Row.MASTER: return MenuStyle.percent(SoundLevels.master)
		Row.EFFECTS: return MenuStyle.percent(SoundLevels.effects)
		Row.SHOUTS: return MenuStyle.percent(SoundLevels.shouts)
		Row.MUSIC: return MenuStyle.percent(SoundLevels.music)
		Row.VOICE: return MenuStyle.percent(RadioRig.level)
		Row.HQ: return MenuStyle.percent(SoundLevels.hq)
		Row.REFLECT: return "ON" if _reflections_on() else "OFF"
		Row.RECORD: return "ON" if _record_on() else "OFF"
		_: return str(cfg.map_seed)


func _note(row: int) -> String:
	match row:
		Row.OP_ARMOUR:
			return "how many hulls the enemy brings, and they are all tanks unless "\
			+ "the row below says otherwise. Left alone he buys one tank if he "\
			+ "can afford it; set it here and he fields exactly that, free -- "\
			+ "it is a difficulty dial, not an economy one."
		Row.OP_TANKS:
			return "how many of his hulls are tanks rather than APCs. Every hull is "\
			+ "a tank by default and turning this down is how you buy APCs -- an "\
			+ "APC is a bus with a machine gun and a fourth one makes the attack "\
			+ "wider, not harder. Turn it up past the armour count and the armour "\
			+ "count follows it. Every tank is also a piece of cover that moves."
		Row.OP_BUILD:
			if cfg.op_enemy_build:
				return "the enemy commander digs in on every point he holds, a segment "\
				+ "at a time, and nets over a bay on the bearing you keep coming "\
				+ "from. A point he has held for ten minutes has been worked on."
			return "he holds what he takes with men and nothing else -- no trench, no "\
			+ "wire, no netting. The cheapest setting on this menu as well as the "\
			+ "kindest: every commit re-derives the cover graph for the whole map."
		Row.RTS_SUPPLY:
			return "what both sides start with. A forward base is 220 and a barracks "\
			+ "170, so the default is one base and nothing else -- which is what "\
			+ "makes the opening move *where* rather than *how many*. Turn it up "\
			+ "for a faster game that starts with a real decision in it; turn it "\
			+ "below 220 and the first thing you have to do is survive."
		Row.RTS_DELIVERY:
			return "seconds from a load coming off to the next truck setting off, and "\
			+ "the smaller half of the cycle -- a base a hundred metres up the "\
			+ "road is fifty seconds of driving on top. Lower is a forgiving "\
			+ "economy; higher makes cutting a road hurt."
		Row.SUPPLIES:
			return "what you have to spend on the position. Trench 3 a bay, wire 2, "\
			+ "mines 4, camo net 15 -- so covering a bay costs you five metres of line."
		Row.BUILD_TIME:
			return "how long you get before the first wave, and roughly half that "\
			+ "between later ones. Short is not harder, it is a different game: "\
			+ "you build what you can reach instead of what you drew."
		Row.FORCE:
			return "ENTER opens it. Who is in the hole and what comes over the "\
			+ "top, man by man and hull by hull -- and it is the one force "\
			+ "screen here with no budget and no ceiling on it. Your own "\
			+ "tanks are in there too, which is why this mode has no Armour "\
			+ "per team row: that one can only ever say one tank and then "\
			+ "buses, up to four. The wave row above decides how many squads "\
			+ "arrive; this decides who is in one."
		Row.WAVES:
			return "how many squads come at you, and how fast that grows. The attack "\
			+ "forms up at a standoff, watches, then puts one squad on the line "\
			+ "and sends the rest round -- so more squads is not just more men."
		Row.CREDITS:
			return "what you have to spend on your force before the first shot. "\
			+ "ENTER opens the purchase screen. Riflemen are cheap and "\
			+ "everything else is priced against them -- a tank costs about a "\
			+ "squad and a half, which is the trade the screen exists for. "\
			+ "The enemy is bought from the same budget."
		Row.TICKETS:
			return "the ticket pool, and the lose condition: one ticket is one "\
			+ "man, every call-in spends five, and holding fewer of the three "\
			+ "points than the leader bleeds them away. Reach zero and the "\
			+ "operation is over."
		Row.REINFORCE_GAP:
			return "the wait between call-ins, and they cannot be stacked. Long "\
			+ "enough that calling one is an act of anticipation rather than a "\
			+ "reaction -- they take another 12 s to walk on from whichever "\
			+ "corner of the map you have the best claim to."
		Row.LENGTH:
			return "the whistle. Whoever holds the most of the three points when "\
			+ "it blows wins; ties break on tickets unspent."
		Row.FOG:
			if _fog_level() == 2:
				return "the map is black until your men have been near it, and stays "\
				+ "found once they have. The enemy is drawn only where one of yours "\
				+ "sees now; ground you found and left is drawn darker, none of his on it."
			if _fog_on() and cfg.is_rts_like():
				return "the map is dark until one of your men has been near it, and "\
				+ "stays lit once he has. The enemy -- men and armour -- is "\
				+ "drawn only while one of yours can see him."
			if _fog_on():
				return "you see an enemy only while one of your men can actually see "\
				+ "him, and a fading marker where he was last reported. The AI "\
				+ "has always fought this way -- this puts you on the same footing."
			return "everything visible, for watching the AI rather than playing against "\
			+ "it. The enemy commander still only knows what he has seen."
		Row.MODE:
			if cfg.mode == MatchConfig.Mode.RTS:
				return "build it yourself, on the largest map. You start with one "\
				+ "section and a road. Put a forward base down and your men dig "\
				+ "it out by hand; a truck then runs supply up the road to it, "\
				+ "and that supply is the only currency there is. Every base is "\
				+ "a link in a chain -- cut one and everything past it starves."
			if cfg.mode == MatchConfig.Mode.OPERATION:
				return "the long game, on the largest map. Buy your force, then "\
				+ "fight for three points -- one in the square of each town -- "\
				+ "against a commander who attacks all of them at once and digs "\
				+ "in the moment he holds them. Tickets are men, and running out "\
				+ "of them loses. Fog both ways, so ambushes work both ways."
			if cfg.mode == MatchConfig.Mode.SANDBOX:
				return "pick two armies, then pick the ground. The map is laid "\
				+ "out first and you place each side on it with the mouse, "\
				+ "so how far apart they start and what they have to cross "\
				+ "to reach each other are both yours -- a village between "\
				+ "them, a ridge behind one of them, open country. Press "\
				+ "ENTER and it runs; when it is over it runs again, same "\
				+ "map, same two points, until you leave."
			if cfg.mode == MatchConfig.Mode.SIEGE:
				return "one village, and you are in it. Pick which town before "\
				+ "the map is made, spend the build phase turning it into a "\
				+ "position -- trenches on the approaches, wire and mines "\
				+ "where the ground is open, tank traps where it is not, a "\
				+ "machine gun on every street that runs into it -- and put "\
				+ "your sections in the houses. Then press READY. The waves "\
				+ "come from a different bearing each time and get bigger; "\
				+ "between them you get supplies and a shorter build phase "\
				+ "to repair what they took."
			if cfg.mode == MatchConfig.Mode.TRENCHES:
				return "dig a line in the build phase, then hold it. The AI treats a "\
				+ "trench as what it is -- a hole -- so what you build is exactly "\
				+ "what it fights out of."
			if cfg.mode == MatchConfig.Mode.CONQUEST:
				return "three capture points. Holding more of them bleeds the "\
				+ "enemy's reinforcements faster; first team to nothing loses."
			if cfg.mode == MatchConfig.Mode.SURVIVAL:
				return "hold the town. Pick your army after START -- forty men and "\
				+ "four vehicles, or trade men for vehicles -- then dig in with "\
				+ "everything the build menu has, free. The waves come from a "\
				+ "different side each time and never stop getting stronger. "\
				+ "Your best wave is kept."
			return "one round, no reinforcements: fight until a side has nobody left up."
		Row.STYLE:
			if cfg.style == MatchConfig.Style.DESERT:
				return "the same map built as ruins: courses of stone, drifted sand, "\
				+ "fallen rubble. Purely what you see -- the layout and every "\
				+ "cover slot on it are identical either way."
			if cfg.style == MatchConfig.Style.SNOW:
				return "the same map in deep winter: lying snow with black frozen "\
				+ "earth wherever anything has driven or dug, snow on every "\
				+ "wall and roof, bare trees, and it is still falling."
			if cfg.style == MatchConfig.Style.GRASS:
				return "the same map in a Ukrainian summer: a green sward with bare "\
				+ "earth wherever anything has driven, dug or been shelled, and "\
				+ "buildings of plastered block with the brick blown off them."
			return "flat-shaded blockout: nothing between you and the geometry the "\
			+ "AI is actually reasoning about."
		Row.LAYOUT:
			if cfg.layout == MatchConfig.Layout.CITY:
				return "one city over the whole map: a grid of streets with avenues "\
				+ "and a boulevard across it, service alleys behind the blocks, "\
				+ "parks with paths through them, kerbs and pavements, parked "\
				+ "cars down both sides and lamps you can knock over. Bigger "\
				+ "buildings, and all of it comes down the same way."
			if cfg.layout == MatchConfig.Layout.TOWNS:
				return "the steppe's fields and tree lines on a smaller map, with a "\
				+ "village in the middle: houses strung along its streets, fenced "\
				+ "yards, gardens and orchards, a church on the square, every road "\
				+ "leading into it, and a few trenches dug in the fields round it."
			if cfg.layout == MatchConfig.Layout.FARMLAND:
				return "the steppe, up to a kilometre and a half across (the size row "\
				+ "below): big open fields cut up by tree lines, a dirt track "\
				+ "down both sides of every line, and the front dug into them."
			if cfg.layout == MatchConfig.Layout.VILLAGES:
				return "desert villages dealt at random over open ground -- more of "\
				+ "them the bigger the map -- walled compounds, palm gardens, "\
				+ "boulder outcrops and the tracks between, and a capture "\
				+ "point in every village square in the RTS mode."
			if cfg.layout == MatchConfig.Layout.RIVERS:
				return "the countryside at twice the size, with a river system cut "\
				+ "through it and the sea along one edge. Three or four "\
				+ "bridges wide enough for four tanks abreast, and a span "\
				+ "that has been shot away closes the crossing."
			return "three villages on a ring with open country and a highway between "\
			+ "them."
		Row.SIZE:
			if cfg.is_villages():
				return "VILLAGES comes in three sizes: STANDARD 600 m, LARGE 800 m and "\
				+ "HUGE 1 km across, with more villages the bigger it is, and a "\
				+ "fresh layout every match from the seed below."
			if cfg.is_village():
				return "TOWNS AND TRENCHES comes in three sizes: SMALL 460 m, MEDIUM "\
				+ "600 m and LARGE 760 m across -- the village a little bigger "\
				+ "with the map, and a fresh layout every match from the seed below."
			if cfg.is_farmland():
				return "the steppe comes in three sizes: SMALL 560 m, MEDIUM 920 m and "\
				+ "LARGE 1.47 km across. Smaller is closer fields and belts, and "\
				+ "a fresh layout every match from the seed below."
			return "a fresh layout is generated for every match from the seed below."
		Row.TEAMS:
			return "spawns are spread evenly around the ring, so nobody starts closer in."
		Row.SQUADS:
			return "every squad gets its own leader, who runs the base-of-fire and the flank."
		Row.UNITS:
			return "men in each squad. Eight is the smallest that still gives the "\
			+ "squad AI a base of fire and a manoeuvre element to send round."
		Row.ARMOUR:
			return "a vehicle is a piece of cover that moves, and the infantry "\
			+ "will walk behind one the whole way in. The tank's gun is slow "\
			+ "to load and its burst is half again a grenade's. Click one to "\
			+ "take hold of it; click behind it and it reverses."
		Row.BATTLE:
			if cfg.battle_index() == MatchConfig.BATTLES.size() - 1:
				return "two hundred a side on a 520 m map -- four times the ground of "\
				+ "IMMENSE. Every man on it is running the same brain as always; "\
				+ "what changed is that perception and hearing now ask a spatial "\
				+ "grid who is near instead of walking all four hundred."
			return "sets the squad count, the section size and the ground under them "\
			+ "together, because a company on a patrol's map is not a company."
		Row.FPS:
			return "the biggest single thing you can do about how hot this gets. "\
			+ "The panel here takes 120 and the game will give it 120, which "\
			+ "is twice the work per second for smoothness you cannot see in "\
			+ "an isometric game. 60 costs nothing visually. 30 halves it again. "\
			+ "144, 165 and 240 are for panels that refresh that fast; on a "\
			+ "slower one they change nothing while vertical sync is on. Remembered."
		Row.VSYNC:
			return "ON never draws faster than the panel refreshes and never tears, "\
			+ "so the frame rate above is a ceiling under the panel's own. OFF "\
			+ "lets the cap alone decide -- the only way to 144 or 240 on a "\
			+ "slower panel, and what a measurement needs. Remembered."
		Row.GRAPHICS:





			match clampi(cfg.graphics, 0, Quality.LEVELS - 1):
				Quality.Preset.POTATO:
					return "for a machine that can run nothing else. No sun shadows "\
					+ "(a contact shadow still grounds every man), no MSAA, under "\
					+ "half a million pixels stretched to fill, the fewest effects. "\
					+ "It looks like a potato, and it is what OpenGL starts on."
				Quality.Preset.ULTRA_LOW:
					return "the last resort with shadows. 2048 hard shadows, no MSAA, "\
					+ "0.7 M pixels that drop further under load, a tenth of the "\
					+ "bullet holes and gaits solved at a third rate. It will look "\
					+ "coarse and hold 60 with four hundred men on the biggest map."
				Quality.Preset.LOW:
					return "no SSAO, no bloom, no grade, a million pixels upscaled, "\
					+ "kit and IK dropped early. At battle zoom a man is a few "\
					+ "pixels and almost none of that is visible on him."
				Quality.Preset.MEDIUM:
					return "1.44 M pixels upscaled with FSR (native on a small "\
					+ "window), bloom back, 4096 shadows. This is the one a "\
					+ "hundred a side is meant to run at, and here it does."
				Quality.Preset.HIGH:
					return "2 M pixels upscaled with FSR, sharper shadows, the full "\
					+ "effects budget. Comfortable up to about eighty a side here "\
					+ "and the right default on a desktop GPU."
				Quality.Preset.ULTRA:
					return "native resolution, 8192 shadows, 4x MSAA, SSAO, the "\
					+ "expensive PCF kernel, every LOD band off. Correct for a "\
					+ "patrol on a small map and ruinous for anything larger."
				Quality.Preset.ULTRA_MAX:
					return "native with 8x MSAA instead of FXAA's smear, and 16x "\
					+ "texture filtering. Nothing suggests this one; it is here "\
					+ "for machines with room."
				_:
					return "the window rendered twice over on each axis and "\
					+ "box-filtered down -- four times the pixels. The sharpest "\
					+ "picture the game can make, zoomed out above all, and a "\
					+ "desktop GPU's job."
			return ""
		Row.ARMIES:
			return "ENTER opens it. What each side brings, man by man and hull "\
			+ "by hull, with no budget and no ceiling -- and it can be saved "\
			+ "under a name and loaded back next session. This mode has no "\
			+ "Armour per team row because that one can only ever say one "\
			+ "tank and then buses; this says three tanks, or a battery, or "\
			+ "a gunship."
		Row.MAP: return _map_note()
		Row.SPECTATOR:
			if cfg.spectator:
				if cfg.mode == MatchConfig.Mode.RTS:
					return "two generals, one map, the same rules -- the only honest way "\
					+ "to tell whether a change to one of them was an improvement. "\
					+ "Set them to the same name for a mirror match, which is a "\
					+ "control rather than an experiment."
				return "free camera, no command readout -- just watch the fight happen."
			return "standard view, with the per-soldier command readout available on TAB."
		Row.DRONES:
			if cfg.drones:
				return "drone operators are fielded, bought and flown -- by both sides."
			return "no FPV drones in this match, on either side: nobody is dealt the "\
			+ "operator, the barracks does not offer him and the enemy general "\
			+ "does not buy him."
		Row.SIDE:
			return Faction.NOTE[cfg.faction_of(0)]
		Row.ENEMY_SIDE:
			return Faction.NOTE[cfg.faction_of(1)]
		Row.SOLDIER_UI:
			return "OFF draws nothing over any unit: no marks over the squads and "\
			+ "vehicles, no badge, no rank, no status word, no speech bubble, no "\
			+ "gauge. The rings under what you hold, the list top left and the radar "\
			+ "stay. F4 in a match, in every build. Remembered."
		Row.MARKERS:
			return "the marks over your squads and vehicles: ALL adds the enemy's while "\
			+ "you can see them, OURS only yours, OFF none. The list top left stays. "\
			+ "Remembered."
		Row.MARKS_OPACITY:
			return "how solid the marks are over the battle; one you hold is always "\
			+ "whole. Remembered."
		Row.BUBBLES:
			return "the men's comic-book bubbles -- what each one shouts, says and "\
			+ "thinks, and the prisoners' talk -- on their own, so the badges can "\
			+ "stay. They fade out past the fighting zooms either way. Also `\\` "\
			+ "in a match. Remembered."
		Row.BLOOD:
			return "the wounds on the men -- where each round went in, soaking the cloth "\
			+ "-- and the blood on the ground: pools, spatter, drops and the smear "\
			+ "of a man dragged or crawling. OFF draws none of it and costs nothing. "\
			+ "Remembered."
		Row.MASTER:
			return "how loud the whole game is: the battle, the music, the radio. 0% is "\
			+ "silence. Remembered."
		Row.EFFECTS:
			return "how loud the battle is: every shot, blast and engine, the men, the "\
			+ "wind. Remembered."
		Row.SHOUTS:
			return "how loud the men's own shouts are in the fight, heard when you zoom in "\
			+ "close. Each step plays a shout at the new level. Remembered."
		Row.MUSIC:
			return "how loud the menu's music is. 0% turns it off. Remembered."
		Row.VOICE:
			return "how loud the radio is: your squads answering you, talking to each "\
			+ "other and to HQ, the fight behind them. Each step plays a line at the "\
			+ "new level. Remembered."
		Row.HQ:
			return "how loud high command is when it calls about your bases, on the radio "\
			+ "or from the command post. Each step plays a line at the new level. "\
			+ "Remembered."
		Row.REFLECT:
			return "the rivers' mirror image of the bridges and of the trees along the "\
			+ "banks. Costs some frame time on the water; OFF draws none of it. "\
			+ "Until set, it follows the graphics preset (on from MEDIUM up). "\
			+ "Remembered."
		Row.RECORD:
			return "every single-player match kept as a replay you can watch again, from the next match on. "\
			+ "The newest 20 are kept. Remembered."
		_:
			return "ENTER on this row rolls a new map instead of starting."


func _step(row: int, d: int) -> void :
	match row:
		Row.MODE:
			cfg.mode = wrapi(cfg.mode + d, 0, MatchConfig.MODE_NAME.size())


			if cfg.mode == MatchConfig.Mode.SURVIVAL:
				cfg.survival_map()


			_apply_map()
		Row.MAP:
			map_pick = MapPick.step(map_pick, d)
			_apply_map()
			_autoscale_graphics()




		Row.TOWN: cfg.siege_town = wrapi(cfg.siege_town + d, 0, 
			Arena.TOWNS)
		Row.BATTLE:


			var bi: = cfg.battle_index()
			if bi < 0:
				bi = _nearest_battle()
				if d > 0:
					bi -= 1
			cfg.set_battle(clampi(bi + d, 0, MatchConfig.BATTLES.size() - 1))
			_autoscale_graphics()
		Row.STYLE: cfg.style = wrapi(cfg.style + d, 0, MatchConfig.STYLE_NAME.size())
		Row.LAYOUT: cfg.layout = wrapi(cfg.layout + d, 0, 
			MatchConfig.LAYOUT_NAME.size())
		Row.SIZE:



			if _map_named() and MapPick.size_field(map_pick) != "":
				MapPick.step_size(cfg, map_pick, d)
				_apply_map()
			elif cfg.is_villages():
				cfg.villages_size = clampi(cfg.villages_size + d, 0, 
					MatchConfig.VILLAGES_SIZES.size() - 1)
			elif cfg.is_village():
				cfg.village_size = clampi(cfg.village_size + d, 0, 
					MatchConfig.VILLAGE_SIZES.size() - 1)
			elif cfg.is_farmland():
				cfg.farm_size = clampi(cfg.farm_size + d, 0, 
					MatchConfig.FARM_SIZES.size() - 1)
			else:
				cfg.scale_index = clampi(cfg.scale_index + d, 0, 
					MatchConfig.SCALES.size() - 1)
			_autoscale_graphics()
		Row.TEAMS:
			cfg.teams = clampi(cfg.teams + d, 2, 4)
			_autoscale_graphics()
		Row.SQUADS:
			cfg.squads_per_team = clampi(cfg.squads_per_team + d, 1, 
				MatchConfig.MAX_SQUADS)
			_autoscale_graphics()
		Row.UNITS:
			cfg.units_per_squad = clampi(cfg.units_per_squad + d, 3, 
				MatchConfig.MAX_UNITS)
			_autoscale_graphics()
		Row.ARMOUR:
			cfg.vehicles_per_team = clampi(cfg.vehicles_per_team + d, 0, 
				MatchConfig.MAX_VEHICLES)
		Row.OP_ARMOUR:


			cfg.op_enemy_armour = clampi(cfg.op_enemy_armour + d, -1, 
				MatchConfig.MAX_OP_ARMOUR)
		Row.OP_TANKS:




			var t: = clampi(_op_tanks() + d, 0, MatchConfig.MAX_OP_ARMOUR)
			cfg.op_enemy_tanks = t
			if cfg.op_enemy_armour < t:
				cfg.op_enemy_armour = t
		Row.GRAPHICS:
			cfg.graphics = clampi(cfg.graphics + d, 0, Quality.LEVELS - 1)


			_gfx_touched = true
		Row.FPS:
			var fi: = MatchConfig.FPS_CAPS.find(cfg.fps_cap)
			cfg.fps_cap = MatchConfig.FPS_CAPS[clampi(
				(fi if fi >= 0 else 1) + d, 0, MatchConfig.FPS_CAPS.size() - 1)]
		Row.VSYNC: cfg.vsync = not cfg.vsync
		Row.SUPPLIES: cfg.supplies = clampi(cfg.supplies + d * 30, 60, 900)
		Row.BUILD_TIME: cfg.build_seconds = clampi(cfg.build_seconds + d * 15, 30, 300)
		Row.WAVES: cfg.wave_strength = clampi(cfg.wave_strength + d, 0, 
			MatchConfig.WAVE_NAME.size() - 1)



		Row.FORCE: pass
		Row.ARMIES: pass
		Row.CREDITS:
			var ci: = MatchConfig.CREDIT_STEPS.find(cfg.credits)
			if ci < 0:
				ci = 3
			cfg.credits = MatchConfig.CREDIT_STEPS[clampi(ci + d, 0, 
				MatchConfig.CREDIT_STEPS.size() - 1)]



			cfg.loadout = null
		Row.TICKETS: cfg.op_tickets = clampi(cfg.op_tickets + d * 25, 50, 600)
		Row.REINFORCE_GAP: cfg.reinforce_cooldown = clampf(
			cfg.reinforce_cooldown + d * 15.0, 20.0, 240.0)
		Row.LENGTH: cfg.operation_minutes = clampf(
			cfg.operation_minutes + d * 5.0, 10.0, 90.0)
		Row.OP_BUILD: cfg.op_enemy_build = not cfg.op_enemy_build
		Row.FOG: _step_fog()





		Row.RTS_SUPPLY: cfg.rts_supply = clampi(
			cfg.rts_supply + d * int(SupplyNet.fob_cost() / 5.0), 88, 2200)
		Row.RTS_DELIVERY: cfg.rts_delivery = clampf(
			cfg.rts_delivery + float(d) * 2.0, 8.0, 60.0)
		Row.SPECTATOR: cfg.spectator = not cfg.spectator
		Row.DRONES: cfg.drones = not cfg.drones

		Row.SIDE: cfg.set_factions(wrapi(cfg.faction_of(0) + d, 0, Faction.NAME.size()), 
			cfg.faction_of(1))
		Row.ENEMY_SIDE:
			var e: = wrapi(cfg.faction_of(1) + d, 0, Faction.NAME.size())
			if e == cfg.faction_of(0):
				e = wrapi(e + d, 0, Faction.NAME.size())
			cfg.set_factions(cfg.faction_of(0), e)


		Row.SOLDIER_UI:
			var g: = get_parent()
			if g != null and g.has_method("set_soldier_ui"):
				g.set_soldier_ui( not _soldier_ui_on())
		Row.MARKERS:
			var g: = get_parent()
			if g != null and g.has_method("set_unit_markers"):
				g.set_unit_markers(wrapi(_game_int("unit_markers", UnitBadge.Markers.ALL) + d, 0, 
					UnitBadge.MARKER_NAME.size()))
		Row.MARKS_OPACITY:
			var g: = get_parent()
			if g != null and g.has_method("set_marks_opacity"):
				g.set_marks_opacity(clampf(snappedf(_marks_opacity() + 0.05 * d, 0.05), 0.0, 1.0))
		Row.BUBBLES:
			var g: = get_parent()
			if g != null and g.has_method("set_speech_bubbles"):
				g.set_speech_bubbles( not SpeechBubbles.enabled)
			else:
				SpeechBubbles.enabled = not SpeechBubbles.enabled
		Row.BLOOD:
			var g: = get_parent()
			if g != null and g.has_method("set_blood"):
				g.set_blood( not Blood.enabled)
			else:
				Blood.enabled = not Blood.enabled
		Row.MASTER:
			_step_level("set_master_level", SoundLevels.master, d)
		Row.EFFECTS:
			_step_level("set_effects_level", SoundLevels.effects, d)
		Row.SHOUTS:
			_step_level("set_shouts_level", SoundLevels.shouts, d)
		Row.MUSIC:
			_step_level("set_music_level", SoundLevels.music, d)
		Row.VOICE:
			var v: = clampf(snappedf(RadioRig.level + 0.05 * d, 0.05), 0.0, 1.0)
			var g: = get_parent()
			if g != null and g.has_method("set_voice_level"):
				g.set_voice_level(v)
			else:
				RadioRig.set_level(v)
		Row.HQ:
			_step_level("set_hq_level", SoundLevels.hq, d)
		Row.REFLECT:
			var g: = get_parent()
			if g != null and g.has_method("set_water_reflections"):
				g.set_water_reflections( not _reflections_on())
		Row.RECORD:
			var g: = get_parent()
			if g != null and g.has_method("set_record_replays"):

				if not _record_on() and ReplayWarnCard.enabled:
					ReplayWarnCard.put_up(self, func(yes: bool) -> void :
						if yes and is_instance_valid(g):
							g.set_record_replays(true)
						if is_inside_tree():
							_refresh())
				else:
					g.set_record_replays( not _record_on())
		_: cfg.map_seed = maxi(0, cfg.map_seed + d)





func _step_level(setter: String, was: float, d: int) -> void :
	var v: = clampf(snappedf(was + 0.05 * d, 0.05), 0.0, 1.0)
	var g: = get_parent()
	if g != null and g.has_method(setter):
		g.call(setter, v)
	else:
		match setter:
			"set_master_level":
				SoundLevels.set_master(v)
			"set_effects_level":
				SoundLevels.set_effects(v)
			"set_shouts_level":
				SoundLevels.set_shouts(v)
			"set_hq_level":
				SoundLevels.set_hq(v)
			_:
				SoundLevels.set_music(v)



func _record_on() -> bool:
	var g: = get_parent()
	if g == null or not g.has_method("set_record_replays"):
		return false
	return bool(g.get("record_replays"))


func _reflections_on() -> bool:
	var g: = get_parent()
	if g == null or not g.has_method("water_reflections"):
		return true
	return bool(g.call("water_reflections"))



func _game_int(field: String, fallback: int) -> int:
	var g: = get_parent()
	var v = g.get(field) if g != null else null
	return int(v) if v is int else fallback



func _marks_opacity() -> float:
	var g: = get_parent()
	if g == null or not g.has_method("marks_opacity"):
		return 0.8
	return float(g.call("marks_opacity"))




func _soldier_ui_on() -> bool:
	var g: = get_parent()
	if g == null:
		return true
	var v = g.get("soldier_ui")
	return bool(v) if v != null else true


func _refresh() -> void :
	_rows = _visible_rows()
	_index = clampi(_index, 0, _rows.size() - 1)
	var note: = _note(_rows[_index])




	var first: = 0
	var last: = _rows.size() - 1
	var room: = _rows_room(note)
	if _rows.size() > room:
		room = maxi(room - 2, 3)
		first = clampi(_index - room / 2, 0, _rows.size() - room)
		last = first + room - 1
	var s: = ""
	if first > 0:
		s += "[color=#5b626b]   ▴  %d more[/color]\n" % first
	for k in range(first, last + 1):
		var i: int = _rows[k]
		var sel: bool = k == _index
		s += "[color=%s]%s  %-18s [b]%s[/b][/color]\n" % [
			"#ffffff" if sel else "#7d848c", 
			"▸" if sel else " ", ROW_NAME[i], _value(i)]
	if last < _rows.size() - 1:
		s += "[color=#5b626b]   ▾  %d more[/color]\n" % (_rows.size() - 1 - last)
	s += "\n[color=#6f7780]%s[/color]\n" % note
	s += "\n[color=#9fd27a][b]ENTER[/b]  start match[/color]"
	if _in_match:
		s += "        [color=#7d848c][b]ESC[/b]  resume[/color]"
	_list.text = s
	_hint.text = "↑↓ choose row     ←→ change value     ENTER start     ESC %s" % (
		"resume" if _in_match else "quit")




func _rows_room(note: String) -> int:
	var font: = _list.get_theme_font("normal_font")
	var fs: = _list.get_theme_font_size("normal_font_size")
	var lh: = font.get_height(fs) + float(_list.get_theme_constant("line_separation"))
	var w: = maxf(_list.size.x * 0.9, 100.0)
	var note_lines: = maxi(1, ceili(font.get_string_size(note, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / w))
	return maxi(floori(_list.size.y / maxf(lh, 1.0)) - note_lines - 3, 3)


func _input(e: InputEvent) -> void :
	if not visible or not (e is InputEventKey) or not e.pressed or e.echo:
		return

	if _gen_page != null and is_instance_valid(_gen_page):
		return
	match e.keycode:
		KEY_UP, KEY_W:
			_index = wrapi(_index - 1, 0, _rows.size())
		KEY_DOWN, KEY_S:
			_index = wrapi(_index + 1, 0, _rows.size())
		KEY_LEFT, KEY_A:
			_step(_rows[_index], -1)
		KEY_RIGHT, KEY_D:
			_step(_rows[_index], 1)
		KEY_ENTER, KEY_KP_ENTER:


			if _rows[_index] == Row.SEED:
				cfg.map_seed = randi() % 1000000
			elif _rows[_index] == Row.MAP and _map_named() and MapPick.is_generated(map_pick):

				_open_gen_page()
				get_viewport().set_input_as_handled()
				return
			elif _rows[_index] == Row.ARMIES:
				visible = false
				armies_requested.emit(cfg)
				get_viewport().set_input_as_handled()
				return
			elif _rows[_index] == Row.FORCE:



				visible = false
				force_requested.emit(cfg)
				get_viewport().set_input_as_handled()
				return
			else:
				visible = false

				_apply_map(true)
				start_requested.emit(cfg.duplicate_config())
				get_viewport().set_input_as_handled()
				return
		KEY_ESCAPE:
			if _in_match:
				visible = false
				resume_requested.emit()
			else:
				get_tree().quit()
			get_viewport().set_input_as_handled()
			return
		_:
			return
	_refresh()
	get_viewport().set_input_as_handled()
