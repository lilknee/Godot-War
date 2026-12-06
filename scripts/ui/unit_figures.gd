class_name UnitFigures
extends RefCounted


















const DIR: = "res://Assets/UI/marks/%s/%s.png"

const CARD: = [&"rifles", &"mg", &"at", &"recon", &"sappers", &"manpads", &"mortar", &"snipers", &"atgm", &"support"]

const BOOK: = {"rifles": &"rifles", "mg": &"mg", "at": &"at", "recon": &"recon", "engineers": &"sappers", 
	"support": &"support", "air_defence": &"manpads", "manpads": &"manpads", "mortar": &"mortar", 
	"snipers": &"snipers", "atgm": &"atgm", "ifv": &"rifles", "motor": &"rifles"}

const ORDER: = [&"rifles", &"mg", &"at", &"atgm", &"mortar", &"snipers", &"recon", &"sappers", &"support", 
	&"manpads"]
const HULL_ORDER: = [Vehicle.Kind.TANK, Vehicle.Kind.APC, Vehicle.Kind.TECHNICAL, Vehicle.Kind.ARTILLERY, 
	Vehicle.Kind.GRAD, Vehicle.Kind.SAM, Vehicle.Kind.RADAR, Vehicle.Kind.BRIDGE, Vehicle.Kind.EXCAVATOR, 
	Vehicle.Kind.TRUCK, Vehicle.Kind.AMMO, Vehicle.Kind.HIND]


const TITLE: = {&"rifles": "RIFLE SQUAD", &"mg": "MG TEAM", &"at": "AT TEAM", &"recon": "RECON TEAM", 
	&"sappers": "ENGINEERS", &"manpads": "MANPADS TEAM", &"mortar": "MORTAR SECTION", &"snipers": "SNIPER PAIR", 
	&"atgm": "ATGM TEAM", &"support": "SUPPORT SQUAD"}

static var _names: PackedStringArray = PackedStringArray()
static var _tex: = {}

static var _of: = {}
static var _of_n: = {}



static func title(fig: StringName, hull_kind: = -1) -> String:
	if hull_kind >= 0:
		return String(Vehicle.KIND_NAME[clampi(hull_kind, 0, Vehicle.KIND_NAME.size() - 1)])
	return String(TITLE.get(fig, "SQUAD"))



static func hull_name(kind: int) -> StringName:
	if _names.is_empty():
		for k in Vehicle.Kind.keys():
			_names.append(String(k).to_lower())
	return StringName(_names[clampi(kind, 0, _names.size() - 1)])



static func of_hull(v: Vehicle) -> StringName:
	return hull_name(int(v.kind))






static func of_kinds(kinds: Array) -> StringName:
	var n: = kinds.size()
	if n == 0:
		return &"rifles"
	var c: = {}
	for k in kinds:
		c[int(k)] = int(c.get(int(k), 0)) + 1
	if c.has(SoldierClass.Kind.MORTAR):
		return &"mortar"
	if c.has(SoldierClass.Kind.ATGM):
		return &"atgm"
	if c.has(SoldierClass.Kind.SNIPER):
		return &"snipers"
	if c.has(SoldierClass.Kind.MANPADS) and n <= 4:
		return &"manpads"
	if int(c.get(SoldierClass.Kind.ENGINEER, 0)) * 2 >= n:
		return &"sappers"
	if c.has(SoldierClass.Kind.DRONE) and n <= 4:
		return &"recon"
	if int(c.get(SoldierClass.Kind.ROCKET, 0)) >= 2 and n <= 4:
		return &"at"
	if int(c.get(SoldierClass.Kind.LMG, 0)) >= 2 and n <= 5:
		return &"mg"
	return &"rifles"




static func of_squad(sq: Squad, men: Array) -> StringName:
	var id: = sq.get_instance_id()
	if sq.has_meta(&"card"):
		var i: = int(sq.get_meta(&"card"))
		if i >= 0 and i < CARD.size():
			return CARD[i]
	if sq.has_meta(&"unit_figure"):
		return StringName(sq.get_meta(&"unit_figure"))

	if _of.has(id) and men.size() <= int(_of_n.get(id, 0)):
		return _of[id]
	var kinds: Array = []
	for b in men:
		if b != null and is_instance_valid(b) and b.cls != null:
			kinds.append(int(b.cls.kind))
	var fig: = of_kinds(kinds)

	if _of.has(id) and _of[id] != &"rifles" and fig == &"rifles":
		fig = _of[id]
	_of[id] = fig
	_of_n[id] = men.size()
	return fig




static func of_book(def: int) -> StringName:
	var d: Dictionary = CampaignBook.i().unit(def)
	return BOOK.get(String(d.get("id", "")), &"rifles")






static func wire_of(sq: Squad) -> int:
	if sq.has_meta(&"card"):
		var i: = int(sq.get_meta(&"card"))
		if i >= 0 and i < CARD.size():
			return i + 1
	if sq.has_meta(&"unit_figure"):
		var j: = CARD.find(StringName(sq.get_meta(&"unit_figure")))
		if j >= 0:
			return j + 1
	return 0



static func from_wire(sq: Squad, w: int) -> void :
	if w > 0 and w <= CARD.size():
		if not sq.has_meta(&"unit_figure") or StringName(sq.get_meta(&"unit_figure")) != CARD[w - 1]:
			sq.set_meta(&"unit_figure", CARD[w - 1])



static func forget() -> void :
	_of.clear()
	_of_n.clear()



static func order(fig: StringName, hull_kind: = -1) -> int:
	if hull_kind >= 0:
		var role: int = Vehicle.ROLE[clampi(hull_kind, 0, Vehicle.ROLE.size() - 1)]
		var r: = HULL_ORDER.find(role)
		return 1000 + (r if r >= 0 else HULL_ORDER.size()) * 40 + hull_kind
	var i: = ORDER.find(fig)
	return i if i >= 0 else ORDER.size()




static func texture(faction: int, fig: StringName, hull_kind: = -1) -> Texture2D:
	var key: = "%d|%s|%d" % [faction, fig, hull_kind]
	if _tex.has(key):
		return _tex[key]
	var own: = String(Faction.NAME[clampi(faction, 0, Faction.NAME.size() - 1)]).to_lower()
	var tries: Array = [String(fig)]
	if hull_kind >= 0:
		var role: int = Vehicle.ROLE[clampi(hull_kind, 0, Vehicle.ROLE.size() - 1)]
		if String(hull_name(role)) != String(fig):
			tries.append(String(hull_name(role)))
		tries.append("tank")
	else:
		tries.append("rifles")
	var got: Texture2D = null
	for name in tries:
		for who in [own, "shared", "blue", "red", "rebels"]:
			var path: = DIR % [who, name]
			if ResourceLoader.exists(path):
				got = load(path) as Texture2D
				break
		if got != null:
			break
	_tex[key] = got
	return got



static func has_own(faction: int, fig: StringName) -> bool:
	var own: = String(Faction.NAME[clampi(faction, 0, Faction.NAME.size() - 1)]).to_lower()
	return ResourceLoader.exists(DIR % [own, fig]) or ResourceLoader.exists(DIR % ["shared", fig])
