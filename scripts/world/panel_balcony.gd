class_name PanelBalcony
extends RefCounted

































static var old: = UserArgs.args.has("--oldbalconies")

const TOUGH: = 1.6

const WAR_GONE: = 0.05

const APRON_H: = 1.0
const APRON_T: = 0.045
const BAR: = 0.045
const RAIL: = 0.04


const PAINT: = [Color(0.8, 0.88, 0.92), Color(0.76, 0.86, 0.78), Color(0.95, 0.86, 0.66), Color(1.0, 1.0, 1.0), 
	Color(0.66, 0.74, 0.8)]



static func place(L: PanelLayout, s: int, k: int, side: int) -> Array:
	var sec: = L.sections[s]
	var uc: = sec.u0 + (PanelLayout.WINDOW_PITCH * 1.5 if side == 0 else PanelLayout.WINDOW_PITCH * 3.5)
	var v0: = PanelLayout.DEPTH + PanelLayout.FACADE_T * 0.5
	return [uc, v0, v0 + PanelLayout.BALCONY_D, L.floor_y(k)]



static func box(L: PanelLayout, s: int, k: int, side: int) -> AABB:
	var pl: = place(L, s, k, side)
	var hw: = PanelLayout.BALCONY_W * 0.5
	var a: = L.to_world(float(pl[0]) - hw, float(pl[1]), float(pl[3]) - 0.15)
	var b: = L.to_world(float(pl[0]) + hw, float(pl[2]), float(pl[3]) + APRON_H)
	var lo: = Vector3(minf(a.x, b.x), minf(a.y, b.y), minf(a.z, b.z))
	var hi: = Vector3(maxf(a.x, b.x), maxf(a.y, b.y), maxf(a.z, b.z))
	return AABB(lo, hi - lo)


static func _dice(L: PanelLayout, s: int, k: int, side: int, salt: int) -> float:
	return PanelLayout.win_hash(L.seed ^ (81 + salt * 499), 7 + salt, s * 2 + side, k)



static func gone_before(L: PanelLayout, s: int, k: int, side: int) -> bool:
	return L.war > 0 and _dice(L, s, k, side, 9) < WAR_GONE * float(L.war)



static func draw(pm: PanelMesh, B, s: int, k: int, side: int) -> void :
	var L: PanelLayout = B.layout
	var pl: = place(L, s, k, side)
	var uc: float = pl[0]
	var v0: float = pl[1]
	var v1: float = pl[2]
	var y: float = pl[3]
	var hw: = PanelLayout.BALCONY_W * 0.5
	var out: = L.v_dir()
	var along: = L.u_dir()
	var dice: = PanelLayout.win_hash(L.seed ^ 81, 7, s * 2 + side, k)
	var glazed: = dice < L.glazed_share
	var sec: = L.sections[s]
	var above: bool = k + 1 < L.storeys and k + 1 < sec.balcony.size() and sec.balcony[k + 1][side]\
	and B.balcony_alive(s, k + 1, side)


	var slab: = pm.local_box(uc - hw, v0, uc + hw, v1, y - 0.15, y)
	var slab_kind: = PanelSkin.Sheet.SLAB_A if (s + k + side) % 2 == 0 else PanelSkin.Sheet.SLAB_B
	var edge: = Color.WHITE
	pm.box_face(slab, Vector3.UP, PanelMesh.K_CONCRETE, 0, Color(0.86, 0.85, 0.82), PanelMesh.FRESH if (glazed or above) else 1.0)
	pm.box_face(slab, Vector3.DOWN, PanelMesh.K_SHEET, slab_kind, edge, 1.0)
	for d: Vector3 in [out, along, - along]:
		pm.box_face(slab, d, PanelMesh.K_SHEET, slab_kind, edge, 1.0)

	var built: = int(PanelLayout.win_hash(L.seed ^ 119, 3, 1, 1) * 100.0)
	var sheet: = -1
	var tint: = Color(0.8, 0.79, 0.76)
	if built >= 70:
		sheet = PanelSkin.Sheet.RED_IRON
		tint = Color.WHITE
	elif built >= 35:
		sheet = PanelSkin.Sheet.WHITE_IRON
		tint = PAINT[(L.seed >> 9) % PAINT.size()]
	var own: = _dice(L, s, k, side, 3)
	if own < 0.17:
		var pick: = int(own * 1000.0) % 4
		sheet = [PanelSkin.Sheet.BOARDS, PanelSkin.Sheet.RED_IRON, PanelSkin.Sheet.WHITE_IRON, PanelSkin.Sheet.BOARDS][pick]
		tint = PAINT[int(own * 7919.0) % PAINT.size()] if sheet == PanelSkin.Sheet.WHITE_IRON else Color.WHITE
	if sheet < 0:

		sheet = PanelSkin.Sheet.PANEL_A if (s + k * 3 + side) % 3 != 0 else PanelSkin.Sheet.PANEL_B
		tint = Color.WHITE
	var kind: = PanelMesh.K_SHEET
	var sv: = sheet
	var front: = pm.local_box(uc - hw, v1 - APRON_T, uc + hw, v1, y, y + APRON_H)
	var end_lo: = pm.local_box(uc - hw, v0, uc - hw + APRON_T, v1 - APRON_T, y, y + APRON_H)
	var end_hi: = pm.local_box(uc + hw - APRON_T, v0, uc + hw, v1 - APRON_T, y, y + APRON_H)

	for d: Vector3 in [out, - out, along, - along]:
		pm.box_face(front, d, kind, sv, tint, 1.0)
	pm.box_face(end_lo, - along, kind, sv, tint, 1.0)
	pm.box_face(end_lo, along, kind, sv, tint, 1.0)
	pm.box_face(end_hi, along, kind, sv, tint, 1.0)
	pm.box_face(end_hi, - along, kind, sv, tint, 1.0)

	var steel: = Color(0.34, 0.33, 0.32)
	var ry0: = y + APRON_H
	var ry1: = ry0 + RAIL
	var rails: = [
		pm.local_box(uc - hw - 0.01, v1 - APRON_T - 0.01, uc + hw + 0.01, v1 + 0.01, ry0, ry1), 
		pm.local_box(uc - hw - 0.01, v0, uc - hw + APRON_T + 0.01, v1 - APRON_T - 0.01, ry0, ry1), 
		pm.local_box(uc + hw - APRON_T - 0.01, v0, uc + hw + 0.01, v1 - APRON_T - 0.01, ry0, ry1), 
	]
	for i in rails.size():
		var r: AABB = rails[i]
		pm.box_face(r, Vector3.UP, PanelMesh.K_STEEL, 0, steel, 1.0)
		if i == 0:
			for d: Vector3 in [out, - out, along, - along]:
				pm.box_face(r, d, PanelMesh.K_STEEL, 0, steel, 1.0)
		else:
			pm.box_face(r, along, PanelMesh.K_STEEL, 0, steel, 1.0)
			pm.box_face(r, - along, PanelMesh.K_STEEL, 0, steel, 1.0)
	if not glazed:

		if _dice(L, s, k, side, 5) < 0.45:
			var cu: = uc + (hw - 0.55) * (1.0 if _dice(L, s, k, side, 6) < 0.5 else -1.0)
			var crate: = pm.local_box(cu - 0.32, v0 + 0.04, cu + 0.32, v0 + 0.46, y, y + 0.55 + 0.3 * _dice(L, s, k, side, 7))
			pm.solid(crate.position, crate.end, PanelMesh.K_JOINERY, Color(0.38, 0.3, 0.22), 1.0, 63 & ~ 8)
		return


	var top_y: = y + PanelLayout.STOREY_H - 0.16
	var paint: Color = PanelMesh.FRAME_PAINT[(s * 3 + k + side) % PanelMesh.FRAME_PAINT.size()]
	if _dice(L, s, k, side, 4) < 0.6:
		paint = Color(0.78, 0.78, 0.76)
	var fy0: = ry1
	var transom: = _dice(L, s, k, side, 2) < 0.55
	var ty: = top_y - 0.5

	var keep: = clampf(0.5 + L.glass_share * 1.3 - 0.12 * float(L.war), 0.15, 0.92)

	var fv: = v1 - APRON_T * 0.5

	var runs: = [
		[Vector2(uc - hw + BAR * 0.5, fv), Vector2(uc + hw - BAR * 0.5, fv), 4], 
		[Vector2(uc - hw + APRON_T * 0.5, v0 + 0.02), Vector2(uc - hw + APRON_T * 0.5, fv - BAR), 1], 
		[Vector2(uc + hw - APRON_T * 0.5, v0 + 0.02), Vector2(uc + hw - APRON_T * 0.5, fv - BAR), 1], 
	]
	var hb: = BAR * 0.5
	for ri in runs.size():
		var a: Vector2 = runs[ri][0]
		var b: Vector2 = runs[ri][1]
		var n: int = runs[ri][2]
		var is_front: = ri == 0
		var face_d: Vector3 = out if is_front else (along * (-1.0 if ri == 1 else 1.0))

		var levels: = [[fy0, fy0 + BAR], [top_y - BAR, top_y]]
		if transom:
			levels.append([ty - hb, ty + hb])
		for li in levels.size():
			var lv: Array = levels[li]


			var thin: = hb - (0.006 if li == 2 else 0.0)


			var reach: = hb - (0.006 if li == 2 else 0.0)
			var rb: = pm.local_box(minf(a.x, b.x) - (reach if is_front else thin), minf(a.y, b.y) - (thin if is_front else reach), 
				maxf(a.x, b.x) + (reach if is_front else thin), maxf(a.y, b.y) + (thin if is_front else reach), 
				float(lv[0]), float(lv[1]))
			pm.box_face(rb, face_d, PanelMesh.K_JOINERY, 0, paint, 1.0)
			pm.box_face(rb, - face_d, PanelMesh.K_JOINERY, 0, paint, 1.0)
			pm.box_face(rb, Vector3.UP, PanelMesh.K_JOINERY, 0, paint, PanelMesh.FRESH)
			if is_front and li != 2:
				pm.box_face(rb, along, PanelMesh.K_JOINERY, 0, paint, 1.0)
				pm.box_face(rb, - along, PanelMesh.K_JOINERY, 0, paint, 1.0)

		for j in n + 1:
			if not is_front and j == n:
				continue
			var q: = a.lerp(b, float(j) / float(n))
			var post: = pm.local_box(q.x - hb, q.y - hb, q.x + hb, q.y + hb, fy0 + BAR, top_y - BAR)

			pm.solid(post.position, post.end, PanelMesh.K_JOINERY, paint, 1.0, 63 & ~ 12)

		for j in n:
			var q0: = a.lerp(b, float(j) / float(n))
			var q1: = a.lerp(b, float(j + 1) / float(n))
			var spans: = [[fy0 + BAR, (ty - hb) if transom else (top_y - BAR)]]
			if transom:
				spans.append([ty + hb, top_y - BAR])
			for si in spans.size():
				var h: = PanelLayout.win_hash(L.seed ^ 1697, ri * 8 + j + si * 4, s * 2 + side, k)
				if h > keep:
					continue
				var pane: = pm.local_box(minf(q0.x, q1.x) + (hb if is_front else -0.004), 
					minf(q0.y, q1.y) + (-0.004 if is_front else hb), 
					maxf(q0.x, q1.x) - (hb if is_front else -0.004), 
					maxf(q0.y, q1.y) - (-0.004 if is_front else hb), float(spans[si][0]), float(spans[si][1]))
				if h < 0.07:

					pm.box_face(pane, face_d, PanelMesh.K_SHEET, PanelSkin.Sheet.BOARDS, Color.WHITE, 1.0)
					pm.box_face(pane, - face_d, PanelMesh.K_SHEET, PanelSkin.Sheet.BOARDS, Color.WHITE, PanelMesh.FRESH)
				else:
					pm.box_face(pane, face_d, PanelMesh.K_GLASS, 0, Color.WHITE, 0.0)
					pm.box_face(pane, - face_d, PanelMesh.K_GLASS, 0, Color.WHITE, 0.0)

	if not above:
		var roof: = pm.local_box(uc - hw - 0.06, v0, uc + hw + 0.06, v1 + 0.1, top_y, top_y + 0.05)
		pm.box_face(roof, Vector3.UP, PanelMesh.K_SHEET, PanelSkin.Sheet.WHITE_IRON, Color(0.62, 0.62, 0.62), 1.0)
		pm.box_face(roof, Vector3.DOWN, PanelMesh.K_STEEL, 0, steel, PanelMesh.FRESH)
		for d: Vector3 in [out, along, - along]:
			pm.box_face(roof, d, PanelMesh.K_STEEL, 0, steel, 1.0)



static func stub(pm: PanelMesh, B, s: int, k: int, side: int) -> void :
	var L: PanelLayout = B.layout
	var pl: = place(L, s, k, side)
	var uc: float = pl[0]
	var v0: float = pl[1]
	var y: float = pl[3]
	var hw: = PanelLayout.BALCONY_W * 0.5
	var out: = L.v_dir()
	var n: = 5
	for j in n:
		var h: = _dice(L, s, k, side, 20 + j)
		var u0: = lerpf(uc - hw, uc + hw, float(j) / float(n))
		var u1: = lerpf(uc - hw, uc + hw, float(j + 1) / float(n))
		var reach: = 0.05 + 0.26 * h * h
		var tooth: = pm.local_box(u0, v0, u1, v0 + reach, y - 0.15 + 0.03 * h, y - 0.02 * (1.0 - h))
		pm.solid(tooth.position, tooth.end, PanelMesh.K_BREAK, Color.WHITE, PanelMesh.FRESH, 63)

		if h > 0.35:
			var bu: = lerpf(u0, u1, 0.5)
			var bar: = pm.local_box(bu - 0.012, v0 + reach, bu + 0.012, v0 + reach + 0.18 + 0.3 * h, y - 0.09, y - 0.066)
			pm.box_face(bar, Vector3.UP, PanelMesh.K_STEEL, 0, Color(0.42, 0.24, 0.16), 1.0)
			pm.box_face(bar, out, PanelMesh.K_STEEL, 0, Color(0.42, 0.24, 0.16), 1.0)
			pm.box_face(bar, L.u_dir(), PanelMesh.K_STEEL, 0, Color(0.42, 0.24, 0.16), 1.0)
			pm.box_face(bar, - L.u_dir(), PanelMesh.K_STEEL, 0, Color(0.42, 0.24, 0.16), 1.0)
