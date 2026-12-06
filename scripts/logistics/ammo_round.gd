class_name AmmoRound
extends RefCounted



















static var on: = not UserArgs.args.has("--oldboxround")

const REACH: = 14.0
const STEP: = 1.2

static var rounds: = 0
static var handed: = 0



static func begin(game: Node, box, who) -> void :
	if not on or Net.puppet() or game == null or box == null or who == null or not is_instance_valid(who)\
	or not is_instance_valid(box) or not game.is_inside_tree():
		return
	var br = who.get("brain")
	if br == null or br.get("gun_run") != null:
		return
	var sq = br.get("squad")
	if sq == null or not is_instance_valid(sq):
		return
	var at: Vector3 = box.global_position
	var list: Array = []
	for m in sq.alive():
		var b = m.body if m != null else null
		if b == null or not is_instance_valid(b) or b.dead or b.downed or b.carrier != null:
			continue

		if b.spare_mags >= b.cls.mags and b.grenades >= b.cls.grenades and b.kit_nades >= b.cls.kit_extra()\
		and ( not SoldierClass.kit_on or b.smokes >= b.smokes_issued):
			continue
		var d: float = b.global_position.distance_to(at)
		if d <= REACH:
			list.append([d, b])
	if list.is_empty():
		return
	list.sort_custom( func(a, c) -> bool: return float(a[0]) < float(c[0]))
	rounds += 1
	var k: = 0
	for e in list:
		k += 1
		game.get_tree().create_timer(STEP * float(k), false).timeout.connect(_hand.bind(game, box, e[1]))



static func _hand(game: Node, box, s) -> void :
	if not on or box == null or not is_instance_valid(box) or s == null or not is_instance_valid(s):
		return
	if not box.on_ground() or box.spent() or s.dead or s.downed or s.carrier != null:
		return

	if bool(s.get("crate_drill")):
		return
	if s.global_position.distance_to(box.global_position) > REACH + 6.0:
		return
	if not box.draw_from(s):
		return
	handed += 1
	if game != null and is_instance_valid(game) and game.has_method("on_sound"):
		game.on_sound(s, s.global_position, Game.Sfx.RESUPPLY, false)
	var br = s.get("brain")
	if br != null and br.has_method("box_handed"):
		br.box_handed(box)
