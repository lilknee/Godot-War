class_name PanelDesert
extends RefCounted



















static var off: = UserArgs.args.has("--olddesertblocks")

const RENDER: = PanelLayout.Finish.DESERT_RENDER
const BLOCK: = PanelLayout.Finish.DESERT_BLOCK

const BLOCK_SHARE: = 0.3



static func dress_layout(L: PanelLayout, style_v: int) -> void :
	if off or style_v != MatchConfig.Style.DESERT:
		return
	var h: = absi(hash(L.seed ^ 54759)) % 1000
	L.finish = BLOCK if float(h) / 1000.0 < BLOCK_SHARE else RENDER
	L.glazed_share = 0.0



static func roof_things(blk) -> void :
	if off or int(blk.style) != MatchConfig.Style.DESERT:
		return
	var L: PanelLayout = blk.layout
	var rng: = RandomNumberGenerator.new()
	rng.seed = L.seed ^ 31308
	for s in L.sections.size():
		var parts: Array = L.hut_parts(s)
		var roof: Array = parts[parts.size() - 1]
		var u0: = float(roof[0]) + 0.6
		var u1: = float(roof[2]) - 0.6
		var v0: = float(roof[1]) + 0.6
		var v1: = float(roof[3]) - 0.6
		var y: = float(roof[5])
		if u1 <= u0 or v1 <= v0:
			continue
		var n: = rng.randi_range(1, 3)
		for k in n:
			var u: = lerpf(u0, u1, (float(k) + 0.5) / float(n)) + rng.randf_range(-0.2, 0.2)
			var v: = rng.randf_range(v0, v1)
			var at: = L.to_world(u, v, y)
			var kind: int = [RoofTerrace.Thing.TANK_BLACK, RoofTerrace.Thing.TANK_BLACK, 
				RoofTerrace.Thing.TANK_WHITE, RoofTerrace.Thing.TANK_BLUE][rng.randi() % 4]
			var sc: = rng.randf_range(0.85, 1.1)
			RoofTerrace.things.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(sc, sc, sc)), at), 
				kind, blk, s])
		if rng.randf() < 0.6:
			var at2: = L.to_world(rng.randf_range(u0, u1), v1 + 0.4, y)
			RoofTerrace.things.append([Transform3D(Basis(Vector3.UP, rng.randf() * TAU), at2 + Vector3(0, 0.9, 0)), 
				RoofTerrace.Thing.DISH, blk, s])
