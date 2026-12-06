class_name KickThump
extends RefCounted













static var on: bool = not UserArgs.args.has("--oldkicksound")

const ZOOM: = Vector2(14.0, 34.0)



static func zoom_db(game: Node) -> float:
	var gm: Game = game as Game
	if gm == null:
		return 0.0
	var z: float = clampf((ZOOM.y - gm._cam_zoom) / (ZOOM.y - ZOOM.x), 0.0, 1.0)
	return -60.0 if z <= 0.001 else 20.0 * log(z) / log(10.0)
