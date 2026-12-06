class_name LoadingTips
extends Control

























const SELF_PATH: = "res://scripts/ui/loading_tips.gd"
const SAVE: = "user://loading_tips.cfg"
const DEMO_FRONT: = preload("res://scripts/core/demo_front.gd")


const ALL: = 0

const FULL: = 1


const TIPS: = [

	["Right click any vehicle with your troops and select cover, the vehicle and troops will then work together, the vehicle will slow down so the troops can walk behind it for cover, the troops will automatically shift their positions depending on where the enemy is.", ALL], 
	["A right click on the ground is a plain move, your guys go where you send them, shoot on the move and find their own cover when they get there.", ALL], 
	["Hold right click and drag a line, your guys will take cover along it exactly where you drew it, drag it longer and they spread out more.", ALL], 
	["Hold shift or alt and right click to add more points to a move, your men and vehicles will go through them in order.", ALL], 
	["Click one of your guys and you get his whole squad, hold shift and click one guy if you only want him, whatever you tell him next only he does and the rest of the squad carries on.", ALL], 
	["Select some men and press CREATE SQUAD or shift and S, they become one squad with a leader and move and fight together.", ALL], 
	["Press control and a number to save what you have selected, press the number to get them back and press it twice to jump the camera to them, on a Mac it is command.", ALL], 
	["Z steps your squad through AUTO, CROUCH and PRONE, V flips it between FIRE FREE and HOLD FIRE, a squad on hold fire still calls out CONTACT when it spots the enemy but does not shoot.", ALL], 
	["X throws smoke, C throws a grenade and G fires a rocket, pick one and click the spot, one of your guys does it and the rest of the squad carries on.", ALL], 
	["Use ROCKET and your RPG guy fires exactly where you click, even on hold fire, so you can put a rocket through a window or into a tank yourself.", ALL], 
	["Pick a formation on the ASSAULT row and your next order becomes an attack, on AUTO the squad picks the drill for you, a house assault when the enemy is in a building and a trench assault when he is in a trench, pick the default formation to go back to plain moves.", ALL], 
	["Press Q and E to turn the camera, you can look at the battle from all four sides.", ALL], 

	["Right click an enemy inside a building and your squad assaults it, they go to the door, stack up, throw a grenade in and go in the moment it goes off, then clear their way to his floor.", ALL], 
	["Nobody gives up inside a building, at its walls or in a doorway, the rooms get fought out.", ALL], 
	["Right click a house with your guys selected and pick GARRISON, they take the windows and hold it.", ALL], 
	["Click any building to bring up its floors from any zoom, click a floor number to see inside, or hold alt and turn the mouse wheel to step through the floors, on a Mac it is option.", ALL], 
	["Zoom in, click a house and use its roof button to take the roof off and see what is going on inside.", ALL], 
	["Right click the roof of a city block and your guys go up and take the low wall around the edge, every man gets his own spot.", ALL], 
	["Put the forward base card over a house, a church, a shop or a city building and it becomes a FOB, your men dig trenches into a basement under it and climb up through a hatch, the enemy still has to use the doors.", ALL], 

	["Your soldiers use real cover, any wall, car, wreck, trench, crater or pile of rubble, they look at the actual shape of what is around them.", ALL], 
	["Under fire your guys blind fire, they put the rifle up over the wall or the trench and spray instead of sticking their heads out, in trenches they mix it in with aimed fire and keep bursts going round the corners.", ALL], 
	["Squad leaders give real hand signals, halt, move up, on me, spread out, get down, and your guys give a thumbs up back when they get an order, all real motion capture.", ALL], 
	["Zoom in close and you will hear your guys shouting to each other, moving, covering, reloading, last mag, fire in the hole, with their callouts in speech bubbles over them.", ALL], 
	["Throw a grenade at the enemy and he might dive away from it, or pick it up and throw it straight back.", ALL], 
	["A guy with ammo left who is not badly hurt fights it out, men only give up when they are out of ammo, badly wounded or completely surrounded.", ALL], 
	["When an enemy gives up he walks to your nearest base with his hands up, when he gets there you get supplies for him and the base he came from shows on your map for a few seconds, his mates can still save him on the way by running a man or a vehicle up to him.", ALL], 
	["Every soldier has a name and a rank, the squad card shows each guy with his rank, weapon, health and ammo, and rank makes them steadier under fire.", ALL], 

	["A man hit badly goes down but is not dead yet, he calls for a medic and crawls to cover if he can, his mates put down covering fire, sometimes smoke, drag him back and patch him up.", ALL], 
	["If a guy gets hit running out for a wounded mate nobody else runs into that spot, someone throws a rope over the wounded man from cover and hauls him in.", ALL], 
	["Wounded guys bandage themselves, a guy hit in the arm drops to a knee and wraps his forearm, a guy hit in the leg kneels over it and wraps his thigh.", ALL], 
	["Guys shot in the leg really limp, the worse it is the slower they go, and when bullets fly they hobble away as fast as they can.", ALL], 
	["When a blast knocks a guy flat the nearest mate runs over, shakes him and pulls him up by the hand, and he is back in the fight a lot sooner than on his own.", ALL], 
	["Build a medic tent, click it and press TRAIN MEDEVAC, stretcher bearers will run out and carry your wounded back, select the tent and right click the ground to set where they pick them up.", ALL], 

	["Right click a vehicle with your guys selected and they get in, or climb on top of a tank and ride along, select the vehicle and press DISMOUNT to get them out.", ALL], 
	["Hold the right mouse button and drag to park a vehicle exactly where you want it, facing the way you dragged, a ghost shows you where it will stop.", ALL], 
	["Hold R and right click drag a line and your vehicles back up along it.", ALL], 
	["Tanks and APCs have POP SMOKE and SHELL on their card, shell a window you click or pop smoke and back out of trouble.", ALL], 
	["Vehicles break where they get hit, tracks come off, tyres go flat, crew get killed, and a shell that bounces off armour comes down and goes off wherever it lands.", ALL], 
	["When a vehicle gets knocked out the crew who make it out are still yours, right click one of your vehicles that lost its crew and they climb in.", ALL], 
	["Right click a damaged tank with engineers selected and the whole squad works on it, engineers can also strip a wreck and get you back a chunk of its price.", ALL], 
	["The digger digs trenches way faster than your guys and puts buildings up faster too, paint a line with it selected or right click a site to send it.", ALL], 
	["A FOB or an ammo truck destroyed with ammo inside goes up with everything in it, rockets light off and hot rounds skip in every direction, so think twice about where you park your men.", ALL], 
	["Helicopters weave and drop low under anti air fire and break hard when a missile comes, then duck behind a house or a hill before the next one.", ALL], 
	["On the river maps build docks and a bridge tank, it lays its own bridge over the water for your men and vehicles.", FULL], 

	["Select a mortar team and press SMOKE SCREEN, click where you want the smoke and drag to make it wider, then move your guys up behind it.", ALL], 
	["Right click the M119 and its two men put the gun down by hand, then press FIRE MISSION and drag a circle on the ground or click an enemy to fire on him.", ALL], 
	["AIRBURST on the M119 sets its rounds off over the ground and showers everything under them with shrapnel, men in open trenches are not safe from it, only a roof keeps it out.", ALL], 
	["The TOS fires one rocket for every point you click, pick your spots and press FIRE, and keep it away from the enemy, a loaded one goes up with everything around it.", ALL], 
	["Air strikes are two clicks, click where the first bombs should fall, then move the mouse to swing the run round and click again.", ALL], 
	["Select a drone operator and press FLY IT YOURSELF, you get his goggles and the feed and you fly the drone all the way into the target yourself.", ALL], 
	["Hold right click and drag where your ATGM team should set up, in a trench or on a roof, while you drag a fan on the ground shows exactly what it will see from there.", ALL], 
	["Your sniper and his spotter come in ghillie suits, hide them, then look through his thermal scope yourself.", ALL], 
	["The special forces team comes down by parachute wherever you click, five men all at the top rank.", ALL], 

	["Draw a trench and your guys dig it out bay by bay and fight from it, use RING for a circle or STRAIGHT for a dead straight line.", ALL], 
	["Put a machine gun on the edge of a trench and the gunner fights it from inside the trench, click the gun to MAN IT or LEAVE IT.", ALL], 
	["Wire, tank traps and mines go down along the line you draw, men on foot have to go round wire and vehicles cannot cross tank traps.", ALL], 
	["A camo net keeps drones off whatever is under it, and a tank pit lets a tank, an APC or a gun fight with only the turret showing.", ALL], 
	["Build an observation post out in front of a FOB and a trench back to it gets dug by itself, runners carry ammo up two crates at a time, and you can train gunners, an observer, a mortar crew and a drone pilot right there at the post.", ALL], 
	["High command talks to you about your outposts, when one goes up, when it is under attack, when the enemy is taking it and when you take it back.", ALL], 
	["Playing the rebels you can plant IEDs dressed up as rubbish, a bin, an old tyre, a pile of bin bags, drag out the trip wire when you place it or click its tag and press DETONATE whenever you want.", FULL], 
	["The rebels dig tunnels under the map, place a hatch, draw the tunnel and your guys dig it from the inside, press the key left of 1 to go down, it is lit by lamps and every shot echoes.", FULL], 

	["Nothing pops out of the ground, place a building and your men walk over and build it by hand, even in the middle of a fight.", ALL], 
	["Every FOB gets its own supply lorry and road, ambush the enemy lorries or cut their road and their bases further up run dry.", ALL], 
	["Men are a resource too, every unit costs supply and men, the pool refills slowly and every flag you hold adds more, so keep your guys alive.", ALL], 
	["In CONQUEST both sides start with 150 tickets, hold more flags than the enemy and his tickets start bleeding away.", ALL], 
	["Click one of your bases and press RALLY POINT and everything you train after that heads straight there by the fastest road.", ALL], 
	["Select an ammo truck and right click one of your guys, it follows that squad around and drives back for more when it runs low.", ALL], 
	["Right click an enemy base with your guys selected and they go inside its walls and take it, any base can be captured.", ALL], 

	["The enemy general builds its bases by hand and pays for everything it buys like you do, SPEARHEAD puts rockets on your line before it pushes, attacks with infantry and vehicles together and goes wide round your flanks.", ALL], 
	["The enemy loads his soldiers into carriers away from the fight, drives them up and drops them short, so they walk the last stretch behind the carrier for cover before they storm in.", ALL], 

	["Buildings come apart for real, walls get blown open, roofs cave in and whole houses come down, and the rubble left behind is cover.", ALL], 
	["Bodies, wrecks, craters and tracks stay for the whole match, wrecks are cover and bullets leave little pits in the ground.", ALL], 
	["A man shot or blown off his feet falls as a real body, and the bigger the blast the further it throws him.", ALL], 
	["Your squads talk on the radio at the bottom left, every click, squelch and crackle is a real recording of a real radio, the eastern sets click open and shut and the western sets beep.", ALL], 
	["The gunfire and the explosions are real recordings too, and from far away they sound far away.", ALL], 
	["Zoom all the way in and you hear the field around your men, crickets, grasshoppers and the odd bird.", ALL], 
	["Smoke from explosions drifts off on the wind, shadow and all.", ALL], 

	["SKIRMISH RTS, build bases, bring up supply and take the map, as the West, the East or the rebels against the general you pick.", FULL], 
	["FRONTLINES is the whole front in real time, town by town, and the MAP GENERATOR makes you a new map every time with its own cities, rivers, hills and woods.", FULL], 
	["INFANTRY is one big city, street by street, room by room.", FULL], 
	["In the SANDBOX you pick both armies and put them down wherever you want, press SPACE to freeze the whole battle, give your orders while it is stopped and press SPACE again to let it go.", FULL], 
	["The SANDBOX has a NUKE, click it and pick a spot, the sirens wail for about 11 seconds and then it falls.", FULL], 
	["REPLAYS on the main menu keeps your last 20 single player matches, the camera is yours, SPACE stops it and comma and full stop slow it down or speed it up.", ALL], 
	["Play co-op against the AI with your mates or go head to head, the lobby picks whoever has the fastest PC to run the match so nobody gets held back.", FULL], 
	["PERFORMANCE runs the same battle on every PC, press CHECK MY PC and it tries every graphics setting by itself and shows you what each one costs.", FULL], 
]


const W: = 820.0

const FOOT: = 64.0
const FONT_SIZE: = 18

static var INK: = Color(0.62, 0.66, 0.71)

const FIRST_S: = 0.8
const FADE_S: = 0.45
const HOLD_MIN_S: = 6.0
const HOLD_MAX_S: = 14.0

const READ_S: = 0.055

static var on: = not UserArgs.args.has("--noloadingtips")

static var held: = _held_arg()

static var save_path: = _save_arg()

var _label: Label = null
var _order: = PackedInt32Array()
var _at: = 0
var _key: = ""
var _tween: Tween = null



static func dress(card: CanvasLayer) -> void :
	if not on or card == null or DisplayServer.get_name() == "headless" or card.get_node_or_null(^"LoadingTips") != null:
		return
	var s: = ResourceLoader.load(SELF_PATH) as GDScript
	if s == null:
		return
	var t: Control = s.new()
	t.name = "LoadingTips"
	card.add_child(t)



static func pool(demo: bool) -> PackedInt32Array:
	var out: = PackedInt32Array()
	for i in TIPS.size():
		if not demo or int(TIPS[i][1]) == ALL:
			out.append(i)
	return out



static func hold_s(i: int) -> float:
	return clampf(String(TIPS[i][0]).length() * READ_S, HOLD_MIN_S, HOLD_MAX_S)



static func key_of(p: PackedInt32Array) -> String:
	var t: = ""
	for i in p:
		t += String(TIPS[i][0]).left(24)
	return "%d_%d" % [p.size(), t.hash()]



static func shuffled(p: PackedInt32Array) -> PackedInt32Array:
	var a: = Array(p)
	a.shuffle()
	return PackedInt32Array(a)


static func _save_arg() -> String:
	for a: String in UserArgs.args:
		if a.begins_with("--loadingtipsfile="):
			return a.substr(18)
	return SAVE


static func _held_arg() -> int:
	for a: String in UserArgs.args:
		if a.begins_with("--loadingtip="):
			return int(a.substr(13))
	return -1


func _init() -> void :

	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 1.0
	anchor_bottom = 1.0
	_label = Label.new()
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_font_size_override("font_size", FONT_SIZE)
	_label.add_theme_color_override("font_color", INK)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)
	modulate.a = 0.0


func _ready() -> void :
	var p: = pool(DEMO_FRONT.on)
	if p.is_empty():
		return
	if held >= 0 and held < TIPS.size():
		_show(held)
		modulate.a = 1.0
		return
	_key = key_of(p)
	var cf: = ConfigFile.new()
	if PlainVar.load_config(cf, save_path) == OK and String(cf.get_value("tips", "key", "")) == _key:
		_order = PackedInt32Array(cf.get_value("tips", "order", PackedInt32Array()))
		_at = int(cf.get_value("tips", "at", 0))
	if _order.size() != p.size() or _at < 0 or _at >= _order.size():
		_order = shuffled(p)
		_at = 0
	_tween = create_tween()
	_tween.tween_interval(FIRST_S)
	_tween.tween_callback(_next)



func _next() -> void :
	if not is_inside_tree() or _order.is_empty():
		return
	if _at >= _order.size():
		_order = shuffled(_order)
		_at = 0
	var i: = _order[_at]
	_at += 1
	_keep()
	_show(i)
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 1.0, FADE_S)
	_tween.tween_interval(hold_s(i))
	_tween.tween_property(self, "modulate:a", 0.0, FADE_S)
	_tween.tween_callback(_next)




func _show(i: int) -> void :
	var w: = minf(W, get_viewport_rect().size.x - 80.0)
	_label.position = Vector2.ZERO
	_label.size = Vector2(w, float(FONT_SIZE) * 8.0)
	_label.text = String(TIPS[i][0])
	var n: = maxi(1, _label.get_line_count())
	var gap: = float(_label.get_theme_constant(&"line_spacing"))
	var h: = ceilf(float(n) * (float(_label.get_line_height()) + gap) - gap) + 2.0
	_label.size = Vector2(w, h)
	offset_left = - w * 0.5
	offset_right = w * 0.5
	offset_bottom = - FOOT
	offset_top = - FOOT - h



func _keep() -> void :
	var cf: = ConfigFile.new()
	cf.set_value("tips", "key", _key)
	cf.set_value("tips", "order", _order)
	cf.set_value("tips", "at", _at)
	cf.save(save_path)



func shown_index() -> int:
	var t: = _label.text if _label != null else ""
	for i in TIPS.size():
		if String(TIPS[i][0]) == t:
			return i
	return -1
