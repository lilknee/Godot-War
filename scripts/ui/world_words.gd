class_name WorldWords
extends RefCounted





































static var on: bool = not UserArgs.args.has("--oldworldwords") and not UserArgs.args.has("--oldhud")


enum Tone{SAY, QUIET, WARN, BAD}



const PLATE_H: = 26.0
const PLATE_PAD: = 11.0
const PLATE_PX: = 10

const NAME_PX: = 12
const LINE_PX: = 9
const NAME_Y: = 18.0
const LINE_PITCH: = 13.0
const LINE_GAP: = 15.0
const FOOT: = 10.0
const HELD_PAD: = 11.0


const HELD_GAP: = 6.0
const HELD_LIFT: = 4.0

const TICK_K: = 0.2
const TICK_MIN: = 6.0
const TICK_MAX: = 26.0

static var UNDER: = Color(0.0, 0.0, 0.0, 0.38)
const LINE_W: = 1.6
const UNDER_W: = 3.6
const DASH: = 8.0

const POLE_H: = 24.0
const RING_R: = 5.5








static var MEN_GOLD: = Color(0.86, 0.66, 0.3)




static func men(old: Color, gold: Color = MEN_GOLD) -> Color:
	return Color(gold, old.a) if on else old




static func men_flat(old: Color) -> Color:
	return Color(HudLook.GOLD, old.a) if on else old



static func move_ink(move: int, hull: int) -> int:
	return hull if on else move


static func ink(tone: int) -> Color:
	match tone:
		Tone.QUIET:
			return Dossier.DIM
		Tone.WARN:
			return Dossier.WARN
		Tone.BAD:
			return Dossier.BAD
	return Dossier.INK



static func refusal(why: String) -> Tone:
	return Tone.BAD if why.contains("ENEMY") else Tone.WARN



static func typeset(s: String) -> String:
	var out: = Dossier.typeset(s.strip_edges())
	while out.contains("   "):
		out = out.replace("   ", "  ")
	return out.replace("  ", " · ")




static func plate(c: CanvasItem, centre: Vector2, text: String, tone: int = Tone.SAY, keep_in: = false) -> void :
	if text == "":
		return
	Dossier.type()
	var s: = typeset(text)
	var tw: = Dossier.width(Dossier.caps_font, s, PLATE_PX)
	var w: = ceilf(tw + PLATE_PAD * 2.0)
	var r: = Rect2(roundf(centre.x - w * 0.5), roundf(centre.y - PLATE_H * 0.5), w, PLATE_H)
	if keep_in:
		var vs: = c.get_viewport_rect().size
		r.position.x = clampf(r.position.x, 12.0, maxf(12.0, vs.x - w - 12.0))
		r.position.y = clampf(r.position.y, 12.0, maxf(12.0, vs.y - PLATE_H - 12.0))
	HudLook.pane(c, r, 1.0, true)
	Dossier.words(c, Dossier.caps_font, Vector2(r.position.x + PLATE_PAD, r.position.y + PLATE_H * 0.5 + 3.6), s, 
		PLATE_PX, ink(tone))




static func old_centre(mid_x: float, base_y: float, px: = 15) -> Vector2:
	return Vector2(mid_x, base_y - (float(px) - 5.0) * 0.5)





static func held_mark(c: CanvasItem, ring: PackedVector2Array, gold_ink: Color = HudLook.GOLD) -> void :
	if ring.size() < 4:
		return
	var gold: = Color(gold_ink, 0.95)
	for k in 4:
		var p: = ring[k]
		var a: = ring[(k + 3) % 4]
		var b: = ring[(k + 1) % 4]
		var la: = clampf(p.distance_to(a) * TICK_K, TICK_MIN, TICK_MAX)
		var lb: = clampf(p.distance_to(b) * TICK_K, TICK_MIN, TICK_MAX)
		var arm: = PackedVector2Array([p + (a - p).normalized() * la, p, p + (b - p).normalized() * lb])
		c.draw_polyline(arm, UNDER, UNDER_W, true)
		c.draw_polyline(arm, gold, LINE_W, true)






static func held_foot(cam: Camera3D, o: Node3D, anchor: Vector2) -> Vector2:
	if not (o is Facility):
		return anchor + Vector2(0.0, HELD_LIFT)
	var it: = SiteTags.outline(o, 1.0)
	var at: Vector3 = it.at
	var up: = Vector3.UP * float(it.high)
	var mid: = cam.unproject_position(at + up)
	var top: = mid.y
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			top = minf(top, cam.unproject_position(at + (it.x as Vector3) * sx + (it.z as Vector3) * sz + up).y)
	return Vector2(mid.x, top - HELD_GAP)




static func held_words(c: CanvasItem, foot: Vector2, lines: Array) -> void :
	if lines.is_empty():
		return
	Dossier.type()
	var name_s: = typeset(String(lines[0]))
	var w: = Dossier.width(Dossier.caps_font, name_s, NAME_PX)
	var said: Array[String] = []
	for i in range(1, lines.size()):
		var s: = typeset(String(lines[i]))
		said.append(s)
		w = maxf(w, Dossier.width(Dossier.caps_font, s, LINE_PX))
	var pw: = ceilf(w + HELD_PAD * 2.0)
	var ph: = NAME_Y + FOOT
	if not said.is_empty():
		ph += LINE_GAP + LINE_PITCH * float(said.size() - 1)
	var r: = Rect2(roundf(foot.x - pw * 0.5), roundf(foot.y - ph), pw, ph)
	HudLook.pane(c, r, 1.0, true)
	var nw: = Dossier.width(Dossier.caps_font, name_s, NAME_PX)
	Dossier.words(c, Dossier.caps_font, Vector2(roundf(r.position.x + (pw - nw) * 0.5), r.position.y + NAME_Y), 
		name_s, NAME_PX, Dossier.INK)
	var y: = r.position.y + NAME_Y + LINE_GAP
	for s in said:
		var lw: = Dossier.width(Dossier.caps_font, s, LINE_PX)
		Dossier.words(c, Dossier.caps_font, Vector2(roundf(r.position.x + (pw - lw) * 0.5), y), s, LINE_PX, 
			Dossier.DIM)
		y += LINE_PITCH




static func rally_line(c: CanvasItem, a: Vector2, b: Vector2, flag: bool, gold_ink: Color = HudLook.GOLD) -> void :
	var gold: = Color(gold_ink, 0.95)
	c.draw_dashed_line(a, b, UNDER, UNDER_W, DASH, true, true)
	c.draw_dashed_line(a, b, gold, LINE_W, DASH, true, true)
	if flag:
		rally_flag(c, b, gold_ink)




static func rally_flag(c: CanvasItem, b: Vector2, gold_ink: Color = HudLook.GOLD) -> void :
	var gold: = Color(gold_ink, 0.96)
	c.draw_arc(b, RING_R, 0.0, TAU, 24, UNDER, UNDER_W - 0.4, true)
	c.draw_arc(b, RING_R, 0.0, TAU, 24, gold, 1.4, true)
	var pole: = b + Vector2(0.0, - POLE_H)
	c.draw_line(b, pole, UNDER, 3.2, true)
	c.draw_line(b, pole, Color(Dossier.INK, 0.95), 1.4, true)
	var pen: = PackedVector2Array([pole, pole + Vector2(13.0, 4.5), pole + Vector2(0.0, 9.0)])
	var shade: = PackedVector2Array()
	for p in pen:
		shade.append(p + Vector2(1.0, 1.5))
	c.draw_colored_polygon(shade, Color(0.0, 0.0, 0.0, 0.3))
	c.draw_colored_polygon(pen, gold)
	c.draw_circle(b, 1.6, gold)
