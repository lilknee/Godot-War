class_name OneRebuild
extends RefCounted



















static var on: bool = not UserArgs.args.has("--oldrebuildtwice")

static var owed: = false



static func defer(g: Game) -> bool:
	owed = false
	if not on or g.cfg == null or Royale.on or Hunt.on:
		return false
	if g.arena == null or g.arena.plan == null:
		return false
	var m: int = g.cfg.mode
	owed = m == MatchConfig.Mode.RTS or m == MatchConfig.Mode.CAMPAIGN\
	or m == MatchConfig.Mode.SURVIVAL
	return owed



static func settle(g: Node) -> void :
	if owed and g.has_method("rebuild_terrain"):
		owed = false
		await g.rebuild_terrain()
