extends RefCounted





















const W: = {

	"chip_ai": ["AI PANEL", "The sandbox's control room. Change how the men think and fight, switch on cheats, draw what they see, and read what the AI is planning.", 
		[["CLICK", "opens it, or puts it away"], ["K", "the same"]], ""], 
	"chip_units": ["UNITS", "The tray of everything your army can field. Pick a card and click the map to drop it straight into the fight, for either side.", 
		[["CLICK", "opens or closes the tray"], ["U", "the same"]], ""], 
	"chip_build": ["BUILD", "Defences for the side you command: trenches, wire, mines, machine guns, tank traps, a tower, bunkers. Pick one, then place it on the map. Everything is free here.", 
		[["CLICK", "opens or closes the build panel"], ["B", "the same"]], 
		"Before the battle it builds for the side you are putting down, so you can dig either army in before START."], 
	"chip_side": ["COMMAND", "Which side your orders go to. Click it to take over the other side: select its men and order them about as if they were yours.", 
		[["CLICK", "switches side"]], 
		"A unit of an AI side you give an order stays yours until you hand it back: BACKSPACE, or GIVE ALL BACK on the SQUADS page."], 


	"panel": ["AI PANEL", "Four pages: MINDS, CHEATS, VIEW and SQUADS. Every change happens at once, in the middle of the fight.", 
		[], "In a multiplayer sandbox only the host has it."], 
	"close": ["CLOSE", "Puts the AI panel away. Everything you changed stays changed.", 
		[["CLICK", "closes it"], ["K", "the same"]], ""], 
	"tab_minds": ["MINDS", "Sliders for how the men think and fight: how quick they are, how bold, how steady under fire, how well they shoot and how far they see.", 
		[["CLICK", "shows the page"]], ""], 
	"tab_cheats": ["CHEATS", "Switches for testing: turn their AI off, make them invincible, heal them, repair vehicles, fill up their ammunition.", 
		[["CLICK", "shows the page"]], ""], 
	"tab_view": ["VIEW", "Draws over the battle what you normally cannot see: what each man can see, where everyone is heading, who is shooting at whom, and the AI's plans.", 
		[["CLICK", "shows the page"]], ""], 
	"tab_squads": ["SQUADS", "How each side's AI general is fighting the battle, what every squad is doing, and what is going on in the head of the unit you have selected.", 
		[["CLICK", "shows the page"]], ""], 
	"scope_held": ["HELD", "The sliders and switches change only the men and vehicles you have selected.", 
		[["CLICK", "picks it"]], "Select a few men in the battle first, then move a slider."], 
	"scope_blue": ["BLUE", "The sliders and switches change every man and vehicle on the blue side.", 
		[["CLICK", "picks it"]], "Units you put down afterwards come in as they were."], 
	"scope_red": ["RED", "The sliders and switches change every man and vehicle on the red side.", 
		[["CLICK", "picks it"]], "Units you put down afterwards come in as they were."], 
	"scope_all": ["ALL", "The sliders and switches change every man and vehicle on the map, both sides.", 
		[["CLICK", "picks it"]], "Units you put down afterwards come in as they were."], 


	"dial_think": ["THINKING SPEED", "How often each man looks around and makes up his mind. Higher, he spots things and reacts sooner. Lower, he is slow on the uptake.", 
		[["DRAG", "moves the slider"]], "x1 is the game's own pace. Raised on a lot of men it costs frame rate: LIVE below shows how much."], 
	"dial_reaction": ["REACTION", "How long a man takes to act on an enemy he has just spotted, in seconds. Lower is quicker on the trigger.", 
		[["DRAG", "moves the slider"]], "Most men start somewhere between 0.2 and 0.5 s. A higher rank is quicker."], 
	"dial_aggression": ["AGGRESSION", "How hard a man pushes the fight. Higher, he picks cover closer to the enemy, takes riskier routes and shoots more. Lower, he hangs back and keeps his distance.", 
		[["DRAG", "moves the slider"]], "Most men start between 0.3 and 1."], 
	"dial_discipline": ["FIRE DISCIPLINE", "How steady a man stays while he is being shot at. Higher, it takes more fire to pin him down, his bursts stay controlled and he keeps his head up longer. Lower, he is pinned sooner and fires wild.", 
		[["DRAG", "moves the slider"]], "Most men start between 0.35 and 1. Past about 1.3 nothing pins him at all."], 
	"dial_patience": ["PATIENCE", "How long a man is willing to wait. Higher, he stays down longer between looks over his cover and holds a spot longer before moving on. Lower, he pops up and moves about more.", 
		[["DRAG", "moves the slider"]], "Most men start between 0.75 and 1.35."], 
	"dial_sight": ["SIGHT", "How far a man can spot an enemy in daylight, in metres.", 
		[["DRAG", "moves the slider"]], "Darkness and anything in the way still cut it down."], 
	"dial_accuracy": ["ACCURACY", "How tightly his shots group. 100% is a crack shot, 0% sprays everywhere.", 
		[["DRAG", "moves the slider"]], "Being shot at, moving and a hurried first shot still throw anyone's aim off."], 
	"dial_rof": ["FIRE RATE", "How fast his weapon fires, against its real rate: x2 is twice as fast.", 
		[["DRAG", "moves the slider"]], "He goes through his ammunition that much faster too."], 
	"dial_speed": ["MOVE SPEED", "How fast he walks and runs, against his own pace: x1 is his own.", 
		[["DRAG", "moves the slider"]], "A gunner carrying his gun is slower than a rifleman to begin with."], 
	"rank": ["RANK", "Moves every man picked one rank up or down. A higher rank aims better, reloads quicker, shakes off fire faster and sees further.", 
		[["CLICK THE ARROWS", "down a rank, up a rank"]], "The word is the rank most of them hold."], 
	"reset": ["RESET", "Puts every man picked back the way he was before you moved the sliders.", 
		[["CLICK", "resets them"]], "Their rank stays where you put it."], 


	"live": ["LIVE", "How the game is running right now, so you can see what a change costs while your hand is still on it.", 
		[], ""], 
	"live_fps": ["FPS", "Frames a second. 60 is smooth; under 30 you feel it. White is fine, amber is slow, red is too slow.", 
		[], ""], 
	"live_frame": ["FRAME", "How long a normal frame takes, in milliseconds. 16.7 ms is 60 frames a second.", 
		[], ""], 
	"live_worst": ["WORST", "The slowest frames of the last 15 seconds, the worst one in a hundred. The stutters you feel live here.", 
		[], ""], 
	"live_cpu": ["CPU", "Time the processor spends on the game each frame: the men thinking, moving, shooting.", 
		[], ""], 
	"live_phys": ["PHYSICS", "Time spent on the game's physics each frame: bodies, vehicles, rounds in flight.", 
		[], ""], 
	"live_gpu": ["GPU", "Time the graphics card spends drawing each frame.", 
		[], "A dash where your system does not say."], 
	"live_draws": ["DRAWS", "How many separate things the graphics card is asked to draw each frame. More draws, slower frames.", 
		[], ""], 
	"live_men": ["MEN", "Men alive on the map.", [], ""], 
	"live_thinking": ["THINKING", "Men whose minds are running at full speed.", [], ""], 
	"live_asleep": ["ASLEEP", "Men thinking less often because nothing is happening near them, and men whose AI you switched off.", 
		[], ""], 
	"live_hulls": ["VEHICLES", "Vehicles still running.", [], ""], 
	"live_graph": ["THE LAST 15 SECONDS", "Every frame of the last 15 seconds, oldest at the left. The faint line is 60 frames a second: a spike above it is a frame that took longer.", 
		[], ""], 


	"t_ai": ["AI", "Switches the AI of the units picked on or off. Off, they stand still and never shoot back: a target to test on.", 
		[["CLICK", "turns it on or off"]], "A vehicle with its AI off parks and holds its fire."], 
	"t_guard": ["INVINCIBLE", "Nothing can hurt the units picked. No round, blast or fire takes anything off them.", 
		[["CLICK", "turns it on or off"]], ""], 
	"t_heal": ["HEAL FULLY", "Gives the men picked their full health back, takes away the limp and the wounds, and gets anyone who is down back on his feet.", 
		[["CLICK", "heals them"]], "The figure is how many of them are hurt."], 
	"t_repair": ["REPAIR FULLY", "Puts the vehicles picked right: full health, tracks and tyres mended, every crew seat filled again, any fire put out.", 
		[["CLICK", "repairs them"]], "The figure is how many of them are damaged."], 
	"t_full": ["FULL AMMO", "Fills the men picked back up: a full magazine, and every spare magazine, grenade and rocket their kit holds.", 
		[["CLICK", "fills them up"]], ""], 
	"t_endless": ["ENDLESS AMMO", "Tops the men picked up every second, so they never run dry.", 
		[["CLICK", "turns it on or off"]], ""], 


	"v_sight": ["SIGHT AND RANGE", "Draws the arc each man is watching and how far he can see along it, and how far his weapons reach. For a vehicle, the reach of its guns.", 
		[["OFF", "draws nothing"], ["HELD", "what you have selected"], ["ALL", "everyone on the map"]], ""], 
	"v_paths": ["PATHS", "Draws the route each unit is walking or driving, and the spot it was sent to.", 
		[["OFF", "draws nothing"], ["HELD", "what you have selected"], ["ALL", "everyone on the map"]], ""], 
	"v_aims": ["TARGETS", "Draws a line from each man to whoever he is shooting at.", 
		[["OFF", "draws nothing"], ["HELD", "what you have selected"], ["ALL", "everyone on the map"]], ""], 
	"v_plans": ["AI PLANS", "Draws a line from each AI squad to where its job is sending it, in the colour of the job.", 
		[["OFF", "hides them"], ["ON", "shows them"]], ""], 
	"v_fog": ["FOG OF WAR", "Shows the battle through one side's eyes: an enemy is only drawn while that side can see him.", 
		[["OFF", "you see everything"], ["BLUE", "what the blue side sees"], ["RED", "what the red side sees"], 
		["BLUE BLACK", "the map black until the blue side has looked"], ["RED BLACK", "the map black until the red side has looked"]], ""], 
	"v_tape": ["MEASURE", "A tape measure for the ground.", 
		[["CLICK", "picks the tape up, or puts it away"], ["PRESS AND DRAG", "on the ground: measures from there"], ["ESC", "puts it away, so does a right-click"]], 
		"The length shows here on the panel too."], 


	"s_side": ["", "Shows how this side is being fought: its general, its squads and the unit you have selected.", 
		[["CLICK", "shows it"]], ""], 
	"s_back": ["GIVE ALL BACK", "You took these units off the AI by giving them orders. This hands every one of them back to their general.", 
		[["CLICK", "gives them all back"], ["BACKSPACE", "gives back the ones you have selected"]], ""], 
	"cm_why": ["HIS REASON", "Why the general is doing what he is doing, as he puts it.", [], ""], 
	"cm_IN THIS PHASE": ["IN THIS PHASE", "How long the general has been at what he is doing now, in seconds.", [], ""], 
	"cm_ODDS AS IT READS THEM": ["ODDS", "How the general rates the fight: his strength against the enemy he knows about, then the two counts. Above 1 he thinks he has the better of it.", 
		[], "He only counts what his side has seen, so he can be wrong."], 
	"cm_OBJECTIVE": ["OBJECTIVE", "How far his men are from the place he means to take. NONE KNOWN: he has not found anything to go for yet.", [], ""], 
	"cm_ENEMY IT KNOWS OF": ["ENEMY IT KNOWS OF", "How many of the enemy his side has seen or heard. He fights the enemy he knows about, not the one that is really there.", [], ""], 
	"cm_HULLS IN ITS OWN HAND": ["HULLS IN ITS OWN HAND", "Vehicles the general moves himself as one troop, rather than handing each to a squad.", [], ""], 
	"cm_WAYPOINTS": ["WAYPOINTS", "Which of the waypoints you gave this side it is heading for.", [], ""], 
	"sq_SQ": ["SQ", "The squad's number.", [], ""], 
	"sq_MEN": ["MEN", "Men still on their feet, out of the men the squad started with. Amber once it has lost anyone.", [], ""], 
	"sq_JOB": ["JOB", "The job the side's general has given the squad. BOUND moves up while others watch over it, WATCH covers them, FIREBASE pins the enemy down with fire, FLANK goes round the side, ASSAULT goes in, RESERVE waits behind, SUPPORT is the mortars and drones kept back.", 
		[], "IN HAND: you took it over. A squad with no general shows its own order."], 
	"sq_PLAN": ["PLAN", "What the squad's own leader is doing about his job right now.", [], ""], 
	"sq_FIRE": ["FIRE", "How much fire the squad is under: how hard its men are being shot at, on average, from 0 to 100%. Past about two thirds a man is pinned down.", 
		[], "A red dot in front: the squad is in a firefight."], 
	"sq_AMMO": ["AMMO", "How much ammunition the squad has left, on average. Amber under a quarter.", [], ""], 
	"sq_K / L": ["K / L", "Enemies the squad has killed, and men it has lost, since you pressed START.", [], ""], 
	"s_row": ["", "One of this side's squads. The headings above say what each figure is.", 
		[["CLICK", "takes the camera to it"]], ""], 
	"held_head": ["HELD", "The first of the units you have selected, and what is going on in its head.", [], ""], 
	"man_DOING": ["DOING", "What he is doing this moment.", [], ""], 
	"man_HIS MIND": ["HIS MIND", "OFF: you switched his AI off on the CHEATS page. HELD: his mind is resting for now.", [], ""], 
	"man_LAST MOVED BECAUSE": ["LAST MOVED BECAUSE", "The reason behind his last move, in his own words.", [], ""], 
	"man_SHOOTING AT": ["SHOOTING AT", "Who he is firing at and how far off. NOBODY: he has no target.", [], ""], 
	"man_ENEMY KNOWN": ["ENEMY KNOWN", "Enemies he can see right now, and the ones he cannot see but remembers or has heard.", [], ""], 
	"man_SUPPRESSION": ["SUPPRESSION", "How much fire is coming at him, from 0 to 100%. Every round that passes close adds to it, a machine gun's far more than a rifle's, and it drains away a couple of seconds after the firing stops.", 
		[], "Past about two thirds he is PINNED: head down, no looking over his cover, his own shots wild."], 
	"man_ROUNDS": ["ROUNDS", "Rounds left in his weapon, his spare magazines and grenades, and rockets if he carries them.", [], ""], 
	"man_HEALTH": ["HEALTH", "His health, and whether he limps or is invincible.", [], ""], 
	"man_LOOKS / THINKS EVERY": ["LOOKS / THINKS EVERY", "How often he looks around, and how often he makes a decision, in seconds. Near the fight he does both more often.", 
		[], "THINKING SPEED on the MINDS page changes it."], 
	"man_HIS ORDER": ["HIS ORDER", "How far he still is from where you sent him.", [], ""], 
	"man_HIS SQUAD": ["HIS SQUAD", "His squad's number, the order it is on, and its leader's plan.", [], ""], 
	"hull_HEALTH": ["HEALTH", "Its health.", [], ""], 
	"hull_CREW": ["CREW", "Who is left in its seats. WHOLE: nobody missing.", [], ""], 
	"hull_RUNNING GEAR": ["RUNNING GEAR", "Its tracks or wheels. DAMAGED: it is crippled until it is repaired.", [], ""], 
	"hull_ITS MIND": ["ITS MIND", "OFF: you switched its AI off on the CHEATS page.", [], ""], 
	"hull_SHOOTING AT": ["SHOOTING AT", "What it is firing at and how far off.", [], ""], 
	"hull_DRIVING TO": ["DRIVING TO", "How far it still has to drive to where it was sent.", [], ""], 
	"hull_DRIVEN BY": ["DRIVEN BY", "YOU: it is following your orders. THE AI: its general or its squad moves it.", [], ""], 


	"card": ["UNIT CARD", "Change the units you have selected on the spot: their ammunition, their health, their AI.", 
		[], "With more than one selected, a figure is their average."], 
	"card_tuck": ["HIDE UNIT CARD", "Puts the unit card away for a clear view of the battle, and brings it back.", 
		[["CLICK", "hides it or brings it back"]], ""], 
	"card_mags": ["SPARE MAGAZINES", "Full magazines each man carries besides the one in his weapon.", 
		[["CLICK  -", "one fewer"], ["CLICK  +", "one more"]], ""], 
	"card_nades": ["GRENADES", "Grenades each man carries.", 
		[["CLICK  -", "one fewer"], ["CLICK  +", "one more"]], ""], 
	"card_rockets": ["ROCKETS", "Rockets each rocket man carries.", 
		[["CLICK  -", "one fewer"], ["CLICK  +", "one more"]], ""], 
	"card_hp": ["HEALTH", "Their health, a quarter at a time. Taking it to the top heals them fully, the limp too.", 
		[["CLICK  -", "a quarter less"], ["CLICK  +", "a quarter more"]], ""], 
	"card_hp_hull": ["HEALTH", "Its health, a quarter at a time. Taking it to the top repairs it fully: tracks, tyres and crew too.", 
		[["CLICK  -", "a quarter less"], ["CLICK  +", "a quarter more"]], ""], 
	"card_heal": ["HEAL FULLY", "Full health, no limp, no wounds, and a man who is down back on his feet.", 
		[["CLICK", "heals them"]], ""], 
	"card_full": ["FULL AMMO", "A full magazine, and every spare magazine, grenade and rocket their kit holds.", 
		[["CLICK", "fills them up"]], ""], 
	"card_full_hull": ["REPAIR FULLY", "Full health, tracks and tyres mended, every crew seat filled again, any fire put out.", 
		[["CLICK", "repairs it"]], ""], 
	"card_endless": ["ENDLESS AMMO", "Tops them up every second, so they never run dry.", 
		[["CLICK", "turns it on or off"]], ""], 
	"card_ai": ["AI", "Their own mind, on or off. Off, they stand still and never shoot back: a target to test on.", 
		[["CLICK", "turns it on or off"]], ""], 
	"card_guard": ["INVINCIBLE", "Nothing can hurt them. No round, blast or fire takes anything off them.", 
		[["CLICK", "turns it on or off"]], ""], 
	"card_hand": ["GIVE BACK TO THE AI", "You took this unit off its side's general by giving it an order. This hands it back to him.", 
		[["CLICK", "gives it back"], ["BACKSPACE", "the same"]], ""], 


	"tray": ["UNITS", "Everything this army can put down. Pick a card, then click the map to drop it.", 
		[["RIGHT-CLICK", "puts down what you picked up"], ["ESC", "the same"]], ""], 
	"tray_side": ["", "The side you are putting units down for. Click the other side's name to switch.", 
		[], ""], 
	"tray_other": ["", "The other side. Click it to put its units down instead.", 
		[["CLICK", "switches to it"]], ""], 
	"tray_all": ["EVERYTHING LEFT", "Picks up every unit this side still has to place.", 
		[["CLICK", "picks them up"], ["CLICK THE MAP", "drops them all there"], ["DRAG THE MAP", "scatters them in fire teams over the circle"]], ""], 
	"tray_card": ["", "", 
		[["CLICK", "picks it up, then click the map to put one down"], ["SHIFT+CLICK", "on the map puts down five"], ["CTRL+CLICK", "on the map puts down 25"], ["DRAG THE MAP", "scatters the rest over a circle"], ["RIGHT-CLICK", "puts it back"]], 
		"The figure on the card is how many are left to place. There is no limit: an empty card still puts one more down."], 
	"tray_card_squad": ["", "", 
		[["CLICK", "adds one to the squad"], ["RIGHT-CLICK", "takes one off"]], "The figure on the card is how many the squad has."], 
	"tray_tab_squads": ["SQUADS", "The ready-made squads from FRONTLINES and SKIRMISH. Pick one, then click the map: the whole squad goes down there.", 
		[["CLICK", "shows the squads"]], "A squad holds the ground it goes down on until you give it an order."], 
	"tray_tab_men": ["MEN", "The men one at a time, and MAKE A SQUAD to put together your own.", 
		[["CLICK", "shows the men"]], ""], 
	"tray_card_preset": ["SQUAD", "One of the ready-made squads from FRONTLINES and SKIRMISH.", 
		[["CLICK", "picks it up"], ["CLICK THE MAP", "puts the whole squad down there"], ["CLICK AGAIN", "puts down another one"], ["RIGHT-CLICK", "puts it back"]], 
		"It holds where it goes down until you order it. On a side set to ATTACK the AI general takes it in."], 
	"tray_maker": ["MAKE A SQUAD", "Builds a squad of your own from the men's cards: click a card to add a man, right-click to take one off, then click the map to put the whole squad down.", 
		[["CLICK", "starts a squad, DONE finishes"]], ""], 
	"tray_sqclear": ["CLEAR", "Empties the squad you are making.", [["CLICK", "empties it"]], ""], 
	"tray_goal_0": ["ATTACK", "The side goes for the enemy. With no player on it, the AI general forms it into squads and comes to find them.", 
		[["CLICK", "picks it"]], ""], 
	"tray_goal_1": ["HOLD", "No general: every section stays where you put it down and fights from there.", 
		[["CLICK", "picks it"]], ""], 
	"tray_goal_2": ["WAYPOINTS", "The side marches along a route you lay, then takes and holds the last point.", 
		[["CLICK", "picks it, then click the ground to add a point"]], "Only for a side nobody commands."], 
	"tray_clear": ["CLEAR", "Rubs out the route.", [["CLICK", "clears it"]], ""], 


	"build": ["BUILD", "Every defence the side you command can build here, all of it free. Pick a card, then place it on the map the way you would in a skirmish: draw a trench or a line of wire, click a tower down, turn a tank trench to face the enemy.", 
		[["RIGHT-CLICK", "puts down what you picked up"], ["ESC", "the same, then closes the panel"]], 
		"Before the battle it builds for the side you are putting down. In the battle, COMMAND on the top row switches the side."], 
	"build_instant": ["INSTANT BUILD", "On, everything you place is finished the moment you place it. Off, it has to be built: men standing nearby go and dig it, and a digger does it far faster, as in a skirmish.", 
		[["CLICK", "turns it on or off"]], 
		"Your choice stays as you left it next time. In a multiplayer sandbox it is the host's switch."], 
	"build_card": ["DEFENCE", "One of the defences your side can build here.", 
		[["CLICK", "picks it up, then place it on the map"], ["CLICK IT AGAIN", "puts it down"], ["RIGHT-CLICK", "the same"]], ""], 


	"bar": ["THE DEPLOYMENT", "Each side, what it has on the ground, what it still has to place and its goal. Put both sides down, then START.", 
		[], "The line along the foot says what a click does right now."], 
	"bar_side": ["", "A side: what it has on the ground, what is still to place, and its goal.", 
		[["CLICK", "puts this side's units down next"]], ""], 
	"bar_apart": ["APART", "How far apart the two sides start, in metres.", [], ""], 
	"bar_all": ["SELECT ALL", "Selects everything this side has put down, so you can move or turn it all at once.", 
		[["CLICK", "selects it all"]], ""], 
	"bar_start": ["START", "Starts the battle. It lights up once every side has something on the ground.", 
		[["CLICK", "starts it"]], ""], 
}



const PHASE: = {
	"FORM": "FORM: he is sorting his men into squads, each with its share of gunners, rockets and medics, before he moves off.", 
	"ADVANCE": "ADVANCE: he is coming to find you. Far off his squads march side by side. Close in, half of them move up while the other half watch over them.", 
	"ATTACK": "ATTACK: he has found you. One squad pins you down with fire, others hook round your open side, and only then do the rest go in.", 
	"REGROUP": "REGROUP: the fight in front of him is over. He sorts out his squads where they stand and goes on to the next thing he knows of.", 
	"DEFEND": "DEFEND: he reckons he is badly outnumbered, so he holds cover and lets you come to him, and comes on again when the odds improve.", 
	"HOLD": "HOLD: no general. Every section fights where it stands.", 
	"YOURS": "A person commands this side: every section follows its own leader until it is given an order.", 
	"A PLAYER'S": "A person commands this side: every section follows its own leader until it is given an order.", 
	"ON ITS OWN": "No general: each section fights on its own.", 
}

const CHEAT_IDS: = ["ai", "guard", "heal", "repair", "full", "endless"]
const VIEW_IDS: = ["sight", "paths", "aims", "plans", "fog", "tape"]
const LIVE_IDS: = ["fps", "frame", "worst", "cpu", "phys", "gpu", "draws", "men", "thinking", "asleep", "hulls"]



static func all_entries() -> Dictionary:
	return W




static func _v(o, field: String):
	if o == null or not is_instance_valid(o):
		return null
	return o.get(field)


static func _up(c) -> bool:
	if c == null or not is_instance_valid(c) or not (c is Control):
		return false
	var ctl: = c as Control
	if not ctl.is_visible_in_tree() or ctl.size.x <= 1.0 or ctl.size.y <= 1.0:
		return false
	var layer: = ctl.get_canvas_layer_node()
	return layer == null or layer.visible



static func _add(out: Array, node: Control, key: String, rect = null, depth: = 1, title: = "", 
		e: Array = []) -> void :
	var words: Array = e if not e.is_empty() else (W.get(key, []) as Array)
	if words.is_empty():
		return
	var s: = {"node": node, "key": "sb_" + key, "depth": depth, "entry": words}
	if rect is Rect2:
		s["rect"] = rect
	if title != "":
		s["title"] = title
	out.append(s)





static func gather(game, out: Array) -> void :
	var sb = _v(game, "sandbox")
	if sb == null or not is_instance_valid(sb):
		return
	var mind = _v(sb, "mind")
	if mind != null and is_instance_valid(mind):
		_chips(mind, out)
		_panel(mind, out)
		_unit_card(mind, out)
	_tray(sb, out)
	_build_panel(sb, out)
	_bar(sb, out)


static func _chips(mind, out: Array) -> void :
	for p: Array in [["_chip_ai", "chip_ai"], ["_chip_units", "chip_units"], ["_chip_build", "chip_build"], 
			["_chip_side", "chip_side"]]:
		var c = _v(mind, String(p[0]))
		if _up(c):
			var title: = String(_v(c, "word")) if String(p[1]) == "chip_side" else ""
			_add(out, c, String(p[1]), null, 0, title)



static func _panel(mind, out: Array) -> void :
	var p = _v(mind, "_panel")
	if not _up(p):
		return
	var panel: = p as Control
	_add(out, panel, "panel", null, 0)
	var rects = _v(panel, "_rects")
	if not (rects is Dictionary):
		return
	var tab: = int(_v(mind, "tab"))
	var tabs: = ["tab_minds", "tab_cheats", "tab_view", "tab_squads"]
	var scopes: = ["scope_held", "scope_blue", "scope_red", "scope_all"]
	var w: float = panel.size.x
	var pad: float = SandboxMind.PAD
	var rows: = {}
	for k in (rects as Dictionary):
		var key: = String(k)
		var r: Rect2 = (rects as Dictionary)[k]
		if key == "close":
			_add(out, panel, "close", r)
		elif key.begins_with("tab"):
			var i: = int(key.substr(3))
			if i >= 0 and i < tabs.size():
				_add(out, panel, String(tabs[i]), r)
		elif key.begins_with("scope"):
			var i: = int(key.substr(5))
			if i >= 0 and i < scopes.size():
				_add(out, panel, String(scopes[i]), r)
		elif key == "rank-" or key == "rank+":
			rows["rank"] = (rows["rank"] as Rect2).merge(r) if rows.has("rank") else r
		elif key == "reset":

			_add(out, panel, "reset", Rect2(r.position, Vector2(w - pad * 2.0 + 8.0, r.size.y)))
		elif key.begins_with("t_"):
			_add(out, panel, key, r)
		elif key.begins_with("v_"):

			var id: = key.substr(2).split(":")[0]
			rows["v_" + id] = (rows["v_" + id] as Rect2).merge(r) if rows.has("v_" + id) else r
		elif key.begins_with("s_side"):
			var t: = int(key.substr(6))
			var e: Array = (W["s_side"] as Array).duplicate()
			e[0] = String(Game.TEAM_NAME[t % Game.TEAM_NAME.size()])
			_add(out, panel, "s_side", r, 1, "", e)
		elif key == "s_back":
			_add(out, panel, "s_back", r)
		elif key.begins_with("s_row"):
			var e: Array = (W["s_row"] as Array).duplicate()
			e[0] = "SQUAD"
			_add(out, panel, "s_row", r, 1, "", e)
	if rows.has("rank"):
		var rr: Rect2 = rows["rank"]
		_add(out, panel, "rank", Rect2(pad - 6.0, rr.position.y - 2.0, w - pad * 2.0 + 12.0, rr.size.y + 4.0))
	for id: String in VIEW_IDS:
		if rows.has("v_" + id):
			var vr: Rect2 = rows["v_" + id]
			_add(out, panel, "v_" + id, Rect2(pad - 6.0, vr.position.y, w - pad * 2.0 + 12.0, vr.size.y))

	if tab == SandboxMind.Tab.MINDS:
		for i in SandboxMind.DIALS.size():
			var d: Dictionary = SandboxMind.DIALS[i]
			var y: float = SandboxMind.DIALS_Y + float(i) * SandboxMind.ROW_H
			_add(out, panel, "dial_" + String(d.id), Rect2(pad - 6.0, y - 2.0, w - pad * 2.0 + 12.0, 
				SandboxMind.ROW_H))

	var info = _v(panel, "_info")
	if info is Dictionary:
		for k in (info as Dictionary):
			_info_spot(out, panel, String(k), (info as Dictionary)[k])



static func _info_spot(out: Array, panel: Control, key: String, r) -> void :
	if not (r is Rect2):
		return
	if key == "cm_head":

		var phase: = String(_v(panel, "_phase_word"))
		var who: = String(_v(panel, "_who_word"))
		var say: = String(PHASE.get(phase, "The side's commander, and the phase of the battle he is in."))
		_add(out, panel, "cm_head", r, 1, "", [who if who != "" else "THE GENERAL", say, [], ""])
		return
	if key.begins_with("held_man_") or key.begins_with("held_hull_"):
		var k: = key.substr(5)
		if W.has(k):
			_add(out, panel, k, r)
		return
	if W.has(key):
		_add(out, panel, key, r)




static func _unit_card(mind, out: Array) -> void :
	var t = _v(mind, "_tuck")
	if _up(t):
		_add(out, t as Control, "card_tuck", null, 0)
	var c = _v(mind, "_card")
	if not _up(c):
		return
	var card: = c as Control
	_add(out, card, "card", null, 0)
	var rows = _v(card, "_rows")
	if not (rows is Array):
		return
	var hull: = false
	for row in (rows as Array):
		if String((row as Array)[0]) == "full" and String((row as Array)[1]) == "REPAIR FULLY":
			hull = true
	for i in (rows as Array).size():
		var id: = String(((rows as Array)[i] as Array)[0])
		var key: = "card_" + id
		if hull and (id == "hp" or id == "full"):
			key += "_hull"
		_add(out, card, key, Rect2(8.0, 34.0 + float(i) * 24.0, card.size.x - 16.0, 22.0))



static func _tray(sb, out: Array) -> void :
	var t = _v(sb, "_tray")
	if not _up(t):
		return
	var tray: = t as Control
	_add(out, tray, "tray", null, 0)
	var sides = _v(tray, "_sides")
	if sides is Array:
		for e in (sides as Array):
			var team: = int((e as Array)[0])
			var key: = "tray_side" if team == int(_v(tray, "_side")) else "tray_other"
			var tw: Array = (W[key] as Array).duplicate()
			tw[0] = String(Game.TEAM_NAME[team % Game.TEAM_NAME.size()])
			_add(out, tray, key, (e as Array)[1], 1, "", tw)
	var all_r = _v(tray, "_all_rect")
	if all_r is Rect2 and (all_r as Rect2).size.x > 0.0:
		_add(out, tray, "tray_all", all_r)

	for tk in [["_tab_sq", "tray_tab_squads"], ["_tab_men", "tray_tab_men"]]:
		var tr = _v(tray, String(tk[0]))
		if tr is Rect2 and (tr as Rect2).size.x > 0.0:
			_add(out, tray, String(tk[1]), tr)
	var mk = _v(tray, "_maker_rect")
	if mk is Rect2 and (mk as Rect2).size.x > 0.0:
		var me: Array = (W["tray_maker"] as Array).duplicate()
		me[3] = "Up to %d men. In the battle the AI general takes it in as one of his squads." % SquadBook.CAP
		_add(out, tray, "tray_maker", mk, 1, "", me)
	var sq = _v(tray, "_sqclear_rect")
	if sq is Rect2 and (sq as Rect2).size.x > 0.0:
		_add(out, tray, "tray_sqclear", sq)
	var tabs = _v(tray, "_tabs")
	if tabs is Array:
		for e in (tabs as Array):
			var k: = int((e as Array)[0])

			if k == SandboxGoals.Kind.HOLD and SandboxGoals.hold_default:
				var eh: Array = (W["tray_goal_1"] as Array).duplicate()
				eh[1] = "Every squad stays where you put it down and fights from there until you order it. Your own side starts on this."
				_add(out, tray, "tray_goal_1", (e as Array)[1], 1, "", eh)
				continue
			_add(out, tray, "tray_goal_%d" % k, (e as Array)[1])
	var cl = _v(tray, "_clear_rect")
	if cl is Rect2 and (cl as Rect2).size.x > 0.0:
		_add(out, tray, "tray_clear", cl)
	var making: = bool(_v(tray, "squad_on"))
	var cards = _v(tray, "_cards")
	if cards is Array:
		for c in (cards as Array):
			if not _up(c):
				continue
			var card: Dictionary = _v(c, "card") if _v(c, "card") is Dictionary else {}

			if card.has("squad"):
				var ep: Array = (W["tray_card_preset"] as Array).duplicate()
				ep[0] = String(card.get("name", "SQUAD")).to_upper()
				ep[1] = SandboxSquadCards.men_line(_v(sb, "game"), int(_v(tray, "_side")), int(card.get("def", -1)))
				_add(out, c as Control, "tray_card_preset", null, 1, "", ep)
				continue
			var key: = "tray_card_squad" if making and not bool(card.get("vehicle", false)) else "tray_card"
			var e: Array = (W[key] as Array).duplicate()
			e[0] = String(card.get("name", "UNIT")).to_upper()
			e[1] = _unit_line(int(card.get("tool", -1)))
			_add(out, c as Control, key, null, 1, "", e)



static func _build_panel(sb, out: Array) -> void :
	var b = _v(sb, "build")
	if b == null or not is_instance_valid(b):
		return
	var p = _v(b, "panel")
	if not _up(p):
		return
	var panel: = p as Control
	_add(out, panel, "build", null, 0)
	var sw = _v(panel, "_switch_rect")
	if sw is Rect2 and (sw as Rect2).size.x > 0.0:
		_add(out, panel, "build_instant", sw)
	var cards = _v(panel, "_cards")
	if cards is Array:
		for c in (cards as Array):
			if not _up(c):
				continue
			var t: = int(_v(c, "tool"))
			var e: Array = (W["build_card"] as Array).duplicate()
			e[0] = CommandLayer.name_of(t)
			e[1] = _unit_line(t)
			_add(out, c as Control, "build_card", null, 1, "", e)



static func _unit_line(tool: int) -> String:
	var names: Array = CommandLayer.Tool.keys()
	if tool < 0 or tool >= names.size():
		return "One of this army's units."
	var line: = String(UiGuideWords.TOOL.get(String(names[tool]), ""))

	if line == "":
		line = String(UiGuideWords.TOOL.get(CommandLayer.name_of(tool), ""))
	return line if line != "" else "One of this army's units."



static func _bar(sb, out: Array) -> void :
	var b = _v(sb, "_bar")
	if not _up(b):
		return
	var bar: = b as Control
	_add(out, bar, "bar", null, 0)
	var spans = _v(bar, "_spans")
	var game = _v(sb, "game")
	var end_x: = 0.0
	if spans is Array:
		for t in (spans as Array).size():
			var s: Vector2 = (spans as Array)[t]
			var e: Array = (W["bar_side"] as Array).duplicate()
			e[0] = String(Game.TEAM_NAME[t % Game.TEAM_NAME.size()])
			_add(out, bar, "bar_side", Rect2(s.x - 8.0, 12.0, s.y + 16.0, 52.0), 1, "", e)
			end_x = s.x + s.y + 34.0
	var cfg = _v(game, "cfg")
	if cfg != null and spans is Array and (spans as Array).size() == 2 and sb.is_placed(0) and sb.is_placed(1):
		_add(out, bar, "bar_apart", Rect2(end_x, 12.0, 76.0, 52.0))
	for p: Array in [["_all", "bar_all"], ["_start", "bar_start"]]:
		var c = _v(bar, String(p[0]))
		if _up(c):
			_add(out, c as Control, String(p[1]), null, 1)
