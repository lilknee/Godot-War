class_name CommandRows
extends RefCounted



























const DIRECT: = preload("res://scripts/ai/direct_control.gd")
const DIRECT_PLAN: = preload("res://scripts/ui/direct_plan.gd")
const BORROWED: = preload("res://scripts/ui/borrowed_hand.gd")

const PAD_X: = 10.0
const CHIP_H: = 22.0
const TILE_H: = 34.0
const GAP: = 3.0
const CELL_GAP: = 5.0


const ROCKET: = 90

const KIND_CHIP: = 0
const KIND_TILE: = 1

const ROWS: = [
	[KIND_CHIP, [StanceMenu.POST_AUTO, StanceMenu.POST_CROUCH, StanceMenu.POST_PRONE]], 
	[KIND_CHIP, [StanceMenu.FIRE_FREE, StanceMenu.FIRE_HOLD]], 
	[KIND_TILE, [StanceMenu.THROW_SMOKE, StanceMenu.THROW_NADE, ROCKET]], 
	[KIND_TILE, [StanceMenu.BREACH, StanceMenu.BLOW, SoldierBrain.Stance.DEFEND, StanceMenu.BOUND]], 
]

const WIDTH: = {StanceMenu.BREACH: 92.0, StanceMenu.BLOW: 64.0, SoldierBrain.Stance.DEFEND: 56.0, StanceMenu.BOUND: 53.0}

const UNIT_ROWS: = [SoldierBrain.Stance.AMBUSH, StanceMenu.GUN_OFF, StanceMenu.SET_UP, StanceMenu.PACK_UP, 
	StanceMenu.STEALTH, StanceMenu.OPEN_FIRE, StanceMenu.SCOPE, StanceMenu.MOUNT_TOP, StanceMenu.GET_OFF_TOP, 
	StanceMenu.DRONE, StanceMenu.RECALL]

const POSTURES: = [0, 2, 3]

const WORD: = {
	15: "AUTO", 17: "CROUCH", 18: "PRONE", 19: "FIRE FREE", 21: "HOLD FIRE", 
	11: "SMOKE", 12: "GRENADE", 90: "ROCKET", 24: "CLEAR BUILDING", 25: "BLOW WALL", 1: "SECURE", 26: "BOUND", 
	2: "AMBUSH", 3: "OFF GUN", 4: "SET UP", 5: "PACK UP", 6: "STEALTH", 7: "OPEN FIRE", 8: "SCOPE", 
	30: "POP SMOKE", 31: "SHELL", 32: "CEASE FIRE", 33: "MOUNT ON TOP", 34: "GET OFF", 35: "DRONE", 36: "RECALL"}
const SHORT: = {24: "BREACH", 33: "ON TOP"}


const TOOL_TILE: = {0: StanceMenu.THROW_SMOKE, 1: StanceMenu.THROW_NADE, DIRECT_PLAN.BREACH: StanceMenu.BREACH, 
	DIRECT_PLAN.BLOW: StanceMenu.BLOW, DIRECT_PLAN.BOUND: StanceMenu.BOUND, DIRECT_PLAN.ROCKET: ROCKET}


static func height(st: Dictionary) -> float:
	if st.has("hull"):
		return TILE_H
	if st.has("only"):
		return CHIP_H
	var h: = CHIP_H * 2.0 + TILE_H * 2.0 + GAP * 3.0
	if not (st.get("unit", []) as Array).is_empty():
		h += GAP + CHIP_H
	return h





static func state_of(cl) -> Dictionary:
	if not CommandLayout.on or not SoldierBrain.orders_on or not DIRECT.on or cl.build_mode or cl.spectating or cl.game == null:
		return {}
	var c = cl.game.get("campaign")
	if c != null and is_instance_valid(c):
		var cmap = c.get("map")
		if cmap != null and is_instance_valid(cmap) and cmap.shown():
			return {}
	if cl.selected_men.is_empty():
		return _hull_state(cl)
	var w: Dictionary = cl.wheel_rows()
	if (w.inner as Array).is_empty():


		if (cl.launchers_on_top() as Array).is_empty():
			return {}
		return {"only": [StanceMenu.GET_OFF_TOP], "offered": {StanceMenu.GET_OFF_TOP: true}, "lit": {}, "off": {}, 
			"left": {}, "unit": [], "post": -2, "rule": -2}
	var offered: = {}
	for id in w.inner:
		offered[int(id)] = true
	var unit: Array = []
	for id in w.outer:
		offered[int(id)] = true
		if UNIT_ROWS.has(int(id)):
			unit.append(int(id))
	var lit: = {}
	var off: Dictionary = (w.off as Dictionary).duplicate()


	var post: = -2
	var rule: = -2
	var smoke: = 0
	var nade: = 0
	for m in cl.selected_men:
		if not DIRECT.can(m):
			continue
		post = int(m.body.posture) if post == -2 or post == int(m.body.posture) else -1
		rule = int(m.body.fire_rule) if rule == -2 or rule == int(m.body.fire_rule) else -1
		smoke += int(m.body.smokes)
		nade += int(m.body.grenades)
	if post >= 0:
		lit[StanceMenu.POST_AUTO + post] = true
	if rule >= 0:
		lit[StanceMenu.FIRE_FREE + rule] = true

	var tubes: Array = launchers(cl)
	var rounds: = 0
	for m in tubes:
		rounds += int(m.body.rockets)
	if not tubes.is_empty():
		offered[ROCKET] = true
		if rounds <= 0:
			off[ROCKET] = true
	var tool: int = cl.direct_plan.tool if cl.direct_plan != null else -1
	if TOOL_TILE.has(tool):
		lit[int(TOOL_TILE[tool])] = true
	if int(cl.get("_placing")) == CommandLayer.Placing.SECURE:
		lit[SoldierBrain.Stance.DEFEND] = true
	elif int(cl.get("_placing")) == CommandLayer.Placing.AMBUSH:
		lit[SoldierBrain.Stance.AMBUSH] = true

	if cl.mount_top_up():
		lit[StanceMenu.MOUNT_TOP] = true
	var left: = {StanceMenu.THROW_SMOKE: smoke, StanceMenu.THROW_NADE: nade}
	if not tubes.is_empty():
		left[ROCKET] = rounds
	return {"offered": offered, "lit": lit, "off": off, "left": left, "unit": unit, "post": post, "rule": rule}





static func _hull_state(cl) -> Dictionary:
	if not HullDirect.on:
		return {}
	var hs: Array = HullDirect.hulls_of(cl.selected_vehicles)
	if hs.is_empty():
		return {}
	var pops: = 0
	var shelling: = false


	var can_smoke: = false
	var can_shell: = false
	for v in hs:
		can_shell = can_shell or HullDirect.can_shell(v)
		if not HullDirect.has_smoke(v):
			continue
		can_smoke = true
		if v.hull_direct != null:
			pops += int(v.hull_direct.smokes)
			shelling = shelling or v.hull_direct.shell_at != Vector3.INF
		else:
			pops += HullDirect.SMOKES
	for v in hs:
		if v.hull_direct != null and v.hull_direct.shell_at != Vector3.INF:
			shelling = true
	if not can_smoke and not can_shell:
		return {}
	var fire: int = StanceMenu.HULL_CEASE if shelling else StanceMenu.SHELL
	var lit: = {}
	var off: = {}
	if pops <= 0:
		off[StanceMenu.POP_SMOKE] = true
	if shelling or (cl.direct_plan != null and cl.direct_plan.tool == DIRECT_PLAN.SHELL):
		lit[fire] = true
	var ids: Array = []
	var offered: = {}
	if can_smoke:
		ids.append(StanceMenu.POP_SMOKE)
		offered[StanceMenu.POP_SMOKE] = true
	if can_shell:
		ids.append(fire)
		offered[fire] = true
	return {"hull": ids, "offered": offered, "lit": lit, 
		"off": off, "left": {StanceMenu.POP_SMOKE: pops}, "unit": [], "post": -2, "rule": -2}



static func launchers(cl) -> Array:
	var out: Array = []
	for m in cl.selected_men:
		if m == null or not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body):
			continue
		var s = m.body
		if s.dead or s.downed or s.carrier != null or s.get("_rpg") == null or s.get("manpads") != null:
			continue
		out.append(m)
	return out





static func rocket_man(cl, at: Vector3, busy_too: = false, seen_only: = false):
	var best = null
	var best_d: = INF


	var ground: = -1.0
	for m in launchers(cl):
		var s = m.body
		if int(s.rockets) <= 0:
			continue
		if s.firing_rpg or s.throwing:
			if not busy_too or (s.firing_rpg and int(s.rockets) < 2 and not bool(s.get("_rpg_released"))):
				continue
		var d: float = Vector2(s.global_position.x - at.x, s.global_position.z - at.z).length()
		if d >= best_d:
			continue
		if ground < 0.0:
			ground = ground_reach(cl.game, at, int(s.team), seen_only)
		if d <= ground * roof_k(s):
			best_d = d
			best = m
	return best









static var reach_on: bool = not UserArgs.args.has("--oldrocketreach")
const ROOF_REACH: = preload("res://scripts/ai/roof_reach.gd")

const HULL_PAD: = 1.0





static func rocket_reach(cl, s, at: Vector3, seen_only: = false) -> float:
	return ground_reach(cl.game, at, int(s.team), seen_only) * roof_k(s)



static func ground_reach(game, at: Vector3, team: int, seen_only: = false) -> float:
	if not reach_on:
		return INF
	return hull_reach(still_hull_at(game, at, team, seen_only) != null)



static func roof_k(s) -> float:
	return ROOF_REACH.reach_k(s) if s.global_position.y >= ROOF_REACH.LOW_ROOF else 1.0




static func hull_reach(still: bool) -> float:
	if not reach_on:
		return INF
	return SoldierBrain.LONG_SHOT if still and SoldierBrain.long_shot_on else SoldierBrain.ARMOUR_SHOT_RANGE



static func is_still(v) -> bool:
	return absf(float(v._speed)) < SoldierBrain.LONG_SHOT_STILL



static func still_hull_at(game, at: Vector3, team: int, seen_only: = false):
	if game == null or not SoldierBrain.long_shot_on:
		return null
	for v in game.vehicles:
		if v == null or not is_instance_valid(v) or v.dead or int(v.team) == team or (seen_only and not v.visible)\
		or not is_still(v):
			continue
		var box: Vector3 = Vehicle.HULL[v.kind]
		if Vector2(v.global_position.x - at.x, v.global_position.z - at.z).length() <= maxf(box.x, box.z) * 0.5 + HULL_PAD:
			return v
	return null




static func thrower(cl, kind: int, at: Vector3):
	var m = DIRECT.thrower(cl.selected_men, kind, at)
	return m if m != null else borrowed(cl, kind, at)



static func borrowed(cl, kind: int, at: Vector3):



	for dm in DIRECT.men_of(cl.selected_men):
		if not BORROWED.on_loan(dm):
			return null
	var best = null
	var best_d: = INF
	var reach: float = DIRECT.arm_reach(0.0, kind == DIRECT.Kind.SMOKE)
	for m in cl.selected_men:
		if m == null or not is_instance_valid(m) or not (m is SoldierBrain) or m.direct_on or not DIRECT.can(m):
			continue
		var s = m.body
		if (s.grenades if kind == DIRECT.Kind.GRENADE else s.smokes) <= 0:
			continue
		if m.direct_job != null or m.direct_op != null or s.drag_target != null or s.heal_target != null\
		or s.throwing or s.firing_rpg or s.downed or s.carrier != null:
			continue
		var d: float = Vector2(s.global_position.x - at.x, s.global_position.z - at.z).length()
		var go: = maxf(d - reach, 0.0) + d * 0.02
		if go < best_d:
			best_d = go
			best = m
	return best



static func parts(y0: float, w: float, st: Dictionary) -> Array:
	var out: Array = []
	var y: = y0
	var rows: Array = ROWS.duplicate()
	var unit: Array = st.get("unit", [])
	if st.has("hull"):
		rows = [[KIND_TILE, st["hull"]]]
	elif st.has("only"):
		rows = [[KIND_CHIP, st["only"]]]
	elif not unit.is_empty():
		rows.append([KIND_CHIP, unit.slice(0, 4)])
	for row in rows:
		var kind: int = row[0]
		var ids: Array = row[1]
		var h: = TILE_H if kind == KIND_TILE else CHIP_H
		var n: = ids.size()
		var room: = w - PAD_X * 2.0 - CELL_GAP * float(n - 1)
		var cw: = floorf(room / float(n))

		var sum: = 0.0
		for id in ids:
			if not WIDTH.has(int(id)):
				sum = 0.0
				break
			sum += float(WIDTH[int(id)])
		var x: = PAD_X
		for i in n:
			var pw: = cw if sum <= 0.0 else floorf(room * float(WIDTH[int(ids[i])]) / sum)
			out.append([int(ids[i]), Rect2(x, y, pw, h), kind])
			x += pw + CELL_GAP
		y += h + GAP
	return out



static func can(id: int, st: Dictionary) -> bool:
	return (st.get("offered", {}) as Dictionary).has(id) and not (st.get("off", {}) as Dictionary).has(id)



static func at(ps: Array, p: Vector2) -> int:
	for e in ps:
		if (e[1] as Rect2).grow(CELL_GAP * 0.5).has_point(p):
			return int(e[0])
	return -1



static func word_for(id: int, room: float) -> Array:
	var s: = String(WORD.get(id, ""))
	for px in [9, 8]:
		if Dossier.width(Dossier.caps_font, s, px) <= room:
			return [s, px]
	s = String(SHORT.get(id, s))
	return [s, 9 if Dossier.width(Dossier.caps_font, s, 9) <= room else 8]


static func draw(c: CanvasItem, ps: Array, st: Dictionary, hover: int) -> void :
	var lit: Dictionary = st.get("lit", {})
	var left: Dictionary = st.get("left", {})
	for e in ps:
		var id: int = e[0]
		var rr: Rect2 = e[1]
		var kind: int = e[2]
		var ok: = can(id, st)
		var on: = lit.has(id)
		var hot: = hover == id and ok
		Dossier.tab_glass(c, rr, hot or on)
		var k: Color = Dossier.GOLD_HI if on else (Dossier.INK if hot else (Dossier.DIM if ok else Dossier.FAINT))
		if kind == KIND_TILE:
			var gm: = Vector2(rr.get_center().x, rr.position.y + 12.0)
			_mark(c, id, gm, 5.4, Color(k, 0.95 if ok else 0.55), 1.15)
			var wp: Array = word_for(id, rr.size.x - 6.0)
			var ww: = Dossier.width(Dossier.caps_font, String(wp[0]), int(wp[1]))
			Dossier.words(c, Dossier.caps_font, Vector2(rr.get_center().x - ww * 0.5, rr.end.y - 6.0), String(wp[0]), 
				int(wp[1]), k)
			if left.has(id):
				Dossier.words(c, Dossier.num_font, Vector2(rr.end.x - 6.0, rr.position.y + 12.0), str(int(left[id])), 9, 
					Dossier.MUTE if ok else Dossier.FAINT, true)
		else:

			var wp: Array = word_for(id, rr.size.x - 25.0)
			var ww: = Dossier.width(Dossier.caps_font, String(wp[0]), int(wp[1]))
			var x0: = rr.get_center().x - (ww + 15.0) * 0.5
			var my: = rr.position.y + rr.size.y * 0.5
			_mark(c, id, Vector2(x0 + 5.0, my), 4.9, Color(k, 0.95 if ok else 0.55), 1.1)
			Dossier.words(c, Dossier.caps_font, Vector2(x0 + 15.0, my + 3.5), String(wp[0]), int(wp[1]), k)
		if on:
			c.draw_line(Vector2(rr.position.x + 4.0, rr.end.y - 0.5), Vector2(rr.end.x - 4.0, rr.end.y - 0.5), 
				Color(Dossier.GOLD, 0.9), 1.0)


static func _mark(c: CanvasItem, id: int, m: Vector2, u: float, col: Color, w: float) -> void :
	if id != ROCKET:
		StanceMenu.glyph(c, id, m, u, col, w)
		return

	c.draw_line(m + Vector2( - u * 0.95, 0.0), m + Vector2(u * 0.5, 0.0), col, w * 1.5, true)
	c.draw_polyline(PackedVector2Array([m + Vector2(u * 0.5, - u * 0.34), m + Vector2(u * 1.2, 0.0), 
		m + Vector2(u * 0.5, u * 0.34), m + Vector2(u * 0.5, - u * 0.34)]), col, w, true)
	c.draw_line(m + Vector2( - u * 0.15, 0.0), m + Vector2( - u * 0.15, u * 0.62), col, w, true)
	c.draw_line(m + Vector2( - u * 0.95, 0.0), m + Vector2( - u * 1.3, - u * 0.36), Color(col, col.a * 0.7), w * 0.9, true)
	c.draw_line(m + Vector2( - u * 0.95, 0.0), m + Vector2( - u * 1.3, u * 0.36), Color(col, col.a * 0.7), w * 0.9, true)



static func give(cl, id: int, right: = false) -> void :
	cl._prune_selection()
	if right:
		return

	if id == StanceMenu.POP_SMOKE or id == StanceMenu.SHELL or id == StanceMenu.HULL_CEASE:
		if cl.selected_men.is_empty():
			cl.direct_card_press(40 if id == StanceMenu.POP_SMOKE else 41)
		return
	if cl.selected_men.is_empty():
		return
	var placing: = int(cl.get("_placing"))
	match id:
		ROCKET:
			if placing != CommandLayer.Placing.NONE:
				cl._end_placing()
			cl.direct_plan_of().toggle(DIRECT_PLAN.ROCKET)
			return
		StanceMenu.MOUNT_TOP:

			cl.mount_top_tool_of().toggle()
			return
		StanceMenu.GET_OFF_TOP:
			cl.get_off_top()
			return
		StanceMenu.THROW_SMOKE, StanceMenu.THROW_NADE:

			if placing != CommandLayer.Placing.NONE:
				cl._end_placing()
			cl.direct_plan_of().toggle(DIRECT.Kind.SMOKE if id == StanceMenu.THROW_SMOKE else DIRECT.Kind.GRENADE)
			return
		StanceMenu.BREACH, StanceMenu.BLOW, StanceMenu.BOUND:


			if placing != CommandLayer.Placing.NONE:
				cl._end_placing()
			cl.direct_plan_of().toggle(DIRECT_PLAN.BREACH if id == StanceMenu.BREACH
				else (DIRECT_PLAN.BLOW if id == StanceMenu.BLOW else DIRECT_PLAN.BOUND))
			return
		StanceMenu.POST_AUTO, StanceMenu.FIRE_FREE:
			var under: Array = DIRECT.men_of(cl.selected_men)

			if under.is_empty():
				return

			var rest_auto: = true
			for m in under:
				if (id == StanceMenu.POST_AUTO and int(m.body.fire_rule) != 0)\
				or (id == StanceMenu.FIRE_FREE and int(m.body.posture) != 0):
					rest_auto = false
					break
			if rest_auto:
				cl._end_placing()
				cl.set_direct(false)
				cl._say(RadioChatter.Act.MOVE)
				return
		StanceMenu.POST_CROUCH, StanceMenu.POST_PRONE, StanceMenu.FIRE_HOLD:

			for m in cl.selected_men:
				if is_instance_valid(m) and m is SoldierBrain and DIRECT.can(m) and not m.direct_on:
					cl.set_direct(true)
					break
		SoldierBrain.Stance.DEFEND, SoldierBrain.Stance.AMBUSH:
			var same: = (id == SoldierBrain.Stance.DEFEND and placing == CommandLayer.Placing.SECURE)\
			or (id == SoldierBrain.Stance.AMBUSH and placing == CommandLayer.Placing.AMBUSH)
			cl._end_placing()
			if same:
				return
			placing = CommandLayer.Placing.NONE
	if placing != CommandLayer.Placing.NONE:
		cl._end_placing()
	cl._stance_chose(id)



static func cycle_posture(cl) -> bool:
	var st: = state_of(cl)
	if st.is_empty():
		return false
	if st.has("hull") or st.has("only"):
		return false
	var i: = POSTURES.find(int(st.get("post", 0)))
	var to: int = StanceMenu.POST_AUTO + int(POSTURES[(i + 1) % POSTURES.size()])
	give(cl, to)
	echo(to)
	return true



static func flip_fire(cl) -> bool:
	var st: = state_of(cl)
	if st.is_empty():
		return false
	if st.has("hull") or st.has("only"):
		return false
	var to: int = StanceMenu.FIRE_FREE if int(st.get("rule", 0)) == 2 else StanceMenu.FIRE_HOLD
	give(cl, to)
	echo(to)
	return true




const ECHO_S: = 0.9
static var _echo_id: = -1
static var _echo_until: = 0.0


static func echo(id: int) -> void :
	_echo_id = id
	_echo_until = float(Time.get_ticks_msec()) * 0.001 + ECHO_S



static func draw_echo(cl) -> void :
	if _echo_id < 0:
		return
	if float(Time.get_ticks_msec()) * 0.001 >= _echo_until or cl.game == null or cl.spectating or not CommandLayout.on:
		_echo_id = -1
		return
	var ov: CanvasItem = cl.get("_ui_overlay")
	if ov == null:
		return
	var mp: Vector2 = cl.get_viewport().get_mouse_position()

	var cam: Camera3D = cl.game.view_camera()
	if cl.net_mouse != null and cam != null and cl.net_mouse[0] is Vector3 and cl.net_mouse[0] != Vector3.INF:
		mp = cam.unproject_position(cl.net_mouse[0])
	Dossier.type()
	var word: = String(WORD.get(_echo_id, ""))
	var r: = Rect2(mp + Vector2(20.0, 4.0), Vector2(Dossier.width(Dossier.caps_font, word, 10) + 31.0, 20.0))
	var ink: Color = Dossier.WARN if _echo_id == StanceMenu.FIRE_HOLD else Dossier.GOLD_HI
	Dossier.tab_glass(ov, r, true)
	_mark(ov, _echo_id, r.position + Vector2(11.0, 10.0), 5.0, Color(ink, 0.95), 1.3)
	Dossier.words(ov, Dossier.caps_font, r.position + Vector2(21.0, 14.0), word, 10, ink)
