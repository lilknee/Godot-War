class_name HouseInside
extends RefCounted

























static var on: bool = not UserArgs.args.has("--oldhouseinside")






static var plain_on: bool = on and not UserArgs.args.has("--oldhousestone")


static var always: bool = UserArgs.args.has("--insideshown")


const DADO_H: = 1.2

const FACE_T: = 0.028
const FACE_OFF: = 0.03

const CAP_H: = 0.04
const CAP_OVER: = 0.062



const PAINT_COUNTRY: = [
	[Color(0.47, 0.6, 0.5), Color(0.86, 0.85, 0.79)], 
	[Color(0.45, 0.57, 0.68), Color(0.87, 0.86, 0.81)], 
	[Color(0.74, 0.63, 0.42), Color(0.88, 0.85, 0.76)], 
	[Color(0.62, 0.5, 0.46), Color(0.87, 0.84, 0.78)], 
	[Color(0.52, 0.56, 0.58), Color(0.84, 0.84, 0.81)], 
]
const PAINT_DESERT: = [
	[Color(0.33, 0.6, 0.6), Color(0.87, 0.82, 0.71)], 
	[Color(0.38, 0.51, 0.68), Color(0.88, 0.83, 0.72)], 
	[Color(0.66, 0.43, 0.31), Color(0.87, 0.81, 0.69)], 
	[Color(0.55, 0.58, 0.42), Color(0.86, 0.81, 0.7)], 
]

const CAP_COL: = Color(0.17, 0.165, 0.16)


static var faces_made: = 0
static var caps_made: = 0




static func paints(gen) -> Dictionary:
	var style: int = gen._style()

	if bool(gen.get("barn")):
		var bw: Material = BuildingGen.BARN.inside_wood(gen)
		return {"lower": bw, "upper": bw, "cap": _flat(CAP_COL)}
	var set: Array = PAINT_DESERT if style == MatchConfig.Style.DESERT else PAINT_COUNTRY
	var pick: Array = set[posmod(int(gen._country_detail_seed) >> 3, set.size())]
	return {"lower": _paint(pick[0], style), "upper": _paint(pick[1], style), "cap": _flat(CAP_COL)}




static func dress(gen) -> void :
	var spans: Array = gen._inside_spans
	if not on or spans.is_empty() or gen._arena == null or gen._arena.get("skin") == null:
		return
	var b = gen._b
	var pt: Dictionary = gen._inside_paint if not (gen._inside_paint as Dictionary).is_empty() else paints(gen)
	var lower: Material = pt.lower
	var upper: Material = pt.upper
	var cap: Material = pt.cap
	for s: Dictionary in spans:
		var floor_y: float = BuildingGen.FLOOR2 if (b.has_upper and float(s.at.y) >= BuildingGen.FLOOR2 - 0.05) else 0.0
		var line: float = floor_y + DADO_H - float(s.at.y)
		var sides: Array = [s.inward] if s.exterior else [_side(s), - _side(s)]
		for n: Vector3 in sides:
			if n.length_squared() < 0.01:
				continue
			_face(gen, b, s, 0.0, minf(line, s.h), n, lower)
			_face(gen, b, s, maxf(line, 0.0), s.h, n, upper)
		if not _stood_on(s, spans):
			_cap(gen, b, s, cap)



static func _face(gen, b, s: Dictionary, y0: float, y1: float, n: Vector3, mat: Material) -> void :
	var hh: = y1 - y0
	if hh < 0.04:
		return

	var wt: float = float(s.get("t", BuildingGen.WALL_T))
	var thin: bool = wt < BuildingGen.WALL_T
	var ft: float = BuildingGen.VHOUSE.FACE_T if thin else FACE_T
	var size: = Vector3(s.span, hh, ft) if s.along_x else Vector3(ft, hh, s.span)
	var off: = Vector3(0.0, y0 + hh * 0.5, 0.0) + n.normalized() * (wt * 0.5 + (BuildingGen.VHOUSE.FACE_OFF if thin else FACE_OFF))
	var mi: MeshInstance3D = gen._decor(s.at + off, size, mat)

	mi.set_meta(&"room_face", [n.normalized(), 0 if y0 <= 0.0 and mat == (gen._inside_paint as Dictionary).get("lower") else 1])
	_skin(gen, b, s, mi, off)
	faces_made += 1




static func _cap(gen, b, s: Dictionary, mat: Material) -> void :
	var ch: float = CAP_H + (0.002 if s.along_x else 0.0)
	var wt: float = float(s.get("t", BuildingGen.WALL_T))
	var wide: float = wt + (BuildingGen.VHOUSE.CAP_OVER if wt < BuildingGen.WALL_T else CAP_OVER) * 2.0
	var size: = Vector3(s.span, ch, wide) if s.along_x else Vector3(wide, ch, s.span)
	var off: = Vector3(0.0, float(s.h) + ch * 0.5, 0.0)
	_skin(gen, b, s, gen._decor(s.at + off, size, mat), off)
	caps_made += 1



static func _skin(gen, b, s: Dictionary, mi: MeshInstance3D, off: Vector3) -> void :
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visible = always
	mi.set_meta(&"skin_list", b.inside_parts)
	b.inside_parts.append(mi)
	gen._arena.attach_skin(int(s.id), mi, off)



static func _stood_on(s: Dictionary, spans: Array) -> bool:
	var top: float = float(s.at.y) + float(s.h)
	var r: = _foot(s).grow(-0.05)
	for t: Dictionary in spans:
		if is_same(t, s) or float(t.at.y) < top - 0.05:
			continue
		if r.intersects(_foot(t)):
			return true
	return false


static func _foot(s: Dictionary) -> Rect2:
	var wt: float = float(s.get("t", BuildingGen.WALL_T))
	var sx: float = s.span if s.along_x else wt
	var sz: float = wt if s.along_x else s.span
	return Rect2(float(s.at.x) - sx * 0.5, float(s.at.z) - sz * 0.5, sx, sz)



static func _side(s: Dictionary) -> Vector3:
	return Vector3(0, 0, 1) if s.along_x else Vector3(1, 0, 0)




static func _paint(col: Color, style: int) -> Material:
	var m: StandardMaterial3D = BuildingGen.plaster_material(col, style)
	m.roughness = 0.9
	return BuildingGen.share(m)


static func _flat(col: Color) -> Material:
	var m: = StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.95
	m.metallic_specular = 0.1
	return BuildingGen.share(m)




static func show(b, shown: bool) -> void :
	shown = shown or b.inside_open or always
	if b.inside_shown == shown:
		return
	b.inside_shown = shown
	var parts: Array = b.inside_parts
	var w: = 0
	for i in parts.size():
		var p = parts[i]
		if not is_instance_valid(p):
			continue
		p.visible = shown
		parts[w] = p
		w += 1
	parts.resize(w)






const FLOOR_BY_ROLE: = {1: Color(0.5, 0.38, 0.27), 2: Color(0.62, 0.63, 0.6), 3: Color(0.55, 0.44, 0.3), 
	4: Color(0.46, 0.46, 0.44)}
const RUGS: = [Color(0.5, 0.17, 0.15), Color(0.17, 0.27, 0.42), Color(0.22, 0.36, 0.25), Color(0.55, 0.42, 0.2)]

const FLOOR_TOP: = 0.08
static var floors_made: = 0
static var rugs_made: = 0







static func floors(gen) -> void :
	if not on or gen._arena == null or gen._arena.get("skin") == null or gen._b == null:
		return
	var pl: Dictionary = gen._plan
	if pl.is_empty():
		return
	var b = gen._b
	var seed_h: int = int(gen._country_detail_seed)
	for i in b.rooms.size():
		var room = b.rooms[i]
		var r: Rect2 = room.rect
		var role: int = int(room.role)
		if FLOOR_BY_ROLE.has(role):
			var fm: Material = BuildingGen.share(BuildingGen.floor_material(FLOOR_BY_ROLE[role]))


			var fr: = r.grow(BuildingGen.WALL_T * 0.5 - 0.02)
			if not (gen.vhouse as Dictionary).is_empty():
				fr = BuildingGen.VHOUSE.floor_rect(gen, r)
			_lay(gen, b, Vector3(fr.get_center().x, FLOOR_TOP + 0.006, fr.get_center().y), 
				Vector3(fr.size.x, 0.012, fr.size.y), fm).set_meta(&"room_floor", i)
			floors_made += 1
		if role == 2 or role == 4:
			continue
		var side: float = clampf(minf(r.size.x, r.size.y) * 0.5, 2.2, 3.6)
		var long: float = clampf(maxf(r.size.x, r.size.y) * 0.42, side, 4.6)
		var sz: = Vector2(long, side) if r.size.x >= r.size.y else Vector2(side, long)
		var col: Color = RUGS[posmod((seed_h >> 2) + i * 3, RUGS.size())]
		var c: = r.get_center()

		_lay(gen, b, Vector3(c.x, FLOOR_TOP + 0.019, c.y), Vector3(sz.x, 0.012, sz.y), _flat(col.darkened(0.45))).set_meta(&"room_rug", true)
		_lay(gen, b, Vector3(c.x, FLOOR_TOP + 0.03, c.y), Vector3(sz.x - 0.36, 0.012, sz.y - 0.36), _flat(col)).set_meta(&"room_rug", true)
		rugs_made += 1


static func _lay(gen, b, at: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var mi: MeshInstance3D = gen._decor(at, size, mat)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visible = always
	b.inside_parts.append(mi)
	return mi





const RAG_REACH: = 0.46
const RAG_COURSE_LO: = 0.15
const RAG_COURSE_HI: = 0.27

const BRICK_COUNTRY: = [Color(0.5, 0.25, 0.18), Color(0.42, 0.21, 0.16), Color(0.56, 0.31, 0.22)]
const BRICK_DESERT: = [Color(0.64, 0.49, 0.33), Color(0.57, 0.43, 0.29), Color(0.7, 0.55, 0.38)]
const MORTAR: = Color(0.62, 0.6, 0.55)
static var ragged_made: = 0
static var bursts: = 0








static func ragged_end(arena: Node, b: Dictionary, end: int) -> MeshInstance3D:

	if wooden(b):
		return _ragged_boards(arena, b, end)
	var s: Vector3 = b.size
	var c: Vector3 = b.center
	var long_x: bool = s.x >= s.z
	var run: float = s.x if long_x else s.z
	var thick: float = (s.z if long_x else s.x) - 0.05
	var style: int = int(arena.get("style")) if arena.get("style") != null else MatchConfig.Style.DESERT
	var bricks: Array = BRICK_DESERT if style == MatchConfig.Style.DESERT else BRICK_COUNTRY
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(roundi(c.x * 10.0) + end * 7919, roundi(c.y * 10.0), roundi(c.z * 10.0) + roundi(run * 10.0)))
	var kit: = MeshKit.new()
	var mat: Material = BuildingGen.vertex_material(0.92)
	var y: = 0.0
	var reach: = rng.randf_range(0.12, RAG_REACH)
	while y < s.y - 0.02:
		var ch: = minf(rng.randf_range(RAG_COURSE_LO, RAG_COURSE_HI), s.y - y)
		reach = clampf(reach + rng.randf_range(-0.2, 0.2), 0.04, RAG_REACH)

		var len: = reach * (1.0 if y < s.y * 0.66 else rng.randf_range(0.25, 0.7))
		var mid_run: = float(end) * len * 0.5
		var col: Color = bricks[rng.randi() % bricks.size()]
		col = col.darkened(rng.randf_range(0.0, 0.18))
		var size: = Vector3(len, ch - 0.014, thick) if long_x else Vector3(thick, ch - 0.014, len)
		var at: = Vector3(mid_run, y + ch * 0.5, 0.0) if long_x else Vector3(0.0, y + ch * 0.5, mid_run)
		kit.box(mat, at, size, Basis.IDENTITY, col)

		if rng.randf() < 0.34 and y > 0.05:
			var bl: = len * 0.7
			var bsize: = Vector3(bl, 0.014, thick - 0.03) if long_x else Vector3(thick - 0.03, 0.014, bl)
			var bat: = Vector3(float(end) * bl * 0.5, y + 0.007, 0.0) if long_x else Vector3(0.0, y + 0.007, float(end) * bl * 0.5)
			kit.box(mat, bat, bsize, Basis.IDENTITY, MORTAR)
		y += ch
	var mi: = MeshInstance3D.new()
	mi.mesh = kit.commit()
	mi.position = c + (Vector3(float(end) * run * 0.5, 0.0, 0.0) if long_x else Vector3(0.0, 0.0, float(end) * run * 0.5))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arena.add_child(mi)
	ragged_made += 1
	return mi



static func wooden(b: Dictionary) -> bool:
	var m = b.get("mesh")
	if m == null or not is_instance_valid(m) or not (m is GeometryInstance3D):
		return false
	var mat: Material = (m as GeometryInstance3D).material_override
	return mat != null and mat.has_meta(&"barn_wood")






static func _ragged_boards(arena: Node, b: Dictionary, end: int) -> MeshInstance3D:
	var s: Vector3 = b.size
	var c: Vector3 = b.center
	var long_x: bool = s.x >= s.z
	var run: float = s.x if long_x else s.z
	var thick: float = s.z if long_x else s.x
	var mat: Material = ((b.get("mesh") as GeometryInstance3D).material_override)
	var inward: Vector3 = b.get("dry", Vector3.ZERO)
	var out: = Vector3.ZERO
	if inward.length_squared() > 0.01 and absf(inward.y) < 0.5:
		out = - inward.normalized()
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(roundi(c.x * 10.0) + end * 7919, roundi(s.y * 10.0), roundi(c.z * 10.0) + roundi(run * 10.0)))
	var kit: = MeshKit.new()
	var along: = Vector3(float(end), 0.0, 0.0) if long_x else Vector3(0.0, 0.0, float(end))
	var face_off: float = thick * 0.5 - 0.03
	var x: = 0.0
	var top: = s.y * rng.randf_range(0.75, 1.0)
	for k in rng.randi_range(3, 6):
		var bw: = rng.randf_range(0.14, 0.27)
		top = clampf(top * rng.randf_range(0.45, 0.92), 0.25, s.y)
		var mid: = along * (x + bw * 0.5) + out * face_off
		var size: = Vector3(bw - 0.012, top, 0.045) if long_x else Vector3(0.045, top, bw - 0.012)
		kit.box(mat, mid + Vector3(0.0, top * 0.5, 0.0), size, Basis.IDENTITY, Color(1, 1, 1, 1))

		var sp: = rng.randf_range(0.08, 0.32)
		var a0: = mid + Vector3(0.0, top, 0.0) - along * (bw * 0.5 - 0.01)
		var a1: = mid + Vector3(0.0, top, 0.0) + along * (bw * 0.5 - 0.01)
		var tip: = mid + Vector3(0.0, top + sp, 0.0) + along * (bw * rng.randf_range(-0.3, 0.3))
		var nrm: = out if out.length_squared() > 0.5 else (Vector3(0, 0, 1) if long_x else Vector3(1, 0, 0))
		kit.tri(mat, a0 + nrm * 0.0225, a1 + nrm * 0.0225, tip + nrm * 0.0225, nrm, Color(1, 1, 1, 1))
		kit.tri(mat, a1 - nrm * 0.0225, a0 - nrm * 0.0225, tip - nrm * 0.0225, - nrm, Color(1, 1, 1, 1))
		x += bw

	var grain: = Color(1, 1, 1, 0.5) if long_x else Color(1, 1, 1, 0.0)
	for ry: float in [0.78, 2.05, 3.3]:
		if ry > s.y - 0.1:
			continue
		var reach: = rng.randf_range(0.1, 0.65)
		var rmid: = along * (reach * 0.5) - out * 0.04
		var rsize: = Vector3(reach, 0.12, 0.09) if long_x else Vector3(0.09, 0.12, reach)
		kit.box(mat, rmid + Vector3(0.0, ry, 0.0), rsize, Basis.IDENTITY, grain)
	var mi: = MeshInstance3D.new()
	mi.mesh = kit.commit()
	mi.position = c + (Vector3(float(end) * run * 0.5, 0.0, 0.0) if long_x else Vector3(0.0, 0.0, float(end) * run * 0.5))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arena.add_child(mi)
	ragged_made += 1
	return mi








static func burst(g: Node, cuts: Array, at: Vector3, power: float) -> void :
	if cuts.is_empty():
		return
	var fx: = BlockHitFX.of(g)
	if fx == null or fx.debris == null:
		return
	var arena = g.get("arena")
	var desert: bool = arena != null and arena.get("style") != null and int(arena.get("style")) == MatchConfig.Style.DESERT

	var finish: = 3 if desert else 4
	for c: Dictionary in cuts:
		var n: Vector3 = c.n
		var p: Vector3 = c.at
		var side: = 1.0 if (at - p).dot(n) >= 0.0 else -1.0
		var much: = clampf(power * clampf(float(c.w) / 1.6, 0.5, 1.6), 0.6, 3.2)

		if bool(c.get("wood", false)):
			_throw_wood(fx.debris, p + n * side * 0.2, n * side, much * 0.5, float(c.h))
			_throw_wood(fx.debris, p - n * side * 0.2, - n * side, much, float(c.h))
			bursts += 1
			continue

		_throw(fx.debris, p + n * side * 0.32, n * side, much * 0.6, finish, false, float(c.h))
		_throw(fx.debris, p - n * side * 0.32, - n * side, much, finish, true, float(c.h))
		bursts += 1



static func _throw_wood(deb: BlockDebris, at: Vector3, normal: Vector3, many: float, tall: float) -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(roundi(at.x * 4.0), roundi(at.y * 4.0), roundi(at.z * 4.0)) + Vector3i(7, 0, 0))
	var n0: = normal.normalized()
	var side: = n0.cross(Vector3.UP).normalized()
	var up2: = side.cross(n0).normalized()
	for e: Array in [[BlockDebris.Shape.BOARD, 8.0], [BlockDebris.Shape.FRAME, 0.8]]:
		var shape: int = e[0]
		for _j in int(round(float(e[1]) * many * rng.randf_range(0.7, 1.15))):
			var cone: = rng.randf_range(0.0, 0.9)
			var ang: = rng.randf() * TAU
			var dir: = (n0 + (side * cos(ang) + up2 * sin(ang)) * cone).normalized()
			var vel: = dir * rng.randf_range(3.0, 9.0) * (0.75 + 0.18 * many) + Vector3(0.0, rng.randf_range(0.8, 3.4), 0.0)
			var at2: = at + Vector3(rng.randf_range(-0.3, 0.3), rng.randf_range(-0.42, 0.42) * tall, rng.randf_range(-0.3, 0.3))
			var sc: float = BlockDebris._size_of(shape, rng) * rng.randf_range(0.6, 1.0)
			deb.throw(shape, at2, vel, sc, 6, rng.randi() % 32, rng, 1.3)


static func _throw(deb: BlockDebris, at: Vector3, normal: Vector3, many: float, finish: int, timber: bool, 
		tall: float) -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(roundi(at.x * 4.0), roundi(at.y * 4.0), roundi(at.z * 4.0)))
	var n0: = normal.normalized()
	var side: = n0.cross(Vector3.UP).normalized()
	var up2: = side.cross(n0).normalized()
	var plan: Array = [[BlockDebris.Shape.GRAVEL, 9.0], [BlockDebris.Shape.LUMP, 6.0], [BlockDebris.Shape.PANEL, 0.9]]
	if timber:
		plan.append([BlockDebris.Shape.BOARD, 1.0])
	for e: Array in plan:
		var shape: int = e[0]
		for _j in int(round(float(e[1]) * many * rng.randf_range(0.7, 1.15))):
			var cone: = rng.randf_range(0.0, 0.85)
			var ang: = rng.randf() * TAU
			var dir: = (n0 + (side * cos(ang) + up2 * sin(ang)) * cone).normalized()
			var speed: = rng.randf_range(3.0, 10.0) * (0.75 + 0.18 * many)
			if shape == BlockDebris.Shape.PANEL:
				speed *= 0.5
			var vel: = dir * speed + Vector3(0.0, rng.randf_range(0.5, 3.0), 0.0)

			var at2: = at + Vector3(rng.randf_range(-0.3, 0.3), rng.randf_range(-0.42, 0.42) * tall, rng.randf_range(-0.3, 0.3))
			var sc: float = BlockDebris._size_of(shape, rng) * (0.6 if shape == BlockDebris.Shape.PANEL else 0.8)
			deb.throw(shape, at2, vel, sc, finish, rng.randi() % 32, rng, 1.3)





static func opened(b) -> void :
	if b == null or b.inside_open:
		return
	b.inside_open = true
	show(b, true)




static func splinter(g: Node, pieces: Array, at: Vector3) -> void :
	var fx: = BlockHitFX.of(g)
	if fx == null or fx.debris == null:
		return
	for pc: Dictionary in pieces:
		var p: Vector3 = pc.at
		var s: Vector3 = pc.s
		var rng: = RandomNumberGenerator.new()
		rng.seed = hash(Vector3i(roundi(p.x * 8.0), roundi(p.y * 8.0), roundi(p.z * 8.0)))
		var away: = Vector3(p.x - at.x, 0.0, p.z - at.z)
		away = away.normalized() if away.length_squared() > 0.01 else Vector3(1, 0, 0)
		for k in clampi(int(s.x * s.y * s.z * 9.0), 4, 12):
			var dir: = (away + Vector3(rng.randf_range(-0.8, 0.8), rng.randf_range(0.1, 0.9), rng.randf_range(-0.8, 0.8))).normalized()
			var shape: int = BlockDebris.Shape.BOARD if rng.randf() < 0.7 else BlockDebris.Shape.FRAME
			var from: = p + Vector3(rng.randf_range(-0.4, 0.4) * s.x, rng.randf_range(-0.4, 0.4) * s.y, rng.randf_range(-0.4, 0.4) * s.z)
			fx.debris.throw(shape, from, dir * rng.randf_range(2.5, 7.5), BlockDebris._size_of(shape, rng) * 0.7, 6, 
				rng.randi() % 32, rng, 1.3)
		bursts += 1
