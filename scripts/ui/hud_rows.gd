class_name HudRows
extends RefCounted






















const LOOK: = preload("res://scripts/ui/hud_look.gd")

const TILE_H: = 24.0
const THROW_H: = 26.0
const GAP: = 4.0
const KIND_TILE: = 0
const KIND_FIRE: = 1
const KIND_THROW: = 2

const KIND_WORD: = 3

const NARROW: = 320.0


const SHARE: = {StanceMenu.BREACH: 116.0, StanceMenu.BLOW: 86.0, SoldierBrain.Stance.DEFEND: 68.0, StanceMenu.BOUND: 66.0}
const SHARE_WORD: = {StanceMenu.BREACH: 98.0, StanceMenu.BLOW: 69.0, SoldierBrain.Stance.DEFEND: 52.0, StanceMenu.BOUND: 47.0}

const KEY: = {StanceMenu.THROW_SMOKE: "X", StanceMenu.THROW_NADE: "C", CommandRows.ROCKET: "G"}
const STANCES: = [StanceMenu.POST_AUTO, StanceMenu.POST_CROUCH, StanceMenu.POST_PRONE]
const ORDERS: = [StanceMenu.BREACH, StanceMenu.BLOW, SoldierBrain.Stance.DEFEND, StanceMenu.BOUND]
const THROWS: = [StanceMenu.THROW_SMOKE, StanceMenu.THROW_NADE, CommandRows.ROCKET]



static func fire_shown(st: Dictionary) -> int:
	var rule: = int(st.get("rule", 0))
	return StanceMenu.FIRE_HOLD if rule == 2 or rule == -1 else StanceMenu.FIRE_FREE



static func fire_gives(st: Dictionary) -> int:
	return StanceMenu.FIRE_FREE if fire_shown(st) == StanceMenu.FIRE_HOLD else StanceMenu.FIRE_HOLD



static func has_card(st: Dictionary) -> bool:
	return not st.is_empty() and not st.has("hull")


static func _card_rows(st: Dictionary) -> Array:
	if st.has("only"):
		return [[KIND_TILE, st["only"], 3]]
	var rows: Array = [[KIND_TILE, STANCES, 3], [KIND_TILE, ORDERS, 4]]
	var unit: Array = st.get("unit", [])
	if not unit.is_empty():
		rows.append([KIND_TILE, unit.slice(0, 4), maxi(mini(unit.size(), 4), 3)])
	rows.append([KIND_FIRE, [fire_shown(st)], 2])
	return rows



static func card_height(st: Dictionary) -> float:
	if not has_card(st):
		return 0.0
	var n: = _card_rows(st).size()
	return float(n) * TILE_H + float(n - 1) * GAP



static func card_parts(x0: float, y0: float, w: float, st: Dictionary) -> Array:
	var out: Array = []
	if not has_card(st):
		return out
	var y: = y0
	for row in _card_rows(st):
		var kind: int = row[0]
		var ids: Array = row[1]
		var cols: int = row[2]
		var shared: = true
		var sum: = 0.0
		var share: Dictionary = SHARE_WORD if w < NARROW else SHARE
		for id in ids:
			if not share.has(int(id)):
				shared = false
				break
			sum += float(share[int(id)])
		if shared and w < NARROW:
			kind = KIND_WORD
		var room: = w - GAP * float(cols - 1)
		var x: = x0
		for i in ids.size():
			var pw: = room / float(cols)
			if shared and sum > 0.0:
				pw = room * float(share[int(ids[i])]) / sum
			out.append([int(ids[i]), Rect2(roundf(x), y, roundf(x + pw) - roundf(x), TILE_H), kind])
			x += pw + GAP
		y += TILE_H + GAP
	return out



static func fire_rect(parts: Array) -> Rect2:
	for e in parts:
		if int(e[2]) == KIND_FIRE:
			return e[1]
	return Rect2()



static func foot_parts(x0: float, y0: float, w: float, st: Dictionary) -> Array:
	var out: Array = []
	if st.is_empty() or st.has("only"):
		return out
	var ids: Array = st["hull"] if st.has("hull") else THROWS
	var n: = ids.size()
	var gap: = 8.0
	var pw: = (w - gap * float(n - 1)) / float(n)
	for i in n:
		var x: = x0 + float(i) * (pw + gap)
		out.append([int(ids[i]), Rect2(roundf(x), y0, roundf(x + pw) - roundf(x), THROW_H), KIND_THROW])
	return out



static func at(parts: Array, p: Vector2, st: Dictionary) -> int:
	for e in parts:
		if (e[1] as Rect2).grow(GAP * 0.5).has_point(p):
			return fire_gives(st) if int(e[2]) == KIND_FIRE else int(e[0])
	return -1



static func can(id: int, st: Dictionary) -> bool:
	return CommandRows.can(id, st)


static func draw(c: CanvasItem, parts: Array, st: Dictionary, hover: int) -> void :
	var lit: Dictionary = st.get("lit", {})
	var left: Dictionary = st.get("left", {})
	var keys: = KeyTips.on()
	for e in parts:
		var id: int = e[0]
		var r: Rect2 = e[1]
		var kind: int = e[2]
		var ok: = can(id, st)
		var fire: = kind == KIND_FIRE
		var hold: = fire and id == StanceMenu.FIRE_HOLD

		if fire:
			ok = can(fire_gives(st), st) or can(id, st)
		var on: = (lit.has(id) or fire) and not hold
		var hot: = ok and (hover == id or (fire and hover == fire_gives(st)))
		var state: = LOOK.PLAIN
		if hold:
			state = LOOK.HOLD
		elif on:
			state = LOOK.ON
		elif hot:
			state = LOOK.HOT
		elif not ok:
			state = LOOK.DEAD
		LOOK.tile(c, r, state)
		var ink: Color = Dossier.INK
		if hold:
			ink = LOOK.AMBER
		elif on:
			ink = LOOK.GOLD
		elif not ok:
			ink = LOOK.FAINT_INK
		elif hot:
			ink = Color.WHITE
		var my: = r.position.y + r.size.y * 0.5
		var key: = ""
		if keys and ok:
			if fire:
				key = "V"
			elif kind == KIND_THROW:
				key = String(KEY.get(id, ""))
			elif on and STANCES.has(id):
				key = "Z"
		var cw: = LOOK.cap_w(key)
		if kind == KIND_WORD:

			var wp: Array = CommandRows.word_for(id, r.size.x - 6.0)
			var ww0: = Dossier.width(Dossier.caps_font, String(wp[0]), int(wp[1]))
			Dossier.words(c, Dossier.caps_font, Vector2(r.position.x + (r.size.x - ww0) * 0.5, my + 3.5), String(wp[0]), 
				int(wp[1]), ink)
			continue
		var pad: = 9.0 if r.size.x >= 100.0 else 7.0
		var big: = kind == KIND_THROW
		CommandRows._mark(c, id, Vector2(r.position.x + pad + 6.0, my), 5.6 if big else 5.0, Color(ink, 0.95 if ok else 0.6), 1.2)
		var tx: = r.position.x + pad + (18.0 if r.size.x >= 100.0 else 16.0)
		var room: = r.end.x - 5.0 - tx - (cw + 5.0 if cw > 0.0 else 0.0)
		var word: = String(CommandRows.WORD.get(id, ""))
		var px: = 10 if big else 9
		if Dossier.width(Dossier.caps_font, word, px) > room:
			px -= 1
			if Dossier.width(Dossier.caps_font, word, px) > room:
				word = String(CommandRows.SHORT.get(id, word))
		var ww: = Dossier.words(c, Dossier.caps_font, Vector2(tx, my + 3.5), word, px, ink)
		if left.has(id):
			Dossier.words(c, Dossier.num_font, Vector2(tx + ww + 9.0, my + 4.0), str(int(left[id])), 12, 
				Color(1.0, 1.0, 1.0, 0.68) if ok else LOOK.FAINT_INK)
		if cw > 0.0:
			LOOK.cap(c, r.end.x - 5.0, my, key)
