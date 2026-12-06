class_name Parliament
extends Node3D






















































const BUILD_PATH: = "res://scripts/world/parl_build.gd"
const COURT_PATH: = "res://scripts/world/parl_court.gd"


static var enabled: = not UserArgs.args.has("--noparliament")






static var lit_inside: = not UserArgs.args.has("--oldparllight")
static var keep_shadow: = lit_inside

static var all: Array = []



const CUTS: = [2.3, 5.1, 7.8]
const Y2: = 5.6

const ROTUNDA_Z: = -15.0

const DIRECT: = 0.35



const WARN_S: = 1.8
static var warn_on: = not UserArgs.args.has("--noparlwarn")
const G: = 9.0

enum Role{
	WALL, BUTTRESS, PINNACLE, PARAPET, WINDOW, DOOR, IWALL, IPIER, FLOOR, ROOF, GABLE, DRUM, DRUM_CORNER, DOME, 
	LANTERN, SPIRE, TOWER, FURN, COURT_WALL, GATE, LEAF, STATUE, CHEEK, ARCADE, PILLAR, TURRET, 
}
enum Rule{ANY, ALL, HALF, ARCH, COUNT}
enum Fall{TOPPLE, DROP, BURST, NONE}


class Piece:
	var id: = 0
	var role: = 0

	var aabb: = AABB()
	var waabb: = AABB()
	var hp: = 1.0
	var tough: = 1.0
	var alive: = true

	var held_by: = PackedInt32Array()
	var rule: = Rule.ANY
	var need: = 1


	var needs: = PackedInt32Array()

	var boxes: = PackedInt32Array()
	var shapes: Array = []

	var fall: = Fall.DROP
	var out: = Vector2.ZERO
	var drop: = 0.0

	var part: = 0
	var storey: = 0
	var tier: = 0


	var inner: = false

	var keeps_box: = false

	var slots: Array = []

	var carries: = PackedInt32Array()

	var warned: = false

	var chunks: = 0


var arena: Node = null
var style: = 0
var seed_v: = 0

var face: = 0

var building = null
var towers: Array = []
var pieces: Array[Piece] = []

var row: = 0

var bands: Array = []
var part_meshes: Array = []


var lamp_plan: Array = []

var beams: Array = [null, null]
var _beam_mat: ShaderMaterial = null


var body: StaticBody3D = null


var glass: ParlGlass = null
var roof_body: StaticBody3D = null

var slots: Array = []

var cut: = 3
var _cut_until: = 0.0

var rect: = Rect2()
var site: = Rect2()

var last_dirty: = PackedInt32Array()
var last_opened: Array = []

var pieces_lost: = 0
var falls_made: = 0
var burns: = 0
var box_count: = 0
var vertex_count: = 0
var raise_ms: = 0.0

var route = null

var flights: Array = []


var _falls: Array = []

var _warns: Array = []


var _clouds: Array = []
var _rng: = RandomNumberGenerator.new()
var _build = null

var cars_parked: = 0



var rubble: Array = []
var cells_used: = 0
var rubble_verts: = 0
var _clock_until: = 0.0
const CHUNK_S: = 4.0




func raise(arena_v: Node, at: Vector3, face_v: int, style_v: int, seed_in: int) -> void :
	var t0: = Time.get_ticks_usec()
	arena = arena_v
	style = style_v
	seed_v = seed_in
	face = posmod(face_v, 4)
	name = "Parliament"
	_rng.seed = seed_in
	transform = Transform3D(Basis(Vector3.UP, float(face) * PI * 0.5), at)
	row = ParlTiles.take_row()
	body = StaticBody3D.new()
	body.name = "ParlBody"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	roof_body = StaticBody3D.new()
	roof_body.name = "ParlRoof"
	roof_body.collision_layer = Soldier.LAYER_ROOF
	roof_body.collision_mask = 0
	add_child(roof_body)
	if ParlGlass.parl_on:
		glass = ParlGlass.new()
		glass.setup_parl(self)



	var east_snow: = "res://Assets/Terrain/EastSnow/sand_albedo.png"
	var photo: bool = bool(preload("res://scripts/world/real_east.gd").on) and style_v == MatchConfig.Style.SNOW\
	and ResourceLoader.exists(east_snow) and not UserArgs.args.has("--noparlcourtsnow")
	var pm: = ParlTiles.material(style_v)
	pm.set_shader_parameter("court_photo", 1.0 if photo else 0.0)
	if photo:
		pm.set_shader_parameter("court_snow", load(east_snow))
	_build = load(BUILD_PATH).new(self)
	_build.make()
	if glass != null:
		if glass.finish_parl(row):
			add_child(glass)
		else:
			glass.free()
			glass = null
	var court = load(COURT_PATH).new(self)
	court.make()
	_court = court
	_link()
	_record()
	_floor_map(pm)

	cars_parked = court.park_cars()
	all.append(self)
	if lit_inside:
		_make_beams()
	raise_ms = (Time.get_ticks_usec() - t0) / 1000.0





func _floor_map(pm: ShaderMaterial) -> void :
	var cells: = PackedInt32Array()
	cells.resize(ParlTiles.FLOOR_W * ParlTiles.FLOOR_D)
	var gs: Dictionary = get_meta("grand_stair", {})
	var foot_z: float = float(gs.get("foot_z", 16.2))
	var top_z: float = float(gs.get("top_z", 5.0))
	var hw: float = float(gs.get("hw", 8.0))
	for z in ParlTiles.FLOOR_D:
		for x in ParlTiles.FLOOR_W:
			var q: = Vector2(ParlTiles.FLOOR_X0 + float(x) + 0.5, ParlTiles.FLOOR_Z0 + float(z) + 0.5)
			var v: = 0
			if q.y >= 0.0 and q.y <= top_z and absf(q.x) <= 12.0:
				v = ParlTiles.PODIUM
			elif q.y > top_z and q.y <= foot_z and absf(q.x) <= hw:
				v = ParlTiles.STAIR
			else:
				for b in floor_bays():
					if q.x >= b.aabb.position.x - 0.35 and q.x <= b.aabb.end.x + 0.35 and q.y >= b.aabb.position.z - 0.35\
					and q.y <= b.aabb.end.z + 0.35:
						v = b.id
						break
			cells[z * ParlTiles.FLOOR_W + x] = v
	ParlTiles.set_floor(row, cells)
	pm.set_shader_parameter("stair_ramp", Vector2(top_z, foot_z))
	pm.set_shader_parameter("cut_keeps_shadow", 1.0 if keep_shadow else 0.0)



func wp(p: Vector3) -> Vector3:
	return transform * p


func wdir(v: Vector3) -> Vector3:
	return transform.basis * v


func lp(p: Vector3) -> Vector3:
	return transform.affine_inverse() * p



func waabb(a: AABB) -> AABB:
	var lo: = wp(a.position)
	var hi: = wp(a.end)
	return AABB(lo.min(hi), (hi - lo).abs())



func piece(role: int, a: AABB, tough: float, fall_how: = Fall.DROP, out: = Vector2.ZERO) -> Piece:
	var p: = Piece.new()
	p.id = pieces.size() + 1
	p.role = role
	p.aabb = a
	p.waabb = waabb(a)
	p.tough = tough
	p.fall = fall_how
	p.out = out
	p.drop = maxf(a.position.y, 0.0) + a.size.y * 0.15
	pieces.append(p)
	return p



func needs(p: Piece, by: Array) -> void :
	for h in by:
		var hid: = int(h.id) if h is Piece else int(h)
		if hid > 0 and hid != p.id and not p.needs.has(hid):
			p.needs.append(hid)


func held(p: Piece, by: Array, rule: = Rule.ANY, need: = 1) -> void :
	for h in by:
		var hid: = int(h.id) if h is Piece else int(h)
		if hid > 0 and hid != p.id:
			p.held_by.append(hid)
	p.rule = rule
	p.need = need



static func hinge_of(p: Piece) -> Vector4:
	var c: = p.aabb.get_center()
	return Vector4(c.x, p.aabb.position.y, c.z, p.aabb.size.y)




func ground_box(p: Piece, a: AABB, opts: = {}) -> int:
	if arena == null:
		return -1
	var w: = waabb(a)
	var o: = {"dress": false, "fixed": true}
	o.merge(opts, true)

	for k: String in ["dry", "window"]:
		if o.has(k) and o[k] is Vector3 and (o[k] as Vector3) != Vector3.UP:
			o[k] = wdir(o[k])
	var c: = w.get_center()
	var id: int = arena.add_box(Vector3(c.x, w.position.y, c.z), w.size, null, o)
	if id >= 0:
		box_count += 1
		if p != null:
			p.boxes.append(id)
	return id



func shape(p: Piece, a: AABB, in_body: StaticBody3D = null, basis: = Basis.IDENTITY) -> CollisionShape3D:
	var b: = in_body if in_body != null else body
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = a.size
	cs.shape = bs
	cs.transform = Transform3D(basis, a.get_center())
	b.add_child(cs)
	if p != null:
		p.shapes.append(cs)
	return cs



func _link() -> void :
	for p in pieces:
		for h in p.held_by:
			if h > 0 and h <= pieces.size():
				pieces[h - 1].carries.append(p.id)
		for h in p.needs:
			if h > 0 and h <= pieces.size() and not pieces[h - 1].carries.has(p.id):
				pieces[h - 1].carries.append(p.id)




func _record() -> void :
	if arena == null:
		return
	if building != null:
		arena.buildings.append(building)
		arena.frames.append(null)
	for t in towers:
		arena.buildings.append(t)
		arena.frames.append(null)
	arena.upper_slots.append_array(slots)
	var keep: = site
	arena._no_build.append(keep)
	if arena.way != null:
		arena.way.keep.append(keep)
	arena.block_top = maxf(arena.block_top, 52.0)






func take_blast(at: Vector3, radius: float, power: float) -> PackedInt32Array:
	last_dirty = PackedInt32Array()
	last_opened = []
	var ids: = PackedInt32Array()
	if radius <= 0.0 or power <= 0.0:
		return ids
	if not site.grow(radius + 2.0).has_point(Vector2(at.x, at.z)) or at.y > 60.0 + radius:
		return ids
	var q: = lp(at)

	var outside: = not _in_main(q)



	var charge_on: = -1
	if radius <= 2.0 and power >= 6.0:
		var best: = INF
		for p in pieces:
			if not p.alive or p.role != Role.WALL or p.tier != 0:
				continue
			var dd: = (at.clamp(p.waabb.position, p.waabb.end) - at).length() + 0.01 * at.distance_to(p.waabb.get_center())
			if dd < best and dd < radius:
				best = dd
				charge_on = p.id
	for p in pieces:
		if not p.alive:
			continue
		var d: = (at.clamp(p.waabb.position, p.waabb.end) - at).length()
		if d >= radius:
			continue
		var dmg: = power * pow(1.0 - d / radius, 0.8) * (1.3 if d < DIRECT else 1.0)
		if p.inner and outside:
			dmg *= 0.3
		if charge_on > 0:
			dmg = (p.tough + 1.0) if p.id == charge_on else dmg * 0.35
		p.hp -= dmg / p.tough
		if p.hp <= 0.0:
			ids.append(p.id)
		else:
			ParlTiles.hurt(row, p.id, 1.0 - p.hp)

			if p.hp <= 0.1 and p.chunks > 0:
				_show_rubble(p)
	_blast_glass(at, radius)
	if ids.is_empty():
		return ids
	var gone: = kill(ids, at)

	if Net.tells():
		load(NET_PARL).tell_pieces(self, at, power, ids, true)
	_burn(at, power, ids)
	return gone



func _in_main(q: Vector3) -> bool:
	return q.x > -47.0 and q.x < 47.0 and q.z > -29.0 and q.z < 4.0




func kill(ids: PackedInt32Array, from: = Vector3.INF, warn: = true) -> PackedInt32Array:
	var gone: = PackedInt32Array()
	var now: = ParlTiles.now()
	_throw_share = clampf(5.0 / float(maxi(ids.size(), 1)), 0.18, 1.0)
	for id in ids:
		_kill_one(id, gone, now, from, 0)
	_drop_unheld(gone, now, warn and warn_on)
	_hung_after(gone)
	_floors_gone(gone)
	if gone.size() >= 8:
		_cascade_dust(gone)

	if route != null:
		route.dirty = true
	for t in towers:
		var pcs: Array = t.get_meta("parl_pieces", [])
		if not t.fallen and not pcs.is_empty() and not pcs[0].alive:
			t.fallen = true
	return gone


func _kill_one(id: int, gone: PackedInt32Array, now: float, from: Vector3, wave: int) -> void :
	if id <= 0 or id > pieces.size():
		return
	var p: = pieces[id - 1]
	if not p.alive:
		return
	p.alive = false
	p.hp = 0.0
	pieces_lost += 1
	gone.append(id)
	if glass != null and p.role == Role.WINDOW:
		glass.drop(id)
	if not p.keeps_box:
		for bid in p.boxes:
			if bid < 0 or arena == null:
				continue
			var r: Rect2 = arena.remove_box(bid)
			if r.size.x > 0.0:
				last_dirty.append(bid)
				last_opened.append(r)
	for cs in p.shapes:
		if cs != null and is_instance_valid(cs):
			cs.queue_free()
	p.shapes.clear()
	for cp in p.slots:
		_drop_slot(cp)
	p.slots.clear()
	_fall(p, now + float(wave) * 0.16, from)



func _drop_slot(cp) -> void :
	if cp == null:
		return
	slots.erase(cp)
	if arena != null:
		(arena.upper_slots as Array).erase(cp)
	if building != null:
		(building.upper_slots as Array).erase(cp)




func _drop_unheld(gone: PackedInt32Array, now: float, warn: = false) -> void :
	var wave: = 1
	var asked: = gone.duplicate()
	while not asked.is_empty() and wave < 40:
		var next: = PackedInt32Array()
		var seen: = {}
		var hang: = PackedInt32Array()
		for gid in asked:
			for cid in pieces[gid - 1].carries:
				if seen.has(cid):
					continue
				seen[cid] = true
				var c: = pieces[cid - 1]
				if c.alive and not _stands(c):

					if warn and _big(c) and not c.warned:
						hang.append(cid)
						continue
					var before: = gone.size()
					_kill_one(cid, gone, now, Vector3.INF, wave)
					if gone.size() > before:
						next.append(cid)
		if not hang.is_empty():
			_condemn(hang, now)
		asked = next
		wave += 1



func _big(p: Piece) -> bool:
	match p.role:
		Role.WALL:
			return p.tier >= 1 or p.storey == 1
		Role.FLOOR, Role.ROOF, Role.GABLE, Role.ARCADE, Role.TOWER, Role.TURRET, Role.DRUM, Role.DRUM_CORNER, Role.DOME:
			return true
	return false



func _condemn(ids: PackedInt32Array, now: float) -> void :
	var c: = Vector3.ZERO
	for id in ids:
		var p: = pieces[id - 1]
		p.warned = true
		ParlTiles.hurt(row, id, 0.96)
		if p.chunks > 0:
			_show_rubble(p)

		ParlTiles.warn(row, id, now)
		c += p.aabb.get_center()
	c /= float(ids.size())
	_warns.append([now + WARN_S, ids, now])
	set_process(true)
	var g = game()
	if g != null and is_instance_valid(g) and g.has_method("on_sound"):
		g.on_sound(null, wp(c), Game.Sfx.IMPACT, true, 8.0)



func settle() -> void :
	while not _warns.is_empty():
		var w: Array = _warns.pop_front()
		kill(w[1], Vector3.INF, false)



func _stands(p: Piece) -> bool:
	for h in p.needs:
		if not pieces[h - 1].alive:
			return false
	var n: = p.held_by.size()
	if n == 0:
		return true
	var lost: = 0
	for h in p.held_by:
		if not pieces[h - 1].alive:
			lost += 1
	match p.rule:
		Rule.ANY:
			return lost == 0
		Rule.ALL:
			return lost < n
		Rule.HALF:
			return lost * 2 <= n
		Rule.COUNT:
			return lost < p.need
		Rule.ARCH:


			if pieces[p.held_by[0] - 1].alive:
				return true
			if n < 3:
				return false
			return pieces[p.held_by[1] - 1].alive and pieces[p.held_by[2] - 1].alive
	return true



static func fall_time(how: int, h: float, drop: float) -> float:
	if how == Fall.TOPPLE:
		var alpha: = 1.6 * G / maxf(h, 0.5)
		return sqrt(2.0 * 1.45 / alpha) + 0.35 + sqrt(2.0 * maxf(drop, 0.1) / G)
	return sqrt(2.0 * maxf(drop, 0.2) / G) + 0.18




func _fall(p: Piece, t0: float, from: Vector3) -> void :
	if from != Vector3.INF:
		_throw_out(p, from)


	var unrested: = _rests_on_gone(p)

	var hung: = _hung_gone(p)
	if p.fall == Fall.NONE or p.aabb.size.y < 0.05:
		if unrested or hung:
			ParlTiles.vanish(row, p.id)
		else:
			ParlTiles.kill(row, p.id)
		return
	var drop: = p.drop
	if unrested and p.aabb.position.y - drop > 1.5:
		drop = maxf(p.aabb.position.y - 0.35, drop)
	var dir: = p.out
	if from != Vector3.INF:
		var c: = wp(p.aabb.get_center())
		var push: = lp(c + (c - from).normalized()) - p.aabb.get_center()
		var flat: = Vector2(push.x, push.z)
		if flat.length() > 0.05:
			dir = flat.normalized() if dir == Vector2.ZERO or p.fall != Fall.TOPPLE else (flat.normalized() * 0.6 + dir * 0.4).normalized()
	if dir == Vector2.ZERO:
		var a: = _rng.randf() * TAU
		dir = Vector2(cos(a), sin(a))
	else:
		dir = dir.rotated(_rng.randf_range(-0.35, 0.35))
	var how: = p.fall
	if how == Fall.DROP and from != Vector3.INF and p.aabb.position.y < 0.5:
		how = Fall.BURST
	var angle: = atan2(dir.y, dir.x)
	ParlTiles.fall(row, p.id, t0, angle, how, drop)
	if p.chunks > 0:
		_show_rubble(p)
	var t_end: = fall_time(how, p.aabb.size.y, drop)
	_falls.append([p.id, t0, t0 + t_end, false, how, false, unrested or hung, angle, drop])

	if p.chunks > 0:
		_clock_until = maxf(_clock_until, t0 + t_end + CHUNK_S)
	falls_made += 1
	set_process(true)



static var hung_on: = not UserArgs.args.has("--oldparlhung")




func _show_rubble(p: Piece) -> void :
	for rm in rubble:
		if rm != null and is_instance_valid(rm) and not rm.visible and int(rm.get_meta("part", 0)) == (0 if p.part == 0 else 1):
			rm.visible = true







func _hung_gone(p: Piece) -> bool:
	if not hung_on or p.role != Role.ROOF:
		return false
	for h in p.held_by:
		if not pieces[h - 1].alive:
			return true
	return false




func _hung_after(gone: PackedInt32Array) -> void :
	if not hung_on:
		return
	for gid in gone:
		for cid in pieces[gid - 1].carries:
			var q: = pieces[cid - 1]
			if q.role != Role.ROOF or q.alive:
				continue
			var falling: = false
			for f: Array in _falls:
				if int(f[0]) == q.id:
					f[6] = true
					falling = true
			if not falling and ParlTiles.byte(row, q.id) == 255:
				ParlTiles.vanish(row, q.id)
				_drop_rafters(q)



func _drop_rafters(q: Piece) -> void :
	var deb: = _debris()
	if deb == null:
		return
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(seed_v, q.id, 19191))
	var a: = q.aabb
	var front: = q.out.y > 0.0
	var z_e: = a.end.z if front else a.position.z
	var z_r: = a.position.z if front else a.end.z
	for j in 6:
		var t: = rng.randf_range(0.05, 0.6)
		var at: = Vector3(rng.randf_range(a.position.x + 0.3, a.end.x - 0.3), lerpf(a.position.y + 0.25, a.end.y, t), 
			lerpf(z_e, z_r, t))
		var vel: = wdir(Vector3(rng.randf_range(-0.8, 0.8), rng.randf_range(-0.5, 0.6), rng.randf_range(-0.8, 0.8)))
		if not _throw(deb, BlockDebris.Shape.BOARD, wp(at), vel, BlockDebris._size_of(BlockDebris.Shape.BOARD, rng) * 1.6, 
				4, rng, 0.7):
			return


func _ready() -> void :
	set_process(false)



func _process(delta: float) -> void :
	if _falls.is_empty() and _warns.is_empty() and _clouds.is_empty() and ParlTiles.now() >= _clock_until:
		set_process(false)
		return
	ParlTiles.advance(delta)
	var now: = ParlTiles.now()
	if not _clouds.is_empty():
		_play_clouds(now)
	if not _warns.is_empty():
		var due: Array = []
		for w: Array in _warns:
			if now >= float(w[0]):
				due.append(w)
			elif now >= float(w[2]):
				w[2] = now + _rng.randf_range(0.2, 0.42)
				_warn_dust(w[1])
		for w: Array in due:



			if Net.puppet():
				if _all_down(w[1]):
					_warns.erase(w)
				continue
			_warns.erase(w)
			kill(w[1], Vector3.INF, false)
			if Net.tells():
				load(NET_PARL).tell_pieces(self, Vector3.INF, 0.0, w[1], false)
	ParlTiles.material(style).set_shader_parameter("fall_now", now)
	var keep: Array = []
	for f: Array in _falls:
		var p: = pieces[int(f[0]) - 1]
		var t0: float = f[1]
		var t_end: float = f[2]
		if not bool(f[3]) and now >= t0 + (t_end - t0) * 0.72:
			f[3] = true
			_dust(p, int(f[4]))
		if not bool(f[5]) and now >= t_end - 0.12:
			f[5] = true
			_throw_landing(p, int(f[4]), float(f[8]))
		if now >= t_end:
			if bool(f[6]):
				ParlTiles.vanish(row, p.id)
			else:
				ParlTiles.kill(row, p.id)
		else:
			keep.append(f)
	_falls = keep






static var smoke_on: = not UserArgs.args.has("--noparlsmoke")


func _burn(at: Vector3, power: float, ids: PackedInt32Array) -> void :
	if not smoke_on or ids.is_empty() or power < 1.5:
		return
	var g = game()
	if g == null or not is_instance_valid(g):
		return
	var fx: = BlockHitFX.of(g)
	if fx == null or fx.smoke == null or fx._again(at):
		return
	var roof: = false
	var wall: Piece = null
	for id in ids:
		var p: = pieces[id - 1]
		if p.role == Role.ROOF or p.role == Role.DOME or p.role == Role.GABLE:
			roof = true
		elif wall == null and (p.role == Role.WALL or p.role == Role.BUTTRESS or p.role == Role.WINDOW) and not p.inner:
			wall = p
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(roundi(at.x * 8.0), roundi(at.y * 8.0), roundi(at.z * 8.0))) ^ 39537
	var out: = Vector3.UP
	var seat: = at
	if not roof and wall != null:
		var o: = wdir(Vector3(wall.out.x, 0.0, wall.out.y)).normalized()

		out = o if o.dot(at - wall.waabb.get_center()) >= 0.0 else - o
		seat = at + Vector3.DOWN * 0.5

	var k: = clampf(power / 1.4, 0.5, 4.0)
	var smoulder: = 20.0 + 10.0 * k
	var fire: = 0.0
	var p_fire: = (0.35 + 0.12 * k) if roof else (0.08 + 0.12 * k)
	if rng.randf() < clampf(p_fire, 0.0, 0.85):
		fire = rng.randf_range(80.0, 120.0) + 20.0 * k
	fx.smoke.hit(g, at, out, seat, k, smoulder, fire, rng)
	burns += 1
	if fire > 0.0 and lit_inside:

		var fire_at: = at + Vector3.DOWN * 1.2
		if not roof:
			fire_at = at if _in_main(lp(at)) else seat - out * 1.6 + Vector3.DOWN * 0.4
		_fire_light(fire_at, fire, rng)





const FIRE_LIGHTS: = 3

var _fire_lights: Array = []


func _fire_light(at: Vector3, secs: float, rng: RandomNumberGenerator) -> void :
	var slot: Array = []
	if _fire_lights.size() < FIRE_LIGHTS:
		var nl: = OmniLight3D.new()
		nl.name = "ParlFire%d" % _fire_lights.size()
		nl.shadow_enabled = false
		nl.omni_range = 7.5
		nl.omni_attenuation = 1.4
		nl.light_color = Color(1.0, 0.52, 0.2)
		nl.light_specular = 0.2
		nl.light_energy = 0.0
		add_child(nl)
		slot = [nl, null]
	else:
		slot = _fire_lights.pop_front()
	_fire_lights.append(slot)
	var l: OmniLight3D = slot[0]
	var old = slot[1]
	if old != null and is_instance_valid(old) and (old as Tween).is_valid():
		(old as Tween).kill()
	l.global_position = at
	l.visible = true
	var fl: = create_tween().set_loops(maxi(int(secs / 0.9), 1))
	for i in 6:
		fl.tween_property(l, "light_energy", rng.randf_range(1.4, 3.0), rng.randf_range(0.08, 0.22))
	fl.finished.connect(_fire_out.bind(slot))
	slot[1] = fl



func _fire_out(slot: Array) -> void :
	var l: OmniLight3D = slot[0]
	if not is_instance_valid(l):
		return
	var tw: = create_tween()
	tw.tween_property(l, "light_energy", 0.0, 2.5)
	tw.tween_callback(l.hide)
	slot[1] = tw



func _warn_dust(ids: PackedInt32Array) -> void :
	var g = game()
	if g == null or not is_instance_valid(g) or not g.has_method("spawn_dust") or ids.is_empty():
		return
	for k in 2:
		var p: = pieces[ids[_rng.randi() % ids.size()] - 1]
		if not p.alive:
			continue
		var c: = p.aabb.get_center()
		var q: = Vector3(_rng.randf_range(p.aabb.position.x, p.aabb.end.x), c.y, _rng.randf_range(p.aabb.position.z, p.aabb.end.z))
		var out: = wdir(Vector3(p.out.x, 0.0, p.out.y))
		g.spawn_dust(wp(q), out + Vector3(0, -0.3, 0), 3, 1.6, 2.6)
		_trickle(p)












static var debris_on: = not UserArgs.args.has("--noparldebris")


const THROW_BUDGET: = 90
var _throw_frame: = -1
var _throw_left: = 0

var _throw_share: = 1.0

var _floor_bays: Array[Piece] = []
var _trickles: = 0



func _debris() -> BlockDebris:
	if not debris_on:
		return null
	var g = game()
	if g == null or not is_instance_valid(g):
		return null
	var fx: = BlockHitFX.of(g)
	return fx.debris if fx != null else null




func _finish(p: Piece) -> int:
	match p.role:
		Role.IWALL, Role.IPIER, Role.FLOOR, Role.FURN:
			return 6
		Role.ROOF, Role.GABLE:
			return 4
		Role.DOME, Role.LANTERN, Role.SPIRE:
			return 5
	return 2



func _plan(p: Piece, area: float) -> Array:
	match p.role:
		Role.WINDOW, Role.DOOR:
			return [[BlockDebris.Shape.FRAME, 3.0], [BlockDebris.Shape.BOARD, 2.0], [BlockDebris.Shape.GRAVEL, 4.0], 
				[BlockDebris.Shape.LUMP, 1.0]]
		Role.ROOF:
			return [[BlockDebris.Shape.BOARD, 4.0], [BlockDebris.Shape.PANEL, clampf(area * 0.2, 2.0, 5.0)], 
				[BlockDebris.Shape.GRAVEL, 5.0], [BlockDebris.Shape.STRIP, 1.0]]
		Role.FLOOR:
			return [[BlockDebris.Shape.SLAB, 2.0], [BlockDebris.Shape.BOARD, 4.0], [BlockDebris.Shape.LUMP, 4.0], 
				[BlockDebris.Shape.GRAVEL, 7.0]]
		Role.DOME, Role.LANTERN, Role.SPIRE:
			return [[BlockDebris.Shape.FRAME, 3.0], [BlockDebris.Shape.PANEL, 3.0], [BlockDebris.Shape.BOARD, 2.0], 
				[BlockDebris.Shape.GRAVEL, 3.0]]
		Role.FURN:
			return [[BlockDebris.Shape.BOARD, 4.0], [BlockDebris.Shape.FRAME, 1.0], [BlockDebris.Shape.GRAVEL, 2.0]]

	var strips: = clampf(area * 0.2, 0.0, 2.0) if p.role != Role.IWALL else 0.0
	return [[BlockDebris.Shape.LUMP, clampf(area * 1.1, 3.0, 11.0)], [BlockDebris.Shape.GRAVEL, clampf(area * 1.5, 4.0, 14.0)], 
		[BlockDebris.Shape.PANEL, clampf(area * 0.25, 1.0, 3.0)], [BlockDebris.Shape.STRIP, strips]]



func _throw(deb: BlockDebris, shape: int, at: Vector3, vel: Vector3, scale: float, finish: int, 
		rng: RandomNumberGenerator, spin_k: float) -> bool:
	var frame: = Engine.get_process_frames()
	if frame != _throw_frame:
		_throw_frame = frame
		_throw_left = THROW_BUDGET
	if _throw_left <= 0:
		return false
	_throw_left -= 1
	deb.throw(shape, at, vel, scale, finish, rng.randi() % 32, rng, spin_k)
	return true



static func _stone_scale(shape: int, rng: RandomNumberGenerator) -> float:
	var sc: = BlockDebris._size_of(shape, rng)
	if shape == BlockDebris.Shape.LUMP or shape == BlockDebris.Shape.PANEL:
		sc *= rng.randf_range(1.05, 1.45)
	return sc




func _throw_out(p: Piece, from: Vector3) -> void :
	var deb: = _debris()
	if deb == null:
		return
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(seed_v, p.id, 22273))
	var bx: = p.waabb
	var c: = bx.get_center()
	var away: = Vector3(c.x - from.x, 0.0, c.z - from.z)
	var n: = away.normalized() if away.length_squared() > 0.0025 else Vector3.ZERO
	if p.out != Vector2.ZERO:
		var o: = wdir(Vector3(p.out.x, 0.0, p.out.y)).normalized()
		n = o if n == Vector3.ZERO or o.dot(n) >= 0.0 else - o
	var flat: = p.role == Role.FLOOR or p.role == Role.ROOF or p.role == Role.DOME or p.role == Role.FURN
	var run: = n.cross(Vector3.UP).normalized() if n != Vector3.ZERO else Vector3.RIGHT
	var s: = bx.size
	var area: = maxf(s.x * s.y, maxf(s.y * s.z, s.x * s.z))
	var f: = _finish(p)
	for e: Array in _plan(p, area):
		var shape: int = e[0]
		var heavy: = shape == BlockDebris.Shape.PANEL or shape == BlockDebris.Shape.SLAB or shape == BlockDebris.Shape.LUMP
		for _j in int(round(float(e[1]) * _throw_share * rng.randf_range(0.75, 1.15))):
			var at: = Vector3(rng.randf_range(bx.position.x, bx.end.x), rng.randf_range(bx.position.y, bx.end.y), 
				rng.randf_range(bx.position.z, bx.end.z))
			var vel: = Vector3.ZERO
			if flat or n == Vector3.ZERO:
				vel = Vector3(rng.randf_range(-2.5, 2.5), rng.randf_range(0.5, 3.4), rng.randf_range(-2.5, 2.5)) + n * 1.5
			else:

				var side: = -1.0 if rng.randf() < 0.3 else 1.0
				at += n * side * 0.3
				var speed: = rng.randf_range(1.6, 4.5) if heavy else rng.randf_range(2.5, 8.5)
				vel = n * side * speed + run * rng.randf_range(-1.8, 1.8)\
				+ Vector3(0.0, rng.randf_range(0.2, 2.8 if heavy else 4.5), 0.0)
			if not _throw(deb, shape, at, vel, _stone_scale(shape, rng), f, rng, 1.0):
				return




func _throw_landing(p: Piece, how: int, drop: float) -> void :
	var a: = p.aabb
	var vol: = a.size.x * a.size.y * a.size.z
	if vol < 2.5 and p.role != Role.DOME and p.role != Role.LANTERN and p.role != Role.SPIRE:
		return
	var deb: = _debris()
	if deb == null:
		return
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(seed_v, p.id, 6813))
	var c: = a.get_center()
	var y: = maxf(a.position.y - drop, 0.0)
	var land: = Vector3(c.x, y, c.z)
	var reach: = Vector2(a.size.x, a.size.z) * 0.5
	if how == Fall.TOPPLE and p.out != Vector2.ZERO:

		land += Vector3(p.out.x, 0.0, p.out.y) * a.size.y * 0.5
		reach = Vector2(a.size.y * 0.5, a.size.z * 0.5) if absf(p.out.x) > absf(p.out.y) else Vector2(a.size.x * 0.5, a.size.y * 0.5)
	var k: = clampf(vol / 14.0, 0.35, 1.6)
	var f: = _finish(p)
	var plan: Array = [[BlockDebris.Shape.LUMP, 7.0], [BlockDebris.Shape.GRAVEL, 9.0], [BlockDebris.Shape.PANEL, 2.0], 
		[BlockDebris.Shape.STRIP, 1.5]]
	match p.role:
		Role.ROOF, Role.GABLE:
			plan = [[BlockDebris.Shape.BOARD, 4.0], [BlockDebris.Shape.PANEL, 4.0], [BlockDebris.Shape.GRAVEL, 6.0], 
				[BlockDebris.Shape.LUMP, 2.0]]
		Role.FLOOR:
			plan = [[BlockDebris.Shape.SLAB, 2.0], [BlockDebris.Shape.BOARD, 4.0], [BlockDebris.Shape.LUMP, 5.0], 
				[BlockDebris.Shape.GRAVEL, 8.0]]
		Role.DOME, Role.LANTERN, Role.SPIRE:
			plan = [[BlockDebris.Shape.FRAME, 4.0], [BlockDebris.Shape.PANEL, 3.0], [BlockDebris.Shape.BOARD, 2.0], 
				[BlockDebris.Shape.GRAVEL, 4.0]]
	for e: Array in plan:
		var shape: int = e[0]
		for _j in int(round(float(e[1]) * k * rng.randf_range(0.75, 1.15))):
			var q: = Vector3(land.x + rng.randf_range( - reach.x, reach.x), y + rng.randf_range(0.15, 1.1), 
				land.z + rng.randf_range( - reach.y, reach.y))
			var away: = Vector3(q.x - land.x, 0.0, q.z - land.z)
			if away.length_squared() < 0.01:
				away = Vector3(rng.randf_range(-1.0, 1.0), 0.0, rng.randf_range(-1.0, 1.0))
			var vel: = wdir(away.normalized()) * rng.randf_range(1.5, 6.0) + Vector3.UP * rng.randf_range(0.5, 3.5)
			if not _throw(deb, shape, wp(q), vel, _stone_scale(shape, rng) * rng.randf_range(0.9, 1.25), f, rng, 0.8):
				return



func _trickle(p: Piece) -> void :
	var deb: = _debris()
	if deb == null:
		return
	_trickles += 1
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(seed_v, p.id, _trickles))
	var a: = p.aabb
	var o: = Vector3(p.out.x, 0.0, p.out.y)
	var f: = _finish(p)
	for j in 4:
		var shape: = BlockDebris.Shape.LUMP if j == 0 else BlockDebris.Shape.GRAVEL
		var q: = Vector3(rng.randf_range(a.position.x, a.end.x), a.position.y + rng.randf_range(0.0, minf(a.size.y, 1.2)), 
			rng.randf_range(a.position.z, a.end.z)) + o * 0.55
		var vel: = wdir(o) * rng.randf_range(0.3, 1.4) + Vector3(rng.randf_range(-0.4, 0.4), rng.randf_range(-0.6, 0.4), 
			rng.randf_range(-0.4, 0.4))
		if not _throw(deb, shape, wp(q), vel, BlockDebris._size_of(shape, rng) * 0.7, f, rng, 0.6):
			return




func _floors_gone(gone: PackedInt32Array) -> void :
	var r: = Rect2()
	for id in gone:
		var p: = pieces[id - 1]
		if p.role != Role.FLOOR:
			continue
		var wr: = Rect2(p.waabb.position.x, p.waabb.position.z, p.waabb.size.x, p.waabb.size.z)
		r = wr if r.size.x <= 0.0 else r.merge(wr)

		_rest_index()
		for rid: int in _resting.get(id, []):
			if not pieces[rid - 1].alive:
				_unrest(pieces[rid - 1])
	if r.size.x <= 0.0:
		return
	var deb: = _debris()
	if deb != null:
		deb.fall_over(r.grow(0.2), transform.origin.y + Y2 - 0.1)





var _resting: = {}
var _rest_on: = {}
var _resting_made: = false


func _rest_index() -> void :
	if _resting_made:
		return
	_resting_made = true
	var bays: = floor_bays()
	for p in pieces:
		var foot: = _wreck_foot(p)
		if foot.size.x <= 0.0:
			continue
		for b in bays:
			if not Rect2(b.aabb.position.x, b.aabb.position.z, b.aabb.size.x, b.aabb.size.z).intersects(foot):
				continue
			if not _resting.has(b.id):
				_resting[b.id] = []
			_resting[b.id].append(p.id)
			if not _rest_on.has(p.id):
				_rest_on[p.id] = []
			_rest_on[p.id].append(b.id)



func _wreck_foot(p: Piece) -> Rect2:
	if p.role == Role.DOME:
		var at: = Vector2(p.out.x * 4.0, ROTUNDA_Z + p.out.y * 4.0)
		return Rect2(at - Vector2(2.4, 2.4), Vector2(4.8, 4.8))
	if p.storey == 1 and p.inner and (p.role == Role.IWALL or p.role == Role.FURN or p.role == Role.WALL):
		return Rect2(p.aabb.position.x, p.aabb.position.z, p.aabb.size.x, p.aabb.size.z).grow(0.5)
	return Rect2()



func _rests_on_gone(p: Piece) -> bool:
	_rest_index()
	for bid: int in _rest_on.get(p.id, []):
		if not pieces[bid - 1].alive:
			return true
	return false




func _unrest(q: Piece) -> void :
	for f: Array in _falls:
		if int(f[0]) != q.id:
			continue
		f[6] = true
		var drop: float = f[8]
		if q.aabb.position.y - drop > 1.5:
			drop = maxf(q.aabb.position.y - 0.35, drop)
			f[8] = drop
			ParlTiles.fall(row, q.id, float(f[1]), float(f[7]), int(f[4]), drop)
			f[2] = float(f[1]) + fall_time(int(f[4]), q.aabb.size.y, drop)
		return
	ParlTiles.vanish(row, q.id)





static func floor_under(p: Vector3, from_y: float) -> float:
	for v in all:
		if not is_instance_valid(v):
			continue
		var pl: Parliament = v
		if not pl.rect.has_point(Vector2(p.x, p.z)):
			continue
		var base: = pl.transform.origin.y
		if from_y - base >= Y2 - 0.05:
			var q: = pl.lp(p)
			for fp: Piece in pl.floor_bays():
				if fp.alive and q.x >= fp.aabb.position.x and q.x <= fp.aabb.end.x and q.z >= fp.aabb.position.z\
				and q.z <= fp.aabb.end.z:
					return base + Y2
		return base + 0.03
	return - INF



func floor_bays() -> Array[Piece]:
	if _floor_bays.is_empty():
		for p in pieces:
			if p.role == Role.FLOOR:
				_floor_bays.append(p)
	return _floor_bays



func _dust(p: Piece, how: int) -> void :
	var g = game()
	if g == null or not is_instance_valid(g):
		return
	var fx = g.get("_collapse_dust_fx")
	if fx == null:
		return
	var big: = p.aabb.size.x * p.aabb.size.y * p.aabb.size.z
	if big < 6.0 and p.role != Role.DOME and p.role != Role.SPIRE:
		return
	var c: = p.aabb.get_center()
	var land: = Vector3(c.x, 0.0, c.z)
	if how == Fall.TOPPLE:
		var a: = Vector2(p.out.x, p.out.y)
		land += Vector3(a.x, 0.0, a.y) * p.aabb.size.y * 0.5
	var at: = wp(land)
	var face_dir: = wdir(Vector3(p.out.x, 0.0, p.out.y))
	if face_dir.length() < 0.1:
		face_dir = Vector3.RIGHT
	var family: StringName = &"roof" if p.role == Role.ROOF or p.role == Role.DOME else &"breach"
	fx.play(family, at, clampf(big / 25.0, 0.6, 1.6), face_dir.normalized())

	if big > 18.0:
		_sound(g, "collapse", at, _rng.randf_range(1.05, 1.25), -7.0)



















const CLOUD_CELL: = 12.0
const CLOUD_MASS: = 30.0
const CLOUD_PIECE: = 60.0
const CLOUD_MAX: = 2.6
const CLOUDS: = 4
const EXHALE: = 6
const EXHALE_REACH: = 20.0
const SURGE: = 2
const SURGE_REACH: = 24.0
const SURGE_SHARE: = 0.75


const SURGE_MASS: = 240.0


const FOOT_HL: = 48.0
const FOOT_D: = 30.0
const FOOT_STAIR: = 8.0
static var old_dust: = UserArgs.args.has("--oldparldust")


func _cascade_dust(gone: PackedInt32Array) -> void :
	if old_dust:
		_cascade_dust_old(gone)
		return
	var g = game()
	if g == null or not is_instance_valid(g) or g.get("_collapse_dust_fx") == null:
		return
	var now: = ParlTiles.now()

	var due_of: = {}
	for f: Array in _falls:
		due_of[int(f[0])] = float(f[1]) + (float(f[2]) - float(f[1])) * 0.72

	var order: Array = []
	var c_all: = Vector2.ZERO
	var m_all: = 0.0
	var first: = INF
	for id in gone:
		var p: = pieces[id - 1]
		var sz: = p.aabb.size
		var m: = minf(sz.x * sz.y * sz.z, CLOUD_PIECE)
		if m < 0.05:
			continue
		var c: = p.aabb.get_center()
		var land: = Vector2(c.x, c.z)
		if p.fall == Fall.TOPPLE:
			land += p.out * sz.y * 0.5
		var due: float = float(due_of.get(id, now + 0.6))
		order.append([m, land, due])
		c_all += land * m
		m_all += m
		first = minf(first, due)
	if m_all <= 0.0:
		return
	c_all /= m_all
	order.sort_custom( func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]))


	var list: Array = []
	for o: Array in order:
		var m: float = o[0]
		var land: Vector2 = o[1]
		var into: Array = []
		for h: Array in list:
			if (Vector2(float(h[1]), float(h[2])) / float(h[0])).distance_to(land) <= CLOUD_CELL:
				into = h
				break
		if into.is_empty():
			list.append([m, land.x * m, land.y * m, float(o[2])])
		else:
			into[0] = float(into[0]) + m
			into[1] = float(into[1]) + land.x * m
			into[2] = float(into[2]) + land.y * m
			into[3] = minf(float(into[3]), float(o[2]))
	list.sort_custom( func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]))
	var biggest: = 0.0
	var made: = 0
	for e: Array in list:
		if made >= CLOUDS or float(e[0]) < CLOUD_MASS:
			break
		var size: = clampf(pow(float(e[0]) / 60.0, 0.33), 1.0, CLOUD_MAX)
		var at: = wp(Vector3(float(e[1]) / float(e[0]), 0.0, float(e[2]) / float(e[0])))
		_clouds.append([float(e[3]), 0, at, size, Vector3.RIGHT])
		if made == 0:
			_clouds.append([float(e[3]), 4, at, size, Vector3.RIGHT])
		biggest = maxf(biggest, size)
		made += 1
	var mid: = wp(Vector3(c_all.x, 0.0, c_all.y))
	if made == 0:

		biggest = clampf(float(gone.size()) / 14.0, 0.9, 2.2)
		_clouds.append([first, 0, mid, biggest, Vector3.RIGHT])
		_clouds.append([first, 4, mid, biggest, Vector3.RIGHT])


	var big: = m_all >= SURGE_MASS
	var near: Array = []
	for p in pieces:
		if not big:
			break
		if not p.alive or (p.role != Role.WINDOW and p.role != Role.DOOR) or p.out == Vector2.ZERO:
			continue
		var pc: = p.aabb.get_center()
		var d: = Vector2(pc.x, pc.z).distance_to(c_all)
		if d <= EXHALE_REACH:
			near.append([d, p])
	near.sort_custom( func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var used: Array[Vector2] = []
	for nk: Array in near:
		if used.size() >= EXHALE:
			break
		var p: Piece = nk[1]
		var pc: = p.aabb.get_center()
		var flat: = Vector2(pc.x, pc.z)
		var crowded: = false
		for u: Vector2 in used:
			if u.distance_to(flat) < 5.0:
				crowded = true
				break
		if crowded:
			continue
		used.append(flat)
		var o: = Vector3(p.out.x, 0.0, p.out.y)

		var lift: = pc.y - 1.3 if pc.y > 2.6 else 0.0
		_clouds.append([first - 0.2 + 0.05 * float(used.size()), 2, wp(Vector3(pc.x, lift, pc.z) + o * 0.7), 
			clampf(biggest * 0.5, 0.8, 1.3), wdir(o).normalized()])

	var fx_x: = c_all.x
	if absf(fx_x) < FOOT_STAIR + 3.0:
		fx_x = (FOOT_STAIR + 4.0) * (1.0 if fx_x >= 0.0 else -1.0)
	var faces: Array = [
		[absf(c_all.y), Vector3(fx_x, 0.0, 4.0)], 
		[absf(c_all.y + FOOT_D), Vector3(c_all.x, 0.0, - FOOT_D - 4.0)], 
		[absf(FOOT_HL - c_all.x), Vector3(FOOT_HL + 4.0, 0.0, c_all.y)], 
		[absf(c_all.x + FOOT_HL), Vector3( - FOOT_HL - 4.0, 0.0, c_all.y)], 
	]
	faces.sort_custom( func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var surged: = 0
	for fc: Array in faces:
		if not big or surged >= SURGE or float(fc[0]) > SURGE_REACH:
			break
		var fp: Vector3 = fc[1]
		_clouds.append([first + 0.35 + 0.2 * float(surged), 1, wp(fp), maxf(biggest * SURGE_SHARE, 1.0), Vector3.RIGHT])
		surged += 1

	_clouds.append([first, 3, mid, clampf(float(gone.size()) / 30.0, 0.25, 0.6), Vector3.RIGHT])
	_sound(g, "collapse", mid, _rng.randf_range(0.82, 0.95), clampf(float(gone.size()) / 10.0 - 1.0, -2.0, 4.0))
	print("[parliament] a cascade of %d pieces, %.0f of stone: %d clouds (x%.2f the biggest), %d breaths, %d surges" % [
		gone.size(), m_all, maxi(made, 1), biggest, used.size(), surged])
	set_process(true)




func _play_clouds(now: float) -> void :
	var g = game()
	var ok: bool = g != null and is_instance_valid(g)
	var fx = g.get("_collapse_dust_fx") if ok else null
	var keep: Array = []
	var asked: = 0
	var drew: = 0
	for c: Array in _clouds:
		if now < float(c[0]):
			keep.append(c)
			continue
		if not ok:
			continue
		var kind: = int(c[1])
		var at: Vector3 = c[2]
		var size: = float(c[3])
		if kind <= 1:
			if fx != null and is_instance_valid(fx):
				asked += 1
				if fx.play(&"building", at, size):
					drew += 1
		elif kind == 2:
			if fx != null and is_instance_valid(fx):
				var face: Vector3 = c[4]
				asked += 1
				if fx.play(&"breach", at, size, face):
					drew += 1
		elif kind == 3:
			if g.has_method("kick_camera"):
				g.kick_camera(at, size)
		else:
			var ex = g.get("_explosions")
			if ex != null and is_instance_valid(ex):
				ex.dust_cloud(at + Vector3(0.0, 0.6, 0.0), clampf(4.0 * size, 4.0, 9.0), false)
	_clouds = keep
	if drew < asked:
		print("[parliament] %d of %d dust takes drew (a take not yet warm draws nothing: `CollapseDustFX.warm_one`)" % [
			drew, asked])



func _cascade_dust_old(gone: PackedInt32Array) -> void :
	var g = game()
	if g == null or not is_instance_valid(g):
		return
	var fx = g.get("_collapse_dust_fx")
	if fx == null:
		return
	var c: = Vector3.ZERO
	var n: = 0
	for id in gone:
		c += pieces[id - 1].aabb.get_center()
		n += 1
	c /= float(maxi(n, 1))
	var at: = wp(Vector3(c.x, 0.0, c.z))
	var delay: = 1.1
	var tree: = get_tree()
	if tree == null:
		return

	var kick: = clampf(float(n) / 30.0, 0.25, 0.6)
	tree.create_timer(delay).timeout.connect( func() -> void :
		if is_instance_valid(fx):
			fx.play(&"building", at, clampf(float(n) / 14.0, 0.9, 2.2))
		if is_instance_valid(g) and g.has_method("kick_camera"):
			g.kick_camera(at, kick))

	_sound(g, "collapse", at, _rng.randf_range(0.82, 0.95), clampf(float(n) / 10.0 - 1.0, -2.0, 4.0))



func _sound(g, stem: String, at: Vector3, pitch: float, db: float) -> void :
	var au = g.get("audio")
	if au == null or not is_instance_valid(au):
		return
	var bank = au.get("_bank")
	if bank is Dictionary and (bank as Dictionary).has(stem):
		au.play(stem, at, pitch, db)
	elif bank is Dictionary and (bank as Dictionary).has("blast"):
		au.play("blast", at, pitch * 0.5, db - 3.0)


func game():
	if arena == null:
		return null
	var g = arena.get_parent()
	return g if g != null and g.has_method("rebuild_terrain_near") else null



static func blast(arena_v: Node, at: Vector3, radius: float, power: float, dirty: PackedInt32Array, opened: Array) -> void :
	for pl in all:
		if not is_instance_valid(pl) or pl.arena != arena_v:
			continue
		pl.take_blast(at, radius, power)
		dirty.append_array(pl.last_dirty)
		opened.append_array(pl.last_opened)






func lamp_rooms() -> Array:
	var out: Array = []
	if not lit_inside or cut >= 3:
		return out
	var st: = 0 if cut <= 1 else 1
	var base: = transform.origin.y
	var floor_y: = base + (0.02 if st == 0 else Y2)
	var ceil_h: = (Y2 - 0.45) if st == 0 else 7.4
	for e: Array in lamp_plan:
		if int(e[1]) != st:
			continue
		var r: Rect2 = e[0]
		var a: = wp(Vector3(r.position.x, 0.0, r.position.y))
		var b: = wp(Vector3(r.end.x, 0.0, r.end.y))
		out.append([Rect2(Vector2(minf(a.x, b.x), minf(a.z, b.z)), Vector2(absf(b.x - a.x), absf(b.z - a.z))), floor_y, 
			ceil_h, int(e[2]), e.size() > 3 and bool(e[3])])
	return out





func _make_beams() -> void :
	var sun: = _sun_way()
	if sun == Vector3.ZERO or sun.y > -0.08:
		return
	var L: = transform.basis.inverse() * sun
	var lxz: = Vector2(L.x, L.z)
	if lxz.length() < 0.01:
		return
	var sh: = load("res://shaders/parl_beam.gdshader") as Shader
	if sh == null:
		return
	_beam_mat = ShaderMaterial.new()
	_beam_mat.shader = sh
	_beam_mat.set_shader_parameter("piece_state", ParlTiles.state())
	_beam_mat.set_shader_parameter("parl_row", float(row))

	var walls: Array = []
	for p in pieces:
		if p.role in [Role.WALL, Role.IWALL, Role.IPIER, Role.BUTTRESS, Role.ARCADE, Role.PILLAR, Role.DRUM, 
				Role.DRUM_CORNER, Role.TURRET]:
			walls.append(p)
	for st in 2:
		var v: = PackedVector3Array()
		var uv: = PackedVector2Array()
		var cols: = PackedColorArray()
		var norms: = PackedVector3Array()
		var floor_y: = 0.02 if st == 0 else Y2
		for rn in _build.runs.values():
			if st >= int(rn.storeys) or (st == 0 and bool(rn.podium)):
				continue

			if - (lxz.x * rn.n.x + lxz.y * rn.n.y) < 0.18 * lxz.length():
				continue
			for i in int(rn.bays):
				var o: Dictionary = rn.ops[st][i] if i < (rn.ops[st] as Array).size() else {}
				if o.is_empty() or not bool(o.get("glass", false)):
					continue
				var tier = rn.tiers[2 * st][i] if (rn.tiers[2 * st] as Array).size() > i else null
				var pid: int = int(tier.id) if tier != null else 0
				var c: = float(o.c)
				var w: = float(o.w)
				var y0: = float(o.sill)
				var y1: = float(o.spring) + (float(o.get("apex", float(o.spring) + 0.8)) - float(o.spring)) * 0.55
				var corners: = [rn.pt(c - w * 0.5, - float(rn.t), y0), rn.pt(c + w * 0.5, - float(rn.t), y0), 
					rn.pt(c + w * 0.5, - float(rn.t), y1), rn.pt(c - w * 0.5, - float(rn.t), y1)]
				_beam(v, uv, cols, norms, corners, _beam_ends(corners, L, floor_y, walls), pid)
		if v.is_empty():
			continue
		var arr: = []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_TEX_UV] = uv
		arr[Mesh.ARRAY_COLOR] = cols
		arr[Mesh.ARRAY_NORMAL] = norms
		var mesh: = ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		mesh.surface_set_material(0, _beam_mat)
		var mi: = MeshInstance3D.new()
		mi.name = "ParlBeams%d" % st
		mi.mesh = mesh
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = false
		add_child(mi)
		beams[st] = mi




func _beam_ends(corners: Array, L: Vector3, floor_y: float, walls: Array) -> Array:
	var down: Array = []
	var box: = AABB(corners[0], Vector3.ZERO)
	for q: Vector3 in corners:
		var e: Vector3 = q + L * ((q.y - floor_y) / maxf( - L.y, 0.05))
		down.append(e)
		box = box.expand(q).expand(e)
	var near: Array = []
	for p in walls:
		if p.aabb.intersects(box):
			near.append(p)
	for i in 4:
		var q: Vector3 = corners[i]
		var t_end: = (q.y - floor_y) / maxf( - L.y, 0.05)
		for p in near:
			var t: = _ray_box(q, L, p.aabb)
			if t > 0.25 and t < t_end:
				t_end = t
		down[i] = q + L * t_end
	return down



static func _ray_box(o: Vector3, d: Vector3, b: AABB) -> float:
	var t0: = - INF
	var t1: = INF
	for ax in 3:
		var lo: float = b.position[ax]
		var hi: float = b.end[ax]
		if absf(d[ax]) < 1e-06:
			if o[ax] < lo or o[ax] > hi:
				return INF
			continue
		var ta: = (lo - o[ax]) / d[ax]
		var tb: = (hi - o[ax]) / d[ax]
		t0 = maxf(t0, minf(ta, tb))
		t1 = minf(t1, maxf(ta, tb))
	if t1 < maxf(t0, 0.0):
		return INF
	return t0




func _beam(v: PackedVector3Array, uv: PackedVector2Array, cols: PackedColorArray, norms: PackedVector3Array, 
		corners: Array, down: Array, pid: int) -> void :
	var col: = Color(float(pid % 256) / 255.0, float(pid / 256) / 255.0, 0.0, 1.0)
	for e in 4:
		var a: Vector3 = corners[e]
		var b: Vector3 = corners[(e + 1) % 4]
		var a2: Vector3 = down[e]
		var b2: Vector3 = down[(e + 1) % 4]

		var fn: = (b - a).cross(a2 - a)
		fn = fn.normalized() if fn.length_squared() > 1e-06 else Vector3.UP
		v.append_array(PackedVector3Array([a, b, b2, a, b2, a2]))
		uv.append_array(PackedVector2Array([Vector2(0, 0), Vector2(0, 1), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), 
			Vector2(1, 0)]))
		for _k in 6:
			cols.append(col)
			norms.append(fn)



func _sun_way() -> Vector3:
	var sun: DirectionalLight3D = null
	var g = game()
	if g != null and g.get("_sun") is DirectionalLight3D:
		sun = g.get("_sun")
	if sun == null and is_inside_tree():
		for n in get_tree().root.find_children("*", "DirectionalLight3D", true, false):
			if (n as DirectionalLight3D).shadow_enabled:
				sun = n as DirectionalLight3D
				break
	if sun == null:
		return Vector3.ZERO
	return - sun.global_transform.basis.z






func set_cut(k: int) -> void :
	if k == cut:
		return
	cut = k
	for i in bands.size():
		var mi: MeshInstance3D = bands[i]
		if mi == null or not is_instance_valid(mi):
			continue
		var shown: = int(mi.get_meta("band", i)) <= k
		if keep_shadow:
			mi.visible = true
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shown\
			else GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		else:
			mi.visible = shown

	for rm in rubble:
		if rm != null and is_instance_valid(rm) and bool(rm.get_meta("cut", false)):
			rm.set_instance_shader_parameter("parl_cut_y", CUTS[k] if k < CUTS.size() else 100000.0)

	for st in 2:
		var bm: MeshInstance3D = beams[st]
		if bm != null and is_instance_valid(bm):
			bm.visible = (k == 0 and st == 0) or (k == 2 and st == 1)
	if _beam_mat != null:
		_beam_mat.set_shader_parameter("cut_y", transform.origin.y + (CUTS[k] if k < CUTS.size() else 100000.0))
	if glass != null and is_instance_valid(glass):
		glass.set_cut(transform.origin.y + (CUTS[k] if k < CUTS.size() else 100000.0))



static var _frame: = 0
static func pump_all(g) -> bool:
	if all.is_empty() or g == null:
		return false
	_frame += 1
	if _frame % 12 != 0:
		return false
	var rv = g.get("roof_view")
	var watcher: int = rv.watcher if rv != null else -1
	for pl in all:
		if is_instance_valid(pl):
			pl.pump(watcher, g.soldiers)
	return true




func pump(team: int, men: Array) -> void :
	var on1: = false
	var on2: = false
	for m in men:
		if m == null or not is_instance_valid(m) or m.dead or (team >= 0 and m.team != team):
			continue
		var q: = lp(m.global_position)
		if not _in_main(q):
			continue
		if q.y > Y2 - 1.2:
			on2 = true
		else:
			on1 = true
	_men_in = on1 or on2
	var now: = SimClock.ms() / 1000.0
	var want: = 3
	if tabs_on and _tab_until > now and building != null:

		want = 0 if int(building.focus_floor) <= 1 else 2
	elif on1 and on2:

		want = 0 if building == null or int(building.focus_floor) <= 1 else 2
	elif on1:
		want = 0
	elif on2:
		want = 2
	if want < 3:
		_cut_until = now + 1.5
		set_cut(want)
	elif now >= _cut_until:
		set_cut(3)







func break_glass(pid: int) -> bool:
	if glass == null or pid <= 0 or pid > pieces.size():
		return false
	var p: = pieces[pid - 1]
	if not p.alive or ParlTiles.byte(row, pid) != 0:
		return false
	ParlTiles.hurt(row, pid, 1.0 / 240.0)
	glass.drop(pid)
	glass_broken += 1
	return true



var glass_broken: = 0





func _blast_glass(at: Vector3, radius: float) -> void :
	if glass == null:
		return
	var reach: = radius * IndGlass.BLAST_K + IndGlass.BLAST_PAST
	var puffs: = 0
	var g = game()

	var told: = PackedInt32Array()
	for pid in glass._piece_of:
		if pid <= 0 or pid > pieces.size() or not pieces[pid - 1].alive:
			continue
		var c: = glass.pane_at(pid)
		if c.distance_to(at) > reach:
			continue
		if ParlTiles.byte(row, pid) != 0:
			glass.drop(pid)
			told.append(pid)
			continue
		if break_glass(pid):
			told.append(pid)
			if puffs < 6 and g != null:
				puffs += 1
				IndGlass.burst(g, c, (c - at).normalized())
	if not told.is_empty() and Net.tells():
		load(NET_PARL).tell_glass(self, told)


















static var tabs_on: = not UserArgs.args.has("--oldparltabs")
const TAB_S: = 60.0
var _tab_until: = - INF
var _men_in: = false



static func of_building(b) -> Parliament:
	if b == null or not (b is Object) or not is_instance_valid(b) or not b.has_meta("parliament"):
		return null
	var p = b.get_meta("parliament")
	if p == null or not is_instance_valid(p):
		return null
	return p




static func pick_floor(b, k: int) -> bool:
	if not tabs_on:
		return false
	var p: = of_building(b)
	if p == null:
		return false
	var now: = SimClock.ms() / 1000.0
	if p._tab_until > now and int(b.focus_floor) == k and not p._men_in:
		p._tab_until = - INF
		return true
	b.focus_floor = clampi(k, 1, 2)
	p._tab_until = now + TAB_S
	p._cut_until = now + 1.5
	p.set_cut(0 if k <= 1 else 2)
	return true



static func shown_records() -> Array:
	var out: Array = []
	if not tabs_on:
		return out
	for p in all:
		if is_instance_valid(p) and p.cut < 3 and p.building != null:
			out.append(p.building)
	return out




static func focus_point(from: Vector3, dir: Vector3) -> Vector3:
	if not tabs_on or dir.y > -0.0001:
		return Vector3.INF
	for p in all:
		if not is_instance_valid(p) or p.cut != 2:
			continue
		var y: float = p.wp(Vector3(0.0, Y2, 0.0)).y
		var t: = (y - from.y) / dir.y
		if t <= 0.0:
			continue
		var q: = from + dir * t
		if ParlRoute.upper(p, Vector3(q.x, y + 0.05, q.z)):
			return Vector3(q.x, y, q.z)
	return Vector3.INF







static func tower_under_ray(from: Vector3, dir: Vector3):
	if not ParlRoute.front_on or all.is_empty() or dir.length_squared() < 1e-08:
		return null
	var best = null
	var best_d: = INF
	for p in all:
		if not is_instance_valid(p):
			continue
		var y0: float = p.global_position.y
		for t in p.towers:
			if t == null or t.fallen:
				continue
			var r: Rect2 = t.rect
			var box: = AABB(Vector3(r.position.x, y0, r.position.y), Vector3(r.size.x, float(t.upper_y) - y0 + 1.3, r.size.y))
			var hit = box.intersects_ray(from, dir)
			if hit == null:
				continue
			var d: = (hit as Vector3).distance_to(from)
			if d < best_d:
				best_d = d
				best = t
	return best





static func walked_into(b, at: Vector3) -> bool:
	if not tabs_on or at == Vector3.INF:
		return false
	var p: = of_building(b)
	if p == null:
		return false
	return p._in_main(p.lp(at)) or ParlRoute.upper(p, at)



static func at_upper(at: Vector3) -> bool:
	if not tabs_on or at == Vector3.INF:
		return false
	for p in all:
		if is_instance_valid(p) and ParlRoute.upper(p, at):
			return true
	return false



const NET_PARL: = "res://scripts/core/net_parl.gd"





var _court = null


func park_late() -> void :
	if cars_parked > 0 or _court == null:
		return
	cars_parked = _court.park_cars()



func _all_down(ids: PackedInt32Array) -> bool:
	for id in ids:
		if id > 0 and id <= pieces.size() and pieces[id - 1].alive:
			return false
	return true



func down_ids() -> PackedInt32Array:
	var out: = PackedInt32Array()
	for p in pieces:
		if not p.alive:
			out.append(p.id)
	return out


func summary() -> String:
	var by_role: = {}
	for p in pieces:
		by_role[p.role] = int(by_role.get(p.role, 0)) + 1
	var cut_up: = 0
	for p in pieces:
		if p.chunks > 0:
			cut_up += 1
	return "parliament: %d pieces (%d down), %d boxes, %d verts, %d places, %d cars, %d windows glazed (%d broken), %d pieces in %d chunks (%d verts), raised in %.0f ms %s" % [
		pieces.size(), pieces_lost, box_count, vertex_count, slots.size(), cars_parked, 
		glass.panes if glass != null else 0, glass_broken, cut_up, cells_used, rubble_verts, raise_ms, 
		str(get_meta("build_ms", {}))]
