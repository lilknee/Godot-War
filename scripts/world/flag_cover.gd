class_name FlagCover
extends RefCounted




























static var on: bool = not UserArgs.args.has("--oldflagcover")


const SCAN_N: = 48
const SCAN_FROM: = 3.0
const SCAN_TO: = 17.0
const SCAN_STEP: = 0.4

const TRENCH_OFF: = 1.25

const WAY: = Vector2(2.0, 2.8)
const BETWEEN: = Vector2(1.8, 3.0)

const STRETCH: = Vector2(2.6, 6.4)

const LINE_NO_TRENCH: = Vector2(6.2, 7.4)
const INNER_R: = Vector2(4.3, 5.6)

const APART: = 0.8


const WAY_MIN: = 3.4
const WAY_BOTH: = 6.5
const OPEN_SIDE: = 14.0
const END_OFF: = 1.9

const MIN_RUNS: = 6


const PILLOW_MID: = 0.05
const PILLOW_MID_BURST: = 0.023













static func lay(post: CapturePost, _kind: int) -> void :
	var rng: RandomNumberGenerator = post._rng
	var scan: = _scan(post)
	var found: = PackedFloat32Array()
	for v in scan:
		if v < INF:
			found.append(v)
	found.sort()
	var line: = rng.randf_range(LINE_NO_TRENCH.x, LINE_NO_TRENCH.y)
	if not found.is_empty():
		line = clampf(found[found.size() / 2] - 1.8, 5.4, 9.8)
	var step: = TAU / float(SCAN_N)
	var stretches: Array = []

	var arcs: Array = []
	if found.is_empty():
		arcs.append([rng.randi() % SCAN_N, SCAN_N, true])
	elif found.size() < SCAN_N:
		for k in SCAN_N:
			var kk: = (k + 1) % SCAN_N
			if scan[kk] == INF and scan[k] < INF:
				var n: = 0
				var j: = kk
				while scan[j] == INF:
					n += 1
					j = (j + 1) % SCAN_N
				arcs.append([kk, n, false])
	for arc: Array in arcs:
		var whole: bool = arc[2]
		var first: int = arc[0]
		var a0: = (float(first) - 0.5) * step
		var width: = float(arc[1]) * step
		var r_a: float = line if whole else scan[(first - 1 + SCAN_N) % SCAN_N]
		var r_b: float = line if whole else scan[(first + int(arc[1])) % SCAN_N]
		var r_mid: = line if whole else clampf((r_a + r_b) * 0.5, 5.6, 12.5)
		var length: = width * r_mid
		if not whole and length < WAY_MIN:
			continue
		if whole or length >= OPEN_SIDE:

			var rho: = line if whole else clampf(r_mid - 1.8, 5.4, 9.8)
			var along: = width * rho
			var way: = 0.0 if whole else rng.randf_range(WAY.x, WAY.y)
			var usable: = along - 2.0 * way
			var n: = clampi(int(round(usable / rng.randf_range(5.4, 7.6))), 1, 6)
			var gaps: = PackedFloat32Array()
			var bags_len: = 0.0
			while n >= 1:
				gaps.clear()
				var gap_sum: = 0.0
				for i in (n if whole else n - 1):
					gaps.append(rng.randf_range(BETWEEN.x, BETWEEN.y))
					gap_sum += gaps[i]
				bags_len = usable - gap_sum
				if bags_len >= 2.6 * float(n):
					break
				n -= 1
			if n < 1:
				continue
			var weights: = PackedFloat32Array()
			var w_sum: = 0.0
			for i in n:
				weights.append(rng.randf_range(0.6, 1.4))
				w_sum += weights[i]
			var s: = way
			for i in n:
				var len_i: = clampf(bags_len * weights[i] / w_sum, STRETCH.x, STRETCH.y)
				stretches.append(_stretch(post, rng, a0 + (s + len_i * 0.5) / rho, rho + rng.randf_range(-1.0, 1.1), 
					len_i, false))
				s += len_i + (gaps[i] if i < gaps.size() else 0.0)
			continue

		var passage: = rng.randf_range(1.6, 2.4)
		var both: = length >= WAY_BOTH
		var stagger: = rng.randf_range(0.6, 1.4) * (1.0 if rng.randf() < 0.5 else -1.0)
		var from_b: = rng.randf() < 0.5
		var share: = rng.randf_range(0.42, 0.58)
		for side in (2 if both else 1):
			var at_b: = (side == 1) if both else from_b
			var len_w: = (length - 2.0 * END_OFF - passage) * (share if side == 0 else 1.0 - share) if both\
			else length - END_OFF - passage
			len_w = clampf(len_w, 1.8, 4.2)
			var s_mid: = length - END_OFF - len_w * 0.5 if at_b else END_OFF + len_w * 0.5
			var rad: = lerpf(r_a, r_b, s_mid / length) + (stagger if side == 0 else - stagger) * (1.0 if both else 0.6)
			stretches.append(_stretch(post, rng, a0 + s_mid / r_mid, clampf(rad, 5.2, 13.0), len_w, false))

	var inner: = 0
	if not found.is_empty():
		var shut: = float(found.size()) / float(SCAN_N)
		inner = 3 if shut > 0.8 else (2 if shut > 0.5 else 1)
	elif rng.randf() < 0.4:
		inner = 1
	var turn: = rng.randf() * TAU
	for i in inner:
		var th: = turn + TAU * float(i) / float(inner) + rng.randf_range(-0.5, 0.5)
		var k_at: = posmod(int(round(th / step)), SCAN_N)
		var room: float = scan[k_at] - TRENCH_OFF - CapturePost.THICK - 0.9
		var dist: = minf(rng.randf_range(INNER_R.x, INNER_R.y + 1.2), room)
		if dist < INNER_R.x - 0.2:
			continue
		stretches.append(_stretch(post, rng, th, dist, rng.randf_range(2.6, 4.2), true))
	var kept: Array = []
	_keep(post, stretches, kept, false)


	if post.runs.size() < MIN_RUNS and found.size() * 2 < SCAN_N:
		var more: Array = []
		var t0: = rng.randf() * TAU
		for i in 5:
			more.append(_stretch(post, rng, t0 + TAU * float(i) / 5.0 + rng.randf_range(-0.35, 0.35), 
				line + rng.randf_range(-0.8, 0.9), rng.randf_range(3.0, 5.4), false))
		_keep(post, more, kept, true)
	_drop_bags(post, rng)




static func _keep(post: CapturePost, stretches: Array, kept: Array, on_roads: bool) -> void :
	for st: Array in stretches:
		var last: CapturePost.Run = null
		for r: CapturePost.Run in st:
			if not _run_ok(post, r, kept, on_roads):
				if last != null:
					last.rake_b = true
				last = null
				continue
			if last == null:
				r.rake_a = true
			last = r
			post.runs.append(r)
		if last != null:
			last.rake_b = true
		for r: CapturePost.Run in st:
			if post.runs.has(r):
				kept.append(r)




static func _scan(post: CapturePost) -> PackedFloat32Array:
	var out: = PackedFloat32Array()
	out.resize(SCAN_N)
	out.fill(INF)
	var g = post.game
	var tr = g.arena.get("runs") if g != null and g.get("arena") != null else null
	if tr == null:
		return out
	for k in SCAN_N:
		var th: = TAU * float(k) / float(SCAN_N)
		var d: = Vector3(sin(th), 0.0, cos(th))
		var r: = SCAN_FROM
		while r <= SCAN_TO:
			var p: = post.position + d * r
			if float(tr.sdf(p.x, p.z)) < 0.15:
				out[k] = r
				break
			r += SCAN_STEP
	return out




static func _stretch(post: CapturePost, rng: RandomNumberGenerator, th: float, dist: float, length: float, 
		low: bool) -> Array:
	var out_dir: = Vector3(sin(th), 0.0, cos(th))
	var mid: = post.position + out_dir * dist
	var tang: = Vector3(cos(th), 0.0, - sin(th)).rotated(Vector3.UP, rng.randf_range(-0.32, 0.32))
	var a: = mid - tang * (length * 0.5)
	var b: = mid + tang * (length * 0.5)

	var legs: Array = []
	var roll: = rng.randf()
	if roll < 0.55 or length < 2.6:
		legs.append([a, b, out_dir])
	elif roll < 0.8:
		var t: = rng.randf_range(0.4, 0.6)
		var m: = a.lerp(b, t)
		var turn: = rng.randf_range(0.25, 0.6) * (1.0 if rng.randf() < 0.5 else -1.0)
		var b2: = m + (b - m).rotated(Vector3.UP, turn)
		legs.append([a, m, out_dir])
		legs.append([m, b2, out_dir.rotated(Vector3.UP, turn)])
	else:
		legs.append([a, b, out_dir])
		var at_b: = rng.randf() < 0.5
		var corner: Vector3 = b if at_b else a
		var back: = ( - out_dir).rotated(Vector3.UP, rng.randf_range(-0.35, 0.35))
		var from: = corner + back * (CapturePost.THICK * 0.5 + 0.04)
		var side: = tang if at_b else - tang
		legs.append([from, from + back * rng.randf_range(1.1, 1.7), side])

	var tall: int = [4, 4, 5][rng.randi() % 3] if low else [5, 5, 6, 6, 4][rng.randi() % 5]
	if rng.randf() < 0.12:
		tall = [2, 3][rng.randi() % 2]
	var runs: Array = []
	for leg: Array in legs:
		var p0: Vector3 = leg[0]
		var p1: Vector3 = leg[1]
		var n: int = maxi(1, int(ceil(p0.distance_to(p1) / CapturePost.RUN)))
		for i in n:
			var r: = CapturePost.Run.new()
			r.a = p0.lerp(p1, float(i) / float(n))
			r.b = p0.lerp(p1, float(i + 1) / float(n))
			r.out = leg[2]
			r.seed = rng.randi()
			runs.append(r)
	for i in runs.size():
		var r: CapturePost.Run = runs[i]
		var c: = tall
		if runs.size() >= 2 and (i == 0 or i == runs.size() - 1):
			c -= 1 if rng.randf() < 0.55 else 0
		elif rng.randf() < 0.2:
			c -= 1
		r.built = clampi(c, 2, CapturePost.COURSES)
		r.courses = r.built
		r.hp = float(r.built)
	return runs




static func _run_ok(post: CapturePost, r: CapturePost.Run, kept: Array, on_roads: = false) -> bool:
	var a: = Vector2(r.a.x, r.a.z)
	var b: = Vector2(r.b.x, r.b.z)
	if a.distance_to(b) < 0.9:
		return false
	var g = post.game
	if g != null and g.get("arena") != null:
		var half: float = g.arena.half
		for q in [a, b]:
			if absf(q.x) > half - 2.0 or absf(q.y) > half - 2.0:
				return false
		var tr = g.arena.get("runs")
		if tr != null:
			for k in 5:
				var q: = a.lerp(b, float(k) / 4.0)
				if float(tr.sdf(q.x, q.y)) < TRENCH_OFF + CapturePost.THICK * 0.5:
					return false
	if not post._run_clear(r):
		return false
	if not on_roads and not post._off_road(r.mid(), a.distance_to(b) * 0.5 + 0.4):
		return false
	if post._run_gap(r, post.position) < CapturePost.plinth_foot() * 0.5 + 1.5:
		return false
	for o: CapturePost.Run in kept:
		if CapturePost._seg_gap(a, b, Vector2(o.a.x, o.a.z), Vector2(o.b.x, o.b.z)) < CapturePost.THICK + APART:
			return false
	return true



static func _drop_bags(post: CapturePost, rng: RandomNumberGenerator) -> void :
	var taken: = post._taken()
	for r: CapturePost.Run in post.runs:
		if rng.randf() > 0.22:
			continue
		for _i in 1 + rng.randi() % 2:
			var along: = (r.b - r.a).normalized()
			var p: = r.mid() - r.out * (CapturePost.THICK * 0.5 + rng.randf_range(0.4, 0.85))\
			+ along * rng.randf_range(-0.6, 0.6)
			p.y = -0.004
			var yaw: = rng.randf() * TAU
			var xf: = TrenchBags.at(p, Vector3(sin(yaw), 0.0, cos(yaw)), rng.randf_range(0.95, 1.05), 
				rng.randf_range(-0.06, 0.06))
			var cap: = CapturePost._bag_cap(xf, false)
			if CapturePost._hits(cap, taken) or not post._ground_free(p, 0.4):
				continue
			taken.append(cap)
			post._dress_bags.append([xf, false, rng.randi() % TrenchBags.SHAPES, true])









static func run_bags(r: CapturePost.Run, out: Array) -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = r.seed
	var d: = r.b - r.a
	d.y = 0.0
	var length: = d.length()
	if length < 0.05:
		return
	var along: = d / length
	var across: = Vector3(along.z, 0.0, - along.x)
	if across.dot(r.out) < 0.0:
		across = - across
	var lean: = rng.randf_range(-0.018, 0.018)
	var drift: = 0.0
	for c in r.built:
		var header: = c % 2 == 1
		var y: = -0.004 + float(c) * CapturePost.PITCH
		var standing: = c < r.courses
		var top: = c == r.built - 1
		drift += rng.randf_range(-0.015, 0.015)
		var off_c: = lean * float(c) + drift

		var in_a: = (0.09 * float(c) + rng.randf_range(0.0, 0.07)) if r.rake_a else 0.0
		var in_b: = (0.09 * float(c) + rng.randf_range(0.0, 0.07)) if r.rake_b else 0.0
		if header:
			var per: = maxi(1, int(round(length / (TrenchBags.WIDTH * 0.98))))
			var stp: = length / float(per)
			for i in per:
				var s: = stp * (float(i) + 0.5) + rng.randf_range(-0.03, 0.03)
				var jz: = rng.randf_range(-0.035, 0.035)
				var jyaw: = rng.randf_range(-0.12, 0.12)
				var rl: = rng.randf_range(-0.07, 0.07)
				var sz: = rng.randf_range(0.94, 1.06)
				var shape: = rng.randi() % TrenchBags.SHAPES
				var gone: = top and rng.randf() < 0.22
				var slump: = top and rng.randf() < 0.18
				var slump_r: = rng.randf_range(0.2, 0.45) * (1.0 if rng.randf() < 0.5 else -1.0)
				if not standing or gone or s < in_a or s > length - in_b:
					continue
				var p: = r.a + along * s + across * (off_c + jz)
				p.y = y
				out.append([TrenchBags.at(p, across.rotated(Vector3.UP, jyaw), sz, slump_r if slump else rl), 
					false, shape, true])
		else:
			var per: = maxi(1, int(round(length / (TrenchBags.LEN * 0.93))))
			var stp: = length / float(per)
			for row in 2:
				var off: = (float(row) - 0.5) * CapturePost.THICK * 0.5
				var lap: = stp * 0.5 * float((row + c / 2) % 2)
				for i in per:
					var jx: = rng.randf_range(-0.035, 0.035)
					var jz: = rng.randf_range(-0.03, 0.03)
					var jyaw: = rng.randf_range(-0.11, 0.11)
					var rl: = rng.randf_range(-0.07, 0.07)
					var sz: = rng.randf_range(0.94, 1.06)
					var shape: = rng.randi() % TrenchBags.SHAPES
					var gone: = top and rng.randf() < 0.22
					var slump: = top and rng.randf() < 0.18
					var slump_r: = rng.randf_range(0.2, 0.45) * (1.0 if row == 1 else -1.0)
					var s: = clampf(stp * (float(i) + 0.5) + lap + jx - stp * 0.25, TrenchBags.LEN * 0.45, 
						length - TrenchBags.LEN * 0.45)
					if not standing or gone or s < in_a or s > length - in_b:
						continue
					var p: = r.a + along * s + across * (off + off_c + jz + (0.07 * signf(off) if slump else 0.0))
					p.y = y
					out.append([TrenchBags.at(p, along.rotated(Vector3.UP, jyaw), sz, slump_r if slump else rl), 
						false, shape, true])





static func native(e: Array) -> Array:
	var xf: Transform3D = e[0]
	var burst: bool = e[1]
	if e.size() > 3:
		return [xf, int(e[2]) % TrenchBags.SHAPES, burst]
	var up: = xf.basis.y
	var set_down: = Transform3D(xf.basis, xf.origin - up * (PILLOW_MID_BURST if burst else PILLOW_MID))
	var shape: = (int(e[2]) * 2 + absi(roundi(xf.origin.x * 7.0) + roundi(xf.origin.z * 13.0))) % TrenchBags.SHAPES
	return [set_down, shape, burst]





static func draw(post: CapturePost, all: Array, reach: float) -> void :
	var ms: = TrenchBags.meshes_lite()
	if ms.is_empty():
		return
	var lists: Array = []
	for i in ms.size() + 1:
		lists.append([])
	for e: Array in all:
		var n: = native(e)
		var xf: Transform3D = n[0]
		if bool(n[2]):

			xf = Transform3D(xf.basis * Basis.from_scale(Vector3(1.08, 0.42, 1.2)), xf.origin)
			(lists[ms.size()] as Array).append(xf)
		else:
			(lists[int(n[1])] as Array).append(xf)
	var inv: = post.global_transform.affine_inverse()
	var mat: = TrenchBags.material()
	for i in lists.size():
		if post._bags.size() <= i:
			var mmi: = MultiMeshInstance3D.new()
			mmi.name = "bags%d" % i
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
			post.add_child(mmi)
			post._bags.append(mmi)
		var list: Array = lists[i]
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = ms[mini(i, ms.size() - 1)] if i < ms.size() else ms[0]
		mm.instance_count = list.size()
		for j in list.size():
			mm.set_instance_transform(j, inv * (list[j] as Transform3D))
		mm.custom_aabb = AABB(Vector3( - reach, -0.5, - reach), Vector3(reach * 2.0, 3.0, reach * 2.0))
		post._bags[i].multimesh = mm
		post._bags[i].material_override = mat
