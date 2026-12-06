class_name DumpChain
extends Node








const BURSTS: = [[0.0, Vector2(0.0, 0.0), 1.0], [0.32, Vector2(4.5, -2.0), 1.2], [0.78, Vector2(-1.5, 2.5), 1.7]]



const BURST_SIZE: = 2.0
const LETHAL: = AirBomb.LETHAL * 2.0
const BLAST: = AirBomb.BLAST * 1.35
const DAMAGE: = AirBomb.DAMAGE * 1.1
const ARMOUR: = AirBomb.ARMOUR * 1.35
const KICK: = 0.85

const POPS: = 12
const POP_T: = Vector2(0.9, 4.0)
const POP_R: = 8.0
const POP_SIZE: = Vector2(0.5, 1.1)
const POP_KINDS: = [ExplosionFX.Kind.SHELL, ExplosionFX.Kind.ROCKET, ExplosionFX.Kind.GRENADE]
const POP_DB: = -6.0

var game = null
var at: = Vector3.ZERO
var team: = -1
var _t: = 0.0
var _done: = {}
var _pops: Array = []


func begin(g, centre: Vector3, by: int) -> void :
	game = g
	at = centre
	team = by
	var rng: = RandomNumberGenerator.new()
	rng.seed = int(centre.x * 13.0) ^ int(centre.z * 7.0)
	for i in POPS:
		_pops.append([rng.randf_range(POP_T.x, POP_T.y), 
			Vector2(rng.randf_range( - POP_R, POP_R), rng.randf_range( - POP_R, POP_R)), 
			rng.randf_range(POP_SIZE.x, POP_SIZE.y), POP_KINDS[rng.randi() % POP_KINDS.size()]])
	name = "DumpChain"
	g.add_child(self)
	set_physics_process(true)


func _physics_process(delta: float) -> void :
	if game == null or not is_instance_valid(game):
		queue_free()
		return
	_t += delta
	for i in BURSTS.size():
		var b: Array = BURSTS[i]
		if _done.has(i) or _t < float(b[0]):
			continue
		_done[i] = true
		var off: Vector2 = b[1]
		var p: = at + Vector3(off.x, 1.2, off.y)
		game.on_explosion(p, team, Vector3.UP, BURST_SIZE * float(b[2]), ExplosionFX.Kind.AIR_BOMB, 
			TosRocket.SOUND_DB)
		game.apply_blast(p, team, null, LETHAL, BLAST, DAMAGE, ARMOUR, null, Soldier.FLING_BOMB)
		if game.has_method("kick_camera"):
			game.kick_camera(p, KICK)
	for i in _pops.size():
		var pp: Array = _pops[i]
		var key: = 100 + i
		if _done.has(key) or _t < float(pp[0]):
			continue
		_done[key] = true
		var o: Vector2 = pp[1]
		game.on_explosion(at + Vector3(o.x, 0.6, o.y), team, Vector3.UP, float(pp[2]), int(pp[3]), POP_DB)
	if _t > POP_T.y + 0.5:
		queue_free()
