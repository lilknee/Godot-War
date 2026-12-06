extends RefCounted
































static var on: = not UserArgs.args.has("--noroofreach")

static var REACH: = _arg_f("--roofreach", 2.0)



const LOW_ROOF: = 5.0


const DECK_BELOW: = 0.45
const DECK_ABOVE: = 0.9


static func _arg_f(name: String, plain: float) -> float:
	for a in UserArgs.args:
		if String(a).begins_with(name + "="):
			return float(String(a).get_slice("=", 1))
	return plain




static func reach_k(s) -> float:
	if not on or s == null:
		return 1.0
	var p: Vector3 = s.global_position

	if Terraces.on and p.y > TerraceSet.STEP - 1.2 and s.get("on_hull") != true and s.get("carrier") == null:
		var tk: = Terraces.reach_of(p)
		if tk > 1.0:
			return tk
	if p.y < LOW_ROOF:
		return 1.0
	if s.get("on_hull") == true or s.get("carrier") != null:
		return 1.0
	return REACH if block_under(s.get("game"), p) != null else 1.0



static func block_under(game, p: Vector3):
	if game == null or p.y < LOW_ROOF:
		return null
	var b = BlockRoute.block_over(game, p)
	if b == null or b.building == null or b.building.fallen:
		return null
	var L: PanelLayout = b.layout
	var top: float = L.roof_y()
	if p.y < top - DECK_BELOW or p.y > top + DECK_ABOVE:
		return null
	var q: = L.to_local(p)
	var s: = clampi(int(floor(q.x / PanelLayout.SECTION_L)), 0, L.sections.size() - 1)
	if not b.roof_alive(s) or BlockView._in_hut(L, s, q):
		return null
	return b
