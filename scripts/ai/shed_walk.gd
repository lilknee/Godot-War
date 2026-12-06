class_name ShedWalk
extends RefCounted





















static var old: bool = UserArgs.args.has("--oldshedwalk")



const INSIDE: = 0.9



static func walked_into(b, at: Vector3) -> bool:
	if old or b == null or at == Vector3.INF:
		return false
	var h = b.get("hall")
	if h == null or not is_instance_valid(h):
		return false
	return h.contains(at, - INSIDE)
