class_name HillRuins
extends Node3D

































const STRIDE: = 20

const COURSE: = 0.58
const BLOCK_L: = 1.25
const FACE_D: = 0.36
const JOINT: = 0.045
const MISS_BODY: = 0.022
const MISS_CAP: = 0.17
const EROSION: = 0.55

const DOOR_TOP: = 3.0
const SILL: = 1.05
const WINDOW: = 1.25


enum Open{DOOR, WINDOW, GAP, ARCH}

static var off: = UserArgs.args.has("--noruins")

var arena: Node = null
var rock: TerraceSet = null
var ruins: = 0
var volumes: = 0
var instances: = 0
var kinds: = {}
var build_ms: = 0.0
var _s: HillSites.Site = null
var _y: = 0.0
var _rng: = RandomNumberGenerator.new()
var _bufs: = {}
var _mmis: Array[MultiMeshInstance3D] = []
var _mat: Material = null


var _pave_mat: Material = null
var _sand_mat: Material = null
var _body: StaticBody3D = null

var _drifts: Array = []
var _beams: = 0
var _runs: = 0

var _flat_caps: = false
var _sand_mis: Array[MeshInstance3D] = []


var _ruin_vols: Array[int] = []
var _vols: = {}
var _ruin_rects: Array[Rect2] = []
var _vols_of: Array = []

var _mm_bufs: Array[PackedFloat32Array] = []

const HP_PER_M: = 2.2
const HP_LEAST: = 1.2

const REACH_K: = 1.1
const RAM_K: = 2.0

const HEAP_SHARE: = 0.45
static var no_fall: = UserArgs.args.has("--noruinfall")
static var _meshes: = {}


func build(a: Node, ts: TerraceSet) -> void :
	var t0: = Time.get_ticks_usec()
	arena = a
	rock = ts
	name = "Ruins"
	for s: HillSites.Site in ts.sites:

		if s.village:
			continue
		_s = s
		_y = s.y
		_rng.seed = s.seed_v
		_bufs.clear()
		_ruin_vols.clear()
		_body = StaticBody3D.new()
		_body.name = "Ruin%d" % s.terrace
		_body.collision_layer = 1
		_body.collision_mask = 0
		add_child(_body)
		match s.kind:
			HillSites.Kind.TEMPLE:
				_temple()
			HillSites.Kind.CITADEL:
				_citadel()
			HillSites.Kind.CARAVANSERAI:
				_khan()
			HillSites.Kind.TOMBS:
				_tombs()
			HillSites.Kind.COLONNADE:
				_colonnade()
			HillSites.Kind.PALACE:
				_palace()
			HillSites.Kind.HIGH_PLACE:
				_high_place()
		_rubble()
		_flush("Ruin%d_" % s.terrace)
		ruins += 1
		var kn: String = HillSites.KIND_NAME[s.kind]
		kinds[kn] = int(kinds.get(kn, 0)) + 1
	build_ms = float(Time.get_ticks_usec() - t0) * 0.001



static var old_look: = UserArgs.args.has("--oldruinlook")


const AGE: = {"age_contrast": 0.7, "age_mottle": 0.75, "age_edges": 0.8, "age_detail": 0.65, "age_sat": 0.66}
const AGE_RELIEF: = 1.3
const AGE_STREAK: = 0.22
const AGE_BLEACH: = 0.12



func bind_stone(skin: Node) -> void :
	var src = skin.get("mat_stone") if skin != null else null
	if src is ShaderMaterial:
		var m: = (src as ShaderMaterial).duplicate() as ShaderMaterial
		m.set_shader_parameter("destr_active", 0.0)


		var tint = m.get_shader_parameter("tint")
		if tint is Color and int(arena.get("style")) == MatchConfig.Style.DESERT:
			m.set_shader_parameter("tint", (tint as Color) * Color(1.06, 0.97, 0.85))
		if not old_look:
			for key: String in AGE:
				m.set_shader_parameter(key, AGE[key])
			var ns = m.get_shader_parameter("normal_scale")
			m.set_shader_parameter("normal_scale", (float(ns) if ns != null else 0.75) * AGE_RELIEF)
			m.set_shader_parameter("streak", AGE_STREAK)
			m.set_shader_parameter("bleach", AGE_BLEACH)
		_mat = m
		var pm: = m.duplicate() as ShaderMaterial
		var ts = pm.get_shader_parameter("top_sand")
		pm.set_shader_parameter("top_sand", (float(ts) if ts != null else 0.6) * 0.25)
		_pave_mat = pm
	else:
		var sm: = StandardMaterial3D.new()
		sm.albedo_color = Color(0.8, 0.68, 0.52)
		sm.roughness = 0.92
		sm.vertex_color_use_as_albedo = true
		_mat = sm
	if _pave_mat == null:
		_pave_mat = _mat
	for mmi in _mmis:
		if is_instance_valid(mmi):
			mmi.material_override = _pave_mat if StringName(mmi.get_meta("key", &"")) == &"slab" else _mat
	var sand = skin.get("mat_sand") if skin != null else null
	_sand_mat = sand if sand is Material else _mat
	for mi in _sand_mis:
		if is_instance_valid(mi):
			mi.material_override = _sand_mat


func summary() -> String:
	return "%d ruins %s, %d volumes, %d stones (%d of them rubble), %.0f ms" % [ruins, str(kinds), volumes, instances, 
		rubble, build_ms]






func _own() -> void :
	_vols_of.append(_ruin_vols.duplicate())
	if _ruin_vols.is_empty():
		_ruin_rects.append(Rect2())
		return
	var cell: = 3.0
	var grid: = {}
	var all: = Rect2()
	for vid in _ruin_vols:
		var v: Dictionary = _vols[vid]
		var b: Vector3 = v.base
		var sz: Vector3 = v.size
		var r: = Rect2(Vector2(b.x - sz.x * 0.5, b.z - sz.z * 0.5), Vector2(sz.x, sz.z)).grow(0.25)
		all = r if all.size == Vector2.ZERO else all.merge(r)
		for cy in range(floori(r.position.y / cell), floori(r.end.y / cell) + 1):
			for cx in range(floori(r.position.x / cell), floori(r.end.x / cell) + 1):
				var k: = Vector2i(cx, cy)
				if not grid.has(k):
					grid[k] = []
				(grid[k] as Array).append(vid)
	_ruin_rects.append(all.grow(2.0))
	var mi: = _mmis.size()
	for key: StringName in _bufs:
		var buf: PackedFloat32Array = _bufs[key]
		var n: = buf.size() / STRIDE
		if n == 0:
			continue
		for i in n:
			var o: = Vector3(buf[i * STRIDE + 3], buf[i * STRIDE + 7], buf[i * STRIDE + 11])
			var k: = Vector2i(floori(o.x / cell), floori(o.z / cell))
			for vid in grid.get(k, []):
				var v: Dictionary = _vols[vid]
				var b: Vector3 = v.base
				var sz: Vector3 = v.size
				if absf(o.x - b.x) <= sz.x * 0.5 + 0.25 and absf(o.z - b.z) <= sz.z * 0.5 + 0.25\
				and o.y >= b.y - 0.3 and o.y <= b.y + sz.y + 0.4:
					var st: PackedInt32Array = v.stones
					st.append(mi)
					st.append(i)
					v.stones = st
					break
		mi += 1






func blast(at: Vector3, radius: float, power: float, ramming: = false) -> Array:
	var out: Array = []
	if no_fall or radius <= 0.0 or power <= 0.0 or _vols.is_empty():
		return out
	var reach: = radius * REACH_K
	var flat: = Vector2(at.x, at.z)
	var hit: = {}
	for ri in _ruin_rects.size():
		if not _ruin_rects[ri].grow(reach).has_point(flat):
			continue
		hit[ri] = true
	if hit.is_empty():
		return out
	var falling: Array[int] = []
	var near: Array[int] = []
	for ri: int in hit:
		near.append_array(_vols_of[ri])
	for vid: int in near:
		var v: Dictionary = _vols[vid]
		if float(v.hp) <= 0.0:
			continue
		var b: Vector3 = v.base
		var sz: Vector3 = v.size
		var dx: = maxf(absf(at.x - b.x) - sz.x * 0.5, 0.0)
		var dz: = maxf(absf(at.z - b.z) - sz.z * 0.5, 0.0)
		var dy: = maxf(maxf(b.y - at.y, at.y - (b.y + sz.y)), 0.0)
		var d: = sqrt(dx * dx + dy * dy + dz * dz)
		if d > reach:
			continue
		var f: = 1.0 - d / reach
		v.hp = float(v.hp) - power * f * sqrt(f) * (RAM_K if ramming else 1.0)
		if float(v.hp) <= 0.0:
			falling.append(vid)

	var i: = 0
	while i < falling.size():
		var v: Dictionary = _vols[falling[i]]
		var b: Vector3 = v.base
		var sz: Vector3 = v.size
		var r: = Rect2(Vector2(b.x - sz.x * 0.5, b.z - sz.z * 0.5), Vector2(sz.x, sz.z))
		for vid: int in _vols_of[int(v.ruin)]:
			var u: Dictionary = _vols[vid]
			if float(u.hp) <= 0.0 or falling.has(vid):
				continue
			var ub: Vector3 = u.base
			var us: Vector3 = u.size
			if ub.y > float(u.top) + 0.2 and absf(ub.y - (b.y + sz.y)) < 0.5\
			and Rect2(Vector2(ub.x - us.x * 0.5, ub.z - us.z * 0.5), Vector2(us.x, us.z)).intersects(r):
				u.hp = 0.0
				falling.append(vid)
		i += 1
	for vid in falling:
		var gone: Rect2 = arena.remove_box(vid)
		out.append({"box": vid, "rect": gone})
		_fall(vid)
	return out




func _fall(vid: int) -> void :
	var v: Dictionary = _vols[vid]
	v.hp = 0.0
	var b: Vector3 = v.base
	var sz: Vector3 = v.size
	var top: float = v.top
	var rng: = RandomNumberGenerator.new()
	rng.seed = vid * 7919 + 24301
	var st: PackedInt32Array = v.stones
	var foot: = Rect2(Vector2(b.x - sz.x * 0.5, b.z - sz.z * 0.5), Vector2(sz.x, sz.z)).grow(0.9)


	var bufs: = {}
	for k in range(0, st.size(), 2):
		var mi_i: = st[k]
		var inst: = st[k + 1]
		if mi_i < 0 or mi_i >= _mm_bufs.size() or not is_instance_valid(_mmis[mi_i]):
			continue
		if not bufs.has(mi_i):
			bufs[mi_i] = _mm_bufs[mi_i]
		var buf: PackedFloat32Array = bufs[mi_i]
		var o: = inst * STRIDE
		if o + 11 >= buf.size():
			continue
		var xf: = Transform3D(Basis(Vector3(buf[o], buf[o + 4], buf[o + 8]), Vector3(buf[o + 1], buf[o + 5], buf[o + 9]), 
			Vector3(buf[o + 2], buf[o + 6], buf[o + 10])), Vector3(buf[o + 3], buf[o + 7], buf[o + 11]))
		if rng.randf() < HEAP_SHARE:

			var axis: = Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.3, 0.3), rng.randf_range(-1, 1))
			if axis.length_squared() < 0.01:
				axis = Vector3.RIGHT
			var turn: = Basis(axis.normalized(), rng.randf_range(0.6, 1.5)) * Basis(Vector3.UP, rng.randf() * TAU)
			var nb: = turn * xf.basis
			var low: = minf(minf(nb.x.length(), nb.y.length()), nb.z.length())
			var p: = Vector2(rng.randf_range(foot.position.x, foot.end.x), rng.randf_range(foot.position.y, foot.end.y))

			p = p.lerp(foot.get_center(), rng.randf_range(0.0, 0.5))
			xf = Transform3D(nb, Vector3(p.x, top + low * 0.35 + rng.randf() * 0.25, p.y))
		else:
			xf.origin.y -= 60.0
		var bs: = xf.basis
		buf[o] = bs.x.x
		buf[o + 1] = bs.y.x
		buf[o + 2] = bs.z.x
		buf[o + 3] = xf.origin.x
		buf[o + 4] = bs.x.y
		buf[o + 5] = bs.y.y
		buf[o + 6] = bs.z.y
		buf[o + 7] = xf.origin.y
		buf[o + 8] = bs.x.z
		buf[o + 9] = bs.y.z
		buf[o + 10] = bs.z.z
		buf[o + 11] = xf.origin.z
		bufs[mi_i] = buf
	for mi_i: int in bufs:
		_mm_bufs[mi_i] = bufs[mi_i]
		_mmis[mi_i].multimesh.buffer = bufs[mi_i]
	v.stones = PackedInt32Array()
	var g: Node = get_parent()
	while g != null and not g.has_method(&"spawn_dust"):
		g = g.get_parent()
	if g != null:
		g.call(&"spawn_dust", b + Vector3(0.0, sz.y * 0.5, 0.0), Vector3.UP, 6, 1.2)





func _w(a: float, b: float) -> Vector2:
	return _s.at(a, b)


func _w3(a: float, b: float, y: float) -> Vector3:
	var p: = _s.at(a, b)
	return Vector3(p.x, _y + y, p.y)



func _ax() -> Vector3:
	var r: = _s.right()
	return Vector3(r.x, 0.0, r.y)


func _bx() -> Vector3:
	return Vector3(_s.face.x, 0.0, _s.face.y)


func _wrect(a0: float, b0: float, a1: float, b1: float) -> Rect2:
	var p: = _w(a0, b0)
	var q: = _w(a1, b1)
	return Rect2(Vector2(minf(p.x, q.x), minf(p.y, q.y)), Vector2(absf(q.x - p.x), absf(q.y - p.y)))





func _vol(a0: float, b0: float, a1: float, b1: float, y0: float, h: float, opts: = {}) -> int:
	var r: = _wrect(a0, b0, a1, b1)
	if r.size.x < 0.05 or r.size.y < 0.05 or h < 0.05:
		return -1
	var o: = {"dress": false, "fixed": true, "lift": true, "body": false}
	o.merge(opts, true)
	var base: = Vector3(r.get_center().x, _y + y0, r.get_center().y)
	var size: = Vector3(r.size.x, h, r.size.y)
	var id: int = arena.add_box(base, size, null, o)
	if id >= 0:
		volumes += 1
		_ruin_vols.append(id)
		_vols[id] = {"base": base, "size": size, "hp": maxf(minf(size.x, size.z) * HP_PER_M, HP_LEAST), 
			"stones": PackedInt32Array(), "ruin": ruins, "top": _y}


		var cs: = CollisionShape3D.new()
		var bs: = BoxShape3D.new()
		bs.size = size
		cs.shape = bs
		cs.position = base + Vector3(0.0, h * 0.5, 0.0)
		_body.add_child(cs)
		arena.boxes[id]["shape"] = cs
	return id



func _put(key: StringName, xf: Transform3D, tone: = 1.0, dust: = 0.0, bleach: = 0.0) -> void :
	_put_by(_rng, key, xf, tone, dust, bleach)



func _put_by(r: RandomNumberGenerator, key: StringName, xf: Transform3D, tone: = 1.0, dust: = 0.0, 
		bleach: = 0.0) -> void :
	var b: = xf.basis

	if b.x.cross(b.y).dot(b.z) < 0.0:
		b.z = - b.z
	var buf: PackedFloat32Array = _bufs.get(key, PackedFloat32Array())
	var v: = r.randf_range(0.84, 1.12) * tone
	var warm: = r.randf_range(-0.05, 0.05)
	var col: = Vector3(v * (1.0 + warm), v, v * (1.0 - warm * 0.8))
	if not old_look:
		col *= _age(xf.origin)
	buf.append_array([b.x.x, b.y.x, b.z.x, xf.origin.x, b.x.y, b.y.y, b.z.y, xf.origin.y, b.x.z, b.y.z, b.z.z, 
		xf.origin.z, col.x, col.y, col.z, 1.0, r.randf() * 8.0, r.randf() * 8.0, dust, bleach])
	_bufs[key] = buf
	instances += 1







static var no_rubble: = UserArgs.args.has("--noruinrubble")

const RUBBLE_PER_M: = 1.6
const RUBBLE_OUT: = 1.9
const RUBBLE_SIZE: = Vector2(0.12, 0.46)
var rubble: = 0


func _rubble() -> void :
	if no_rubble:
		return
	var r: = RandomNumberGenerator.new()
	r.seed = _s.seed_v ^ 20935
	for id: int in _ruin_vols:
		var v: Dictionary = _vols.get(id, {})
		if v.is_empty():
			continue
		var base: Vector3 = v.base
		var size: Vector3 = v.size
		if size.y < 0.6:
			continue
		var along_x: = size.x >= size.z
		var ln: = maxf(size.x, size.z)
		var th: = minf(size.x, size.z)
		var u_dir: = Vector3.RIGHT if along_x else Vector3.BACK
		var n_dir: = Vector3.BACK if along_x else Vector3.RIGHT

		var n: = int(round(ln * RUBBLE_PER_M * r.randf_range(0.6, 1.4))) if th < ln * 0.7 else r.randi_range(2, 5)
		for side: float in [-1.0, 1.0]:
			for _i in n:
				var u: = r.randf_range(-0.5, 0.5) * (ln + 1.2)
				var out: = th * 0.5 + 0.05 + pow(r.randf(), 2.2) * RUBBLE_OUT
				var p: = base + u_dir * u + n_dir * side * out
				var sz: = r.randf_range(RUBBLE_SIZE.x, RUBBLE_SIZE.y)
				var dims: = Vector3(sz, sz * r.randf_range(0.32, 0.7), sz * r.randf_range(0.55, 1.0))
				var bs: = Basis(Vector3.UP, r.randf() * TAU) * Basis(Vector3.RIGHT, r.randf_range(-0.45, 0.45))\
				* Basis(Vector3.BACK, r.randf_range(-0.3, 0.3)) * Basis.from_scale(dims)
				_put_by(r, &"block", Transform3D(bs, Vector3(p.x, _y + dims.y * 0.22, p.z)), r.randf_range(0.86, 1.0), 
					r.randf() * 0.2, r.randf() * 0.5)
				rubble += 1






static func _age(at: Vector3) -> Vector3:
	var h: = hash(Vector3i(roundi(at.x * 20.0), roundi(at.y * 20.0), roundi(at.z * 20.0)))
	var u1: = float(h & 65535) / 65535.0
	var u2: = float((h >> 16) & 65535) / 65535.0
	var k: = lerpf(0.76, 1.14, u1)
	var c: = Vector3.ONE
	if u2 < 0.12:
		k *= lerpf(0.58, 0.76, u2 / 0.12)
		c = Vector3(1.04, 0.98, 0.9)
	elif u2 > 0.92:
		k *= lerpf(1.08, 1.2, (u2 - 0.92) / 0.08)
	var kind: = (h >> 8) & 15
	if kind < 5:
		c *= Vector3(0.86, 0.96, 1.18)
	elif kind < 7:
		c *= Vector3(1.05, 1.08, 1.16)
	elif kind == 15:
		c *= Vector3(1.08, 0.97, 0.88)
	return c * k



func _block(c: Vector3, x_dir: Vector3, size: Vector3, cap: = false, settle: = 0.012) -> void :
	var z_dir: = x_dir.cross(Vector3.UP).normalized()
	var bs: = Basis(x_dir * size.x, Vector3.UP * size.y, z_dir * size.z)
	bs = Basis(Vector3.UP, _rng.randf_range( - settle, settle)) * Basis(x_dir, _rng.randf_range( - settle, settle) * 0.6) * bs
	_put(&"block", Transform3D(bs, c), 1.0, _rng.randf() * (0.18 if cap else 0.05), _rng.randf() * (1.0 if cap else 0.4))










func _wall(a0: float, b0: float, a1: float, b1: float, t: float, h: float, ruin: float, opens: Array = [], 
		ends: = true) -> void :
	var p0: = Vector2(a0, b0)
	var p1: = Vector2(a1, b1)
	var run: = p0.distance_to(p1)
	if run < 0.6:
		return
	var dir: = (p1 - p0) / run
	var nrm: = Vector2( - dir.y, dir.x)

	var cuts: Array = []
	for o: Dictionary in opens:
		var c0: = clampf(float(o.at) - float(o.w) * 0.5, 0.0, run)
		var c1: = clampf(float(o.at) + float(o.w) * 0.5, 0.0, run)
		if c1 - c0 > 0.3:
			cuts.append([c0, c1, o])
	cuts.sort_custom( func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
	var pieces: Array = []
	var x: = 0.0
	var phase: = _rng.randf() * TAU
	var wave: = _rng.randf_range(0.18, 0.42)
	for k in cuts.size() + 1:
		var s_end: float = run if k == cuts.size() else float(cuts[k][0])
		var x1: = s_end
		while x < x1 - 0.05:
			var l: = _rng.randf_range(1.4, 3.4)
			if x1 - (x + l) < 0.9:
				l = x1 - x
			var sag: = 0.5 + 0.5 * sin((x + l * 0.5) * wave + phase)
			var f: = 1.0 - ruin * (0.2 + 0.8 * sag) * _rng.randf_range(0.6, 1.25)
			if ends and (x < 0.5 or x + l > run - 0.5):
				f = maxf(f, 0.78)
			var hp: = snappedf(h * clampf(f, 0.0, 1.0), COURSE)
			if hp < COURSE * 1.5 and ruin > 0.0:
				hp = COURSE if _rng.randf() < 0.65 else 0.0
			pieces.append([x, x + l, hp])
			x += l
		if k < cuts.size():
			pieces.append([float(cuts[k][0]), float(cuts[k][1]), -1.0, cuts[k][2]])
			x = float(cuts[k][1])

	var spans: Array = []
	for i in pieces.size():
		var pc: Array = pieces[i]
		var xa: float = pc[0]
		var xb: float = pc[1]
		var hp: float = pc[2]
		if hp >= 0.0:
			if hp > 0.01:
				_vol_run(p0, dir, nrm, xa, xb, t, 0.0, hp, {})
				spans.append([xa, xb, [Vector2(0.0, hp)]])
			else:
				spans.append([xa, xb, []])
				_rubble_at(p0 + dir * (xa + xb) * 0.5, nrm, xb - xa, t)
			continue

		var o: Dictionary = pc[3]
		var lo_h: float = float(pieces[i - 1][2]) if i > 0 else 0.0
		var hi_h: float = float(pieces[i + 1][2]) if i < pieces.size() - 1 else 0.0
		var over: = minf(lo_h, hi_h)
		var kind: int = o.kind
		var solid: Array = []
		match kind:
			Open.DOOR:
				var top: float = maxf(roundf(float(o.get("top", DOOR_TOP)) / COURSE), 4.0) * COURSE
				if over >= top + COURSE * 1.5:
					_vol_run(p0, dir, nrm, xa, xb, t, top, over - top, {"walk": false, "slots": false, "sight": false})
					solid.append(Vector2(top, over))

					var mid: = p0 + dir * (xa + xb) * 0.5
					_block(_w3(mid.x, mid.y, top + COURSE * 0.6), _dir3(dir), Vector3(xb - xa + 0.7, COURSE * 1.2, t + 0.06), false, 0.004)
			Open.WINDOW:
				var sill: float = roundf(float(o.get("sill", SILL)) / COURSE) * COURSE
				var top2: float = sill + roundf(WINDOW / COURSE) * COURSE
				var room_n: Vector2 = o.get("room", _local_to_world2(nrm))
				_vol_run(p0, dir, nrm, xa, xb, t, 0.0, sill, {"window": Vector3(room_n.x, 0.0, room_n.y)})
				solid.append(Vector2(0.0, sill))
				if over >= top2 + COURSE:
					_vol_run(p0, dir, nrm, xa, xb, t, top2, over - top2, {"walk": false, "slots": false, "sight": false})
					solid.append(Vector2(top2, over))
			Open.ARCH:
				var spring: float = o.get("spring", 2.4)
				var r: = (xb - xa) * 0.5
				var pointed: bool = o.get("pointed", false)
				var crown: = spring + (r * 1.32 if pointed else r)
				if over >= crown + COURSE:
					var y_at: = ceilf((crown + COURSE * 0.3) / COURSE) * COURSE
					_vol_run(p0, dir, nrm, xa, xb, t, y_at, over - y_at, {"walk": false, "slots": false, "sight": false})
					solid.append(Vector2(y_at, over))
					_arch(p0 + dir * (xa + xb) * 0.5, dir, r, spring, t, pointed, y_at)
		spans.append([xa, xb, solid])
	_courses(p0, dir, nrm, t, spans)

	for sp: Array in spans:
		var ivs: Array = sp[2]
		if ivs.is_empty() or (ivs[0] as Vector2).x > 0.01 or (ivs[0] as Vector2).y < COURSE * 1.5:
			continue
		for side: float in [-1.0, 1.0]:
			if _rng.randf() < 0.42:
				_drift(p0, dir, nrm * side, float(sp[0]), float(sp[1]), t * 0.5)




func _drift(p0: Vector2, dir: Vector2, out: Vector2, xa: float, xb: float, off: float) -> void :
	var len_d: = xb - xa
	if len_d < 1.2:
		return
	var a0: = xa + _rng.randf_range(0.0, 0.4) * minf(len_d, 2.0)
	var a1: = xb - _rng.randf_range(0.0, 0.4) * minf(len_d, 2.0)
	var h: = _rng.randf_range(0.14, 0.42)
	var w: = _rng.randf_range(0.9, 1.9)
	var n: = maxi(2, int(ceil((a1 - a0) / 0.6)))
	var rows: Array = []
	for i in n + 1:
		var u: = lerpf(a0, a1, float(i) / float(n))
		var end_f: = minf(minf(u - a0, a1 - u) / 0.7, 1.0)
		var wob: = 0.75 + 0.5 * sin(u * 1.7 + float(_rng.randi() % 7))
		var hh: = h * smoothstep(0.0, 1.0, end_f) * wob
		var ww: = w * (0.55 + 0.45 * smoothstep(0.0, 1.0, end_f)) * wob
		var base: = p0 + dir * u + out * (off - 0.03)
		var row: = PackedVector3Array()
		for k in 4:
			var f: = float(k) / 3.0
			var q: = base + out * (ww * f)

			var y: = hh * pow(1.0 - f, 1.6) - 0.025 * f
			row.append(_w3(q.x, q.y, y))
		rows.append(row)
	_drifts.append(rows)



func _vol_run(p0: Vector2, dir: Vector2, nrm: Vector2, xa: float, xb: float, t: float, y0: float, h: float, 
		opts: Dictionary) -> int:
	var c0: = p0 + dir * xa + nrm * t * 0.5
	var c1: = p0 + dir * xb - nrm * t * 0.5
	return _vol(c0.x, c0.y, c1.x, c1.y, y0, h, opts)


func _dir3(d: Vector2) -> Vector3:
	var w: = _s.right() * d.x + _s.face * d.y
	return Vector3(w.x, 0.0, w.y)





func _courses(p0: Vector2, dir: Vector2, nrm: Vector2, t: float, spans: Array) -> void :
	var d3: = _dir3(dir)
	var n3: = _dir3(nrm)
	var top_all: = 0.0
	for sp: Array in spans:
		for iv: Vector2 in sp[2]:
			top_all = maxf(top_all, iv.y)
	var courses: = int(round(top_all / COURSE))
	var face: = minf(FACE_D, t * 0.34)
	var bond: = _rng.randf() * BLOCK_L



	_runs += 1
	var across: = absf(dir.x) > 0.5

	var ph: = (0.0015 if across else 0.0055) + (0.008 if _runs % 2 == 1 else 0.0)
	for k in courses:
		var y0: = float(k) * COURSE
		var y1: = y0 + COURSE
		var off: = bond + (BLOCK_L * 0.5 if k % 2 == 1 else 0.0)
		for sp: Array in spans:
			var xa: float = sp[0]
			var xb: float = sp[1]
			var cap: = false
			var inside: = false
			for iv: Vector2 in sp[2]:
				if y0 >= iv.x - 0.01 and y1 <= iv.y + 0.01:
					inside = true
					cap = y1 >= iv.y - 0.01
			if not inside:
				continue

			var j: = floorf((xa - off) / BLOCK_L) * BLOCK_L + off
			while j < xb - 0.02:
				var nxt: = j + BLOCK_L * _rng.randf_range(0.8, 1.2)
				var u0: = maxf(j, xa)
				var u1: = minf(nxt, xb)
				j = nxt
				if u1 - u0 < 0.12:
					continue
				var mid: = p0 + dir * (u0 + u1) * 0.5
				if cap:
					if not _flat_caps and _rng.randf() < MISS_CAP:
						continue
					var dd: = 0.0 if _flat_caps else _rng.randf()
					var hh: = COURSE * (1.0 - EROSION * dd * dd)
					_block(_w3(mid.x, mid.y, y0 + hh * 0.5 + ph), d3, Vector3(u1 - u0 - JOINT, hh - JOINT * 0.5, t - JOINT), true)
				else:
					for side: float in [-1.0, 1.0]:
						if k > 0 and _rng.randf() < MISS_BODY:
							continue
						var rec: = _rng.randf() * 0.04
						var c: = mid + nrm * side * (t * 0.5 - face * 0.5 - rec)

						var sunk: = 0.08 if y0 < 0.01 else 0.0
						_block(_w3(c.x, c.y, (y0 + y1) * 0.5 - sunk * 0.5 + ph), d3, Vector3(u1 - u0 - JOINT, COURSE - JOINT + sunk, face))

	for i in spans.size() + 1:
		var lo: Array = spans[i - 1][2] if i > 0 else []
		var hi: Array = spans[i][2] if i < spans.size() else []
		var at: float = float(spans[i][0]) if i < spans.size() else float(spans[i - 1][1])
		for k in courses:
			var y0: = float(k) * COURSE
			var y1: = y0 + COURSE
			var a: = _in(lo, y0, y1)
			var b: = _in(hi, y0, y1)
			if a == b:
				continue




			var end_w: = t - face * 2.0 - JOINT - 0.09
			if end_w < 0.14:
				continue
			var side: = 1.0 if a else -1.0
			var c: = p0 + dir * (at - side * face * 0.5)
			_block(_w3(c.x, c.y, (y0 + y1) * 0.5 + ph - 0.004), n3, 
				Vector3(end_w, COURSE - JOINT - 0.008, face), false, 0.006)

	for sp: Array in spans:
		for iv: Vector2 in sp[2]:
			var hgt: = iv.y - iv.x - COURSE * 0.6
			if hgt < 0.2 or t < face * 2.2:
				continue
			var mid: = p0 + dir * (float(sp[0]) + float(sp[1])) * 0.5


			var ln: = float(sp[1]) - float(sp[0]) - face * 2.0 - 0.024
			if ln < 0.1:
				continue


			var foot: = 0.15 if iv.x < 0.01 else 0.0
			_put(&"block", Transform3D(Basis(d3 * ln, Vector3.UP * (hgt + foot), n3 * (t - face * 1.7)), 
				_w3(mid.x, mid.y, iv.x + (hgt - foot) * 0.5 + ph)), 0.78, 0.0, 0.0)


func _in(ivs: Array, y0: float, y1: float) -> bool:
	for iv: Vector2 in ivs:
		if y0 >= iv.x - 0.01 and y1 <= iv.y + 0.01:
			return true
	return false





func _room(c: Vector2, half: Vector2, t: float, h: float, ruin: float, doors: Array = [], windows: = 0) -> void :
	var a0: = c.x - half.x
	var a1: = c.x + half.x
	var b0: = c.y - half.y
	var b1: = c.y + half.y
	var ins: = t * 0.5
	var sides: = [[a0, b0 + ins, a1, b0 + ins], [a0, b1 - ins, a1, b1 - ins], 
		[a0 + ins, b0 + t - 0.03, a0 + ins, b1 - t + 0.03], [a1 - ins, b0 + t - 0.03, a1 - ins, b1 - t + 0.03]]
	for si in 4:
		var sd: Array = sides[si]
		var run: = Vector2(sd[0], sd[1]).distance_to(Vector2(sd[2], sd[3]))
		var opens: Array = []
		for dr: Array in doors:
			if int(dr[0]) == si:
				opens.append({"at": run * 0.5 + float(dr[1]), "w": float(dr[2]), "kind": Open.DOOR, 
					"top": float(dr[3]) if dr.size() > 3 else DOOR_TOP})
		if windows > 0 and si >= 2 and run > 5.0 and opens.is_empty():
			var inward: = Vector2(1.0, 0.0) if si == 2 else Vector2(-1.0, 0.0)
			opens.append({"at": run * 0.5, "w": 1.45, "kind": Open.WINDOW, "room": _local_to_world2(inward)})
		_wall(sd[0], sd[1], sd[2], sd[3], t, h, ruin, opens)



func _local_to_world2(v: Vector2) -> Vector2:
	return _s.right() * v.x + _s.face * v.y



func _rubble_at(c: Vector2, nrm: Vector2, span: float, t: float) -> void :
	var n: = clampi(int(span * 2.2), 2, 9)
	for i in n:
		var u: = _rng.randf_range(-0.5, 0.5) * span
		var v: = _rng.randf_range(-1.0, 1.0) * (t + 1.2)
		var p: = c + Vector2(nrm.y, - nrm.x) * u + nrm * v
		var s: = Vector3(_rng.randf_range(0.6, 1.2), _rng.randf_range(0.35, 0.55), _rng.randf_range(0.45, 0.8))
		var yaw: = _rng.randf() * TAU
		var bs: = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, _rng.randf_range(-0.3, 0.3)) * Basis.from_scale(s)
		_put(&"block", Transform3D(bs, _w3(p.x, p.y, s.y * 0.32)), 0.95, 0.12, 0.3)
	var lo: = c - Vector2(absf(nrm.y), absf(nrm.x)) * span * 0.42 - Vector2(absf(nrm.x), absf(nrm.y)) * (t * 0.5 + 0.2)
	var hi: = c + Vector2(absf(nrm.y), absf(nrm.x)) * span * 0.42 + Vector2(absf(nrm.x), absf(nrm.y)) * (t * 0.5 + 0.2)
	_vol(lo.x, lo.y, hi.x, hi.y, 0.0, 0.7, {"rammable": false})



func _heap(a: float, b: float, r: float) -> void :
	var n: = clampi(int(r * r * 2.5), 3, 14)
	for i in n:
		var ang: = _rng.randf() * TAU
		var dd: = sqrt(_rng.randf()) * r
		var p: = Vector2(a, b) + Vector2(cos(ang), sin(ang)) * dd
		var s: = Vector3(_rng.randf_range(0.6, 1.3), _rng.randf_range(0.35, 0.6), _rng.randf_range(0.45, 0.9))
		var bs: = Basis(Vector3.UP, _rng.randf() * TAU) * Basis(Vector3.RIGHT, _rng.randf_range(-0.35, 0.35))\
		* Basis.from_scale(s)
		var y: = s.y * 0.3 + (1.0 - dd / maxf(r, 0.01)) * 0.35
		_put(&"block", Transform3D(bs, _w3(p.x, p.y, y)), 0.95, 0.15, 0.35)
	_vol(a - r * 0.55, b - r * 0.55, a + r * 0.55, b + r * 0.55, 0.0, 0.85, {})







func _column(a: float, b: float, d: float, h: float, full: float, keep: = true, y0: = 0.0) -> void :
	var p: = _w(a, b)
	if keep and h > 0.2:
		_vol(a - d * 0.42, b - d * 0.42, a + d * 0.42, b + d * 0.42, y0, h, {})
	var yb: = _y + y0
	var base_h: = d * 0.36
	_put(&"base", Transform3D(Basis(Vector3.UP, _rng.randf_range(-0.04, 0.04)).scaled(Vector3(d, d, d)), 
		Vector3(p.x, yb - 0.025, p.y)), 1.0, 0.1, 0.2)
	if h <= base_h + 0.15:
		return
	var whole: = h >= full - 0.05
	var cap_h: = d * 0.52 if whole else 0.0
	var shaft: = h - base_h - cap_h
	var n: = maxi(1, int(round(shaft / (d * 1.15))))
	var dh: = shaft / float(n)
	var y: = yb + base_h - 0.01
	for i in n:
		var taper: = 0.88 - 0.07 * float(i) / float(maxi(n, 1))
		var bs: = Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(d * taper, dh + 0.012, d * taper))
		var o: = Vector3(_rng.randf_range(-0.025, 0.025), 0.0, _rng.randf_range(-0.025, 0.025)) if i > 0 else Vector3.ZERO
		if not whole and i == n - 1:

			var tilt_ax: = Vector3(cos(_rng.randf() * TAU), 0.0, sin(_rng.randf() * TAU)).normalized()
			bs = Basis(tilt_ax, _rng.randf_range(0.03, 0.1)) * Basis(Vector3.UP, _rng.randf() * TAU)\
			.scaled(Vector3(d * taper, dh * _rng.randf_range(0.55, 0.9), d * taper))
		_put(&"drum", Transform3D(bs, Vector3(p.x, y, p.y) + o), 1.0, 0.04, 0.3)
		y += dh
	if whole:
		_put(&"cap", Transform3D(Basis(Vector3.UP, _rng.randf_range(-0.05, 0.05)).scaled(Vector3(d, d, d)), 
			Vector3(p.x, y - 0.01, p.y)), 1.03, 0.12, 0.6)




func _fallen(a: float, b: float, to: Vector2, d: float, n: int) -> void :
	var dirl: = to.normalized()
	var dw: = _local_to_world2(dirl)
	var ax: = Vector3(dw.x, 0.0, dw.y)
	var lo: = Vector2(INF, INF)
	var hi: = Vector2( - INF, - INF)
	var along: = d * 0.7
	_put(&"base", Transform3D(Basis.IDENTITY.scaled(Vector3(d, d, d)), _w3(a, b, -0.025)), 1.0, 0.1, 0.2)
	for i in n:
		along += d * _rng.randf_range(1.05, 1.5)
		var sway: = _rng.randf_range(-0.35, 0.35) * d * float(i) * 0.4
		var p: = Vector2(a, b) + dirl * along + Vector2( - dirl.y, dirl.x) * sway
		var roll: = ax.rotated(Vector3.UP, _rng.randf_range(-0.35, 0.35))

		var up_side: = roll.cross(Vector3.UP).normalized()
		var bs: = Basis(up_side * d * 0.86, roll * d * 1.1, up_side.cross(roll).normalized() * d * 0.86)
		var c: = _w3(p.x, p.y, d * 0.38)
		c -= roll * d * 0.55
		_put(&"drum", Transform3D(bs, c), 0.97, 0.22, 0.5)
		lo = Vector2(minf(lo.x, p.x), minf(lo.y, p.y))
		hi = Vector2(maxf(hi.x, p.x), maxf(hi.y, p.y))
	var pad: = d * 0.45
	_vol(lo.x - pad, lo.y - pad, hi.x + pad, hi.y + pad, 0.0, d * 0.82, {})




func _beam(a0: float, b0: float, a1: float, b1: float, y: float, d: float) -> void :
	var p: = Vector2(a0, b0)
	var q: = Vector2(a1, b1)
	var ln: = p.distance_to(q) + d * 1.05
	var dirl: = (q - p).normalized()
	var x3: = _dir3(dirl)
	var mid: = (p + q) * 0.5


	_beams += 1
	var lift: = 0.005 * float(_beams % 3)
	_block(_w3(mid.x, mid.y, y + 0.31 + lift), x3, Vector3(ln, 0.62, d * 1.02), false, 0.006)
	_block(_w3(mid.x, mid.y, y + 0.62 + 0.27 + lift), x3, Vector3(ln - 0.04, 0.54, d * 0.94), false, 0.006)
	_block(_w3(mid.x, mid.y, y + 1.16 + 0.17 + lift), x3, Vector3(ln + 0.12, 0.34, d * 1.3), true, 0.006)






func _arch(c: Vector2, dir: Vector2, r: float, spring: float, t: float, pointed: bool, wall_y: float) -> void :
	var d3: = _dir3(dir)
	var ring: = clampf(r * 0.3, 0.45, 0.75)
	var pts: Array = []
	var n: = clampi(int(round(PI * r / 0.6)), 9, 19)
	if n % 2 == 0:
		n += 1
	var e: = r * 0.32
	var big: = r + e
	var phi_top: = acos( - e / big)
	for i in n:
		var f: = (float(i) + 0.5) / float(n)
		var pos: = Vector2.ZERO
		var out: = Vector2.ZERO
		if not pointed:
			var th: = PI * (1.0 - f)
			out = Vector2(cos(th), sin(th))
			pos = out * r
		elif f < 0.5:
			var ph: = lerpf(PI, phi_top, f * 2.0)
			out = Vector2(cos(ph), sin(ph))
			pos = Vector2(e, 0.0) + out * big
		else:
			var ph2: = lerpf(phi_top, PI, (1.0 - f) * 2.0)
			out = Vector2( - cos(ph2), sin(ph2))
			pos = Vector2( - e, 0.0) + out * big
		pts.append([pos, out])
	var seg: = (PI * r) / float(n) * (1.12 if pointed else 1.0)
	for i in n:
		var pos: Vector2 = pts[i][0]
		var out: Vector2 = pts[i][1]
		var tang: = Vector2(out.y, - out.x)
		var cw: = c + dir * (pos.x + out.x * ring * 0.5)
		var y: = spring + pos.y + out.y * ring * 0.5
		var x_ax: = d3 * tang.x + Vector3.UP * tang.y
		var y_ax: = d3 * out.x + Vector3.UP * out.y
		var z_ax: = x_ax.cross(y_ax).normalized()
		var key: = i == n / 2
		var sz: = Vector3(seg * 0.93, ring * (1.12 if key else 1.0), t + (0.08 if key else 0.03))
		_put(&"block", Transform3D(Basis(x_ax * sz.x, y_ax * sz.y, z_ax * sz.z), _w3(cw.x, cw.y, y)), 
			1.03 if key else 1.0, 0.06, 0.5)

	var rr: = r + e if pointed else r
	var y_lo: = spring + sqrt(2.0 * rr * ring + ring * ring) - 0.1
	for side: float in [-1.0, 1.0]:
		var x0: = r * 0.55
		var hgt: = wall_y - y_lo + 0.05
		if hgt < 0.15:
			continue
		var cw: = c + dir * side * (x0 + (r - x0) * 0.5 + 0.05)
		_block(_w3(cw.x, cw.y, y_lo + hgt * 0.5), d3, Vector3(r - x0 + 0.1, hgt, t - 0.02), false, 0.003)

	for side: float in [-1.0, 1.0]:
		var cw: = c + dir * side * (r + 0.18)
		_block(_w3(cw.x, cw.y, spring - 0.1), d3, Vector3(0.62, 0.22, t + 0.14), false, 0.003)



func _pave(a0: float, b0: float, a1: float, b1: float, miss: float) -> void :
	var sa: = _rng.randf_range(1.3, 1.6)
	var sb: = _rng.randf_range(0.95, 1.2)
	var na: = maxi(1, int((a1 - a0) / sa))
	var nb: = maxi(1, int((b1 - b0) / sb))
	var la: = (a1 - a0) / float(na)
	var lb: = (b1 - b0) / float(nb)
	var ax: = _ax()
	var gone: = minf(miss + 0.15, 0.8)
	for j in nb:
		var shift: = la * 0.5 * float(j % 2)
		for i in na:
			if _rng.randf() < gone:
				continue
			var a: = a0 + (float(i) + 0.5) * la + shift
			if a > a1 - la * 0.3:
				continue
			var b: = b0 + (float(j) + 0.5) * lb
			var lift: = _rng.randf_range(-0.04, -0.015)
			var bs: = Basis(ax * (la - 0.06), Vector3.UP * 0.14, _bx() * (lb - 0.06))
			bs = Basis(Vector3.UP, _rng.randf_range(-0.05, 0.05)) * Basis(ax, _rng.randf_range(-0.04, 0.04)) * bs
			_put(&"slab", Transform3D(bs, _w3(a, b, lift)), 0.94, 0.0, 0.25)




func _round_tower(a: float, b: float, rad: float, h: float) -> void :
	var k: = rad * 0.72
	_vol(a - k, b - k, a + k, b + k, 0.0, h, {})
	var courses: = int(round(h / COURSE))
	var p: = _w(a, b)
	var top_n: = _rng.randf() * TAU
	for i in courses:
		var y: = float(i) * COURSE

		var keep: = 1.0 if i < courses - 3 else (0.75 - 0.2 * float(i - courses + 3))
		var sink: = 0.06 if i == 0 else 0.0
		var bs: = Basis(Vector3.UP, top_n + float(i % 2) * 0.16).scaled(Vector3(rad * 2.0, COURSE - JOINT * 0.5 + sink, rad * 2.0))
		if keep >= 1.0:

			_put(&"tower", Transform3D(bs, Vector3(p.x, _y + y - sink + 0.018, p.y)), 1.0, 0.03, 0.3)
		else:

			var m: = int(round(rad * TAU / BLOCK_L))
			for q in m:
				if float(q) / float(m) > keep:
					continue
				var ang: = top_n + TAU * float(q) / float(m)
				var out: = Vector3(cos(ang), 0.0, sin(ang))
				var c: = Vector3(p.x, _y + y + COURSE * 0.5 + 0.018, p.y) + out * (rad - FACE_D * 0.5)
				_block(c, out.cross(Vector3.UP).normalized(), Vector3(BLOCK_L * 0.9, COURSE - JOINT, FACE_D), 
					q == m - 1)





func _temple() -> void :
	var w: = _s.w() - 0.6
	var l: = _s.l() - 0.6
	_pave( - w, - l, w, l, 0.22)
	var d: = clampf(w / 7.2, 0.95, 1.35)
	var full: = d * 7.6
	var ca: = w - d * 0.9
	var cb: = l - d * 0.9
	var na: = maxi(4, int(round(ca * 2.0 / (d * 2.9))) + 1)
	var nb: = maxi(6, int(round(cb * 2.0 / (d * 2.9))) + 1)

	var keep_side: = -1.0 if _rng.randf() < 0.5 else 1.0
	var run0: = _rng.randi_range(1, maxi(1, nb - 5))
	var run_n: = _rng.randi_range(3, mini(5, nb - 1))
	var spots: Array = []
	for i in na:
		var a: = lerpf( - ca, ca, float(i) / float(na - 1))
		spots.append([a, cb, i == na / 2 or i == (na - 1) / 2])
		spots.append([a, - cb, false])
	for j in range(1, nb - 1):
		var b: = lerpf( - cb, cb, float(j) / float(nb - 1))
		var in_run: = j >= run0 and j < run0 + run_n
		spots.append([ - ca, b, in_run and keep_side < 0.0])
		spots.append([ca, b, in_run and keep_side > 0.0])
	var standing: Array = []
	for sp: Array in spots:
		var a: float = sp[0]
		var b: float = sp[1]
		var fate: = _rng.randf()
		if bool(sp[2]) or fate < 0.14:
			_column(a, b, d, full, full)
			standing.append(Vector2(a, b))
		elif fate < 0.52:
			_column(a, b, d, full * _rng.randf_range(0.28, 0.82), full)
		elif fate < 0.78:
			_column(a, b, d, d * _rng.randf_range(0.45, 1.7), full)
		else:
			var out: = Vector2(signf(a) * (1.0 if absf(a) > ca - 0.1 else 0.3), signf(b) * (1.0 if absf(b) > cb - 0.1 else 0.3))
			_fallen(a, b, out.rotated(_rng.randf_range(-0.5, 0.5)), d, _rng.randi_range(3, 6))

	for i in standing.size():
		for k in range(i + 1, standing.size()):
			var p: Vector2 = standing[i]
			var q: Vector2 = standing[k]
			if p.distance_to(q) < d * 3.4 and (absf(p.x - q.x) < 0.1 or absf(p.y - q.y) < 0.1):
				_beam(p.x, p.y, q.x, q.y, full, d)

	var t: = 1.1
	var ia: = ca - d * 0.6 - 2.6
	var ib0: = - cb + d * 0.6 + 2.6
	var ib1: = cb - d * 0.6 - 2.6 - 3.2
	if ia < 2.6 or ib1 - ib0 < 5.0:
		return
	var hc: = full * 0.66
	_wall( - ia - t * 0.5, ib0, ia + t * 0.5, ib0, t, hc, 0.38)
	_wall( - ia, ib0 + t * 0.5 - 0.03, - ia, ib1 + 3.2, t, hc, 0.5)
	_wall(ia, ib0 + t * 0.5 - 0.03, ia, ib1 + 3.2, t, hc, 0.5)
	_wall( - ia + t * 0.5 - 0.03, ib1, ia - t * 0.5 + 0.03, ib1, t, hc, 0.2, 
		[{"at": ia - t * 0.5, "w": minf(3.2, ia * 0.7), "kind": Open.DOOR, "top": minf(4.6, hc - 1.2)}])

	_column( - ia * 0.42, ib1 + 2.0, d * 0.9, full * 0.9, full * 0.9)
	_column(ia * 0.42, ib1 + 2.0, d * 0.9, full * _rng.randf_range(0.3, 0.7), full * 0.9)
	_vol(-1.1, ib0 + 1.4, 1.1, ib0 + 3.0, 0.0, 1.22, {})
	_block(_w3(0.0, ib0 + 2.2, 0.61), _ax(), Vector3(2.2, 1.22, 1.6), true, 0.004)
	for _i in _rng.randi_range(2, 4):
		_heap(_rng.randf_range( - ia + 1.5, ia - 1.5), _rng.randf_range(ib0 + 4.0, ib1 - 1.5), _rng.randf_range(0.9, 1.6))



func _citadel() -> void :
	var w: = _s.w() - 3.2
	var l: = _s.l() - 3.2
	var t: = 1.7
	var h: = _rng.randf_range(6.0, 7.2)
	var ts: = 3.1

	var gate_w: = 3.8
	var ov: = ts - 0.03
	_wall( - w + ov, - l, w - ov, - l, t, h, 0.55, [{"at": _rng.randf_range(3.0, 2.0 * (w - ov) - 3.0), "w": _rng.randf_range(3.0, 4.5), "kind": Open.GAP}], false)
	_wall( - w, - l + ov, - w, l - ov, t, h, 0.5, [], false)
	_wall(w, - l + ov, w, l - ov, t, h, 0.62, [{"at": _rng.randf_range(3.0, 2.0 * (l - ov) - 3.0), "w": _rng.randf_range(3.0, 4.0), "kind": Open.GAP}], false)


	var pier: = 1.2
	var gx: = gate_w * 0.5 + pier
	var gt: = clampf((w - ts - gx - 0.6) * 0.5, 0.0, 2.0)
	var pointed: = _rng.randf() < 0.5
	if gt < 1.3:
		_wall( - w + ov, l, w - ov, l, t + 0.9, h + 1.6, 0.15, 
			[{"at": w - ov, "w": gate_w, "kind": Open.ARCH, "spring": 3.2, "pointed": pointed}], false)
	else:
		_wall( - gx - 0.03, l, gx + 0.03, l, t + 0.9, h + 1.6, 0.15, 
			[{"at": gx + 0.03, "w": gate_w, "kind": Open.ARCH, "spring": 3.2, "pointed": pointed}], false)
		var outer: = gx + gt * 2.0
		if w - ov > outer + 0.5:
			_wall( - w + ov, l, - outer + 0.03, l, t, h, 0.45, [], false)
			_wall(outer - 0.03, l, w - ov, l, t, h, 0.45, [], false)
		for side: float in [-1.0, 1.0]:
			_room(Vector2(side * (gx + gt), l), Vector2(gt, 2.6), 0.9, h + 2.6, 0.25, [[0, 0.0, 1.6, 2.6]])
	var fallen_tower: = _rng.randi_range(0, 3)
	var corners: = [Vector2( - w, - l), Vector2(w, - l), Vector2( - w, l), Vector2(w, l)]
	for i in 4:
		var c: Vector2 = corners[i]
		var th: = _rng.randf_range(9.0, 11.5)
		var ru: = 0.85 if i == fallen_tower else 0.3
		var door_side: = 1 if c.y < 0.0 else 0
		_room(c, Vector2(ts, ts), 1.3, th, ru, [[door_side, 0.0, 2.2, 2.8]])

	var kc: = Vector2(_rng.randf_range( - w * 0.35, - w * 0.1) * (1.0 if _rng.randf() < 0.5 else -1.0), - l * 0.32)
	var kh: = Vector2(minf(5.2, w * 0.4), minf(5.2, l * 0.35))
	_room(kc, kh, 2.0, _rng.randf_range(11.0, 14.0), 0.22, [[1, 0.0, 2.4, 3.4]], 1)

	var bs: = -1.0 if kc.x > 0.0 else 1.0
	var bx0: = bs * (w - t * 0.5)
	var bx1: = bs * (w - 5.4)
	var b0: = - l + ts + 0.5
	var b1: = l - ts - 1.0
	if b1 - b0 > 8.0:
		var opens: Array = []
		var n: = int((b1 - b0) / 5.0)
		for k in n:
			opens.append({"at": (float(k) + 0.5) * (b1 - b0) / float(n), "w": 2.2, "kind": Open.DOOR, "top": 2.6})
		_wall(bx1, b0, bx1, b1, 0.9, 3.4, 0.6, opens)
		for k in range(1, n):
			var bb: = b0 + float(k) * (b1 - b0) / float(n)
			_wall(bx0 + bs * 0.03, bb, bx1 + bs * 0.42, bb, 0.7, 3.2, 0.7)
	var cc: = Vector2( - kc.x * 0.3, l * 0.25)
	_room(cc, Vector2(2.6, 2.0), 0.65, 0.95, 0.15, [])
	_heap(cc.x + 3.4, cc.y - 1.5, 1.2)



func _khan() -> void :
	var w: = _s.w() - 1.0
	var l: = _s.l() - 1.0
	var t: = 1.3
	var h: = _rng.randf_range(5.4, 6.4)
	var portal_w: = 9.0
	var tk: = 2.2 * 0.72 - 0.03
	_wall( - w + tk, - l, w - tk, - l, t, h, 0.4)
	_wall( - w, - l + tk, - w, l - tk, t, h, 0.45)
	_wall(w, - l + tk, w, l - tk, t, h, 0.45)

	_wall( - w + tk, l, - portal_w * 0.5 - 0.01, l, t, h, 0.35)
	_wall(portal_w * 0.5 + 0.01, l, w - tk, l, t, h, 0.35)
	_wall( - portal_w * 0.5, l + 0.4, portal_w * 0.5, l + 0.4, t + 1.2, h + 3.2, 0.08, 
		[{"at": portal_w * 0.5, "w": 4.0, "kind": Open.ARCH, "spring": 3.6, "pointed": true}])
	for c: Vector2 in [Vector2( - w, - l), Vector2(w, - l), Vector2( - w, l), Vector2(w, l)]:
		_round_tower(c.x, c.y, 2.2, _rng.randf_range(6.2, 7.6))

	var depth: = 4.4
	var cw: = 3.8
	var sides: = [[Vector2( - w + t * 0.5 + depth, - l + t * 0.5 + depth), Vector2(w - t * 0.5 - depth, - l + t * 0.5 + depth), Vector2(0.0, -1.0)], 
		[Vector2( - w + t * 0.5 + depth, - l + t * 0.5 + depth + 0.5), Vector2( - w + t * 0.5 + depth, l - t - 2.0), Vector2(-1.0, 0.0)], 
		[Vector2(w - t * 0.5 - depth, - l + t * 0.5 + depth + 0.5), Vector2(w - t * 0.5 - depth, l - t - 2.0), Vector2(1.0, 0.0)]]
	for sd: Array in sides:
		var p0: Vector2 = sd[0]
		var p1: Vector2 = sd[1]
		var back: Vector2 = sd[2]
		var run: = p0.distance_to(p1)
		if run < cw * 1.5:
			continue
		var n: = int(run / cw)
		var opens: Array = []
		for k in n:
			opens.append({"at": (float(k) + 0.5) * run / float(n), "w": 2.4, "kind": Open.ARCH, "spring": 2.1, 
				"pointed": true})
		_wall(p0.x, p0.y, p1.x, p1.y, 0.8, 4.4, 0.32, opens)
		for k in range(1, n):
			var q: = p0.lerp(p1, float(k) / float(n))
			_wall(q.x + back.x * 0.37, q.y + back.y * 0.37, q.x + back.x * (depth + 0.03), q.y + back.y * (depth + 0.03), 
				0.6, 4.0, 0.4)

	_room(Vector2(0.0, _rng.randf_range(-1.0, 1.0)), Vector2(1.2, 1.2), 0.45, 0.9, 0.0, [])
	_vol(2.4, -0.4, 4.6, 0.4, 0.0, 0.7, {})
	_block(_w3(3.5, 0.0, 0.35), _ax(), Vector3(2.2, 0.7, 0.8), true, 0.004)
	_heap( - w * 0.5, l * 0.3, 1.3)



func _tombs() -> void :
	var w: = _s.w() - 0.8
	var l: = _s.l() - 0.8

	var single: = w < 3.3 * 2.0 + 3.0
	var way_a: = w - 1.6 if single else 0.0
	_pave(way_a - 1.3, - l, way_a + 1.3, l, 0.45)
	var n: = clampi(int(l * 2.0 / (11.0 if not single else 8.5)), 2, 5)
	var tall: = _rng.randi_range(0, n - 1)
	for i in n:
		var b: = lerpf( - l + 4.0, l - 6.0, (float(i) + 0.5) / float(n))
		var side: = -1.0 if single or i % 2 == 0 else 1.0
		var s: = _rng.randf_range(2.8, 3.3)
		var a: = - (w - s - 0.2) if single else side * maxf(w - s - 0.4, s + 1.8)
		var h: = _rng.randf_range(12.5, 15.5) if i == tall else _rng.randf_range(4.0, 9.5)
		var ru: = 0.12 if i == tall else _rng.randf_range(0.35, 0.65)

		var door_side: = 3 if side < 0.0 else 2
		_room(Vector2(a, b), Vector2(s, s), 1.1, h, ru, [[door_side, 0.0, 1.8, 3.0]])
		if i == tall:

			for q in 4:
				var offs: Array[Vector2] = [Vector2(0, - s), Vector2(0, s), Vector2( - s, 0), Vector2(s, 0)]
				var c: Vector2 = Vector2(a, b) + offs[q]
				var along: = Vector2(1, 0) if q < 2 else Vector2(0, 1)
				_block(_w3(c.x, c.y, h * 0.72), _dir3(along), Vector3(s * 2.0 + 0.5, 0.42, 0.5), true, 0.004)
		elif h < 7.0:
			_heap(a - side * (s + 1.6), b + _rng.randf_range(-1.5, 1.5), _rng.randf_range(0.9, 1.4))
		if _rng.randf() < 0.45 and not single:
			var pa: = a - side * (s + 1.6)
			_wall(pa, b - s - 1.2, pa, b + s + 1.2, 0.6, 1.05, 0.25)



func _colonnade() -> void :
	var w: = _s.w() - 0.5
	var l: = _s.l() - 0.5
	var sw: = clampf(w * 0.42, 3.2, 5.0)
	var d: = 0.86
	var full: = d * 7.8
	_pave( - sw + 0.3, - l, sw - 0.3, l, 0.3)
	var spacing: = 3.0
	var tetra: = 0.0
	var tetra_half: = 3.6
	var n: = int((l * 2.0 - 4.0) / spacing)
	for side: float in [-1.0, 1.0]:
		var a: float = side * (sw + d * 0.5)
		var run_left: = 0
		for i in n + 1:
			var b: = - l + 1.5 + float(i) * spacing
			if absf(b - tetra) < tetra_half + 1.0 or b > l - 4.5:
				run_left = 0
				continue
			var fate: = _rng.randf()

			if run_left <= 0 and fate < 0.2:
				run_left = _rng.randi_range(3, 6)
			if run_left > 0:
				_column(a, b, d, full, full)
				if run_left > 1 and absf(b + spacing - tetra) >= tetra_half + 1.0 and b + spacing <= l - 4.5:
					_beam(a, b, a, b + spacing, full, d)
				run_left -= 1
			elif fate < 0.62:
				_column(a, b, d, full * _rng.randf_range(0.35, 0.9), full)
			elif fate < 0.8:
				_column(a, b, d, d * _rng.randf_range(0.5, 1.7), full)
			else:
				_fallen(a, b, Vector2(side, _rng.randf_range(-0.6, 0.6)), d, _rng.randi_range(3, 5))

		if w >= sw + 7.0:
			var sa0: float = side * (sw + 2.0)
			var sa1: float = side * minf(w - 0.4, sw + 6.6)
			var b0: = - l + 2.0
			var b1: = l - 6.0
			var shops: = int((b1 - b0) / 4.6)
			var opens: Array = []
			for k in shops:
				if _rng.randf() < 0.75:
					opens.append({"at": (float(k) + 0.5) * (b1 - b0) / float(shops), "w": 2.2, "kind": Open.DOOR, "top": 2.6})
			_wall(sa0, b0, sa0, b1, 0.7, 2.6, 0.62, opens)
			_wall(sa1, b0, sa1, b1, 0.7, 2.6, 0.55)
			for k in range(0, shops + 1):
				var bb: = b0 + float(k) * (b1 - b0) / float(shops)
				_wall(sa0 + side * 0.32, bb, sa1 - side * 0.32, bb, 0.6, 2.4, 0.7)

	for qa: float in [-1.0, 1.0]:
		for qb: float in [-1.0, 1.0]:
			var pa: float = qa * (sw + 0.2)
			var pb: float = tetra + qb * 2.2
			_flat_caps = true
			_wall(pa - 1.3, pb, pa + 1.3, pb, 2.6, 1.5, 0.0, [], false)
			_flat_caps = false
			var ptop: = snappedf(1.5, COURSE)
			for ca: float in [-0.7, 0.7]:
				for cb: float in [-0.7, 0.7]:
					var stands: = _rng.randf() < 0.7
					_column(pa + ca, pb + cb, 0.5, 4.6 if stands else _rng.randf_range(0.8, 3.0), 4.6, false, ptop)
			_beam(pa - 0.7, pb - 0.7, pa + 0.7, pb - 0.7, ptop + 4.6, 0.55)
			_beam(pa - 0.7, pb + 0.7, pa + 0.7, pb + 0.7, ptop + 4.6, 0.55)

	var span_w: = minf(2.0 * sw + 2.4, 2.0 * w - 1.0)
	_wall( - span_w * 0.5, l - 2.5, span_w * 0.5, l - 2.5, 2.2, 8.6, 0.12, 
		[{"at": span_w * 0.5, "w": minf(4.4, span_w - 3.0), "kind": Open.ARCH, "spring": 4.2}])



func _palace() -> void :
	var w: = _s.w() - 1.8
	var l: = _s.l() - 1.8
	var t: = 1.5
	var h: = _rng.randf_range(7.6, 9.0)
	var tk: = 2.4 * 0.72 - 0.03
	var run_a: = 2.0 * (w - tk)
	var run_b: = 2.0 * (l - tk)
	_wall( - w + tk, - l, w - tk, - l, t, h, 0.3, [{"at": run_a * 0.3, "w": 1.45, "kind": Open.WINDOW, "room": _local_to_world2(Vector2(0, 1))}, 
		{"at": run_a * 0.7, "w": 1.45, "kind": Open.WINDOW, "room": _local_to_world2(Vector2(0, 1))}])
	_wall( - w, - l + tk, - w, l - tk, t, h, 0.35, [{"at": run_b * 0.5, "w": 1.45, "kind": Open.WINDOW, 
		"room": _local_to_world2(Vector2(1, 0))}])
	_wall(w, - l + tk, w, l - tk, t, h, 0.4, [{"at": run_b * 0.5, "w": 1.45, "kind": Open.WINDOW, 
		"room": _local_to_world2(Vector2(-1, 0))}])
	_wall( - w + tk, l, w - tk, l, t, h, 0.25, [{"at": run_a * 0.5, "w": 3.0, "kind": Open.ARCH, "spring": 3.0}])
	for c: Vector2 in [Vector2( - w, - l), Vector2(w, - l), Vector2( - w, l), Vector2(w, l)]:
		_round_tower(c.x, c.y, 2.4, h + _rng.randf_range(-0.6, 0.6))
	for side: float in [-1.0, 1.0]:
		_round_tower(side * 3.4, l + t * 0.5 + 1.16, 1.6, h - 0.8)

	var cw: = minf(w - 5.2, 6.5)
	var cl: = minf(l - 5.2, 6.5)
	if cw < 3.0 or cl < 3.0:
		return
	var arc_t: = 0.9
	for side: float in [-1.0, 1.0]:
		var nb: = maxi(2, int(cl * 2.0 / 3.2))
		var opens_b: Array = []
		for k in nb:
			opens_b.append({"at": (float(k) + 0.5) * cl * 2.0 / float(nb), "w": 2.0, "kind": Open.ARCH, "spring": 2.2})
		_wall(side * cw, - cl, side * cw, cl, arc_t, 4.2, 0.35, opens_b)
		var run_c: = 2.0 * (cw - arc_t * 0.5 + 0.03)
		if side < 0.0:

			_wall( - cw + arc_t * 0.5 - 0.03, - cl, cw - arc_t * 0.5 + 0.03, - cl, 1.2, 8.0, 0.05, 
				[{"at": run_c * 0.5, "w": minf(4.8, run_c - 2.4), "kind": Open.ARCH, "spring": 3.8, "pointed": true}])
			continue
		var na: = maxi(2, int(cw * 2.0 / 3.2))
		var opens_a: Array = []
		for k in na:
			if k == na / 2:
				opens_a.append({"at": (float(k) + 0.5) * run_c / float(na), "w": 2.4, "kind": Open.DOOR, "top": 3.0})
			else:
				opens_a.append({"at": (float(k) + 0.5) * run_c / float(na), "w": 2.0, "kind": Open.ARCH, "spring": 2.2})
		_wall( - cw + arc_t * 0.5 - 0.03, cl, cw - arc_t * 0.5 + 0.03, cl, arc_t, 4.2, 0.35, opens_a)

	for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		_wall(q.x * (cw + arc_t * 0.5), q.y * cl * 0.2, q.x * (w - t * 0.5 + 0.03), q.y * cl * 0.2, 0.7, 4.0, 0.5, 
			[{"at": (w - cw) * 0.5, "w": 2.0, "kind": Open.DOOR, "top": 2.6}])



func _high_place() -> void :
	var w: = _s.w() - 0.5
	var l: = _s.l() - 0.5
	var cw: = w * 0.78
	var cl: = l * 0.72
	_pave( - cw + 0.5, - cl + 0.5, cw - 0.5, cl - 0.5, 0.55)
	_wall( - cw, - cl, cw, - cl, 0.8, 1.0, 0.15)
	_wall( - cw, - cl + 0.37, - cw, cl - 0.37, 0.8, 1.0, 0.2)
	_wall(cw, - cl + 0.37, cw, cl - 0.37, 0.8, 1.0, 0.2)
	_wall( - cw, cl, cw, cl, 0.8, 1.0, 0.1, [{"at": cw, "w": 2.6, "kind": Open.GAP}])

	var ab: = - cl + 2.2
	_vol(-1.6, ab - 1.2, 1.6, ab + 1.2, 0.0, 1.2, {})
	_block(_w3(0.0, ab, 0.6), _ax(), Vector3(3.2, 1.2, 2.4), true, 0.003)
	_block(_w3(0.0, ab + 1.55, 0.2), _ax(), Vector3(2.4, 0.4, 0.7), true, 0.003)

	_wall( - cw + 1.3, - cl + 1.6, - cw + 1.3, cl - 1.6, 0.8, 0.58, 0.0, [], false)

	for side: float in [-1.0, 1.0]:
		var oa: float = side * minf(cw * 0.7, w - 1.5)
		var ob: = minf(cl + 2.6, l - 1.2)
		var oh: = _rng.randf_range(6.2, 7.8)
		_vol(oa - 0.9, ob - 0.9, oa + 0.9, ob + 0.9, 0.0, 0.55, {})
		_block(_w3(oa, ob, 0.275), _ax(), Vector3(1.8, 0.55, 1.8), true, 0.003)
		_vol(oa - 0.6, ob - 0.6, oa + 0.6, ob + 0.6, 0.55, oh, {"slots": false})
		var p: = _w(oa, ob)
		_put(&"obelisk", Transform3D(Basis(Vector3.UP, _rng.randf_range(-0.02, 0.02)).scaled(Vector3(1.25, oh, 1.25)), 
			Vector3(p.x, _y + 0.54, p.y)), 1.02, 0.08, 0.6)

	_room(Vector2(cw * 0.45, cl * 0.25), Vector2(1.0, 0.8), 0.35, 0.5, 0.0, [])





func _flush(prefix: String) -> void :
	_own()
	for key: StringName in _bufs:
		var buf: PackedFloat32Array = _bufs[key]
		var n: = buf.size() / STRIDE
		if n == 0:
			continue
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = _mesh(key)
		mm.instance_count = n
		mm.buffer = buf
		_mm_bufs.append(buf)


		var lo: = Vector3(INF, INF, INF)
		var hi: = - lo
		for i in n:
			var o: = Vector3(buf[i * STRIDE + 3], buf[i * STRIDE + 7], buf[i * STRIDE + 11])
			lo = lo.min(o)
			hi = hi.max(o)
		var box: = AABB(lo, hi - lo).grow(3.0)
		mm.custom_aabb = box
		var mmi: = MultiMeshInstance3D.new()
		mmi.name = prefix + String(key)
		mmi.multimesh = mm
		mmi.custom_aabb = box
		mmi.set_meta("key", key)
		if _mat != null:
			mmi.material_override = _pave_mat if key == &"slab" else _mat
		add_child(mmi)
		_mmis.append(mmi)
	_bufs.clear()
	if not _drifts.is_empty():
		var verts: = PackedVector3Array()
		var norms: = PackedVector3Array()
		var idx: = PackedInt32Array()
		for rows: Array in _drifts:
			for i in rows.size() - 1:
				var r0: PackedVector3Array = rows[i]
				var r1: PackedVector3Array = rows[i + 1]
				for k in 3:
					var a: = r0[k]
					var b: = r1[k]
					var c: = r1[k + 1]
					var d: = r0[k + 1]
					var nn: = (c - a).cross(b - d)
					if nn.y < 0.0:
						nn = - nn
					_quad(verts, norms, idx, a, b, c, d, nn.normalized() if nn.length_squared() > 1e-10 else Vector3.UP)
		var mi: = MeshInstance3D.new()
		mi.name = prefix + "drift"
		mi.mesh = _commit(verts, norms, idx)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if _sand_mat != null:
			mi.material_override = _sand_mat
		add_child(mi)
		_sand_mis.append(mi)
		_drifts.clear()


static func _mesh(key: StringName) -> Mesh:
	if _meshes.has(key):
		return _meshes[key]
	var m: Mesh = null
	match key:
		&"block", &"slab":
			m = _block_mesh()
		&"drum":
			m = _lathe([Vector2(0.5, 0.0), Vector2(0.5, 1.0)], 16, true)
		&"base":
			m = _base_mesh()
		&"cap":
			m = _cap_mesh()
		&"tower":
			m = _lathe([Vector2(0.5, 0.0), Vector2(0.5, 1.0)], 24, false)
		&"obelisk":
			m = _obelisk_mesh()
	_meshes[key] = m
	return m



static func _block_mesh() -> ArrayMesh:
	const BEVEL: = 0.3
	var faces: = [
		[Vector3.RIGHT, Vector3.BACK, Vector3.UP], 
		[Vector3.LEFT, Vector3.FORWARD, Vector3.UP], 
		[Vector3.UP, Vector3.RIGHT, Vector3.BACK], 
		[Vector3.DOWN, Vector3.RIGHT, Vector3.FORWARD], 
		[Vector3.BACK, Vector3.LEFT, Vector3.UP], 
		[Vector3.FORWARD, Vector3.RIGHT, Vector3.UP], 
	]
	var verts: = PackedVector3Array()
	var norms: = PackedVector3Array()
	var idx: = PackedInt32Array()
	for f in faces:
		var n: Vector3 = f[0]
		var u: Vector3 = f[1]
		var v: Vector3 = f[2]
		var base: = verts.size()
		for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			var p: = (n + u * c.x + v * c.y) * 0.5
			verts.append(p)
			norms.append((n + p.normalized() * BEVEL).normalized())
		idx.append_array([base, base + 1, base + 2, base, base + 2, base + 3])
	return _commit(verts, norms, idx)




static func _lathe(prof: Array, n: int, fluted: bool) -> ArrayMesh:
	var verts: = PackedVector3Array()
	var norms: = PackedVector3Array()
	var idx: = PackedInt32Array()
	var m: = n * (2 if fluted else 1)
	for k in prof.size() - 1:
		var p0: Vector2 = prof[k]
		var p1: Vector2 = prof[k + 1]
		for i in m:
			var a0: = TAU * float(i) / float(m)
			var a1: = TAU * float(i + 1) / float(m)
			var r0: = 1.0 if not fluted or i % 2 == 0 else 0.93
			var r1: = 1.0 if not fluted or (i + 1) % 2 == 0 else 0.93
			var v00: = Vector3(cos(a0) * p0.x * r0, p0.y, sin(a0) * p0.x * r0)
			var v01: = Vector3(cos(a1) * p0.x * r1, p0.y, sin(a1) * p0.x * r1)
			var v10: = Vector3(cos(a0) * p1.x * r0, p1.y, sin(a0) * p1.x * r0)
			var v11: = Vector3(cos(a1) * p1.x * r1, p1.y, sin(a1) * p1.x * r1)
			var mid: = (a0 + a1) * 0.5
			var out: = Vector3(cos(mid), 0.0, sin(mid))
			_quad(verts, norms, idx, v00, v01, v11, v10, out)

	for end: int in [0, prof.size() - 1]:
		var pe: Vector2 = prof[end]
		var nn: = Vector3.DOWN if end == 0 else Vector3.UP
		var c: = Vector3(0.0, pe.y, 0.0)
		for i in m:
			var a0: = TAU * float(i) / float(m)
			var a1: = TAU * float(i + 1) / float(m)
			var r0: = 1.0 if not fluted or i % 2 == 0 else 0.93
			var r1: = 1.0 if not fluted or (i + 1) % 2 == 0 else 0.93
			_tri(verts, norms, idx, c, Vector3(cos(a0) * pe.x * r0, pe.y, sin(a0) * pe.x * r0), 
				Vector3(cos(a1) * pe.x * r1, pe.y, sin(a1) * pe.x * r1), nn)
	return _commit(verts, norms, idx)



static func _base_mesh() -> ArrayMesh:
	var verts: = PackedVector3Array()
	var norms: = PackedVector3Array()
	var idx: = PackedInt32Array()
	_box_into(verts, norms, idx, Vector3(0.0, 0.11, 0.0), Vector3(1.3, 0.22, 1.3))
	var ring: = [Vector2(0.62, 0.215), Vector2(0.64, 0.26), Vector2(0.58, 0.31), Vector2(0.5, 0.37)]
	_lathe_into(verts, norms, idx, ring, 20)
	return _commit(verts, norms, idx)



static func _cap_mesh() -> ArrayMesh:
	var verts: = PackedVector3Array()
	var norms: = PackedVector3Array()
	var idx: = PackedInt32Array()
	var prof: = [Vector2(0.44, 0.0), Vector2(0.46, 0.09), Vector2(0.52, 0.16), Vector2(0.62, 0.26), Vector2(0.68, 0.34)]
	_lathe_into(verts, norms, idx, prof, 20)
	_box_into(verts, norms, idx, Vector3(0.0, 0.43, 0.0), Vector3(1.42, 0.2, 1.42))
	return _commit(verts, norms, idx)



static func _obelisk_mesh() -> ArrayMesh:
	var verts: = PackedVector3Array()
	var norms: = PackedVector3Array()
	var idx: = PackedInt32Array()
	var b: = 0.5
	var t: = 0.33
	var y1: = 0.92
	var corners: = [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
	for i in 4:
		var c0: Vector2 = corners[i]
		var c1: Vector2 = corners[(i + 1) % 4]
		var out2: = (c0 + c1).normalized()
		var out: = Vector3(out2.x, (b - t) / y1, out2.y).normalized()
		_quad(verts, norms, idx, Vector3(c0.x * b, 0.0, c0.y * b), Vector3(c1.x * b, 0.0, c1.y * b), 
			Vector3(c1.x * t, y1, c1.y * t), Vector3(c0.x * t, y1, c0.y * t), out)
		var tip: = Vector3(0.0, 1.0, 0.0)
		var out_t: = Vector3(out2.x, t / 0.08, out2.y).normalized()
		_tri(verts, norms, idx, Vector3(c0.x * t, y1, c0.y * t), Vector3(c1.x * t, y1, c1.y * t), tip, out_t)
	_quad(verts, norms, idx, Vector3( - b, 0.0, - b), Vector3(b, 0.0, - b), Vector3(b, 0.0, b), Vector3( - b, 0.0, b), Vector3.DOWN)
	return _commit(verts, norms, idx)


static func _lathe_into(verts: PackedVector3Array, norms: PackedVector3Array, idx: PackedInt32Array, 
		prof: Array, n: int) -> void :
	for k in prof.size() - 1:
		var p0: Vector2 = prof[k]
		var p1: Vector2 = prof[k + 1]
		var dr: = p1.x - p0.x
		var dy: = p1.y - p0.y
		for i in n:
			var a0: = TAU * float(i) / float(n)
			var a1: = TAU * float(i + 1) / float(n)
			var mid: = (a0 + a1) * 0.5
			var out: = Vector3(cos(mid) * dy, - dr, sin(mid) * dy).normalized()
			_quad(verts, norms, idx, Vector3(cos(a0) * p0.x, p0.y, sin(a0) * p0.x), 
				Vector3(cos(a1) * p0.x, p0.y, sin(a1) * p0.x), Vector3(cos(a1) * p1.x, p1.y, sin(a1) * p1.x), 
				Vector3(cos(a0) * p1.x, p1.y, sin(a0) * p1.x), out)
	var top: Vector2 = prof[prof.size() - 1]
	for i in n:
		var a0: = TAU * float(i) / float(n)
		var a1: = TAU * float(i + 1) / float(n)
		_tri(verts, norms, idx, Vector3(0.0, top.y, 0.0), Vector3(cos(a0) * top.x, top.y, sin(a0) * top.x), 
			Vector3(cos(a1) * top.x, top.y, sin(a1) * top.x), Vector3.UP)


static func _box_into(verts: PackedVector3Array, norms: PackedVector3Array, idx: PackedInt32Array, c: Vector3, 
		s: Vector3) -> void :
	var h: = s * 0.5
	var faces: = [[Vector3.RIGHT, Vector3.BACK, Vector3.UP], [Vector3.LEFT, Vector3.FORWARD, Vector3.UP], 
		[Vector3.UP, Vector3.RIGHT, Vector3.BACK], [Vector3.DOWN, Vector3.RIGHT, Vector3.FORWARD], 
		[Vector3.BACK, Vector3.LEFT, Vector3.UP], [Vector3.FORWARD, Vector3.RIGHT, Vector3.UP]]
	for f in faces:
		var n: Vector3 = f[0]
		var u: Vector3 = f[1]
		var v: Vector3 = f[2]
		var q: = []
		for cc: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			q.append(c + (n + u * cc.x + v * cc.y) * h)
		_quad(verts, norms, idx, q[0], q[1], q[2], q[3], n)



static func _quad(verts: PackedVector3Array, norms: PackedVector3Array, idx: PackedInt32Array, a: Vector3, 
		b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void :
	_tri(verts, norms, idx, a, b, c, n)
	_tri(verts, norms, idx, a, c, d, n)


static func _tri(verts: PackedVector3Array, norms: PackedVector3Array, idx: PackedInt32Array, a: Vector3, 
		b: Vector3, c: Vector3, n: Vector3) -> void :
	if (b - a).cross(c - a).length_squared() < 1e-12:
		return
	var base: = verts.size()

	if (c - a).cross(b - a).dot(n) >= 0.0:
		verts.append_array([a, b, c])
	else:
		verts.append_array([a, c, b])
	norms.append_array([n, n, n])
	idx.append_array([base, base + 1, base + 2])


static func _commit(verts: PackedVector3Array, norms: PackedVector3Array, idx: PackedInt32Array) -> ArrayMesh:
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_INDEX] = idx
	var m: = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m
