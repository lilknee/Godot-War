class_name ArmourPush
extends RefCounted





















































const EXP: = preload("res://scripts/logistics/exp_general.gd")
const INFANTRY_MODE: = preload("res://scripts/modes/infantry_mode.gd")


const NAME: = "armour_push"

const PASS: = -100

const ROLE_TOS: = 9100

const LINE_PER_BATTERY: = 3

const SHARE: = 0.6


static var _said: = {}
static var _said_game: = 0



static func on(team: int) -> bool:
	return EXP.has(team, NAME) and not INFANTRY_MODE.on



static func ifv_kind(team: int) -> int:
	var f: = Game.faction_of(team)
	for k: int in [Vehicle.Kind.BMP, Vehicle.Kind.BRADLEY]:
		if Faction.fields(f, k):
			return k
	return -1




static func ifv_for(team: int, role: int) -> int:
	if role < 0 or role >= Vehicle.ROLE.size() or Vehicle.ROLE[role] != Vehicle.Kind.APC:
		return -1
	if not on(team):
		return -1
	return ifv_kind(team)



static func _count(cmd, team: int, kind: int) -> int:
	if kind < 0:
		return 0
	var n: = 0
	for v: Vehicle in cmd.game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and v.kind == kind:
			n += 1
	for fac: Facility in cmd.net.facilities:
		if is_instance_valid(fac) and fac.team == team and fac.kind == Facility.Kind.FACTORY:
			n += fac.queue.count(kind)
	return n



static func _tanks(cmd, team: int) -> int:
	var n: = 0
	for v: Vehicle in cmd.game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and Vehicle.ROLE[v.kind] == Vehicle.Kind.TANK:
			n += 1
	for fac: Facility in cmd.net.facilities:
		if is_instance_valid(fac) and fac.team == team and fac.kind == Facility.Kind.FACTORY:
			for k: int in fac.queue:
				if k >= 0 and k < Vehicle.ROLE.size() and Vehicle.ROLE[k] == Vehicle.Kind.TANK:
					n += 1
	return n



static func line(cmd, team: int) -> int:
	return _tanks(cmd, team) + _count(cmd, team, ifv_kind(team))




static func tos_due(cmd, team: int) -> bool:
	if not bool(cmd._unit_allowed(team, Facility.Kind.FACTORY, Vehicle.Kind.TOS)):
		return false
	return RtsTos.want(cmd, team) > RtsTos.have(cmd, team)




static func aim(_shape, cmd, team: int, p) -> int:
	if cmd == null or not on(team):
		return PASS
	var ifv: = ifv_kind(team)
	if ifv < 0:
		return PASS
	var fk: = Facility.Kind.FACTORY
	var gk: int = int(cmd.battery_unit(team))
	var grads: int = _count(cmd, team, gk)
	var wants_grads: int = int(p.get("wants_grads")) if p != null and p.get("wants_grads") != null else 0
	var grad_ok: bool = gk >= 0 and wants_grads > 0 and int(cmd._bases(team)) >= ExpV2.grad_bases(team)\
	and bool(cmd._unit_allowed(team, fk, gk))
	var tanks: int = _tanks(cmd, team)
	var ifvs: int = _count(cmd, team, ifv)
	var tank_ok: bool = bool(cmd._unit_allowed(team, fk, Vehicle.Kind.TANK))

	var seats_wait: bool = cmd.mounted != null and bool(cmd.mounted.full_up(team))
	var ifv_ok: bool = bool(cmd._unit_allowed(team, fk, ifv)) and not seats_wait
	var pick: = -1
	var why: = ""
	if grad_ok and grads == 0:
		pick = gk
		why = "its first battery"
	elif ifv_ok and ifvs == 0:
		pick = ifv
		why = "its first IFV"
	elif tank_ok and tanks == 0:
		pick = Vehicle.Kind.TANK
		why = "its first tank"
	elif tos_due(cmd, team):
		pick = ROLE_TOS
		why = "the TOS, its minute come"
	elif grad_ok and grads < wants_grads and tanks + ifvs >= LINE_PER_BATTERY * grads:
		pick = gk
		why = "a battery behind %d line hulls" % (tanks + ifvs)
	elif tank_ok and (tanks < ifvs or not ifv_ok):
		pick = Vehicle.Kind.TANK
		why = "the line in turn"
	elif ifv_ok:
		pick = ifv
		why = "the line in turn"
	_say(cmd, team, pick, why, tanks, ifvs, grads)
	return pick



static func _say(cmd, team: int, pick: int, why: String, tanks: int, ifvs: int, grads: int) -> void :
	var gid: int = (cmd.game as Object).get_instance_id() if cmd.game != null else 0
	if gid != _said_game:
		_said_game = gid
		_said.clear()
	if int(_said.get(team, -999)) == pick:
		return
	_said[team] = pick
	var what: = "nothing it may make"
	if pick == ROLE_TOS:
		what = "the TOS-1A"
	elif pick >= 0 and pick < Vehicle.ROLE.size():

		var k: int = Faction.hull_for(Game.faction_of(team), pick, 0, true) if pick == Vehicle.Kind.TANK else pick
		what = String(Vehicle.KIND_NAME[k])
	var t: float = float(cmd.economy.match_t(team)) if cmd.economy != null else 0.0
	print("[armourpush] %d:%02d side %d saves for %s (%s; tanks %d, IFVs %d, batteries %d)" % [int(t) / 60, 
		int(t) % 60, team, what, why if why != "" else "-", tanks, ifvs, grads])



static func tos_priced(cmd, team: int) -> Dictionary:
	if not on(team) or not tos_due(cmd, team):
		return {}
	var cost: float = float(cmd._unit_cost(Facility.Kind.FACTORY, Vehicle.Kind.TOS, team))
	if cost <= 0.0:
		return {}
	return {"role": ROLE_TOS, "kind": Vehicle.Kind.TOS, "cost": cost, "trainer": Facility.Kind.FACTORY, "by_name": true}



static func order_by_name(cmd, team: int, pr: Dictionary, hold: float) -> bool:
	if not bool(cmd._order_unit(team, int(pr.get("trainer", Facility.Kind.FACTORY)), int(pr.kind), hold)):
		return false
	if int(pr.kind) == Vehicle.Kind.TOS:
		RtsTos._stat(team, "bought")
		var notes = cmd.get("_last_note")
		if notes is Dictionary:
			notes[team] = "a TOS-1A off the army's jar, for the ground it cannot take"
	var t: float = float(cmd.economy.match_t(team)) if cmd.economy != null else 0.0
	print("[armourpush] %d:%02d side %d orders its %s by name" % [int(t) / 60, int(t) % 60, team, 
		String(Vehicle.KIND_NAME[int(pr.kind)])])
	return true




static func line_mix(team: int, mix: Array) -> Array:
	if not on(team) or ifv_kind(team) < 0:
		return mix
	var out: Array = mix.duplicate()
	for k: int in [Vehicle.Kind.TECHNICAL, Vehicle.Kind.GRAD, Vehicle.Kind.ARTILLERY]:
		if out.size() > k:
			out[k] = 0.0
	return out




static func battery_ok(cmd, team: int) -> bool:
	if not on(team) or ifv_kind(team) < 0:
		return true
	var grads: int = _count(cmd, team, int(cmd.battery_unit(team)))
	return grads == 0 or line(cmd, team) >= LINE_PER_BATTERY * grads



static func share(team: int, s: float) -> float:
	return maxf(s, SHARE) if on(team) and ifv_kind(team) >= 0 else s



static func summary(cmd, team: int) -> String:
	if cmd == null or not on(team) or ifv_kind(team) < 0:
		return ""
	return " push[tanks %d ifv %d bat %d tos %d]" % [_tanks(cmd, team), _count(cmd, team, ifv_kind(team)), 
		_count(cmd, team, int(cmd.battery_unit(team))), _count(cmd, team, Vehicle.Kind.TOS)]
