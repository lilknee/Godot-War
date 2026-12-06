class_name InfantryMode
extends RefCounted




































static var enabled: bool = not UserArgs.args.has("--noinfantrymode")

static var on: = false


const WORD: = "INFANTRY"
const CITY_WORD: = "INFANTRY CITY"

const RULES: = ["CONQUEST: HOLD MORE FLAGS, THEIR TICKETS RUN DOWN", "ONLY MEN ON FOOT TAKE A FLAG", 
	"ARMOUR COSTS TWICE AS MUCH", "NO AIR, NO HEAVY GUNS, NO NUKE"]


const OUT: = [CommandLayer.Tool.GRAD, CommandLayer.Tool.ARTILLERY, CommandLayer.Tool.TOS, CommandLayer.Tool.SCUD, 
	CommandLayer.Tool.BM13, CommandLayer.Tool.HELIPAD, CommandLayer.Tool.HIND, CommandLayer.Tool.BLACKHAWK, 
	CommandLayer.Tool.AIRSTRIKE, CommandLayer.Tool.NUKE, CommandLayer.Tool.SILO, CommandLayer.Tool.SAM, 
	CommandLayer.Tool.MANPADS, CommandLayer.Tool.SQ_MANPADS]

const OUT_SHEDS: = [Facility.Kind.HELIPAD, Facility.Kind.SILO]

const ARMOUR: = [CommandLayer.Tool.TANK, CommandLayer.Tool.LEOPARD, CommandLayer.Tool.T90, CommandLayer.Tool.T72, 
	CommandLayer.Tool.BMP, CommandLayer.Tool.BRADLEY, CommandLayer.Tool.STRYKER, 
	CommandLayer.Tool.BTR, CommandLayer.Tool.MAXXPRO, CommandLayer.Tool.KOZAK, CommandLayer.Tool.TECHNICAL, 
	CommandLayer.Tool.JEEP]
const ARMOUR_K: = 2.0




static func sync(cfg) -> void :
	on = enabled and cfg != null and int(cfg.mode) == MatchConfig.Mode.RTS and bool(cfg.get("infantry"))\
	and not bool(cfg.backdrop)
	if on and not RtsConquest.off:
		cfg.rts_rules = MatchConfig.RtsRules.CONQUEST
	if on:
		print("[infantry] the mode's match: %s on %s" % [MatchConfig.RtsRules.keys()[int(cfg.rts_rules)], String(cfg.mapgen)])
	InfantryCity.sync(cfg, on)









static var tanks_out: bool = UserArgs.args.has("--infantrynotanks")

const TANKS: = [CommandLayer.Tool.TANK, CommandLayer.Tool.LEOPARD, CommandLayer.Tool.T90, CommandLayer.Tool.T72]



static func is_out(t: int) -> bool:
	return on and (t in OUT or (tanks_out and t in TANKS))



static func shed_out(kind: int) -> bool:
	return on and kind in OUT_SHEDS





static func price(t: int, base: float) -> float:
	if not t in ARMOUR or not (on or SkirmishBalance.economy_on()):
		return base
	return base * ARMOUR_K




static func first_settings() -> MapGen.Settings:
	var s: = MapGen.Settings.new()
	s.urban = true
	s.size = MapGen.Size.MEDIUM
	s.biome = MapGen.Biome.WINTER
	s.seed = MapGen.fresh_seed()
	s.fit()
	return s



static func step_size(s: MapGen.Settings) -> MapGen.Settings:
	var t: = s.duplicate()
	t.size = (t.size + 1) % 3
	t.fit()
	return t


static func step_biome(s: MapGen.Settings) -> MapGen.Settings:
	var t: = s.duplicate()
	t.biome = (t.biome + 1) % 3
	t.fit()
	return t



static func step_ring(s: MapGen.Settings) -> MapGen.Settings:
	var t: = s.duplicate()
	t.ring = (t.ring + 1) % 3
	t.fit()
	return t


static func new_seed(s: MapGen.Settings) -> MapGen.Settings:
	var t: = s.duplicate()
	t.seed = MapGen.fresh_seed()
	t.fit()
	return t



static func map_line(s: MapGen.Settings) -> String:
	if s == null:
		return "Drawing the map ..."
	return "%s. One big city, %.1f km across: towers and malls in the middle, works on the flanks, old towns at the edges%s." % [
		String(MapGen.BIOME_WORD[s.biome]).capitalize(), InfantryCity.across_km(s.size), 
		String(InfantryCity.RING_LINE[clampi(s.ring, 0, 2)])]



static func hulls_take_flags() -> bool:
	return not on
