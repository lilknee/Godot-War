class_name PlayerColour
extends RefCounted



















const SEATS: = 5




const TEAM_KEYS: = ["w", "e", "x", "y", "z", "v"]
const WORDS: = [["BLUE", "YELLOW", "GREEN", "CYAN", "PURPLE"], 
	["RED", "WHITE", "ORANGE", "MAGENTA", "GREY"]]
const COLOURS: = [[Color("4363d8"), Color("ffe119"), Color("3cb44b"), Color("42d4f4"), Color("911eb4")], 
	[Color("e6194b"), Color("f4f4f0"), Color("f58231"), Color("f032e6"), Color("a9a9a9")]]


const MASKS: = {"res://Assets/West/mc_1.gltf": "res://Assets/West/west_mc_squad_tape.png", 
	"res://Assets/East/ru_1.gltf": "res://Assets/East/east_ru_squad_tape.png", 
	"res://Assets/East/ru_ratnik.gltf": "res://Assets/East/east_ratnik_squad_tape.png", 
	"res://Assets/East/ru_naval.gltf": "res://Assets/East/east_naval_squad_tape.png"}




static var worn_tape: bool = not UserArgs.args.has("--flattape")

static var enabled: bool = not UserArgs.args.has("--oldtape")

static var old_tape_red: bool = UserArgs.args.has("--oldtapered")

const OLD_SECOND: = [Color(0.4, 0.92, 0.72), Color(1.0, 0.58, 0.8)]
static var _loads: = {}


static var teams_on: = 0
static var old_row: bool = UserArgs.args.has("--oldtaperow")
static var per_team: = SEATS








static var picked: = _staged()
static var pick_on: bool = not UserArgs.args.has("--nocolourpick")
const PALETTE: = 10

static var _pick_src: Dictionary = {}
static var _pick_ix: = {}










static var seats_deal: Array = []
const ARMY_COLOURS: = [[[0, 1, 2], [3, 4, 9]], [[5, 6, 7], [7, 8, 9]], [[2, 3, 4], [1, 9, 8]]]




static func deal_seats(armies: Array, sides: int, per_side: int) -> void :
	seats_deal = []
	if sides < 3 or (sides == 3 and per_side < 2):
		return
	var used: = {}
	var met: = {}
	for sd in sides:
		var f: = Faction.of(armies, sd)
		var again: = mini(int(met.get(f, 0)), 1)
		met[f] = int(met.get(f, 0)) + 1
		var row: Array = []
		for k in clampi(per_side, 1, SEATS):
			var want: int = int(ARMY_COLOURS[clampi(f, 0, 2)][again][mini(k, 2)])
			if used.has(want):
				for q in PALETTE:
					if not used.has(q):
						want = q
						break
			used[want] = true
			row.append(want)
		seats_deal.append(row)



static func _staged() -> Dictionary:
	for a in UserArgs.args:
		if a.begins_with("--colourpicks="):
			return picks_from(a.substr(14))
	return {}






static func _slot(team: int, force: int) -> Vector2i:

	if not seats_deal.is_empty() and team >= 0 and team < seats_deal.size():
		var row: Array = seats_deal[team]
		var q: int = int(row[clampi(force, 0, row.size() - 1)])
		return Vector2i(q / SEATS, q % SEATS)
	if teams_on <= 2 or team < 0:
		return Vector2i(_row(team), clampi(force, 0, SEATS - 1))
	var row: = team % 2
	var j: = (team / 2) * per_team + force
	if j < SEATS:
		return Vector2i(row, j)
	return Vector2i(1 - row, clampi(SEATS - 1 - (j - SEATS), 0, SEATS - 1))






static func _row(team: int) -> int:
	var t: = clampi(team, 0, 1)
	if old_row:
		return t


	if Game.three_sides:
		var f3: = Game.faction_of(team)
		return f3 if f3 <= Faction.Kind.RED else t
	var a: = Game.faction_of(0)
	var b: = Game.faction_of(1)
	if a == b or a > Faction.Kind.RED or b > Faction.Kind.RED:
		return t
	return a if t == 0 else b



static func of(side: int, force: int) -> Color:
	if not enabled and force >= 1 and teams_on <= 2:
		return OLD_SECOND[clampi(side, 0, 1)]
	var p: = pick_of(side, force)
	if p >= 0:
		return palette(p)
	var s: = _slot(side, force)
	return COLOURS[s.x][s.y]



static func word(side: int, force: int) -> String:
	var p: = pick_of(side, force)
	if p >= 0:
		return palette_word(p)
	var s: = _slot(side, force)
	return String(WORDS[s.x][s.y])




static func tape(side: int, force: int, fallback: Color) -> Color:
	if not enabled or side < 0 or (side > 1 and side >= teams_on and not Game.three_sides):
		return fallback
	var c: = of(side, force)




	if c.h > 0.92 and not old_tape_red:
		return Color.from_hsv(fposmod(lerpf(c.h, 1.0, 0.55), 1.0), c.s, c.v * 0.88)
	return Color.from_hsv(c.h, c.s * 0.92, c.v * 0.88)





static func mask(f: int, look: int, side_mask: String) -> String:
	if not enabled or side_mask == "":
		return side_mask
	var p: = Faction.model_path(f, look)
	var m: = String(MASKS.get(Faction.FAMILY.get(p, p), ""))
	if m == "":
		return side_mask

	if worn_tape:
		var w: = m.trim_suffix(".png") + "_worn.png"
		if not _loads.has(w):
			_loads[w] = ResourceLoader.exists(w) and load(w) is Texture2D
		if _loads[w]:
			return w


	if not _loads.has(m):
		_loads[m] = ResourceLoader.exists(m) and load(m) is Texture2D
	return m if _loads[m] else side_mask



static func seat_side(seat: String) -> int:
	return maxi(TEAM_KEYS.find(seat.left(1)), 0)


static func seat_force(seat: String) -> int:
	return clampi(int(seat.substr(1)) - 1, 0, SEATS - 1)


static func seat_of(side: int, force: int) -> String:
	return "%s%d" % [TEAM_KEYS[clampi(side, 0, TEAM_KEYS.size() - 1)], clampi(force, 0, SEATS - 1) + 1]





static func palette(p: int) -> Color:
	var q: = clampi(p, 0, PALETTE - 1)
	return COLOURS[q / SEATS][q % SEATS]


static func palette_word(p: int) -> String:
	var q: = clampi(p, 0, PALETTE - 1)
	return String(WORDS[q / SEATS][q % SEATS])



static func dealt(side: int, force: int) -> int:
	var s: = _slot(side, force)
	return s.x * SEATS + s.y





static func pick_of(side: int, force: int) -> int:
	if not pick_on or not enabled or picked.is_empty() or side < 0 or side >= TEAM_KEYS.size():
		return -1
	if not is_same(picked, _pick_src):
		_pick_src = picked
		_pick_ix = {}
		for k in picked:
			var ks: = String(k)
			var sd: int = TEAM_KEYS.find(ks.left(1))
			if sd >= 0 and ks.substr(1).is_valid_int():
				_pick_ix[sd * 8 + clampi(int(ks.substr(1)) - 1, 0, SEATS - 1)] = int(picked[k])
	return int(_pick_ix.get(side * 8 + clampi(force, 0, SEATS - 1), -1))





static func picks_text(d: Dictionary) -> String:
	var keys: Array = d.keys()
	keys.sort()
	var parts: = PackedStringArray()
	for k in keys:
		parts.append("%s:%d" % [String(k), int(d[k])])
	return ",".join(parts)


static func picks_from(text: String) -> Dictionary:
	var out: = {}
	for part in text.split(",", false):
		var k: = part.get_slice(":", 0)
		var v: = part.get_slice(":", 1)
		if k.length() < 2 or not TEAM_KEYS.has(k.left(1)) or not v.is_valid_int():
			continue
		var p: = int(v)
		if p >= 0 and p < PALETTE:
			out[k] = p
	return out
