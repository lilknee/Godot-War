class_name EarlyAccess
extends RefCounted








































const FEATURE: = "earlyaccess"

const SUBTITLE: = "Isometric RTS, early access"


static var force: = false

static var _said: = false



static func build() -> bool:
	return force or OS.has_feature(FEATURE)



static func shown() -> bool:
	return build() or UserArgs.args.has("--earlyaccess")



static func foot() -> String:
	return "EARLY ACCESS · %s · © 2026 RBGames" % BuildStamp.label()






static func say(app: int) -> void :
	if _said:
		return
	_said = true
	print("[early access] menu: \"%s\" | \"%s\" | Steam app %d | no last day, no withdrawal list" % [
		SUBTITLE, foot(), app])
