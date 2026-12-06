class_name NetHillTest
extends RefCounted












static var on: = UserArgs.args.has("--nettest-hillbase")
static var _t: = 0.0
static var _done: = false



static func host_tick(game: Node, delta: float) -> void :
	if not on or _done:
		return
	_t += delta
	if _t < 6.0:
		return
	_done = true
	var sn: SupplyNet = game.supply
	if sn == null or not Terraces.on or game.trench == null:
		print("[nettest] FAIL  hill base: no rock or no supply net on this map")
		return
	var ts: TerraceSet = Terraces.cur
	var gate: Vector3 = sn.gates[0] if sn.gates.size() > 0 else Vector3.ZERO
	var best: = Vector3.INF
	var top: TerraceSet.Terrace = null
	for t: TerraceSet.Terrace in ts.terraces:
		var y: = t.bounds.position.y
		while y < t.bounds.end.y:
			var x: = t.bounds.position.x
			while x < t.bounds.end.x:
				var p: = Vector3(x, 0.0, y)
				x += 8.0
				if ts.terrace_at(Vector2(p.x, p.z)) != t or not ts.top_roomy(Vector2(p.x, p.z)):
					continue
				if best != Vector3.INF and p.distance_to(gate) >= best.distance_to(gate):
					continue
				if sn.placement_error(p, 0, true, true) == "":
					best = p
					top = t
			y += 8.0
	if top == null:
		print("[nettest] FAIL  hill base: no top on this map takes a base")
		return
	sn.credit(0, 5000.0)
	var f: Fob = sn.build_fob(best, 0, true)
	if f == null:
		print("[nettest] FAIL  hill base: refused at (%.0f, %.0f): %s" % [best.x, best.z, 
			sn.placement_error(best, 0, true, true)])
		return
	if not f.built:
		var done: = [f.site_cell]
		NetWorks.root(game, game.trench.finish_works.bind(done), [NetWorks.Ev.DONE, done])
	var ok_y: = absf(f.global_position.y - top.top_y()) < 0.05
	print("[nettest] %s  hill base: side 0's base on terrace %d at (%.0f, %.0f), y %.2f of the top's %.2f, built %s" % [
		"PASS" if ok_y and f.built else "FAIL", top.id, best.x, best.z, f.global_position.y, top.top_y(), f.built])
	var link: Dictionary = sn.links.get(f.get_instance_id(), {})
	var roads: Array = link.get("roads", [])
	var over: = 0
	for r in roads:
		var a: Vector2 = r.a
		var b: Vector2 = r.b
		var n: = maxi(1, int(ceil(a.distance_to(b))))
		var prev: = ts.y_at(a)
		for i in range(1, n + 1):
			var yy: = ts.y_at(a.lerp(b, float(i) / float(n)))
			if absf(yy - prev) > Vehicle.FACE_STEP:
				over += 1
			prev = yy
	print("[nettest] %s  hill base: its road %d pieces, %d metres of it over a face" % [
		"PASS" if not roads.is_empty() and over == 0 else "FAIL", roads.size(), over])

	var shed: Facility = null
	for r2: float in [26.0, 32.0, 40.0]:
		for k in 16:
			var q: Vector3 = f.global_position + Vector3(cos(TAU * float(k) / 16.0), 0.0, sin(TAU * float(k) / 16.0)) * float(r2)
			q.y = 0.0
			if Facility.placement_error(game, q, 0, Facility.Kind.BARRACKS) == ""\
			and SupplyNet.ground_y(q) > 0.1:
				shed = sn.build_facility(q, 0, Facility.Kind.BARRACKS) if sn.has_method("build_facility") else null
				break
		if shed != null:
			break
	if shed == null:
		print("[nettest] info  hill base: no barracks ground on that top")
		return
	if not shed.built and shed.get("site_cell") != null:
		var done2: = [shed.site_cell]
		NetWorks.root(game, game.trench.finish_works.bind(done2), [NetWorks.Ev.DONE, done2])
	print("[nettest] %s  hill base: a barracks beside it on the top, y %.2f, built %s" % [
		"PASS" if absf(shed.global_position.y - top.top_y()) < 0.05 else "FAIL", shed.global_position.y, shed.built])
