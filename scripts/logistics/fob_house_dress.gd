class_name FobHouseDress
extends RefCounted



















































static var on: bool = not UserArgs.args.has("--oldhousedress")

static var hide_all: bool = not UserArgs.args.has("--oldbview")


const SHEET_W: = 0.9
const WAVE: = 0.15
const WAVE_H: = 0.02
const SHEET_T: = 0.006



const VISOR_LEN: = 1.3
const VISOR_SLOPE: = 0.42
const VISOR_UP: = 0.14
const VISOR_SHARE: = 0.8

const WALL_SHARE: = 0.8

const CANOPY_OUT: = 2.4
const CANOPY_HI: = 2.35
const CANOPY_LO: = 2.02

const BIG_AREA: = 230.0
const BIG_SIDE: = 18.0


const BAY_LEN: = Vector2(2.6, 3.8)
const BAY_OUT: = 1.15
const CRATE_K: = 0.6
const DRUM_R: = 0.29
const DRUM_H: = 0.88
const NET_RIDGE: = 1.72
const NET_EAVE: = 1.25
const NET_EAVE_FRONT: = 1.42
const CAMO: = preload("res://scripts/world/camo_net.gd")

static var stores_on: bool = not UserArgs.args.has("--oldhousestores")


static var roof_net_on: bool = not UserArgs.args.has("--oldhouseroofnet")
const NET_STEP: = 0.45
const NET_COVER: = Vector2(0.62, 0.84)
const NET_HEM: = 0.42
const NET_LIFT: = 0.07
const NET_ROOF_MIN: = 1.9

static var _sheet: ArrayMesh = null
static var _drum: ArrayMesh = null
static var _drum_mat: StandardMaterial3D = null



static func big(building) -> bool:
	var r: Rect2 = building.rect
	return r.get_area() >= BIG_AREA or maxf(r.size.x, r.size.y) >= BIG_SIDE




static func mast_scale(building) -> float:
	if not on or not stores_on or building == null:
		return 1.0
	if building.get("block") != null or building.get("hall") != null:
		return 2.4
	return 1.8 if big(building) else 1.5



static func drum_mesh() -> ArrayMesh:
	if _drum != null:
		return _drum
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides: = 12

	var prof: = [[DRUM_R, 0.0], [DRUM_R, DRUM_H * 0.31], [DRUM_R + 0.012, DRUM_H * 0.33], [DRUM_R + 0.012, DRUM_H * 0.36], 
		[DRUM_R, DRUM_H * 0.38], [DRUM_R, DRUM_H * 0.62], [DRUM_R + 0.012, DRUM_H * 0.64], [DRUM_R + 0.012, DRUM_H * 0.67], 
		[DRUM_R, DRUM_H * 0.69], [DRUM_R, DRUM_H]]
	for k in prof.size() - 1:
		var r0: float = prof[k][0]
		var y0: float = prof[k][1]
		var r1: float = prof[k + 1][0]
		var y1: float = prof[k + 1][1]
		for i in sides:
			var a0: = TAU * float(i) / float(sides)
			var a1: = TAU * float(i + 1) / float(sides)
			var p00: = Vector3(cos(a0) * r0, y0, sin(a0) * r0)
			var p01: = Vector3(cos(a1) * r0, y0, sin(a1) * r0)
			var p10: = Vector3(cos(a0) * r1, y1, sin(a0) * r1)
			var p11: = Vector3(cos(a1) * r1, y1, sin(a1) * r1)
			var n0: = Vector3(cos(a0), 0.0, sin(a0))
			var n1: = Vector3(cos(a1), 0.0, sin(a1))



			for tri: Array in [[p00, n0, p01, n1, p10, n0], [p01, n1, p11, n1, p10, n0]]:
				for q in 3:
					st.set_normal(tri[q * 2 + 1])
					st.add_vertex(tri[q * 2])

	var ly: = DRUM_H - 0.02
	for i in sides:
		var a0: = TAU * float(i) / float(sides)
		var a1: = TAU * float(i + 1) / float(sides)
		st.set_normal(Vector3.UP)
		st.add_vertex(Vector3(0.0, ly, 0.0))
		st.set_normal(Vector3.UP)
		st.add_vertex(Vector3(cos(a0) * (DRUM_R - 0.012), ly, sin(a0) * (DRUM_R - 0.012)))
		st.set_normal(Vector3.UP)
		st.add_vertex(Vector3(cos(a1) * (DRUM_R - 0.012), ly, sin(a1) * (DRUM_R - 0.012)))
	_drum = st.commit()
	return _drum



static var _dark: StandardMaterial3D = null
static func _dark_mat() -> StandardMaterial3D:
	if _dark == null:
		_dark = StandardMaterial3D.new()
		_dark.albedo_color = Color(0.035, 0.032, 0.03)
		_dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return _dark


static func drum_material() -> StandardMaterial3D:
	if _drum_mat == null:
		_drum_mat = StandardMaterial3D.new()
		_drum_mat.albedo_color = Color(0.23, 0.26, 0.19)
		_drum_mat.roughness = 0.78
		_drum_mat.metallic = 0.25
	return _drum_mat



static func sheet_mesh() -> ArrayMesh:
	if _sheet != null:
		return _sheet
	var v: = PackedVector3Array()
	var nrm: = PackedVector3Array()
	var idx: = PackedInt32Array()
	var steps: = int(round(SHEET_W / WAVE)) * 4
	for face in 2:
		var base: = v.size()
		var sgn: = 1.0 if face == 0 else -1.0
		for i in steps + 1:
			var x: = - SHEET_W * 0.5 + SHEET_W * float(i) / float(steps)
			var ph: = TAU * x / WAVE
			var y: = WAVE_H * sin(ph) - (0.0 if face == 0 else SHEET_T)
			var n: = Vector3( - WAVE_H * TAU / WAVE * cos(ph), 1.0, 0.0).normalized() * sgn
			for z: float in [0.0, 1.0]:
				v.append(Vector3(x, y, z))
				nrm.append(n)
		for i in steps:
			var a: = base + i * 2

			if face == 0:
				idx.append_array([a, a + 2, a + 1, a + 1, a + 2, a + 3])
			else:
				idx.append_array([a, a + 1, a + 2, a + 1, a + 3, a + 2])
	var arrays: = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_NORMAL] = nrm
	arrays[Mesh.ARRAY_INDEX] = idx
	_sheet = ArrayMesh.new()
	_sheet.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return _sheet




static func _sheet_xf(head: Vector3, slope: Vector3, across: Vector3, length: float) -> Transform3D:
	var z: = slope.normalized()
	var x: = across.normalized()
	var y: = z.cross(x).normalized()
	if y.y < 0.0:
		x = - x
		y = z.cross(x).normalized()
	return Transform3D(Basis(x, y, z * length), head)



static func build(h: FobHouse) -> void :
	if not on or h == null or h.game == null or h.game.get("arena") == null or h._dress_node != null:
		return
	var b = h.b
	var holder: = Node3D.new()
	holder.name = "HouseFobDress"
	h.game.arena.add_child(holder)
	h._dress_node = holder
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(int(round(b.rect.position.x * 10.0)), int(round(b.rect.position.y * 10.0)))) ^ 8663
	var sheets: Array = []
	var beams: Array = []
	var bags: Array = []
	var darks: Array = []

	var roofed: Array[Vector2] = []
	for m: Dictionary in h.mouths:
		var n2: Vector2 = m.n
		var t2: Vector2 = m.t
		var at2: Vector2 = m.at
		roofed.append(at2)
		var n: = Vector3(n2.x, 0.0, n2.y)
		var t: = Vector3(t2.x, 0.0, t2.y)
		var foot: = Vector3(at2.x, 0.0, at2.y)
		var out: = minf(CANOPY_OUT, float(m.reach) + 0.2)
		var half: = FobHouse.EXIT_W * 0.5 + 0.34
		var hi: = CANOPY_HI + rng.randf_range(-0.05, 0.05)
		var lo: = CANOPY_LO + rng.randf_range(-0.06, 0.04)
		var slope: = (n * out + Vector3.UP * (lo - hi)).normalized()
		var run: = Vector2(out, hi - lo).length() + 0.28

		var count: = int(ceil((half * 2.0 + 0.1) / (SHEET_W - 0.07)))
		for i in count:
			var off: = (float(i) - float(count - 1) * 0.5) * (SHEET_W - 0.07)
			var head: = foot + n * 0.04 + t * off + Vector3.UP * (hi + 0.03 + 0.012 * float(i % 2))
			var sl: = slope.rotated(Vector3.UP, rng.randf_range(-0.035, 0.035))
			sheets.append(_sheet_xf(head, sl, t, run + rng.randf_range(-0.12, 0.1)))



		if FobHouse.mouths_fix:
			var door_h: = 1.02 + rng.randf_range(-0.03, 0.03)
			var jw: = FobHouse.EXIT_W * 0.5 + 0.05


			for sg: float in [-1.0, 1.0]:
				beams.append([foot + n * (0.07 + (0.003 if sg > 0.0 else 0.0)) + t * (sg * jw)
					+ Vector3.UP * ((door_h - FobHouse.DEPTH) * 0.5 - 0.002), 
					Vector3(0.12, door_h + FobHouse.DEPTH - 0.004, 0.12), _yaw_of(t)])
			beams.append([foot + n * 0.089 + Vector3.UP * (door_h + 0.071), Vector3(jw * 2.0 + 0.3, 0.13, 0.14), _yaw_of(t)])
			darks.append(Transform3D(_yaw_of(t).scaled_local(Vector3(jw * 2.0 - 0.1, door_h - 0.006, 0.02)), 
				foot + n * 0.025 + Vector3.UP * (door_h * 0.5)))

		beams.append([foot + n * 0.05 + Vector3.UP * hi, Vector3(half * 2.0 + 0.2, 0.09, 0.07), _yaw_of(t)])
		beams.append([foot + n * out + Vector3.UP * (lo - 0.03), Vector3(half * 2.0 + 0.3, 0.09, 0.09), _yaw_of(t)])
		for sg: float in [-1.0, 1.0]:
			var post: = foot + n * out + t * (sg * half)
			beams.append([post + Vector3.UP * ((lo - 0.07) * 0.5), Vector3(0.1, lo - 0.07, 0.1), Basis.IDENTITY])

			var base: = post + t * (sg * 0.44)
			for k in 2:
				var bp: = base + n * ((float(k) - 0.5) * 0.58) + Vector3.UP * -0.004
				bags.append([rng.randi() % TrenchBags.SHAPES, TrenchBags.at(bp, n.rotated(Vector3.UP, 
					rng.randf_range(-0.12, 0.12)), rng.randf_range(0.95, 1.05), rng.randf_range(-0.05, 0.05))])
			bags.append([rng.randi() % TrenchBags.SHAPES, TrenchBags.at(base + Vector3.UP * 0.168, 
				n.rotated(Vector3.UP, rng.randf_range(-0.35, 0.35)), rng.randf_range(0.95, 1.03), rng.randf_range(-0.05, 0.05))])

		var sheet_up: = slope.cross(t).normalized()
		if sheet_up.y < 0.0:
			sheet_up = - sheet_up
		for k in 2:
			var along: = rng.randf_range(0.25, 0.75) * out
			var on_at: = foot + n * along + t * rng.randf_range( - half * 0.6, half * 0.6)\
			+ Vector3.UP * (hi + (lo - hi) * along / out + 0.05)
			var bx: = t.rotated(sheet_up, rng.randf_range(-0.5, 0.5)).normalized()
			var bz: = bx.cross(sheet_up).normalized()
			bags.append([rng.randi() % TrenchBags.SHAPES, Transform3D(Basis(bx, sheet_up, bz).scaled(
				Vector3.ONE * rng.randf_range(0.92, 1.0)), on_at)])

	if b.get("block") == null and b.get("hall") == null:
		for w in b.windows:
			if w.pos.y > 0.5 or rng.randf() > VISOR_SHARE:
				continue
			var n: Vector3 = w.normal
			n.y = 0.0
			if n.length_squared() < 0.5:
				continue
			n = n.normalized()
			var t: = Vector3(n.z, 0.0, - n.x)
			var face: Vector3 = w.pos + n * (BuildingGen.WALL_T * 0.5 + 0.03)
			var under: = false
			for q: Vector2 in roofed:
				if q.distance_to(Vector2(face.x, face.z)) < FobHouse.EXIT_W * 0.5 + BuildingGen.WINDOW_W * 0.5 + 0.5:
					under = true

			var ahead: = face + n * 0.7
			if under or _built_at(h, ahead):
				continue
			var top: = BuildingGen.SILL_H + BuildingGen.WINDOW_H + VISOR_UP
			var slope: = (n * cos(VISOR_SLOPE) - Vector3.UP * sin(VISOR_SLOPE)).normalized()
			for i in 2:
				var off: = (float(i) - 0.5) * (SHEET_W - 0.08)
				var head: = face + t * (off + rng.randf_range(-0.03, 0.03)) + Vector3.UP * (top + rng.randf_range(-0.03, 0.03)
					+ 0.012 * float(i))
				var sl: = slope.rotated(t, rng.randf_range(-0.09, 0.09)).rotated(Vector3.UP, rng.randf_range(-0.04, 0.04))
				sheets.append(_sheet_xf(head, sl, t, VISOR_LEN + rng.randf_range(-0.08, 0.1)))

			var reach: = VISOR_LEN * cos(VISOR_SLOPE) - 0.06
			var drop: = VISOR_LEN * sin(VISOR_SLOPE)
			for sg: float in [-1.0, 1.0]:
				var a: = face + t * (sg * (SHEET_W - 0.14)) + Vector3.UP * (top - drop - 0.05)
				var mid: = a + n * (reach * 0.5)
				beams.append([mid, Vector3(0.045, 0.045, reach), _yaw_of(t)])

	if b.get("block") == null and b.get("hall") == null:
		for seg: Array in h._outside_runs():
			var a2: Vector2 = seg[0]
			var e2: Vector2 = seg[1]
			var n2: Vector2 = seg[2]
			var len: = a2.distance_to(e2)
			if len < SHEET_W + 0.1:
				continue
			var dir2: = (e2 - a2) / len
			var n: = Vector3(n2.x, 0.0, n2.y)
			var t: = Vector3(dir2.x, 0.0, dir2.y)

			var shut: Array = []
			for w in b.windows:
				var d: Vector2 = Vector2(w.pos.x, w.pos.z) - a2
				if w.pos.y < 0.5 and absf(d.dot(n2)) < BuildingGen.WALL_T + 0.2:
					shut.append([d.dot(dir2) - BuildingGen.WINDOW_W * 0.5 - 0.08, d.dot(dir2) + BuildingGen.WINDOW_W * 0.5 + 0.08])
			for q: Vector2 in roofed:
				var d: = q - a2
				if absf(d.dot(n2)) < 1.0:
					shut.append([d.dot(dir2) - FobHouse.EXIT_W * 0.5 - 0.6, d.dot(dir2) + FobHouse.EXIT_W * 0.5 + 0.6])
			shut.sort_custom( func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
			var open: Array = []
			var s0: = 0.04
			for c: Array in shut:
				if float(c[0]) - s0 >= SHEET_W:
					open.append([s0, float(c[0])])
				s0 = maxf(s0, float(c[1]))
			if len - 0.04 - s0 >= SHEET_W:
				open.append([s0, len - 0.04])
			for o: Array in open:
				var room: float = float(o[1]) - float(o[0])
				var count: = int(floor(room / (SHEET_W - 0.06)))
				var pitch: = SHEET_W - 0.06
				var start: float = float(o[0]) + (room - pitch * float(count - 1)) * 0.5
				for i in count:

					if rng.randf() > WALL_SHARE:
						continue
					var at2: = a2 + dir2 * (start + pitch * float(i))
					var tall: = rng.randf_range(1.2, 1.85)
					var foot: = Vector3(at2.x, FobHouse.BAG_COURSES * TrenchBags.HEIGHT - 0.1 + rng.randf_range(-0.05, 0.06), at2.y)\
					+ n * (0.05 + rng.randf_range(0.0, 0.03))

					var up: = (Vector3.UP - n * rng.randf_range(0.01, 0.035)).normalized().rotated(n, rng.randf_range(-0.03, 0.03))
					sheets.append(_sheet_xf(foot, up, t, tall))


	var crates: Array = []
	var drums: Array = []
	var bays_laid: = 0
	if stores_on:
		for bay: Dictionary in _store_bays(h, roofed, rng):
			_lay_stores(h, holder, bay, rng, bags, crates, drums)
			bays_laid += 1
	if not darks.is_empty():
		holder.add_child(_multi(Arena.unit_box(), darks, _dark_mat(), false))
	if not crates.is_empty():
		holder.add_child(_multi(CargoChute.crate_mesh(), crates, CargoChute.crate_material(), true))
	if not drums.is_empty():
		holder.add_child(_multi(drum_mesh(), drums, drum_material(), true))

	if roof_net_on and stores_on and b.get("block") == null and b.get("hall") == null:
		var prof_n: bool = h.game.has_method("_prof_begin")
		var tn: int = h.game._prof_begin() if prof_n else 0
		_roof_net(h, rng)
		if prof_n:
			h.game._prof_end(&"hf_roofnet", tn)



	var cleared: = _clear_banks(h) if stores_on else 0
	print("[housefob] dressed: %d sheets, %d timbers, %d bags, %d stores bay(s) (%d crates, %d drums), mast x%.1f, %d drifts off its walls" % [
		sheets.size(), beams.size(), bags.size(), bays_laid, crates.size(), drums.size(), mast_scale(b), cleared])

	if not sheets.is_empty():
		holder.add_child(_multi(sheet_mesh(), sheets, StructureMat.mat("iron"), true))
	if not beams.is_empty():
		var xs: Array = []
		for e: Array in beams:
			xs.append(Transform3D((e[2] as Basis).scaled_local(e[1]), e[0]))
		holder.add_child(_multi(Arena.unit_box(), xs, StructureMat.mat("beam"), true))
	for mmi in TrenchBags.lay(holder, bags, "DressBags"):
		pass
	sheets_laid += sheets.size()



static var sheets_laid: = 0





static func _store_bays(h: FobHouse, roofed: Array[Vector2], rng: RandomNumberGenerator) -> Array:
	var b = h.b
	var blocky: bool = b.get("block") != null or b.get("hall") != null
	var want: = 3 if blocky else (2 if big(b) else 1)
	var masts: Array = h._corner_spots()
	var cands: Array = []
	for seg: Array in h._outside_runs():
		var a2: Vector2 = seg[0]
		var e2: Vector2 = seg[1]
		var n2: Vector2 = seg[2]
		var len: = a2.distance_to(e2)
		if len < BAY_LEN.x + 0.6:
			continue
		var dir2: = (e2 - a2) / len
		for o: Array in _blind_stretches(h, a2, dir2, n2, len, roofed, not blocky):
			var room: float = float(o[1]) - float(o[0])
			if room < BAY_LEN.x + 0.3:
				continue
			var bl: = clampf(room - 0.3, BAY_LEN.x, BAY_LEN.y)
			var start: float = float(o[0]) + (room - bl) * 0.5
			var at: = a2 + dir2 * start
			if not _bay_clear(h, at, dir2, n2, bl, masts):
				continue

			cands.append({"a": at, "dir": dir2, "n": n2, "len": bl, "score": (n2.x + n2.y) * 4.0 + bl + rng.randf() * 0.5})
	cands.sort_custom( func(x: Dictionary, y: Dictionary) -> bool: return float(x.score) > float(y.score))
	var out: Array = []
	for c: Dictionary in cands:
		if out.size() >= want:
			break

		var same: = false
		for o: Dictionary in out:
			if (o.n as Vector2).is_equal_approx(c.n) and absf(((o.a as Vector2) - (c.a as Vector2)).dot(c.n)) < 0.5:
				same = true
		if not same:
			out.append(c)



	var seen: = false
	for o: Dictionary in out:
		if (o.n as Vector2).x + (o.n as Vector2).y > 0.5:
			seen = true
	if not seen:
		var best: Dictionary = {}
		for seg: Array in h._outside_runs():
			var a2: Vector2 = seg[0]
			var e2: Vector2 = seg[1]
			var n2: Vector2 = seg[2]
			var len: = a2.distance_to(e2)
			if n2.x + n2.y < 0.5 or len < BAY_LEN.x + 0.6:
				continue
			var dir2: = (e2 - a2) / len
			for o: Array in _blind_stretches(h, a2, dir2, n2, len, roofed, false):
				var room: float = float(o[1]) - float(o[0])
				if room < BAY_LEN.x + 0.3:
					continue
				var bl: = clampf(room - 0.3, BAY_LEN.x, BAY_LEN.y)
				var at: = a2 + dir2 * (float(o[0]) + (room - bl) * 0.5)
				if _bay_clear(h, at, dir2, n2, bl, masts) and (best.is_empty() or bl > float(best.len)):
					best = {"a": at, "dir": dir2, "n": n2, "len": bl, "open": true}
		if not best.is_empty():
			out.append(best)
	return out




static func _blind_stretches(h: FobHouse, a2: Vector2, dir2: Vector2, n2: Vector2, len: float, roofed: Array[Vector2], 
		windows: bool) -> Array:
	var shut: Array = []
	if windows:
		for w in h.b.windows:
			var d: Vector2 = Vector2(w.pos.x, w.pos.z) - a2
			if w.pos.y < 0.5 and absf(d.dot(n2)) < BuildingGen.WALL_T + 0.2:
				shut.append([d.dot(dir2) - BuildingGen.WINDOW_W * 0.5 - 0.12, d.dot(dir2) + BuildingGen.WINDOW_W * 0.5 + 0.12])
	for q: Vector2 in roofed:
		var d: = q - a2
		if absf(d.dot(n2)) < 1.0:
			shut.append([d.dot(dir2) - FobHouse.EXIT_W * 0.5 - 1.6, d.dot(dir2) + FobHouse.EXIT_W * 0.5 + 1.6])
	shut.sort_custom( func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
	var open: Array = []
	var s0: = 0.3
	for c: Array in shut:
		if float(c[0]) > s0:
			open.append([s0, float(c[0])])
		s0 = maxf(s0, float(c[1]))
	if len - 0.3 > s0:
		open.append([s0, len - 0.3])
	return open



static func _bay_clear(h: FobHouse, at: Vector2, dir2: Vector2, n2: Vector2, bl: float, masts: Array) -> bool:
	for ku in 4:
		var u: = bl * float(ku) / 3.0
		for out: float in [0.7, 1.4, 2.5]:
			if not h._mast_ok(at + dir2 * u + n2 * out):
				return false
		var on_wall: = at + dir2 * u
		for d in h.b.doors:
			if Vector2(d.pos.x, d.pos.z).distance_to(on_wall) < 2.3:
				return false
		for mp: Vector3 in masts:
			if Vector2(mp.x, mp.z).distance_to(on_wall + n2 * 0.6) < 1.7:
				return false
		if h.stand != Vector3.INF and Vector2(h.stand.x, h.stand.z).distance_to(on_wall + n2 * 0.6) < 3.4:
			return false
	return true




static func _lay_stores(h: FobHouse, holder: Node3D, bay: Dictionary, rng: RandomNumberGenerator, bags: Array, crates: Array, 
		drums: Array) -> void :
	var a2: Vector2 = bay.a
	var dir2: Vector2 = bay.dir
	var n2: Vector2 = bay.n
	var bl: float = bay.len
	var o: = Vector3(a2.x, 0.0, a2.y)
	var t: = Vector3(dir2.x, 0.0, dir2.y)
	var n: = Vector3(n2.x, 0.0, n2.y)
	var yaw: = atan2( - dir2.y, dir2.x)
	var cw: = CargoChute.CRATE_W * CRATE_K
	var cd: = CargoChute.CRATE_D * CRATE_K
	var ch: = CargoChute.CRATE_TOP * CRATE_K

	var flip: = rng.randf() < 0.5
	var u0: = 0.28 + cw * 0.5
	var crate_at: = func(u: float, out: float, y: float, turn: float) -> void :
		var uu: = (bl - u) if flip else u
		crates.append(Transform3D(Basis(Vector3.UP, yaw + turn).scaled(Vector3.ONE * CRATE_K), o + t * uu + n * out + Vector3.UP * y))
	var open: bool = bool(bay.get("open", false))
	crate_at.call(u0, 0.1 + cd * 0.5, 0.0, rng.randf_range(-0.05, 0.05))

	crate_at.call(u0 + cw + 0.19, 0.1 + cd * 0.5 + rng.randf_range(0.0, 0.05), 0.004, rng.randf_range(-0.06, 0.06))
	if not open and h.b.get("block") == null and h.b.get("hall") == null:
		crate_at.call(u0 + cw * 0.5 + 0.09, 0.12 + cd * 0.5, ch + 0.004, rng.randf_range(-0.16, 0.16))

	var dn: = 3 if bl > 3.1 else 2
	for k in dn:
		var u: = bl - 0.3 - DRUM_R - float(k % 2) * (DRUM_R * 2.0 + 0.05)
		var out: = 0.1 + DRUM_R + (0.0 if k < 2 else DRUM_R * 1.9)
		if k == 2:
			u = bl - 0.3 - DRUM_R * 2.0
		var uu: = (bl - u) if flip else u
		drums.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU), o + t * uu + n * out))

	var kerb: = BAY_OUT - TrenchBags.WIDTH * 0.5 - 0.04
	for course in 2:
		var u: = 0.12 + (TrenchBags.LEN * 0.5) * float(course)
		while u + TrenchBags.LEN <= bl - 0.1:
			if course == 1 and rng.randf() < 0.3:
				u += TrenchBags.LEN * rng.randf_range(0.98, 1.06)
				continue
			var bp: = o + t * (u + TrenchBags.LEN * 0.5) + n * (kerb + rng.randf_range(-0.02, 0.03)) + Vector3.UP * (float(course) * (TrenchBags.HEIGHT - 0.005))
			bags.append([rng.randi() % TrenchBags.SHAPES, TrenchBags.at(bp, t.rotated(Vector3.UP, rng.randf_range(-0.07, 0.07)), 
				rng.randf_range(0.95, 1.05), rng.randf_range(-0.04, 0.04))])
			u += TrenchBags.LEN * rng.randf_range(0.98, 1.06)


	var way: = n.cross(Vector3.UP).normalized()
	var spine: = PackedVector3Array()
	var hw: = PackedFloat32Array()
	var mid: = o + t * (bl * 0.5) + n * (BAY_OUT * 0.5 + 0.06)
	var run: = bl + 0.5
	var steps: = maxi(int(ceil(run / CAMO.ROW)), 2)
	for i in steps + 1:
		spine.append(mid + way * (run * (float(i) / float(steps) - 0.5)))
		hw.append(BAY_OUT * 0.5 + 0.02)
	var net_mesh: ArrayMesh = null
	if not open:
		net_mesh = CAMO.sheet(spine, hw, {"ridge": NET_RIDGE + rng.randf_range(-0.06, 0.06), "eave": NET_EAVE, 
			"eave_front": NET_EAVE_FRONT, "front": 1.0, "peg_out": 0.1, "sections": PackedFloat32Array([0.0, run * 0.5, run]), 
			"seed": rng.randi(), "extras": 0.7})
	if net_mesh != null and net_mesh.get_surface_count() > 0:
		net_mesh.surface_set_material(0, CAMO.material(CAMO.style_now(h.game), Game.faction_of(h.team)))
		var mi: = MeshInstance3D.new()
		mi.name = "StoresNet"
		mi.mesh = net_mesh
		mi.custom_aabb = net_mesh.get_aabb().grow(CAMO.AABB_GROW)
		mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		holder.add_child(mi)

	var c2: = a2 + dir2 * (bl * 0.5) + n2 * (BAY_OUT * 0.5)
	var size: = Vector3(absf(dir2.x) * bl + absf(n2.x) * BAY_OUT, float(FobHouse.BAG_COURSES) * TrenchBags.HEIGHT, 
		absf(dir2.y) * bl + absf(n2.y) * BAY_OUT)
	var id: int = h.game.arena.add_box(Vector3(c2.x, 0.0, c2.y), size, TrenchBags.material(), {
		"dress": false, "walk": true, "slots": false, "fixed": false, "frail": true, "rammable": true, "draw": false})
	if id >= 0:
		h._store_boxes.append(id)






static func _roof_net(h: FobHouse, rng: RandomNumberGenerator) -> void :
	var b = h.b
	if h.game == null or h._roof_net != null or (b.roof == null and b.roof_sections.is_empty()):
		return
	var space: PhysicsDirectSpaceState3D = h.game.get_world_3d().direct_space_state
	if space == null:
		return
	var w: Rect2 = h.wing if h.wing.size.x > 1.0 else (b.rect as Rect2)
	var long_x: = w.size.x >= w.size.y
	var length: float = w.size.x if long_x else w.size.y
	var across: float = (w.size.y if long_x else w.size.x) + 1.3
	var cover: = length * rng.randf_range(NET_COVER.x, NET_COVER.y)
	var from_low: = rng.randf() < 0.5
	var a0: = ( - length * 0.5 - 0.4) if from_low else (length * 0.5 + 0.4 - cover)
	var nu: = maxi(int(ceil(cover / NET_STEP)), 4)
	var nv: = maxi(int(ceil(across / NET_STEP)), 4)
	var c: = w.get_center()
	var ys: = PackedFloat32Array()
	ys.resize((nu + 1) * (nv + 1))
	var pts: = PackedVector3Array()
	pts.resize((nu + 1) * (nv + 1))
	var hits: = 0
	for j in nv + 1:
		for i in nu + 1:
			var u: = a0 + cover * float(i) / float(nu)
			var v: = - across * 0.5 + across * float(j) / float(nv)
			var x: = c.x + (u if long_x else v)
			var z: = c.y + (v if long_x else u)

			var q: = PhysicsRayQueryParameters3D.create(Vector3(x, 40.0, z), Vector3(x, NET_ROOF_MIN, z), 
				Soldier.LAYER_WORLD | Soldier.LAYER_ROOF)
			var hit: = space.intersect_ray(q)
			var y: = NAN
			if not hit.is_empty():
				y = (hit.position as Vector3).y + NET_LIFT + rng.randf_range(-0.012, 0.02)
				hits += 1
			ys[j * (nu + 1) + i] = y
			pts[j * (nu + 1) + i] = Vector3(x, y, z)
	if hits < (nu + 1) * (nv + 1) / 3:
		print("[housefob] no net over the roof: %d of %d rays found it" % [hits, (nu + 1) * (nv + 1)])
		return

	var hem: = PackedByteArray()
	hem.resize(ys.size())
	hem.fill(0)
	for j in nv + 1:
		for i in nu + 1:
			var k: = j * (nu + 1) + i
			if not is_nan(ys[k]):
				continue
			var best: = NAN
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var ii: = i + d.x
				var jj: = j + d.y
				if ii < 0 or jj < 0 or ii > nu or jj > nv:
					continue
				var kk: = jj * (nu + 1) + ii
				if hem[kk] == 0 and not is_nan(ys[kk]) and (is_nan(best) or ys[kk] < best):
					best = ys[kk]
			if not is_nan(best):
				hem[k] = 1
				pts[k].y = best - NET_HEM * rng.randf_range(0.55, 1.15)
	for k in ys.size():
		if hem[k] == 1:
			ys[k] = pts[k].y
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lot: = rng.randf()
	var quads: = 0
	for j in nv:
		for i in nu:
			var k00: = j * (nu + 1) + i
			var k10: = k00 + 1
			var k01: = k00 + nu + 1
			var k11: = k01 + 1
			if is_nan(ys[k00]) or is_nan(ys[k10]) or is_nan(ys[k01]) or is_nan(ys[k11]):
				continue

			var lo: = minf(minf(ys[k00], ys[k10]), minf(ys[k01], ys[k11]))
			var hi: = maxf(maxf(ys[k00], ys[k10]), maxf(ys[k01], ys[k11]))
			if hi - lo > 1.6:
				continue
			quads += 1
			var ks: = [k00, k10, k11, k00, k11, k01]
			var nrm: = (pts[k10] - pts[k00]).cross(pts[k01] - pts[k00]).normalized()
			if nrm.y < 0.0:
				nrm = - nrm

			var ccw: = (pts[k10] - pts[k00]).cross(pts[k11] - pts[k00]).y > 0.0
			if ccw:
				ks = [k00, k11, k10, k00, k01, k11]
			for kq: int in ks:
				st.set_normal(nrm)
				st.set_color(Color(0.62 if hem[kq] == 1 else 0.22, CAMO.PART_CLOTH, lot, 0.0))
				st.set_uv(Vector2(pts[kq].x, pts[kq].z))
				st.add_vertex(pts[kq])
	if quads < 12:
		return
	var mesh: = st.commit()
	var mi: = MeshInstance3D.new()
	mi.name = "HouseFobRoofNet"
	mi.mesh = mesh
	mi.material_override = (CAMO.material(CAMO.style_now(h.game), Game.faction_of(h.team)) as ShaderMaterial).duplicate()
	mi.set_meta(&"ghost_shaders", [CAMO.SHADER, CAMO.GHOST_SHADER])
	mi.custom_aabb = mesh.get_aabb().grow(CAMO.AABB_GROW)
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	h.game.arena.add_child(mi)
	b.roof_parts.append(mi)
	h._roof_net = mi
	h._roof_sections0 = b.roof_sections.size()
	print("[housefob] a net over the roof: %d cells of cloth off %d rays, the roof in %d pieces" % [quads, hits, h._roof_sections0])




static func watch(h: FobHouse) -> void :
	if h._roof_net == null:
		return
	if not is_instance_valid(h._roof_net) or h.b == null or h.b.fallen or h.b.roof_sections.size() < h._roof_sections0:
		_drop_roof_net(h)


static func _drop_roof_net(h: FobHouse) -> void :
	if h._roof_net != null and is_instance_valid(h._roof_net):
		if h.b != null:
			h.b.roof_parts.erase(h._roof_net)
		h._roof_net.queue_free()
	h._roof_net = null



static func _clear_banks(h: FobHouse) -> int:
	if h.game == null or h.game.get("arena") == null or not h._banks_cleared.is_empty():
		return 0
	var skin = h.game.arena.get("skin")
	if skin == null or not (skin is Node):
		return 0
	var r: Rect2 = (h.b.rect as Rect2).grow(1.3)
	for ch in (skin as Node).get_children():
		if not (ch is MultiMeshInstance3D) or not String(ch.name).begins_with("Banks"):
			continue
		var mmi: = ch as MultiMeshInstance3D
		var bb: = mmi.custom_aabb
		if bb.size.x > 0.0 and not Rect2(bb.position.x, bb.position.z, bb.size.x, bb.size.z).intersects(r):
			continue
		var mm: = mmi.multimesh
		if mm == null:
			continue
		for i in mm.instance_count:
			var xf: = mm.get_instance_transform(i)
			var o: Vector3 = mmi.global_transform * xf.origin
			if r.has_point(Vector2(o.x, o.z)) and xf.basis.x.length_squared() > 1e-08:
				h._banks_cleared.append([mm, i, xf])
				mm.set_instance_transform(i, Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), xf.origin))


	if (skin as Node).has_method("drift_hide") and int(skin.drift_hide(r, true)) > 0:
		h._banks_cleared.append([null, -1, r])
	return h._banks_cleared.size()



static func _drift_back(h: FobHouse, r: Rect2) -> void :
	if h.game == null or h.game.get("arena") == null:
		return
	var skin = h.game.arena.get("skin")
	if skin != null and skin is Node and (skin as Node).has_method("drift_hide"):
		skin.drift_hide(r, false)



static func restore_banks(h: FobHouse) -> void :
	for e: Array in h._banks_cleared:
		if e[0] == null:
			_drift_back(h, e[2])
			continue
		var mm: = e[0] as MultiMesh
		if mm != null and int(e[1]) < mm.instance_count:
			mm.set_instance_transform(int(e[1]), e[2])
	h._banks_cleared.clear()



static func clear(h: FobHouse) -> void :
	if h == null:
		return
	_drop_roof_net(h)
	if h._dress_node != null and is_instance_valid(h._dress_node):
		h._dress_node.queue_free()
	h._dress_node = null
	if h.game != null and h.game.get("arena") != null:
		for id: int in h._store_boxes:
			h.game.arena.remove_box(id)
	h._store_boxes.clear()


static func _yaw_of(t: Vector3) -> Basis:
	return Basis(t.normalized(), Vector3.UP, t.normalized().cross(Vector3.UP))


static func _multi(mesh: Mesh, xs: Array, mat: Material, shadow: bool) -> MultiMeshInstance3D:
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xs.size()
	for i in xs.size():
		mm.set_instance_transform(i, xs[i])
	var mmi: = MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow\
	else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	return mmi



static func _built_at(h: FobHouse, p: Vector3) -> bool:
	var q: = Vector2(p.x, p.z)
	for w: Rect2 in h.b.wings:
		if w.has_point(q):
			return true
	for other in h.game.arena.buildings:
		if other != h.b and not other.fallen and (other.rect as Rect2).has_point(q):
			return true
	return false







static func set_hidden(h: FobHouse, hidden: bool) -> void :
	if not hide_all or h == null or h.b == null:
		return
	if not hidden and not h._all_hidden:
		return
	h._all_hidden = hidden
	if not hidden:
		h._banks_done = false
	var b = h.b
	for list in [b.parts, b.roof_parts, b.inside_parts, b.floor_parts, b.upper_parts, b.shadow_roofs, 
			b.shadow_floors, h._floor, h._bags]:
		for nd in list:
			_layer(nd, hidden)
	_layer(b.roof, hidden)
	_layer(b.frame_node, hidden)

	_layer(b.get("block"), hidden)
	_layer(b.get("hall"), hidden)
	_layer(h._dress_node, hidden)
	for m in b.roof_merges:
		if m != null:
			_layer(m.get("node"), hidden)
			_layer(m.get("shade"), hidden)

	if h.game != null and h.game.get("arena") != null:
		if h._wall_boxes.is_empty() or hidden:
			h._wall_boxes.clear()
			var r: Rect2 = (b.rect as Rect2).grow(0.45)
			for box in h.game.arena.boxes:
				var c: Vector3 = box.center
				if r.has_point(Vector2(c.x, c.z)) and box.get("mesh") != null:
					h._wall_boxes.append(box)
		for box in h._wall_boxes:
			_layer(box.get("mesh"), hidden)
	_banks(h, hidden)

	if h.game != null:
		for s in h.game.soldiers:
			if not is_instance_valid(s):
				continue
			var up: bool = hidden and not s.dead and s.global_position.y > -0.5 and b.contains(s.global_position, 0.1)
			if up != s.has_meta(&"b_gone"):
				if up:
					s.set_meta(&"b_gone", true)
				else:
					s.remove_meta(&"b_gone")
				_layer(s, up)





static func _banks(h: FobHouse, hidden: bool) -> void :
	if not hidden:
		for e: Array in h._banks_off:
			if e[0] == null:
				_drift_back(h, e[2])
				continue
			var mm: = e[0] as MultiMesh
			if mm != null and int(e[1]) < mm.instance_count:
				mm.set_instance_transform(int(e[1]), e[2])
		h._banks_off.clear()
		return
	if h._banks_done or h.game == null or h.game.get("arena") == null:
		return
	h._banks_done = true
	var skin = h.game.arena.get("skin")
	if skin == null or not (skin is Node):
		return
	var r: Rect2 = (h.b.rect as Rect2).grow(1.3)
	for ch in (skin as Node).get_children():
		if not (ch is MultiMeshInstance3D) or not String(ch.name).begins_with("Banks"):
			continue
		var mmi: = ch as MultiMeshInstance3D
		var bb: = mmi.custom_aabb
		if bb.size.x > 0.0 and not Rect2(bb.position.x, bb.position.z, bb.size.x, bb.size.z).intersects(r):
			continue
		var mm: = mmi.multimesh
		if mm == null:
			continue
		for i in mm.instance_count:
			var xf: = mm.get_instance_transform(i)
			var o: Vector3 = mmi.global_transform * xf.origin
			if r.has_point(Vector2(o.x, o.z)) and xf.basis.x.length_squared() > 1e-08:
				h._banks_off.append([mm, i, xf])
				mm.set_instance_transform(i, Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), xf.origin))

	if (skin as Node).has_method("drift_hide") and int(skin.drift_hide(r, true)) > 0:
		h._banks_off.append([null, -1, r])



static func _layer(nd, off: bool) -> void :
	if nd == null or not (nd is Node) or not is_instance_valid(nd):
		return
	if nd is VisualInstance3D:
		var vi: = nd as VisualInstance3D
		if off:
			if not vi.has_meta(&"b_lay"):
				vi.set_meta(&"b_lay", vi.layers)
				vi.layers = 0
		elif vi.has_meta(&"b_lay"):
			vi.layers = int(vi.get_meta(&"b_lay"))
			vi.remove_meta(&"b_lay")
	for ch in (nd as Node).get_children():
		_layer(ch, off)
