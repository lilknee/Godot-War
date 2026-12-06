class_name RoofTerrace
extends RefCounted

































const ANGLE: = 42.0
const WIDTH: = 1.9
const PLOT_CLEAR: = 0.5
const FOOT_ROOM: = 1.5

const CORNER: = 1.3



const LANDING: = WIDTH * 0.5
static var old_landing: = UserArgs.args.has("--oldlanding")

static var _avoid_windows: = false


static var things: Array = []
enum Thing{TANK_BLACK, TANK_WHITE, TANK_BLUE, STAND, DISH, AC}


static var tally: = {"laid": 0, "along": 0, "no_wing": 0, "none_fit": 0, "plot": 0, "door": 0, "ground": 0, 
	"inside": 0, "tight": 0, "wing": 0}

static var none_at: Array = []


static var laid_rects: Array[Rect2] = []


static var stair_ground: Array[Rect2] = []




static func lift_things(b: Object, dy: float) -> void :
	for th: Array in things:
		if th.size() > 2 and th[2] == b:
			var xf: Transform3D = th[0]
			th[0] = Transform3D(xf.basis, xf.origin + Vector3(0.0, dy, 0.0))


static func take_laid() -> Array[Rect2]:
	var out: = laid_rects.duplicate()
	laid_rects.clear()
	return out

const OFF_WALL: = 0.02




static func outside_stair(gen, prefer: = -1) -> bool:
	var b = gen._b
	var wi: = prefer
	if wi < 0:
		var best_area: = 0.0
		for i in b.wings.size():
			if gen._tall.has(i) or float(b.wing_h[i]) < BuildingGen.WALL_H - 0.01:
				continue
			var r: Rect2 = b.wings[i]
			if r.size.x < 6.0 or r.size.y < 5.5:
				continue
			if r.get_area() > best_area:
				best_area = r.get_area()
				wi = i
	if wi < 0:
		tally.no_wing += 1
		return false
	var r: Rect2 = b.wings[wi]
	var run: = BuildingGen.FLOOR2 / tan(deg_to_rad(ANGLE))
	var plot: Rect2 = gen.look.get("plot", Rect2())
	var faces: Array[int] = []
	if gen._front >= 0:
		faces.append(gen._front)
	for f: int in [0, 1, 2, 3]:
		if not faces.has(f):
			faces.append(f)






	for pass_i in (2 if not old_landing else 1):
		_avoid_windows = pass_i == 0 and not old_landing
		for face: int in faces:
			if _along(gen, wi, r, face, run, plot):
				_avoid_windows = false
				tally.laid += 1
				tally.along += 1
				return true
		if _square(gen, wi, r, faces, run, plot):
			_avoid_windows = false
			tally.laid += 1
			return true
	_avoid_windows = false
	tally.none_fit += 1
	none_at.append([b.rect, b.wings.duplicate()])
	return false




static func _square(gen, wi: int, r: Rect2, faces: Array[int], run: float, plot: Rect2) -> bool:
	for face: int in faces:
		var out: = _out_of(face)
		var along_x: = face <= 1
		var span_lo: = (r.position.x if along_x else r.position.y) + CORNER + WIDTH * 0.5
		var span_hi: = (r.end.x if along_x else r.end.y) - CORNER - WIDTH * 0.5
		if span_hi < span_lo:
			continue
		var line: = _wall_face(r, face)

		var tries: Array[float] = []
		var steps: = int((span_hi - span_lo) / 0.5)
		for k in steps + 1:
			var a: = span_lo + float(k) * 0.5
			var b2: = span_hi - float(k) * 0.5
			tries.append(a)
			if absf(b2 - a) > 0.01:
				tries.append(b2)
			if tries.size() > 40:
				break
		for at: float in tries:
			var head: = Vector3(at, 0.0, line) if along_x else Vector3(line, 0.0, at)
			var foot: = head + out * run
			if _fits(gen, head, foot, out, along_x, plot, wi):
				_lay(gen, wi, head, foot, out, run)
				return true
	return false



static func _wall_face(r: Rect2, face: int) -> float:
	match face:
		0: return r.position.y - BuildingGen.WALL_T * 0.5
		1: return r.end.y + BuildingGen.WALL_T * 0.5
		2: return r.position.x - BuildingGen.WALL_T * 0.5
	return r.end.x + BuildingGen.WALL_T * 0.5





static func _along(gen, wi: int, r: Rect2, face: int, run: float, plot: Rect2) -> bool:
	var out: = _out_of(face)
	var along_x: = face <= 1
	var lo: = (r.position.x if along_x else r.position.y) + CORNER
	var hi: = (r.end.x if along_x else r.end.y) - CORNER
	if hi - lo < run + 0.6:
		return false


	if not old_landing:
		lo += LANDING
		hi -= LANDING
		if hi - lo < run + 0.6:
			return false
	var line: = _wall_face(r, face) + (out.z if along_x else out.x) * (WIDTH * 0.5 + OFF_WALL)
	for up: float in [1.0, -1.0]:
		var axis: = (Vector3(up, 0.0, 0.0) if along_x else Vector3(0.0, 0.0, up))

		var h_at: = hi if up > 0.0 else lo
		for k in 3:
			var ha: = h_at - up * float(k) * 0.8
			var fa: = ha - up * run
			if fa < lo - 0.01 or fa > hi + 0.01:
				continue
			var head: = Vector3(ha, 0.0, line) if along_x else Vector3(line, 0.0, ha)
			var foot: = Vector3(fa, 0.0, line) if along_x else Vector3(line, 0.0, fa)
			if _fits_along(gen, head, foot, out, axis, plot, wi):
				_lay(gen, wi, head, foot, out, run, axis)
				return true
	return false




static func _fits_along(gen, head: Vector3, foot: Vector3, out: Vector3, axis: Vector3, plot: Rect2, wi: = -1) -> bool:
	var far: = foot - axis * FOOT_ROOM

	var top: = head + axis * (LANDING if not old_landing else 0.0)
	var lo: = Vector2(minf(top.x, far.x), minf(top.z, far.z))
	var hi: = Vector2(maxf(top.x, far.x), maxf(top.z, far.z))
	var w: = WIDTH * 0.5 + 0.2
	var along_x: = absf(axis.x) > 0.5
	var rect: = Rect2(lo - Vector2(0.0 if along_x else w, w if along_x else 0.0), 
		hi - lo + Vector2(0.0 if along_x else w * 2.0, w * 2.0 if along_x else 0.0))
	if plot.size.x > 0.0 and not plot.grow( - PLOT_CLEAR).encloses(rect):
		tally.plot += 1
		return false
	if _meets_wing(gen, rect, wi):
		return false

	var a0: = minf(far.dot(axis), top.dot(axis)) - BuildingGen.CLEAR_R
	var a1: = maxf(far.dot(axis), top.dot(axis)) + BuildingGen.CLEAR_R
	for o in gen._b.openings:
		var op: = Vector3(o.pos.x, 0.0, o.pos.z)
		var across: = absf((op - head).dot(out))
		var at: = op.dot(axis)
		if not o.is_door:

			if _avoid_windows and across < WIDTH + 0.6 and at > minf(far.dot(axis), top.dot(axis)) - BuildingGen.WINDOW_W * 0.5 - 0.3\
			and at < maxf(far.dot(axis), top.dot(axis)) + BuildingGen.WINDOW_W * 0.5 + 0.3:
				tally.window = int(tally.get("window", 0)) + 1
				return false
			continue
		if across < WIDTH + 0.6 and at > a0 and at < a1:
			tally.door += 1
			return false
	if gen._arena != null and gen._arena.has_method("ground_free"):
		if not bool(gen._arena.call("ground_free", rect.grow(-0.15), 0.1, false)):
			tally.ground += 1
			return false
	return true





static func _meets_wing(gen, rect: Rect2, wi: int) -> bool:
	var wings: Array = gen._b.wings
	for k in wings.size():
		if k != wi and (wings[k] as Rect2).grow(0.1).intersects(rect):
			tally.wing = int(tally.get("wing", 0)) + 1
			return true
	return false



static func _face_of(out: Vector3) -> int:
	if out.z < -0.5:
		return 0
	if out.z > 0.5:
		return 1
	return 2 if out.x < -0.5 else 3


static func _out_of(face: int) -> Vector3:
	match face:
		0: return Vector3(0, 0, -1)
		1: return Vector3(0, 0, 1)
		2: return Vector3(-1, 0, 0)
	return Vector3(1, 0, 0)




static func _fits(gen, head: Vector3, foot: Vector3, out: Vector3, along_x: bool, plot: Rect2, wi: = -1) -> bool:
	var far: = foot + out * FOOT_ROOM
	var lo: = Vector2(minf(head.x, far.x), minf(head.z, far.z))
	var hi: = Vector2(maxf(head.x, far.x), maxf(head.z, far.z))
	var w: = WIDTH * 0.5 + 0.2
	var rect: = Rect2(lo - Vector2(w if along_x else 0.0, 0.0 if along_x else w), 
		hi - lo + Vector2(w * 2.0 if along_x else 0.0, 0.0 if along_x else w * 2.0))
	if plot.size.x > 0.0 and not plot.grow( - PLOT_CLEAR).encloses(rect):
		tally.plot += 1
		return false
	if _meets_wing(gen, rect, wi):
		return false

	for o in gen._b.openings:
		var d: = Vector2(o.pos.x - head.x, o.pos.z - head.z)
		if not o.is_door:
			if _avoid_windows and absf(d.dot(Vector2(out.x, out.z))) < 1.5\
			and d.length() < BuildingGen.WINDOW_W * 0.5 + WIDTH * 0.5 + 0.3:
				tally.window = int(tally.get("window", 0)) + 1
				return false
			continue
		if absf(d.dot(Vector2(out.x, out.z))) < 1.5 and d.length() < BuildingGen.CLEAR_R + WIDTH * 0.5 + 0.4:
			tally.door += 1
			return false
	if gen._arena != null and gen._arena.has_method("ground_free"):
		if not bool(gen._arena.call("ground_free", rect.grow(-0.15), 0.1, false)):
			tally.ground += 1
			return false
	return true




static func _lay(gen, wi: int, head: Vector3, foot: Vector3, out: Vector3, run: float, 
		climb: = Vector3.ZERO) -> void :
	var b = gen._b

	var square: = climb == Vector3.ZERO
	var axis: = - out if square else climb
	var off: = 0.0 if square else WIDTH * 0.5 + OFF_WALL
	gen._upper_wing = wi
	b.has_upper = true
	b.upper_y = BuildingGen.FLOOR2
	b.upper_rect = b.wings[wi]
	var floor2: = BuildingGen.FLOOR2
	var pitch: = deg_to_rad(ANGLE)
	var slope: = axis * cos(pitch) + Vector3.UP * sin(pitch)
	var basis: = Basis(Vector3.UP, atan2(axis.x, axis.z)) * Basis(Vector3(1, 0, 0), - pitch)
	var extend: = 0.7
	var length: = sqrt(run * run + floor2 * floor2) + extend
	var sink: = (0.34 * 0.5) / cos(pitch)
	b.parts.append(gen._arena.add_collider(foot + axis * (run * 0.5) + Vector3(0, floor2 * 0.5 - sink, 0)
		- slope * (extend * 0.5), Vector3(WIDTH, 0.34, length), basis))


	var reach: = off + BuildingGen.WALL_T + 1.3
	var land: = head - out * (reach * 0.5)
	var along_x: = absf(axis.x) > 0.5
	var land_x: = absf(out.x) > 0.5
	b.parts.append(gen._arena.add_collider(Vector3(land.x, floor2 - 0.17, land.z), 
		Vector3(reach + 0.2, 0.34, WIDTH) if land_x else Vector3(WIDTH, 0.34, reach + 0.2)))

	var mat: Material = gen._mat_country_wall if gen._mat_country_wall != null else gen._arena.stone_material()
	var steps: = maxi(3, int(round(floor2 / BuildingGen.STAIR_RISE)))
	var tread: = run / float(steps)
	var rise: = floor2 / float(steps)
	for i in steps:
		var top: = minf(rise * float(i + 1), floor2 - 0.012)
		var at: = foot + axis * (tread * (float(i) + 0.5))

		gen._decor(Vector3(at.x, top * 0.5, at.z), 
			Vector3(tread, top, WIDTH) if along_x else Vector3(WIDTH, top, tread), mat)


	var side: = Vector3( - axis.z, 0.0, axis.x) if square else out
	gen._decor(foot + axis * (run * 0.5) + side * (WIDTH * 0.5 + 0.09) + Vector3(0, floor2 * 0.5 + 0.2, 0), 
		Vector3(0.18, 0.42, length - extend), mat, basis)








	if not square and not old_landing:
		var top_y: = floor2 - 0.012
		var pad: = head + axis * (LANDING * 0.5)
		gen._decor(Vector3(pad.x, top_y * 0.5, pad.z), 
			Vector3(LANDING, top_y, WIDTH) if along_x else Vector3(WIDTH, top_y, LANDING), mat)
		var rail_y: = top_y + 0.21
		var rs: = pad + out * (WIDTH * 0.5 + 0.09)
		gen._decor(Vector3(rs.x, rail_y, rs.z), 
			Vector3(LANDING + 0.18, 0.42, 0.18) if along_x else Vector3(0.18, 0.42, LANDING + 0.18), mat)
		var re: = head + axis * (LANDING + 0.09) + out * 0.09
		gen._decor(Vector3(re.x, rail_y, re.z), 
			Vector3(0.18, 0.42, WIDTH + 0.18) if along_x else Vector3(WIDTH + 0.18, 0.42, 0.18), mat)
		if not gen._para_flush():

			var face_line: = _wall_face(b.wings[wi], _face_of(out))
			var edge_line: = face_line - (out.x if absf(out.x) > 0.5 else out.z) * BuildingGen.WALL_T * 0.5
			var mid_line: = (face_line + edge_line) * 0.5
			var at_w: = head + axis * (LANDING * 0.5 - WIDTH * 0.25)
			var c: = Vector3(mid_line, BuildingGen.WALL_H + (floor2 - 0.006 - BuildingGen.WALL_H) * 0.5, at_w.z) if absf(out.x) > 0.5\
			else Vector3(at_w.x, BuildingGen.WALL_H + (floor2 - 0.006 - BuildingGen.WALL_H) * 0.5, mid_line)
			var thick: = absf(face_line - edge_line)
			var deep: = WIDTH * 0.5 + LANDING
			gen._decor(c, Vector3(thick, floor2 - 0.006 - BuildingGen.WALL_H, deep) if absf(out.x) > 0.5
				else Vector3(deep, floor2 - 0.006 - BuildingGen.WALL_H, thick), mat)

	b.stair_foot = Vector3(foot.x, 0.0, foot.z) - axis * 1.35
	b.stair_head = Vector3(head.x, floor2, head.z) - out * (off + BuildingGen.WALL_T + 1.6)
	b.stair_line = PackedVector3Array([b.stair_foot, Vector3(foot.x, 0.0, foot.z), Vector3(head.x, floor2, head.z), 
		b.stair_head])




	var past: = LANDING if not square and not old_landing else 0.0
	gen._arena.add_box(foot + axis * ((run + past) * 0.5 - 0.1), 
		Vector3(run + 0.2 + past, 1.0, WIDTH) if along_x else Vector3(WIDTH, 1.0, run + 0.2 + past), 
		gen._arena.stone_material(), {"phantom": true})

	var fp_lo: = foot - axis * (FOOT_ROOM + 0.2)
	var fp_hi: = head + axis * past
	var fp: = Rect2(Vector2(minf(fp_lo.x, fp_hi.x), minf(fp_lo.z, fp_hi.z)), Vector2.ZERO).expand(Vector2(maxf(fp_lo.x, fp_hi.x), 
		maxf(fp_lo.z, fp_hi.z)))
	laid_rects.append(fp.grow(WIDTH * 0.5 + 0.35))
	stair_ground.append(fp.grow(WIDTH * 0.5 + 0.35))

	var wing: Rect2 = b.wings[wi]
	gen._slab(wing, Rect2(Vector2(-1000000.0, -1000000.0), Vector2.ZERO))
	var gw: = head - out * (off + BuildingGen.WALL_T * 0.5)
	var g: = Vector2(gw.x, gw.z)
	gen._para_gap = Rect2(g - Vector2(WIDTH * 0.5 + 0.5, WIDTH * 0.5 + 0.5), Vector2(WIDTH + 1.0, WIDTH + 1.0))\
	.grow(BuildingGen.WALL_T)
	gen._parapet(wing)
	gen._para_gap = Rect2()




static func dress(gen, r: Rect2) -> void :
	var b = gen._b
	var y: = BuildingGen.FLOOR2
	var head: = Vector2(b.stair_head.x, b.stair_head.z)
	var blocked: Array[Rect2] = [Rect2(head - Vector2(2.4, 2.4), Vector2(4.8, 4.8))]

	var well: = RoofWalk.well_of(b)
	if not BuildingGen.old_roof_places and well.size != Vector2.ZERO:
		blocked.append(well)

	for gr: Rect2 in gen._para_gaps:
		blocked.append(gr.grow(2.4))
	var rng: = RandomNumberGenerator.new()
	rng.seed = int(gen._country_detail_seed) ^ 31276
	var props: = BuildingProps.new()
	props.dress_deck(gen._arena, r.grow( - BuildingGen.WALL_T - 0.3), y, rng.randi(), blocked)


	gen.deck_done(props.feet, props)

	var inner: = r.grow( - BuildingGen.WALL_T - 0.9)
	if inner.size.x < 2.0 or inner.size.y < 2.0:
		return
	var corners: = [inner.position, Vector2(inner.end.x, inner.position.y), inner.end, 
		Vector2(inner.position.x, inner.end.y)]
	var k0: = rng.randi() % 4
	var n_tanks: = 1 if rng.randf() < 0.6 else 2
	var placed: = 0
	for k in 4:
		if placed >= n_tanks:
			break
		var c: Vector2 = corners[(k0 + k) % 4]
		if c.distance_to(head) < 3.2 or _on_landing(gen, c):
			continue
		var into: = (r.get_center() - c).normalized() * 0.45
		var p: = c + into
		var kind: int = [Thing.TANK_BLACK, Thing.TANK_BLACK, Thing.TANK_WHITE, Thing.TANK_BLUE][rng.randi() % 4]
		var s: = rng.randf_range(0.85, 1.15)
		var stand: = rng.randf() < 0.55
		var base: = y + (0.62 if stand else 0.0)
		if stand:
			things.append([Transform3D(Basis.from_scale(Vector3(1.05, 0.62, 1.05) * s), Vector3(p.x, y, p.y)), 
				Thing.STAND, b])
		things.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s, s)), 
			Vector3(p.x, base, p.y)), kind, b])
		placed += 1

	var tidy: = not BuildingProps.old_roof_clutter
	if rng.randf() < (0.4 if tidy else 0.55):
		var c2: Vector2 = corners[(k0 + 2) % 4]
		var p2: = c2 + (r.get_center() - c2).normalized() * 0.4
		if p2.distance_to(head) > 2.6 and not _on_landing(gen, p2):
			things.append([Transform3D(Basis(Vector3.UP, rng.randf_range(-0.6, 0.6) + PI * 0.25), 
				Vector3(p2.x, y + 0.9, p2.y)), Thing.DISH, b])
	if rng.randf() < (0.25 if tidy else 0.4):
		var c3: Vector2 = corners[(k0 + 3) % 4]
		var p3: = c3 + (r.get_center() - c3).normalized() * 0.5
		if p3.distance_to(head) > 2.6 and not _on_landing(gen, p3):
			things.append([Transform3D(Basis(Vector3.UP, float(rng.randi_range(0, 3)) * PI * 0.5), 
				Vector3(p3.x, y, p3.y)), Thing.AC, b])



static func _on_landing(gen, p: Vector2) -> bool:
	for gr: Rect2 in gen._para_gaps:
		if gr.grow(2.4).has_point(p):
			return true
	return false




const CHUNK: = 128.0
static var _meshes: Array = []
static var _mats: Array = []





static func commit(parent: Node3D) -> void :
	if things.is_empty():
		return
	_make()
	var per: = {}
	for th: Array in things:
		var xf: Transform3D = th[0]
		var key: = Vector3i(int(th[1]), int(floor(xf.origin.x / CHUNK)), int(floor(xf.origin.z / CHUNK)))
		var list: Array = per.get(key, [])
		list.append(th)
		per[key] = list
	for key: Vector3i in per:
		var list: Array = per[key]
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _meshes[key.x]
		mm.instance_count = list.size()
		for i in list.size():
			mm.set_instance_transform(i, list[i][0])
			var b = list[i][2]
			if b != null and b is Object:

				var meta: = "roof_things" if list[i].size() < 4 else "roof_things_%d" % int(list[i][3])
				var mine: Array = b.get_meta(meta, [])



				mine.append([mm, i, list[i][0], int(key.x)])
				b.set_meta(meta, mine)
		var box: = AABB(Vector3(float(key.y) * CHUNK - 4.0, -1.0, float(key.z) * CHUNK - 4.0), 
			Vector3(CHUNK + 8.0, 40.0, CHUNK + 8.0))
		mm.custom_aabb = box
		var mi: = MultiMeshInstance3D.new()
		mi.name = "RoofThings%d_%d_%d" % [key.x, key.y, key.z]
		mi.multimesh = mm
		mi.custom_aabb = box
		mi.material_override = _mats[key.x]
		parent.add_child(mi)
	things.clear()







static func hand_back(b, parent: Node) -> Array:
	var out: Array = []
	if b == null or not (b is Object) or not is_instance_valid(b) or not b.has_meta("roof_things") or parent == null:
		return out
	for e: Array in b.get_meta("roof_things"):
		var mm: MultiMesh = e[0]
		if e.size() >= 4 and int(e[3]) >= 0 and int(e[3]) < _meshes.size():
			var mi: = MeshInstance3D.new()
			mi.name = "RoofThing"
			mi.mesh = _meshes[int(e[3])]
			mi.material_override = _mats[int(e[3])]
			mi.transform = e[2]
			parent.add_child(mi)
			out.append(mi)
		if is_instance_valid(mm) and int(e[1]) < mm.instance_count:
			mm.set_instance_transform(int(e[1]), Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(0, -50, 0)))
	b.remove_meta("roof_things")
	return out




static func cut(b, hidden: bool) -> void :
	if b == null or not (b is Object) or not is_instance_valid(b) or not b.has_meta("roof_things"):
		return
	if bool(b.get_meta("roof_things_cut", false)) == hidden:
		return
	b.set_meta("roof_things_cut", hidden)
	for e: Array in b.get_meta("roof_things"):
		var mm: MultiMesh = e[0]
		if is_instance_valid(mm) and int(e[1]) < mm.instance_count and e.size() >= 3:
			mm.set_instance_transform(int(e[1]), Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(0, -50, 0))
				if hidden else (e[2] as Transform3D))



static func fallen(b) -> void :
	_hide(b, "roof_things")

	RoofBridge.fallen(b)



static func section_down(blk, s: int) -> void :
	_hide(blk, "roof_things_%d" % s)


static func _hide(b, meta: String) -> void :
	if b == null or not (b is Object) or not is_instance_valid(b) or not b.has_meta(meta):
		return
	for e: Array in b.get_meta(meta):
		var mm: MultiMesh = e[0]
		if is_instance_valid(mm) and int(e[1]) < mm.instance_count:
			mm.set_instance_transform(int(e[1]), Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(0, -50, 0)))
	b.remove_meta(meta)


static func _make() -> void :
	if not _meshes.is_empty():
		return
	var tank: = CylinderMesh.new()
	tank.top_radius = 0.5
	tank.bottom_radius = 0.5
	tank.height = 1.25
	tank.radial_segments = 14
	tank.rings = 1
	var tank_m: = _shift(tank, 0.625)
	var stand: = BoxMesh.new()
	stand.size = Vector3(1.0, 1.0, 1.0)
	var stand_m: = _shift(stand, 0.5)
	var dish: = SphereMesh.new()
	dish.radius = 0.42
	dish.height = 0.22
	dish.radial_segments = 12
	dish.rings = 4
	var ac: = BoxMesh.new()
	ac.size = Vector3(0.85, 0.62, 0.42)
	var ac_m: = _shift(ac, 0.31)
	_meshes = [tank_m, tank_m, tank_m, stand_m, dish, ac_m]
	_mats = [_mat(Color(0.09, 0.085, 0.08), 0.55), _mat(Color(0.82, 0.81, 0.77), 0.6), 
		_mat(Color(0.2, 0.34, 0.52), 0.55), _mat(Color(0.3, 0.27, 0.24), 0.8), 
		_mat(Color(0.78, 0.77, 0.74), 0.5), _mat(Color(0.74, 0.73, 0.7), 0.7)]



static func _shift(m: PrimitiveMesh, up: float) -> ArrayMesh:
	var arr: = m.get_mesh_arrays()
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	for i in v.size():
		v[i] += Vector3(0, up, 0)
	arr[Mesh.ARRAY_VERTEX] = v
	var out: = ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return out


static func _mat(c: Color, rough: float) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m
