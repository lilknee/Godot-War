extends RefCounted



















static var on: bool = not UserArgs.args.has("--oldhescocover")

const BLIND_CONF: = 0.12



static func tall(game: Node, cp: CoverPoint) -> bool:
	if not on or cp == null or cp.kind != CoverPoint.Kind.LOW or cp.source_box < 0 or HescoFob.live.is_empty():
		return false
	var arena = game.get("arena") if game != null else null
	if arena == null or cp.source_box >= arena.boxes.size():
		return false
	return bool((arena.boxes[cp.source_box] as Dictionary).get("hesco_tall", false))



static func blind_conf(game: Node, cp: CoverPoint, usual: float) -> float:
	return BLIND_CONF if tall(game, cp) else usual
