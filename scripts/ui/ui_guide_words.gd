class_name UiGuideWords
extends RefCounted
















const W: = {

	"tutorial": ["TUTORIAL", "Point at anything lit to see what it is and what it does. The game carries on while you look.", 
		[["CLICK", "leaves the tutorial"], ["ESC", "leaves it too"]], ""], 
	"controls": ["CONTROLS", "Everything you can do that has no button of its own.", [], ""], 
	"tips": ["TIPS", "The key for a button, shown beside it while you point at it. Lit while they are on.", 
		[["CLICK", "turns them off, or on again"]], ""], 
	"menu": ["MENU", "Pauses the match. Resume, forfeit, quit to the main menu, and every setting.", 
		[["CLICK", "opens it"], ["ESC", "opens it too"]], ""], 
	"fps": ["FRAME RATE", "How many frames a second you are getting, and which build you are playing. SHOW FPS in the settings turns it on and off.", 
		[["F3", "the full readout"]], ""], 


	"tuck": ["HIDE PANEL", "Slides {panel} off the screen for a clear view of the battle, and brings it back.", 
		[["CLICK", "hides it or brings it back"], ["\\", "the same"]], ""], 
	"stock": ["YOUR STOCK", "What you have to spend: supply, men and the capture points.", [], ""], 
	"supply": ["SUPPLY", "Your money for bases, buildings, men and vehicles. Lorries bring it in, and every town you hold adds {town}% to each load.", 
		[["CLICK", "how supply works"], ["?", "the same"]], 
		"Amber or red under it: a base of yours is not being supplied yet."], 
	"men": ["MEN", "Your manpower. Every man you buy takes one, a vehicle its crew. It fills back up by itself, faster for each capture point you hold.", 
		[], "The line under it is how full it is."], 
	"points": ["CAPTURE POINTS", "A, B and C on the map. Stand men on one with none of the enemy there to take it. Each one you hold adds {pts} men a minute.", 
		[], ""], 
	"radar": ["RADAR", "The whole map from above: your men blue, theirs red where you can see them, the frame your view.", 
		[["CLICK", "moves the camera there"], ["DRAG", "slides the camera along"], ["DOUBLE-CLICK", "opens the big tactical map"]], 
		"{research}"], 
	"radar_field": ["RADAR", "The whole map from above, turned the way your view is. Your men are blue, theirs red where you can see them.", 
		[["CLICK", "moves the camera there"], ["DRAG", "slides the camera along"]], ""], 
	"radar_map": ["TACTICAL MAP", "The radar, as big as the screen.", 
		[["CLICK", "moves the camera there"], ["DRAG", "pans the map"], ["WHEEL", "zooms it"], ["DOUBLE-CLICK", "closes it"], ["ESC", "closes it"]], ""], 
	"radar_close": ["CLOSE", "Back to the small radar.", [["CLICK", "closes the tactical map"]], ""], 
	"tab_def": ["DEFENCES", "Trenches, wire, mines, nets, guns and the other works your men dig and build.", 
		[["CLICK", "shows their cards"]], ""], 
	"tab_base": ["BASE", "Your forward base, and the buildings that go up round it.", 
		[["CLICK", "shows their cards"]], ""], 
	"tab_inf": ["INFANTRY", "Men, trained at your barracks.", [["CLICK", "shows their cards"]], ""], 
	"tab_armor": ["ARMOUR", "Vehicles and aircraft, from your factory and your helipad.", 
		[["CLICK", "shows their cards"]], ""], 
	"card_unit": ["", "", 
		[["CLICK", "trains one, again to line up more"], ["RIGHT-CLICK", "takes one off the line"]], 
		"Top left is its price in supply and the men it takes. A ring is one training, x3 is three waiting. Greyed out, the reason shows under the pointer."], 
	"card_build": ["", "", 
		[["CLICK", "takes it in hand"], ["CLICK THE GROUND", "puts it there"], ["RIGHT-CLICK", "puts it back"]], 
		"Top left is its price. Your men build it: have them selected when you place it. Greyed out, the reason shows under the pointer."], 
	"card_works": ["", "", 
		[["CLICK", "takes it in hand"], ["CLICK OR DRAG", "lays it on the ground"], ["RIGHT-CLICK", "puts it back"]], 
		"Top left is its price. Greyed out, the reason shows under the pointer."], 


	"squad_tile": ["SQUAD", "One of your squads, a stroke a man: white on his feet, amber pinned, a red outline down. The gold strokes are how well they hold together.", 
		[["CLICK", "selects the squad"], ["SHIFT+CLICK", "adds it to the ones you have"], ["DOUBLE-CLICK", "takes the camera there"], ["{n}", "selects it, twice jumps there"]], ""], 
	"unit_mark": ["UNIT", "One of your squads or vehicles, shown by what it is. The same mark stands over it in the battle. The number at its foot is how many are in it and the line is how whole it is. The light in its corner is amber in a fight and red with a man down.", 
		[["CLICK", "selects it"], ["SHIFT+CLICK", "adds it to what you have"], ["CLICK AGAIN", "takes the camera there"], ["{n}", "selects it, twice jumps there"], ["CTRL+1-9", "puts what you have selected on that number"]], ""], 
	"create_squad": ["CREATE SQUAD", "Makes a squad of the men you have selected. A squad moves in formation, and works better the longer its men stay together.", 
		[["CLICK", "makes it"], ["SHIFT+S", "the same"]], ""], 
	"army_card": ["", "One of your sections or vehicles: how many are standing, red while they are under fire, a mark while one of them is down.", 
		[["CLICK", "selects it and takes the camera there"], ["SHIFT+CLICK", "adds it without moving the camera"]], ""], 


	"man_card": ["UNIT CARD", "The man you have selected: his rank and how far up the ladder he is, what he has done, his ammunition and what he is doing now.", 
		[], ""], 
	"watch": ["WATCH", "The camera follows him and keeps your view as it is.", 
		[["CLICK", "follows him, or lets go"], ["PAN OR DRAG", "lets go too"]], ""], 
	"stats": ["STATS", "His figures, beside the card: where his rounds land, his body, his nerve, and what each rank gives him.", 
		[["CLICK", "opens them, or closes them"]], ""], 
	"atgm": ["", "The missile team's launcher: set up to fire, or packed up to move.", 
		[["CLICK", "sets it up or packs it up"], ["RIGHT-DRAG", "the ground, a trench or a roof: they set it up there, facing the way you dragged"]], ""], 
	"ammo_auto": ["AUTO RE-ARM", "On, they fetch ammunition by themselves when they run low. Off, they hold until there is nothing left to fire.", 
		[["CLICK", "turns it on or off"]], ""], 
	"ammo_save": ["PRESERVE AMMO", "On, they fire a round or two at a time and only at what is worth it. Off, they fire as normal.", 
		[["CLICK", "turns it on or off"]], ""], 
	"roster": ["SELECTED", "Everyone you have selected, highest rank first.", 
		[["CLICK", "one of them selects him alone"]], ""], 
	"men_tab": ["MEN", "The roll of every man you have: each squad with its leader first, the crews in the vehicles, the men walking home, and the fallen.", 
		[["CLICK", "opens or closes the roll"]], ""], 
	"roll": ["THE ROLL", "Every man you have, squad by squad, the fallen at the end.", 
		[["CLICK", "a man selects him and looks at him"]], ""], 
	"roll_close": ["CLOSE", "Puts the roll away.", [["CLICK", "closes it"]], ""], 
	"squad_card": ["SQUAD CARD", "The squad you have selected: what it is doing, how many are standing, how well it holds together, and its ammunition.", 
		[], ""], 
	"squad_shape": ["FORMATION", "How the squad walks. AUTO picks a shape for the ground, or you pick one.", 
		[["CLICK", "a shape to march in it"]], ""], 
	"squad_men": ["ITS MEN", "The squad's men, the leader first.", 
		[["CLICK", "a man selects him alone"], ["LEAD", "on the right of a row makes him leader"]], ""], 
	"squad_team": ["FIRE TEAM", "One of the squad's two teams.", [["CLICK", "selects that team alone"]], ""], 
	"squad_hulls": ["ITS VEHICLES", "The squad's vehicles and how much of each is left.", 
		[["CLICK", "one selects it"]], ""], 
	"standing": ["MOVE ORDER", "What a plain right-click on the ground does for this squad. MOVE gets there. ATTACK MOVE fights its way there and takes it. SECURE AREA clears the ground round the click and holds it.{ambush} DIRECT puts every man under your direct control.", 
		[["CLICK", "steps to the next one"]], ""], 
	"direct_strip": ["DIRECT CONTROL", "On, they are yours alone. A right-click sends each man to his ghost and nothing stops him on the way. There he stays until you say otherwise, shooting whoever comes and taking cover without leaving the spot. They do not go off for anything: no rescues, no ammunition runs.", 
		[["CLICK", "turns it on or off"], ["Z", "the same"]], ""], 
	"direct_smoke": ["SMOKE", "One man with a canister throws it exactly where you click. If it is too far, he runs up until he can reach it. The figure is how many they have between them.", 
		[["CLICK", "takes it in hand, then click the spot"], ["RIGHT-CLICK", "puts it down"], ["X", "the same"]], ""], 
	"direct_grenade": ["GRENADE", "One man with a grenade throws it exactly where you click. If it is too far, he runs up until he can reach it. The ring shows what it kills. Mind your own men.", 
		[["CLICK", "takes it in hand, then click the spot"], ["RIGHT-CLICK", "puts it down"], ["C", "the same"]], ""], 
	"direct_suppress": ["SUPPRESS", "They open fire on the ground you mark and keep firing until you stop them or their magazines run out. A man with no line or out of range moves up until he has one.", 
		[["CLICK", "takes it in hand"], ["CLICK AND DRAG", "the ground: marks how much of it"], ["WHEEL", "the same"], ["CLICK AGAIN", "while they fire: cease fire"], ["V", "the same"]], ""], 
	"direct_stance": ["STANCE", "How he carries himself. AUTO is his own judgement. STAND runs, CROUCH goes at the crouch walk, PRONE crawls all the way to his ghost, and the ghost shows it. It costs what it costs: lying down he may not see what he could see standing.", 
		[["CLICK", "every man selected"], ["TAB", "the same on the wheel"]], ""], 
	"direct_rule": ["FIRE", "FIRE FREE shoots whoever he sees. RETURN FIRE holds until they are fired on. HOLD FIRE holds whatever happens, until you say: an ambush anywhere. A place or a man you name yourself is fired on all the same.", 
		[["CLICK", "every man selected"], ["TAB", "the same on the wheel"]], ""], 
	"direct_breach": ["BREACH", "The doors and windows of the building under the cursor light up. At a door they stack, look in, a grenade first if they see anyone, then all in together. At a window one of them throws it through the real opening, and it can come back off the frame.", 
		[["CLICK", "takes it in hand, then click the opening"], ["RIGHT-CLICK", "puts it down"]], ""], 
	"direct_blow": ["BLOW THE WALL", "One man sets a charge on the wall under the cursor, the others stack beside it, and they come in through the hole while the enemy watches the door. From inside a house it takes them on to the next one.", 
		[["CLICK", "takes it in hand, then click the wall"], ["RIGHT-CLICK", "puts it down"]], ""], 
	"direct_bound": ["BOUND", "They split into two teams and leapfrog to where you press: one lays fire on the circle you drag out while the other runs, then they swap.", 
		[["CLICK", "takes it in hand"], ["CLICK AND DRAG", "where they end up, then where the fire goes"], ["WHEEL", "the size of the circle"]], ""], 
	"direct_get_him": ["GET HIM", "The nearest man goes for the casualty you click, through anything, drags him back to where he came from and goes back on his spot.", 
		[["CLICK", "takes it in hand, then click the man down"], ["RIGHT-CLICK", "on a man down does the same"]], ""], 
	"direct_field": ["FIELD OF FIRE", "Each man watches the arc to the circle you mark before anything else, from wherever he stands. Two men apart cross on it: a kill zone.", 
		[["CLICK", "takes it in hand"], ["CLICK AND DRAG", "the ground: marks how much of it"], ["CLICK AGAIN", "once marked: clears it"]], ""], 
	"direct_lens": ["DEFILADE LENS", "The ground shaded by what the enemies your side has seen can see: blue is dead ground, warm is where he would be seen. Route lines warm with it. It only knows what your men know.", 
		[["CTRL", "hold to look"], ["CLICK", "leaves it on"]], ""], 
	"direct_go": ["GO CODE", "Click a letter, then give your orders to as many squads as you want: nobody moves. Click it to stop writing. Click it again and it all happens at the same moment.", 
		[["CLICK", "writes, stops, goes"], ["RIGHT-CLICK", "clears it"], ["G", "the first one ready, goes"]], ""], 

	"orders_strip": ["ORDERS", "What the men or the vehicle you have selected can be told. What is so now is gold.", [], ""], 
	"squad_deck": ["SQUAD CARD", "The squad you have selected: every man by fire team, the squad's ammunition, and what it can be told. What is so now is gold.", 
		[], ""], 
	"deck_men": ["ITS MEN", "Every man of the squad by fire team: how hurt he is, how much ammunition he has left, and what he carries.", 
		[["CLICK", "a man selects him alone"], ["RIGHT-CLICK", "makes him the leader"]], "Point at one for his name and what he is doing."], 
	"foot_bar": ["THROWS AND ASSAULT", "What the men or the vehicle you have selected can throw or fire, and how many are left. Under them, how a squad attacks.", 
		[], ""], 
	"assault_plays": ["ASSAULT", "How this squad goes in when it attacks. AUTO leaves it to the squad's leader, who picks for the ground and the enemy. Gold is your pick. While they assault, the one they are on is lit and named, and you can change it.", 
		[["CLICK", "a drawing picks it"]], "Point at a drawing for its name."], 
	"pips_men": ["ITS MEN", "Every man of the squad by fire team: his rank and his weapon, and under them how hurt he is and how much ammunition he has left.", 
		[["CLICK", "a man selects him alone"], ["RIGHT-CLICK", "makes him the leader"]], "Point at one for his name and what he is doing."], 
	"orders_stance": ["STANCE", "How they carry themselves. AUTO is their own judgement. CROUCH goes at the crouch walk. PRONE crawls all the way there. Off AUTO they are yours: they go exactly where you click and stay there.", 
		[["CLICK", "every man selected"], ["Z", "steps through them"]], "Back on AUTO and FIRE FREE they think for themselves again."], 
	"orders_fire": ["FIRE", "FIRE FREE shoots whoever they see. HOLD FIRE holds whatever happens, until you say: they call out the enemy they see and do not shoot. A rocket or a grenade you order yourself still goes.", 
		[["CLICK", "every man selected"], ["V", "flips it"]], "A squad holding its fire is marked HOLD FIRE on the field."], 
	"orders_smoke": ["SMOKE", "One man throws a canister exactly where you click. If it is too far, he runs up until he can reach it. The rest carry on as they were. The figure is how many they have between them.", 
		[["CLICK", "takes it in hand, then click the spot"], ["RIGHT-CLICK", "puts it down"], ["X", "the same"]], ""], 
	"orders_grenade": ["GRENADE", "One man throws a grenade exactly where you click. If it is too far, he runs up until he can reach it. The ring shows what it kills. Mind your own men.", 
		[["CLICK", "takes it in hand, then click the spot"], ["RIGHT-CLICK", "puts it down"], ["C", "the same"]], ""], 
	"orders_rocket": ["ROCKET", "The nearest man with a launcher fires one rocket at the exact point you click, on HOLD FIRE too. It stays in hand for the next one. The figure is the rockets they have left.", 
		[["CLICK", "takes it in hand, then click the target"], ["RIGHT-CLICK", "puts it down"], ["G", "the same"]], ""], 
	"orders_breach": ["CLEAR BUILDING", "The doors and windows of the building under the cursor light up. At a door they stack, look in, a grenade first if they see anyone, then all in together. At a window one of them throws it through.", 
		[["CLICK", "takes it in hand, then click the opening"], ["RIGHT-CLICK", "puts it down"]], ""], 
	"orders_blow": ["BLOW WALL", "One man sets a charge on the wall under the cursor, the others stack beside it, and they come in through the hole while the enemy watches the door. From inside a house it takes them on to the next one.", 
		[["CLICK", "takes it in hand, then click the wall"], ["RIGHT-CLICK", "puts it down"]], ""], 
	"orders_secure": ["SECURE", "They clear the ground round the point you click, and hold it.", 
		[["CLICK", "takes it in hand, then click the ground"], ["RIGHT-DRAG", "there: how much ground"], ["WHEEL", "the same"], ["ESC", "puts it down"]], ""], 
	"orders_bound": ["BOUND", "They split into two teams and leapfrog to where you press: one lays fire on the circle you drag out while the other runs, then they swap.", 
		[["CLICK", "takes it in hand"], ["CLICK AND DRAG", "where they end up, then where the fire goes"], ["WHEEL", "the size of the circle"]], ""], 
	"orders_unit": ["THEIR OWN ORDER", "What only this kind of team does: a missile team sets up or packs up, a recon pair goes quiet, opens fire or raises its scope, a crew leaves its gun.", 
		[["CLICK", "does it where they stand"]], ""], 
	"orders_mount_top": ["MOUNT ON TOP", "Rebel rocket and MANPADS men ride on top of any vehicle of theirs. They walk to it and climb on, fire from it, and take rockets off its rack when they run short. GET OFF brings them down beside it.", 
		[["CLICK", "takes it in hand"], ["CLICK A VEHICLE", "sends them up onto it"]], ""], 
	"orders_pop": ["POP SMOKE", "The vehicle fires its smoke launchers: a wall of smoke the way its gun points. The figure is the salvos left.", 
		[["CLICK", "fires one"]], ""], 
	"orders_shell": ["SHELL", "Its gun on the exact point you click, a window or the ground, round after round until CEASE FIRE.", 
		[["CLICK", "takes it in hand, then click the target"], ["CLICK AGAIN", "while it fires: cease fire"]], ""], 
	"standing_new": ["MOVE ORDER", "What a plain right-click on the ground does for this squad. MOVE gets there. ATTACK MOVE fights its way there and takes it.", 
		[["CLICK", "the other one"]], "Hold the right button and drag to place every man yourself."], 
	"ride": ["", "Men of this squad are riding in a vehicle, or standing beside one with room for them.", 
		[["CLICK", "everybody out, or everybody in"]], "With men selected, a right-click on any vehicle of yours puts them in it."], 
	"hull_out": ["DISMOUNT", "The men riding in this vehicle, and how many.", [["CLICK", "everybody out, beside it"]], ""], 
	"disband": ["DISBAND", "Breaks the squad up. Its men stay where they are, as single men.", 
		[["CLICK", "breaks it up"], ["DELETE", "the same"]], ""], 
	"hull_card": ["VEHICLE CARD", "The vehicle you have selected: its gunner's rank, what it has destroyed, where it is hurt, its guns and rounds, and its crew.", 
		[], ""], 
	"stats_sheet": ["STATS", "Every figure the game uses for him, read off the game itself. Gold is what his rank has earned.", 
		[], ""], 
	"stats_close": ["CLOSE", "Back to the card.", [["CLICK", "closes the figures"]], ""], 
	"strike_chip": ["AIR STRIKE", "An air strike, ready to call in.", 
		[["CLICK", "takes it in hand: click where the first bombs fall, then which way it flies"], ["P", "the same"]], ""], 
	"nuke_chip": ["NUKE", "The tactical nuke, ready to call in. Dimmed while one is on its way.", 
		[["CLICK", "takes it in hand, then pick where it falls"]], ""], 


	"town": ["TOWNS", "Who holds the town, and what holding it is worth: {town}% more on every load your lorries bring. A clock shows while it is changing hands.", 
		[], ""], 
	"nuke": ["NUCLEAR LAUNCH", "A silo's countdown, on every player's screen. At zero the missile flies. Destroy the silo before then to stop it.", 
		[["CLICK", "yours: picks where it lands. Theirs: shows you the silo"]], ""], 
	"survival": ["THE WAVES", "The next wave, where it comes from and how long until it does. In a wave, how many of them are left and how many of yours.", 
		[["SEND NOW", "calls the next wave in early"], ["CLICK", "in a wave, takes the camera to where it came in"]], ""], 
	"help": ["HOW SUPPLY WORKS", "How the money works: supply, lorries, towns, manpower, bases and ammunition.", 
		[["CLICK", "closes it"], ["ESC", "closes it too"]], ""], 
	"fob_menu": ["YOUR BASE", "One of your bases: its supply line, its ammunition and its lorries.", 
		[["RIGHT-CLICK", "puts this away"], ["ESC", "puts it away too"]], ""], 
	"buy_lorry": ["SUPPLY LORRY", "One more lorry on this base's road, so one more load each trip. Lorries can be shot on the road.", 
		[["CLICK", "buys one"]], ""], 
	"buy_ammo": ["AMMO TRUCK", "A truck that drives ammunition out to your men and your guns.", 
		[["CLICK", "buys one"]], ""], 
	"site_menu": ["GOING UP", "A building of yours still going up, and how far it has got.", 
		[["RIGHT-CLICK", "puts this away"]], ""], 
	"site_cancel": ["CANCEL", "Calls the building off. The supply it cost comes back.", 
		[["CLICK", "calls it off"]], ""], 
	"floor_tab": ["FLOORS", "Which storey of the building you are looking into. The brightest is the one with the most of your men.", 
		[["CLICK", "shows that storey"], ["ALT + WHEEL", "steps through the floors"]], ""], 


	"floor_tab_lit": ["FLOORS", "Which storey of the building you are looking into. Your colour is your men on that floor, the enemy's is theirs, and the brighter the more of them. The numbers come up when your men are inside or you click the building.", 
		[["CLICK", "shows that storey"], ["ALT + WHEEL", "steps through the floors"]], "Enemies you have not spotted do not show."], 


	"floor_menu": ["FLOORS", "Which storey of the building you are looking into. Your colour is your men on that floor, the enemy's is theirs, and the brighter the more of them. Zoom in and click the building to bring its floors up, one building at a time.", 
		[["CLICK", "shows that storey"], ["ALT + WHEEL", "steps through the floors"]], "Enemies you have not spotted do not show."], 
	"floor_roof": ["ROOF", "Takes the roof off this house, or puts it back on. Zoom in and click a house to bring it up.", 
		[["CLICK", "roof off, or back on"]], ""], 


	"floor_menu_far": ["FLOORS", "Which storey of the building you are looking into. Your colour is your men on that floor, the enemy's is theirs, and the brighter the more of them. Click a building to bring its floors up, one building at a time.", 
		[["CLICK", "shows that storey"], ["ALT + WHEEL", "steps through the floors"]], "Enemies you have not spotted do not show."], 
	"floor_roof_far": ["ROOF", "Takes the roof off this house, or puts it back on. Click a house to bring it up.", 
		[["CLICK", "roof off, or back on"]], ""], 
	"level_tab": ["TUNNELS", "The way down: where a hatch leads, and how your men are getting through it.", 
		[["CLICK", "looks below, or back up"], ["SEND DOWN", "sends the men you have selected down"], ["BRING UP", "brings them up"]], ""], 
	"chat": ["CHAT", "Messages between the players.", 
		[["ENTER", "opens it, and sends"], ["ESC", "closes it"]], ""], 

	"radio": ["RADIO", "The radio your men talk on. You hear the net it is tuned to, and whoever is talking shows beside it with what he says.", 
		[["CLICK", "tunes the next net: AUTO, SQUAD, SQUADS, COMMAND"]], 
		"AUTO follows what you have selected. SQUAD is one squad's net, SQUADS all of yours, COMMAND the officers above them."], 
	"drone": ["DRONE PANEL", "Where your operator sends his drones: you pick the ground, and how much of it.", 
		[["CLICK", "the map to pick the ground"], ["ESC", "closes it"]], ""], 
	"build_ring": ["BUILD WHEEL", "Everything you can build, as a wheel under the pointer.", 
		[["CLICK", "a wedge takes it"], ["B", "opens or closes it"], ["RIGHT-CLICK", "closes it"]], ""], 
	"orders_menu": ["ORDERS", "How the men you have selected go about their next order.", 
		[["CLICK", "an order, then where"]], ""], 
	"ride_menu": ["RIDE OR COVER", "Get on the vehicle, or fight from behind it.", 
		[["CLICK", "one of the two"]], ""], 
	"fortify_menu": ["HOLD OR FORTIFY", "Go into the house and hold it, or fortify it with sandbags in every window for a small fee.", 
		[["CLICK", "one of the two"]], ""], 
	"arrivals": ["REINFORCEMENTS", "Units on their way into this sector: which side of it they come in by, and how long until they arrive.", 
		[], ""], 


	"cmp_bar": ["THE WAR", "The hour and the day, the weather, the war's speed, and what you have: supply, men, the next train and your army's morale.", 
		[], ""], 
	"cmp_pace": ["SPEED", "How fast the war runs. The battles themselves are fought at 1x: faster than that, they are fought on paper.", 
		[["CLICK", "a speed, or the pause"]], ""], 
	"cmp_supply": ["SUPPLY", "What you have to spend. Under the pointer, what comes in an hour.", 
		[["CLICK", "where it all comes from"]], ""], 
	"cmp_train": ["TRAIN", "The next train into your railhead: the ring fills as it comes, and under the pointer, what it brings. LINE CUT in amber means the railway is cut.", 
		[["CLICK", "looks at the railhead"]], ""], 
	"cmp_morale": ["MORALE", "Your army's will to fight, amber when it is low. Under the pointer, what last moved it.", 
		[["CLICK", "the war diary, with both sides' morale"]], ""], 
	"cmp_view_supply": ["SUPPLY VIEW", "The railway, your depots and bases, and the roads that feed them.", 
		[["CLICK", "shows it, or hides it"]], ""], 
	"cmp_diary": ["WAR DIARY", "The day's events, newest first, and what each side has lost.", 
		[["CLICK", "opens or closes it"]], ""], 
	"cmp_note": ["FIELD NOTE", "Pauses the game so you can write down what you see. It goes with your match report.", 
		[["CLICK", "opens it"], ["L", "the same, on the map or in a battle"]], ""], 
	"cmp_news": ["SLOW ON NEWS", "On, the war slows down by itself when something big happens. Off, it keeps the speed you chose.", 
		[["CLICK", "turns it on or off"]], ""], 
	"cmp_radio": ["RADIO", "The latest reports from the front, the newest at the foot. Blue is your own business, amber news, red a loss.", 
		[["CLICK", "a line takes the camera where it came from"]], ""], 
	"cmp_base": ["MAIN BASE", "What is training at your main base, and how long it has to go.", [], ""], 
	"cmp_base_row": ["IN TRAINING", "The units being trained, each with the time it has left.", 
		[["RIGHT-CLICK", "one takes it off and pays it back"]], ""], 
	"cmp_base_train": ["TRAIN", "Opens the drawer of everything your main base can train, with its price.", 
		[["CLICK", "opens or closes it"]], ""], 
	"cmp_base_wait": ["WAITING", "A unit bought and waiting at the main base. Pick some, then send them to a general's stretch of the front.", 
		[["CLICK", "picks it, or lets it go"]], ""], 
	"cmp_base_all": ["ALL", "Picks every unit waiting.", [["CLICK", "picks them"]], ""], 
	"cmp_base_area": ["SEND OUT", "Sends the units you picked to this stretch of the front.", 
		[["CLICK", "sends them"]], ""], 
	"cmp_drawer": ["TRAIN", "Everything your main base can train, each with its price.", 
		[["CLICK", "a card puts one on the book"]], ""], 
	"cmp_opening": ["THE OPENING", "Before the war starts: put your supporting bases down with the FOB tool, then begin.", 
		[], ""], 
	"cmp_begin": ["BEGIN", "Starts the war.", [["CLICK", "begins"]], ""], 
	"cmp_staff_tab": ["STAFF", "Your generals, and which stretch of the front each commands.", 
		[["CLICK", "opens or closes the roll"]], ""], 
	"cmp_staff_roll": ["THE STAFF", "A line for each general: his rank, his stretch of the front and what it is doing. At its head, the supreme command's switch: hand him the front and he commands your generals for you. Under it FULL CONTROL, and FIRE AT WILL: off, your guns fire only the fire missions you give them; the supreme command turns it on while he has the front.", 
		[["CLICK", "a general opens his card"]], ""], 
	"cmp_staff_card": ["GENERAL'S CARD", "One of your generals: his rank and record, a picture of his stretch of the front, and his orders as chips.", 
		[["CLICK", "a chip changes that order"]], ""], 
	"cmp_diary_panel": ["WAR DIARY", "Each side's dead, wounded and taken, both sides' will to fight, the day's events and the fallen by name.", 
		[["CLICK", "an entry takes the camera there"], ["WHEEL", "scrolls it"]], ""], 
	"cmp_supply_card": ["SUPPLY CARD", "Where your supply comes from, an hour at a time: the railhead, the cities, towns and fields you hold with a road home, and what is cut off.", 
		[["CLICK", "a place takes the camera there"]], ""], 
	"cmp_unit_card": ["UNIT CARD", "The unit you have selected on the map: its men, its vehicles, its ammunition and what it is doing.", 
		[["CLICK", "a man or a vehicle opens his own card"]], ""], 
	"unknown": ["", "", [], ""], 
}




const TOOL: = {
	"TRENCH": "A trench, dug along the line you draw by your men or your digger: cover to fight from and to move along.", 
	"DIGGER": "Puts your buildings up faster than men do and digs trenches far quicker. Paint a line with it held, or right-click a site to send it.", 

	"EXCAVATOR": "Puts your buildings up faster than men do and digs trenches far quicker. Paint a line with it held, or right-click a site to send it.", 
	"WIRE": "Barbed wire along the line you draw. Men on foot have to go round it.", 
	"MINE": "A minefield, laid where you put it.", 
	"IED": "A bomb dressed as rubbish, with a trip wire. It goes off when the enemy crosses the wire, when it is shot, or when you DETONATE it.", 
	"NETTING": "A camouflage net. It keeps drones off what is under it.", 
	"TANKPIT": "A pit for one tank, carrier or artillery piece to fight from behind earth and under a net. Men dig it; a digger is far quicker.", 
	"FOB": "Your forward base. It gets its own supply lorry and road, stocks ammunition, and your other buildings go up on the green ground round it.", 
	"BARRACKS": "Trains your infantry.", 
	"FACTORY": "Builds your vehicles.", 
	"RESEARCH": "Puts your radar live, and opens the helipad, the silo and the air strike.", 
	"RIFLEMAN": "A rifleman, the backbone of every squad.", 
	"GUNNER": "A machine gunner. Pins the enemy down so the others can move.", 
	"MEDIC": "Patches up the wounded, and gets men who are down back on their feet.", 
	"MARKSMAN": "Picks men off at long range.", 
	"DRONE": "A drone operator. Double-click or right-click him to send his drones at a patch of ground.", 
	"APC": "Unarmed. Takes your wounded back to the medic tent, your prisoners to the pen and ammunition up to the line; your men draw rounds from the back of it. Carries a squad too.", 
	"TANK": "A main battle tank.", 
	"GRAD": "Rocket artillery: a salvo over a wide area, from far away.", 
	"TOS": "Thermobaric rockets at short range. Right-click it, click a place for each rocket, then press FIRE. Loaded, it goes up with everything round it.", 
	"TECHNICAL": "A pickup with a heavy machine gun. Fast, and lightly armoured.", 
	"KOZAK": "An armoured truck with a heavy machine gun. Carries eight men and four crates of ammunition, and takes more than one rocket.", 
	"MAXXPRO": "A mine-resistant truck with a heavy machine gun. Carries seven men and four crates of ammunition, and takes three rockets from the front.", 
	"ARTILLERY": "The M119 howitzer on its truck. Right-click it to put it down -- its two men lay it by hand -- then again to draw it a target area.", 
	"TRUCK": "One more lorry on a base's road, so more supply.", 
	"CWALL": "A concrete wall, cover that takes a beating.", 
	"MORTAR": "A mortar team: fire over walls and into trenches.", 
	"HELIPAD": "Where your helicopters are bought, and where they land to re-arm.", 
	"HIND": "A gunship: rockets and a gun, and room for a squad.", 
	"TANKTRAP": "Tank traps along the line you draw. Vehicles cannot cross them.", 
	"HMG": "A heavy machine gun on a mount, manned by whoever you send to it.", 
	"TOWER": "A stone watchtower with a sandbagged top, held by the men you send up it.", 
	"ROCKET": "An RPG gunner: rockets for vehicles, guns and houses.", 
	"MEDIC_TENT": "Its medics carry your wounded in and send them back out on their feet.", 
	"MEDEVAC": "Carries the wounded to your medic tent.", 
	"AMMO_TRUCK": "Drives ammunition out to your men and your guns.", 
	"ENGINEER": "Repairs your buildings and vehicles.", 
	"SHAFT": "A hatch with a ladder: the way down into your tunnels.", 
	"TUNNEL": "A tunnel, dug by your men under the map.", 
	"LEOPARD": "A main battle tank.", 
	"BMP": "An infantry fighting vehicle: a cannon, a big gun that fires a missile too, and room for a squad.", 
	"STRYKER": "An armoured carrier: ten men in and out of a rear ramp, and a remote .50 cal aimed from inside.", 
	"BTR": "An armoured carrier: ten men in and out of its side doors, and a 14.5 mm machine gun in a turret.", 
	"BRADLEY": "An infantry fighting vehicle: a cannon, a missile, and room for a squad.", 
	"RADAR": "A radar truck. It drives in, sets up, and puts your radar live.", 
	"DUMP": "A supply dump, a small store close to the fighting.", 
	"CHARGE": "A demolition charge.", 
	"TRAP_PUNJI": "A trap for the tunnels.", 
	"TRAP_WIRE": "A trap for the tunnels.", 
	"TRAP_LOG": "A trap for the tunnels.", 
	"TRAP_DEADFALL": "A trap for the tunnels.", 
	"AID_POST": "An aid post in the tunnels: the medic tent's work, underground.", 
	"QUARTERS": "A barracks in the tunnels, where your men come in underground.", 
	"AIRSTRIKE": "An air strike: click where the first bombs fall, then which way it flies.", 
	"T90": "A main battle tank.", 
	"T72": "A main battle tank, called in by your radar truck.", 
	"SAM": "Air defence. Shoots down helicopters and bombers.", 
	"MANPADS": "A missile on a man's shoulder, against helicopters.", 
	"DOCKS": "Docks on the river, where the bridge tank is built.", 
	"BRIDGE_TANK": "Lays a bridge over water for your men and vehicles.", 
	"BLACKHAWK": "A transport helicopter that carries a squad.", 
	"BUNKER": "A roofed firing position over a trench.", 
	"NUKE": "The nuclear strike. It counts down where every player can see it.", 
	"SILO": "A missile silo. It builds the nuke and launches it after a countdown every player sees.", 
	"ATGM": "Two men and an anti-tank missile. Set it up, and it kills armour far away.", 
	"RECON": "A sniper and his spotter in ghillie suits. Hide them, then look through his thermal scope.", 
	"DEFENCES": "A whole defence line in one stroke: trenches, wire, guns, traps and mines along the line you draw.", 
	"SANDBAGS": "Sandbags with loopholes, built along the line you draw.", 

	"MECH": "An armoured carrier with a full squad of fourteen inside, bought as one.", 
	"JEEP": "An open four-by-four, the quickest thing on the ground. No gun of its own: the men riding in it shoot from it.", 

	"UGV": "A land drone with two bombs strapped on its back and nobody aboard. Drive it up to them and press DETONATE.", 
	"BM13": "The rebels' rocket truck: fewer rockets than a Grad, a quicker reload, not as far and not as accurate.", 
	"SCUD": "A ballistic missile launcher. It takes a while to set up, then puts one missile on a place far away.", 
	"SQ_RIFLES": "A whole rifle squad, trained as one: riflemen, two machine gunners, an RPG gunner, a medic, a marksman and an ammunition carrier.", 
	"SQ_MG": "Two machine guns, their ammunition carriers and a rifleman: the team that pins the enemy down.", 
	"SQ_AT": "Two RPG gunners and a rifleman to guard them: the answer to a tank up close.", 
	"SQ_RECON": "A marksman, a drone operator and two riflemen: eyes out ahead of everyone else.", 
	"SQ_SAPPERS": "Four engineers who repair your buildings and vehicles, with two riflemen to guard them.", 
	"SQ_MANPADS": "Shoulder-fired missiles against helicopters, with a rifleman to guard them.", 
	"SQ_MORTARS": "Two mortars and their ammunition carriers: fire over walls and into trenches.", 
	"SQ_SNIPERS": "A sniper and his spotter in ghillie suits. Hide them, then look through his thermal scope.", 

	"SQ_ATGM": "An anti-tank missile team, the Spike and its two men, with a rifleman to guard them. Set it up and it kills tanks from far off.", 
	"SQ_SF": "A special forces team: five men at the top rank, a team leader, a machine gunner, a sniper, an RPG gunner and a drone operator. They come down by parachute where you click.", 
	"SQ_SUPPORT": "Three men with carbines, cheap and easily shaken, with little ammunition and no launcher. They build defences, and tunnels, a tenth quicker than other men.", 
}




static func entry(spot: Dictionary, fills: Dictionary) -> Dictionary:
	var key: = String(spot.get("key", "unknown"))


	var e: Array = spot["entry"] if spot.get("entry") is Array else W.get(key, W["unknown"])
	var title: = String(spot.get("title", "")) if String(spot.get("title", "")) != "" else String(e[0])
	var say: = String(e[1])
	if spot.has("tool"):
		var names: Array = CommandLayer.Tool.keys()
		var t: = int(spot["tool"])
		if t >= 0 and t < names.size():
			say = String(TOOL.get(String(names[t]), ""))
	if spot.has("say"):
		say = String(spot["say"])
	var rows: Array = []
	for r: Array in (e[2] as Array):
		rows.append([_fill(String(r[0]), fills), _fill(String(r[1]), fills)])
	return {"title": _fill(title, fills), "say": _fill(say, fills), "rows": rows, 
		"note": _fill(String(e[3]), fills)}


static func _fill(s: String, fills: Dictionary) -> String:
	if not s.contains("{"):
		return s
	for k: String in fills:
		s = s.replace("{" + k + "}", String(fills[k]))
	return s






static func controls(game: Node, command: Node, on_map: bool) -> Array:
	var locked: = game != null and bool(game.get("locked"))
	var rts: = game != null and game.get("supply") != null
	var campaign: = game != null and game.get("campaign") != null
	var squads: = command != null and CommandLayer.squads_on
	var net: = Net.is_host() or Net.is_client()
	if on_map:
		var map_cam: = ["THE CAMERA", [
			["W A S D", "moves the map, so do the arrows"], 
			["WHEEL", "zooms; close in, the map gives way to the battle"], 
		]]
		var mkeys: Array = [
			["1-9", "selects a group, twice looks at it"], 
			["CTRL+1-9", "makes what you have selected that group"], 
			["BACKSPACE", "hands what you have selected back to your generals"], 
			["X", "splits a vehicle off a unit of them"], 
			["DELETE", "cancels the base site selected"], 
			["L", "a field note for your match report"], 
			["ESC", "lets go of what you have selected"], 
		]
		var mk: Array = [
			["CLICK", "a unit or a base site selects it"], 
			["SHIFT+CLICK", "adds a unit, or takes it out"], 
			["DRAG", "selects every unit in the box"], 
			["RIGHT-CLICK", "the map: what you have selected goes there. An enemy: it attacks"], 
			["RIGHT-CLICK", "with a base site selected: moves it there"], 
			["DOUBLE-CLICK", "the ground: down into that sector's battle"], 
			["RIGHT-CLICK", "a plan of yours, nothing selected: rubs it out"], 
			["ALT+DRAG", "a line for your generals to hold, with FULL CONTROL off"], 
			["CTRL+DRAG", "an attack for them to make, with FULL CONTROL off"], 
		]
		return [map_cam, ["KEYS", mkeys], ["THE MAP", mk]]
	var cam: = ["THE CAMERA", [
		["W A S D", "moves the camera, so do the arrows"], 
		["WHEEL", "zooms in and out, so does a pinch"], 
		["Q   E", "turns the view"], 
		["MIDDLE-DRAG", "grabs the map, so does SHIFT+DRAG"], 
	]]
	var sel: Array = [
		["CLICK", "a man or a vehicle selects it"], 
		["DRAG", "selects everyone in the box"], 
		["SHIFT+CLICK", "adds one, or takes him out"], 
		["DOUBLE-CLICK", "a man: his whole squad"], 
		["RIGHT-CLICK", "the ground: they move there. An enemy: they attack him"], 
		["RIGHT-DRAG", "with a missile team: they set the launcher up there, facing the way you dragged. In a trench and on a roof too"], 
		["ALT+RIGHT-CLICK", "adds a waypoint to the move"], 
		["RIGHT-CLICK", "one of the men you have selected: the orders"], 
		["RIGHT-CLICK", "a vehicle of yours, with men selected: ride or cover"], 
	]


	if CommandLayout.on:
		sel = [
			["CLICK", "a man or a vehicle selects it. Empty ground lets go of everyone"], 
			["DRAG", "selects everyone in the box"], 
			["SHIFT+CLICK", "adds one, or takes him out"], 
			["DOUBLE-CLICK", "a man: his whole squad"], 
			["RIGHT-CLICK", "the ground: they move there their own way. An enemy: they attack him"], 
			["RIGHT-DRAG", "the ground: the line your men take cover along. Drag further and they spread out. They stay until your next plain right-click"], 
			["RIGHT-DRAG", "with one man or a vehicle: it goes there and faces the way you dragged"], 
			["RIGHT-DRAG", "with a missile team: they set the launcher up there, facing the way you dragged. In a trench and on a roof too"], 
			["ALT+RIGHT-CLICK", "adds a waypoint to the move"], 
			["RIGHT-CLICK", "a vehicle of yours, with men selected: they get in, or on its deck"], 



			["SHIFT+RIGHT-CLICK", "a vehicle of yours, with men selected: take cover behind it, mend it or get in"], 
		]

	if command != null and command.has_method(&"squad_click") and command.squad_click()\
	and preload("res://scripts/ui/man_pick.gd").on:
		for row in sel:
			if String(row[0]) == "SHIFT+CLICK":
				row[1] = "a man: just him, not his squad. Do it again for more men, or on one you have to let him go"
	if rts:
		sel.append(["RIGHT-CLICK", "a house, with men selected: hold it or fortify it"])
		sel.append(["CLICK", "a base of yours: its panel, lorries and ammunition"])
		sel.append(["CLICK", "a building of yours going up: cancel it"])
	sel.append(["DOUBLE-CLICK", "an APC of yours: everyone out"])

	var keys: Array = [["B", "the build wheel"]]\
	if command == null or not command.has_method(&"ring_on_b") or command.ring_on_b() else []

	var sbx = game.get("sandbox") if game != null else null
	if sbx != null and is_instance_valid(sbx) and sbx.get("build") != null:
		keys = [["B", "the build panel, before the battle too"]]
	if SoldierBrain.DIRECT.on and CommandLayout.on:
		keys.append(["Z", "how the men selected carry themselves: auto, crouch, prone"])
		keys.append(["V", "hold fire, and fire free again"])
		keys.append(["X   C   G", "smoke, a grenade, a rocket: then click the spot"])
		keys.append(["CTRL", "hold for the defilade lens: the ground the enemy you have seen can see"])
	elif SoldierBrain.DIRECT.on:
		keys.append(["Z", "direct control for the men selected, on or off"])
		keys.append(["TAB", "the command wheel: hold, flick, let go, or a right-click on a man selected"])
		keys.append(["G", "the first go code with orders waiting"])
		keys.append(["CTRL", "hold for the defilade lens: the ground the enemy you have seen can see"])
		keys.append(["X   C   V", "under it: smoke, a grenade, suppress"])
	if command != null and command.get("_help_panel") != null:
		keys.append(["?", "how supply works"])
	keys.append(["\\", "hides the right-hand panel"])

	keys.append(["F4", "hides everything over your units, and brings it back"])
	if squads:
		keys.append(["SHIFT+S", "makes a squad of the men selected"])
		keys.append(["1-9", "selects a squad, twice jumps to it"])

		keys.append(["CTRL+1-9", "remembers what you have selected as that group"])
		keys.append(["DELETE", "breaks up the squad selected"])
	if command != null and bool(command.get("free_strikes")):
		keys.append(["P", "the air strike"])

	if TacticalPause.enabled:
		keys.append(["SPACE", "pauses the match for everyone" if net else "pauses; you can still give orders"])
	keys.append(["ESC", "the menu"])
	if locked and PlayLog.on:
		keys.append(["M", "marks a moment for your match report"])

		if ClipRecorder.enabled and ClipShare.enabled:
			keys.append(["R", "records a clip: R again stops it, and it goes to Defilade Clips"])
	if campaign:
		keys.append(["L", "a field note for your match report"])
	if net:
		keys.append(["ENTER", "chat with the other player"])
	keys.append(["F3", "the frame rate in full"])
	if not locked:
		keys.append(["F", "his own eyes, then over his shoulder"])
		if not TacticalPause.enabled:
			keys.append(["SPACE", "pauses"])
		keys.append(["TAB", "what a man is thinking"])
		keys.append(["I", "the score"])
		keys.append(["0", "everything over the units on or off, as F4, with no tenth squad"])
		keys.append(["F1   N   R", "the developer's panels"])
	return [cam, ["KEYS", keys], ["SELECT AND ORDER", sel]]
