class_name WorkFootprint
extends MeshInstance3D















































static var enabled: = not UserArgs.args.has("--nofootprint")


const LIFT: = 0.05


const LIP: = 0.35

const EDGE_W: = 0.6
const HALO_W: = 0.35

const FILL_A: = 0.1


const DONE_A: = 0.5
const EDGE_A: = 1.0
const HALO_A: = 0.42

const STEP: = 0.05


const TOWER_SIZE: = 8.0

var game: Node = null
var _key: = -1
var _v: = PackedVector3Array()
var _cl: = PackedColorArray()


func setup(g: Node) -> void :
	game = g
	name = "WorkFootprint"
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m: = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	material_override = m




func _viewer() -> int:
	if game == null:
		return 0
	var cfg = game.get("cfg")
	if cfg != null and bool(cfg.get("spectator")):
		return -1
	var v = game.get("player_team")
	return v if v is int else 0


func rebuild(t: TrenchNet) -> void :
	if not enabled or t == null:
		if mesh != null:
			mesh = null
		_key = -1
		return
	var who: = _viewer()

	var key: = 17
	var n: = 0
	for c: Vector2i in t.works:
		var w: Dictionary = t.works[c]
		var team: = int(w.get("team", 0))
		if who >= 0 and team != who:
			continue
		if (w.get("meta", {}) as Dictionary).has("repair"):
			continue
		key = hash([key, c, team, int(floor(float(w.get("done", 0.0)) / STEP))])
		n += 1
	key = hash([key, n])
	if key == _key:
		return
	_key = key
	_v = PackedVector3Array()
	_cl = PackedColorArray()
	if n > 0:
		if old_footprint:
			_draw_all(t, who)
		else:
			_draw_kept(t, who)
	if _v.is_empty():
		mesh = null
		return
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = _v
	arr[Mesh.ARRAY_COLOR] = _cl
	var am: = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	mesh = am
	_v = PackedVector3Array()
	_cl = PackedColorArray()





static func accent(team: int) -> Color:
	var a: Color = Game.TEAM_ACCENT[posmod(team, Game.TEAM_ACCENT.size())]
	return Color.from_hsv(a.h, minf(a.s * 1.3, 1.0), a.v * 0.82)


func _draw_all(t: TrenchNet, who: int) -> void :

	var fills: Array[Callable] = []
	var edges: Array[Callable] = []
	var runs_seen: = {}
	for c: Vector2i in t.works:
		_collect(t, who, c, runs_seen, fills, edges)
	for f in fills:
		f.call()
	for e in edges:
		e.call()





func _collect(t: TrenchNet, who: int, c: Vector2i, runs_seen: Dictionary, 
		fills: Array[Callable], edges: Array[Callable]) -> void :
	var w: Dictionary = t.works[c]
	var team: = int(w.get("team", 0))
	if who >= 0 and team != who:
		return
	var meta: Dictionary = w.get("meta", {})
	if meta.has("repair"):
		return

	if TrenchNet.is_tunnel(c):
		return
	var col: = accent(team)
	var done: = snappedf(clampf(float(w.get("done", 0.0)), 0.0, 1.0), STEP)




	if TrenchNet.is_line_key(c):
		_line_plan(t, c, done, col, fills, edges)
		return
	if TrenchNet.is_section(c):
		var s: TrenchNet.Stroke = t.stroke_of(c)
		if s == null or c.y >= s.spans.size():
			return
		if not TrenchBrush.is_line(s.kind):
			if runs_seen.has(s.id):
				return
			runs_seen[s.id] = true
			_closed(s, done, col, fills, edges)
			return
		_section_fill(s, c.y, done, col, fills)

		if c.y > 0 and t.works.has(TrenchNet.section_key(s.id, c.y - 1)):
			return
		var k1: = c.y
		while k1 + 1 < s.spans.size() and t.works.has(TrenchNet.section_key(s.id, k1 + 1)):
			k1 += 1
		var pts: = TrenchBrush.piece(s.line, s.arc, s.spans[c.y].x, s.spans[k1].y)
		var hw: = TrenchBrush.width_of(s.kind) * 0.5 + LIP
		edges.append(_ribbon_edges.bind(pts, hw, col, 
			c.y == 0 or not t.works.has(TrenchNet.section_key(s.id, c.y - 1)), 
			k1 == s.spans.size() - 1 or not t.works.has(TrenchNet.section_key(s.id, k1 + 1))))
		return
	var site = _site_node(meta)
	if site != null:
		var p: Vector3 = site.global_position
		var size: = _site_size(site)
		var r: = Rect2(Vector2(p.x, p.z) - Vector2.ONE * size * 0.5, Vector2.ONE * size)

		if site.get("house") != null:
			r = (site.house.b.rect as Rect2).grow(0.45)
		fills.append(_rect_fill.bind(r, done, col))
		edges.append(_rect_edges.bind(r, [true, true, true, true], col))
		return
	var group: = _group(meta)
	var at: = t.centre_of(c)
	var h: = TrenchNet.CELL * 0.5
	var cr: = Rect2(Vector2(at.x - h, at.z - h), Vector2.ONE * TrenchNet.CELL)
	fills.append(_rect_fill.bind(cr, done, col))
	var open: = []
	for d: Vector2i in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]:
		var o = t.works.get(c + d)
		open.append(o == null or int(o.get("team", 0)) != team
			or _group(o.get("meta", {})) != group
			or _site_node(o.get("meta", {})) != null)
	edges.append(_rect_edges.bind(cr, open, col))






















static var old_footprint: = UserArgs.args.has("--oldfootprint")

var _fill_of: = {}

var _fill_order: Array = []

var _edges_sig: = PackedInt32Array()
var _edges_v: = PackedVector3Array()
var _edges_cl: = PackedColorArray()





func _sig_of(t: TrenchNet, who: int) -> PackedInt32Array:
	var sig: = PackedInt32Array()
	sig.append(who)
	for c: Vector2i in t.works:
		var w: Dictionary = t.works[c]
		var meta: Dictionary = w.get("meta", {})
		sig.append(c.x)
		sig.append(c.y)
		sig.append(int(w.get("team", 0)))
		sig.append((1 if meta.has("repair") else 0) | (2 if _site_node(meta) != null else 0))
	return sig




func _draw_kept(t: TrenchNet, who: int) -> void :
	var sig: = _sig_of(t, who)
	if sig != _edges_sig:
		var fills: Array[Callable] = []
		var edges: Array[Callable] = []
		var owners: Array = []
		var runs_seen: = {}
		for c: Vector2i in t.works:
			var had: = fills.size()
			_collect(t, who, c, runs_seen, fills, edges)
			if fills.size() > had:
				owners.append(c)
		_fill_of = {}
		for i in fills.size():
			var s0: = _v.size()
			fills[i].call()
			var w: Dictionary = t.works[owners[i]]
			_fill_of[owners[i]] = [int(w.get("team", 0)), 
				snappedf(clampf(float(w.get("done", 0.0)), 0.0, 1.0), STEP), 
				_v.slice(s0), _cl.slice(s0)]
		_fill_order = owners
		var e0: = _v.size()
		for e in edges:
			e.call()
		_edges_v = _v.slice(e0)
		_edges_cl = _cl.slice(e0)
		_edges_sig = sig
		return
	for c: Vector2i in _fill_order:
		var w: Dictionary = t.works[c]
		var team: = int(w.get("team", 0))
		var done: = snappedf(clampf(float(w.get("done", 0.0)), 0.0, 1.0), STEP)
		var have: Array = _fill_of[c]
		if int(have[0]) == team and float(have[1]) == done:
			_v.append_array(have[2])
			_cl.append_array(have[3])
			continue
		var f: Array[Callable] = []
		var e: Array[Callable] = []
		_collect(t, who, c, {}, f, e)
		var s0: = _v.size()
		for fc in f:
			fc.call()
		_fill_of[c] = [team, done, _v.slice(s0), _cl.slice(s0)]
	_v.append_array(_edges_v)
	_cl.append_array(_edges_cl)



static func _group(meta) -> String:
	if not (meta is Dictionary):
		return ""
	if meta.has("pit"):
		return "pit%d" % int(meta.pit)
	return String(meta.get("job", ""))


static func _site_node(meta):
	if not (meta is Dictionary):
		return null
	for k in ["fob", "facility", "tower"]:
		if meta.has(k):
			var o = instance_from_id(int(meta[k]))
			if o != null and is_instance_valid(o) and o is Node3D:
				return o
	return null


static func _site_size(o: Node3D) -> float:
	if o is Fob:
		return (o as Fob).traffic_rect().size.x
	if o is Facility:
		return float(Facility.PAD[(o as Facility).kind])
	return TOWER_SIZE




func _tri(a: Vector2, b: Vector2, c: Vector2, col: Color) -> void :
	_v.append(Vector3(a.x, LIFT, a.y))
	_v.append(Vector3(b.x, LIFT, b.y))
	_v.append(Vector3(c.x, LIFT, c.y))
	_cl.append(col)
	_cl.append(col)
	_cl.append(col)


func _quad(a: Vector2, b: Vector2, c: Vector2, d: Vector2, col: Color) -> void :
	_tri(a, b, c, col)
	_tri(a, c, d, col)


func _rect_fill(r: Rect2, done: float, col: Color) -> void :
	var p: = r.position
	var e: = r.end
	_quad(p, Vector2(e.x, p.y), e, Vector2(p.x, e.y), Color(col, FILL_A))
	if done > 0.0:


		var z: = lerpf(p.y, e.y, done)
		_quad(p, Vector2(e.x, p.y), Vector2(e.x, z), Vector2(p.x, z), 
			Color(col, DONE_A))



func _rect_edges(r: Rect2, open: Array, col: Color) -> void :
	var p: = r.position
	var e: = r.end
	var corners: = [p, Vector2(e.x, p.y), e, Vector2(p.x, e.y)]
	var inward: = [Vector2(0, 1), Vector2(-1, 0), Vector2(0, -1), Vector2(1, 0)]
	for i in 4:
		if not bool(open[i]):
			continue
		var a: Vector2 = corners[i]
		var b: Vector2 = corners[(i + 1) % 4]
		var inn: Vector2 = inward[i]

		var along: = (b - a).normalized()
		_quad(a - inn * HALO_W - along * HALO_W, b - inn * HALO_W + along * HALO_W, 
			b, a, Color(0.02, 0.03, 0.05, HALO_A))
		_quad(a, b, b + inn * EDGE_W, a + inn * EDGE_W, Color(col, EDGE_A))




static func _normals(pts: PackedVector2Array) -> Array:
	var out: Array = []
	var n: = pts.size()
	for i in n:
		var d0: = Vector2.ZERO
		var d1: = Vector2.ZERO
		if i > 0:
			d0 = (pts[i] - pts[i - 1]).normalized()
		if i < n - 1:
			d1 = (pts[i + 1] - pts[i]).normalized()
		var dir: = d0 + d1
		if dir.length_squared() < 1e-06:
			dir = d1 if d1 != Vector2.ZERO else d0
		dir = dir.normalized()
		var nrm: = Vector2( - dir.y, dir.x)
		var ref: = d1 if d1 != Vector2.ZERO else d0
		var k: = nrm.dot(Vector2( - ref.y, ref.x))
		out.append(nrm / clampf(k, 0.5, 1.0))
	return out


func _band(pts: PackedVector2Array, nrm: Array, off0: float, off1: float, col: Color) -> void :
	for i in pts.size() - 1:
		var n0: Vector2 = nrm[i]
		var n1: Vector2 = nrm[i + 1]
		_quad(pts[i] + n0 * off0, pts[i + 1] + n1 * off0, 
			pts[i + 1] + n1 * off1, pts[i] + n0 * off1, col)


func _section_fill(s: TrenchNet.Stroke, k: int, done: float, col: Color, 
		fills: Array[Callable]) -> void :
	var span: = s.spans[k]
	var hw: = TrenchBrush.width_of(s.kind) * 0.5 + LIP
	var pts: = TrenchBrush.piece(s.line, s.arc, span.x, span.y)
	fills.append( func() -> void :
		var nrm: = _normals(pts)
		_band(pts, nrm, - hw, hw, Color(col, FILL_A))
		if done > 0.0:
			var part: = TrenchBrush.piece(s.line, s.arc, span.x, 
				lerpf(span.x, span.y, done))
			if part.size() >= 2:
				_band(part, _normals(part), - hw, hw, 
					Color(col, DONE_A)))






func _line_plan(t: TrenchNet, c: Vector2i, done: float, col: Color, 
		fills: Array[Callable], edges: Array[Callable]) -> void :
	var L: TrenchNet.Line = t.line_of(c)
	if L == null or c.y < 0 or c.y >= L.spans.size():
		return
	var h = t.line_handler(L.job)
	var w: = 1.2
	if h != null:
		w = float(h.width_of(L)) if h.has_method("width_of") else float(h.width())
	var hw: = w * 0.5 + LIP
	var span: = L.spans[c.y]
	var pts: = TrenchBrush.piece(L.line, L.arc, span.x, span.y)
	if pts.size() >= 2:
		fills.append( func() -> void :
			_band(pts, _normals(pts), - hw, hw, Color(col, FILL_A))
			if done > 0.0:
				var part: = TrenchBrush.piece(L.line, L.arc, span.x, lerpf(span.x, span.y, done))
				if part.size() >= 2:
					_band(part, _normals(part), - hw, hw, Color(col, DONE_A)))
	if c.y > 0 and t.works.has(TrenchNet.line_key(L.id, c.y - 1)):
		return
	var k1: = c.y
	while k1 + 1 < L.spans.size() and t.works.has(TrenchNet.line_key(L.id, k1 + 1)):
		k1 += 1
	var run: = TrenchBrush.piece(L.line, L.arc, span.x, L.spans[k1].y)
	edges.append(_ribbon_edges.bind(run, hw, col, true, true))


func _ribbon_edges(pts: PackedVector2Array, hw: float, col: Color, cap_a: bool, 
		cap_b: bool) -> void :
	if pts.size() < 2:
		return
	var nrm: = _normals(pts)
	var halo: = Color(0.02, 0.03, 0.05, HALO_A)
	var edge: = Color(col, EDGE_A)
	for side: float in [1.0, -1.0]:
		_band(pts, nrm, side * hw, side * (hw + HALO_W), halo)
		_band(pts, nrm, side * (hw - EDGE_W), side * hw, edge)

	for end in [[cap_a, 0, 1], [cap_b, pts.size() - 1, pts.size() - 2]]:
		if not bool(end[0]):
			continue
		var p: Vector2 = pts[int(end[1])]
		var back: Vector2 = (pts[int(end[2])] - p).normalized()
		var n: Vector2 = nrm[int(end[1])]
		var w: = n * (hw + HALO_W)
		_quad(p - w, p + w, p + w - back * HALO_W, p - w - back * HALO_W, halo)
		var ew: = n * hw
		_quad(p - ew, p + ew, p + ew + back * EDGE_W, p - ew + back * EDGE_W, edge)



func _closed(s: TrenchNet.Stroke, done: float, col: Color, fills: Array[Callable], 
		edges: Array[Callable]) -> void :
	if s.line.size() < 3:
		return
	var m: = TrenchRuns._centroid(s.line)
	var ring: = PackedVector2Array()
	for q in s.line:
		ring.append(m + (q - m) * (1.0 + LIP / maxf((q - m).length(), 0.5)))
	fills.append( func() -> void :
		for i in ring.size():
			_tri(m, ring[i], ring[(i + 1) % ring.size()], Color(col, FILL_A))
		if done > 0.0:
			var f: = sqrt(done)
			for i in ring.size():
				_tri(m, m + (ring[i] - m) * f, m + (ring[(i + 1) % ring.size()] - m) * f, 
					Color(col, DONE_A)))
	edges.append( func() -> void :
		var closed: = ring.duplicate()
		closed.append(ring[0])
		var nrm: = _normals(closed)

		var sgn: = 1.0 if (closed[0] + nrm[0] - m).length() > (closed[0] - m).length() else -1.0
		_band(closed, nrm, 0.0, sgn * HALO_W, Color(0.02, 0.03, 0.05, HALO_A))
		_band(closed, nrm, - sgn * EDGE_W, 0.0, Color(col, EDGE_A)))
