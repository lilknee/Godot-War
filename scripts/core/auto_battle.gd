class_name AutoBattle
extends RefCounted


























enum Map{WINTER, VILLAGES}
const MAP_NAME: = ["TOWNS AND TRENCHES", "VILLAGES"]
const MAP_NOTE: = ["winter", "desert"]

const SAVE_PATH: = "user://auto_battler.json"


static var persist: = true


static var last: AutoBattle = null





const BIG_BATTLE: = 120


const SECTION: = 8



const INFANTRY: = [
	[SoldierClass.Kind.RIFLEMAN, CommandLayer.Tool.RIFLEMAN], 
	[SoldierClass.Kind.LMG, CommandLayer.Tool.GUNNER], 
	[SoldierClass.Kind.MARKSMAN, CommandLayer.Tool.MARKSMAN], 
	[SoldierClass.Kind.MEDIC, CommandLayer.Tool.MEDIC], 
	[SoldierClass.Kind.ROCKET, CommandLayer.Tool.ROCKET], 
	[SoldierClass.Kind.DRONE, CommandLayer.Tool.DRONE], 
	[SoldierClass.Kind.MORTAR, CommandLayer.Tool.MORTAR], 
	[SoldierClass.Kind.ENGINEER, CommandLayer.Tool.ENGINEER], 
	[SoldierClass.Kind.MANPADS, CommandLayer.Tool.MANPADS], 

	[SoldierClass.Kind.ATGM, CommandLayer.Tool.ATGM], 

	[SoldierClass.Kind.SNIPER, CommandLayer.Tool.RECON], 
]


const HULL_TOOL: = {
	Vehicle.Kind.TANK: CommandLayer.Tool.TANK, Vehicle.Kind.APC: CommandLayer.Tool.APC, 
	Vehicle.Kind.MTLB: CommandLayer.Tool.APC, 
	Vehicle.Kind.GRAD: CommandLayer.Tool.GRAD, 
	Vehicle.Kind.TOS: CommandLayer.Tool.TOS, 
	Vehicle.Kind.KOZAK: CommandLayer.Tool.KOZAK, Vehicle.Kind.MAXXPRO: CommandLayer.Tool.MAXXPRO, 
	Vehicle.Kind.STRYKER: CommandLayer.Tool.STRYKER, Vehicle.Kind.BTR: CommandLayer.Tool.BTR, 
	Vehicle.Kind.TECHNICAL: CommandLayer.Tool.TECHNICAL, 

	Vehicle.Kind.JEEP: CommandLayer.Tool.JEEP, 
	Vehicle.Kind.ARTILLERY: CommandLayer.Tool.ARTILLERY, 
	Vehicle.Kind.HIND: CommandLayer.Tool.HIND, Vehicle.Kind.LEOPARD: CommandLayer.Tool.LEOPARD, 
	Vehicle.Kind.BMP: CommandLayer.Tool.BMP, Vehicle.Kind.BRADLEY: CommandLayer.Tool.BRADLEY, 
	Vehicle.Kind.T90: CommandLayer.Tool.T90, Vehicle.Kind.SAM: CommandLayer.Tool.SAM, 

	Vehicle.Kind.T72: CommandLayer.Tool.T72, 

	Vehicle.Kind.BM13: CommandLayer.Tool.BM13, 

	Vehicle.Kind.SCUD: CommandLayer.Tool.SCUD, 

	Vehicle.Kind.APACHE: CommandLayer.Tool.HIND, 

	Vehicle.Kind.BLACKHAWK: CommandLayer.Tool.BLACKHAWK, 

	Vehicle.Kind.EXCAVATOR: CommandLayer.Tool.EXCAVATOR, 

	Vehicle.Kind.UGV: CommandLayer.Tool.UGV, 
}


const NOT_FIGHTING: = [Vehicle.Kind.TRUCK, Vehicle.Kind.AMMO, Vehicle.Kind.RADAR, 
	Vehicle.Kind.BRIDGE, Vehicle.Kind.EXCAVATOR]



const SANDBOX_ONLY: = [Vehicle.Kind.EXCAVATOR]



var factions: Array = [Faction.Kind.BLUE, Faction.Kind.RED]

var armies: Array = []

var ground: int = SandboxGround.Ground.CITY
var sizes: = {}


var map: int:
	get:
		return Map.VILLAGES if ground == SandboxGround.Ground.VILLAGES else Map.WINTER
	set(v):
		if v == Map.VILLAGES:
			ground = SandboxGround.Ground.VILLAGES
		else:
			ground = SandboxGround.Ground.TOWNS
			sizes[SandboxGround.Ground.TOWNS] = 0




var _kept: Array = [{}, {}]


func _init() -> void :
	armies = [opening_army(factions[0]), opening_army(factions[1])]






static func opening_army(f: int) -> Army:
	var a: = Army.new()
	a.set_men(SoldierClass.Kind.RIFLEMAN, 8)
	a.set_men(SoldierClass.Kind.LMG, 2)
	a.set_men(SoldierClass.Kind.MARKSMAN, 1)
	a.set_men(SoldierClass.Kind.MEDIC, 1)
	a.set_men(SoldierClass.Kind.ROCKET, 2)


	for role in [Vehicle.Kind.TANK, Vehicle.Kind.BMP, Vehicle.Kind.TECHNICAL]:
		var k: = Faction.hull_for(f, role)
		if Faction.fields(f, k) and Army.hull_index(k) >= 0:
			a.set_hulls(Army.hull_index(k), 1)
			break
	for role in [Vehicle.Kind.BMP, Vehicle.Kind.TECHNICAL]:
		var k: = Faction.hull_for(f, role)
		if Faction.fields(f, k) and Army.hull_index(k) >= 0\
		and int(a.hulls[Army.hull_index(k)]) == 0:
			a.set_hulls(Army.hull_index(k), 1)
			break
	return a









static func cards(f: int, sandbox: = false) -> Array:
	var out: Array = []
	for row in INFANTRY:
		var k: int = row[0]

		if k == SoldierClass.Kind.MANPADS and Faction.fields(f, Vehicle.Kind.SAM):
			continue
		var t: int = row[1]
		out.append({"kind": k, "hull": -1, "tool": t, "vehicle": false, 
			"name": String(CommandLayer.TOOL_NAME[t]), 
			"men": 2 if Army.PAIRED.has(k) else 1})
	for v in Faction.ROSTER[clampi(f, 0, Faction.ROSTER.size() - 1)]:
		var vk: int = v
		if (vk in NOT_FIGHTING and not (sandbox and vk in SANDBOX_ONLY)) or not HULL_TOOL.has(vk)\
		or Army.hull_index(vk) < 0:
			continue
		var t: int = HULL_TOOL[vk]
		out.append({"kind": -1, "hull": Army.hull_index(vk), "tool": t, "vehicle": true, 
			"name": SamHull.label(f) if vk == Vehicle.Kind.SAM\
			else (Helicopter.gunship_label(f) if t == CommandLayer.Tool.HIND\
			else CommandLayer.name_of(t)), 
			"men": 0})
	return out



static func picture_path(card: Dictionary, f: int) -> String:
	return RtsSidebar.card_path(int(card.tool), f)



func count(side: int, card: Dictionary) -> int:
	var a: Army = armies[side]
	if int(card.hull) >= 0:
		return int(a.hulls[int(card.hull)])
	return int(a.men[int(card.kind)])




func step(side: int, card: Dictionary, d: int) -> int:
	var a: Army = armies[side]
	var was: = count(side, card)
	var want: = maxi(was + d, 0)
	if int(card.hull) >= 0:
		a.set_hulls(int(card.hull), want)
	else:
		a.set_men(int(card.kind), want)
	if count(side, card) != was:
		(_kept[side] as Dictionary).clear()
	return count(side, card) - was


func men(side: int) -> int:
	return (armies[side] as Army).total_men()


func hulls(side: int) -> int:
	return (armies[side] as Army).total_hulls()



func clear(side: int) -> void :
	armies[side] = Army.new()
	(_kept[side] as Dictionary).clear()



func can_start() -> bool:
	for s in 2:
		if men(s) + hulls(s) <= 0:
			return false
	return true



func big() -> bool:
	return men(0) + men(1) > BIG_BATTLE








func set_faction(side: int, f: int) -> void :
	f = clampi(f, 0, Faction.NAME.size() - 1)
	var was: = int(factions[side])
	if was == f:
		return
	var kept: Dictionary = _kept[side]
	kept[was] = (armies[side] as Army).duplicate_army()
	factions[side] = f
	armies[side] = (kept[f] as Army).duplicate_army() if kept.has(f)\
	else refit(armies[side], f, true)



static func refit(a: Army, f: int, sandbox: = false) -> Army:
	var out: = Army.new()
	var offered: = {}
	for c in cards(f, sandbox):
		if int(c.kind) >= 0:
			offered[int(c.kind)] = true
	for row in INFANTRY:
		var k: int = row[0]
		if offered.has(k):
			out.set_men(k, int(a.men[k]))
	for i in a.hulls.size():
		var n: = int(a.hulls[i])
		if n <= 0:
			continue
		var k: = Faction.hull_for(f, int(Army.HULL_KIND[i]))
		var j: = Army.hull_index(k)

		if Faction.fields(f, k) and j >= 0 and ( not k in NOT_FIGHTING or (sandbox and k in SANDBOX_ONLY)):
			out.set_hulls(j, int(out.hulls[j]) + n)
	out.sections = a.sections
	return out










func config(spectate: bool, versus: = false) -> MatchConfig:
	var c: = MatchConfig.new()
	c.mode = MatchConfig.Mode.SANDBOX
	c.auto_battle = true

	SandboxGround.configure(c, ground, size_of(ground))
	c.set_factions(int(factions[0]), int(factions[1]))
	c.versus = versus
	c.spectator = spectate and not versus
	c.drones = true
	c.sandbox_armies = [dealt(armies[0]), dealt(armies[1])]
	return c



static func dealt(a: Army) -> Army:
	var out: = a.duplicate_army()
	out.sections = maxi(1, int(ceil(float(out.total_men()) / float(SECTION))))
	return out





func size_of(g: int) -> int:
	return int(sizes.get(g, SandboxGround.first_size(g)))



func set_ground(g: int, size: = -1) -> void :
	ground = g
	if size >= 0:
		sizes[g] = clampi(size, 0, maxi(SandboxGround.sizes(g).size() - 1, 0))


func to_dict() -> Dictionary:
	var sz: = {}
	for g in sizes:
		sz[SandboxGround.id_of(int(g))] = int(sizes[g])
	return {"factions": factions.duplicate(), "ground": SandboxGround.id_of(ground), "sizes": sz, 
		"armies": [(armies[0] as Army).to_dict(), (armies[1] as Army).to_dict()]}




static func from_dict(d: Dictionary) -> AutoBattle:
	var b: = AutoBattle.new()
	var fs: Array = d.get("factions", [])
	for s in 2:
		if s < fs.size():
			b.factions[s] = clampi(int(fs[s]), 0, Faction.NAME.size() - 1)


	var gid: = SandboxGround.from_id(String(d.get("ground", "")))
	b.ground = gid if gid >= 0 and SandboxGround.offered(gid)\
	else (SandboxGround.Ground.TOWNS if d.has("map") else SandboxGround.Ground.CITY)
	var sz = d.get("sizes", {})
	if sz is Dictionary:
		for k in sz:
			var g: = SandboxGround.from_id(String(k))
			if g >= 0:
				b.sizes[g] = clampi(int(sz[k]), 0, maxi(SandboxGround.sizes(g).size() - 1, 0))
	var ar: Array = d.get("armies", [])
	for s in 2:
		if s < ar.size() and ar[s] is Dictionary:
			b.armies[s] = refit(Army.from_dict(ar[s]), int(b.factions[s]), true)
		else:
			b.armies[s] = opening_army(int(b.factions[s]))
	return b



static func load_saved() -> AutoBattle:
	if last != null:
		return last
	if not persist or not FileAccess.file_exists(SAVE_PATH):
		return AutoBattle.new()
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if not (parsed is Dictionary):
		return AutoBattle.new()
	return from_dict(parsed)


func save() -> void :
	last = self
	if not persist:
		return
	var f: = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(to_dict()))
