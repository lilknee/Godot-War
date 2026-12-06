class_name CqbDials
extends RefCounted













static var enabled: bool = not UserArgs.args.has("--nocqbdials")

const ROWS: = [
	["react_inside", "REACTION INSIDE", "reaction", 0.5, 0.1, 1.5, 0.05, 
		"the share of a man's own reaction (0.20-0.48 s) he takes for one of theirs seen close inside a building", 
		"CqbHome.QUICK_K, read in SoldierBrain"], 
	["quick_r", "ROOM CONTACT RANGE", "reaction", 18.0, 6.0, 30.0, 1.0, 
		"one of theirs in sight this close inside is a room's contact: the quick reaction, the peek cut short (m)", 
		"CqbHome.QUICK_R"], 
	["hear_inside", "HEARD INSIDE", "reaction", 8.0, 2.0, 16.0, 0.5, 
		"inside, one of theirs this close is noticed whichever way he faces (m)", "CqbHome.HEAR_R"], 
	["door_lead", "DOOR LINE: LEAD", "pathfinding", 0.75, 0.3, 1.5, 0.05, 
		"a route through a doorway goes through two points on its middle line, this far either side of it (m)", 
		"DoorLine.LEAD"], 
	["door_zone", "DOOR LINE: ZONE", "pathfinding", 1.35, 0.6, 2.5, 0.05, 
		"a route's points this near a doorway's middle are replaced by the door's line (m)", "DoorLine.ZONE"], 
	["corner_wall", "CORNER: OFF THE WALL", "pathfinding", 0.8, 0.4, 1.2, 0.05, 
		"how far an entry's corner place keeps off the room's walls (m)", "Squad.CORNER_WALL via CqbHome.room_inset"], 
	["narrow_wall", "CORNER: NARROW ROOM", "pathfinding", 0.5, 0.38, 0.8, 0.02, 
		"...down to this off the walls in a room too narrow for the above (m)", "CqbHome.NARROW_WALL"], 
	["fit_r", "CORNER: BODY FIT", "pathfinding", 0.38, 0.3, 0.6, 0.01, 
		"the body a corner place must hold: a capsule of this radius (m)", "CqbHome.FIT_R"], 
	["muzzle_look", "MUZZLE: LOOK AHEAD", "pathfinding", 7.0, 2.0, 12.0, 0.5, 
		"a doorway on his route this far on takes his rifle while he walks (m)", "CqbMuzzle.DOOR_LOOK"], 
	["entry_gap", "ENTRY: GAP", "logic", 0.45, 0.1, 1.5, 0.05, 
		"seconds between one man's start through the door and the next one's", "CqbEntry.GAP"], 
	["hold_r", "ENTRY: SHOULDER HOLD", "logic", 2.2, 0.8, 4.0, 0.1, 
		"a man waiting his turn this near the doorway holds on its shoulder, rifle on it (m)", "CqbEntry.HOLD_R"], 
	["team_n", "KICK: TEAM ON THE WALL", "logic", 3.0, 1.0, 4.0, 1.0, 
		"men of the file at the door before the kick goes in", "CqbKick.TEAM_N"], 
	["team_wait", "KICK: TEAM WAIT", "logic", 5.0, 0.0, 12.0, 0.5, 
		"...waited for at most this long after the first two are there (s)", "CqbKick.TEAM_WAIT"], 
	["partner_look", "KICK: PARTNER LOOK", "logic", 0.6, 0.1, 3.0, 0.1, 
		"a second thrower beside the kicked door is looked for this long (s)", "CqbKick.PARTNER_LOOK"], 
	["peek_k", "DRILL: THE LOOK", "logic", 1.0, 0.2, 2.0, 0.05, 
		"the drill's look into a doorway before its grenade, times its own time", "Squad._peek_time"], 
	["stack_k", "DRILL: THE STACK", "logic", 1.0, 0.2, 2.0, 0.05, 
		"the drill's wait for its stack at a doorway, times its own cap", "Squad._stack_cap"], 
	["own_feet", "OWN GRENADE: AT HIS FEET", "logic", 2.5, 1.2, 5.0, 0.1, 
		"his own side's grenade in his line this close is the dive; further, a step out of its line (m)", "OwnNade.FEET"], 
	["up_after", "UP AGAIN INSIDE", "logic", 1.0, 0.2, 5.0, 0.1, 
		"a man lying of his own in a building gets up after this long, no grenade near (s)", "CqbHome.UP_AFTER"], 
]
const R_ID: = 0
const R_WORD: = 1
const R_GROUP: = 2
const R_DEF: = 3
const R_LO: = 4
const R_HI: = 5
const R_STEP: = 6
const R_WHAT: = 7
const R_WHERE: = 8

static var react_inside: float = 0.5
static var quick_r: float = 18.0
static var hear_inside: float = 8.0
static var door_lead: float = 0.75
static var door_zone: float = 1.35
static var corner_wall: float = 0.8
static var narrow_wall: float = 0.5
static var fit_r: float = 0.38
static var muzzle_look: float = 7.0
static var entry_gap: float = 0.45
static var hold_r: float = 2.2
static var team_n: int = 3
static var team_wait: float = 5.0
static var partner_look: float = 0.6
static var peek_k: float = 1.0
static var stack_k: float = 1.0
static var own_feet: float = 2.5
static var up_after: float = 1.0



static func value(id: String) -> float:
	if id == "react_inside":
		return react_inside
	if id == "quick_r":
		return quick_r
	if id == "hear_inside":
		return hear_inside
	if id == "door_lead":
		return door_lead
	if id == "door_zone":
		return door_zone
	if id == "corner_wall":
		return corner_wall
	if id == "narrow_wall":
		return narrow_wall
	if id == "fit_r":
		return fit_r
	if id == "muzzle_look":
		return muzzle_look
	if id == "entry_gap":
		return entry_gap
	if id == "hold_r":
		return hold_r
	if id == "team_n":
		return float(team_n)
	if id == "team_wait":
		return team_wait
	if id == "partner_look":
		return partner_look
	if id == "peek_k":
		return peek_k
	if id == "stack_k":
		return stack_k
	if id == "own_feet":
		return own_feet
	if id == "up_after":
		return up_after
	return NAN



static func set_value(id: String, v: float) -> void :
	var row: Array = row_of(id)
	if row.is_empty():
		return
	v = clampf(v, float(row[R_LO]), float(row[R_HI]))
	if id == "react_inside":
		react_inside = v
	elif id == "quick_r":
		quick_r = v
	elif id == "hear_inside":
		hear_inside = v
	elif id == "door_lead":
		door_lead = v
	elif id == "door_zone":
		door_zone = v
	elif id == "corner_wall":
		corner_wall = v
	elif id == "narrow_wall":
		narrow_wall = v
	elif id == "fit_r":
		fit_r = v
	elif id == "muzzle_look":
		muzzle_look = v
	elif id == "entry_gap":
		entry_gap = v
	elif id == "hold_r":
		hold_r = v
	elif id == "team_n":
		team_n = int(round(v))
	elif id == "team_wait":
		team_wait = v
	elif id == "partner_look":
		partner_look = v
	elif id == "peek_k":
		peek_k = v
	elif id == "stack_k":
		stack_k = v
	elif id == "own_feet":
		own_feet = v
	elif id == "up_after":
		up_after = v


static func row_of(id: String) -> Array:
	for r: Array in ROWS:
		if String(r[R_ID]) == id:
			return r
	return []



static func values() -> Dictionary:
	var d: = {}
	for r: Array in ROWS:
		d[String(r[R_ID])] = value(String(r[R_ID]))
	return d



static func apply(d: Dictionary) -> void :
	if not enabled:
		return
	for k: Variant in d:
		set_value(String(k), float(d[k]))



static func reset() -> void :
	for r: Array in ROWS:
		set_value(String(r[R_ID]), float(r[R_DEF]))



static func changed() -> Dictionary:
	var d: = {}
	for r: Array in ROWS:
		var id: = String(r[R_ID])
		if absf(value(id) - float(r[R_DEF])) > 0.0001:
			d[id] = value(id)
	return d



static func check_defaults() -> PackedStringArray:
	var bad: = PackedStringArray()

	var home = load("res://scripts/ai/cqb_home.gd")
	var line = load("res://scripts/ai/door_line.gd")
	var entry = load("res://scripts/ai/cqb_entry.gd")
	var kick = load("res://scripts/ai/cqb_kick.gd")
	var pairs: = [["react_inside", home.QUICK_K], ["quick_r", home.QUICK_R], ["hear_inside", home.HEAR_R], 
		["door_lead", line.LEAD], ["door_zone", line.ZONE], ["corner_wall", load("res://scripts/ai/squad.gd").CORNER_WALL], 
		["narrow_wall", home.NARROW_WALL], ["fit_r", home.FIT_R], ["muzzle_look", load("res://scripts/ai/cqb_muzzle.gd").DOOR_LOOK], 
		["entry_gap", entry.GAP], ["hold_r", entry.HOLD_R], ["team_n", float(kick.TEAM_N)], ["team_wait", kick.TEAM_WAIT], 
		["partner_look", kick.PARTNER_LOOK], ["own_feet", load("res://scripts/ai/own_nade.gd").FEET], 
		["up_after", home.UP_AFTER]]
	for p: Array in pairs:
		var row: Array = row_of(String(p[0]))
		if row.is_empty() or absf(float(row[R_DEF]) - float(p[1])) > 0.0001:
			bad.append("%s: the row says %s, the constant %s" % [p[0], str(row[R_DEF]) if not row.is_empty() else "-", str(p[1])])
	return bad
