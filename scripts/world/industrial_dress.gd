class_name IndustrialDress
extends RefCounted











static var off: = UserArgs.args.has("--noindustry")

static var bare_ground: = UserArgs.args.has("--noworksground")


const SETTLE_SHED: = 0.9
const DIRT_SHED: = 1.0

const LORRY_GAUGE: = 1.85
const LORRY_TYRE: = 0.36
const RUT: = 0.85
const LANE_PASSES: = 3

const DOOR_WAY: = 7.0
const GATE_WAY: = 12.0

static var raised_halls: = 0
static var skipped_halls: = 0


static func build(arena: Arena, plan: CityPlan, _map_seed: int) -> void :
	raised_halls = 0
	skipped_halls = 0
	if plan == null or plan.industries.is_empty() or off:
		return
	if not IndTiles.ready():
		print("[industry] the works' surfaces are not imported here (Assets/Industrial): no works raised")
		return
	var t0: = Time.get_ticks_usec()
	IndTiles.reset()
	var verts: = 0
	var boxes: = 0
	for L: IndustrialTown.Layout in plan.industries:
		for h in L.halls:

			if not arena.ground_free(h.rect, 0.2, true):
				skipped_halls += 1
				continue
			var hall: IndHall = arena.raise_hall(h)
			raised_halls += 1
			verts += hall.vertex_count
			boxes += hall.box_count
			if CampaignBuild.timing:
				await CampaignBuild.point(&"works_shed")

		var yard: = IndYard.new()
		arena.add_child(yard)
		yard.keep_off = plan.keep_off
		yard.raise(arena, L, arena.style, _map_seed)
		arena.ind_yards.append(yard)
		for st in L.stacks:
			arena.block_top = maxf(arena.block_top, st.h + 2.0)
		for kt in L.coolers:
			arena.block_top = maxf(arena.block_top, kt.h + 2.0)
		for sl in L.silos:
			arena.block_top = maxf(arena.block_top, sl.h + 9.0)
		verts += yard.vertex_count
		boxes += yard.box_count
		_door_paths(arena, L)
		_ground(arena, L, _map_seed)
		print("[industry] %s" % L.summary())
		print("[industry] the yard: %s" % yard.summary())
		if CampaignBuild.timing:
			await CampaignBuild.point(&"works_yard")
	print("[industry] %d sheds raised (%d skipped), %d boxes, %d vertices, in %.0f ms" % [raised_halls, skipped_halls, 
		boxes, verts, (Time.get_ticks_usec() - t0) / 1000.0])






static func _door_paths(arena: Arena, L: IndustrialTown.Layout) -> void :
	if arena.plan == null:
		return
	for hall: IndHall in arena.halls:
		if not is_instance_valid(hall) or not L.halls.has(hall.plan):
			continue
		for w in 4:
			var out: Vector3 = hall.outward(w)
			for pn: Array in hall._panels[w]:
				var kind: = int(pn[2])
				if kind != IndHall.Bay.DOOR and kind != IndHall.Bay.GATE and kind != IndHall.Bay.GATE_SHUT:
					continue
				var q2: = hall._wall_uv(w, (float(pn[0]) + float(pn[1])) * 0.5, 0.0)
				var at: = hall.wp(q2.x, q2.y, 0.0)
				var way_len: = DOOR_WAY if kind == IndHall.Bay.DOOR else GATE_WAY
				var rd: = TownPlan.Road.new(Vector2(at.x, at.z), Vector2(at.x + out.x * way_len, at.z + out.z * way_len), 
					2.4 if kind == IndHall.Bay.DOOR else IndHall.GATE_W + 0.8, false, -1, TownPlan.Road.Kind.PATH)
				rd.drawn = false
				arena.plan.roads.append(rd)







static func _ground(arena: Arena, L: IndustrialTown.Layout, map_seed: int) -> void :
	if bare_ground:
		return
	var r: = RandomNumberGenerator.new()
	r.seed = map_seed ^ 31260
	if arena.settle != null:
		var feet: Array = []
		for hall: IndHall in arena.halls:
			if not is_instance_valid(hall) or not L.halls.has(hall.plan):
				continue
			var hr: = hall.rect
			feet.append({"center": Vector3(hr.get_center().x, 0.0, hr.get_center().y), "size": Vector3(hr.size.x, 1.0, hr.size.y)})
		for b in L.bunds:
			feet.append({"center": Vector3(b.get_center().x, 0.0, b.get_center().y), "size": Vector3(b.size.x, 1.0, b.size.y)})
		for sl in L.silos:
			feet.append({"center": Vector3(sl.rect.get_center().x, 0.0, sl.rect.get_center().y), 
				"size": Vector3(sl.rect.size.x, 1.0, sl.rect.size.y)})
		arena.settle_ground(feet, SETTLE_SHED, DIRT_SHED)
	for hall: IndHall in arena.halls:
		if not is_instance_valid(hall) or not L.halls.has(hall.plan):
			continue
		for w in 4:
			var out: Vector3 = hall.outward(w)
			for pn: Array in hall._panels[w]:
				var kind: = int(pn[2])
				if kind != IndHall.Bay.DOOR and kind != IndHall.Bay.GATE and kind != IndHall.Bay.GATE_SHUT:
					continue
				var q2: = hall._wall_uv(w, (float(pn[0]) + float(pn[1])) * 0.5, 0.0)
				var at: = hall.wp(q2.x, q2.y, 0.0)
				if kind == IndHall.Bay.DOOR:
					if arena.settle != null:
						arena.settle.stamp_path(at, at + out * DOOR_WAY)
				else:

					for k in 2:
						var side: = Vector3( - out.z, 0.0, out.x) * r.randf_range(-0.7, 0.7)
						_rut(arena, Vector2(at.x, at.z) + Vector2(side.x, side.z), Vector2(at.x, at.z) + Vector2(out.x, out.z) * GATE_WAY
							+ Vector2(side.x, side.z) * r.randf_range(1.0, 3.0), 0.0, r)
	for ln: Array in L.lanes:
		var a: Vector2 = ln[0]
		var b2: Vector2 = ln[1]
		var w2: = float(ln[2])
		if bool(ln[3]):

			_rut(arena, a, b2, w2 * 0.3, r)
			continue
		for k in LANE_PASSES:
			_rut(arena, a, b2, (float(k) - float(LANE_PASSES - 1) * 0.5) * minf(w2 * 0.16, 1.7) + r.randf_range(-0.35, 0.35), r)




static func _rut(arena: Arena, a: Vector2, b: Vector2, off: float, r: RandomNumberGenerator) -> void :
	if arena.tracks == null:
		return
	var run: = b - a
	var len: = run.length()
	if len < 2.0:
		return
	var d: = run / len
	var side: = Vector2( - d.y, d.x)
	var ph: = r.randf() * TAU
	var wl: = r.randf_range(26.0, 44.0)
	var amp: = r.randf_range(0.25, 0.6)
	var step: = TrackField.STAMP_STEP * 2.0
	var strength: = RUT * r.randf_range(0.75, 1.0)
	var t: = 0.0
	while t <= len:
		var o: = off + amp * sin(TAU * t / wl + ph)
		var p: = a + d * t + side * o
		var slope: = amp * TAU / wl * cos(TAU * t / wl + ph)
		var f: = (d + side * slope).normalized()
		arena.tracks.lay(Vector3(p.x, 0.0, p.y), Vector3(f.x, 0.0, f.y), LORRY_GAUGE, LORRY_TYRE, strength)
		t += step




static func nav_blocks(arena: Arena) -> Array:
	var out: Array = []
	for hall: IndHall in arena.halls:
		if is_instance_valid(hall):
			out.append({"veh_only": hall.rect.grow(0.6)})
	return out




static func blast(arena: Arena, at: Vector3, radius: float, power: float, dirty: PackedInt32Array, opened: Array) -> void :
	var g: = arena.get_parent()
	for i in arena.halls.size():
		var hall: IndHall = arena.halls[i]
		if not is_instance_valid(hall):
			continue
		var gone: = hall.take_blast(at, radius, power)

		if not hall.last_glass.is_empty():
			NetGlass.tell(g, hall, hall.last_glass)
		if gone.is_empty():
			continue
		dirty.append_array(hall.last_dirty)
		opened.append_array(hall.last_opened)

		NetIndustry.tell_hall(g, i, gone)
	for y in arena.ind_yards.size():
		var yard: IndYard = arena.ind_yards[y]
		if not is_instance_valid(yard):
			continue
		var went: = yard.take_blast(at, radius, power)
		if went.is_empty():
			continue
		dirty.append_array(yard.last_dirty)
		opened.append_array(yard.last_opened)
		for w: Array in went:
			NetIndustry.tell_thing(g, y, int(w[0]), Vector3(float(w[1]), 0.0, float(w[2])))
