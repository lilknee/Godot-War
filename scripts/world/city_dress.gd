class_name CityDress
extends RefCounted












const GARAGE: = Vector3(3.2, 2.5, 6.0)


const GARAGE_IN: = BlockGround.WALK_V + BlockGround.WALK_W * 0.5 + 0.9


static func build(arena: Arena, plan: CityPlan, map_seed: int) -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = map_seed ^ 49533
	var t0: = Time.get_ticks_usec()
	var cut: = CampaignBuild.timing
	var was: = BuildingGen.slice_ok
	BuildingGen.slice_ok = cut and CampaignBuild.slicing
	var raised: = 0
	var blocks: Array = []
	for s: CityPlan.Site in plan.sites:
		if not arena.building_fits(Vector3(s.rect.get_center().x, 0.0, s.rect.get_center().y), 
				s.rect.size, false):
			continue

		var reach: = s.rect.get_center().distance_to(plan.square_at) / maxf(plan.radius, 1.0)
		var wreck: = clampf(plan.war_level * (1.15 - 0.5 * reach) + rng.randf_range(-0.15, 0.15), 0.0, 1.0)

		if s.mall:
			wreck = minf(wreck, Mall.WING_WRECK)
		blocks.append( await arena.raise_block(s.rect, s.storeys, s.seed, s.yard_lo, wreck, s.mall))
		raised += 1
		if cut:
			await CampaignBuild.point(&"city_block")
	BuildingGen.slice_ok = was

	CommTower.dress_city(arena, blocks, map_seed)


	await BlockGround.lay_all(arena)

	Mall.dress_all(arena, plan)

	if arena.plan != null:
		for y in plan.yards:
			if y.size.x > 8.0 and y.size.y > 8.0:
				arena.plan.parks.append(y.grow(-2.0))
				arena.parks.append(y.grow(-2.0))

	var rows: = 0
	for y in plan.yards:
		if rng.randf() > 0.45 or y.size.x < 20.0 or y.size.y < 14.0:
			continue

		if _built_in(plan, y):
			continue
		rows += _garages(arena, y, rng)
		if cut:
			await CampaignBuild.point(&"city_garages")
	print("[city] %s: %d blocks raised, %d garage rows, in %.0f ms" % [plan.summary(), raised, rows, 
		(Time.get_ticks_usec() - t0) / 1000.0])




static func _built_in(plan: CityPlan, y: Rect2) -> bool:
	for r: Rect2 in plan.infill:
		if r.intersects(y):
			return true
	return false



static func _garages(arena: Arena, y: Rect2, rng: RandomNumberGenerator) -> int:
	var along_x: = y.size.x >= y.size.y
	var len: = y.size.x if along_x else y.size.y
	var n: = clampi(int(len * rng.randf_range(0.35, 0.6) / GARAGE.x), 3, 9)
	var run: = float(n) * GARAGE.x
	var start: = rng.randf_range(0.0, len - run)
	var far: = rng.randf() < 0.5
	var made: = 0
	for i in n:
		if rng.randf() < 0.12:
			continue
		var t: = start + (float(i) + 0.5) * GARAGE.x
		var c: = Vector3.ZERO
		var size: = Vector3.ZERO
		if along_x:
			var z: = (y.end.y - GARAGE.z * 0.5 - GARAGE_IN) if far else (y.position.y + GARAGE.z * 0.5 + GARAGE_IN)
			c = Vector3(y.position.x + t, 0.0, z)
			size = Vector3(GARAGE.x - 0.08, GARAGE.y * rng.randf_range(0.92, 1.0), GARAGE.z)
		else:
			var x: = (y.end.x - GARAGE.z * 0.5 - GARAGE_IN) if far else (y.position.x + GARAGE.z * 0.5 + GARAGE_IN)
			c = Vector3(x, 0.0, y.position.y + t)
			size = Vector3(GARAGE.z, GARAGE.y * rng.randf_range(0.92, 1.0), GARAGE.x - 0.08)

		if not arena.ground_free(Rect2(c.x - size.x * 0.5, c.z - size.z * 0.5, size.x, size.z), 0.3, false):
			continue
		if arena.add_box(c, size, arena.wall_material(), {}) >= 0:
			made += 1
	return 1 if made > 0 else 0
