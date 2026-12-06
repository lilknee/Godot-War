class_name IndHall
extends Node3D







































const BAY: = 6.0


const CUT_H: = 2.3
const SILL_H: = 1.1
const WIN_HEAD: = 4.3
const DOOR_W: = 2.4
const DOOR_H: = 2.7
const GATE_W: = 4.2
const GATE_H: = 4.4

const COL: = 0.5
const PIER_W: = 0.42
const MULLION_W: = 0.5

const EAVE_OUT: = 0.4

const DIRECT: = 0.35

enum Role{PIER, WINDOW, HEAD, LEAF, GABLE, ROOF, LANTERN, PROP}

const TOUGH: = {
	Role.PIER: [2.3, 0.7, 2.0], Role.WINDOW: [1.3, 0.6, 1.2], Role.HEAD: [1.2, 0.5, 1.0], Role.LEAF: [0.9, 0.9, 0.9], 
	Role.GABLE: [1.2, 0.5, 1.0], Role.ROOF: [0.75, 0.75, 0.75], Role.LANTERN: [0.4, 0.4, 0.4], 
}
enum Bay{BLANK, WINDOWS, DOOR, GATE, GATE_SHUT}


class Piece:
	var id: = 0
	var role: = Role.PIER

	var wall: = -1

	var panel: = -1
	var t0: = 0.0
	var t1: = 0.0
	var y0: = 0.0
	var y1: = 0.0
	var hp: = 1.0
	var tough: = 1.0
	var alive: = true

	var aabb: = AABB()

	var boxes: = PackedInt32Array()
	var shape: CollisionShape3D = null

	var nave: = -1
	var bay: = -1
	var slope: = 0

	var held_by: = PackedInt32Array()


	var keeps_box: = false
	var bursts: = false


	var pane: = false
	var glazed: = false


var arena: Node = null
var plan: IndustrialTown.Hall = null
var style: = 0
var rect: = Rect2()
var long_x: = true
var len_u: = 0.0
var wid_v: = 0.0
var bays: = 0
var naves: = 1
var span: = 24.0
var eave: = 9.0
var rise: = 2.4
var roof: = IndustrialTown.Roof.GABLE
var clad: = IndustrialTown.Clad.BRICK
var origin: = Vector3.ZERO

var building = null
var pieces: Array[Piece] = []

var row: = 0

var open: = false


var last_dirty: = PackedInt32Array()
var last_opened: Array = []

var pieces_lost: = 0
var box_count: = 0
var vertex_count: = 0

var _rng: = RandomNumberGenerator.new()
var _low: MeshInstance3D = null
var _high: MeshInstance3D = null
var _roof_body: StaticBody3D = null


var glass: IndGlass = null

var last_glass: = PackedInt32Array()

var _windows: = PackedInt32Array()
var _glass_whole: = 0

var _panels: Array = [[], [], [], []]

var _cols_u: = PackedFloat32Array()
var _cols_v: = PackedFloat32Array()
var _th: = 0.4
var _clad_i: = 0
var _tint: = Color.WHITE
var _dado: = Color(0.3, 0.4, 0.38)

var doorways: Array[Rect2] = []





func lp(u: float, v: float, y: float) -> Vector3:
	if long_x:
		return Vector3(rect.position.x + u - origin.x, y, rect.position.y + v - origin.z)
	return Vector3(rect.position.x + v - origin.x, y, rect.position.y + u - origin.z)


func wp(u: float, v: float, y: float) -> Vector3:
	return lp(u, v, y) + origin


func u_dir() -> Vector3:
	return Vector3(1, 0, 0) if long_x else Vector3(0, 0, 1)


func v_dir() -> Vector3:
	return Vector3(0, 0, 1) if long_x else Vector3(1, 0, 0)



func outward(w: int) -> Vector3:
	match w:
		0:
			return - v_dir()
		1:
			return v_dir()
		2:
			return - u_dir()
	return u_dir()



func _wall_uv(w: int, t: float, off: float) -> Vector2:
	var mid: = COL * 0.5
	match w:
		0:
			return Vector2(t, mid - off)
		1:
			return Vector2(t, wid_v - mid + off)
		2:
			return Vector2(mid - off, t)
	return Vector2(len_u - mid + off, t)


func _wall_lp(w: int, t: float, off: float, y: float) -> Vector3:
	var q: = _wall_uv(w, t, off)
	return lp(q.x, q.y, y)



func _wall_box(w: int, t0: float, t1: float, th: float, y0: float, y1: float) -> AABB:
	var a: = _wall_uv(w, t0, th * 0.5)
	var b: = _wall_uv(w, t1, - th * 0.5)
	var pa: = wp(a.x, a.y, y0)
	var pb: = wp(b.x, b.y, y1)
	var lo: = Vector3(minf(pa.x, pb.x), y0, minf(pa.z, pb.z))
	var hi: = Vector3(maxf(pa.x, pb.x), y1, maxf(pa.z, pb.z))
	return AABB(lo, hi - lo)



func roof_y(u: float, v: float) -> float:
	match roof:
		IndustrialTown.Roof.GABLE, IndustrialTown.Roof.MONITOR:
			var n: = clampi(int(floor((v - COL * 0.5) / _nave_w())), 0, naves - 1)
			var v0: = COL * 0.5 + float(n) * _nave_w()
			var k: = absf((v - v0) / _nave_w() - 0.5) * 2.0
			return eave + rise * (1.0 - clampf(k, 0.0, 1.0))
		IndustrialTown.Roof.SAWTOOTH:
			var pitch: = _pitch_u()
			var f: = fposmod(u - COL * 0.5, pitch) / pitch
			return eave + rise * clampf(f, 0.0, 1.0)
	return eave + 0.25


func _nave_w() -> float:
	return (wid_v - COL) / float(naves)


func _pitch_u() -> float:
	return (len_u - COL) / float(bays)



func top_y() -> float:
	return eave + rise + (1.9 if roof == IndustrialTown.Roof.MONITOR else 0.3)





func raise(arena_v: Node, h: IndustrialTown.Hall, style_v: int) -> void :
	arena = arena_v
	plan = h
	style = style_v
	name = "IndHall"
	rect = h.rect
	long_x = rect.size.x >= rect.size.y
	len_u = rect.size.x if long_x else rect.size.y
	wid_v = rect.size.y if long_x else rect.size.x
	bays = maxi(1, int(round(len_u / BAY)))
	naves = maxi(1, h.naves)
	span = wid_v / float(naves)
	eave = h.eave
	roof = h.roof
	clad = h.clad
	origin = Vector3(rect.get_center().x, 0.0, rect.get_center().y)
	position = origin
	_rng.seed = h.seed
	match roof:
		IndustrialTown.Roof.GABLE, IndustrialTown.Roof.MONITOR:
			rise = span * 0.11
		IndustrialTown.Roof.SAWTOOTH:
			rise = 2.3
		_:
			rise = 0.0
	_clad_i = 0 if clad == IndustrialTown.Clad.BRICK else (2 if clad == IndustrialTown.Clad.PANEL else 1)
	_th = [0.4, 0.14, 0.24][_clad_i]

	var g: = _rng.randf_range(0.86, 1.08)
	_tint = Color(g * _rng.randf_range(0.96, 1.05), g, g * _rng.randf_range(0.94, 1.03))
	var dados: = [Color(0.3, 0.4, 0.38), Color(0.27, 0.36, 0.45), Color(0.42, 0.4, 0.3), Color(0.36, 0.38, 0.36)]
	_dado = dados[_rng.randi() % dados.size()]
	row = IndTiles.take_row()
	for k in bays + 1:
		_cols_u.append(COL * 0.5 + float(k) * _pitch_u())
	var gable_bays: = naves * maxi(1, int(round(span / BAY)))
	for k in gable_bays + 1:
		_cols_v.append(COL * 0.5 + float(k) * (wid_v - COL) / float(gable_bays))
	_deal_walls()
	_cut_pieces()
	_register()
	_make_building()
	_draw()
	_make_roof_body()







func _deal_walls() -> void :
	var win_share: float = [0.7, 0.38, 0.55][_clad_i]
	for w in 2:
		var cols: = _cols_u
		var n: = cols.size() - 1
		var stride: = _rng.randi_range(3, 5)
		var phase: = _rng.randi() % stride
		var kinds: Array = []
		for k in n:
			var kind: = Bay.WINDOWS if _rng.randf() < win_share else Bay.BLANK
			if n >= 3 and k % stride == phase and k > 0 and k < n - 1:
				kind = Bay.DOOR
			kinds.append(kind)

		if not kinds.has(Bay.DOOR) and n >= 2:
			kinds[clampi(n / 2, 0, n - 1)] = Bay.DOOR
		for k in n:
			_panels[w].append([cols[k] + COL * 0.5, cols[k + 1] - COL * 0.5, kinds[k], []])
	var per_nave: = maxi(1, int(round(span / BAY)))
	for w in [2, 3]:
		var cols: = _cols_v
		var n: = cols.size() - 1
		var kinds: Array = []
		kinds.resize(n)
		for k in n:
			kinds[k] = Bay.WINDOWS if _rng.randf() < win_share * 0.7 else Bay.BLANK
		for nv in naves:
			var mid: = nv * per_nave + per_nave / 2
			if per_nave == 1:
				kinds[mid] = Bay.GATE if _rng.randf() < 0.7 else Bay.DOOR
				continue
			var shut: = _rng.randf() < 0.3
			kinds[mid] = Bay.GATE_SHUT if shut else Bay.GATE
			if shut:

				var beside: = mid + (1 if mid + 1 < (nv + 1) * per_nave else -1)
				kinds[beside] = Bay.DOOR
		for k in n:
			_panels[w].append([cols[k] + COL * 0.5, cols[k + 1] - COL * 0.5, kinds[k], []])



func _wall_top(w: int, t: float) -> float:
	if w < 2:
		return eave
	if roof == IndustrialTown.Roof.GABLE or roof == IndustrialTown.Roof.MONITOR:
		return roof_y(0.0, t)
	return eave


func _new_piece(role: int, w: int, panel: int, t0: float, t1: float, y0: float, y1: float) -> Piece:
	var p: = Piece.new()
	p.id = pieces.size() + 1
	p.role = role
	p.wall = w
	p.panel = panel
	p.t0 = t0
	p.t1 = t1
	p.y0 = y0
	p.y1 = y1
	p.tough = float((TOUGH[role] as Array)[_clad_i])
	if w >= 0:
		p.aabb = _wall_box(w, t0, t1, _th, y0, y1)
	pieces.append(p)
	return p


func _cut_pieces() -> void :
	pieces.clear()
	for w in 4:
		for pi in (_panels[w] as Array).size():
			var pn: Array = _panels[w][pi]
			var a: float = pn[0]
			var b: float = pn[1]
			var mid: = (a + b) * 0.5
			var ids: Array = pn[3]
			match int(pn[2]):
				Bay.BLANK:
					ids.append(_new_piece(Role.PIER, w, pi, a, b, 0.0, eave).id)
				Bay.WINDOWS:
					var wl: = a + PIER_W
					var wr: = b - PIER_W
					var ml: = mid - MULLION_W * 0.5
					var mr: = mid + MULLION_W * 0.5
					ids.append(_new_piece(Role.PIER, w, pi, a, wl, 0.0, eave).id)
					ids.append(_new_piece(Role.WINDOW, w, pi, wl, ml, 0.0, eave).id)
					ids.append(_new_piece(Role.PIER, w, pi, ml, mr, 0.0, eave).id)
					ids.append(_new_piece(Role.WINDOW, w, pi, mr, wr, 0.0, eave).id)
					ids.append(_new_piece(Role.PIER, w, pi, wr, b, 0.0, eave).id)
				Bay.DOOR:
					var l: = _new_piece(Role.PIER, w, pi, a, mid - DOOR_W * 0.5, 0.0, eave)
					var r: = _new_piece(Role.PIER, w, pi, mid + DOOR_W * 0.5, b, 0.0, eave)
					var hd: = _new_piece(Role.HEAD, w, pi, mid - DOOR_W * 0.5, mid + DOOR_W * 0.5, DOOR_H, eave)
					hd.held_by = PackedInt32Array([l.id, r.id])
					ids.append_array([l.id, r.id, hd.id])
				Bay.GATE, Bay.GATE_SHUT:
					var gw: = minf(GATE_W, b - a - 1.0)
					var l: = _new_piece(Role.PIER, w, pi, a, mid - gw * 0.5, 0.0, eave)
					var r: = _new_piece(Role.PIER, w, pi, mid + gw * 0.5, b, 0.0, eave)
					var hd: = _new_piece(Role.HEAD, w, pi, mid - gw * 0.5, mid + gw * 0.5, GATE_H, eave)
					hd.held_by = PackedInt32Array([l.id, r.id])
					ids.append_array([l.id, r.id, hd.id])
					if int(pn[2]) == Bay.GATE_SHUT:
						var leaf: = _new_piece(Role.LEAF, w, pi, mid - gw * 0.5, mid + gw * 0.5, 0.0, GATE_H)
						leaf.aabb = _wall_box(w, leaf.t0, leaf.t1, 0.12, 0.0, GATE_H)
						ids.append(leaf.id)

			if w >= 2 and (roof == IndustrialTown.Roof.GABLE or roof == IndustrialTown.Roof.MONITOR):
				var top: = maxf(_wall_top(w, a), _wall_top(w, b))
				if top > eave + 0.05:
					var gp: = _new_piece(Role.GABLE, w, pi, a - COL * 0.5, b + COL * 0.5, eave, top)
					for id: int in ids:
						if pieces[id - 1].role != Role.LEAF:
							gp.held_by.append(id)
					ids.append(gp.id)

	var nw: = _nave_w()
	for nv in naves:
		var v0: = COL * 0.5 + float(nv) * nw
		var v1: = v0 + nw
		for k in bays:
			var u0: = _cols_u[k]
			var u1: = _cols_u[k + 1]
			match roof:
				IndustrialTown.Roof.GABLE, IndustrialTown.Roof.MONITOR:
					for s in 2:
						var p: = _new_piece(Role.ROOF, -1, -1, u0, u1, eave, eave + rise)
						p.nave = nv
						p.bay = k
						p.slope = s
						var va: = v0 if s == 0 else (v0 + v1) * 0.5
						var vb: = (v0 + v1) * 0.5 if s == 0 else v1
						p.aabb = _uv_box(u0, u1, va, vb, eave, eave + rise + 0.2)
					if roof == IndustrialTown.Roof.MONITOR:
						var lt: = _new_piece(Role.LANTERN, -1, -1, u0, u1, eave + rise, eave + rise + 1.8)
						lt.nave = nv
						lt.bay = k
						lt.slope = -1
						var lw: = _lantern_w()
						lt.aabb = _uv_box(u0, u1, (v0 + v1) * 0.5 - lw * 0.5, (v0 + v1) * 0.5 + lw * 0.5, 
							eave + rise * 0.7, eave + rise + 1.9)
				_:
					var p: = _new_piece(Role.ROOF, -1, -1, u0, u1, eave, eave + rise + 0.25)
					p.nave = nv
					p.bay = k
					p.slope = 0
					p.aabb = _uv_box(u0, u1, v0, v1, eave, eave + rise + 0.4)


func _lantern_w() -> float:
	return clampf(span * 0.26, 3.6, 7.0)


func _uv_box(u0: float, u1: float, v0: float, v1: float, y0: float, y1: float) -> AABB:
	var a: = wp(u0, v0, y0)
	var b: = wp(u1, v1, y1)
	var lo: = Vector3(minf(a.x, b.x), y0, minf(a.z, b.z))
	var hi: = Vector3(maxf(a.x, b.x), y1, maxf(a.z, b.z))
	return AABB(lo, hi - lo)







func _register() -> void :
	for p in pieces:
		if p.wall < 0 or p.role == Role.GABLE:
			continue
		var inward: = - outward(p.wall)
		match p.role:
			Role.PIER:
				p.boxes.append(_box(_wall_box(p.wall, p.t0, p.t1, _th, 0.0, eave), {"dry": inward}))
			Role.WINDOW:
				p.boxes.append(_box(_wall_box(p.wall, p.t0, p.t1, _th, 0.0, SILL_H), {"dry": inward, "window": inward}))
				p.boxes.append(_box(_wall_box(p.wall, p.t0, p.t1, _th, WIN_HEAD, eave), 
					{"walk": false, "slots": false, "sight": false}))
			Role.HEAD:
				p.boxes.append(_box(_wall_box(p.wall, p.t0, p.t1, _th, p.y0, eave), 
					{"walk": false, "slots": false, "sight": false}))
			Role.LEAF:
				p.boxes.append(_box(_wall_box(p.wall, p.t0, p.t1, 0.16, 0.0, GATE_H), {"dry": inward}))

	var done: = {}
	for u: float in _cols_u:
		for v: float in [COL * 0.5, wid_v - COL * 0.5]:
			_column(u, v, done)
		for nv in range(1, naves):
			_column(u, COL * 0.5 + float(nv) * _nave_w(), done)
	for v: float in _cols_v:
		for u: float in [COL * 0.5, len_u - COL * 0.5]:
			_column(u, v, done)


func _column(u: float, v: float, done: Dictionary) -> void :
	var key: = Vector2i(roundi(u * 10.0), roundi(v * 10.0))
	if done.has(key):
		return
	done[key] = true
	var c: = wp(u, v, 0.0)
	_box(AABB(Vector3(c.x - COL * 0.5, 0.0, c.z - COL * 0.5), Vector3(COL, eave, COL)), {"dry": Vector3.UP})


func _box(bx: AABB, opts: Dictionary) -> int:
	var o: = {"dress": false, "fixed": true}
	o.merge(opts)
	var c: = bx.get_center()
	box_count += 1
	return arena.add_box(Vector3(c.x, bx.position.y, c.z), bx.size, null, o)



func _make_building() -> void :
	var b: = BuildingGen.Building.new()
	b.rect = rect
	b.centre = origin
	b.wings.append(rect)
	b.wing_h = PackedFloat32Array([eave])
	b.has_upper = false
	b.hall = self
	var room: = BuildingGen.Room.new()
	room.rect = rect.grow( - COL)
	room.centre = origin
	b.rooms.append(room)
	for w in 4:
		for pn: Array in _panels[w]:
			var ids: Array = pn[3]
			var mid: = (float(pn[0]) + float(pn[1])) * 0.5
			var kind: = int(pn[2])
			if kind == Bay.DOOR or kind == Bay.GATE:
				var op: = BuildingGen.Opening.new()
				op.pos = _wall_lp(w, mid, 0.0, 0.0) + origin
				op.normal = outward(w)
				op.exterior = true
				op.is_door = true
				op.wall_h = eave
				op.head_id = int(pieces[int(ids[2]) - 1].boxes[0])
				b.openings.append(op)
				b.doors.append(op)
				room.doors.append(op)
				var half: = (DOOR_W if kind == Bay.DOOR else GATE_W) * 0.5 + 0.3
				var a: = _wall_lp(w, mid - half, 2.6, 0.0) + origin
				var c: = _wall_lp(w, mid + half, -2.6, 0.0) + origin
				doorways.append(Rect2(minf(a.x, c.x), minf(a.z, c.z), absf(a.x - c.x), absf(a.z - c.z)))
			elif kind == Bay.WINDOWS:
				for id: int in ids:
					var p: = pieces[id - 1]
					if p.role != Role.WINDOW:
						continue
					var op: = BuildingGen.Opening.new()
					op.pos = _wall_lp(w, (p.t0 + p.t1) * 0.5, 0.0, 0.0) + origin
					op.normal = outward(w)
					op.exterior = true
					op.wall_h = eave
					op.sill_id = int(p.boxes[0])
					op.head_id = int(p.boxes[1])
					b.openings.append(op)
					b.windows.append(op)
	building = b




func _make_roof_body() -> void :
	_roof_body = StaticBody3D.new()
	_roof_body.collision_layer = Soldier.LAYER_ROOF
	_roof_body.collision_mask = 0
	_roof_body.name = "HallRoof"
	add_child(_roof_body)
	for p in pieces:
		if p.role != Role.ROOF:
			continue
		var cs: = CollisionShape3D.new()
		var bs: = BoxShape3D.new()
		var nw: = _nave_w()
		var v0: = COL * 0.5 + float(p.nave) * nw
		var mid_u: = (p.t0 + p.t1) * 0.5
		match roof:
			IndustrialTown.Roof.GABLE, IndustrialTown.Roof.MONITOR:
				var va: = v0 if p.slope == 0 else v0 + nw * 0.5
				var vb: = va + nw * 0.5
				var a: = lp(mid_u, va, roof_y(mid_u, va + 0.01))
				var b: = lp(mid_u, vb, roof_y(mid_u, vb - 0.01))
				var run: = b - a
				bs.size = Vector3(run.length(), 0.2, p.t1 - p.t0) if long_x else Vector3(p.t1 - p.t0, 0.2, run.length())
				cs.transform = Transform3D(_slope_basis(run, long_x), (a + b) * 0.5)
			IndustrialTown.Roof.SAWTOOTH:
				var a: = lp(p.t0, v0 + nw * 0.5, eave)
				var b: = lp(p.t1, v0 + nw * 0.5, eave + rise)
				var run: = b - a
				bs.size = Vector3(nw, 0.2, run.length()) if long_x else Vector3(run.length(), 0.2, nw)
				cs.transform = Transform3D(_slope_basis(run, not long_x), (a + b) * 0.5)
			_:
				var c: = lp(mid_u, v0 + nw * 0.5, eave + 0.25)
				bs.size = Vector3(p.t1 - p.t0, 0.2, nw) if long_x else Vector3(nw, 0.2, p.t1 - p.t0)
				cs.transform = Transform3D(Basis.IDENTITY, c)
		cs.shape = bs
		_roof_body.add_child(cs)
		p.shape = cs



static func _slope_basis(run: Vector3, run_is_x: bool) -> Basis:
	var d: = run.normalized()
	var side: = Vector3.UP.cross(d).normalized()
	var up: = d.cross(side).normalized()
	if up.y < 0.0:
		up = - up
		side = - side
	if run_is_x:

		return Basis(d, up, d.cross(up))
	return Basis(up.cross(d), up, d)




func _tile(name: String) -> Array:
	return [IndTiles.layer(name), IndTiles.size(name)]



func _skin() -> Array:
	match clad:
		IndustrialTown.Clad.SHEET_RED:
			return _tile("sheet_red")
		IndustrialTown.Clad.SHEET_PALE:
			return _tile("sheet_pale")
		IndustrialTown.Clad.SHEET_RUST:
			return _tile("sheet_rust")
		IndustrialTown.Clad.PANEL:
			return _tile("conc_panel")
	return _tile("brick")


func _draw() -> void :
	var lo: = IndMesh.new()
	var hi: = IndMesh.new()
	_draw_ground(lo)
	if furnished:
		_furnish(lo)
	_draw_frame(lo, hi)
	if IndGlass.on:
		glass = IndGlass.new()
		glass.setup(self)
	for p in pieces:
		if p.role == Role.PROP:
			continue
		if p.wall >= 0:
			_draw_wall_piece(p, lo, hi)
		else:
			_draw_roof_piece(p, hi)
	_draw_gates(lo, hi)
	if glass != null:
		if glass.finish():
			add_child(glass)
		else:
			glass.free()
			glass = null
	var mat: = IndTiles.material(style)
	_low = _instance(lo, mat, "Low")
	_high = _instance(hi, mat, "High")
	vertex_count = lo.vertex_count() + hi.vertex_count()
	_apply_open()


func _instance(m: IndMesh, mat: ShaderMaterial, nm: String) -> MeshInstance3D:
	var mesh: = m.commit()
	if mesh == null:
		return null
	var mi: = MeshInstance3D.new()
	mi.mesh = mesh
	mi.name = nm
	mi.material_override = mat

	mi.set_instance_shader_parameter(&"hall_row", float(row))
	mi.set_instance_shader_parameter(&"hall_tint", _tint)
	mi.set_instance_shader_parameter(&"hall_dado", _dado)
	add_child(mi)
	return mi



func _draw_ground(lo: IndMesh) -> void :
	var fl: = _tile("concrete")
	var a: = lp(COL, COL, 0.0)
	var b: = lp(len_u - COL, wid_v - COL, 0.0)
	lo.level(Vector2(minf(a.x, b.x), minf(a.z, b.z)), Vector2(maxf(a.x, b.x), maxf(a.z, b.z)), 0.045, fl[0], 
		IndMesh.Kind.FLOOR, fl[1], Vector2(origin.x, origin.z))




func _apron_quad(m: IndMesh, a: Vector3, b: Vector3, c: Vector3, d: Vector3, layer: int, sz: Vector2, o2: Vector2) -> void :

	var i0: = m.verts.size()
	for p: Vector3 in [a, b, c, d]:
		m.verts.append(p)
		m.normals.append(Vector3.UP)
		m.tangents.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
		m.uvs.append((Vector2(p.x, p.z) + o2) / sz)
		m.uv2s.append(Vector2(float(layer), float(IndMesh.Kind.APRON)))
	for sh: float in [0.0, 0.0, 1.0, 1.0]:
		m.colors.append(Color(0.0, 0.0, IndMesh.ALWAYS, sh))
	if (c - a).cross(b - a).dot(Vector3.UP) >= 0.0:
		m.index.append_array(PackedInt32Array([i0, i0 + 1, i0 + 2, i0, i0 + 2, i0 + 3]))
	else:
		m.index.append_array(PackedInt32Array([i0, i0 + 2, i0 + 1, i0, i0 + 3, i0 + 2]))



func _frame_box(lo: IndMesh, hi: IndMesh, u0: float, v0: float, u1: float, v1: float, y0: float, y1: float, 
		t: Array, kind: int, shade: = 1.0) -> void :
	var a: = lp(u0, v0, 0.0)
	var b: = lp(u1, v1, 0.0)
	var mn: = Vector3(minf(a.x, b.x), y0, minf(a.z, b.z))
	var mx: = Vector3(maxf(a.x, b.x), y1, maxf(a.z, b.z))
	if y0 < CUT_H:
		var top: = minf(y1, CUT_H)

		lo.box(mn, Vector3(mx.x, top, mx.z), t[0], kind, t[1], 31, 0, IndMesh.ALWAYS, shade)
	if y1 > CUT_H:
		hi.box(Vector3(mn.x, maxf(y0, CUT_H), mn.z), mx, t[0], kind, t[1], 15 if y1 >= eave - 0.01 else 31, 0, 
			IndMesh.ALWAYS, shade)


func _draw_frame(lo: IndMesh, hi: IndMesh) -> void :
	var steel: = _tile("steel_grey") if _rng.randf() < 0.6 else _tile("rust_deep")
	var conc: = _tile("conc_panel")
	var col_t: Array = conc if _clad_i == 2 else steel
	var col_kind: = IndMesh.Kind.WALL if _clad_i == 2 else IndMesh.Kind.STEEL
	var h: = COL * 0.5
	var done: = {}
	var spots: Array = []
	for u: float in _cols_u:
		spots.append(Vector2(u, h))
		spots.append(Vector2(u, wid_v - h))
		for nv in range(1, naves):
			spots.append(Vector2(u, h + float(nv) * _nave_w()))
	for v: float in _cols_v:
		spots.append(Vector2(h, v))
		spots.append(Vector2(len_u - h, v))
	for s: Vector2 in spots:
		var key: = Vector2i(roundi(s.x * 10.0), roundi(s.y * 10.0))
		if done.has(key):
			continue
		done[key] = true
		_frame_box(lo, hi, s.x - h, s.y - h, s.x + h, s.y + h, 0.0, eave, col_t, col_kind, 0.92)
	var beam_sz: Vector2 = steel[1]
	var nw: = _nave_w()

	for nv in naves + 1:
		var v: = h + float(nv) * nw
		hi.beam(lp(h, v, eave - 0.22), lp(len_u - h, v, eave - 0.22), 0.3, 0.42, steel[0], IndMesh.Kind.STEEL, beam_sz, 0, 
			IndMesh.ALWAYS, 0.85)
	var has_crane: = eave >= 8.0 and span >= 18.0 and (plan.kind == IndustrialTown.Kind.WORKS
		or plan.kind == IndustrialTown.Kind.FOUNDRY)
	var crane_y: = eave - 2.1
	if has_crane:
		for nv in naves:
			for sgn: float in [0.0, 1.0]:
				var v: = h + float(nv) * nw + (0.55 if sgn == 0.0 else nw - 0.55)
				hi.beam(lp(h, v, crane_y), lp(len_u - h, v, crane_y), 0.26, 0.5, steel[0], IndMesh.Kind.STEEL, beam_sz, 0, 
					IndMesh.ALWAYS, 0.8)

	for nv in naves:
		var v0: = h + float(nv) * nw
		var v1: = v0 + nw
		var vm: = (v0 + v1) * 0.5
		match roof:
			IndustrialTown.Roof.GABLE, IndustrialTown.Roof.MONITOR:
				for u: float in _cols_u:


					var e0: = lp(u, v0, eave - 0.26)
					var e1: = lp(u, v1, eave - 0.26)
					var rd: = lp(u, vm, eave + rise - 0.36)







					hi.beam(e0, e1, 0.13, 0.2, steel[0], IndMesh.Kind.STEEL, beam_sz, 0, IndMesh.ALWAYS, 0.78)
					hi.beam(e0, rd, 0.16, 0.2, steel[0], IndMesh.Kind.STEEL, beam_sz, 0, IndMesh.ALWAYS, 0.78)
					hi.beam(rd, e1, 0.152, 0.2, steel[0], IndMesh.Kind.STEEL, beam_sz, 0, IndMesh.ALWAYS, 0.78)

					for q: float in [0.25, 0.5, 0.75]:
						var vq: = lerpf(v0, v1, q)
						var top: = lp(u, vq, roof_y(u, vq) - 0.4)
						hi.beam(lp(u, vq, eave - 0.26), top, 0.1, 0.1, steel[0], IndMesh.Kind.STEEL, beam_sz, 0, 
							IndMesh.ALWAYS, 0.74)
					hi.beam(lp(u, lerpf(v0, v1, 0.25), eave - 0.26), rd, 0.08, 0.08, steel[0], IndMesh.Kind.STEEL, beam_sz, 0, 
						IndMesh.ALWAYS, 0.74)
					hi.beam(lp(u, lerpf(v0, v1, 0.75), eave - 0.26), rd, 0.088, 0.088, steel[0], IndMesh.Kind.STEEL, beam_sz, 0, 
						IndMesh.ALWAYS, 0.74)
				for q: float in [0.12, 0.31, 0.44, 0.56, 0.69, 0.88]:
					var vq: = lerpf(v0, v1, q)
					var y: = roof_y(0.0, vq) - 0.16
					hi.beam(lp(h, vq, y), lp(len_u - h, vq, y), 0.1, 0.14, steel[0], IndMesh.Kind.STEEL, beam_sz, 0, 
						IndMesh.ALWAYS, 0.72)
			IndustrialTown.Roof.SAWTOOTH:
				for k in bays + 1:
					var u: = _cols_u[k]
					hi.beam(lp(u, v0, eave - 0.1), lp(u, v1, eave - 0.1), 0.2, 0.4, steel[0], IndMesh.Kind.STEEL, beam_sz, 0, 
						IndMesh.ALWAYS, 0.78)
					if k < bays:
						for q: float in [0.2, 0.5, 0.8]:
							var vq: = lerpf(v0, v1, q)
							hi.beam(lp(u, vq, eave - 0.22), lp(_cols_u[k + 1], vq, eave + rise - 0.3), 0.1, 0.14, steel[0], 
								IndMesh.Kind.STEEL, beam_sz, 0, IndMesh.ALWAYS, 0.72)
			_:
				for u: float in _cols_u:
					hi.beam(lp(u, v0, eave), lp(u, v1, eave), 0.22, 0.44, steel[0], IndMesh.Kind.STEEL, beam_sz, 0, 
						IndMesh.ALWAYS, 0.78)
				for q: float in [0.2, 0.5, 0.8]:
					var vq: = lerpf(v0, v1, q)
					hi.beam(lp(h, vq, eave + 0.1), lp(len_u - h, vq, eave + 0.1), 0.1, 0.14, steel[0], IndMesh.Kind.STEEL, beam_sz, 0, 
						IndMesh.ALWAYS, 0.72)

		if has_crane and bays >= 3:
			var paint: = _tile("plate_yellow") if _rng.randf() < 0.6 else _tile("paint_blue")
			var uc: = lerpf(_cols_u[1], _cols_u[bays - 1], _rng.randf())
			for du: float in [-0.9, 0.9]:
				hi.beam(lp(uc + du, v0 + 0.5, crane_y + 0.75), lp(uc + du, v1 - 0.5, crane_y + 0.75), 0.45, 1.0, paint[0], 
					IndMesh.Kind.PAINT, paint[1], 0, IndMesh.ALWAYS, 0.95)
			var vc: = lerpf(v0 + 3.0, v1 - 3.0, _rng.randf())
			var c0: = lp(uc - 1.1, vc - 0.9, 0.0)
			var c1: = lp(uc + 1.1, vc + 0.9, 0.0)
			hi.box(Vector3(minf(c0.x, c1.x), crane_y + 1.25, minf(c0.z, c1.z)), 
				Vector3(maxf(c0.x, c1.x), crane_y + 2.1, maxf(c0.z, c1.z)), paint[0], IndMesh.Kind.PAINT, paint[1], 63, 0, 
				IndMesh.ALWAYS, 0.9)

	if _clad_i == 1:
		var y: = 1.25
		while y < eave - 0.5:
			var m: = lo if y < CUT_H else hi
			for w in 4:
				var run_len: = len_u if w < 2 else wid_v
				m.beam(_wall_lp(w, COL, - _th * 0.5 - 0.07, y), _wall_lp(w, run_len - COL, - _th * 0.5 - 0.07, y), 0.12, 0.1, 
					steel[0], IndMesh.Kind.STEEL, beam_sz, 0, IndMesh.ALWAYS, 0.7)
			y += 2.0



func _wall_faces(lo: IndMesh, hi: IndMesh, w: int, t0: float, t1: float, y0: float, y1: float, pid: int, shade: float, 
		end0: bool, end1: bool, top: bool, bottom: = false, mode: = IndMesh.WHOLE) -> void :
	var sk: = _skin()
	var inner: = _tile("plaster") if _clad_i != 1 else sk
	var n: = outward(w)
	var ht: = _th * 0.5
	for part in 2:
		var a: = y0 if part == 0 else maxf(y0, CUT_H)
		var b: = minf(y1, CUT_H) if part == 0 else y1
		if b - a < 0.005:
			continue
		var m: = lo if part == 0 else hi

		m.wall(_wall_lp(w, t0, ht, a), _wall_lp(w, t1, ht, a), b - a, n, sk[0], IndMesh.Kind.WALL, sk[1], t0, pid, 
			mode, shade)
		m.wall(_wall_lp(w, t1, - ht, a), _wall_lp(w, t0, - ht, a), b - a, - n, inner[0], IndMesh.Kind.INNER, inner[1], t0, 
			pid, mode, shade)
		var run: = (_wall_lp(w, t1, 0.0, 0.0) - _wall_lp(w, t0, 0.0, 0.0)).normalized()
		if end0:
			m.wall(_wall_lp(w, t0, - ht, a), _wall_lp(w, t0, ht, a), b - a, - run, sk[0], IndMesh.Kind.WALL, sk[1], 0.0, 
				pid, mode, shade * 0.8)
		if end1:
			m.wall(_wall_lp(w, t1, ht, a), _wall_lp(w, t1, - ht, a), b - a, run, sk[0], IndMesh.Kind.WALL, sk[1], 0.0, 
				pid, mode, shade * 0.8)

		if part == 0 and (y1 > CUT_H or top):
			_wall_cap(m, w, t0, t1, b, sk, pid, shade * 0.9, false, mode)
		elif part == 1 and top:
			_wall_cap(m, w, t0, t1, b, sk, pid, shade * 0.9, false, mode)
		if bottom and ((part == 0 and y0 < CUT_H) or (part == 1 and y0 >= CUT_H)):
			_wall_cap(m, w, t0, t1, a, sk, pid, shade * 0.6, true, mode)


func _wall_cap(m: IndMesh, w: int, t0: float, t1: float, y: float, sk: Array, pid: int, shade: float, down: = false, 
		mode: = IndMesh.WHOLE) -> void :
	var ht: = _th * 0.5
	var a: = _wall_lp(w, t0, ht, y)
	var b: = _wall_lp(w, t1, - ht, y)
	m.level(Vector2(minf(a.x, b.x), minf(a.z, b.z)), Vector2(maxf(a.x, b.x), maxf(a.z, b.z)), y, sk[0], IndMesh.Kind.WALL, 
		sk[1], Vector2.ZERO, pid, mode, shade, down)


func _draw_wall_piece(p: Piece, lo: IndMesh, hi: IndMesh) -> void :
	var w: = p.wall
	var shade: = 0.94 + 0.08 * _rng.randf()
	match p.role:
		Role.PIER:

			var pn: Array = _panels[w][p.panel]
			var e0: = p.t0 > float(pn[0]) + 0.01
			var e1: = p.t1 < float(pn[1]) - 0.01
			_wall_faces(lo, hi, w, p.t0, p.t1, 0.0, eave, p.id, shade, e0, e1, false)
			_wreck_wall(p, lo, hi, 0.0)
		Role.WINDOW:
			_wall_faces(lo, hi, w, p.t0, p.t1, 0.0, SILL_H, p.id, shade, false, false, true)
			_wall_faces(lo, hi, w, p.t0, p.t1, WIN_HEAD, eave, p.id, shade, false, false, false, true)
			_glaze(p, lo, hi)
			_wreck_wall(p, lo, hi, 0.0)
		Role.HEAD:
			_wall_faces(lo, hi, w, p.t0, p.t1, p.y0, eave, p.id, shade, false, false, false, true)
			_wreck_wall(p, lo, hi, p.y0)
		Role.LEAF:
			var g: = _tile("gate_steel") if _rng.randf() < 0.5 else _tile("gate_green")
			var n: = outward(w)
			for part in 2:
				var a: = 0.0 if part == 0 else CUT_H
				var b: = CUT_H if part == 0 else GATE_H
				var m: = lo if part == 0 else hi
				m.wall(_wall_lp(w, p.t0, 0.06, a), _wall_lp(w, p.t1, 0.06, a), b - a, n, g[0], IndMesh.Kind.PAINT, 
					Vector2(p.t1 - p.t0, GATE_H), 0.0, p.id, IndMesh.WHOLE, shade)
				m.wall(_wall_lp(w, p.t1, -0.06, a), _wall_lp(w, p.t0, -0.06, a), b - a, - n, g[0], IndMesh.Kind.PAINT, 
					Vector2(p.t1 - p.t0, GATE_H), 0.0, p.id, IndMesh.WHOLE, shade * 0.8)

			var c: = _wall_lp(w, (p.t0 + p.t1) * 0.5, -2.4, 0.07)
			var hx: = (p.t1 - p.t0) * 0.5 if (w < 2) == long_x else 1.9
			var hz: = 1.9 if (w < 2) == long_x else (p.t1 - p.t0) * 0.5
			lo.level(Vector2(c.x - hx * 0.9, c.z - hz * 0.9), Vector2(c.x + hx * 0.9, c.z + hz * 0.9), 0.07, g[0], 
				IndMesh.Kind.PAINT, Vector2(hx * 2.0, hz * 2.0), Vector2.ZERO, p.id, IndMesh.BROKEN, 0.6)
		Role.GABLE:
			_draw_gable_top(p, hi, shade)







func _glaze(p: Piece, lo: IndMesh, hi: IndMesh) -> void :
	var g: = _tile("window") if _rng.randf() < 0.6 else _tile("window_tall")
	var n: = outward(p.wall)
	var h: = WIN_HEAD - SILL_H
	var kind: = IndMesh.Kind.GLASS
	if glass != null:
		kind = IndMesh.Kind.FRAME
		glass.add_pane(p, g, 1.0)
		p.pane = true
		p.glazed = true
		_windows.append(p.id)
		_glass_whole += 1

	for part in 2:
		var a: = SILL_H if part == 0 else CUT_H
		var b: = CUT_H if part == 0 else WIN_HEAD
		var m: = lo if part == 0 else hi
		var v0: = 1.0 - (a - SILL_H) / h
		var v1: = 1.0 - (b - SILL_H) / h
		var p0: = _wall_lp(p.wall, p.t0, 0.04, a)
		var p1: = _wall_lp(p.wall, p.t1, 0.04, a)
		var up: = Vector3.UP * (b - a)
		var tan: = (p1 - p0).normalized()
		m.quad(p0, p1, p1 + up, p0 + up, n, tan, Vector3.UP, g[0], kind, 
			Vector2(0.002, v0), Vector2(0.998, v0), Vector2(0.998, v1), Vector2(0.002, v1), p.id, IndMesh.WHOLE, 1.0)
		var q0: = _wall_lp(p.wall, p.t1, -0.04, a)
		var q1: = _wall_lp(p.wall, p.t0, -0.04, a)
		m.quad(q0, q1, q1 + up, q0 + up, - n, - tan, Vector3.UP, g[0], kind, 
			Vector2(0.002, v0), Vector2(0.998, v0), Vector2(0.998, v1), Vector2(0.002, v1), p.id, IndMesh.WHOLE, 0.8)





func _wreck_wall(p: Piece, lo: IndMesh, hi: IndMesh, from_y: float) -> void :
	var sk: = _skin()
	var w: = p.wall
	var n: = outward(w)
	var len: = p.t1 - p.t0
	var r: = RandomNumberGenerator.new()
	r.seed = hash(Vector3i(plan.seed, p.id, 77))
	if _clad_i != 1 and from_y < 0.1:
		var steps: = maxi(2, int(ceil(len / 0.7)))
		for i in steps:
			if r.randf() < 0.22:
				continue
			var a: = p.t0 + len * float(i) / float(steps)
			var b: = p.t0 + len * float(i + 1) / float(steps)
			var h: = r.randf_range(0.1, 0.42)


			var ht: = _th * r.randf_range(0.35, 0.48)
			lo.wall(_wall_lp(w, a, ht, 0.0), _wall_lp(w, b, ht, 0.0), h, n, sk[0], IndMesh.Kind.RUBBLE, sk[1], a, p.id, 
				IndMesh.BROKEN, 0.9)
			lo.wall(_wall_lp(w, b, - ht, 0.0), _wall_lp(w, a, - ht, 0.0), h, - n, sk[0], IndMesh.Kind.RUBBLE, sk[1], a, p.id, 
				IndMesh.BROKEN, 0.75)
			var c0: = _wall_lp(w, a, ht, h)
			var c1: = _wall_lp(w, b, - ht, h)
			lo.level(Vector2(minf(c0.x, c1.x), minf(c0.z, c1.z)), Vector2(maxf(c0.x, c1.x), maxf(c0.z, c1.z)), h, sk[0], 
				IndMesh.Kind.RUBBLE, sk[1], Vector2.ZERO, p.id, IndMesh.BROKEN, 0.85)
			var run: = (_wall_lp(w, b, 0.0, 0.0) - _wall_lp(w, a, 0.0, 0.0)).normalized()
			lo.wall(_wall_lp(w, a, - ht, 0.0), _wall_lp(w, a, ht, 0.0), h, - run, sk[0], IndMesh.Kind.RUBBLE, sk[1], 0.0, 
				p.id, IndMesh.BROKEN, 0.7)
			lo.wall(_wall_lp(w, b, ht, 0.0), _wall_lp(w, b, - ht, 0.0), h, run, sk[0], IndMesh.Kind.RUBBLE, sk[1], 0.0, 
				p.id, IndMesh.BROKEN, 0.7)

		for _i in clampi(int(len * 2.2), 3, 12):
			var t: = r.randf_range(p.t0, p.t1)
			var off: = r.randf_range(0.35, 2.6) * (1.0 if r.randf() < 0.5 else -1.0)
			var s: = r.randf_range(0.25, 0.75) * (1.15 - absf(off) * 0.25)
			lo.heap(_wall_lp(w, t, off, 0.02), s, s * r.randf_range(0.35, 0.7), sk[0], IndMesh.Kind.RUBBLE, sk[1], p.id, 
				IndMesh.BROKEN, r)

		var pn: Array = _panels[w][p.panel]
		for end in 2:
			var at_col: = (end == 0 and p.t0 <= float(pn[0]) + 0.01) or (end == 1 and p.t1 >= float(pn[1]) - 0.01)
			if not at_col:
				continue
			var y: = 0.0
			var top: = eave - r.randf_range(0.0, 1.5)
			while y < top:
				var step: = r.randf_range(0.5, 1.6)
				var reach: = r.randf_range(0.12, 0.75) * (1.0 if y > 1.0 else 1.4)


				var over: = fposmod(reach, len / float(steps))
				if over < 0.004 or len / float(steps) - over < 0.004:
					reach += 0.009
				var a: = p.t0 if end == 0 else p.t1 - reach
				var b: = p.t0 + reach if end == 0 else p.t1
				_wall_faces(lo, hi, w, a, b, y, minf(y + step, top), p.id, 0.85, end == 1, end == 0, true, y > 0.01, 
					IndMesh.BROKEN)
				y += step
	if _clad_i == 1:

		var strips: = maxi(1, int(len / 1.1))
		for i in strips:
			if r.randf() < 0.35:
				continue
			var a: = p.t0 + len * (float(i) + r.randf_range(0.0, 0.25)) / float(strips)
			var b: = minf(a + r.randf_range(0.5, 1.0), p.t1)
			var drop: = r.randf_range(0.6, 2.6)
			var lean: = r.randf_range(-0.5, 0.9)
			var top0: = _wall_lp(w, a, 0.0, eave - 0.2)
			var top1: = _wall_lp(w, b, 0.0, eave - 0.2)
			var bot0: = _wall_lp(w, a + r.randf_range(-0.2, 0.2), lean, eave - 0.2 - drop)
			var bot1: = _wall_lp(w, b + r.randf_range(-0.2, 0.2), lean + r.randf_range(-0.2, 0.2), eave - 0.2 - drop * r.randf_range(0.7, 1.0))
			var nn: = (top1 - top0).cross(bot0 - top0).normalized()
			if nn.dot(n) < 0.0:
				nn = - nn
			for side: float in [1.0, -1.0]:
				hi.quad(top0, top1, bot1, bot0, nn * side, (top1 - top0).normalized(), Vector3.UP, sk[0], IndMesh.Kind.WALL, 
					Vector2(a / sk[1].x, 0.0), Vector2(b / sk[1].x, 0.0), Vector2(b / sk[1].x, drop / sk[1].y), 
					Vector2(a / sk[1].x, drop / sk[1].y), p.id, IndMesh.BROKEN, 0.8 if side > 0.0 else 0.55)

		if from_y < 0.1 and len > 1.2:



			var lie_y: = 0.0625 + 0.003 * float(p.id % 8)
			var c: = _wall_lp(w, (p.t0 + p.t1) * 0.5 + r.randf_range(-0.6, 0.6), r.randf_range(0.9, 2.2), lie_y)
			var hx: = r.randf_range(0.7, 1.3)
			var hz: = r.randf_range(0.5, 0.9)





			var rise: = 0.03 + 0.004 * float(p.id % 4)
			var z0: = c.z - hz
			var z1: = c.z + hz
			if p.id % 2 == 1:
				z0 = c.z + hz
				z1 = c.z - hz
			lo.slope(Vector3(c.x - hx, lie_y, z0), Vector3(c.x + hx, lie_y, z0), Vector3(c.x + hx, lie_y + rise, z1), 
				Vector3(c.x - hx, lie_y + rise, z1), sk[0], IndMesh.Kind.WALL, sk[1], 0.0, p.id, IndMesh.BROKEN, 0.7)



func _draw_gable_top(p: Piece, hi: IndMesh, shade: float) -> void :
	var sk: = _skin()
	var inner: = _tile("plaster") if _clad_i != 1 else sk
	var w: = p.wall
	var n: = outward(w)
	var ht: = _th * 0.5

	var steps: = maxi(1, int(ceil((p.t1 - p.t0) / 1.5)))
	for i in steps:
		var a: = lerpf(p.t0, p.t1, float(i) / float(steps))
		var b: = lerpf(p.t0, p.t1, float(i + 1) / float(steps))
		var ya: = _wall_top(w, a) - 0.02
		var yb: = _wall_top(w, b) - 0.02
		if maxf(ya, yb) <= eave + 0.02:
			continue
		for side: float in [1.0, -1.0]:
			var t: Array = sk if side > 0.0 else inner
			var kind: = IndMesh.Kind.WALL if side > 0.0 else IndMesh.Kind.INNER
			var p0: = _wall_lp(w, a, ht * side, eave)
			var p1: = _wall_lp(w, b, ht * side, eave)
			var q1: = _wall_lp(w, b, ht * side, maxf(yb, eave))
			var q0: = _wall_lp(w, a, ht * side, maxf(ya, eave))
			var sz: Vector2 = t[1]
			hi.quad(p0, p1, q1, q0, n * side, (p1 - p0).normalized() * side, Vector3.UP, t[0], kind, 
				Vector2(a / sz.x, - eave / sz.y), Vector2(b / sz.x, - eave / sz.y), Vector2(b / sz.x, - maxf(yb, eave) / sz.y), 
				Vector2(a / sz.x, - maxf(ya, eave) / sz.y), p.id, IndMesh.WHOLE, shade * (1.0 if side > 0.0 else 0.85))



func _draw_gates(lo: IndMesh, hi: IndMesh) -> void :
	for w in 4:
		for pn: Array in _panels[w]:
			var kind: = int(pn[2])
			if kind != Bay.GATE and kind != Bay.DOOR:
				continue
			var ids: Array = pn[3]
			var mid: = (float(pn[0]) + float(pn[1])) * 0.5
			var half: = (minf(GATE_W, float(pn[1]) - float(pn[0]) - 1.0) if kind == Bay.GATE else DOOR_W) * 0.5
			var height: = GATE_H if kind == Bay.GATE else DOOR_H
			var g: = _tile("gate_green") if _rng.randf() < 0.5 else _tile("gate_steel")
			if kind == Bay.DOOR:
				g = _tile("door_wood") if _clad_i == 0 and _rng.randf() < 0.5 else _tile("gate_green")
			for side in 2:

				if _rng.randf() < 0.3:
					continue
				var hinge_t: = mid - half if side == 0 else mid + half
				var swing: = _rng.randf_range(0.9, 1.0) * half * (0.55 if kind == Bay.DOOR else 1.0)
				var skew: = _rng.randf_range(-0.25, 0.25) * (1.0 if side == 0 else -1.0)
				var pid: = int(ids[side])
				for part in 2:
					var a: = 0.0 if part == 0 else CUT_H
					var b: = minf(height, CUT_H) if part == 0 else height
					if b - a < 0.01:
						continue
					var m: = lo if part == 0 else hi
					var p0: = _wall_lp(w, hinge_t, _th * 0.5, a)
					var p1: = _wall_lp(w, hinge_t + skew * swing, _th * 0.5 + swing, a)
					var fn: = (p1 - p0).cross(Vector3.UP).normalized()
					var v0: = 1.0 - a / height
					var v1: = 1.0 - b / height
					var up: = Vector3.UP * (b - a)
					for face: float in [1.0, -1.0]:
						m.quad(p0, p1, p1 + up, p0 + up, fn * face, (p1 - p0).normalized() * face, Vector3.UP, g[0], 
							IndMesh.Kind.PAINT, Vector2(0.02, v0), Vector2(0.48, v0), Vector2(0.48, v1), Vector2(0.02, v1), pid, 
							IndMesh.WHOLE, 0.95 if face > 0.0 else 0.75)


var _roof_main: = ""
var _roof_mend: = ""





func _roof_tile(p: Piece) -> Array:
	if _roof_main == "":
		var r: = RandomNumberGenerator.new()
		r.seed = plan.seed ^ 28673
		var tins: = ["tin_faded", "tin_faded", "tin_red", "tin_rust", "tin_rust", "tin_patch", "roof_felt", "roof_felt", "roof_felt2"]
		if roof == IndustrialTown.Roof.FLAT or not IndTiles.has("tin_faded"):
			tins = ["roof_felt", "roof_felt2" if IndTiles.has("roof_felt2") else "roof_felt"]
		_roof_main = String(tins[r.randi() % tins.size()])
		_roof_mend = String(tins[r.randi() % tins.size()])
	var dice: = absi(hash(Vector3i(plan.seed, p.nave * 31 + p.bay, 77))) % 100
	return _tile(_roof_mend if dice < 12 else _roof_main)


func _draw_roof_piece(p: Piece, hi: IndMesh) -> void :
	var rf: = _roof_tile(p)
	var sz: Vector2 = rf[1]
	var nw: = _nave_w()
	var v0: = COL * 0.5 + float(p.nave) * nw
	var v1: = v0 + nw
	var vm: = (v0 + v1) * 0.5

	var u0: = p.t0 - (COL * 0.5 + EAVE_OUT if p.bay == 0 else 0.0)
	var u1: = p.t1 + (COL * 0.5 + EAVE_OUT if p.bay == bays - 1 else 0.0)
	var out0: = COL * 0.5 + EAVE_OUT if p.nave == 0 else 0.0
	var out1: = COL * 0.5 + EAVE_OUT if p.nave == naves - 1 else 0.0
	var shade: = 0.93 + 0.1 * _rng.randf()
	var r: = RandomNumberGenerator.new()
	r.seed = hash(Vector3i(plan.seed, p.id, 131))
	match p.role:
		Role.LANTERN:
			_draw_lantern(p, hi, rf, vm, u0, u1, shade)
		_:
			match roof:
				IndustrialTown.Roof.GABLE, IndustrialTown.Roof.MONITOR:
					var lw: = _lantern_w() * 0.5 if roof == IndustrialTown.Roof.MONITOR else 0.0
					var va: = (v0 - out0) if p.slope == 0 else (vm + lw)
					var vb: = (vm - lw) if p.slope == 0 else (v1 + out1)
					var foot_v: = va if p.slope == 0 else vb
					var head_v: = vb if p.slope == 0 else va
					var fy: = _slope_y(foot_v, v0, v1)
					var hy: = _slope_y(head_v, v0, v1)
					var a: = lp(u0, foot_v, fy)
					var b: = lp(u1, foot_v, fy)
					var c: = lp(u1, head_v, hy)
					var d: = lp(u0, head_v, hy)
					hi.slope(a, b, c, d, rf[0], IndMesh.Kind.ROOF, sz, u0, p.id, IndMesh.WHOLE, shade)
					_roof_things(p, hi, a, b, c, d, r)

					if (p.slope == 0 and p.nave == 0) or (p.slope == 1 and p.nave == naves - 1):
						var fn: = - v_dir() if p.slope == 0 else v_dir()
						var e0: = a if p.slope == 0 else b
						var e1: = b if p.slope == 0 else a
						hi.wall(e0 - Vector3.UP * 0.22, e1 - Vector3.UP * 0.22, 0.22, fn, rf[0], IndMesh.Kind.ROOF, sz, u0, p.id, 
							IndMesh.WHOLE, shade * 0.7)
					_wreck_roof(p, hi, rf, a, b, c, d, r)
				IndustrialTown.Roof.SAWTOOTH:
					var a: = lp(p.t0, v0 - out0, eave)
					var b: = lp(p.t0, v1 + out1, eave)
					var c: = lp(p.t1, v1 + out1, eave + rise)
					var d: = lp(p.t1, v0 - out0, eave + rise)
					hi.slope(a, b, c, d, rf[0], IndMesh.Kind.ROOF, sz, v0, p.id, IndMesh.WHOLE, shade)

					var g: = _tile("window_tall")
					var g0: = lp(p.t1, v0 - out0, eave)
					var g1: = lp(p.t1, v1 + out1, eave)
					hi.wall(g1, g0, rise, u_dir(), g[0], IndMesh.Kind.GLASS, Vector2(3.2, rise), 0.0, p.id, IndMesh.WHOLE, 0.95)
					hi.wall(g0, g1, rise, - u_dir(), g[0], IndMesh.Kind.GLASS, Vector2(3.2, rise), 0.0, p.id, IndMesh.WHOLE, 0.7)

					var sk: = _skin()
					for side in 2:
						if (side == 0 and p.nave != 0) or (side == 1 and p.nave != naves - 1):
							continue
						var vv: = (v0 - out0 + 0.05) if side == 0 else (v1 + out1 - 0.05)
						var t0: = lp(p.t0, vv, eave)
						var t1: = lp(p.t1, vv, eave)
						var t2: = lp(p.t1, vv, eave + rise)
						var fn: = - v_dir() if side == 0 else v_dir()
						hi.tri(t0, t1, t2, fn, u_dir(), Vector3.UP, sk[0], IndMesh.Kind.WALL, 
							Vector2(p.t0 / sk[1].x, 0.0), Vector2(p.t1 / sk[1].x, 0.0), Vector2(p.t1 / sk[1].x, - rise / sk[1].y), p.id, 
							IndMesh.WHOLE, shade)
						hi.tri(t0, t1, t2, - fn, u_dir(), Vector3.UP, sk[0], IndMesh.Kind.INNER, 
							Vector2(p.t0 / sk[1].x, 0.0), Vector2(p.t1 / sk[1].x, 0.0), Vector2(p.t1 / sk[1].x, - rise / sk[1].y), p.id, 
							IndMesh.WHOLE, shade * 0.8)
					_wreck_roof(p, hi, rf, a, b, c, d, r)
				_:
					var y: = eave + 0.25
					var a: = lp(u0, v0 - out0, y)
					var b: = lp(u1, v0 - out0, y)
					var c: = lp(u1, v1 + out1, y)
					var d: = lp(u0, v1 + out1, y)
					hi.slope(a, b, c, d, rf[0], IndMesh.Kind.ROOF, sz, u0, p.id, IndMesh.WHOLE, shade)
					_roof_things(p, hi, a, b, c, d, r)

					if p.nave == 0:
						hi.wall(a - Vector3.UP * 0.3, b - Vector3.UP * 0.3, 0.3, - v_dir(), rf[0], IndMesh.Kind.ROOF, sz, u0, p.id, 
							IndMesh.WHOLE, shade * 0.7)
					if p.nave == naves - 1:
						hi.wall(c - Vector3.UP * 0.3, d - Vector3.UP * 0.3, 0.3, v_dir(), rf[0], IndMesh.Kind.ROOF, sz, u0, p.id, 
							IndMesh.WHOLE, shade * 0.7)
					if p.bay == 0:
						hi.wall(d - Vector3.UP * 0.3, a - Vector3.UP * 0.3, 0.3, - u_dir(), rf[0], IndMesh.Kind.ROOF, sz, v0, p.id, 
							IndMesh.WHOLE, shade * 0.7)
					if p.bay == bays - 1:
						hi.wall(b - Vector3.UP * 0.3, c - Vector3.UP * 0.3, 0.3, u_dir(), rf[0], IndMesh.Kind.ROOF, sz, v0, p.id, 
							IndMesh.WHOLE, shade * 0.7)
					_wreck_roof(p, hi, rf, a, b, c, d, r)




func _roof_things(p: Piece, hi: IndMesh, a: Vector3, b: Vector3, c: Vector3, d: Vector3, r: RandomNumberGenerator) -> void :
	var along: = b - a
	var up: = d - a
	if along.length() < 2.0 or up.length() < 2.0:
		return
	var n: = along.cross(up).normalized()
	if n.y < 0.0:
		n = - n
	var flat: = absf(up.normalized().y) < 0.02
	if not flat and r.randf() < 0.3:
		var g: = _tile("window_tall")
		var k0: = r.randf_range(0.18, 0.5)
		var k1: = k0 + 0.3
		var off: = n * 0.06
		hi.slope(a + along * k0 + up * 0.12 + off, a + along * k1 + up * 0.12 + off, a + along * k1 + up * 0.8 + off, 
			a + along * k0 + up * 0.8 + off, g[0], IndMesh.Kind.GLASS, Vector2(1.6, 2.4), 0.0, p.id, IndMesh.WHOLE, 0.85)
	if r.randf() < (0.45 if flat else 0.3):
		var steel: = _tile("steel_grey")
		var at: = a + along * r.randf_range(0.25, 0.75) + up * (r.randf_range(0.2, 0.8) if flat else 0.84)
		var w: = r.randf_range(0.9, 1.5)
		var dp: = r.randf_range(0.8, 1.1)
		var hh: = r.randf_range(0.7, 1.2)
		hi.box(Vector3(at.x - w * 0.5, at.y - 0.4, at.z - dp * 0.5), Vector3(at.x + w * 0.5, at.y + hh, at.z + dp * 0.5), steel[0], 
			IndMesh.Kind.STEEL, steel[1], 15, p.id, IndMesh.WHOLE, 0.8)
		hi.box(Vector3(at.x - w * 0.5 - 0.12, at.y + hh, at.z - dp * 0.5 - 0.12), Vector3(at.x + w * 0.5 + 0.12, at.y + hh + 0.1, 
			at.z + dp * 0.5 + 0.12), steel[0], IndMesh.Kind.STEEL, steel[1], 31, p.id, IndMesh.WHOLE, 0.9)



func _slope_y(v: float, v0: float, v1: float) -> float:
	var k: = absf((v - v0) / (v1 - v0) - 0.5) * 2.0
	return eave + rise * (1.0 - k) + 0.04



func _draw_lantern(p: Piece, hi: IndMesh, rf: Array, vm: float, u0: float, u1: float, shade: float) -> void :
	var lw: = _lantern_w() * 0.5
	var foot: = _slope_y(vm - lw, vm - _nave_w() * 0.5, vm + _nave_w() * 0.5) - 0.04
	var h: = 1.5
	var g: = _tile("window_tall")
	var sz: Vector2 = rf[1]
	for side: float in [-1.0, 1.0]:
		var v: = vm + lw * side
		var a: = lp(u0, v, foot)
		var b: = lp(u1, v, foot)
		var fn: = v_dir() * side
		if side > 0.0:
			hi.wall(b, a, h, fn, g[0], IndMesh.Kind.GLASS, Vector2(3.2, h), u0, p.id, IndMesh.WHOLE, 0.95)
			hi.wall(a, b, h, - fn, g[0], IndMesh.Kind.GLASS, Vector2(3.2, h), u0, p.id, IndMesh.WHOLE, 0.7)
		else:
			hi.wall(a, b, h, fn, g[0], IndMesh.Kind.GLASS, Vector2(3.2, h), u0, p.id, IndMesh.WHOLE, 0.95)
			hi.wall(b, a, h, - fn, g[0], IndMesh.Kind.GLASS, Vector2(3.2, h), u0, p.id, IndMesh.WHOLE, 0.7)

		var e0: = lp(u0, vm + (lw + 0.25) * side, foot + h - 0.04)
		var e1: = lp(u1, vm + (lw + 0.25) * side, foot + h - 0.04)
		var r1: = lp(u1, vm, foot + h + 0.35)
		var r0: = lp(u0, vm, foot + h + 0.35)
		hi.slope(e0, e1, r1, r0, rf[0], IndMesh.Kind.ROOF, sz, u0, p.id, IndMesh.WHOLE, shade)

		var steel: = _tile("steel_grey")
		hi.beam(lp(p.t0, v, foot), lp(p.t0, v, foot + h), 0.1, 0.1, steel[0], IndMesh.Kind.STEEL, steel[1], p.id, 
			IndMesh.BROKEN, 0.7)

	var sk: = _skin()
	for end in 2:
		if (end == 0 and p.bay != 0) or (end == 1 and p.bay != bays - 1):
			continue
		var u: = u0 if end == 0 else u1
		var fn: = - u_dir() if end == 0 else u_dir()
		var a: = lp(u, vm - lw, foot)
		var b: = lp(u, vm + lw, foot)
		if end == 0:
			hi.wall(a, b, h, fn, sk[0], IndMesh.Kind.WALL, sk[1], 0.0, p.id, IndMesh.WHOLE, shade)
		else:
			hi.wall(b, a, h, fn, sk[0], IndMesh.Kind.WALL, sk[1], 0.0, p.id, IndMesh.WHOLE, shade)



func _wreck_roof(p: Piece, hi: IndMesh, rf: Array, a: Vector3, b: Vector3, c: Vector3, d: Vector3, 
		r: RandomNumberGenerator) -> void :
	var sz: Vector2 = rf[1]
	var n: = (b - a).cross(d - a).normalized()
	if n.y < 0.0:
		n = - n
	var tan: = (b - a).normalized()
	var up: = (d - a).normalized()
	var corners: = [a, b, c, d]

	for e in 4:
		var e0: Vector3 = corners[e]
		var e1: Vector3 = corners[(e + 1) % 4]
		var inward: = ((a + b + c + d) * 0.25 - (e0 + e1) * 0.5)
		var depth: = inward.length()
		inward = inward / maxf(depth, 0.001)
		var teeth: = r.randi_range(2, 4)
		for i in teeth:
			if r.randf() < 0.3:
				continue


			var t0: = 0.25 + 0.5 * (float(i) + r.randf_range(0.0, 0.2)) / float(teeth)
			var t1: = 0.25 + 0.5 * (float(i) + r.randf_range(0.7, 1.0)) / float(teeth)
			var q0: = e0.lerp(e1, t0)
			var q1: = e0.lerp(e1, t1)
			var tip: = (q0 + q1) * 0.5 + inward * depth * r.randf_range(0.18, 0.5) - Vector3.UP * r.randf_range(0.0, 0.5)
			var uva: = Vector2((q0 - a).dot(tan), - (q0 - a).dot(up)) / sz
			var uvb: = Vector2((q1 - a).dot(tan), - (q1 - a).dot(up)) / sz
			var uvc: = Vector2((tip - a).dot(tan), - (tip - a).dot(up)) / sz
			hi.tri(q0, q1, tip, n, tan, up, rf[0], IndMesh.Kind.ROOF, uva, uvb, uvc, p.id, IndMesh.BROKEN, 
				r.randf_range(0.6, 0.9))

	if r.randf() < 0.7:
		var t: = r.randf_range(0.2, 0.6)
		var h0: = d.lerp(c, t)
		var h1: = d.lerp(c, t + 0.25)
		var drop: = Vector3.DOWN * r.randf_range(1.2, 2.6) - up * r.randf_range(0.2, 0.9)
		var fn: = (h1 - h0).cross(drop).normalized()
		for side: float in [1.0, -1.0]:
			hi.quad(h0, h1, h1 + drop, h0 + drop, fn * side, tan, Vector3.UP, rf[0], IndMesh.Kind.ROOF, 
				Vector2(0.0, 0.0), Vector2(1.5 / sz.x, 0.0), Vector2(1.5 / sz.x, 2.0 / sz.y), Vector2(0.0, 2.0 / sz.y), p.id, 
				IndMesh.BROKEN, 0.75 if side > 0.0 else 0.5)








static var keep_shadow: = UserArgs.args.has("--hallshadow")


func set_open(on: bool) -> void :
	if on == open:
		return
	open = on
	_apply_open()


func _apply_open() -> void :
	if glass != null and is_instance_valid(glass):
		glass.set_open(open)
	if _high == null or not is_instance_valid(_high):
		return
	if keep_shadow:
		_high.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if open\
		else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	else:
		_high.visible = not open



func contains(p: Vector3, pad: = 0.0) -> bool:
	return rect.grow(pad).has_point(Vector2(p.x, p.z))






func take_blast(at: Vector3, radius: float, power: float) -> PackedInt32Array:
	last_dirty = PackedInt32Array()
	last_opened = []
	last_glass = PackedInt32Array()
	var ids: = PackedInt32Array()
	if radius <= 0.0 or power <= 0.0:
		return ids



	var panes_gone: = PackedInt32Array()
	if _glass_whole > 0:
		var glass_reach: = radius * IndGlass.BLAST_K + IndGlass.BLAST_PAST
		if rect.grow(glass_reach).has_point(Vector2(at.x, at.z)) and at.y <= top_y() + glass_reach:
			for id in _windows:
				var wp_: Piece = pieces[id - 1]
				if not wp_.glazed:
					continue
				var q: = at.clamp(wp_.aabb.position, wp_.aabb.end)
				q.y = clampf(at.y, SILL_H, WIN_HEAD)
				if q.distance_to(at) < glass_reach and break_glass(id):
					panes_gone.append(id)
	if not rect.grow(radius + 1.5).has_point(Vector2(at.x, at.z)) or at.y > top_y() + radius:
		last_glass = panes_gone
		return ids
	for p in pieces:
		if not p.alive:
			continue
		var d: = (at.clamp(p.aabb.position, p.aabb.end) - at).length()
		if d >= radius:
			continue
		var dmg: = power * pow(1.0 - d / radius, 0.8) * (1.3 if d < DIRECT else 1.0)
		p.hp -= dmg / p.tough
		if p.hp <= 0.0:
			ids.append(p.id)
		else:
			_mark_hurt(p)
	var gone: = PackedInt32Array() if ids.is_empty() else kill(ids)

	for id in panes_gone:
		if pieces[id - 1].alive:
			last_glass.append(id)
	return gone




func _mark_hurt(p: Piece) -> void :
	var amount: = 1.0 - p.hp
	if p.pane and not p.glazed:
		amount = maxf(amount, IndGlass.BROKEN_MARK)
	IndTiles.hurt(row, p.id, amount)




func break_glass(pid: int) -> bool:
	if pid <= 0 or pid > pieces.size():
		return false
	var p: = pieces[pid - 1]
	if not p.glazed:
		return false
	p.glazed = false
	_glass_whole -= 1
	IndGlass.broken += 1
	if glass != null and is_instance_valid(glass):
		glass.drop(pid)
	if p.alive:
		_mark_hurt(p)
	return true



func glass_down_ids() -> PackedInt32Array:
	var out: = PackedInt32Array()
	for p in pieces:
		if p.pane and p.alive and not p.glazed:
			out.append(p.id)
	return out




func kill(ids: PackedInt32Array) -> PackedInt32Array:
	var gone: = PackedInt32Array()
	for id in ids:
		_kill_one(id, gone)
	_drop_unheld(gone)
	return gone


func _kill_one(id: int, gone: PackedInt32Array) -> void :
	if id <= 0 or id > pieces.size():
		return
	var p: = pieces[id - 1]
	if not p.alive:
		return
	p.alive = false
	p.hp = 0.0
	pieces_lost += 1
	gone.append(id)
	IndTiles.kill(row, id)
	if p.glazed:

		p.glazed = false
		_glass_whole -= 1
		if glass != null and is_instance_valid(glass):
			glass.drop(id)
	if not p.keeps_box:
		for bid in p.boxes:
			if bid < 0 or arena == null:
				continue
			var r: Rect2 = arena.remove_box(bid)
			if r.size.x > 0.0:
				last_dirty.append(bid)
				last_opened.append(r)
	if p.shape != null and is_instance_valid(p.shape):
		p.shape.queue_free()
	p.shape = null

	if p.bursts and not Net.puppet() and not quiet:
		var g = game()
		if g != null and is_instance_valid(g):
			g.call_deferred(&"on_explosion", p.aabb.get_center(), -1, Vector3.UP, 0.8, ExplosionFX.Kind.GRENADE)



func _drop_unheld(gone: PackedInt32Array) -> void :
	var again: = true
	while again:
		again = false
		for p in pieces:
			if not p.alive or p.held_by.is_empty():
				continue
			var lost: = 0
			for h in p.held_by:
				if not pieces[h - 1].alive:
					lost += 1

			var goes: = lost > 0 if p.role == Role.HEAD else lost * 2 > p.held_by.size()
			if goes:
				_kill_one(p.id, gone)
				again = true


func game():
	if arena == null:
		return null
	var g = arena.get_parent()
	return g if g != null and g.has_method("rebuild_terrain_near") else null





static var furnished: = not UserArgs.args.has("--nohallfit")

var quiet: = false

const AISLE: = 4.6
const WALL_WALK: = 1.7
const GAP: = 1.25





func _furnish(lo: IndMesh) -> void :
	var r: = RandomNumberGenerator.new()
	r.seed = plan.seed ^ 20983
	var names: Array = IndFit.laid(plan.kind)

	var ways: Array[Rect2] = []
	var nw: = _nave_w()
	for w in 4:
		for pn: Array in _panels[w]:
			var kind: = int(pn[2])
			if kind != Bay.DOOR and kind != Bay.GATE and kind != Bay.GATE_SHUT:
				continue
			var mid: = (float(pn[0]) + float(pn[1])) * 0.5
			var half: = (DOOR_W if kind == Bay.DOOR else GATE_W) * 0.5 + 0.8
			if w < 2:
				var nv: = 0 if w == 0 else naves - 1
				var vm: = COL * 0.5 + (float(nv) + 0.5) * nw
				ways.append(Rect2(mid - half, minf(vm, 0.0 if w == 0 else wid_v), half * 2.0, absf(vm - (0.0 if w == 0 else wid_v))))
			else:
				var reach: = minf(len_u * 0.5, 9.0)
				ways.append(Rect2(0.0 if w == 2 else len_u - reach, mid - half, reach, half * 2.0))
	var taken: Array[Rect2] = []
	var share: = [0.9, 0.95, 0.8, 0.85, 0.75][clampi(plan.kind, 0, 4)] as float
	for nv in naves:
		var v0: = COL * 0.5 + float(nv) * nw
		var vm: = v0 + nw * 0.5
		for side in 2:
			var b0: = (v0 + WALL_WALK) if side == 0 else (vm + AISLE * 0.5)
			var b1: = (vm - AISLE * 0.5) if side == 0 else (v0 + nw - WALL_WALK)
			if b1 - b0 < 1.1:
				continue
			for k in bays:
				var u0: = _cols_u[k] + 0.7
				var u1: = _cols_u[k + 1] - 0.7


				var rows: = clampi(int(floor((b1 - b0) / 3.5)), 1, 4)
				var u2: = (_cols_u[k + 2] - 0.7) if k + 2 < _cols_u.size() else u1
				for row in rows:
					if r.randf() > share:
						continue
					var c0: = lerpf(b0, b1, float(row) / float(rows))
					var c1: = lerpf(b0, b1, float(row + 1) / float(rows))
					_stand(lo, String(names[r.randi() % names.size()]), Rect2(u0, c0, u1 - u0, c1 - c0), ways, taken, r, 
						Rect2(u0, c0, u2 - u0, c1 - c0))




func _stand(lo: IndMesh, name: String, cell: Rect2, ways: Array[Rect2], taken: Array[Rect2], r: RandomNumberGenerator, 
		wide: = Rect2()) -> void :
	var state: = r.state
	var probe: = IndMesh.new()
	probe.dry = true
	var spec: = IndFit.make(name, probe, 0, r)

	var along: = spec.size.x <= cell.size.x and spec.size.z <= cell.size.y
	var across: = spec.size.z <= cell.size.x and spec.size.x <= cell.size.y
	if not along and not across and wide.size.x > cell.size.x:

		cell = wide
		along = spec.size.x <= cell.size.x and spec.size.z <= cell.size.y
	if not along and not across:
		return
	var turn: = not along or (across and r.randf() < 0.3)
	var su: = spec.size.z if turn else spec.size.x
	var sv: = spec.size.x if turn else spec.size.z
	var cu: = cell.position.x + su * 0.5 + r.randf() * maxf(cell.size.x - su, 0.0)
	var cv: = cell.position.y + sv * 0.5 + r.randf() * maxf(cell.size.y - sv, 0.0)
	var foot: = Rect2(cu - su * 0.5, cv - sv * 0.5, su, sv)
	for w in ways:
		if w.intersects(foot):
			return
	for t in taken:
		if t.grow(GAP).intersects(foot):
			return
	taken.append(foot)
	var p: = Piece.new()
	p.id = pieces.size() + 1
	p.role = Role.PROP
	p.wall = -2
	p.tough = spec.tough
	p.keeps_box = spec.keeps
	p.bursts = spec.bursts
	p.aabb = _uv_box(foot.position.x, foot.end.x, foot.position.y, foot.end.y, 0.0, spec.size.y)
	pieces.append(p)
	if not spec.loose:
		p.boxes.append(_box(p.aabb, {}))

	var x_axis: = u_dir() if not turn else v_dir()
	var basis: = Basis(x_axis, Vector3.UP, x_axis.cross(Vector3.UP))
	lo.set_xf(Transform3D(basis, lp(cu, cv, 0.058)))
	lo.shelter = true
	r.state = state
	IndFit.make(name, lo, p.id, r)
	lo.shelter = false
	lo.reset_xf()
	prop_count += 1


var prop_count: = 0



func down_ids() -> PackedInt32Array:
	var out: = PackedInt32Array()
	for p in pieces:
		if not p.alive:
			out.append(p.id)
	return out


func summary() -> String:
	return "%s %.0f x %.0f m, %d naves of %.0f, eaves %.1f, %s roof, %s: %d pieces, %d boxes, %d vertices" % [
		IndustrialTown.Kind.keys()[plan.kind].to_lower(), len_u, wid_v, naves, span, eave, 
		IndustrialTown.Roof.keys()[roof].to_lower(), IndustrialTown.Clad.keys()[clad].to_lower(), pieces.size(), 
		box_count, vertex_count]
