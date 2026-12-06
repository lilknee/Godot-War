class_name FloorView
extends Control





















const TAB_W: = 30.0
const TAB_H: = 24.0
const GAP: = 3.0

const OFFSET: = Vector2(10.0, -14.0)




const SHOW_RANGE: = 90.0














static var old_tabs: = UserArgs.args.has("--oldfloortabs")


static var house_pin_on: = not UserArgs.args.has("--oldhousetabs")

















static var click_on: = not UserArgs.args.has("--oldfloorhover")















static var one_on: bool = not UserArgs.args.has("--oldfloormany")





static var any_zoom: bool = not UserArgs.args.has("--oldfloornear")
const NEAR_SIDES: = 2.2
const NEAR_LO: = 30.0
const NEAR_HI: = 62.0

const NEAR_OUT: = 1.15

const ROOF_W: = 28.0

const EDGE: = Vector2(12.0, 44.0)



const LIT_ONE: = 0.34
const LIT_FULL: = 6

const CLICK_SLOP: = 7.0


static var COL_SEAM: = Color(0.03, 0.04, 0.05, 0.92)
static var COL_LIT_INK: = Color(0.99, 0.99, 1.0, 1.0)
static var COL_LIT_RIM: = Color(0.0, 0.0, 0.0, 0.62)
static var COL_TRAY: = Color(0.05, 0.06, 0.07, 0.86)






static var tab_new: = not UserArgs.args.has("--oldfloorglass") and not UserArgs.args.has("--oldhud")
static var _tab_box: StyleBoxFlat = null
static var _half_box: StyleBoxFlat = null

static var COL_BG: = Color(0.09, 0.1, 0.12, 0.78)

static var COL_HOT: = Color(0.2, 0.22, 0.25, 0.9)
static var COL_HOT_EDGE: = Color(0.95, 0.96, 0.98, 0.85)

static var COL_GLOW: = Color(0.9, 0.92, 0.94, 0.94)
static var COL_GLOW_INK: = Color(0.08, 0.09, 0.11, 1.0)
static var COL_ON: = Color(0.98, 0.86, 0.42, 1.0)
static var COL_ON_DEEP: = Color(0.78, 0.52, 0.06, 1.0)
static var COL_OFF: = Color(0.7, 0.72, 0.75, 0.85)
static var COL_EDGE: = Color(0.0, 0.0, 0.0, 0.45)


const HOUSE_TOP: = 3.0

var game: Node = null




var _hits: = {}
var _font: Font = null





static var keep_off_panels: bool = not UserArgs.args.has("--oldfloorpanels")



func _panel_rects() -> Array[Rect2]:
	return ScreenFit.standing_now(get_tree().root, get_viewport_rect())



func _on_panel(r: Rect2) -> bool:
	if not keep_off_panels:
		return false
	for p: Rect2 in _panel_rects():
		if r.intersects(p):
			return true
	return false




var _clicked = null

var _press_at: = Vector2.INF




static var put_away_on: bool = not UserArgs.args.has("--oldfloorputaway")

var _put_away: = {}


func _ready() -> void :


	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


	ScreenFit.allow_off(self)
	_font = ThemeDB.fallback_font


func _process(_delta: float) -> void :
	queue_redraw()









func _tabs(shown = null, on_screen: = false) -> Array:
	var out: Array = []
	if game == null or game.arena == null:
		return out
	var cam: = get_viewport().get_camera_3d()
	if cam == null:
		return out
	var pivot: Vector3 = game.camera_focus() if game.has_method("camera_focus")\
	else Vector3.ZERO
	var only: Array = []
	if not old_tabs:
		if shown is Array:
			only = shown
		elif shown != null:
			only = [shown]
		if only.is_empty():
			return out
	var hover_reach: bool = old_tabs or not click_on
	var vs: = get_viewport_rect().size

	for b in (game.arena.buildings if old_tabs else only):
		if b is PanelBlock:
			continue
		var roofed: bool = one() and roof_button(b)
		if not b.has_upper and not FobHouse.has_b(b) and not roofed:
			continue

		if b.block != null:
			continue
		if one():
			var row: = _house_row(b, cam, roofed)
			if not row.is_empty():
				out.append(row)
			continue






		if (old_tabs or not house_pin_on) and not _occupied(b):
			continue
		if old_tabs and b.centre.distance_to(pivot) > SHOW_RANGE:
			continue



		var corner: = Vector3(b.rect.position.x + b.rect.size.x, 
			b.upper_y, b.rect.position.y)
		if cam.is_position_behind(corner):
			continue
		var anchor: = cam.unproject_position(corner)
		var at: = anchor + OFFSET

		var gw: = FobHouse.tabs_width(b, TAB_W, GAP)
		if on_screen:

			if not Rect2(Vector2.ZERO, vs).grow(8.0).has_point(anchor):
				continue
			at.x = clampf(at.x, 8.0, maxf(8.0, vs.x - gw - 8.0))
			at.y = clampf(at.y, 34.0, maxf(34.0, vs.y - TAB_H - 40.0))

			for _try in 4:
				var here: = Rect2(at, Vector2(gw, TAB_H)).grow(GAP)
				var clash: = false
				for t0: Dictionary in out:
					if here.intersects(t0.all as Rect2):
						clash = true
						break
				if not clash:
					break
				at.y -= TAB_H + GAP * 2.0

		if on_screen and _on_panel(Rect2(at, Vector2(gw, TAB_H))):
			var alt: = Vector2(anchor.x - OFFSET.x - gw, at.y)
			alt.x = clampf(alt.x, 8.0, maxf(8.0, vs.x - gw - 8.0))
			if _on_panel(Rect2(alt, Vector2(gw, TAB_H))):
				continue
			at = alt
		var base: = Rect2()
		if FobHouse.has_b(b):
			base = Rect2(at, Vector2(TAB_W, TAB_H))
			at.x += TAB_W + GAP
		var one: = Rect2(at, Vector2(TAB_W, TAB_H))
		var two: = Rect2(at + Vector2(TAB_W + GAP, 0.0), Vector2(TAB_W, TAB_H)) if b.has_upper else Rect2()
		var all_r: = one.merge(two) if b.has_upper else one
		if base.size.x > 0.0:
			all_r = all_r.merge(base)
		out.append({
			"b": b, 
			"one": one, 
			"two": two, 
			"base": base, 
			"all": all_r, 


			"reach": (all_r.grow(BLOCK_REACH).expand(anchor) if hover_reach
				else all_r.grow(GAP * 0.5)), 
		})
	return out



static func one() -> bool:
	return one_on and click_on and not old_tabs



static func roof_button(b) -> bool:
	return b != null and not (b is PanelBlock) and b.block == null and not b.fallen and b.get("hall") == null and RoofView._opens(b)



func _house_row(b, cam: Camera3D, roofed: bool) -> Dictionary:
	var box: = _screen_box(b, cam)
	if box.size.x <= 0.0 or not Rect2(Vector2.ZERO, get_viewport_rect().size).intersects(box):
		return {}
	var has_b: bool = FobHouse.has_b(b)
	var n: = int(has_b) + (2 if b.has_upper else (1 if has_b else 0))
	var w: = float(n) * (TAB_W + GAP) + (ROOF_W if roofed else - GAP)
	var at: = _spot(Vector2(w, TAB_H), box, _house_corner(b, cam) + Vector2(12.0, - TAB_H - 4.0))
	var all_r: = Rect2(at, Vector2(w, TAB_H))
	var base: = Rect2()
	var one_r: = Rect2()
	var two_r: = Rect2()
	if has_b:
		base = Rect2(at, Vector2(TAB_W, TAB_H))
		at.x += TAB_W + GAP

	if b.has_upper or has_b:
		one_r = Rect2(at, Vector2(TAB_W, TAB_H))
		at.x += TAB_W + GAP
	if b.has_upper:
		two_r = Rect2(at, Vector2(TAB_W, TAB_H))
		at.x += TAB_W + GAP
	var roof: = Rect2(at, Vector2(ROOF_W, TAB_H)) if roofed else Rect2()
	return {"b": b, "one": one_r, "two": two_r, "base": base, "roof": roof, "all": all_r, "reach": all_r.grow(GAP * 0.5)}



func _screen_box(x, cam: Camera3D) -> Rect2:
	var r: Rect2 = x.layout.rect if x is PanelBlock else x.rect
	var foot: float = 0.0 if x is PanelBlock else float(x.centre.y)
	var top: float = x.layout.roof_y() if x is PanelBlock else _house_top(x)
	if not (x is PanelBlock):
		for w: Rect2 in x.wings:
			r = r.merge(w)
	var lo: = Vector2(INF, INF)
	var hi: = - lo
	for c: Vector2 in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
		for y: float in [foot, top]:
			var p: = Vector3(c.x, y, c.y)
			if cam.is_position_behind(p):
				continue
			var q: = cam.unproject_position(p)
			lo = lo.min(q)
			hi = hi.max(q)
	return Rect2(lo, hi - lo) if lo.x < INF else Rect2()



static func _house_top(b) -> float:
	return (float(b.upper_y) + HOUSE_TOP + 1.2) if b.has_upper else float(b.centre.y) + BuildingGen.WALL_H + 1.8



func _near(x, up: = false) -> bool:
	var cam: = get_viewport().get_camera_3d()
	if cam == null or cam.projection != Camera3D.PROJECTION_ORTHOGONAL:
		return true
	var r: Rect2 = x.layout.rect if x is PanelBlock else x.rect
	if not (x is PanelBlock):
		for w: Rect2 in x.wings:
			r = r.merge(w)

	var tall: float = (x.layout.roof_y() if x is PanelBlock else _house_top(x) - float(x.centre.y)) * 1.6
	var mark: = clampf(maxf(maxf(r.size.x, r.size.y), tall) * NEAR_SIDES, NEAR_LO, NEAR_HI)
	return cam.size <= mark * (NEAR_OUT if up else 1.0)



func _house_corner(b, cam: Camera3D) -> Vector2:
	var r: Rect2 = b.rect
	for w: Rect2 in b.wings:
		r = r.merge(w)
	var y: float = (float(b.upper_y) if b.has_upper else float(b.centre.y)) + BuildingGen.WALL_H
	var best: = Vector2( - INF, 0.0)
	for c: Vector2 in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
		var q: = cam.unproject_position(Vector3(c.x, y, c.y))
		if q.x > best.x:
			best = q
	return best





func _spot(size: Vector2, box: Rect2, want: Vector2) -> Vector2:
	var vs: = get_viewport_rect().size
	var lo: = EDGE
	var hi: = Vector2(maxf(EDGE.x, vs.x - EDGE.x - size.x), maxf(EDGE.y, vs.y - EDGE.y - size.y))
	var at: = want.clamp(lo, hi)
	if at != want:
		var seen: = box.intersection(Rect2(Vector2.ZERO, vs))
		if seen.size.x > vs.x * 0.7 or seen.size.y > vs.y * 0.7:
			at = Vector2(hi.x, lo.y)
	if not keep_off_panels:
		return at

	var panels: = _panel_rects()
	for _turn in 10:
		var hit: = Rect2()
		for p: Rect2 in panels:
			if Rect2(at, size).grow(2.0).intersects(p):
				hit = p
				break
		if hit.size == Vector2.ZERO:
			break
		var best: = at
		var best_d: = INF
		for c: Vector2 in [Vector2(hit.position.x - size.x - 6.0, at.y), Vector2(at.x, hit.end.y + 6.0), 
				Vector2(at.x, hit.position.y - size.y - 6.0), Vector2(hit.end.x + 6.0, at.y)]:
			if c != c.clamp(lo, hi):
				continue
			var clear: = true
			for p: Rect2 in panels:
				if p != hit and Rect2(c, size).grow(1.0).intersects(p):
					clear = false
					break
			var d: = c.distance_to(at) + (0.0 if clear else 4000.0)
			if d < best_d:
				best_d = d
				best = c
		if best_d == INF or best == at:
			break
		at = best
	return at






var _held = null
var _held_until: = 0.0

var _house_drawn: Array = []


func _pointed():
	var cam: = get_viewport().get_camera_3d()
	if cam == null or game == null:
		return null
	var mp: = _mouse()
	var now: = float(Time.get_ticks_msec()) * 0.001
	var hit = null
	for bt: Dictionary in _block_hits:
		if is_instance_valid(bt.block) and (bt.reach as Rect2).has_point(mp):
			hit = bt.block
			break
	if hit == null:
		for t: Dictionary in _house_drawn:
			if not t.b.fallen and (t.reach as Rect2).has_point(mp):
				hit = t.b
				break
	if hit == null:
		var o: = cam.project_ray_origin(mp)
		var d: = cam.project_ray_normal(mp)
		var bh: Array = BlockView.hovered_at(game, o, d)
		var hh: Array = _ray_house(o, d)
		hit = bh[0] if float(bh[1]) <= float(hh[1]) else hh[0]
	if hit != null:
		_held = hit
		_held_until = now + BLOCK_LINGER
		return hit
	if _held != null and now < _held_until and _standing(_held):
		return _held
	_held = null
	return null



static func _standing(x) -> bool:
	if not is_instance_valid(x):
		return false
	if x is PanelBlock:
		return x.building != null and not x.building.fallen
	return not x.fallen







func _ray_house(o: Vector3, d: Vector3):
	if game == null or game.arena == null or d.y > -0.0001:
		return [null, INF]
	var a: = o + d * ((9.0 - o.y) / d.y)
	var c: = o + d * ((0.0 - o.y) / d.y)
	var span: = Rect2(Vector2(a.x, a.z), Vector2.ZERO).expand(Vector2(c.x, c.z)).grow(1.0)
	var best = null
	var best_t: = INF
	for b in game.arena.buildings:
		if b.block != null or b.fallen:
			continue
		if not b.has_upper and not FobHouse.has_b(b) and not (one() and roof_button(b)):
			continue
		var r: Rect2 = b.rect
		if not r.intersects(span):
			continue
		var t: = BlockView._ray_box(o, d, AABB(Vector3(r.position.x, 0.0, r.position.y), 
			Vector3(r.size.x, _house_top(b) if one() else b.upper_y + HOUSE_TOP, r.size.y)))
		if t < best_t:
			best_t = t
			best = b
	return [best, best_t]












func _occupied(b) -> bool:
	var watcher: int = game.roof_view.watcher if game.roof_view != null else -1
	for s in game.soldiers:
		if s.dead:
			continue
		if watcher >= 0 and s.team != watcher:
			continue
		if b.contains(s.global_position, -0.2):
			return true
	return false





func _shown() -> Array:
	var out: Array = []
	if game == null or game.arena == null:
		return out
	if _clicked != null:

		if _standing(_clicked) and (_clicked is PanelBlock or game.arena.buildings.has(_clicked)):
			out.append(_clicked)
		else:
			_clicked = null

	if one():
		if _clicked != null and not any_zoom and not _near(_clicked, true):
			_clicked = null
			out.clear()
		return out
	var rv = game.roof_view
	if rv != null and is_instance_valid(rv):
		for b in rv.open_now():
			if b != null and (b.has_upper or FobHouse.has_b(b)) and b.block == null and not b.fallen and not out.has(b):
				out.append(b)

	for b in Parliament.shown_records():
		if not out.has(b):
			out.append(b)
	var blocks = game.arena.get("blocks")
	if blocks != null and not (blocks as Array).is_empty():
		var pivot: Vector3 = game.camera_focus() if game.has_method("camera_focus") else Vector3.ZERO
		var occ: = _blocks_occupied(blocks, pivot)
		for blk in blocks:
			if not is_instance_valid(blk) or blk.building == null or blk.building.fallen or out.has(blk):
				continue
			if blk.focus >= 0 or occ.has(blk):
				out.append(blk)
	if put_away_on:
		var kept: Array = []
		var ui_on: bool = game.get("soldier_ui") != false
		for b in out:
			if b == _clicked or (ui_on and not _put_away.has(b.get_instance_id())):
				kept.append(b)
		out = kept
	return out




func _under(p: Vector2):
	for bt: Dictionary in _block_hits:
		if is_instance_valid(bt.block) and (bt.reach as Rect2).has_point(p):
			return bt.block
	for t: Dictionary in _house_drawn:
		if not t.b.fallen and (t.reach as Rect2).has_point(p):
			return t.b
	return _ray_building(p)


func _ray_building(p: Vector2):
	var cam: = get_viewport().get_camera_3d()
	if cam == null or game == null:
		return null
	var o: = cam.project_ray_origin(p)
	var d: = cam.project_ray_normal(p)
	var bh: Array = BlockView.hovered_at(game, o, d)
	var hh: Array = _ray_house(o, d)
	return bh[0] if float(bh[1]) <= float(hh[1]) else hh[0]







static var man_click_on: bool = not UserArgs.args.has("--oldfloormanclick")




func _menu_building_of(s):
	if game == null or game.arena == null or s == null or not is_instance_valid(s):
		return null
	var at: Vector3 = s.global_position
	for b in game.arena.buildings:
		if b == null or b.fallen or not b.contains(at, -0.2):
			continue
		if b.block != null:
			return b.block if is_instance_valid(b.block) else null
		if b.get("hall") == null and (b.has_upper or FobHouse.has_b(b) or (one() and roof_button(b))):
			return b
	return null







func _world_click(p: Vector2) -> bool:
	if not click_on or old_tabs or game == null or game.arena == null or map_up() or below():
		return false
	if over_tabs(p):
		return false

	var cmd = game.get("command")
	var man_in = null
	if cmd != null and is_instance_valid(cmd) and cursor_at.x == INF:
		if bool(cmd.get("build_mode")):
			return false
		var marks = cmd.get("_unit_marks")
		if marks != null and is_instance_valid(marks) and not (marks.at(p) as Dictionary).is_empty():
			return false
		if cmd._vehicle_under_mouse() != null:
			return false
		var m = cmd._man_under_mouse()
		if m != null:

			man_in = _menu_building_of(m.body) if man_click_on and one() else null
			if man_in == null or ( not any_zoom and not _near(man_in)):
				return false
	if _clicked != null and not is_instance_valid(_clicked):
		_clicked = null
	if man_in != null:
		var had = _clicked
		_clicked = man_in
		_put_away.erase(man_in.get_instance_id())
		_open_on_click(man_in)
		return _clicked != had
	var hit = _ray_building(p)


	if one():
		var was = _clicked if is_instance_valid(_clicked) else null
		if hit == null or hit == was or ( not any_zoom and not _near(hit)):
			_clicked = null
		else:
			_clicked = hit
			_put_away.erase(hit.get_instance_id())

		if hit != null:
			_open_on_click(hit)
		return _clicked != was


	if put_away_on and hit != null:
		var id: int = hit.get_instance_id()
		if _put_away.has(id):
			_put_away.erase(id)
			_clicked = hit
			return true
		if hit == _clicked or _shown().has(hit):
			_put_away[id] = true
			if hit == _clicked:
				_clicked = null
			return true
	if hit == _clicked:
		return false
	_clicked = hit
	return true



func clicked():
	return _clicked


func set_clicked(b) -> void :
	_clicked = b






func refresh() -> void :
	_hits.clear()



	if map_up() or below():
		_house_drawn = []
		_block_hits = []
		_held = null
		return
	if old_tabs or not click_on:
		var p = _pointed()
		_house_drawn = _tabs(p)
		for t: Dictionary in _house_drawn:
			_hits[t.b] = [t.one, t.two, t.get("base", Rect2())]
		_block_hits = _block_tabs(p)
		return
	var shown: = _shown()
	_house_drawn = _tabs(shown, true)
	for t: Dictionary in _house_drawn:
		_hits[t.b] = [t.one, t.two, t.get("base", Rect2()), t.get("roof", Rect2())]
	_block_hits = _block_tabs(shown)







static var storeys_hide_below: bool = not UserArgs.args.has("--oldstoreysbelow")


func below() -> bool:
	return storeys_hide_below and game != null and bool(game.get("view_below"))




func map_up() -> bool:
	if game == null:
		return false
	var c = game.get("campaign")
	if c == null or not is_instance_valid(c):
		return false
	var m = c.get("map")
	return m != null and is_instance_valid(m) and m.shown()


func _draw() -> void :
	refresh()
	var mp: = _mouse()

	if click_on and not old_tabs:
		_count()
		var rv = game.roof_view if game != null else null
		for t: Dictionary in _house_drawn:
			var b = t.b
			var ty: Tally = _tally.get(b.get_instance_id())

			var open: bool = rv != null and is_instance_valid(rv) and rv.is_open(b)
			if (t.get("roof", Rect2()) as Rect2).size.x > 0.0:
				paint_roof(self, t.roof, open, _tab_hit(t.roof).has_point(mp))
			if (t.one as Rect2).size.x > 0.0:
				_paint(t.one, "1", open and b.focus_floor == 1, _tab_hit(t.one).has_point(mp), ty, 0)
			if (t.two as Rect2).size.x > 0.0:
				_paint(t.two, "2", open and b.focus_floor >= 2, _tab_hit(t.two).has_point(mp), ty, 1)
			if (t.get("base", Rect2()) as Rect2).size.x > 0.0:
				_paint(t.base, "B", open and b.focus_floor == 0, _tab_hit(t.base).has_point(mp), ty, -1)
		for bt: Dictionary in _block_hits:
			var blk = bt.block
			var rects: Array = bt.rects
			var ks: Array = bt.ks
			var ty2: Tally = _tally.get(blk.get_instance_id())
			for i in rects.size():
				var k: int = ks[i]
				_paint(rects[i], "B" if k == BlockView.BASEMENT else ("R" if k >= blk.storeys else str(k + 1)), 
					BlockView.at_b(blk) if k == BlockView.BASEMENT else (blk.focus == k and not BlockView.at_b(blk)), 
					_tab_hit(rects[i]).has_point(mp), ty2, k)
		return
	for t: Dictionary in _house_drawn:
		var b = t.b
		var n: = PackedInt32Array() if old_tabs else _floor_counts(b)
		_tab(t.one, "1", b.focus_floor == 1, _tab_hit(t.one).has_point(mp), _glow(n, 0))
		if (t.two as Rect2).size.x > 0.0:
			_tab(t.two, "2", b.focus_floor >= 2, _tab_hit(t.two).has_point(mp), _glow(n, 1))
		if (t.get("base", Rect2()) as Rect2).size.x > 0.0:
			_tab(t.base, "B", b.focus_floor == 0, _tab_hit(t.base).has_point(mp))
	for bt: Dictionary in _block_hits:
		var blk = bt.block
		var rects: Array = bt.rects
		var ks: Array = bt.ks
		var n2: = PackedInt32Array() if old_tabs else _storey_counts(blk)
		for i in rects.size():
			var k: int = ks[i]
			var label: = "B" if k == BlockView.BASEMENT else ("R" if k >= blk.storeys else str(k + 1))
			_tab(rects[i], label, BlockView.at_b(blk) if k == BlockView.BASEMENT else (blk.focus == k and not BlockView.at_b(blk)), 
				_tab_hit(rects[i]).has_point(mp), _glow(n2, k) if k >= 0 else 0.0)









static func _glow(n: PackedInt32Array, k: int) -> float:
	var most: = 0
	for c in n:
		most = maxi(most, c)
	if most <= 0 or k < 0 or k >= n.size():
		return 0.0
	return float(n[k]) / float(most)


var _count_id: = 0
var _count_frame: = -100
var _count_n: = PackedInt32Array()



func _storey_counts(blk) -> PackedInt32Array:
	var f: = Engine.get_process_frames()
	var id: int = blk.get_instance_id()
	if id == _count_id and f - _count_frame < BLOCK_OCC_EVERY:
		return _count_n
	var n: = PackedInt32Array()
	n.resize(blk.storeys + 1)
	var watcher: int = game.roof_view.watcher if game.roof_view != null else -1
	var r: Rect2 = (blk.layout.rect as Rect2).grow(-0.1)
	for s in game.soldiers:
		if s.dead or (watcher >= 0 and s.team != watcher):
			continue
		var q: Vector3 = s.global_position
		if r.has_point(Vector2(q.x, q.z)):
			n[blk.layout.storey_of_y(q.y)] += 1
	_count_id = id
	_count_frame = f
	_count_n = n
	return n



func _floor_counts(b) -> PackedInt32Array:
	var f: = Engine.get_process_frames()
	var id: int = b.get_instance_id()
	if id == _count_id and f - _count_frame < BLOCK_OCC_EVERY:
		return _count_n
	var n: = PackedInt32Array([0, 0])
	var watcher: int = game.roof_view.watcher if game.roof_view != null else -1
	for s in game.soldiers:
		if s.dead or (watcher >= 0 and s.team != watcher):
			continue
		var q: Vector3 = s.global_position
		if b.contains(q, -0.2):
			n[0 if q.y < b.upper_y - 0.9 else 1] += 1
	_count_id = id
	_count_frame = f
	_count_n = n
	return n







class Tally:
	var mine: = PackedInt32Array()
	var theirs: = PackedInt32Array()
	var mine_col: = PackedColorArray()
	var theirs_col: = PackedColorArray()
	var most: = 0

	var _by_mine: Array = []
	var _by_theirs: Array = []

	func _init(storeys: int) -> void :
		mine.resize(storeys)
		mine.fill(0)
		theirs.resize(storeys)
		theirs.fill(0)
		mine_col.resize(storeys)
		theirs_col.resize(storeys)
		for i in storeys:
			_by_mine.append({})
			_by_theirs.append({})

	func add(k: int, ours: bool, team: int, force: int) -> void :
		k = clampi(k, 0, mine.size() - 1)
		var key: = team * 64 + clampi(force, 0, 63)
		if ours:
			mine[k] += 1
			_by_mine[k][key] = int(_by_mine[k].get(key, 0)) + 1
		else:
			theirs[k] += 1
			_by_theirs[k][key] = int(_by_theirs[k].get(key, 0)) + 1


	func close(own: int) -> void :
		for k in mine.size():
			most = maxi(most, maxi(mine[k], theirs[k]))
			mine_col[k] = _lead(_by_mine[k], own)
			theirs_col[k] = _lead(_by_theirs[k], -1)

	static func _lead(d: Dictionary, own: int) -> Color:
		var best: = -1
		var n: = 0
		for key: int in d:
			var c: int = d[key]
			if c > n or (c == n and key == own):
				n = c
				best = key
		if best < 0:
			return Color.BLACK
		return Game.force_accent(best >> 6, best & 63)




var _tally: = {}
var _tally_frame: = -100
var _tally_sig: = 0

var tally_passes: = 0




func tally_of(x) -> Tally:
	return _tally.get(x.get_instance_id()) if x != null else null





static func _lit(n: int, most: int) -> float:
	if n <= 0:
		return 0.0
	var top: = maxi(LIT_FULL, most)
	return LIT_ONE + (1.0 - LIT_ONE) * clampf(float(n - 1) / float(top - 1), 0.0, 1.0)



func _count(force: = false) -> void :
	var f: = Engine.get_process_frames()
	var sig: = 17
	for t: Dictionary in _house_drawn:
		sig = (sig * 31 + int(t.b.get_instance_id())) & 2147483647
	for bt: Dictionary in _block_hits:
		sig = (sig * 31 + int(bt.block.get_instance_id())) & 2147483647
	if not force and sig == _tally_sig and f - _tally_frame < BLOCK_OCC_EVERY:
		return
	_tally_sig = sig
	_tally_frame = f
	_tally.clear()
	if game == null or (_house_drawn.is_empty() and _block_hits.is_empty()):
		return
	tally_passes += 1

	var into: Array = []
	for t: Dictionary in _house_drawn:
		var b = t.b
		var r: Rect2 = b.rect
		for w: Rect2 in b.wings:
			r = r.merge(w)
		var ty: = Tally.new(2)
		_tally[b.get_instance_id()] = ty
		into.append([r.grow(0.3), null, b, ty])
	for bt: Dictionary in _block_hits:
		var blk = bt.block
		var ty2: = Tally.new(int(blk.storeys) + 1)
		_tally[blk.get_instance_id()] = ty2
		into.append([(blk.layout.rect as Rect2).grow(-0.1), blk, null, ty2])
	var watcher: int = game.roof_view.watcher if game.roof_view != null else -1

	var home: int = watcher if watcher >= 0 else 0
	for s in game.soldiers:
		if s.dead:
			continue
		var q: Vector3 = s.global_position
		var q2: = Vector2(q.x, q.z)
		for e: Array in into:
			if not (e[0] as Rect2).has_point(q2):
				continue
			var k: = 0
			if e[1] != null:
				k = e[1].layout.storey_of_y(q.y)
			elif e[2].contains(q, -0.2):
				k = 0 if q.y < float(e[2].upper_y) - 0.9 else 1
			else:
				continue
			var ours: bool = int(s.team) == home

			if ours or not (s.fog_hidden or s.downed or s.surrendered):
				(e[3] as Tally).add(k, ours, int(s.team), int(s.force))
			break
	var own: int = home * 64 + clampi(int(game.get("player_force")) if game.get("player_force") != null else 0, 0, 63)
	for e: Array in into:
		(e[3] as Tally).close(own)



func _paint(r: Rect2, label: String, on: bool, hot: bool, ty: Tally, k: int) -> void :
	var a: = 0.0
	var b: = 0.0
	var ca: = Color.BLACK
	var cb: = Color.BLACK
	if ty != null and k >= 0 and k < ty.mine.size():
		a = _lit(ty.mine[k], ty.most)
		b = _lit(ty.theirs[k], ty.most)
		ca = ty.mine_col[k]
		cb = ty.theirs_col[k]
	paint_tab(self, _font, r, label, on, hot, ca, a, cb, b)








static func paint_tab(ci: CanvasItem, font: Font, r: Rect2, label: String, on: bool, hot: bool, 
		mine: Color, mine_lit: float, theirs: Color, theirs_lit: float) -> void :
	if tab_new and HudLook.u2_rest:
		_paint_tab_new(ci, r, label, on, hot, mine, mine_lit, theirs, theirs_lit)
		return
	var lit: = mine_lit > 0.0 or theirs_lit > 0.0
	if mine_lit > 0.0 and theirs_lit > 0.0:
		var half: = floorf(r.size.x * 0.5)
		ci.draw_rect(Rect2(r.position, Vector2(half, r.size.y)), light(mine, mine_lit), true)
		ci.draw_rect(Rect2(r.position + Vector2(half, 0.0), Vector2(r.size.x - half, r.size.y)), 
			light(theirs, theirs_lit), true)
		ci.draw_rect(Rect2(r.position + Vector2(half - 0.5, 0.0), Vector2(1.0, r.size.y)), COL_SEAM, true)
	elif mine_lit > 0.0:
		ci.draw_rect(r, light(mine, mine_lit), true)
	elif theirs_lit > 0.0:
		ci.draw_rect(r, light(theirs, theirs_lit), true)
	else:
		ci.draw_rect(r, COL_BG.lerp(COL_HOT, 0.6) if hot else COL_BG, true)
	ci.draw_rect(r, COL_EDGE, false, 1.0)
	if hot:
		ci.draw_rect(r.grow(-1.0), COL_HOT_EDGE, false, 1.5)
	if on:
		if lit:
			ci.draw_rect(Rect2(r.position + Vector2(1.0, r.size.y - 5.5), Vector2(r.size.x - 2.0, 4.5)), COL_TRAY, true)
		ci.draw_rect(Rect2(r.position + Vector2(2.0, r.size.y - 3.5), Vector2(r.size.x - 4.0, 2.5)), COL_ON, true)
	var size: = 15
	var w: = font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var at: = r.position + Vector2((r.size.x - w) * 0.5, r.size.y - 6.0 - (1.0 if on and lit else 0.0))
	if lit:
		ci.draw_string_outline(font, at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 4, COL_LIT_RIM)
		ci.draw_string(font, at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, size, COL_LIT_INK)
	else:
		ci.draw_string(font, at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, size, COL_ON if on else COL_OFF)





static func _paint_tab_new(ci: CanvasItem, r: Rect2, label: String, on: bool, hot: bool, 
		mine: Color, mine_lit: float, theirs: Color, theirs_lit: float) -> void :
	Dossier.type()
	if _tab_box == null:
		_tab_box = StyleBoxFlat.new()
		_tab_box.set_corner_radius_all(HudLook.R_TILE)
		_tab_box.corner_detail = 4
		_tab_box.anti_aliasing = true
		_half_box = StyleBoxFlat.new()
		_half_box.corner_radius_top_right = HudLook.R_TILE
		_half_box.corner_radius_bottom_right = HudLook.R_TILE
		_half_box.corner_detail = 4
		_half_box.anti_aliasing = true
	var lit: = mine_lit > 0.0 or theirs_lit > 0.0
	var ground: = Color(0.1, 0.106, 0.112, 0.82) if hot else Color(HudLook.SMOKE, 0.72)
	if mine_lit > 0.0:
		ground = light(mine, mine_lit)
	elif theirs_lit > 0.0:
		ground = light(theirs, theirs_lit)

	_tab_box.draw_center = true
	_tab_box.set_border_width_all(0)
	_tab_box.bg_color = ground
	_tab_box.shadow_size = 4
	_tab_box.shadow_offset = Vector2(0.0, 1.5)
	_tab_box.shadow_color = Color(0.0, 0.0, 0.0, 0.22)
	ci.draw_style_box(_tab_box, r)
	if mine_lit > 0.0 and theirs_lit > 0.0:
		var half: = floorf(r.size.x * 0.5)
		_half_box.bg_color = light(theirs, theirs_lit)
		ci.draw_style_box(_half_box, Rect2(r.position + Vector2(half, 0.0), Vector2(r.size.x - half, r.size.y)))
		ci.draw_rect(Rect2(r.position + Vector2(half - 0.5, 1.0), Vector2(1.0, r.size.y - 2.0)), COL_SEAM, true)
	_tab_box.draw_center = false
	_tab_box.shadow_size = 0
	_tab_box.set_border_width_all(1)
	_tab_box.border_color = Color(1.0, 1.0, 1.0, 0.44 if hot else (0.22 if lit else 0.14))
	ci.draw_style_box(_tab_box, r)
	if on:
		var bar: = Rect2(r.position + Vector2(5.0, r.size.y - 4.5), Vector2(r.size.x - 10.0, 2.0))
		if lit:
			ci.draw_rect(bar.grow(1.0), Color(0.0, 0.0, 0.0, 0.5), true)
		ci.draw_rect(bar, HudLook.GOLD, true)
	var f: Font = Dossier.num_font
	var size: = 13
	var w: = f.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var at: = Vector2(roundf(r.position.x + (r.size.x - w) * 0.5), 
		roundf(r.position.y + r.size.y * 0.5 + float(size) * 0.36 - (1.5 if on else 0.0)))
	if lit:
		ci.draw_string_outline(f, at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 3, COL_LIT_RIM)
		ci.draw_string(f, at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, size, COL_LIT_INK)
	else:
		ci.draw_string(f, at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, size, HudLook.GOLD if on else HudLook.QUIET_INK)




static func paint_roof(ci: CanvasItem, r: Rect2, off: bool, hot: bool) -> void :
	if tab_new and HudLook.u2_rest:
		_paint_tab_new(ci, r, "", off, hot, Color.BLACK, 0.0, Color.BLACK, 0.0)
	else:
		paint_tab(ci, ThemeDB.fallback_font, r, "", off, hot, Color.BLACK, 0.0, Color.BLACK, 0.0)
	var ink: Color = HudLook.GOLD if off else Color(1.0, 1.0, 1.0, 0.92 if hot else 0.8)
	var mid: = Vector2(roundf(r.position.x + r.size.x * 0.5), roundf(r.position.y + r.size.y * 0.5) + (0.5 if off else 1.5))

	var w: = 5.5
	ci.draw_polyline(PackedVector2Array([mid + Vector2( - w, 0.0), mid + Vector2( - w, 4.5), mid + Vector2(w, 4.5), mid + Vector2(w, 0.0)]), ink, 1.4, true)
	var up: = -3.2 if off else 0.0
	var roof_ink: = Color(ink, ink.a * 0.55) if off else ink
	ci.draw_polyline(PackedVector2Array([mid + Vector2( - w - 2.5, 0.8 + up), mid + Vector2(0.0, -5.2 + up), mid + Vector2(w + 2.5, 0.8 + up)]), roof_ink, 
		1.4, true)



static func light(col: Color, lit: float) -> Color:
	return COL_BG.lerp(Color(col.r, col.g, col.b, 0.96), 0.16 + 0.84 * clampf(lit, 0.0, 1.0))















const BLOCK_SHOW_RANGE: = 140.0


const BLOCK_OCC_EVERY: = 6
const BLOCK_TAB: = Vector2(30.0, 24.0)


var _block_hits: Array = []

var _last_block = null









const BLOCK_REACH: = 12.0
const BLOCK_LINGER: = 0.9


var cursor_at: = Vector2.INF


func _mouse() -> Vector2:
	return cursor_at if cursor_at.x < INF else get_viewport().get_mouse_position()




func over_tabs(p: Vector2) -> bool:
	for bt: Dictionary in _block_hits:
		if (bt.reach as Rect2).has_point(p):
			return true
	for t: Dictionary in _house_drawn:
		if (t.reach as Rect2).has_point(p):
			return true
	return false




static func _tab_hit(r: Rect2) -> Rect2:
	return r.grow(GAP * 0.5)




func _block_tabs(shown = null) -> Array:
	var out: Array = []
	if game == null or game.arena == null or game.arena.get("blocks") == null:
		return out
	var blocks: Array = game.arena.blocks
	if blocks.is_empty():
		return out
	var cam: = get_viewport().get_camera_3d()
	if cam == null:
		return out
	var pivot: Vector3 = game.camera_focus() if game.has_method("camera_focus") else Vector3.ZERO
	var hover = shown
	var listed: bool = shown is Array
	var hover_reach: bool = old_tabs or not click_on
	var occ: = _blocks_occupied(blocks, pivot) if old_tabs else {}
	for blk in blocks:
		if not is_instance_valid(blk):
			continue
		var b = blk.building
		if b == null or b.fallen:
			continue
		if old_tabs:
			if b.centre.distance_to(pivot) > BLOCK_SHOW_RANGE:
				continue
			if blk != hover and blk.focus < 0 and not occ.has(blk):
				continue
		elif listed:
			if not (shown as Array).has(blk):
				continue
		elif blk != hover:
			continue



		var r: Rect2 = blk.layout.rect
		var top: float = blk.layout.roof_y()
		var lo: = Vector2(INF, INF)
		var hi: = Vector2( - INF, - INF)
		var seen: = false
		for c in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
			for y in [0.0, top]:
				var w: = Vector3(c.x, y, c.y)
				if cam.is_position_behind(w):
					continue
				var sp: = cam.unproject_position(w)
				lo = lo.min(sp)
				hi = hi.max(sp)
				seen = true
		if not seen:
			continue
		var vs: = get_viewport_rect().size


		if listed and not Rect2(Vector2.ZERO, vs).intersects(Rect2(lo, hi - lo)):
			continue

		var has_b: bool = FobHouse.has_b(blk.building)
		var col_h: = (BLOCK_TAB.y + GAP) * float(blk.storeys + 1 + int(has_b))
		var at: = Vector2(hi.x + OFFSET.x, (lo.y + hi.y) * 0.5 - col_h * 0.5)
		if at.x + BLOCK_TAB.x > vs.x * 0.74:
			at.x = lo.x - OFFSET.x - BLOCK_TAB.x
		at.x = clampf(at.x, 8.0, vs.x - BLOCK_TAB.x - 8.0)
		at.y = clampf(at.y, 34.0, vs.y - col_h - 40.0)

		if one():
			at = _spot(Vector2(BLOCK_TAB.x, col_h), Rect2(lo, hi - lo), Vector2(hi.x + OFFSET.x, (lo.y + hi.y) * 0.5 - col_h * 0.5))

		elif listed and _on_panel(Rect2(at, Vector2(BLOCK_TAB.x, col_h))):
			var alt_x: = lo.x - OFFSET.x - BLOCK_TAB.x if at.x > (lo.x + hi.x) * 0.5 else hi.x + OFFSET.x
			alt_x = clampf(alt_x, 8.0, vs.x - BLOCK_TAB.x - 8.0)
			if _on_panel(Rect2(Vector2(alt_x, at.y), Vector2(BLOCK_TAB.x, col_h))):
				continue
			at.x = alt_x
		var rects: Array = []
		var ks: Array = []
		for i in blk.storeys + 1:
			var k: int = blk.storeys - i
			rects.append(Rect2(at + Vector2(0.0, (BLOCK_TAB.y + GAP) * float(i)), BLOCK_TAB))
			ks.append(k)
		if has_b:
			rects.append(Rect2(at + Vector2(0.0, (BLOCK_TAB.y + GAP) * float(blk.storeys + 1)), BLOCK_TAB))
			ks.append(BlockView.BASEMENT)


		var col: = Rect2(at, Vector2(BLOCK_TAB.x, col_h)).grow(BLOCK_REACH)
		var mid_x: = (lo.x + hi.x) * 0.5
		var reach: = col.expand(Vector2(hi.x - 24.0 if at.x > mid_x else lo.x + 24.0, col.position.y))

		if not hover_reach:
			reach = Rect2(at, Vector2(BLOCK_TAB.x, col_h - GAP)).grow(GAP * 0.5)
		out.append({"block": blk, "rects": rects, "ks": ks, "reach": reach})
	return out





var _blk_occ: = {}
var _blk_occ_frame: = -100


func _blocks_occupied(blocks: Array, pivot: Vector3) -> Dictionary:
	var f: = Engine.get_process_frames()
	if f - _blk_occ_frame < BLOCK_OCC_EVERY:
		return _blk_occ
	_blk_occ_frame = f
	_blk_occ.clear()
	var rects: Array[Rect2] = []
	var live: Array = []
	var all: = Rect2()
	for blk in blocks:
		if not is_instance_valid(blk) or blk.building == null or blk.building.fallen:
			continue
		if blk.building.centre.distance_to(pivot) > BLOCK_SHOW_RANGE:
			continue
		var r: Rect2 = blk.building.rect.grow(-0.2)
		all = r if live.is_empty() else all.merge(r)
		rects.append(r)
		live.append(blk)
	if live.is_empty():
		return _blk_occ
	var watcher: int = game.roof_view.watcher if game.roof_view != null else -1
	for s in game.soldiers:
		if s.dead or (watcher >= 0 and s.team != watcher):
			continue
		var q: = Vector2(s.global_position.x, s.global_position.z)
		if not all.has_point(q):
			continue
		for i in rects.size():
			if rects[i].has_point(q):
				_blk_occ[live[i]] = true
				break
	return _blk_occ


func _block_click(p: Vector2) -> bool:
	for bt: Dictionary in _block_hits:
		var rects: Array = bt.rects
		for i in rects.size():
			if _tab_hit(rects[i]).has_point(p):
				var blk = bt.block
				var k: int = bt.ks[i]
				if k == BlockView.BASEMENT:
					BlockView.look(blk, BlockView.NONE if BlockView.at_b(blk) else k)
				else:
					BlockView.look(blk, BlockView.NONE if (blk.focus == k and not BlockView.at_b(blk)) else k)
				BlockCutaway.pin(blk)
				_last_block = blk
				return true
	return false


func _block_key(e: InputEventKey) -> bool:
	if not e.pressed or e.echo or map_up() or below():
		return false

	var pt = _pointed() if (old_tabs or not click_on) else _under(_mouse())
	var blk = pt if pt is PanelBlock else null
	if blk == null:
		blk = _last_block if _last_block != null and is_instance_valid(_last_block) else null
	if blk == null:
		return false
	var code: = e.keycode
	if code == KEY_PAGEUP:
		BlockView.step(blk, 1)
	elif code == KEY_PAGEDOWN:
		BlockView.step(blk, -1)
	elif code == KEY_HOME:
		BlockView.look(blk, BlockView.NONE)
	elif e.alt_pressed and code == KEY_R:
		BlockView.look(blk, blk.storeys)
	elif e.alt_pressed and code >= KEY_1 and code <= KEY_9:
		var k: int = code - KEY_1
		if k >= blk.storeys:
			return false
		BlockView.look(blk, k)
	else:
		return false
	BlockCutaway.pin(blk)
	_last_block = blk
	return true





func _tab(r: Rect2, label: String, on: bool, hot: = false, glow: = 0.0) -> void :
	var light: = glow > 0.55
	var bg: = COL_BG.lerp(COL_GLOW, glow)
	if hot and not light:
		bg = bg.lerp(COL_HOT, 0.6)
	draw_rect(r, bg, true)
	draw_rect(r, COL_EDGE, false, 1.0)
	if hot:
		draw_rect(r.grow(-1.0), COL_HOT_EDGE, false, 1.5)
	if on:



		draw_rect(Rect2(r.position + Vector2(2.0, r.size.y - 3.5), 
			Vector2(r.size.x - 4.0, 2.5)), COL_ON_DEEP if light else COL_ON, true)
	var col: = COL_GLOW_INK if light else (COL_ON if on else COL_OFF.lerp(Color.WHITE, glow))
	var size: = 15
	var w: = _font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	draw_string(_font, r.position + Vector2((r.size.x - w) * 0.5, r.size.y - 6.0), 
		label, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)








func _input(e: InputEvent) -> void :
	if e is InputEventKey:
		if _block_key(e):
			get_viewport().set_input_as_handled()
		return

	if wheel_floors_on and e is InputEventMouseButton and e.pressed and e.alt_pressed\
	and (e.button_index == MOUSE_BUTTON_WHEEL_UP or e.button_index == MOUSE_BUTTON_WHEEL_DOWN):
		if _wheel_floor(1 if e.button_index == MOUSE_BUTTON_WHEEL_UP else -1):
			get_viewport().set_input_as_handled()
		return
	if not (e is InputEventMouseButton) or e.button_index != MOUSE_BUTTON_LEFT:
		return
	if not e.pressed:


		var from: = _press_at
		_press_at = Vector2.INF
		if from.x < INF and from.distance_to(e.position) <= CLICK_SLOP\
		and get_viewport().gui_get_hovered_control() == null:
			_world_click(e.position)
		return
	var p: Vector2 = e.position
	_press_at = Vector2.INF
	if _block_click(p):
		get_viewport().set_input_as_handled()
		return
	for b in _hits:
		var r: Array = _hits[b]
		if (r[0] as Rect2).size.x > 0.0 and _tab_hit(r[0]).has_point(p):
			_house_pick(b, 1)
			get_viewport().set_input_as_handled()
			return
		if (r[1] as Rect2).size.x > 0.0 and _tab_hit(r[1]).has_point(p):
			_house_pick(b, 2)
			get_viewport().set_input_as_handled()
			return
		if r.size() > 2 and (r[2] as Rect2).size.x > 0.0 and _tab_hit(r[2]).has_point(p):
			_house_pick(b, 0)
			get_viewport().set_input_as_handled()
			return
		if r.size() > 3 and (r[3] as Rect2).size.x > 0.0 and _tab_hit(r[3]).has_point(p):
			_roof_pick(b)
			get_viewport().set_input_as_handled()
			return
	_press_at = p







static var wheel_floors_on: = not UserArgs.args.has("--nofloorwheel")


func _wheel_floor(dir: int) -> bool:
	if map_up() or below():
		return false
	var pt = _under(_mouse())
	if pt == null and _last_block != null and is_instance_valid(_last_block):
		pt = _last_block
	if pt == null:
		return false
	if pt is PanelBlock:
		BlockView.step(pt, dir)
		BlockCutaway.pin(pt)
		_last_block = pt
		return true
	if pt.get("focus_floor") == null or ( not pt.has_upper and not FobHouse.has_b(pt)):
		return false
	var k: int = clampi(int(pt.focus_floor) + dir, 0 if FobHouse.has_b(pt) else 1, 2 if pt.has_upper else 1)
	var rv = game.roof_view if game != null else null

	if k == int(pt.focus_floor) and rv != null and rv.pinned(pt):
		return true
	_house_pick(pt, k)
	return true




func _house_pick(b, k: int) -> void :


	if Parliament.pick_floor(b, k):
		return
	var rv = game.roof_view if game != null else null
	if house_pin_on and rv != null and rv.pinned(b) and b.focus_floor == k and not _occupied(b):
		rv.unpin(b)
		return
	b.focus_floor = k
	if house_pin_on and rv != null:
		rv.pin(b)










static var roof_click_on: bool = not UserArgs.args.has("--oldroofclick")

static var roof_clicks: = 0


func _open_on_click(b) -> void :
	if not roof_click_on or b == null or not is_instance_valid(b) or not roof_button(b) or not _occupied(b):
		return
	var rv = game.roof_view if game != null else null
	if rv == null or not is_instance_valid(rv) or rv.is_open(b):
		return
	b.focus_floor = 2 if b.has_upper and not RoofView.deck_house(b) and RoofView.roof_over_upper(b) else 1
	rv.pin(b)
	roof_clicks += 1




func roof_rect(b) -> Rect2:
	if b == null or not _hits.has(b):
		return Rect2()
	var r: Array = _hits[b]
	if r.size() < 4 or (r[3] as Rect2).size.x <= 0.0:
		return Rect2()
	return get_global_transform() * (r[3] as Rect2)




func _roof_pick(b) -> void :
	var rv = game.roof_view if game != null else null
	if rv == null or not is_instance_valid(rv):
		return
	if rv.is_open(b):
		rv.shut(b)
		return

	b.focus_floor = 2 if b.has_upper and not RoofView.deck_house(b) and RoofView.roof_over_upper(b) else 1
	rv.pin(b)
