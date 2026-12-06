class_name TrenchGunner
extends RefCounted























static var on: bool = not UserArgs.args.has("--oldtrenchgunner")



static func swings(p: CoverPoint) -> bool:
	return on and p != null and p.position.y < -0.5
