class_name TankBridge
extends Bridge





































const KIND_LAID: = 2

const SCENE: = "res://Assets/Vehicles/lowpoly/leguan.scn"


const LENGTH: = 40.0


const HIT_MIN_T: = 1.5
const DMG_T: = 0.2
const HIT_CAP_T: = 0.5

const FALL_TIME: = 1.9



const APPROACH: = 4.0

const HALF_W: = 2.0


var team: = 0
var faction: = 0

var sec_hp: = PackedFloat32Array([1.0, 1.0])
var down: = false

var holders: Array[Node3D] = []
var _tb_body: StaticBody3D = null
var _fall_t: = -1.0




static var _geo: = {}








static func geo() -> Dictionary:
	if not _geo.is_empty():
		return _geo
	if not ResourceLoader.exists(SCENE):
		return {}
	var sc: = (load(SCENE) as PackedScene).instantiate() as Node3D
	var arm: = sc.get_node_or_null("Turret") as Node3D
	var hull: = sc.get_node_or_null("Hull") as MeshInstance3D
	if arm == null or hull == null:
		sc.free()
		return {}
	var near_mi: = arm.get_node_or_null("BridgeHigh/Mesh") as MeshInstance3D
	var far_mi: = arm.get_node_or_null("BridgeLow/Mesh") as MeshInstance3D
	if near_mi == null or far_mi == null:
		sc.free()
		return {}
	var n: = _half(near_mi.mesh, 1.0)
	var f: = _half(far_mi.mesh, -1.0)
	var ln: float = n.hi - n.lo
	var lf: float = f.hi - f.lo
	var length: = ln + lf



	var pn: = Vector3(0.0, - float(n.tip_bot), length * 0.5 - float(n.hi))
	var pf: = Vector3(0.0, pn.y + float(n.top) - float(f.top), - length * 0.5 - float(f.lo))
	var top: = pn.y + float(n.top)

	var profile: = PackedFloat32Array()
	var steps: = int(ceil(length / STEP)) + 1
	for k in steps:
		var z: = - length * 0.5 + float(k) * STEP
		var h: = -1.0
		h = maxf(h, _prof_at(n, z - pn.z) + pn.y)
		h = maxf(h, _prof_at(f, z - pf.z) + pf.y)
		profile.append(maxf(h, 0.0))

	var ramp: = 0.5
	for k in steps:
		if profile[k] >= top * 0.9:
			ramp = maxf(float(k) * STEP, 0.5)
			break
	_geo = {"rot_near": n.rot, "rot_far": f.rot, 
		"near": Transform3D(n.rot, pn), "far": Transform3D(f.rot, pf), 
		"length": length, "top": top, "profile": profile, "ramp": ramp, 
		"width": maxf(float(n.width), float(f.width)), 
		"near_mesh": near_mi.mesh, "far_mesh": far_mi.mesh, 
		"nose": - hull.get_aabb().position.z}
	sc.free()
	return _geo



const STEP: = 0.5






static func _half(mesh: Mesh, thin: float) -> Dictionary:
	var pts: = PackedVector3Array()
	for s in mesh.get_surface_count():
		pts.append_array(MeshRead.arrays(mesh, s)[Mesh.ARRAY_VERTEX])
	var lo: = 1000000000.0
	var hi: = -1000000000.0
	var wide: = 0.0
	for p in pts:
		lo = minf(lo, p.z)
		hi = maxf(hi, p.z)
		wide = maxf(wide, absf(p.x))

	var bins: = {}
	for p in pts:
		if absf(p.x) > wide - 0.25:
			continue
		var k: = int(floor((p.z - lo) / STEP))
		bins[k] = maxf(float(bins.get(k, -1000000000.0)), p.y)
	var sx: = 0.0
	var sy: = 0.0
	var sxx: = 0.0
	var sxy: = 0.0
	var m: = 0
	var nb: = int(ceil((hi - lo) / STEP))
	for k in bins:
		if k < int(nb * 0.2) or k > int(nb * 0.8):
			continue
		var z: = lo + (float(k) + 0.5) * STEP
		var y: float = bins[k]
		sx += z
		sy += y
		sxx += z * z
		sxy += z * y
		m += 1
	var slope: = 0.0
	if m > 3:
		slope = (float(m) * sxy - sx * sy) / maxf(float(m) * sxx - sx * sx, 1e-06)

	var rot: = Basis(Vector3.RIGHT, atan(slope))
	var lo2: = 1000000000.0
	var hi2: = -1000000000.0
	for i in pts.size():
		pts[i] = rot * pts[i]
		lo2 = minf(lo2, pts[i].z)
		hi2 = maxf(hi2, pts[i].z)
	var top_bins: = {}
	var bot_bins: = {}
	for p in pts:
		var k: = int(floor((p.z - lo2) / STEP))
		bot_bins[k] = minf(float(bot_bins.get(k, 1000000000.0)), p.y)
		if absf(p.x) <= wide - 0.25:
			top_bins[k] = maxf(float(top_bins.get(k, -1000000000.0)), p.y)
	var count: = int(ceil((hi2 - lo2) / STEP))
	var prof: = PackedFloat32Array()
	var top: = -1000000000.0
	for k in count:
		var y: float = top_bins.get(k, -1000000000.0)
		prof.append(y)
		if k > count / 5 and k < count * 4 / 5:
			top = maxf(top, y)
	var tip_k: = 0 if thin < 0.0 else count - 1
	var tip_bot: float = bot_bins.get(tip_k, 0.0)
	return {"rot": rot, "lo": lo2, "hi": hi2, "top": top, "tip_bot": tip_bot, 
		"width": wide * 2.0, "profile": prof}



static func _prof_at(h: Dictionary, z: float) -> float:
	var prof: PackedFloat32Array = h.profile
	var k: = int(floor((z - float(h.lo)) / STEP))
	if k < 0 or k >= prof.size():
		return -1000000000.0
	return prof[k]












static func place(g, at: Vector3, axis: Vector3, who: int, army: int, 
		meshes: Array = []) -> TankBridge:
	var arena = g.get("arena") if g != null else null
	if arena == null:
		return null
	var gm: = geo()
	var tb: = TankBridge.new()
	tb.name = "TankBridge%d" % arena.bridges.size()
	tb.team = who
	tb.faction = army
	tb.arena = arena
	tb.game = g
	tb.net = arena.water
	tb.kind = KIND_LAID
	var ax2: = Vector2(axis.x, axis.z)
	if ax2.length_squared() < 1e-06:
		ax2 = Vector2(1.0, 0.0)
	ax2 = ax2.normalized()
	tb.ax = Vector3(ax2.x, 0.0, ax2.y)
	tb.sd = Vector3(tb.ax.z, 0.0, - tb.ax.x)
	tb.origin = Vector3(at.x, 0.0, at.z)
	var length: float = gm.get("length", LENGTH)
	tb.deck_w = HALF_W * 2.0
	tb.deck_y = float(gm.get("top", 0.3))
	tb.ramp_len = float(gm.get("ramp", 2.0))
	tb.spans = 2
	tb.span_len = length * 0.5
	tb.half_len = length * 0.5 - tb.ramp_len
	tb.built = true
	arena.add_child(tb)

	tb.global_transform = Transform3D(Basis.looking_at(tb.ax, Vector3.UP), tb.origin)
	tb._hang(meshes, gm)
	tb._collide_deck()

	if tb.net != null:
		tb.net.note_span(Vector2(tb.origin.x, tb.origin.z), ax2, length * 0.5, HALF_W, true)
	arena.bridges.append(tb)

	var gb = arena.get("grass_blades")
	if gb != null and is_instance_valid(gb) and gb.has_method("keep_bridge"):
		gb.keep_bridge(tb)
	if g.has_method("rebuild_terrain_near"):
		g.rebuild_terrain_near(tb.ground_rect(), false)
	return tb




func _hang(meshes: Array, gm: Dictionary) -> void :
	holders.clear()
	for i in 2:
		var h: = Node3D.new()
		h.name = ["NearHalf", "FarHalf"][i]
		add_child(h)
		holders.append(h)
		var mi: MeshInstance3D = meshes[i] if i < meshes.size() else null
		if mi != null and is_instance_valid(mi):
			var keep: = mi.global_transform
			mi.get_parent().remove_child(mi)
			h.add_child(mi)


			h.transform = gm.get("near" if i == 0 else "far", Transform3D.IDENTITY)
			mi.global_transform = keep
		else:
			var made: = MeshInstance3D.new()
			made.name = "Mesh"
			made.mesh = gm.get("near_mesh" if i == 0 else "far_mesh")
			h.add_child(made)
			h.transform = gm.get("near" if i == 0 else "far", Transform3D.IDENTITY)
		for c in h.get_children():
			if c is GeometryInstance3D:
				(c as GeometryInstance3D).layers |= ExplosionFX.DECAL_LAYER



func ground_rect() -> Rect2:
	var r: = Rect2(Vector2(origin.x, origin.z), Vector2.ZERO)
	for s in [-1.0, 1.0]:
		var e: Vector3 = origin + ax * (s * (ramp_end() + APPROACH + 2.0))
		r = r.expand(Vector2(e.x, e.z))
	return r.grow(deck_w + 2.0)




func deck_end() -> float:
	return ramp_end() - ramp_len


func ramp_end() -> float:
	return span_len


func ride_y(p: Vector3) -> float:
	if not built or down:
		return 0.0
	var l: = local(p)
	if absf(l.y) > HALF_W + 0.3 or absf(l.x) > ramp_end():
		return 0.0


	var prof: PackedFloat32Array = geo().get("profile", PackedFloat32Array())
	if prof.is_empty():
		return deck_y
	var z: = - l.x
	var f: = (z + ramp_end()) / STEP
	var k: = clampi(int(floor(f)), 0, prof.size() - 1)
	var k1: = mini(k + 1, prof.size() - 1)
	return lerpf(prof[k], prof[k1], clampf(f - float(k), 0.0, 1.0))


func on_bridge(p: Vector3) -> bool:
	var l: = local(p)
	return absf(l.y) <= HALF_W + 0.6 and absf(l.x) <= ramp_end()


func over_gap(p: Vector3) -> bool:
	if not built or not down:
		return false
	var l: = local(p)
	return absf(l.y) <= HALF_W and absf(l.x) <= deck_end()





func lanes() -> Array:
	if not built or down:
		return []
	var r: = ramp_end() + APPROACH
	var out: Array = [{"a": origin - ax * r, "b": origin + ax * r, "hw": 2.25}]


	if Bridge.deck_sides_on:
		out.append_array(Bridge.side_bands(origin, ax, sd, deck_end(), 2.25, HALF_W))
	return out



func lorry_lane() -> Vector2:
	return Vector2(0.0, HALF_W) if built and not down else Vector2(0.0, -1.0)


func headroom() -> float:
	return deck_y - 1.2 - WaterNet.WATER_Y


func tally() -> Vector2i:
	return Vector2i(0 if down else 1, 1)


func whole_share() -> float:
	if down:
		return 0.0
	return (sec_hp[0] + sec_hp[1]) * 0.5







func take_blast(at: Vector3, radius: float, power: float) -> Rect2:
	if not built or down or radius <= 0.0 or power <= 0.0:
		return Rect2()
	var l: = local(at)
	if absf(l.y) > HALF_W + radius or absf(l.x) > ramp_end() + radius:
		return Rect2()

	var now: = float(SimClock.ms()) * 0.001
	if now - _last_t < HIT_GAP and at.distance_to(_last_at) < 0.5:
		return Rect2()
	_last_t = now
	_last_at = at
	var before: = state_pack()
	for s in 2:

		var x0: = - ramp_end() if s == 0 else 0.0
		var x1: = 0.0 if s == 0 else ramp_end()
		var dx: = maxf(maxf(x0 - l.x, l.x - x1), 0.0)
		var dz: = maxf(absf(l.y) - HALF_W, 0.0)
		var dy: = maxf(absf(at.y - (deck_y - 0.6)) - 0.6, 0.0)
		var d: = Vector3(dx, dy, dz).length()
		if d > radius:
			continue
		var f: = 1.0 - d / radius
		var got: = power * f * f
		if got < HIT_MIN_T:
			continue
		sec_hp[s] = _q(sec_hp[s] - minf((got - HIT_MIN_T + 0.3) * DMG_T, HIT_CAP_T))
	if sec_hp[0] <= 0.0 or sec_hp[1] <= 0.0:
		down = true
	var after: = state_pack()
	if after == before:
		return Rect2()
	if log_hits:
		print("[bridge] %s hit: power %.1f radius %.1f -> halves %.2f %.2f%s"
			%[name, power, radius, sec_hp[0], sec_hp[1], " DOWN" if down else ""])
	_changed(before, after, false)
	if Net.tells() and arena != null:
		NetWorks.note(game, [NetWorks.Ev.BRIDGE_HIT, arena.bridges.find(self), after, at])
	return ground_rect()


func state_pack() -> PackedByteArray:
	var out: = PackedByteArray([1 if down else 0])
	for v in sec_hp:
		out.append(int(round(clampf(v, 0.0, 1.0) * 255.0)))
	return out


func apply_state(pack: PackedByteArray, _at: = Vector3.INF, quiet: = false) -> void :
	if pack.size() != 3:
		push_warning("[bridge] a laid bridge's state of %d bytes" % pack.size())
		return
	var before: = state_pack()
	down = pack[0] != 0
	for s in 2:
		sec_hp[s] = float(pack[1 + s]) / 255.0
	if pack == before:
		return
	_changed(before, pack, quiet)





func _changed(before: PackedByteArray, after: PackedByteArray, quiet: bool) -> void :
	if before[0] == 0 and after[0] != 0:
		if _tb_body != null and is_instance_valid(_tb_body):
			_tb_body.queue_free()
		_tb_body = null
		if not Net.puppet():
			for s in [-0.25, 0.25]:
				_take_the_traffic(origin + ax * (float(s) * ramp_end() * 2.0), 
					span_len, deck_w)
		if quiet:
			_fall_t = FALL_TIME
			_pose_fallen(1.0)
		else:
			_fall_t = 0.0
			set_process(true)
			_fall_fx()


func _process(delta: float) -> void :
	if _fall_t < 0.0 or _fall_t >= FALL_TIME:
		set_process(false)
		return
	_fall_t = minf(_fall_t + delta, FALL_TIME)
	var k: = _fall_t / FALL_TIME
	_pose_fallen(k * k)




func _fall_fx() -> void :
	if game == null:
		return
	for s in [-0.3, 0.0, 0.3]:
		var p: Vector3 = origin + ax * (float(s) * ramp_end() * 2.0) + Vector3(0.0, deck_y, 0.0)
		if game.has_method("spawn_dust"):
			game.spawn_dust(p, sd, 6, 1.6, 1.4)
	if game.has_method("on_sound"):
		game.on_sound(null, origin, Game.Sfx.BLAST, false)




func _pose_fallen(k: float) -> void :
	var gm: = geo()
	if gm.is_empty():
		return
	var drop: = (WaterNet.WATER_Y - 0.6) * k
	for i in holders.size():
		var h: = holders[i]
		var laid: Transform3D = gm.get("near" if i == 0 else "far")

		var s: = 1.0 if i == 0 else -1.0
		var tip: = Vector3(0.0, 0.0, s * span_len)

		var ang: = asin(clampf( - drop / maxf(span_len, 1.0), -1.0, 1.0)) * - s
		var turn: = Transform3D(Basis(Vector3.RIGHT, ang), Vector3.ZERO)
		h.transform = Transform3D(Basis.IDENTITY, tip) * turn\
		* Transform3D(Basis.IDENTITY, - tip) * laid




func _collide_deck() -> void :
	_tb_body = StaticBody3D.new()
	_tb_body.name = "DeckBody"
	_tb_body.collision_layer = 1
	_tb_body.collision_mask = 0
	add_child(_tb_body)
	var slab: = (ramp_end() - ramp_len) * 2.0
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	bs.size = Vector3(HALF_W * 2.0, 0.3, slab)
	cs.shape = bs
	cs.position = Vector3(0.0, deck_y - 0.15, 0.0)
	_tb_body.add_child(cs)
	for s in [-1.0, 1.0]:
		var rs: = CollisionShape3D.new()
		var rb: = BoxShape3D.new()
		var run: = sqrt(ramp_len * ramp_len + deck_y * deck_y)
		rb.size = Vector3(HALF_W * 2.0, 0.12, run)
		rs.shape = rb
		var slope: = atan2(deck_y, ramp_len) * float(s)
		rs.transform = Transform3D(Basis(Vector3.RIGHT, slope), 
			Vector3(0.0, deck_y * 0.5 - 0.06, float(s) * (ramp_end() - ramp_len * 0.5)))
		_tb_body.add_child(rs)
