class_name RadioCast
extends RefCounted



























const WEST: = ["daniel", "hunter", "thomas"]
const EAST: = ["boris"]
const REBELS: = ["boris"]
const US: = ["hunter", "daniel"]
const NATO: = "thomas"
const HQ_WEST: = "thomas"
const HQ_EAST: = "boris"

var game: Node = null

var _squad: = {}


func _init(g: Node) -> void :
	game = g


func clear() -> void :
	_squad.clear()


static func is_west(team: int) -> bool:
	return Game.faction_of(team) == Faction.Kind.BLUE



static func style(team: int) -> int:
	return RadioRig.Style.DIGITAL if is_west(team) else RadioRig.Style.ANALOG


static func voices(team: int) -> Array:
	if is_west(team):
		return WEST
	return REBELS if Game.faction_of(team) == Faction.Kind.REBELS else EAST


static func hq(team: int) -> String:
	return HQ_WEST if is_west(team) else HQ_EAST


static func us_hull(kind: int) -> bool:
	return kind == Vehicle.Kind.APC or kind == Vehicle.Kind.MTLB or kind == Vehicle.Kind.BRADLEY\
	or kind == Vehicle.Kind.STRYKER or kind == Vehicle.Kind.APACHE or kind == Vehicle.Kind.BLACKHAWK


func _seed(s) -> int:
	if s != null and is_instance_valid(s) and s is Soldier:
		return Interrogation.seed_of(game, s)
	return s.get_instance_id() if s != null and is_instance_valid(s) else 0



func squad_voice(sq) -> String:
	if sq == null or not is_instance_valid(sq):
		return ""
	var id: int = sq.get_instance_id()
	if _squad.has(id):
		return _squad[id]
	var team: = int(sq.team)
	var men: Array = sq.members
	var first = null
	for m in men:
		if m != null and is_instance_valid(m) and m.body != null and is_instance_valid(m.body):
			first = m.body
			break
	var key: = Interrogation.mix(_seed(first), int(sq.get("callsign")), team)
	var v: = ""
	if is_west(team):
		for h in sq.get("hulls"):
			if h != null and is_instance_valid(h):
				if us_hull(int(h.kind)):
					v = US[key % US.size()]
				elif int(h.kind) == Vehicle.Kind.LEOPARD:
					v = NATO
				break
	if v == "":
		var pool: = voices(team)
		v = pool[key % pool.size()]
	_squad[id] = v
	return v




func man_voice(s) -> String:
	if s == null or not is_instance_valid(s):
		return ""
	var team: = int(s.team)
	var sq = s.brain.squad if s.get("brain") != null and is_instance_valid(s.brain) else null
	if sq == null or not is_instance_valid(sq):
		var pool: = voices(team)
		return pool[Interrogation.mix(_seed(s), 7, team) % pool.size()]
	var own: = squad_voice(sq)
	var lead = sq.leader
	if lead != null and is_instance_valid(lead) and lead.body == s:
		return own
	var others: Array = []
	for v in voices(team):
		if v != own and not others.has(v):
			others.append(v)
	if others.is_empty():
		return own
	return others[Interrogation.mix(_seed(s), 13, team) % others.size()]





func paper_voice(u) -> String:
	if u == null:
		return ""
	var side: = int(u.side)
	var key: = Interrogation.mix(int(u.id), 31, side)
	if is_west(side) and bool(u.hull):
		match int(u.kind):
			CampaignUnit.Kind.IFV, CampaignUnit.Kind.APC, CampaignUnit.Kind.HELI:
				return US[key % US.size()]
			CampaignUnit.Kind.TANKS:
				return NATO
	var pool: = voices(side)
	return pool[key % pool.size()]




func hull_voice(v) -> String:
	if v == null or not is_instance_valid(v):
		return ""
	var team: = int(v.team)
	var key: = Interrogation.mix(v.get_instance_id() if Net.role == Net.Role.OFF else int(v.get("net_id") if v.get("net_id") != null else 0), int(v.kind), team)
	if is_west(team):
		if us_hull(int(v.kind)):
			return US[key % US.size()]
		if int(v.kind) == Vehicle.Kind.LEOPARD:
			return NATO
	var pool: = voices(team)
	return pool[key % pool.size()]
