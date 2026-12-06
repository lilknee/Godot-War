class_name FrontNew
extends RefCounted



















const SHIP: = true



static func live() -> bool:
	return decide(UserArgs.args, OS.has_feature("tester") or OS.has_feature("demo") or OS.has_feature("template"), SHIP)



static func decide(args, built: bool, ship: bool) -> bool:
	if args.has("--oldfrontlines"):
		return false
	if ship or args.has("--newfrontlines"):
		return true
	return not built
