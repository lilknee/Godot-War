class_name RubbleHeadroom
extends RefCounted


















static var old: = UserArgs.args.has("--oldheapheadroom")


const HEAD_ROOM: = 1.72 + PanelLayout.SLAB_T + 0.2

const REACH: = 0.7

const RISE: = 0.7




static func caps(block, s: int, k0: int, base: float) -> Array:
	var out: = [INF, INF]
	if old:
		return out
	var L: PanelLayout = block.layout
	for i in 2:
		var t: = s - 1 if i == 0 else s + 1
		if t < 0 or t >= L.sections.size():
			continue


		for kk in range(k0 + 1, block.storeys + 1):
			if block.cell[block.chunk_index(t, kk)] != 0:
				out[i] = maxf(L.floor_y(kk) - PanelLayout.SLAB_T - HEAD_ROOM - base, 0.0)
				break
	return out




static func hold(h: float, c: Array, u: float, v: float, u0: float, u1: float) -> float:
	var dv: = maxf(maxf( - v, v - PanelLayout.DEPTH), 0.0)
	if float(c[0]) < INF:
		var d: = Vector2(maxf(u - u0, 0.0), dv).length() - REACH
		h = minf(h, float(c[0]) + maxf(d, 0.0) * RISE)
	if float(c[1]) < INF:
		var d: = Vector2(maxf(u1 - u, 0.0), dv).length() - REACH
		h = minf(h, float(c[1]) + maxf(d, 0.0) * RISE)
	return h
