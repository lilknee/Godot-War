class_name RoomLights
extends Node3D




























static var on: bool = not UserArgs.args.has("--noroomlights")
static var shadows_flag: bool = not UserArgs.args.has("--noroomshadows")


const EVERY: = 6

const LIGHTS: = [0, 8, 14, 20, 24, 28, 32, 32]
const SHADOWS: = [0, 0, 1, 2, 4, 6, 8, 8]





const ATLAS: = 2048
static var small_atlas: bool = not UserArgs.args.has("--oldlampatlas")


const COMPAT_LIGHTS: = 8

const ZOOM_SHADOWED: = 64.0
const ZOOM_LIT: = 120.0

const FADE_S: = 0.35

const UNDER_CEILING: = 0.42
const LAMP_TOP: = 2.75

const CONE: = 72.0
const CONE_SOFT: = 0.55
const FALLOFF: = 0.85

const ROOM_MAX: = 7.5

const HOUSE_COL: = Color(1.0, 0.8, 0.58)
const BLOCK_COL: = Color(1.0, 0.84, 0.66)

const PARL_COL: = Color(1.0, 0.74, 0.47)






const PARL_CELL: = 13.5
const PARL_HANG: = 1.1
const PARL_TOP: = 4.3
const PARL_HALL_ENERGY: = 1.6
const PARL_PRIO: = 400.0
const ENERGY: = 3.0








const CAST_LAYER: = 1 << 16

static var cast_mask_on: bool = not UserArgs.args.has("--oldlampcast")



const KEEP_PX: = 140.0

var game: Node = null
var _frame: = 0
var _arena: Node = null
var _lamps: Array[Lamp] = []

var _by_key: = {}
var _fading: = false


var _tagged: = {}
var _man_tag: = {}

static var asked: = 0
static var lit: = 0
static var casting: = 0
static var passes: = 0


class Lamp:
	var light: SpotLight3D
	var key: = -1
	var want: = 0.0
	var full: = ENERGY


	var shade_want: = 0.0



class Want:
	var key: = 0
	var at: = Vector3.ZERO
	var reach: = 4.0
	var col: = HOUSE_COL
	var men: = 0
	var px: = 0.0
	var score: = 0.0


	var energy: = ENERGY
	var prio: = 0.0


func setup(g: Node) -> void :
	game = g

	FxPin.pin(self)
	set_process(false)
	if small_atlas and on:
		var vp: Viewport = g.get_viewport() if g is Node else null
		if vp != null and vp.positional_shadow_atlas_size > ATLAS:
			vp.positional_shadow_atlas_size = ATLAS



func pump() -> bool:
	if game == null:
		return false
	_frame += 1
	if _frame % EVERY != 0:
		return false
	var arena = game.get("arena")
	if arena != _arena:
		_arena = arena
		_release_all()
		_tagged.clear()
		_man_tag.clear()
	if arena == null or not on:
		if not _by_key.is_empty():
			_release_all()
		return false
	var cam: Camera3D = game.get("camera")
	var preset: int = int(game.quality.preset) if game.get("quality") != null else 3
	preset = clampi(preset, 0, LIGHTS.size() - 1)
	var budget: int = LIGHTS[preset]
	var shadow_budget: int = SHADOWS[preset] if shadows_flag else 0
	if Quality.is_compat():
		budget = mini(budget, COMPAT_LIGHTS)
		shadow_budget = 0
	var zoom: = cam.size if cam != null and cam.projection == Camera3D.PROJECTION_ORTHOGONAL else 30.0
	if zoom > ZOOM_SHADOWED:
		shadow_budget = 0
	if zoom > ZOOM_LIT or cam == null:
		budget = 0
	var wants: Array = []
	if budget > 0:
		_gather(arena, wants)
	asked = wants.size()
	if wants.is_empty() and _by_key.is_empty():
		passes += 1
		lit = 0
		casting = 0
		return true

	var vp: = get_viewport()
	var size: = vp.get_visible_rect().size if vp != null else Vector2(1600, 900)
	var mid: = size * 0.5
	var ppm: float = size.y / maxf(zoom, 1.0)
	var on_screen: Array = []
	for w: Want in wants:
		if cam.is_position_behind(w.at):
			continue
		var p: = cam.unproject_position(w.at)
		var r: float = w.reach * ppm
		if p.x < - r or p.y < - r or p.x > size.x + r or p.y > size.y + r:
			continue
		w.px = p.distance_to(mid)
		w.score = w.px - (KEEP_PX if _by_key.has(w.key) else 0.0) - w.prio
		if w.men > 0:
			w.score -= 100000.0 + float(w.men) * 50.0
		on_screen.append(w)
	on_screen.sort_custom( func(a: Want, b: Want) -> bool: return a.score < b.score)
	if on_screen.size() > budget:
		on_screen.resize(budget)

	var keep: = {}
	for w: Want in on_screen:
		keep[w.key] = true
	for k in _by_key.keys():
		if not keep.has(k):
			var lamp: Lamp = _by_key[k]
			lamp.want = 0.0
			lamp.key = -1
			_by_key.erase(k)
			_fading = true
	var n_cast: = 0
	var n_lit: = 0
	for i in on_screen.size():
		var w: Want = on_screen[i]
		var lamp: Lamp = _by_key.get(w.key)
		if lamp == null:
			lamp = _free_lamp()
			if lamp == null:
				break
			lamp.key = w.key
			_by_key[w.key] = lamp
			_place(lamp, w)
		var cast: = n_cast < shadow_budget
		lamp.shade_want = 1.0 if cast else 0.0
		if cast:
			n_cast += 1
			if not lamp.light.shadow_enabled:
				lamp.light.shadow_opacity = 0.0
				lamp.light.shadow_enabled = true
		lamp.want = 1.0
		lamp.light.visible = true
		n_lit += 1
		_fading = true
	lit = n_lit
	casting = n_cast
	passes += 1
	if _fading:
		set_process(true)
	return true


func _process(delta: float) -> void :
	var step: = delta / FADE_S
	var moving: = false
	for lamp: Lamp in _lamps:
		var l: = lamp.light
		if not l.visible:
			continue
		var cur: float = l.light_energy / maxf(lamp.full, 0.001)
		var to: = move_toward(cur, lamp.want, step)
		l.light_energy = to * lamp.full
		if l.shadow_enabled:
			var sw: float = lamp.shade_want if lamp.want > 0.0 else 0.0
			var so: = move_toward(l.shadow_opacity, sw, step)
			l.shadow_opacity = so
			if not is_equal_approx(so, sw):
				moving = true
			elif sw <= 0.0:
				l.shadow_enabled = false
		if not is_equal_approx(to, lamp.want):
			moving = true
		elif lamp.want <= 0.0:

			l.visible = false
			l.shadow_enabled = false
	_fading = moving
	if not moving:
		set_process(false)



func _gather(arena: Node, out: Array) -> void :
	var rv = game.get("roof_view")
	if rv != null:
		for b in rv.open_now():
			if b == null or b.fallen or b.block != null:
				continue
			if float(b.roof_alpha) >= 0.999 and not RoofView.deck_house(b):
				continue
			_house_rooms(b, out)
			_tag_house(b, arena)

		for b in rv.roofless_now():
			if b != null and not b.fallen:
				_house_rooms(b, out)
				_tag_house(b, arena)
	var blocks = arena.get("blocks")
	if blocks != null:
		for blk in blocks:
			if not is_instance_valid(blk) or blk.building == null or blk.building.fallen:
				continue
			var k: int = blk.focus
			if k < 0 or k >= blk.storeys:
				continue

			if int(blk.building.focus_floor) == 0:
				continue
			_block_rooms(blk, k, out)
			_tag_block(blk, k)

	var rb = WALL_CUT.ruin
	if rb != null and is_instance_valid(rb) and rb.building != null and not rb.building.fallen and rb.focus < 0:
		_block_rooms(rb, rb.storeys - 1, out, true)
		_tag_block(rb, rb.storeys - 1)


	if not Parliament.all.is_empty():
		_parl_rooms(out)
	_count_men(out)


func _house_rooms(b, out: Array) -> void :

	if int(b.focus_floor) == 0:
		return
	var upper: bool = b.has_upper and int(b.focus_floor) >= 2

	if upper and RoofView.deck_house(b):
		return
	var base: float = float(b.centre.y)
	var floor_y: float = float(b.upper_y) if upper else base
	var ceil_h: float = BuildingGen.WALL_H
	var rects: Array = []
	for r in b.rooms:
		rects.append(r.rect)
	if rects.is_empty():
		rects.append(b.rect)
	var ur: Rect2 = b.upper_rect if (upper and b.upper_rect.has_area()) else Rect2()
	var idx: = 0
	for r: Rect2 in rects:
		if upper and ur.has_area():
			r = r.intersection(ur)
			if not r.has_area():
				idx += 1
				continue
		_rect_lamps(r, floor_y, ceil_h, hash([b.get_instance_id(), 2 if upper else 1, idx]), HOUSE_COL, out)
		idx += 1


func _block_rooms(blk, k: int, out: Array, open_only: = false) -> void :
	var L: PanelLayout = blk.layout
	var floor_y: float = L.floor_y(k)
	for s in L.sections.size():
		if blk.cell[blk.chunk_index(s, k)] != 1:
			continue
		if open_only and blk.roof_alive(s):
			continue
		for room in PanelLayout.ROOMS:
			var r: Rect2 = L.world_rect(L.room_rect(s, room)).grow(-0.08)
			if not r.has_area():
				continue
			_rect_lamps(r, floor_y, PanelLayout.STOREY_H, hash([blk.get_instance_id(), k, s, room]), BLOCK_COL, out)



func _rect_lamps(r: Rect2, floor_y: float, ceil_h: float, key: int, col: Color, out: Array) -> void :
	var nx: = maxi(1, int(ceil(r.size.x / ROOM_MAX)))
	var nz: = maxi(1, int(ceil(r.size.y / ROOM_MAX)))
	var cw: = r.size.x / float(nx)
	var cd: = r.size.y / float(nz)
	var h: = minf(ceil_h - UNDER_CEILING, LAMP_TOP)
	for i in nx:
		for j in nz:
			var w: = Want.new()
			w.key = key if nx * nz == 1 else hash([key, i, j])
			w.at = Vector3(r.position.x + cw * (float(i) + 0.5), floor_y + h, r.position.y + cd * (float(j) + 0.5))
			w.reach = sqrt(cw * cw * 0.25 + cd * cd * 0.25 + h * h) + 0.35
			w.col = col
			out.append(w)




func _count_men(out: Array) -> void :
	if out.is_empty():
		return
	var soldiers = game.get("soldiers")
	if soldiers == null:
		return

	var lo: = Vector2(INF, INF)
	var hi: = Vector2( - INF, - INF)
	for w: Want in out:
		lo = Vector2(minf(lo.x, w.at.x - w.reach), minf(lo.y, w.at.z - w.reach))
		hi = Vector2(maxf(hi.x, w.at.x + w.reach), maxf(hi.y, w.at.z + w.reach))
	for s in soldiers:
		var p: Vector3 = s.global_position
		if p.x < lo.x or p.x > hi.x or p.z < lo.y or p.z > hi.y:
			continue
		if s.dead or bool(s.get("fog_hidden")):
			continue
		for w: Want in out:
			var dy: = w.at.y - p.y
			if dy < 0.3 or dy > 3.4:
				continue
			var dx: = w.at.x - p.x
			var dz: = w.at.z - p.z
			if dx * dx + dz * dz < w.reach * w.reach * 0.5:
				w.men += 1
				_tag_man(s)
				break


func _place(lamp: Lamp, w: Want) -> void :
	var l: = lamp.light
	l.global_position = w.at
	l.spot_range = w.reach
	l.light_color = w.col
	lamp.full = w.energy
	l.light_energy = 0.0
	lamp.want = 0.0


func _free_lamp() -> Lamp:
	for lamp: Lamp in _lamps:
		if lamp.key < 0 and not lamp.light.visible:
			return lamp

	if _lamps.size() >= int(LIGHTS.max()):
		for lamp: Lamp in _lamps:
			if lamp.key < 0:
				return lamp
		return null
	var lamp: = Lamp.new()
	var l: = SpotLight3D.new()

	l.set_script(DOUSED)
	l.name = "RoomLamp%d" % _lamps.size()

	l.rotation = Vector3( - PI * 0.5, 0.0, 0.0)
	l.spot_angle = CONE
	l.spot_angle_attenuation = CONE_SOFT
	l.spot_attenuation = FALLOFF
	l.light_specular = 0.25
	l.light_volumetric_fog_energy = 0.0
	l.shadow_enabled = false
	if cast_mask_on:
		l.shadow_caster_mask = CAST_LAYER
	l.shadow_bias = 0.035
	l.shadow_normal_bias = 1.2
	l.shadow_blur = 1.2
	l.light_energy = 0.0
	l.visible = false
	add_child(l)
	lamp.light = l
	_lamps.append(lamp)
	return lamp






static func _tag(vi: VisualInstance3D) -> void :
	if vi == null or vi is Light3D or (vi.layers & 1) == 0 or (vi.layers & CAST_LAYER) != 0:
		return
	var rid: = vi.get_instance()
	RenderingServer.instance_set_visible(rid, false)
	vi.layers = vi.layers | CAST_LAYER
	RenderingServer.instance_set_visible(rid, vi.is_visible_in_tree())


static func _tag_tree(n: Node) -> void :
	if n is VisualInstance3D:
		_tag(n as VisualInstance3D)
	for c in n.get_children():
		_tag_tree(c)



func _tag_house(b, arena) -> void :
	if not cast_mask_on:
		return
	var id: int = b.get_instance_id()
	var n: int = arena.boxes.size()
	if int(_tagged.get(id, -1)) == n:
		return
	_tagged[id] = n
	var c = WALL_CUT.Cut.new()
	c.b = b
	c.frame = WALL_CUT._frame_of(b, arena)
	for g in WALL_CUT._house_nodes(c, arena):
		if is_instance_valid(g):
			_tag(g as VisualInstance3D)
	for g in b.inside_parts:
		if is_instance_valid(g) and g is VisualInstance3D:
			_tag(g as VisualInstance3D)



func _tag_block(blk, k: int) -> void :
	if not cast_mask_on:
		return
	for s in blk.layout.sections.size():
		var mi = blk._mesh[blk.chunk_index(s, k)]
		if mi != null and is_instance_valid(mi):
			_tag(mi as VisualInstance3D)




func _tag_man(s) -> void :
	if not cast_mask_on:
		return
	var id: int = s.get_instance_id()
	var sent = _man_tag.get(id)
	if sent != null and is_instance_valid(sent) and (int(sent.layers) & CAST_LAYER) != 0:
		return
	var first: VisualInstance3D = null
	var stack: Array = [s]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		var gi: = n as GeometryInstance3D
		if gi == null or gi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			continue
		if (gi.layers & 1) == 0:
			continue
		_tag(gi)
		if first == null:
			first = gi
	_man_tag[id] = first



func _parl_rooms(out: Array) -> void :
	for pl in Parliament.all:
		if not is_instance_valid(pl):
			continue
		var rooms: Array = pl.lamp_rooms()
		if rooms.is_empty():
			continue
		for r: Array in rooms:
			var key: = hash([pl.get_instance_id(), int(r[3])])
			if r.size() > 4 and bool(r[4]):
				_parl_hall_lamps(r[0], float(r[1]), float(r[2]), key, out)
			else:
				_rect_lamps(r[0], float(r[1]), float(r[2]), key, PARL_COL, out)
		_tag_parl(pl)




func _parl_hall_lamps(r: Rect2, floor_y: float, ceil_h: float, key: int, out: Array) -> void :
	var nx: = maxi(1, int(ceil(r.size.x / PARL_CELL)))
	var nz: = maxi(1, int(ceil(r.size.y / PARL_CELL)))
	var cw: = r.size.x / float(nx)
	var cd: = r.size.y / float(nz)
	var h: = minf(ceil_h - PARL_HANG, PARL_TOP)
	for i in nx:
		for j in nz:
			var w: = Want.new()
			w.key = key if nx * nz == 1 else hash([key, i, j])
			w.at = Vector3(r.position.x + cw * (float(i) + 0.5), floor_y + h, r.position.y + cd * (float(j) + 0.5))
			w.reach = sqrt(cw * cw * 0.25 + cd * cd * 0.25 + h * h) + 0.35
			w.col = PARL_COL
			w.energy = ENERGY * PARL_HALL_ENERGY
			w.prio = PARL_PRIO
			out.append(w)



func _tag_parl(pl) -> void :
	if not cast_mask_on:
		return
	var id: int = pl.get_instance_id()
	if _tagged.has(id):
		return
	_tagged[id] = -1
	for mi in pl.bands:
		if mi != null and is_instance_valid(mi):
			_tag(mi as VisualInstance3D)


func _release_all() -> void :
	for lamp: Lamp in _lamps:
		lamp.key = -1
		lamp.want = 0.0
		if is_instance_valid(lamp.light):
			lamp.light.visible = false
			lamp.light.shadow_enabled = false
			lamp.light.light_energy = 0.0
	_by_key.clear()
	_fading = false
	set_process(false)


const DOUSED: = preload("res://scripts/fx/doused_light.gd")

const WALL_CUT: = preload("res://scripts/world/wall_cut.gd")
