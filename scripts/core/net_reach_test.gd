class_name NetReachTest
extends RefCounted













static func report(_game: Node, r: Dictionary) -> void :
	if not Net.is_client():
		return
	r["reach"] = reach()




static func reach() -> Array:
	return [IndirectReach.k, MortarBomb.max_range(), GradLauncher.max_range(), 
		TosLauncher.tos_max_range(), HeavyArtilleryLauncher.heavy_max_range()]



static func finish(last: Dictionary) -> int:
	var j = last.get("reach")
	if not (j is Array) or (j as Array).size() != 5:
		print("[nettest] SKIP  the guns' reach on the joiner: no report of it")
		return 0
	var h: = reach()
	var same: = true
	for i in 5:
		same = same and absf(float(j[i]) - float(h[i])) < 0.01
	print("[nettest] %s  the guns' reach on the joiner is the host's: x%.0f, mortar %d, Grad %d, TOS %d, gun %d m (host x%.0f, %d, %d, %d, %d)"
		%["PASS" if same else "FAIL", float(j[0]), int(j[1]), int(j[2]), int(j[3]), int(j[4]), 
			float(h[0]), int(h[1]), int(h[2]), int(h[3]), int(h[4])])
	return 0 if same else 1
