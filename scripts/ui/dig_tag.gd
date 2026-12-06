class_name DigTag
extends RefCounted

















const PIP: = 5.0
const PIP_GAP: = 3.0
const GAP: = 8.0

static var COL_EMPTY: = Color(1.0, 1.0, 1.0, 0.26)
static var COL_TRACK: = Color(0.0, 0.0, 0.0, 0.45)


static func _numbers(st: Dictionary) -> String:
	if bool(st.get("done", false)):
		return "%d" % int(st.get("total", 0))
	return "%d / %d" % [int(st.get("dug", 0)), int(st.get("total", 0))]


static func _word(st: Dictionary) -> String:
	return "DUG" if bool(st.get("done", false)) else "DIG"



static func width(st: Dictionary) -> float:
	return LevelTab.PAD * 2.0 + LevelTab.ICON_W + Dossier.width(Dossier.caps_font, _word(st), 9) + GAP\
	+ Dossier.width(Dossier.num_font, _numbers(st), 12) + GAP + 2.0\
	+ float(DigParty.SIZE) * PIP + float(DigParty.SIZE - 1) * PIP_GAP



static func draw(ci: CanvasItem, r: Rect2, st: Dictionary, hands: int, team: int) -> void :
	var done: = bool(st.get("done", false))
	var acc: Color = Dossier.CALM if done else Game.TEAM_ACCENT[team % Game.TEAM_ACCENT.size()]
	Dossier.tab_glass(ci, r, false)
	var x: = r.position.x + LevelTab.PAD
	var mid: = r.position.y + r.size.y * 0.5
	_spade(ci, Vector2(x + 5.0, mid - 0.5), Dossier.CALM if done else Dossier.DIM)
	x += LevelTab.ICON_W
	var word: = _word(st)
	Dossier.words(ci, Dossier.caps_font, Vector2(x, mid + 3.5), word, 9, Dossier.MUTE)
	x += Dossier.width(Dossier.caps_font, word, 9) + GAP
	var nums: = _numbers(st)
	Dossier.words(ci, Dossier.num_font, Vector2(x, mid + 4.0), nums, 12, Dossier.CALM if done else Dossier.INK)
	x += Dossier.width(Dossier.num_font, nums, 12) + GAP + 2.0

	for i in DigParty.SIZE:
		var pr: = Rect2(Vector2(x + float(i) * (PIP + PIP_GAP), mid - PIP * 0.5 - 0.5), Vector2(PIP, PIP))
		if done or i < hands:
			ci.draw_rect(pr, acc, true)
		else:
			ci.draw_rect(pr.grow(-0.5), COL_EMPTY, false, 1.0)

	var total: = maxi(int(st.get("total", 0)), 1)
	var frac: = 1.0 if done else clampf(float(int(st.get("dug", 0))) / float(total), 0.0, 1.0)
	var track: = Rect2(r.position.x + 1.0, r.end.y - 2.0, r.size.x - 2.0, 1.5)
	ci.draw_rect(track, COL_TRACK, true)
	if frac > 0.0:
		ci.draw_rect(Rect2(track.position, Vector2(track.size.x * frac, track.size.y)), acc, true)



static func _spade(ci: CanvasItem, c: Vector2, col: Color) -> void :
	var w: = 1.4
	ci.draw_line(c + Vector2(-2.6, -5.0), c + Vector2(2.6, -5.0), col, w, true)
	ci.draw_line(c + Vector2(0.0, -5.0), c + Vector2(0.0, 0.6), col, w, true)
	ci.draw_polyline(PackedVector2Array([c + Vector2(-3.0, 0.6), c + Vector2(3.0, 0.6), c + Vector2(2.4, 3.6), 
		c + Vector2(0.0, 5.6), c + Vector2(-2.4, 3.6), c + Vector2(-3.0, 0.6)]), col, w, true)




static func anchors(st: Dictionary, pivot: Vector3) -> Array:
	var by_net: = {}
	for f: Dictionary in (st.get("faces", []) as Array):
		var net: = int(f.net)
		var cur = by_net.get(net)
		var d: float = (f.at as Vector3).distance_squared_to(pivot)
		if cur == null:
			by_net[net] = {"at": f.at, "hands": int(f.hands), "best": int(f.hands), "d": d}
			continue
		cur.hands = int(cur.hands) + int(f.hands)
		if int(f.hands) > int(cur.best) or (int(f.hands) == int(cur.best) and d < float(cur.d)):
			cur.best = int(f.hands)
			cur.d = d
			cur.at = f.at
	return by_net.values()



static func hands(st: Dictionary) -> int:
	var n: = 0
	for f: Dictionary in (st.get("faces", []) as Array):
		n += int(f.hands)
	return n
