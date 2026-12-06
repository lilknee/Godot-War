class_name RifleSlung
extends RefCounted



















static var on: = not UserArgs.args.has("--oldslungfire")

const AT: = 0.25



static func weight(p: SoldierPose) -> float:
	if p == null:
		return 0.0
	var busy: = maxf(maxf(maxf(p.drag, p.medic), maxf(p.dig, p.ride_rope)), maxf(p.stretcher_w, p.barrow_w))
	busy = maxf(busy, maxf(maxf(p.crate_drill, p.mortar_load), maxf(p.mortar_kneel, p.mortar_sight)))
	busy = maxf(busy, maxf(maxf(p.binos, p.rope_hands), maxf(p.atgm_hands, p.trench_traverse)))
	busy = maxf(busy, p.drag_take_w * p.drag_arms)
	if p.aid_act == 1:
		busy = maxf(busy, p.aid_w)


	busy = maxf(busy, p.aid_take_w)
	return busy



static func on_back(p: SoldierPose) -> bool:
	return on and weight(p) > AT
