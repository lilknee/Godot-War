class_name FobCellarDress
extends RefCounted























static var on: bool = not UserArgs.args.has("--oldcellar")

const DEPTH: = FobHouse.DEPTH

const OUT: = 0.62
const MOUTH_KEEP: = 0.75
const HATCH_KEEP: = 0.85



static func build(h: FobHouse) -> void :
	if not on or h == null or h._cellar_node == null:
		return
	_hair = 0
	_mbn = 0
	var cel: Rect2 = h.cellar
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(int(round(cel.position.x * 10.0)), int(round(cel.position.y * 10.0)))) ^ 844058
	var plank: = FobHouse._indoors("plank")
	var beam: = FobHouse._indoors("beam")
	var canvas: = FobHouse._indoors("canvas_flat")
	var steel: = FobHouse._indoors("steel")
	var iron: = FobHouse._indoors("dark")
	var olive: = FobHouse._indoors("olive")
	var crate: = FobHouse._indoors("crate")
	var top: = - FobHouse.PLANK_T - 0.02
	var long_x: = cel.size.x >= cel.size.y

	var walls: Array = [
		[Vector2(cel.position.x, cel.position.y), Vector2(1, 0), Vector2(0, 1), cel.size.x, long_x], 
		[Vector2(cel.position.x, cel.end.y), Vector2(1, 0), Vector2(0, -1), cel.size.x, long_x], 
		[Vector2(cel.position.x, cel.position.y), Vector2(0, 1), Vector2(1, 0), cel.size.y, not long_x], 
		[Vector2(cel.end.x, cel.position.y), Vector2(0, 1), Vector2(-1, 0), cel.size.y, not long_x]]

	var span_long: = cel.size.x if long_x else cel.size.y
	var span_short: = cel.size.y if long_x else cel.size.x
	var n_beams: = clampi(int(round(span_long / 3.2)), 1, 4)
	for i in n_beams:
		var u: = span_long * (float(i) + 1.0) / float(n_beams + 1) + rng.randf_range(-0.2, 0.2)
		var mid: = Vector2(cel.position.x + u, cel.get_center().y) if long_x else Vector2(cel.get_center().x, cel.position.y + u)

		if h.hatch_rect.grow(0.45).has_point(mid) or absf((mid.x if long_x else mid.y) - (h.hatch.x if long_x else h.hatch.z)) < 0.9:
			continue
		var size: = Vector3(0.16, 0.17, span_short - 0.1) if long_x else Vector3(span_short - 0.1, 0.17, 0.16)
		_mb(h, Vector3(mid.x, top - 0.09 - 0.004 * float(i), mid.y), size, beam)
		for sg: float in [-1.0, 1.0]:
			var e: = mid + (Vector2(0, 1) if long_x else Vector2(1, 0)) * (sg * (span_short * 0.5 - 0.13))
			if _in_mouth(h, e, 0.5):
				continue
			_mb(h, Vector3(e.x, ( - DEPTH + top - 0.18) * 0.5 - 0.003, e.y), Vector3(0.13, top - 0.18 + DEPTH - 0.012, 0.13), beam)
	for wi in walls.size():
		var w: Array = walls[wi]
		var a: Vector2 = w[0]
		var dir: Vector2 = w[1]
		var inw: Vector2 = w[2]
		var len: float = w[3]

		for piece: Array in _free(h, a, dir, inw, len, 0.3, MOUTH_KEEP - 0.3, 0.0):
			var s0: float = piece[0]
			var s1: float = piece[1]
			var mid: = a + dir * ((s0 + s1) * 0.5)
			for rail: Array in [[-0.52 - 0.004 * float(wi), 0.085, 0.075], [ - DEPTH + 0.11 + 0.003 * float(wi), 0.12, 0.062]]:

				var c: = mid + inw * (float(rail[2]) * 0.5 + (0.026 if float(rail[0]) > -0.8 else 0.029))
				_mb(h, Vector3(c.x, float(rail[0]), c.y), 
					Vector3(absf(dir.x) * (s1 - s0) + absf(inw.x) * float(rail[2]), float(rail[1]), 
						absf(dir.y) * (s1 - s0) + absf(inw.y) * float(rail[2])), beam)

	var kit: Array = ["table", "crates", "shelf", "stove", "cans", "bags"]
	FrontWorks._shuffle(kit, rng)
	var k_next: = 0
	var lamp: = Vector3.INF
	for w: Array in walls:
		if bool(w[4]):
			continue
		var a: Vector2 = w[0]
		var dir: Vector2 = w[1]
		var inw: Vector2 = w[2]
		for piece: Array in _free(h, a, dir, inw, float(w[3]), 0.35, MOUTH_KEEP, HATCH_KEEP):
			var u: float = float(piece[0]) + 0.1
			while k_next < kit.size():
				var what: String = kit[k_next]
				var wide: float = {"table": 1.25, "crates": 1.05, "shelf": 1.3, "stove": 0.95, "cans": 0.7, "bags": 1.0}[what]
				if u + wide > float(piece[1]) - 0.05:
					break
				var at: = a + dir * (u + wide * 0.5)
				match what:
					"table":
						lamp = _table(h, at, dir, inw, rng, plank, beam, olive, canvas, iron)
					"crates":
						_crates(h, at, dir, inw, rng, crate, beam, steel)
					"shelf":
						_shelf(h, at, dir, inw, rng, plank, beam, olive, steel, iron)
					"stove":
						_stove(h, at, dir, inw, rng, iron, steel, beam, top)
					"cans":
						_cans(h, at, dir, inw, rng, olive, iron)
					_:
						_bag_heap(h, at, dir, inw, rng)
				u += wide + rng.randf_range(0.12, 0.3)
				k_next += 1

	for i in h.berths.size():
		if i % 3 != 1:
			continue
		var p: Vector3 = h.berths[i]
		var along: = Vector2(1, 0) if long_x else Vector2(0, 1)
		var roll: = Vector3(absf(along.x) * 1.7 + absf(along.y) * 0.62, 0.035, absf(along.y) * 1.7 + absf(along.x) * 0.62)
		_mb(h, Vector3(p.x, - DEPTH + 0.092 + 0.002 * float(i % 4), p.z), roll, canvas)
		var head: = Vector2(p.x, p.z) + along * (0.68 * (1.0 if i % 2 == 0 else -1.0))
		_mb(h, Vector3(head.x, - DEPTH + 0.16, head.y), 
			Vector3(absf(along.x) * 0.2 + absf(along.y) * 0.5, 0.1, absf(along.y) * 0.2 + absf(along.x) * 0.5), olive)

	if h.hatch != Vector3.INF:
		var foot: = h.hatch_foot()
		var hd: Vector2 = h.hatch_dir
		var side: = Vector2( - hd.y, hd.x)
		for sg: float in [-1.0, 1.0]:
			var r: = Vector2(foot.x, foot.z) - hd * 0.42 + side * (sg * 0.39)
			_mb(h, Vector3(r.x, ( - DEPTH + top) * 0.5 - 0.007, r.y), Vector3(0.055, top + DEPTH - 0.02, 0.055), beam)

		var mid_tread: = Vector3(foot.x - hd.x * 0.42, - DEPTH + 0.74 + 0.36, foot.z - hd.y * 0.42)
		if mid_tread.y < top - 0.08:
			_mb(h, mid_tread, Vector3(absf(hd.y) * 0.7 + absf(hd.x) * 0.06, 0.05, 
				absf(hd.x) * 0.7 + absf(hd.y) * 0.06), beam)

	if lamp != Vector3.INF:
		var l: = OmniLight3D.new()
		l.name = "Lantern"
		l.position = lamp
		l.light_color = Color(1.0, 0.72, 0.42)
		l.light_energy = 1.1
		l.omni_range = 4.6
		l.omni_attenuation = 1.4
		l.shadow_enabled = false
		l.visible = false
		h._cellar_node.add_child(l)
		h._lantern = l
	made += 1



static var made: = 0



static func light(h: FobHouse, lit: bool) -> void :
	if h != null and h._lantern != null and is_instance_valid(h._lantern) and h._lantern.visible != lit:
		h._lantern.visible = lit



static func _in_mouth(h: FobHouse, p: Vector2, pad: float) -> bool:
	for m: Dictionary in h.mouths:
		var at: = Vector2(m.at)
		var t: Vector2 = m.t
		var n: Vector2 = m.n
		var d: = p - at
		if absf(d.dot(t)) < FobHouse.EXIT_W * 0.5 + pad and absf(d.dot(n)) < 2.2:
			return true
	return false





static func _free(h: FobHouse, a: Vector2, dir: Vector2, inw: Vector2, length: float, ends: float, mouth_keep: float, 
		hatch_keep: float) -> Array:
	var cuts: Array = []
	for m: Dictionary in h.mouths:
		var d: = Vector2(m.at) - a

		if absf(d.dot(inw)) < BuildingGen.WALL_T + FobHouse.INSET + 0.3 and d.dot(dir) > -1.0 and d.dot(dir) < length + 1.0:
			cuts.append([d.dot(dir) - FobHouse.EXIT_W * 0.5 - mouth_keep, d.dot(dir) + FobHouse.EXIT_W * 0.5 + mouth_keep])
	if hatch_keep > 0.0 and h.hatch != Vector3.INF:
		var hr: Rect2 = h.hatch_rect.grow(hatch_keep)
		var foot: = h.hatch_foot()
		hr = hr.expand(Vector2(foot.x, foot.z) - h.hatch_dir * 0.9)
		var lo: = INF
		var hi: = - INF
		var near: = false
		for q: Vector2 in [hr.position, Vector2(hr.end.x, hr.position.y), hr.end, Vector2(hr.position.x, hr.end.y)]:
			var d: = q - a
			lo = minf(lo, d.dot(dir))
			hi = maxf(hi, d.dot(dir))
			if d.dot(inw) < OUT + 0.25:
				near = true
		if near:
			cuts.append([lo, hi])
	cuts.sort_custom( func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
	var out: Array = []
	var s: = ends
	for c: Array in cuts:
		if float(c[0]) - s > 0.5:
			out.append([s, float(c[0])])
		s = maxf(s, float(c[1]))
	if length - ends - s > 0.5:
		out.append([s, length - ends])
	return out








static var _mbn: = 0
static func _mb(h: FobHouse, c: Vector3, size: Vector3, mat: Material) -> void :
	_mbn += 1
	var d: = Vector3(0.0012 + 0.0011 * float((_mbn * 7) % 9), 0.0012 + 0.0011 * float((_mbn * 5) % 7), 
		0.0012 + 0.0011 * float((_mbn * 11) % 13))
	h._mesh_box(c, Vector3(maxf(size.x - d.x, 0.004), maxf(size.y - d.y, 0.004), maxf(size.z - d.z, 0.004)), mat)


static var _hair: = 0
static func _box(h: FobHouse, at: Vector2, dir: Vector2, inw: Vector2, u: float, out: float, y0: float, size: Vector3, 
		mat: Material) -> void :
	var c: = at + dir * u + inw * out



	_hair += 1
	var off: = Vector3(float((_hair * 7) % 23) - 11.0, float((_hair * 5) % 13), float((_hair * 11) % 19) - 9.0) * 0.0013
	_mb(h, Vector3(c.x + off.x, y0 + size.y * 0.5 + off.y * 0.5, c.y + off.z), 
		Vector3(absf(dir.x) * size.x + absf(inw.x) * size.z, size.y + off.y, absf(dir.y) * size.x + absf(inw.y) * size.z), mat)




static func _table(h: FobHouse, at: Vector2, dir: Vector2, inw: Vector2, rng: RandomNumberGenerator, plank: Material, 
		beam: Material, olive: Material, canvas: Material, iron: Material) -> Vector3:
	var f: = - DEPTH + 0.075
	_box(h, at, dir, inw, 0.0, 0.36, f + 0.47, Vector3(1.16, 0.045, 0.58), plank)
	for su: float in [-0.5, 0.5]:
		for so: float in [0.12, 0.6]:
			_box(h, at, dir, inw, su, so, f, Vector3(0.055, 0.47, 0.055), beam)
	var tt: = f + 0.515
	_box(h, at, dir, inw, -0.3, 0.3, tt, Vector3(0.36, 0.2, 0.24), olive)
	_box(h, at, dir, inw, -0.3, 0.435, tt + 0.03, Vector3(0.26, 0.11, 0.012), iron)
	_box(h, at, dir, inw, 0.16 + rng.randf_range(-0.04, 0.04), 0.4, tt + 0.002, Vector3(0.46, 0.006, 0.34), canvas)
	_box(h, at, dir, inw, 0.47, 0.52, tt, Vector3(0.07, 0.085, 0.07), iron)
	_box(h, at, dir, inw, 0.46, 0.2, tt, Vector3(0.1, 0.17, 0.1), iron)
	_box(h, at, dir, inw, 0.46, 0.2, tt + 0.045, Vector3(0.062, 0.075, 0.062), FobHouse._indoors("forge"))
	_box(h, at, dir, inw, 0.12, 0.3, f, Vector3(0.6, 0.3, 0.38), FobHouse._indoors("crate"))
	var c: = at + dir * 0.46 + inw * 0.2
	return Vector3(c.x, tt + 0.3, c.y)



static func _crates(h: FobHouse, at: Vector2, dir: Vector2, inw: Vector2, rng: RandomNumberGenerator, crate: Material, 
		beam: Material, steel: Material) -> void :
	var f: = - DEPTH + 0.075
	var spots: Array = [[-0.26, 0.31, f], [0.26, 0.33, f + 0.001], [rng.randf_range(-0.2, 0.2), 0.32, f + 0.345]]
	if rng.randf() < 0.5:
		spots.append([rng.randf_range(-0.12, 0.12), 0.31, f + 0.69])
	for i in spots.size():
		var s: Array = spots[i]
		var wide: = 0.5 if i < 2 else 0.92
		var deep: = 0.5 if i >= 2 else 0.56
		_box(h, at, dir, inw, float(s[0]), float(s[1]), float(s[2]), Vector3(wide, 0.32, deep), crate)
		_box(h, at, dir, inw, float(s[0]), float(s[1]), float(s[2]) + 0.32, Vector3(wide + 0.02, 0.025, deep + 0.02), beam)
		for sb: float in [-0.3, 0.3]:
			if i >= 2:
				_box(h, at, dir, inw, float(s[0]) + sb, float(s[1]), float(s[2]) + 0.004, Vector3(0.04, 0.345, deep + 0.012), steel)



static func _shelf(h: FobHouse, at: Vector2, dir: Vector2, inw: Vector2, rng: RandomNumberGenerator, plank: Material, 
		beam: Material, olive: Material, steel: Material, iron: Material) -> void :
	var f: = - DEPTH + 0.075
	for su: float in [-0.6, 0.0, 0.6]:
		_box(h, at, dir, inw, su, 0.17, f, Vector3(0.05, 0.86, 0.3), beam)
	for k in 2:
		var y: = f + 0.3 + 0.36 * float(k)
		_box(h, at, dir, inw, 0.0, 0.18, y, Vector3(1.26, 0.035, 0.31), plank)
		var u: = -0.52
		while u < 0.5:
			var w: = rng.randf_range(0.1, 0.24)
			var tall: = rng.randf_range(0.1, 0.22)
			if rng.randf() < 0.8:
				_box(h, at, dir, inw, u + w * 0.5, 0.17 + rng.randf_range(-0.03, 0.03), y + 0.036, Vector3(w, tall, rng.randf_range(0.12, 0.22)), 
					[olive, steel, iron][rng.randi() % 3])
			u += w + rng.randf_range(0.03, 0.09)



static func _stove(h: FobHouse, at: Vector2, dir: Vector2, inw: Vector2, rng: RandomNumberGenerator, iron: Material, 
		steel: Material, beam: Material, top: float) -> void :
	var f: = - DEPTH + 0.075
	for su: float in [-0.33, -0.03]:
		for so: float in [0.2, 0.44]:
			_box(h, at, dir, inw, su, so, f, Vector3(0.04, 0.07, 0.04), iron)
	_box(h, at, dir, inw, -0.18, 0.32, f + 0.07, Vector3(0.38, 0.4, 0.34), iron)
	_box(h, at, dir, inw, -0.18, 0.5, f + 0.16, Vector3(0.2, 0.17, 0.02), steel)
	_box(h, at, dir, inw, -0.18, 0.2, f + 0.47, Vector3(0.09, top - (f + 0.47) - 0.01, 0.09), steel)
	for k in 5:
		_box(h, at, dir, inw, 0.28 + rng.randf_range(-0.03, 0.03), 0.2 + 0.1 * float(k % 2) + rng.randf_range(-0.01, 0.01), 
			f + 0.078 * float(k / 2) + 0.001 * float(k), Vector3(0.34, 0.075, 0.09), beam)



static func _cans(h: FobHouse, at: Vector2, dir: Vector2, inw: Vector2, rng: RandomNumberGenerator, olive: Material, 
		iron: Material) -> void :
	var f: = - DEPTH + 0.075
	for k in 3:
		var u: = -0.2 + 0.2 * float(k) + rng.randf_range(-0.012, 0.012)
		_box(h, at, dir, inw, u, 0.24 + rng.randf_range(-0.03, 0.03), f + 0.001 * float(k), Vector3(0.165, 0.44, 0.33), olive)
		_box(h, at, dir, inw, u, 0.15, f + 0.44, Vector3(0.05, 0.035, 0.05), iron)



static func _bag_heap(h: FobHouse, at: Vector2, dir: Vector2, inw: Vector2, rng: RandomNumberGenerator) -> void :
	var bags: Array = []
	var d3: = Vector3(dir.x, 0.0, dir.y)
	var i3: = Vector3(inw.x, 0.0, inw.y)
	var o: = Vector3(at.x, - DEPTH + 0.078, at.y)
	for e: Array in [[-0.29, 0.26, 0.0], [0.29, 0.27, 0.0], [-0.02, 0.24, 0.17], [0.3, 0.6, 0.0]]:
		var p: = o + d3 * float(e[0]) + i3 * float(e[1]) + Vector3.UP * float(e[2])
		bags.append([rng.randi() % TrenchBags.SHAPES, TrenchBags.at(p, d3.rotated(Vector3.UP, rng.randf_range(-0.2, 0.2)), 
			rng.randf_range(0.94, 1.03), rng.randf_range(-0.05, 0.05))])
	for mmi in TrenchBags.lay(h._cellar_node, bags, "CellarBags"):
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.material_override = FobHouse._indoor_bags()
