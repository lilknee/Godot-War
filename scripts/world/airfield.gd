class_name Airfield
extends RefCounted














static var on: bool = not UserArgs.args.has("--noairfield")


const LENGTH: = 300.0
const WIDTH: = 24.0
const EDGE_IN: = 120.0

const HANGAR: = Vector3(20.0, 9.0, 28.0)
const OFF_STRIP: = 26.0
const APART: = 30.0

const ARCH: = 16






const MARK_EVERY: = 25.0
const MARK_OUT: = 1.5
const CLEAR_PAD: = 8.0


const BACK_CLEAR: = 20.0




static func site(front: CampaignFront, side: int) -> Dictionary:

	if not on or front == null or not OneMapFront.on or Royale.on or SandboxGround.rts_staged()\
	or side < 0 or side > 1 or front.depots.size() < 2:
		return {}
	var e: = front.extent()
	var off: = float(CampaignBook.i().rule("air.field_side", 0.22)) * e.x
	var back: = 1.0 if side == 0 else -1.0
	var p: Vector2 = front.depots[side] + Vector2(off * back, back * 60.0)
	var r: = front.map_rect()
	var m: = EDGE_IN
	p = Vector2(clampf(p.x, r.position.x + m + LENGTH * 0.5, r.end.x - m - LENGTH * 0.5), 
		clampf(p.y, r.position.y + m, r.end.y - m))
	var along: = Vector2(1.0, 0.0)
	var rear: = Vector2(0.0, back)
	var hangars: Array = []
	for k in [-0.5, 0.5]:
		hangars.append(p + rear * (WIDTH * 0.5 + OFF_STRIP + HANGAR.z * 0.5) + along * APART * k)
	return {"at": p, "along": along, "rear": rear, "hangars": hangars, "side": side}









static func lay(p, front: CampaignFront, centre: Vector2) -> Array:
	var out: Array = []
	if not on or front == null:
		return out
	var half: float = p.get("half") if p.get("half") != null else 1100.0
	for side in 2:
		var s: = site(front, side)
		if s.is_empty():
			continue
		var along: Vector2 = s.along
		var rear: Vector2 = s.rear
		var start: Vector2 = (s.at as Vector2) - centre
		var at: = Vector2.INF
		for fwd: float in [0.0, 60.0, 120.0, 180.0]:
			for k in 21:
				var slide: = floorf(float(k + 1) * 0.5) * 60.0 * (1.0 if k % 2 == 1 else -1.0)
				var q: Vector2 = start + along * slide - rear * fwd
				if _clean(p, q, along, rear, half):
					at = q
					break
			if at != Vector2.INF:
				break
		if at == Vector2.INF:
			print("[airfield] side %d: no clean ground for a strip near (%.0f, %.0f)" % [side, start.x, start.y])
			continue
		var rd: = TownPlan.Road.new(at - along * LENGTH * 0.5, at + along * LENGTH * 0.5, WIDTH, false, -1, 
			TownPlan.Road.Kind.PATH)
		p.roads.append(rd)



		var from_a: = - (APART * 0.5 + HANGAR.x * 0.5 + CLEAR_PAD)
		var to_a: = APART * 0.5 + HANGAR.x * 0.5 + 14.0 + CLEAR_PAD

		for k in apron_tracks():
			var off: = WIDTH * 0.5 + 11.0 + 22.0 * float(k)
			var keep: = TownPlan.Road.new(at + along * from_a + rear * off, at + along * to_a + rear * off, 22.0, false, 
				-1, TownPlan.Road.Kind.PATH)
			keep.drawn = false
			keep.mapped = false
			p.roads.append(keep)
		out.append({"at": at, "along": along, "rear": rear, "hangars": hangars_of(at, along, rear), "side": side, 
			"front_at": at + centre})
	return out



static func apron_tracks() -> int:
	return int(ceil((OFF_STRIP + HANGAR.z + BACK_CLEAR) / 22.0))



static func hangars_of(at: Vector2, along: Vector2, rear: Vector2) -> Array:
	var hs: Array = []
	for k: float in [-0.5, 0.5]:
		hs.append(at + rear * (WIDTH * 0.5 + OFF_STRIP + HANGAR.z * 0.5) + along * APART * k)
	return hs





const TOWN_GAP: = 30.0
const WATER_GAP: = 50.0

const ROAD_GAP: = 6.0
static func _clean(p, at: Vector2, along: Vector2, rear: Vector2, half: float) -> bool:
	var pts: Array[Vector2] = []
	for i in 13:
		for j: float in [-1.0, 0.0, 1.0]:
			pts.append(at + along * (float(i) / 12.0 - 0.5) * LENGTH + rear * j * WIDTH * 0.5)
	for h: Vector2 in hangars_of(at, along, rear):
		for dx: float in [-0.5, 0.0, 0.5]:
			for dz: float in [-0.5, 0.0, 0.5]:
				pts.append(h + along * dx * HANGAR.x + rear * dz * HANGAR.z)
	var terr = p.get("terraces")
	var lv: = -999
	for q in pts:
		if absf(q.x) > half - 40.0 or absf(q.y) > half - 40.0:
			return false
		if p.has_method("village_gap") and p.village_gap(q) < TOWN_GAP:
			return false
		if terr != null:
			var l: int = terr.level_at(q)
			if lv == -999:
				lv = l
			elif l != lv:
				return false
		if _near_water(q):
			return false



	var roads = p.get("roads")
	if roads != null:
		var hx: = HANGAR.x * 0.5
		var hz: = HANGAR.z * 0.5
		var ext: = Vector2(absf(along.x) * hx + absf(rear.x) * hz, absf(along.y) * hx + absf(rear.y) * hz)
		for h: Vector2 in hangars_of(at, along, rear):
			var foot: = Rect2(h - ext, ext * 2.0)
			for rd in roads:
				if rd.drawn and int(rd.kind) != TownPlan.Road.Kind.PATH and TownPlan._road_in_rect(rd, foot, ROAD_GAP):
					return false
	return true



static func _near_water(q: Vector2) -> bool:
	var courses: Array = []
	if WaterNet.next_course.size() >= 2:
		courses.append([WaterNet.next_course, WaterNet.next_hw])
	for c in WaterNet.next_net:
		if c is Array and c.size() >= 2 and c[0] is PackedVector2Array:
			courses.append([c[0], float(c[1])])
	for c: Array in courses:
		var pts: PackedVector2Array = c[0]
		var reach: = WATER_GAP + float(c[1])
		for i in pts.size() - 1:
			if Geometry2D.get_closest_point_to_segment(q, pts[i], pts[i + 1]).distance_to(q) < reach:
				return true
	return false






static func build(game, sites: Array) -> Array:
	var made: Array = []
	if not on or game == null or game.get("arena") == null:
		return made
	var mat: = _material(game)
	var mesh: = hangar_mesh(HANGAR)


	var c = game.get("campaign")
	var air = c.war.system("air") if c != null and c.get("war") != null else null
	if air != null:
		for s: Dictionary in sites:
			for f in air.fields:
				if int(f.side) == int(s.side) and int(f.kind) == 0 and s.has("front_at"):
					f.pos = s.front_at
	var dress: = _dress_material()
	var marks: Array[Transform3D] = []
	for s: Dictionary in sites:
		var along: Vector2 = s.get("along", Vector2.RIGHT)
		var rear: Vector2 = s.get("rear", Vector2.DOWN)
		var at: Vector2 = s.get("at", Vector2.ZERO)
		var sock_at: Vector2 = at + along * (APART * 0.5 + HANGAR.x * 0.5 + 14.0) + rear * (WIDTH * 0.5 + 10.0)

		var pts: Array[Vector2] = [sock_at]
		for h: Vector2 in s.get("hangars", []):
			for sx: float in [-0.5, 0.5]:
				for sz: float in [-0.5, 0.5]:
					pts.append(h + along * sx * HANGAR.x + rear * sz * HANGAR.z)

				pts.append(h + along * sx * HANGAR.x + rear * (HANGAR.z * 0.5 + BACK_CLEAR))
		for sx: float in [-1.0, 1.0]:
			pts.append(at + rear * WIDTH * 0.5 + along * sx * (APART * 0.5 + HANGAR.x * 0.5))
		var area: = Rect2(pts[0], Vector2.ZERO)
		for q in pts:
			area = area.expand(q)
		var growth = game.arena.get("growth")
		if growth != null and growth.has_method("clear_within"):
			growth.clear_within(area.grow(CLEAR_PAD))

		var yaw: = atan2(along.x, along.y)
		var n: = int(LENGTH / MARK_EVERY)
		for i in n + 1:
			for side: float in [-1.0, 1.0]:
				var m: Vector2 = at + along * (float(i) * MARK_EVERY - LENGTH * 0.5) + rear * side * (WIDTH * 0.5 + MARK_OUT)
				var my: = (Terraces.y_at(Vector3(m.x, 0.0, m.y)) if Terraces.on else 0.0) - 0.1
				marks.append(Transform3D(Basis(Vector3.UP, yaw), Vector3(m.x, my, m.y)))

		var wd: Vector2 = Weather.dir() if Weather.dir() != Vector2.ZERO else Vector2(0.82, -0.57)
		var sock: = MeshInstance3D.new()
		sock.name = "Windsock%d" % int(s.side)
		sock.mesh = sock_mesh()
		sock.material_override = dress
		sock.rotation.y = atan2( - wd.y, wd.x)
		sock.position = Vector3(sock_at.x, (Terraces.y_at(Vector3(sock_at.x, 0.0, sock_at.y)) if Terraces.on else 0.0) - 0.1, 
			sock_at.y)
		game.arena.add_child(sock)
		made.append(sock)
		for h: Vector2 in s.get("hangars", []):
			var y: = Terraces.y_at(Vector3(h.x, 0.0, h.y)) if Terraces.on else 0.0
			var mi: = MeshInstance3D.new()
			mi.name = "Hangar%d" % made.size()
			mi.mesh = mesh
			mi.material_override = mat

			var to_strip: = - (s.rear as Vector2)
			mi.rotation.y = atan2(to_strip.x, to_strip.y)
			mi.position = Vector3(h.x, y, h.y)
			game.arena.add_child(mi)
			made.append(mi)

			var size: = Vector3(HANGAR.x * 0.9, HANGAR.y * 0.82, HANGAR.z)
			if absf(sin(mi.rotation.y)) > 0.5:
				size = Vector3(size.z, size.y, size.x)
			game.arena.add_box(Vector3(h.x, y, h.y), size, mat, 
				{"dress": false, "fixed": true, "slots": true, "walk": false, "sight": true})
	if not marks.is_empty():
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = marker_mesh()
		mm.instance_count = marks.size()
		var lo: = Vector3.INF
		var hi: = - Vector3.INF
		for i in marks.size():
			mm.set_instance_transform(i, marks[i])
			lo = lo.min(marks[i].origin)
			hi = hi.max(marks[i].origin)
		mm.custom_aabb = AABB(lo - Vector3(1.0, 1.0, 1.0), hi - lo + Vector3(2.0, 3.0, 2.0))
		var mmi: = MultiMeshInstance3D.new()
		mmi.name = "StripMarkers"
		mmi.multimesh = mm
		mmi.material_override = dress
		game.arena.add_child(mmi)
		made.append(mmi)
	return made




static func marker_mesh() -> ArrayMesh:
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_box(st, Vector3(0.0, 0.5, 0.0), Vector3(0.03, 0.5, 0.03), Color(0.17, 0.16, 0.15))
	_box(st, Vector3(0.0, 1.06, 0.0), Vector3(0.28, 0.16, 0.045), Color(0.86, 0.34, 0.07))
	return st.commit()





const SOCK_WALL: = 0.94
static func sock_mesh() -> ArrayMesh:
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_box(st, Vector3(0.0, 3.15, 0.0), Vector3(0.05, 3.15, 0.05), Color(0.58, 0.58, 0.55))

	_box(st, Vector3(0.3, 6.11, 0.0), Vector3(0.3, 0.02, 0.02), Color(0.58, 0.58, 0.55))
	var droop: = deg_to_rad(12.0)
	var d: = Vector3(cos(droop), - sin(droop), 0.0)
	var u: = Vector3(sin(droop), cos(droop), 0.0)
	var w: = Vector3(0.0, 0.0, 1.0)
	var r0: = 0.42
	var r1: = 0.22
	var length: = 2.6
	var root: = Vector3(0.08 + r0, 5.7, 0.0)
	const SEG: = 10
	const BANDS: = 5
	var ring: = func(t: float, k: int, scale: float) -> Vector3:
		var a: = TAU * float(k) / float(SEG)
		return root + d * (length * t) + (u * cos(a) + w * sin(a)) * lerpf(r0, r1, t) * scale
	for b in BANDS:
		var t0: = float(b) / float(BANDS)
		var t1: = float(b + 1) / float(BANDS)
		st.set_color(Color(0.88, 0.36, 0.08) if b % 2 == 0 else Color(0.9, 0.9, 0.88))
		for k in SEG:
			var am: = TAU * (float(k) + 0.5) / float(SEG)
			var radial: = (u * cos(am) + w * sin(am)).normalized()

			_quad(st, ring.call(t0, k, 1.0), ring.call(t0, k + 1, 1.0), ring.call(t1, k + 1, 1.0), ring.call(t1, k, 1.0), 
				radial, Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN)
			_quad(st, ring.call(t0, k, SOCK_WALL), ring.call(t0, k + 1, SOCK_WALL), ring.call(t1, k + 1, SOCK_WALL), 
				ring.call(t1, k, SOCK_WALL), - radial, Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN)

	for end: float in [0.0, 1.0]:
		st.set_color(Color(0.88, 0.36, 0.08))
		for k in SEG:
			_quad(st, ring.call(end, k, 1.0), ring.call(end, k + 1, 1.0), ring.call(end, k + 1, SOCK_WALL), 
				ring.call(end, k, SOCK_WALL), - d if end == 0.0 else d, Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN)
	return st.commit()



static func _box(st: SurfaceTool, c: Vector3, e: Vector3, col: Color) -> void :
	st.set_color(col)
	var x: = Vector3(e.x, 0.0, 0.0)
	var y: = Vector3(0.0, e.y, 0.0)
	var z: = Vector3(0.0, 0.0, e.z)
	for f: Array in [[x, y, z], [ - x, y, z], [y, x, z], [ - y, x, z], [z, x, y], [ - z, x, y]]:
		var n: Vector3 = f[0]
		var a: Vector3 = f[1]
		var b: Vector3 = f[2]
		_quad(st, c + n - a - b, c + n + a - b, c + n + a + b, c + n - a + b, n.normalized(), Vector2.ZERO, Vector2.RIGHT, 
			Vector2.ONE, Vector2.DOWN)



static func _dress_material() -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.85
	return m




static func hangar_mesh(dims: Vector3) -> ArrayMesh:
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hw: = dims.x * 0.5
	var h: = dims.y
	var hz: = dims.z * 0.5
	var arch: Array[Vector2] = []
	for i in ARCH + 1:
		var a: = PI * float(i) / float(ARCH)
		arch.append(Vector2(hw * cos(a), h * sin(a)))

	for i in ARCH:
		var a0: Vector2 = arch[i]
		var a1: Vector2 = arch[i + 1]
		var mid: = (a0 + a1) * 0.5
		var out: = Vector3(mid.x / (hw * hw), mid.y / (h * h), 0.0).normalized()
		var u0: = float(i) / float(ARCH)
		var u1: = float(i + 1) / float(ARCH)
		var p00: = Vector3(a0.x, a0.y, - hz)
		var p10: = Vector3(a1.x, a1.y, - hz)
		var p11: = Vector3(a1.x, a1.y, hz)
		var p01: = Vector3(a0.x, a0.y, hz)
		_quad(st, p00, p10, p11, p01, out, Vector2(u0, 0.0), Vector2(u1, 0.0), Vector2(u1, dims.z), Vector2(u0, dims.z))

	for z: float in [ - hz, hz]:
		var n: = Vector3(0.0, 0.0, signf(z))
		var c: = Vector3(0.0, 0.0, z)
		for i in ARCH:
			var a0: Vector2 = arch[i]
			var a1: Vector2 = arch[i + 1]
			_tri(st, c, Vector3(a0.x, a0.y, z), Vector3(a1.x, a1.y, z), n, Vector2(0.5, 0.0), Vector2(a0.x, a0.y), 
				Vector2(a1.x, a1.y))

	var dw: = hw * 0.62
	var dh: = h * 0.66
	var d0: = hz + 0.02
	var d1: = hz + 0.16
	var f: = Vector3(0.0, 0.0, 1.0)
	_quad(st, Vector3( - dw, 0.0, d1), Vector3(dw, 0.0, d1), Vector3(dw, dh, d1), Vector3( - dw, dh, d1), f, 
		Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(1.0, 1.0), Vector2(0.0, 1.0))
	_quad(st, Vector3( - dw, dh, d0), Vector3(dw, dh, d0), Vector3(dw, dh, d1), Vector3( - dw, dh, d1), Vector3.UP, 
		Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN)
	_quad(st, Vector3( - dw, 0.0, d0), Vector3( - dw, dh, d0), Vector3( - dw, dh, d1), Vector3( - dw, 0.0, d1), Vector3.LEFT, 
		Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN)
	_quad(st, Vector3(dw, 0.0, d0), Vector3(dw, dh, d0), Vector3(dw, dh, d1), Vector3(dw, 0.0, d1), Vector3.RIGHT, 
		Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN)
	st.generate_tangents()
	return st.commit()




static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, out: Vector3, ua: Vector2, ub: Vector2, 
		uc: Vector2) -> void :
	if (b - a).cross(c - a).dot(out) > 0.0:
		var t: = b
		b = c
		c = t
		var tu: = ub
		ub = uc
		uc = tu
	for k in 3:
		var p: Vector3 = [a, b, c][k]
		st.set_normal(out)
		st.set_uv([ua, ub, uc][k])
		st.add_vertex(p)


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, out: Vector3, ua: Vector2, ub: Vector2, 
		uc: Vector2, ud: Vector2) -> void :
	_tri(st, a, b, c, out, ua, ub, uc)
	_tri(st, a, c, d, out, ua, uc, ud)



static func _material(game) -> Material:
	var sh: = Shader.new()
	sh.code = "\nshader_type spatial;\nuniform vec3 base : source_color = vec3(0.36, 0.37, 0.31);\nuniform float rib = 0.55;\nuniform float snow = 0.0;\nvoid fragment() {\n\tfloat r = sin(UV.y * 6.2831853 / rib);\n\tvec3 col = base * (0.86 + 0.10 * r);\n\t// The snow on its back (winter): the arch's top third holds what fell, its ribs' troughs a little more than their\n\t// crowns, and the sheet's sheen gone under it.\n\tvec3 wn = normalize(mat3(INV_VIEW_MATRIX) * NORMAL);\n\tfloat cap = snow * smoothstep(0.62, 0.86, wn.y) * (0.88 - 0.12 * r);\n\tALBEDO = mix(col, vec3(0.84, 0.86, 0.90), cap);\n\tROUGHNESS = mix(0.72 - 0.10 * r, 0.9, cap);\n\tMETALLIC = mix(0.35, 0.0, cap);\n\tNORMAL = normalize(NORMAL + BINORMAL * (0.18 * (1.0 - cap) * cos(UV.y * 6.2831853 / rib)));\n}\n"

















	var m: = ShaderMaterial.new()
	m.shader = sh
	var style: = int(game.cfg.style) if game.get("cfg") != null else -1
	if style == MatchConfig.Style.DESERT:
		m.set_shader_parameter("base", Color(0.52, 0.47, 0.38))
	elif style == MatchConfig.Style.SNOW:
		m.set_shader_parameter("base", Color(0.4, 0.42, 0.38))
		m.set_shader_parameter("snow", 1.0)
	return m
