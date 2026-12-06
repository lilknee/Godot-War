class_name HullKeepOut
extends RefCounted
















static var on: bool = not UserArgs.args.has("--oldhullkeepout")

const TENT_PAD: = 1.6



static func blocks(g) -> Array:
	var out: Array = []
	if not on or g == null:
		return out
	var sup = g.get("supply")
	if sup != null and is_instance_valid(sup):
		for f in sup.facilities:
			if is_instance_valid(f) and f.built and f.kind == Facility.Kind.MEDIC_TENT and not f.has_meta(&"keep_out_gone"):
				out.append({"veh_only": tent_rect(f)})
	return out




static func gone(g, f) -> void :
	if not on or g == null or not is_instance_valid(g) or f == null or f.kind != Facility.Kind.MEDIC_TENT or not f.built:
		return
	f.set_meta(&"keep_out_gone", true)
	if g.get("map") == null or g.get("trench") == null or g.get("arena") == null or not g.has_method("rebuild_terrain_near"):
		return
	g.rebuild_terrain_near(tent_rect(f), false)



static func tent_rect(f) -> Rect2:
	return (f.footprint_rect() as Rect2).grow(TENT_PAD)
