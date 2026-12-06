class_name ExpOpening
extends RefCounted

























const KIT: = "his_opening"


static func on(team: int) -> bool:
	return ExpGeneral.has(team, KIT)





static func holds_men(econ, team: int, all_men: int) -> bool:
	if not on(team) or econ == null:
		return false
	if econ.net.fobs_owned(team) >= 2 or econ.cmd._unbuilt(team) > 0:
		return false

	if econ.match_t(team) > HOLD_MAX_S:
		return false
	return all_men >= RtsSettings.i().ai_min_men



const HOLD_MAX_S: = 150.0



static func first_forward(econ, team: int) -> Fob:
	var cmd = econ.cmd
	var net = econ.net
	var best: Fob = null
	var bp: = - INF
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0 or f.post\
		or net.is_main_fob(f) or not net.is_live(f):
			continue
		var pr: float = cmd._hub_proj(team, f.global_position)
		if pr > bp:
			bp = pr
			best = f
	return best



static func barracks_by(net, team: int, f: Fob) -> bool:
	for fac in net.facilities:
		if is_instance_valid(fac) and fac.team == team and fac.kind == Facility.Kind.BARRACKS and fac.hp > 0.0\
		and Vector2(fac.global_position.x - f.global_position.x, 
				fac.global_position.z - f.global_position.z).length() <= Facility.NEAR_BASE + 12.0:
			return true
	return false




static func barracks(econ, team: int, p, floor: float, income: float) -> String:
	if not on(team) or econ == null:
		return ""
	var cmd = econ.cmd
	var net = econ.net

	if net.facility_count(team, Facility.Kind.BARRACKS) != 1 or cmd._staking(team, Facility.Kind.BARRACKS):
		return ""
	var fwd: = first_forward(econ, team)
	if fwd == null or barracks_by(net, team, fwd):
		return ""
	if econ.sheds._fought(team, fwd):
		return ""
	var cost: float = float(Facility.cost(Facility.Kind.BARRACKS))
	if net.balance(team) >= cost + floor + p.reserve:
		if cmd._place_facility(team, Facility.Kind.BARRACKS, p, fwd):
			econ._count(team, "his barracks forward")
			if cmd.game.get("_log") == true:
				print("[opening] %s a barracks by its forward base at (%.0f,%.0f)" % [Game.TEAM_NAME[team], 
					fwd.global_position.x, fwd.global_position.z])
			return "his barracks forward"
		return ""
	if econ._within(team, cost + p.reserve, floor, income, 2.0):
		return "save:his barracks forward"
	return ""
