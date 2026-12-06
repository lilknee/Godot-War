class_name ParlShatter
extends RefCounted

























static var on: = not UserArgs.args.has("--oldparlbreak")


const MAX_CELLS: = 40
const EPS: = 0.0015



enum Close{NONE, SLAB, LUMP, TOWER}


class Frag:
	var pid: = 0
	var role: = 0
	var close: = 0

	var nodes: Array = []


	var sides: Array = []
	var regions: Array = []
	var cells: = 0


	var gid: = PackedInt32Array()

	var plate: = Vector3.ZERO

	var sum: = PackedVector3Array()
	var count: = PackedInt32Array()
	var lo: = PackedVector3Array()
	var hi: = PackedVector3Array()


	var drawn: = {}

	var layer: = 0
	var kind: = 0


	func split(pts: Array, uvs: Array) -> Array:
		var out: Array = []
		if nodes.is_empty():
			out.append([0, pts, uvs])
			return out
		_down(0, pts, uvs, out)
		return out

	func _down(node: int, pts: Array, uvs: Array, out: Array) -> void :
		var nd: Array = nodes[node]
		var pl: Plane = nd[0]
		var front: int = nd[1]
		var back: int = nd[2]
		var any_front: = false
		var any_back: = false
		var ds: = PackedFloat32Array()
		ds.resize(pts.size())
		for i in pts.size():
			var d: = pl.distance_to(pts[i])
			ds[i] = d
			if d > EPS:
				any_front = true
			elif d < - EPS:
				any_back = true
		if not any_back:
			_to(front, pts, uvs, out)
			return
		if not any_front:
			_to(back, pts, uvs, out)
			return
		var fp: Array = []
		var fu: Array = []
		var bp: Array = []
		var bu: Array = []
		var m: = pts.size()
		for i in m:
			var j: = (i + 1) % m
			var p: Vector3 = pts[i]
			var q: Vector3 = pts[j]
			var up: Vector2 = uvs[i]
			var uq: Vector2 = uvs[j]
			var dp: = ds[i]
			var dq: = ds[j]
			if dp >= - EPS:
				fp.append(p)
				fu.append(up)
			if dp <= EPS:
				bp.append(p)
				bu.append(up)
			if (dp > EPS and dq < - EPS) or (dp < - EPS and dq > EPS):
				var t: = dp / (dp - dq)
				var x: = p.lerp(q, t)
				var ux: = up.lerp(uq, t)
				fp.append(x)
				fu.append(ux)
				bp.append(x)
				bu.append(ux)
		if fp.size() >= 3:
			_to(front, fp, fu, out)
		if bp.size() >= 3:
			_to(back, bp, bu, out)

	func _to(child: int, pts: Array, uvs: Array, out: Array) -> void :
		if child < 0:
			out.append([ - child - 1, pts, uvs])
		else:
			_down(child, pts, uvs, out)


	func count_in(c: int, pts: Array) -> void :
		for p: Vector3 in pts:
			sum[c] += p
			count[c] += 1
			lo[c] = (lo[c] as Vector3).min(p)
			hi[c] = (hi[c] as Vector3).max(p)


var P = null
var M = null
var frags: = {}

var rubble_layer: = 0
var wood_layer: = 0
var _seed: = 0


func _init(parl, mesh, layers: Dictionary) -> void :
	P = parl
	M = mesh
	rubble_layer = int(layers.get("rubble", 0))
	wood_layer = int(layers.get("wood_dark", 0))
	_seed = int(parl.seed_v) * 7919 + 31




static func size_of(role: int) -> float:
	match role:
		Parliament.Role.WALL:
			return 2.0
		Parliament.Role.COURT_WALL:
			return 1.4
		Parliament.Role.IWALL:
			return 2.6
		Parliament.Role.PARAPET:
			return 1.8
		Parliament.Role.FLOOR:
			return 3.3
		Parliament.Role.ROOF:
			return 4.0
		Parliament.Role.GABLE:
			return 3.4
		Parliament.Role.TOWER, Parliament.Role.TURRET:
			return 2.5
		Parliament.Role.BUTTRESS, Parliament.Role.IPIER, Parliament.Role.PILLAR:
			return 2.1
		Parliament.Role.DRUM, Parliament.Role.DRUM_CORNER:
			return 2.9
		Parliament.Role.DOME:
			return 3.4
		Parliament.Role.LANTERN, Parliament.Role.ARCADE, Parliament.Role.GATE:
			return 2.5
		Parliament.Role.SPIRE, Parliament.Role.CHEEK:
			return 2.7
		Parliament.Role.STATUE, Parliament.Role.PINNACLE:
			return 1.6
	return 0.0



static func solid(role: int) -> bool:
	match role:
		Parliament.Role.WALL, Parliament.Role.COURT_WALL, Parliament.Role.IWALL, Parliament.Role.PARAPET, \
		Parliament.Role.FLOOR, Parliament.Role.ROOF, Parliament.Role.GABLE, Parliament.Role.TOWER, \
		Parliament.Role.TURRET, Parliament.Role.BUTTRESS, Parliament.Role.IPIER, Parliament.Role.PILLAR, \
		Parliament.Role.GATE, Parliament.Role.CHEEK, Parliament.Role.DRUM, Parliament.Role.DRUM_CORNER:
			return true
	return false




static func trims_of(p) -> Array:
	var out: Array = []
	if p.role == Parliament.Role.TURRET:
		var c: Vector3 = p.aabb.get_center()
		var rad: float = p.aabb.size.x * 0.5
		for k in 8:
			var n: = Vector3(cos(float(k) * PI * 0.25), 0.0, sin(float(k) * PI * 0.25))
			out.append(Plane(n, c + n * rad * cos(PI / 8.0)))
	elif p.role == Parliament.Role.CHEEK:
		var a2: AABB = p.aabb
		var foot: = Vector3(0.0, 1.3, a2.end.z)
		var run: = Vector3(0.0, a2.end.y, a2.position.z) - foot
		var n2: = run.cross(Vector3.RIGHT).normalized()
		if n2.y < 0.0:
			n2 = - n2
		out.append(Plane(n2, foot))
	elif p.has_meta("tri"):
		var t: Array = p.get_meta("tri")
		var a: Vector3 = t[0]
		var b: Vector3 = t[1]
		var ap: Vector3 = t[2]
		var thin: = (b - a).cross(ap - a).normalized()
		var mid: = (a + b + ap) / 3.0
		for e: Array in [[a, ap], [b, ap]]:
			var run3: Vector3 = (e[1] as Vector3) - (e[0] as Vector3)
			var n3: = run3.cross(thin).normalized()
			if n3.dot(mid - (e[0] as Vector3)) > 0.0:
				n3 = - n3
			out.append(Plane(n3, e[0]))
	return out



func frag_for(pid: int) -> Frag:
	if not on or pid <= 0 or ParlMesh.only != 0:
		return null
	if frags.has(pid):
		return frags[pid]
	var p = P.pieces[pid - 1]
	var size: = size_of(p.role)
	if size <= 0.0 or p.aabb.size.length() < size * 0.9 or int(P.cells_used) >= ParlTiles.CELLS - MAX_CELLS:
		frags[pid] = null
		return null
	var f: = Frag.new()
	f.pid = pid
	f.role = p.role


	var root: Array
	if p.has_meta("slab"):
		var sl: Array = p.get_meta("slab")
		var sz: Vector3 = sl[1]
		var bs: Basis = sl[2]
		root = box_loops(AABB((sl[0] as Vector3) - sz * 0.5, sz), bs)
		f.plate = bs.z.normalized()
	else:
		root = box_loops(p.aabb, Basis.IDENTITY)
		var s: Vector3 = p.aabb.size
		var dims: = [s.x, s.y, s.z]
		var axes: = [Vector3.RIGHT, Vector3.UP, Vector3.BACK]
		var order: = [0, 1, 2]
		order.sort_custom( func(a: int, b: int) -> bool: return dims[a] < dims[b])
		if dims[order[0]] < 0.5 * dims[order[1]] and dims[order[0]] < 1.6:
			f.plate = axes[order[0]]
	for tr: Plane in trims_of(p):
		root = clip_loops(root, tr)
		if root.size() < 4:
			frags[pid] = null
			return null
	if p.role == Parliament.Role.TOWER:
		f.close = Close.TOWER
	elif solid(p.role):
		f.close = Close.SLAB if f.plate != Vector3.ZERO else Close.LUMP
	else:
		f.close = Close.NONE
	var rng: = RandomNumberGenerator.new()
	rng.seed = _seed + pid * 104729
	_grow(f, root, [], rng, size, 0)
	f.gid.resize(f.cells)
	f.gid.fill(-1)
	f.sum.resize(f.cells)
	f.count.resize(f.cells)
	f.lo.resize(f.cells)
	f.hi.resize(f.cells)
	for c in f.cells:
		f.lo[c] = Vector3(INF, INF, INF)
		f.hi[c] = Vector3( - INF, - INF, - INF)
	f.layer = wood_layer if p.role == Parliament.Role.ROOF else rubble_layer
	f.kind = ParlMesh.Kind.CORE if p.role == Parliament.Role.ROOF else ParlMesh.Kind.RUBBLE
	frags[pid] = f
	return f



func _grow(f: Frag, region: Array, path: Array, rng: RandomNumberGenerator, size: float, depth: int) -> int:
	var pts: = PackedVector3Array()
	for lp: PackedVector3Array in region:
		pts.append_array(lp)
	var axes: Array = []
	if f.plate != Vector3.ZERO:
		var u: = f.plate.cross(Vector3.UP)
		if u.length() < 0.1:
			u = Vector3.RIGHT
		u = u.normalized()
		axes = [u, f.plate.cross(u).normalized()]
	else:
		axes = [Vector3.RIGHT, Vector3.UP, Vector3.BACK]
	var best: = -1
	var best_e: = 0.0
	var spans: Array = []
	for i in axes.size():
		var axv: Vector3 = axes[i]
		var a: = INF
		var b: = - INF
		for q: Vector3 in pts:
			var d: = q.dot(axv)
			a = minf(a, d)
			b = maxf(b, d)
		spans.append(Vector2(a, b))
		if b - a > best_e:
			best_e = b - a
			best = i
	if best < 0 or depth >= 8 or f.cells >= MAX_CELLS or best_e < size * (1.0 + 0.4 * rng.randf()):
		return _leaf(f, path, region)
	var ax: Vector3 = axes[best]
	var nrm: Vector3
	if f.plate != Vector3.ZERO:

		var other: Vector3 = axes[1 - best]
		var t: = rng.randf_range(-0.55, 0.55)
		nrm = (ax * cos(t) + other * sin(t)).normalized()
	else:
		var perp: = ax.cross(Vector3(rng.randf() - 0.5, rng.randf() - 0.5, rng.randf() - 0.5)).normalized()
		if perp.length() < 0.1:
			perp = ax.cross(Vector3.UP if absf(ax.y) < 0.9 else Vector3.RIGHT).normalized()
		nrm = ax.rotated(perp, rng.randf_range(-0.5, 0.5)).normalized()
	var sp: Vector2 = spans[best]
	var cpt: = Vector3.ZERO
	for q: Vector3 in pts:
		cpt += q
	cpt /= float(maxi(pts.size(), 1))
	var at: = lerpf(sp.x, sp.y, rng.randf_range(0.36, 0.64))
	cpt += ax * (at - cpt.dot(ax))
	var pl: = Plane(nrm, cpt)
	var back_r: = clip_loops(region, pl)
	var front_r: = clip_loops(region, - pl)
	if back_r.size() < 4 or front_r.size() < 4:
		return _leaf(f, path, region)
	var node: = f.nodes.size()
	f.nodes.append([pl, 0, 0])
	var fp: = path.duplicate()
	fp.append( - pl)
	var bp: = path.duplicate()
	bp.append(pl)
	var a_child: = _grow(f, front_r, fp, rng, size, depth + 1)
	var b_child: = _grow(f, back_r, bp, rng, size, depth + 1)
	f.nodes[node][1] = a_child
	f.nodes[node][2] = b_child
	return node


func _leaf(f: Frag, path: Array, region: Array) -> int:
	var c: = f.cells
	f.sides.append(path)
	f.regions.append(region)
	f.cells += 1
	return - (c + 1)



func _gid(f: Frag, c: int) -> int:
	if f.gid[c] >= 0:
		return f.gid[c]
	if int(P.cells_used) >= ParlTiles.CELLS:
		return -1
	f.gid[c] = int(P.cells_used)
	P.cells_used = int(P.cells_used) + 1
	return f.gid[c]




func lay(f: Frag, pts: Array, uvs: Array, n: Vector3, tan: Vector3, layer: int, kind: int) -> void :
	if f.close == Close.LUMP or f.close == Close.TOWER:

		var key: = _normal_key(n)
		if not f.drawn.has(key):
			f.drawn[key] = []
		(f.drawn[key] as Array).append([(pts[0] as Vector3).dot(n), PackedVector3Array(pts)])
	for part: Array in f.split(pts, uvs):
		var c: int = part[0]
		var pp: Array = part[1]
		if _area_a(pp) < 0.0036:
			continue
		var g: = _gid(f, c)
		if g < 0:
			continue
		f.count_in(c, pp)
		M._emit_rubble(pp, part[2], n, tan, layer, kind, float(g + 1))


static func _normal_key(n: Vector3) -> Vector3i:
	return Vector3i(roundi(n.x * 20.0), roundi(n.y * 20.0), roundi(n.z * 20.0))




func finish() -> void :
	for pid: int in frags:
		var f: Frag = frags[pid]
		if f == null:
			continue
		var p = P.pieces[pid - 1]

		M.piece(pid, Parliament.hinge_of(p), ParlMesh.WHOLE)
		M.shade = 1.0
		M.shelter = false
		var slabs: Array = _tower_slabs(p) if f.close == Close.TOWER else []
		var n_cells: = 0
		for c in f.cells:

			if f.gid[c] < 0:
				continue
			n_cells += 1
			match f.close:
				Close.SLAB:
					_close_region(f, c, true)
				Close.LUMP:
					_close_region(f, c, false)
				Close.TOWER:
					for so: Array in slabs:
						_close_solid(f, c, so)
		p.chunks = n_cells

		for c in f.cells:
			if f.gid[c] < 0 or f.count[c] == 0:
				continue
			var mid: Vector3 = f.sum[c] / float(f.count[c])
			var ext: Vector3 = (f.hi[c] as Vector3) - (f.lo[c] as Vector3)
			var thin: = minf(ext.x, minf(ext.y, ext.z))
			if f.plate != Vector3.ZERO:
				thin = absf(ext.dot(f.plate.abs()))
			var lift: = clampf(thin * 0.42, 0.05, 0.75)
			ParlTiles.set_cell(P.row, f.gid[c], mid, lift, f.plate)




func _close_region(f: Frag, c: int, slab: bool) -> void :
	var loops: Array = f.regions[c]
	var ctr: = Vector3.ZERO
	var nn: = 0
	for lp: PackedVector3Array in loops:
		for q in lp:
			ctr += q
			nn += 1
	ctr /= float(maxi(nn, 1))
	for lp: PackedVector3Array in loops:
		if lp.size() < 3 or _area(lp) < 0.0016:
			continue
		var n: = _newell(lp)
		if n.dot(_mid(lp) - ctr) < 0.0:
			n = - n
		if slab:
			if absf(n.dot(f.plate)) > 0.95:
				continue
		elif _covered(f, lp, n):
			continue
		_emit_broken(f, c, lp, n)




func _close_solid(f: Frag, c: int, so: Array) -> void :
	var loops: = box_loops(so[0], so[1])
	var tags: = PackedInt32Array()
	for i in loops.size():
		tags.append(-1 - i)
	var sides: Array = f.sides[c]

	for pl: Plane in sides:
		var out: = true
		for lp: PackedVector3Array in loops:
			for q in lp:
				if pl.distance_to(q) <= EPS:
					out = false
					break
			if not out:
				break
		if out:
			return
	for si in sides.size():
		var r: = clip_tagged(loops, tags, sides[si], si)
		loops = r[0]
		tags = r[1]
		if loops.size() < 4:
			return
	var ctr: = Vector3.ZERO
	var nn: = 0
	for lp: PackedVector3Array in loops:
		for q in lp:
			ctr += q
			nn += 1
	ctr /= float(maxi(nn, 1))
	for i in loops.size():
		var lp: PackedVector3Array = loops[i]
		if lp.size() < 3 or _area(lp) < 0.0016:
			continue
		var n: Vector3
		if tags[i] >= 0:
			n = (sides[tags[i]] as Plane).normal
		else:
			n = _newell(lp)
			if n.dot(_mid(lp) - ctr) < 0.0:
				n = - n
			if _covered(f, lp, n):
				continue
		_emit_broken(f, c, lp, n)



func _emit_broken(f: Frag, c: int, lp: PackedVector3Array, n: Vector3) -> void :
	var tan: = n.cross(Vector3.UP)
	if tan.length() < 0.1:
		tan = n.cross(Vector3.RIGHT)
	tan = tan.normalized()
	var bit: = n.cross(tan).normalized()
	var pts: Array = []
	var uvs: Array = []
	for q in lp:
		pts.append(q)
		uvs.append(Vector2(q.dot(tan), q.dot(bit)))
	f.count_in(c, pts)
	M._emit_rubble(pts, uvs, n, tan, f.layer, f.kind + ParlMesh.SHELTERED, - float(f.gid[c] + 1))



static func _tower_slabs(p) -> Array:
	var a: AABB = p.aabb
	var t: = 0.75
	return [[AABB(a.position, Vector3(t, a.size.y, a.size.z)), Basis.IDENTITY], 
		[AABB(a.position + Vector3(a.size.x - t, 0, 0), Vector3(t, a.size.y, a.size.z)), Basis.IDENTITY], 
		[AABB(a.position + Vector3(t, 0, 0), Vector3(a.size.x - t * 2.0, a.size.y, t)), Basis.IDENTITY], 
		[AABB(a.position + Vector3(t, 0, a.size.z - t), Vector3(a.size.x - t * 2.0, a.size.y, t)), Basis.IDENTITY]]





func _covered(f: Frag, lp: PackedVector3Array, n: Vector3) -> bool:
	var key: = _normal_key(n)
	if not f.drawn.has(key):
		return false
	var d0: = lp[0].dot(n)
	var near: Array = []
	for e: Array in f.drawn[key]:
		if absf(float(e[0]) - d0) < 0.25:
			near.append(e)
	if near.is_empty():
		return false
	var m: = _mid(lp)
	var probes: Array = [m]
	for k in mini(lp.size(), 4):
		probes.append(m.lerp(lp[(k * lp.size()) / mini(lp.size(), 4)], 0.7))
	var hit: = 0
	for q: Vector3 in probes:
		for e: Array in near:
			var qq: Vector3 = q - n * (q.dot(n) - float(e[0]))
			if _inside(e[1], qq, n):
				hit += 1
				break
	return hit * 2 >= probes.size()


static func _inside(poly: PackedVector3Array, q: Vector3, n: Vector3) -> bool:
	var m: = poly.size()
	var sgn: = 0
	for i in m:
		var e: = poly[(i + 1) % m] - poly[i]
		var s: = e.cross(q - poly[i]).dot(n)
		if absf(s) < 1e-06:
			continue
		var si: = 1 if s > 0.0 else -1
		if sgn == 0:
			sgn = si
		elif si != sgn:
			return false
	return true





static func box_loops(a: AABB, bs: Basis) -> Array:
	var c: = a.get_center()
	var h: = a.size * 0.5
	var ax: = bs.x.normalized() * h.x
	var ay: = bs.y.normalized() * h.y
	var az: = bs.z.normalized() * h.z
	var k: Array = []
	for i in 8:
		k.append(c + ax * (1.0 if i & 1 else -1.0) + ay * (1.0 if i & 2 else -1.0) + az * (1.0 if i & 4 else -1.0))
	var fs: = [[1, 3, 7, 5], [0, 4, 6, 2], [4, 5, 7, 6], [0, 2, 3, 1], [2, 6, 7, 3], [0, 1, 5, 4]]
	var out: Array = []
	for f: Array in fs:
		out.append(PackedVector3Array([k[f[0]], k[f[1]], k[f[2]], k[f[3]]]))
	return out



static func clip_loops(loops: Array, pl: Plane) -> Array:
	var tags: = PackedInt32Array()
	tags.resize(loops.size())
	return clip_tagged(loops, tags, pl, 0)[0]



static func clip_tagged(loops: Array, tags: PackedInt32Array, pl: Plane, tag: int) -> Array:
	var out: Array = []
	var out_t: = PackedInt32Array()
	var cut: = PackedVector3Array()
	for li in loops.size():
		var lp: PackedVector3Array = loops[li]
		var m: = lp.size()
		var res: = PackedVector3Array()
		for i in m:
			var p: = lp[i]
			var q: = lp[(i + 1) % m]
			var dp: = pl.distance_to(p)
			var dq: = pl.distance_to(q)
			if dp <= EPS:
				res.append(p)
				if dp >= - EPS:
					cut.append(p)
			if (dp < - EPS and dq > EPS) or (dp > EPS and dq < - EPS):
				var x: = p.lerp(q, dp / (dp - dq))
				res.append(x)
				cut.append(x)
		if res.size() >= 3 and _area(res) > 1e-06:
			out.append(res)
			out_t.append(tags[li])
	var cap: = _ring(cut, pl.normal)
	if cap.size() >= 3:
		out.append(cap)
		out_t.append(tag)
	return [out, out_t]



static func _ring(pts: PackedVector3Array, n: Vector3) -> PackedVector3Array:
	var uniq: = PackedVector3Array()
	for q in pts:
		var seen: = false
		for u in uniq:
			if u.distance_squared_to(q) < 1e-07:
				seen = true
				break
		if not seen:
			uniq.append(q)
	if uniq.size() < 3:
		return PackedVector3Array()
	var c: = Vector3.ZERO
	for q in uniq:
		c += q
	c /= float(uniq.size())
	var u: = n.cross(Vector3.UP if absf(n.y) < 0.9 else Vector3.RIGHT).normalized()
	var w: = n.cross(u)

	var angs: = PackedFloat32Array()
	for q in uniq:
		var d: = q - c
		angs.append(atan2(d.dot(w), d.dot(u)))
	var idx: = PackedInt32Array()
	for i in uniq.size():
		var j: = idx.size()
		while j > 0 and angs[idx[j - 1]] > angs[i]:
			j -= 1
		idx.insert(j, i)
	var out: = PackedVector3Array()
	for i in idx:
		out.append(uniq[i])
	return out


static func _newell(lp: PackedVector3Array) -> Vector3:
	var n: = Vector3.ZERO
	var m: = lp.size()
	for i in m:
		var a: = lp[i]
		var b: = lp[(i + 1) % m]
		n.x += (a.y - b.y) * (a.z + b.z)
		n.y += (a.z - b.z) * (a.x + b.x)
		n.z += (a.x - b.x) * (a.y + b.y)
	return n.normalized() if n.length() > 1e-09 else Vector3.UP


static func _mid(lp: PackedVector3Array) -> Vector3:
	var c: = Vector3.ZERO
	for q in lp:
		c += q
	return c / float(maxi(lp.size(), 1))


static func _area(lp: PackedVector3Array) -> float:
	var s: = Vector3.ZERO
	var m: = lp.size()
	for i in range(1, m - 1):
		s += (lp[i] - lp[0]).cross(lp[i + 1] - lp[0])
	return s.length() * 0.5


static func _area_a(pts: Array) -> float:
	var s: = Vector3.ZERO
	var m: = pts.size()
	var p0: Vector3 = pts[0]
	for i in range(1, m - 1):
		s += ((pts[i] as Vector3) - p0).cross((pts[i + 1] as Vector3) - p0)
	return s.length() * 0.5
