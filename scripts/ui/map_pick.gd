class_name MapPick
extends RefCounted





















const CUSTOM: = -1



static func infantry() -> int:
	return TesterMenu.MAP_NAME.size()


static func is_infantry(m: int) -> bool:
	return m == infantry()



static func count() -> int:
	return infantry() + 1



static func is_generated(m: int) -> bool:
	return is_infantry(m) or m == TesterMenu.Map.NEWMAP



static func is_front(m: int) -> bool:
	return is_infantry(m) or TesterMenu.is_front(m)



static func offered(m: int) -> bool:
	if m == CUSTOM:
		return true
	if is_infantry(m):
		return InfantryMode.enabled and not MapGen.off
	if m < 0 or m >= TesterMenu.MAP_NAME.size():
		return false
	if m == TesterMenu.Map.AUTUMN and not Autumn.offered():
		return false
	if TesterMenu.FRONT_OF.has(m):
		return SandboxGround.offered(int(TesterMenu.FRONT_OF[m]))
	return true



static func step(m: int, d: int) -> int:
	var n: = count() + 1
	var at: = m + 1
	for i in n:
		at = wrapi(at + (1 if d >= 0 else -1), 0, n)
		if offered(at - 1):
			return at - 1
	return CUSTOM


static func name_of(m: int) -> String:
	if m == CUSTOM:
		return "CUSTOM"
	if is_infantry(m):
		return InfantryMode.CITY_WORD
	return String(TesterMenu.MAP_NAME[clampi(m, 0, TesterMenu.MAP_NAME.size() - 1)])



static func note_of(m: int) -> String:
	if m == CUSTOM:
		return ""
	if is_infantry(m):
		return "One big city on the map generator's ground, in its three seasons and three sizes. In RTS the "\
		+ "infantry mode with it: conquest, only men on foot take a flag, armour at twice the price, no air "\
		+ "and no heavy guns."
	return String(TesterMenu.MAP_NOTE[clampi(m, 0, TesterMenu.MAP_NOTE.size() - 1)])



static func plays(mode: int, m: int) -> bool:
	if m == CUSTOM:
		return true

	if mode == MatchConfig.Mode.CAMPAIGN or mode == MatchConfig.Mode.ROYALE:
		return false
	if is_front(m):
		return SandboxGround.fronted_mode(mode)

	if mode == MatchConfig.Mode.HUNT:
		return false
	var t: = MatchConfig.new()
	t.mode = mode
	configure(t, m, 0, "", false)
	return t.building_rate() > 0.0



const FRONT_MODES: = "RTS, BATTLE SANDBOX, THUMBNAIL STUDIO and SEARCH AND DESTROY"




static func size_field(m: int) -> String:
	if m == TesterMenu.Map.FARMS:
		return "farm_size"
	if m == TesterMenu.Map.VILLAGES:
		return "villages_size"
	if m == TesterMenu.Map.DESERT or m == TesterMenu.Map.GRASS or m == TesterMenu.Map.RIVERS:
		return "country_size"
	if m == TesterMenu.Map.WINTER or m == TesterMenu.Map.REALEAST:
		return "village_size"
	return ""



static func size_of(c: MatchConfig, m: int) -> int:
	var f: = size_field(m)
	return int(c.get(f)) if f != "" else 0




static func step_size(c: MatchConfig, m: int, d: int) -> void :
	var f: = size_field(m)
	if f != "":
		var top: = 2
		if m == TesterMenu.Map.REALEAST and EastTowns.offered:
			top = EastTowns.STEP_XL
		c.set(f, clampi(int(c.get(f)) + d, 0, top))




static func clear(c: MatchConfig) -> void :
	c.sandbox_ground = -1
	c.autumn = false
	c.desert_map = false
	c.desert_river = false
	c.city_assault = false
	c.soviet_city = false
	c.industrial_town = false
	c.capital = false
	c.real_east = false
	c.mapgen = ""
	c.infantry = false






static func configure(c: MatchConfig, m: int, size: int, code: = "", roll: = true) -> String:
	clear(c)
	if is_infantry(m):


		var s: = MapGen.from_code(code)
		if (s == null or not s.urban) and roll:
			s = MapGen.roll(InfantryMode.first_settings()).settings
		if s != null and s.urban:
			c.mapgen = s.code()
		SandboxGround.configure(c, SandboxGround.Ground.GENERATED, 0)
		c.infantry = true
		return c.mapgen
	match m:
		TesterMenu.Map.NEWMAP:



			var gs: = MapGen.from_code(code)
			if gs == null and roll:
				gs = SandboxGround.MAP_DOOR.fresh()
			if gs != null:
				c.mapgen = gs.code()
			SandboxGround.configure(c, SandboxGround.Ground.GENERATED, 0)
			return c.mapgen
		TesterMenu.Map.CITYWORKS:


			c.mapgen = WildFlank.CODE
			SandboxGround.configure(c, SandboxGround.Ground.GENERATED, 0)
			return c.mapgen
		TesterMenu.Map.CITY, TesterMenu.Map.FRONT, TesterMenu.Map.AUTUMN, TesterMenu.Map.DESERTMAP, \
		TesterMenu.Map.DESERTRIVER, TesterMenu.Map.SOVIET, TesterMenu.Map.INDUSTRIAL, TesterMenu.Map.CAPITAL, \
		TesterMenu.Map.REALAUTUMN:




			SandboxGround.configure(c, int(TesterMenu.FRONT_OF[m]), 0)
		TesterMenu.Map.VILLAGES:




			c.layout = MatchConfig.Layout.VILLAGES
			c.style = MatchConfig.Style.DESERT
			c.villages_size = size
		TesterMenu.Map.FARMS:




			c.layout = MatchConfig.Layout.FARMLAND
			c.style = MatchConfig.Style.SNOW
			c.farm_size = size
		TesterMenu.Map.RIVERS:




			c.layout = MatchConfig.Layout.RIVERS
			c.style = MatchConfig.Style.GRASS
			c.country_size = size
			c.scale_index = 0
		TesterMenu.Map.GRASS:



			c.layout = MatchConfig.Layout.COUNTRY
			c.style = MatchConfig.Style.GRASS
			c.country_size = size
			c.scale_index = 0
		TesterMenu.Map.DESERT:





			c.layout = MatchConfig.Layout.COUNTRY
			c.style = MatchConfig.Style.DESERT
			c.country_size = size
			c.scale_index = 0
		TesterMenu.Map.REALEAST:


			if EastTowns.is_step(size):
				SandboxGround.configure(c, SandboxGround.Ground.REAL_EAST, size)
				return c.mapgen



			c.layout = MatchConfig.Layout.TOWNS
			c.style = MatchConfig.Style.SNOW
			c.village_size = size
			c.real_east = true
		_:




			c.layout = MatchConfig.Layout.TOWNS
			c.style = MatchConfig.Style.SNOW
			c.village_size = size
	return ""
