class_name FrontLighter
extends RefCounted


































const DICE: = 29025

const BIG: = 1.0
const SMALL: = 0.5




static func dials_for(fd: Dictionary, gen: int) -> Dictionary:
	var d: Dictionary = (fd.get("nature", {}) as Dictionary).duplicate(true)
	if gen >= 4:
		var light: Dictionary = fd.get("lighter", {})
		for k in light:
			d[k] = light[k]
	return d




static func deal(nat: FrontNature) -> void :
	var d: = nat.dials
	var rr: Array = d.get("town_r", [64.0, 50.0])
	var small_share: = float(d.get("town_small", 0.45))
	var parks: Array = d.get("town_parks", [true, false])
	var two: Array = d.get("town_blocks", [0.5, 0.0])
	for t: Dictionary in nat.towns:
		if bool(t.get("city", false)):
			continue
		var i: = int(t.sector)
		var small: = nat.h01(DICE, i) < small_share
		var k: = 1 if small else 0
		t["size"] = SMALL if small else BIG
		t["radius"] = float(rr[k])
		t["park"] = bool(parks[k])
		t["blocks"] = 2 if nat.h01(DICE + 1, i) < float(two[k]) else 1
		t["block_reach"] = float(d.get("town_block_reach", 1.4))
		var fr: Array = d.get("town_frontage", [17.0, 23.0])
		t["frontage"] = Vector2(float(fr[0]), float(fr[1]))
		t["point_clear"] = float(d.get("town_point_clear", 10.0))
		t["orchards"] = float(d.get("town_orchards", 0.25))
		t["yard_trees"] = d.get("town_yard_trees", [0.45, 0.88])
		t["street_trees"] = float(d.get("town_street_trees", 0.15))
		t["edge_trees"] = float(d.get("town_edge", 0.45))





static func shape(v: VillagePlan, town: Dictionary) -> void :

	if v is CityPlan:
		(v as CityPlan).industrial = bool(town.get("industrial", false))

	if town.has("gen_axis"):
		v.gen_shape = true
		v.gen_axis = int(town.gen_axis)
		v.gen_lobes = town.get("gen_lobes", PackedFloat32Array())

		v.gen_gate = town.get("gen_gate", [])




		if town.has("gen_bearing") and bool(preload("res://scripts/world/map_gen_look.gd").linear()):
			var rel: = float(town.gen_bearing) - v.angle
			v.gen_axis = 0 if absf(cos(rel)) >= absf(sin(rel)) else 1
			var turned: = PackedFloat32Array()
			for l: float in v.gen_lobes:
				turned.append(l - v.angle)
			v.gen_lobes = turned
	if not town.has("size"):
		return
	v.lighter = town
	v.radius = float(town.radius)
	v.lanes = false
	v._front_park = bool(town.park)
	v.blocks_want = int(town.blocks)
	v.blocks_reach = float(town.block_reach)
	v.frontage = town.frontage
	v.blocks_point_clear = float(town.get("point_clear", 0.0))
	v.orchard_share = float(town.orchards)

	v.plots_max = int(town.get("houses", -1))
	v.church_want = bool(town.get("church", true))




static func yard_trees(v: VillagePlan, roll: float, old: Array) -> int:
	var th: Array = v.lighter.get("yard_trees", old) if not v.lighter.is_empty() else old
	return 0 if roll < float(th[0]) else (1 if roll < float(th[1]) else 2)



static func street_trees(v: VillagePlan, old: float) -> float:
	return float(v.lighter.get("street_trees", old)) if not v.lighter.is_empty() else old



static func edge_trees(v: VillagePlan) -> float:
	return float(v.lighter.get("edge_trees", 1.0)) if not v.lighter.is_empty() else 1.0
