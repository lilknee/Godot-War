class_name FxPin
extends RefCounted




























static var old: = UserArgs.args.has("--oldfxlerp")




static func pin(n: Node) -> void :
	if not old and n != null:
		n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
