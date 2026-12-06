class_name RoyaleTape
extends RefCounted


const MASKS: = PlayerColour.MASKS
static var enabled: bool = not UserArgs.args.has("--noroyaletape")
static var _loads: = {}
static func mask(f: int, look: int, side_mask: String) -> String:
	if not Royale.on or not enabled or side_mask == "":
		return side_mask
	var p: = Faction.model_path(f, look)
	var m: = String(MASKS.get(Faction.FAMILY.get(p, p), ""))
	if m == "":
		return side_mask
	if PlayerColour.worn_tape:
		var w: = m.trim_suffix(".png") + "_worn.png"
		if not _loads.has(w):
			_loads[w] = ResourceLoader.exists(w) and load(w) is Texture2D
		if _loads[w]:
			return w
	if not _loads.has(m):
		_loads[m] = ResourceLoader.exists(m) and load(m) is Texture2D
	return m if _loads[m] else side_mask
static func colour(team: int, side_colour: Color) -> Color:
	if not Royale.on or not enabled or team < 0 or team >= Royale.SIDES:
		return side_colour
	var c: Color = Royale.SQUAD_COLORS[team]
	return Color.from_hsv(c.h, c.s * 0.92, c.v * 0.88)
