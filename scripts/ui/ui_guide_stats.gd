extends RefCounted















const FIG: = {
	"DAMAGE": ["DAMAGE", "What one of his rounds takes off a man. Every man has 100 health."], 
	"TO DOWN": ["TO DOWN", "How many of his rounds it takes to put a healthy man down."], 
	"RPM": ["RPM", "Rounds a minute his weapon fires with the trigger held down."], 
	"ROUNDS": ["ROUNDS", "Every round he carries: the magazine in his weapon and his spares."], 
	"RELOAD": ["RELOAD", "Seconds to change a magazine. Gold where his rank has made him quicker."], 
	"HP": ["HP", "His health. Every man starts with 100."], 
	"LIMPS AT": ["LIMPS AT", "Below this much health he limps and slows down."], 
	"BLEEDS OUT": ["BLEEDS OUT", "Seconds he lasts once he is down, unless someone gets him back on his feet."], 
	"LEFT TO LIVE": ["LEFT TO LIVE", "He is down: the seconds he has left before he bleeds out."], 
	"BACK UP AT": ["BACK UP AT", "The health he comes back with when someone gets him up."], 
	"SHAKES OFF": ["SHAKES OFF", "Seconds to shake off the heaviest fire once it stops. A higher rank, and a squad that keeps close together, shake it off faster."], 
	"REACTS": ["REACTS", "How long he takes to act on an enemy he has just spotted."], 
	"JAMS": ["JAMS", "How often his weapon jams: one round in this many. NEVER for a belt-fed gun."], 
	"EARS": ["EARS", "How close he can place a shot he only heard, in metres. Smaller is sharper."], 
}


const FIG_HULL: = {
	"HP": ["HP", "Its health."], 
	"M/S": ["M/S", "Its top speed off the road, in metres a second."], 
	"ON ROADS": ["ON ROADS", "How much faster it goes on a road."], 
	"SEATS": ["SEATS", "Men it carries inside."], 
}


const SECTION: = {
	"WHERE HIS ROUNDS LAND": "Forty of his rounds fired at a man standing in the open 30 m away, from each position. The bright dots hit him, and the figure under each is the share that hits.", 
	"HIS KIT": "What he carries that a rifleman does not.", 
	"HIS BODY": "How much he can take, and how long he lasts once he is down.", 
	"HIS NERVE": "How he holds up while he is being shot at.", 
	"HIS RANK": "The ranks he can climb with experience from the fight. His own is gold, the ones still to come are faint, and under each is what it makes of him.", 
	"ITS GUNS": "Its weapons, and what each one does.", 
	"WHAT IT TAKES": "How many hits of each kind it takes to kill it: into the front, the flank and the rear.", 
	"THE HULL": "Its health, its speed and its seats.", 
	"ITS GUNNER'S RANK": "The ranks its gunner can climb. A better gunner reloads, lays the gun and swings it round faster.", 
}


const CELL: = {
	"fresh": ["FIRST SHOT", "The moment he brings his weapon up, before he has steadied it."], 
	"settled": ["SETTLED", "On his feet, once he has held his aim a moment."], 
	"crouched": ["CROUCHED", "Down on one knee, his aim steadied."], 
	"prone": ["LYING", "Flat on his belly, his aim steadied. The steadiest there is."], 
	"mounted": ["ON A WALL", "His gun's legs planted on a wall, a window or sandbags."], 
	"trench": ["IN A TRENCH", "His rifle rested on the lip of a trench."], 
}


const NOTE: = [
	["Settled after", "SETTLING", "How long he needs to hold his aim before it is at its best. Lying down he settles quicker."], 
	["Wider walking", "WHAT SPOILS HIS AIM", "How much wider his shots spread while he walks, while he is pinned down under heavy fire, and just after he is hit."], 
	["Crouched", "AT RANGE", "The share of his rounds that hit a man in the open at 15, 30 and 60 m, crouched and steadied."], 
	["His side's rounds", "HIS SIDE", "His side is less well drilled, so its rounds spread wider. A hit does the same damage near or far."], 
	["A hit is a hit", "A HIT IS A HIT", "A hit does the same damage near or far: a round loses nothing with range."], 
	["Down again", "DOWN AGAIN", "Each time he goes down again he lasts less long, and he comes back up weaker."], 
	["A rifle round into him", "SHOT WHILE DOWN", "Shooting a man who is already down takes time off what he has left."], 
	["A medic has him up", "GETTING HIM UP", "How long it takes to get him back on his feet. A medic is quicker than anyone else."], 
	["On a hull's deck", "RIDING OUTSIDE", "Riding on the outside of a vehicle, a round that would put him down kills him outright."], 
	["A Spike missile", "THE SPIKE", "The Spike anti-tank missile's chance to kill it with one hit, from any side."], 
	["Nobody rides", "ON THE DECK", "Nobody can ride on the outside of it."], 
	["On a road", "ON A ROAD", "Its top speed on a road, in metres a second."], 
	["The top of the ladder", "THE TOP", "The top of the ladder: there is no rank above this."], 
]


const KIT: = {
	"GRENADE": "Grenades he carries: what one does to a man inside its killing ring, where it stops hurting, and how far he can throw it.", 
	"GRENADES": "Grenades he carries: what one does to a man inside its killing ring, where it stops hurting, and how far he can throw it.", 
	"ROCKETS": "Rockets for vehicles, houses and men: what one does to the men round where it lands, and how many it takes to kill a tank from the front, the flank and the rear.", 
	"ON THE BIPOD": "How much tighter his shots group with the gun's legs planted on a wall's lip. Lying down with them in the dirt, the other figure.", 
	"A ROUND": "Seconds between his shots: a scoped rifle, one careful shot at a time.", 
	"TO GET A MAN UP": "How long he takes to get a man who is down back on his feet. Anyone else takes longer.", 
	"AMMO CRATE": "A crate of ammunition he carries. The men round it fill their magazines from it.", 
	"FPV DRONES": "Drones he flies into his target: what one does to the men round where it hits, and how many it takes to kill a tank from the front, the flank and the rear.", 
	"BOMBS": "Mortar bombs: what one does to a man inside its killing ring, where it stops hurting, and the shortest and longest range he can fire.", 
	"MENDS TRACKS": "He puts a thrown track or a blown tyre right again.", 
	"MISSILES": "Anti-tank missiles: the chance one kills a tank from any side, how near and how far it can fire, and how long the team takes to set up.", 
	"STEALTH": "How close an enemy has to come to spot him: hidden in cover, then out in the open.", 
	"ROUNDS A GUNSHIP": "How many of his rounds it takes to bring down a gunship at full health.", 
}
const KIT_MANPADS: = "Missiles against helicopters and planes, and how near and how far they reach."


const RANK: = {
	"ladder": ["HIS RANK", "His rank and the ranks above it. The gold line is how far he has climbed: he climbs with experience from the fight."], 
	"HITS": ["HITS", "The share of his rounds that hit a man in the open at 30 m, crouched, at each rank."], 
	"RELOAD": ["RELOAD", "Seconds to change a magazine, at each rank."], 
	"SHAKE OFF": ["SHAKE OFF", "Seconds to shake off the heaviest fire once it stops, at each rank."], 
	"JAMS": ["JAMS", "One jam in this many rounds, at each rank."], 
	"next": ["THE NEXT RANK", "What the next rank brings, and the experience he still needs for it."], 
}
const HRANK: = {
	"ladder": ["ITS GUNNER'S RANK", "Its gunner's rank and the ranks above it. He climbs with experience from the fight."], 
	"RELOAD": ["RELOAD", "Seconds between main gun rounds, at each rank."], 
	"LAYS IN": ["LAYS IN", "Seconds to lay the gun on a target, at each rank."], 
	"TURNS": ["TURNS", "How fast the turret swings round, at each rank."], 
	"next": ["THE NEXT RANK", "What the next rank brings, and the experience still needed for it."], 
}


const GUN: = {
	"MAIN GUN": "What a main gun round does to men inside its killing ring, and where it stops hurting.", 
	"TO KILL A TANK": "How many of its main gun rounds kill a tank: into the front, the flank, the rear.", 
	"RELOAD": "Seconds between main gun rounds, how long it takes to lay the gun, and how far it reaches against men and against vehicles.", 
	"CANNON": "Its cannon: what a round does, the burst it makes, how fast it fires, how many in a magazine and how far it reaches.", 
	"100 MM": "A big high-explosive round for men bunched up or dug in, field works and thin-skinned vehicles.", 
	"TOW": "Its anti-tank missile: how many kill a tank from the front, the flank and the rear, and how far it reaches.", 
	"GUN MISSILE": "A missile fired from the main gun: how many kill a tank from the front, the flank and the rear, and how far it reaches.", 
}
const GUN_MG: = "Its machine gun: hits to put a man down, rounds a minute, rounds in a belt, and how far it reaches."


const TAKES: = {
	"ROCKETS": "How many RPG rockets it takes to kill it: into the front, the flank, the rear.", 
	"DRONES": "How many FPV drones it takes to kill it: into the front, the flank, the rear.", 
	"TANK ROUNDS": "How many main gun rounds from a tank it takes to kill it: into the front, the flank, the rear.", 
}


static var _pins: = {}



static func gather(sheet: Control, out: Array) -> void :
	var parts = sheet.get("parts")
	if not (parts is Array):
		return
	var vm = sheet.get("vm")
	if not (vm is Dictionary) or (vm as Dictionary).is_empty():
		return
	var hull: = bool((vm as Dictionary).get("hull", false))
	var kind: = int((vm as Dictionary).get("kind", -1))
	for p in (parts as Array):
		if not (p is Array) or (p as Array).size() < 2 or not ((p as Array)[0] is Rect2):
			continue
		var e: = entry_for(String((p as Array)[1]), hull, kind)
		if e.is_empty():
			continue
		out.append({"node": sheet, "rect": (p as Array)[0], "key": "st_" + String((p as Array)[1]), 
			"depth": 1, "entry": e})




static func entry_for(key: String, hull: bool, kind: int) -> Array:
	var cut: = key.find(":")
	if cut < 0:
		return []
	var what: = key.substr(0, cut)
	var word: = key.substr(cut + 1)
	match what:
		"fig":
			var t: Dictionary = FIG_HULL if hull else FIG
			if t.has(word):
				return [String(t[word][0]), String(t[word][1]), [], ""]
		"sec":
			if SECTION.has(word):
				return [word, String(SECTION[word]), [], ""]
		"cell":
			if CELL.has(word):
				return [String(CELL[word][0]), String(CELL[word][1]), [], 
					"The share under it is the rounds that hit, at 30 m."]
		"note":
			for n: Array in NOTE:
				if word.begins_with(String(n[0])):
					return [String(n[1]), String(n[2]), [], ""]
			if word.contains("ride on the deck"):
				return ["ON THE DECK", "Men who can ride on the outside of it, in the open.", [], ""]
		"kit":
			if word == "PINS":
				return _pins_entry(kind)
			if word == "MISSILES" and kind == SoldierClass.Kind.MANPADS:
				return [word, KIT_MANPADS, [], ""]
			if KIT.has(word):
				return [word, String(KIT[word]), [], ""]
		"rank":
			if RANK.has(word):
				return [String(RANK[word][0]), String(RANK[word][1]), [], ""]
		"hrank":
			if HRANK.has(word):
				return [String(HRANK[word][0]), String(HRANK[word][1]), [], ""]
		"gun":
			return [word, String(GUN.get(word, GUN_MG)), [], ""]
		"takes":
			if TAKES.has(word):
				return [word, String(TAKES[word]), [], ""]
	return []



static func _pins_entry(kind: int) -> Array:
	if not _pins.has(kind):
		var c: = SoldierClass.make(kind)
		var near: = "%.1f" % c.suppress_radius
		var planted: = "%.1f" % c.suppress_radius_for(true)
		_pins[kind] = ["PINS", 
			"How close his rounds have to pass a man to count as fire on him: %s m with the gun held, %s m with its legs planted on a wall or sandbags. Every round that close shakes the man a little more, the nearer the more, and enough of it pins him down: head down, no looking over his cover, his own shots wild." % [near, planted], 
			[], "It drains away a couple of seconds after the firing stops, so a gunner keeps firing to keep them down."]
	return _pins[kind]
