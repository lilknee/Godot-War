class_name Bunker
extends Node3D



































































const MODEL: = "res://Assets/defences/lowpoly/bunker.glb"
const LAYOUT: = "res://Assets/defences/lowpoly/bunker_layout.json"
const CAMO: = preload("res://scripts/world/camo_net.gd")



const OWN_MATS: = ["Gabion | mesh"]


static var enabled: = not UserArgs.args.has("--nobunker")

static var shelter_on: = not UserArgs.args.has("--nobunkershelter")

static var glb_mats: = UserArgs.args.has("--bunkerglbmats")

static var deck_on: = not UserArgs.args.has("--nobunkerdeck")
static var log_on: = UserArgs.args.has("--bunkerlog")







const MODULE_L: = 1.3
const HALF: = MODULE_L * 0.5
const HW_NOM: = 0.825
const DEPTH: = 1.2
const SETBACK: = 0.25
const T_FRONT: = 0.55
const T_REAR: = 0.45
const Z_FRONT_OUT: = 1.625
const Z_REAR_OUT: = -1.525
const FOOT: = -0.25
const ROOF_UNDER: = 0.72
const SILL: = 0.12
const LINTEL: = 0.48
const THROAT_HW: = 0.31
const MOUTH_SILL: = 0.03
const WEDGE_W: = 0.1
const COVER_TOP: = {"blue": 1.344, "red": 1.496, "reb": 1.096}


const BERM_FRONT: = 2.05
const BERM_REAR: = 1.7
const END_OUT: = 1.06




const FIT_MODULES: = [3, 2]


const HW_MIN: = 0.45
const HW_MAX: = 1.45

const DUG: = -0.25
const TURN_JOINT: = deg_to_rad(32.0)
const TURN_TOTAL: = deg_to_rad(60.0)

const END_CLEAR: = 1.1
const JUNCTION_R: = 2.0
const ENEMY_R: = 12.0

const SIDE_CLEAR: = 0.12





const BUILD_WORK: = 240.0
const BUILD_CREW: = 4
const BUILD_CALL: = 30.0







const HP: = 4.8
const SOAK: = 0.45

const DAMAGE_MIN: = 2.0
const HIT_GAP: = 0.35
const STAGE_AT: = [0.7, 0.35]

const SLIT_MUL: = 1.5
const SLIT_NEAR: = 0.9


const COLLAPSE_DAMAGE: = 95.0



const RISE: = 0.9
const OVERSHOOT: = 1.35
const SHOW_HZ: = 12.0
const DEBRIS_LIE: = 5.5
const DEBRIS_SINK: = 2.2
const GRAVITY: = 16.0

const POST_IN: = 0.42




const LAYERS: = ["inner", "wallf", "pier", "wallr", "roof", "span", "cover", "bag", 
	"net", "rubble"]

const ROOF_LAYERS: = ["roof", "span", "cover", "bag", "net"]


const OPEN_INSET: = -0.2
const KEEP_PAD: = 0.8
const HOLD_S: = 1.5
const FADE_RATE: = 3.2



var game: Node = null
var team: = 0
var dress: = "blue"
var built: = false
var fallen: = false


var has_upper: = false
var upper_y: = 0.0
var windows: Array = []
var doors: Array = []
var focus_floor: = 0
var centre: = Vector3.ZERO

var front: = Vector3.FORWARD
var rect: = Rect2()
var hp: = HP
var max_hp: = HP
var stage: = 0
var hit_at: = -999.0
var site_cell: = Vector2i(-9999, -9999)
var hits: = 0

var roof_hit_point: = Vector3.ZERO

var n: = 0
var _xf: Array[Transform3D] = []
var _inv: Array[Transform3D] = []
var _hf: = PackedFloat32Array()
var _hr: = PackedFloat32Array()
var _st: = PackedVector3Array()
var _turn: = PackedFloat32Array()
var _fit: = {}
var _preview: = false
var _top: = 1.344
var _ref: = 6.12

var _layers: = {}
var _phys: StaticBody3D = null
var _roof: StaticBody3D = null
var _rubble_body: StaticBody3D = null
var _boxes: Array[int] = []
var _slots: Array[CoverPoint] = []
var _debris: Array = []
var _rng: = RandomNumberGenerator.new()
var _shown: = -1.0
var _show_t: = 0.0
var _stage_key: = "s0"

var _ghost: = 1.0
var _ghost_seen: = -99.0
var _ghost_mat: StandardMaterial3D = null
var _view_t: = -1.0




static var _lay: Dictionary = {}
static var _meshes: = {}
static var _node_xf: = {}
static var _model_tried: = false
static var _mirrored: = {}
static var _net_mats: = {}


static func layout() -> Dictionary:
	if _lay.is_empty():
		var txt: = FileAccess.get_file_as_string(LAYOUT)
		var parsed: Variant = JSON.parse_string(txt) if txt != "" else null
		_lay = parsed if parsed is Dictionary else {}
	return _lay




static func _ensure_model() -> bool:
	if _model_tried:
		return not _meshes.is_empty()
	_model_tried = true
	var ps: PackedScene = load(MODEL) if ResourceLoader.exists(MODEL) else null
	if ps == null:
		push_warning("[bunker] %s is not on disk -- run tools/bake_bunker.py" % MODEL)
		return false
	var root: = ps.instantiate()
	for c in root.get_children():
		if c is MeshInstance3D and (c as MeshInstance3D).mesh != null:
			var mi: = c as MeshInstance3D
			var m: Mesh = mi.mesh
			_meshes[String(mi.name)] = m
			_node_xf[String(mi.name)] = mi.transform




			for s in m.get_surface_count():
				var mat: = m.surface_get_material(s)
				if mat is BaseMaterial3D:
					(mat as BaseMaterial3D).vertex_color_use_as_albedo = true
	root.free()
	return not _meshes.is_empty()




static func prewarm() -> void :
	layout()
	_ensure_model()


static func part_info(name: String) -> Dictionary:
	return ((layout().get("parts", {}) as Dictionary).get(name, {}) as Dictionary)


static func dress_of(in_team: int) -> String:


	if in_team < 0:
		return "red"
	match Game.faction_of(in_team):
		Faction.Kind.RED:
			return "red"
		Faction.Kind.REBELS:
			return "reb"
	return "blue"





static func anchor_xf(anchor: String, hf: float, hr: float) -> Transform3D:
	match anchor:
		"front", "lipf":
			return Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, hf - HW_NOM))
		"rear", "lipr":
			return Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, - (hr - HW_NOM)))
		"span":
			var zr: = Z_REAR_OUT - (hr - HW_NOM)
			var zf: = Z_FRONT_OUT + (hf - HW_NOM)
			var s: = (zf - zr) / (Z_FRONT_OUT - Z_REAR_OUT)
			return Transform3D(Basis.from_scale(Vector3(1.0, 1.0, s)), 
				Vector3(0.0, 0.0, zr - s * Z_REAR_OUT))
	return Transform3D.IDENTITY




static func _mirror(name: String) -> Mesh:
	if _mirrored.has(name):
		return _mirrored[name]
	var src: Mesh = _meshes.get(name)
	if src == null:
		return null
	var am: = ArrayMesh.new()
	for s in src.get_surface_count():
		var a: = MeshRead.arrays(src, s)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		for i in v.size():
			v[i] = Vector3( - v[i].x, v[i].y, v[i].z)
		a[Mesh.ARRAY_VERTEX] = v
		if a[Mesh.ARRAY_NORMAL] != null:
			var nn: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
			for i in nn.size():
				nn[i] = Vector3( - nn[i].x, nn[i].y, nn[i].z)
			a[Mesh.ARRAY_NORMAL] = nn
		if a[Mesh.ARRAY_TANGENT] != null:
			var tg: PackedFloat32Array = a[Mesh.ARRAY_TANGENT]
			for i in tg.size() / 4:
				tg[i * 4] = - tg[i * 4]
				tg[i * 4 + 3] = - tg[i * 4 + 3]
			a[Mesh.ARRAY_TANGENT] = tg
		if a[Mesh.ARRAY_INDEX] != null:
			var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
			for t in ix.size() / 3:
				var k: = ix[t * 3 + 1]
				ix[t * 3 + 1] = ix[t * 3 + 2]
				ix[t * 3 + 2] = k
			a[Mesh.ARRAY_INDEX] = ix
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		am.surface_set_material(s, src.surface_get_material(s))
	_mirrored[name] = am
	return am





static func surface_mat(src: Material, g: Node, faction: int) -> Material:
	var name: = src.resource_name if src != null else ""
	var info: Dictionary = ((layout().get("materials", {}) as Dictionary).get(name, {}) as Dictionary)
	var recipe: = String(info.get("recipe", ""))
	if recipe == "camo_net":
		return net_mat(g, faction)
	if glb_mats or recipe == "" or OWN_MATS.has(name):
		if StructureMat.winter and src is BaseMaterial3D:
			return SnowCap._mat(src as BaseMaterial3D)
		return src
	if recipe == "deck":
		var ar = g.get("arena") if g != null else null
		var gm: ShaderMaterial = ar.ground_material() if ar != null and deck_on else null
		return gm if gm != null else StructureMat.mat("track_dirt")
	return StructureMat.mat(recipe)






static func net_mat(g: Node, faction: int) -> Material:
	var key: String = CAMO.style_key(CAMO.style_now(g))
	var id: = "%s:%d:%d" % [key, faction, int(StructureMat.winter)]
	var have = _net_mats.get(id)
	if have != null:
		return have
	var m: ShaderMaterial = CAMO.make(key, faction)
	var laid = m.get_shader_parameter("snow")
	if laid != null:
		m.set_shader_parameter("snow", float(laid) * 0.3)
	_net_mats[id] = m
	return m








static func fit(g: Node, at: Vector3, in_team: int, flip: = false) -> Dictionary:
	var out: = {"ok": false, "why": ""}
	if g == null or g.get("trench") == null or g.get("arena") == null:
		out.why = "NO GROUND"
		return out
	var tr: TrenchNet = g.trench
	var runs: TrenchRuns = tr.runs
	if runs == null:
		out.why = "NOT ON A TRENCH"
		return out
	var p0: = runs.ridge_point(Vector2(at.x, at.z), 2.5)
	if p0 == Vector2.INF or runs.sdf(p0.x, p0.y) >= 0.0:
		out.why = "NOT ON A TRENCH"
		return out
	if runs.sdf(p0.x, p0.y) > DUG:

		var te: = runs.tangent_at(p0)
		out.why = "TOO NEAR THE END" if te != Vector2.ZERO\
		and ( not _goes_on(runs, p0, te) or not _goes_on(runs, p0, - te)) else "NOT DUG YET"
		return out
	var ri: = runs.run_at(p0)
	if ri < 0:
		out.why = "NOT ON A TRENCH"
		return out
	var run: FrontWorks.Run = runs._run(ri)
	if run.kind == FrontWorks.Kind.PIT or run.kind == FrontWorks.Kind.DUGOUT or run.kind == FrontWorks.Kind.POST:
		out.why = "NOT IN A PIT OR DUGOUT"
		return out
	if runs.junction_near(p0, JUNCTION_R):



		out.why = "A JUNCTION HERE" if _joins(runs, p0, ri) else "TOO SHARP A BEND"
		return out
	var t0: = runs.tangent_at(p0)
	if t0 == Vector2.ZERO:
		out.why = "NOT ON A TRENCH"
		return out


	var want: = Vector2.ZERO
	if run.front.length_squared() > 0.25 and (run.team < 0 or run.team == in_team):
		want = run.front
	else:
		want = TrenchBrush.enemy_front(g.arena, maxi(in_team, 0))
	if flip:
		want = - want


	var why: = ""
	var block: = ""
	for count: int in FIT_MODULES:
		var f: = _fit_n(g, tr, runs, p0, t0, ri, count, want, in_team)
		if bool(f.get("ok", false)):
			return f
		why = String(f.get("why", ""))
		if block == "" and not why in GEOMETRIC:
			block = why
	out.why = block if block != "" else why
	return out



const GEOMETRIC: = ["TOO NEAR THE END", "TOO SHARP A BEND", "TOO NARROW", "TOO WIDE", 
	"NOT DUG YET", "A JUNCTION HERE"]


static func _fit_n(g: Node, tr: TrenchNet, runs: TrenchRuns, p0: Vector2, t0: Vector2, 
		ri: int, count: int, want: Vector2, in_team: int) -> Dictionary:
	var out: = {"ok": false, "why": ""}


	var odd: = count % 2 == 1
	var steps: = count
	var fw: = _walk(runs, p0, t0, steps)
	var bw: = _walk(runs, p0, - t0, steps)
	if fw.size() < steps or bw.size() < steps:
		var lastp: = fw[fw.size() - 1] if fw.size() < steps and not fw.is_empty() else\
		(bw[bw.size() - 1] if bw.size() < steps and not bw.is_empty() else p0)
		var dir: = t0 if fw.size() < steps else - t0
		out.why = "TOO SHARP A BEND" if _goes_on(runs, lastp, dir) else "TOO NEAR THE END"
		if log_on:
			print("[bunker] fit %d: walked %d/%d on, %d/%d back from %s along %s: %s" % [count, fw.size(), 
				steps, bw.size(), steps, str(p0), str(t0), out.why])
		return out
	var st: = PackedVector2Array()
	if odd:
		var k: = steps - 1
		while k >= 0:
			st.append(bw[k])
			k -= 2
		k = 0
		while k < steps:
			st.append(fw[k])
			k += 2
	else:
		var k2: = steps - 1
		while k2 >= 0:
			st.append(bw[k2])
			k2 -= 2
		st.append(p0)
		k2 = 1
		while k2 < steps:
			st.append(fw[k2])
			k2 += 2
	if st.size() != count + 1:
		out.why = "TOO NEAR THE END"
		return out

	var tan: = PackedVector2Array()
	for i in count:
		var d: = st[i + 1] - st[i]
		if d.length_squared() < 0.25:
			out.why = "TOO SHARP A BEND"
			return out
		tan.append(d.normalized())
	var total: = 0.0
	for i in range(1, count):
		var a: = absf(tan[i - 1].angle_to(tan[i]))
		if a > TURN_JOINT:
			out.why = "TOO SHARP A BEND"
			if log_on:
				print("[bunker] fit %d: joint %d turns %.0f deg, stations %s" % [count, i, rad_to_deg(a), str(st)])
			return out
		total += a
	if total > TURN_TOTAL:
		out.why = "TOO SHARP A BEND"
		return out



	var mid: = count / 2
	var nm: = Vector2( - tan[mid].y, tan[mid].x)
	if nm.dot(want) < 0.0:


		st.reverse()
		var t2: = PackedVector2Array()
		for i in count:
			t2.append((st[i + 1] - st[i]).normalized())
		tan = t2
	var fn: = PackedVector2Array()
	for i in count:
		fn.append(Vector2( - tan[i].y, tan[i].x))

	var hf: = PackedFloat32Array()
	var hr: = PackedFloat32Array()
	var mids: = PackedVector2Array()
	for i in count:
		var c: = (st[i] + st[i + 1]) * 0.5
		mids.append(c)
		var a: = _hw(runs, c, fn[i])
		var b: = _hw(runs, c, - fn[i])
		if a < HW_MIN or b < HW_MIN:
			out.why = "TOO NARROW"
			return out
		if a > HW_MAX or b > HW_MAX:
			out.why = "TOO WIDE"
			return out
		hf.append(a)
		hr.append(b)

	for p: Vector2 in Array(st) + Array(mids):
		if runs.sdf(p.x, p.y) > DUG:
			var te: = runs.tangent_at(p)
			out.why = "TOO NEAR THE END" if te != Vector2.ZERO\
			and ( not _goes_on(runs, p, te) or not _goes_on(runs, p, - te)) else "NOT DUG YET"
			return out
		if runs.run_at(p) != ri:
			out.why = "A JUNCTION HERE"
			return out
		if runs.junction_near(p, JUNCTION_R):
			out.why = "A JUNCTION HERE" if _joins(runs, p, ri) else "TOO SHARP A BEND"
			return out

		if tr._box_near(Vector3(p.x, 0.0, p.y), 0.35):
			out.why = "SOMETHING HERE ALREADY"
			return out

	var ea: = st[0]
	var eb: = st[count]
	for d: float in [0.5, END_CLEAR]:
		var qa: = ea - tan[0] * d
		var qb: = eb + tan[count - 1] * d
		if runs.sdf(qa.x, qa.y) > -0.15:
			out.why = "TOO SHARP A BEND" if _goes_on(runs, ea, - tan[0]) else "TOO NEAR THE END"
			return out
		if runs.sdf(qb.x, qb.y) > -0.15:
			out.why = "TOO SHARP A BEND" if _goes_on(runs, eb, tan[count - 1]) else "TOO NEAR THE END"
			return out


	for e in 2:
		var ie: = 0 if e == 0 else count - 1
		var sx: = -1.0 if e == 0 else 1.0
		for x: float in [HALF + 0.3, HALF + 0.75, HALF + END_OUT - 0.02]:
			for z: float in [hf[ie] + 0.15, - (hr[ie] + 0.15), hf[ie] + SETBACK - 0.02, 
					- (hr[ie] + SETBACK - 0.02)]:
				var q: = mids[ie] + tan[ie] * (sx * x) + fn[ie] * z

				if runs.sdf(q.x, q.y) < (0.0 if absf(z) > maxf(hf[ie], hr[ie]) + 0.2 else -0.1):
					out.why = "TOO SHARP A BEND"
					return out
	var half: float = g.arena.half - 5.0

	var deck: Array = []
	for i in count:
		var c: = mids[i]
		var t: = tan[i]
		var nf: = fn[i]
		var xs: Array = [-0.5, 0.0, 0.5]
		if i == 0:
			xs.append_array([ - HALF - 0.45, - HALF - 0.95])
		if i == count - 1:
			xs.append_array([HALF + 0.45, HALF + 0.95])
		for x: float in xs:
			for z: float in [hf[i] + 0.4, hf[i] + 0.95, hf[i] + 1.5, hf[i] + 1.95]:
				deck.append(c + t * x + nf * z)
			for z2: float in [hr[i] + 0.4, hr[i] + 0.95, hr[i] + 1.55]:
				deck.append(c + t * x - nf * z2)
	for p: Vector2 in deck:
		if absf(p.x) > half or absf(p.y) > half:
			out.why = "OFF THE MAP"
			return out
		if runs.sdf(p.x, p.y) < SIDE_CLEAR:
			out.why = "ANOTHER TRENCH HERE"
			return out
		var w: = Vector3(p.x, 0.0, p.y)
		if tr._on_way(w, 0.2):
			out.why = "ON THE ROAD"
			return out
		if tr.blocked_at(w, 0.2):
			out.why = "SOMETHING HERE ALREADY"
			return out
		var water = g.arena.get("water")
		if water != null and water.has_method("wet") and water.wet(p, 0.3):
			out.why = "IN THE WATER"
			return out

	var probe: Array = Array(st) + Array(mids) + deck
	var others = g.get("bunkers")
	if others != null:
		for b in others:
			if not is_instance_valid(b) or b.fallen:
				continue
			for p: Vector2 in probe:
				if b.covers(Vector3(p.x, 0.0, p.y), 0.6):
					out.why = "ANOTHER BUNKER HERE"
					return out
	var nests = g.get("nests")
	if nests != null:
		for nst in nests:
			if not is_instance_valid(nst):
				continue
			var q: = Vector2(nst.global_position.x, nst.global_position.z)
			for i in count:
				if q.distance_to(mids[i]) < HALF + 1.6:
					out.why = "THE GUN IS HERE"
					return out
	for c: Vector2i in tr.fixtures:
		var fx = tr.fixtures[c]
		if fx == null or not is_instance_valid(fx):
			continue
		var fq: = Vector2((fx as Node3D).global_position.x, (fx as Node3D).global_position.z)
		for p: Vector2 in Array(st) + Array(mids):
			if fq.distance_to(p) < 1.6:
				out.why = "THE DUMP IS HERE"
				return out
	for p: Vector2 in Array(st) + Array(mids):
		var w2: = Vector3(p.x, - DEPTH, p.y)
		if tr.under_net(w2) != TrenchNet.NONE or tr.line_crowds(p, 1.0, TrenchNet.JOB_NET):
			out.why = "A NET IS HERE"
			return out
		var tun = g.get("tunnels")
		if tun != null and tun.entrance_at(Vector3(p.x, 0.0, p.y)) != null:
			out.why = "THE HATCH IS HERE"
			return out
		var cc: = tr.cell_of(Vector3(p.x, 0.0, p.y))
		if tr.works.has(cc) and not (tr.works[cc].get("meta", {}) as Dictionary).has("bunker"):
			out.why = "SOMETHING HERE ALREADY"
			return out

	if in_team >= 0 and g.get("soldiers") != null:
		var cm: = (st[0] + st[count]) * 0.5
		for s in g.soldiers:
			if not is_instance_valid(s) or s.dead or s.team == in_team or s.get("below") == true:
				continue
			if Vector2(s.global_position.x - cm.x, s.global_position.z - cm.y).length() < ENEMY_R:
				out.why = "THE ENEMY IS HERE"
				return out

	var xfs: Array = []
	var cen: = Vector3.ZERO
	for i in count:
		xfs.append(_frame(mids[i], tan[i]))
		cen += Vector3(mids[i].x, 0.0, mids[i].y)
	cen /= float(count)
	var turn: = PackedFloat32Array()
	turn.resize(count + 1)
	for k in range(1, count):
		var a: = tan[k - 1].angle_to(tan[k])

		var nk: = (fn[k - 1] + fn[k]).normalized()
		turn[k] = absf(a) * (1.0 if (tan[k] - tan[k - 1]).dot(nk) > 0.0 else -1.0)
	var st3: = PackedVector3Array()
	for p: Vector2 in st:
		st3.append(Vector3(p.x, 0.0, p.y))
	return {"ok": true, "why": "", "n": count, "stations": st3, "xf": xfs, "hf": hf, 
		"hr": hr, "turn": turn, "centre": cen, 
		"front": Vector3(fn[mid].x, 0.0, fn[mid].y)}





static func _joins(runs: TrenchRuns, p: Vector2, ri: int) -> bool:
	var r: = JUNCTION_R + 0.8
	for k in 16:
		var a: = TAU * float(k) / 16.0
		for rr: float in [r * 0.5, r]:
			var q: = p + Vector2(cos(a), sin(a)) * rr
			if runs.sdf(q.x, q.y) < -0.2:
				var rj: = runs.run_at(q)
				if rj >= 0 and rj != ri:
					return true
	return false




static func _walk(runs: TrenchRuns, p0: Vector2, dir: Vector2, steps: int) -> PackedVector2Array:
	var out: = PackedVector2Array()
	var p: = p0
	var d: = dir
	for _i in steps:
		var q: = p + d * HALF
		if runs.sdf(q.x, q.y) < -0.15:



			var nrm: = Vector2( - d.y, d.x)
			q += nrm * (_hw(runs, q, nrm) - _hw(runs, q, - nrm)) * 0.5
		else:

			q = runs.ridge_point(q, 0.6)
			if q == Vector2.INF:
				return out
		var v: = q - p
		if v.length() < HALF * 0.4 or v.dot(d) <= 0.0:
			return out
		d = v.normalized()
		p = p + d * HALF
		out.append(p)
	return out





static func _goes_on(runs: TrenchRuns, p: Vector2, dir: Vector2) -> bool:


	var r: = maxf(1.6, _hw(runs, p, Vector2( - dir.y, dir.x)) + 1.1)
	for k in 13:
		var v: = dir.rotated(deg_to_rad(-75.0 + 12.5 * float(k)))
		var q: = p + v * r
		if runs.sdf(q.x, q.y) < -0.2:
			return true
	return false



static func _hw(runs: TrenchRuns, c: Vector2, dir: Vector2) -> float:
	if runs.sdf(c.x, c.y) >= 0.0:
		return 0.0
	var hi: = 2.2
	if runs.sdf(c.x + dir.x * hi, c.y + dir.y * hi) < 0.0:
		return hi
	var lo: = 0.0
	for _i in 10:
		var m: = (lo + hi) * 0.5
		if runs.sdf(c.x + dir.x * m, c.y + dir.y * m) < 0.0:
			lo = m
		else:
			hi = m
	return (lo + hi) * 0.5




static func _frame(c: Vector2, t: Vector2) -> Transform3D:
	var x: = Vector3(t.x, 0.0, t.y).normalized()
	var z: = Vector3( - t.y, 0.0, t.x).normalized()
	return Transform3D(Basis(x, Vector3.UP, z), Vector3(c.x, 0.0, c.y))




static func pack(f: Dictionary) -> Array:
	return [int(f.n), f.stations, f.xf, f.hf, f.hr, f.turn, f.centre, f.front]


static func unpack(a: Array) -> Dictionary:
	if a.size() < 8:
		return {"ok": false, "why": "BAD FIT"}
	var xfs: Array = []
	for x in a[2]:
		xfs.append(x as Transform3D)
	return {"ok": true, "why": "", "n": int(a[0]), "stations": a[1] as PackedVector3Array, 
		"xf": xfs, "hf": a[3] as PackedFloat32Array, "hr": a[4] as PackedFloat32Array, 
		"turn": a[5] as PackedFloat32Array, "centre": a[6] as Vector3, "front": a[7] as Vector3}





func setup(g: Node, in_team: int, f: Dictionary, preview: = false) -> void :
	game = g
	team = in_team
	_preview = preview
	_load_fit(f, in_team)
	_rng.seed = hash(Vector2i(roundi(centre.x * 10.0), roundi(centre.z * 10.0)))

	global_transform = _xf[n / 2]
	max_hp = maxf(RtsSettings.i().bunker_hp, 0.5)
	hp = max_hp
	_ref = ref_power(g)
	_ensure_model()
	_build_view("s0")
	if preview:
		_show(0.0)
		return
	if Net.role != Net.Role.OFF or ReplayRec.solo:
		NetWorks.born(g, self)
	_stake()



func _load_fit(f: Dictionary, in_team: int) -> void :
	_fit = f
	team = in_team
	dress = dress_of(in_team)
	_top = float(COVER_TOP.get(dress, 1.344))
	n = int(f.n)
	_hf = f.hf
	_hr = f.hr
	_st = f.stations
	_turn = f.turn
	_xf.clear()
	for x in f.xf:
		_xf.append(x as Transform3D)
	centre = f.centre
	front = f.front
	_inv.clear()
	for x: Transform3D in _xf:
		_inv.append(x.affine_inverse())
	rect = _deck_rect()






static func ghost_mesh(f: Dictionary, in_team: int) -> ArrayMesh:
	if not bool(f.get("ok", false)) or not _ensure_model():
		return null
	var b: = Bunker.new()
	b._load_fit(f, in_team)
	var places: = {}
	var stages: Dictionary = (layout().get("stages", {}) as Dictionary).get(b.dress, {})
	for nm in stages.get("s0", []):
		b._place(String(nm), places)
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var any: = false
	for layer in places:
		for pl: Array in places[layer]:
			var m: Mesh = pl[0]
			for s in m.get_surface_count():
				MeshRead.append(st, m, s, pl[1] as Transform3D)
				any = true
	b.free()
	return st.commit() if any else null




static func ref_power(g: Node) -> float:
	var ep = g.get("_explosion_preset") if g != null else null
	if ep != null and ep.has_method("breach_power"):
		var p: float = float(ep.breach_power(ExplosionFX.Kind.SHELL))\
		* float(ep.tier_size(ExplosionFX.Kind.SHELL))
		if p > 0.1:
			return p
	return 6.12


func _stake() -> void :
	var trench: TrenchNet = game.trench if game != null else null
	if trench == null:
		_raise()
		return
	var here: = trench.cell_of(centre)
	var meta: = {"bunker": get_instance_id(), "speed": TrenchNet.DIG_TIME / BUILD_WORK, 
		"crew": BUILD_CREW, "call": BUILD_CALL, "quiet": true, 
		"stand": stand_points(), "stand_at": centre}
	here = trench.plan_site(here, team, meta, TrenchNet.CELL)
	if here == TrenchNet.NONE:
		push_warning("[bunker] site off the grid at %v -- raising immediately" % centre)
		_raise()
		return
	site_cell = here
	_show(0.0)
	set_process(true)




func stand_points() -> Array:
	var out: Array = []
	var t0: = _xf[0].basis.x
	var t1: = _xf[n - 1].basis.x
	out.append(_st[0] - t0 * 0.9 + Vector3.DOWN * DEPTH)
	out.append(_st[n] + t1 * 0.9 + Vector3.DOWN * DEPTH)
	for i in n:
		out.append(_xf[i] * Vector3(0.0, 0.0, - (_hr[i] + BERM_REAR + 0.55)))
	return out



func finish_now() -> void :
	if NetWorks.outer(game):
		NetWorks.root(game, finish_now, [NetWorks.Ev.BUNKER_OP, self, NetWorks.Op.FINISH])
		return
	var trench: TrenchNet = game.trench if game != null else null
	if trench != null and site_cell.x > -9000:
		trench.unplan(site_cell)
	site_cell = Vector2i(-9999, -9999)
	_raise()


func on_cell_built(_cell: Vector2i) -> void :
	site_cell = Vector2i(-9999, -9999)
	_raise()



func _raise() -> void :
	if built:
		return
	built = true
	_show(1.0)
	_build_physics()
	_register()
	_make_slots()
	if game == null or _preview:
		return
	var tr: TrenchNet = game.trench
	if tr != null:
		tr.add_bunker(self)
	_evict()
	if game.has_method("rebuild_terrain_near"):
		game.rebuild_terrain_near(rect.grow(1.0), false)
	if game.has_method("_after_geometry_change"):
		game._after_geometry_change(PackedInt32Array(_boxes), [])
	if game.has_method("on_sound"):
		game.on_sound(null, centre, Game.Sfx.RESUPPLY, false)
	if log_on:
		print("[bunker] raised at (%.1f, %.1f) %s, %d modules, hf %s hr %s, %d boxes, %d posts"
			%[centre.x, centre.z, dress, n, str(_hf), str(_hr), _boxes.size(), _slots.size()])



func release() -> void :
	set_process(false)
	var tr: TrenchNet = game.trench if game != null else null
	if tr != null and site_cell.x > -9000:
		tr.unplan(site_cell)
	site_cell = Vector2i(-9999, -9999)
	if tr != null:
		tr.drop_bunker(self)
		if tr.runs != null:
			tr.runs.roof_off(self)
	_drop_physics()
	if game != null and game.arena != null and not _preview:
		for id: int in _boxes:
			game.arena.remove_box(id)
	_boxes.clear()
	_slots.clear()


func _exit_tree() -> void :
	if game != null and is_instance_valid(game):
		var list = game.get("bunkers")
		if list != null:
			list.erase(self)
	var tr = game.get("trench") if game != null and is_instance_valid(game) else null
	if tr != null and is_instance_valid(tr):
		tr.bunkers.erase(self)
		if tr.runs != null:
			tr.runs.roof_off(self)



func demolish() -> void :
	if NetWorks.outer(game):
		NetWorks.root(game, demolish, [NetWorks.Ev.BUNKER_OP, self, NetWorks.Op.DEMOLISH])
		return
	var gone: = PackedInt32Array(_boxes)
	var was: = built
	release()
	for k in _layers:
		var mi: MeshInstance3D = _layers[k]
		if is_instance_valid(mi):
			mi.queue_free()
	_layers.clear()
	fallen = true
	if game != null and not _preview:
		if not gone.is_empty() and game.has_method("_after_geometry_change"):
			game._after_geometry_change(gone, [rect])
		if was and game.has_method("rebuild_terrain_near"):
			game.rebuild_terrain_near(rect.grow(1.0), false)



func left() -> float:
	return clampf(hp / maxf(max_hp, 0.01), 0.0, 1.0)






func _build_view(key: String) -> void :
	_stage_key = key
	if not _ensure_model():
		_fallback_view()
		return
	var lay: = layout()
	var stages: Dictionary = (lay.get("stages", {}) as Dictionary).get(dress, {})
	var names: Array = []
	if key == "x":
		var col: Dictionary = stages.get("collapse", {})
		names.append_array(col.get("keep", []))
		names.append_array(col.get("rubble", []))
		names.append_array(col.get("ends", []))
	else:
		names.append_array(stages.get(key, []))
	var places: = {}
	for nm in names:
		_place(String(nm), places)
	var inv: = global_transform.affine_inverse()
	var faction: int = Game.faction_of(team)
	for layer: String in LAYERS:
		var list: Array = places.get(layer, [])
		var mi: MeshInstance3D = _layers.get(layer)
		if list.is_empty():
			if mi != null and is_instance_valid(mi):
				mi.mesh = null
				mi.visible = false
			continue
		var tools: = {}
		var order: Array = []
		for pl: Array in list:
			var m: Mesh = pl[0]
			var xf: Transform3D = inv * (pl[1] as Transform3D)
			for s in m.get_surface_count():
				var mat: = surface_mat(m.surface_get_material(s), game, faction)
				var k: = mat.get_instance_id() if mat != null else 0
				var stl: SurfaceTool = tools.get(k)
				if stl == null:
					stl = SurfaceTool.new()
					stl.begin(Mesh.PRIMITIVE_TRIANGLES)
					stl.set_material(mat)
					tools[k] = stl
					order.append(k)
				MeshRead.append(stl, m, s, xf)
		var am: = ArrayMesh.new()
		for k in order:
			(tools[k] as SurfaceTool).commit(am)
		if mi == null or not is_instance_valid(mi):
			mi = MeshInstance3D.new()
			mi.name = "Bunker_" + layer
			add_child(mi)
			_layers[layer] = mi
		mi.mesh = am
		mi.material_override = null
		mi.visible = true
		mi.position = Vector3.ZERO
		if layer == "net":


			mi.custom_aabb = am.get_aabb().grow(CAMO.AABB_GROW)
	if _ghost < 0.999:
		_apply_ghost()



static func _layer_of(info: Dictionary) -> String:
	var g: = String(info.get("group", ""))
	var ex: = String(info.get("extra", ""))
	var an: = String(info.get("anchor", ""))
	match g:
		"inner":
			return "inner"
		"wallf":
			return "wallf"
		"wallr":
			return "wallr"
		"berm":
			return "wallf" if ex == "f" else "wallr"
		"pier", "end":
			return "span" if an == "span" else "pier"
		"roof":
			return "roof"
		"cover", "kit":
			return "cover"
		"bag":
			return "bag"
		"net":
			return "net"
		"rubble":
			return "rubble"
	return ""




func _place(name: String, places: Dictionary) -> void :
	var info: = part_info(name)
	var m: Mesh = _meshes.get(name)
	if info.is_empty() or m == null:
		return
	var layer: = _layer_of(info)
	if layer == "":
		return
	var g: = String(info.get("group", ""))
	var ex: = String(info.get("extra", ""))
	var an: = String(info.get("anchor", "fixed"))
	var nx: Transform3D = _node_xf.get(name, Transform3D.IDENTITY)
	var list: Array = places.get(layer, [])
	match g:
		"pier":
			for k in n + 1:
				var sx: = _station_xf(k)
				var hfk: = _station_hf(k)
				var hrk: = _station_hr(k)
				var xf: Transform3D = sx * anchor_xf(an, hfk, hrk)
				if ex.begins_with("w"):
					var kx: = _wedge_scale(k, ex)
					xf = xf * Transform3D(Basis.from_scale(Vector3(kx, 1.0, 1.0)), Vector3.ZERO)
				list.append([m, xf * nx])
		"end":

			list.append([m, _xf[n - 1] * anchor_xf(an, _hf[n - 1], _hr[n - 1]) * nx])
			var mm: = _mirror(name)
			if mm != null:
				var mx: = Transform3D(Basis.from_scale(Vector3(-1.0, 1.0, 1.0)), Vector3.ZERO)
				list.append([mm, _xf[0] * anchor_xf(an, _hf[0], _hr[0]) * (mx * nx * mx)])
		"kit":

			var i: = n / 2
			list.append([m, _xf[i] * anchor_xf(an, _hf[i], _hr[i]) * nx])
		_:
			for i in n:
				list.append([m, _xf[i] * anchor_xf(an, _hf[i], _hr[i]) * nx])
	places[layer] = list




func _station_xf(k: int) -> Transform3D:
	var a: = _xf[clampi(k - 1, 0, n - 1)].basis.x
	var b: = _xf[clampi(k, 0, n - 1)].basis.x
	var x: = (a + b).normalized() if k > 0 and k < n else (b if k == 0 else a)
	var z: = Vector3( - x.z, 0.0, x.x)
	return Transform3D(Basis(x, Vector3.UP, z), _st[k])


func _station_hf(k: int) -> float:
	return (_hf[clampi(k - 1, 0, n - 1)] + _hf[clampi(k, 0, n - 1)]) * 0.5


func _station_hr(k: int) -> float:
	return (_hr[clampi(k - 1, 0, n - 1)] + _hr[clampi(k, 0, n - 1)]) * 0.5





func _wedge_scale(k: int, ex: String) -> float:
	if k <= 0 or k >= n or _turn.size() <= k:
		return 1.0
	var th: = absf(_turn[k])
	var s: = sin(th * 0.5) * 2.0
	var gf: = 0.0 if _turn[k] > 0.0 else s * (Z_FRONT_OUT + _station_hf(k) - HW_NOM)
	var gr: = s * ( - Z_REAR_OUT + _station_hr(k) - HW_NOM) if _turn[k] > 0.0 else 0.0
	var gap: = gf if ex == "wf" else (gr if ex == "wr" else maxf(gf, gr))
	return maxf(1.0, gap / WEDGE_W)




func _fallback_view() -> void :
	var batch: = BoxBatch.new()
	var mat: = StructureMat.mat("field_concrete")
	var inv: = global_transform.affine_inverse()
	for i in n:
		var b: = (inv * _xf[i]).basis
		var o: = (inv * _xf[i]).origin
		batch.add(o + b * Vector3(0.0, 0.25, _hf[i] + SETBACK + T_FRONT * 0.5), 
			Vector3(MODULE_L, 0.95, T_FRONT), mat, b)
		batch.add(o + b * Vector3(0.0, 0.25, - (_hr[i] + SETBACK + T_REAR * 0.5)), 
			Vector3(MODULE_L, 0.95, T_REAR), mat, b)
		batch.add(o + b * Vector3(0.0, 1.0, (_hf[i] - _hr[i]) * 0.5), 
			Vector3(MODULE_L, 0.5, _hf[i] + _hr[i] + 2.0 * SETBACK + T_FRONT + T_REAR), mat, b)
	var holder: = Node3D.new()
	holder.name = "Bunker_fallback"
	add_child(holder)
	batch.flush(holder)


func _process(delta: float) -> void :
	if not _debris.is_empty():
		_tick_debris(delta)
	if built:
		if _debris.is_empty():
			set_process(false)
		return
	if _preview or game == null or game.trench == null:
		return
	_show_t -= delta
	if _show_t > 0.0:
		return
	_show_t = 1.0 / SHOW_HZ
	var f: float = game.trench.work_progress(site_cell) if site_cell.x > -9000 else 1.0
	_show(f)





func _show(f: float) -> void :
	if absf(f - _shown) < 0.0005 and f < 1.0:
		return
	var was: = _shown
	_shown = f
	var present: Array = []
	for layer: String in LAYERS:
		var mi: MeshInstance3D = _layers.get(layer)
		if mi != null and is_instance_valid(mi) and mi.mesh != null:
			present.append(mi)
	var cnt: = present.size()
	if cnt == 0:
		return
	var span: = 1.0 / float(cnt)
	for i in cnt:
		var mi: MeshInstance3D = present[i]
		var a: = float(i) * span - span * 0.35
		var b: = float(i + 1) * span + span * 0.15
		if f >= 1.0 or f >= b:
			mi.visible = true
			mi.position = Vector3.ZERO
			if was < b and was >= 0.0 and f < 1.0:
				_seat_puff(mi)
			continue
		if f <= a or f <= 0.0:
			mi.visible = false
			continue
		var u: = clampf((f - a) / (b - a), 0.0, 1.0)
		var k: = u - 1.0
		var ease: = 1.0 + (OVERSHOOT + 1.0) * k * k * k + OVERSHOOT * k * k
		mi.visible = true
		mi.position = Vector3(0.0, - RISE * (1.0 - ease), 0.0)


func _seat_puff(mi: MeshInstance3D) -> void :
	if game == null or _preview or not game.has_method("spawn_dust") or mi.mesh == null:
		return
	var ab: = mi.mesh.get_aabb()
	game.spawn_dust(to_global(Vector3(ab.get_center().x, maxf(ab.position.y, 0.0), 
		ab.get_center().z)), Vector3.ZERO, 3, 0.9, 0.8)



func preview_progress(f: float) -> void :
	_shown = -1.0
	_show(f)








func _build_physics() -> void :
	_phys = StaticBody3D.new()
	_phys.name = "BunkerWalls"
	_phys.collision_layer = Soldier.LAYER_WORLD
	_phys.collision_mask = 0
	_phys.set_meta("bunker", self)
	add_child(_phys)
	_roof = StaticBody3D.new()
	_roof.name = "BunkerRoof"
	_roof.collision_layer = Soldier.LAYER_ROOF
	_roof.collision_mask = 0
	_roof.set_meta("bunker", self)
	add_child(_roof)
	var inv: = global_transform.affine_inverse()
	for i in n:
		var m: = inv * _xf[i]
		var zi: = _hf[i] + SETBACK
		var zm: = zi + 0.25
		var zo: = zi + T_FRONT



		_shape(_phys, m, Vector3( - HALF, FOOT, zi), Vector3(HALF, SILL, zo))
		_shape(_phys, m, Vector3( - HALF, LINTEL, zi), Vector3(HALF, ROOF_UNDER, zm))
		_shape(_phys, m, Vector3( - HALF, 0.58, zm), Vector3(HALF, ROOF_UNDER, zo))
		for sgn: float in [-1.0, 1.0]:
			_shape(_phys, m, Vector3(minf(sgn * THROAT_HW, sgn * HALF), SILL, zi), 
				Vector3(maxf(sgn * THROAT_HW, sgn * HALF), LINTEL, zm))
			_shape(_phys, m, Vector3(minf(sgn * 0.48, sgn * HALF), SILL, zm), 
				Vector3(maxf(sgn * 0.48, sgn * HALF), 0.58, zo))
		var ri: = - (_hr[i] + SETBACK)
		_shape(_phys, m, Vector3( - HALF, FOOT, ri - T_REAR), Vector3(HALF, ROOF_UNDER, ri))
		_shape(_roof, m, Vector3( - HALF, ROOF_UNDER, ri - T_REAR), Vector3(HALF, _top, zo))

	for e in 2:
		var i2: = 0 if e == 0 else n - 1
		var m2: = inv * _xf[i2]
		var x0: = - HALF - END_OUT if e == 0 else HALF
		var x1: = - HALF if e == 0 else HALF + END_OUT
		_shape(_phys, m2, Vector3(x0, FOOT, _hf[i2] + SETBACK), Vector3(x1, 0.62, _hf[i2] + 1.05))
		_shape(_phys, m2, Vector3(x0, FOOT, - (_hr[i2] + 1.05)), Vector3(x1, 0.62, - (_hr[i2] + SETBACK)))


func _shape(body: StaticBody3D, m: Transform3D, lo: Vector3, hi: Vector3) -> void :
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = Vector3(absf(hi.x - lo.x), absf(hi.y - lo.y), absf(hi.z - lo.z))
	cs.shape = bs
	cs.transform = m * Transform3D(Basis.IDENTITY, (lo + hi) * 0.5)
	body.add_child(cs)


func _drop_physics() -> void :
	for b in [_phys, _roof]:
		if b != null and is_instance_valid(b):
			(b as Node).queue_free()
	_phys = null
	_roof = null







func _register() -> void :
	if game == null or game.arena == null or _preview:
		return
	for i in n:
		for sgn: float in [-1.0, 1.0]:
			for side in 2:
				var z: = (_hf[i] + SETBACK + T_FRONT * 0.5) if side == 0\
				else - (_hr[i] + SETBACK + T_REAR * 0.5)
				var t: = T_FRONT if side == 0 else T_REAR
				var p: = _xf[i] * Vector3(sgn * HALF * 0.5, 0.0, z)
				var ax: = _xf[i].basis.x
				var az: = _xf[i].basis.z
				var ext: = (ax * HALF).abs() + (az * t).abs()
				var id: int = game.arena.add_box(p, Vector3(ext.x, ROOF_UNDER, ext.z), null, 
					{"phantom": true, "walk": false})
				if id >= 0:
					game.arena.boxes[id]["bunker"] = true
					_boxes.append(id)





func nav_blocks() -> Array:
	var out: Array = []
	if not built:
		return out
	for i in n:
		var fz0: = _hf[i] + (SETBACK if not fallen else 0.5)
		var fz1: = _hf[i] + BERM_FRONT
		var rz0: = _hr[i] + (SETBACK if not fallen else 0.5)
		var rz1: = _hr[i] + BERM_REAR
		var b: = _xf[i].basis
		out.append({"at": _xf[i] * Vector3(0.0, 0.0, (fz0 + fz1) * 0.5), "basis": b, 
			"size": Vector3(MODULE_L, 1.0, fz1 - fz0)})
		out.append({"at": _xf[i] * Vector3(0.0, 0.0, - (rz0 + rz1) * 0.5), "basis": b, 
			"size": Vector3(MODULE_L, 1.0, rz1 - rz0)})
	for e in 2:
		var i2: = 0 if e == 0 else n - 1
		var b2: = _xf[i2].basis
		var xc: = - (HALF + END_OUT * 0.5) if e == 0 else HALF + END_OUT * 0.5
		var fz0: = _hf[i2] + SETBACK
		var fz1: = _hf[i2] + BERM_FRONT
		var rz0: = _hr[i2] + SETBACK
		var rz1: = _hr[i2] + BERM_REAR
		out.append({"at": _xf[i2] * Vector3(xc, 0.0, (fz0 + fz1) * 0.5), "basis": b2, 
			"size": Vector3(END_OUT, 1.0, fz1 - fz0)})
		out.append({"at": _xf[i2] * Vector3(xc, 0.0, - (rz0 + rz1) * 0.5), "basis": b2, 
			"size": Vector3(END_OUT, 1.0, rz1 - rz0)})
	return out





func lanes() -> Array:
	var out: Array = []
	if not built:
		return out




	for i in n:
		out.append({"a": _st[i], "b": _st[i + 1], "hw": minf(_hf[i], _hr[i]) + 0.35})
	out.append({"a": _st[0] - _xf[0].basis.x * (END_OUT + 0.6), "b": _st[0], 
		"hw": minf(_hf[0], _hr[0])})
	out.append({"a": _st[n], "b": _st[n] + _xf[n - 1].basis.x * (END_OUT + 0.6), 
		"hw": minf(_hf[n - 1], _hr[n - 1])})
	return out




func _evict() -> void :
	if game == null or Net.puppet() or game.get("soldiers") == null:
		return
	for s in game.near(centre, float(n) * HALF + END_OUT + 3.0):
		if not is_instance_valid(s) or s.dead:
			continue
		var p: Vector3 = s.global_position
		for i in n:
			var l: = _inv[i] * p
			var x0: = - HALF - (END_OUT if i == 0 else 0.0)
			var x1: = HALF + (END_OUT if i == n - 1 else 0.0)
			if l.x < x0 - 0.3 or l.x > x1 + 0.3:
				continue
			var inf_: = l.z > _hf[i] + SETBACK - 0.35 and l.z < _hf[i] + SETBACK + T_FRONT + 0.35
			var inr: = l.z < - (_hr[i] + SETBACK) + 0.35 and l.z > - (_hr[i] + SETBACK + T_REAR) - 0.35
			if not inf_ and not inr:
				continue
			var to: Vector3
			if p.y < -0.5:
				to = _xf[i] * Vector3(clampf(l.x, - HALF, HALF), - DEPTH, 0.0)
			elif inf_:
				to = _xf[i] * Vector3(l.x, 0.0, _hf[i] + BERM_FRONT + 0.6)
			else:
				to = _xf[i] * Vector3(l.x, 0.0, - (_hr[i] + BERM_REAR + 0.6))
			to.y = p.y if p.y >= -0.5 else - DEPTH
			s.global_position = to
			break






func _make_slots() -> void :
	_slots.clear()
	for i in n:
		var m: = _xf[i]
		var fn: = m.basis.z
		var cp: = CoverPoint.new()
		cp.position = m * Vector3(0.0, - DEPTH, _hf[i] - POST_IN)
		cp.normal = - fn
		cp.kind = CoverPoint.Kind.TRENCH
		cp.half_width = 0.45
		cp.window = true
		cp.roofed = true
		var sill_in: = m * Vector3(0.0, SILL, _hf[i] + SETBACK)
		cp.brace_at = sill_in - fn * 0.04
		cp.mount_at = cp.brace_at
		cp.mass_lip = sill_in
		cp.mass_crown = m * Vector3(0.0, MOUTH_SILL, _hf[i] + SETBACK + T_FRONT)
		cp.mass_depth = T_FRONT
		_slots.append(cp)



func embrasures() -> Array[CoverPoint]:
	if not built or fallen:
		var none: Array[CoverPoint] = []
		return none
	return _slots



func roof_slots(keep: Array = []) -> Array:
	var out: Array = []
	for cp: CoverPoint in embrasures():
		var by: Node = cp.reserved_by
		if by != null and is_instance_valid(by):
			var his: bool = (by in keep) or (by.get("brain") != null and by.get("brain") in keep)
			if not his:
				continue
		out.append(cp)
	return out




func ground_spot(i: int) -> Vector3:
	var k: = clampi(n / 2 + ((i + 1) / 2) * (1 if i % 2 == 0 else -1), 0, n - 1)
	var x: = 0.3 * (1.0 if (i / 2) % 2 == 0 else -1.0)
	return _xf[k] * Vector3(x, - DEPTH, - minf(_hr[k] * 0.4, 0.25))


func cue_height() -> float:
	return _top + 1.6







func contains(p: Vector3, pad: = 0.0) -> bool:
	if not built or fallen or p.y > ROOF_UNDER:
		return false
	for i in n:
		var l: = _inv[i] * p
		if absf(l.x) <= HALF + pad + 0.02 and l.z <= _hf[i] + SETBACK + pad\
		and l.z >= - (_hr[i] + SETBACK) - pad:
			return true
	return false



func same_storey(at: Vector3, p: Vector3, pad: = 0.0) -> bool:
	return contains(p, pad) and (at.y < -0.5) == (p.y < -0.5)




func roofed(feet: Vector3) -> bool:
	if not built or fallen or not shelter_on or feet.y > TrenchNet.SHELTER_FLOOR:
		return false
	for i in n:
		var l: = _inv[i] * feet
		if absf(l.x) <= HALF + 0.02 and l.z <= _hf[i] + SETBACK and l.z >= - (_hr[i] + SETBACK):
			return true
	return false






func shields(feet: Vector3, burst: Vector3) -> bool:
	if not roofed(feet):
		return false
	for i in n:
		var l: = _inv[i] * burst
		var x1: = HALF + (END_OUT if i == n - 1 else 0.0) + 0.1
		var x0: = - HALF - (END_OUT if i == 0 else 0.0) - 0.1
		if l.x >= x0 and l.x <= x1 and l.y < ROOF_UNDER\
		and l.z <= _hf[i] + SETBACK and l.z >= - (_hr[i] + SETBACK):
			return false

		var mouth: = Vector3(0.0, 0.3, _hf[i] + SETBACK + T_FRONT)
		if l.z > _hf[i] + SETBACK and l.distance_to(mouth) < 1.6:
			return false
	var tr = game.get("trench") if game != null else null
	if tr != null and tr.runs != null and burst.y < ROOF_UNDER - 0.2\
	and tr.runs.sdf(burst.x, burst.z) < 0.0:
		return false
	return true




func covers(p: Vector3, grow: = 0.5) -> bool:
	if fallen:
		return false
	for i in n:
		var l: = _inv[i] * p
		var x0: = - HALF - (END_OUT if i == 0 else 0.0) - grow
		var x1: = HALF + (END_OUT if i == n - 1 else 0.0) + grow
		if l.x >= x0 and l.x <= x1 and l.z <= _hf[i] + BERM_FRONT + grow\
		and l.z >= - (_hr[i] + BERM_REAR) - grow:
			return true
	return false




func covers_post(p: Vector3) -> bool:
	if not built or fallen:
		return false
	for i in n:
		var l: = _inv[i] * p
		var x0: = - HALF - (END_OUT if i == 0 else 0.0) - 0.2
		var x1: = HALF + (END_OUT if i == n - 1 else 0.0) + 0.2
		if l.x >= x0 and l.x <= x1 and l.z <= _hf[i] + 0.3 and l.z >= - (_hr[i] + 0.3):
			return true
	return false






func bars(p: Vector2, slack: float) -> bool:
	if not built:
		return false
	var q: = Vector3(p.x, 0.0, p.y)
	for i in n:
		var l: = _inv[i] * q


		var x0: = ( - HALF - END_OUT + slack) if i == 0 else - HALF - 0.02
		var x1: = (HALF + END_OUT - slack) if i == n - 1 else HALF + 0.02
		if l.x >= x0 and l.x <= x1 and l.z <= _hf[i] + BERM_FRONT\
		and l.z >= - (_hr[i] + BERM_REAR):
			return true
	return false




func roof_hit(a: Vector3, b: Vector3) -> bool:
	if not built or fallen or not shelter_on:
		return false
	var best: = INF
	for i in n:
		var la: = _inv[i] * a
		var lb: = _inv[i] * b
		var box: = AABB(Vector3( - HALF - 0.08, ROOF_UNDER, - (_hr[i] + SETBACK + T_REAR) - 0.3), 
			Vector3(MODULE_L + 0.16, _top - ROOF_UNDER + 0.35, 
				_hf[i] + _hr[i] + 2.0 * SETBACK + T_FRONT + T_REAR + 0.6))
		var hit = box.intersects_segment(la, lb)
		if hit == null:
			continue
		var d: = la.distance_to(hit as Vector3)
		if d < best:
			best = d
			roof_hit_point = _xf[i] * (hit as Vector3)
	return best < INF



func roof_top() -> Vector3:
	return centre + Vector3.UP * _top



func _deck_rect() -> Rect2:
	var r: = Rect2(Vector2(centre.x, centre.z), Vector2.ZERO)
	for i in n:
		var x0: = - HALF - (END_OUT if i == 0 else 0.0)
		var x1: = HALF + (END_OUT if i == n - 1 else 0.0)
		for x: float in [x0, x1]:
			for z: float in [_hf[i] + BERM_FRONT, - (_hr[i] + BERM_REAR)]:
				var w: = _xf[i] * Vector3(x, 0.0, z)
				r = r.expand(Vector2(w.x, w.z))
	return r



func span_half() -> float:
	return float(n) * HALF + END_OUT



func mouths() -> PackedVector3Array:
	var out: = PackedVector3Array()
	for i in n:
		out.append(_xf[i] * Vector3(0.0, 0.33, _hf[i] + SETBACK + T_FRONT))
	return out


func module_xf(i: int) -> Transform3D:
	return _xf[clampi(i, 0, n - 1)]


func module_hf(i: int) -> float:
	return _hf[clampi(i, 0, n - 1)]


func module_hr(i: int) -> float:
	return _hr[clampi(i, 0, n - 1)]


func stations() -> PackedVector3Array:
	return _st


func cover_top() -> float:
	return _top


func layer_count() -> int:
	var k: = 0
	for layer in _layers:
		var mi: MeshInstance3D = _layers[layer]
		if is_instance_valid(mi) and mi.mesh != null and mi.visible:
			k += 1
	return k


func box_ids() -> Array[int]:
	return _boxes






func take_blast(at: Vector3, radius: float, power: float) -> Rect2:
	if not built or fallen or radius <= 0.0 or power <= 0.0:
		return Rect2()
	var now: float = float(SimClock.ms()) * 0.001
	if now - hit_at < HIT_GAP:
		return Rect2()
	var gap: = _gap(at)
	if gap > radius:
		return Rect2()
	var got: float = power * (1.0 - clampf(gap, 0.0, radius) / radius)
	if got < DAMAGE_MIN:
		return Rect2()
	var eq: = pow(got / maxf(_ref, 0.1), SOAK)
	var slit: = false
	for m: Vector3 in mouths():
		if m.distance_to(at) < SLIT_NEAR:
			slit = true
			break
	if slit:
		eq *= SLIT_MUL
	hit_at = now
	hits += 1
	hp -= eq
	if log_on:
		print("[bunker] hit %d: power %.2f gap %.2f got %.2f -> %.2f of a tank round%s, hp %.2f / %.2f"
			%[hits, power, gap, got, eq, " (at a slit)" if slit else "", hp, max_hp])
	if Net.tells():
		NetWorks.note(game, [NetWorks.Ev.BUNKER_HIT, self, hp])
	_advance_stage()
	return Rect2()




func _gap(at: Vector3) -> float:
	var best: = INF
	for i in n:
		var l: = _inv[i] * at
		var x0: = - HALF - (END_OUT if i == 0 else 0.0)
		var x1: = HALF + (END_OUT if i == n - 1 else 0.0)
		var dx: = maxf(maxf(x0 - l.x, l.x - x1), 0.0)
		var dz: = maxf(maxf( - (_hr[i] + SETBACK + T_REAR) - l.z, l.z - (_hf[i] + SETBACK + T_FRONT)), 0.0)
		var dy: = maxf(l.y - (_top + 1.5), 0.0)
		best = minf(best, Vector3(dx, dy, dz).length())
	return best


func _advance_stage() -> void :
	var want: = 0
	for k in STAGE_AT.size():
		if hp <= max_hp * float(STAGE_AT[k]):
			want = k + 1
	if hp <= 0.0:
		_collapse()
		return
	while stage < want:
		stage += 1
		_shed(stage)





func _shed(s: int) -> void :
	var col: Dictionary = ((layout().get("stages", {}) as Dictionary).get(dress, {})\
	as Dictionary).get("collapse", {})
	var frags: Array = col.get("frags", [])
	_build_view("s%d" % s)


	var loose: Array = []
	var want: = 2 if s == 1 else 3
	for nm in frags:
		var ex: = String(part_info(String(nm)).get("extra", ""))
		var small: = ex.begins_with("bag") or ex.begins_with("clod") or ex.begins_with("tyre")
		if small and loose.size() < want and (s == 2 or ex.begins_with("bag")):
			loose.append(String(nm))
	var i: = clampi(n / 2 + (1 if s == 2 and n > 1 else 0), 0, n - 1)
	for k in loose.size():
		_loose_part(String(loose[k]), i, float(k) * 0.05, 1.2)
	if game != null and not _preview:
		if game.has_method("spawn_dust"):
			game.spawn_dust(_xf[i] * Vector3(0.0, 0.6, _hf[i] + 0.8), front, 8, 1.4, 1.6)
		var fx = game.get("_collapse_dust_fx")
		if s == 2 and fx != null and fx.has_method("play"):
			fx.play(&"breach", _xf[i] * Vector3(0.0, 0.0, _hf[i] + SETBACK + T_FRONT), 0.8, front)
		if game.has_method("on_sound"):
			game.on_sound(null, centre + Vector3.UP, Game.Sfx.IMPACT, true, 2.0)
	set_process(true)







func _collapse() -> void :
	if fallen:
		return
	fallen = true
	stage = 3
	if game != null and not _preview and not Net.puppet():
		_crush()
	_drop_physics()
	var gone: = PackedInt32Array()
	if game != null and game.arena != null and not _preview:
		for id: int in _boxes:
			game.arena.remove_box(id)
			gone.append(id)
	_boxes.clear()
	if game != null and not _preview and game.trench != null:

		game.trench.drop_bunker(self)
		if game.trench.runs != null:
			game.trench.runs.mark_roof(self)
	_ghost = 1.0
	_throw_frags()
	_build_view("x")
	_show(1.0)
	_rubble()
	if game != null and not _preview:
		var cfx = game.get("collapse_fx")
		if cfx != null and cfx.has_method("burst"):
			var area: = Rect2(Vector2(centre.x, centre.z) - Vector2(1.6, 1.6), Vector2(3.2, 3.2))
			cfx.burst(area, 0.9, 34, 0.32, StructureMat.mat("field_concrete" if dress == "blue"
				else ("beam" if dress == "red" else "sandbag")), _rng, 3.2, 2.6, - DEPTH)
		var dfx = game.get("_collapse_dust_fx")
		if dfx == null or not dfx.has_method("play") or not dfx.play(&"roof", centre, 0.85):
			if game.has_method("spawn_dust"):
				game.spawn_dust(centre + Vector3.UP * 0.8, Vector3.ZERO, 16, 2.2, 2.4)
		if game.has_method("on_sound"):
			game.on_sound(null, centre + Vector3.UP, Game.Sfx.BLAST, true, 3.0)
		if game.has_method("_after_geometry_change"):
			game._after_geometry_change(PackedInt32Array(_boxes) + gone, [rect])
		if game.has_method("rebuild_terrain_near"):
			game.rebuild_terrain_near(rect.grow(1.0), false)
	if log_on:
		print("[bunker] down at (%.1f, %.1f) after %d hits" % [centre.x, centre.z, hits])
	set_process(true)


func _crush() -> void :
	for s in game.near(centre, span_half() + 3.0):
		if not is_instance_valid(s) or s.dead:
			continue
		var p: Vector3 = s.global_position
		var under: = false
		for i in n:
			var l: = _inv[i] * p
			if absf(l.x) <= HALF + 0.1 and l.z <= _hf[i] + SETBACK and l.z >= - (_hr[i] + SETBACK)\
			and p.y < ROOF_UNDER:
				under = true
				break
		if not under:
			continue
		s.take_damage(COLLAPSE_DAMAGE * _rng.randf_range(0.8, 1.25), null)
		s.add_suppression(1.0)



func _throw_frags() -> void :
	var col: Dictionary = ((layout().get("stages", {}) as Dictionary).get(dress, {})\
	as Dictionary).get("collapse", {})
	for i in n:
		var k: = 0
		for nm in col.get("frags", []):
			_loose_part(String(nm), i, 0.05 * float(k) + _rng.randf_range(0.0, 0.12), 1.0)
			k += 1




func _loose_part(name: String, i: int, delay: float, kick: float) -> void :
	var m: Mesh = _meshes.get(name)
	var info: = part_info(name)
	if m == null or info.is_empty():
		return
	var an: = String(info.get("anchor", "fixed"))
	var nx: Transform3D = _node_xf.get(name, Transform3D.IDENTITY)
	var mi: = MeshInstance3D.new()
	mi.mesh = m
	var faction: int = Game.faction_of(team)
	for s in m.get_surface_count():
		mi.set_surface_override_material(s, surface_mat(m.surface_get_material(s), game, faction))
	add_child(mi)
	var wx: = _xf[i] * anchor_xf(an, _hf[i], _hr[i]) * nx
	mi.transform = global_transform.affine_inverse() * wx
	var l: = _inv[i] * wx.origin

	var in_channel: = l.z < _hf[i] and l.z > - _hr[i]
	var land: = - DEPTH + 0.12 if in_channel else 0.05
	var away: = _xf[i].basis.z * signf(l.z if absf(l.z) > 0.05 else 1.0)
	var vel: = ( - away if in_channel else away) * _rng.randf_range(0.3, 1.4) * kick\
	+ Vector3(_rng.randf_range(-0.4, 0.4), _rng.randf_range(0.6, 2.2) * kick, _rng.randf_range(-0.4, 0.4))
	var spin: = Vector3(_rng.randf_range(-1.0, 1.0), _rng.randf_range(-0.6, 0.6), 
		_rng.randf_range(-1.0, 1.0)).normalized() * _rng.randf_range(0.6, 2.4) * kick
	var ab: = m.get_aabb()
	_debris.append({"node": mi, "vel": vel, "spin": spin, "t": - delay, 
		"land_y": land + ab.size.y * 0.35, "lie": 0.0, "bounced": false})
	set_process(true)


func _tick_debris(delta: float) -> void :
	var live: Array = []
	for d in _debris:
		if not is_instance_valid(d.node):
			continue
		var mi: MeshInstance3D = d.node
		d.t += delta
		if d.t < 0.0:
			live.append(d)
			continue
		if d.lie <= 0.0:
			var v: Vector3 = d.vel
			v.y -= GRAVITY * delta
			var g: = mi.global_transform
			g.origin += v * delta
			var sp: Vector3 = d.spin
			if sp.length_squared() > 0.0001:
				g.basis = Basis(sp.normalized(), sp.length() * delta) * g.basis
			if g.origin.y <= float(d.land_y):
				g.origin.y = float(d.land_y)
				if v.y < -3.0 and not bool(d.bounced):
					d.bounced = true
					v.y = - v.y * 0.18
					v.x *= 0.5
					v.z *= 0.5
					sp *= 0.35
				else:
					v = Vector3.ZERO
					sp = Vector3.ZERO
					d.lie = 0.001
			d.vel = v
			d.spin = sp
			mi.global_transform = g
			live.append(d)
			continue
		d.lie += delta
		if d.lie < DEBRIS_LIE:
			live.append(d)
			continue
		var g2: = mi.global_transform
		g2.origin.y -= delta / DEBRIS_SINK * 1.2
		mi.global_transform = g2
		if d.lie < DEBRIS_LIE + DEBRIS_SINK:
			live.append(d)
		else:
			mi.queue_free()
	_debris = live




func _rubble() -> void :
	if _preview:
		return
	_rubble_body = StaticBody3D.new()
	_rubble_body.name = "BunkerRubble"
	_rubble_body.collision_layer = Soldier.LAYER_WORLD
	_rubble_body.collision_mask = 0
	add_child(_rubble_body)
	var inv: = global_transform.affine_inverse()
	for i in n:
		var m: = inv * _xf[i]
		_shape(_rubble_body, m, Vector3( - HALF, FOOT, _hf[i] + 0.5), 
			Vector3(HALF, 0.42, _hf[i] + SETBACK + T_FRONT))
		_shape(_rubble_body, m, Vector3( - HALF, FOOT, - (_hr[i] + SETBACK + T_REAR)), 
			Vector3(HALF, 0.36, - (_hr[i] + 0.5)))



	for e in 2:
		var i2: = 0 if e == 0 else n - 1
		var m2: = inv * _xf[i2]
		var x0: = - HALF - END_OUT if e == 0 else HALF
		var x1: = - HALF if e == 0 else HALF + END_OUT
		_shape(_rubble_body, m2, Vector3(x0, FOOT, _hf[i2] + SETBACK), Vector3(x1, 0.62, _hf[i2] + 1.05))
		_shape(_rubble_body, m2, Vector3(x0, FOOT, - (_hr[i2] + 1.05)), Vector3(x1, 0.62, - (_hr[i2] + SETBACK)))
	if game == null or game.arena == null:
		return
	for i in n:
		for side in 2:
			var z: = (_hf[i] + 0.5 + SETBACK + T_FRONT) * 0.5 if side == 0\
			else - (_hr[i] + 0.5 + SETBACK + T_REAR) * 0.5
			var t: = (SETBACK + T_FRONT - 0.5) if side == 0 else (SETBACK + T_REAR - 0.5)
			var ext: = (_xf[i].basis.x * MODULE_L).abs() + (_xf[i].basis.z * t).abs()
			var id: int = game.arena.add_box(_xf[i] * Vector3(0.0, 0.0, z), 
				Vector3(ext.x, 0.42, ext.z), null, {"phantom": true, "walk": false})
			if id >= 0:
				game.arena.boxes[id]["bunker"] = true
				game.arena.boxes[id]["wall_rubble"] = true
				_boxes.append(id)



func chip(_amount: float) -> void :
	pass









func tick_view(watcher: int) -> void :
	if not built or fallen or game == null:
		return
	var now: = float(SimClock.ms()) * 0.001
	var dt: = clampf(now - _view_t, 0.0, 0.25) if _view_t > 0.0 else 0.0
	_view_t = now
	var open: = _ghost < 0.999
	var any: = false
	for s in game.near(centre, span_half() + 2.0):
		if not is_instance_valid(s) or s.dead or (watcher >= 0 and s.team != watcher):
			continue
		var p: Vector3 = s.global_position
		if p.y > ROOF_UNDER:
			continue
		if contains(p, KEEP_PAD if open else OPEN_INSET):
			any = true
			break
	if any:
		_ghost_seen = now
	var want: = RoofView.roof_ghost if now - _ghost_seen < HOLD_S else 1.0
	if absf(_ghost - want) < 0.001:
		return
	_ghost = move_toward(_ghost, want, FADE_RATE * maxf(dt, 1.0 / 60.0))
	_apply_ghost()


func _apply_ghost() -> void :
	var on: = _ghost < 0.999
	if on and _ghost_mat == null:
		_ghost_mat = StandardMaterial3D.new()
		_ghost_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_ghost_mat.vertex_color_use_as_albedo = true
		_ghost_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		_ghost_mat.roughness = 1.0
		_ghost_mat.render_priority = RoofView.RANK_FIRST
	if on:
		var tint: = Color(0.62, 0.6, 0.56) if dress == "blue" else\
		(Color(0.46, 0.4, 0.32) if dress == "red" else Color(0.44, 0.42, 0.36))
		if StructureMat.winter:
			tint = tint.lerp(Color(0.86, 0.88, 0.9), 0.55)
		tint.a = _ghost
		_ghost_mat.albedo_color = tint
	for layer: String in ROOF_LAYERS:
		var mi: MeshInstance3D = _layers.get(layer)
		if mi == null or not is_instance_valid(mi):
			continue
		if layer == "net":
			mi.visible = not on and mi.mesh != null
			continue
		mi.material_override = _ghost_mat if on else null
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if on\
		else GeometryInstance3D.SHADOW_CASTING_SETTING_ON



func ghost_alpha() -> float:
	return _ghost






func target() -> Target:
	return Target.new(self)


class Target extends StructureDamage.Target:
	func _init(h: Node3D) -> void :
		super (h)

	func standing() -> bool:
		return host != null and is_instance_valid(host) and bool(host.built)\
		and not bool(host.fallen)

	func team() -> int:
		return int(host.team) if standing() else -1

	func centre() -> Vector3:
		return host.centre

	func half_extent() -> Vector2:
		var h: float = host.span_half()
		return Vector2(h, h)

	func aim_point(from: Vector3) -> Vector3:
		var best: Vector3 = host.centre + Vector3.UP * 0.6
		var bd: = INF
		for m: Vector3 in host.mouths():
			var d: = m.distance_squared_to(from)
			if d < bd:
				bd = d
				best = m
		return best

	func footprint_has(p: Vector3, grow: float) -> bool:
		return host.covers(p, grow)

	func chip(amount: float) -> void :
		if standing():
			host.chip(amount)
