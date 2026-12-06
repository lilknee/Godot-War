class_name KeyTips
extends RefCounted















static var enabled: bool = not UserArgs.args.has("--nokeytips")
static var _on: = -1


static var point_test: = Vector2.INF


const KEYS: = {
	"TUNNELS": "`", "SURFACE": "`", 
	"DIRECT CONTROL": "Z", "END DIRECT CONTROL": "Z", 
	"THROW SMOKE": "X", "THROW GRENADE": "C", "SUPPRESS AREA": "V", 
	"GO CODE": "G", "DEFILADE LENS": "CTRL", "COMMAND WHEEL": "TAB", 
	"BUILD": "B", "AIR STRIKE": "P", "SEND DOWN": "[", "BRING UP": "]", 
	"SQUAD": "SHIFT+S", "HOW SUPPLY WORKS": "?", "CHAT": "ENTER", 
}


const TUNNEL_KEY: = KEY_QUOTELEFT

const LAYOUT_SERVERS: = ["Windows", "macOS", "X11", "Wayland"]



static func on() -> bool:
	if not enabled:
		return false
	if _on < 0:
		var prefs: = ConfigFile.new()
		_on = 1 if PlainVar.load_config(prefs, Game.DISPLAY_PREFS) != OK or bool(prefs.get_value("ui", "keytips", true)) else 0
	return _on == 1



static func set_on(v: bool) -> void :
	_on = 1 if v else 0
	var prefs: = ConfigFile.new()
	PlainVar.load_config(prefs, Game.DISPLAY_PREFS)
	prefs.set_value("ui", "keytips", v)
	prefs.save(Game.DISPLAY_PREFS)



const DIRECT_KEYS: = ["DIRECT CONTROL", "END DIRECT CONTROL", "THROW SMOKE", "THROW GRENADE", "SUPPRESS AREA", 
	"GO CODE", "DEFILADE LENS", "COMMAND WHEEL"]



static func key_for(what: String) -> String:
	if DIRECT_KEYS.has(what) and not SoldierBrain.DIRECT.on:
		return ""
	var k: = String(KEYS.get(what, ""))
	return label(k)



static func cap_w(k: String) -> float:
	if k == "":
		return 0.0
	Dossier.type()
	return maxf(Dossier.caps_font.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + 10.0, 17.0)



static func label(k: String) -> String:
	if k != "`":
		return k


	if not LAYOUT_SERVERS.has(DisplayServer.get_name()):
		return "`"

	var lab: int = DisplayServer.keyboard_get_label_from_physical(TUNNEL_KEY)
	if lab > 32 and lab < 8192:
		return String.chr(lab).to_upper()
	return "`"



static func pointer(c: CanvasItem) -> Vector2:
	if point_test.is_finite():
		return point_test
	return c.get_local_mouse_position()



static func tunnel_key(e: InputEventKey) -> bool:
	return e.physical_keycode == TUNNEL_KEY or e.keycode == KEY_QUOTELEFT or e.keycode == KEY_SECTION





static func cap(c: CanvasItem, right_x: float, mid_y: float, k: String, lit: = false, glass: = false) -> float:
	if k == "":
		return 0.0
	var font: Font = Dossier.caps_font
	var w: = cap_w(k)
	var r: = Rect2(right_x - w, mid_y - 8.5, w, 17.0)
	if glass:
		Dossier.tab_glass(c, r.grow(2.0), false)
	c.draw_rect(r, Color(1.0, 1.0, 1.0, 0.07 if lit else 0.04))
	c.draw_rect(r, Color(Dossier.INK, 0.42 if lit else 0.28), false, 1.0)

	c.draw_line(Vector2(r.position.x + 1.5, r.end.y + 0.5), Vector2(r.end.x - 1.5, r.end.y + 0.5), Color(Dossier.INK, 0.16), 1.0)

	if k == "`":
		var cx: = r.position.x + w * 0.5
		c.draw_line(Vector2(cx - 1.6, mid_y - 3.6), Vector2(cx + 1.6, mid_y + 1.4), Dossier.INK if lit else Dossier.DIM, 1.7, true)
		return w
	Dossier.words(c, font, Vector2(r.position.x + (w - font.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x) * 0.5, 
		mid_y + 3.5), k, 9, Dossier.INK if lit else Dossier.DIM)
	return w
