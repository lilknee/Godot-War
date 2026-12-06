class_name Terraces
extends Node3D


























static var cur: TerraceSet = null

static var on: = false
static var off: = UserArgs.args.has("--noterraces")
static var staged: = UserArgs.args.has("--terracetest")

const FACE_HW: = 0.35

const TILE_M: = 3.66

const ROWS: = 14
const SINK: = 0.4

const COL_M: = 1.6
const ROCK_SHAPES: = 8
const CHUNK: = 96.0








const BATTER: = 5.6
const BATTER_VAR: = Vector2(0.8, 1.34)
const FOOT: = 7.8
const BATTER_TAPER: = 7.0
const TALUS_TOP: = 0.45


const TALUS_P: = 1.8

const SPREAD_SLOPE: = 0.5

const LIP_IN: = 2.5

static var old_ramp_scree: = UserArgs.args.has("--oldrampscree")

var rock: TerraceSet = null
var arena: Node = null
var body: StaticBody3D = null
var faces_built: = 0
var verts: = 0
var rocks: = 0
var covers: = 0
var build_ms: = 0.0
var _rock_meshes: Array[Mesh] = []
var _rock_mat: Material = null

var _rock_mats: Array = []

var _kit: = false



var ground_mat: ShaderMaterial = null
static var _rg_shader: Shader = null
var kit_walls: = 0
var _rock_xf: = {}

var ruins: HillRuins = null

var _nav: = []




static func adopt(ts: TerraceSet, half: float) -> void :
	cur = null
	on = false
	if ts == null or ts.terraces.is_empty() or off:
		release_idle()
		return
	cur = ts
	cur.build_raster(half + 6.0)
	on = true


static func clear() -> void :
	cur = null
	on = false








static var old_rock_kept: = UserArgs.args.has("--oldrockkept")
static var released: = 0


static func release_idle() -> void :
	if old_rock_kept:
		return
	if _face_mats.is_empty() and _top_mats.is_empty() and not CliffKit.loaded():
		return
	_face_mats.clear()
	_top_mats.clear()
	CliffKit.release()
	released += 1
	print("[terraces] no rock on this map: the cliffs' scans and the kit's meshes let go")



static func y_at(p: Vector3) -> float:
	return cur.y_at(Vector2(p.x, p.z)) if on else 0.0



static func level_at(p: Vector3) -> int:
	return cur.level_at(Vector2(p.x, p.z)) if on else 0






static func ground_on(p: Vector3, from: Vector3) -> Vector3:
	if not on:
		return Vector3(p.x, 0.0, p.z)
	var want: = level_at(from)
	var q: = p
	for _i in 6:
		if level_at(q) == want:
			break
		q = q.lerp(from, 0.5)
	return Vector3(q.x, y_at(q), q.z)



static func rock_near(p: Vector3, pad: = 0.0) -> bool:
	return on and cur.rock_near(Vector2(p.x, p.z), pad + FOOT)






static func rect_on_rock(r: Rect2, pad: = 0.0) -> bool:
	if not on:
		return false
	if not cur.rock_near(r.get_center(), pad + FOOT + r.size.length() * 0.5):
		return false
	if UserArgs.args.has("--oldrockrect"):
		return true
	var nx: = maxi(1, int(ceil(r.size.x / 3.0)))
	var ny: = maxi(1, int(ceil(r.size.y / 3.0)))
	var sx: = r.size.x / float(nx)
	var sy: = r.size.y / float(ny)
	var reach: = pad + FOOT + Vector2(sx, sy).length() * 0.5
	for j in ny:
		for i in nx:
			if cur.rock_near(r.position + Vector2((float(i) + 0.5) * sx, (float(j) + 0.5) * sy), reach):
				return true
	return false





static func off_rock(p: Vector3) -> Vector3:
	if not on:
		return p
	var q0: = Vector2(p.x, p.z)
	if cur.clear_at(q0):
		return p
	var best: = p
	var best_r: = INF
	for k in 8:
		var d: = Vector2.from_angle(TAU * float(k) / 8.0)
		var r: = 3.0
		while r < best_r and r < 320.0:
			var q: = q0 + d * r

			if not cur.in_raster(q):
				break
			if cur.clear_at(q):
				best_r = r
				best = Vector3(q.x, 0.0, q.y)
				break
			r += 3.0
	return best





static func crosses_face(a: Vector3, b: Vector3) -> bool:
	if not on:
		return false
	var a2: = Vector2(a.x, a.z)
	var b2: = Vector2(b.x, b.z)
	var n: = maxi(1, int(ceil(a2.distance_to(b2))))
	var prev: = cur.y_at(a2)
	for i in range(1, n + 1):
		var y: = cur.y_at(a2.lerp(b2, float(i) / float(n)))
		if absf(y - prev) > Vehicle.FACE_STEP:
			return true
		prev = y
	return false



static func on_ramp(p: Vector3) -> bool:
	return on and cur.ramp_at(Vector2(p.x, p.z)) != null




static func near_ramp(p: Vector3, pad: float) -> bool:
	return on and cur.ramp_near(Vector2(p.x, p.z), pad)






static func hull_ground(p: Vector3) -> Vector3:
	if not on:
		return p
	var q: = Vector2(p.x, p.z)
	if _hull_ok(q):
		return Vector3(p.x, 0.0, p.z)

	var best: = off_rock(p)
	var best_r: = Vector2(best.x, best.z).distance_to(q)
	for k in 16:
		var d: = Vector2.from_angle(TAU * float(k) / 16.0)
		var r: = 2.0
		while r < best_r:
			var c: = q + d * r
			if not cur.in_raster(c):
				break
			if _hull_ok(c):
				best_r = r
				best = Vector3(c.x, 0.0, c.y)
				break
			r += 2.0
	return best




static func _hull_ok(q: Vector2) -> bool:
	if cur.clear_at(q):
		return true
	var rp: = cur.ramp_at(q)
	if rp != null:
		return rp.hw >= TerraceSet.HULL_RAMP_HW
	return cur.top_clear(q) and cur.reachable(cur.terrace_at(q))





static func ray_ground(from: Vector3, dir: Vector3) -> Vector3:
	if not on or absf(dir.y) < 0.0001:
		return Vector3.INF
	for lv: int in [2, 1]:
		var y: = float(lv) * TerraceSet.STEP
		var t: = (y - from.y) / dir.y
		if t < 0.0:
			continue
		var p: = from + dir * t
		if cur.y_at(Vector2(p.x, p.z)) >= y - 0.05:
			return Vector3(p.x, y, p.z)
	return Vector3.INF




const REACH: = [1.0, 1.5, 1.9]
static var reach_k_arg: = _arg_f("--terracereach", -1.0)


static func reach_of(p: Vector3) -> float:
	if not on or p.y < TerraceSet.STEP - 1.2:
		return 1.0
	var lv: = clampi(level_at(p), 0, 2)

	if lv == 0 or p.y < float(lv) * TerraceSet.STEP - 1.2:
		return 1.0
	if reach_k_arg > 0.0:
		return 1.0 + (reach_k_arg - 1.0) * float(lv) * 0.5
	return float(REACH[lv])


static func _arg_f(name: String, plain: float) -> float:
	for a in UserArgs.args:
		if String(a).begins_with(name + "="):
			return float(String(a).get_slice("=", 1))
	return plain




static func keep_off(runs: Array) -> Array:
	if not on:
		return runs
	var out: Array = []
	for r: FrontWorks.Run in runs:
		var pad: = 2.5 + FOOT + (0.0 if r.closed else r.width * 0.5)
		var pts: PackedVector2Array = r.pts
		var any: = false
		for q in _walk(pts):
			if cur.rock_near(q, pad):
				any = true
				break
		if not any:
			out.append(r)
			continue
		if r.closed:
			continue

		var piece: = PackedVector2Array()
		for k in pts.size():
			var bad: = cur.rock_near(pts[k], pad)
			if k > 0 and not bad:
				for q in _walk(PackedVector2Array([pts[k - 1], pts[k]])):
					if cur.rock_near(q, pad):
						bad = true
						break
			if bad:
				if piece.size() >= 2:
					out.append(_run_like(r, piece))
				piece = PackedVector2Array()
				if not cur.rock_near(pts[k], pad):
					piece.append(pts[k])
			else:
				piece.append(pts[k])
		if piece.size() >= 2:
			out.append(_run_like(r, piece))
	return out


static func _walk(pts: PackedVector2Array) -> PackedVector2Array:
	var out: = PackedVector2Array()
	for i in pts.size():
		if i == 0:
			out.append(pts[0])
			continue
		var a: = pts[i - 1]
		var b: = pts[i]
		var n: = maxi(1, int(ceil(a.distance_to(b) / 2.0)))
		for k in range(1, n + 1):
			out.append(a.lerp(b, float(k) / float(n)))
	return out


static func _run_like(r: FrontWorks.Run, pts: PackedVector2Array) -> FrontWorks.Run:
	var n: = FrontWorks.Run.new()
	n.pts = pts
	n.width = r.width
	n.kind = r.kind
	n.team = r.team
	n.front = r.front
	n.closed = false
	return n





func nav_blocks() -> Array:
	if rock == null:
		return []
	if _nav.is_empty():
		_nav = _make_nav_blocks()
	return _nav


func _make_nav_blocks() -> Array:
	var out: Array = []
	for fr: Array in rock.face_runs():
		var run: PackedVector2Array = fr[0]
		var t: TerraceSet.Terrace = rock.terraces[int(fr[1])]


		var outs: = _run_normals(run)
		var mid: = PackedVector2Array()
		var hws: = PackedFloat32Array()
		for k in run.size():
			var bk: = _batter_at(t, run[k])
			mid.append(run[k] + outs[k] * (bk * 0.5))
			hws.append(FACE_HW + bk * 0.5)
		var r: = Rect2(mid[0], Vector2.ZERO)
		for q in mid:
			r = r.expand(q)
		out.append({"cliff": mid, "hw": FACE_HW + BATTER * BATTER_VAR.y * 0.5, "hws": hws, 
			"rect": r.grow(FACE_HW + FOOT + 1.5)})
	for rp in rock.ramps:
		var hull: = rp.hw >= TerraceSet.HULL_RAMP_HW


		for sg: float in [-1.0, 1.0]:
			var line: = PackedVector2Array()
			var hws: = PackedFloat32Array()
			var a0: = rp.a_at_rise(0.5)
			for kk in 7:
				var a: = lerpf(a0, rp.run, float(kk) / 6.0)
				var bank: = _reach_on_top(rp, rp.at(a, sg * rp.half_at(a)), rp.t_ch * sg, _bank_w(rp, a))
				line.append(rp.at(a, sg * (rp.half_at(a) + bank * 0.5)))
				hws.append(FACE_HW + bank * 0.5)
			var lr: = Rect2(line[0], Vector2.ZERO)
			for q in line:
				lr = lr.expand(q)

			out.append({"cliff": line, "hw": FACE_HW + _bank_w(rp, rp.run) * 0.5, "hws": hws, 
				"rect": lr.grow(FACE_HW + _bank_w(rp, rp.run) * 0.5 + 1.5)})



		var poly: = rp.slot()
		var vb: = Rect2(poly[0], Vector2.ZERO)
		for q in poly:
			vb = vb.expand(q)
		vb = vb.grow(_bank_w(rp, rp.run) + 2.0)
		var y: = vb.position.y
		while y < vb.end.y:
			var x: = vb.position.x
			while x < vb.end.x:
				var cq: = Vector2(x + 2.0, y + 2.0)


				var lane: = hull and _square_in_lane(rp, x, y)
				if rp.contains(cq, _bank_w(rp, clampf(rp.along(cq), 0.0, rp.run)) + 3.0) and not lane:
					out.append({"veh_only": Rect2(x, y, 4.0, 4.0)})
				x += 4.0
			y += 4.0
		if hull:
			out.append_array(_lane_carves(rp))
	return out



static func _square_in_lane(rp: TerraceSet.Ramp, x: float, y: float) -> bool:
	for dy: float in [0.0, 2.0, 4.0]:
		for dx: float in [0.0, 2.0, 4.0]:
			if _in_lane(rp, Vector2(x + dx, y + dy)):
				return true
	return false







const LANE_ON: = 8.0

static func _lane_carves(rp: TerraceSet.Ramp) -> Array:
	var hf: = rp.half_at(0.0) - 1.0
	var hh: = rp.hw - 1.0
	var poly: = PackedVector2Array([rp.at(-3.0, - hf), rp.at(rp.run, - hh), rp.head - rp.t_ch * hh - rp.n_out * LANE_ON, 
		rp.head + rp.t_ch * hh - rp.n_out * LANE_ON, rp.at(rp.run, hh), rp.at(-3.0, hf)])
	return [{"ramp_lane": poly}]







static func _in_lane(rp: TerraceSet.Ramp, q: Vector2) -> bool:
	var v: = rp.v_of(q)
	if v > rp.run_perp + 3.0:
		return false
	if absf(rp.u_of(q)) <= rp.half_at(clampf(rp.along(q), 0.0, rp.run)) - 1.0:
		return true


	return v < 0.5 and absf((q - rp.head).dot(rp.t_ch)) <= rp.hw - 1.0





func _bank_w(rp: TerraceSet.Ramp, a: float) -> float:
	return rp.rise(a) * BANK_K + 0.6




static func _flank_y(h: float, s: float) -> float:
	return h * (1.0 - smoothstep(0.0, 1.0, s))



static func _rag(x: float, z: float) -> float:
	return lerpf(BANK_RAG.x, BANK_RAG.y, 0.7 * _Profile._vn(x / 4.3 + 11.0, z / 4.3) + 0.3 * _Profile._vn(x / 1.6 - 3.0, z / 1.6 + 8.0))




func _reach_on_top(r: TerraceSet.Ramp, e: Vector2, way: Vector2, reach: float) -> float:
	var t: TerraceSet.Terrace = rock.terraces[r.terrace]
	if t.parent < 0:
		return reach
	var ol: = rock.terraces[t.parent].outline
	if _in_by(ol, e + way * reach, 1.5):
		return reach
	var lo: = 0.0
	var hi: = reach
	for _i in 8:
		var mid: = (lo + hi) * 0.5
		if _in_by(ol, e + way * mid, 1.5):
			lo = mid
		else:
			hi = mid
	return maxf(lo, 0.6)



static func _in_by(ol: PackedVector2Array, p: Vector2, margin: float) -> bool:
	if not Geometry2D.is_point_in_polygon(p, ol):
		return false
	var n: = ol.size()
	for i in n:
		if p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p, ol[i], ol[(i + 1) % n])) < margin * margin:
			return false
	return true




func _batter_at(t: TerraceSet.Terrace, p: Vector2) -> float:
	var b: = BATTER * lerpf(BATTER_VAR.x, BATTER_VAR.y, _Profile._vn(p.x / 19.0 + 3.1, p.y / 19.0 - 1.7))
	for ri in t.ramps:
		var r: TerraceSet.Ramp = rock.ramps[ri]
		if r.lip.size() >= 2:
			var d: = p.distance_to(Geometry2D.get_closest_point_to_segment(p, r.lip[0], r.lip[r.lip.size() - 1]))
			b *= smoothstep(0.5, 0.5 + BATTER_TAPER, d)
	return b



static func _run_normals(pts: PackedVector2Array) -> PackedVector2Array:
	var m: = pts.size()
	var closed: = m > 2 and pts[0].distance_to(pts[m - 1]) < 0.01
	var outs: = PackedVector2Array()
	for k in m:
		var e0: = Vector2.ZERO
		var e1: = Vector2.ZERO
		if k > 0:
			e0 = pts[k] - pts[k - 1]
		elif closed:
			e0 = pts[0] - pts[m - 2]
		if k < m - 1:
			e1 = pts[k + 1] - pts[k]
		elif closed:
			e1 = pts[1] - pts[0]
		var o: = Vector2(e0.y, - e0.x).normalized() + Vector2(e1.y, - e1.x).normalized()
		outs.append(o.normalized() if o.length_squared() > 1e-06 else Vector2(e0.y + e1.y, - e0.x - e1.x).normalized())
	return outs





func build(a: Node) -> void :
	var t0: = Time.get_ticks_usec()
	arena = a
	rock = cur
	if rock == null:
		return
	name = "Terraces"
	body = StaticBody3D.new()
	body.name = "Rock"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	var style: = int(a.get("style"))
	var face_mat: = _face_material(style)

	var ground: Material = a.call("ground_material") if a.has_method("ground_material") else null
	var top_mat: = _top_material(style, ground)
	ground_mat = _ground_material(ground, style)
	var top_draw: Material = ground_mat if ground_mat != null else top_mat
	_rock_mat = _rock_material(style)
	_kit = CliffKit.available()
	if _kit:
		for m in CliffKit.boulder_meshes():
			_rock_meshes.append(m)
		_rock_mats = CliffKit.boulder_materials(style)
	else:
		for i in ROCK_SHAPES:
			_rock_meshes.append(DesertVillages._block_mesh(49439 + i * 7919))
	var runs: = rock.face_runs()
	for t in rock.terraces:
		_top(t, top_draw)
		var mine: Array = []
		for fr: Array in runs:
			if int(fr[1]) == t.id:
				mine.append(fr[0])
		_faces(t, mine, face_mat)
		_rock_collider(t)
		faces_built += 1
		if CampaignBuild.timing:
			await CampaignBuild.point(&"terraces")


	_ramps(ground_mat if ground_mat != null else (ground if ground is ShaderMaterial else top_mat))


	if not rock.sites.is_empty() and not HillRuins.off:
		ruins = HillRuins.new()
		add_child(ruins)
		ruins.build(arena, rock)

		if arena.get("skin") == null:
			ruins.bind_stone(null)
	_lay_rocks(runs)
	_commit_rocks()


	if _kit and UserArgs.args.has("--cliffwalls"):
		kit_walls = CliffKit.lay_walls(self, style)
	build_ms = float(Time.get_ticks_usec() - t0) * 0.001
	print("[terraces] %s" % summary())


func summary() -> String:
	if rock == null:
		return "no rock"
	return "%s; %d verts, %d rocks (%d cover), %d walls of rock, %.0f ms%s" % [rock.summary(), verts, rocks, covers, 
		kit_walls, build_ms, ("; " + ruins.summary()) if ruins != null else ""]



func bind_stone(skin: Node) -> void :
	if ruins != null:
		ruins.bind_stone(skin)

		RuinApron.bind(arena, rock)




func _cover_shape(id: int, base: Vector3, size: Vector3) -> void :
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.position = base + Vector3(0.0, size.y * 0.5, 0.0)
	body.add_child(cs)
	arena.boxes[id]["shape"] = cs



func _kept_clear(p: Vector2, pad: float) -> bool:
	for st: HillSites.Site in rock.sites:

		var r: Rect2 = Rect2(st.centre - st.space, st.space * 2.0) if st.village else st.rect()
		if r.grow(pad + 1.2).has_point(p):
			return true
	var f = arena.get("field") if arena != null else null
	if f is RoadField and (f as RoadField).distance_at(Vector3(p.x, 0.0, p.y)) < 6.5 + pad * 2.0:
		return true
	return false




func _top(t: TerraceSet.Terrace, mat: Material) -> void :
	var y: = t.top_y()
	var ol: = t.outline
	var n: = ol.size()



	var ins: = PackedVector2Array()
	var nrm: = _run_normals(_closed(ol))



	var inner: = PackedInt32Array()
	for share: float in [1.0, 0.5, 0.25]:
		ins.clear()
		for k in n:
			ins.append(ol[k] - nrm[k] * LIP_IN * share)
		inner = Geometry2D.triangulate_polygon(ins)
		if not inner.is_empty():
			break
	var v: = PackedVector3Array()
	var cols: = PackedColorArray()
	var ids: = PackedInt32Array()



	var g: = 1.0 if mat == ground_mat and ground_mat != null else 0.0
	if inner.is_empty():
		var idx: = Geometry2D.triangulate_polygon(ol)
		if idx.is_empty():
			return


		var lip_k: = 0.7 if _half_width(ol) < LIP_IN * 2.0 else 0.0
		for k in n:
			v.append(Vector3(ol[k].x, y, ol[k].y))
			cols.append(Color(lip_k * _lip_stone(t, k), g, 0, 1))
		ids = idx
	else:
		for k in n:
			v.append(Vector3(ol[k].x, y, ol[k].y))
			cols.append(Color(_lip_stone(t, k), g, 0, 1))
		for q in ins:
			v.append(Vector3(q.x, y, q.y))
			cols.append(Color(0, g, 0, 1))
		for k in n:
			var k2: = (k + 1) % n
			ids.append_array([k, k2, n + k2, k, n + k2, n + k])
		for k in range(0, inner.size(), 3):
			ids.append_array([n + inner[k], n + inner[k + 1], n + inner[k + 2]])

	for k in range(0, ids.size(), 3):
		var a: = v[ids[k]]
		var b: = v[ids[k + 1]]
		var c: = v[ids[k + 2]]
		if (b - a).cross(c - a).y > 0.0:
			var tmp: = ids[k + 1]
			ids[k + 1] = ids[k + 2]
			ids[k + 2] = tmp
	var nm: = PackedVector3Array()
	nm.resize(v.size())
	nm.fill(Vector3.UP)
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = nm
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_INDEX] = ids
	var m: = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi: = MeshInstance3D.new()
	mi.name = "Top%d" % t.id
	mi.mesh = m
	mi.material_override = mat
	add_child(mi)
	verts += v.size()





static func _half_width(ol: PackedVector2Array) -> float:
	var n: = ol.size()
	if n < 3:
		return 0.0
	var area: = 0.0
	var run: = 0.0
	for k in n:
		var a: = ol[k]
		var b: = ol[(k + 1) % n]
		area += a.x * b.y - b.x * a.y
		run += a.distance_to(b)
	return absf(area) / maxf(run, 0.001)


static func _lip_stone(t: TerraceSet.Terrace, k: int) -> float:
	var n: = t.open.size()
	if n == 0:
		return 1.0
	return 0.0 if t.open[k % n] == 1 or t.open[(k - 1 + n) % n] == 1 else 1.0




func _ramp_sand(t: TerraceSet.Terrace, p: Vector2) -> float:
	var best: = 0.0
	for ri in t.ramps:
		var r: TerraceSet.Ramp = rock.ramps[ri]
		if not r.contains(p, _bank_w(r, r.run) * BANK_RAG.y + 6.0):
			continue
		var a: = clampf(r.along(p), 0.0, r.run)
		var du: = maxf(absf(r.u_of(p)) - r.half_at(a), 0.0)
		var dv: = maxf(r.lip_v_min - r.v_of(p), 0.0) + maxf(r.v_of(p) - r.run_perp, 0.0)
		var d: = sqrt(du * du + dv * dv) - _bank_w(r, a)
		best = maxf(best, 1.0 - smoothstep(0.0, 6.0, d))
	return best



static func _closed(ol: PackedVector2Array) -> PackedVector2Array:
	var c: = ol.duplicate()
	c.append(ol[0])
	var outs: = c
	return outs





class _Profile:
	var ledges: Array = []
	var cap: = 0.0
	var gully_l: = 12.0
	var gully_ph: = 0.0
	var seed: = 0

	func d(u: float, y01: float) -> float:
		var back: = 0.0
		for l: Array in ledges:
			var h: = float(l[0]) + 0.04 * sin(u / float(l[2]) + float(l[3]))
			back += float(l[1]) * smoothstep(h - 0.012, h + 0.035, y01)
		var cap_out: = smoothstep(0.88, 0.955, y01) * (back + cap)
		var g: = cos(TAU * u / gully_l + gully_ph + 0.9 * sin(u / 37.0 + gully_ph * 2.0))
		var gully: = -0.55 * pow(maxf(g, 0.0), 10.0) * (0.35 + 0.65 * y01) * (1.0 - smoothstep(0.9, 0.99, y01))
		var rough: = 0.16 * (_vn(u * 0.42, y01 * 9.0 + float(seed & 63)) - 0.5) * 2.0
		var foot: = 0.14 * (1.0 - smoothstep(0.0, 0.12, y01))
		return clampf( - back + cap_out + gully + rough * (1.0 - smoothstep(0.93, 1.0, y01)) + foot, -1.0, 0.24)

	static func _vn(x: float, y: float) -> float:
		var ix: = floorf(x)
		var iy: = floorf(y)
		var fx: = x - ix
		var fy: = y - iy
		fx = fx * fx * (3.0 - 2.0 * fx)
		fy = fy * fy * (3.0 - 2.0 * fy)
		var a: = _h(ix, iy)
		var b: = _h(ix + 1.0, iy)
		var c: = _h(ix, iy + 1.0)
		var e: = _h(ix + 1.0, iy + 1.0)
		return lerpf(lerpf(a, b, fx), lerpf(c, e, fx), fy)

	static func _h(x: float, y: float) -> float:
		return float(absi(hash(Vector2i(int(x), int(y)))) % 10007) / 10007.0


func _profile_for(t: TerraceSet.Terrace) -> _Profile:
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(t.id * 7919 + 17) ^ 24286
	var p: = _Profile.new()
	p.seed = rng.randi()
	var count: = rng.randi_range(2, 3)
	var hs: = [rng.randf_range(0.22, 0.32), rng.randf_range(0.48, 0.6), rng.randf_range(0.72, 0.8)]
	for k in count:
		p.ledges.append([hs[k], rng.randf_range(0.14, 0.3), rng.randf_range(11.0, 23.0), rng.randf() * TAU])
	p.cap = rng.randf_range(0.04, 0.14)
	p.gully_l = rng.randf_range(8.5, 15.0)
	p.gully_ph = rng.randf() * TAU
	return p



func _faces(t: TerraceSet.Terrace, runs: Array, mat: Material) -> void :
	var prof: = _profile_for(t)
	var lo: = t.base_y() - SINK
	var hi: = t.top_y()
	var span: = hi - t.base_y()
	var v: = PackedVector3Array()
	var nm: = PackedVector3Array()
	var tg: = PackedFloat32Array()
	var uv: = PackedVector2Array()
	var col: = PackedColorArray()
	var ids: = PackedInt32Array()


	var wcol: = PackedColorArray()
	var ids_t: = PackedInt32Array()
	var upw: = PackedFloat32Array()
	var split_r: = ROWS
	for r in ROWS + 1:
		if (lerpf(lo, hi, float(r) / float(ROWS)) - t.base_y()) / span >= TALUS_TOP:
			split_r = r
			break
	var on_top: = t.parent >= 0
	var u0: = float(t.id) * 37.3
	for run: PackedVector2Array in runs:
		var pts: = _resample(run)
		var m: = pts.size()
		if m < 2:
			continue
		var closed: = run.size() > 2 and run[0].distance_to(run[run.size() - 1]) < 0.01

		var outs: = PackedVector2Array()
		for k in m:
			var e0: = Vector2.ZERO
			var e1: = Vector2.ZERO
			if k > 0:
				e0 = pts[k] - pts[k - 1]
			elif closed:
				e0 = pts[0] - pts[m - 2]
			if k < m - 1:
				e1 = pts[k + 1] - pts[k]
			elif closed:
				e1 = pts[1] - pts[0]
			var o: = Vector2(e0.y, - e0.x).normalized() + Vector2(e1.y, - e1.x).normalized()
			outs.append(o.normalized() if o.length_squared() > 1e-06 else Vector2(e0.y + e1.y, - e0.x - e1.x).normalized())

		var eased_o: = outs.duplicate()
		for k in m:
			var acc: = Vector2.ZERO
			for dk in range(-2, 3):
				var kk: = k + dk
				if kk >= 0 and kk < m:
					acc += outs[kk] * (1.0 if dk == 0 else 0.6)
			if acc.length_squared() > 1e-06:
				eased_o[k] = acc.normalized()
		outs = eased_o


		var bks: = PackedFloat32Array()
		for k in m:
			var bk0: = _batter_at(t, pts[k])
			if k > 0 and k < m - 1:
				var e0: = pts[k] - pts[k - 1]
				var e1: = pts[k + 1] - pts[k]
				var turn: = e0.angle_to(e1)

				if turn < -0.01:
					bk0 = minf(bk0, 0.45 * (e0.length() + e1.length()) * 0.5 / absf(turn))
			bks.append(bk0)
		for _pass in 3:
			var eased: = bks.duplicate()
			for k in range(1, m - 1):
				eased[k] = minf(bks[k], (bks[k - 1] + bks[k] * 2.0 + bks[k + 1]) * 0.25)
			bks = eased



		for k in range(1, m):
			bks[k] = minf(bks[k], bks[k - 1] + SPREAD_SLOPE * pts[k].distance_to(pts[k - 1]))
		for k in range(m - 2, -1, -1):
			bks[k] = minf(bks[k], bks[k + 1] + SPREAD_SLOPE * pts[k].distance_to(pts[k + 1]))
		var base: = v.size()
		var u: = u0
		for k in m:
			if k > 0:
				u += pts[k].distance_to(pts[k - 1])
			var o: = outs[k]
			var along: = (pts[mini(k + 1, m - 1)] - pts[maxi(k - 1, 0)]).normalized()
			var bk: = bks[k]
			var prev_d: = INF
			for r in ROWS + 1:
				var y: = lerpf(lo, hi, float(r) / float(ROWS))
				var y01: = clampf((y - t.base_y()) / span, 0.0, 1.0)
				var d: = prof.d(u, y01) if r > 0 and r < ROWS else (0.0 if r == ROWS else 0.12)


				var tal: = clampf((TALUS_TOP - y01) / TALUS_TOP, 0.0, 1.0)
				if r == 0:

					d = bk + 0.15
				elif tal > 0.0:
					d *= 0.3
					d += bk * pow(tal, TALUS_P) + 0.35 * (_Profile._vn(u * 0.31, y01 * 5.0 + 3.0) - 0.5) * tal



					d = minf(d, prev_d - 0.03)
				elif r == split_r:

					d = minf(d, prev_d)
				prev_d = d
				var q: = pts[k] + o * d
				v.append(Vector3(q.x, y, q.y))
				uv.append(Vector2(u / TILE_M, - (y - t.base_y()) / TILE_M))

				var ao: = lerpf(0.58, 1.0, smoothstep(0.0, 1.6, y - t.base_y())) * clampf(1.0 + d * 0.32, 0.6, 1.06)
				col.append(Color(ao, y01, TerraceSet._hash01(int(u * 0.3) + t.id * 131), 1.0))
				var s01: = clampf(y01 / TALUS_TOP, 0.0, 1.0)
				var sand: = _ramp_sand(t, q)


				wcol.append(Color(0.0, (1.0 - smoothstep(0.0, 0.55, s01)) if on_top else 0.0, 
					smoothstep(0.3, 0.95, s01) * (1.0 - sand), 0.0))

				upw.append(1.0 if r <= 1 else (0.5 if r == 2 else 0.0))
				nm.append(Vector3(o.x, 0.0, o.y))
				tg.append_array([along.x, 0.0, along.y, 1.0])



		var rows: = ROWS + 1
		for k in m - 1:
			for r in ROWS:
				var a: = base + k * rows + r
				var b: = a + rows
				var c: = a + 1
				var e: = b + 1

				if ground_mat != null and r < split_r:
					ids_t.append_array([a, b, c, b, e, c])
				else:
					ids.append_array([a, b, c, b, e, c])
	if v.is_empty():
		return
	var all_ids: = ids.duplicate()
	all_ids.append_array(ids_t)
	_smooth_normals(v, nm, all_ids)
	if ground_mat != null:
		for i in nm.size():
			if upw[i] > 0.0:
				nm[i] = (nm[i] * (1.0 - upw[i]) + Vector3.UP * upw[i]).normalized()

	for i in nm.size():
		var n3: = nm[i]
		var t3: = Vector3(tg[i * 4], tg[i * 4 + 1], tg[i * 4 + 2])
		tg[i * 4 + 3] = 1.0 if n3.cross(t3).dot(Vector3.UP) >= 0.0 else -1.0
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = nm
	arr[Mesh.ARRAY_TANGENT] = tg
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_COLOR] = col
	arr[Mesh.ARRAY_INDEX] = ids
	var mesh: = ArrayMesh.new()
	if not ids.is_empty():
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		mesh.surface_set_material(mesh.get_surface_count() - 1, mat)

	if not ids_t.is_empty():
		var arr2: = arr.duplicate()
		arr2[Mesh.ARRAY_COLOR] = wcol
		arr2[Mesh.ARRAY_INDEX] = ids_t
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr2)
		mesh.surface_set_material(mesh.get_surface_count() - 1, ground_mat)
	var mi: = MeshInstance3D.new()
	mi.name = "Face%d" % t.id
	mi.mesh = mesh
	add_child(mi)
	verts += v.size()



static func _resample(run: PackedVector2Array) -> PackedVector2Array:
	var out: = PackedVector2Array()
	for i in run.size():
		if i == 0:
			out.append(run[0])
			continue
		var a: = run[i - 1]
		var b: = run[i]
		var steps: = maxi(1, int(ceil(a.distance_to(b) / COL_M)))
		for s in range(1, steps + 1):
			out.append(a.lerp(b, float(s) / float(steps)))
	return out



static func _smooth_normals(v: PackedVector3Array, nm: PackedVector3Array, ids: PackedInt32Array) -> void :
	var acc: = PackedVector3Array()
	acc.resize(v.size())
	acc.fill(Vector3.ZERO)
	for k in range(0, ids.size(), 3):
		var a: = ids[k]
		var b: = ids[k + 1]
		var c: = ids[k + 2]

		var f: = (v[c] - v[a]).cross(v[b] - v[a])
		acc[a] += f
		acc[b] += f
		acc[c] += f
	for i in v.size():
		var n: = acc[i]
		if n.length_squared() < 1e-10:
			continue
		n = n.normalized()

		if n.dot(nm[i]) < 0.0:
			n = - n
		nm[i] = n






func _rock_collider(t: TerraceSet.Terrace) -> void :
	var f: = PackedVector3Array()
	var idx: = Geometry2D.triangulate_polygon(t.outline)
	var y: = t.top_y()
	for k in range(0, idx.size(), 3):
		var a: = t.outline[idx[k]]
		var b: = t.outline[idx[k + 1]]
		var c: = t.outline[idx[k + 2]]
		f.append_array([Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(c.x, y, c.y)])
	var lo: = t.base_y() - 0.6
	var n: = t.outline.size()
	var nrm: = _run_normals(_closed(t.outline))
	var foot: = PackedVector2Array()
	for i in n:
		foot.append(t.outline[i] + nrm[i] * (_batter_at(t, t.outline[i]) * 1.06))
	for i in n:
		if t.open[i] == 1:
			continue
		var a: = t.outline[i]
		var b: = t.outline[(i + 1) % n]
		var fa: = foot[i]
		var fb: = foot[(i + 1) % n]
		var a0: = Vector3(fa.x, lo, fa.y)
		var b0: = Vector3(fb.x, lo, fb.y)


		var ym: = t.base_y() + (y - t.base_y()) * TALUS_TOP
		var yh: = t.base_y() + (y - t.base_y()) * TALUS_TOP * 0.5
		var hk: = pow(0.5, TALUS_P)
		var ah: = a.lerp(fa, hk / 1.06)
		var bh: = b.lerp(fb, hk / 1.06)
		var ah3: = Vector3(ah.x, yh, ah.y)
		var bh3: = Vector3(bh.x, yh, bh.y)
		var am: = Vector3(a.x, ym, a.y)
		var bm: = Vector3(b.x, ym, b.y)
		var a1: = Vector3(a.x, y, a.y)
		var b1: = Vector3(b.x, y, b.y)
		f.append_array([a0, b0, bh3, a0, bh3, ah3, ah3, bh3, bm, ah3, bm, am, am, bm, b1, am, b1, a1])
	var sh: = ConcavePolygonShape3D.new()
	sh.set_faces(f)
	sh.backface_collision = true
	var cs: = CollisionShape3D.new()
	cs.name = "Rock%d" % t.id
	cs.shape = sh
	body.add_child(cs)












const RAMP_ROWS: = 10
const BANK_ROWS: = 5
const BANK_K: = 2.0
const BANK_RAG: = Vector2(0.8, 1.2)

const TOE: = Vector2(2.5, 7.0)


func _ramps(mat: Material) -> void :
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var any: = false
	for r in rock.ramps:
		var m: = r.lip.size()
		if m < 2:
			continue
		any = true
		var faces: = PackedVector3Array()


		var grid: Array[PackedVector3Array] = []
		for k in m:

			var f: = clampf((r.u_of(r.lip[k]) + r.hw) / maxf(2.0 * r.hw, 0.01), 0.0, 1.0)
			var foot: = r.at(0.0, lerpf( - r.hw_foot, r.hw_foot, f))
			var col: = PackedVector3Array()
			for j in RAMP_ROWS + 1:
				var w: = float(j) / float(RAMP_ROWS)
				var q: = r.lip[k].lerp(foot, w)
				var y: = r.lo + r.rise((1.0 - w) * r.run)
				if j > 0 and j < RAMP_ROWS:
					y += r.relief(q) + 0.04
				elif j == RAMP_ROWS:
					y += 0.1
				col.append(Vector3(q.x, y, q.y))

			var last: = col[RAMP_ROWS]
			var lobe: = lerpf(TOE.x, TOE.y, 0.7 * _Profile._vn(last.x / 7.0 + 1.3, last.z / 7.0 - 4.1)
				+ 0.3 * _Profile._vn(last.x / 2.2 - 5.0, last.z / 2.2 + 2.0))
			var tq: = Vector2(last.x, last.z) - r.axis * lobe
			col.append(Vector3(tq.x, r.lo - 0.05, tq.y))
			grid.append(col)
		var on_top: = r.lo > 0.01
		for k in m - 1:
			for j in RAMP_ROWS + 1:
				_quad_c(st, faces, grid[k][j], grid[k + 1][j], grid[k + 1][j + 1], grid[k][j + 1], 
					_floor_col(j, on_top, mat), _floor_col(j, on_top, mat), _floor_col(j + 1, on_top, mat), 
					_floor_col(j + 1, on_top, mat))

		for side in 2:
			var k_edge: = 0 if side == 0 else m - 1
			var out_way: = - r.t_ch if side == 0 else r.t_ch
			var rings: Array[PackedVector3Array] = []
			for j in RAMP_ROWS + 1:
				var e: = grid[k_edge][j]
				var h: = maxf(e.y - r.lo, 0.0)
				var reach: = _reach_on_top(r, Vector2(e.x, e.z), out_way, (h * BANK_K + 0.6) * _rag(e.x, e.z))
				var ring: = PackedVector3Array()
				for b in BANK_ROWS + 1:
					var s: = float(b) / float(BANK_ROWS)
					var o: = Vector2(e.x, e.z) + out_way * (reach * s)

					var y: = r.lo + _flank_y(h, s) if b < BANK_ROWS else r.lo - 0.08
					ring.append(Vector3(o.x, y, o.y))
				rings.append(ring)
			for j in RAMP_ROWS:
				for b in BANK_ROWS:
					var c0: = _flank_col(b, j, on_top, mat)
					var c1: = _flank_col(b + 1, j, on_top, mat)
					var c2: = _flank_col(b + 1, j + 1, on_top, mat)
					var c3: = _flank_col(b, j + 1, on_top, mat)
					_quad_c(st, faces, rings[j][b], rings[j + 1][b], rings[j + 1][b + 1], rings[j][b + 1], c0, c3, c2, c1)
		var sh: = ConcavePolygonShape3D.new()
		sh.set_faces(faces)
		sh.backface_collision = true
		var cs: = CollisionShape3D.new()
		cs.name = "Slope%d" % r.id
		cs.shape = sh
		body.add_child(cs)
		_path_rocks(r)
	if not any:
		return
	st.generate_normals()
	var mesh: = st.commit()
	var mi: = MeshInstance3D.new()
	mi.name = "Slopes"
	mi.mesh = mesh
	mi.material_override = mat
	add_child(mi)
	verts += mesh.get_surface_count()







func _floor_col(j: int, on_top: bool, mat: Material) -> Color:
	var w: = float(j) / float(RAMP_ROWS)
	if mat != ground_mat or ground_mat == null:
		return Color(0.0, clampf(0.35 + 0.65 * w, 0.0, 1.0), 0.0)
	if on_top:


		var mid: = sin(PI * clampf(w, 0.0, 1.0))
		if old_ramp_scree:
			return Color(0.0, 1.0 - 0.7 * mid, 0.85 * mid, 1.0)
		return Color(0.0, 1.0 - 0.35 * mid, 0.35 * mid, 1.0)
	return Color(0.0, 1.0 - smoothstep(0.0, 0.18, w), 0.0, 1.0)





func _flank_col(b: int, j: int, on_top: bool, mat: Material) -> Color:
	var s: = float(b) / float(BANK_ROWS)
	if mat != ground_mat or ground_mat == null:
		return Color(0.0, lerpf(0.75, 1.0, s), 0.0)
	var crest: = _floor_col(j, on_top, mat)
	var toe: = Color(0.0, 1.0 if on_top else 0.0, 0.0, 1.0)
	return crest.lerp(toe, smoothstep(0.4, 1.0, s))




static func _quad_c(st: SurfaceTool, faces: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3, d: Vector3, 
		ca: Color, cb: Color, cc: Color, cd: Color) -> void :
	for tri: Array in [[a, b, c, ca, cb, cc], [a, c, d, ca, cc, cd]]:
		var p0: Vector3 = tri[0]
		var p1: Vector3 = tri[1]
		var p2: Vector3 = tri[2]
		var k0: Color = tri[3]
		var k1: Color = tri[4]
		var k2: Color = tri[5]

		if (p1 - p0).cross(p2 - p0).y > 0.0:
			var tmp: = p1
			p1 = p2
			p2 = tmp
			var tk: = k1
			k1 = k2
			k2 = tk
		st.set_color(k0)
		st.add_vertex(p0)
		st.set_color(k1)
		st.add_vertex(p1)
		st.set_color(k2)
		st.add_vertex(p2)
		faces.append_array([p0, p1, p2])





func _lay_rocks(runs: Array) -> void :
	for fr: Array in runs:
		var run: PackedVector2Array = fr[0]
		var t: = rock.terraces[int(fr[1])]
		var rng: = RandomNumberGenerator.new()
		rng.seed = hash(Vector3i(t.id, run.size(), int(run[0].x * 7.0))) ^ 10812
		var pts: = _resample(run)
		var u: = 0.0
		var next_lip: = rng.randf_range(3.0, 9.0)
		var next_scree: = 0.0
		var next_talus: = 0.0
		var next_block: = rng.randf_range(8.0, 30.0)
		for k in range(1, pts.size()):
			var a: = pts[k - 1]
			var b: = pts[k]
			var seg: = a.distance_to(b)
			if seg < 0.01:
				continue
			var e: = (b - a) / seg
			var out: = Vector2(e.y, - e.x)
			u += seg
			if u >= next_lip:

				next_lip = u + rng.randf_range(5.5, 16.0)
				if rng.randf() < 0.72:
					_lip_rock(t, b, out, e, rng)
					if rng.randf() < 0.35:
						_lip_rock(t, b + e * rng.randf_range(1.9, 2.9), out, e, rng)
						if rng.randf() < 0.4:
							_lip_rock(t, b - e * rng.randf_range(1.9, 2.9), out, e, rng)

			if u >= next_talus:
				next_talus = u + rng.randf_range(1.6, 4.0)
				var tb: = _batter_at(t, b)
				if tb > 1.0:
					for _j in rng.randi_range(1, 2):
						var frac: = pow(rng.randf(), 0.7)
						var tal: = pow(frac, 1.0 / TALUS_P)
						var y01: = TALUS_TOP * (1.0 - tal)
						var ty: = t.base_y() + y01 * (t.top_y() - t.base_y())
						var tq: = b + out * (tb * frac) + e * rng.randf_range(-0.8, 0.8)
						var tsz: = rng.randf_range(0.35, 1.5) * lerpf(0.7, 1.3, frac)
						_rock_at(Vector3(tq.x, ty - tsz * 0.35, tq.y), tsz, tsz * rng.randf_range(0.45, 0.8), rng)
			if u >= next_scree:
				next_scree = u + rng.randf_range(0.7, 1.7)
				var foot_b: = _batter_at(t, b)
				for _i in rng.randi_range(0, 3):
					var off: = foot_b * rng.randf_range(0.75, 1.0) + rng.randf_range(0.1, 1.15)
					var s: = rng.randf_range(0.16, 0.55)
					_rock_at(Vector3(b.x + out.x * off + e.x * rng.randf_range(-0.6, 0.6), t.base_y() - s * 0.25, 
						b.y + out.y * off + e.y * rng.randf_range(-0.6, 0.6)), s, s * rng.randf_range(0.5, 0.9), rng)
			if u >= next_block:
				next_block = u + rng.randf_range(18.0, 46.0)
				_fallen_block(t, b, out, rng)



func _lip_rock(t: TerraceSet.Terrace, at: Vector2, out: Vector2, along: Vector2, rng: RandomNumberGenerator) -> void :
	var inward: = rng.randf_range(1.8, 2.6)
	var p: = at - out * inward
	var y: = t.top_y()
	if _kept_clear(p, 1.0):
		return

	for r in rock.ramps:
		if r.contains(p, 3.2) or p.distance_to(r.head) < r.hw + 5.0:
			return
	if rock.level_at(p) != t.level:
		return
	var wide: = rng.randf_range(0.95, 2.2)
	var deep: = rng.randf_range(0.65, 1.25)
	var tall: = rng.randf_range(0.72, 1.08)

	var size: = Vector3(wide, tall, deep) if absf(along.x) >= absf(along.y) else Vector3(deep, tall, wide)
	var id: int = arena.add_box(Vector3(p.x, y, p.y), size, null, {"dress": false, "fixed": true, "lift": true, 
		"body": false})
	if id >= 0:
		covers += 1
		_cover_shape(id, Vector3(p.x, y, p.y), size)
	var basis: = Basis(Vector3.UP, atan2(along.x, along.y) + rng.randf_range(-0.25, 0.25))\
	* Basis.from_scale(Vector3(size.x, size.y, size.z) * 1.12)
	_put(Transform3D(basis, Vector3(p.x, y - 0.1 * tall, p.y)), rng)



func _fallen_block(t: TerraceSet.Terrace, at: Vector2, out: Vector2, rng: RandomNumberGenerator) -> void :
	var p: = at + out * (_batter_at(t, at) + rng.randf_range(1.6, 3.2))
	for r in rock.ramps:
		if r.contains(p, _bank_w(r, r.run) * BANK_RAG.y) or r.foot().distance_to(p) < 3.5:
			return
	if _kept_clear(p, 1.2):
		return
	if rock.rock_near(p, 1.4):
		return
	var y: = t.base_y()
	if t.parent >= 0:

		if rock.level_at(p) != t.level - 1 or rock.rock_near(p, 1.4):
			return
	elif not _plain_free(p, 2.2):
		return
	var s: = rng.randf_range(1.3, 2.4)
	var tall: = s * rng.randf_range(0.55, 0.85)
	var id: int = arena.add_box(Vector3(p.x, y, p.y), Vector3(s * 0.74, tall * 0.92, s * 0.7), null, 
		{"dress": false, "fixed": true, "lift": y > 0.01, "body": false})
	if id < 0:
		return
	covers += 1
	_cover_shape(id, Vector3(p.x, y, p.y), Vector3(s * 0.74, tall * 0.92, s * 0.7))
	var basis: = Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3(1, 0, 0), rng.randf_range(-0.2, 0.2))\
	* Basis.from_scale(Vector3(s, tall, s * rng.randf_range(0.72, 1.0)))
	_put(Transform3D(basis, Vector3(p.x, y - 0.14 * tall, p.y)), rng)



func _plain_free(p: Vector2, r: float) -> bool:
	if arena.has_method("ground_free"):
		return bool(arena.call("ground_free", Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), 0.5, false))
	return true




func _path_rocks(r: TerraceSet.Ramp) -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = r.id * 7349 + 11
	for sg: float in [-1.0, 1.0]:
		var a: = rng.randf_range(0.0, 3.0)
		while a < r.run:
			var up: = a / r.run
			if rng.randf() < 0.2 + 0.8 * up:

				var h: = r.rise(a)
				var e: = r.at(a, sg * r.half_at(a))
				var reach: = _reach_on_top(r, e, r.t_ch * sg, _bank_w(r, a) * _rag(e.x, e.y))
				var s: = pow(rng.randf(), 0.75) * 0.95
				var p: = r.at(a, sg * (r.half_at(a) + reach * s))
				var sz: = rng.randf_range(0.4, 1.8) * lerpf(0.75, 1.2, up)
				_rock_at(Vector3(p.x, r.lo + _flank_y(h, s) - sz * 0.32, p.y), sz, sz * rng.randf_range(0.5, 0.85), rng)
			a += rng.randf_range(1.2, 3.2)

	for _k in rng.randi_range(3, 7):
		var a2: = r.run * sqrt(rng.randf())
		var p3: = r.at(a2, rng.randf_range(-1.0, 1.0) * r.half_at(a2) * 0.9)
		var sz3: = rng.randf_range(0.25, 0.8)
		_rock_at(Vector3(p3.x, r.y_at(p3) - sz3 * 0.3, p3.y), sz3, sz3 * rng.randf_range(0.45, 0.8), rng)

	for _i in rng.randi_range(2, 5):
		var p2: = r.at(rng.randf_range(-2.5, 1.5), rng.randf_range( - r.hw_foot, r.hw_foot) * 1.1)
		var sz2: = rng.randf_range(0.25, 0.7)
		_rock_at(Vector3(p2.x, r.lo - sz2 * 0.2, p2.y), sz2, sz2 * rng.randf_range(0.5, 0.85), rng)


func _rock_at(p: Vector3, size: float, tall: float, rng: RandomNumberGenerator) -> void :
	if _kept_clear(Vector2(p.x, p.z), size * 0.5):
		return
	var basis: = Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3(1, 0, 0), rng.randf_range(-0.3, 0.3))\
	* Basis.from_scale(Vector3(size, tall, size * rng.randf_range(0.7, 1.0)))
	_put(Transform3D(basis, p), rng)


func _put(xf: Transform3D, rng: RandomNumberGenerator) -> void :
	var shape: = rng.randi() % _rock_meshes.size()
	var key: = Vector3i(shape, int(floor(xf.origin.x / CHUNK)), int(floor(xf.origin.z / CHUNK)))
	var list: Array = _rock_xf.get(key, [])
	list.append(xf)
	_rock_xf[key] = list
	rocks += 1


func _commit_rocks() -> void :
	var tone: = RandomNumberGenerator.new()
	tone.seed = 28901
	for key: Vector3i in _rock_xf:
		var list: Array = _rock_xf[key]
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = _rock_meshes[key.x]
		mm.instance_count = list.size()
		for k in list.size():
			mm.set_instance_transform(k, list[k])

			var foot_y: = float(roundi((list[k] as Transform3D).origin.y / TerraceSet.STEP)) * TerraceSet.STEP
			mm.set_instance_custom_data(k, Color(foot_y, 0, 0, 0))
			var vv: = tone.randf_range(0.84, 1.08)
			mm.set_instance_color(k, Color(vv * tone.randf_range(0.97, 1.04), vv, vv * tone.randf_range(0.9, 1.0)))
		var box: = AABB(Vector3(float(key.y) * CHUNK - 6.0, -1.0, float(key.z) * CHUNK - 6.0), 
			Vector3(CHUNK + 12.0, TerraceSet.STEP * 2.0 + 6.0, CHUNK + 12.0))
		mm.custom_aabb = box
		var mi: = MultiMeshInstance3D.new()
		mi.name = "Rocks%d_%d_%d" % [key.x, key.y, key.z]
		mi.multimesh = mm
		mi.custom_aabb = box
		mi.material_override = _rock_mats[key.x] if key.x < _rock_mats.size() else _rock_mat
		add_child(mi)
	_rock_xf.clear()




const DIR: = "res://Assets/Terrain/Desert/cliffs/"
static var _face_mats: = {}




static func _face_material(style: int) -> Material:
	if _face_mats.has(style):
		return _face_mats[style]
	var m: Material = null
	if ResourceLoader.exists(DIR + "cliff_side_diff_2k.jpg") and ResourceLoader.exists("res://shaders/cliff_face.gdshader"):
		var sm: = ShaderMaterial.new()
		sm.shader = load("res://shaders/cliff_face.gdshader")
		sm.set_shader_parameter("rock_albedo", load(DIR + "cliff_side_diff_2k.jpg"))
		sm.set_shader_parameter("rock_normal", load(DIR + "cliff_side_nor_gl_2k.jpg"))
		sm.set_shader_parameter("rock_arm", load(DIR + "cliff_side_arm_2k.jpg"))
		if ResourceLoader.exists(DIR + "rock_face_03_diff_2k.jpg"):
			sm.set_shader_parameter("cap_albedo", load(DIR + "rock_face_03_diff_2k.jpg"))
			sm.set_shader_parameter("cap_normal", load(DIR + "rock_face_03_nor_gl_2k.jpg"))
		if style == MatchConfig.Style.SNOW:
			sm.set_shader_parameter("grade_mul", Color(0.62, 0.6, 0.58))
			sm.set_shader_parameter("grade_sat", 0.25)
			sm.set_shader_parameter("sand_colour", Color(0.9, 0.92, 0.96))
			sm.set_shader_parameter("sand_ledges", 1.0)
		elif style == MatchConfig.Style.GRASS:
			sm.set_shader_parameter("grade_mul", Color(0.7, 0.64, 0.56))
			sm.set_shader_parameter("grade_sat", 0.4)
			sm.set_shader_parameter("sand_colour", Color(0.42, 0.4, 0.26))
		m = sm
	else:
		m = _rock_material(style)
	_face_mats[style] = m
	return m


static var _top_mats: = {}










func _ground_material(ground: Material, style: int) -> ShaderMaterial:
	var gm: = ground as ShaderMaterial
	if gm == null or gm.shader == null or UserArgs.args.has("--oldrockground"):
		return null
	if _rg_shader == null:
		var code: = (load("res://shaders/desert_ground.gdshader") as Shader).code
		var nl: = code.find("\n", code.find(";", code.find("render_mode")))
		if nl < 0:
			push_error("Terraces: no render_mode line in the deck shader; the rock keeps its own materials")
			return null
		_rg_shader = Shader.new()
		_rg_shader.code = code.substr(0, nl + 1) + "#define ROCK_GROUND\n" + code.substr(nl + 1)
	var m: = gm.duplicate() as ShaderMaterial
	m.shader = _rg_shader
	m.next_pass = null
	m.set_shader_parameter("rock_cap_albedo", load(DIR + "rock_face_03_diff_2k.jpg"))
	m.set_shader_parameter("rock_cap_normal", load(DIR + "rock_face_03_nor_gl_2k.jpg"))
	if style == MatchConfig.Style.SNOW:
		m.set_shader_parameter("rock_lit", Color(0.62, 0.61, 0.6))
		m.set_shader_parameter("rock_shade", Color(0.3, 0.29, 0.28))
	if arena != null and arena.has_method("bind_deck_fields"):
		arena.call("bind_deck_fields", m)
	return m


static func _top_material(style: int, ground: Material) -> Material:
	if _top_mats.has(style):
		return _top_mats[style]
	var m: Material = null
	if ResourceLoader.exists("res://shaders/cliff_top.gdshader"):
		var sm: = ShaderMaterial.new()
		sm.shader = load("res://shaders/cliff_top.gdshader")
		if ResourceLoader.exists(DIR + "rock_face_03_diff_2k.jpg"):
			sm.set_shader_parameter("cap_albedo", load(DIR + "rock_face_03_diff_2k.jpg"))
			sm.set_shader_parameter("cap_normal", load(DIR + "rock_face_03_nor_gl_2k.jpg"))
		var gm: = ground as ShaderMaterial
		var sand = gm.get_shader_parameter("sand_albedo") if gm != null else null
		var sand_n = gm.get_shader_parameter("sand_normal") if gm != null else null
		var gravel = gm.get_shader_parameter("ground_albedo") if gm != null else null
		var gravel_n = gm.get_shader_parameter("ground_normal") if gm != null else null
		sm.set_shader_parameter("has_sand_plate", 1.0 if sand is Texture2D else 0.0)
		sm.set_shader_parameter("has_gravel_plate", 1.0 if gravel is Texture2D else 0.0)
		if sand is Texture2D:
			sm.set_shader_parameter("sand_albedo", sand)
		if sand_n is Texture2D:
			sm.set_shader_parameter("sand_normal", sand_n)
		if gravel is Texture2D:
			sm.set_shader_parameter("gravel_albedo", gravel)
		if gravel_n is Texture2D:
			sm.set_shader_parameter("gravel_normal", gravel_n)
		if style == MatchConfig.Style.SNOW:
			sm.set_shader_parameter("has_sand_plate", 0.0)
			sm.set_shader_parameter("has_gravel_plate", 0.0)
			sm.set_shader_parameter("gravel_flat", Color(0.84, 0.86, 0.9))
			sm.set_shader_parameter("sand_flat", Color(0.9, 0.92, 0.96))
			sm.set_shader_parameter("grade_mul", Color(0.62, 0.6, 0.58))
			sm.set_shader_parameter("grade_sat", 0.25)
			sm.set_shader_parameter("rock_share", 0.68)
		elif style == MatchConfig.Style.GRASS:
			sm.set_shader_parameter("has_sand_plate", 0.0)
			sm.set_shader_parameter("has_gravel_plate", 0.0)
			sm.set_shader_parameter("gravel_flat", Color(0.4, 0.38, 0.27))
			sm.set_shader_parameter("sand_flat", Color(0.36, 0.38, 0.22))
			sm.set_shader_parameter("grade_mul", Color(0.7, 0.64, 0.56))
			sm.set_shader_parameter("grade_sat", 0.4)
		m = sm
	else:
		var st: = StandardMaterial3D.new()
		st.albedo_color = Color(0.7, 0.56, 0.4)
		st.roughness = 0.95
		m = st
	_top_mats[style] = m
	return m



static func _rock_material(style: int) -> Material:
	var mat: = ShaderMaterial.new()
	mat.shader = load("res://shaders/river_rock.gdshader")
	if style == MatchConfig.Style.SNOW:
		mat.set_shader_parameter("rock_colour", Color(0.44, 0.41, 0.37))
		mat.set_shader_parameter("rock_shade", Color(0.22, 0.2, 0.19))
		mat.set_shader_parameter("sand_colour", Color(0.93, 0.95, 0.98))
		mat.set_shader_parameter("sand_catch", 0.85)
		mat.set_shader_parameter("sand_face", 0.55)
	else:
		mat.set_shader_parameter("rock_colour", Color(0.78, 0.63, 0.47))
		mat.set_shader_parameter("rock_shade", Color(0.43, 0.32, 0.22))
		mat.set_shader_parameter("sand_colour", Color(0.86, 0.72, 0.54))
		mat.set_shader_parameter("sand_catch", 0.3)
		mat.set_shader_parameter("sand_face", 0.2)
		mat.set_shader_parameter("grain_relief", 1.1)
		mat.set_shader_parameter("blotch_relief", 0.8)
		mat.set_shader_parameter("wet_amount", 0.0)
	return mat


func _exit_tree() -> void :
	if cur == rock:
		clear()
