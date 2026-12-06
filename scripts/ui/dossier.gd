class_name Dossier
extends CanvasLayer



















































signal corner_changed(taken: bool)




const MECH_SQUAD: = preload("res://scripts/ai/mech_squad.gd")
const SQUAD_DRILL: = preload("res://scripts/ai/squad_drill.gd")
const STANDING: = preload("res://scripts/ai/standing_order.gd")

const ASSAULT_PLAY: = preload("res://scripts/ai/assault_play.gd")

const AMMO: = preload("res://scripts/ui/ammo_readout.gd")


const HULL: = preload("res://scripts/ui/hull_readout.gd")
const HULL_CARD: = preload("res://scripts/ui/hull_card.gd")

const FIRE_CHIP: = preload("res://scripts/ui/fire_mission_chip.gd")

const DIRECT_STRIP: = preload("res://scripts/ui/direct_strip.gd")

const DETONATE_CHIP: = preload("res://scripts/ui/detonate_chip.gd")


const AMMO_CHIPS: = preload("res://scripts/ui/ammo_chips.gd")
const AMMO_ORDERS: = preload("res://scripts/ai/ammo_orders.gd")

const ATGM_TEAM: = preload("res://scripts/units/atgm_team.gd")

const RECON_TEAM: = preload("res://scripts/units/recon_team.gd")


const STATS_SHEET: = preload("res://scripts/ui/stats_sheet.gd")
const UNIT_STATS: = preload("res://scripts/ui/unit_stats.gd")

static var stats_on: = not UserArgs.args.has("--nostatsheet")

const MARGIN: = 16.0

const SEP: = 10.0
const REFRESH: = 0.2
const ROLL_REFRESH: = 1.0
const FEED_LIFE: = 6.0
const FEED_MAX: = 3
const LIST_MAX: = 9

const ARRIVE: = 0.22
const RISE: = 6.0

const ROSTER_W: = 236.0
const CARD_W: = 300.0
const ROLL_W: = 316.0
const ROW_H: = 20.0
const TAB_H: = 26.0


static var GLASS: = Color(0.016, 0.02, 0.025, 0.8)
static var GLASS_FOOT: = Color(0.0, 0.0, 0.0, 0.2)

static var GLASS_SHEEN: = Color(1.0, 1.0, 1.0, 0.045)
static var SHADOW: = Color(0.0, 0.0, 0.0, 0.22)
static var HAIR: = Color(1.0, 1.0, 1.0, 0.08)
static var TICK: = Color(1.0, 1.0, 1.0, 0.3)

const CUT: = 10.0






static var INK: = Color(0.955, 0.958, 0.955)
static var DIM: = Color(0.77, 0.79, 0.81)
static var MUTE: = Color(0.63, 0.66, 0.7)
static var FAINT: = Color(0.5, 0.53, 0.57)
static var GOLD: = Color(0.91, 0.78, 0.52)
static var GOLD_HI: = Color(1.0, 0.93, 0.76)

static var CALM: = Color(0.5, 0.8, 0.58)
static var WARN: = Color(0.98, 0.7, 0.36)
static var BAD: = Color(1.0, 0.5, 0.44)



enum Tone{CALM, QUIET, GOLD, WARN, BAD}



const PHOTO_TOOL: = {
	SoldierClass.Kind.RIFLEMAN: CommandLayer.Tool.RIFLEMAN, 
	SoldierClass.Kind.LMG: CommandLayer.Tool.GUNNER, 
	SoldierClass.Kind.MARKSMAN: CommandLayer.Tool.MARKSMAN, 
	SoldierClass.Kind.MEDIC: CommandLayer.Tool.MEDIC, 
	SoldierClass.Kind.SUPPORT: CommandLayer.Tool.RIFLEMAN, 
	SoldierClass.Kind.ROCKET: CommandLayer.Tool.ROCKET, 
	SoldierClass.Kind.DRONE: CommandLayer.Tool.DRONE, 
	SoldierClass.Kind.MORTAR: CommandLayer.Tool.MORTAR, 
	SoldierClass.Kind.MORTAR_AMMO: CommandLayer.Tool.MORTAR, 
	SoldierClass.Kind.ENGINEER: CommandLayer.Tool.ENGINEER, 
	SoldierClass.Kind.ATGM: CommandLayer.Tool.ATGM, 
	SoldierClass.Kind.ATGM_AMMO: CommandLayer.Tool.ATGM, 
	SoldierClass.Kind.SNIPER: CommandLayer.Tool.RECON, 
	SoldierClass.Kind.SPOTTER: CommandLayer.Tool.RECON, 
}

const CREW_PHOTO: = {

	Veterancy.CrewClass.ARMOUR: [CommandLayer.Tool.LEOPARD, CommandLayer.Tool.T90, 
		CommandLayer.Tool.T72], 
	Veterancy.CrewClass.CARRIER: [CommandLayer.Tool.BRADLEY, CommandLayer.Tool.BMP, 
		CommandLayer.Tool.TECHNICAL], 
	Veterancy.CrewClass.FIRES: [CommandLayer.Tool.ARTILLERY, CommandLayer.Tool.GRAD, 
		CommandLayer.Tool.TECHNICAL], 
	Veterancy.CrewClass.LIGHT: [CommandLayer.Tool.MAXXPRO, CommandLayer.Tool.KOZAK, 
		CommandLayer.Tool.TECHNICAL], 
	Veterancy.CrewClass.TRANSPORT: [CommandLayer.Tool.TRUCK, CommandLayer.Tool.TRUCK, 
		CommandLayer.Tool.TRUCK], 
	Veterancy.CrewClass.AIR: [CommandLayer.Tool.HIND, CommandLayer.Tool.HIND, 
		CommandLayer.Tool.HIND], 
}


const CREW_GLYPH: = [Vehicle.Kind.TANK, Vehicle.Kind.APC, Vehicle.Kind.ARTILLERY, 
	Vehicle.Kind.TECHNICAL, Vehicle.Kind.TRUCK, Vehicle.Kind.HIND]








const CROP: = {
	"": Rect2(0.34, 0.2, 0.335, 0.264), 
	"rifleman": Rect2(0.36, 0.2, 0.323, 0.254), 
	"gunner": Rect2(0.3, 0.19, 0.35, 0.275), 
	"medic": Rect2(0.35, 0.2, 0.322, 0.253), 
	"marksman": Rect2(0.32, 0.2, 0.35, 0.275), 
	"rpg": Rect2(0.34, 0.19, 0.348, 0.274), 
	"drone_op": Rect2(0.45, 0.21, 0.351, 0.276), 
	"engineer": Rect2(0.21, 0.22, 0.345, 0.27), 
	"mortar_team": Rect2(0.39, 0.19, 0.347, 0.273), 
	"atgm": Rect2(0.25, 0.19, 0.353, 0.277), 
	"recon": Rect2(0.11, 0.19, 0.347, 0.273), 
	"manpads": Rect2(0.42, 0.2, 0.323, 0.254), 
	"medevac": Rect2(0.39, 0.2, 0.336, 0.264), 
}
const CROP_HULL: = Rect2(0.09, 0.21, 0.81, 0.637)

static var enabled: = not UserArgs.args.has("--nodossier")


const SQUAD_CARD: = preload("res://scripts/ui/squad_card.gd")


const SQUAD_PIPS: = preload("res://scripts/ui/squad_pips.gd")
const COMMAND_STRIP: = preload("res://scripts/ui/command_strip.gd")


const HUD_LOOK: = preload("res://scripts/ui/hud_look.gd")
const SQUAD_DECK: = preload("res://scripts/ui/squad_deck.gd")
const FOOT_BAR: = preload("res://scripts/ui/foot_bar.gd")
const HUD_SIZE: = preload("res://scripts/ui/hud_size.gd")
const HOLD_WATCH: = preload("res://scripts/ui/hold_fire_watch.gd")

var command: Node = null
var game: Node = null

var _root: Control
var _col: VBoxContainer
var _feed: _Feed
var _card: _Card
var _roster: _Roster
var _tab: _Tab
var _roll: _Roll
var _squad: SQUAD_CARD = null
var _pips: SQUAD_PIPS = null

var _foot: FOOT_BAR = null
var _foot_t: = 0.0

var _foot_was: = false
var _foot_fast: = 0.0

var _edge_up: = false
var _orders: COMMAND_STRIP = null

var _rows_st: = {}
var _rows_t: = 99.0

var _flash_seen: = - INF
var _whole_was: = false
var _create: Control = null
var _squad_of: Squad = null

var _hull_card: HULL_CARD = null
var _fire_chip: FIRE_CHIP = null

var _smoke_chip: FIRE_CHIP = null

var _air_chip: FIRE_CHIP = null
var _direct: DIRECT_STRIP = null
var _detonate: DETONATE_CHIP = null
var _hulls: Array = []
var _fx: _Fx

var _parts: Array[_Part] = []

var _t: = 0.0
var _roll_t: = 0.0
var _men_t: = 1.0
var _one: Soldier = null
var _held: Array = []
var _feed_seen: = 0







static var feed_seen_exact: bool = not UserArgs.args.has("--oldfeedseen")
var _feed_seen_t: = 0.0

static var feed_reads: = 0


var _sheet: STATS_SHEET = null
var _stats_open: = false
var _sheet_sig: = 0
var _sheet_for: Object = null




static var caps_font: Font = null
static var name_font: Font = null
static var given_font: Font = null
static var num_font: Font = null
static var body_font: Font = null
static var time_font: Font = null
static var title_font: Font = null
static var _figures: = {}
static var _box: StyleBoxFlat = null

static var _thin: = {}
static var _tab_box: StyleBoxFlat = null


static func ui_look_changed() -> void :
	_box = null
	_thin.clear()
static var _photos: = {}

static var _crops: = {}




static func font(weight: int, opsz: = 14, track: = 0.0, tnum: = false) -> Font:
	var f: = MenuStyle.font(weight, opsz, track)
	if not tnum:
		return f
	var key: = "%d|%d|%.1f" % [weight, opsz, track]
	if not _figures.has(key):
		var v: = (f as FontVariation).duplicate() as FontVariation
		v.opentype_features = {TextServerManager.get_primary_interface().name_to_tag("tnum"): 1}
		_figures[key] = v
	return _figures[key]



static func type() -> void :
	if caps_font != null:
		return
	caps_font = font(620, 14, 1.0)
	name_font = font(720, 24, 0.0)
	given_font = font(360, 24, 0.0)
	num_font = font(560, 24, 0.0, true)
	body_font = font(440, 14, 0.0)
	time_font = font(520, 14, 0.0, true)
	title_font = font(660, 14, 2.0)








static var _warmed: = false


static func warm() -> void :
	if _warmed:
		return
	_warmed = true
	type()
	var chars: = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 .,:;/-+()'!?"\
	+ "—…“”"
	for pair in [[caps_font, [8, 9, 10, 11, 12, 13]], [name_font, [16, 17, 18]], 
			[given_font, [16, 17, 18]], [num_font, [12, 17, 20]], [body_font, [11]], 
			[time_font, [9, 10]], [title_font, [11]]]:
		for px in pair[1]:
			(pair[0] as Font).get_string_size(chars, HORIZONTAL_ALIGNMENT_LEFT, -1, px)


static func width(f: Font, s: String, px: int) -> float:
	return f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x



static func fit(f: Font, s: String, px: int, w: float) -> String:
	if width(f, s, px) <= w:
		return s
	var t: = s
	while t.length() > 1 and width(f, t + "…", px) > w:
		t = t.substr(0, t.length() - 1)
	return t.strip_edges() + "…"




static func words(c: CanvasItem, f: Font, at: Vector2, s: String, px: int, col: Color, 
		right: = false) -> float:
	if s == "":
		return 0.0
	var w: = width(f, s, px)
	c.draw_string(f, Vector2(at.x - w if right else at.x, at.y), s, HORIZONTAL_ALIGNMENT_LEFT, 
		-1, px, col)
	return w



static func typeset(s: String) -> String:
	return s.replace(" -- ", " — ").replace("--", "—")


static func tone_ink(t: int) -> Color:
	match t:
		Tone.GOLD:
			return GOLD
		Tone.WARN:
			return WARN
		Tone.BAD:
			return BAD
		Tone.QUIET:
			return MUTE
	return DIM




static func dot(c: CanvasItem, at: Vector2, t: int, a: = 1.0) -> void :
	var col: Color = WARN if t == Tone.WARN else (BAD if t == Tone.BAD else CALM)
	c.draw_circle(at, 5.2, Color(col, 0.15 * a), true, -1.0, true)
	c.draw_circle(at, 2.5, Color(col, a), true, -1.0, true)



static func stats_glyph(c: CanvasItem, m: Vector2, col: Color) -> void :
	for i in 3:
		var hgt: = 3.0 + 2.6 * float(i)
		var x: = m.x - 4.2 + 4.2 * float(i)
		c.draw_line(Vector2(x, m.y + 4.0), Vector2(x, m.y + 4.0 - hgt), col, 1.6, false)





static func tab_glass(c: CanvasItem, r: Rect2, lit: bool) -> void :

	if HUD_LOOK.on:
		HUD_LOOK.tile(c, r, HUD_LOOK.HOT if lit else HUD_LOOK.PLAIN)
		return
	if _tab_box == null:
		_tab_box = StyleBoxFlat.new()
		_tab_box.corner_radius_top_right = 7
		_tab_box.corner_detail = 1
		_tab_box.shadow_color = Color(0.0, 0.0, 0.0, 0.2)
		_tab_box.shadow_size = 10
		_tab_box.shadow_offset = Vector2(0.0, 2.0)
	_tab_box.bg_color = Color(GLASS, 0.8 if lit else 0.62)
	c.draw_style_box(_tab_box, r)









static var glass_guard: bool = not UserArgs.args.has("--oldglassguard")

static var glass_slivers: = 0

static var glass_sliver_log: bool = UserArgs.args.has("--glasssliverlog")







static func glass(c: CanvasItem, r: Rect2, hair: = GOLD, density: = 1.0) -> void :

	if HUD_LOOK.on:
		HUD_LOOK.pane(c, r, density, true)
		return
	if _box == null:
		_box = StyleBoxFlat.new()
		_box.bg_color = GLASS
		_box.corner_radius_top_right = int(CUT)
		_box.corner_detail = 1
		_box.shadow_color = SHADOW
		_box.shadow_size = 14
		_box.shadow_offset = Vector2(0.0, 3.0)
	var box: = _box
	if density != 1.0:
		if not _thin.has(density):
			var b: = _box.duplicate() as StyleBoxFlat
			b.bg_color = Color(GLASS, GLASS.a * density)
			b.shadow_color = Color(SHADOW, SHADOW.a * density)
			_thin[density] = b
		box = _thin[density]
	c.draw_style_box(box, r)

	if glass_guard and (r.size.x <= CUT + 0.5 or r.size.y < 1.0):
		glass_slivers += 1
		if glass_sliver_log and glass_slivers <= 12:
			var who: PackedStringArray = []
			for f: Dictionary in get_stack().slice(1, 5):
				who.append("%s:%d %s" % [String(f.get("source", "")).get_file(), int(f.get("line", 0)), String(f.get("function", ""))])
			print("[glass] a sliver %s drawn bare, from: %s" % [str(r), " < ".join(who)])
		return


	var lit: = clampf(r.size.y * 0.34, CUT + 4.0, 60.0)
	c.draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x - CUT, r.position.y), 
		Vector2(r.end.x, r.position.y + CUT), Vector2(r.end.x, r.position.y + lit), 
		Vector2(r.position.x, r.position.y + lit)]), PackedColorArray([GLASS_SHEEN, GLASS_SHEEN, 
		Color(GLASS_SHEEN, GLASS_SHEEN.a * (1.0 - CUT / lit)), Color(GLASS_SHEEN, 0.0), 
		Color(GLASS_SHEEN, 0.0)]))
	var k: = r.position.y + r.size.y * 0.3
	var foot: = Color(GLASS_FOOT, GLASS_FOOT.a * density)
	c.draw_polygon(PackedVector2Array([Vector2(r.position.x, k), Vector2(r.end.x, k), r.end, 
		Vector2(r.position.x, r.end.y)]), PackedColorArray([Color(GLASS_FOOT, 0.0), 
		Color(GLASS_FOOT, 0.0), foot, foot]))

	var y: = r.position.y + 0.5
	var x0: = r.position.x
	var x1: = r.end.x - CUT - 2.0
	c.draw_polyline_colors(PackedVector2Array([Vector2(x0, y), Vector2(lerpf(x0, x1, 0.35), y), 
		Vector2(x1, y)]), PackedColorArray([Color(hair, 0.66), Color(hair, 0.36), 
		Color(hair, 0.0)]), 1.0)


	var g: = 3.5
	var arm: = 7.0
	var tl: = r.position - Vector2(g, g)
	c.draw_line(tl, tl + Vector2(arm, 0.0), TICK, 1.2, true)
	c.draw_line(tl, tl + Vector2(0.0, arm), TICK, 1.2, true)
	var br: = r.end + Vector2(g, g)
	c.draw_line(br, br - Vector2(arm, 0.0), TICK, 1.2, true)
	c.draw_line(br, br - Vector2(0.0, arm), TICK, 1.2, true)






static func draw_row(c: CanvasItem, r: Rect2, row: Dictionary, hover: bool, rank_w: float) -> void :
	var mid: = r.position.y + r.size.y * 0.5
	var base: = roundf(mid + 4.0)
	var a: float = 0.5 if bool(row.get("gone", false)) else 1.0
	if hover:
		c.draw_rect(Rect2(r.position.x + 5.0, r.position.y + 1.0, r.size.x - 10.0, r.size.y - 2.0), 
			Color(1.0, 1.0, 1.0, 0.06))
		c.draw_rect(Rect2(r.position.x + 5.0, r.position.y + 4.0, 2.0, r.size.y - 8.0), 
			Color(INK, 0.9))
	var x: = r.position.x + 15.0
	var grade: = int(row.get("grade", 0))
	var air: = bool(row.get("air", false))
	if grade > 0 or air:
		RankInsignia.draw(c, Vector2(x + 7.0, mid), grade, int(row.get("faction", 0)), 10.0, 
			0.95 * a, air)
	x += 21.0
	var rank: = String(row.get("rank", ""))
	if rank != "":
		words(c, caps_font, Vector2(x, base - 0.5), rank, 10, 
			Color(GOLD if grade > 0 else MUTE, a))
	x += rank_w
	var right: = r.end.x - 15.0
	var glyph: = int(row.get("glyph", -1))
	if glyph >= 0:
		UnitBadge._glyph(c, Vector2(right - 5.0, mid), 4.4, glyph, bool(row.get("veh", false)), 
			Color(MUTE, 0.7 * a))
	right -= 20.0


	if row.has("load") and not bool(row.get("veh", false)):
		AMMO.draw_mark(c, Vector2(right - 7.0, mid - 4.5), float(row.get("load", 0.0)), 
			int(row.get("band", 0)), a)
		right -= 13.0
	var said: = String(row.get("word", ""))
	if said != "":
		right -= words(c, caps_font, Vector2(right, base - 0.5), said, 10, 
			Color(tone_ink(int(row.get("tone", Tone.QUIET))), a), true) + 10.0
	var nm: = fit(caps_font, String(row.get("name", "")), 13, right - x)
	words(c, caps_font, Vector2(x, base), nm, 13, Color(Color.WHITE if hover else INK, a))






static func draw_ladder(c: CanvasItem, names: Array, held: int, level: float, x0: float, 
		x1: float, y: float) -> void :
	var n: = names.size()
	if n < 2:
		return
	var xs: Array[float] = []
	for i in n:
		xs.append(lerpf(x0, x1, float(i) / float(n - 1)))
	var top: = n - 1
	var at: = clampf(level, 0.0, float(top))
	var g: = mini(int(floor(at)), top)
	var xf: float = x1 if g >= top else lerpf(xs[g], xs[g + 1], at - float(g))
	c.draw_line(Vector2(x0, y), Vector2(x1, y), Color(1.0, 1.0, 1.0, 0.13), 1.0)
	if xf > x0 + 0.5:
		c.draw_polyline_colors(PackedVector2Array([Vector2(x0, y), Vector2(xf, y)]), 
			PackedColorArray([Color(GOLD, 0.45), GOLD]), 1.6, true)

	var here: Color = GOLD_HI if held > 0 else INK
	for i in n:
		var m: = Vector2(xs[i], y)
		var s: = 3.3
		if i == held:
			c.draw_circle(m, 7.0, Color(here, 0.13), true, -1.0, true)
			s = 4.2
		var d: = PackedVector2Array([m + Vector2(0.0, - s), m + Vector2(s, 0.0), 
			m + Vector2(0.0, s), m + Vector2( - s, 0.0)])
		if i < held:
			c.draw_colored_polygon(d, Color(GOLD, 0.85))
		elif i == held:
			c.draw_colored_polygon(d, here)
		else:
			c.draw_colored_polygon(d, Color(0.03, 0.035, 0.04, 1.0))
			d.append(d[0])
			c.draw_polyline(d, Color(1.0, 1.0, 1.0, 0.3), 1.0, true)
	if g < top and at - float(g) > 0.02:
		c.draw_circle(Vector2(xf, y), 4.0, Color(GOLD, 0.22), true, -1.0, true)
		c.draw_circle(Vector2(xf, y), 1.7, GOLD_HI, true, -1.0, true)


	var ws: Array[float] = []
	for i in n:
		ws.append(width(caps_font, String(names[i]), 9))
	var all: = true
	for i in n - 1:
		var a: = ws[i] * (1.0 if i == 0 else 0.5)
		var b: = ws[i + 1] * (1.0 if i + 1 == top else 0.5)
		if a + b + 8.0 > xs[i + 1] - xs[i]:
			all = false
	for i in n:
		if not all and i != held and i != held + 1:
			continue
		var col: Color = (GOLD if held > 0 else DIM) if i == held\
		else (Color(GOLD, 0.5) if i < held else FAINT)
		var lx: float = xs[i] - ws[i] * 0.5
		if i == 0:
			lx = xs[i] - 3.3
		elif i == top:
			lx = xs[i] + 3.3 - ws[i]
		words(c, caps_font, Vector2(lx, y + 18.0), String(names[i]), 9, col)



static func rank_column(rows: Array) -> float:
	type()
	var w: = 0.0
	for row in rows:
		if row is Dictionary and not bool(row.get("head", false)):
			w = maxf(w, width(caps_font, String(row.get("rank", "")), 10))
	return w + 8.0 if w > 0.0 else 0.0




static func photo_for(rec: ServiceRecord, kind: int) -> Texture2D:
	if rec == null:
		return null
	var tool: = -1
	var hull: = rec.trade != ServiceRecord.Trade.INFANTRY or kind == SoldierClass.Kind.CREW
	if hull:
		var cc: int = Veterancy.CrewClass.AIR if rec.trade == ServiceRecord.Trade.AIR\
		else rec.crew_class
		if CREW_PHOTO.has(cc):
			tool = int(CREW_PHOTO[cc][clampi(rec.faction, 0, 2)])
	elif PHOTO_TOOL.has(kind):
		tool = int(PHOTO_TOOL[kind])
	if tool < 0:
		return null
	var key: = tool * 8 + rec.faction
	if not _photos.has(key):
		var path: = RtsSidebar.card_path(tool, rec.faction)
		var tex: Texture2D = load(path) as Texture2D if path != ""\
		and ResourceLoader.exists(path) else null
		_photos[key] = tex
		if tex != null:
			_crops[tex] = CROP_HULL if hull else CROP.get(path.get_file().get_basename(), CROP[""])
	return _photos[key]






class _Part:
	extends Control
	var age: = 99.0
	var hover: = -1

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_STOP
		focus_mode = Control.FOCUS_NONE
		size_flags_horizontal = Control.SIZE_SHRINK_BEGIN


	func arrive() -> void :
		if not visible:
			visible = true
			age = 0.0
			modulate.a = 0.0

	func lift() -> float:
		var e: = 1.0 - pow(1.0 - clampf(age / Dossier.ARRIVE, 0.0, 1.0), 3.0)
		return roundf((1.0 - e) * Dossier.RISE)

	func step(delta: float) -> void :
		if age >= Dossier.ARRIVE or not visible:
			return
		age += delta
		modulate.a = 1.0 - pow(1.0 - clampf(age / Dossier.ARRIVE, 0.0, 1.0), 3.0)
		queue_redraw()

	func _notification(what: int) -> void :
		if what == NOTIFICATION_MOUSE_EXIT and hover != -1:
			hover = -1
			mouse_default_cursor_shape = Control.CURSOR_ARROW
			queue_redraw()

	func _set_hover(i: int) -> void :
		if i == hover:
			return
		hover = i
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if i >= 0\
		else Control.CURSOR_ARROW
		queue_redraw()





class _Roster:
	extends _Part
	signal picked(body)
	var head: = ""
	var count: = 0

	var hulls: = 0
	var said: = ""
	var tone: int = Dossier.Tone.CALM
	var rows: Array = []
	var more: = 0
	var rank_w: = 0.0

	const TOP: = 31.0
	const FOOT: = 8.0



	func measure() -> void :
		Dossier.type()
		var n: = rows.size() + (1 if more > 0 else 0)
		var names: = 0.0
		var said_w: = 0.0
		var hull_w: = 0.0
		for row in rows:
			var sw: = String(row.get("word", ""))
			if bool(row.get("hull", false)):
				hull_w = maxf(hull_w, 48.0 + Dossier.width(Dossier.caps_font, String(row.get("name", "")), 
					12) + (Dossier.width(Dossier.caps_font, sw, 9) + 20.0 if sw != "" else 12.0)
					+ Dossier.HULL_CARD.BAR_W + 15.0)
				continue
			names = maxf(names, Dossier.width(Dossier.caps_font, String(row.get("name", "")), 13))
			if sw != "":
				said_w = maxf(said_w, Dossier.width(Dossier.caps_font, sw, 10) + 10.0)
		var marks: = false
		for row in rows:
			if (row as Dictionary).has("load"):
				marks = true
		var need: = maxf(36.0 + rank_w + names + said_w + 35.0 + 8.0 + (13.0 if marks else 0.0), 
			hull_w)
		custom_minimum_size = Vector2(clampf(need, Dossier.ROSTER_W, 340.0), 
			TOP + Dossier.ROW_H * n + FOOT)

	func _row_at(p: Vector2) -> int:
		var i: = int(floor((p.y - TOP) / Dossier.ROW_H))
		if i < 0 or i >= rows.size() or rows[i].get("body") == null:
			return -1
		return i

	func _gui_input(e: InputEvent) -> void :
		if e is InputEventMouseMotion:
			_set_hover(_row_at((e as InputEventMouseMotion).position))
		elif e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
			if (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
				var i: = _row_at((e as InputEventMouseButton).position)
				if i >= 0:
					picked.emit(rows[i].get("body"))
			accept_event()

	func _draw() -> void :
		Dossier.type()
		draw_set_transform(Vector2(0.0, lift()))
		var w: = size.x
		Dossier.glass(self, Rect2(Vector2.ZERO, size))
		var base: = 20.0
		var x: = 15.0
		if head != "":
			x += Dossier.words(self, Dossier.caps_font, Vector2(x, base), head, 9, Dossier.DIM)
			x += 8.0
			draw_line(Vector2(x + 0.5, base - 8.0), Vector2(x + 0.5, base + 1.0), 
				Color(1.0, 1.0, 1.0, 0.18), 1.0)
			x += 8.0
		if count > 0:
			x += Dossier.words(self, Dossier.caps_font, Vector2(x, base), 
				"%d MEN" % count if count != 1 else "1 MAN", 9, Dossier.MUTE)
		if hulls > 0:
			if count > 0:
				x += 8.0
				draw_line(Vector2(x + 0.5, base - 8.0), Vector2(x + 0.5, base + 1.0), 
					Color(1.0, 1.0, 1.0, 0.18), 1.0)
				x += 8.0
			Dossier.words(self, Dossier.caps_font, Vector2(x, base), 
				"%d HULLS" % hulls if hulls != 1 else "1 HULL", 9, Dossier.MUTE)
		if said != "":
			var sw: = Dossier.words(self, Dossier.caps_font, Vector2(w - 15.0, base), said, 9, 
				Dossier.tone_ink(tone) if tone >= Dossier.Tone.WARN else Dossier.MUTE, true)
			Dossier.dot(self, Vector2(w - 15.0 - sw - 8.0, base - 3.5), tone)
		draw_line(Vector2(15.0, TOP - 4.5), Vector2(w - 15.0, TOP - 4.5), Dossier.HAIR, 1.0)
		for i in rows.size():
			var rr: = Rect2(0.0, TOP + Dossier.ROW_H * i, w, Dossier.ROW_H)
			if bool(rows[i].get("hull", false)):
				Dossier.HULL_CARD.draw_hull_row(self, rr, rows[i], i == hover)
			else:
				Dossier.draw_row(self, rr, rows[i], i == hover, rank_w)
		if more > 0:
			Dossier.words(self, Dossier.caps_font, 
				Vector2(36.0 + rank_w, TOP + Dossier.ROW_H * rows.size() + 14.0), 
				"%d MORE" % more, 9, Dossier.FAINT)





class _Card:
	extends _Part
	signal watch

	signal atgm

	signal recon(which: int)

	signal orders(which: int)

	signal stats
	var vm: = {}


	var level: = -1.0
	var _id: = -1
	var _photo: _Photo
	var _face: _Face
	var _watch: = Rect2()
	var _atgm_btn: = Rect2()
	var _recon_btn: = Rect2()
	var _scope_btn: = Rect2()
	var _stats_btn: = Rect2()
	var _chips: Array = []

	const PAD: = 16.0

	const STATS_HOVER: = 10

	const RECON_HOVER: = 11
	const SCOPE_HOVER: = 12


	const ATGM_H: = 24.0


	const RECON_H: = 24.0
	const PHOTO: = Vector2(160.0, 104.0)

	const AMMO_H: = 22.0

	func _init() -> void :
		super ()
		_photo = _Photo.new()
		_photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_photo)
		_face = _Face.new()
		_face.card = self
		_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_face)

	func show_man(v: Dictionary) -> void :
		var id: = int(v.get("id", -1))
		if id != _id:
			_id = id
			level = float(v.get("level", 0.0))
		vm = v
		_photo.set_picture(v.get("photo") as Texture2D)
		custom_minimum_size = Vector2(Dossier.CARD_W, _height())
		_layout()
		queue_redraw()
		_face.queue_redraw()

	func _layout() -> void :
		var w: = custom_minimum_size.x
		_photo.position = Vector2(w - PHOTO.x - 1.0, 1.0 + lift())
		_photo.size = PHOTO
		_face.position = Vector2(0.0, lift())
		_face.size = custom_minimum_size

	func _deeds_top() -> float:
		return 152.0



	func _ammo_base() -> float:
		var n: int = (vm.get("deeds", []) as Array).size()
		return (_deeds_top() + 12.0 + 15.0 * float(n) + 10.0) if n > 0 else _deeds_top() + 8.0

	func _status_base() -> float:
		return _ammo_base() + (AMMO_H if vm.has("ammo") else 0.0)\
		+ (ATGM_H if vm.has("atgm") else 0.0) + (RECON_H if vm.has("recon") else 0.0)

	func _height() -> float:
		return _status_base() + 15.0 + (AMMO_CHIPS.ROW if vm.has("orders") else 0.0)

	func step(delta: float) -> void :
		var moving: = age < Dossier.ARRIVE
		super (delta)
		var to: = float(vm.get("level", 0.0))
		if absf(level - to) > 0.001:
			level = move_toward(level, to, delta * 1.6)
			moving = true
		if moving:
			_layout()
			_face.queue_redraw()

	func _gui_input(e: InputEvent) -> void :
		if e is InputEventMouseMotion:
			var mp: = (e as InputEventMouseMotion).position
			var ci: int = AMMO_CHIPS.at(_chips, mp)
			_set_hover(0 if _watch.has_point(mp) else (1 if _atgm_btn.has_point(mp)
				else (RECON_HOVER if _recon_btn.has_point(mp)
				else (SCOPE_HOVER if _scope_btn.has_point(mp)
				else (STATS_HOVER if _stats_btn.has_point(mp) else (2 + ci if ci >= 0 else -1))))))
			_face.queue_redraw()
		elif e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
			var bp: = (e as InputEventMouseButton).position
			if (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
				if _watch.has_point(bp):
					watch.emit()
				elif _stats_btn.has_point(bp):
					stats.emit()
				elif _atgm_btn.has_point(bp) and String((vm.get("atgm", {}) as Dictionary)
						.get("act", "")) != "":
					atgm.emit()
				elif _recon_btn.has_point(bp):
					recon.emit(0)
				elif _scope_btn.has_point(bp):
					recon.emit(1)
				elif AMMO_CHIPS.at(_chips, bp) >= 0:
					orders.emit(AMMO_CHIPS.at(_chips, bp))
			accept_event()


	func _notification(what: int) -> void :
		if what == NOTIFICATION_MOUSE_EXIT and _face != null:
			_face.queue_redraw()

	func _draw() -> void :
		draw_set_transform(Vector2(0.0, lift()))
		Dossier.glass(self, Rect2(Vector2.ZERO, size))


	func draw_face(c: CanvasItem) -> void :
		Dossier.type()
		var w: = size.x
		var p: = PAD
		var grade: = int(vm.get("grade", 0))
		var faction: = int(vm.get("faction", 0))
		var air: = bool(vm.get("air", false))
		var ins: = Vector2(p + 11.0, 38.0)
		if grade > 0 or air:
			RankInsignia.draw(c, ins, grade, faction, 22.0, 1.0, air)
		else:

			var s: = 5.0
			var d: = PackedVector2Array([ins + Vector2(0.0, - s), ins + Vector2(s, 0.0), 
				ins + Vector2(0.0, s), ins + Vector2( - s, 0.0), ins + Vector2(0.0, - s)])
			c.draw_polyline(d, Color(1.0, 1.0, 1.0, 0.22), 1.0, true)
		var x: = p + 35.0
		var room: = w - p - x


		var kx: = x
		var nick: = String(vm.get("nick", ""))
		if nick != "":
			kx += Dossier.words(c, Dossier.caps_font, Vector2(kx, 22.0), "“%s”" % nick, 9, 
				Dossier.GOLD)
		var kick: Array = vm.get("kicker", [])
		for i in kick.size():
			if i > 0 or nick != "":
				c.draw_line(Vector2(kx + 7.5, 14.0), Vector2(kx + 7.5, 23.0), 
					Color(1.0, 1.0, 1.0, 0.18), 1.0)
				kx += 15.0
			kx += Dossier.words(c, Dossier.caps_font, Vector2(kx, 22.0), String(kick[i]), 9, 
				Dossier.MUTE)



		var parts: Array = vm.get("name", [])
		var px: = 18
		while px > 12:
			var tw: = 0.0
			for q in parts:
				tw += Dossier.width(Dossier.name_font if q[1] else Dossier.given_font, String(q[0]), 
					px) + 5.0
			if tw - 5.0 <= room:
				break
			px -= 1
		var nx: = x
		for q in parts:
			nx += Dossier.words(c, Dossier.name_font if q[1] else Dossier.given_font, 
				Vector2(nx, 42.0), String(q[0]), px, Dossier.INK if q[1] else Dossier.DIM) + 5.0


		var rw: = Dossier.words(c, Dossier.caps_font, Vector2(x, 59.0), String(vm.get("rank", "")), 
			10, Dossier.GOLD if grade > 0 or air else Dossier.MUTE)
		Dossier.words(c, Dossier.time_font, Vector2(x + rw + 10.0, 59.0), String(vm.get("xp", "")), 
			10, Dossier.MUTE)

		_ladder(c, p + 4.0, w - p - 4.0, 78.0)


		var sx: = p
		for st in vm.get("stats", []):
			var nw: = Dossier.words(c, Dossier.num_font, Vector2(sx, 126.0), String(st[0]), 17, 
				Dossier.INK)
			var lw: = Dossier.words(c, Dossier.caps_font, Vector2(sx, 139.0), String(st[1]), 9, 
				Dossier.MUTE)
			sx += maxf(maxf(nw, lw) + 18.0, 50.0)
		var temper: = String(vm.get("temper", ""))
		if temper != "":
			Dossier.words(c, Dossier.caps_font, Vector2(w - p, 125.0), temper, 10, Dossier.DIM, true)
			Dossier.words(c, Dossier.caps_font, Vector2(w - p, 139.0), "TEMPER", 9, Dossier.MUTE, true)


		var deeds: Array = vm.get("deeds", [])
		var y: = _deeds_top()
		if not deeds.is_empty():
			c.draw_line(Vector2(p, y + 0.5), Vector2(w - p, y + 0.5), Dossier.HAIR, 1.0)
			for i in deeds.size():
				var b: = y + 17.0 + 15.0 * float(i)
				Dossier.words(c, Dossier.time_font, Vector2(p, b), String(deeds[i][0]), 9, 
					Dossier.FAINT)
				Dossier.words(c, Dossier.body_font, Vector2(p + 36.0, b), 
					Dossier.fit(Dossier.body_font, String(deeds[i][1]), 11, w - p - (p + 36.0)), 11, 
					Dossier.DIM if i == 0 else Dossier.MUTE)



		if vm.has("ammo"):
			var am: Dictionary = vm["ammo"]
			var ab: = _ammo_base()
			var aband: = int(am.get("band", 0))
			Dossier.AMMO.draw_near(c, am, Vector2(p, ab - Dossier.AMMO.CELL_H), Dossier.AMMO.cells_w(int(am.get("n", 0))))
			var acw: = Dossier.AMMO.draw_cells(c, Vector2(p, ab - Dossier.AMMO.CELL_H), 
				int(am.get("n", 0)), int(am.get("full", 0)), float(am.get("frac", 0.0)), aband)
			Dossier.words(c, Dossier.caps_font, Vector2(p + acw + 10.0, ab - 1.0), 
				String(am.get("word", "")), 10, Dossier.WARN if bool(am.get("hold", false)) else Dossier.AMMO.near_ink(am, Dossier.AMMO.word_ink(aband)))
			var arw: = Dossier.words(c, Dossier.caps_font, Vector2(w - p, ab - 1.0), "ROUNDS", 9, 
				Dossier.MUTE, true)
			Dossier.words(c, Dossier.num_font, Vector2(w - p - arw - 5.0, ab), 
				str(int(am.get("rounds", 0))), 12, Dossier.DIM, true)



		_atgm_btn = Rect2()
		if vm.has("atgm"):
			var ag: Dictionary = vm["atgm"]
			var gb: = _status_base() - 22.0
			var n: = int(ag.get("missiles", 0))
			for i in 2:
				var cell: = Rect2(p + float(i) * 13.0, gb - 9.0, 9.0, 9.0)
				if i < n:
					c.draw_rect(cell, Color(Dossier.INK, 0.85))
				else:
					c.draw_rect(cell, Color(1.0, 1.0, 1.0, 0.28), false, 1.0)
			Dossier.words(c, Dossier.caps_font, Vector2(p + 34.0, gb), String(ag.get("word", "")), 
				10, Dossier.DIM)
			var act: = String(ag.get("act", ""))
			if act != "":
				var lit_a: = hover == 1
				var ink_a: Color = Dossier.INK if lit_a else Dossier.MUTE
				var aw: = Dossier.words(c, Dossier.caps_font, Vector2(w - p, gb), act, 9, ink_a, true)
				StanceMenu.glyph(c, StanceMenu.SET_UP if act == "SET UP" else StanceMenu.PACK_UP, 
					Vector2(w - p - aw - 12.0, gb - 3.5), 5.5, ink_a, 1.2)
				_atgm_btn = Rect2(w - p - aw - 22.0, gb - 15.0, aw + 22.0 + p, 22.0)
				if lit_a:
					c.draw_line(Vector2(w - p - aw, gb + 3.5), Vector2(w - p, gb + 3.5), 
						Color(ink_a, 0.6), 1.0)


		_recon_btn = Rect2()
		_scope_btn = Rect2()
		if vm.has("recon"):
			var rc_v: Dictionary = vm["recon"]
			var rc_b: = _status_base() - 22.0
			var rc_hidden: = bool(rc_v.get("stealth", false))
			var rc_word: = String(rc_v.get("word", ""))
			StanceMenu.glyph(c, StanceMenu.STEALTH if rc_hidden else StanceMenu.OPEN_FIRE, 
				Vector2(p + 5.0, rc_b - 3.5), 5.0, Color(Dossier.DIM, 0.9), 1.1)
			Dossier.words(c, Dossier.caps_font, Vector2(p + 16.0, rc_b), rc_word, 10, 
				Dossier.WARN if rc_word == "SPOTTED" else Dossier.DIM)
			if bool(rc_v.get("ours", false)):
				var rc_x: = w - p
				if bool(rc_v.get("scope", false)):
					var rc_lit_s: = hover == SCOPE_HOVER
					var rc_ink_s: Color = Dossier.INK if rc_lit_s else Dossier.MUTE
					var rc_sw: = Dossier.words(c, Dossier.caps_font, Vector2(rc_x, rc_b), "SCOPE", 9, rc_ink_s, 
						true)
					StanceMenu.glyph(c, StanceMenu.SCOPE, Vector2(rc_x - rc_sw - 11.0, rc_b - 3.5), 5.0, 
						rc_ink_s, 1.1)
					_scope_btn = Rect2(rc_x - rc_sw - 20.0, rc_b - 15.0, rc_sw + 20.0 + p, 22.0)
					if rc_lit_s:
						c.draw_line(Vector2(rc_x - rc_sw, rc_b + 3.5), Vector2(rc_x, rc_b + 3.5), 
							Color(rc_ink_s, 0.6), 1.0)
					rc_x -= rc_sw + 30.0
				var rc_act: = "OPEN FIRE" if rc_hidden else "STEALTH"
				var rc_lit: = hover == RECON_HOVER
				var rc_ink: Color = Dossier.INK if rc_lit else Dossier.MUTE


				var aw: = Dossier.words(c, Dossier.caps_font, Vector2(rc_x, rc_b), rc_act, 9, rc_ink, true)
				StanceMenu.glyph(c, StanceMenu.OPEN_FIRE if rc_hidden else StanceMenu.STEALTH, 
					Vector2(rc_x - aw - 11.0, rc_b - 3.5), 5.0, rc_ink, 1.1)
				_recon_btn = Rect2(rc_x - aw - 20.0, rc_b - 15.0, aw + 22.0, 22.0)
				if rc_lit:
					c.draw_line(Vector2(rc_x - aw, rc_b + 3.5), Vector2(rc_x, rc_b + 3.5), 
						Color(rc_ink, 0.6), 1.0)

		var sb: = _status_base()
		var t: = int(vm.get("tone", Dossier.Tone.CALM))
		Dossier.dot(c, Vector2(p + 3.0, sb - 3.5), t)
		var sw: = Dossier.words(c, Dossier.caps_font, Vector2(p + 13.0, sb), String(vm.get("word", "")), 
			10, Dossier.BAD if t == Dossier.Tone.BAD else Dossier.DIM)
		var note: = String(vm.get("note", ""))
		if note != "":
			Dossier.words(c, Dossier.caps_font, Vector2(p + 13.0 + sw + 10.0, sb), note, 10, 
				Dossier.WARN)



		var on: = bool(vm.get("watching", false))
		var lit: = hover == 0
		var ink: Color = Dossier.INK if lit or on else Dossier.MUTE
		var ww: = Dossier.words(c, Dossier.caps_font, Vector2(w - p, sb), 
			"WATCHING" if on else "WATCH", 9, ink, true)
		_eye(c, Vector2(w - p - ww - 11.0, sb - 3.5), ink)
		_watch = Rect2(w - p - ww - 22.0, sb - 15.0, ww + 22.0 + p, 22.0)

		_stats_btn = Rect2()
		if bool(vm.get("sheet", false)):
			var open: = bool(vm.get("sheet_open", false))
			var lit_s: = hover == STATS_HOVER
			var ink_s: Color = Dossier.INK if lit_s or open else Dossier.MUTE
			var right_s: = _watch.position.x - 4.0
			var sw2: = Dossier.words(c, Dossier.caps_font, Vector2(right_s, sb), "STATS", 9, ink_s, true)
			Dossier.stats_glyph(c, Vector2(right_s - sw2 - 10.0, sb - 3.5), ink_s)
			_stats_btn = Rect2(right_s - sw2 - 20.0, sb - 15.0, sw2 + 22.0, 22.0)
			if lit_s or open:
				c.draw_line(Vector2(right_s - sw2, sb + 3.5), Vector2(right_s, sb + 3.5), 
					Color(ink_s, 0.6), 1.0)

		var ords: Dictionary = vm.get("orders", {})
		_chips = AMMO_CHIPS.rects(p, w - p, sb + 12.0) if not ords.is_empty() else []
		if not ords.is_empty():
			AMMO_CHIPS.draw(c, _chips, ords, hover - 2 if hover >= 2 else -1)
		if lit:
			c.draw_line(Vector2(w - p - ww, sb + 3.5), Vector2(w - p, sb + 3.5), Color(ink, 0.6), 1.0)


	func _ladder(c: CanvasItem, x0: float, x1: float, y: float) -> void :
		Dossier.draw_ladder(c, vm.get("ladder", []), int(vm.get("grade", 0)), level, x0, x1, y)

	static func _eye(c: CanvasItem, m: Vector2, col: Color) -> void :
		var up: = PackedVector2Array()
		var dn: = PackedVector2Array()
		for k in 9:
			var u: = lerpf(-1.0, 1.0, float(k) / 8.0)
			up.append(m + Vector2(u * 5.6, - (1.0 - u * u) * 3.4))
			dn.append(m + Vector2(u * 5.6, (1.0 - u * u) * 3.4))
		c.draw_polyline(up, col, 1.1, true)
		c.draw_polyline(dn, col, 1.1, true)
		c.draw_circle(m, 1.7, col, true, -1.0, true)





class _Photo:
	extends Control
	var tex: Texture2D = null

	var region: Rect2 = Dossier.CROP[""]
	static var _mat: ShaderMaterial = null

	func set_picture(t: Texture2D) -> void :
		if t == tex:
			return
		tex = t
		if _mat == null:
			var sh: = Shader.new()
			sh.code = "\nshader_type canvas_item;\nrender_mode unshaded;\nuniform vec4 region = vec4(0.0, 0.0, 1.0, 1.0);\nuniform vec2 px = vec2(178.0, 120.0);\nuniform float cut = 10.0;\nuniform float keep = 0.22;\nuniform vec3 tone : source_color = vec3(1.0, 0.91, 0.77);\nuniform float strength = 0.6;\nvoid fragment() {\n\tvec2 l = (UV - region.xy) / region.zw;\n\tvec4 c = COLOR;\n\tfloat y = dot(c.rgb, vec3(0.299, 0.587, 0.114));\n\tvec3 g = mix(vec3(y) * tone, c.rgb, keep);\n\tfloat a = smoothstep(0.0, 0.6, l.x) * (1.0 - smoothstep(0.34, 1.0, l.y));\n\tvec2 p = l * px;\n\ta *= step(p.x, px.x - cut + p.y);\n\tCOLOR = vec4(g, c.a * a * strength);\n}\n"



















			_mat = ShaderMaterial.new()
			_mat.shader = sh
			_mat.set_shader_parameter("cut", Dossier.CUT - 1.0)
		region = Dossier._crops.get(t, Dossier.CROP[""])
		_mat.set_shader_parameter("region", Vector4(region.position.x, region.position.y, 
			region.size.x, region.size.y))
		material = _mat
		visible = tex != null
		queue_redraw()

	func _draw() -> void :
		if tex == null:
			return
		_mat.set_shader_parameter("px", size)
		var ts: = tex.get_size()
		draw_texture_rect_region(tex, Rect2(Vector2.ZERO, size), Rect2(region.position * ts, 
			region.size * ts))


class _Face:
	extends Control
	var card: _Card = null

	func _draw() -> void :
		if card != null:
			card.draw_face(self)





class _Roll:
	extends _Part
	signal picked(who)
	signal closed
	var sums: Array = []
	var list: _RollList

	const TOP: = 82.0
	const FOOT: = 10.0

	func _init() -> void :
		super ()
		list = _RollList.new()
		list.roll = self
		list.position = Vector2(0.0, TOP)
		add_child(list)

	func show_rows(rows: Array, counts: Array, room: float) -> void :
		sums = counts
		list.rows = rows
		list.rank_w = Dossier.rank_column(rows)
		var h: = minf(list.content_h(), maxf(room - TOP - FOOT, 80.0))
		list.size = Vector2(Dossier.ROLL_W, h)
		list.scroll = clampf(list.scroll, 0.0, maxf(list.content_h() - h, 0.0))
		custom_minimum_size = Vector2(Dossier.ROLL_W, TOP + h + FOOT)
		queue_redraw()
		list.queue_redraw()

	func step(delta: float) -> void :
		super (delta)
		list.position.y = TOP + lift()

	func _close_rect() -> Rect2:
		return Rect2(size.x - 36.0, 6.0, 30.0, 26.0)

	func _gui_input(e: InputEvent) -> void :
		if e is InputEventMouseMotion:
			_set_hover(0 if _close_rect().has_point((e as InputEventMouseMotion).position) else -1)
		elif e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
			if (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT\
			and _close_rect().has_point((e as InputEventMouseButton).position):
				closed.emit()
			accept_event()

	func _draw() -> void :
		Dossier.type()
		draw_set_transform(Vector2(0.0, lift()))
		var w: = size.x
		Dossier.glass(self, Rect2(Vector2.ZERO, size))
		Dossier.words(self, Dossier.title_font, Vector2(16.0, 25.0), "YOUR MEN", 11, Dossier.INK)

		var m: = _close_rect().get_center() + Vector2(0.0, -1.0)
		var col: Color = Dossier.INK if hover == 0 else Dossier.MUTE
		draw_line(m + Vector2(-4.0, -4.0), m + Vector2(4.0, 4.0), col, 1.3, true)
		draw_line(m + Vector2(-4.0, 4.0), m + Vector2(4.0, -4.0), col, 1.3, true)

		var x: = 16.0
		for k in sums.size():
			var n: = int(sums[k][0])
			var red: bool = String(sums[k][1]) == "FALLEN" and n > 0
			var nw: = Dossier.words(self, Dossier.num_font, Vector2(x, 55.0), str(n), 17, 
				Color(Dossier.BAD, 0.9) if red else (Dossier.INK if n > 0 else Dossier.FAINT))
			var lw: = Dossier.words(self, Dossier.caps_font, Vector2(x, 69.0), String(sums[k][1]), 9, 
				Dossier.MUTE)
			x += maxf(nw, lw) + 22.0
		draw_line(Vector2(16.0, TOP - 3.5), Vector2(w - 16.0, TOP - 3.5), Dossier.HAIR, 1.0)


class _RollList:
	extends Control
	var roll: _Roll = null
	var rows: Array = []
	var rank_w: = 0.0
	var scroll: = 0.0
	var hover: = -1

	const HEAD_H: = 30.0

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_STOP
		clip_contents = true

	func _h(row: Dictionary) -> float:
		return HEAD_H if bool(row.get("head", false)) else Dossier.ROW_H

	func content_h() -> float:
		var h: = 4.0
		for row in rows:
			h += _h(row)
		return h

	func _row_at(p: Vector2) -> int:
		var y: = 2.0 - scroll
		for i in rows.size():
			var h: = _h(rows[i])
			if p.y >= y and p.y < y + h:
				var r: Dictionary = rows[i]
				return i if r.get("body") != null or r.get("hull") != null else -1
			y += h
		return -1

	func _gui_input(e: InputEvent) -> void :
		if e is InputEventMouseMotion:
			var i: = _row_at((e as InputEventMouseMotion).position)
			if i != hover:
				hover = i
				mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if i >= 0\
				else Control.CURSOR_ARROW
				queue_redraw()
		elif e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
			var mb: = e as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				var span: = maxf(content_h() - size.y, 0.0)
				var f: float = mb.factor if mb.factor > 0.0 else 1.0
				scroll = clampf(scroll + (-1.0 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0)
					* Dossier.ROW_H * 2.0 * f, 0.0, span)
				queue_redraw()
			elif mb.button_index == MOUSE_BUTTON_LEFT:
				var i: = _row_at(mb.position)
				if i >= 0:
					var r: Dictionary = rows[i]
					roll.picked.emit(r.get("body") if r.get("body") != null else r.get("hull"))
			accept_event()

	func _notification(what: int) -> void :
		if what == NOTIFICATION_MOUSE_EXIT and hover != -1:
			hover = -1
			mouse_default_cursor_shape = Control.CURSOR_ARROW
			queue_redraw()

	func _draw() -> void :
		Dossier.type()
		var w: = size.x
		var y: = 2.0 - scroll
		for i in rows.size():
			var r: Dictionary = rows[i]
			var h: = _h(r)
			if y + h >= 0.0 and y <= size.y:
				if bool(r.get("head", false)):
					var b: = y + h - 9.0
					var hx: = 16.0 + Dossier.words(self, Dossier.caps_font, Vector2(16.0, b), 
						String(r.get("text", "")), 9, Dossier.DIM)
					var sub: = String(r.get("sub", ""))
					if sub != "":
						draw_line(Vector2(hx + 8.5, b - 8.0), Vector2(hx + 8.5, b + 1.0), 
							Color(1.0, 1.0, 1.0, 0.18), 1.0)
						Dossier.words(self, Dossier.caps_font, Vector2(hx + 17.0, b), sub, 9, 
							Dossier.MUTE)
					var said: = String(r.get("word", ""))
					if said != "":
						var t: = int(r.get("tone", Dossier.Tone.CALM))
						var sw: = Dossier.words(self, Dossier.caps_font, Vector2(w - 16.0, b), said, 9, 
							Dossier.tone_ink(t) if t >= Dossier.Tone.WARN else Dossier.MUTE, true)
						Dossier.dot(self, Vector2(w - 16.0 - sw - 8.0, b - 3.5), t)
					draw_line(Vector2(16.0, y + h - 3.5), Vector2(w - 16.0, y + h - 3.5), 
						Dossier.HAIR, 1.0)
				else:
					Dossier.draw_row(self, Rect2(1.0, y, w - 2.0, h), r, i == hover, rank_w)
			y += h

		var span: = content_h() - size.y
		if span > 1.0:
			if scroll > 1.0:
				draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, 18), 
					Vector2(0, 18)]), PackedColorArray([Color(0.01, 0.012, 0.015, 0.8), 
					Color(0.01, 0.012, 0.015, 0.8), Color(0.01, 0.012, 0.015, 0.0), 
					Color(0.01, 0.012, 0.015, 0.0)]))
			if scroll < span - 1.0:
				draw_polygon(PackedVector2Array([Vector2(0, size.y - 18), Vector2(w, size.y - 18), 
					Vector2(w, size.y), Vector2(0, size.y)]), PackedColorArray([
					Color(0.01, 0.012, 0.015, 0.0), Color(0.01, 0.012, 0.015, 0.0), 
					Color(0.01, 0.012, 0.015, 0.8), Color(0.01, 0.012, 0.015, 0.8)]))

			var th: = maxf(size.y * size.y / content_h(), 18.0)
			var ty: = (size.y - th) * scroll / span
			draw_rect(Rect2(w - 5.0, ty + 2.0, 2.0, th - 4.0), Color(1.0, 1.0, 1.0, 0.22))




class _Tab:
	extends _Part
	signal pressed
	var count: = 0
	var open: = false

	func measure() -> void :
		Dossier.type()
		var w: = 36.0 + Dossier.width(Dossier.caps_font, "MEN", 9) + 8.0\
		+ Dossier.width(Dossier.num_font, str(count), 12) + 13.0
		custom_minimum_size = Vector2(roundf(w), Dossier.TAB_H)

	func _gui_input(e: InputEvent) -> void :
		if e is InputEventMouseMotion:
			_set_hover(0)
		elif e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
			if (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
				pressed.emit()
			accept_event()

	func _draw() -> void :
		Dossier.type()
		var lit: = hover == 0 or open
		Dossier.tab_glass(self, Rect2(Vector2.ZERO, size), lit)
		var ink: Color = Dossier.INK if lit else Dossier.DIM
		_men(self, Vector2(18.0, size.y * 0.5 + 1.0), ink)
		var x: = 36.0
		var base: = roundf(size.y * 0.5 + 4.0)
		x += Dossier.words(self, Dossier.caps_font, Vector2(x, base - 0.5), "MEN", 9, ink) + 8.0
		Dossier.words(self, Dossier.num_font, Vector2(x, base + 0.5), str(count), 12, Dossier.INK)
		if open:
			draw_line(Vector2(10.0, size.y - 0.5), Vector2(size.x - 10.0, size.y - 0.5), 
				Color(Dossier.INK, 0.7), 1.0)


	static func _men(c: CanvasItem, m: Vector2, col: Color) -> void :
		for s in [[Vector2(-5.2, -1.2), 0.8, 0.55], [Vector2(5.2, -1.2), 0.8, 0.55], 
				[Vector2(0.0, 0.0), 1.0, 1.0]]:
			var o: Vector2 = m + (s[0] as Vector2)
			var k: float = s[1]
			var a: float = s[2]
			var ink: = Color(col, col.a * a)
			c.draw_circle(o + Vector2(0.0, -3.4 * k), 2.1 * k, ink, true, -1.0, true)
			c.draw_arc(o + Vector2(0.0, 4.4 * k), 4.3 * k, PI * 1.12, PI * 1.88, 10, ink, 
				1.6 * k, true)







class _Feed:
	extends Control
	var lines: Array = []

	const LINE: = 25.0

	func _draw() -> void :
		Dossier.type()
		var now: = Time.get_ticks_msec() * 0.001
		for i in lines.size():
			var e: Array = lines[i]
			var age: float = now - float(e[0])
			var a_in: = 1.0 - pow(1.0 - clampf(age / 0.28, 0.0, 1.0), 3.0)
			var a: = a_in * clampf((Dossier.FEED_LIFE - age) / 0.8, 0.0, 1.0)
			if a <= 0.01:
				continue
			var kind: = int(e[2])
			var col: Color = Dossier.GOLD if kind == 0 else (Dossier.BAD if kind == 2
				else Dossier.DIM)
			var parts: = String(e[1]).split("  ·  ")
			var head: = parts[0] if parts.size() > 1 else ""
			var rest: Array = Array(parts.slice(1)) if parts.size() > 1 else Array(parts)
			var tw: = 0.0
			if head != "":
				tw += Dossier.width(Dossier.caps_font, head, 9) + 12.0
			for j in rest.size():
				tw += Dossier.width(Dossier.caps_font, String(rest[j]), 10) + (12.0 if j > 0 else 0.0)
			var x: = -10.0 * (1.0 - a_in)
			var y: = float(i) * LINE
			var h: = LINE - 5.0
			var solid: = Color(0.012, 0.015, 0.018, 0.74 * a)
			var clear: = Color(0.012, 0.015, 0.018, 0.0)
			draw_rect(Rect2(x, y, tw + 26.0, h), solid)
			draw_polygon(PackedVector2Array([Vector2(x + tw + 26.0, y), Vector2(x + tw + 86.0, y), 
				Vector2(x + tw + 86.0, y + h), Vector2(x + tw + 26.0, y + h)]), 
				PackedColorArray([solid, clear, clear, solid]))
			draw_rect(Rect2(x, y, 2.0, h), Color(col, 0.95 * a))
			var b: = y + 14.0
			var tx: = x + 12.0
			if head != "":
				tx += Dossier.words(self, Dossier.caps_font, Vector2(tx, b - 0.5), head, 9, 
					Color(col, a)) + 12.0
			for j in rest.size():
				if j > 0:
					draw_circle(Vector2(tx + 5.0, b - 3.5), 1.3, Color(Dossier.FAINT, a), true, -1.0, 
						true)
					tx += 12.0
				tx += Dossier.words(self, Dossier.caps_font, Vector2(tx, b), String(rest[j]), 10, 
					Color(Dossier.INK, a))




class _Fx:
	extends Control
	var d: Dossier = null
	func _draw() -> void :
		if d == null:
			return
		d.draw_flashes(self)






func used_rect() -> Rect2:
	if _col == null or not visible or not _col.is_visible_in_tree():
		return Rect2()
	var r: = _col.get_global_rect()
	if _sheet != null and _sheet.visible:
		r = r.merge(_sheet.get_global_rect())


	if roll_in_rect and _roll != null and _roll.visible:
		r = r.merge(_roll.get_global_rect())
	return r


func _ready() -> void :
	layer = 11
	type()
	if enabled and Veterancy.enabled:
		warm()
	_root = Control.new()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_root)

	_fx = _Fx.new()
	_fx.d = self
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE

	ScreenFit.allow_off(_fx)
	_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(_fx)

	_col = VBoxContainer.new()
	_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_col.alignment = BoxContainer.ALIGNMENT_END
	_col.add_theme_constant_override("separation", int(SEP))
	_col.anchor_left = 0.0
	_col.anchor_right = 0.0
	_col.anchor_top = 1.0
	_col.anchor_bottom = 1.0
	_col.offset_left = MARGIN
	_col.offset_right = MARGIN + CARD_W
	_col.offset_top = - MARGIN
	_col.offset_bottom = - MARGIN
	_col.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_root.add_child(_col)

	_feed = _Feed.new()
	_feed.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_col.add_child(_feed)


	_fire_chip = FIRE_CHIP.new()
	_fire_chip.pressed.connect(_fire_mission)

	_fire_chip.ceased.connect(_fire_cease)
	_col.add_child(_fire_chip)

	_smoke_chip = FIRE_CHIP.new()
	_smoke_chip.pressed.connect(_smoke_press)
	_col.add_child(_smoke_chip)

	_air_chip = FIRE_CHIP.new()
	_air_chip.pressed.connect(_air_press)
	_col.add_child(_air_chip)

	_direct = DIRECT_STRIP.new()
	_direct.pressed.connect(_direct_press)
	_col.add_child(_direct)

	_orders = COMMAND_STRIP.new()
	_orders.given.connect(_rows_given)
	_col.add_child(_orders)

	_detonate = DETONATE_CHIP.new()
	_detonate.pressed.connect(_detonate_press)
	_col.add_child(_detonate)

	_card = _Card.new()
	_card.watch.connect(_watch)
	_card.atgm.connect(_atgm_order)
	_card.recon.connect(_recon_order)
	_card.orders.connect(_man_orders)
	_card.stats.connect(_toggle_stats)
	_col.add_child(_card)

	_hull_card = HULL_CARD.new()
	_hull_card.watch.connect(_watch_hull)
	_hull_card.orders.connect(_hull_orders)
	_hull_card.stats.connect(_toggle_stats)
	_hull_card.land.connect(_hull_land)
	_hull_card.auto_build.connect(_hull_auto)
	_hull_card.dismount.connect(_hull_dismount)
	_hull_card.visible = false
	_col.add_child(_hull_card)

	_roster = _Roster.new()
	_roster.picked.connect(_pick)
	_col.add_child(_roster)

	_squad = SQUAD_CARD.new()
	_squad.picked.connect(_pick)
	_squad.team_picked.connect(_pick_team)
	_squad.lead.connect(_squad_lead)
	_squad.shape.connect(_squad_shape)
	_squad.disband.connect(_squad_disband)
	_squad.standing.connect(_squad_standing)
	_squad.orders.connect(_squad_orders)
	_squad.ride.connect(_squad_ride)
	_squad.detach.connect(_squad_detach)
	_col.add_child(_squad)

	_pips = SQUAD_DECK.new() if HUD_LOOK.on else SQUAD_PIPS.new()
	_pips.picked.connect(_pick)
	_pips.team_picked.connect(_pick_team)
	_pips.lead.connect(_squad_lead)
	_pips.shape.connect(_squad_shape)
	_pips.disband.connect(_squad_disband)
	_pips.standing.connect(_squad_standing)
	_pips.orders.connect(_squad_orders)
	_pips.ride.connect(_squad_ride)
	_pips.detach.connect(_squad_detach)
	_pips.given.connect(_rows_given)
	_pips.play.connect(_squad_play)
	_col.add_child(_pips)

	_create = SQUAD_CARD.CreateChip.new()
	_create.pressed.connect(_create_squad)
	_create.measure()
	_col.add_child(_create)

	_tab = _Tab.new()
	_tab.pressed.connect(_toggle_roll)
	_col.add_child(_tab)

	_roll = _Roll.new()
	_roll.picked.connect(_pick)
	_roll.closed.connect(_toggle_roll)

	_roll.anchor_left = 0.0
	_roll.anchor_right = 0.0
	_roll.anchor_top = 1.0
	_roll.anchor_bottom = 1.0
	_roll.offset_left = MARGIN
	_roll.offset_right = MARGIN + ROLL_W
	_roll.offset_top = - MARGIN - TAB_H - SEP
	_roll.offset_bottom = - MARGIN - TAB_H - SEP
	_roll.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_root.add_child(_roll)
	_parts = [_card, _roster, _tab, _roll]

	_sheet = STATS_SHEET.new()
	_sheet.closed.connect(_toggle_stats)
	_sheet.visible = false
	_root.add_child(_sheet)

	if HUD_LOOK.on:
		_foot = FOOT_BAR.new()
		_foot.given.connect(_rows_given)
		_foot.play.connect(_squad_play)
		add_child(_foot)

		add_child(HUD_SIZE.new())

	_tab.measure()
	_hide_all()


func _hide_all() -> void :
	_card.visible = false
	_hull_card.visible = false
	if _fire_chip != null:
		_fire_chip.visible = false
	if _smoke_chip != null:
		_smoke_chip.visible = false
	if _air_chip != null:
		_air_chip.visible = false
	if _direct != null:
		_direct.visible = false
	if _detonate != null:
		_detonate.visible = false
	_roster.visible = false
	if _squad != null:
		_squad.visible = false
		_create.visible = false
	if _pips != null:
		_pips.visible = false
	if _orders != null:
		_orders.visible = false
	if _foot != null:
		_foot.show_state({}, {})
	_roll.visible = false
	_tab.visible = false
	_feed.visible = false
	if _sheet != null:
		_sheet.visible = false




func tick(delta: float) -> void :
	if game == null and command != null:
		game = command.get("game")
	if not enabled or not Veterancy.enabled or game == null or command == null:
		if _tab != null and (_card.visible or _tab.visible):
			_hide_all()
		return
	if not _allowed():
		if _card.visible or _roster.visible or _tab.visible or _roll.visible or _feed.visible\
		or _hull_card.visible:
			_hide_all()
		return
	_tab.arrive()








	var edge: float = HUD_LOOK.EDGE if (HUD_LOOK.on and _edge_up) else MARGIN
	_col.offset_top = - edge
	_col.offset_bottom = - edge
	if HUD_LOOK.on and _edge_up:
		_tab.visible = false
	_place_roll()
	_t += delta
	_roll_t += delta
	_men_t += delta
	_feed_tick()
	if _fx != null and _fx_live():
		_fx.queue_redraw()
	if _t >= REFRESH:
		_t = 0.0
		_gather()
		if not _roll.visible:
			_refresh_card()
			_refresh_roster()
			_refresh_squad()
			_refresh_hull()
	if _men_t >= 1.0:
		_men_t = 0.0
		var n: = _count_men()
		if n != _tab.count:
			_tab.count = n
			_tab.measure()
			_tab.queue_redraw()
	if _roll.visible and _roll_t >= ROLL_REFRESH:
		_roll_t = 0.0
		_refresh_roll()


	if _roll.visible:
		_card.visible = false
		_hull_card.visible = false
		_roster.visible = false
		_feed.visible = false
		_squad.visible = false
		_pips.visible = false
		_create.visible = false
	for p in _parts:
		p.step(delta)
	_squad.step(delta)
	_pips.step(delta)
	_hull_card.step(delta)

	_fire_chip.show_state(command.fire_card() if command.has_method(&"fire_card") else {})
	_fire_chip.step(delta)
	_smoke_chip.show_state(command.smoke_card() if command.has_method(&"smoke_card") else {})
	_smoke_chip.step(delta)
	_air_chip.show_state(command.air_card() if command.has_method(&"air_card") else {})
	_air_chip.step(delta)

	var dc: Dictionary = command.direct_card() if command.has_method(&"direct_card") and not _roll.visible else {}


	var rs: = {}
	if CommandLayout.on and not _roll.visible:
		_rows_t += delta
		if _rows_t >= 0.1:
			_rows_t = 0.0
			_rows_st = CommandRows.state_of(command)

			if _pips.visible and command.has_method(&"held_squads"):
				var hsq: Array = command.held_squads()
				if hsq.size() == 1 and HOLD_WATCH.fresh(hsq[0]) and HOLD_WATCH.alert_at(hsq[0]) > _flash_seen:
					_flash_seen = HOLD_WATCH.alert_at(hsq[0])
					_pips.flash()
		rs = _rows_st
		if not rs.is_empty() or ( not bool(dc.get("hull", false)) and not bool(dc.get("go_only", false))):
			dc = {}

	var whole: = not rs.is_empty() and _squad_now()
	if whole != _whole_was:
		_whole_was = whole
		_t = REFRESH
	_pips.show_rows(rs if _pips.visible else {})

	if _foot != null:


		var tool_up: bool = command.get("build_mode") == true
		_foot.show_state({} if tool_up else rs, 
			_pips.vm.get("play", {}) if _pips.visible and not rs.is_empty() and not tool_up else {})
		_foot.step(delta)



		if _foot.visible:
			if not _foot_was:
				_foot_fast = 0.4
			_foot_t += delta
			_foot_fast -= delta
			if _foot_fast > 0.0 or _foot_t >= 0.25:
				_foot_t = 0.0
				_foot.keep_off(_foot_keeps_off())
		_foot_was = _foot.visible
	_orders.show_state(rs if not whole and not _pips.visible else {})
	_orders.step(delta)
	_direct.show_state(dc)
	_direct.step(delta)

	_detonate.show_state(command.ugv_card() if command.has_method(&"ugv_card") and not _roll.visible else {})
	_detonate.step(delta)


	_refresh_sheet()
	_sheet.step(delta)

	if HUD_LOOK.on and card_up() != _edge_up:
		_edge_up = not _edge_up
		_hud_edge()

		corner_changed.emit(_edge_up)


func _allowed() -> bool:
	if game.get("spectating") == true or command.get("spectating") == true:
		return false
	if bool(game.get("match_over")):
		return false
	if SpeechBubbles.menu_up(game):
		return false
	var hud = game.get("hud")
	if hud != null and is_instance_valid(hud) and hud.get("ui_on") == false:
		return false
	return true









func _ours() -> int:
	if command != null and is_instance_valid(command) and command.get("team") != null:
		return int(command.get("team"))
	return int(game.get("player_team"))


func _gather() -> void :
	_held.clear()
	var ringed = command.get("_ringed")
	if ringed is Array:
		for s in ringed:
			if s is Soldier and is_instance_valid(s) and not s.dead and s.team == _ours():
				_held.append(s)



	_hulls.clear()
	var sv = command.get("selected_vehicles")
	if HULL.on and sv is Array:
		for v in sv:
			if v is Vehicle and is_instance_valid(v) and not v.dead and v.team == _ours():
				_hulls.append(v)
	_one = _held[0] if _held.size() == 1 and _hulls.is_empty() else null


func _count_men() -> int:
	var n: = 0
	for s in game.soldiers:
		if is_instance_valid(s) and not s.dead and s.team == _ours() and not s.surrendered\
		and not s.retired:
			n += 1
	return n




func _class_word(s: Soldier, r: ServiceRecord) -> String:
	if r != null and r.trade == ServiceRecord.Trade.AIR:

		return "%s CREW" % Helicopter.name_for(Helicopter.gunship_of(Game.faction_of(r.team)))
	if s != null and s.cls != null:
		return String(SoldierClass.NAME[s.cls.kind])
	return "SOLDIER"


func _section_of(s: Soldier) -> int:
	if s.brain == null or not command.has_method("my_squads"):
		return -1
	return command.my_squads().find(s.brain.squad)




func _doing(s: Soldier) -> Dictionary:
	if s.downed:
		return {"word": "WOUNDED", "tone": Tone.BAD, "note": ""}


	if s.drown_t >= 0.0:
		return {"word": "DROWNING", "tone": Tone.BAD, "note": ""}
	if s.surrendered:
		return {"word": "CAPTURED", "tone": Tone.BAD, "note": ""}
	var b: = Veterancy.book(game)
	if b != null:
		for e in b.homeward:
			if e.s == s:
				return {"word": "TO THE HELIPAD" if int(e.cls) == Veterancy.CrewClass.AIR
					else "TO THE FACTORY", "tone": Tone.CALM, "note": ""}
	var br = s.brain
	if br == null:
		return {"word": "", "tone": Tone.CALM, "note": ""}
	var word: String = br.status_word()
	var tone: = Tone.CALM
	if word != "":
		tone = Tone.WARN if word in ["PINNED", "NO AMMO", "NO ROUTE", "IN MELEE"] else Tone.CALM
	elif br.direct_on:

		word = SoldierBrain.DIRECT.word(br)
	else:
		word = br.state_name()
		if word == "LAST STAND":
			tone = Tone.WARN


	return {"word": word, "tone": tone, "note": "UNDER FIRE" if s.suppression > 0.3 else ""}



func _man_row(s: Soldier, ammo: = true) -> Dictionary:
	var r: ServiceRecord = s.record
	var row: = {"body": s, "grade": 0, "faction": 0, "air": false, "rank": "", 
		"name": _class_word(s, null), "glyph": -1, "veh": false, "word": "", "tone": Tone.QUIET}
	if r != null:
		row.grade = r.grade
		row.faction = r.faction
		row.air = r.trade == ServiceRecord.Trade.AIR
		row.rank = r.title(true)
		row.name = r.call_name()
	if r != null and (r.trade != ServiceRecord.Trade.INFANTRY
			or (s.cls != null and s.cls.kind == SoldierClass.Kind.CREW)):
		var cc: int = Veterancy.CrewClass.AIR if r.trade == ServiceRecord.Trade.AIR else r.crew_class
		row.glyph = int(CREW_GLYPH[clampi(cc, 0, CREW_GLYPH.size() - 1)])
		row.veh = true
	elif s.cls != null:
		row.glyph = s.cls.kind


	if ammo and AMMO.on and s.cls != null and not bool(row.veh):
		var band: int = AMMO.band_for(s)
		if band >= 0:
			row["load"] = snappedf(AMMO.load_of(s), 0.05)
			row["band"] = band
	return row



func _record_row(r: ServiceRecord, glyph: int, veh: bool, said: String, tone: int) -> Dictionary:
	return {"body": null, "grade": r.grade, "faction": r.faction, 
		"air": r.trade == ServiceRecord.Trade.AIR, "rank": r.title(true), "name": r.call_name(), 
		"glyph": glyph, "veh": veh, "word": said, "tone": tone}





func _lines(men: Array, cap: = 1 << 30, ammo: = true) -> Array:
	var docs: Array = []
	var count: = {}
	for s in men:
		var d: = _doing(s)
		docs.append(d)
		var k: = String(d.word)
		count[k] = int(count.get(k, 0)) + 1
	var common: = ""
	var best: = 0
	for k in count:
		if int(count[k]) > best:
			best = int(count[k])
			common = k

	if best * 2 < men.size():
		common = ""
	var common_tone: = Tone.CALM
	for d in docs:
		if common != "" and String(d.word) == common:
			common_tone = maxi(common_tone, int(d.tone))
	var rows: Array = []
	for i in mini(men.size(), cap):
		var d: Dictionary = docs[i]
		var row: = _man_row(men[i], ammo)
		var same: = common != "" and String(d.word) == common
		if int(d.tone) >= Tone.WARN and not same:
			row.word = d.word
			row.tone = int(d.tone)
		elif String(d.note) != "":
			row.word = "UNDER FIRE"
			row.tone = Tone.WARN
		elif not same:
			row.word = d.word
			row.tone = Tone.QUIET
		rows.append(row)
	return [rows, common, common_tone]




func _by_team(sq: Squad, men: Array) -> Array:
	var lt: int = sq.team_index(sq.leader) if sq.leader != null and is_instance_valid(sq.leader) else 0
	var keys: = {}
	for b in men:
		var t: int = sq.team_index(b.brain)
		var head: = 0
		if t >= 0 and t < sq.team_leaders.size() and sq.team_leaders[t] == b.brain:
			head = -1
		if sq.leader == b.brain:
			head = -2
		keys[b] = [0 if t == lt else 1 + maxi(t, 0), head]
	var out: = men.duplicate()
	var order: = {}
	for i in men.size():
		order[men[i]] = i
	out.sort_custom( func(a, b):
		var ka: Array = keys[a]
		var kb: Array = keys[b]
		if ka[0] != kb[0]:
			return ka[0] < kb[0]
		if ka[1] != kb[1]:
			return ka[1] < kb[1]
		return order[a] < order[b])
	return out


func _by_rank(a: Soldier, b: Soldier) -> bool:
	var ga: int = a.record.grade if a.record != null else 0
	var gb: int = b.record.grade if b.record != null else 0
	if ga != gb:
		return ga > gb
	var xa: float = a.record.xp if a.record != null else 0.0
	var xb: float = b.record.xp if b.record != null else 0.0
	return xa > xb




func _refresh_card() -> void :
	var s: = _one
	if s == null or not is_instance_valid(s) or s.record == null:
		_card.visible = false
		return
	_card.show_man(_card_vm(s))
	_card.arrive()


func _card_vm(s: Soldier) -> Dictionary:
	var r: ServiceRecord = s.record
	var air: = r.trade == ServiceRecord.Trade.AIR
	var kicker: Array = [_class_word(s, r)]
	var sec: = _section_of(s)
	var own = s.brain.squad if s.brain != null else null
	if own != null and is_instance_valid(own) and own.formed and own.callsign > 0:
		kicker.append("SQUAD %d" % own.callsign)
	elif sec >= 0 and r.trade == ServiceRecord.Trade.INFANTRY:
		kicker.append("SECTION %d" % (sec + 1))


	var call: = r.call_name()
	var name: Array = []
	for part in [r.first, r.last]:
		if String(part) != "":
			name.append([String(part), String(part) == call])
	var ladder: Array = []
	for g in Veterancy.GRADES:
		ladder.append(Veterancy.title(r.faction, r.trade, g, true))
	var top: = r.grade >= Veterancy.GRADES - 1
	var xp: = "%d XP" % int(r.xp) if top else "%d / %d XP" % [int(r.xp), 
		int(Veterancy.XP_AT[r.grade + 1])]
	var stats: Array = [[str(r.downs), "DOWN"]]
	for t in [[r.revives, "REVIVED"], [r.hulls, "HULLS"], [r.captures, "PRISONERS"], 
			[r.wounded, "WOUNDED"]]:
		if int(t[0]) > 0 and stats.size() < 3:
			stats.append([str(t[0]), t[1]])
	var deeds: Array = []
	for i in range(r.deeds.size() - 1, maxi(r.deeds.size() - 4, -1), -1):
		var dd: Array = r.deeds[i]
		var t: = int(float(dd[0]))
		deeds.append(["%02d:%02d" % [t / 60, t % 60], typeset(String(dd[1]))])
	var d: = _doing(s)
	var vm: = {"id": r.id, "grade": r.grade, "faction": r.faction, "air": air, "nick": r.nick, 
		"kicker": kicker, "name": name, "rank": r.title(false), "xp": xp, "ladder": ladder, 
		"level": float(r.grade) + (0.0 if top else r.progress()), "stats": stats, 
		"temper": r.temperament(), "deeds": deeds, "word": d.word, 
		"tone": maxi(int(d.tone), Tone.WARN if String(d.note) != "" else Tone.CALM), 
		"note": d.note, "photo": photo_for(r, s.cls.kind if s.cls != null else -1), 
		"watching": _watching(s)}


	if AMMO.on and r.trade == ServiceRecord.Trade.INFANTRY and s.cls != null\
	and s.cls.kind != SoldierClass.Kind.CREW:
		var am: Dictionary = AMMO.man_vm(s)
		if not am.is_empty():


			if CommandLayout.on and int(s.fire_rule) == 2:
				am["word"] = "HOLD FIRE"
				am["hold"] = true
			vm["ammo"] = am


	var at = s.atgm_team
	if at != null and is_instance_valid(at) and at is ATGM_TEAM:
		var act: = ""
		if int(at.team) == command.team:
			act = "SET UP" if at.can_set_up() else ("PACK UP" if at.can_pack() else "")
		vm["atgm"] = {"missiles": int(at.missiles), "word": String(at.status()), "act": act}

	var rt = s.recon_team
	if rt != null and is_instance_valid(rt) and rt is RECON_TEAM:
		vm["recon"] = {"word": String(rt.status()), "stealth": bool(rt.stealth), 
			"ours": int(rt.team) == command.team, "scope": rt.can_scope()}

	var ords: Dictionary = AMMO_ORDERS.state_of(s) if command != null and int(s.team) == command.team\
	else {}
	if not ords.is_empty():
		vm["orders"] = ords

	if stats_on and s.cls != null:
		vm["sheet"] = true
		vm["sheet_open"] = _stats_open
	return vm




func _toggle_stats() -> void :
	_stats_open = not _stats_open
	_sheet_sig = 0
	_refresh_card()
	_refresh_hull()
	_refresh_sheet()






func _refresh_sheet() -> void :
	if _sheet == null:
		return
	if _held.is_empty() and _hulls.is_empty():
		_stats_open = false
	var s: = _one
	var show: = stats_on and _stats_open and _card.visible and not _roll.visible\
	and s != null and is_instance_valid(s) and s.cls != null

	var hv: Vehicle = _hulls[0] if _hulls.size() == 1 and _held.is_empty() else null
	var show_hull: = stats_on and _stats_open and _hull_card.visible and not _roll.visible\
	and hv != null and is_instance_valid(hv)
	if not show and not show_hull:
		if _sheet.visible:
			_sheet.visible = false
		return
	var host: Control = _card
	if show_hull and not show:
		host = _hull_card
		var hs: int = UNIT_STATS.hull_sig(hv)
		if hs != _sheet_sig or _sheet_for != hv:
			_sheet_sig = hs
			_sheet_for = hv
			_sheet.show_stats(UNIT_STATS.hull(hv))
	else:
		var sig: int = UNIT_STATS.sig(s)
		if sig != _sheet_sig or _sheet_for != s:
			_sheet_sig = sig
			_sheet_for = s
			_sheet.show_stats(UNIT_STATS.man(s))
	var cr: = host.get_global_rect()
	var at: = Vector2(cr.end.x + SEP + 4.0, cr.end.y - _sheet.size.y)

	at.y = maxf(at.y, MARGIN)
	if _sheet.position != at:
		_sheet.position = at
	if not _sheet.visible:
		_sheet.visible = true




func _atgm_order() -> void :
	if _one == null or not is_instance_valid(_one) or command == null:
		return
	var at = _one.atgm_team
	if at == null or not is_instance_valid(at):
		return
	command.atgm_order(at.can_set_up())
	_refresh_card()





func _recon_order(which: int) -> void :
	if _one == null or not is_instance_valid(_one) or command == null:
		return
	var rt = _one.recon_team
	if rt == null or not is_instance_valid(rt):
		return
	if which == 0:
		command.recon_order( not bool(rt.stealth))
	else:
		command.scope_order()
	_refresh_card()








func _watch() -> void :
	if _one == null or not is_instance_valid(_one) or not game.has_method("follow_camera"):
		return
	if _watching(_one):
		game.stop_follow_camera()
	else:
		game.follow_camera(_one)

	_refresh_card()


func _watching(s: Soldier) -> bool:
	return game != null and game.has_method("camera_follow_target")\
	and game.camera_follow_target() == s




func _refresh_roster() -> void :
	if _held.size() + _hulls.size() < 2:
		_roster.visible = false
		return
	var men: = _held.duplicate()
	men.sort_custom(_by_rank)
	var got: = _lines(men, LIST_MAX)

	var room: = maxi(LIST_MAX - (got[0] as Array).size(), 0)
	for i in mini(_hulls.size(), room):
		(got[0] as Array).append(_hull_row(_hulls[i]))
	var head: = ""
	var sec: = -2
	for s in men:
		var k: = _section_of(s)
		if sec == -2:
			sec = k
		elif sec != k:
			sec = -1
			break
	if sec >= 0:
		head = "SECTION %d" % (sec + 1)
		var sq0 = men[0].brain.squad if men[0].brain != null else null
		if sq0 != null and is_instance_valid(sq0) and sq0.formed and sq0.callsign > 0:
			head = "SQUAD %d" % sq0.callsign
	_roster.head = head
	_roster.count = men.size()
	_roster.hulls = _hulls.size()
	_roster.rows = got[0]
	_roster.said = got[1]
	_roster.tone = got[2]
	_roster.more = maxi(men.size() + _hulls.size() - (got[0] as Array).size(), 0)
	_roster.rank_w = rank_column(got[0])
	_roster.measure()
	_roster.arrive()
	_roster.queue_redraw()




func _hull_row(v: Vehicle) -> Dictionary:
	var st: Dictionary = HULL.rearm(v)
	var word: = String(HULL.rearm_words(st)[0])
	var tone: int = Tone.WARN if int(st.phase) == HULL.Phase.WAIT else Tone.QUIET
	if word == "":
		var hm: Array = HULL.harm(v)
		if not hm.is_empty():
			word = String(hm[0][0])
			tone = int(hm[0][1])
		elif v.launcher != null and v.launcher.rounds <= 0:
			word = "EMPTY"
			tone = Tone.WARN
	return {"hull": true, "body": v, "glyph": int(Vehicle.ROLE[v.kind]), "name": HULL.hull_name(v), 
		"hp": clampf(v.hp / maxf(v.max_hp(), 1.0), 0.0, 1.0), "word": word, "tone": tone}






func _refresh_hull() -> void :
	var v: Vehicle = _hulls[0] if _hulls.size() == 1 and _held.is_empty() else null
	if v == null or not HULL.on or _squad.visible:
		_hull_card.visible = false
		return
	var hvm: Dictionary = HULL.vm(v, game)

	var ords: Dictionary = AMMO_ORDERS.state_of(v) if command != null\
	and int(v.team) == command.team else {}
	if not ords.is_empty():
		hvm["orders"] = ords

	if command != null and int(v.team) == command.team and v.heli != null:
		var land_word: = HeliLand.word(v, game)
		if land_word != "":
			hvm["land"] = land_word

	if command != null and int(v.team) == command.team and v.digger_rig != null and DiggerWork.auto_on:
		hvm["auto"] = DiggerWork.auto_of(v)

	if command != null and int(v.team) == command.team and v.bay != null and v.bay.aboard() > 0:
		hvm["riders"] = v.bay.aboard()

	if stats_on:
		hvm["sheet"] = true
		hvm["sheet_open"] = _stats_open
	_hull_card.show_hull(hvm)
	_hull_card.arrive()



func _squad_now() -> bool:
	if not CommandLayer.squads_on or CommandLayer.old_pick or not command.has_method("held_squads"):
		return false
	var sqs: Array = command.held_squads()
	if sqs.size() != 1:
		return false
	for m in command.selected_men:
		if m == null or not is_instance_valid(m) or m.squad != sqs[0]:
			return false
	return true



func _rows_given(id: int, right: bool) -> void :
	if command != null:
		CommandRows.give(command, id, right)
		_rows_t = 99.0
		_t = REFRESH



func _direct_press(which: int) -> void :
	if command != null and command.has_method(&"direct_card_press"):
		command.direct_card_press(which)
		_t = REFRESH



func _fire_mission() -> void :
	if command != null and command.has_method(&"fire_card_press"):
		command.fire_card_press()



func _smoke_press() -> void :
	if command != null and command.has_method(&"smoke_card_press"):
		command.smoke_card_press()



func _air_press() -> void :
	if command != null and command.has_method(&"air_card_press"):
		command.air_card_press()



func _detonate_press() -> void :
	if command != null and command.has_method(&"ugv_card_press"):
		command.ugv_card_press()



func _fire_cease() -> void :
	if command != null and command.has_method(&"fire_card_cease"):
		command.fire_card_cease()



func _watch_hull() -> void :
	var v: Vehicle = _hulls[0] if _hulls.size() == 1 else null
	if v == null or not is_instance_valid(v) or not game.has_method("follow_camera"):
		return
	if game.has_method("camera_follow_target") and game.camera_follow_target() == v:
		game.stop_follow_camera()
	else:
		game.follow_camera(v)
	_refresh_hull()


func _pick(who) -> void :
	if who == null or not is_instance_valid(who):
		return
	if who is Soldier:
		var s: = who as Soldier
		if s.dead or s.brain == null:
			return
		if command.has_method("select_units"):
			command.select_units([s.brain], [], false)


		if game.has_method("look_at_ground") and not _watching(s):
			game.look_at_ground(s.global_position)
	elif who is Vehicle:
		var v: = who as Vehicle
		if v.dead:
			return
		if command.has_method("select_units"):
			command.select_units([], [v], false)
		if game.has_method("look_at_ground") and not (game.has_method("camera_follow_target")
				and game.camera_follow_target() == v):
			game.look_at_ground(v.global_position)




func _pick_team(brains: Array) -> void :
	var held: Array = []
	var mid: = Vector3.ZERO
	for br in brains:
		if is_instance_valid(br) and br.body != null and not br.body.dead:
			held.append(br)
			mid += br.body.global_position
	if held.is_empty() or not command.has_method("select_units"):
		return
	command.select_units(held, [], false)
	if game.has_method("look_at_ground"):
		game.look_at_ground(mid / float(held.size()))







func _refresh_squad() -> void :
	var sq: = _held_squad()
	_squad_of = sq
	if sq == null:
		_squad.visible = false
		_pips.visible = false
		var can: bool = CommandLayer.squads_on and _held.size() >= 2
		if can and not _create.visible:
			_create.modulate.a = 1.0
		_create.visible = can
		return
	_roster.visible = false
	_create.visible = false

	if CommandLayout.on:
		_squad.visible = false
		_pips.show_squad(_squad_vm(sq))
		_pips.arrive()
		return
	_pips.visible = false
	_squad.show_squad(_squad_vm(sq))
	_squad.arrive()


func _held_squad() -> Squad:
	if not CommandLayer.squads_on or _held.is_empty() or not command.has_method("held_squads"):
		return null
	if CommandLayer.old_pick and _held.size() < 2:
		return null
	var sqs: Array = command.held_squads()
	if sqs.size() != 1:
		return null
	var sq: Squad = sqs[0]
	var n: = 0
	for s in _held:
		if s.brain == null or s.brain.squad != sq:
			return null
		n += 1


	if not CommandLayer.old_pick:
		return sq

	var standing: = 0
	for m in sq.alive():
		if m.body.carrier == null:
			standing += 1
	return sq if n >= standing else null


func _squad_vm(sq: Squad) -> Dictionary:
	var men: Array = []
	for m in sq.members:
		if is_instance_valid(m) and m.body != null and is_instance_valid(m.body)\
		and not m.body.dead and not m.body.surrendered:
			men.append(m.body)
	men.sort_custom(_by_rank)
	var L = sq.leader
	if L != null and is_instance_valid(L) and L.body != null and men.has(L.body):
		men.erase(L.body)
		men.push_front(L.body)



	var by_team: bool = Squad.fire_teams_on and sq.team_count >= 2
	if by_team:
		men = _by_team(sq, men)
	var got: = _lines(men, LIST_MAX)
	var rows: Array = got[0]
	for i in rows.size():
		var row: Dictionary = rows[i]
		var b: Soldier = men[i]
		row["brain"] = b.brain
		row["leads"] = L != null and is_instance_valid(L) and b.brain == L
		row["team"] = sq.team_index(b.brain) if by_team else 0

	var teams: Array = []
	if by_team:
		var at: = -999
		var words: Array = SquadTalk.TEAM_WORD[clampi(Game.faction_of(sq.team), 0, SquadTalk.TEAM_WORD.size() - 1)]
		for i in rows.size():
			var t: = int((rows[i] as Dictionary).get("team", 0))
			if t == at:
				continue
			at = t
			var brains: Array = sq.team_men(t)
			teams.append({"t": t, "first": i, "n": brains.size(), 
				"word": String(words[clampi(t, 0, words.size() - 1)]), "brains": brains})
	var hulls: Array = []
	for v in sq.hulls:
		if not is_instance_valid(v) or v.dead:
			continue
		var word: = ""
		if v.bay != null and v.bay.aboard() > 0:

			word = MECH_SQUAD.load_text(v)
			if word == "":
				word = "%d ABOARD" % v.bay.aboard()
		hulls.append({"body": v, "kind": int(v.kind), "name": String(Vehicle.KIND_NAME[v.kind]), 
			"hp": v.hp / maxf(v.max_hp(), 1.0), "word": word})
	var d: SQUAD_DRILL = sq.drill
	var lvl: = sq.cohesion_level()
	var tone: int = got[2]
	var down: = false
	for b in men:
		if b.downed:
			down = true
	if down:
		tone = Tone.BAD
	elif sq.in_contact() or (Net.puppet() and sq.plan != Squad.Plan.ADVANCE):
		tone = maxi(tone, Tone.WARN)
	var word: = d.word() if d != null else ""
	if word == "" and String(got[1]) != "":
		word = String(got[1])

	if int(sq.standing) == SoldierBrain.DIRECT.STANDING_DIRECT:
		word = _direct_word(sq)
	var vm: = {"num": sq.callsign, "word": word, "men": sq.alive().size(), "tone": tone, 
		"cohesion": lvl, "coh_name": Squad.COHESION_NAME[lvl], "coh_frac": sq.cohesion_progress(), 
		"shape": sq.formation, "auto_now": d.shape if d != null else -1, 
		"rows": rows, "rank_w": rank_column(rows), "hulls": hulls, "teams": teams, 

		"cap": MECH_SQUAD.cap(sq) if CommandLayer.SQUAD_BOOK.cap_on else 0, 

		"standing": int(sq.standing) if STANDING.on else -1}

	vm["detach"] = CommandLayer.SQUAD_HULLS.detach_on and not hulls.is_empty()

	if CommandLayout.on:
		var pv: Array = _pips_vm(sq, men, by_team)
		vm["pips"] = pv[0]
		vm["pip_teams"] = pv[1]

		if HUD_LOOK.on:
			vm["art"] = SQUAD_DECK.art_of(sq, men)


	if AMMO.on:
		var am: Dictionary = AMMO.squad_vm(sq)
		if not am.is_empty():
			vm["ammo"] = am


	if ASSAULT_PLAY.on and command != null and int(sq.team) == command.team:
		var ap = sq.assault
		vm["play"] = {"pick": int(ap.pick) if ap != null else 0, 
			"shown": int(ap.shown()) if ap != null else -1, 
			"phase": String(ap.phase_name()) if ap != null and ap.active() else "", 
			"wait": String(ap.waiting()) if ap != null else ""}

	var ords: Dictionary = AMMO_ORDERS.state_of(sq) if command != null\
	and int(sq.team) == command.team else {}
	if not ords.is_empty():
		vm["orders"] = ords


	if command != null and int(sq.team) == command.team and MECH_SQUAD.is_mech(sq)\
	and SQUAD_DRILL.stay_aboard_on:
		var aboard: = 0
		var room: = false
		for v in sq.hulls:
			if not is_instance_valid(v) or v.dead or v.bay == null or v.heli != null:
				continue
			aboard += v.bay.aboard()
			if not v.tracks_dead and v.bay.can_take():
				room = true
		var afoot: = false
		for m in sq.alive():
			if m.body != null and m.body.carrier == null and not m.body.dead and not m.body.downed:
				afoot = true
				break
		if aboard > 0:
			vm["ride"] = "DISMOUNT"
		elif afoot and room:
			vm["ride"] = "MOUNT UP"

	if command != null and int(sq.team) == command.team and not vm.has("ride")\
	and TroopBay.squad_aboard(sq, command.game):
		vm["ride"] = "DISMOUNT"
	return vm




func _pips_vm(sq: Squad, men: Array, by_team: bool) -> Array:
	var pips: Array = []
	var L = sq.leader
	for s: Soldier in men:
		var row: = _man_row(s)
		var doing: = _doing(s)
		var word: = String(doing.word)
		var tone: = int(doing.tone)
		if String(doing.note) != "" and tone < Tone.WARN:
			word = "UNDER FIRE"
			tone = Tone.WARN
		var cls: = ""
		var tag: = ""
		if s.cls != null:
			cls = String(SoldierClass.NAME[s.cls.kind])
			tag = String(SQUAD_PIPS.WEAPON.get(s.cls.kind, SoldierClass.TAG[s.cls.kind]))
		var p: = {"body": s, "brain": s.brain, "rank": String(row.rank), "name": String(row.name), "tag": tag, "cls": cls, 
			"hp": clampf(s.hp / Soldier.MAX_HP, 0.0, 1.0), "down": s.downed, 
			"leads": L != null and is_instance_valid(L) and s.brain == L, 
			"team": sq.team_index(s.brain) if by_team else 0, "word": word, "tone": tone}
		if row.has("load"):
			p["load"] = row.load
			p["band"] = row.band
		pips.append(p)
	var teams: Array = []
	if by_team:
		var words: Array = SquadTalk.TEAM_WORD[clampi(Game.faction_of(sq.team), 0, SquadTalk.TEAM_WORD.size() - 1)]
		var seen: = {}
		for p in pips:
			var t: = int((p as Dictionary).team)
			if seen.has(t):
				continue
			seen[t] = true
			teams.append({"t": t, "word": String(words[clampi(t, 0, words.size() - 1)]), "brains": sq.team_men(t)})
	return [pips, teams]



func _direct_word(sq: Squad) -> String:
	var moving: = false
	for m in sq.alive():
		if m.direct_job != null and int(m.direct_job.kind) == SoldierBrain.DIRECT.Kind.SUPPRESS:
			return "SUPPRESSING"
		if m._obeying():
			moving = true
	return "MOVING" if moving else "HOLDING"



func _squad_ride() -> void :
	if command == null or _squad_of == null or not is_instance_valid(_squad_of):
		return

	var want: = String((_pips.vm if _pips != null and _pips.visible else _squad.vm).get("ride", ""))
	if want == "DISMOUNT":
		command.dismount_squad(_squad_of)
	elif want == "MOUNT UP":
		command.mount_squad(_squad_of)
	_t = REFRESH



func _squad_detach(v) -> void :
	if command != null and command.has_method("detach_hull"):
		command.detach_hull(v)
		_t = REFRESH


func _create_squad() -> void :
	if command != null and command.has_method("create_squad"):
		command.create_squad()
		_t = REFRESH


func _squad_lead(brain) -> void :
	if command != null and brain != null and is_instance_valid(brain):
		command.make_leader(brain)
		_t = REFRESH


func _squad_shape(id: int) -> void :
	if command != null and _squad_of != null and is_instance_valid(_squad_of):
		command.set_formation(_squad_of, id)
		_t = REFRESH


func _squad_disband() -> void :
	if command != null and _squad_of != null and is_instance_valid(_squad_of):
		command.disband_squad(_squad_of)
		_t = REFRESH



func _squad_play(id: int) -> void :
	if command != null and _squad_of != null and is_instance_valid(_squad_of):
		command.set_assault_play(_squad_of, id)
		_t = REFRESH




func _squad_standing() -> void :
	if command != null and _squad_of != null and is_instance_valid(_squad_of):
		command.cycle_standing(_squad_of)
		_t = REFRESH





func _man_orders(which: int) -> void :
	if _one != null and is_instance_valid(_one):
		_flip_orders(_one, which)
		_refresh_card()


func _squad_orders(which: int) -> void :
	if _squad_of != null and is_instance_valid(_squad_of):
		_flip_orders(_squad_of, which)
		_t = REFRESH



func _hull_dismount() -> void :
	var v: Vehicle = _hulls[0] if _hulls.size() == 1 else null
	if v != null and is_instance_valid(v) and command != null:
		command.unload_hull(v)
		_refresh_hull()



func _hull_auto() -> void :
	var v: Vehicle = _hulls[0] if _hulls.size() == 1 else null
	if v != null and is_instance_valid(v) and command != null:
		command.set_digger_auto(v, 0 if DiggerWork.auto_of(v) else 1)
		_refresh_hull()


func _hull_land() -> void :
	var v: Vehicle = _hulls[0] if _hulls.size() == 1 else null
	if v != null and is_instance_valid(v) and command != null:
		command.land_hull(v)
		_refresh_hull()


func _hull_orders(which: int) -> void :
	var v: Vehicle = _hulls[0] if _hulls.size() == 1 else null
	if v != null and is_instance_valid(v):
		_flip_orders(v, which)
		_refresh_hull()


func _flip_orders(x, which: int) -> void :
	if command == null or not command.has_method("set_ammo_orders"):
		return
	var st: Dictionary = AMMO_ORDERS.state_of(x)
	if st.is_empty():
		return
	var now: bool = bool(st.auto) if which == 0 else bool(st.save)
	command.set_ammo_orders(x, which, 0 if now else 1)







func _place_roll() -> void :
	_roll.offset_bottom = - MARGIN - TAB_H - SEP
	_roll.offset_top = _roll.offset_bottom - _roll.custom_minimum_size.y



static var roll_under_list: bool = not UserArgs.args.has("--oldrollroom")

static var roll_in_rect: bool = not UserArgs.args.has("--oldrollrect")




func _list_foot() -> float:
	var foot: = 0.0
	var ur = command.get("_unit_roster") if command != null else null
	if ur != null and is_instance_valid(ur) and (ur as CanvasLayer).visible:
		foot = UnitRoster.TOP + UnitRoster.STEP.y * float(UnitRoster.ROWS_MOST)
	var bar = command.get("_squad_bar") if command != null else null
	if bar != null and is_instance_valid(bar) and bar.has_method("used_rect"):
		var r: Rect2 = bar.used_rect()
		if r.has_area():
			foot = maxf(foot, r.end.y)
	return foot






func tab_end() -> float:
	if not enabled or not Veterancy.enabled or _tab == null:
		return 0.0

	if foot_taken():
		return HUD_LOOK.EDGE + _col.size.x
	return MARGIN + _tab.custom_minimum_size.x




func card_up() -> bool:
	if _card == null:
		return false
	return _card.visible or _hull_card.visible or _roster.visible or _squad.visible or _pips.visible\
	or _create.visible or _orders.visible or _direct.visible or _fire_chip.visible or _detonate.visible\
	or (_smoke_chip != null and _smoke_chip.visible) or (_air_chip != null and _air_chip.visible)



func foot_taken() -> bool:
	return HUD_LOOK.on and enabled and Veterancy.enabled and card_up()




func foot_rect() -> Rect2:
	if _foot == null or not _foot.is_visible_in_tree():
		return Rect2()
	return _foot.get_global_rect()





func _foot_keeps_off() -> Array[Rect2]:
	var out: Array[Rect2] = []
	if command != null and is_instance_valid(command) and command.has_method(&"panel_rects"):
		out = command.panel_rects(false)
	var sb = game.get("sandbox") if game != null else null
	if sb != null and is_instance_valid(sb):
		for k in ["_strike_card", "_nuke_card"]:
			var c = sb.get(k)
			if c != null and is_instance_valid(c) and (c as Control).is_visible_in_tree():
				out.append((c as Control).get_global_rect())
	return out



func _hud_edge() -> void :
	var edge: float = HUD_LOOK.EDGE if _edge_up else MARGIN
	if _edge_up:
		_tab.visible = false
	_col.offset_left = edge
	_col.offset_right = edge + CARD_W
	_col.offset_top = - edge
	_col.offset_bottom = - edge


func _toggle_roll() -> void :
	if _roll.visible:
		_roll.visible = false
		_tab.open = false
	else:
		_roll.arrive()
		_tab.open = true
		_roll_t = ROLL_REFRESH
		_refresh_roll()
	_tab.queue_redraw()


func _refresh_roll() -> void :
	var rows: Array = []
	var fighting: = 0
	var ours: = _ours()
	var b: = Veterancy.book(game)

	if command.has_method("my_squads"):
		var n: = 0
		for sq in command.my_squads():
			n += 1
			var men: Array = []
			for m in sq.alive():
				if m.body != null and is_instance_valid(m.body) and not m.body.dead\
				and not m.body.surrendered:
					men.append(m.body)
			if men.is_empty():
				continue
			var lead = sq.leader.body if sq.leader != null and is_instance_valid(sq.leader) else null

			men.sort_custom( func(a: Soldier, c: Soldier) -> bool:
				if a == c:
					return false
				if a == lead:
					return true
				if c == lead:
					return false
				return _by_rank(a, c))
			var got: = _lines(men, 1 << 30, false)
			rows.append({"head": true, "text": "SECTION %d" % n, "sub": "%d MEN" % men.size()
				if men.size() != 1 else "1 MAN", "word": got[1], "tone": got[2]})
			rows.append_array(got[0])
			fighting += men.size()

	var aboard: = 0
	var hulls: Array = []
	for v in game.vehicles:
		if v == null or not is_instance_valid(v) or v.dead or v.team != ours:
			continue
		var recs: Array = []
		if v.heli != null:
			recs = v.heli.aircrew
		elif v.crew != null:
			recs = v.crew.records
		for r in recs:
			if r != null:
				var row: = _record_row(r, Vehicle.ROLE[v.kind], true, 
					Vehicle.KIND_NAME[clampi(v.kind, 0, Vehicle.KIND_NAME.size() - 1)], Tone.QUIET)
				row.hull = v
				hulls.append(row)
	if not hulls.is_empty():
		rows.append({"head": true, "text": "IN THE HULLS", "sub": "%d" % hulls.size()})
		rows.append_array(hulls)
		aboard = hulls.size()

	var walking: = 0
	if b != null and not b.homeward.is_empty():
		var walkers: Array = []
		for e in b.homeward:
			var s = e.s
			if int(e.team) != ours or s == null or not is_instance_valid(s):
				continue
			var row: = _man_row(s, false)
			row.word = "TO THE HELIPAD" if int(e.cls) == Veterancy.CrewClass.AIR else "TO THE FACTORY"
			row.tone = Tone.QUIET
			walkers.append(row)
		if not walkers.is_empty():
			rows.append({"head": true, "text": "WALKING HOME", "sub": "%d" % walkers.size()})
			rows.append_array(walkers)
			walking = walkers.size()
	var home: Array = b.pooled(ours) if b != null else []
	if not home.is_empty():
		rows.append({"head": true, "text": "HOME", "sub": "READY FOR THE NEXT HULL"})
		home.sort_custom( func(a: ServiceRecord, c: ServiceRecord) -> bool: return a.xp > c.xp)
		for r in home:
			var cc: int = Veterancy.CrewClass.AIR if r.trade == ServiceRecord.Trade.AIR\
			else r.crew_class
			rows.append(_record_row(r, int(CREW_GLYPH[clampi(cc, 0, CREW_GLYPH.size() - 1)]), 
				true, Veterancy.class_word(cc) + " CREW", Tone.QUIET))
	var fallen: Array = b.fallen.get(ours, []) if b != null else []
	if not fallen.is_empty():
		rows.append({"head": true, "text": "THE FALLEN", "sub": "%d" % fallen.size()})
		for k in range(fallen.size() - 1, -1, -1):
			var r: ServiceRecord = fallen[k]
			var infantry: = r.trade == ServiceRecord.Trade.INFANTRY
			var row: = _record_row(r, r.role if infantry else int(CREW_GLYPH[clampi(
				Veterancy.CrewClass.AIR if r.trade == ServiceRecord.Trade.AIR else r.crew_class, 
				0, CREW_GLYPH.size() - 1)]), not infantry, 
				"%d DOWN" % r.downs if r.downs > 0 else "", Tone.QUIET)
			row.gone = true
			rows.append(row)
	var room: float = _root.get_viewport_rect().size.y - 150.0




	if roll_under_list:
		room = minf(room, _root.get_viewport_rect().size.y - MARGIN - TAB_H - SEP - _list_foot() - SEP)
	_roll.show_rows(rows, [[fighting, "FIGHTING"], [aboard, "IN HULLS"], 
		[walking + home.size(), "HOME"], [fallen.size(), "FALLEN"]], room)
	_place_roll()




func _feed_tick() -> void :
	var b: = Veterancy.book(game)
	if b == null:
		return
	var now: = Time.get_ticks_msec() * 0.001
	for e in b.feed:

		var read: bool = float(e.t) <= _feed_seen_t if feed_seen_exact else float(e.t) <= float(_feed_seen) * 0.001
		if read or int(e.team) != _ours():
			continue
		_feed.lines.append([now, typeset(String(e.text)), int(e.kind)])
		feed_reads += 1
	if not b.feed.is_empty():
		_feed_seen = int(float(b.feed.back().t) * 1000.0)
		_feed_seen_t = float(b.feed.back().t)
	while _feed.lines.size() > FEED_MAX:
		_feed.lines.pop_front()
	for i in range(_feed.lines.size() - 1, -1, -1):
		if now - float(_feed.lines[i][0]) > FEED_LIFE:
			_feed.lines.remove_at(i)
	var up: = not _feed.lines.is_empty() and not _roll.visible
	if up != _feed.visible:
		_feed.visible = up
	if up:
		_feed.custom_minimum_size = Vector2(CARD_W, _Feed.LINE * float(_feed.lines.size()))
		_feed.queue_redraw()




const FLASH_LIFE: = 2.6
const FLASH_LIFT: = 64.0

var _fx_was: = false



func _fx_live() -> bool:
	var b: = Veterancy.book(game)
	var live: = b != null and not b.flashes.is_empty()
	var draw: = live or _fx_was
	_fx_was = live
	return draw


func draw_flashes(c: Control) -> void :
	var b: = Veterancy.book(game)
	if b == null or b.flashes.is_empty():
		return
	if not bool(game.get("soldier_ui")):
		return
	var cam: Camera3D = game.view_camera() if game.has_method("view_camera") else null
	if cam == null:
		return
	type()
	var now: = Time.get_ticks_msec() * 0.001
	for i in range(b.flashes.size() - 1, -1, -1):
		var f: Dictionary = b.flashes[i]
		var age: float = now - float(f.t)
		if age > FLASH_LIFE:
			b.flashes.remove_at(i)
			continue
		var s = b.bodies.get(int(f.id))
		if s == null or not is_instance_valid(s) or s.dead or s.team != _ours() or not s.visible:
			continue
		var world: Vector3 = s.global_position + Vector3.UP * 2.45
		if cam.is_position_behind(world):
			continue
		var p: = cam.unproject_position(world)
		var k: = clampf(age / FLASH_LIFE, 0.0, 1.0)
		var a: = clampf(age / 0.18, 0.0, 1.0) * clampf((FLASH_LIFE - age) / 0.8, 0.0, 1.0)
		var rise: = 26.0 * (1.0 - pow(1.0 - k, 3.0))


		var at: = p - Vector2(0.0, FLASH_LIFT + rise)
		if age < 0.7:
			var q: = age / 0.7
			c.draw_arc(at, lerpf(6.0, 24.0, q), 0.0, TAU, 40, 
				Color(GOLD.r, GOLD.g, GOLD.b, 0.55 * (1.0 - q)), 1.2, true)
		var r: ServiceRecord = s.record
		if r == null:
			continue
		RankInsignia.draw(c, at, r.grade, r.faction, 20.0, a, r.trade == ServiceRecord.Trade.AIR)



		var t: = r.title(false)
		var tw: = width(caps_font, t, 10)
		var ty: = at.y + 27.0
		var band: = Rect2(at.x - tw * 0.5 - 14.0, ty - 12.0, tw + 28.0, 17.0)
		var shade: = Color(0.012, 0.015, 0.018, 0.62 * a)
		var clear: = Color(0.012, 0.015, 0.018, 0.0)
		c.draw_rect(band, shade)
		for side in [-1.0, 1.0]:
			var e0: float = band.position.x if side < 0.0 else band.end.x
			var e1: float = e0 + 34.0 * side
			c.draw_polygon(PackedVector2Array([Vector2(e0, band.position.y), Vector2(e1, band.position.y), 
				Vector2(e1, band.end.y), Vector2(e0, band.end.y)]), 
				PackedColorArray([shade, clear, clear, shade]))
		c.draw_string(caps_font, Vector2(at.x - tw * 0.5, ty), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 
			Color(GOLD_HI, a))
		var rule: = (tw * 0.5 + 30.0) * (1.0 - pow(1.0 - clampf(age / 0.6, 0.0, 1.0), 3.0))
		c.draw_polyline_colors(PackedVector2Array([Vector2(at.x - rule, band.end.y + 0.5), 
			Vector2(at.x, band.end.y + 0.5), Vector2(at.x + rule, band.end.y + 0.5)]), PackedColorArray([
			Color(GOLD, 0.0), Color(GOLD, 0.95 * a), Color(GOLD, 0.0)]), 1.0)
