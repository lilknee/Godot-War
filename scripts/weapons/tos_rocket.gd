class_name TosRocket
extends GradRocket






























const BLAST_SIZE: = 1.38





const EFFECT: = 0.5
const T_LETHAL: = AirBomb.LETHAL * 2.0 * EFFECT
const T_BLAST: = AirBomb.BLAST * 1.35 * EFFECT
const T_DAMAGE: = AirBomb.DAMAGE * 1.1 * EFFECT
const T_ARMOUR: = AirBomb.ARMOUR * 1.35 * EFFECT






const CARVE_SIZE: = 1.0

const SOUND_DB: = AirBomb.SOUND_DB + 1.5

const KICK: = 0.85 * EFFECT

const SIZE: = 1.6

const TRAIL_GIRTH_K: = 1.45


func _net_kind() -> int:
	return NetVehicles.P.TOS


func launch(g: Node, by: Node, in_team: int, from: Vector3, vel: Vector3) -> void :
	super.launch(g, by, in_team, from, vel)
	_trail_girth *= TRAIL_GIRTH_K


func _build_mesh() -> void :
	super._build_mesh()
	scale = Vector3.ONE * SIZE




func _burst(at: Vector3, normal: Vector3, on: Object = null) -> void :
	if not live:
		return
	if net_cosmetic:
		live = false
		queue_free()
		return
	live = false
	var n: = normal.normalized() if normal.length_squared() > 0.01 else Vector3.UP
	var centre: = at + n * 1.1
	detonated.emit(centre, n)
	if _game != null:
		var src: Node = shooter if is_instance_valid(shooter) else null

		RtsAirTask.note_round(centre, team, _vel)
		var roofed: = RoofStrike.is_roof(on, true)
		if roofed:
			burst_at(_game, centre, team, src)
		_game.on_explosion(centre, team, n, BLAST_SIZE, ExplosionFX.Kind.AIR_BOMB, SOUND_DB)
		if not roofed:
			burst_at(_game, centre, team, src)
		else:
			RoofStrike.hit(_game, on, at)
		if _game.has_method("kick_camera"):
			_game.kick_camera(centre, KICK)
	queue_free()






static func carve_k(kind: int, size: float) -> float:
	if kind == ExplosionFX.Kind.AIR_BOMB and absf(size - BLAST_SIZE) < 0.005:
		return CARVE_SIZE / BLAST_SIZE
	return 1.0







const BUILDING_K: = 0.7
static var building_cut: bool = not UserArgs.args.has("--oldtosbuildings")



static func building_k(kind: int, size: float) -> float:
	if building_cut and kind == ExplosionFX.Kind.AIR_BOMB and absf(size - BLAST_SIZE) < 0.005:
		return BUILDING_K
	return 1.0









const NOW_K: = 0.72
static var cut_again: bool = not UserArgs.args.has("--oldtosbalance")


static func burst_at(game, centre: Vector3, in_team: int, src: Node) -> void :


	var k: = (NOW_K if cut_again else 1.0) * SkirmishBalance.tos_damage_k()
	game.apply_blast(centre, in_team, src, T_LETHAL * k, T_BLAST * k, T_DAMAGE * k, T_ARMOUR * k, 
		null, Soldier.FLING_BOMB)
