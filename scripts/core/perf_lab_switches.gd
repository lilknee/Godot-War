class_name PerfLabSwitches
extends RefCounted




























enum Kind{DRAW, RENDER, SIM, UI, SOUND}


const HIDE_FAR: = 1000000000.0


const ALL: = [
	["map", "WHOLE MAP", "THE MAP", Kind.DRAW, 
		"A flat grey plane instead of the ground, the buildings, the trees and the works."], 
	["ground", "GROUND", "THE MAP", Kind.DRAW, 
		"The ground's surface and its dressing, as a flat grey plane."], 
	["buildings", "BUILDINGS AND PROPS", "THE MAP", Kind.DRAW, 
		"Every house, block, wall, fence, car and street piece."], 
	["plants", "TREES AND PLANTS", "THE MAP", Kind.DRAW, 
		"The trees, hedges, bushes and grass."], 
	["works", "TRENCHES AND BASES", "THE MAP", Kind.DRAW, 
		"Trenches, sandbags, wire, walls, bases and sheds."], 
	["men", "MEN", "THE BATTLE", Kind.DRAW, 
		"Every man's body drawn. They fight on, unseen."], 
	["hulls", "VEHICLES", "THE BATTLE", Kind.DRAW, 
		"Every tank, truck and helicopter drawn. They fight on, unseen."], 
	["tracers", "TRACERS", "THE BATTLE", Kind.DRAW, 
		"The burning streaks of the tracer rounds."], 
	["blasts", "EXPLOSIONS AND SMOKE", "THE BATTLE", Kind.DRAW, 
		"Every blast, fire, smoke cloud and the dust of falling walls."], 
	["gunfire", "MUZZLE FLASH AND HITS", "THE BATTLE", Kind.DRAW, 
		"The flashes, the sparks and the bullet hits (their lights stay)."], 
	["animation", "ANIMATION", "THE BATTLE", Kind.SIM, 
		"The men freeze in their last pose. Single player."], 
	["destruction", "DESTRUCTION", "THE BATTLE", Kind.SIM, 
		"Blasts leave the ground and the buildings as they were. Single player."], 
	["multicore", "MULTI-CORE", "THE BATTLE", Kind.SIM, 
		"The men are worked out one at a time on one core, the old way. Single player."], 
	["sight", "AI SIGHT", "THE AI", Kind.SIM, 
		"Nobody looks. The men keep what they last saw. Single player."], 
	["cover", "AI COVER SEARCH", "THE AI", Kind.SIM, 
		"Nobody looks for new cover. Single player."], 
	["generals", "THE GENERALS", "THE AI", Kind.SIM, 
		"The commanders stop buying and ordering. Single player."], 
	["shadows", "SHADOWS", "GRAPHICS", Kind.RENDER, 
		"The sun's shadows."], 
	["resolution", "HALF RESOLUTION", "GRAPHICS", Kind.RENDER, 
		"The 3D picture drawn at half its width and height."], 
	["aa", "ANTI-ALIASING", "GRAPHICS", Kind.RENDER, 
		"Every kind of edge smoothing."], 
	["post", "POST EFFECTS", "GRAPHICS", Kind.RENDER, 
		"Glow, ambient occlusion, the film look and the edge and turn blurs."], 
	["haze", "HAZE AND FOG", "GRAPHICS", Kind.RENDER, 
		"The air's fog and haze."], 
	["fog", "FOG OF WAR", "GRAPHICS", Kind.DRAW, 
		"The fog's drawing. Who sees whom is unchanged."], 
	["3d", "THE WHOLE 3D PICTURE", "GRAPHICS", Kind.RENDER, 
		"Nothing 3D is drawn. What is left is the CPU's own work."], 
	["ui", "INTERFACE", "INTERFACE AND SOUND", Kind.UI, 
		"Every panel, card and marker but this one."], 
	["sound", "SOUND", "INTERFACE AND SOUND", Kind.SOUND, 
		"Every sound muted."], 
]

const SECTIONS: = ["THE MAP", "THE BATTLE", "THE AI", "GRAPHICS", "INTERFACE AND SOUND"]











const TEST_ONLY: = [
	["looks", "SIGHT ON EVERY CORE", "THE BATTLE", Kind.SIM, 
		"The men's queued looks worked out on every core at once. Single player."], 
]


static func hidden(id: String) -> bool:
	for r in TEST_ONLY:
		if String(r[0]) == id:
			return true
	return false


static func row(id: String) -> Array:
	for r in ALL:
		if String(r[0]) == id:
			return r
	for r in TEST_ONLY:
		if String(r[0]) == id:
			return r
	return []


static func kind_of(id: String) -> int:
	var r: = row(id)
	return int(r[3]) if not r.is_empty() else Kind.DRAW


static func word_of(id: String) -> String:
	var r: = row(id)
	return String(r[1]) if not r.is_empty() else id.to_upper()





static func usable(g: Node, id: String) -> bool:
	if kind_of(id) == Kind.SIM and Net.role != Net.Role.OFF:
		return false
	return missing(g, id) == ""



static func missing(g: Node, id: String) -> String:
	if g == null:
		return "no match"
	if kind_of(id) == Kind.SIM and Net.role != Net.Role.OFF:
		return "single player only"
	match id:
		"multicore":
			if not TickCrew.on:
				return "not running on this PC"
		"looks":

			if not TickCrew.on or not TickCrew.engine_ok:
				return "not running on this PC"
			if not g.has_method(&"large_battle_ai") or not bool(g.call(&"large_battle_ai")):
				return "no queue in a battle this small"
		"generals":
			if g.get("rts_commander") == null or not is_instance_valid(g.get("rts_commander")):
				return "no general in this mode"
		"fog":
			var f = g.get("fog")
			var sh = g.get("shroud")
			if (f == null or not is_instance_valid(f)) and (sh == null or not is_instance_valid(sh)):
				return "no fog in this match"
		"tracers":
			var t = g.get("_tracers")
			if t == null or (t as Array).is_empty():
				return "none in this match"
	return ""





static func roots(g: Node, id: String) -> Array:
	var out: Array = []
	var arena = g.get("arena")
	match id:
		"map":
			for nm in MAP_NODES:
				var n: = g.get_node_or_null(nm)
				if n != null:
					out.append(n)
		"ground", "buildings", "plants":
			if arena != null and is_instance_valid(arena):
				for c in (arena as Node).get_children():
					if c == arena.get("skin"):
						for gc in c.get_children():
							if arena_part(arena, c, gc) == id:
								out.append(gc)
					elif arena_part(arena, c, null) == id:
						out.append(c)

			if id == "ground":
				for nm in ["Trench", "Walls"]:
					var t: = g.get_node_or_null(nm)
					if t != null:
						out.append(t)
		"works":
			for nm in WORK_NODES:
				var n: = g.get_node_or_null(nm)
				if n != null:
					out.append(n)
			if arena != null and is_instance_valid(arena):
				var runs: = (arena as Node).get_node_or_null("TrenchRuns")
				if runs != null:
					out.append(runs)
		"men":
			for s in g.get("soldiers"):
				if is_instance_valid(s):
					out.append(s)
		"hulls":
			for v in g.get("vehicles"):
				if is_instance_valid(v):
					out.append(v)
		"tracers":
			var t = g.get("_tracers")
			if t != null:
				for m in t:
					if is_instance_valid(m):
						out.append(m)
		"blasts":
			var fx = g.get("_fx")
			if fx != null and is_instance_valid(fx):
				for c in (fx as Node).get_children():
					if _is_blast_pool(c):
						out.append(c)
			var cf = g.get("collapse_fx")
			if cf != null and is_instance_valid(cf):
				out.append(cf)
		"gunfire":
			var fx2 = g.get("_fx")
			if fx2 != null and is_instance_valid(fx2):
				for c in (fx2 as Node).get_children():
					if _is_gunfire_pool(c):
						out.append(c)
		"fog":
			for n in [g.get("fog"), g.get("shroud")]:
				if n != null and is_instance_valid(n):
					out.append(n)
	return out



const MAP_NODES: = ["Arena", "Trench", "Walls", "Helipads", "Tunnels", "Supply"]
const WORK_NODES: = ["Trench", "Walls", "Helipads", "Tunnels", "Supply"]



const GROUND_NAMES: = ["Deck", "Plinth", "Floor", "Ground", "FarGround", "FloorBody", "TrenchRuns"]


const SKIN_BUILDING: = ["Cores", "Blocks", "Rubble", "WallStones", "WallHearts"]
const SKIN_PLANTS: = ["Tufts"]





static func arena_part(arena: Node, c: Node, gc: Node) -> String:
	if c == null:
		return ""
	if c == arena.get("skin"):
		if gc == null:
			return ""
		var nm: = String(gc.name)
		for w in SKIN_BUILDING:
			if nm.begins_with(w):
				return "buildings"
		for w in SKIN_PLANTS:
			if nm.begins_with(w):
				return "plants"
		return "ground"
	var cn: = String(c.name)
	if cn in GROUND_NAMES or cn.begins_with("Rocks") or c == arena.get("water") or c == arena.get("wall_foot"):
		return "ground"

	if c == arena.get("growth") or c == arena.get("grass_skirt") or c == arena.get("grass_blades"):
		return "plants"
	return "buildings" if c is Node3D else ""



static func owns(g: Node, id: String, n: Node) -> bool:
	var arena = g.get("arena")
	var p: Node = n
	var child_of_arena: Node = null
	var grandchild: Node = null
	var depth: = 0
	while p != null and p != g and depth < 32:
		var up: = p.get_parent()
		match id:
			"men":
				if p is Soldier:
					return true
			"hulls":
				if p is Vehicle:
					return true
			"blasts":
				if up != null and up == g.get("_fx") and _is_blast_pool(p):
					return true
				if p == g.get("collapse_fx"):
					return true
			"gunfire":
				if up != null and up == g.get("_fx") and _is_gunfire_pool(p):
					return true
			"fog":
				if p == g.get("fog") or p == g.get("shroud"):
					return true
			"works":
				if up == g and String(p.name) in WORK_NODES:
					return true
				if arena != null and up == arena and String(p.name) == "TrenchRuns":
					return true
			"map":
				if up == g and String(p.name) in MAP_NODES:
					return true
			"ground":
				if up == g and String(p.name) in ["Trench", "Walls"]:
					return true
		if arena != null and up == arena:
			child_of_arena = p
			break
		grandchild = p
		p = up
		depth += 1
	if child_of_arena != null and id in ["ground", "buildings", "plants"]:
		var gc: Node = grandchild if child_of_arena == arena.get("skin") else null
		return arena_part(arena, child_of_arena, gc) == id
	return false



static func _is_blast_pool(c: Node) -> bool:
	var nm: = String(c.name).to_lower()
	for w in ["explosion", "strike", "cookoff", "plume", "smoke", "dust", "puff", "fire", "flame", 
			"scorch", "nuke", "shrapnel", "debris", "burn"]:
		if nm.contains(w):
			return true
	return false


static func _is_gunfire_pool(c: Node) -> bool:
	var nm: = String(c.name).to_lower()
	for w in ["muzzle", "impact", "ricochet", "spark", "hole", "casing", "shell", "flash"]:
		if nm.contains(w):
			return true
	return false
