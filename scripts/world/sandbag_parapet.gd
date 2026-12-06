extends Node3D













































static var enabled: = not UserArgs.args.has("--nosandbags")
static var log_on: = UserArgs.args.has("--sandbaglog")



const MAX_POSTS: = 5
const POST_REACH: = 3.4

const SPACING_MAX: = 3.9



const SAME_FRONT_COS: = 0.34





const POST_OFF: = 0.48
const SETBACK: = 0.06

const DEPTH_T: = 0.56
const TOP: = 0.57






const SILL: = 0.06
const LINTEL: = 0.44

const THROAT_HW: = 0.3
const MOUTH_HW: = 0.55
const THROAT_Z: = 0.26

const END: = 0.95

const PLANK_H: = 0.045


const BAG: = Sandbags.BAG


const SINK: = 0.02

var game: Node = null
var team: = 0
var site_cell: = Vector2i(-9999, -9999)
var built: = false
var progress: = 0.0

var posts: Array = []
var rect: = Rect2()
var _xf: Array[Transform3D] = []
var _inv: Array[Transform3D] = []
var _hl: = PackedFloat32Array()
var _hr: = PackedFloat32Array()
var _body: StaticBody3D = null
var _view: Node3D = null
var _shown: = -1.0
var _slots: Array[CoverPoint] = []






static func fit(g: Node, at: Vector3) -> Dictionary:
	var res: = {"ok": false, "why": "NOT ON A DUG FIRE TRENCH", "posts": []}
	var tr = g.get("trench") if g != null else null
	if tr == null or tr.runs == null:
		return res
	var cands: Array = []
	for cp in tr.slots:
		if cp is CoverPoint and cp.kind == CoverPoint.Kind.TRENCH and not cp.window\
		and tr._run_slots.has(cp):
			cands.append(cp)
	var p0: CoverPoint = null
	var best: = POST_REACH
	for cp: CoverPoint in cands:
		var d: = Vector2(cp.position.x - at.x, cp.position.z - at.z).length()
		if d < best:
			best = d
			p0 = cp
	if p0 == null:
		return res
	var n0: = Vector3(p0.normal.x, 0.0, p0.normal.z).normalized()
	var t0: = n0.cross(Vector3.UP).normalized()


	var line: Array = []
	for cp: CoverPoint in cands:
		var nf: = Vector3(cp.normal.x, 0.0, cp.normal.z).normalized()
		if nf.dot(n0) < SAME_FRONT_COS:
			continue
		var off: = cp.position - p0.position
		off.y = 0.0
		if off.length() > SPACING_MAX * float(MAX_POSTS):
			continue
		line.append([off.dot(t0), cp])
	line.sort_custom( func(a, b): return float(a[0]) < float(b[0]))
	var i0: = 0
	for i in line.size():
		if line[i][1] == p0:
			i0 = i
	var near: = func(i: int, j: int) -> bool:
		return Vector2((line[i][1] as CoverPoint).position.x - (line[j][1] as CoverPoint).position.x, 
			(line[i][1] as CoverPoint).position.z - (line[j][1] as CoverPoint).position.z).length()\
			< SPACING_MAX
	var lo: = i0
	var hi: = i0
	while hi - lo + 1 < MAX_POSTS:
		var grew: = false
		if hi + 1 < line.size() and near.call(hi + 1, hi):
			hi += 1
			grew = true
		if hi - lo + 1 < MAX_POSTS and lo - 1 >= 0 and near.call(lo - 1, lo):
			lo -= 1
			grew = true
		if not grew:
			break
	var out: Array = []
	for i in range(lo, hi + 1):
		var cp: CoverPoint = line[i][1]
		if tr._under_bunker(cp.position) or tr.parapet_at(cp.position) != null:
			res.why = "SANDBAGS OR A BUNKER ARE HERE"
			return res
		out.append([cp.position, cp.normal])

	for pr in out:
		var pos: Vector3 = pr[0]
		var o: = - Vector3((pr[1] as Vector3).x, 0.0, (pr[1] as Vector3).z).normalized()
		for z: float in [0.15, 0.45]:
			var q: = Vector3(pos.x, 0.0, pos.z) + o * (POST_OFF + SETBACK + z)
			if tr.contains_point(q) or tr._box_near(q, 0.05) or tr.works.has(tr.cell_of(q)):
				res.why = "NO ROOM ON THE EDGE"
				return res

		var mid: = Vector3(pos.x, 0.0, pos.z) + o * (POST_OFF + SETBACK + DEPTH_T * 0.5)
		if tr.gun_near(mid, 2.4):
			res.why = "A GUN IS HERE"
			return res
	res.ok = true
	res.why = ""
	res.posts = out
	return res



static func pack(f: Dictionary) -> PackedVector3Array:
	var a: = PackedVector3Array()
	for pr in f.get("posts", []):
		a.append(pr[0])
		a.append(pr[1])
	return a


static func unpack(a: PackedVector3Array) -> Dictionary:
	var posts: Array = []
	for i in range(0, a.size() - 1, 2):
		posts.append([a[i], a[i + 1]])
	return {"ok": not posts.is_empty(), "posts": posts}



static func stands(f: Dictionary) -> Array:
	var out: Array = []
	for pr in f.get("posts", []):
		out.append(pr[0])
	return out




func setup(g: Node, in_team: int, f: Dictionary) -> void :
	game = g
	team = in_team
	posts = f.get("posts", [])
	name = "SandbagParapet"
	_frames()
	_view = Node3D.new()
	_view.name = "bags"
	add_child(_view)
	_show(progress)



func _frames() -> void :
	_xf.clear()
	_inv.clear()
	_hl.clear()
	_hr.clear()
	var n: = posts.size()
	var r: = Rect2()
	for i in n:
		var pos: Vector3 = posts[i][0]
		var nn: Vector3 = posts[i][1]
		var out: = - Vector3(nn.x, 0.0, nn.z).normalized()
		var x: = Vector3.UP.cross(out).normalized()
		var deck: float = pos.y + TrenchNet.DEPTH
		var o: = Vector3(pos.x, deck, pos.z) + out * (POST_OFF + SETBACK)
		var xf: = Transform3D(Basis(x, Vector3.UP, out), o)
		_xf.append(xf)
		_inv.append(xf.affine_inverse())
	for i in n:
		var l: = END
		var rr: = END
		if i > 0:
			l = absf((_inv[i] * _xf[i - 1].origin).x) * 0.5
		if i < n - 1:
			rr = absf((_inv[i] * _xf[i + 1].origin).x) * 0.5
		_hl.append(maxf(l, MOUTH_HW + 0.1))
		_hr.append(maxf(rr, MOUTH_HW + 0.1))
		for cx: float in [ - _hl[i], _hr[i]]:
			for cz: float in [0.0, DEPTH_T]:
				var w: = _xf[i] * Vector3(cx, 0.0, cz)
				var q: = Rect2(w.x, w.z, 0.0, 0.0)
				r = q if r.size == Vector2.ZERO and r.position == Vector2.ZERO else r.merge(q)
	rect = r



func set_progress(f: float) -> void :
	progress = clampf(f, 0.0, 1.0)
	_show(progress)


func _show(f: float) -> void :
	if _view == null or is_equal_approx(f, _shown):
		return
	_shown = f
	for c in _view.get_children():
		_view.remove_child(c)
		c.queue_free()
	var batch: = BoxBatch.new()
	var mats: = [StructureMat.mat("sandbag"), StructureMat.mat("sandbag_2")]
	var rng: = RandomNumberGenerator.new()
	var anchor: Vector3 = posts[0][0] if not posts.is_empty() else Vector3.ZERO
	rng.seed = hash(int(anchor.x * 97.0) + int(anchor.z * 193.0) * 7919)
	var courses: = int(round(TOP / BAG.y))
	var lift: = float(courses) * f
	var inv: = global_transform.affine_inverse() if is_inside_tree() else Transform3D.IDENTITY
	for i in _xf.size():
		var xf: Transform3D = _xf[i]
		for c in courses:
			var have: = clampf(lift - float(c), 0.0, 1.0)
			if have <= 0.0:
				break
			var y0: = BAG.y * float(c)
			var in_slit: = y0 + BAG.y > SILL + 0.01 and y0 < LINTEL

			var runs: = [[ - _hl[i], _hr[i]]] if not in_slit\
			else [[ - _hl[i], - MOUTH_HW], [MOUTH_HW, _hr[i]]]
			for seg in runs:
				var a: = float(seg[0])
				var b: = float(seg[1])
				var length: = b - a
				if length < 0.12:
					continue
				var per: = maxi(1, int(round(length / BAG.x)))
				var step: = length / float(per)
				var lap: = 0.0 if (c + i) % 2 == 0 else step * 0.5
				for k in per:
					var along: = a + lap + step * (float(k) + 0.5)
					if along > b - step * 0.25:
						along = b - step * 0.5
					if have < 1.0 and rng.randf() > have:
						continue
					var at: = Vector3(along + rng.randf_range( - Sandbags.JITTER_XZ, Sandbags.JITTER_XZ), 
						BAG.y * (float(c) + 0.5) - SINK + rng.randf_range( - Sandbags.JITTER_Y, Sandbags.JITTER_Y), 
						DEPTH_T * 0.5 + rng.randf_range( - Sandbags.JITTER_XZ, Sandbags.JITTER_XZ))
					var wb: = xf.basis * Basis(Vector3.UP, rng.randf_range( - Sandbags.JITTER_YAW, 
						Sandbags.JITTER_YAW))
					batch.add(inv * (xf * at), Vector3(minf(step, BAG.x) * 1.04, BAG.y, DEPTH_T), 
						mats[(k + c) % 2], inv.basis * wb, true, Sandbags.BAG_CHAMFER)


			if in_slit:
				for sgn: float in [-1.0, 1.0]:
					var cx: = sgn * (THROAT_HW + MOUTH_HW) * 0.5
					var cat: = Vector3(cx, BAG.y * (float(c) + 0.5) - SINK, THROAT_Z * 0.5)
					batch.add(inv * (xf * cat), Vector3(MOUTH_HW - THROAT_HW + 0.04, BAG.y, 
						THROAT_Z + 0.02), mats[c % 2], inv.basis * xf.basis, true, 
						Sandbags.BAG_CHAMFER * 0.8)


		if lift >= float(courses) - 0.01:
			var pat: = Vector3(0.0, LINTEL - PLANK_H * 0.5, DEPTH_T * 0.5)
			batch.add(inv * (xf * pat), Vector3(MOUTH_HW * 2.0 + 0.24, PLANK_H, DEPTH_T + 0.06), 
				StructureMat.mat("plank"), inv.basis * xf.basis, true, 0.0)
			var lat: = Vector3(0.0, (LINTEL + TOP) * 0.5, DEPTH_T * 0.5)
			batch.add(inv * (xf * lat), Vector3(MOUTH_HW * 2.0 + 0.2, TOP - LINTEL, DEPTH_T), 
				mats[i % 2], inv.basis * xf.basis, true, Sandbags.BAG_CHAMFER * 0.7)
	batch.flush(_view)
	SnowCap.apply(_view, StructureMat.winter)





func raise() -> void :
	if built:
		return
	built = true
	set_progress(1.0)
	_build_physics()
	_make_slots()
	if game == null:
		return
	var tr = game.get("trench")
	if tr != null:
		tr.add_parapet(self)
	if game.has_method("rebuild_terrain_near"):
		game.rebuild_terrain_near(rect.grow(1.5), false)
	if log_on:
		print("[sandbags] raised at (%.1f, %.1f), %d loopholes" % [rect.get_center().x, 
			rect.get_center().y, _slots.size()])



func release() -> void :
	var tr = game.get("trench") if game != null and is_instance_valid(game) else null
	if tr != null and built:
		tr.drop_parapet(self)
	if _body != null and is_instance_valid(_body):
		_body.queue_free()
	_body = null
	var was: = built
	built = false
	_slots.clear()
	if was and game != null and is_instance_valid(game) and game.has_method("rebuild_terrain_near"):
		game.rebuild_terrain_near(rect.grow(1.5), false)


func _build_physics() -> void :
	_body = StaticBody3D.new()
	_body.name = "SandbagWalls"
	_body.collision_layer = Soldier.LAYER_WORLD
	_body.collision_mask = 0
	_body.set_meta("parapet", self)
	add_child(_body)
	var inv: = global_transform.affine_inverse()
	for i in _xf.size():
		var m: Transform3D = inv * _xf[i]
		var l: = - _hl[i]
		var r: = _hr[i]


		_shape(m, Vector3(l, 0.0, 0.0), Vector3( - THROAT_HW, TOP, THROAT_Z))
		_shape(m, Vector3(THROAT_HW, 0.0, 0.0), Vector3(r, TOP, THROAT_Z))
		_shape(m, Vector3(l, 0.0, THROAT_Z), Vector3( - MOUTH_HW, TOP, DEPTH_T))
		_shape(m, Vector3(MOUTH_HW, 0.0, THROAT_Z), Vector3(r, TOP, DEPTH_T))

		_shape(m, Vector3( - MOUTH_HW, 0.0, 0.0), Vector3(MOUTH_HW, SILL, DEPTH_T))
		_shape(m, Vector3( - MOUTH_HW, LINTEL - PLANK_H, 0.0), Vector3(MOUTH_HW, TOP, DEPTH_T))


		_shape(m, Vector3( - MOUTH_HW, SILL, 0.0), Vector3( - THROAT_HW, LINTEL - PLANK_H, THROAT_Z))
		_shape(m, Vector3(THROAT_HW, SILL, 0.0), Vector3(MOUTH_HW, LINTEL - PLANK_H, THROAT_Z))


func _shape(m: Transform3D, lo: Vector3, hi: Vector3) -> void :
	var size: = Vector3(absf(hi.x - lo.x), absf(hi.y - lo.y), absf(hi.z - lo.z))
	if size.x < 0.01 or size.y < 0.01 or size.z < 0.01:
		return
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.transform = m * Transform3D(Basis.IDENTITY, (lo + hi) * 0.5)
	_body.add_child(cs)




func _make_slots() -> void :
	_slots.clear()
	for i in posts.size():
		var pos: Vector3 = posts[i][0]
		var nn: Vector3 = posts[i][1]
		var xf: Transform3D = _xf[i]
		var out: = xf.basis.z
		var cp: = CoverPoint.new()
		cp.position = pos
		cp.normal = nn
		cp.kind = CoverPoint.Kind.TRENCH
		cp.half_width = 0.45
		cp.window = true
		var sill_in: = xf * Vector3(0.0, SILL, 0.0)
		cp.brace_at = sill_in - out * 0.04
		cp.mount_at = cp.brace_at
		cp.mass_lip = sill_in
		cp.mass_crown = xf * Vector3(0.0, SILL, DEPTH_T)
		cp.mass_depth = DEPTH_T
		_slots.append(cp)


func loopholes() -> Array[CoverPoint]:
	return _slots if built else ([] as Array[CoverPoint])



func covers_post(p: Vector3) -> bool:
	for pr in posts:
		var q: Vector3 = pr[0]
		if Vector2(q.x - p.x, q.z - p.z).length() < 0.8:
			return true
	return false







func near_bags(p: Vector3, r: float) -> bool:
	var mids: = PackedVector2Array()
	for pr in posts:
		var pos: Vector3 = pr[0]
		var o: = - Vector3((pr[1] as Vector3).x, 0.0, (pr[1] as Vector3).z).normalized()
		var m: = Vector3(pos.x, 0.0, pos.z) + o * (POST_OFF + SETBACK + DEPTH_T * 0.5)
		mids.append(Vector2(m.x, m.z))
	if mids.is_empty():
		return false
	var q: = Vector2(p.x, p.z)
	var reach: = r + DEPTH_T * 0.5 + 0.1
	if mids.size() == 1:
		return q.distance_to(mids[0]) < reach + END

	var a: = mids[0] + (mids[0] - mids[1]).normalized() * END
	var b: = mids[mids.size() - 1] + (mids[mids.size() - 1] - mids[mids.size() - 2]).normalized() * END
	var line: = PackedVector2Array([a])
	line.append_array(mids)
	line.append(b)
	for i in line.size() - 1:
		if Geometry2D.get_closest_point_to_segment(q, line[i], line[i + 1]).distance_to(q) < reach:
			return true
	return false




func bars(p: Vector2, slack: float) -> bool:
	if not built:
		return false
	var q: = Vector3(p.x, 0.0, p.y)
	var n: = _xf.size()
	for i in n:
		var l: = _inv[i] * Vector3(q.x, _xf[i].origin.y, q.z)
		var x0: = ( - _hl[i] + slack) if i == 0 else - _hl[i] - 0.02
		var x1: = (_hr[i] - slack) if i == n - 1 else _hr[i] + 0.02
		if l.x >= x0 and l.x <= x1 and l.z >= - (SETBACK + 0.55) and l.z <= DEPTH_T + 0.2:
			return true
	return false



func nav_blocks() -> Array:
	var out: Array = []
	if not built:
		return out
	for i in _xf.size():
		var c: = ( - _hl[i] + _hr[i]) * 0.5
		out.append({"at": _xf[i] * Vector3(c, 0.0, DEPTH_T * 0.5), "basis": _xf[i].basis, 
			"size": Vector3(_hl[i] + _hr[i], 1.0, DEPTH_T + 0.1)})
	return out



func roofed(_feet: Vector3) -> bool:
	return false


func shields(_feet: Vector3, _burst: Vector3) -> bool:
	return false


func _exit_tree() -> void :
	var tr = game.get("trench") if game != null and is_instance_valid(game) else null
	if tr != null and is_instance_valid(tr):
		tr.parapets.erase(self)
		if tr.runs != null:
			tr.runs.roof_off(self)
