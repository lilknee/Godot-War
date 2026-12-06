class_name HudLook
extends RefCounted

























static var on: bool = not UserArgs.args.has("--oldhud")



static var u2_rest: = not UserArgs.args.has("--oldu2rest") and not UserArgs.args.has("--oldhud")


const EDGE: = 8.0
const PAD: = 7.0
const R_PANE: = 7
const R_TILE: = 4
const R_CAP: = 3


static var SMOKE: = Color(0.071, 0.067, 0.059, 0.46)
static var SHADOW: = Color(0.0, 0.0, 0.0, 0.22)

static var WELL: = Color(0.024, 0.027, 0.031, 0.36)

static var RIM_HI: = Color(1.0, 1.0, 1.0, 0.36)
static var RIM_LO: = Color(1.0, 1.0, 1.0, 0.08)


enum {PLAIN, QUIET, ON, HOLD, HOT, DEAD}
static var TILE_BG: = Color(0.024, 0.027, 0.031, 0.42)
static var TILE_RIM: = Color(1.0, 1.0, 1.0, 0.12)
static var GOLD: = Color(0.933, 0.808, 0.557)
static var AMBER: = Color(0.98, 0.7, 0.36)

static var QUIET_INK: = Color(1.0, 1.0, 1.0, 0.8)
static var FAINT_INK: = Color(1.0, 1.0, 1.0, 0.48)


static var TILE_QUIET_BG: = Color(TILE_BG, 0.26)
static var TILE_QUIET_RIM: = Color(1.0, 1.0, 1.0, 0.08)
static var TILE_ON_BG: = Color(0.118, 0.09, 0.043, 0.54)
static var TILE_ON_RIM: = Color(GOLD, 0.86)
static var TILE_HOLD_BG: = Color(0.137, 0.082, 0.035, 0.56)
static var TILE_HOLD_RIM: = Color(AMBER, 0.88)
static var TILE_HOT_BG: = Color(0.1, 0.106, 0.112, 0.5)
static var TILE_HOT_RIM: = Color(1.0, 1.0, 1.0, 0.42)

static var CAP_BG: = Color(0.0, 0.0, 0.0, 0.22)
static var CAP_RIM: = Color(GOLD, 0.58)
static var CAP_INK: = Color(GOLD, 0.96)

static var HAIR: = Color(1.0, 1.0, 1.0, 0.16)

static var _panes: = {}
static var _tiles: = {}
static var _well: StyleBoxFlat = null
static var _cap: StyleBoxFlat = null


static func _pane_box(density: float) -> StyleBoxFlat:
	var key: = int(round(density * 100.0))
	if not _panes.has(key):
		var b: = StyleBoxFlat.new()
		b.set_corner_radius_all(R_PANE)
		b.corner_detail = 6
		b.shadow_size = 12
		b.shadow_offset = Vector2(0.0, 4.0)
		_dress_pane(b, density)
		_panes[key] = b
	return _panes[key]


static func _dress_pane(b: StyleBoxFlat, density: float) -> void :
	b.bg_color = Color(SMOKE, SMOKE.a * density)
	b.shadow_color = Color(SHADOW, SHADOW.a * density)




static func ui_look_changed() -> void :
	for key: int in _panes:
		_dress_pane(_panes[key], float(key) / 100.0)
	for state: int in _tiles:
		_dress_tile(_tiles[state], state)
	if _well != null:
		_well.bg_color = WELL
	if _cap != null:
		_cap.bg_color = CAP_BG
		_cap.border_color = CAP_RIM




static func pane(c: CanvasItem, r: Rect2, density: = 1.0, inner: = false) -> void :
	c.draw_style_box(_pane_box(density), r)
	if inner and r.size.x > 24.0 and r.size.y > 24.0:
		well(c, r.grow(-4.0))
	rim(c, r, density)



static func well(c: CanvasItem, r: Rect2) -> void :
	if _well == null:
		_well = StyleBoxFlat.new()
		_well.bg_color = WELL
		_well.set_corner_radius_all(R_TILE)
		_well.corner_detail = 4
	c.draw_style_box(_well, r)



static func rim(c: CanvasItem, r: Rect2, a: = 1.0) -> void :

	if r.size.x < 4.0 or r.size.y < 4.0:
		return
	var rad: = minf(float(R_PANE), minf(r.size.x, r.size.y) * 0.5)
	var hi: = Color(RIM_HI, RIM_HI.a * a)
	var lo: = Color(RIM_LO, RIM_LO.a * a)
	var x0: = r.position.x
	var y0: = r.position.y
	c.draw_polyline_colors(PackedVector2Array([Vector2(x0 + rad, y0 + 0.5), Vector2(r.end.x - rad, y0 + 0.5)]), 
		PackedColorArray([hi, lo]), 1.0)
	c.draw_polyline_colors(PackedVector2Array([Vector2(x0 + 0.5, y0 + rad), Vector2(x0 + 0.5, r.end.y - rad)]), 
		PackedColorArray([hi, lo]), 1.0)
	c.draw_arc(Vector2(x0 + rad, y0 + rad), rad - 0.5, PI, PI * 1.5, 8, hi, 1.0, true)


static func _tile_box(state: int) -> StyleBoxFlat:
	if not _tiles.has(state):
		var b: = StyleBoxFlat.new()
		b.set_corner_radius_all(R_TILE)
		b.corner_detail = 4
		b.set_border_width_all(1)
		_dress_tile(b, state)
		_tiles[state] = b
	return _tiles[state]


static func _dress_tile(b: StyleBoxFlat, state: int) -> void :
	b.bg_color = TILE_BG
	b.border_color = TILE_RIM
	match state:
		QUIET, DEAD:
			b.bg_color = TILE_QUIET_BG
			b.border_color = TILE_QUIET_RIM
		ON:
			b.bg_color = TILE_ON_BG
			b.border_color = TILE_ON_RIM
		HOLD:
			b.bg_color = TILE_HOLD_BG
			b.border_color = TILE_HOLD_RIM
		HOT:
			b.bg_color = TILE_HOT_BG
			b.border_color = TILE_HOT_RIM



static func tile(c: CanvasItem, r: Rect2, state: = PLAIN) -> void :
	c.draw_style_box(_tile_box(state), r)




static func tile_box(state: = PLAIN) -> StyleBoxFlat:
	return _tile_box(state)



static func cap_w(k: String) -> float:
	if k == "":
		return 0.0
	return maxf(Dossier.width(Dossier.caps_font, k, 8) + 7.0, 14.0)



static func cap(c: CanvasItem, right_x: float, mid_y: float, k: String, a: = 1.0) -> float:
	if k == "":
		return 0.0
	if _cap == null:
		_cap = StyleBoxFlat.new()
		_cap.bg_color = CAP_BG
		_cap.set_corner_radius_all(R_CAP)
		_cap.corner_detail = 3
		_cap.set_border_width_all(1)
		_cap.border_color = CAP_RIM
	var w: = cap_w(k)
	var r: = Rect2(roundf(right_x - w), roundf(mid_y - 7.0), w, 14.0)
	c.draw_style_box(_cap, r)
	var tw: = Dossier.width(Dossier.caps_font, k, 8)
	Dossier.words(c, Dossier.caps_font, Vector2(r.position.x + (w - tw) * 0.5, r.position.y + 10.5), k, 8, 
		Color(CAP_INK, CAP_INK.a * a))
	return w



static func hair(c: CanvasItem, x0: float, x1: float, y: float, a: = -1.0) -> void :
	var m0: = lerpf(x0, x1, 0.09)
	var m1: = lerpf(x0, x1, 0.91)
	var k: = Color(HAIR, HAIR.a if a < 0.0 else a)
	var z: = Color(HAIR, 0.0)
	c.draw_polyline_colors(PackedVector2Array([Vector2(x0, y), Vector2(m0, y), Vector2(m1, y), Vector2(x1, y)]), 
		PackedColorArray([z, k, k, z]), 1.0)
