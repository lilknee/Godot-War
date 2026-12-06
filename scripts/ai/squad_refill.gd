class_name SquadRefill
extends RefCounted

















static var on: bool = not UserArgs.args.has("--nosquadrefill")












static var by_man: bool = not UserArgs.args.has("--oldrefillcount")




static var general_on: bool = UserArgs.args.has("--generalrefill")

const NEAR: = 55.0

const EVERY: = 6.0

const LOOK: = 1.5

static var filled: = 0
static var _look_t: = 0.0
static var _clock: = 0.0



static func note(sq) -> void :
	if not on or sq == null or not is_instance_valid(sq):
		return
	var kinds: Array = sq.get_meta(&"made_kinds", [])
	var had: = {}
	for k in kinds:
		had[k] = int(had.get(k, 0)) + 1
	var now_c: = {}
	for k in _kinds_of(sq.alive()):
		now_c[k] = int(now_c.get(k, 0)) + 1
	for k in now_c:
		for i in int(now_c[k]) - int(had.get(k, 0)):
			kinds.append(k)
	sq.set_meta(&"made_kinds", kinds)
	_note_men(sq)



static func living_of(sq) -> Array:
	var out: Array = []
	for m in sq.members:
		if m != null and is_instance_valid(m) and m.body != null and is_instance_valid(m.body) and not m.body.dead:
			out.append(m)
	return out




static func lost_of(sq, men: Dictionary) -> Dictionary:
	var lost: = {}
	for id: int in men.keys():
		var o: Object = instance_from_id(id) if is_instance_id_valid(id) else null
		if o == null or not (o is SoldierBrain):
			lost[id] = men[id]
			continue
		var body = o.get("body")
		if body == null or not is_instance_valid(body) or body.dead:
			lost[id] = men[id]
		elif o.get("squad") != sq:
			men.erase(id)
	return lost




static func _note_men(sq) -> void :
	var men: Dictionary = sq.get_meta(&"made_men", {})
	var lost: = lost_of(sq, men)
	for m in living_of(sq):
		var id: int = m.get_instance_id()
		if men.has(id):
			continue
		var kind: int = int(m.body.cls.kind) if m.body.cls != null else -1
		if not lost.is_empty():
			var take: int = lost.keys()[0]
			for lid: int in lost:
				if int(lost[lid]) == kind:
					take = lid
					break
			lost.erase(take)
			men.erase(take)
		men[id] = kind
	sq.set_meta(&"made_men", men)




static func _coming_home(net, sq) -> int:
	var n: = 0
	for f in net.facilities:
		if not is_instance_valid(f):
			continue
		var mt = f.get("medic_tent")
		if mt == null or not is_instance_valid(mt):
			continue
		for p in mt.patients:
			if p is Dictionary and p.get("home") == sq:
				n += 1
		for w in mt.walkers:
			if w != null and w.home == sq and w.brain != null and is_instance_valid(w.brain) and w.brain.squad != sq:
				n += 1
	return n


static func _kinds_of(men: Array) -> Array:
	var out: Array = []
	for m in men:
		if m != null and is_instance_valid(m) and m.body != null and is_instance_valid(m.body) and m.body.cls != null:
			out.append(int(m.body.cls.kind))
	return out



static func _missing(made: Array, have: Array) -> Array:
	var left: = have.duplicate()
	var out: Array = []
	for k in made:
		var at: = left.find(k)
		if at >= 0:
			left.remove_at(at)
		else:
			out.append(k)
	return out



static func _card_of(kind: int) -> int:
	for t in CommandLayer.TOOL_TRAINER.size():
		if int(CommandLayer.TOOL_TRAINER[t]) == Facility.Kind.BARRACKS and int(CommandLayer.TOOL_UNIT[t]) == kind:
			return t
	return -1




static func _tool_of(kind: int) -> int:
	var t: = _card_of(kind)
	return t if t >= 0 else _card_of(SoldierClass.Kind.RIFLEMAN)




static func _door_near(net, team: int, c: Vector3) -> Vector3:
	for f in net.facilities:
		if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0 and f.kind == Facility.Kind.BARRACKS\
		and Vector2(f.global_position.x - c.x, f.global_position.z - c.z).length() < NEAR:
			return f.spawn_point()
	for b in net.fobs:
		if is_instance_valid(b) and b.team == team and b.built and b.hp > 0.0\
		and Vector2(b.global_position.x - c.x, b.global_position.z - c.z).length() < NEAR:
			return b.global_position
	return Vector3.INF



static func tick(game, net, delta: float) -> void :
	if not on or game == null or net == null or Net.puppet() or game.get("cfg") == null:
		return
	if game.cfg.mode != MatchConfig.Mode.RTS:
		return

	_clock += delta
	_look_t -= delta
	if _look_t > 0.0:
		return
	_look_t = LOOK
	var now: = _clock
	for sq in game.squads:
		if not is_instance_valid(sq) or sq.medical or not sq.has_meta(&"made_kinds") or sq.has_meta(&"recon"):
			continue

		if not sq.player and not general_on:
			continue
		if now < float(sq.get_meta(&"refill_t", 0.0)):
			continue
		var live: Array = sq.alive()
		if live.is_empty():
			continue
		var missing: Array = []
		var men: Dictionary = {}
		var lost: Dictionary = {}
		if by_man:


			men = sq.get_meta(&"made_men", {})
			lost = lost_of(sq, men)
			if lost.is_empty() or living_of(sq).size() + _coming_home(net, sq) >= men.size():
				continue
			missing = lost.values()
		else:

			if live.size() >= (sq.get_meta(&"made_kinds") as Array).size():
				continue
			missing = _missing(sq.get_meta(&"made_kinds"), _kinds_of(live))
		if missing.is_empty() or sq.in_contact():
			continue
		var door: = _door_near(net, sq.team, sq.centre())
		if door == Vector3.INF:
			continue
		var t: = -1
		var kind: = -1
		for k in missing:
			t = _tool_of(int(k))
			if t >= 0:
				kind = int(k)
				break
		if t < 0:
			continue
		var force: int = SquadNumbers.force_of(sq) if sq.player else -1
		var price: float = net.unit_price(sq.team, t)
		if net.balance(sq.team, force) < price or not net.has_men(sq.team, 1, force):
			continue
		if not net.spend(sq.team, price, force):
			continue
		net.spend_men(sq.team, 1, force)
		sq.set_meta(&"refill_t", now + EVERY)

		var b = game._spawn_rts_man(sq.team, door, kind)
		if b == null or not is_instance_valid(b):
			continue
		if by_man:

			for lid: int in lost:
				if int(lost[lid]) == kind:
					men.erase(lid)
					break
			men[b.get_instance_id()] = kind
			sq.set_meta(&"made_men", men)
		if sq.formed:
			SquadBook.join(game, sq, [b])
		else:

			if b.squad != sq:
				game.transfer_man(b, sq)
			b.served = 0.0
			b.clear_order(true)
			game._send_to_mates(b, sq, door)
		filled += 1
		print("[refill] %s took a %s at its base (%d of %d)" % [sq.name, SoldierClass.Kind.keys()[kind]\
		if kind < SoldierClass.Kind.size() else str(kind), sq.alive().size(), (sq.get_meta(&"made_kinds") as Array).size()])
