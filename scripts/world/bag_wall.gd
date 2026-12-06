class_name BagWall
extends RefCounted






































const LEN: = 0.56
const WIDTH: = 0.35
const HEIGHT: = 0.21

const PITCH: = 0.53

const ROW: = 0.33

const RISE: = 0.145

const TAMP: = Vector2(0.65, 0.78)
const TAMP_TOP: = Vector2(0.72, 0.86)

const BATTER: = 0.006

const HEADER_W: = 0.36

const SHORT: = 0.45

const LONG: = 1.3


const SQUEEZE: = 0.075

const SPREAD: = Vector2(1.0, 1.12)

const SEAT: = 0.02


const BATCHES: Array[Color] = [Color(1.0, 0.98, 0.94), Color(0.8, 0.76, 0.7), Color(0.86, 0.86, 0.85), 
	Color(0.7, 0.74, 0.56)]

const BATCH_ODDS: = {"desert": Vector2(0.85, 1.0), "snow": Vector2(0.7, 0.9), "": Vector2(0.55, 0.7)}



static func height(courses: int) -> float:
	return float(maxi(courses - 1, 0)) * RISE + HEIGHT * (TAMP_TOP.x + TAMP_TOP.y) * 0.5



static func thick(rows: int) -> float:
	return ROW + WIDTH if rows >= 2 else WIDTH






static func lay(line: PackedVector3Array, courses: int, rows: int, seed: int, closed: = false, style: = "") -> Array:
	var out: Array = []
	var n: = line.size()
	if n < 2 or courses < 1:
		return out
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed
	var legs: = n if closed else n - 1
	var half_t: = thick(rows) * 0.5

	var lean: = rng.randf_range(-0.004, 0.004)


	var odds: Vector2 = BATCH_ODDS.get(style, BATCH_ODDS[""])
	var roll_batch: = rng.randf()
	var batch: = 0 if roll_batch < odds.x else (1 if roll_batch < odds.y else 3)
	var bows: = PackedFloat32Array()
	var sags: = PackedFloat32Array()
	for i in legs:
		bows.append(rng.randf_range(-0.035, 0.035))
		sags.append(rng.randf_range(0.0, 0.025))
	for c in courses:
		var top: = c == courses - 1

		var drift: = rng.randf_range(-0.012, 0.012) + lean * float(c)
		var tilt: = rng.randf_range(-0.012, 0.012)
		for i in legs:
			var a: = line[i]
			var b: = line[(i + 1) % n]
			var d: = b - a
			d.y = 0.0
			var length: = d.length()
			if length < 0.2:
				continue
			var dir: = d / length
			var side: = Vector3( - dir.z, 0.0, dir.x)


			var s0: = 0.0
			var s1: = length
			var free0: = not closed and i == 0
			var free1: = not closed and i == legs - 1
			if not free0:
				s0 = half_t if _prev_through(c, i) else - half_t
			if not free1:
				s1 = length + half_t if _prev_through(c, (i + 1) % n) else length - half_t


			for r in rows:
				var phase: = (0.5 if c % 2 == 1 else 0.0) + (0.25 if r == 1 else 0.0)
				var cut: = float(r) - 0.5 if rows == 2 else 0.0

				var off: = (cut * ROW - signf(cut) * BATTER * float(c)) if rows == 2 else 0.0

				var head0: = rows == 2 and free0 and c % 2 == 1
				var head1: = rows == 2 and free1 and c % 2 == 1
				var lo: = s0 + (HEADER_W if head0 else 0.0)
				var hi: = s1 - (HEADER_W if head1 else 0.0)
				for piece: Vector2 in _pieces(lo, hi, phase * PITCH):
					var mid: = (piece.x + piece.y) * 0.5
					var u: = clampf(mid / length, 0.0, 1.0)
					var bow: = bows[i] * sin(PI * u)
					var settle: = - sags[i] * sin(PI * u) * float(c) / float(maxi(courses - 1, 1))
					var p: = a + dir * mid + side * (off + drift + bow)
					p.y = a.y + (b.y - a.y) * u + float(c) * RISE + settle + tilt * (u - 0.5) * 2.0 - SEAT
					var bag: = _bag(rng, p, dir, piece.y - piece.x, top, cut)
					bag.append(_look(rng, batch, c, style))
					out.append(bag)

			if rows == 2 and c % 2 == 1:
				for e in 2:
					if (e == 0 and not free0) or (e == 1 and not free1):
						continue
					var s: = HEADER_W * 0.5 if e == 0 else length - HEADER_W * 0.5
					var u2: = s / length
					var p2: = a + dir * s + side * (drift + bows[i] * sin(PI * u2))
					p2.y = a.y + (b.y - a.y) * u2 + float(c) * RISE + tilt * (u2 - 0.5) * 2.0 - SEAT
					var head: = _header(rng, p2, side, top)
					head.append(_look(rng, batch, c, style))
					out.append(head)
	return out



static func _prev_through(c: int, j: int) -> bool:
	return (c + j) % 2 == 0




static func _pieces(lo: float, hi: float, phase: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	if hi - lo < SHORT * PITCH:
		if hi - lo > 0.12:
			out.append(Vector2(lo, hi))
		return out
	var cuts: = PackedFloat32Array([lo])
	var k: = ceilf((lo - phase) / PITCH)
	var j: = phase + k * PITCH
	while j < hi - 0.0001:
		if j > lo + 0.0001:
			cuts.append(j)
		j += PITCH
	cuts.append(hi)

	if cuts.size() > 2 and cuts[1] - cuts[0] < SHORT * PITCH:
		cuts.remove_at(1)
	if cuts.size() > 2 and cuts[cuts.size() - 1] - cuts[cuts.size() - 2] < SHORT * PITCH:
		cuts.remove_at(cuts.size() - 2)
	for q in cuts.size() - 1:
		var p0: = cuts[q]
		var p1: = cuts[q + 1]
		if p1 - p0 > LONG * PITCH:
			var m: = (p0 + p1) * 0.5
			out.append(Vector2(p0, m))
			out.append(Vector2(m, p1))
		else:
			out.append(Vector2(p0, p1))
	return out




static func _bag(rng: RandomNumberGenerator, p: Vector3, dir: Vector3, piece: float, top: bool, cut: float) -> Array:
	var shape: = rng.randi() % 4
	var flip: = rng.randf() < 0.5
	var x: = dir if not flip else - dir
	var yaw: = rng.randf_range(-0.07, 0.07) if top else rng.randf_range(-0.045, 0.045)


	var roll: = rng.randf_range(-0.05, 0.05) - signf(cut) * 0.03 * (-1.0 if flip else 1.0)
	var pitch: = rng.randf_range(-0.035, 0.035)
	var b: = Basis(x, Vector3.UP, x.cross(Vector3.UP))
	b = Basis(Vector3.UP, yaw) * b
	b = b * Basis(Vector3.RIGHT, roll) * Basis(Vector3.BACK, pitch)
	var tamp: = rng.randf_range(TAMP_TOP.x, TAMP_TOP.y) if top else rng.randf_range(TAMP.x, TAMP.y)
	var long: = (piece + SQUEEZE) / LEN * rng.randf_range(0.96, 1.05)
	var wide: = rng.randf_range(SPREAD.x, SPREAD.y)
	b = b.scaled_local(Vector3(long, tamp, wide))
	var jitter: = dir * rng.randf_range(-0.014, 0.014) + dir.cross(Vector3.UP) * rng.randf_range(-0.018, 0.018)
	jitter.y = rng.randf_range(-0.006, 0.009)
	return [shape, Transform3D(b, p + jitter)]



static func _header(rng: RandomNumberGenerator, p: Vector3, across: Vector3, top: bool) -> Array:
	var shape: = rng.randi() % 4
	var x: = across if rng.randf() < 0.5 else - across
	var b: = Basis(x, Vector3.UP, x.cross(Vector3.UP))
	b = Basis(Vector3.UP, rng.randf_range(-0.04, 0.04)) * b
	b = b * Basis(Vector3.RIGHT, rng.randf_range(-0.03, 0.03))
	var tamp: = rng.randf_range(TAMP_TOP.x, TAMP_TOP.y) if top else rng.randf_range(TAMP.x, TAMP.y)
	b = b.scaled_local(Vector3((thick(2) - 0.04 + SQUEEZE) / LEN, tamp, HEADER_W / WIDTH * rng.randf_range(0.97, 1.03)))
	return [shape, Transform3D(b, p)]



static func _look(rng: RandomNumberGenerator, batch: int, course: int, style: String) -> Color:
	var k: = batch
	if rng.randf() < 0.22:
		var r: = rng.randf()
		var olive: = 0.05 if style == "desert" else (0.25 if style == "snow" else 0.4)
		k = 3 if r < olive else (1 if r < olive + (1.0 - olive) * 0.55 else 2)
		if k == batch:
			k = 0
	var t: Color = BATCHES[k]
	var b: = rng.randf_range(0.86, 1.07)
	var mud: = 0.0
	if course == 0:
		mud = rng.randf_range(0.6, 1.0)
	elif course == 1:
		mud = rng.randf_range(0.2, 0.4)
	else:
		mud = rng.randf_range(0.0, 0.08)
	return Color(t.r * b, t.g * b, t.b * b, 0.02 + mud * 0.98)
