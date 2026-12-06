class_name StartSquad
extends RefCounted
























const SQUAD_BOOK: = preload("res://scripts/core/squad_book.gd")









static var on: = not UserArgs.args.has("--oldstartsquad")

static var made_n: = 0
static var last_n: = 0

static var calls: = 0



static func made(game: Node) -> int:
	calls += 1
	last_n = 0
	if not on or game == null or not _skirmish(game) or _test_plain():
		return 0
	for sq in (game.squads as Array).duplicate():
		if not is_instance_valid(sq) or sq.formed or sq.medical or sq.has_meta(&"recon") or sq.has_meta(&"card"):
			continue
		if not game.human_team(int(sq.team)) or (sq.alive() as Array).is_empty():
			continue
		var n: = SQUAD_BOOK.make_whole(game, sq)
		last_n += 1
		if PlayLog.on:
			PlayLog.note("SQUAD", "the starting section made squad %d of %d men" % [n, (sq.alive() as Array).size()])
	made_n += last_n
	return last_n










static func _test_plain() -> bool:
	var asked: = false
	for a in UserArgs.args:
		if a == "--nettest-startsquad":
			return false
		if a.begins_with("--nettest"):
			asked = true
	return asked



static func _skirmish(game: Node) -> bool:
	var cfg = game.get("cfg")
	if cfg == null or int(cfg.mode) != MatchConfig.Mode.RTS or bool(cfg.spectator):
		return false
	if bool(game.get("_menu_backdrop")) or Net.puppet() or Hunt.on or Defend.on:
		return false
	for k in [&"campaign", &"hunt", &"survival", &"sandbox", &"operation", &"royale", &"trench_mode"]:
		if game.get(k) != null:
			return false
	return true
