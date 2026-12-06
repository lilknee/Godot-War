class_name AirburstHarm
extends RefCounted







































const L0: = 2.6

const S_TAIL: = 30.0

const REACH: = 36.0

const STAND: = Vector2(1.0, 0.28)
const CROUCH: = Vector2(0.62, 0.4)
const PRONE: = Vector2(0.16, 0.8)


const TRENCH_LO: = 0.56
const TRENCH_HI: = 1.08
const TRENCH_LIP: = 0.22


const KILL_ONE: = 0.4
const LIGHT_ONE: = 0.36
const LIGHT_MORE: = 0.12

const LIGHT_HP: = Vector2(0.22, 0.48)

const MOST: = 6

const SPREAD: = 0.1

const SUPPRESS_R: = 62.0
const SUPPRESS: = 0.95


const ARMOUR_K: = 0.14
const ARMOUR_R: = 9.0

const HATCH_LETHAL: = 6.0
const HATCH_BLAST: = 18.0


static var rate: float = _arg_rate()
static var log_on: bool = UserArgs.args.has("--airlog")

static var asked: = 0
static var killed: = 0
static var downed: = 0
static var light: = 0
static var last: Dictionary = {}

static var last_lethality: = 1.0


static func _arg_rate() -> float:
	for a: String in UserArgs.args:
		if a.begins_with("--airrate="):
			return maxf(float(a.substr(10)), 0.0)
	return 1.0



static func expected(s: float) -> float:
	var k: = clampf(ShellAirburst.HEIGHT / maxf(s, 0.5), 0.0, 1.25)
	return L0 * k * k * exp( - maxf(s - ShellAirburst.HEIGHT, 0.0) / S_TAIL) * rate




static func exposure(game: Game, s: Soldier, e: float, head_only: bool) -> float:
	var sh: = STAND.lerp(CROUCH, clampf(s.crouch_amount, 0.0, 1.0))
	if s.prone != null and s.prone.low > 0.0:
		sh = sh.lerp(PRONE, clampf(s.prone.low, 0.0, 1.0))
	var side: = sh.x * cos(e)
	var top: = sh.y * sin(e)
	if game.trench != null and game.trench.sheltered(s.global_position):
		side *= TRENCH_LIP * (1.0 - clampf(s.crouch_amount, 0.0, 1.0))
		top *= smoothstep(TRENCH_LO, TRENCH_HI, e)
	elif head_only:
		side *= TRENCH_LIP
	return side + top





static func apply(game: Game, at: Vector3, ground: Vector3, source: Node, armour: float, lethality: = 1.0) -> void :
	if game == null or Net.puppet():
		return
	QuietUnits.blast(ground)
	var space: = game.get_world_3d().direct_space_state
	var q: = PhysicsRayQueryParameters3D.new()
	q.collision_mask = Soldier.LAYER_WORLD | Soldier.LAYER_ROOF
	q.collide_with_areas = false
	q.collide_with_bodies = true
	var src: Node = source if is_instance_valid(source) else null
	var tally: = {"asked": 0, "killed": 0, "downed": 0, "light": 0, "out_exp": 0.0}
	last_lethality = lethality
	var under: bool = TunnelNet.under_deck(ground)
	for s: Soldier in game.near(ground, maxf(REACH, SUPPRESS_R)):
		if s == null or s.dead or s.stowed():
			continue
		if s.below != under:
			continue
		var feet: = s.global_position
		var dh: = Vector2(feet.x - ground.x, feet.z - ground.z).length()
		if dh > SUPPRESS_R:
			continue

		s.add_suppression(clampf(1.0 - dh / SUPPRESS_R, 0.0, 1.0) * SUPPRESS)
		if s.downed or dh > REACH:
			continue
		var chest: = s.chest_position()
		var head: = s.eye_position()

		if game.trench != null and game.trench.under_roof(feet, at):
			continue
		q.from = at
		q.to = head
		var head_seen: = space.intersect_ray(q).is_empty()
		q.to = chest
		var chest_seen: = space.intersect_ray(q).is_empty()
		if not head_seen and not chest_seen:
			continue
		var sl: = at.distance_to(chest)
		var e: = atan2(at.y - chest.y, maxf(dh, 0.01))

		var lam: = expected(sl) * exposure(game, s, e, not chest_seen) * lethality
		tally.asked += 1
		asked += 1


		if lam > 0.0:
			var more: = minf(lam * 0.5, 1.0)
			tally.out_exp += (1.0 - exp( - lam)) * ((1.0 - more) * (1.0 - (1.0 - KILL_ONE) * LIGHT_ONE)
				+ more * (1.0 - (1.0 - KILL_ONE) * (1.0 - KILL_ONE) * LIGHT_MORE))
		if lam <= 0.0 or randf() >= 1.0 - exp( - lam):
			continue

		var n: = 1
		while n < MOST and randf() < lam / float(n + 1):
			n += 1
		var how: = 2
		if randf() < 1.0 - pow(1.0 - KILL_ONE, n):
			how = 0
		elif randf() < (LIGHT_ONE if n == 1 else LIGHT_MORE):
			how = 1
		tally[["killed", "light", "downed"][how]] += 1
		if log_on:
			print("[airburst] %s %.1f m out, %.0f deg up, lambda %.2f, %d piece(s): %s" % [s.name, dh, rad_to_deg(e), 
				lam, n, ["KILLED", "LIGHT", "DOWN"][how]])




		var delay: = Shrapnel.flight_time(sl) + randf() * SPREAD
		game.get_tree().create_timer(maxf(delay, Shrapnel.HIT_NOW), false, true).timeout.connect(
			_wound.bind(game, s, at, src, how))

	if not HatchGunner.live.is_empty():
		HatchGunner.blast(at, HATCH_LETHAL, HATCH_BLAST)
	if armour > 0.0:
		var now: = SimClock.ms()
		for v: Vehicle in game.vehicles:
			if not is_instance_valid(v) or v.dead:
				continue
			var vp: = v.global_position
			var d: = Vector2(vp.x - ground.x, vp.z - ground.z).length()
			if d > ARMOUR_R:
				continue
			v.hit_by = src
			v.hit_by_ms = now
			v.take_blast(armour * ARMOUR_K * (1.0 - d / ARMOUR_R), at, false, (vp - at).normalized())
	last = tally




static func _wound(game: Variant, s_obj: Variant, at: Vector3, source: Variant, how: int) -> void :
	if not is_instance_valid(game) or not is_instance_valid(s_obj) or not (s_obj is Soldier):
		return
	var g: = game as Game
	var s: = s_obj as Soldier
	if s.dead or s.downed or s.stowed():
		return
	var src: Node = source if is_instance_valid(source) else null
	match how:
		0:

			s.hit_from = at
			s.frag_down = true
			s.take_damage(s.hp + Shrapnel.OVERKILL, src)
			s.frag_down = false
			if s.downed and not s.dead:
				s.take_damage(s.bleed_limit() * 4.0, src)
			s.hit_from = Vector3.INF
			Blood.blast(s, at, Shrapnel.WOUND * 1.6)
			g.frag_downs += 1
			killed += 1
		1:


			var dmg: = minf(s.hp * randf_range(LIGHT_HP.x, LIGHT_HP.y), maxf(s.hp - 1.0, 0.0))
			if dmg <= 0.0:
				return
			s.hit_from = at
			s.take_damage(dmg, src)
			s.hit_from = Vector3.INF
			Blood.blast(s, at, dmg)
			SelfAid.blast(s, at)
			light += 1
		_:

			g._frag_wound(s, at, src)
			downed += 1



static func summary() -> String:
	return "airburst steel: %d asked, %d killed, %d down, %d light" % [asked, killed, downed, light]
