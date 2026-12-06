class_name HeapTrenchCut
extends RefCounted


















static var old: = UserArgs.args.has("--oldheaptrench")



const CLEAR: = 1.2

const RISE: = 0.7

const OVER: = 0.4


static var remade: = 0
static var remade_us: = 0



static func runs_of(block) -> TrenchRuns:
	if old or block == null or block.arena == null:
		return null
	var r = block.arena.get("runs")
	return r as TrenchRuns if r is TrenchRuns else null




static func hold(runs: TrenchRuns, hs: PackedFloat32Array, ps: PackedVector3Array, nu: int, nv: int) -> bool:
	if runs == null:
		return false
	var n: = (nu + 1) * (nv + 1)
	var d: = PackedFloat32Array()
	d.resize(n)
	var any: = false
	for k in n:
		var s: = runs.sdf(ps[k].x, ps[k].z)
		if s < TrenchRuns.BAND - 0.05:
			d[k] = s
			any = true
		else:
			d[k] = INF
	if not any:
		return false

	var du: = Vector2(ps[1].x - ps[0].x, ps[1].z - ps[0].z).length() if nu > 0 else 0.8
	var dv: = Vector2(ps[nu + 1].x - ps[0].x, ps[nu + 1].z - ps[0].z).length() if nv > 0 else 0.8
	var dd: = sqrt(du * du + dv * dv)
	for j in nv + 1:
		for i in nu + 1:
			var k: = j * (nu + 1) + i
			var m: = d[k]
			if i > 0:
				m = minf(m, d[k - 1] + du)
			if j > 0:
				m = minf(m, d[k - nu - 1] + dv)
				if i > 0:
					m = minf(m, d[k - nu - 2] + dd)
				if i < nu:
					m = minf(m, d[k - nu] + dd)
			d[k] = m
	for j in range(nv, -1, -1):
		for i in range(nu, -1, -1):
			var k: = j * (nu + 1) + i
			var m: = d[k]
			if i < nu:
				m = minf(m, d[k + 1] + du)
			if j < nv:
				m = minf(m, d[k + nu + 1] + dv)
				if i < nu:
					m = minf(m, d[k + nu + 2] + dd)
				if i > 0:
					m = minf(m, d[k + nu] + dd)
			d[k] = m
	var changed: = false
	for k in n:
		var cap: = maxf(d[k] - CLEAR, 0.0) * RISE
		if hs[k] > cap:
			hs[k] = cap
			changed = true
	return changed



static func over(runs: TrenchRuns, at: Vector3) -> bool:
	return runs != null and runs.sdf(at.x, at.z) < OVER



static func on_cut(game: Node, rect: Rect2) -> void :
	if old or game == null:
		return
	var arena = game.get("arena")
	if arena == null or not (arena.get("blocks") is Array):
		return
	var reach: = rect.grow(TrenchRuns.BAND + 0.5)
	for b in arena.blocks:
		if b == null or not is_instance_valid(b) or not (b.get("rubbles") is Array):
			continue
		for r in b.rubbles:
			if r != null and r.has_method(&"remake") and r.on_ground and r.reach.intersects(reach):
				var t0: = Time.get_ticks_usec()
				r.remake(b)
				remade += 1
				remade_us += Time.get_ticks_usec() - t0


	load("res://scripts/world/house_rubble.gd").on_cut(reach)
