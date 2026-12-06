class_name CampaignBook
extends RefCounted

























const BASE: = "res://Assets/Campaign/book"
const FILES: = ["units.json", "resources.json", "structures.json", "rules.json", "fronts.json"]

static var mods_dir: = "user://mods"

const NEEDS: = {
	"units": ["id", "name", "role", "speed", "sight", "ammo_seconds", "men", "hulls"], 
	"resources": ["id", "name"], 
	"structures": ["id", "name"], 
	"fronts": ["id", "name", "sector_m", "sizes"], 
}

static var _book: CampaignBook = null



var units: Array = []
var resources: Array = []
var structures: Dictionary = {}
var fronts: Dictionary = {}
var rules: Dictionary = {}
var problems: = PackedStringArray()

var sources: = PackedStringArray()
var _unit_at: = {}
var _role_first: = {}
var _res_at: = {}



const MECH_K: = 1.15
static var mech_dear_on: bool = not UserArgs.args.has("--oldmechprice")



static func i() -> CampaignBook:
	if _book == null:
		_book = CampaignBook.new()
		_book.read_all()
	return _book



static func read_again() -> CampaignBook:
	_book = null
	return i()


func read_all() -> void :
	var raw: = {"units": [], "resources": [], "structures": [], "fronts": []}
	var patches: Array = []
	for f in FILES:
		_read_file(BASE.path_join(f), raw, patches)
	var mods: = DirAccess.open(mods_dir)
	if mods != null:
		var names: Array = []
		for d in mods.get_directories():
			names.append(d)
		names.sort()
		for d in names:
			var folder: = mods_dir.path_join(d).path_join("campaign")
			var md: = DirAccess.open(folder)
			if md == null:
				continue
			var files: Array = []
			for f in md.get_files():
				if f.ends_with(".json"):
					files.append(f)
			files.sort()
			for f in files:
				_read_file(folder.path_join(f), raw, patches)

	for book in raw:
		var by_id: = {}
		var order: Array = []
		for e in raw[book]:
			var id: = String(e.get("id", ""))
			if not by_id.has(id):
				order.append(id)
			by_id[id] = e
		for p in patches:
			if String(p[0]) != book:
				continue
			for id in (p[1] as Dictionary):
				if by_id.has(id):
					for k in p[1][id]:
						by_id[id][k] = p[1][id][k]
				else:
					problems.append("%s: a patch for %s, which no file defines" % [book, id])
		var list: Array = []
		for id in order:
			list.append(by_id[id])
		raw[book] = list




	if mech_dear_on:
		for e in raw.units:
			if not (e.get("men", []) as Array).is_empty() and not (e.get("hulls", []) as Array).is_empty()\
			and e.get("cost") is Dictionary and (e.cost as Dictionary).has("supply"):
				e.cost["supply"] = roundf(float(e.cost.supply) * MECH_K / 50.0) * 50.0
	for e in raw.units:
		_add_unit(e)
	for e in raw.resources:
		if _check(e, "resources"):
			_res_at[String(e.id)] = resources.size()
			resources.append(e)
	for e in raw.structures:
		if _check(e, "structures"):
			structures[String(e.id)] = e
	for e in raw.fronts:
		if _check(e, "fronts"):
			fronts[String(e.id)] = e

	for role in CampaignUnit.Kind.values():
		if not _role_first.has(role):
			problems.append("units: no unit has the role %s" % CampaignUnit.Kind.keys()[role])


func _read_file(path: String, raw: Dictionary, patches: Array) -> void :
	if not FileAccess.file_exists(path):
		if path.begins_with(BASE):
			problems.append("%s is missing" % path)




			push_error("CampaignBook: %s does not exist in this build. Every squad card's men, the tutorial's squads and the campaign's units are read from the book: nothing that needs it will stand." % path)
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(d) != TYPE_DICTIONARY:
		problems.append("%s is not a JSON object" % path)
		return
	sources.append(path)
	var book: = String(d.get("book", ""))
	if book == "rules":
		_merge(rules, d.get("rules", {}))
		return
	if not raw.has(book):
		problems.append("%s: unknown book '%s'" % [path, book])
		return
	for e in d.get("defs", []):
		if typeof(e) != TYPE_DICTIONARY or String(e.get("id", "")) == "":
			problems.append("%s: an entry without an id" % path)
			continue
		raw[book].append(e)
	if d.has("patch"):
		patches.append([book, d.patch])


static func _merge(into: Dictionary, add: Dictionary) -> void :
	for k in add:
		if typeof(add[k]) == TYPE_DICTIONARY and typeof(into.get(k)) == TYPE_DICTIONARY:
			_merge(into[k], add[k])
		else:
			into[k] = add[k]


func _check(e: Dictionary, book: String) -> bool:
	var ok: = true
	for k in NEEDS.get(book, []):
		if not e.has(k):
			problems.append("%s/%s: no '%s'" % [book, String(e.get("id", "?")), k])
			ok = false
	return ok


func _add_unit(e: Dictionary) -> void :
	if not _check(e, "units"):
		return



	if e.has("plain") and not UserArgs.args.has("--mechsquads"):
		e = e.duplicate(true)
		e.merge(e.plain, true)
	var id: = String(e.id)
	var role_name: = String(e.role)
	if not CampaignUnit.Kind.has(role_name):
		problems.append("units/%s: unknown role %s" % [id, role_name])
		return
	var d: = e.duplicate(true)
	d.role_i = int(CampaignUnit.Kind[role_name])
	var men: = PackedInt32Array()

	var names: Array = e.men
	if id == "support" and SupportSquad.old_men:
		names = ["RIFLEMAN", "RIFLEMAN", "RIFLEMAN"]


	if id == "rifles" and SoldierClass.old_rifle_squad:
		names = SoldierClass.OLD_RIFLE_SQUAD
	for m in names:
		if SoldierClass.Kind.has(String(m)):
			men.append(int(SoldierClass.Kind[String(m)]))
		else:
			problems.append("units/%s: unknown man %s" % [id, m])
	var hulls: = PackedInt32Array()
	for h in e.hulls:
		if Vehicle.Kind.has(String(h)):
			hulls.append(int(Vehicle.Kind[String(h)]))
		else:
			problems.append("units/%s: unknown hull %s" % [id, h])
	if men.is_empty() and hulls.is_empty():
		problems.append("units/%s: neither men nor hulls" % id)
	d.men_i = men
	d.hulls_i = hulls
	d.index = units.size()
	_unit_at[id] = units.size()
	if not _role_first.has(d.role_i):
		_role_first[d.role_i] = units.size()
	units.append(d)



func unit(def: int) -> Dictionary:
	return units[def] if def >= 0 and def < units.size() else units[0]



func unit_index(id: String) -> int:
	return int(_unit_at.get(id, -1))




func def_for_role(role: int) -> int:
	return int(_role_first.get(role, 0))










const FRONT_AA: = ["air_defence", "manpads", "sam"]
static var front_aa_on: bool = not UserArgs.args.has("--nofrontaa")



static func is_aa(d: Dictionary) -> bool:
	return String(d.get("role", "")) == "AA" or FRONT_AA.has(String(d.get("id", "")))



static func side_may_aa_here() -> bool:
	return aa_out_why() == ""



static func aa_out_why() -> String:
	if not CityAssault.fields({"id": "sam"}):
		return "the city maps' own list" if CityAssault.on else "the infantry mode"
	if OneMapFront.on and not front_aa_on:
		return "--nofrontaa"
	return ""






static func side_may(d: Dictionary, side: int) -> bool:

	if not CityAssault.fields(d):
		return false
	if OneMapFront.on and not front_aa_on and is_aa(d):
		return false



	if M35Truck.on:
		var hulls: Array = d.get("hulls", [])
		var blue: = Game.faction_of(side) == Faction.Kind.BLUE
		if hulls.has("ARTILLERY") and not blue:
			return false
		if hulls.has("GRAD") and blue:
			return false
	if not d.has("sides"):
		return true
	var f: = Game.faction_of(side)
	if f < 0 or f >= Faction.NAME.size():
		return false
	return (d.sides as Array).has(Faction.NAME[f])\
	and ( not (d.get("hulls", []) as Array).has("TOS") or TosLauncher.enabled)




func defs_for_role(role: int) -> Array[int]:
	var out: Array[int] = []
	for d in units:
		if int(d.role_i) == role:
			out.append(int(d.index))
	return out


func resource_index(id: String) -> int:
	return int(_res_at.get(id, -1))


func structure(id: String) -> Dictionary:
	return structures.get(id, {})




func rule(path: String, fallback: Variant = null) -> Variant:
	var at: Variant = rules
	for part in path.split("."):
		if typeof(at) != TYPE_DICTIONARY or not (at as Dictionary).has(part):
			return fallback
		at = at[part]
	return at
