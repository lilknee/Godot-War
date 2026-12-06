class_name MudWalls
extends Node3D




































enum Kind{COMPOUND, GARDEN, PEN, RUIN, STORE}
const KIND_NAME: = ["compound", "garden", "pen", "ruin", "store"]




const COL: = 0.55

const BATTER: = 0.09

const CAP_DROP: = 0.055

const TOP_WANDER: = 0.11
const TOP_WAVE: = 3.4

const BELLY: = 0.03

const CHUNK: = 64.0




const STEP: = 0.5

const STEP_COURSE: = 0.28

enum Piece{STAND, HEAP, GAP}


const HEAP_STUB: = 0.12

const HEAP_T: = 1.8

const MOUND_TOP: = 0.22

class Run:
	var a: = Vector2.ZERO
	var b: = Vector2.ZERO
	var h: = 2.4
	var t: = 0.5
	var kind: = Kind.COMPOUND
	var box: = -1
	var seed_v: = 0

	var tint: = 0.5

	var decay: = 0.0

	var cap_a: = true
	var cap_b: = true



	var profile: Array = []



	var mound: = false

	var post: = false

	var cap_drop: = CAP_DROP



	var wear_a: = 0.6
	var wear_b: = 0.6
	var fall_a: = 0.072
	var fall_b: = 0.072

var arena: Node = null
var style: int = MatchConfig.Style.DESERT
var runs: Array[Run] = []


var debris: Array = []
var material: ShaderMaterial = null
var tris: = 0
var registered: = 0
var _chunks: = {}













static var stones_on: = not UserArgs.args.has("--nowallstones")

const COPE_BED: = 0.1
const COPE_L: = Vector2(0.24, 0.5)
const COPE_H: = Vector2(0.07, 0.13)
const COPE_GAP: = Vector2(0.006, 0.03)
const COPE_MISS: = 0.06

const FOOT_BRICKS: = 0.3


const HEART_BRICKS: = 1.6

var stones: Array = []


func setup(a: Node, style_v: int) -> void :
	arena = a
	style = style_v
	_make_material()












func add_run(a: Vector2, b: Vector2, h: float, t: float, kind: int, seed_v: int, 
		decay: = 0.0, cap_a: = true, cap_b: = true, ext_a: = 0.0, ext_b: = 0.0, 
		register: = true, mound: = false) -> int:
	var len: = a.distance_to(b)
	if len < 0.35 or h < 0.2:
		return -1
	var along_x: = absf(b.x - a.x) >= absf(b.y - a.y)
	var mid: = (a + b) * 0.5
	var size: = Vector3(len, h, t) if along_x else Vector3(t, h, len)
	var box: = -1
	if register:
		box = arena.add_box(Vector3(mid.x, 0.0, mid.y), size, null, {"mud": true})
		if box < 0:
			return -1
		registered += 1
	var u: = (b - a) / len
	var r: = Run.new()
	r.a = a - u * ext_a
	r.b = b + u * ext_b
	r.h = h
	r.t = t
	r.kind = kind
	r.box = box
	r.seed_v = seed_v
	r.decay = decay
	r.cap_a = cap_a
	r.cap_b = cap_b


	if ext_a > 0.0:
		r.wear_a = 0.0
	if ext_b > 0.0:
		r.wear_b = 0.0
	if mound:
		r.mound = true
		r.cap_drop = 0.03
		r.wear_a = minf(0.9, (len + ext_a + ext_b) * 0.4)
		r.wear_b = r.wear_a
		r.fall_a = maxf(h - 0.12, 0.0)
		r.fall_b = r.fall_a
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed_v
	r.tint = rng.randf()
	runs.append(r)
	return runs.size() - 1













func add_broken(a: Vector2, b: Vector2, pieces: Array, t: float, kind: int, seed_v: int, 
		decay: = 0.0, cap_a: = true, cap_b: = true, ext_a: = 0.0, ext_b: = 0.0) -> void :
	var len: = a.distance_to(b)
	if len < 0.35 or pieces.is_empty():
		return
	var u: = (b - a) / len
	var along_x: = absf(u.x) >= absf(u.y)
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed_v


	var segs: Array = []
	var cur: Array = []
	for pc: Array in pieces:
		if int(pc[3]) == Piece.GAP:
			if not cur.is_empty():
				segs.append(cur)
			cur = []
			var ga: = a + u * float(pc[0])
			var gb: = a + u * float(pc[1])
			if ga.distance_to(gb) > 0.5:
				_scatter(ga, gb, t, rng, 1.6)
			continue
		cur.append(pc)
	if not cur.is_empty():
		segs.append(cur)
	for seg: Array in segs:
		var s0: float = seg[0][0]
		var s1: float = seg[seg.size() - 1][1]
		if s1 - s0 < 0.35:
			continue
		var at_start: = s0 <= 0.001
		var at_end: = s1 >= len - 0.001
		var lead: = ext_a if at_start else 0.0
		var tail: = ext_b if at_end else 0.0
		var knots: Array = []
		var top_h: = 0.0
		for pc: Array in seg:
			var x0: float = pc[0]
			var x1: float = pc[1]
			var h: float = pc[2]
			var stand: = int(pc[3]) == Piece.STAND


			var drawn: = h if stand else maxf(h * 0.72, HEAP_STUB)
			knots.append([x0 - s0 + lead, x1 - s0 + lead, drawn])
			top_h = maxf(top_h, drawn)
			if x1 - x0 < 0.3:
				continue
			var pa: = a + u * x0
			var pb: = a + u * x1
			if stand:
				var mid: = (pa + pb) * 0.5
				var size: = Vector3(x1 - x0, h, t) if along_x else Vector3(t, h, x1 - x0)
				if arena.add_box(Vector3(mid.x, 0.0, mid.y), size, null, {"mud": true}) >= 0:
					registered += 1
			else:


				var mid: = (pa + pb) * 0.5
				var size: = Vector3(x1 - x0, h, t * HEAP_T) if along_x\
				else Vector3(t * HEAP_T, h, x1 - x0)
				if arena.add_box(Vector3(mid.x, 0.0, mid.y), size, null, {"mud": true}) >= 0:
					registered += 1

				_scatter(pa, pb, t, rng, 5.0)

		var r: = Run.new()
		r.a = a + u * (s0 - lead)
		r.b = a + u * (s1 + tail)
		r.h = top_h
		r.t = t
		r.kind = kind
		r.seed_v = rng.randi()
		r.decay = decay
		r.profile = knots
		r.cap_a = cap_a if at_start else true
		r.cap_b = cap_b if at_end else true

		if at_start:
			r.wear_a = 0.0 if ext_a > 0.0 else 0.6
		else:
			r.wear_a = 1.0
			r.fall_a = float(knots[0][2]) * 0.5
		if at_end:
			r.wear_b = 0.0 if ext_b > 0.0 else 0.6
		else:
			r.wear_b = 1.0
			r.fall_b = float(knots[knots.size() - 1][2]) * 0.5
		var trng: = RandomNumberGenerator.new()
		trng.seed = r.seed_v
		r.tint = trng.randf()
		runs.append(r)





func _scatter(a: Vector2, b: Vector2, t: float, rng: RandomNumberGenerator, per_m: float) -> void :
	var len: = a.distance_to(b)
	if len < 0.2:
		return
	var u: = (b - a) / len
	var n: = Vector2( - u.y, u.x)
	for _k in int(len * per_m) + 1:
		var side: = 1.0 if rng.randf() < 0.5 else -1.0

		var off: = t * 0.5 + pow(rng.randf(), 2.2) * 1.2
		var p: = a + u * rng.randf_range(-0.2, len + 0.2) + n * side * off
		var sz: = lerpf(0.08, 0.26, pow(rng.randf(), 2.0))
		if rng.randf() < 0.06:
			sz = rng.randf_range(0.3, 0.42)
		debris.append([Vector3(p.x, 0.0, p.y), sz, rng.randf() * TAU])



func scatter_heap(a: Vector2, b: Vector2, t: float, seed_v: int) -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed_v ^ 23719
	_scatter(a, b, t, rng, 2.2)


func _commit_debris() -> void :
	if debris.is_empty():
		return
	var mesh: = DesertVillages._block_mesh(912146)
	var mat: = StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true

	mat.albedo_color = Color(0.6, 0.52, 0.43) if style != MatchConfig.Style.SNOW\
	else Color(0.5, 0.47, 0.43)
	mat.roughness = 1.0
	var per: = {}
	for d: Array in debris:
		var at: Vector3 = d[0]
		var key: = Vector2i(floori(at.x / CHUNK), floori(at.z / CHUNK))
		var list: Array = per.get(key, [])
		list.append(d)
		per[key] = list
	var tone: = RandomNumberGenerator.new()
	tone.seed = 3563
	for key: Vector2i in per:
		var list: Array = per[key]
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = mesh
		mm.instance_count = list.size()
		for k in list.size():
			var d: Array = list[k]
			var sz: float = d[1]
			var b: = Basis(Vector3.UP, float(d[2]))\
			* Basis(Vector3(1, 0, 0), tone.randf_range(-0.3, 0.3))\
			* Basis.from_scale(Vector3(sz * tone.randf_range(1.0, 1.6), 
				sz * tone.randf_range(0.35, 0.6), sz * tone.randf_range(0.6, 0.9)))
			var at: Vector3 = d[0]
			mm.set_instance_transform(k, Transform3D(b, at - Vector3(0, sz * 0.12, 0)))
			var v: = tone.randf_range(0.8, 1.12)
			mm.set_instance_color(k, Color(v, v * tone.randf_range(0.96, 1.0), 
				v * tone.randf_range(0.9, 1.0)))
		var box: = AABB(Vector3(float(key.x) * CHUNK - 2.0, -0.5, float(key.y) * CHUNK - 2.0), 
			Vector3(CHUNK + 4.0, 2.0, CHUNK + 4.0))
		mm.custom_aabb = box
		var mi: = MultiMeshInstance3D.new()
		mi.name = "MudDebris_%d_%d" % [key.x, key.y]
		mi.multimesh = mm
		mi.custom_aabb = box
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)







func add_post(c: Vector2, along: Vector2, size: float, h: float, kind: int, 
		seed_v: int) -> void :
	var r: = Run.new()
	r.a = c - along * (size * 0.5)
	r.b = c + along * (size * 0.5)
	r.h = h
	r.t = size
	r.kind = kind
	r.seed_v = seed_v
	r.post = true
	r.cap_drop = 0.035
	r.wear_a = 0.0
	r.wear_b = 0.0
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed_v
	r.tint = rng.randf()
	runs.append(r)



func commit() -> void :
	if not MatchConfig.is_dressed(style):
		return
	var tools: = {}
	for r in runs:
		var mid: = (r.a + r.b) * 0.5
		var key: = Vector2i(floori(mid.x / CHUNK), floori(mid.y / CHUNK))
		var st: SurfaceTool = tools.get(key)
		if st == null:
			st = SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			tools[key] = st
		_lay(st, r)
	for key: Vector2i in tools:
		var st: SurfaceTool = tools[key]
		var mesh: = st.commit()
		if mesh.get_surface_count() == 0:
			continue
		var mi: = MeshInstance3D.new()
		mi.name = "Mud_%d_%d" % [key.x, key.y]
		mi.mesh = mesh
		mi.material_override = material
		add_child(mi)
		_chunks[key] = mi

		if shadow_material != null:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var sh: = MeshInstance3D.new()
			sh.name = "MudShadow_%d_%d" % [key.x, key.y]
			sh.mesh = mesh
			sh.material_override = shadow_material
			sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			add_child(sh)
	_commit_debris()


static var old_look: = UserArgs.args.has("--oldwalllook")
const STONE_LOOK: = {"brick_lean": 0.3, "brick_shade": 0.16, "brick_gone": 0.07, "render_lump": 0.12, "cope_bed": 1.0}
const LOOK: = {"render_loss": 0.56, "joint_dark": 0.3, "streaks": 0.58, "streak_dark": 0.22, "splash": 0.4, 
	"macro_tone": 0.07}


func _make_material() -> void :
	material = ShaderMaterial.new()

	material.shader = load("res://shaders/mud_wall_cut.gdshader" if stones_on else "res://shaders/mud_wall.gdshader")

	if UserArgs.args.has("--oldwallshade"):
		material.set_shader_parameter("shade_ao", 1.0)
		material.set_shader_parameter("joint_ao", 0.0)
	var snowy: = style == MatchConfig.Style.SNOW
	var green: = style == MatchConfig.Style.GRASS
	if snowy:
		material.set_shader_parameter("snow_amount", 1.0)
	if snowy or green:


		material.set_shader_parameter("render_a", Color(0.7, 0.68, 0.63))
		material.set_shader_parameter("render_b", Color(0.58, 0.55, 0.5))
		material.set_shader_parameter("earth", Color(0.42, 0.37, 0.31))


	if MatchConfig.is_dressed(style):
		var dir: String = GroundStyle.PALETTE[style]["dir"]
		var tex: = load(dir + "ground_albedo.png") as Texture2D
		if tex != null:
			material.set_shader_parameter("plate", tex)
		var means: = {MatchConfig.Style.DESERT: Color(0.661, 0.55, 0.439), 
			MatchConfig.Style.SNOW: Color(0.328, 0.315, 0.306), 
			MatchConfig.Style.GRASS: Color(0.45, 0.379, 0.299)}
		material.set_shader_parameter("plate_mean", means.get(style, Color(0.661, 0.55, 0.439)))



	if not old_look and DesertMap.batch_on():
		for k: String in LOOK:
			material.set_shader_parameter(k, LOOK[k])

	if stones_on:
		for k: String in STONE_LOOK:
			material.set_shader_parameter(k, STONE_LOOK[k])





	if stones_on and not old_wall_shadow:
		shadow_material = material.duplicate() as ShaderMaterial
		shadow_material.shader = load("res://shaders/mud_wall_cut_shadow.gdshader")


static var old_wall_shadow: = UserArgs.args.has("--oldwallshadow")

var shadow_material: ShaderMaterial = null




func bind_field(field: DestructionField) -> void :
	if field != null and material != null:
		field.bind(material, true)
	if field != null and shadow_material != null:
		field.bind(shadow_material, true)





static func _hash01(n: int) -> float:
	var h: = (n * 374761393 + 668265263) & 2147483647
	h = ((h ^ (h >> 13)) * 1274126177) & 2147483647
	return float(h >> 8) / float(8388607)





static func _profile_h(r: Run, x: float) -> float:
	if r.profile.is_empty():
		return r.h
	var knots: Array = r.profile
	var here: = 0
	for k in knots.size():
		if x >= float(knots[k][0]) - 0.0001:
			here = k
	var h: float = knots[here][2]
	var x0: float = knots[here][0]
	var x1: float = knots[here][1]
	var other: = h
	var w: = 0.0

	var jit: = (sin(x * 7.3 + float(r.seed_v % 61)) * 0.6
		+ sin(x * 2.9 + float(r.seed_v % 37)) * 0.4) * 0.22
	if here + 1 < knots.size() and x > x1 - STEP:
		w = clampf((x + jit - (x1 - STEP)) / (2.0 * STEP), 0.0, 1.0)
		other = float(knots[here + 1][2])
	elif here > 0 and x < x0 + STEP:
		w = clampf(((x0 + STEP) - (x + jit)) / (2.0 * STEP), 0.0, 1.0)
		other = float(knots[here - 1][2])
	if w <= 0.0 or absf(other - h) < 0.01:
		return h
	w = w * w * (3.0 - 2.0 * w)

	var lo: = minf(h, other)
	return lo + floor((lerpf(h, other, w) - lo) / STEP_COURSE + 0.5) * STEP_COURSE



func _lay(st: SurfaceTool, r: Run) -> void :
	var len: = r.a.distance_to(r.b)
	var u: = (r.b - r.a) / len
	var n: = Vector2( - u.y, u.x)

	var col: = COL * 0.5 if not r.profile.is_empty() else COL
	var cols: = maxi(2, int(ceil(len / col)) + 1)
	var rng: = RandomNumberGenerator.new()
	rng.seed = r.seed_v ^ 14865
	var phase: = rng.randf() * TAU
	var phase2: = rng.randf() * TAU


	var tops: = PackedFloat32Array()
	var hts: = PackedFloat32Array()
	var wander: = 0.0 if r.post else TOP_WANDER * (1.0 + r.decay * 3.0)
	if r.mound:
		wander = 0.07
	for i in cols:
		var x: = float(i) / float(cols - 1) * len
		var base: = _profile_h(r, x)
		var top: = base + wander * (sin(x / TOP_WAVE + phase) * 0.7
			+ sin(x / (TOP_WAVE * 0.37) + phase2) * 0.3)
		if r.decay > 0.0 and not r.mound:
			var bite: = maxf(0.0, sin(x * 0.9 + phase * 2.0))\
			* maxf(0.0, sin(x * 0.31 + phase2))
			top -= base * 0.45 * r.decay * bite




		if not r.post and not r.mound and base > 0.6:
			var cell: = floori(x / 0.62 + float(r.seed_v % 17))
			var gone: = _hash01(cell * 7919 + r.seed_v)
			if gone < 0.24:
				top -= STEP_COURSE * (1.0 if gone < 0.07 else 0.5)


		var drop: = 0.0
		if x < r.wear_a:
			drop += (r.wear_a - x) / r.wear_a * r.fall_a
		if len - x < r.wear_b:
			drop += (r.wear_b - (len - x)) / r.wear_b * r.fall_b
		if not r.profile.is_empty() and drop > 0.0:
			drop = floor(drop / STEP_COURSE + 0.5) * STEP_COURSE
		top -= drop
		tops.append(maxf(top, minf(0.12 if r.mound else 0.35, base)))

		var ht: = r.t * 0.5
		if r.mound:
			ht *= 0.9 + 0.1 * sin(x * 1.3 + phase) + 0.05 * sin(x * 3.1 + phase2)
		hts.append(ht)

	if stones_on and not r.mound and r.h > 0.45:
		for i in cols:
			tops[i] = maxf(tops[i] - COPE_BED, minf(0.3, tops[i]))
		_lay_stones(r, u, n, tops, hts, cols, len)
	var rows: = [0.0, 0.2, 0.4, 0.6, 0.78, 0.92, 1.0] if r.mound\
	else [0.0, 0.3, 0.64, 1.0]
	var part: = 3.0 if r.mound else 0.0


	var col_base: = Color(r.tint, rng.randf(), float(r.kind) / 8.0, 1.0)
	for side: float in [1.0, -1.0]:
		var out: = Vector3(n.x * side, 0.0, n.y * side)
		for i in cols - 1:
			for j in rows.size() - 1:
				var q: = [
					_face_pt(r, u, n, side, hts[i], tops, cols, len, i, rows[j]), 
					_face_pt(r, u, n, side, hts[i + 1], tops, cols, len, i + 1, rows[j]), 
					_face_pt(r, u, n, side, hts[i + 1], tops, cols, len, i + 1, rows[j + 1]), 
					_face_pt(r, u, n, side, hts[i], tops, cols, len, i, rows[j + 1]), 
				]
				var nrm: = Vector3(n.x * side, BATTER / maxf(r.h, 0.5), n.y * side).normalized()
				if r.mound:


					var ns: = [
						_mound_nrm(r, n, side, hts[i], tops[i], rows[j]), 
						_mound_nrm(r, n, side, hts[i + 1], tops[i + 1], rows[j]), 
						_mound_nrm(r, n, side, hts[i + 1], tops[i + 1], rows[j + 1]), 
						_mound_nrm(r, n, side, hts[i], tops[i], rows[j + 1]), 
					]
					_quad_side(st, q, nrm, side, col_base, r, len, i, cols, part, ns)
					continue
				_quad_side(st, q, nrm, side, col_base, r, len, i, cols, part)

	for i in cols - 1:
		var x0: = float(i) / float(cols - 1) * len
		var x1: = float(i + 1) / float(cols - 1) * len
		for side: float in [1.0, -1.0]:
			var s0: = _cap_pts(r, u, n, side, hts[i], tops[i], x0)
			var s1: = _cap_pts(r, u, n, side, hts[i + 1], tops[i + 1], x1)

			var quad: = [s0[0], s1[0], s1[1], s0[1]]




			var slope: = (tops[i + 1] - tops[i]) / maxf(x1 - x0, 0.01)
			var tilt: = Vector3(u.x, 0.0, u.y) * slope
			var up: = (Vector3(n.x * side * 0.55, 1.0, n.y * side * 0.55) - tilt).normalized()
			var top_up: = (Vector3.UP - tilt).normalized()
			_quad_cap(st, quad, [up, up, top_up, top_up], side, col_base, x0, x1)

	if r.cap_a:
		_end(st, r, u, n, hts[0], tops[0], 0.0, -1.0, col_base)
	if r.cap_b:
		_end(st, r, u, n, hts[cols - 1], tops[cols - 1], len, 1.0, col_base)




func _lay_stones(r: Run, u: Vector2, n: Vector2, tops: PackedFloat32Array, hts: PackedFloat32Array, cols: int, 
		len: float) -> void :
	if _rots.is_empty():
		_rots = StoneWalls._cube_rots()
	var rng: = RandomNumberGenerator.new()
	rng.seed = r.seed_v ^ 358926
	var u3: = Vector3(u.x, 0.0, u.y)
	var n3: = Vector3(n.x, 0.0, n.y)
	var a3: = Vector3(r.a.x, 0.0, r.a.y)

	var bw: = Basis(u3, Vector3.UP, n3)
	var grey: = style != MatchConfig.Style.DESERT
	if r.post:

		var top: = tops[0]
		var w: = r.t + rng.randf_range(0.05, 0.1)
		var hc: = rng.randf_range(0.11, 0.16)
		var b: = bw * Basis.from_euler(Vector3(rng.randf_range(-0.03, 0.03), rng.randf_range(-0.06, 0.06), 
			rng.randf_range(-0.03, 0.03))) * Basis.from_scale(Vector3(len + rng.randf_range(0.05, 0.1), hc, w))\
			* _rots[rng.randi() % 24]
		stones.append([a3 + u3 * (len * 0.5) + Vector3.UP * (top + hc * 0.5 - 0.025), b, 
			_stone_tint(rng, true, grey), rng.randf_range(0.06, 0.16), rng.randf_range(0.5, 1.0), false])
		return
	var x: = 0.02 + rng.randf() * 0.08
	var miss_k: = COPE_MISS * (1.0 + r.decay * 5.0)
	while x < len - 0.1:
		var L: = rng.randf_range(COPE_L.x, COPE_L.y)
		if x + L > len - 0.02:
			L = len - 0.02 - x
			if L < 0.14:
				break
		var gap: = rng.randf_range(COPE_GAP.x, COPE_GAP.y)
		var t0: = _top_at(tops, cols, len, x + 0.03)
		var t1: = _top_at(tops, cols, len, x + L - 0.03)
		if rng.randf() >= miss_k and absf(t1 - t0) < 0.12:
			var hc: = rng.randf_range(COPE_H.x, COPE_H.y)
			if rng.randf() < 0.07:
				hc = rng.randf_range(0.16, 0.23)
			var ci: = clampi(int(round((x + L * 0.5) / len * float(cols - 1))), 0, cols - 1)
			var low: = minf(t0, t1)
			var half_top: = hts[ci] - BATTER * clampf(low / maxf(r.h, 0.5), 0.0, 1.0)
			var w: = 2.0 * half_top + rng.randf_range(0.0, 0.08)
			var tilt: = atan2(t1 - t0, L) + rng.randf_range(-0.04, 0.04)
			var b: = bw * Basis.from_euler(Vector3(rng.randf_range(-0.05, 0.05), rng.randf_range(-0.07, 0.07), tilt))\
			* Basis.from_scale(Vector3(L - gap, hc, w)) * _rots[rng.randi() % 24]
			var o: = a3 + u3 * (x + L * 0.5) + n3 * rng.randf_range(-0.025, 0.025)\
			+ Vector3.UP * ((t0 + t1) * 0.5 + hc * 0.5 - 0.025)
			stones.append([o, b, _stone_tint(rng, rng.randf() < 0.24, grey), rng.randf_range(0.04, 0.18), 
				rng.randf_range(0.35, 1.0), false])
		x += L

	var nf: = int(round(len * FOOT_BRICKS * (1.0 + r.decay * 2.5) * rng.randf_range(0.6, 1.4)))
	for k in nf:
		var side: = 1.0 if rng.randf() < 0.5 else -1.0
		var xb: = rng.randf_range(0.15, maxf(len - 0.15, 0.16))
		var ci: = clampi(int(round(xb / len * float(cols - 1))), 0, cols - 1)
		var off: = hts[ci] + rng.randf_range(0.1, 0.75)
		var size: = Vector3(rng.randf_range(0.16, 0.32), rng.randf_range(0.07, 0.13), rng.randf_range(0.1, 0.17))
		var at: = a3 + u3 * xb + n3 * (off * side)
		if arena != null and arena.building_at(at, 0.3) != null:
			continue
		var b: = bw * Basis.from_euler(Vector3(rng.randf_range(-0.45, 0.45), rng.randf() * TAU, 
			rng.randf_range(-0.45, 0.45))) * Basis.from_scale(size) * _rots[rng.randi() % 24]
		stones.append([at + Vector3.UP * (size.y * 0.35 - 0.02), b, _stone_tint(rng, rng.randf() < 0.3, grey), 
			rng.randf_range(0.1, 0.3), rng.randf_range(0.2, 0.7), false])


	var nh: = int(round(len * HEART_BRICKS * clampf(r.h / 2.3, 0.4, 1.1)))
	for k in nh:
		var xh: = rng.randf_range(0.2, maxf(len - 0.2, 0.21))
		var ci: = clampi(int(round(xh / len * float(cols - 1))), 0, cols - 1)
		var top: = tops[ci]
		if top < 0.5:
			continue
		var size: = Vector3(rng.randf_range(0.16, 0.3), rng.randf_range(0.08, 0.13), rng.randf_range(0.1, 0.16))
		var yh: = rng.randf_range(0.15, top - 0.2)
		var room: = hts[ci] - BATTER * clampf(yh / maxf(r.h, 0.5), 0.0, 1.0) - 0.07
		if room < 0.12:
			continue
		var b: = bw * Basis.from_euler(Vector3(0.0, rng.randf_range(-0.3, 0.3), 0.0)) * Basis.from_scale(
			Vector3(size.x, size.y, minf(size.z, room * 1.6))) * _rots[rng.randi() % 24]
		stones.append([a3 + u3 * xh + Vector3.UP * yh + n3 * rng.randf_range( - room, room) * 0.3, b, 
			_stone_tint(rng, rng.randf() < 0.2, grey), 0.0, rng.randf_range(0.0, 0.3), true])


static var _rots: Array[Basis] = []



static func _top_at(tops: PackedFloat32Array, cols: int, len: float, x: float) -> float:
	var f: = clampf(x / maxf(len, 0.01), 0.0, 1.0) * float(cols - 1)
	var i: = mini(int(f), cols - 2)
	return lerpf(tops[i], tops[i + 1], f - float(i))




static func _stone_tint(rng: RandomNumberGenerator, stone: bool, grey: bool) -> Color:
	var v: = rng.randf_range(0.7, 0.94)
	if stone:
		return Color(v * 0.97, v * 0.95, v * 0.91)
	if grey:
		return Color(v * 0.98, v * 0.94, v * 0.88)
	return Color(v * 1.03, v * 0.9, v * 0.75)




func wall_stones() -> Array:
	var dy: = global_position.y if is_inside_tree() else 0.0
	var out: Array = []
	for st: Array in stones:
		out.append([(st[0] as Vector3) + Vector3(0.0, dy, 0.0), st[1], st[2], st[3], st[4], dy, st[5]])
	return out




func _mound_nrm(r: Run, n: Vector2, side: float, ht: float, top: float, f: float) -> Vector3:
	var ff: = clampf(f, 0.0, 0.97)
	var dw: = (ht - MOUND_TOP) * 0.85 * pow(1.0 - ff, -0.15)
	var hgt: = maxf(top - r.cap_drop, 0.05)
	var nn: = Vector2(hgt, dw).normalized()
	return Vector3(n.x * side * nn.x, nn.y, n.y * side * nn.x).normalized()




func _lean(r: Run, ht: float, y: float, f: float) -> float:
	if r.mound:



		var ff: = clampf(f, 0.0, 1.0)
		var w: = MOUND_TOP + (ht - MOUND_TOP) * pow(1.0 - ff, 0.85)
		return maxf(ht - w, 0.0)
	return BATTER * clampf(y / maxf(r.h, 0.5), 0.0, 1.0)




func _face_pt(r: Run, u: Vector2, n: Vector2, side: float, ht: float, 
		tops: PackedFloat32Array, cols: int, len: float, i: int, f: float) -> Vector3:
	var x: = float(i) / float(cols - 1) * len
	var top: float = tops[i] - r.cap_drop
	var y: = top * f
	if f <= 0.0:
		y = -0.06
	var lean: = _lean(r, ht, y, f)
	var belly: = BELLY * (sin(x * 1.7 + y * 2.3 + float(r.seed_v % 97)) * 0.6
		+ sin(x * 4.1 - y * 3.3) * 0.4)
	if f <= 0.0 or f >= 1.0:
		belly = 0.0
	var off: = (ht - lean + belly) * side
	var p: = r.a + u * x + n * off
	return Vector3(p.x, y, p.y)



func _cap_pts(r: Run, u: Vector2, n: Vector2, side: float, ht: float, top: float, 
		x: float) -> Array:
	var lean: = _lean(r, ht, top - r.cap_drop, 1.0)
	var sh: = r.a + u * x + n * ((ht - lean) * side)
	var ridge: = r.a + u * x
	return [Vector3(sh.x, top - r.cap_drop, sh.y), Vector3(ridge.x, top, ridge.y)]


func _quad_side(st: SurfaceTool, q: Array, nrm: Vector3, side: float, col: Color, 
		r: Run, len: float, i: int, cols: int, part: = 0.0, nrms: Array = []) -> void :





	var order: = [0, 2, 1, 0, 3, 2] if _faces_out(q, nrm) else [0, 1, 2, 0, 2, 3]
	for k in order:
		var p: Vector3 = q[k]
		var c: = col
		c.a = clampf(p.y / maxf(r.h, 0.5), 0.0, 1.2) / 1.2
		st.set_color(c)
		st.set_normal(nrm if nrms.is_empty() else nrms[k])


		var along: = Vector2(p.x - r.a.x, p.z - r.a.y).dot((r.b - r.a) / len)
		st.set_uv(Vector2(along + float(r.seed_v % 53), p.y))
		st.set_uv2(Vector2(part, side))
		st.add_vertex(p)
	tris += 2


func _quad_cap(st: SurfaceTool, q: Array, nrms: Array, side: float, col: Color, 
		x0: float, x1: float) -> void :
	var fn: = ((q[1] as Vector3) - (q[0] as Vector3)).cross((q[3] as Vector3) - (q[0] as Vector3))

	var order: = [0, 2, 1, 0, 3, 2] if fn.y > 0.0 else [0, 1, 2, 0, 2, 3]
	for k in order:
		var p: Vector3 = q[k]
		var c: = col
		c.a = 1.0
		st.set_color(c)
		st.set_normal(nrms[k])
		st.set_uv(Vector2(x0 if k == 0 or k == 3 else x1, p.y))
		st.set_uv2(Vector2(1.0, side))
		st.add_vertex(p)
	tris += 2


func _faces_out(q: Array, want: Vector3) -> bool:
	var fn: = ((q[1] as Vector3) - (q[0] as Vector3)).cross((q[3] as Vector3) - (q[0] as Vector3))
	return fn.dot(want) > 0.0




func _end(st: SurfaceTool, r: Run, u: Vector2, n: Vector2, ht: float, top: float, 
		x: float, dir: float, col: Color) -> void :
	var base: = r.a + u * x
	var lean: = _lean(r, ht, top - r.cap_drop, 1.0)
	var pts: = [
		base + n * ht, base - n * ht, 
		base - n * (ht - lean), base + n * (ht - lean), 
	]
	var p0: = Vector3(pts[0].x, -0.06, pts[0].y)
	var p1: = Vector3(pts[1].x, -0.06, pts[1].y)
	var p2: = Vector3(pts[2].x, top - r.cap_drop, pts[2].y)
	var p3: = Vector3(pts[3].x, top - r.cap_drop, pts[3].y)
	var ridge: = Vector3(base.x, top, base.y)
	var nrm: = Vector3(u.x * dir, 0.0, u.y * dir)
	for tri: Array in [[p0, p1, p2], [p0, p2, p3], [p3, p2, ridge]]:
		var fn: Vector3 = ((tri[1] as Vector3) - (tri[0] as Vector3)).cross(
			(tri[2] as Vector3) - (tri[0] as Vector3))

		var order: = [0, 2, 1] if fn.dot(nrm) > 0.0 else [0, 1, 2]
		for k in order:
			var p: Vector3 = tri[k]
			var c: = col
			c.a = clampf(p.y / maxf(r.h, 0.5), 0.0, 1.2) / 1.2
			st.set_color(c)
			st.set_normal(nrm)
			st.set_uv(Vector2(Vector2(p.x, p.z).dot(Vector2( - u.y, u.x)) + 7.0, p.y))
			st.set_uv2(Vector2(3.0 if r.mound else 2.0, dir))
			st.add_vertex(p)
		tris += 1


func summary() -> String:
	var kinds: = [0, 0, 0, 0, 0]
	var metres: = 0.0
	for r in runs:
		kinds[r.kind] += 1
		metres += r.a.distance_to(r.b)
	var hidden: = 0
	for st: Array in stones:
		if bool(st[5]):
			hidden += 1
	return "mud walls: %d runs (%d compound, %d garden, %d pen, %d ruin, %d store), %.0f m, %d registered, %d tris in %d chunks, %d stones (%d in their bodies)" % [
		runs.size(), kinds[0], kinds[1], kinds[2], kinds[3], kinds[4], metres, 
		registered, tris, _chunks.size(), stones.size(), hidden]
