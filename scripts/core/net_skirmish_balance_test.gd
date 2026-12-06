class_name NetSkirmishBalanceTest
extends RefCounted












const SB: = preload("res://scripts/modes/skirmish_balance.gd")



static func report(game: Node, r: Dictionary) -> void :
	if not Net.is_client():
		return
	r["skbal"] = read(game)
	r["skbal3"] = read3()




static func read3() -> Array:
	return [1 if SB.list3_on() else 0, SB.gun_rounds(12), TosLauncher.tos_max_range(), SB.atgm_hit(0.7), 
		SB.grad_rearm_k(), SB.grad_reach_k(), SB.grad_spread_k()]




static func read(game: Node) -> Array:
	var cut: = 0
	var cut_lo: = 0.0
	var cut_hi: = 0.0
	var rest: = 0
	var rest_lo: = 0.0
	var rest_hi: = 0.0
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.get("heli") != null:
			continue
		var e: float = FogEyes.hull(v)
		if v.is_tank() or v.is_ifv():
			cut_lo = e if cut == 0 else minf(cut_lo, e)
			cut_hi = maxf(cut_hi, e)
			cut += 1
		else:
			rest_lo = e if rest == 0 else minf(rest_lo, e)
			rest_hi = maxf(rest_hi, e)
			rest += 1
	return [1 if SB.on else 0, Vehicle.tow_reach(), cut, cut_lo, cut_hi, rest, rest_lo, rest_hi]



static func finish(game: Node, last: Dictionary) -> int:
	var j = last.get("skbal")
	if not (j is Array) or (j as Array).size() != 8:
		print("[nettest] SKIP  the skirmish's balance on the joiner: no report of it")
		return 0
	var h: = read(game)
	var skirmish: bool = game.cfg != null and game.cfg.mode == MatchConfig.Mode.RTS
	var want_on: bool = skirmish and SB.allowed
	var k: = SB.SIGHT_K if want_on else 1.0
	var same: = int(j[0]) == int(h[0]) and int(h[0]) == (1 if want_on else 0)\
	and absf(float(j[1]) - float(h[1])) < 0.01

	var eyes: = (int(j[2]) == 0 or (absf(float(j[3]) - FogEyes.HULL * k) < 0.01 and absf(float(j[4]) - FogEyes.HULL * k) < 0.01))\
	and (int(j[5]) == 0 or (absf(float(j[6]) - FogEyes.HULL) < 0.01 and absf(float(j[7]) - FogEyes.HULL) < 0.01))
	print("[nettest] %s  SKIRMISH BALANCE: the joiner's is the host's: %s, the missile %d m, %d tanks and IFVs seeing %.1f-%.1f m, %d other hulls %.1f-%.1f m (host %s, %d m; %s wanted in %s)"
		%["PASS" if same and eyes else "FAIL", "ON" if int(j[0]) == 1 else "off", int(j[1]), int(j[2]), float(j[3]), float(j[4]), 
			int(j[5]), float(j[6]), float(j[7]), "ON" if int(h[0]) == 1 else "off", int(h[1]), 
			"ON" if want_on else "off", MatchConfig.MODE_NAME[game.cfg.mode] if game.cfg != null else "?"])
	var fails: = 0 if same and eyes else 1

	var j3 = last.get("skbal3")
	if j3 is Array and (j3 as Array).size() == 7:
		var h3: = read3()
		var alike: = true
		for i in 7:
			alike = alike and absf(float(j3[i]) - float(h3[i])) < 0.01
		var want3: bool = want_on and SB.list3
		alike = alike and int(h3[0]) == (1 if want3 else 0)
		print("[nettest] %s  THE BALANCE LIST OF 11-26: the joiner's is the host's: %s, the M119 %d rounds, the TOS %d m, the ATGM %d%%, the Grad re-arm x%.1f reach x%.2f spread x%.2f (host %s)"
			%["PASS" if alike else "FAIL", "ON" if int(j3[0]) == 1 else "off", int(j3[1]), int(j3[2]), 
				int(round(float(j3[3]) * 100.0)), float(j3[4]), float(j3[5]), float(j3[6]), "ON" if int(h3[0]) == 1 else "off"])
		if not alike:
			fails += 1
	return fails
