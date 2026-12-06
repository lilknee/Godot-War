class_name UiGuideMap
extends RefCounted








const SPOTS: = preload("res://scripts/ui/ui_guide_spots.gd")


const BAR: = {"stock_supply": "cmp_supply", "train": "cmp_train", "morale": "cmp_morale", 
	"supply": "cmp_view_supply", "diary": "cmp_diary", "note": "cmp_note", "news": "cmp_news"}

const BASE: = [["row", "cmp_base_row"], ["all", "cmp_base_all"], ["wait", "cmp_base_wait"], 
	["area", "cmp_base_area"], ["train", "cmp_base_train"]]


static func gather(map, out: Array) -> void :
	_top_bar(map, out)
	var radio = SPOTS._v(map, "radio")
	if SPOTS._up(radio):
		SPOTS._add(out, radio, "cmp_radio")
	_base(map, out)
	var hud = SPOTS._v(map, "hud")
	var opening = hud.get_node_or_null("CampaignOpeningBar") if hud != null and is_instance_valid(hud)\
	else null
	if SPOTS._up(opening):
		SPOTS._add(out, opening, "cmp_opening")
		var go = SPOTS._v(opening, "_go")
		if SPOTS._up(go):
			SPOTS._add(out, go, "cmp_begin", {"depth": 1})
	_staff(map, out)
	for p: Array in [["diary", "cmp_diary_panel"], ["supply_card", "cmp_supply_card"]]:
		var c = SPOTS._v(map, String(p[0]))
		if SPOTS._up(c):
			SPOTS._add(out, c, String(p[1]))
	_unit_card(map, out)


static func _top_bar(map, out: Array) -> void :
	var bar = SPOTS._v(map, "top_bar")
	if not SPOTS._up(bar):
		return
	var hits = SPOTS._v(bar, "_hits")

	var bw: = float(SPOTS._v(bar, "_bar_w")) if SPOTS._v(bar, "_bar_w") != null else 0.0
	var glass: = Rect2(Vector2.ZERO, Vector2(bw, (bar as Control).size.y)) if bw > 0.0\
	else Rect2(Vector2.ZERO, (bar as Control).size)
	SPOTS._add(out, bar, "cmp_bar", {"rect": glass})
	if not (hits is Array):
		return
	var pace: = Rect2()
	for h in hits:
		if not (h is Array) or (h as Array).size() < 2 or not (h[0] is Rect2):
			continue
		var id: = String(h[1])
		if id.begins_with("speed"):
			pace = h[0] if pace.size == Vector2.ZERO else pace.merge(h[0])
		elif BAR.has(id):

			var chip: bool = id in ["supply", "diary", "note", "news"]
			SPOTS._add(out, bar, String(BAR[id]), {"rect": h[0], "depth": 0 if chip else 1})
	if pace.size.x > 0.0:
		SPOTS._add(out, bar, "cmp_pace", {"rect": pace, "depth": 1})


static func _base(map, out: Array) -> void :
	var bp = SPOTS._v(map, "base_panel")
	if not SPOTS._up(bp):
		return
	SPOTS._add(out, bp, "cmp_base")
	var hits = SPOTS._v(bp, "_hits")
	if hits is Array:
		var rows: = Rect2()
		for h in hits:
			if not (h is Array) or (h as Array).size() < 2 or not (h[0] is Rect2):
				continue
			var id: = String(h[1])
			if id.begins_with("row"):
				rows = h[0] if rows.size == Vector2.ZERO else rows.merge(h[0])
				continue
			for b: Array in BASE:
				if id.begins_with(String(b[0])):
					SPOTS._add(out, bp, String(b[1]), {"rect": h[0], "depth": 1})
					break
		if rows.size.x > 0.0:
			SPOTS._add(out, bp, "cmp_base_row", {"rect": rows, "depth": 1})
	var drawer = SPOTS._v(bp, "_drawer")
	if SPOTS._up(drawer):
		SPOTS._add(out, drawer, "cmp_drawer")


static func _staff(map, out: Array) -> void :
	var st = SPOTS._v(map, "staff")
	if st == null:
		return
	for p: Array in [["_tab", "cmp_staff_tab"], ["_roll", "cmp_staff_roll"], ["_card", "cmp_staff_card"]]:
		var c = SPOTS._v(st, String(p[0]))
		if SPOTS._up(c):
			SPOTS._add(out, c, String(p[1]))




static func _unit_card(map, out: Array) -> void :
	var uc = SPOTS._v(map, "card")
	if not SPOTS._up(uc):
		return
	var sq = SPOTS._v(uc, "_squad")
	if SPOTS._up(sq):
		SPOTS._squad_card(out, sq)

		for s: Dictionary in out:
			if s.get("node") == sq and String(s.get("key")) == "squad_card":
				s["key"] = "cmp_unit_card"
				s["title"] = ""
	var man = SPOTS._v(uc, "_man")
	if SPOTS._up(man):
		SPOTS._add(out, man, "man_card")
		SPOTS._parts(out, man, [["_watch", "watch"], ["_stats_btn", "stats"]])
	var hull = SPOTS._v(uc, "_hull")
	if SPOTS._up(hull):
		SPOTS._add(out, hull, "hull_card")
		SPOTS._parts(out, hull, [["_watch", "watch"], ["_stats_btn", "stats"]])
	var roster = SPOTS._v(uc, "_roster")
	if SPOTS._up(roster):
		SPOTS._add(out, roster, "roster")
