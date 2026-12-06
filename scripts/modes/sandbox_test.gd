class_name SandboxTest
extends RefCounted
































static var on: = false

const AI_OFF: = &"sandbox_ai_off"
const GUARD: = &"sandbox_invincible"

const HEAL_DUE: = &"sandbox_heal_due"

const REASSERT: = 1.0


static func ai_off(u) -> bool:
	return is_instance_valid(u) and (u as Object).has_meta(AI_OFF)


static func guarded(u) -> bool:
	return (u as Object).has_meta(GUARD)



static func set_ai(game: Node, u, mind_on: bool) -> void :
	if not is_instance_valid(u) or bool(u.get("dead")):
		return
	if mind_on:
		if not u.has_meta(AI_OFF):
			return
		u.remove_meta(AI_OFF)
		if u is Soldier:
			var s: = u as Soldier
			var b = s.brain

			if b != null and is_instance_valid(b) and b.suspended and _fighting(game) and s.carrier == null:
				b.take_body_back()
		elif u is Vehicle:
			var v: = u as Vehicle
			var gen = _general(game)
			if gen != null and String(gen.in_hand.get(v.get_instance_id(), "")) == "off":
				gen.in_hand.erase(v.get_instance_id())
				v.player = false
			elif gen == null:
				v.player = false
		return
	on = true
	u.set_meta(AI_OFF, true)
	if u is Soldier:
		_lend(u as Soldier)
	elif u is Vehicle:
		_park(game, u as Vehicle)


static func set_guard(u, guard_on: bool) -> void :
	if not is_instance_valid(u):
		return
	if guard_on:
		on = true
		u.set_meta(GUARD, true)
	elif u.has_meta(GUARD):
		u.remove_meta(GUARD)



static func heal(s: Soldier) -> void :
	if not is_instance_valid(s) or s.dead:
		return
	if s.downed:
		s.revive()
		on = true
		s.set_meta(HEAL_DUE, true)
	s.hp = Soldier.MAX_HP
	s.down_count = 0
	s.heal_wound_limp()
	s.clear_hurt_gait()



static func repair(game: Node, v: Vehicle) -> void :
	if not is_instance_valid(v) or v.dead:
		return
	v.hp = v.max_hp()
	v.repair_gear()
	v._engine_smoke = 0.0
	var crew: VehicleCrew = v.crew
	if crew != null and is_instance_valid(crew):
		var filled: = false
		for role in crew.seats():
			if bool(crew.alive[role]):
				continue
			crew.alive[role] = true
			crew.men[role] = null
			crew.filler[role] = null
			filled = true
		if filled:
			v.crew_skill_changed()
			if Net.role == Net.Role.HOST and game != null and game.get("net_game") != null:
				game.net_game.vehicles_part.on_crew(v)





static func reassert(game: Node) -> void :
	if not on or game == null:
		return
	var fight: = _fighting(game)
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead:
			continue
		if s.has_meta(HEAL_DUE) and not s.downed and not s.revive_due and not s.revive_busy():
			s.remove_meta(HEAL_DUE)
			s.heal_wound_limp()
			s.clear_hurt_gait()
		if fight and s.has_meta(AI_OFF) and not s.downed and s.carrier == null:
			var b = s.brain
			if b != null and is_instance_valid(b) and not b.suspended:
				_lend(s)
	if not fight:
		return
	var gen = _general(game)
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead or not v.has_meta(AI_OFF):
			continue
		if not v.player:
			_park(game, v)


		elif gen != null and gen.sides.has(v.team) and v.has_orders()\
		and String(gen.in_hand.get(v.get_instance_id(), "")) != "hand":
			v.cancel_orders()
			v.stop()



static func reset() -> void :
	on = false


static func _lend(s: Soldier) -> void :
	var b = s.brain
	if b == null or not is_instance_valid(b) or s.downed or s.carrier != null:
		return
	if not b.suspended:
		b.lend_body()


static func _park(game: Node, v: Vehicle) -> void :
	v.player = true
	if not v.dead:
		v.cancel_orders()
		v.stop()
	var gen = _general(game)
	if gen != null:
		var id: = v.get_instance_id()
		if not gen.in_hand.has(id):
			gen.in_hand[id] = "off"
		SquadBook.detach_hull(game, v)


static func _fighting(game: Node) -> bool:
	var sb = game.get("sandbox") if game != null else null
	return sb != null and is_instance_valid(sb) and sb.fighting()


static func _general(game: Node):
	var sb = game.get("sandbox") if game != null else null
	if sb == null or not is_instance_valid(sb):
		return null
	var gen = sb.get("general")
	return gen if gen != null and is_instance_valid(gen) else null
