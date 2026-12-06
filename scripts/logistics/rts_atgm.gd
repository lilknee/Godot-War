class_name RtsAtgm
extends RefCounted






















static var enabled: = not UserArgs.args.has("--noaiatgm")

const FIRST_AT: = 2
const EACH_MORE: = 3



static func want(cmd, team: int) -> int:
	var n: int = cmd._armour_threat(team)
	var b = cmd.get("brain")
	if b != null and b.has_method("armour_sign") and b.armour_sign(team):
		n = maxi(n, roundi(float(b.armour_believed(team))))
	if n < FIRST_AT:
		return 0
	var cap: = clampi(int(RtsSettings.i().ai_atgm_max), 0, 4)
	return mini(1 + (n - FIRST_AT) / EACH_MORE, cap)



static func have(cmd, team: int) -> int:
	return int(cmd._class_count(team, SoldierClass.Kind.ATGM))\
	+ int(cmd._queued_class(team, SoldierClass.Kind.ATGM))




static func answer(cmd, team: int) -> bool:
	if not enabled or not AtgmTeam.enabled or cmd == null:
		return false
	var w: = want(cmd, team)
	var h: = have(cmd, team)
	if w <= h:
		return false

	if not (cmd._anti_armour_want(team) as Dictionary).is_empty():
		return false
	if not cmd._can_produce(team, Facility.Kind.BARRACKS, SoldierClass.Kind.ATGM):
		return false
	var hold: float = cmd._lorry_hold(team)
	if not cmd._order_unit(team, Facility.Kind.BARRACKS, SoldierClass.Kind.ATGM, hold):
		return false
	var notes = cmd.get("_last_note")
	if notes is Dictionary:
		notes[team] = "a Spike team against their armour: %d of %d" % [h + 1, w]
	return true
