class_name DemoFront
extends RefCounted























































static var on: bool = (OS.has_feature("demo") or UserArgs.args.has("--demo")
	or OS.has_feature("demofront") or UserArgs.args.has("--demofront"))\
	and not UserArgs.args.has("--nodemofront")






static var look: int = _look()
const LOOK_NAME: = ["", "WORDMARK", "PLATE", "BAND"]




const WORD: = "COMING IN EARLY ACCESS"


const OPEN_MODES: = ["TUTORIAL", "SKIRMISH RTS"]


const FIRST_OPEN: = ["SINGLE PLAYER", "REPLAYS", "OPTIONS", "CREDITS", "QUIT"]

const REPLAY_MARK: = "demo"

const REPLAY_REFUSED: = "it was not recorded in the demo"

const GENERAL: = "experimental_v2"

const ENEMY_NOTE: = "The demo is the West against the East."

const FOG: = 1

const SKIRMISH_WORD: = "DEMO SKIRMISH"


static func _look() -> int:
	for a in UserArgs.args:
		if a.begins_with("--comingsoon="):
			return clampi(int(a.substr(13)), 1, 3)
	return 2


static func mode_locked(word: String) -> bool:
	return on and not OPEN_MODES.has(word)




static func map_locked(i: int, open: int) -> bool:
	return on and i != open



static func faction_locked(i: int) -> bool:
	return on and i == Faction.Kind.REBELS



static func first_locked(word: String) -> bool:
	return on and not FIRST_OPEN.has(word.strip_edges())



static func side_locked(i: int) -> bool:
	return on and i != Faction.Kind.BLUE



static func enemy_locked(i: int) -> bool:
	return on and i != Faction.Kind.RED



static func size_of(size: int) -> int:
	return clampi(size, 1, 2)




static func has_match(c: MatchConfig) -> bool:
	return c != null and c.mode == MatchConfig.Mode.RTS and c.real_east and not c.capital\
	and c.layout == MatchConfig.Layout.TOWNS and c.teams == 2 and not c.third_side\
	and c.faction_of(0) == Faction.Kind.BLUE and c.faction_of(1) == Faction.Kind.RED



static func replay_mark(c: MatchConfig) -> bool:
	return on and has_match(c)




static func replay_ok(head: Dictionary) -> bool:
	return not on or bool(head.get(REPLAY_MARK, false))




static func lock(b: Button, group: Control) -> void :
	if b == null:
		return
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dim: = Color(MenuStyle.INK, 0.34)
	for k in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, dim)

	for c in b.get_children():
		if c is TextureRect and (c as TextureRect).material is ShaderMaterial:
			((c as TextureRect).material as ShaderMaterial).set_shader_parameter("strength", 0.22)
	if group != null:
		for c in group.get_children():
			if c != b and c is Control and not (c is Button):
				(c as Control).modulate.a = 0.5
	var s: = Stamp.new()
	s.look = look
	s.name = "ComingSoon"
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(s)
	b.set_meta(&"coming_soon", true)


static func locked(b: Control) -> bool:
	return b != null and b.has_meta(&"coming_soon")



static func settings_held() -> bool:
	return on and not UserArgs.args.has("--oldsidepage")




static func hold_row(b: Button) -> void :
	if b == null:
		return
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.set_meta(&"coming_soon", true)



static func soon_line() -> Control:
	var s: = SoonLine.new()
	s.name = "ComingSoon"
	return s





class SoonLine extends Control:
	const WORD: = "COMING IN EARLY ACCESS"

	func _init() -> void :

		custom_minimum_size = Vector2(0.0, 20.0)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void :
		Dossier.type()
		var gold: = Color(0.933, 0.808, 0.557)
		var w: = Dossier.width(Dossier.caps_font, WORD, 9) + 20.0
		var p: = Rect2(0.0, (size.y - 20.0) * 0.5, w, 20.0)
		HudLook.pane(self, p, 1.4)
		var sb: = StyleBoxFlat.new()
		sb.draw_center = false
		sb.set_corner_radius_all(HudLook.R_PANE)
		sb.set_border_width_all(1)
		sb.border_color = Color(gold, 0.55)
		draw_style_box(sb, p)
		Dossier.words(self, Dossier.caps_font, p.position + Vector2(10.0, 13.5), WORD, 9, Color(gold, 0.95))



class Stamp extends Control:
	const WORD: = "COMING IN EARLY ACCESS"



	const LINES: = ["COMING IN", "EARLY ACCESS"]

	const PLATE_H: = 28.0
	const BASE: = [12.0, 22.5]
	var look: = 1

	func _draw() -> void :
		var r: = Rect2(Vector2.ZERO, size)
		var gold: = Color(0.933, 0.808, 0.557)
		match look:
			2:
				Dossier.type()
				var tw: = 0.0
				for s: String in LINES:
					tw = maxf(tw, Dossier.width(Dossier.caps_font, s, 9))
				var w: = tw + 20.0
				var p: = Rect2(r.end.x - w - 12.0, (r.size.y - PLATE_H) * 0.5, w, PLATE_H)
				HudLook.pane(self, p, 1.4)
				var sb: = StyleBoxFlat.new()
				sb.draw_center = false
				sb.set_corner_radius_all(HudLook.R_PANE)
				sb.set_border_width_all(1)
				sb.border_color = Color(gold, 0.55)
				draw_style_box(sb, p)

				for k in LINES.size():
					var s: String = LINES[k]
					var x: = p.position.x + 10.0 + (tw - Dossier.width(Dossier.caps_font, s, 9)) * 0.5
					Dossier.words(self, Dossier.caps_font, Vector2(x, p.position.y + float(BASE[k])), s, 9, 
						Color(gold, 0.95))
			3:
				Dossier.type()
				var band: = Rect2(0.0, r.size.y * 0.5 - 11.0, r.size.x, 22.0)
				draw_rect(band, Color(0.02, 0.025, 0.03, 0.55))
				draw_line(band.position, Vector2(band.end.x, band.position.y), Color(gold, 0.35), 1.0)
				draw_line(Vector2(band.position.x, band.end.y), band.end, Color(gold, 0.35), 1.0)
				var w: = Dossier.width(Dossier.caps_font, WORD, 10)
				Dossier.words(self, Dossier.caps_font, Vector2((r.size.x - w) * 0.5, band.position.y + 15.0), WORD, 
					10, Color(gold, 0.95))
			_:

				var f: = MenuStyle.font(320, 18, 4.0)
				var px: = 15
				var w: = f.get_string_size(WORD, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
				var x: = r.end.x - w - 18.0
				var y: = r.size.y * 0.5 + f.get_ascent(px) * 0.36
				draw_line(Vector2(x - 26.0, r.size.y * 0.5), Vector2(x - 8.0, r.size.y * 0.5), Color(gold, 0.6), 1.0, true)
				draw_string(f, Vector2(x, y), WORD, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(gold, 0.92))



class Badge extends Control:
	func _draw() -> void :
		Dossier.type()
		var gold: = Color(0.933, 0.808, 0.557)
		var word: = "START HERE"
		var w: = Dossier.width(Dossier.caps_font, word, 9) + 20.0
		var p: = Rect2(size.x - w - 12.0, (size.y - 20.0) * 0.5, w, 20.0)
		var sb: = StyleBoxFlat.new()
		sb.bg_color = Color(gold, 0.16)
		sb.set_corner_radius_all(4)
		sb.set_border_width_all(1)
		sb.border_color = Color(gold, 0.8)
		draw_style_box(sb, p)
		Dossier.words(self, Dossier.caps_font, p.position + Vector2(10.0, 13.5), word, 9, gold)



static func badge(b: Button) -> void :
	var s: = Badge.new()
	s.name = "StartHere"
	s.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(s)
