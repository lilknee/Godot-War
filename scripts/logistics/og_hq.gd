class_name OgHq
extends RefCounted



















static var on: bool = not UserArgs.args.has("--nooghq")

static var raising: = false



static func begin() -> void :
	raising = on


static func end() -> void :
	raising = false
