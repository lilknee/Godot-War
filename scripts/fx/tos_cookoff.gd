class_name TosCookoff
extends Node3D





















































static var enabled: = not UserArgs.args.has("--notoscook")

static var old_take: = UserArgs.args.has("--oldtoscook")


const COOK_MIN: = 2

const SIZE: = 4.5

const FIRST_SIZE: = 2.2

const SECOND_AT: = 0.32

const WRECK_SIZE: = 2.6



const TAKE_SCALE: = 0.62
const TAKE_SPEED: = 2.4
const TAKE_AT: = 0.12







const SMOKE: = [
	[0.3, ExplosionFX.Kind.AIR_BOMB, ["hq_pillar", "hq_flare"], 3.0, 8.0], 
	[0.36, ExplosionFX.Kind.AIR_BOMB, ["hq_mushroom", "hq_surge"], 4.2, 4.0], 
	[0.8, ExplosionFX.Kind.VEHICLE, ["wreck_inferno", "wreck_doubleblast", "wreck_brewup"], 2.6, 12.0], 
]

const RING: = [
	[0.5, ExplosionFX.Kind.HEAVY_ARTILLERY, 1.5, 15.0, 10.0], 
	[0.62, ExplosionFX.Kind.AIR_BOMB, 1.25, 21.0, 80.0], 
	[0.78, ExplosionFX.Kind.HEAVY_ARTILLERY, 1.6, 12.0, 155.0], 
	[0.96, ExplosionFX.Kind.AIR_BOMB, 1.15, 24.0, 220.0], 
	[1.16, ExplosionFX.Kind.HEAVY_ARTILLERY, 1.4, 18.0, 290.0], 
	[1.4, ExplosionFX.Kind.AIR_BOMB, 1.05, 10.0, 335.0], 
]

const RING_DB: = -9.0

const SOUND_DB: = AirBomb.SOUND_DB + 4.0


const GLARE: = 0.85
const GLARE_BLOOM: = 1.1
const GLARE_T: = 0.75

const RUMBLE: = 0.3
const RUMBLE_T: = 3.2

const KICK_1: = 1.4
const KICK_2: = 2.4




const LETHAL_1: = AirBomb.LETHAL * FIRST_SIZE
const BLAST_1: = AirBomb.BLAST * 1.6
const DAMAGE_1: = AirBomb.DAMAGE * 1.3
const ARMOUR_1: = AirBomb.ARMOUR * 1.6
const LETHAL_2: = AirBomb.LETHAL * SIZE
const BLAST_2: = AirBomb.BLAST * 2.6
const DAMAGE_2: = AirBomb.DAMAGE * 1.6
const ARMOUR_2: = AirBomb.ARMOUR * 2.0

const HOUSE_R: = 40.0




const SCUD_HARM: = 0.7
static var scud_harm_on: bool = not UserArgs.args.has("--oldscudharm")


static var last_smoke: = PackedStringArray()

static var _asked: Array = []
static var _held: Array = []
static var _holders: = 0

var game: Node = null
var at: = Vector3.ZERO
var team: = 0
var authority: = true


var epic: = false

var harm: = 1.0


var size_k: = 1.0

var aboard: = 0
var _t: = 0.0
var _fired: = {}
var _plate: = -1

var _smoke_used: = PackedStringArray()
var _houses: Array = []

var _holding: = false




static func takes(v: Vehicle, net: Dictionary) -> bool:
	if v == null or not (v.launcher is TosLauncher):
		return false
	var tl: = v.launcher as TosLauncher
	if not enabled or v.game == null:
		tl.cool()
		return false
	var n: int = int(net.get("tos", 0)) if not net.is_empty() else tl.rounds
	if n >= COOK_MIN:
		var c: = TosCookoff.new()
		c.name = "TosCookoff"




		c._hold()
		tl.cool()
		v.game.add_child(c)
		c.begin(v, net.is_empty(), n)
		return true
	tl.cool()
	if n == 1 and net.is_empty():


		var g: Node = v.game
		var p: = v.global_position + Vector3.UP * 1.6
		var tm: = v.team

		var gen: = Game.match_gen
		g.get_tree().create_timer(0.35, false, true).timeout.connect( func() -> void :
			if is_instance_valid(g) and (Game.match_gen == gen or Game.old_restart_clear):
				g.on_explosion(p, tm, Vector3.UP, TosRocket.BLAST_SIZE, 
					ExplosionFX.Kind.AIR_BOMB, TosRocket.SOUND_DB)
				TosRocket.burst_at(g, p, tm, null))
	return false


func begin(v: Vehicle, host: bool, n: int) -> void :
	game = v.game
	at = v.global_position
	team = v.team
	authority = host
	aboard = n
	last_smoke = PackedStringArray()
	v.cooked = true



	v.visible = false
	v.collision_layer = 0
	v.collision_mask = 0
	if v.cover != null and is_instance_valid(v.cover):
		v.cover.detach(v)
	if host and game.has_method("expire_wreck"):
		game.call_deferred("expire_wreck", v)
	_find_houses()

	call_deferred("_step", 0.0)






static func at_point(g: Node, p: Vector3, in_team: int, host: bool) -> TosCookoff:
	var c: = TosCookoff.new()
	c.name = "ScudWarhead"
	c._hold()
	g.add_child(c)
	c.game = g
	c.at = p
	c.team = in_team
	c.authority = host
	c.aboard = COOK_MIN
	c.epic = true
	c.harm = SCUD_HARM if scud_harm_on else 1.0
	last_smoke = PackedStringArray()
	c._find_houses()
	c.call_deferred("_step", 0.0)
	return c






static func picture_at(g: Node, p: Vector3, in_team: int, host: bool, at_scale: = 1.0) -> TosCookoff:
	var c: = TosCookoff.new()
	c.name = "AmmoCookoffCore"
	c._hold()
	g.add_child(c)
	c.game = g
	c.at = p
	c.team = in_team
	c.authority = host
	c.aboard = COOK_MIN
	c.harm = 0.0
	c.size_k = at_scale
	last_smoke = PackedStringArray()
	c.call_deferred("_step", 0.0)
	return c



func _find_houses() -> void :
	var arena = game.get("arena")
	if arena != null:
		for i in arena.buildings.size():
			var b = arena.buildings[i]
			if b == null:
				continue
			var r: Rect2 = b.rect
			var dx: = maxf(absf(at.x - r.get_center().x) - r.size.x * 0.5, 0.0)
			var dz: = maxf(absf(at.z - r.get_center().y) - r.size.y * 0.5, 0.0)
			var d: = sqrt(dx * dx + dz * dz)
			if d <= HOUSE_R * harm:
				_houses.append([d, i])


func _physics_process(delta: float) -> void :
	_t += delta
	_step(delta)



func _step(_delta: float) -> void :
	if game == null or not is_instance_valid(game):
		queue_free()
		return
	var up: = Vector3.UP

	if _due("hull", 0.0):
		var _ph: = _prof()
		if authority:
			game.on_explosion(at, team, up, WRECK_SIZE * size_k, ExplosionFX.Kind.VEHICLE)
			game.on_explosion(at + up * 1.2, team, up, FIRST_SIZE * size_k, ExplosionFX.Kind.AIR_BOMB, 
				SOUND_DB - 3.0)
			_prof_end(&"tos_cook_hull", _ph)
			_ph = _prof()

			if harm > 0.0:
				game.apply_blast(at + up * 1.2, team, null, LETHAL_1 * harm, BLAST_1, DAMAGE_1 * harm, ARMOUR_1 * harm, 
					null, Soldier.FLING_BOMB)
		_prof_end(&"tos_cook_blast1", _ph)
		_kick(KICK_1 * size_k)
	if old_take and _due("take", TAKE_AT):
		var _pt: = _prof()
		var fx = game.get("_explosions")
		if fx != null:
			_plate = fx.cookoff_plate(at, at.y, TAKE_SCALE, TAKE_SPEED)
		_let_go()
		_prof_end(&"tos_cook_take", _pt)


	if not old_take:
		for k in SMOKE.size():
			var sm: Array = SMOKE[k]
			if _due("smoke%d" % k, float(sm[0])):
				var _ps: = _prof()
				var fx = game.get("_explosions")
				if fx != null:
					var took: String = fx.cookoff_smoke(at, at.y, int(sm[1]), 
						PackedStringArray(sm[2]), _smoke_used, float(sm[3]) * size_k, float(sm[4]) * size_k)
					if took != "":
						_smoke_used.append(took)
						last_smoke = _smoke_used.duplicate()
				_prof_end(&"tos_cook_smoke", _ps)
	if _due("burst", SECOND_AT):
		var _pb: = _prof()
		if authority:
			game.on_explosion(at + up * 1.2, team, up, SIZE * size_k, ExplosionFX.Kind.AIR_BOMB, SOUND_DB)
			_prof_end(&"tos_cook_burst", _pb)
			_pb = _prof()
			if harm > 0.0:
				game.apply_blast(at + up * 1.2, team, null, LETHAL_2 * harm, BLAST_2, DAMAGE_2 * harm, ARMOUR_2 * harm, 
					null, Soldier.FLING_BOMB)
			_prof_end(&"tos_cook_blast2", _pb)
			_pb = _prof()
		_bring_down()
		_prof_end(&"tos_cook_houses", _pb)
		_kick(KICK_2 * size_k)
	for k in RING.size():
		var r: Array = RING[k]
		if _due("ring%d" % k, float(r[0])) and authority:
			var _pr: = _prof()
			var a: = deg_to_rad(float(r[4]))
			var p: = at + Vector3(cos(a), 0.0, sin(a)) * float(r[3]) * size_k
			p.y = at.y + 0.6
			game.on_explosion(p, team, up, float(r[2]) * size_k, int(r[1]), RING_DB)
			_prof_end(&"tos_cook_ring", _pr)
	_glare()
	if _t >= maxf(RUMBLE_T, GLARE_T) + 0.1:
		_end()


func _hold() -> void :
	if not _holding:
		_holding = true
		_holders += 1


func _let_go() -> void :
	if _holding:
		_holding = false
		cool()


func _prof() -> int:
	return game._prof_begin() if game is Game else 0


func _prof_end(scope: StringName, t0: int) -> void :
	if t0 > 0 and game is Game:
		game._prof_end(scope, t0)



func _due(key: String, when : float) -> bool:
	if _fired.has(key) or _t < when :
		return false
	_fired[key] = true
	return true



func _glare() -> void :
	var tau: = _t - SECOND_AT

	var first: = exp( - _t / 0.1) * 0.45
	var second: = exp( - tau / (GLARE_T * 0.35)) if tau >= 0.0 else 0.0
	var g: = maxf(first, second)
	if game.has_method("nuke_glare"):
		var warm: = clampf(maxf(tau, 0.0) / GLARE_T, 0.0, 1.0)
		game.nuke_glare(GLARE * g * size_k, GLARE_BLOOM * g * size_k, warm, self)
	if game.has_method("nuke_rumble"):
		var k: = clampf(1.0 - _t / RUMBLE_T, 0.0, 1.0)
		game.nuke_rumble(RUMBLE * k * k * size_k, self)


func _kick(power: float) -> void :
	if game.has_method("kick_camera"):
		game.kick_camera(at, power)




func _bring_down() -> void :
	_houses.sort_custom( func(a, b) -> bool: return float(a[0]) < float(b[0]))
	for e in _houses:
		if authority:
			if game.has_method("nuke_house"):
				game.nuke_house(int(e[1]), lerpf(0.05, 0.45, clampf(float(e[0]) / (HOUSE_R * harm), 0.0, 1.0)))
		elif game.has_method("nuke_doom_house"):
			game.nuke_doom_house(int(e[1]))


func _end() -> void :
	if game != null and is_instance_valid(game):
		if game.has_method("nuke_glare"):
			game.nuke_glare(0.0, 0.0, 0.0, self)
		if game.has_method("nuke_rumble"):
			game.nuke_rumble(0.0, self)
	set_physics_process(false)
	queue_free()


func _exit_tree() -> void :
	_let_go()
	if epic:
		CondensationDomeFX.unmark_scud(at)
	if game != null and is_instance_valid(game):
		if game.has_method("nuke_glare"):
			game.nuke_glare(0.0, 0.0, 0.0, self)
		if game.has_method("nuke_rumble"):
			game.nuke_rumble(0.0, self)








static func warm(g: Node) -> void :
	_holders += 1
	if not enabled or not old_take or not _asked.is_empty() or g == null:
		return
	var fx = g.get("_explosions")
	if fx == null:
		return
	_asked = fx.prefetch_nuke()



static func cool() -> void :
	_holders = maxi(_holders - 1, 0)
	if _holders > 0:
		return
	for p in _asked:
		if ResourceLoader.load_threaded_get_status(p) == ResourceLoader.THREAD_LOAD_LOADED:
			ResourceLoader.load_threaded_get(p)
	_asked.clear()
	_held.clear()



static func kept() -> bool:
	return _asked.is_empty() or _held.size() == _asked.size()




static func keep() -> void :
	if _asked.is_empty() or _held.size() == _asked.size():
		return
	for p in _asked:
		if ResourceLoader.load_threaded_get_status(p) != ResourceLoader.THREAD_LOAD_LOADED:
			return
	_held.clear()
	for p in _asked:
		_held.append(ResourceLoader.load_threaded_get(p))
