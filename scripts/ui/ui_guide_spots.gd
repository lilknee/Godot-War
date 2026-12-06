class_name UiGuideSpots
extends RefCounted

















const UNKNOWN: = "unknown"



static func gather(guide: Node) -> Array:
	var out: Array = []
	var game = guide.get("game")
	var command = guide.get("command")
	var map_up: bool = guide.call("campaign_map_up")
	_corner(guide, game, out)
	if map_up:
		_campaign_map(game, out)
		return out
	var hud = _v(game, "hud")
	_console(command, hud, out)
	_field_radar(hud, out)
	_town(hud, out)
	_squad_bar(command, out)
	_unit_roster(command, out)
	_army_bar(command, out)
	_dossier(command, out)
	_base_panels(command, out)
	_cursor_menus(command, out)
	_world_tabs(game, hud, out)
	_match_plates(game, command, out)
	_campaign_battle(game, out)
	_sandbox(game, out)


	var modal: = false
	for s: Dictionary in out:
		if bool(s.get("modal", false)):
			modal = true
			break
	if modal:
		var keep: Array = []
		for s: Dictionary in out:
			if bool(s.get("modal", false)) or bool(s.get("corner", false)):
				keep.append(s)
		out = keep
	return out






static func _v(o, field: String):
	if o == null or not is_instance_valid(o):
		return null
	return o.get(field)




static func _k(o, name: String, fallback: float) -> float:
	if o == null or not is_instance_valid(o) or o.get_script() == null:
		return fallback
	var m: Dictionary = (o.get_script() as Script).get_script_constant_map()
	return float(m[name]) if m.has(name) else fallback



static func _up(c) -> bool:
	if c == null or not is_instance_valid(c) or not (c is Control):
		return false
	var ctl: = c as Control
	if not ctl.is_visible_in_tree() or ctl.size.x <= 1.0 or ctl.size.y <= 1.0:
		return false
	var layer: = ctl.get_canvas_layer_node()
	return layer == null or layer.visible


static func _add(out: Array, node: Control, key: String, extra: = {}) -> void :
	var s: = {"node": node, "key": key, "depth": 0}
	s.merge(extra, true)
	out.append(s)




static func _corner(guide: Node, game, out: Array) -> void :
	var chip = guide.get("chip")
	if _up(chip):
		_add(out, chip, "tutorial", {"corner": true})
	var keys = guide.get("keys_chip")
	if _up(keys):
		_add(out, keys, "controls", {"corner": true})
	var tips = guide.get("tips_chip")
	if _up(tips):
		_add(out, tips, "tips", {"corner": true})
	var pm = _v(game, "pause_menu")
	var icon = _v(pm, "_icon")
	if _up(icon):
		_add(out, icon, "menu", {"corner": true})
	var po = _v(game, "perf_overlay")
	var line = _v(po, "_bg")
	if _up(line) and not bool(_v(po, "_full")):
		_add(out, line, "fps", {"corner": true})




static func _console(command, hud, out: Array) -> void :
	var tuck = _v(hud, "_tuck")
	if _up(tuck):
		_add(out, tuck, "tuck")
	var side = _v(command, "_rts_sidebar")
	if side == null:
		return
	var strip = _v(side, "_strip")
	if _up(strip):
		_add(out, strip, "stock")
		var hits = _v(strip, "hits")
		if hits is Dictionary:
			for k in hits:
				if String(k) in ["supply", "men", "points"]:
					_add(out, strip, String(k), {"rect": hits[k], "depth": 1})
	var host = _v(side, "_radar_host")
	if _up(host):
		_add(out, host, "radar")
	var overlay = _v(side, "_expanded_overlay")
	var big = _v(side, "_expanded_radar")
	if _up(overlay) and _up(big):
		_add(out, big, "radar_map", {"modal": true})
		var look = _v(big, "_look")
		if look != null and look.has_method("radar_close_rect"):
			var cr: Rect2 = look.radar_close_rect(big)
			if cr.size.x > 0.0:
				_add(out, big, "radar_close", {"rect": cr, "depth": 1, "modal": true})
	var tabs = _v(side, "_tab_buttons")
	if tabs is Dictionary:
		var keys: = {RtsSidebar.CAT_DEFENCES: "tab_def", RtsSidebar.CAT_BUILDINGS: "tab_base", 
			RtsSidebar.CAT_INFANTRY: "tab_inf", RtsSidebar.CAT_VEHICLES: "tab_armor"}
		for cat in tabs:
			if _up(tabs[cat]):
				_add(out, tabs[cat], String(keys.get(int(cat), "tab_base")))
	var cards = _v(side, "_cards")
	var bay = _v(side, "_bay")
	if cards is Dictionary:
		for t in cards:
			var c = cards[t]
			if not _up(c):
				continue
			var key: = "card_unit" if bool(_v(c, "is_unit")) else "card_build"
			if int(_v(side, "_category")) == RtsSidebar.CAT_DEFENCES:
				key = "card_works"
			_add(out, c, key, {"title": String(_v(c, "label")), "tool": int(t), 
				"clip": bay if _up(bay) else null})


static func _field_radar(hud, out: Array) -> void :
	var fr = _v(hud, "_radar")
	if _up(fr):
		_add(out, fr, "radar_field")


static func _town(hud, out: Array) -> void :
	var tb = _v(hud, "_town")
	if _up(tb):
		_add(out, tb, "town")




static func _squad_bar(command, out: Array) -> void :
	var bar = _v(command, "_squad_bar")
	var tiles = _v(bar, "_tiles")
	if not (tiles is Array):
		return
	for t in tiles:
		if not _up(t):
			continue
		var vm = _v(t, "vm")
		var n: = int((vm as Dictionary).get("num", 0)) if vm is Dictionary else 0
		_add(out, t, "squad_tile", {"title": "SQUAD %d" % n if n > 0 else "SQUAD", 
			"n": str(n) if n > 0 else "1-9"})



static func _unit_roster(command, out: Array) -> void :
	var bar = _v(command, "_unit_roster")
	var items = _v(bar, "_items")
	if not (items is Array):
		return
	for it in items:
		if not _up(it):
			continue
		var e = _v(it, "e")
		if not (e is Dictionary) or (e as Dictionary).is_empty():
			continue
		var key: = int((e as Dictionary).get("key", 0))
		_add(out, it, "unit_mark", {"title": UnitFigures.title((e as Dictionary).fig, int((e as Dictionary).kind)), 
			"n": str(key) if key > 0 else "1-9"})


static func _army_bar(command, out: Array) -> void :
	var bar = _v(command, "_army_bar")
	var cards = _v(bar, "_cards")
	if not (cards is Array):
		return
	for c in cards:
		if _up(c):
			_add(out, c, "army_card", {"title": String(_v(c, "title"))})




static func _dossier(command, out: Array) -> void :
	var d = _v(command, "_dossier")
	if d == null:
		return

	var ds = _v(d, "_direct")
	if _up(ds):
		_add(out, ds, "direct_strip")
		var st = _v(ds, "state")
		if st is Dictionary and bool((st as Dictionary).get("on", false)) and ds.has_method("tool_rects"):
			var ks: = {1: "direct_smoke", 2: "direct_grenade", 3: "direct_suppress", 4: "direct_breach", 5: "direct_blow", 
				6: "direct_bound", 7: "direct_get_him", 8: "direct_field", 9: "direct_lens", 20: "direct_stance", 21: "direct_stance", 
				22: "direct_stance", 23: "direct_stance", 30: "direct_rule", 31: "direct_rule", 32: "direct_rule", 50: "direct_go", 
				51: "direct_go", 52: "direct_go"}
			for e in ds.call("_parts"):
				if ks.has(int(e[0])):
					_add(out, ds, ks[int(e[0])], {"rect": e[1], "depth": 1})
	var card = _v(d, "_card")
	if _up(card):
		_add(out, card, "man_card")
		_parts(out, card, [["_watch", "watch"], ["_stats_btn", "stats"]])
		var ab = _v(card, "_atgm_btn")
		if ab is Rect2 and (ab as Rect2).size.x > 0.0:
			var vm = _v(card, "vm")
			var act: = ""
			if vm is Dictionary and (vm as Dictionary).has("atgm"):
				act = String(((vm as Dictionary)["atgm"] as Dictionary).get("act", ""))
			_add(out, card, "atgm", {"rect": ab, "depth": 1, "title": act if act != "" else "LAUNCHER"})
		_chips(out, card)


	var pips = _v(d, "_pips")
	if _up(pips):
		_pips_card(out, pips)


	var foot = _v(d, "_foot")
	if _up(foot):
		_add(out, foot, "foot_bar")
		_order_rows(out, foot, _v(foot, "_throws"))
		var plays = _v(foot, "_plays")
		if plays is Array and not (plays as Array).is_empty():
			var pbox: Rect2 = plays[0]
			for r in plays:
				pbox = pbox.merge(r)
			_add(out, foot, "assault_plays", {"rect": pbox.grow(3.0), "depth": 1})
	var os = _v(d, "_orders")
	if _up(os):
		_add(out, os, "orders_strip")
		_order_rows(out, os, _v(os, "_parts"))
	var hull = _v(d, "_hull_card")
	if _up(hull):
		_add(out, hull, "hull_card")
		_parts(out, hull, [["_out_btn", "hull_out"]])
		_parts(out, hull, [["_watch", "watch"], ["_stats_btn", "stats"]], {"watch": "The camera follows it and keeps your view as it is.", 
			"stats": "Its figures, beside the card: its guns, what it takes from the front, the flank and the rear, the hull, and its gunner's rank."})
		_chips(out, hull)
	var roster = _v(d, "_roster")
	if _up(roster):
		_add(out, roster, "roster")
	var sq = _v(d, "_squad")
	if _up(sq):
		_squad_card(out, sq)
	var create = _v(d, "_create")
	if _up(create):
		_add(out, create, "create_squad")
	var tab = _v(d, "_tab")
	if _up(tab):
		_add(out, tab, "men_tab")
	var roll = _v(d, "_roll")
	if _up(roll):
		_add(out, roll, "roll")
		if roll.has_method("_close_rect"):
			_add(out, roll, "roll_close", {"rect": roll.call("_close_rect"), "depth": 1})
	var sheet = _v(d, "_sheet")
	if _up(sheet):
		_add(out, sheet, "stats_sheet")
		var cl = _v(sheet, "_close")
		if cl is Rect2 and (cl as Rect2).size.x > 0.0:
			_add(out, sheet, "stats_close", {"rect": cl, "depth": 1})

		var st: = _reader("res://scripts/ui/ui_guide_stats.gd")
		if st != null:
			st.call("gather", sheet, out)


	var sb = _v(_v(command, "game"), "sandbox")
	for p: Array in [["_strike_card", "strike_chip"], ["_nuke_card", "nuke_chip"]]:
		var chip = _v(sb, String(p[0]))
		if _up(chip):
			_add(out, chip, String(p[1]))



static func _parts(out: Array, card: Control, pairs: Array, says: = {}) -> void :
	for p: Array in pairs:
		var r = _v(card, String(p[0]))
		if r is Rect2 and (r as Rect2).size.x > 0.0:
			var extra: = {"rect": r, "depth": 1}
			if says.has(p[1]):
				extra["say"] = says[p[1]]
			_add(out, card, String(p[1]), extra)




static func _chips(out: Array, card: Control, rects = null) -> void :
	var cs = rects if rects != null else _v(card, "_chips")
	if not (cs is Array):
		return
	var keys: = ["ammo_auto", "ammo_save"]
	for i in mini((cs as Array).size(), keys.size()):
		var r = cs[i]
		if r is Rect2 and (r as Rect2).size.x > 0.0:
			_add(out, card, keys[i], {"rect": r, "depth": 1})



const ROW_KEYS: = {15: "orders_stance", 17: "orders_stance", 18: "orders_stance", 19: "orders_fire", 21: "orders_fire", 
	11: "orders_smoke", 12: "orders_grenade", 90: "orders_rocket", 24: "orders_breach", 25: "orders_blow", 1: "orders_secure", 
	26: "orders_bound", 
	2: "orders_unit", 3: "orders_unit", 4: "orders_unit", 5: "orders_unit", 6: "orders_unit", 7: "orders_unit", 8: "orders_unit", 
	30: "orders_pop", 31: "orders_shell", 32: "orders_shell", 

	33: "orders_mount_top", 34: "orders_mount_top"}


static func _order_rows(out: Array, card: Control, parts) -> void :
	if not (parts is Array):
		return
	for e in parts:
		var k: = String(ROW_KEYS.get(int(e[0]), ""))
		if k != "":
			_add(out, card, k, {"rect": e[1], "depth": 1})



static func _pips_card(out: Array, pc: Control) -> void :
	var vm = _v(pc, "vm")
	var n: = int((vm as Dictionary).get("num", 0)) if vm is Dictionary else 0

	var deck: bool = pc.has_method("_draw_meters")
	_add(out, pc, "squad_deck" if deck else "squad_card", {"title": "SQUAD %d" % n if n > 0 else ""})
	if not (vm is Dictionary):
		return
	var w: float = pc.size.x
	var rects = _v(pc, "_pips")
	if rects is Array and not (rects as Array).is_empty():
		var box: Rect2 = rects[0]
		for r in rects:
			box = box.merge(r)
		_add(out, pc, "deck_men" if deck else "pips_men", {"rect": box.grow(3.0), "depth": 1})
	if pc.has_method("ride_rect"):
		var rr: Rect2 = pc.call("ride_rect")
		if rr.size.x > 0.0:
			_add(out, pc, "ride", {"rect": rr, "depth": 1, "title": String((vm as Dictionary).get("ride", ""))})
	_order_rows(out, pc, _v(pc, "_rparts"))
	var hulls: Array = (vm as Dictionary).get("hulls", [])
	if not hulls.is_empty() and pc.get("_hulls_y") != null:
		_add(out, pc, "squad_hulls", {"rect": Rect2(8.0, float(pc.get("_hulls_y")), w - 16.0, 
			_k(pc, "HULL_H", 22.0) * float(hulls.size())), "depth": 1})
	if pc.has_method("standing_rect"):
		var sr: Rect2 = pc.call("standing_rect")
		if sr.size.x > 0.0:
			_add(out, pc, "standing_new", {"rect": sr, "depth": 1})
	if pc.has_method("disband_rect"):
		_add(out, pc, "disband", {"rect": pc.call("disband_rect"), "depth": 1})
	if pc.has_method("orders_rects"):
		_chips(out, pc, pc.call("orders_rects"))


static func _squad_card(out: Array, sq: Control) -> void :
	var vm = _v(sq, "vm")
	var n: = int((vm as Dictionary).get("num", 0)) if vm is Dictionary else 0
	_add(out, sq, "squad_card", {"title": "SQUAD %d" % n if n > 0 else ""})
	if not (vm is Dictionary):
		return
	var w: float = sq.size.x
	var paper: = bool(sq.call("_paper")) if sq.has_method("_paper") else false

	if not paper and sq.has_method("_coh_h") and sq.has_method("_ammo_h"):
		var sy: float = _k(sq, "TOP", 31.0) + float(sq.call("_coh_h")) + float(sq.call("_ammo_h"))
		_add(out, sq, "squad_shape", {"rect": Rect2(15.0, sy, _k(sq, "ICON_W", 34.0)
			* float(SquadFormation.picks().size()), _k(sq, "SHAPES_H", 30.0)), "depth": 1})


	var rows: Array = (vm as Dictionary).get("rows", [])
	var row_h: = _k(sq, "ROW_H", 20.0)
	var head_h: = _k(sq, "HEAD_H", 17.0)
	if not rows.is_empty() and sq.has_method("_row_y"):
		var y0: float = float(sq.call("_row_y", 0))
		var y1: float = float(sq.call("_row_y", rows.size() - 1)) + row_h
		_add(out, sq, "squad_men", {"rect": Rect2(8.0, y0, w - 16.0, y1 - y0), "depth": 1})
		var heads = sq.get("_heads")
		if heads is Array:
			for k in (heads as Array).size():
				var hy: float = float(sq.call("_row_y", int(heads[k]))) - head_h
				_add(out, sq, "squad_team", {"rect": Rect2(8.0, hy, w - 16.0, head_h), "depth": 1})
	var hulls: Array = (vm as Dictionary).get("hulls", [])
	if not hulls.is_empty() and sq.get("_hulls_y") != null:
		var hy0: = float(sq.get("_hulls_y"))
		_add(out, sq, "squad_hulls", {"rect": Rect2(8.0, hy0, w - 16.0, 
			_k(sq, "HULL_H", 22.0) * float(hulls.size())), "depth": 1})
	if sq.has_method("standing_rect"):
		var sr: Rect2 = sq.call("standing_rect")
		if sr.size.x > 0.0:
			_add(out, sq, "standing", {"rect": sr, "depth": 1})
	if not paper and sq.has_method("disband_rect"):
		_add(out, sq, "disband", {"rect": sq.call("disband_rect"), "depth": 1})
	if sq.has_method("orders_rects"):
		_chips(out, sq, sq.call("orders_rects"))




static func _base_panels(command, out: Array) -> void :
	var fm = _v(command, "_fob_menu")
	if _up(fm):
		var panel = _v(fm, "_panel")
		_add(out, panel if _up(panel) else fm, "fob_menu")
		for p: Array in [["_buy", "buy_lorry"], ["_buy_ammo", "buy_ammo"]]:
			var b = _v(fm, String(p[0]))
			if _up(b):
				_add(out, b, String(p[1]), {"depth": 1})
	var sm = _v(command, "_site_menu")
	var plate = _v(sm, "_plate")
	if _up(sm) and _up(plate):
		_add(out, plate, "site_menu")
		if sm.has_method("row_rect"):
			_add(out, plate, "site_cancel", {"rect": sm.call("row_rect"), "depth": 1})
	var help = _v(command, "_help_panel")
	if help != null and help.has_method("is_open") and bool(help.call("is_open")):
		var body = _v(help, "_body")
		var page = body.get_parent() if body != null and is_instance_valid(body) else null
		if _up(page):
			_add(out, page, "help", {"modal": true})
	var dp = _v(command, "_panel")
	var dpanel = _v(dp, "_panel")
	if _up(dpanel):
		_add(out, dpanel, "drone", {"modal": true})


static func _cursor_menus(command, out: Array) -> void :
	var ring = _v(command, "_build_ring")
	if ring != null and bool(_v(ring, "open")):
		var c = _v(ring, "_centre")
		var r: = float(_v(ring, "_r_out")) if _v(ring, "_r_out") != null else 182.0
		if c is Vector2:
			_add(out, ring, "build_ring", {"rect": Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0), 
				"noglow": true})
	for p: Array in [["_stance_menu", "orders_menu"], ["_ride_menu", "ride_menu"], 
			["_fort_menu", "fortify_menu"]]:
		var m = _v(command, String(p[0]))
		if m == null or not m.has_method("is_open") or not bool(m.call("is_open")):
			continue
		var panel = _v(m, "_panel")
		if _up(panel):
			_add(out, panel, String(p[1]))




static func _world_tabs(game, hud, out: Array) -> void :
	var fv = _v(game, "floor_view")
	if _up(fv):


		var fkey: = "floor_menu" if FloorView.one() else ("floor_tab_lit" if FloorView.click_on and not FloorView.old_tabs else "floor_tab")

		var rkey: = "floor_roof_far" if FloorView.any_zoom else "floor_roof"
		if fkey == "floor_menu" and FloorView.any_zoom:
			fkey = "floor_menu_far"
		var hits = _v(fv, "_hits")
		if hits is Dictionary:
			for b in hits:
				var rs0: Array = hits[b]
				for i0 in rs0.size():

					if rs0[i0] is Rect2 and ((rs0[i0] as Rect2).size.x > 0.0 or not FloorView.one()):
						_add(out, fv, rkey if i0 == 3 else fkey, {"rect": rs0[i0]})
		var bh = _v(fv, "_block_hits")
		if bh is Array:
			for bt in bh:
				if not (bt is Dictionary):
					continue
				var rs = (bt as Dictionary).get("rects", [])
				var u: = Rect2()
				for r in rs:
					if r is Rect2:
						u = r if u.size == Vector2.ZERO else u.merge(r)
				if u.size.x > 0.0:
					_add(out, fv, fkey, {"rect": u})
	var lt = hud.get_node_or_null("LevelTab") if hud != null and is_instance_valid(hud) else null
	if _up(lt):
		var words: = {"view": "TUNNELS", "up": "BRING UP", "down": "SEND DOWN", "blow": "BLOW"}
		var says: = {"blow": "Sets off the charge you placed down here."}
		var hl = _v(lt, "_hits")
		if hl is Array:
			for h in hl:
				if not (h is Dictionary) or not ((h as Dictionary).get("rect") is Rect2):
					continue
				var act: = String((h as Dictionary).get("act", "view"))
				var extra: = {"rect": (h as Dictionary)["rect"], "title": String(words.get(act, "TUNNELS"))}
				if says.has(act):
					extra["say"] = says[act]
				_add(out, lt, "level_tab", extra)




static func _match_plates(game, command, out: Array) -> void :
	var nc = _v(command, "_nuke_clock")
	if nc != null and is_instance_valid(nc):
		for c in nc.find_children("*", "Control", true, false):
			if _up(c) and (c as Control).mouse_filter == Control.MOUSE_FILTER_STOP:
				_add(out, c, "nuke")
	var sv = _v(game, "survival")
	var sh = _v(sv, "hud")
	var plate = _v(sh, "_plate")
	if _up(plate):
		_add(out, plate, "survival")
	var chat: = _chat_box(game)
	if chat != null:
		_add(out, chat, "chat")

	var rc = game.get_node_or_null("RadioChatter") if game != null and is_instance_valid(game) else null
	var radio = _v(rc, "chip")
	if _up(radio):
		_add(out, radio, "radio")


static func _chat_box(game) -> Control:
	if game == null or not is_instance_valid(game):
		return null
	var tree: SceneTree = (game as Node).get_tree()
	if tree == null:
		return null
	for n in tree.root.get_children():
		if n is CanvasLayer and n.get_script() != null\
		and String((n.get_script() as Script).get_global_name()) == "ChatBox":
			for c in n.get_children():
				if _up(c):
					return c
	return null






static func _campaign_battle(game, out: Array) -> void :
	var arr = _v(_v(game, "campaign"), "arrivals")
	if not _up(arr):
		return
	var rects = _v(arr, "drawn_rect")
	if rects is Dictionary:
		for k in rects:
			var r = rects[k]
			if r is Rect2 and (r as Rect2).size.x > 0.0:
				_add(out, arr, "arrivals", {"rect": r})




static func _sandbox(game, out: Array) -> void :
	if _v(game, "sandbox") == null:
		return
	var sb: = _reader("res://scripts/ui/ui_guide_sandbox.gd")
	if sb != null:
		sb.call("gather", game, out)




static func _reader(path: String) -> Script:
	if not ResourceLoader.exists(path):
		return null
	var s: = load(path) as Script
	return s if s != null and s.can_instantiate() else null




static func _campaign_map(game, out: Array) -> void :
	var map = _v(_v(game, "campaign"), "map")
	if map == null:
		return
	var script: = load("res://scripts/ui/ui_guide_map.gd") as Script
	if script != null:
		script.call("gather", map, out)






static func sweep(layers: Array, spots: Array, view: Rect2, skip: Array) -> Array:
	var found: Array = []
	var known: Array = []
	for s: Dictionary in spots:
		var n = s.get("node")
		if n != null and is_instance_valid(n):
			known.append((n as CanvasItem).get_global_transform() * Rect2(s.get("rect", 
				Rect2(Vector2.ZERO, (n as Control).size))))
	for layer in layers:
		if layer == null or not is_instance_valid(layer) or not (layer as CanvasLayer).visible:
			continue
		if skip.has(layer):
			continue
		for c in (layer as Node).find_children("*", "Control", true, false):
			var ctl: = c as Control

			if ctl.get_canvas_layer_node() != layer or not ctl.is_visible_in_tree():
				continue
			if ctl.mouse_filter != Control.MOUSE_FILTER_STOP and not (ctl is BaseButton):
				continue


			if ctl is Container and ctl.get_child_count() > 0:
				continue
			var g: = ctl.get_global_rect()
			if g.size.x < 4.0 or g.size.y < 4.0 or not view.intersects(g):
				continue

			if g.size.x * g.size.y > view.size.x * view.size.y * 0.6:
				continue
			if _covered(g, known):
				continue
			var title: = ""
			if ctl is Button and (ctl as Button).text.strip_edges() != "":
				title = (ctl as Button).text.strip_edges().to_upper()
			else:
				title = String(ctl.name).capitalize().to_upper()
			found.append({"node": ctl, "key": UNKNOWN, "title": title, "depth": 0})
			known.append(g)
	return found



static func _covered(g: Rect2, known: Array) -> bool:
	var area: = g.size.x * g.size.y
	var inside: = 0.0
	for k: Rect2 in known:
		var i: = g.intersection(k)
		inside += i.size.x * i.size.y
		if inside >= area * 0.6:
			return true
	return false
