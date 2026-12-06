class_name FaceFix
extends RefCounted































static var old: = UserArgs.args.has("--oldfaces")







static func aimed(right: Vector3, fwd: Vector3) -> Basis:
	if old:
		return Basis(right, right.cross(fwd).normalized(), fwd)
	return Basis(right, fwd.cross(right).normalized(), fwd)
