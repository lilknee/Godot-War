class_name ArtilleryArmour
extends RefCounted































static var on: = not UserArgs.args.has("--oldartilleryarmour")


const GRAD_TOUCH: = 100.0
const GRAD_FULL: = 1.6
const GRAD_ZERO: = 3.2


const MORTAR_TOUCH: = 30.0
const MORTAR_FULL: = 1.0
const MORTAR_ZERO: = 1.8







static func burst(game, at: Vector3, source: Node, touch: float, full: float, 
		zero: float, lethal: float, old: float, arrive: = Vector3.ZERO) -> void :
	if game == null:
		return
	var t: int = game._prof_begin() if Game.prof_statics and game is Game else 0
	var reach: = maxf(zero, lethal * 1.6)
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead:
			continue
		var d: float = v.hull_distance(at)
		if d > reach:
			continue
		var amount: = maxf(worth(d, touch, full, zero), 
			old * (1.0 - clampf((d - lethal * 0.55) / maxf(lethal * 1.05, 0.01), 0.0, 1.0)))
		if amount <= 0.0:
			continue

		v.hit_by = source
		v.hit_by_ms = SimClock.ms()
		v.take_blast(amount, at, false, arrive)
	if t > 0:
		game._prof_end(&"blast_armour", t)



static func worth(d: float, touch: float, full: float, zero: float) -> float:
	return touch * (1.0 - clampf((d - full) / maxf(zero - full, 0.01), 0.0, 1.0))
