class_name Barn
extends RefCounted





























static var on: bool = not UserArgs.args.has("--oldbarn")


const DOOR_W: = 3.5

const PLINTH_H: = 0.46
const PLINTH_OUT: = 0.13

const POST: = 0.3

const DIR: = "res://Assets/Village/Barn/"

const SETS: = {
	"barn_boards_grey": {"m": 1.5, "joints": [0.0, 0.2007, 0.3999, 0.5996, 0.7998, 1.0]}, 
	"barn_boards_brown": {"m": 2.0, "joints": [0.0, 0.1421, 0.292, 0.4346, 0.5757, 0.7183, 0.8579, 1.0]}, 
	"barn_boards_tar": {"m": 1.6, "joints": [0.0, 0.0903, 0.1826, 0.2729, 0.3643, 0.4546, 0.5459, 0.6367, 0.729, 
		0.8198, 0.9087, 1.0]}, 
	"barn_door_grey": {"m": 2.0, "joints": [0.0, 0.0889, 0.1968, 0.2402, 0.2886, 0.3994, 0.4907, 0.5537, 0.5967, 
		0.6943, 0.7578, 0.8008, 0.8452, 0.8906, 1.0]}, 
	"barn_door_paint": {"m": 1.1, "joints": [0.0, 0.0913, 0.1836, 0.2773, 0.3691, 0.4595, 0.5522, 0.6445, 0.7334, 
		0.8271, 0.9175, 1.0]}, 
	"barn_timber": {"m": 0.5, "joints": [0.0, 1.0]}, 
}


const MEAN: = {
	"barn_boards_grey": Color(0.273, 0.266, 0.247), 
	"barn_boards_brown": Color(0.381, 0.331, 0.276), 
	"barn_boards_tar": Color(0.099, 0.105, 0.123), 
}
const SHEET_MEAN: = Color(0.452, 0.419, 0.39)
const SHEET_M: = 1.8
const SHEET_WAVES: = 13.0
const IRON_M: = 2.0

const WOOD_SHADER: = preload("res://shaders/barn_wood.gdshader")
const WOOD_GHOST: = preload("res://shaders/barn_wood_ghost.gdshader")
const ROOF_SHADER: = preload("res://shaders/barn_roof.gdshader")
const ROOF_GHOST: = preload("res://shaders/barn_roof_ghost.gdshader")


static var made: = 0




static func deal(seed_v: int) -> Dictionary:
	var r: = RandomNumberGenerator.new()
	r.seed = hash([seed_v, 47694])
	var w: = r.randf()
	var boards: = "barn_boards_grey" if w < 0.4 else ("barn_boards_brown" if w < 0.8 else "barn_boards_tar")
	return {
		"boards": boards, 
		"door": "barn_door_paint" if r.randf() < 0.45 else "barn_door_grey", 
		"wall_h": r.randf_range(3.95, 4.3), 
		"pitch": r.randf_range(0.62, 0.7), 
		"board_seed": r.randf() * 97.0, 
		"roof_seed": r.randf() * 991.0, 
		"iron": r.randf_range(0.035, 0.085), 
		"lichen": r.randf_range(0.35, 0.75), 
		"hay_open": r.randf() < 0.65, 
		"lamp": r.randf() < 0.75, 
		"ladder": r.randf() < 0.7, 
		"ladder_end": -1.0 if r.randf() < 0.5 else 1.0, 
		"slide": r.randf(), 
	}





static func _weather(m: ShaderMaterial, style: int, boards: String) -> void :
	var tar: = boards == "barn_boards_tar"
	m.set_shader_parameter("bleach", 0.16 if tar else (0.3 if boards == "barn_boards_grey" else 0.36))
	m.set_shader_parameter("renewed", 0.03 if tar else 0.05)
	match style:
		MatchConfig.Style.SNOW:
			m.set_shader_parameter("ledge_snow", 0.92)
			m.set_shader_parameter("snow_col", BuildingGen.SNOW_ROOF)
			m.set_shader_parameter("green", 0.22)
		MatchConfig.Style.DESERT:
			m.set_shader_parameter("dust", 0.55)
			m.set_shader_parameter("green", 0.0)
			m.set_shader_parameter("bleach", 0.55)
			m.set_shader_parameter("bleach_col", Color(0.68, 0.62, 0.53))
			m.set_shader_parameter("foot_col", Color(0.42, 0.35, 0.27))
		MatchConfig.Style.GRASS:
			m.set_shader_parameter("green", 0.45)
		_:
			m.set_shader_parameter("green", 0.0)
			m.set_shader_parameter("rust", 0.0)
	if Autumn.on:
		m.set_shader_parameter("overgrowth", 1.0)
		m.set_shader_parameter("green", 0.55)




static func wood(style: int, set_name: String, look: Dictionary, ghost: = false, inside: = false) -> ShaderMaterial:
	var m: = ShaderMaterial.new()
	m.shader = WOOD_SHADER
	var info: Dictionary = SETS.get(set_name, SETS["barn_boards_grey"])
	m.set_shader_parameter("boards_albedo", load(DIR + set_name + "_albedo.png"))
	m.set_shader_parameter("boards_nrm", load(DIR + set_name + "_nrm.png"))
	m.set_shader_parameter("tile_m", float(info.m))
	var j: = PackedFloat32Array()
	for f in info.joints:
		j.append(float(f))
	var n: = j.size() - 1
	while j.size() < 16:
		j.append(1.0)
	m.set_shader_parameter("joints", j)
	m.set_shader_parameter("joint_n", n)
	m.set_shader_parameter("board_seed", float(look.get("board_seed", 0.0)))
	m.set_shader_parameter("eave_y", float(look.get("wall_h", 4.1)))
	m.set_shader_parameter("board_foot", PLINTH_H)
	_weather(m, style, str(look.get("boards", set_name)))
	if inside:
		m.set_shader_parameter("inside", 1.0)
		m.set_shader_parameter("ledge_snow", 0.0)
	if ghost:
		m.set_meta(&"ghost_shaders", [WOOD_SHADER, WOOD_GHOST])
	return m




static func timber(style: int, look: Dictionary, ghost: = false, inside: = false) -> ShaderMaterial:
	var m: = wood(style, "barn_timber", look, ghost, inside)
	m.set_shader_parameter("vary", 0.18)
	m.set_shader_parameter("renewed", 0.0)
	m.set_shader_parameter("bump", 1.4)
	m.set_shader_parameter("rust", 0.0)
	m.set_shader_parameter("board_foot", -1.0)
	m.set_shader_parameter("foot_h", 0.5)
	return m




static func roof(style: int, look: Dictionary) -> ShaderMaterial:
	var m: = ShaderMaterial.new()
	m.shader = ROOF_SHADER
	m.set_shader_parameter("sheet_albedo", load(DIR + "barn_sheet_albedo.png"))
	m.set_shader_parameter("sheet_nrm", load(DIR + "barn_sheet_nrm.png"))
	m.set_shader_parameter("iron_albedo", load(DIR + "barn_iron_albedo.png"))
	m.set_shader_parameter("iron_nrm", load(DIR + "barn_iron_nrm.png"))
	m.set_shader_parameter("sheet_m", SHEET_M)
	m.set_shader_parameter("sheet_waves", SHEET_WAVES)
	m.set_shader_parameter("iron_m", IRON_M)
	m.set_shader_parameter("roof_seed", float(look.get("roof_seed", 0.0)))
	m.set_shader_parameter("iron_share", float(look.get("iron", 0.06)))
	m.set_shader_parameter("lichen", float(look.get("lichen", 0.5)))
	m.set_shader_parameter("snow_col", BuildingGen.SNOW_ROOF)
	m.set_shader_parameter("snow_shade", BuildingGen.SNOW_ROOF_SHADE)
	m.set_shader_parameter("snow_albedo", load("res://Assets/Park/textures/snow_02_diff_1k.jpg"))
	match style:
		MatchConfig.Style.SNOW:
			m.set_shader_parameter("snow", 0.85)
		MatchConfig.Style.DESERT:
			m.set_shader_parameter("dust", 0.5)
			m.set_shader_parameter("lichen", 0.15)
	m.set_meta(&"ghost_shaders", [ROOF_SHADER, ROOF_GHOST])
	return m




static func shape_roof(m: Material, ctx: Dictionary) -> void :
	if not (m is ShaderMaterial):
		return
	var sm: = m as ShaderMaterial
	sm.set_shader_parameter("ridge_y", float(ctx.rise))
	sm.set_shader_parameter("ridge_axis", 0.0 if bool(ctx.long_x) else 1.0)
	sm.set_shader_parameter("long_span", float(ctx.long_span))
	sm.set_shader_parameter("slope_len", float(ctx.slope_len))





static func debris_roof(style: int, b = null) -> StandardMaterial3D:
	if b != null and (b as Object).has_meta(&"barn_debris"):
		return (b as Object).get_meta(&"barn_debris") as StandardMaterial3D
	var m: = StandardMaterial3D.new()
	m.albedo_texture = load(DIR + "barn_sheet_albedo.png")
	m.normal_enabled = true
	m.normal_texture = load(DIR + "barn_sheet_nrm.png")
	m.normal_scale = 1.2
	m.roughness_texture = m.normal_texture
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	m.roughness = 1.0
	m.uv1_triplanar = true
	m.uv1_world_triplanar = false
	m.uv1_scale = Vector3.ONE / SHEET_M
	if style == MatchConfig.Style.SNOW:
		m.albedo_color = Color(1.02, 1.02, 1.04)
	if b != null:
		(b as Object).set_meta(&"barn_debris", m)
	return m



static func iron() -> StandardMaterial3D:
	return BuildingGen.vertex_material(0.62)





static func choose_doors(gen, spans: Array) -> void :
	var r: Rect2 = gen._b.wings[0]
	var long_faces: Array = [0, 1] if r.size.x >= r.size.y else [2, 3]
	var front: int = gen._front
	if not (front in long_faces):
		front = long_faces[0]
	var back: int = BuildingGen._opposite(front)
	var best: = {}
	for i in spans.size():
		var sp: Dictionary = spans[i]
		var f: int = sp.face
		if f != front and f != back:
			continue
		if sp.len < DOOR_W + 2.0:
			continue
		if not best.has(f) or float(spans[best[f]].len) < float(sp.len):
			best[f] = i
	for f in best:
		spans[best[f]].door = true





static func pierce(gen, sp: Dictionary) -> void :
	var length: float = sp.len
	var r: Rect2 = gen._b.wings[int(sp.wing)]
	var long_face: bool = (int(sp.face) <= 1) == (r.size.x >= r.size.y)
	var openings: = []
	var w: = BuildingGen.WINDOW_W
	if sp.door:
		var room: = maxf(length - DOOR_W - 2.0 * (DOOR_W * 0.5 + 0.4), 0.0)
		openings.append({"at": gen._rng.randf_range(-0.5, 0.5) * minf(room, 0.8), "w": DOOR_W, "door": true})
	elif not long_face:
		if length >= 5.4:
			var off: = length * 0.5 - 1.5
			openings.append({"at": - off, "w": w, "door": false})
			openings.append({"at": off, "w": w, "door": false})
		elif length >= 2.9:
			openings.append({"at": 0.0, "w": w, "door": false})
	elif length >= 6.0:

		var off2: = length * 0.5 - 1.6
		openings.append({"at": - off2, "w": w, "door": false})
		openings.append({"at": off2, "w": w, "door": false})
	gen._pierced_wall(sp.c, sp.dir, length, openings, true, sp.n, sp.h)









static func gable(gen, ctx: Dictionary) -> void :
	var b = gen._b
	var look: Dictionary = gen.barn_look
	var style: int = gen._style()
	var rise_w: float = float(b.wing_h[0]) + 0.06 + float(ctx.rise)
	var boards: ShaderMaterial = wood(style, str(look.boards), look, true)

	boards.set_shader_parameter("eave_y", rise_w)
	boards.set_shader_parameter("eave_band", 0.8)
	var wh0: float = b.wing_h[0]
	boards.set_shader_parameter("rails", Vector3(wh0 + 0.9, wh0 + 2.1, wh0 + 3.3))
	var door_m: ShaderMaterial = wood(style, str(look.door), look, true)
	door_m.set_shader_parameter("board_foot", -1.0)
	door_m.set_shader_parameter("eave_y", rise_w)
	var beam_m: ShaderMaterial = timber(style, look, true)
	var dark: = BuildingGen.vertex_material(0.95)
	var ironm: = iron()
	var rise: float = ctx.rise
	var half_short: float = ctx.half_short
	var ridge_dir: Vector3 = ctx.ridge_dir
	var across: Vector3 = ctx.across_dir
	var long_x: bool = ctx.long_x
	var r: Rect2 = ctx.wing_rect
	var half_long: float = (r.size.x if long_x else r.size.y) * 0.5
	var half_w: float = (r.size.y if long_x else r.size.x) * 0.5 + BuildingGen.WALL_T * 0.5 + 0.03
	for end: float in [-1.0, 1.0]:
		var kit: = MeshKit.new()
		var normal: Vector3 = ridge_dir * end

		var o: Vector3 = ridge_dir * end * (half_long + BuildingGen.WALL_T * 0.5 + 0.046) + Vector3.UP * -0.06
		var side_y: = rise * (1.0 - half_w / maxf(half_short, 0.01)) - 0.1
		var apex: = Vector3.UP * (rise - 0.14)
		var l0: = o - across * half_w
		var r0: = o + across * half_w
		var l1: = l0 + Vector3.UP * maxf(side_y + 0.06, 0.02)
		var r1: = r0 + Vector3.UP * maxf(side_y + 0.06, 0.02)
		kit.quad(boards, l0, r0, r1, l1, normal)
		kit.tri(boards, l1, r1, o + apex, normal)

		var hd_w: = clampf(half_w * 0.38, 1.05, 1.45)
		var hd_h: = clampf(rise * 0.3, 1.05, 1.55)
		var hd_y: = 0.3
		var face: = o + normal * 0.012
		var t: = across
		_bx(kit, dark, face + Vector3.UP * (hd_y + hd_h * 0.5) - normal * 0.006, t, normal, hd_w, hd_h, 0.004, 
			Color(0.035, 0.03, 0.026))
		for s: float in [-1.0, 1.0]:
			_bx(kit, beam_m, face + t * (s * (hd_w * 0.5 + 0.06)) + Vector3.UP * (hd_y + hd_h * 0.5) + normal * 0.03, 
				t, normal, 0.12, hd_h + 0.24, 0.07, Color.WHITE)
		_bx(kit, beam_m, face + Vector3.UP * (hd_y + hd_h + 0.07) + normal * 0.035, t, normal, hd_w + 0.36, 0.13, 
			0.08, _grain_along(t))
		_bx(kit, beam_m, face + Vector3.UP * (hd_y - 0.05) + normal * 0.045, t, normal, hd_w + 0.3, 0.1, 0.1, 
			_grain_along(t))
		var open: bool = bool(look.get("hay_open", true))
		var lw: = hd_w * 0.5 - 0.01

		_leaf(kit, door_m, ironm, face + t * ( - hd_w * 0.25) + Vector3.UP * (hd_y + hd_h * 0.5) + normal * 0.03, t, 
			normal, lw, hd_h, false)
		if open:
			var hinge: = face + t * (hd_w * 0.5) + normal * 0.03
			_leaf(kit, door_m, ironm, hinge + normal * (lw * 0.5 + 0.02) + Vector3.UP * (hd_y + hd_h * 0.5), normal, 
				- t, lw, hd_h, true)
		else:
			_leaf(kit, door_m, ironm, face + t * (hd_w * 0.25) + Vector3.UP * (hd_y + hd_h * 0.5) + normal * 0.03, 
				t, normal, lw, hd_h, false)

		var hb_y: = minf(rise - 0.62, hd_y + hd_h + 0.95)
		var hb_len: = 1.05
		_bx(kit, beam_m, o + Vector3.UP * hb_y + normal * (hb_len * 0.5 - 0.1), t, normal, 0.2, 0.22, hb_len, 
			_grain_along(normal))
		var tip: = o + Vector3.UP * hb_y + normal * (hb_len - 0.22)
		kit.box(ironm, tip - Vector3.UP * 0.2, Vector3(0.12, 0.18, 0.12), Basis.IDENTITY, Color(0.16, 0.14, 0.12))
		var rope_h: = maxf(hb_y - 0.3 - (hd_y + hd_h * 0.6), 0.3)
		kit.box(ironm, tip - Vector3.UP * (0.3 + rope_h * 0.5), Vector3(0.025, rope_h, 0.025), Basis.IDENTITY, 
			Color(0.36, 0.3, 0.2))
		kit.box(ironm, tip - Vector3.UP * (0.3 + rope_h + 0.05), Vector3(0.07, 0.1, 0.04), Basis.IDENTITY, 
			Color(0.13, 0.12, 0.11))

		var verge: = ridge_dir * end * (float(ctx.long_span) * 0.5 + 0.02)
		for side: float in [-1.0, 1.0]:
			var top: = verge + Vector3.UP * (rise - 0.1)
			var foot: = verge + across * (side * half_short) + Vector3.UP * -0.1
			BuildingGen._beam(kit, beam_m, _grain_along_v(foot - top), top, foot, normal, 0.22, 0.05)
		var node: MeshInstance3D = gen._arena.add_mesh(kit.commit(), Transform3D(Basis.IDENTITY, ctx.at))
		b.parts.append(node)
		b.roof_parts.append(node)

		var w_lo: float = r.position.x if long_x else r.position.y
		var w_hi: float = r.end.x if long_x else r.end.y
		var depth: = minf(BuildingGen.GABLE_FOOT, w_hi - w_lo)
		var lo: float = w_lo if end < 0.0 else w_hi - depth
		node.set_meta("roof_foot", Rect2(lo, r.position.y, depth, r.size.y) if long_x
			else Rect2(r.position.x, lo, r.size.x, depth))
		var th: = normal * 0.06
		var g0: = l0
		var g1: = r0
		var pts: = PackedVector3Array([g0 - th, g1 - th, g0 + th, g1 + th, l1 - th, l1 + th, r1 - th, r1 + th, 
			o + apex - th, o + apex + th])
		var tri: = ConvexPolygonShape3D.new()
		tri.points = pts
		node.set_meta("roof_body", gen._arena.add_roof_body(Transform3D(Basis.IDENTITY, ctx.at), Vector3.ZERO, tri))
		b.roof_gables.append(node)
		(ctx.pieces as Array).append([node, null])





static func _leaf(kit: MeshKit, m: Material, ironm: Material, c: Vector3, t: Vector3, n: Vector3, w: float, h: float, 
		swung: bool) -> void :
	_bx(kit, m, c, t, n, w, h, 0.045, Color.WHITE)
	var rail: = _grain_along(t)
	for y: float in [ - h * 0.34, h * 0.34]:
		_bx(kit, m, c + Vector3.UP * y + n * 0.032, t, n, w - 0.04, 0.13, 0.025, rail)


	var a: = c + t * (w * 0.5 - 0.08) + Vector3.UP * ( - h * 0.34 + 0.075) + n * 0.031
	var bb: = c - t * (w * 0.5 - 0.08) + Vector3.UP * (h * 0.34 - 0.075) + n * 0.031
	BuildingGen._beam(kit, m, _grain_along_v(bb - a), a, bb, n, 0.11, 0.022)
	for y2: float in [ - h * 0.34, h * 0.34]:
		_bx(kit, ironm, c + t * (w * 0.22) + Vector3.UP * y2 + n * 0.048, t, n, w * 0.62, 0.045, 0.008, 
			Color(0.1, 0.09, 0.085))




static func _bx(kit: MeshKit, m: Material, c: Vector3, t: Vector3, n: Vector3, w: float, h: float, d: float, 
		col: Color) -> void :
	var size: = Vector3(absf(t.x) * w + absf(n.x) * d, h, absf(t.z) * w + absf(n.z) * d)
	kit.box(m, c, size, Basis.IDENTITY, col)



static func _grain_along(dir: Vector3) -> Color:
	if absf(dir.y) >= maxf(absf(dir.x), absf(dir.z)):
		return Color(1, 1, 1, 1)
	return Color(1, 1, 1, 0.5) if absf(dir.x) >= absf(dir.z) else Color(1, 1, 1, 0.0)



static func _grain_along_v(dir: Vector3) -> Color:
	var flat: = Vector3(dir.x, 0.0, dir.z)
	if flat.length_squared() < 0.0001:
		return Color(1, 1, 1, 1)
	return _grain_along(flat)







static func frames(arena: Node, b, style: int) -> void :
	if b.frame_mats.size() < 3:
		return
	var door_m: Material = b.frame_mats[0]
	var beam_m: Material = b.frame_mats[1]
	var ironm: Material = b.frame_mats[2]
	var kit: = MeshKit.new()
	var r: = RandomNumberGenerator.new()
	r.seed = b.frame_seed
	for o in b.doors:
		var slide: = r.randf()
		if BuildingGen.blown(arena, o):
			continue
		_door_frame(kit, o, door_m, beam_m, ironm, slide)
	for o in b.windows:
		var roll: = r.randf()
		if BuildingGen.blown(arena, o):
			continue
		_window_frame(kit, o, door_m, beam_m, ironm, roll)
	if kit.is_empty():
		return
	var node: Node = arena.add_mesh(kit.commit(), Transform3D.IDENTITY)
	b.frame_node = node
	b.parts.append(node)


static func _door_frame(kit: MeshKit, o, door_m: Material, beam_m: Material, ironm: Material, slide: float) -> void :
	var n: Vector3 = (o.normal as Vector3).normalized()
	var t: = Vector3( - n.z, 0.0, n.x)
	var face: Vector3 = o.pos + n * (BuildingGen.WALL_T * 0.5 + 0.046)
	var oh: float = float(o.wall_h) - BuildingGen.LINTEL
	var hw: = DOOR_W * 0.5

	for s: float in [-1.0, 1.0]:
		_bx(kit, beam_m, face + t * (s * (hw + 0.1)) + Vector3.UP * (oh * 0.5 + 0.06) + n * 0.05, t, n, 0.22, 
			oh + 0.12, 0.12, Color.WHITE)
	_bx(kit, beam_m, face + Vector3.UP * (oh + 0.17) + n * 0.055, t, n, DOOR_W + 0.62, 0.24, 0.13, _grain_along(t))

	var lw: = hw + 0.14
	var reach: = hw + lw + 0.25
	_bx(kit, ironm, face + Vector3.UP * (oh + 0.4) + n * 0.11, t, n, reach * 2.0, 0.06, 0.035, 
		Color(0.12, 0.11, 0.1))
	for k in 5:
		var tx: = lerpf( - reach + 0.2, reach - 0.2, float(k) / 4.0)
		_bx(kit, ironm, face + t * tx + Vector3.UP * (oh + 0.4) + n * 0.06, t, n, 0.05, 0.05, 0.1, 
			Color(0.1, 0.095, 0.09))

	var lh: = oh + 0.14
	for s2: float in [-1.0, 1.0]:
		var back: = hw + lw * 0.5 + 0.06 - (0.0 if (s2 > 0.0) == (slide < 0.5) else lw * 0.18 * slide)
		var c: = face + t * (s2 * back) + Vector3.UP * (lh * 0.5 + 0.04) + n * PLINTH_OUT + n * 0.07
		_leaf(kit, door_m, ironm, c, t, n, lw, lh, false)

		for hx: float in [ - lw * 0.32, lw * 0.32]:
			_bx(kit, ironm, c + t * hx + Vector3.UP * (lh * 0.5 + 0.1) - n * 0.045, t, n, 0.06, 0.24, 0.1, 
				Color(0.1, 0.095, 0.09))


static func _window_frame(kit: MeshKit, o, door_m: Material, beam_m: Material, ironm: Material, roll: float) -> void :
	var n: Vector3 = (o.normal as Vector3).normalized()
	var t: = Vector3( - n.z, 0.0, n.x)
	var face: Vector3 = o.pos + n * (BuildingGen.WALL_T * 0.5 + 0.046)
	var sill: = BuildingGen.SILL_H
	var head: = sill + BuildingGen.WINDOW_H
	var hw: = BuildingGen.WINDOW_W * 0.5
	var mid: = (sill + head) * 0.5
	for s: float in [-1.0, 1.0]:
		_bx(kit, beam_m, face + t * (s * (hw + 0.06)) + Vector3.UP * mid + n * 0.03, t, n, 0.12, 
			head - sill + 0.24, 0.07, Color.WHITE)
	_bx(kit, beam_m, face + Vector3.UP * (head + 0.07) + n * 0.035, t, n, BuildingGen.WINDOW_W + 0.34, 0.14, 0.08, 
		_grain_along(t))
	_bx(kit, beam_m, face + Vector3.UP * (sill - 0.04) + n * 0.06, t, n, BuildingGen.WINDOW_W + 0.3, 0.08, 0.13, 
		_grain_along(t))

	for f: float in [-0.33, 0.33]:
		_bx(kit, ironm, o.pos + t * (f * hw) + Vector3.UP * mid, t, n, 0.03, head - sill, 0.03, 
			Color(0.09, 0.085, 0.08))

	if roll > 0.89:
		return
	var ang: = deg_to_rad(lerpf(52.0, 74.0, roll / 0.89))
	var flap_l: = BuildingGen.WINDOW_H + 0.06
	var hinge: = face + Vector3.UP * (head + 0.02) + n * 0.09
	var down: = - Vector3.UP * cos(ang) + n * sin(ang)
	var c: = hinge + down * (flap_l * 0.5)
	var y_ax: = - down
	var z_ax: = t.cross(y_ax).normalized()
	kit.box(door_m, c, Vector3(BuildingGen.WINDOW_W + 0.08, flap_l, 0.045), Basis(t, y_ax, z_ax), Color.WHITE)

	var zf: = z_ax if z_ax.dot(n + Vector3.UP) > 0.0 else - z_ax
	for e: float in [-1.0, 1.0]:
		kit.box(ironm, hinge + t * (e * hw * 0.6) + down * 0.18 + zf * 0.0275, Vector3(0.05, 0.36, 0.01), 
			Basis(t, y_ax, z_ax), Color(0.1, 0.09, 0.085))

	var tip: = hinge + down * (flap_l - 0.05) + t * (hw * 0.7)
	var foot: = face + Vector3.UP * (sill + 0.02) + n * 0.1 + t * (hw * 0.7)
	BuildingGen._beam(kit, beam_m, Color(1, 1, 1, 1), foot, tip, t, 0.04, 0.04)







static func dress_outside(gen) -> void :
	var b = gen._b
	var look: Dictionary = gen.barn_look
	var style: int = gen._style()
	var arena: Node = gen._arena
	var winter: = style == MatchConfig.Style.SNOW
	var stone: Material = BuildingGen.fieldstone_material(style)
	if stone == null:
		stone = gen._mat_trim
	var post_m: ShaderMaterial = timber(style, look)
	keep(gen, post_m)
	var r: Rect2 = b.wings[0]
	var thick: = PLINTH_OUT + 0.06
	for s: Dictionary in gen._inside_spans:
		if not bool(s.exterior) or float((s.at as Vector3).y) > 0.02:
			continue
		var inward: Vector3 = s.inward
		if inward.length_squared() < 0.01:
			continue
		var out: = - inward.normalized()
		var along_x: bool = s.along_x


		var hgt: = minf(PLINTH_H + (0.012 if along_x else 0.0), float(s.h))
		var a0: Vector3 = s.at
		var run: = Vector3(1.0, 0.0, 0.0) if along_x else Vector3(0.0, 0.0, 1.0)
		var e0: = a0 - run * (float(s.span) * 0.5)
		var e1: = a0 + run * (float(s.span) * 0.5)

		var reach: = BuildingGen.WALL_T * 0.5 + thick - 0.02 + (0.012 if along_x else 0.0)
		var x0: = 0.0
		var x1: = 0.0
		for c: Vector2 in [Vector2(r.position.x, r.position.y), Vector2(r.end.x, r.end.y), 
				Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.position.y)]:
			if Vector2(e0.x, e0.z).distance_to(c) < 0.06:
				x0 = reach
			if Vector2(e1.x, e1.z).distance_to(c) < 0.06:
				x1 = reach
		var len_: = float(s.span) + x0 + x1
		var size: = Vector3(len_, hgt, thick) if along_x else Vector3(thick, hgt, len_)
		var off: = Vector3(0.0, hgt * 0.5, 0.0) + out * (BuildingGen.WALL_T * 0.5 + thick * 0.5 - 0.02)\
		+ run * ((x1 - x0) * 0.5)
		var mi: MeshInstance3D = gen._decor(a0 + off, size, stone)
		arena.attach_skin(int(s.id), mi, off)
		if winter:
			SnowCap.apply(mi, true)


	var wh: float = b.wing_h[0]
	var side: = BuildingGen.WALL_T * 0.5 + 0.046 + 0.04
	for c2: Vector2 in [Vector2(r.position.x, r.position.y), Vector2(r.end.x, r.position.y), 
			Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.end.y)]:
		var ox: = -1.0 if c2.x <= r.position.x + 0.01 else 1.0
		var oz: = -1.0 if c2.y <= r.position.y + 0.01 else 1.0
		var px: = c2.x + ox * (side - side * 0.5) + ox * 0.002
		var pz: = c2.y + oz * (side - side * 0.5) + oz * 0.002
		var ph: = wh - PLINTH_H
		var id: int = arena.add_box(Vector3(px, PLINTH_H, pz), Vector3(side, ph, side), post_m, 
			{"frail": true, "plain": true, "slots": false})
		if id >= 0 and gen.frame != null:
			gen.frame.own(id)

	if bool(look.get("lamp", true)) and not b.doors.is_empty():
		var o = b.doors[0]
		var n: Vector3 = (o.normal as Vector3).normalized()
		var oh: float = float(o.wall_h) - BuildingGen.LINTEL
		var kit: = MeshKit.new()
		var im: = iron()
		var at: Vector3 = (o.pos as Vector3) + n * (BuildingGen.WALL_T * 0.5 + 0.1) + Vector3.UP * (oh + 0.72)
		kit.box(im, at + n * 0.2, Vector3(absf(n.x) * 0.42 + 0.03, 0.03, absf(n.z) * 0.42 + 0.03), Basis.IDENTITY, 
			Color(0.1, 0.1, 0.1))
		kit.box(im, at + n * 0.38 - Vector3.UP * 0.07, Vector3(0.3, 0.06, 0.3), Basis.IDENTITY, 
			Color(0.18, 0.26, 0.2))
		kit.box(im, at + n * 0.38 - Vector3.UP * 0.12, Vector3(0.09, 0.07, 0.09), Basis.IDENTITY, 
			Color(0.95, 0.86, 0.6))
		var lamp: MeshInstance3D = arena.add_mesh(kit.commit(), Transform3D.IDENTITY)
		lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b.parts.append(lamp)
		if o.head_id >= 0:
			arena.attach_skin(o.head_id, lamp, Vector3.ZERO)


	var tim: ShaderMaterial = post_m
	var ironm: = iron()
	if bool(look.get("ladder", true)):
		var end: float = float(look.get("ladder_end", 1.0))
		var lx: bool = r.size.x >= r.size.y
		var gc: = r.get_center()
		var out_g: = Vector3(end, 0.0, 0.0) if lx else Vector3(0.0, 0.0, end)
		var across_g: = Vector3(0.0, 0.0, 1.0) if lx else Vector3(1.0, 0.0, 0.0)
		var half_l: float = (r.size.x if lx else r.size.y) * 0.5
		var wall_face: = Vector3(gc.x, 0.0, gc.y) + out_g * (half_l + BuildingGen.WALL_T * 0.5 + 0.05)
		var top_y: = wh + 0.32
		var foot: = wall_face + out_g * 1.25
		var head: = wall_face + out_g * 0.08 + Vector3.UP * top_y
		var kit2: = MeshKit.new()
		var lean: = (head - foot).normalized()
		for e: float in [-0.24, 0.24]:
			BuildingGen._beam(kit2, tim, _grain_along_v(lean), foot + across_g * e, head + across_g * e + lean * 0.35, 
				out_g, 0.07, 0.05)
		var rungs: = int(top_y / 0.32)
		for k in rungs:
			var t: = (float(k) + 0.6) / float(rungs + 1)
			var p0: = foot.lerp(head, t)
			BuildingGen._beam(kit2, tim, _grain_along(across_g), p0 - across_g * 0.24, p0 + across_g * 0.24, Vector3.UP, 
				0.045, 0.035)
		var lad: MeshInstance3D = arena.add_mesh(kit2.commit(), Transform3D.IDENTITY)
		b.parts.append(lad)
		var gid: = _span_near(gen, Vector3(wall_face.x, 0.0, wall_face.z) - out_g * 0.35)
		if gid >= 0:
			arena.attach_skin(gid, lad, Vector3.ZERO)
	if not b.doors.is_empty():
		var o2 = b.doors[0]
		var n2: Vector3 = (o2.normal as Vector3).normalized()
		var t2: = Vector3( - n2.z, 0.0, n2.x)
		var lside: = 1.0 if float(look.get("slide", 0.5)) > 0.5 else -1.0

		var at2: Vector3 = (o2.pos as Vector3) + n2 * (BuildingGen.WALL_T * 0.5 + 0.16)\
		+ t2 * lside * (DOOR_W * 0.5 + DOOR_W * 0.5 + 0.55)
		var kit3: = MeshKit.new()
		for k2 in 2:
			var f0: = at2 + t2 * lside * (0.35 * float(k2)) + n2 * 0.3
			var f1: = at2 + t2 * lside * (0.35 * float(k2) + 0.08) + Vector3.UP * 1.55 - n2 * 0.12
			BuildingGen._beam(kit3, tim, Color(1, 1, 1, 1), f0, f1, n2, 0.035, 0.035)
			var hd: = f0 + (f0 - f1).normalized() * 0.02
			if k2 == 0:
				for tn: float in [-0.07, 0.0, 0.07]:
					BuildingGen._beam(kit3, ironm, Color(0.11, 0.1, 0.095), hd + t2 * tn, hd + t2 * tn - Vector3.UP * 0.3, 
						n2, 0.012, 0.012)
			else:
				kit3.box(ironm, hd - Vector3.UP * 0.14, Vector3(absf(t2.x) * 0.2 + 0.01, 0.28, absf(t2.z) * 0.2 + 0.01), 
					Basis.IDENTITY, Color(0.3, 0.17, 0.09))
		var tools: MeshInstance3D = arena.add_mesh(kit3.commit(), Transform3D.IDENTITY)
		tools.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b.parts.append(tools)
		var tid: = _span_near(gen, (o2.pos as Vector3) + t2 * lside * (DOOR_W * 0.5 + 1.2))
		if tid >= 0:
			arena.attach_skin(tid, tools, Vector3.ZERO)
	made += 1



static func _span_near(gen, p: Vector3) -> int:
	var best: = -1
	var best_d: = INF
	for s: Dictionary in gen._inside_spans:
		if not bool(s.exterior) or float((s.at as Vector3).y) > 0.02:
			continue
		var a: Vector3 = s.at
		var d: = Vector2(p.x - a.x, p.z - a.z).length()
		if d < best_d:
			best_d = d
			best = int(s.id)
	return best






static func report(gen, b) -> void :
	var look: Dictionary = gen.barn_look
	var keys: Array = look.keys()
	keys.sort()
	var sig: = ""
	for k in keys:
		if not str(k).begins_with("_"):
			sig += "%s=%s;" % [str(k), str(look[k])]
	var frail: = 0
	var arena = gen._arena
	if arena != null:
		var inner: Rect2 = (b.rect as Rect2).grow(0.3)
		for bx: Dictionary in arena.boxes:
			var c: Vector3 = bx.center
			if not bx.get("dead", false) and bx.get("frail", false) and inner.has_point(Vector2(c.x, c.z)):
				frail += 1
	print("[barn] raised %.1f x %.1f m at (%.1f, %.1f): %s, its doors %s; %d doors, %d windows, %d breakable boxes, %d inside parts; dealt #%08x" % [
		b.rect.size.x, b.rect.size.y, b.centre.x, b.centre.z, str(look.get("boards", "")), str(look.get("door", "")), 
		b.doors.size(), b.windows.size(), frail, b.inside_parts.size(), hash(sig) & 4294967295])







static func keep(gen, m: Material) -> Material:
	var b = gen.get("_b")
	if b == null or m == null:
		return m
	var held: Array = b.get_meta(&"barn_mats", [])
	if not held.has(m):
		held.append(m)
	b.set_meta(&"barn_mats", held)
	return m



static func inside_wood(gen) -> Material:
	var m: = wood(gen._style(), str(gen.barn_look.get("boards", "barn_boards_grey")), gen.barn_look, false, true)
	m.set_shader_parameter("girts", 1.0)
	return keep(gen, m)




static func straw(style: int) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_texture = load(DIR + "barn_straw_albedo.png")
	m.albedo_color = Color(1.08, 1.0, 0.8) if style != MatchConfig.Style.DESERT else Color(1.12, 1.04, 0.86)
	m.vertex_color_use_as_albedo = true
	m.normal_enabled = true
	m.normal_texture = load(DIR + "barn_straw_nrm.png")
	m.normal_scale = 1.1
	m.roughness_texture = m.normal_texture
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	m.roughness = 1.0
	m.ao_enabled = true
	m.ao_texture = m.normal_texture
	m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_ALPHA
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE / 1.1
	m.uv1_triplanar_sharpness = 2.0
	return m




static func floor_material(gen) -> ShaderMaterial:
	var look: Dictionary = gen.barn_look
	var style: int = gen._style()
	var m: = ShaderMaterial.new()
	m.shader = preload("res://shaders/barn_floor.gdshader")
	m.set_shader_parameter("earth_albedo", load(DIR + "barn_floor_albedo.png"))
	m.set_shader_parameter("earth_nrm", load(DIR + "barn_floor_nrm.png"))
	m.set_shader_parameter("straw_albedo", load(DIR + "barn_straw_albedo.png"))
	m.set_shader_parameter("straw_nrm", load(DIR + "barn_straw_nrm.png"))
	var planks: = str(look.get("door", "barn_door_grey"))
	var info: Dictionary = SETS[planks]
	m.set_shader_parameter("boards_albedo", load(DIR + planks + "_albedo.png"))
	m.set_shader_parameter("boards_nrm", load(DIR + planks + "_nrm.png"))
	m.set_shader_parameter("tile_m", float(info.m))
	var j: = PackedFloat32Array()
	for f in info.joints:
		j.append(float(f))
	var n: = j.size() - 1
	while j.size() < 16:
		j.append(1.0)
	m.set_shader_parameter("joints", j)
	m.set_shader_parameter("joint_n", n)
	m.set_shader_parameter("board_seed", float(look.get("board_seed", 0.0)) + 7.0)
	m.set_shader_parameter("snow_in", 0.85 if style == MatchConfig.Style.SNOW else 0.0)
	m.set_shader_parameter("snow_col", BuildingGen.SNOW_ROOF)
	m.set_shader_parameter("sand_in", 0.7 if style == MatchConfig.Style.DESERT else 0.0)
	look["_floor"] = m
	return keep(gen, m)











static func furnish(gen) -> void :
	var b = gen._b
	if b.rooms.is_empty():
		return
	var look: Dictionary = gen.barn_look
	var style: int = gen._style()
	var arena: Node = gen._arena
	var hall: Rect2 = (b.rooms[0].rect as Rect2).grow(BuildingGen.WALL_T * 0.5)
	var lx: bool = hall.size.x >= hall.size.y
	var a_lo: float = hall.position.x if lx else hall.position.y
	var a_hi: float = hall.end.x if lx else hall.end.y
	var c_lo: float = hall.position.y if lx else hall.position.x
	var c_hi: float = hall.end.y if lx else hall.end.x
	var depth: = c_hi - c_lo
	var front_hi: bool = int(gen._front) == 1 or int(gen._front) == 3
	var back_c: float = c_lo if front_hi else c_hi
	var into: float = 1.0 if front_hi else -1.0

	var d_lo: = INF
	var d_hi: = - INF
	for o in b.doors:
		var da: float = o.pos.x if lx else o.pos.z
		d_lo = minf(d_lo, da)
		d_hi = maxf(d_hi, da)
	if d_lo > d_hi:
		d_lo = (a_lo + a_hi) * 0.5
		d_hi = d_lo
	var keep_lo: = d_lo - (DOOR_W * 0.5 + 0.75)
	var keep_hi: = d_hi + (DOOR_W * 0.5 + 0.75)
	var mid: = (d_lo + d_hi) * 0.5
	var fl_half: = (d_hi - d_lo) * 0.5 + DOOR_W * 0.5 + 0.35
	var r: = RandomNumberGenerator.new()
	r.seed = hash([int(gen._country_detail_seed), 47695])
	var hay_low: bool = float(look.get("slide", 0.5)) < 0.5
	var ctx: = {"gen": gen, "lx": lx, "back": back_c, "into": into, "r": r, 
		"straw": straw(style), "wood": wood(style, str(look.boards), look, false, true), 
		"timber": timber(style, look, false, true), "iron": iron()}
	var heaps: Array = []

	var win_keep: = 1.3
	var gable_keep: = 1.1
	for end: float in [-1.0, 1.0]:
		var g_in: float = a_lo if end < 0.0 else a_hi

		var free_lo: = 0.0
		var free_hi: = depth
		for o in b.windows:
			var wa: float = o.pos.x if lx else o.pos.z
			if absf(wa - g_in) > 0.6:
				continue
			var wc: float = absf((o.pos.z if lx else o.pos.x) - back_c)
			if wc < depth * 0.5:
				free_lo = maxf(free_lo, wc + win_keep)
			else:
				free_hi = minf(free_hi, wc - win_keep)
		var hay: bool = (end < 0.0) == hay_low
		var g_a0: float = g_in if end < 0.0 else g_in - 1.6
		var g_a1: float = g_in + 1.6 if end < 0.0 else g_in
		if free_hi - free_lo >= 1.2:
			if hay:

				if _piece(ctx, Vector2(g_a0, g_a1), Vector2(free_lo, free_hi), r.randf_range(2.3, 2.7), "hay"):
					var row0: float = g_a1 if end < 0.0 else g_a0 - 0.62
					_piece(ctx, Vector2(row0, row0 + 0.62), Vector2(free_lo + 0.2, free_hi - 0.2), 0.76, "hay_row")
					heaps.append(_heap(ctx, (g_a0 + g_a1) * 0.5 - end * 1.2, (free_lo + free_hi) * 0.5, 2.0))
			else:

				var p0: float = g_in if end < 0.0 else g_in - 1.8
				var p1: float = g_in + 1.8 if end < 0.0 else g_in
				_piece(ctx, Vector2(p0, p1), Vector2(free_lo, free_lo + 0.14), 1.38, "partition")
				_piece(ctx, Vector2(p0, p1), Vector2(free_hi - 0.14, free_hi), 1.38, "partition")
				var m0: float = g_in if end < 0.0 else g_in - 0.62
				_piece(ctx, Vector2(m0, m0 + 0.62), Vector2(free_lo + 0.2, free_hi - 0.2), 0.82, "manger")
				heaps.append(_heap(ctx, (p0 + p1) * 0.5, (free_lo + free_hi) * 0.5, 1.4))


		var s_lo: float = (a_lo + gable_keep) if end < 0.0 else keep_hi
		var s_hi: float = keep_lo if end < 0.0 else (a_hi - gable_keep)
		var run: = s_hi - s_lo
		if run >= 1.1:
			var bench_w: = minf(2.0, run - 0.1)
			if hay:
				_piece(ctx, Vector2(s_lo + 0.05, s_lo + 0.05 + bench_w), Vector2(0.0, 0.72), 0.88, "bench", true)
				_piece(ctx, Vector2(s_hi - minf(1.9, run - 0.1), s_hi - 0.05), Vector2(depth - 0.62, depth), 0.74, 
					"hay_row")
			else:
				_piece(ctx, Vector2(s_lo + 0.05, s_lo + minf(1.3, run - 0.05)), Vector2(0.0, 0.7), 0.95, "barrels")
				_piece(ctx, Vector2(s_hi - minf(1.25, run - 0.05), s_hi - 0.05), Vector2(depth - 0.78, depth), 0.78, 
					"sacks")

	var wh: float = b.wing_h[0]
	for pa: float in [keep_lo - 0.18, keep_hi + 0.18]:
		for cc: float in [depth * 0.36, depth * 0.64]:
			if pa < a_lo + 0.4 or pa > a_hi - 0.4:
				continue
			var p: = _world(ctx, pa, cc)
			var id: int = arena.add_box(p, Vector3(0.22, wh - 0.02, 0.22), ctx.timber, 
				{"frail": true, "plain": true, "slots": false, "dry": Vector3.UP})
			if id >= 0 and gen.frame != null:
				gen.frame.own(id)

	var fm = look.get("_floor")
	if fm is ShaderMaterial:
		var sm: = fm as ShaderMaterial
		sm.set_shader_parameter("room", Vector4(hall.position.x, hall.position.y, hall.end.x, hall.end.y))
		sm.set_shader_parameter("floor_axis", 0.0 if lx else 1.0)
		sm.set_shader_parameter("floor_mid", mid)
		sm.set_shader_parameter("floor_half", fl_half)
		var hv: = PackedVector4Array()
		for h in heaps:
			hv.append(h)
		while hv.size() < 4:
			hv.append(Vector4(0.0, 0.0, 0.0, 0.0))
		sm.set_shader_parameter("heaps", hv)
		sm.set_shader_parameter("heap_n", heaps.size())



static func _world(ctx: Dictionary, a: float, c: float) -> Vector3:
	var cw: float = float(ctx.back) + float(ctx.into) * c
	return Vector3(a, 0.0, cw) if bool(ctx.lx) else Vector3(cw, 0.0, a)



static func _heap(ctx: Dictionary, a: float, c: float, rad: float) -> Vector4:
	var p: = _world(ctx, a, c)
	return Vector4(p.x, p.z, rad, 0.0)




static func _piece(ctx: Dictionary, ar: Vector2, cr: Vector2, h: float, kind: String, wall_z0: = false) -> bool:
	var gen = ctx.gen
	var b = gen._b
	var p0: = _world(ctx, ar.x, cr.x)
	var p1: = _world(ctx, ar.y, cr.y)
	var lo: = Vector3(minf(p0.x, p1.x), 0.0, minf(p0.z, p1.z))
	var hi: = Vector3(maxf(p0.x, p1.x), 0.0, maxf(p0.z, p1.z))
	var size: = Vector3(hi.x - lo.x, h, hi.z - lo.z)
	if size.x < 0.08 or size.z < 0.08:
		return false
	var p: = (lo + hi) * 0.5
	var fp: = Rect2(lo.x, lo.z, size.x, size.z)
	for o in b.openings:
		var q: = Vector2(o.pos.x, o.pos.z)
		var near: = Vector2(clampf(q.x, fp.position.x, fp.end.x), clampf(q.y, fp.position.y, fp.end.y))
		if near.distance_to(q) < (BuildingGen.CLEAR_R if o.is_door else 1.2):
			return false
	if gen._blocks_door(p, size):
		return false
	var id: int = gen._arena.add_box(p, size, null, 
		{"dress": false, "frail": true, "breaks": true, "rammable": true, "dry": Vector3.UP, 
			"sight": h > 1.6})
	if id < 0:
		return false
	if gen.frame != null:
		gen.frame.own(id)
	gen._props.append(fp)

	var kit: = MeshKit.new()
	var la: = ar.y - ar.x
	var lc: = cr.y - cr.x
	ctx["wall_z0"] = wall_z0
	BARN_INSIDE.build(kit, ctx, kind, la, lc, h)
	var mi: = MeshInstance3D.new()
	mi.mesh = kit.commit()
	var into: float = ctx.into

	var basis: Basis
	if bool(ctx.lx):
		basis = Basis(Vector3(1, 0, 0), Vector3.UP, Vector3(0, 0, into))
	else:
		basis = Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(into, 0, 0))
	if basis.determinant() < 0.0:

		basis = Basis( - basis.x, basis.y, basis.z)
		mi.transform = Transform3D(basis, _world(ctx, ar.y, cr.x))
	else:
		mi.transform = Transform3D(basis, _world(ctx, ar.x, cr.x))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visible = HouseInside.always
	gen._arena.add_child(mi)
	b.parts.append(mi)
	b.inside_parts.append(mi)
	gen._arena.attach_skin(id, mi, Vector3.ZERO)
	return true



const BARN_INSIDE: = preload("res://scripts/world/barn_inside.gd")
