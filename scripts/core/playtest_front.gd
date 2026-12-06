class_name PlaytestFront
extends RefCounted

























static var on: bool = ((OS.has_feature("tester") and not OS.has_feature("demo") and not OS.has_feature("earlyaccess"))
	or UserArgs.args.has("--playtestfront")) and not UserArgs.args.has("--noplaytestfront")



static func mode_locked(word: String) -> bool:
	var w: = word.strip_edges()
	return on and (w == Royale.WORD or w == Hunt.WORD or w == Defend.WORD)




static func map_locked(i: int, open: Array) -> bool:
	return on and not open.has(i)




static func clips_off() -> bool:
	return on
