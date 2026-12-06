class_name BuildStamp
extends RefCounted














const STAMP: = "04 Dec 06:23"





const VERSION: = "0.1.212"






const BATCH: = ""





const REVOKE_URL: = ""




static func tag() -> String:
	if VERSION == "":
		return ""
	return VERSION if BATCH == "" else VERSION + "-" + BATCH




static func label() -> String:
	if STAMP == "":
		return "source build"
	return ("v%s  build %s" % [tag(), STAMP]) if VERSION != "" else ("build " + STAMP)
