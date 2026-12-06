class_name RoofView
extends Node



































var watcher: = -1


const FADE_RATE: = 3.2











const OPEN_INSET: = -0.2
const KEEP_PAD: = 0.8
const HOLD_S: = 1.5















const ROOF_GHOST: = 0.26






static var roof_ghost: float = ROOF_GHOST\
if (UserArgs.args.has("--roofghost") and not UserArgs.args.has("--noroofghost")) else 0.0




static var roof_sun: bool = not UserArgs.args.has("--roofshade")

























static var roof_depth: bool = UserArgs.args.has("--roofdepth")
static var roof_rank: bool = not UserArgs.args.has("--noroofrank")
const RANK_FIRST: = -120

var game: Node = null

const HOUSE_INSIDE: = preload("res://scripts/world/house_inside.gd")

const ROOF_WIPE: = preload("res://scripts/ui/roof_wipe.gd")


var _resting: = {}


var _seen: = {}
var _clock: = 0.0

var _seen_arena: Node = null


var _ranked: = {}




var _ghost: = RoofGhostMats.new()





const PIN_S: = 60.0
var _pins: = {}



const KEPT_S: = 20.0
var _kept: = {}
















static var old_default: bool = UserArgs.args.has("--oldroofview")


static var old_upper_cut: bool = UserArgs.args.has("--oldrubblecut")
var old_pass: bool = old_default

const CELL: = 16.0


var _grid: = {}

var _order: = {}



var _grid_n: = 0
var _grid_first: Object = null
var _grid_last: Object = null

var _live: = {}

var _low: = {}


var _xrayed: = {}


var _roofless: = {}


func setup(g: Node) -> void :
	game = g
	var cfg = g.cfg


	var side = g.get("player_team")
	watcher = -1 if cfg.spectator else (side if side is int else 0)











static var deck_cut_on: bool = not UserArgs.args.has("--olddeckhouse")
const ROOF_TERRACE: = preload("res://scripts/world/roof_terrace.gd")
static var deck_opened: = 0


static func deck_house(b) -> bool:
	return deck_cut_on and b.has_upper and not b.floor_parts.is_empty()\
	and (b.roof == null or not is_instance_valid(b.roof))



static func _opens(b) -> bool:
	return (b.roof != null and is_instance_valid(b.roof)) or deck_house(b)




static func roof_over_upper(b) -> bool:
	if b == null or not b.has_upper:
		return false
	var r: Rect2 = b.upper_rect if b.upper_rect.has_area() else b.rect
	for list in [[b.roof], b.roof_sections, b.roof_gables, b.roof_parts]:
		for n in list:
			if not (n is Object) or not is_instance_valid(n) or not (n is GeometryInstance3D):
				continue
			var box: AABB = (n as GeometryInstance3D).global_transform * (n as GeometryInstance3D).get_aabb()
			if box.end.y > float(b.upper_y) + 2.0 and Rect2(box.position.x, box.position.z, box.size.x, box.size.z).intersection(r).get_area() > 4.0:
				return true
	return false



func pin(b) -> void :
	if b != null:
		_pins[b] = _clock + PIN_S
		_kept.erase(b)


func unpin(b) -> void :
	_pins.erase(b)



func shut(b) -> void :
	if b == null:
		return
	_pins.erase(b)
	_seen.erase(b)
	_live[b] = true
	_kept[b] = _clock



func kept(b) -> bool:
	return _kept.has(b)


func pinned(b) -> bool:
	return _pins.has(b)



func update(delta: float) -> void :
	if game == null or game.arena == null:
		return
	_clock += delta
	if _seen_arena != game.arena:
		_seen_arena = game.arena
		_seen.clear()
		_ranked.clear()
		_ghost.clear()
		_pins.clear()
		_kept.clear()
		ROOF_WIPE.clear()
		_reset_index()
	if old_pass:
		_update_all(delta)
		return
	_index()
	var buildings: Array = game.arena.buildings

	var occupied: = {}
	_roofless.clear()
	for s in game.soldiers:

		if s.dead:
			continue
		if watcher >= 0 and s.team != watcher:
			continue
		var p: Vector3 = s.global_position
		var near = _grid.get(Vector2i(floori(p.x / CELL), floori(p.z / CELL)))
		if near == null:
			continue
		for i: int in near:
			var b = buildings[i]
			if occupied.has(b):
				continue
			if not _opens(b):
				if not b.fallen and b.block == null and b.get("hall") == null and b.contains(p, OPEN_INSET):
					_roofless[b] = true
				continue

			if deck_house(b) and p.y > float(b.upper_y) - 0.8:
				continue

			if b.opens_roof(p, KEEP_PAD if _seen.has(b) else OPEN_INSET):

				if _kept.has(b):
					_kept[b] = _clock
				else:
					occupied[b] = true
	if not _kept.is_empty():
		for b in _kept.keys():
			if _clock - float(_kept[b]) > KEPT_S or b.fallen or not _opens(b):
				_kept.erase(b)

	if not _pins.is_empty():
		for b in _pins.keys():
			if _clock >= float(_pins[b]) or b.fallen or not _opens(b):
				_pins.erase(b)
			else:
				occupied[b] = true
	for b in occupied:
		_live[b] = true



	for b in _seen:
		_live[b] = true

	var visit: Array = _live.keys()
	if visit.size() > 1:
		visit.sort_custom( func(x, y) -> bool: return int(_order.get(x, 0)) < int(_order.get(y, 0)))
	for b in visit:
		if not _opens(b):
			_live.erase(b)


			_seen.erase(b)
			_low.erase(b)
			ROOF_WIPE.let_go(b)
			continue
		_step(b, occupied.has(b), delta)
		if not _seen.has(b) and b.roof_alpha >= 1.0 and b.floor_alpha >= 1.0:
			_live.erase(b)
	_update_xray_live()
	_line_pass()




func _update_all(delta: float) -> void :
	for b in game.arena.buildings:



		if not _opens(b):

			_seen.erase(b)
			continue
		var was_open: bool = _seen.has(b)

		var pad: float = KEEP_PAD if was_open else OPEN_INSET
		var occupied: = false
		for s in game.soldiers:








			if s.dead:
				continue
			if watcher >= 0 and s.team != watcher:
				continue

			if deck_house(b) and s.global_position.y > float(b.upper_y) - 0.8:
				continue
			if b.opens_roof(s.global_position, pad):
				occupied = true
				break

		if _pins.has(b):
			if _clock >= float(_pins[b]) or b.fallen:
				_pins.erase(b)
			else:
				occupied = true
		_step(b, occupied, delta)
	_update_xray()
	_line_pass()




func _step(b, in_it: bool, delta: float) -> void :
	var was_open: bool = _seen.has(b)
	var occupied: = in_it
	if occupied:
		_seen[b] = _clock
	elif was_open:

		if _clock - float(_seen[b]) < HOLD_S:
			occupied = true
		else:
			_seen.erase(b)



	var roof_want: = 1.0
	var floor_want: = 1.0
	if occupied:



		roof_want = roof_ghost
		floor_want = 0.0 if (b.has_upper and b.focus_floor <= 1) else 1.0

		if not old_pass and ROOF_WIPE.takes(b) and b.roof_alpha > 0.03:
			floor_want = minf(1.0, maxf(floor_want, b.floor_alpha))









	var was: float = b.roof_alpha
	var wipe: bool = not old_pass and ROOF_WIPE.takes(b)
	b.roof_alpha = ROOF_WIPE.step(b, b.roof_alpha, roof_want, delta) if wipe\
	else move_toward(b.roof_alpha, roof_want, delta * FADE_RATE)
	if not is_equal_approx(was, b.roof_alpha):







		if wipe:
			ROOF_WIPE.at(b, b.roof_alpha)
		elif b.roof != null and is_instance_valid(b.roof):
			_set_roof_part_alpha(b.roof, b.roof_alpha, b)
			b.roof.visible = b.roof_alpha > 0.02




		for part in (b.roof_parts if not wipe else []):
			if is_instance_valid(part):
				_set_roof_part_alpha(part, b.roof_alpha, b)




		for m in b.roof_merges:
			m.set_ghost(b.roof_alpha < RoofGhostMats.OPAQUE)


		HOUSE_INSIDE.show(b, b.roof_alpha < 0.999)



		if roof_sun and roof_ghost <= 0.02:
			var lit: bool = b.roof_alpha < 0.5
			for m in b.roof_merges:
				m.set_shade( not lit)
			for sh in b.shadow_roofs:
				if not is_instance_valid(sh):
					continue
				if lit and sh.visible:
					sh.visible = false
					sh.set_meta(&"sun_off", true)
				elif not lit and sh.has_meta(&"sun_off"):
					sh.remove_meta(&"sun_off")
					sh.visible = true




		if roof_rank and not wipe and b.roof_alpha < 0.999 and not _ranked.has(b):
			_ranked[b] = true
			_rank(b)


	if not FobHouse.all.is_empty():
		FobHouse.show_basement(b, occupied and b.focus_floor == 0)
	if b.has_upper and not b.floor_parts.is_empty():
		var was_floor: float = b.floor_alpha

		var deck_wipe: bool = not old_pass and ROOF_WIPE.takes_deck(b)
		b.floor_alpha = ROOF_WIPE.step(b, b.floor_alpha, floor_want, delta) if deck_wipe\
		else move_toward(b.floor_alpha, floor_want, delta * FADE_RATE)
		if not is_equal_approx(was_floor, b.floor_alpha):
			if deck_wipe:
				ROOF_WIPE.at(b, b.floor_alpha)
			for fp in (b.floor_parts if not deck_wipe else []):
				if not is_instance_valid(fp):
					continue


				if RoofGhostMats.on:
					set_alpha(_ghost.wear(b, fp, b.floor_alpha), b.floor_alpha)
				else:
					set_alpha(fp.material_override as BaseMaterial3D, 
						b.floor_alpha)
				fp.visible = b.floor_alpha > 0.02


			if not old_upper_cut and not deck_wipe:
				for up in b.upper_parts:
					if is_instance_valid(up):
						_set_roof_part_alpha(up, b.floor_alpha, b)


			if deck_cut_on:
				ROOF_TERRACE.cut(b, b.floor_alpha <= 0.5)
			if roof_sun and roof_ghost <= 0.02:
				var lit_f: bool = b.floor_alpha < 0.5
				for sf in b.shadow_floors:
					if not is_instance_valid(sf):
						continue
					if lit_f and sf.visible:
						sf.visible = false
						sf.set_meta(&"sun_off", true)
					elif not lit_f and sf.has_meta(&"sun_off"):
						sf.remove_meta(&"sun_off")
						sf.visible = true
	if b.roof_alpha <= 0.5:
		_low[b] = true
	else:
		_low.erase(b)




func _index() -> void :
	var list: Array = game.arena.buildings
	var n: = list.size()
	if n < _grid_n or (_grid_n > 0 and (list[0] != _grid_first or list[_grid_n - 1] != _grid_last)):
		_reset_index()
	for i in range(_grid_n, n):
		var b = list[i]
		_order[b] = i


		var r: Rect2 = b.rect
		if not b.wings.is_empty():
			r = b.wings[0]
			for w: Rect2 in b.wings:
				r = r.merge(w)
		if b.roof_zone.has_area():
			r = r.merge(b.roof_zone)
		r = r.grow(KEEP_PAD)
		for cx in range(floori(r.position.x / CELL), floori(r.end.x / CELL) + 1):
			for cz in range(floori(r.position.y / CELL), floori(r.end.y / CELL) + 1):
				var k: = Vector2i(cx, cz)
				var cell: PackedInt32Array = _grid.get(k, PackedInt32Array())
				cell.append(i)
				_grid[k] = cell
	_grid_n = n
	if n > 0:
		_grid_first = list[0]
		_grid_last = list[n - 1]


func _reset_index() -> void :
	_grid.clear()
	_order.clear()
	_grid_n = 0
	_grid_first = null
	_grid_last = null
	_live.clear()
	_low.clear()


	_ghost.clear()



















static func set_alpha(m: BaseMaterial3D, alpha: float) -> void :
	if m == null:
		return
	var want: = BaseMaterial3D.TRANSPARENCY_ALPHA if alpha < 0.999\
	else BaseMaterial3D.TRANSPARENCY_DISABLED
	if m.transparency != want:
		m.transparency = want
		if want == BaseMaterial3D.TRANSPARENCY_ALPHA:


			m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS if roof_depth\
			else BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
	m.albedo_color.a = alpha







static func set_ghost(m: ShaderMaterial, pair: Array, alpha: float) -> void :
	if m == null or pair.size() < 2:
		return
	var want: Shader = pair[1] if alpha < 0.999 else pair[0]
	if m.shader != want:
		m.shader = want
	m.set_shader_parameter(&"ghost", alpha)





static func _roof_materials(b) -> Array:
	var out: Array = []
	var seen: = {}
	if b.roof != null and is_instance_valid(b.roof):
		_collect(b.roof, out, seen)
	for part in b.roof_parts:
		if is_instance_valid(part):
			_collect(part, out, seen)
	return out


static func _collect(n: Node, out: Array, seen: Dictionary) -> void :
	if n is GeometryInstance3D:
		var gi: = n as GeometryInstance3D
		var mats: Array = [gi.material_override]
		if gi is MeshInstance3D:
			var mi: = gi as MeshInstance3D
			for k in mi.get_surface_override_material_count():
				mats.append(mi.get_surface_override_material(k))
		for m in mats:
			if m is BaseMaterial3D and not seen.has(m):
				seen[m] = true
				out.append(m)

	for c in n.get_children():
		_collect(c, out, seen)




static func _rank(b) -> void :
	var mats: = _roof_materials(b)
	for k in mats.size():
		(mats[k] as BaseMaterial3D).render_priority = clampi(RANK_FIRST + k, 
			RANK_FIRST, -1)













func _set_roof_part_alpha(part: Node, alpha: float, b = null) -> void :
	if part is GeometryInstance3D:
		var visual: = part as GeometryInstance3D
		var copies: bool = b != null and RoofGhostMats.on
		if copies:
			set_alpha(_ghost.wear(b, visual, alpha), alpha)
		else:
			set_alpha(visual.material_override as BaseMaterial3D, alpha)






		if visual.material_override is ShaderMaterial and visual.has_meta(&"ghost_shaders"):
			set_ghost(visual.material_override as ShaderMaterial, 
				visual.get_meta(&"ghost_shaders") as Array, alpha)
		if visual is MeshInstance3D:
			var mesh: = visual as MeshInstance3D
			if copies:
				_ghost.wear_surfaces(mesh, alpha)
			else:
				_set_surface_alpha_own(mesh, alpha)
		visual.visible = alpha > 0.02
	for child in part.get_children():
		_set_roof_part_alpha(child, alpha, b)







func _set_surface_alpha_own(mesh: MeshInstance3D, alpha: float) -> void :
	if not mesh.has_meta("roof_fade_materials"):
		for surface in mesh.get_surface_override_material_count():







			var active: Material = mesh.get_surface_override_material(surface)
			if active == null and mesh.mesh != null:
				active = mesh.mesh.surface_get_material(surface)
			if active == null:
				continue
			var faded: = active.duplicate() as BaseMaterial3D
			if faded != null:
				mesh.set_surface_override_material(surface, faded)
		mesh.set_meta("roof_fade_materials", true)
	for surface in mesh.get_surface_override_material_count():
		var over: = mesh.get_surface_override_material(surface)



		if over is ShaderMaterial:
			if over.has_meta(&"ghost_shaders"):
				set_ghost(over as ShaderMaterial, 
					over.get_meta(&"ghost_shaders") as Array, alpha)
			continue
		set_alpha(over as BaseMaterial3D, alpha)




















func _update_xray() -> void :
	for s in game.soldiers:
		_xray_one(s, game.arena.building_at(s.global_position))






	if _resting.size() > game.retired.size():
		_resting.clear()
	for s in game.retired:
		if not is_instance_valid(s):
			continue
		if not _resting.has(s):
			_resting[s] = game.arena.building_at(s.global_position)
		_xray_one(s, _resting[s])








func _update_xray_live() -> void :
	if _resting.size() > game.retired.size():
		_resting.clear()
	for s in game.retired:
		if is_instance_valid(s) and not _resting.has(s):
			_resting[s] = game.arena.building_at(s.global_position)
	var down: Array = []
	for b in _low:
		if b.has_upper:
			down.append(b)

	if game.arena.get("blocks") != null:
		for blk in game.arena.blocks:
			if is_instance_valid(blk) and blk.focus >= 0 and blk.focus < blk.storeys:
				down.append(blk.building)
	if down.is_empty():
		for s in _xrayed.keys():
			if is_instance_valid(s):
				s.set_xray(false, Color.WHITE)
		_xrayed.clear()
		return
	for s in game.soldiers:
		var p: Vector3 = s.global_position
		var b = null
		for d in down:
			if d.contains(p):
				b = game.arena.building_at(p)
				break
		_xray_one(s, b)
	for s in game.retired:
		if is_instance_valid(s):
			_xray_one(s, _resting[s])


func _xray_one(s, b) -> void :


	if b != null and b.block != null:
		var f: int = b.block.focus
		var cut: bool = f >= 0 and f < b.block.storeys
		var off: bool = cut and b.block.layout.storey_of_y(s.global_position.y) != f
		s.set_xray(off, _tint(s))
		if off:
			_xrayed[s] = true
		else:
			_xrayed.erase(s)
		return
	if b == null or not b.has_upper or b.roof_alpha > 0.5:
		s.set_xray(false, Color.WHITE)
		_xrayed.erase(s)
		return
	var on_upper: bool = s.global_position.y > b.upper_y - 1.0
	var focused: bool = (b.focus_floor >= 2) == on_upper
	s.set_xray( not focused, _tint(s))
	if focused:
		_xrayed.erase(s)
	else:
		_xrayed[s] = true





const FLOOR_OUTLINE: = preload("res://scripts/ui/floor_outline.gd")
var _line_tick: = 0


static func _tint(s) -> Color:
	return FLOOR_OUTLINE.tint_of(s) if FLOOR_OUTLINE.on else Game.TEAM_ACCENT[s.team]




func _line_pass() -> void :
	if _xrayed.is_empty() or not FLOOR_OUTLINE.on:
		return
	_line_tick += 1
	if _line_tick < FLOOR_OUTLINE.EVERY:
		return
	_line_tick = 0
	for s in _xrayed.keys():
		if is_instance_valid(s):
			s.line_refresh()
		else:
			_xrayed.erase(s)




func open_now() -> Array:
	return _seen.keys()



func is_open(b) -> bool:
	return _seen.has(b)




func roofless_now() -> Array:
	return _roofless.keys()
