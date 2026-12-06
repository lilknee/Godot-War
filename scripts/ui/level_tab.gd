class_name LevelTab
extends Control










































const TAB_H: = 22.0

const PAD: = 9.0
const ICON_W: = 16.0

const METER_W: = 98.0

const OFFSET: = Vector2(12.0, -30.0)

const SHOW_RANGE: = 120.0

const METER_H: = 9.0
const METER_GAP: = 3.0


enum Icon{NONE, INTO, OUT, DOWN, UP}
static var COL_METER_BG: = Color(0.0, 0.0, 0.0, 0.45)

static var COL_FOE: = Color(1.0, 0.62, 0.52, 1.0)

static var way_down_on: bool = not UserArgs.args.has("--oldtunnelkey")

var game: Node = null


var _hits: Array = []






static var header_clear: bool = not UserArgs.args.has("--oldtunnelheader")



func _header_y(x0: float, w: float, h: float) -> float:
	var y: = 54.0
	if not header_clear:
		return y
	var taken: Array[Rect2] = ScreenFit.standing_now(get_tree().root, get_viewport_rect())
	for _i in 6:
		var r: = Rect2(Vector2(x0, y), Vector2(w, h)).grow(3.0)
		var moved: = false
		for p: Rect2 in taken:
			if p.intersects(r):
				y = maxf(y, p.end.y + 4.0)
				moved = true
		if not moved:
			break
	return y


func _ready() -> void :
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Dossier.type()


func _process(_delta: float) -> void :
	queue_redraw()


func _draw() -> void :
	_hits.clear()
	if game == null:
		return



	if not bool(game.get("view_below")):
		_draw_trench_dumps()
	if game.get("tunnels") == null or not TunnelNet.enabled:
		return
	var tn: TunnelNet = game.tunnels
	var below: bool = bool(game.get("view_below"))
	var cmd = game.get("command")
	var team: = int(game.get("player_team"))
	var held_up: int = cmd.held_on_storey(false) if cmd != null and cmd.has_method("held_on_storey") else 0
	var held_down: int = cmd.held_on_storey(true) if cmd != null and cmd.has_method("held_on_storey") else 0
	var cam: = get_viewport().get_camera_3d()


	var dig: Dictionary = tn.dig.status(team) if DigParty.on and tn.dig != null else {}
	if below:


		var vw: = get_viewport_rect().size.x
		var sw: = _tag_w("SURFACE", true)
		var row_w: = sw + (6.0 + _tag_w("BRING %d UP" % held_down, true) if held_down > 0 else 0.0)\
		+ (6.0 + DigTag.width(dig) if not dig.is_empty() else 0.0)
		var r: = Rect2(Vector2(vw * 0.5 - sw * 0.5, _header_y(vw * 0.5 - sw * 0.5, row_w, TAB_H + 2.0)), 
			Vector2(sw, TAB_H + 2.0))
		_tab(r, Icon.OUT, "SURFACE", Dossier.INK, true)
		_hits.append({"rect": r, "act": "view", "hatch": null})
		if way_down_on:
			_tip(r, "SURFACE")
		var top_x: = r.end.x + 6.0
		if held_down > 0:
			var up_words: = "BRING %d UP" % held_down
			var ra: = Rect2(Vector2(r.end.x + 6.0, r.position.y), 
				Vector2(_tag_w(up_words, true), r.size.y))
			_tab(ra, Icon.UP, up_words, Dossier.INK, false)
			_hits.append({"rect": ra, "act": "up", "hatch": null})
			top_x = ra.end.x + 6.0
		if not dig.is_empty():
			_dig_top(dig, Vector2(top_x, r.position.y), r.size.y, team)
		if cam == null:
			return


		var pivot: Vector3 = game.camera_focus() if game.has_method("camera_focus") else Vector3.ZERO
		if not dig.is_empty():
			_dig_faces(dig, cam, pivot, team)
		for e: TunnelEntrance in tn.entrances:
			if not is_instance_valid(e) or not e.built or not _known(cmd, e, team):
				continue
			if e.global_position.distance_to(pivot) > SHOW_RANGE:
				continue
			var at3: Vector3 = e.ladder_foot() + Vector3(0.7, 0.0, 0.6)
			if cam.is_position_behind(at3):
				continue
			var at: = cam.unproject_position(at3) + OFFSET
			var y: = at.y
			if held_down > 0:
				var rh: = Rect2(Vector2(at.x, y), Vector2(_tag_w("UP HERE", true), TAB_H))
				_tab(rh, Icon.UP, "UP HERE", Dossier.INK, false)
				_hits.append({"rect": rh, "act": "up", "hatch": e})
				y += TAB_H + METER_GAP
			_meter(e, Vector2(at.x, y), METER_W, team)


		for c: Vector2i in tn.fixtures:
			var f = tn.fixtures[c]
			if f == null or not is_instance_valid(f) or not f.built or f.team != team:
				continue
			if f.global_position.distance_to(pivot) > SHOW_RANGE:
				continue
			if f is TunnelCharge and not f.blown:
				var bp: Vector3 = f.tab_point()
				if cam.is_position_behind(bp):
					continue
				var bw: = _tag_w("BLOW", false)
				var bat: = cam.unproject_position(bp) + Vector2( - bw * 0.5, -14.0)
				var rb: = Rect2(bat, Vector2(bw, TAB_H))
				_tab(rb, Icon.NONE, "BLOW", Dossier.BAD, false)
				_hits.append({"rect": rb, "act": "blow", "hatch": null, "cell": c})
			elif f is TunnelDump:
				var dp: Vector3 = f.global_position + Vector3.UP * 1.9
				if cam.is_position_behind(dp):
					continue
				_dump_tag(cam.unproject_position(dp), f)
		return

	var vw2: = get_viewport_rect().size.x
	var dig_x: = vw2 * 0.5 - (DigTag.width(dig) * 0.5 if not dig.is_empty() else 0.0)
	var head_y: = 54.0
	var hatch_here: bool = way_down_on and _has_hatch(tn, cmd, team)
	if hatch_here or not dig.is_empty():
		var tw0: = _tag_w("TUNNELS", true) if hatch_here else 0.0
		var x0: = vw2 * 0.5 - tw0 * 0.5 if hatch_here else dig_x
		var w0: = tw0 + (6.0 if hatch_here and not dig.is_empty() else 0.0)\
		+ (DigTag.width(dig) if not dig.is_empty() else 0.0)
		head_y = _header_y(x0, w0, TAB_H + 2.0)
	if hatch_here:
		var tw: = _tag_w("TUNNELS", true)
		var rt: = Rect2(Vector2(vw2 * 0.5 - tw * 0.5, head_y), Vector2(tw, TAB_H + 2.0))
		_tab(rt, Icon.INTO, "TUNNELS", Dossier.DIM, false)
		_hits.append({"rect": rt, "act": "below", "hatch": null})
		_tip(rt, "TUNNELS")
		dig_x = rt.end.x + 6.0
	if not dig.is_empty():
		_dig_top(dig, Vector2(dig_x, head_y), TAB_H + 2.0, team)
	if cam == null:
		return
	var pivot2: Vector3 = game.camera_focus() if game.has_method("camera_focus") else Vector3.ZERO
	for e: TunnelEntrance in tn.entrances:
		if not is_instance_valid(e) or not e.built or not _known(cmd, e, team):
			continue
		if e.global_position.distance_to(pivot2) > SHOW_RANGE:
			continue
		var at3: = e.global_position + Vector3(0.6, 0.0, -0.6)
		if cam.is_position_behind(at3):
			continue
		var at: = cam.unproject_position(at3) + OFFSET
		var r: = Rect2(at, Vector2(_tag_w("TUNNEL", true), TAB_H))
		_tab(r, Icon.INTO, "TUNNEL", Dossier.DIM if e.team == team else COL_FOE, false)
		_hits.append({"rect": r, "act": "view", "hatch": e})
		var w: = r.size.x
		if held_up > 0:
			var down_words: = "SEND %d DOWN" % held_up
			var dw: = _tag_w(down_words, true)
			var ra: = Rect2(Vector2(r.end.x + 4.0, r.position.y), Vector2(dw, TAB_H))
			_tab(ra, Icon.DOWN, down_words, Dossier.INK, false)
			_hits.append({"rect": ra, "act": "down", "hatch": e})
			w += 4.0 + dw
		w = maxf(w, METER_W)
		_meter(e, Vector2(r.position.x, r.end.y + METER_GAP), w, team)




func _dig_top(dig: Dictionary, at: Vector2, h: float, team: int) -> void :
	var w: = DigTag.width(dig)
	var vw: = get_viewport_rect().size.x
	var r: = Rect2(Vector2(clampf(at.x, 8.0, maxf(vw - w - 8.0, 8.0)), at.y), Vector2(w, h))
	DigTag.draw(self, r, dig, mini(DigTag.hands(dig), DigParty.SIZE), team)
	_hits.append({"rect": r, "act": "dig", "hatch": null})



func _dig_faces(dig: Dictionary, cam: Camera3D, pivot: Vector3, team: int) -> void :
	var w: = DigTag.width(dig)
	var vs: = get_viewport_rect().size
	for a: Dictionary in DigTag.anchors(dig, pivot):
		var at3: Vector3 = a.at
		if at3.distance_to(pivot) > SHOW_RANGE or cam.is_position_behind(at3):
			continue
		var p: = cam.unproject_position(at3) + Vector2( - w * 0.5, - TAB_H - 10.0)
		if p.x < - w or p.x > vs.x or p.y < 84.0 - TAB_H or p.y > vs.y:
			continue
		var r: = Rect2(Vector2(clampf(p.x, 8.0, maxf(vs.x - w - 8.0, 8.0)), clampf(p.y, 84.0, vs.y - TAB_H - 8.0)), 
			Vector2(w, TAB_H))
		DigTag.draw(self, r, dig, mini(int(a.hands), DigParty.SIZE), team)



func _go_dig() -> void :
	var tn = game.get("tunnels")
	if tn == null or tn.dig == null:
		return
	var pivot: Vector3 = game.camera_focus() if game.has_method("camera_focus") else Vector3.ZERO
	var marks: Array = DigTag.anchors(tn.dig.status(int(game.get("player_team"))), pivot)
	if marks.is_empty():
		if not bool(game.get("view_below")):
			_go_below()
		return
	var best: Dictionary = marks[0]
	for a: Dictionary in marks:
		if int(a.hands) > int(best.hands):
			best = a
	var at: Vector3 = best.at
	game.look_at_ground(Vector3(at.x, 0.0, at.z))
	if not bool(game.get("view_below")):
		game.set_view_below(true)




func _draw_trench_dumps() -> void :
	var tr = game.get("trench")
	if tr == null or not tr.has_method("dumps_of"):
		return
	var cam: = get_viewport().get_camera_3d()
	if cam == null:
		return
	var team: = int(game.get("player_team"))
	var pivot: Vector3 = game.camera_focus() if game.has_method("camera_focus") else Vector3.ZERO
	for f in tr.dumps_of(team):
		if f.global_position.distance_to(pivot) > SHOW_RANGE:
			continue
		var dp: Vector3 = f.global_position + Vector3.UP * 1.9
		if cam.is_position_behind(dp):
			continue
		_dump_tag(cam.unproject_position(dp), f)



func _has_hatch(tn: TunnelNet, cmd, team: int) -> bool:
	for e: TunnelEntrance in tn.entrances:
		if is_instance_valid(e) and e.built and _known(cmd, e, team):
			return true
	return false




func _go_below() -> void :
	var tn = game.get("tunnels")
	if tn == null or not TunnelNet.enabled:
		return
	var cmd = game.get("command")
	var team: = int(game.get("player_team"))
	var pivot: Vector3 = game.camera_focus() if game.has_method("camera_focus") else Vector3.ZERO
	var best: TunnelEntrance = null
	var best_d: = INF
	for e: TunnelEntrance in tn.entrances:
		if not is_instance_valid(e) or not e.built or not _known(cmd, e, team):
			continue
		var d: = e.global_position.distance_to(pivot) + (0.0 if e.team == team else 5000.0)
		if d < best_d:
			best_d = d
			best = e
	if best == null:
		return
	if best.global_position.distance_to(pivot) > SHOW_RANGE:
		game.look_at_ground(best.global_position)
	game.set_view_below(true)



func _tip(r: Rect2, what: String) -> void :
	if not KeyTips.on() or not r.has_point(KeyTips.pointer(self)):
		return
	var k: = KeyTips.key_for(what)
	KeyTips.cap(self, r.end.x + 7.0 + KeyTips.cap_w(k), r.position.y + r.size.y * 0.5, k, true, true)



func _unhandled_input(e: InputEvent) -> void :
	if not way_down_on or game == null or not (e is InputEventKey):
		return
	var k: = e as InputEventKey
	if not k.pressed or k.echo or k.ctrl_pressed or k.meta_pressed or k.alt_pressed or not KeyTips.tunnel_key(k):
		return
	if game.get("tunnels") == null or not TunnelNet.enabled:
		return
	if bool(game.get("view_below")):
		game.set_view_below(false)
	else:
		_go_below()
	get_viewport().set_input_as_handled()




static func _known(cmd, e: TunnelEntrance, team: int) -> bool:
	if cmd != null and cmd.has_method("hatch_known"):
		return cmd.hatch_known(e)
	return e.team == team



static func _tag_w(words: String, icon: bool) -> float:
	return PAD * 2.0 + (ICON_W if icon else 0.0) + Dossier.width(Dossier.caps_font, words, 9)




func _tab(r: Rect2, icon: int, words: String, col: Color, on: bool) -> void :
	Dossier.tab_glass(self, r, on)
	if on:
		draw_rect(Rect2(r.position.x + 1.0, r.end.y - 2.0, r.size.x - 2.0, 1.5), Dossier.GOLD)
	var x: = r.position.x + PAD
	var mid: = r.position.y + r.size.y * 0.5
	if icon != Icon.NONE:
		_arrow(Vector2(x + 5.0, mid), icon)
		x += ICON_W
	Dossier.words(self, Dossier.caps_font, Vector2(x, mid + 3.5), words, 9, col)




func _arrow(c: Vector2, icon: int) -> void :
	var w: = 1.4
	match icon:
		Icon.INTO:
			draw_line(c + Vector2(-4.5, -4.0), c + Vector2(4.5, -4.0), Dossier.DIM, w, true)
			draw_polyline(PackedVector2Array([c + Vector2(-3.5, -0.5), c + Vector2(0.0, 3.0), 
				c + Vector2(3.5, -0.5)]), Dossier.DIM, w, true)
		Icon.OUT:
			draw_line(c + Vector2(-4.5, 4.0), c + Vector2(4.5, 4.0), Dossier.GOLD, w, true)
			draw_polyline(PackedVector2Array([c + Vector2(-3.5, 0.5), c + Vector2(0.0, -3.0), 
				c + Vector2(3.5, 0.5)]), Dossier.GOLD, w, true)
		Icon.DOWN, Icon.UP:
			var s: = 1.0 if icon == Icon.DOWN else -1.0
			draw_line(c + Vector2(0.0, -4.5 * s), c + Vector2(0.0, 4.0 * s), Dossier.CALM, w, true)
			draw_polyline(PackedVector2Array([c + Vector2(-3.0, 1.0 * s), c + Vector2(0.0, 4.0 * s), 
				c + Vector2(3.0, 1.0 * s)]), Dossier.CALM, w, true)



func _dump_tag(at: Vector2, f) -> void :
	var stock: = "%d / %d" % [int(f.stock), int(TunnelDump.MAX)]
	var nw: = Dossier.width(Dossier.caps_font, "DUMP", 9)
	var w: = PAD * 2.0 + nw + 8.0 + Dossier.width(Dossier.num_font, stock, 12)
	var r: = Rect2(at + Vector2( - w * 0.5, -12.0), Vector2(w, TAB_H))
	Dossier.tab_glass(self, r, false)
	var base: = r.position.y + r.size.y * 0.5 + 3.5
	Dossier.words(self, Dossier.caps_font, Vector2(r.position.x + PAD, base), "DUMP", 9, Dossier.MUTE)
	Dossier.words(self, Dossier.num_font, Vector2(r.position.x + PAD + nw + 8.0, base + 0.5), 
		stock, 12, Dossier.INK)




func _meter(e: TunnelEntrance, at: Vector2, w: float, team: int) -> void :
	var st: Dictionary = e.passage_state()
	if st.is_empty():
		return
	var total: = int(st.total)
	var through: = int(st.through)
	var frac: = float(through) / float(maxi(total, 1))
	var r: = Rect2(at, Vector2(w, METER_H + 10.0))
	Dossier.tab_glass(self, r, false)
	var bar: = Rect2(at + Vector2(PAD, (r.size.y - 3.0) * 0.5), Vector2(w * 0.42, 3.0))
	draw_rect(bar, COL_METER_BG, true)
	var acc: Color = Game.TEAM_ACCENT[team % Game.TEAM_ACCENT.size()]
	if bool(st.done):
		acc = Dossier.CALM
	if frac > 0.0:
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * frac, bar.size.y)), acc, true)
	var word: = "%d / %d %s" % [through, total, "DOWN" if bool(st.down) else "UP"]
	var waiting: = int(st.waiting)
	if waiting > 0 and not bool(st.done):
		word += ", %d WAIT" % waiting
	Dossier.words(self, Dossier.caps_font, Vector2(bar.end.x + 7.0, r.position.y + r.size.y * 0.5 + 3.5), 
		word, 9, Dossier.WARN if waiting > 0 and not bool(st.done) else Dossier.DIM)



func _input(e: InputEvent) -> void :
	if not (e is InputEventMouseButton) or not e.pressed or e.button_index != MOUSE_BUTTON_LEFT:
		return
	if game == null or game.get("tunnels") == null:
		return
	var p: Vector2 = e.position
	for h: Dictionary in _hits:
		if not (h.rect as Rect2).has_point(p):
			continue
		var cmd = game.get("command")
		match String(h.act):
			"view":
				game.set_view_below( not bool(game.get("view_below")))
			"below":
				_go_below()
			"dig":
				_go_dig()
			"down":
				if cmd != null:
					cmd.order_tunnel(true, h.hatch)
			"up":
				if cmd != null:
					cmd.order_tunnel(false, h.hatch)
			"blow":
				if cmd != null:
					cmd.blow_charge(h.cell)
		get_viewport().set_input_as_handled()
		return
