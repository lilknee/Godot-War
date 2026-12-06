class_name TrenchMarkers
extends RefCounted




















const REACH: = 1.6




static func at(cmd, p: Vector3) -> Vector2i:
	var tr = cmd.trench
	if p == Vector3.INF or tr == null or cmd.spectating or not cmd.brush_ready() or TrenchFit.old:
		return TrenchNet.NONE
	var q: = Vector2(p.x, p.z)
	var k: Vector2i = cmd._fit().ground.staked_near(q, REACH)
	if k != TrenchNet.NONE and tr.staked(k):
		return k
	var lk: Vector2i = tr.line_near(q, REACH, false)
	if lk != TrenchNet.NONE and cmd._mine_to_build(lk):
		return lk
	return TrenchNet.NONE




static func hover(cmd) -> void :
	if cmd._stake_hover == TrenchNet.NONE and ( not is_instance_valid(cmd.trench) or cmd.trench.strokes.is_empty()):
		return
	var k: Vector2i = at(cmd, cmd._ground_under_mouse()) if not cmd._strike and cmd._picking == null else TrenchNet.NONE
	if k == cmd._stake_hover:
		return
	var same: bool = k != TrenchNet.NONE and cmd._stake_hover != TrenchNet.NONE and k.x == cmd._stake_hover.x
	cmd._stake_hover = k
	if not same:
		cmd._refresh_ghost()



static func ghost(cmd, v: PackedVector3Array, n: PackedVector3Array, col_out: PackedColorArray, 
		key: Vector2i) -> void :
	var tr = cmd.trench
	var col: Color = CommandLayer.GRID_COL.lightened(0.25)
	if TrenchNet.is_section(key):
		var s: TrenchNet.Stroke = tr.stroke_of(key)
		if s == null:
			return
		var w: = TrenchBrush.width_of(s.kind)
		if not TrenchBrush.is_line(s.kind):
			var m: = s.mid(0)
			tr._push_box(v, n, col_out, Vector3(m.x, 0.12, m.y), Vector3(w, 0.04, w), col)
			return
		for k in s.spans.size():
			if not tr.works.has(TrenchNet.section_key(s.id, k)):
				continue
			var pts: = TrenchBrush.piece(s.line, s.arc, s.spans[k].x, s.spans[k].y)
			for i in pts.size() - 1:
				cmd._ghost_seg(v, n, col_out, pts[i], pts[i + 1], w, col)
	elif TrenchNet.is_line_key(key):
		var L = tr.lines.get(key.x - TrenchNet.LINE_X)
		if L == null:
			return
		for i in (L.line as PackedVector2Array).size() - 1:
			cmd._ghost_seg(v, n, col_out, L.line[i], L.line[i + 1], 0.7, col)



static func open_panel(cmd, key: Vector2i) -> void :
	cmd.selected_men.clear()
	cmd.selected_vehicles.clear()
	cmd._stake_hover = TrenchNet.NONE
	if cmd._site_menu != null:
		cmd._site_menu.open_stake(cmd.game, key, cmd._ground_under_mouse())



static func panel_cancel(key: Vector2i, cmd) -> void :
	var p: Vector3 = cmd._ground_under_mouse()
	var back: int = cmd.cancel_stake(key)
	if cmd._site_menu != null and cmd._site_menu.is_open():
		cmd._site_menu.close()
	var g = cmd.game
	if back >= 0 and p != Vector3.INF and g != null and g.has_method("on_sound"):
		g.on_sound(null, p, Game.Sfx.TALLY, false, -9.0)






static func cancel(cmd, key: Vector2i) -> int:
	var tr = cmd.trench
	if tr == null or not tr.staked(key) or not cmd._mine_to_build(key):
		return -1
	if Net.puppet():
		return 0 if cmd._net_send("cancel_stake", [key]) else -1
	var back: = 0
	if TrenchNet.is_section(key):
		var s: TrenchNet.Stroke = tr.stroke_of(key)
		if s == null:
			return -1
		back = int(cmd._brush_each(s.kind)) * int(tr.unplan_stroke(s.id))
	elif TrenchNet.is_line_key(key):
		var L = tr.lines.get(key.x - TrenchNet.LINE_X)
		if L == null:
			return -1
		back = int(cmd._line_price(L)) * int(tr.unplan_line(L.id))
	else:
		return -1
	if back > 0:
		cmd.refund(back)
	if PlayLog.on:
		PlayLog.note("BUILD", "a staked line taken back, %d supply" % back)
	cmd._refresh_ghost()
	return back



static func refund_of(cmd, key: Vector2i) -> int:
	var tr = cmd.trench
	if tr == null or not tr.staked(key):
		return 0
	if TrenchNet.is_section(key):
		var s: TrenchNet.Stroke = tr.stroke_of(key)
		if s == null:
			return 0
		var left: = 0
		for k in s.spans.size():
			if tr.works.has(TrenchNet.section_key(s.id, k)):
				left += 1
		return int(cmd._brush_each(s.kind)) * left
	if TrenchNet.is_line_key(key):
		var L = tr.lines.get(key.x - TrenchNet.LINE_X)
		if L == null:
			return 0
		var left: = 0
		for k in (L.spans as PackedVector2Array).size():
			if tr.works.has(TrenchNet.line_key(L.id, k)):
				left += 1
		return int(cmd._line_price(L)) * left
	return 0



static func key_cancel(cmd) -> bool:
	if not cmd.build_mode and ( not cmd.selected_men.is_empty() or not cmd.selected_vehicles.is_empty() or cmd.squad_held):
		return false
	var k: = at(cmd, cmd._ground_under_mouse())
	if k == TrenchNet.NONE:
		return false
	return int(cmd.cancel_stake(k)) >= 0




static func press(cmd) -> bool:
	if not cmd.brush_ready() or TrenchFit.old or cmd.spectating:
		return false

	cmd.verb = Squad.Cmd.MOVE
	cmd._unstake_press = cmd.pointer()
	cmd._unstake_path = PackedVector2Array()
	cmd._unstake_at = cmd._ground_under_mouse()
	return true


static func motion(cmd) -> void :
	var path: PackedVector2Array = cmd._unstake_path
	if (cmd.pointer() as Vector2).distance_to(cmd._unstake_press) < cmd._erase_px() and path.is_empty():
		return
	var g: Vector3 = cmd._ground_under_mouse()
	if g == Vector3.INF:
		return
	var p: = Vector2(g.x, g.z)

	var from: Vector3 = cmd._unstake_at
	if path.is_empty() and from != Vector3.INF:
		path.append(Vector2(from.x, from.z))
	if path.is_empty() or path[path.size() - 1].distance_to(p) >= CommandLayer.BRUSH_STEP:
		path.append(p)
		cmd._unstake_path = path
		cmd._refresh_ghost()
	else:
		cmd._unstake_path = path


static func release(cmd) -> void :
	var path: PackedVector2Array = cmd._unstake_path
	cmd._unstake_press = Vector2.INF
	cmd._unstake_path = PackedVector2Array()
	if path.is_empty():
		var k: = at(cmd, cmd._ground_under_mouse())
		if k != TrenchNet.NONE:
			cmd.cancel_stake(k)
	else:
		cmd.erase_stakes(path)
	cmd._refresh_ghost()




static func erase(cmd, path: PackedVector2Array) -> void :
	if Net.puppet():
		cmd._net_send("erase_stakes", [path])
		return
	cmd._brush_erase(path, false)
	for p in TrenchBrush.resample(path, 1.0):
		var lk: Vector2i = cmd.trench.line_near(p, 1.2, false)
		if lk != TrenchNet.NONE and cmd._mine_to_build(lk):
			cmd.cancel_stake(lk)




static func undo(cmd) -> bool:
	var tr = cmd.trench
	if tr == null:
		return false
	if Net.puppet():
		return cmd._net_send("undo_stroke")
	var strokes: Array[int] = tr.last_hand_strokes(cmd.team)
	if strokes.is_empty():
		return false
	var each: = 0
	for id: int in strokes:
		var s: TrenchNet.Stroke = tr.strokes[id]
		each += int(cmd._brush_each(s.kind)) * int(tr.unplan_stroke(id))
	if each > 0:
		cmd.refund(each)
	cmd._refresh_ghost()
	return true



static func can_undo(cmd) -> bool:
	return cmd.trench != null and not (cmd.trench.last_hand_strokes(cmd.team) as Array).is_empty()






static func ghost_gap(cmd, v: PackedVector3Array, n: PackedVector3Array, col_out: PackedColorArray, 
		dense: PackedVector2Array, i: int, along: bool) -> void :
	if along:
		cmd._ghost_seg(v, n, col_out, dense[i], dense[i + 1], 0.45, CommandLayer.GHOST_ALONG)
	elif i % 4 < 2:
		cmd._ghost_seg(v, n, col_out, dense[i], dense[i + 1], 0.3, CommandLayer.GHOST_GAP)




static func ghost_facing(cmd, v: PackedVector3Array, n: PackedVector3Array, col_out: PackedColorArray, 
		dense: PackedVector2Array, w: float) -> void :
	var front: Vector2 = cmd._brush_front()
	var keep: PackedByteArray = cmd._brush_keep
	var every: = 16
	var i: = every / 2
	while i < dense.size() - 1:
		if keep[i] == 1:
			var t: = (dense[i + 1] - dense[i - 1]).normalized()
			var nrm: = Vector2( - t.y, t.x)
			if nrm.dot(front) < 0.0:
				nrm = - nrm
			var a: = dense[i] + nrm * (w * 0.5 + 0.25)
			cmd._ghost_seg(v, n, col_out, a, a + nrm * 0.8, 0.16, CommandLayer.GHOST_FACE)
		i += every




static func draw_gaps(cmd) -> void :
	cmd._brush_gaps_shown = false
	var gaps: Array = cmd._brush_gaps
	var g = cmd.game
	if not cmd.build_mode or not cmd._dragging or cmd._erasing or gaps.is_empty() or g == null\
	or cmd.tool != CommandLayer.Tool.TRENCH or not cmd.brush_ready():
		return
	var cam: Camera3D = g.view_camera()
	if cam == null:
		return
	var canvas: Control = cmd._ui_overlay
	Dossier.type()
	var seen: = {}
	var drawn: = 0
	for gap: Dictionary in gaps:
		var why: String = gap.why
		var p2: Vector2 = gap.at
		if why == "" or drawn >= 5:
			continue
		var cell: = Vector2i(floori(p2.x / 24.0), floori(p2.y / 24.0))
		if seen.get(cell, "") == why:
			continue
		seen[cell] = why
		var w3: = Vector3(p2.x, 0.1, p2.y)
		if cam.is_position_behind(w3):
			continue
		var sp: = cam.unproject_position(w3)
		var w: = Dossier.width(Dossier.caps_font, why, 10)
		var p: = Vector2(sp.x - w * 0.5, sp.y - 12.0).round()
		canvas.draw_rect(Rect2(p + Vector2(-7.0, -12.0), Vector2(w + 14.0, 17.0)), Color(0.0, 0.0, 0.0, 0.5))
		Dossier.words(canvas, Dossier.caps_font, p, why, 10, Color(1.0, 0.82, 0.62, 0.95))
		drawn += 1
		cmd._brush_gaps_shown = true




static func in_call(cmd, ids: Array[int]) -> bool:
	var g = cmd.game
	var st: TrenchNet.Stroke = cmd.trench.strokes.get(ids[0])
	if st == null or g == null:
		return true
	var a: = st.mid(0)
	var b: = st.mid(st.spans.size() - 1)
	var r2: float = TrenchNet.DIG_CALL * TrenchNet.DIG_CALL
	var team: int = cmd.team
	for s: Soldier in g.soldiers:
		if s.team != team or s.dead or s.downed:
			continue
		var q: = Vector2(s.global_position.x, s.global_position.z)
		if q.distance_squared_to(a) < r2 or q.distance_squared_to(b) < r2:
			return true
	for v in g.vehicles:
		if is_instance_valid(v) and v.team == team and not v.dead and v.is_digger():
			return true
	return false





static func crew(cmd, ids: Array[int]) -> void :
	if ids.is_empty() or (cmd.selected_men as Array).is_empty():
		return
	cmd._prune_selection()
	var lo: = Vector2(INF, INF)
	var hi: = Vector2( - INF, - INF)
	for id in ids:
		var st: TrenchNet.Stroke = cmd.trench.strokes.get(id)
		if st == null:
			continue
		for k in st.spans.size():
			var m: = st.mid(k)
			lo = Vector2(minf(lo.x, m.x), minf(lo.y, m.y))
			hi = Vector2(maxf(hi.x, m.x), maxf(hi.y, m.y))
	if lo.x == INF:
		return
	var c: = (lo + hi) * 0.5
	var p: = Vector3(c.x, 0.0, c.y)
	var radius: = maxf((hi - lo).length() * 0.5 + 3.0, 6.0)
	var sent: Array = []
	cmd._squads_to_work(cmd.selected_men, p)
	for m in cmd.selected_men:
		if is_instance_valid(m) and cmd._can_crew(m):
			m.order_build_at(p, radius)
			sent.append(m)
	if not sent.is_empty():
		cmd._radio_from(sent[0])
	cmd._log_crew(sent, p, "sent to dig what was drawn")
