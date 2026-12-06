class_name DitchLine
extends RefCounted





































const JOB: = "ditch"


const DEPTH: = 1.8
const FLOOR_HALF: = 0.42
const RES: = 0.5
const CUT_R: = 3.0
const GUARANTEED: = CUT_R - RES * 1.42


const SECTION: = 6.0
const SPEED: = 0.3
const END_RAMP: = 3.5

const HULL_HALF: = 2.2
const HULL_STEP: = 1.4

const WIDTH: = 7.0
const STAND_OFF: = 3.6
const LANES: = [0.0, 1.2, -1.2, 2.4]


const PROFILE: = [
	[-6.6, -0.22], [-4.5, 0.58], [-3.35, 0.27], [-2.6, 0.06], [ - GUARANTEED, 0.035], 
	[ - FLOOR_HALF, - DEPTH], [FLOOR_HALF, - DEPTH], [GUARANTEED, 0.035], [2.75, 0.07], 
	[3.3, 0.11], [3.85, -0.14], 
]


const BAND_COL: = [
	Color(0.33, 0.275, 0.19), Color(0.3, 0.25, 0.175), Color(0.26, 0.21, 0.15), 
	Color(0.243, 0.196, 0.141), Color(0.172, 0.132, 0.088), Color(0.15, 0.118, 0.082), 
	Color(0.172, 0.132, 0.088), Color(0.243, 0.196, 0.141), Color(0.3, 0.245, 0.17), 
	Color(0.36, 0.3, 0.21), 
]

var tn = null
var _body: StaticBody3D = null
var _draw: Node3D = null
var _blocks: Array = []
var _blocks_dirty: = true

var _laid: = {}


func _init(trench) -> void :
	tn = trench
	_body = StaticBody3D.new()
	_body.name = "DitchLines"
	_body.collision_layer = Soldier.LAYER_WORLD
	_body.collision_mask = 0
	trench.add_child(_body)
	_draw = Node3D.new()
	_draw.name = "Ditches"
	trench.add_child(_draw)
	if UserArgs.args.has("--ditchtest") and trench.is_inside_tree():
		trench.get_tree().create_timer(1.5).timeout.connect(_stage)






func _stage() -> void :
	if not is_instance_valid(tn) or not tn.is_inside_tree():
		return
	var g = tn.game
	if g == null or g.arena == null:
		return
	var c: Vector3 = g._cam_pivot.position
	var line: = PackedVector2Array()
	var team: = 0
	var lim: float = float(g.arena.half) - 14.0
	var w = tn.runs.works if tn.runs != null else null
	if w != null:
		var best = null
		var best_d: = INF
		for r in w.runs:
			if int(r.kind) != FrontWorks.Kind.FIRE or r.pts.size() < 2:
				continue
			for q in r.pts:
				var d: float = (q as Vector2).distance_to(Vector2(c.x, c.z))
				if d < best_d:
					best_d = d
					best = r
		if best != null:

			var most: = -1
			for off: float in [CampaignLines.DITCH_OUT, 46.0, 58.0, 72.0, 90.0]:
				var cand: = CampaignLines.ditch_of(best.pts, best.front, lim, off)
				if cand.size() < 2:
					continue
				var ok: = 0
				for fl in check(TrenchBrush.dense(TrenchBrush.resample(cand, TrenchBrush.STEP)), 0):
					ok += int(fl == 0)
				if ok > most:
					most = ok
					line = cand
			team = clampi(int(best.team), 0, 1)
	if line.size() < 2:
		var f: = TrenchBrush.enemy_front(g.arena, 0)
		var al: = Vector2( - f.y, f.x)
		var o: = Vector2(c.x, c.z) + f * 20.0
		for i in 81:
			line.append(o + al * (float(i) - 40.0))
	var n: = 0
	var t0: = Time.get_ticks_usec()
	var flags: = check(TrenchBrush.dense(TrenchBrush.resample(line, TrenchBrush.STEP)), team)
	var hist: = {}
	for fl in flags:
		hist[int(fl)] = int(hist.get(int(fl), 0)) + 1
	print("[ditchtest] the ground along it (FieldLines.Bad -> points): %s" % str(hist))
	n = tn.lay_line_checked(line, JOB, team)
	var mid: = line[line.size() / 2]
	g._cam_pivot.position = Vector3(mid.x, 0.0, mid.y)
	print("[ditchtest] %d sections of ditch laid for side %d at (%.0f, %.0f), %.0f m long, in %.0f ms" % [
		n, team, mid.x, mid.y, TrenchBrush.length_of(line), float(Time.get_ticks_usec() - t0) / 1000.0])


func width() -> float:
	return WIDTH


func width_of(_L) -> float:
	return WIDTH




func layout(raw: PackedVector2Array, team: int, opts: = {}) -> Dictionary:
	var front: Vector2 = opts.get("front", TrenchBrush.enemy_front(
		tn.game.arena if tn.game != null else null, team))
	return FieldLines.lay_stroke(raw, tn, JOB, team, front, SECTION)





func check(dense: PackedVector2Array, _team: int, _opts: = {}) -> PackedByteArray:
	var out: = FieldLines.check_ground(dense, 1.6, tn, JOB, 6.0)
	var runs = tn.runs
	var n: = dense.size()
	for i in n:
		if out[i] != FieldLines.Bad.OK:
			continue
		var p: = dense[i]
		if tn.blocked_at(Vector3(p.x, 0.0, p.y), CUT_R + 0.3):
			out[i] = FieldLines.Bad.BUILT
			continue
		if runs == null:
			continue
		var t: = dense[mini(i + 1, n - 1)] - dense[maxi(i - 1, 0)]
		t = t.normalized() if t.length_squared() > 1e-08 else Vector2(1.0, 0.0)
		var nr: = Vector2( - t.y, t.x)
		for off: float in [0.0, 2.6, -2.6, 4.6, -4.6, 6.4, -6.4]:
			var q: = p + nr * off
			if runs.sdf(q.x, q.y) < 1.0:
				out[i] = FieldLines.Bad.CHANNEL
				break
	FieldLines.check_self(dense, CUT_R * 2.0 + 1.0, out)
	return out


func prepare(_line: PackedVector2Array, _team: int, meta: Dictionary) -> Dictionary:
	var m: = meta.duplicate(true)
	m["speed"] = SPEED
	return m


func spans(L) -> PackedVector2Array:
	var total: float = L.arc[L.arc.size() - 1] if L.arc.size() > 0 else 0.0
	var n: = maxi(int(round(total / SECTION)), 1)
	var out: = PackedVector2Array()
	for i in n:
		out.append(Vector2(total * float(i) / float(n), total * float(i + 1) / float(n)))
	return out





func on_plan(L) -> void :
	var total: float = L.arc[L.arc.size() - 1] if L.arc.size() > 0 else 0.0
	var n: = maxi(int(ceil(total / 1.0)), 1)
	var arcs: = PackedFloat32Array()
	var pts: = PackedVector2Array()
	var nrm: = PackedVector2Array()
	for i in n + 1:
		var a: = total * float(i) / float(n)
		arcs.append(a)
		pts.append(TrenchBrush.point_at(L.line, L.arc, a, 0.0))
	for i in pts.size():
		var t: = pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]
		t = t.normalized() if t.length_squared() > 1e-08 else Vector2(1.0, 0.0)
		nrm.append(Vector2( - t.y, t.x))

	var lean: = 0.0
	for q in nrm:
		lean += q.dot(L.front)
	var sgn: = 1.0 if lean >= 0.0 else -1.0
	L.data["arcs"] = arcs
	L.data["pts"] = pts
	L.data["nrm"] = nrm
	L.data["sgn"] = sgn
	L.data["total"] = total
	var cuts: = {}
	var veh: = {}
	for k in L.spans.size():
		cuts[k] = _raster(L, k)
		veh[k] = _hull_squares(L, k)
	L.data["cuts"] = cuts
	L.data["veh"] = veh




static func depth_k(a: float, total: float) -> float:
	var e: = minf(a, total - a)
	return clampf(smoothstep(0.4, END_RAMP, e), 0.0, 1.0)





func _raster(L, k: int) -> Array[Rect2]:
	var span: Vector2 = L.spans[k]
	var total: float = L.data.total
	var arcs: PackedFloat32Array = L.data.arcs
	var pts: PackedVector2Array = L.data.pts
	var nrm: PackedVector2Array = L.data.nrm
	var a0: = maxf(span.x, END_RAMP * 0.35)
	var a1: = minf(span.y, total - END_RAMP * 0.35)
	var cells: = {}
	var r: = CUT_R - RES * 0.72
	for i in range(arcs.size() - 1):
		var sa: float = arcs[i]
		var sb: float = arcs[i + 1]
		if sb <= a0 or sa >= a1:
			continue

		var fa: = clampf((a0 - sa) / maxf(sb - sa, 0.0001), 0.0, 1.0)
		var fb: = clampf((a1 - sa) / maxf(sb - sa, 0.0001), 0.0, 1.0)
		var p0: Vector2 = pts[i].lerp(pts[i + 1], fa)
		var p1: Vector2 = pts[i].lerp(pts[i + 1], fb)
		var n0: Vector2 = nrm[i].lerp(nrm[i + 1], fa).normalized()
		var n1: Vector2 = nrm[i].lerp(nrm[i + 1], fb).normalized()
		var quad: = PackedVector2Array([p0 - n0 * r, p1 - n1 * r, p1 + n1 * r, p0 + n0 * r])
		var lo: = quad[0]
		var hi: = quad[0]
		for q in quad:
			lo = Vector2(minf(lo.x, q.x), minf(lo.y, q.y))
			hi = Vector2(maxf(hi.x, q.x), maxf(hi.y, q.y))
		for gz in range(int(floor(lo.y / RES)), int(ceil(hi.y / RES)) + 1):
			for gx in range(int(floor(lo.x / RES)), int(ceil(hi.x / RES)) + 1):
				var c: = Vector2((float(gx) + 0.5) * RES, (float(gz) + 0.5) * RES)
				if _in_quad(c, quad):
					cells[Vector2i(gx, gz)] = true
	return _merge(cells)


static func _in_quad(p: Vector2, q: PackedVector2Array) -> bool:
	var s: = 0
	for i in 4:
		var a: = q[i]
		var b: = q[(i + 1) % 4]
		var cr: = (b - a).cross(p - a)
		if cr > 0.0:
			s |= 1
		elif cr < 0.0:
			s |= 2
		if s == 3:
			return false
	return true




static func _merge(cells: Dictionary) -> Array[Rect2]:
	var rows: = {}
	for c: Vector2i in cells:
		if not rows.has(c.y):
			rows[c.y] = []
		(rows[c.y] as Array).append(c.x)
	var zs: Array = rows.keys()
	zs.sort()
	var open: = {}
	var out: Array[Rect2] = []
	var last_z: = -2147483647
	for z in zs:
		var xs: Array = rows[z]
		xs.sort()
		var runs: Array = []
		var s0: int = xs[0]
		var prev: int = xs[0]
		for i in range(1, xs.size()):
			if int(xs[i]) != prev + 1:
				runs.append(Vector2i(s0, prev))
				s0 = xs[i]
			prev = xs[i]
		runs.append(Vector2i(s0, prev))
		var next: = {}
		for run: Vector2i in runs:
			if open.has(run) and int(open[run][1]) == int(z) - 1 and last_z == int(z) - 1:
				next[run] = [open[run][0], z]
				open.erase(run)
			else:
				next[run] = [z, z]
		for run: Vector2i in open:
			out.append(_rect(run, open[run]))
		open = next
		last_z = z
	for run: Vector2i in open:
		out.append(_rect(run, open[run]))
	return out


static func _rect(run: Vector2i, zz: Array) -> Rect2:
	return Rect2(float(run.x) * RES, float(int(zz[0])) * RES, 
		float(run.y - run.x + 1) * RES, float(int(zz[1]) - int(zz[0]) + 1) * RES)



func _hull_squares(L, k: int) -> Array:
	var span: Vector2 = L.spans[k]
	var out: Array = []
	var a: = span.x
	while a <= span.y + 0.01:
		var p: = TrenchBrush.point_at(L.line, L.arc, a, 0.0)
		out.append({"veh_only": Rect2(p - Vector2(HULL_HALF, HULL_HALF), Vector2(HULL_HALF, HULL_HALF) * 2.0)})
		a += HULL_STEP
	return out


func stakes(_L, _k: int) -> bool:
	return true





func stand(L, k: int, i: int) -> Vector3:
	var span: Vector2 = L.spans[k]
	var lane: float = LANES[i % LANES.size()]
	var d: = clampf((span.x + span.y) * 0.5 + lane, span.x + 0.2, span.y - 0.2)
	var off: = STAND_OFF * (1.0 + float(i / LANES.size()) * 0.3)
	var p: = TrenchBrush.point_at(L.line, L.arc, d, 0.0)
	var q: = p + _own(L, d) * off
	return Vector3(q.x, 0.0, q.y)



func focus(L, k: int, i: = 0) -> Vector3:
	var st: = stand(L, k, i)
	var span: Vector2 = L.spans[k]
	var lane: float = LANES[i % LANES.size()]
	var d: = clampf((span.x + span.y) * 0.5 + lane, span.x + 0.2, span.y - 0.2)
	var p: = TrenchBrush.point_at(L.line, L.arc, d, 0.0)
	return Vector3(lerpf(st.x, p.x, 0.6), 0.0, lerpf(st.z, p.y, 0.6))



func _own(L, d: float) -> Vector2:
	var t: = TrenchBrush.point_at(L.line, L.arc, d + 0.5, 0.0)\
	- TrenchBrush.point_at(L.line, L.arc, d - 0.5, 0.0)
	t = t.normalized() if t.length_squared() > 1e-08 else Vector2(1.0, 0.0)
	var nrm: = Vector2( - t.y, t.x)
	return - nrm if nrm.dot(L.front) > 0.0 else nrm







func lay(L, k: int) -> Dictionary:
	var key: = Vector2i(L.id, k)
	if _laid.has(key):
		return {"rect": Rect2(), "solid": false, "ids": []}
	var cuts: Array = L.data.get("cuts", {}).get(k, [])
	for c: Rect2 in cuts:
		tn.carves.append(c)
	var built: = _build(L, k)
	built["carves"] = cuts
	_laid[key] = built
	_blocks_dirty = true
	var rect: Rect2 = built.rect
	var gm = tn.game
	if gm != null and gm.get("map") != null and gm.map.solid.size() > 0\
	and gm.has_method("rebuild_terrain_near"):
		gm.rebuild_terrain_near(rect)

	return {"rect": rect, "solid": false, "ids": []}


func remove(L, k: int) -> Dictionary:
	var key: = Vector2i(L.id, k)
	if not _laid.has(key):
		return {"rect": Rect2(), "solid": false, "ids": []}
	var b: Dictionary = _laid[key]
	_laid.erase(key)
	for c: Rect2 in b.get("carves", []):
		var i: int = tn.carves.find(c)
		if i >= 0:
			tn.carves.remove_at(i)
	for nm in ["mesh", "shape"]:
		var nd = b.get(nm)
		if nd != null and is_instance_valid(nd):
			nd.queue_free()
	_blocks_dirty = true
	var rect: Rect2 = b.rect
	var gm = tn.game
	if gm != null and gm.get("map") != null and gm.map.solid.size() > 0\
	and gm.has_method("rebuild_terrain_near"):
		gm.rebuild_terrain_near(rect)
	return {"rect": rect, "solid": false, "ids": []}


func forget(L) -> void :
	for k in L.spans.size():
		if _laid.has(Vector2i(L.id, k)):
			remove(L, k)
	_blocks_dirty = true


func flush() -> void :
	pass




func nav_blocks() -> Array:
	if not _blocks_dirty:
		return _blocks
	_blocks_dirty = false
	_blocks = []
	for key in _laid:
		var L = tn.lines.get(key.x)
		if L == null:
			continue
		_blocks.append_array(L.data.get("veh", {}).get(key.y, []))
	return _blocks



func in_cut(p: Vector3) -> bool:
	var q: = Vector2(p.x, p.z)
	for key in _laid:
		for c: Rect2 in _laid[key].get("carves", []):
			if c.grow(0.4).has_point(q):
				return true
	return false



func laid_sections() -> Array:
	return _laid.keys()




func _build(L, k: int) -> Dictionary:
	var span: Vector2 = L.spans[k]
	var total: float = L.data.total
	var sgn: float = L.data.sgn
	var st: = PackedFloat32Array()
	var a: = span.x
	while a < span.y - 0.01:
		st.append(a)
		a += 1.0
	st.append(span.y)
	var rows: Array = []
	var lo: = Vector2(INF, INF)
	var hi: = Vector2( - INF, - INF)
	for s in st:
		var p: = TrenchBrush.point_at(L.line, L.arc, s, 0.0)
		var t: = TrenchBrush.point_at(L.line, L.arc, minf(s + 0.5, total), 0.0)\
		- TrenchBrush.point_at(L.line, L.arc, maxf(s - 0.5, 0.0), 0.0)
		t = t.normalized() if t.length_squared() > 1e-08 else Vector2(1.0, 0.0)
		var nrm: = Vector2( - t.y, t.x) * sgn
		var dk: = depth_k(s, total)


		var slow: = _vn(p * 0.09)
		var fast: = _vn(p * 0.41 + Vector2(17.0, 3.0))
		var row: Array = []
		for pi in PROFILE.size():
			var pr: Array = PROFILE[pi]
			var d: float = pr[0]
			var y: float = pr[1]
			if d < -2.7:

				var kb: = clampf(( - d - 2.7) / 2.0, 0.0, 1.0)
				d -= kb * (slow - 0.5) * 1.6
				if y > 0.1:
					y *= 0.62 + 0.75 * slow + 0.2 * (fast - 0.5)
			elif d > 2.7 and y > 0.0:
				y *= 0.6 + 0.8 * fast
			elif y < -1.0:
				y += (fast - 0.5) * 0.25

			if y < 0.035 and absf(d) < GUARANTEED:
				y = lerpf(0.035, y, dk)
			var w: = p + nrm * d
			row.append(Vector3(w.x, y, w.y))
			lo = Vector2(minf(lo.x, w.x), minf(lo.y, w.y))
			hi = Vector2(maxf(hi.x, w.x), maxf(hi.y, w.y))
		rows.append(row)
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var cl: = PackedColorArray()
	var faces: = PackedVector3Array()
	for j in range(rows.size() - 1):
		var ra: Array = rows[j]
		var rb: Array = rows[j + 1]
		for b in range(PROFILE.size() - 1):
			var col: Color = BAND_COL[b]
			var h: = 0.9 + 0.2 * _hash(int(st[j] * 3.0) * 31 + b * 7 + L.id)
			col = Color(col.r * h, col.g * h, col.b * h)
			tn._push_quad(v, n, cl, ra[b], rb[b], rb[b + 1], ra[b + 1], col, Vector3.UP, 
				TrenchNet.KIND_EARTH)
			faces.append_array([ra[b], rb[b], rb[b + 1], ra[b], rb[b + 1], ra[b + 1]])
	var mi: = MeshInstance3D.new()
	mi.name = "Ditch%d_%d" % [L.id, k]
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = cl
	var am: = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	mi.mesh = am
	mi.material_override = tn._mat
	_draw.add_child(mi)
	var cs: = CollisionShape3D.new()
	var sh: = ConcavePolygonShape3D.new()
	sh.set_faces(faces)
	sh.backface_collision = true
	cs.shape = sh
	_body.add_child(cs)
	return {"mesh": mi, "shape": cs, "rect": Rect2(lo, hi - lo).grow(1.0)}


static func _hash(i: int) -> float:
	return float(hash(i) & 65535) / 65535.0



static func _vn(q: Vector2) -> float:
	var i: = Vector2i(floori(q.x), floori(q.y))
	var f: = q - Vector2(i)
	f = f * f * (Vector2(3.0, 3.0) - 2.0 * f)
	var a: = _hash(i.x * 73856093 ^ i.y * 19349663)
	var b: = _hash((i.x + 1) * 73856093 ^ i.y * 19349663)
	var c: = _hash(i.x * 73856093 ^ (i.y + 1) * 19349663)
	var d: = _hash((i.x + 1) * 73856093 ^ (i.y + 1) * 19349663)
	return lerpf(lerpf(a, b, f.x), lerpf(c, d, f.x), f.y)




func draw_progress(L, k: int, done: float, v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray) -> void :
	var span: Vector2 = L.spans[k]
	var hw: = CUT_R * (0.3 + 0.7 * clampf(done, 0.0, 1.0))
	var a: = span.x
	var col: = TrenchNet.COL_CUT.darkened(0.1)
	while a < span.y - 0.01:
		var b: = minf(a + 1.0, span.y)
		var pa: = TrenchBrush.point_at(L.line, L.arc, a, 0.0)
		var pb: = TrenchBrush.point_at(L.line, L.arc, b, 0.0)
		var t: = (pb - pa).normalized() if pa.distance_squared_to(pb) > 1e-08 else Vector2(1.0, 0.0)
		var nr: = Vector2( - t.y, t.x) * hw
		var y: = TrenchNet.CUT_LIFT
		tn._push_quad(v, n, cl, Vector3(pa.x - nr.x, y, pa.y - nr.y), Vector3(pb.x - nr.x, y, pb.y - nr.y), 
			Vector3(pb.x + nr.x, y, pb.y + nr.y), Vector3(pa.x + nr.x, y, pa.y + nr.y), col, 
			Vector3.UP, TrenchNet.KIND_EARTH)
		a = b
