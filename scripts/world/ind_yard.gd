class_name IndYard
extends Node3D



























enum What{STACK, TANK, WAGON, FENCE, RACK, GALLERY, BUND, PROP}

const TOUGH: = {What.STACK: 7.5, What.TANK: 2.8, What.WAGON: 2.4, What.FENCE: 0.7, What.RACK: 0.9, 
	What.GALLERY: 1.3, What.BUND: 1.8, What.PROP: 1.0}
const FENCE_H: = 2.2
const FENCE_L: = 2.5
const BUND_H: = 1.0
const RACK_Y: = 4.7
const TRESTLE: = 12.0
const WAGON: = Vector3(13.2, 3.4, 3.0)
const DIRECT: = 0.35


class Thing:
	var what: = What.FENCE
	var index: = 0
	var pid: = 0
	var hp: = 1.0
	var tough: = 1.0
	var alive: = true
	var aabb: = AABB()
	var boxes: = PackedInt32Array()

	var solid_after: = false
	var at: = Vector3.ZERO
	var h: = 0.0
	var node: Node3D = null

	var bursts: = false

	var fell_dir: = Vector3.RIGHT


var arena: Node = null
var layout: IndustrialTown.Layout = null
var style: = 0
var things: Array[Thing] = []
var last_dirty: = PackedInt32Array()
var last_opened: Array = []
var things_lost: = 0
var box_count: = 0
var vertex_count: = 0


var keep_off: Array[Rect2] = []
var _rng: = RandomNumberGenerator.new()


const CELL: = 8.0
var _grid: = {}
var _ways: Array[Rect2] = []

var _feet: = {}
var _taken: Array[Rect2] = []
var _row: = {}
var _count: = {}
var _mesh: = {}


func game():
	if arena == null:
		return null
	var g = arena.get_parent()
	return g if g != null and g.has_method("rebuild_terrain_near") else null



func raise(arena_v: Node, L: IndustrialTown.Layout, style_v: int, seed_v: int) -> void :
	arena = arena_v
	layout = L
	style = style_v
	name = "IndYard"
	_rng.seed = seed_v ^ 7546
	for w in What.values():
		_row[w] = IndTiles.take_row()
		_count[w] = 0
		_mesh[w] = IndMesh.new()
	for b in L.bunds:
		_bund(b)
	for t in L.tanks:
		_tank(t)
	for s in L.silos:
		_silos(s)
	for r in L.racks:
		_rack(r)
	for r in L.rails:
		_rail(r)
	for f in L.fences:
		_fence_run(f.a, f.b)
	for s in L.stacks:
		_stack(s)
	for k in L.coolers:
		_cooler(k)
	_index_boxes()

	_door_ways()
	for y in L.yards:
		_yard(y)
	_kerbs()
	_flag_stock()
	var mat: = IndTiles.material(style)
	for w in What.values():
		var m: IndMesh = _mesh[w]
		var mesh: = m.commit()
		if mesh == null:
			continue
		vertex_count += m.vertex_count()
		var mi: = MeshInstance3D.new()
		mi.mesh = mesh
		mi.name = String(What.keys()[w]).capitalize()
		mi.material_override = mat
		mi.set_instance_shader_parameter(&"hall_row", float(_row[w]))
		add_child(mi)

	for t in things:
		if (t.what == What.FENCE and _rng.randf() < 0.14) or (t.what == What.RACK and _rng.randf() < 0.07):
			_down(t, true)
	last_dirty = PackedInt32Array()
	last_opened = []


func _thing(what: int, bx: AABB) -> Thing:
	var t: = Thing.new()
	t.what = what
	t.index = things.size()
	_count[what] = int(_count[what]) + 1
	t.pid = int(_count[what])
	t.tough = float(TOUGH[what])
	t.aabb = bx
	t.at = Vector3(bx.get_center().x, 0.0, bx.get_center().z)
	t.h = bx.size.y
	things.append(t)
	return t


func _box(bx: AABB, opts: = {}) -> int:
	var o: = {"dress": false, "fixed": true}
	o.merge(opts)
	var c: = bx.get_center()
	box_count += 1
	return arena.add_box(Vector3(c.x, bx.position.y, c.z), bx.size, null, o)


func _tile(n: String) -> Array:
	return [IndTiles.layer(n), IndTiles.size(n)]





func _yard(y: IndustrialTown.Yard) -> void :
	var r: = RandomNumberGenerator.new()
	r.seed = y.seed
	var names: Array = IndFit.laid_yard(y.kind == IndustrialTown.YardKind.SCRAP)

	if y.kind != IndustrialTown.YardKind.RAIL and maxf(y.rect.size.x, y.rect.size.y) >= 16.0 and r.randf() < 0.8:
		var big: Array = IndFit.laid_big()
		var wide: = y.rect.size.x >= y.rect.size.y
		var along: = Vector3(1, 0, 0) if wide else Vector3(0, 0, 1)
		var far: = r.randf() < 0.5
		var edge: = (y.rect.end.y if far else y.rect.position.y) if wide else (y.rect.end.x if far else y.rect.position.x)
		var out: = (Vector3(0, 0, -1) if far else Vector3(0, 0, 1)) if wide else (Vector3(-1, 0, 0) if far else Vector3(1, 0, 0))
		var len: = y.rect.size.x if wide else y.rect.size.y
		var lo: = y.rect.position.x if wide else y.rect.position.y
		var t: = lo + len * r.randf_range(0.3, 0.7)
		_against(String(big[r.randi() % big.size()]), Vector2(t, edge) if wide else Vector2(edge, t), along, out, 0.6, r)
	var cell: = Vector2(9.0, 7.5)
	var nx: = maxi(1, int(floor(y.rect.size.x / cell.x)))
	var nz: = maxi(1, int(floor(y.rect.size.y / cell.y)))
	for i in nx:
		for j in nz:
			if r.randf() > 0.6:
				continue
			var c0: = y.rect.position + Vector2(float(i) * y.rect.size.x / float(nx), float(j) * y.rect.size.y / float(nz))
			var csz: = Vector2(y.rect.size.x / float(nx), y.rect.size.y / float(nz))
			var name: = String(names[r.randi() % names.size()])
			var state: = r.state
			var probe: = IndMesh.new()
			probe.dry = true
			var spec: = IndFit.make(name, probe, 0, r)
			var turn: = r.randf() < 0.5
			var sx: = spec.size.z if turn else spec.size.x
			var sz: = spec.size.x if turn else spec.size.z
			if sx > csz.x - 2.4 or sz > csz.y - 2.4:
				turn = not turn
				sx = spec.size.z if turn else spec.size.x
				sz = spec.size.x if turn else spec.size.z
				if sx > csz.x - 2.4 or sz > csz.y - 2.4:
					continue
			var cx: = c0.x + 1.2 + sx * 0.5 + r.randf() * (csz.x - 2.4 - sx)
			var cz: = c0.y + 1.2 + sz * 0.5 + r.randf() * (csz.y - 2.4 - sz)
			_stand(name, spec, state, Vector2(cx, cz), Vector3(0, 0, 1) if turn else Vector3(1, 0, 0), r, 1.0)




func _stand(name: String, spec: IndFit.Spec, state: int, c: Vector2, x_axis: Vector3, r: RandomNumberGenerator, 
		pad: float) -> bool:
	var turn: = absf(x_axis.z) > 0.5
	var sx: = spec.size.z if turn else spec.size.x
	var sz: = spec.size.x if turn else spec.size.z
	var foot: = Rect2(c.x - sx * 0.5, c.y - sz * 0.5, sx, sz)
	if not _clear(foot, pad) or not arena.ground_free(foot, 0.4, false):
		return false
	var t: = _thing(What.PROP, AABB(Vector3(foot.position.x, 0.0, foot.position.y), Vector3(sx, spec.size.y, sz)))
	t.tough = spec.tough
	t.solid_after = spec.keeps
	t.bursts = spec.bursts
	if not spec.loose:
		t.boxes.append(_box(t.aabb))
	_taken.append(foot)
	var m: IndMesh = _mesh[What.PROP]
	m.set_xf(Transform3D(Basis(x_axis, Vector3.UP, x_axis.cross(Vector3.UP)), Vector3(c.x, 0.02, c.y)))
	r.state = state
	IndFit.make(name, m, t.pid, r)
	m.reset_xf()
	return true




func _against(name: String, anchor: Vector2, along: Vector3, out: Vector3, gap: float, r: RandomNumberGenerator) -> bool:
	var state: = r.state
	var probe: = IndMesh.new()
	probe.dry = true
	var spec: = IndFit.make(name, probe, 0, r)
	var after: = r.state
	var nose: = name == "wreck" and r.randf() < 0.4
	var depth: = spec.size.x if nose else spec.size.z
	var x_axis: = out if nose else along
	if r.randf() < 0.5:
		x_axis = - x_axis
	var ok: = _stand(name, spec, state, anchor + Vector2(out.x, out.z) * (gap + depth * 0.5), x_axis, r, 0.3)
	if not ok:
		r.state = after
	return ok



func _index_boxes() -> void :
	_grid.clear()
	var reach: = layout.radius * 1.3 + 30.0
	for b: Dictionary in arena.boxes:
		if bool(b.get("dead", false)):
			continue
		var c: Vector3 = b["center"]
		if Vector2(c.x, c.z).distance_to(layout.centre) > reach:
			continue
		var z: Vector3 = b["size"]
		var rc: = Rect2(c.x - z.x * 0.5, c.z - z.z * 0.5, z.x, z.z)
		for gx in range(int(floor(rc.position.x / CELL)), int(floor(rc.end.x / CELL)) + 1):
			for gz in range(int(floor(rc.position.y / CELL)), int(floor(rc.end.y / CELL)) + 1):
				var key: = Vector2i(gx, gz)
				if not _grid.has(key):
					_grid[key] = []
				(_grid[key] as Array).append(rc)




func _clear(foot: Rect2, pad: float) -> bool:
	var g: = foot.grow(pad)
	for k in keep_off:
		if k.intersects(g):
			return false
	for w in _ways:
		if w.intersects(g):
			return false
	for t in _taken:
		if t.intersects(g):
			return false
	for gx in range(int(floor(g.position.x / CELL)), int(floor(g.end.x / CELL)) + 1):
		for gz in range(int(floor(g.position.y / CELL)), int(floor(g.end.y / CELL)) + 1):
			var cell: Variant = _grid.get(Vector2i(gx, gz))
			if cell == null:
				continue
			for rc: Rect2 in cell:
				if rc.intersects(g):
					return false
	return true



func _wall_pt(hall: IndHall, w: int, t: float) -> Vector2:
	var p: Vector3
	match w:
		0:
			p = hall.wp(t, 0.0, 0.0)
		1:
			p = hall.wp(t, hall.wid_v, 0.0)
		2:
			p = hall.wp(0.0, t, 0.0)
		_:
			p = hall.wp(hall.len_u, t, 0.0)
	return Vector2(p.x, p.z)



const FLAG_CLEAR: = 14.5






func _flag_stock() -> void :
	if keep_off.is_empty():
		return
	var rooms: = keep_off.duplicate()

	keep_off = []
	var names: Array = IndFit.laid_yard(false) + IndFit.laid_yard(true)
	for k in rooms.size():
		var room: Rect2 = rooms[k]
		var c: = room.get_center()
		if c.distance_to(layout.centre) > layout.radius * 1.15:
			continue
		var r: = RandomNumberGenerator.new()
		r.seed = hash(Vector3i(roundi(c.x), roundi(c.y), 20902))
		var n: = r.randi_range(7, 11)
		var a0: = r.randf() * TAU
		for i in n:
			var a: = a0 + TAU * (float(i) + r.randf_range(-0.3, 0.3)) / float(n)
			var d: = r.randf_range(FLAG_CLEAR + 2.5, minf(room.size.x, room.size.y) * 0.5 + 1.0)
			var at: = c + Vector2(cos(a), sin(a)) * d
			var name: = String(names[r.randi() % names.size()])
			var state: = r.state
			var probe: = IndMesh.new()
			probe.dry = true
			var spec: = IndFit.make(name, probe, 0, r)

			var x_axis: = Vector3(1, 0, 0) if absf(cos(a)) < absf(sin(a)) else Vector3(0, 0, 1)
			var half: = maxf(spec.size.x, spec.size.z) * 0.5
			if at.distance_to(c) - half < FLAG_CLEAR:
				continue
			_stand(name, spec, state, at, x_axis, r, 1.0)
	keep_off = rooms




func _door_ways() -> void :
	_ways.clear()
	for hall: IndHall in arena.halls:
		if not is_instance_valid(hall) or not layout.halls.has(hall.plan):
			continue
		for w in 4:
			var out: Vector3 = hall.outward(w)
			var o2: = Vector2(out.x, out.z)
			for pn: Array in hall._panels[w]:
				var kind: = int(pn[2])
				if kind != IndHall.Bay.DOOR and kind != IndHall.Bay.GATE and kind != IndHall.Bay.GATE_SHUT:
					continue
				var a: = _wall_pt(hall, w, float(pn[0]) - 0.6)
				var b: = _wall_pt(hall, w, float(pn[1]) + 0.6)
				var deep: = 5.0 if kind == IndHall.Bay.DOOR else 10.0
				_ways.append(Rect2(a, Vector2.ZERO).expand(b).expand(a + o2 * deep).expand(b + o2 * deep))


func _kerbs() -> void :
	var mine: Array = []
	for hall: IndHall in arena.halls:
		if is_instance_valid(hall) and layout.halls.has(hall.plan):
			mine.append(hall)
	var names: Array = IndFit.laid_kerb()
	for hall: IndHall in mine:
		var r: = RandomNumberGenerator.new()
		r.seed = hall.plan.seed ^ 19259
		for w in 4:
			var run: float = hall.len_u if w < 2 else hall.wid_v
			var out: Vector3 = hall.outward(w)
			var along: Vector3 = hall.u_dir() if w < 2 else hall.v_dir()
			var t: = r.randf_range(1.5, 5.0)
			while t < run - 1.5:
				if r.randf() < 0.62:
					_against(String(names[r.randi() % names.size()]), _wall_pt(hall, w, t), along, out, r.randf_range(0.5, 1.3), r)
				t += r.randf_range(4.0, 9.5)







func _cooler(k: IndustrialTown.Cooler) -> void :
	var m: IndMesh = _mesh[What.TANK]
	var c: = Vector3(k.at.x, 0.0, k.at.y)
	if not arena.ground_free(Rect2(k.at - Vector2(k.r, k.r), Vector2(k.r, k.r) * 2.0), 0.5, false):
		return
	var r: = RandomNumberGenerator.new()
	r.seed = k.seed
	var conc: = _tile("conc_stain")
	var th: = _thing(What.TANK, AABB(Vector3(c.x - k.r, 0.0, c.z - k.r), Vector3(k.r * 2.0, k.h, k.r * 2.0)))
	th.tough = 80.0
	th.solid_after = true
	th.boxes = _round_boxes(c, k.r * 0.94, k.h)
	var seg: = 22
	var rings: = 10
	var legs: = 2.4
	var waist_y: = k.h * 0.76
	var waist_r: = k.r * 0.6

	var bb: = waist_y / sqrt(maxf((k.r / waist_r) * (k.r / waist_r) - 1.0, 0.01))
	var shade: = r.randf_range(0.9, 1.02)
	var y0: = 0.0
	var r0: = k.r
	for i in rings:
		var y1: = legs if i == 0 else lerpf(legs, k.h, float(i) / float(rings - 1))
		var r1: = waist_r * sqrt(1.0 + ((y1 - waist_y) / bb) * ((y1 - waist_y) / bb))

		m.shell(Vector3(c.x, y0, c.z), r0, r1, y1 - y0, seg, conc[0], IndMesh.Kind.CHAR if i == 0 else IndMesh.Kind.WALL, conc[1], 
			th.pid, IndMesh.ALWAYS, shade * (0.5 if i == 0 else 1.0 - 0.012 * float(i)))
		y0 = y1
		r0 = r1

	m.ring(c, r0, k.h, r0 - 0.45, k.h, seg, conc[0], IndMesh.Kind.WALL, conc[1], th.pid, IndMesh.ALWAYS, shade * 0.9)
	m.ring(c, r0 - 0.45, k.h - 1.2, 0.0, k.h - 1.2, seg, conc[0], IndMesh.Kind.CHAR, conc[1], th.pid, IndMesh.ALWAYS, 0.3)

	var steel: = _tile("concrete")
	for i in seg:
		if i % 2 == 1:
			continue
		var a: = TAU * (float(i) + 0.5) / float(seg)
		var foot: = c + Vector3(cos(a), 0.0, sin(a)) * (k.r + 0.05)
		var head: = c + Vector3(cos(a), 0.0, sin(a)) * (waist_r * sqrt(1.0 + ((legs - waist_y) / bb) * ((legs - waist_y) / bb)) + 0.05)
		m.beam(foot, head + Vector3.UP * legs, 0.5, 0.5, steel[0], IndMesh.Kind.WALL, steel[1], th.pid, IndMesh.ALWAYS, 0.85)






func _round_boxes(c: Vector3, r: float, h: float) -> PackedInt32Array:
	var out: = PackedInt32Array()
	var s: = r * 1.414
	out.append(_box(AABB(Vector3(c.x - s * 0.5, 0.0, c.z - s * 0.5), Vector3(s, h, s))))
	var w: = r * 0.76
	out.append(_box(AABB(Vector3(c.x - r, 0.0, c.z - w * 0.5), Vector3(r * 2.0, h, w)), {"slots": false}))
	out.append(_box(AABB(Vector3(c.x - w * 0.5, 0.0, c.z - r), Vector3(w, h, r * 2.0)), {"slots": false}))
	return out


func _tank(t: IndustrialTown.Tank) -> void :
	var m: IndMesh = _mesh[What.TANK]
	var c: = Vector3(t.at.x, 0.0, t.at.y)
	var r: = RandomNumberGenerator.new()
	r.seed = t.seed
	var seg: = 18 if t.r > 6.0 else 14
	var skins: = ["rust_white", "paint_blue", "steel_grey", "rust_white", "rust_deep"]
	var sk: = _tile(skins[r.randi() % skins.size()])
	var conc: = _tile("concrete")
	var steel: = _tile("steel_grey")
	var th: = _thing(What.TANK, AABB(Vector3(c.x - t.r, 0.0, c.z - t.r), Vector3(t.r * 2.0, t.h + 1.5, t.r * 2.0)))
	th.solid_after = true
	th.bursts = r.randf() < 0.6
	th.boxes = _round_boxes(c, t.r, t.h)
	var shade: = r.randf_range(0.88, 1.05)

	m.shell(c, t.r + 0.35, t.r + 0.35, 0.3, seg, conc[0], IndMesh.Kind.WALL, conc[1])
	m.ring(c, t.r + 0.35, 0.3, t.r, 0.3, seg, conc[0], IndMesh.Kind.WALL, conc[1])

	m.shell(c + Vector3.UP * 0.3, t.r, t.r, t.h, seg, sk[0], IndMesh.Kind.PAINT, sk[1], th.pid, IndMesh.WHOLE, shade)
	var hoop: = 2.4
	while hoop < t.h - 0.5:
		m.shell(c + Vector3.UP * (0.3 + hoop), t.r + 0.06, t.r + 0.06, 0.16, seg, steel[0], IndMesh.Kind.STEEL, steel[1], 
			th.pid, IndMesh.WHOLE, 0.7)
		hoop += 2.4
	var top: = 0.3 + t.h
	if t.dome:
		m.ring(c, t.r, top, t.r * 0.62, top + t.r * 0.2, seg, sk[0], IndMesh.Kind.PAINT, sk[1], th.pid, IndMesh.WHOLE, shade)
		m.ring(c, t.r * 0.62, top + t.r * 0.2, 0.0, top + t.r * 0.3, seg, sk[0], IndMesh.Kind.PAINT, sk[1], th.pid, 
			IndMesh.WHOLE, shade * 1.04)
	else:
		m.ring(c, t.r, top, 0.0, top + t.r * 0.09, seg, sk[0], IndMesh.Kind.PAINT, sk[1], th.pid, IndMesh.WHOLE, shade)
	var la: = r.randf() * TAU
	var ld: = Vector3(cos(la), 0.0, sin(la))
	var lt: = Vector3( - ld.z, 0.0, ld.x)
	for side: float in [-0.25, 0.25]:
		m.beam(c + ld * (t.r + 0.14) + lt * side + Vector3.UP * 0.3, c + ld * (t.r + 0.14) + lt * side + Vector3.UP * (top + 0.9), 
			0.06, 0.06, steel[0], IndMesh.Kind.STEEL, steel[1], th.pid, IndMesh.WHOLE, 0.75)

	var hs: = PackedFloat32Array()
	for k in seg:
		hs.append(t.h * r.randf_range(0.22, 0.62))
	for k in seg:
		var a0: = TAU * float(k) / float(seg)
		var a1: = TAU * float(k + 1) / float(seg)
		var p0: = c + Vector3(cos(a0), 0.0, sin(a0)) * t.r + Vector3.UP * 0.3
		var p1: = c + Vector3(cos(a1), 0.0, sin(a1)) * t.r + Vector3.UP * 0.3
		var q0: = p0 + Vector3.UP * hs[k]
		var q1: = p1 + Vector3.UP * hs[(k + 1) % seg]
		var n: = Vector3(cos((a0 + a1) * 0.5), 0.0, sin((a0 + a1) * 0.5))
		var sz: Vector2 = sk[1]
		var u0: = TAU * t.r * float(k) / float(seg) / sz.x
		var u1: = TAU * t.r * float(k + 1) / float(seg) / sz.x
		for face: float in [1.0, -1.0]:
			m.quad(p0, p1, q1, q0, n * face, (p1 - p0).normalized(), Vector3.UP, sk[0], 
				IndMesh.Kind.PAINT if face > 0.0 else IndMesh.Kind.CHAR, Vector2(u0, 0.0), Vector2(u1, 0.0), 
				Vector2(u1, - hs[(k + 1) % seg] / sz.y), Vector2(u0, - hs[k] / sz.y), th.pid, IndMesh.BROKEN, 
				shade * (0.7 if face > 0.0 else 0.5))
	m.ring(c, t.r * 0.98, 0.55, 0.0, 0.9, seg, sk[0], IndMesh.Kind.CHAR, sk[1], th.pid, IndMesh.BROKEN, 0.6)



func _bund(b: Rect2) -> void :
	var gap: = 3.0
	for side in 4:
		var a: Vector2
		var c: Vector2
		match side:
			0:
				a = b.position
				c = Vector2(b.end.x, b.position.y)
			1:
				a = Vector2(b.position.x, b.end.y)
				c = b.end
			2:
				a = b.position
				c = Vector2(b.position.x, b.end.y)
			_:
				a = Vector2(b.end.x, b.position.y)
				c = b.end
		var mid: = (a + c) * 0.5
		var d: = (c - a).normalized()
		_wall_run(a, mid - d * gap * 0.5, What.BUND, BUND_H, 0.3, 5.0)
		_wall_run(mid + d * gap * 0.5, c, What.BUND, BUND_H, 0.3, 5.0)




func _fence_run(a: Vector2, b: Vector2) -> void :
	_wall_run(a, b, What.FENCE, FENCE_H, 0.14, FENCE_L)



func _wall_run(a: Vector2, b: Vector2, what: int, h: float, th: float, piece: float) -> void :
	var len: = a.distance_to(b)
	if len < 1.0:
		return
	var m: IndMesh = _mesh[what]
	var along_x: = absf(b.x - a.x) >= absf(b.y - a.y)
	var n: = maxi(1, int(round(len / piece)))
	var conc: = _tile("conc_crack") if what == What.FENCE else _tile("conc_stain")
	var sz: Vector2 = conc[1]
	var out: = Vector3(0, 0, 1) if along_x else Vector3(1, 0, 0)
	var r: = RandomNumberGenerator.new()
	r.seed = hash(Vector3i(roundi(a.x * 10.0), roundi(a.y * 10.0), what))
	for i in n:
		var p0: = a.lerp(b, float(i) / float(n))
		var p1: = a.lerp(b, float(i + 1) / float(n))
		var lo: = Vector3(minf(p0.x, p1.x) - (0.0 if along_x else th * 0.5), 0.0, minf(p0.y, p1.y) - (th * 0.5 if along_x else 0.0))
		var hi: = Vector3(maxf(p0.x, p1.x) + (0.0 if along_x else th * 0.5), h, maxf(p0.y, p1.y) + (th * 0.5 if along_x else 0.0))

		if not arena.ground_free(Rect2(lo.x, lo.z, hi.x - lo.x, hi.z - lo.z), 0.05, false):
			continue
		var t: = _thing(what, AABB(lo, hi - lo))
		t.boxes.append(_box(t.aabb))
		var shade: = r.randf_range(0.86, 1.02)
		var f0: = Vector3(p0.x, 0.0, p0.y)
		var f1: = Vector3(p1.x, 0.0, p1.y)
		var kind: = IndMesh.Kind.FENCE if what == What.FENCE else IndMesh.Kind.WALL
		var plen: = f0.distance_to(f1)

		var tile: = Vector2(plen, h) if what == What.FENCE else sz
		m.wall(f0 + out * th * 0.5, f1 + out * th * 0.5, h, out, conc[0], kind, tile, 0.0, t.pid, IndMesh.WHOLE, shade)
		m.wall(f1 - out * th * 0.5, f0 - out * th * 0.5, h, - out, conc[0], kind, tile, 0.0, t.pid, IndMesh.WHOLE, shade * 0.9)
		m.level(Vector2(lo.x, lo.z), Vector2(hi.x, hi.z), h, conc[0], IndMesh.Kind.WALL, sz, Vector2.ZERO, t.pid, 
			IndMesh.WHOLE, shade)
		var run: = (f1 - f0).normalized()
		m.wall(f0 - out * th * 0.5, f0 + out * th * 0.5, h, - run, conc[0], IndMesh.Kind.WALL, sz, 0.0, t.pid, IndMesh.WHOLE, shade * 0.8)
		m.wall(f1 + out * th * 0.5, f1 - out * th * 0.5, h, run, conc[0], IndMesh.Kind.WALL, sz, 0.0, t.pid, IndMesh.WHOLE, shade * 0.8)
		if what == What.FENCE:

			for e: Vector3 in [f0, f1]:

				var fk: = Vector2i(roundi(e.x * 20.0), roundi(e.z * 20.0))
				if _feet.has(fk):
					continue
				_feet[fk] = true
				m.box(Vector3(e.x - 0.22, 0.0, e.z - 0.22), Vector3(e.x + 0.22, 0.32, e.z + 0.22), conc[0], IndMesh.Kind.WALL, sz, 31, 
					0, IndMesh.ALWAYS, 0.8)

			var fall: = out * (1.0 if r.randf() < 0.5 else -1.0)
			var c: = (f0 + f1) * 0.5 + fall * (h * 0.5 + 0.1)
			var hx: = (plen * 0.5) if along_x else (h * 0.5)
			var hz: = (h * 0.5) if along_x else (plen * 0.5)
			m.level(Vector2(c.x - hx, c.z - hz), Vector2(c.x + hx, c.z + hz), 0.09 + r.randf() * 0.05, conc[0], IndMesh.Kind.FENCE, 
				Vector2(hx * 2.0, hz * 2.0), Vector2( - c.x + hx, - c.z + hz), t.pid, IndMesh.BROKEN, shade * 0.85)
		else:

			for _k in maxi(2, int(plen * 1.4)):
				var q: = f0.lerp(f1, r.randf()) + out * r.randf_range(-0.7, 0.7)
				m.heap(q + Vector3.UP * 0.02, r.randf_range(0.3, 0.7), r.randf_range(0.15, 0.4), conc[0], IndMesh.Kind.RUBBLE, sz, 
					t.pid, IndMesh.BROKEN, r)





static var old_stack_head: bool = UserArgs.args.has("--oldstackhead")


func _stack(s: IndustrialTown.Stack) -> void :
	var m: IndMesh = _mesh[What.STACK]
	var c: = Vector3(s.at.x, 0.0, s.at.y)
	var r: = RandomNumberGenerator.new()
	r.seed = s.seed
	var brick: = _tile("brick")
	var steel: = _tile("steel_grey")
	var base: = 3.6
	var ph: = 3.4
	var t: = _thing(What.STACK, AABB(Vector3(c.x - base * 0.5, 0.0, c.z - base * 0.5), Vector3(base, 9.0, base)))
	t.h = s.h
	t.solid_after = true
	t.boxes.append(_box(AABB(Vector3(c.x - base * 0.5, 0.0, c.z - base * 0.5), Vector3(base, ph, base))))

	m.box(Vector3(c.x - base * 0.5, 0.0, c.z - base * 0.5), Vector3(c.x + base * 0.5, ph, c.z + base * 0.5), brick[0], 
		IndMesh.Kind.WALL, brick[1], 31, 0, IndMesh.ALWAYS, 0.86)

	var sm: = IndMesh.new()
	var r0: = 1.75
	var r1: = 1.05
	var seg: = 12
	var rings: = maxi(4, int(ceil((s.h - ph) / 3.0)))
	var ring_h: = (s.h - ph) / float(rings)
	var bands: = 4 if s.h > 34.0 else 3
	for k in rings:
		var ya: = float(k) * ring_h
		var ra: = lerpf(r0, r1, float(k) / float(rings))
		var rb: = lerpf(r0, r1, float(k + 1) / float(rings))
		var from_top: = rings - 1 - k
		var kind: = IndMesh.Kind.WALL
		if from_top < bands * 2 and from_top > 0:
			kind = IndMesh.Kind.RED if from_top % 2 == 1 else IndMesh.Kind.WHITE
		var soot: = lerpf(1.0, 0.62, pow(float(k) / float(rings), 2.0))
		sm.shell(Vector3(0.0, ya, 0.0), ra, rb, ring_h, seg, brick[0], kind, brick[1], 0, IndMesh.ALWAYS, soot)
		if k % 2 == 1:
			sm.shell(Vector3(0.0, ya, 0.0), ra + 0.05, ra + 0.05, 0.14, seg, steel[0], IndMesh.Kind.STEEL, steel[1], 0, 
				IndMesh.ALWAYS, 0.6)

	sm.shell(Vector3(0.0, s.h - ph - 0.5, 0.0), r1 + 0.16, r1 + 0.16, 0.5, seg, brick[0], IndMesh.Kind.CHAR, brick[1], 0, 
		IndMesh.ALWAYS, 0.7)





	if not old_stack_head:
		var top: = s.h - ph
		var r_out: = r1 + 0.16
		var r_in: = r1 - 0.3
		sm.ring(Vector3.ZERO, r_out, top, r_in, top - 0.03, seg, brick[0], IndMesh.Kind.CHAR, brick[1], 0, IndMesh.ALWAYS, 0.6)
		sm.ring(Vector3.ZERO, r_in, top - 0.03, r_in * 0.86, top - 4.2, seg, brick[0], IndMesh.Kind.CHAR, brick[1], 0, 
			IndMesh.ALWAYS, 0.3)
		sm.ring(Vector3.ZERO, r_in * 0.86, top - 4.2, 0.0, top - 4.2, seg, brick[0], IndMesh.Kind.CHAR, brick[1], 0, 
			IndMesh.ALWAYS, 0.07)
	var la: = r.randf() * TAU
	var ld: = Vector3(cos(la), 0.0, sin(la))
	var lt: = Vector3( - ld.z, 0.0, ld.x)
	for side: float in [-0.22, 0.22]:
		sm.beam(ld * (r0 + 0.1) + lt * side, ld * (r1 + 0.1) + lt * side + Vector3.UP * (s.h - ph), 0.05, 0.05, steel[0], 
			IndMesh.Kind.STEEL, steel[1], 0, IndMesh.ALWAYS, 0.7)
	var node: = MeshInstance3D.new()
	node.mesh = sm.commit()
	node.name = "Stack"
	node.material_override = IndTiles.material(style)
	node.set_instance_shader_parameter(&"hall_row", float(_row[What.STACK]))
	node.position = c + Vector3.UP * ph
	add_child(node)
	vertex_count += sm.vertex_count()
	t.node = node

	var hs: = PackedFloat32Array()
	for k in seg:
		hs.append(r.randf_range(1.2, 5.5))
	var sz: Vector2 = brick[1]
	for k in seg:
		var a0: = TAU * float(k) / float(seg)
		var a1: = TAU * float(k + 1) / float(seg)
		var p0: = c + Vector3(cos(a0), 0.0, sin(a0)) * r0 + Vector3.UP * ph
		var p1: = c + Vector3(cos(a1), 0.0, sin(a1)) * r0 + Vector3.UP * ph
		var q0: = p0 + Vector3.UP * hs[k]
		var q1: = p1 + Vector3.UP * hs[(k + 1) % seg]
		var n: = Vector3(cos((a0 + a1) * 0.5), 0.0, sin((a0 + a1) * 0.5))
		for face: float in [1.0, -1.0]:
			m.quad(p0, p1, q1, q0, n * face, (p1 - p0).normalized(), Vector3.UP, brick[0], 
				IndMesh.Kind.WALL if face > 0.0 else IndMesh.Kind.CHAR, Vector2(float(k) * 0.3, 0.0), Vector2(float(k + 1) * 0.3, 0.0), 
				Vector2(float(k + 1) * 0.3, - hs[(k + 1) % seg] / sz.y), Vector2(float(k) * 0.3, - hs[k] / sz.y), t.pid, 
				IndMesh.BROKEN, 0.8 if face > 0.0 else 0.5)




func fell(t: Thing, dir: Vector3, at_once: = false) -> void :
	if t.what != What.STACK or not t.alive:
		return
	t.alive = false
	t.hp = 0.0
	things_lost += 1
	var d: = Vector3(dir.x, 0.0, dir.z)
	d = d.normalized() if d.length() > 0.01 else Vector3(1, 0, 0)
	var node: = t.node
	if node == null or not is_instance_valid(node):
		_stack_down(t, d)
		return
	if at_once:
		_stack_down(t, d)
		return
	var axis: = Vector3.UP.cross(d).normalized()
	var tw: = create_tween()
	tw.tween_method(_stack_pose.bind(node, axis), 0.0, 1.0, 3.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(_stack_down.bind(t, d))


func _stack_pose(k: float, node: Node3D, axis: Vector3) -> void :
	if is_instance_valid(node):
		node.basis = Basis(axis, k * PI * 0.5)


func _stack_down(t: Thing, d: Vector3) -> void :
	if t.node != null and is_instance_valid(t.node):
		t.node.queue_free()
	t.node = null
	IndTiles.kill(int(_row[What.STACK]), t.pid)

	var brick: = _tile("brick")
	var rm: = IndMesh.new()
	var r: = RandomNumberGenerator.new()
	r.seed = hash(Vector3i(roundi(t.at.x), roundi(t.at.z), 9))
	var side: = Vector3( - d.z, 0.0, d.x)
	var n: = int(t.h * 1.5)
	for k in n:
		var along: = 2.0 + (t.h - 3.0) * float(k) / float(n) + r.randf_range(-0.6, 0.6)
		var w: = lerpf(1.7, 0.8, float(k) / float(n))
		var p: = t.at + d * along + side * r.randf_range( - w, w)
		rm.heap(p + Vector3.UP * 0.02, r.randf_range(0.5, 1.2) * (1.2 - 0.5 * float(k) / float(n)), r.randf_range(0.25, 0.8), 
			brick[0], IndMesh.Kind.RUBBLE, brick[1], 0, IndMesh.ALWAYS, r)
	var mi: = MeshInstance3D.new()
	mi.mesh = rm.commit()
	mi.name = "StackRubble"
	mi.material_override = IndTiles.material(style)
	add_child(mi)
	var g = game()
	if g != null and is_instance_valid(g) and g.has_method("spawn_dust"):
		for k in 9:
			var p: = t.at + d * (t.h * float(k) / 8.0)
			g.spawn_dust(Vector3(p.x, 0.4, p.z), Vector3(0, 0.4, 0) + side * (0.4 if k % 2 == 0 else -0.4), 5, 2.4, 3.2)
		g.on_sound(null, t.at + d * t.h * 0.5, Game.Sfx.IMPACT, true, 6.0)




func _silos(s: IndustrialTown.Silos) -> void :
	var m: IndMesh = _mesh[What.GALLERY]
	var conc: = _tile("concrete")
	var stain: = _tile("conc_stain")
	var sheet: = _tile("sheet_pale")
	var roof: = _tile("roof_felt")
	var r: = RandomNumberGenerator.new()
	r.seed = s.seed
	_box(AABB(Vector3(s.rect.position.x, 0.0, s.rect.position.y), Vector3(s.rect.size.x, s.h, s.rect.size.y)))
	for i in s.n:
		for j in 2:
			var c: Vector3
			if s.along_x:
				c = Vector3(s.rect.position.x + (float(i) + 0.5) * s.r * 2.0, 0.0, s.rect.position.y + (float(j) + 0.5) * s.r * 2.0)
			else:
				c = Vector3(s.rect.position.x + (float(j) + 0.5) * s.r * 2.0, 0.0, s.rect.position.y + (float(i) + 0.5) * s.r * 2.0)
			var t: Array = conc if (i + j) % 2 == 0 else stain
			m.shell(c, s.r - 0.02, s.r - 0.02, s.h, 14, t[0], IndMesh.Kind.WALL, t[1], 0, IndMesh.ALWAYS, r.randf_range(0.86, 1.0))
			m.ring(c, s.r - 0.02, s.h, 0.0, s.h + 0.5, 14, roof[0], IndMesh.Kind.ROOF, roof[1], 0, IndMesh.ALWAYS, 0.9)

	var c0: = s.rect.get_center()
	var hw: = 2.3
	var lo: Vector3
	var hi: Vector3
	if s.along_x:
		lo = Vector3(s.rect.position.x + 1.0, s.h + 0.3, c0.y - hw)
		hi = Vector3(s.rect.end.x - 1.0, s.h + 3.4, c0.y + hw)
	else:
		lo = Vector3(c0.x - hw, s.h + 0.3, s.rect.position.y + 1.0)
		hi = Vector3(c0.x + hw, s.h + 3.4, s.rect.end.y - 1.0)
	m.box(lo, hi, sheet[0], IndMesh.Kind.WALL, sheet[1], 15, 0, IndMesh.ALWAYS, 0.95)
	m.level(Vector2(lo.x - 0.2, lo.z - 0.2), Vector2(hi.x + 0.2, hi.z + 0.2), hi.y, roof[0], IndMesh.Kind.ROOF, roof[1])

	var tw: = s.tower
	var th: = s.h + 6.5
	_box(AABB(Vector3(tw.position.x, 0.0, tw.position.y), Vector3(tw.size.x, th, tw.size.y)))
	var panel: = _tile("conc_panel")
	m.box(Vector3(tw.position.x, 0.0, tw.position.y), Vector3(tw.end.x, th, tw.end.y), panel[0], IndMesh.Kind.WALL, panel[1], 15, 0, 
		IndMesh.ALWAYS, 0.92)
	m.level(Vector2(tw.position.x - 0.25, tw.position.y - 0.25), Vector2(tw.end.x + 0.25, tw.end.y + 0.25), th, roof[0], 
		IndMesh.Kind.ROOF, roof[1])
	var win: = _tile("window_tall")
	for k in 3:
		var y: = 4.0 + float(k) * (th - 8.0) / 2.0
		var cx: = tw.get_center().x
		m.picture(Vector3(cx - 1.4, y, tw.end.y + 0.02), Vector3(cx + 1.4, y, tw.end.y + 0.02), 2.4, Vector3(0, 0, 1), win[0], 
			IndMesh.Kind.GLASS)
		m.picture(Vector3(tw.end.x + 0.02, y, tw.get_center().y + 1.4), Vector3(tw.end.x + 0.02, y, tw.get_center().y - 1.4), 2.4, 
			Vector3(1, 0, 0), win[0], IndMesh.Kind.GLASS)

	var tc: = tw.get_center()
	var a: = Vector3(tc.x, s.h + 1.9, tc.y)
	var near: = Vector3(clampf(tc.x, lo.x, hi.x), s.h + 1.9, clampf(tc.y, lo.z, hi.z))
	if a.distance_to(near) > 1.0:
		var g: = _thing(What.GALLERY, AABB(Vector3(minf(a.x, near.x) - 1.3, s.h, minf(a.z, near.z) - 1.3), 
			Vector3(absf(a.x - near.x) + 2.6, 3.4, absf(a.z - near.z) + 2.6)))
		m.beam(a, near, 2.4, 2.6, sheet[0], IndMesh.Kind.WALL, sheet[1], g.pid, IndMesh.WHOLE, 0.9)

		var drop: = a.lerp(near, 0.7) + Vector3.DOWN * (s.h * 0.45)
		m.beam(a, drop, 2.4, 2.6, sheet[0], IndMesh.Kind.CHAR, sheet[1], g.pid, IndMesh.BROKEN, 0.7)




var _racks_laid: = 0


func _rack(rk: IndustrialTown.Rack) -> void :
	var m: IndMesh = _mesh[What.RACK]
	var steel: = _tile("steel_grey")
	var a: = Vector3(rk.a.x, 0.0, rk.a.y)
	var b: = Vector3(rk.b.x, 0.0, rk.b.y)
	var len: = a.distance_to(b)
	if len < TRESTLE:
		return
	var d: = (b - a) / len
	var side: = Vector3( - d.z, 0.0, d.x)
	var r: = RandomNumberGenerator.new()
	r.seed = rk.seed
	var n: = maxi(1, int(round(len / TRESTLE)))
	var skins: = ["rust_white", "rust_deep", "paint_blue", "steel_grey"]

	var pipes: = [[0.46, -0.72, _tile(skins[r.randi() % 4])], [0.3, 0.2, _tile(skins[r.randi() % 4])], 
		[0.2, 0.86, _tile(skins[r.randi() % 4])]]
	var stand: = PackedByteArray()


	_racks_laid += 1
	var head_y: = RACK_Y + 0.004 * float(_racks_laid % 5)
	for i in n + 1:
		var p: = a + d * (len * float(i) / float(n))

		var free: bool = arena.ground_free(Rect2(p.x - 1.6, p.z - 1.6, 3.2, 3.2), 0.0, false)
		stand.append(1 if free or i == 0 or i == n else 0)
		if stand[i] == 0:
			continue
		for sgn: float in [-1.0, 1.0]:
			var f: = p + side * 1.25 * sgn
			m.box(Vector3(f.x - 0.16, 0.0, f.z - 0.16), Vector3(f.x + 0.16, RACK_Y, f.z + 0.16), steel[0], IndMesh.Kind.STEEL, steel[1], 
				15, 0, IndMesh.ALWAYS, 0.75)
			_box(AABB(Vector3(f.x - 0.2, 0.0, f.z - 0.2), Vector3(0.4, RACK_Y, 0.4)), {"slots": false})
		m.beam(p - side * 1.5 + Vector3.UP * head_y, p + side * 1.5 + Vector3.UP * head_y, 0.3 + 0.006 * float(_racks_laid % 5), 0.36, 
			steel[0], IndMesh.Kind.STEEL, steel[1], 0, IndMesh.ALWAYS, 0.7)
		m.beam(p - side * 1.25 + Vector3.UP * 0.4, p + side * 1.25 + Vector3.UP * (RACK_Y - 0.4), 0.08, 0.08, steel[0], 
			IndMesh.Kind.STEEL, steel[1], 0, IndMesh.ALWAYS, 0.65)
	for i in n:
		var p0: = a + d * (len * float(i) / float(n))
		var p1: = a + d * (len * float(i + 1) / float(n))
		var t: = _thing(What.RACK, AABB(Vector3(minf(p0.x, p1.x) - 1.6, RACK_Y - 0.5, minf(p0.z, p1.z) - 1.6), 
			Vector3(absf(p1.x - p0.x) + 3.2, 2.0, absf(p1.z - p0.z) + 3.2)))

		var loop: = i > 0 and i < n - 1 and r.randf() < 0.17
		var hang_lo: = r.randf() < 0.5
		for pp: Array in pipes:
			var pr: = float(pp[0])
			var sk: Array = pp[2]
			var y: = RACK_Y + 0.18 + pr
			var q0: = p0 + side * float(pp[1]) + Vector3.UP * y
			var q1: = p1 + side * float(pp[1]) + Vector3.UP * y
			if loop and pr > 0.4:
				var out: = side * -2.6
				var m0: = q0.lerp(q1, 0.3)
				var m1: = q0.lerp(q1, 0.7)
				m.pipe(q0, m0, pr, 8, sk[0], IndMesh.Kind.PAINT, sk[1], t.pid, IndMesh.WHOLE)
				m.pipe(m0, m0 + out, pr, 8, sk[0], IndMesh.Kind.PAINT, sk[1], t.pid, IndMesh.WHOLE)
				m.pipe(m0 + out, m1 + out, pr, 8, sk[0], IndMesh.Kind.PAINT, sk[1], t.pid, IndMesh.WHOLE)
				m.pipe(m1 + out, m1, pr, 8, sk[0], IndMesh.Kind.PAINT, sk[1], t.pid, IndMesh.WHOLE)
				m.pipe(m1, q1, pr, 8, sk[0], IndMesh.Kind.PAINT, sk[1], t.pid, IndMesh.WHOLE)
			else:
				m.pipe(q0, q1, pr, 8, sk[0], IndMesh.Kind.PAINT, sk[1], t.pid, IndMesh.WHOLE)

			var keep: = q0 if hang_lo else q1
			var fall: = (q0.lerp(q1, r.randf_range(0.55, 0.8)) if hang_lo else q1.lerp(q0, r.randf_range(0.55, 0.8)))
			fall.y = pr + 0.05
			fall += side * r.randf_range(-0.5, 0.5)
			m.pipe(keep, fall, pr, 8, sk[0], IndMesh.Kind.CHAR if r.randf() < 0.4 else IndMesh.Kind.PAINT, sk[1], t.pid, 
				IndMesh.BROKEN, 0.8)




func _rail(rl: IndustrialTown.Rail) -> void :
	var m: IndMesh = _mesh[What.WAGON]
	var steel: = _tile("steel_grey")
	var a: = Vector3(rl.a.x, 0.0, rl.a.y)
	var b: = Vector3(rl.b.x, 0.0, rl.b.y)
	var len: = a.distance_to(b)
	if len < 6.0:
		return
	var d: = (b - a) / len
	var side: = Vector3( - d.z, 0.0, d.x)

	var hw: = 1.9
	var p0: = a - side * hw + Vector3.UP * 0.05
	var p1: = b - side * hw + Vector3.UP * 0.05
	var p2: = b + side * hw + Vector3.UP * 0.05
	var p3: = a + side * hw + Vector3.UP * 0.05
	m.quad(p0, p1, p2, p3, Vector3.UP, d, side, steel[0], IndMesh.Kind.TRACK, Vector2(0.0, 0.0), Vector2(len, 0.0), 
		Vector2(len, 1.0), Vector2(0.0, 1.0))
	for sgn: float in [-1.0, 1.0]:
		m.beam(a + side * 0.76 * sgn + Vector3.UP * 0.2, b + side * 0.76 * sgn + Vector3.UP * 0.2, 0.08, 0.16, steel[0], 
			IndMesh.Kind.STEEL, steel[1], 0, IndMesh.ALWAYS, 0.8)
	for w: Array in rl.wagons:
		var c: Vector2 = w[0]
		_wagon(Vector3(c.x, 0.0, c.y), absf(d.x) > 0.5, int(w[1]))


func _wagon(c: Vector3, along_x: bool, kind: int) -> void :
	var m: IndMesh = _mesh[What.WAGON]
	var hl: = WAGON.x * 0.5
	var hw: = WAGON.z * 0.5
	var lo: = Vector3(c.x - (hl if along_x else hw), 0.0, c.z - (hw if along_x else hl))
	var sz: = Vector3(WAGON.x if along_x else WAGON.z, WAGON.y, WAGON.z if along_x else WAGON.x)
	if not arena.ground_free(Rect2(lo.x, lo.z, sz.x, sz.z), 0.1, true):
		return
	var t: = _thing(What.WAGON, AABB(lo, sz))
	t.solid_after = true
	t.bursts = kind == 2
	t.boxes.append(_box(t.aabb))
	var r: = RandomNumberGenerator.new()
	r.seed = hash(Vector3i(roundi(c.x * 10.0), roundi(c.z * 10.0), kind))
	var basis: = Basis.IDENTITY if along_x else Basis(Vector3.UP, PI * 0.5)

	m.set_xf(Transform3D(basis, c))
	_wagon_body(m, kind, t.pid, IndMesh.WHOLE, false, r)

	var tilt: = Basis(Vector3(1, 0, 0), r.randf_range(0.05, 0.12) * (1.0 if r.randf() < 0.5 else -1.0))
	m.set_xf(Transform3D(basis * tilt, c + Vector3.DOWN * 0.18))
	_wagon_body(m, kind, t.pid, IndMesh.BROKEN, true, r)
	m.reset_xf()




func _wagon_body(m: IndMesh, kind: int, pid: int, mode: float, burnt: bool, r: RandomNumberGenerator) -> void :
	var hl: = WAGON.x * 0.5
	var hw: = WAGON.z * 0.5
	var steel: = _tile("steel_grey")
	var deep: = _tile("rust_deep")
	var skins: = [["rust_deep", "paint_blue", "rust_panels"], ["sheet_red", "rust_panels", "sheet_dark"], 
		["rust_white", "steel_grey", "plate_yellow"]]
	var sk: = _tile(String((skins[kind] as Array)[r.randi() % 3]))
	var k_body: = IndMesh.Kind.CHAR if burnt else IndMesh.Kind.PAINT
	var shade: = 0.8 if burnt else r.randf_range(0.88, 1.04)
	for e: float in [-1.0, 1.0]:
		m.box(Vector3(e * (hl - 2.4) - 1.2, 0.12, - hw + 0.35), Vector3(e * (hl - 2.4) + 1.2, 0.95, hw - 0.35), deep[0], 
			IndMesh.Kind.CHAR if burnt else IndMesh.Kind.STEEL, deep[1], 15, pid, mode, 0.5)
	m.box(Vector3( - hl + 0.15, 0.95, - hw + 0.12), Vector3(hl - 0.15, 1.22, hw - 0.12), steel[0], k_body, steel[1], 63, pid, mode, 0.7)
	match kind:
		0:

			var x0: = - hl + 0.2
			var x1: = hl - 0.2
			var z0: = - hw + 0.1
			var z1: = hw - 0.1
			var y0: = 1.22
			var y1: = 3.1
			m.box(Vector3(x0, y0, z0), Vector3(x1, y1, z1), sk[0], k_body, sk[1], 15, pid, mode, shade)

			var th: = 0.08
			var hh: = y1 - y0
			m.wall(Vector3(x0 + th, y0, z0 + th), Vector3(x1 - th, y0, z0 + th), hh, Vector3(0, 0, 1), sk[0], k_body, sk[1], 0.0, pid, mode, shade * 0.62)
			m.wall(Vector3(x1 - th, y0, z1 - th), Vector3(x0 + th, y0, z1 - th), hh, Vector3(0, 0, -1), sk[0], k_body, sk[1], 0.0, pid, mode, shade * 0.7)
			m.wall(Vector3(x0 + th, y0, z1 - th), Vector3(x0 + th, y0, z0 + th), hh, Vector3(1, 0, 0), sk[0], k_body, sk[1], 0.0, pid, mode, shade * 0.66)
			m.wall(Vector3(x1 - th, y0, z0 + th), Vector3(x1 - th, y0, z1 - th), hh, Vector3(-1, 0, 0), sk[0], k_body, sk[1], 0.0, pid, mode, shade * 0.74)
			m.level(Vector2(x0, z0), Vector2(x1, z0 + th), y1, steel[0], k_body, steel[1], Vector2.ZERO, pid, mode, 0.75)
			m.level(Vector2(x0, z1 - th), Vector2(x1, z1), y1, steel[0], k_body, steel[1], Vector2.ZERO, pid, mode, 0.75)
			m.level(Vector2(x0, z0 + th), Vector2(x0 + th, z1 - th), y1, steel[0], k_body, steel[1], Vector2.ZERO, pid, mode, 0.75)
			m.level(Vector2(x1 - th, z0 + th), Vector2(x1, z1 - th), y1, steel[0], k_body, steel[1], Vector2.ZERO, pid, mode, 0.75)
			var ribs: = 7
			for i in ribs + 1:
				var x: = lerpf( - hl + 0.3, hl - 0.3, float(i) / float(ribs))
				for s: float in [-1.0, 1.0]:
					m.box(Vector3(x - 0.07, 1.22, s * (hw - 0.1) - 0.05), Vector3(x + 0.07, 3.14, s * (hw - 0.1) + 0.05), steel[0], k_body, 
						steel[1], 31, pid, mode, 0.65)

			var cargo: = r.randi() % 4
			var bed: = _tile("conc_stain" if cargo == 3 else "rust_deep")
			var k_load: = IndMesh.Kind.CHAR if (cargo == 0 or burnt) else IndMesh.Kind.RUBBLE
			var fill: = 0.12 if cargo == 3 else r.randf_range(0.5, 0.95)
			m.level(Vector2(x0 + th, z0 + th), Vector2(x1 - th, z1 - th), y0 + fill, bed[0], k_load, bed[1], Vector2.ZERO, pid, mode, 
				0.55 if cargo == 0 else 0.8)
			if cargo != 3:
				var heaps: = 6
				for i in heaps:
					var hx: = lerpf(x0 + 1.3, x1 - 1.3, float(i) / float(heaps - 1)) + r.randf_range(-0.25, 0.25)
					m.heap(Vector3(hx, y0 + fill - 0.02, r.randf_range(-0.18, 0.18)), hw - 0.52, r.randf_range(0.55, 1.05), bed[0], k_load, 
						bed[1], pid, mode, r, 7)
		1:
			m.box(Vector3( - hl + 0.2, 1.22, - hw + 0.1), Vector3(hl - 0.2, 3.5, hw - 0.1), sk[0], k_body, sk[1], 15, pid, mode, shade)

			var k_roof: = IndMesh.Kind.CHAR if burnt else IndMesh.Kind.ROOF
			var strips: = 6
			for k in strips:
				var za: = lerpf( - hw, hw, float(k) / float(strips))
				var zb: = lerpf( - hw, hw, float(k + 1) / float(strips))
				var ya: = 3.5 + 0.4 * (1.0 - (za / hw) * (za / hw))
				var yb: = 3.5 + 0.4 * (1.0 - (zb / hw) * (zb / hw))
				if ya <= yb:
					m.slope(Vector3( - hl + 0.1, ya, za), Vector3(hl - 0.1, ya, za), Vector3(hl - 0.1, yb, zb), Vector3( - hl + 0.1, yb, zb), 
						steel[0], k_roof, steel[1], 0.0, pid, mode, 0.82)
				else:
					m.slope(Vector3(hl - 0.1, yb, zb), Vector3( - hl + 0.1, yb, zb), Vector3( - hl + 0.1, ya, za), Vector3(hl - 0.1, ya, za), 
						steel[0], k_roof, steel[1], 0.0, pid, mode, 0.82)
			for e: float in [-1.0, 1.0]:
				m.tri(Vector3(e * (hl - 0.2), 3.5, - hw + 0.1), Vector3(e * (hl - 0.2), 3.9, 0.0), Vector3(e * (hl - 0.2), 3.5, hw - 0.1), 
					Vector3(e, 0, 0), Vector3(0, 0, 1), Vector3.UP, sk[0], k_body, Vector2(0.0, 0.0), Vector2(0.4, 0.15), Vector2(0.8, 0.0), 
					pid, mode, shade * 0.9)
			for s: float in [-1.0, 1.0]:
				m.box(Vector3(-1.1, 1.3, s * (hw - 0.1) - 0.04), Vector3(1.1, 3.4, s * (hw - 0.1) + 0.04), steel[0], k_body, steel[1], 15, 
					pid, mode, 0.7)
		_:
			m.pipe(Vector3( - hl + 0.6, 2.4, 0.0), Vector3(hl - 0.6, 2.4, 0.0), 1.2, 12, sk[0], k_body, sk[1], pid, mode, shade)
			for e: float in [-1.0, 1.0]:
				m.box(Vector3(e * (hl - 0.62) - 0.05, 1.22, -1.15), Vector3(e * (hl - 0.62) + 0.05, 3.58, 1.15), sk[0], k_body, sk[1], 3, 
					pid, mode, shade * 0.9)
			m.box(Vector3(-0.5, 3.5, -0.5), Vector3(0.5, 3.95, 0.5), steel[0], k_body, steel[1], 31, pid, mode, 0.7)







func take_blast(at: Vector3, radius: float, power: float) -> Array:
	last_dirty = PackedInt32Array()
	last_opened = []
	var gone: Array = []
	if radius <= 0.0 or power <= 0.0 or layout == null:
		return gone
	if Vector2(at.x, at.z).distance_to(layout.centre) > layout.radius * 1.5 + radius:
		return gone
	for t in things:
		if not t.alive:
			continue
		var d: = (at.clamp(t.aabb.position, t.aabb.end) - at).length()
		if d >= radius:
			continue
		var dmg: = power * pow(1.0 - d / radius, 0.8) * (1.3 if d < DIRECT else 1.0)
		t.hp -= dmg / t.tough
		if t.hp > 0.0:
			if t.what != What.STACK:
				IndTiles.hurt(int(_row[t.what]), t.pid, 1.0 - t.hp)
			continue
		var dir: = Vector3(t.at.x - at.x, 0.0, t.at.z - at.z)
		if dir.length() < 0.3:
			dir = Vector3(1, 0, 0).rotated(Vector3.UP, float(t.index) * 1.7)
		dir = dir.normalized()
		gone.append([t.index, dir.x, dir.z])
		down(t.index, dir, false)
	return gone



func down(i: int, dir: = Vector3.RIGHT, at_once: = false) -> void :
	if i < 0 or i >= things.size():
		return
	var t: = things[i]
	if not t.alive:
		return
	t.fell_dir = dir
	if t.what == What.STACK:
		fell(t, dir, at_once)
		return
	_down(t, at_once)

	if t.bursts and not at_once and not Net.puppet():
		var g = game()
		if g != null and is_instance_valid(g):
			g.call_deferred(&"on_explosion", t.at + Vector3.UP * 1.5, -1, Vector3.UP, 1.5, ExplosionFX.Kind.VEHICLE)


func _down(t: Thing, _at_once: bool) -> void :
	t.alive = false
	t.hp = 0.0
	things_lost += 1
	IndTiles.kill(int(_row[t.what]), t.pid)
	if t.solid_after:
		return
	for bid in t.boxes:
		if bid < 0:
			continue
		var r: Rect2 = arena.remove_box(bid)
		if r.size.x > 0.0:
			last_dirty.append(bid)
			last_opened.append(r)



func down_ids() -> PackedInt32Array:
	var out: = PackedInt32Array()
	for t in things:
		if not t.alive:
			out.append(t.index)
	return out


func summary() -> String:
	var n: = {}
	for t in things:
		n[t.what] = int(n.get(t.what, 0)) + 1
	var parts: = PackedStringArray()
	for w in What.values():
		if n.has(w):
			parts.append("%d %s" % [int(n[w]), String(What.keys()[w]).to_lower()])
	return "%s; %d boxes, %d vertices" % [", ".join(parts), box_count, vertex_count]
