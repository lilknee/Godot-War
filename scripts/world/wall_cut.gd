class_name WallCut
extends RefCounted




































static var on: bool = not UserArgs.args.has("--nowallcut")
static var always: bool = not UserArgs.args.has("--wallshover")

static var pointer: = true

const EVERY: = 2

const CUT_H: = 1.45






static var high_on: bool = not UserArgs.args.has("--oldhouseheight")
const HOUSE_H: = 2.35
const HOUSE_SOFT: = 0.42



static func house_h() -> float:
	return HOUSE_H if high_on else CUT_H


static func rest_soft() -> float:
	return HOUSE_SOFT if high_on else 0.0




const DWELL_MS: = 90
const HOLD_MS: = 450


const NEW_A_PASS: = 2

static var _frame: = 0
static var _arena = null

static var _cand = null
static var _cand_ms: = 0

static var _hover = null
static var _left_ms: = 0

static var _cuts: = {}

static var _forced: = {}

static var ruin = null

static var passes: = 0
static var cuts_made: = 0
static var cuts_undone: = 0
static var pieces_worn: = 0
static var shaders_failed: = 0


const CUT_CLEAN: = preload("res://scripts/world/cut_clean.gd")

const ROOM_HOUSE: = preload("res://scripts/world/room_house.gd")

const ROOF_WIPE: = preload("res://scripts/ui/roof_wipe.gd")
const CLOSED_SHADER: = preload("res://shaders/house_cut.gdshader")
const OPEN_SHADER: = preload("res://shaders/house_cut_open.gdshader")

static var _cut_shaders: = {}



class Cut:
	var b = null
	var y: = 0.0

	var recs: Array = []

	var worn: = {}

	var twins: = {}
	var src_of: = {}

	var boxes_n: = 0

	var frame = null

	var boxes_at: = 0


	var caps: MeshInstance3D = null
	var frame_node_id: = 0
	var shapes_seen: = -1
	var cap_boxes_n: = 0
	var clean_twins: = {}



	var plane: = 0.0
	var goal: = 0.0
	var top: = 0.0
	var drops: Array = []

	var rising: = false


	func take(m: ShaderMaterial, param: StringName, soft: StringName, rest: float) -> void :
		drops.append([m, param, soft, rest])
		m.set_shader_parameter(soft, WallCut.rest_soft())
		if plane > rest:
			m.set_shader_parameter(param, plane)



static func force(b, down: = true) -> void :
	if b == null:
		return
	if down:
		_forced[b.get_instance_id()] = b
	else:
		_forced.erase(b.get_instance_id())



static func is_down(b) -> bool:
	return b != null and _cuts.has(b.get_instance_id())



static func low(b) -> bool:
	var c: Cut = _cuts.get(b.get_instance_id()) if b != null else null
	return c != null and c.plane < c.top - 0.05 and not _forced.has(b.get_instance_id())



static func pump(game) -> bool:
	if game == null:
		return false
	ROOF_WIPE.frame()
	_drop(game)
	_frame += 1
	if _frame % EVERY != 0:
		return false
	var arena = game.get("arena")
	if arena != _arena:
		_arena = arena
		_reset()
	if arena == null:
		return false
	if not on:
		if not _cuts.is_empty() or ruin != null:
			_reset()
		return false
	var now: = SimClock.ms()
	_pointer(game, now)
	var rv = game.get("roof_view")

	var want: = {}
	if rv != null:
		if always:
			for b in rv.open_now():
				_want_house(b, want)

			for b in rv.roofless_now():
				_want_house(b, want)
		if _hover != null and _hover.get("block") == null and not (_hover is PanelBlock):
			if rv.is_open(_hover) or rv.roofless_now().has(_hover):
				_want_house(_hover, want)
	for id in _forced.keys():
		var fb = _forced[id]
		if not is_instance_valid(fb):
			_forced.erase(id)
			continue
		if not (fb is PanelBlock):
			_want_house(fb, want)

	var made: = 0
	for id in want.keys():
		var e: Array = want[id]
		var c: Cut = _cuts.get(id)
		var from: = INF
		if c != null and not is_equal_approx(c.y, float(e[1])):

			from = c.plane
			_undo(c)
			_cuts.erase(id)
			c = null
		if c == null:
			if made >= NEW_A_PASS:
				continue
			c = _down(e[0], float(e[1]), arena, from)
			_cuts[id] = c
			made += 1
		elif c.rising:
			c.rising = false
		elif arena.boxes.size() != c.boxes_n:
			_retake(c, arena)

		CUT_CLEAN.keep(c, arena)
		ROOM_HOUSE.keep(c, arena)
	for id in _cuts.keys():
		if not want.has(id):

			var gone: Cut = _cuts[id]
			if drop_on and gone.b != null and not gone.b.fallen and (ROOF_WIPE.takes(gone.b) or ROOF_WIPE.takes_deck(gone.b)) and not _up(gone):
				gone.rising = true
				continue
			_undo(gone)
			_cuts.erase(id)
	_blocks(game, arena)
	passes += 1
	return true




static func _frame_of(b, arena):
	var i: int = arena.buildings.find(b)
	if i < 0 or i >= arena.frames.size():
		return null
	return arena.frames[i]


static func _want_house(b, want: Dictionary) -> void :
	if b == null or b.fallen or b.block != null:
		return

	if int(b.focus_floor) == 0:
		return
	if b.get("hall") != null:
		return
	var upper: bool = b.has_upper and int(b.focus_floor) >= 2
	var floor_y: float = float(b.upper_y) if upper else float(b.centre.y)
	want[b.get_instance_id()] = [b, floor_y + house_h()]




static func _blocks(game, arena) -> void :
	var blocks = arena.get("blocks")
	if blocks == null:
		ruin = null
		return
	var new_ruin = null
	for blk in blocks:
		if not is_instance_valid(blk):
			continue
		var down: bool = always or blk == _hover or _forced.has(blk.get_instance_id())
		if blk.walls_down != down:
			blk.set_walls_down(down)
		var r: bool = (blk == _hover or _forced.has(blk.get_instance_id())) and blk.focus < 0 and blk.open_top()
		if blk.ruin_cut != r:
			blk.set_ruin_cut(r)
		if r:
			new_ruin = blk
	ruin = new_ruin




static func _pointer(game, now: int) -> void :
	var hit = null
	var cam: Camera3D = game.get("camera")
	var vp: Viewport = game.get_viewport() if game is Node else null
	var below: bool = bool(game.get("view_below"))
	if pointer and cam != null and vp != null and not below and vp.gui_get_hovered_control() == null:
		var mp: = vp.get_mouse_position()
		var from: = cam.project_ray_origin(mp)
		var dir: = cam.project_ray_normal(mp)
		var best_t: = INF
		var bh: Array = BlockView.hovered_at(game, from, dir)
		if bh[0] != null:
			var blk = bh[0]

			if (blk.focus >= 0 and blk.focus < blk.storeys) or blk.open_top():
				hit = blk
				best_t = float(bh[1])
		var rv = game.get("roof_view")
		if rv != null:
			for b in rv.open_now() + rv.roofless_now():
				if b == null or b.fallen or b.block != null or b.get("hall") != null:
					continue
				var t: = _ray_house(b, from, dir)
				if t < best_t:
					best_t = t
					hit = b
	if hit != _cand:
		_cand = hit
		_cand_ms = now
	if _cand != null and _cand != _hover and now - _cand_ms >= DWELL_MS:
		_hover = _cand
	if _cand == _hover and _hover != null:
		_left_ms = now
	elif _hover != null and _cand == null and now - _left_ms >= HOLD_MS:
		_hover = null
	if _hover != null and not is_instance_valid(_hover):
		_hover = null



static func _ray_house(b, from: Vector3, dir: Vector3) -> float:
	var base: float = float(b.centre.y)
	var top: float = base + BuildingGen.WALL_H * (2.0 if b.has_upper else 1.0) + 0.2
	var best: = INF
	var rects: Array = b.wings if not b.wings.is_empty() else [b.rect]
	for r: Rect2 in rects:
		var t: = BlockView._ray_box(from, dir, AABB(Vector3(r.position.x, base, r.position.y), 
			Vector3(r.size.x, top - base, r.size.y)))
		best = minf(best, t)
	return best






static var drop_on: bool = not UserArgs.args.has("--oldroofwipe")

const DROP_SPEED: = 14.0
const DROP_MIN_S: = 0.1
const DROP_MAX_S: = 0.34



static func _drop(game) -> void :
	if _cuts.is_empty():
		return
	var delta: float = minf((game as Node).get_process_delta_time(), 0.05) if game is Node else 0.016
	for id in _cuts:
		var c: Cut = _cuts[id]
		if c.drops.is_empty():
			continue
		var roof_on: bool = ROOF_WIPE.standing(c.b) and not _forced.has(id)
		c.goal = c.top if (c.rising or roof_on) else c.y
		if is_equal_approx(c.plane, c.goal):
			continue
		var way: = maxf(c.top - c.y, 0.1)
		var speed: = way / clampf(way / DROP_SPEED, DROP_MIN_S, DROP_MAX_S)
		c.plane = move_toward(c.plane, c.goal, speed * delta)
		var rest: = is_equal_approx(c.plane, c.goal) and is_equal_approx(c.plane, c.y)
		for d: Array in c.drops:
			var m: ShaderMaterial = d[0]
			m.set_shader_parameter(d[1], maxf(float(d[3]), c.plane))
			m.set_shader_parameter(d[2], rest_soft() if rest else maxf(rest_soft(), minf(0.4, maxf(c.plane - float(d[3]), 0.0))))
		if c.caps != null and is_instance_valid(c.caps):
			c.caps.visible = rest



static func _up(c: Cut) -> bool:
	return c.plane >= c.top - 0.01 and ROOF_WIPE.whole(c.b)



static func _walls_top(c: Cut) -> float:
	var b = c.b
	if RoofView.deck_house(b):
		return float(b.upper_y) + 1.3
	return (float(b.upper_y) if b.has_upper else float(b.centre.y)) + BuildingGen.WALL_H + 0.35




static func _down(b, y: float, arena, from: = INF) -> Cut:
	var c: = Cut.new()
	c.b = b
	c.y = y
	c.top = _walls_top(c)

	c.plane = y
	if drop_on and not _forced.has(b.get_instance_id()) and (ROOF_WIPE.takes(b) or ROOF_WIPE.takes_deck(b) or from < INF):
		c.plane = c.top if from == INF else clampf(from, minf(y, c.top), maxf(y, c.top))
	c.goal = c.plane
	c.frame = _frame_of(b, arena)
	c.boxes_at = arena.boxes.size()
	for n in _house_nodes(c, arena):
		_wear(c, n)
	_wear_stone(c, arena)
	c.boxes_n = arena.boxes.size()

	CUT_CLEAN.down(c, arena)
	ROOM_HOUSE.down(c, arena)
	cuts_made += 1
	return c





static func _wear_stone(c: Cut, arena) -> void :
	if c.frame == null:
		return
	var dressed: = false
	for id in c.frame.owned:
		if id >= 0 and id < arena.boxes.size():
			var e: Dictionary = arena.boxes[id]
			if e.get("mesh") == null and bool(e.get("dress", false)) and not bool(e.get("dead", false)):
				dressed = true
				break
	if not dressed:
		return
	var skin = arena.get("skin")
	if skin == null or not skin.has_method("_chunk_of"):
		return
	var r: Rect2 = c.b.rect.grow(0.35)
	for w: Rect2 in c.b.wings:
		r = r.merge(w.grow(0.35))
	var a: int = skin._chunk_of(Vector3(r.position.x, 0.0, r.position.y))
	var z: int = skin._chunk_of(Vector3(r.end.x, 0.0, r.end.y))
	var n: int = int(skin.get("_chunks"))
	if n <= 0:
		return
	for cz in range(a / n, z / n + 1):
		for cx in range(a % n, z % n + 1):
			for nm in ["Blocks", "WallHearts"]:
				var mmi: = skin.get_node_or_null("%s%d" % [nm, cz * n + cx]) as GeometryInstance3D
				if mmi == null or c.worn.has(mmi.get_instance_id()):
					continue
				var src: = mmi.material_override as ShaderMaterial
				if src == null:
					continue
				var key: = [src, "stone"]
				var t: Material = c.twins.get(key)
				if t == null:
					t = _cut_copy(src, c.y, r)
					if t == null:
						continue
					c.take(t as ShaderMaterial, &"wallcut_y", &"wallcut_soft", c.y)
					c.twins[key] = t
					c.src_of[t] = src
				c.recs.append([mmi, src, [], mmi.material_overlay])
				c.worn[mmi.get_instance_id()] = true
				mmi.material_override = t
				pieces_worn += 1




static func _retake(c: Cut, arena) -> void :
	var r: Rect2 = c.b.rect.grow(0.6)
	for i in range(c.boxes_n, arena.boxes.size()):
		var e: Dictionary = arena.boxes[i]
		var at: Vector3 = e.get("center", Vector3.ZERO)
		if not r.has_point(Vector2(at.x, at.z)):
			continue
		var m = e.get("mesh")
		if m != null and is_instance_valid(m):
			_wear(c, m)
		for sk in e.get("skins", []):
			var sm = sk.get("mesh") if sk is Dictionary else null
			if sm != null and is_instance_valid(sm):
				_wear(c, sm)

	if c.frame != null:
		for id in c.frame.owned:
			if id < 0 or id >= arena.boxes.size():
				continue
			for sk in arena.boxes[id].get("skins", []):
				var sm = sk.get("mesh") if sk is Dictionary else null
				if sm != null and is_instance_valid(sm):
					_wear(c, sm)
	c.boxes_n = arena.boxes.size()




static func _house_nodes(c: Cut, arena) -> Array:
	var b = c.b
	var out: Array = []
	if c.frame != null:
		for id in c.frame.owned:
			if id < 0 or id >= arena.boxes.size():
				continue
			var e: Dictionary = arena.boxes[id]
			if bool(e.get("dead", false)):
				continue
			var m = e.get("mesh")
			if m != null and is_instance_valid(m):
				out.append(m)
			for sk in e.get("skins", []):
				var sm = sk.get("mesh") if sk is Dictionary else null
				if sm != null and is_instance_valid(sm):
					out.append(sm)
	var skip: = {}
	for list in [b.roof_parts, b.floor_parts, b.upper_parts, b.shadow_roofs, b.shadow_floors, b.roof_sections, 
			b.roof_gables]:
		for n in list:
			if n is Object and is_instance_valid(n):
				skip[n.get_instance_id()] = true
	if b.roof != null and is_instance_valid(b.roof):
		skip[b.roof.get_instance_id()] = true
	for n in b.inside_parts:

		if is_instance_valid(n) and not (n as Node).has_meta(&"skin_of"):
			skip[n.get_instance_id()] = true
	for p in b.parts:
		if p == null or not is_instance_valid(p) or skip.has(p.get_instance_id()):
			continue
		_collect(p, out, skip)
	return out


static func _collect(n: Node, out: Array, skip: Dictionary) -> void :
	if skip.has(n.get_instance_id()):
		return
	if n is GeometryInstance3D:
		out.append(n)
	for k in n.get_children():
		_collect(k, out, skip)



static func _wear(c: Cut, n) -> void :
	var gi: = n as GeometryInstance3D
	if gi == null or c.worn.has(gi.get_instance_id()):
		return
	var box: = gi.get_aabb()
	if not box.has_volume() and box.size.y <= 0.0:
		return
	var top: = (gi.global_transform * box).end.y
	if top <= c.y + 0.01:
		return
	var closed: = gi is MeshInstance3D and Arena.is_box_mesh(gi as MeshInstance3D)

	var own = c.src_of.get(gi.material_override, gi.material_override) if gi.material_override != null else null
	var rec: Array = [gi, own, [], gi.material_overlay]
	var changed: = false
	if gi.material_override != null:
		var t: = _twin(c, gi.material_override, closed)
		if t != null:
			gi.material_override = t
			changed = true
	elif gi is MeshInstance3D and (gi as MeshInstance3D).mesh != null:
		var mi: = gi as MeshInstance3D
		var surf: Array = []
		for i in mi.mesh.get_surface_count():
			var o: = mi.get_surface_override_material(i)
			surf.append(c.src_of.get(o, o) if o != null else null)
			var active: Material = o if o != null else mi.mesh.surface_get_material(i)
			var t: = _twin(c, active, closed)
			if t != null:
				mi.set_surface_override_material(i, t)
				changed = true
		rec[2] = surf
	if gi.material_overlay != null:
		gi.material_overlay = null
		changed = true
	if changed:
		c.recs.append(rec)
		c.worn[gi.get_instance_id()] = true
		pieces_worn += 1



static func _undo(c: Cut) -> void :
	ROOM_HOUSE.up(c)
	for rec: Array in c.recs:
		var gi = rec[0]
		if not is_instance_valid(gi):
			continue
		gi.material_override = rec[1]
		var surf: Array = rec[2]
		if gi is MeshInstance3D and not surf.is_empty():
			var mi: = gi as MeshInstance3D
			for i in mini(surf.size(), mi.get_surface_override_material_count()):
				mi.set_surface_override_material(i, surf[i])
		gi.material_overlay = rec[3]


	if _arena != null and not c.src_of.is_empty():
		var r: Rect2 = c.b.rect.grow(0.6)
		for i in range(mini(c.boxes_at, _arena.boxes.size()), _arena.boxes.size()):
			var e: Dictionary = _arena.boxes[i]
			var at: Vector3 = e.get("center", Vector3.ZERO)
			if not r.has_point(Vector2(at.x, at.z)):
				continue
			for m in [e.get("mesh")] + _skin_meshes(e):
				if m != null and is_instance_valid(m) and c.src_of.has(m.material_override):
					m.material_override = c.src_of[m.material_override]
	c.recs.clear()
	c.worn.clear()

	CUT_CLEAN.up(c)
	cuts_undone += 1


static func _skin_meshes(e: Dictionary) -> Array:
	var out: Array = []
	for sk in e.get("skins", []):
		var sm = sk.get("mesh") if sk is Dictionary else null
		if sm != null:
			out.append(sm)
	return out





static func _twin(c: Cut, src: Material, closed: bool) -> Material:
	if src == null:
		return null
	if c.src_of.has(src):
		return src
	var key: = [src, closed]
	if c.twins.has(key):
		return c.twins[key]
	var t: Material = null
	if src is BaseMaterial3D:
		t = _replica(src as BaseMaterial3D, closed, c.y)
		if t != null:
			c.take(t as ShaderMaterial, &"cut_y", &"cut_soft", c.y)
	elif src is ShaderMaterial:
		t = _cut_copy(src as ShaderMaterial, c.y)
		if t != null:
			c.take(t as ShaderMaterial, &"wallcut_y", &"wallcut_soft", c.y)
	c.twins[key] = t
	if t != null:
		c.src_of[t] = src
	return t



static func _replica(src: BaseMaterial3D, closed: bool, y: float, two: = false) -> ShaderMaterial:

	if src.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED\
	or src.shading_mode != BaseMaterial3D.SHADING_MODE_PER_PIXEL\
	or (src.cull_mode != BaseMaterial3D.CULL_BACK and not (two and src.cull_mode == BaseMaterial3D.CULL_DISABLED))\
	or src.emission_enabled:
		return null
	var m: = ShaderMaterial.new()
	m.shader = CLOSED_SHADER if closed else OPEN_SHADER
	if src.cull_mode == BaseMaterial3D.CULL_DISABLED:
		m.shader = load("res://shaders/house_cut_two.gdshader")
	m.set_shader_parameter(&"albedo", src.albedo_color)
	if src.albedo_texture != null:
		m.set_shader_parameter(&"texture_albedo", src.albedo_texture)
	m.set_shader_parameter(&"roughness", src.roughness)
	if src.roughness_texture != null:
		m.set_shader_parameter(&"texture_roughness", src.roughness_texture)
	m.set_shader_parameter(&"roughness_channel", _channel(src.roughness_texture_channel))
	m.set_shader_parameter(&"metallic", src.metallic)
	m.set_shader_parameter(&"specular", src.metallic_specular)
	var nrm: bool = src.normal_enabled and src.normal_texture != null
	m.set_shader_parameter(&"normal_on", nrm)
	if nrm:
		m.set_shader_parameter(&"texture_normal", src.normal_texture)
		m.set_shader_parameter(&"normal_scale", src.normal_scale)
	var ao: bool = src.ao_enabled and src.ao_texture != null
	m.set_shader_parameter(&"ao_on", ao)
	if ao:
		m.set_shader_parameter(&"texture_ao", src.ao_texture)
		m.set_shader_parameter(&"ao_channel", _channel(src.ao_texture_channel))
		m.set_shader_parameter(&"ao_light_affect", src.ao_light_affect)
	m.set_shader_parameter(&"triplanar", src.uv1_triplanar)
	m.set_shader_parameter(&"world_triplanar", src.uv1_world_triplanar)
	m.set_shader_parameter(&"uv1_blend_sharpness", src.uv1_triplanar_sharpness)
	m.set_shader_parameter(&"uv1_scale", src.uv1_scale)
	m.set_shader_parameter(&"uv1_offset", src.uv1_offset)
	m.set_shader_parameter(&"vertex_albedo", src.vertex_color_use_as_albedo)
	m.set_shader_parameter(&"vertex_srgb", src.vertex_color_is_srgb)
	m.set_shader_parameter(&"cut_y", y)
	m.render_priority = src.render_priority
	return m


static func _channel(ch: int) -> Vector4:
	match ch:
		BaseMaterial3D.TEXTURE_CHANNEL_GREEN:
			return Vector4(0.0, 1.0, 0.0, 0.0)
		BaseMaterial3D.TEXTURE_CHANNEL_BLUE:
			return Vector4(0.0, 0.0, 1.0, 0.0)
		BaseMaterial3D.TEXTURE_CHANNEL_ALPHA:
			return Vector4(0.0, 0.0, 0.0, 1.0)
		BaseMaterial3D.TEXTURE_CHANNEL_GRAYSCALE:
			return Vector4(0.333333, 0.333333, 0.333333, 0.0)
	return Vector4(1.0, 0.0, 0.0, 0.0)




static func _cut_copy(src: ShaderMaterial, y: float, rect: = Rect2()) -> ShaderMaterial:
	if src.shader == null:
		return null

	if src.shader.code.contains("wallcut_y") or src.shader.code.contains("house_cut.gdshaderinc"):
		return null
	var sh: = _cut_shader(src.shader)
	if sh == null:
		return null
	var m: = ShaderMaterial.new()
	m.shader = sh
	for u: Dictionary in src.shader.get_shader_uniform_list():
		var nm: StringName = u.get("name", &"")
		if nm == &"":
			continue
		var v = src.get_shader_parameter(nm)
		if v != null:
			m.set_shader_parameter(nm, v)
	m.set_shader_parameter(&"wallcut_y", y)
	if rect.has_area():
		m.set_shader_parameter(&"wallcut_rect", Vector4(rect.position.x, rect.position.y, rect.end.x, rect.end.y))
	m.render_priority = src.render_priority
	m.next_pass = src.next_pass
	return m





static func _cut_shader(src: Shader) -> Shader:
	var key: = src.get_instance_id()
	if _cut_shaders.has(key):
		return _cut_shaders[key]
	var code: = src.code
	var out: Shader = null
	var re_f: = RegEx.create_from_string("void\\s+fragment\\s*\\(\\s*\\)\\s*\\{")
	var re_v: = RegEx.create_from_string("void\\s+vertex\\s*\\(\\s*\\)\\s*\\{")
	var re_mode: = RegEx.create_from_string("render_mode[^;]*;")
	var re_type: = RegEx.create_from_string("shader_type\\s+spatial\\s*;")
	var fs: = re_f.search_all(code)
	var vs: = re_v.search_all(code)
	var ty: = re_type.search(code)
	if fs.size() == 1 and vs.size() <= 1 and ty != null:
		var world: = code.contains("world_vertex_coords")
		var pos: = "VERTEX" if world else "(MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz"
		var cut: = "\n\t// THE WALLS DOWN (`WallCut`)\n\tfloat wallcut_edge = wallcut_y;\n\tif (wallcut_soft > 0.0) {\n\t\twallcut_edge -= wallcut_soft * (IN_SHADOW_PASS ? 0.5 : fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))));\n\t}\n\tif (wallcut_pos.y > wallcut_edge && wallcut_pos.x > wallcut_rect.x && wallcut_pos.z > wallcut_rect.y && wallcut_pos.x < wallcut_rect.z && wallcut_pos.z < wallcut_rect.w && (!IN_SHADOW_PASS || PROJECTION_MATRIX[3][3] > 0.5)) {\n\t\tdiscard;\n\t}\n"

		var parts: Array = []
		parts.append([fs[0].get_end(), cut])
		if vs.size() == 1:
			parts.append([vs[0].get_end(), "\n\twallcut_pos = %s;\n" % pos])
		var mode: = re_mode.search(code)
		var head_at: int = mode.get_end() if mode != null and mode.get_start() > ty.get_start() else ty.get_end()
		var head: = "\nuniform float wallcut_y = 1.0e6;\nuniform float wallcut_soft = 0.0;\nuniform vec4 wallcut_rect = vec4(-1.0e9, -1.0e9, 1.0e9, 1.0e9);\nvarying vec3 wallcut_pos;\n"
		if vs.is_empty():
			head += "void vertex() {\n\twallcut_pos = %s;\n}\n" % pos
		parts.append([head_at, head])
		parts.sort_custom( func(a, b) -> bool: return int(a[0]) > int(b[0]))
		for p: Array in parts:
			code = code.substr(0, int(p[0])) + String(p[1]) + code.substr(int(p[0]))
		out = Shader.new()
		out.code = code
	else:
		shaders_failed += 1
		print("[wall_cut] %s: no single fragment in its own text, not cut" % src.resource_path)
	_cut_shaders[key] = out
	return out


static func _reset() -> void :
	for id in _cuts.keys():
		_undo(_cuts[id])
	_cuts.clear()
	_cand = null
	_hover = null
	ruin = null
	_forced.clear()
