class_name Melee
extends RefCounted























































const RANGE: = 3.0



const BREAK: = 4.6







const HEIGHT: = 1.45




const JOIN: = 3.6






















static var old_gate: = UserArgs.args.has("--oldmelee")












static var guard_jump: = not UserArgs.args.has("--oldguardjump")
const GRAB: = 1.8
const SAW_FOR: = 0.8
const HOTHEAD: = 0.15
const JOIN_SLACK: = 0.6











static var rare_gate: = not UserArgs.args.has("--oldbrawlgate")
const RARE: = 0.3





const MAX_MEN: = 6













const STAMINA: = 100.0
const BLOW: = Vector2(40.0, 58.0)




















const MIN_FIGHT: = 1.7
const MAX_FIGHT: = 6.0




const COOLDOWN: = 3.5








const BLEND: = 0.2






const BLEND_TEMPO: = 0.3














const HANDOVER: = 0.42



const ENTER: = 0.22
const LEAVE: = 0.3



const ENTER_TEMPO: = 0.33



const RATE: = 1.65






const RATE_TEMPO: = 1.1
















const TRADE: = 0.42













const STAGGER_GAP: = 1.0








const STAGGER_GAP_TEMPO: = STAGGER_GAP * RATE / RATE_TEMPO
const MIN_FIGHT_TEMPO: = MIN_FIGHT * RATE / RATE_TEMPO
const MAX_FIGHT_TEMPO: = MAX_FIGHT * RATE / RATE_TEMPO



const OPEN_JITTER: = 0.42





const BODY: = 0.24


const SPACING_MIN: = 0.72
const SPACING_MAX: = 1.06







const CLOSE_SPEED: = 2.6
const TURN_RATE: = 5.5




const SPACING_SLACK: = 0.14



class Fighter extends RefCounted:
	var man: Soldier = null
	var stamina: = STAMINA


	var foe: Soldier = null


	var clip: MeleeAnim.Clip = null
	var phase: = 0.0
	var last_phase: = 0.0


	var prev: MeleeAnim.Clip = null
	var prev_phase: = 0.0
	var blend: = 1.0


	var weight: = 0.0

	var since_stagger: = 99.0

	func alive() -> bool:
		return man != null and is_instance_valid(man) and not man.dead



class Brawl extends RefCounted:
	var men: Array = []
	var t: = 0.0
	var over: = false

	func centre() -> Vector3:
		var c: = Vector3.ZERO
		var n: = 0
		for f in men:
			if f.alive():
				c += f.man.global_position
				n += 1
		return c / maxf(float(n), 1.0)


var game: Node = null
var brawls: Array = []




var started: = 0
var blows: = 0
var kills: = 0


var refused: = 0
var opened_by: = {}
var last_why: = ""


static var enabled: = true







static var _deal: = 0

var _clips: = {}
var _attacks: Array = []
var _hits: Array = []

var _cooling: = {}
var _scan_t: = 0.0


var _prescanned: = false





const SCAN_EVERY: = 0.28



const EMPTY_BUCKET: Array = []


func _init(in_game: Node) -> void :
	game = in_game
	_clips = MeleeAnim.build()
	for key in MeleeAnim.ATTACK_ORDER:
		if _clips.has(key):
			_attacks.append(_clips[key])
	for key in MeleeAnim.HIT_ORDER:
		if _clips.has(key):
			_hits.append(_clips[key])


func clips() -> Dictionary:
	return _clips


func fighting() -> int:
	var n: = 0
	for brawl in brawls:
		var b: Brawl = brawl
		for f in b.men:
			if f.alive():
				n += 1
	return n




func tick(delta: float) -> void :
	if not enabled or game == null:
		return
	for i in range(brawls.size() - 1, -1, -1):
		var b: Brawl = brawls[i]
		_tick_brawl(b, delta)
		if b.over:
			brawls.remove_at(i)
	_scan_t -= delta
	if _scan_t <= 0.0:
		_scan_t = SCAN_EVERY
		if _prescanned:
			_prescanned = false
		else:
			_scan()


	var now: = _now()
	for id in _cooling.keys():
		if now - float(_cooling[id]) > COOLDOWN:
			_cooling.erase(id)


func _now() -> float:
	return float(SimClock.ms()) * 0.001













func prescan(next_delta: float) -> bool:
	if not enabled or game == null or _prescanned:
		return false
	if _scan_t - next_delta > 0.0:
		return false
	_prescanned = true
	_scan()
	return true











func _scan() -> void :
	var all: Array = game.get("soldiers")
	if all == null:
		return
	var free: Array[Soldier] = []
	for s in all:
		if _available(s):
			free.append(s)
	if free.is_empty():
		return




	for brawl in brawls:
		var b: Brawl = brawl
		if b.over or b.men.size() >= MAX_MEN:
			continue
		var c: Vector3 = b.centre()
		for i in range(free.size() - 1, -1, -1):
			var s: Soldier = free[i]
			if b.men.size() >= MAX_MEN:
				break

			if s.guarding != null:
				continue
			if s.global_position.distance_to(c) > JOIN:
				continue
			if absf(s.global_position.y - c.y) > HEIGHT:
				continue

			if not old_gate and s.global_position.distance_to(c) > GRAB + JOIN_SLACK:
				continue


			var foe: = _pick_foe_in(b, s)
			if foe == null:
				continue
			_add(b, s, foe)
			free.remove_at(i)






	if free.size() < 2:
		return





























	var cells: = {}
	for i in free.size():
		var p: = free[i].global_position
		var k: = Vector2i(int(floor(p.x / RANGE)), int(floor(p.z / RANGE)))
		if not cells.has(k):
			cells[k] = []
		(cells[k] as Array).append(i)

	var cand: = PackedInt32Array()
	for i in free.size():
		var a: Soldier = free[i]
		if not _available(a):
			continue
		var ap: = a.global_position
		var ck: = Vector2i(int(floor(ap.x / RANGE)), int(floor(ap.z / RANGE)))
		cand.clear()
		for dz in [-1, 0, 1]:
			for dx in [-1, 0, 1]:
				var bucket: Array = cells.get(
					Vector2i(ck.x + dx, ck.y + dz), EMPTY_BUCKET)
				for j: int in bucket:
					if j > i:
						cand.append(j)
		if cand.is_empty():
			continue
		cand.sort()
		for j in cand:
			var b_man: Soldier = free[j]
			if not _available(b_man) or b_man.team == a.team:
				continue
			if ap.distance_to(b_man.global_position) > RANGE:
				continue
			if absf(ap.y - b_man.global_position.y) > HEIGHT:
				continue
			if not _clear_between(a, b_man):
				continue
			var why: = _brawl_why(a, b_man)
			if why == "":
				refused += 1
				continue
			last_why = why
			opened_by[why] = int(opened_by.get(why, 0)) + 1
			_open(a, b_man)
			break








func _available(s: Soldier) -> bool:
	if s == null or not is_instance_valid(s):
		return false
	if s.dead or s.downed or s.in_melee or s.retired:
		return false

	if s.is_prone():
		return false




	if s.surrendered or (s.guarding != null and not guard_jump):
		return false
	if s.carrier != null or s.stowed():
		return false
	if s.blast_helpless() or s.vault_state != Soldier.Vault.NONE:
		return false
	if s.throwing or s.crawling or s.digging:
		return false
	if _cooling.has(s.get_instance_id()):
		return false
	return true




func _brawl_why(a: Soldier, b: Soldier) -> String:
	var guard: = a.guarding != null or b.guarding != null
	if old_gate and not guard:
		return "range"
	if a.global_position.distance_to(b.global_position) > GRAB:
		return ""


	if rare_gate and not guard:
		var why: = ""
		if not _can_shoot(a) and not _can_shoot(b):
			why = "dry"
		elif not _saw(a, b) and not _saw(b, a):
			why = "unseen"
		if why == "" or _rare_deal(a, b) >= RARE:
			return ""
		return why
	if not _can_shoot(a) or not _can_shoot(b):
		return "dry"
	if not _saw(a, b) or not _saw(b, a):
		return "unseen"


	if guard:
		return ""
	if _pair_deal(a, b) < HOTHEAD:
		return "hothead"
	return ""



static func _can_shoot(s: Soldier) -> bool:
	return s.ammo > 0 and not s.reloading and not s.jammed()



static func _saw(s: Soldier, other: Soldier) -> bool:
	var br = s.brain
	if br == null or not is_instance_valid(br):
		return true
	var c = br.contacts.get(other.get_instance_id())
	return c != null and c.visible and br._now() - float(c.first_seen) >= SAW_FOR




static func _pair_deal(a: Soldier, b: Soldier) -> float:
	var na: = String(a.name)
	var nb: = String(b.name)
	var key: = [na, nb] if na < nb else [nb, na]
	return float(absi(hash(key)) % 1009) / 1008.0




static func _rare_deal(a: Soldier, b: Soldier) -> float:
	var na: = String(a.name)
	var nb: = String(b.name)
	var key: = ["rare", na, nb] if na < nb else ["rare", nb, na]
	return float(absi(hash(key)) % 1009) / 1008.0









func _clear_between(a: Soldier, b: Soldier) -> bool:
	var world: = a.get_world_3d()
	if world == null:
		return true
	var q: = PhysicsRayQueryParameters3D.create(
		a.chest_position(), b.chest_position(), Soldier.LAYER_WORLD, [a.get_rid(), b.get_rid()])
	q.collide_with_areas = false
	return a.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _open(a: Soldier, b: Soldier) -> void :
	var brawl: = Brawl.new()













	if randf() < 0.5:
		var t: = a
		a = b
		b = t
	_add(brawl, a, b)
	_add(brawl, b, a)
	brawls.append(brawl)
	started += 1
	if game.has_method("on_sound"):
		game.on_sound(a, a.global_position, Game.Sfx.FLESH, true)


func _add(b: Brawl, s: Soldier, foe: Soldier) -> void :
	var f: = Fighter.new()
	f.man = s
	f.foe = foe
	f.stamina = STAMINA
	b.men.append(f)
	s.melee_begin()
	_next_clip(b, f, true)


func _pick_foe_in(b: Brawl, s: Soldier) -> Soldier:
	var best: Soldier = null
	var best_d: = 1000000000.0
	for f in b.men:
		if not f.alive() or f.man.team == s.team:
			continue
		var d: = s.global_position.distance_to(f.man.global_position)
		if d < best_d:
			best_d = d
			best = f.man
	return best




func _tick_brawl(b: Brawl, delta: float) -> void :
	b.t += delta



	for i in range(b.men.size() - 1, -1, -1):
		var f: Fighter = b.men[i]
		if f.man == null or not is_instance_valid(f.man):
			b.men.remove_at(i)
			continue



		if f.man.dead:
			_release(f, false)
			b.men.remove_at(i)
		elif f.man.downed:
			_release(f, true)
			b.men.remove_at(i)

	if b.men.is_empty():
		b.over = true
		return

	var live_teams: = {}
	for f in b.men:
		if f.alive():
			live_teams[f.man.team] = true



	if live_teams.size() < 2:







		for f in b.men:
			_release(f, true)
		b.men.clear()
		b.over = true
		return
	elif b.t > (MAX_FIGHT_TEMPO if BodyTempo.joins_on else MAX_FIGHT):
		_force_end(b)

	for f in b.men:
		_tick_fighter(b, f, delta)


func _tick_fighter(b: Brawl, f: Fighter, delta: float) -> void :


	if f.man == null or not is_instance_valid(f.man) or f.man.dead:
		return


	if f.clip == null:
		f.weight = maxf(0.0, f.weight - delta / LEAVE)
		f.man.melee_pose(null, 0.0, null, 0.0, 0.0, f.weight)
		return


	var tempo: = BodyTempo.joins_on
	var rate: = RATE_TEMPO if tempo else RATE
	f.weight = minf(1.0, f.weight + delta / (ENTER_TEMPO if tempo else ENTER))
	f.blend = minf(1.0, f.blend + delta / maxf(BLEND_TEMPO if tempo else BLEND, 0.001))
	f.since_stagger += delta

	f.last_phase = f.phase
	f.phase += delta * rate / maxf(f.clip.length, 0.05)
	if f.blend < 1.0 and f.prev != null:
		f.prev_phase += delta * rate / maxf(f.prev.length, 0.05)



	if f.clip.kind == MeleeAnim.Kind.ATTACK\
	and f.clip.struck_between(f.last_phase, f.phase):
		_land(b, f)



	_place(b, f, delta)

	f.man.melee_pose(f.clip, f.phase, f.prev if f.blend < 1.0 else null, 
		f.prev_phase, smoothstep(0.0, 1.0, f.blend) if tempo else f.blend, 
		smoothstep(0.0, 1.0, f.weight) if tempo else f.weight)















	if f.phase >= f.clip.handover_at(HANDOVER):
		_next_clip(b, f, false)






func _land(b: Brawl, f: Fighter) -> void :
	var victim: = _victim_of(b, f)
	if victim == null:
		return
	blows += 1
	var dmg: = randf_range(BLOW.x, BLOW.y) * _output(b, f)
	victim.stamina -= dmg

	var at: Vector3 = victim.man.chest_position()
	if game.has_method("on_sound"):
		game.on_sound(f.man, at, Game.Sfx.FLESH, true)



	if victim.stamina <= 0.0 and b.t >= (MIN_FIGHT_TEMPO if BodyTempo.joins_on else MIN_FIGHT):
		_finish(b, victim, f)
	else:




		if victim.stamina <= 0.0:
			victim.stamina = 1.0
		_recoil(victim)
























const SPLIT_POW: = 0.22
const CROWD_POW: = 0.85

func _output(b: Brawl, f: Fighter) -> float:
	var against: = 0
	for o in b.men:
		if o.alive() and o.man.team != f.man.team:
			against += 1
	var crowd: = 0
	var foe: = f.foe
	for o in b.men:
		if o.alive() and o.man.team == f.man.team and o.foe == foe:
			crowd += 1
	return pow(maxf(float(against), 1.0), - SPLIT_POW)\
	* pow(maxf(float(crowd), 1.0), - CROWD_POW)


func _victim_of(b: Brawl, f: Fighter) -> Fighter:

	for o in b.men:
		if o.man == f.foe and o.alive():
			return o








	var best: Fighter = null
	for o in b.men:
		if not o.alive() or o.man.team == f.man.team:
			continue
		if best == null or o.stamina < best.stamina:
			best = o
	if best != null:
		f.foe = best.man
	return best








func _recoil(f: Fighter) -> void :
	if _hits.is_empty():
		return



	if f.clip != null and f.clip.kind == MeleeAnim.Kind.ATTACK:
		var due: = f.clip.contact - f.phase
		if due >= 0.0 and due < TRADE:
			return


	if f.since_stagger < (STAGGER_GAP_TEMPO if BodyTempo.joins_on else STAGGER_GAP):
		return
	f.since_stagger = 0.0
	var hit: MeleeAnim.Clip = _hits[_deal % _hits.size()]
	_deal += 1
	_swap(f, hit)


func _finish(_b: Brawl, victim: Fighter, killer: Fighter) -> void :
	victim.stamina = 0.0
	kills += 1



	victim.man.melee_die(killer.man if killer != null else null)



func _force_end(b: Brawl) -> void :
	var worst: Fighter = null
	for f in b.men:
		if not f.alive():
			continue
		if worst == null or f.stamina < worst.stamina:
			worst = f
	if worst == null:
		return
	var killer: = _victim_of(b, worst)
	_finish(b, worst, killer)










func _next_clip(b: Brawl, f: Fighter, first: bool) -> void :
	if _attacks.is_empty():
		return
	var pick: MeleeAnim.Clip = null
	for i in _attacks.size():
		var c: MeleeAnim.Clip = _attacks[(_deal + i) % _attacks.size()]
		if c.travel_m > 0.6 and not _wants_closing(b, f):
			continue
		pick = c
		break
	if pick == null:
		pick = _attacks[_deal % _attacks.size()]
	_deal += 1



	f.man.melee_hold(pick.hold, pick.strike_hand())
	if first:
		f.clip = pick












		f.phase = randf() * OPEN_JITTER
		f.last_phase = f.phase
		f.prev = null
		f.blend = 1.0
	else:
		_swap(f, pick)


func _wants_closing(b: Brawl, f: Fighter) -> bool:
	var foe: = _victim_of(b, f)
	if foe == null:
		return false
	return f.man.global_position.distance_to(foe.man.global_position) > _spacing(f) + 0.55




func _swap(f: Fighter, to: MeleeAnim.Clip) -> void :
	f.prev = f.clip
	f.prev_phase = f.phase
	f.clip = to
	f.phase = 0.0
	f.last_phase = 0.0
	f.blend = 0.0 if f.prev != null else 1.0




func _spacing(f: Fighter) -> float:
	var r: = 0.55 if f.clip == null else f.clip.reach
	return clampf(r + BODY, SPACING_MIN, SPACING_MAX)






func _place(b: Brawl, f: Fighter, delta: float) -> void :
	var foe: = _victim_of(b, f)
	if foe == null or not foe.alive():
		return
	var here: = f.man.global_position
	var there: = foe.man.global_position
	var to: = there - here
	to.y = 0.0
	if to.length_squared() < 0.0004:
		return
	var dir: = to.normalized()

	var face: = dir
	var want: = Vector3.INF
	var gap: = to.length()
	var spacing: = _spacing(f)
	if absf(gap - spacing) > SPACING_SLACK:


		var step: = clampf((gap - spacing), - CLOSE_SPEED * delta, CLOSE_SPEED * delta)
		want = here + dir * step
	f.man.melee_move(want, face, delta)




func _release(f: Fighter, cooldown: bool) -> void :
	if f.man != null and is_instance_valid(f.man):
		f.man.melee_end()
		if cooldown:
			_cooling[f.man.get_instance_id()] = _now()
	f.clip = null




func clear() -> void :
	for brawl in brawls:
		var b: Brawl = brawl
		for f in b.men:
			_release(f, false)
	brawls.clear()


func line() -> String:
	var by: = []
	for k in opened_by:
		by.append("%s %d" % [k, opened_by[k]])
	return "[melee] fights=%d fighting=%d blows=%d killed=%d refused=%d opened[%s]" % [
		started, fighting(), blows, kills, refused, " ".join(by)]
