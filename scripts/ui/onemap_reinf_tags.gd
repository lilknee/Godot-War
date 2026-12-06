class_name OneMapReinfTags
extends Control














const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
const ETA: = preload("res://scripts/logistics/campaign_eta.gd")

const RISE: = 46.0
const MARGIN: = 18.0
const ROOM_TOP: = 58.0
const ROOM_BOTTOM: = 96.0

var c = null
var _groups: Array = []
var _seen_pub: = -1


func setup(campaign) -> void :
	c = campaign
	name = "OneMapReinfTags"
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	ScreenFit.allow_off(self)


func _showing() -> bool:
	if c == null or c.onemap == null or c.live < 0 or c.map == null or c.map.shown():
		return false
	if c.game.hud != null and is_instance_valid(c.game.hud) and not bool(c.game.hud.ui_on):
		return false
	return get_viewport().get_camera_3d() != null


func _process(delta: float) -> void :
	if not _showing():
		if not _groups.is_empty():
			_groups.clear()
			queue_redraw()
		return
	if c.publish_n != _seen_pub:
		_seen_pub = c.publish_n
		_groups = (c.snap.get("reinf", []) as Array).duplicate(true)
	else:
		var spd: float = c.war_speed()
		for g in _groups:
			g.eta = maxf(0.0, float(g.eta) - delta * spd)
	queue_redraw()


func _room(view: Vector2) -> Rect2:
	var cw: = 0.0
	var cmd = c.game.command
	if cmd != null and is_instance_valid(cmd) and cmd.has_method("console_width"):
		cw = float(cmd.console_width())
	return Rect2(MARGIN, ROOM_TOP, maxf(view.x - cw - MARGIN * 2.0, 60.0), 
		maxf(view.y - ROOM_TOP - ROOM_BOTTOM, 60.0))


func _draw() -> void :
	if _groups.is_empty() or not _showing():
		return
	var cam: = get_viewport().get_camera_3d()
	Dossier.type()
	var view: = get_viewport_rect().size
	var room: = _room(view)
	var mine: int = c.player_side

	var taken: Array = []
	var cmd = c.game.command
	if cmd != null and is_instance_valid(cmd) and cmd.has_method("panel_rects"):
		taken.append_array(cmd.panel_rects())
	for g in _groups:
		var ours: = int(g.side) == mine
		var col: Color = GLASS.BLUE if ours else NatoSymbol.RED.lightened(0.15)
		var l: Vector3 = c.front.local_of(c.live, g.at)
		var p: = cam.unproject_position(Vector3(l.x, 0.0, l.z))
		var word: = "REINFORCEMENTS" if ours else "ENEMY REINFORCEMENTS"
		var clock: = "IN " + ETA.clock(float(g.eta))
		var many: = "%d UNIT%s" % [int(g.units), "" if int(g.units) == 1 else "S"]
		if int(g.men) > 0:
			many += " · %d MEN" % int(g.men)
		elif int(g.hulls) > 0:
			many += " · %d HULL%s" % [int(g.hulls), "" if int(g.hulls) == 1 else "S"]
		if room.has_point(p):
			_tag(p, col, word, clock, many, taken)
		else:
			_edge(p, room, col, "OURS" if ours else "ENEMY", clock, taken)



func _tag(p: Vector2, col: Color, word: String, clock: String, many: String, taken: Array) -> void :
	draw_arc(p, 7.0, 0.0, TAU, 24, Color(col, 0.9), 1.6, true)
	draw_arc(p, 12.0, 0.0, TAU, 28, Color(col, 0.35), 1.0, true)
	var ww: = Dossier.width(Dossier.caps_font, word, 9)
	var cw: = Dossier.width(Dossier.num_font, clock, 12)
	var mw: = Dossier.width(Dossier.caps_font, many, 8)
	var w: = maxf(ww, cw + 10.0 + mw) + 34.0
	var r: = Rect2(p + Vector2( - w * 0.5, - RISE - 34.0), Vector2(w, 34.0))

	for t: Rect2 in taken:
		if t.intersects(r):
			r.position.y = t.position.y - r.size.y - 4.0
	taken.append(r)
	draw_line(p + Vector2(0.0, -12.0), Vector2(p.x, r.end.y), Color(col, 0.55), 1.0, true)
	draw_rect(r, Color(0.035, 0.04, 0.05, 0.72))
	draw_rect(Rect2(r.position, Vector2(2.0, r.size.y)), col)
	GLASS.chevron(self, r.position + Vector2(13.0, 12.0), Vector2(0.0, 1.0), 3.6, col, 1.5)
	Dossier.words(self, Dossier.caps_font, r.position + Vector2(24.0, 14.0), word, 9, col.lightened(0.25))
	var cx: = Dossier.words(self, Dossier.num_font, r.position + Vector2(24.0, 29.0), clock, 12, Dossier.INK)
	Dossier.words(self, Dossier.caps_font, r.position + Vector2(24.0 + cx + 10.0, 28.0), many, 8, Dossier.MUTE)



func _edge(p: Vector2, room: Rect2, col: Color, who: String, clock: String, taken: Array) -> void :
	var mid: = room.get_center()
	var d: = p - mid
	if d.length_squared() < 1.0:
		return
	var k: = INF
	if absf(d.x) > 0.001:
		k = minf(k, (room.size.x * 0.5 - 8.0) / absf(d.x))
	if absf(d.y) > 0.001:
		k = minf(k, (room.size.y * 0.5 - 8.0) / absf(d.y))
	var at: = mid + d * k
	var dir: = d.normalized()
	var text: = "%s  %s" % [who, clock]
	var tw: = Dossier.width(Dossier.caps_font, text, 9)
	var r: = Rect2(at - Vector2(tw * 0.5 + 16.0, 11.0), Vector2(tw + 32.0, 22.0))
	r.position.x = clampf(r.position.x, room.position.x, room.end.x - r.size.x)
	r.position.y = clampf(r.position.y, room.position.y, room.end.y - r.size.y)

	var step: = (r.size.y + 3.0) * (-1.0 if r.position.y > room.get_center().y else 1.0)
	for _try in 12:
		var hit: = false
		for t: Rect2 in taken:
			if t.intersects(r):
				hit = true
				break
		if not hit:
			break
		r.position.y = clampf(r.position.y + step, room.position.y, room.end.y - r.size.y)
	taken.append(r)
	draw_rect(r, Color(0.035, 0.04, 0.05, 0.62))
	GLASS.chevron(self, r.position + Vector2(11.0, 11.0), dir, 3.4, col, 1.5)
	Dossier.words(self, Dossier.caps_font, r.position + Vector2(22.0, 15.0), text, 9, col.lightened(0.25))
