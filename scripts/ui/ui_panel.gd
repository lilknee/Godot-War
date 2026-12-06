class_name UiPanel
extends DevPanel



































const KEY: = KEY_F7
const PRESETS: = "user://ui_presets/"
const EXPORT_TO: = "user://ui_look.txt"
const SOURCE_DIR: = "res://scripts/ui/"




const FIRST: = [
	["hud_look", "the glass · every panel"], 
	["dossier", "cards · inks"], 
	["console_look", "rts console · radar"], 
	["menu_style", "menus"], 
	["bubble_glass", "speech bubbles"], 
	["command", "orders and marks"], 
]


const NOT_THE_GAME: = ["dev_panel", "explosion_panel", "rts_panel", "ui_panel", "perf_lab_panel", "cqb_lab_panel"]


const COLOR_SLOTS: = [
	"font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color", 
	"font_disabled_color", "font_outline_color", "font_shadow_color", "font_selected_color", 
	"font_placeholder_color", "font_uneditable_color", "caret_color", "selection_color", "default_color", 
	"icon_normal_color", "icon_hover_color", "icon_pressed_color", "icon_focus_color", "icon_disabled_color", 
]
const STYLE_SLOTS: = [
	"panel", "normal", "hover", "pressed", "focus", "disabled", "hover_pressed", "background", "fill", 
	"grabber_area", "grabber_area_highlight", "slider", "tab_selected", "tab_unselected", "tab_hovered", 
	"read_only", "normal_mirrored", "hover_mirrored", "pressed_mirrored", 
]

const CANVAS_TTL_MS: = 3000



var _specs: = {}

var _dependents: = {}


var _hooks: Array = []

var _file_group: = {}

var _file_inline: = {}

var _class_stem: = {}

var _rgb_count: = {}


var _swaps: Array = []
var _flush_queued: = false
var _canvas: Array = []
var _tint_index: Array = []


var _box_members: = {}
var _canvas_at: = - CANVAS_TTL_MS * 2

var _picking: = false
var _pick_btn: Button = null
var _boot_done: = false
var _follow_depth: = 0


func _init() -> void :
	_title = "DEV · UI"
	_preset_dir = PRESETS
	_export_path = EXPORT_TO
	_toggle_keys = [KEY]

	_width = 620

	_collapsed[FIRST[0][1]] = false






const _DECL: = "^static\\s+var\\s+([A-Za-z_]\\w*)\\s*(?::\\s*([^=:]+?))?\\s*(:=|=)\\s*(.*)$"





static func parse_colours(path: String) -> Array:
	var out: Array = []
	var src: = FileAccess.get_file_as_string(path)
	if src.is_empty():
		return out
	var re: = RegEx.new()
	re.compile(_DECL)
	var lines: = src.split("\n")
	var i: = 0
	while i < lines.size():
		var line: String = lines[i]
		if not line.begins_with("static var "):
			i += 1
			continue
		var m: = re.search(line)
		if m == null or m.get_string(1).begins_with("_"):
			i += 1
			continue
		var body: = _code_part(m.get_string(4))
		var j: = i
		while _balance(body) > 0 and j + 1 < lines.size():
			j += 1
			body += "\n" + _code_part(lines[j])
		var doc: = PackedStringArray()
		var k: = i - 1
		while k >= 0 and String(lines[k]).begins_with("##"):
			doc.insert(0, String(lines[k]).trim_prefix("##").strip_edges())
			k -= 1
		out.append({"name": m.get_string(1), "init": body.strip_edges(), "line": i + 1, "end": j + 1, 
			"doc": " ".join(doc)})
		i = j + 1
	return out



static func _code_part(line: String) -> String:
	var q: = ""
	var i: = 0
	while i < line.length():
		var ch: = line[i]
		if q != "":
			if ch == "\\":
				i += 2
				continue
			if ch == q:
				q = ""
		elif ch == "\"" or ch == "'":
			q = ch
		elif ch == "#":
			return line.substr(0, i)
		i += 1
	return line


static func _balance(text: String) -> int:
	var n: = 0
	var q: = ""
	var i: = 0
	while i < text.length():
		var ch: = text[i]
		if q != "":
			if ch == "\\":
				i += 2
				continue
			if ch == q:
				q = ""
		elif ch == "\"" or ch == "'":
			q = ch
		elif ch in "([{":
			n += 1
		elif ch in ")]}":
			n -= 1
		i += 1
	return n



static func _split_top(text: String) -> PackedStringArray:
	var out: = PackedStringArray()
	var depth: = 0
	var q: = ""
	var start: = 0
	var i: = 0
	while i < text.length():
		var ch: = text[i]
		if q != "":
			if ch == "\\":
				i += 2
				continue
			if ch == q:
				q = ""
		elif ch == "\"" or ch == "'":
			q = ch
		elif ch in "([{":
			depth += 1
		elif ch in ")]}":
			depth -= 1
		elif ch == "," and depth == 0:
			out.append(text.substr(start, i - start).strip_edges())
			start = i + 1
		i += 1
	var last: = text.substr(start).strip_edges()
	if last != "":
		out.append(last)
	return out






static func _element_parts(init: String) -> Dictionary:
	var t: = init.strip_edges()
	if t.begins_with("PackedColorArray(") and t.ends_with(")"):
		t = t.substr(17, t.length() - 18).strip_edges()
	var keys: = PackedStringArray()
	var vals: = PackedStringArray()
	if t.begins_with("[") and t.ends_with("]"):
		var parts: = _split_top(t.substr(1, t.length() - 2))
		for i in parts.size():
			keys.append(str(i))
			vals.append(parts[i])
	elif t.begins_with("{") and t.ends_with("}"):
		for p in _split_top(t.substr(1, t.length() - 2)):
			var cut: = _top_colon(p)
			if cut < 0:
				return {"keys": PackedStringArray(), "vals": PackedStringArray()}
			keys.append(_key_text(p.substr(0, cut)))
			vals.append(p.substr(cut + 1).strip_edges())
	return {"keys": keys, "vals": vals}



static func _key_text(k: String) -> String:
	var t: = k.strip_edges().trim_prefix("&")
	if t.length() >= 2 and (t.begins_with("\"") and t.ends_with("\"") or t.begins_with("'") and t.ends_with("'")):
		t = t.substr(1, t.length() - 2)
	return t


static func _top_colon(p: String) -> int:
	var depth: = 0
	var q: = ""
	for i in p.length():
		var ch: = p[i]
		if q != "":
			if ch == q:
				q = ""
		elif ch == "\"" or ch == "'":
			q = ch
		elif ch in "([{":
			depth += 1
		elif ch in ")]}":
			depth -= 1
		elif ch == ":" and depth == 0:
			return i
	return -1



static func _words(cls: String) -> String:
	var out: = ""
	for i in cls.length():
		var ch: = cls[i]
		if i > 0 and ch == ch.to_upper() and ch != ch.to_lower() and cls[i - 1] == cls[i - 1].to_lower():
			out += " "
		out += ch.to_lower()
	return out


func _ui_files() -> PackedStringArray:
	var out: = PackedStringArray()
	var d: = DirAccess.open(SOURCE_DIR)
	if d == null:
		return out
	for f in d.get_files():
		if f.ends_with(".gd") and not NOT_THE_GAME.has(f.get_basename()):
			out.append(SOURCE_DIR + f)
	out.sort()
	return out


func _rebuild_registry() -> void :
	_entries.clear()
	_specs.clear()
	_dependents.clear()
	_hooks.clear()
	_file_group.clear()
	_file_inline.clear()
	_class_stem.clear()
	var parts: Array = []
	var first_at: = {}
	for i in FIRST.size():
		first_at[FIRST[i][0]] = i
	var inline_re: = RegEx.new()
	inline_re.compile("Color\\(\\s*-?[0-9.]+\\s*,\\s*-?[0-9.]+\\s*,\\s*-?[0-9.]+\\s*(,\\s*-?[0-9.]+\\s*)?\\)")
	for path in _ui_files():
		var src: = FileAccess.get_file_as_string(path)
		var has_hook: = src.contains("static func ui_look_changed(")
		if not src.contains("\nstatic var ") and not has_hook:
			continue
		var scr: = load(path) as GDScript
		if scr == null:
			continue
		var stem: = path.get_file().get_basename()
		var cls: = String(scr.get_global_name())
		if cls != "":
			_class_stem[cls] = stem
		if has_hook:
			_hooks.append(scr)
		var rows: Array = []
		var spans: Array = []
		for p: Dictionary in parse_colours(path):
			spans.append(Vector2i(int(p["line"]), int(p["end"])))
			var v: Variant = scr.get(p["name"])
			if v is Color:
				rows.append({"name": p["name"], "index": null, "key": "", "init": p["init"], "doc": p["doc"], 
					"line": p["line"]})
			elif v is PackedColorArray or v is Array or v is Dictionary:
				var keys: Array = range(v.size()) if not v is Dictionary else v.keys()
				if keys.is_empty():
					continue
				var all_col: = true
				for k in keys:
					if not v[k] is Color:
						all_col = false
						break
				if not all_col:
					continue


				var ep: = _element_parts(p["init"])
				var matched: bool = (ep["vals"] as PackedStringArray).size() == keys.size()
				for i in keys.size():
					rows.append({"name": p["name"], "index": keys[i], 
						"key": String(ep["keys"][i]) if matched else str(keys[i]), 
						"init": String(ep["vals"][i]) if matched else "", "doc": p["doc"], "line": p["line"]})
		if rows.is_empty():
			continue
		var group: String = FIRST[first_at[stem]][1] if first_at.has(stem) else (_words(cls) if cls != "" else stem.replace("_", " "))
		_file_group[path] = group

		var inline: = 0
		var lines: = src.split("\n")
		for li in lines.size():
			var line: String = lines[li]
			if line.begins_with("static var ") or line.begins_with("const ") or line.begins_with("var "):
				continue
			var in_decl: = false
			for sp: Vector2i in spans:
				if li + 1 >= sp.x and li + 1 <= sp.y:
					in_decl = true
					break
			if not in_decl:
				inline += inline_re.search_all(_code_part(line)).size()
		_file_inline[path] = inline
		parts.append([first_at.get(stem, 100), group, path, scr, stem, cls, rows])
	parts.sort_custom( func(a: Array, b: Array) -> bool:
		return a[0] < b[0] if a[0] != b[0] else String(a[1]) < String(b[1]))

	for part: Array in parts:
		var group: String = part[1]
		var path: String = part[2]
		var scr: GDScript = part[3]
		var stem: String = part[4]
		var cls: String = part[5]
		for r: Dictionary in part[6]:
			var id: = "%s.%s" % [stem, r["name"]] + ("" if r["index"] == null else "[%s]" % String(r["key"]))
			var s: = {"id": id, "script": scr, "name": r["name"], "index": r["index"], "init": r["init"], 
				"doc": r["doc"], "deps": [], "path": path}
			_specs[id] = s
			var label: = String(r["name"]).to_lower().replace("_", " ")
			if r["index"] != null:
				label += " · " + String(r["key"]).get_slice(".", String(r["key"]).get_slice_count(".") - 1).to_lower()
			var where: = "%s:%d  %s" % [path.trim_prefix("res://"), int(r["line"]), 
				(cls if cls != "" else stem) + "." + String(r["name"]) + ("" if r["index"] == null else "[%s]" % String(r["key"]))]
			_add(id, group, label, where, "rgba", 
				func() -> Variant: return _read(s), 
				func(v: Variant) -> void : _write(s, v), 
				{"doc": r["doc"]})



	var bare: = RegEx.new()
	bare.compile("(?<![\\w.])([A-Za-z_]\\w*)(?![\\w(])")
	var qual: = RegEx.new()
	qual.compile("\\b([A-Za-z_]\\w*)\\.([A-Za-z_]\\w*)\\b")
	for id: String in _specs:
		var s: Dictionary = _specs[id]
		var text: String = s["init"]
		if text == "":
			continue
		var stem: = String(s["path"]).get_file().get_basename()
		var deps: Array = []
		for m in qual.search_all(text):
			var other: String = _class_stem.get(m.get_string(1), "")
			var did: = "%s.%s" % [other, m.get_string(2)]
			if other != "" and _specs.has(did) and did != id and not deps.has(did):
				deps.append(did)
		for m in bare.search_all(text):
			var did: = "%s.%s" % [stem, m.get_string(1)]
			if _specs.has(did) and did != id and not deps.has(did):
				deps.append(did)
		s["deps"] = deps
		for d: String in deps:
			if not _dependents.has(d):
				_dependents[d] = []
			_dependents[d].append(id)


	for e in _entries:
		var id: String = e["id"]
		if not _code.has(id):
			_code[id] = e["get"].call()
		if not _base.has(id):
			_base[id] = _code[id]
		if _changes.has(id):
			e["set"].call(_changes[id])
	_rgb_count.clear()
	for id: String in _code:
		var k: = _rgb_key(_code[id])
		_rgb_count[k] = int(_rgb_count.get(k, 0)) + 1
	_token = 1



func _stale() -> bool:
	return false


func _skin_token() -> int:
	return 1






func _read(s: Dictionary) -> Variant:
	var v: Variant = (s["script"] as GDScript).get(s["name"])
	if s["index"] == null or v == null:
		return v
	return v[s["index"]]


func _write(s: Dictionary, v: Variant) -> void :
	if not v is Color:
		return
	var scr: = s["script"] as GDScript
	var old: Variant = _read(s)
	if s["index"] == null:
		scr.set(s["name"], v)
	else:
		var coll: Variant = scr.get(s["name"])
		coll[s["index"]] = v

		if coll is PackedColorArray:
			scr.set(s["name"], coll)
	if old is Color and DevPanel._differs(old, v):
		_swaps.append([old, v])
	_queue_flush()

	if _follow_depth > 8:
		return
	_follow_depth += 1
	for d: String in _dependents.get(s["id"], []):
		if _changes.has(d):
			continue
		var ds: Dictionary = _specs[d]
		var nv: Variant = _eval(ds)
		if nv is Color and DevPanel._differs(nv, _read(ds)):
			_write(ds, nv)
	_follow_depth -= 1




func _eval(s: Dictionary) -> Variant:
	var text: String = s["init"]
	if text == "":
		return null
	var scr: = s["script"] as GDScript
	var names: = PackedStringArray()
	var vals: Array = []
	var qual: = RegEx.new()
	qual.compile("\\b([A-Za-z_]\\w*)\\.([A-Za-z_]\\w*)\\b")
	var ms: = qual.search_all(text)
	ms.reverse()
	for m in ms:
		var did: = "%s.%s" % [String(_class_stem.get(m.get_string(1), "")), m.get_string(2)]
		if not _specs.has(did):
			continue
		var nm: = "__q%d" % names.size()
		names.append(nm)
		vals.append(_read(_specs[did]))
		text = text.substr(0, m.get_start()) + nm + text.substr(m.get_end())
	var consts: = scr.get_script_constant_map()
	var bare: = RegEx.new()
	bare.compile("(?<![\\w.])([A-Za-z_]\\w*)(?![\\w(])")
	for m in bare.search_all(text):
		var w: = m.get_string(1)
		if names.has(w) or w.begins_with("__q"):
			continue
		if consts.has(w):
			names.append(w)
			vals.append(consts[w])
			continue
		var v: Variant = scr.get(w)
		if v != null:
			names.append(w)
			vals.append(v)
	var ex: = Expression.new()
	if ex.parse(text, names) != OK:
		return null
	var r: Variant = ex.execute(vals, null, false)
	if ex.has_execute_failed():
		return null
	return r if r is Color else null






func _queue_flush() -> void :
	if _flush_queued:
		return
	_flush_queued = true
	_flush_look.call_deferred()




func _flush_look() -> void :
	_flush_queued = false
	if not is_inside_tree():
		return
	for scr: GDScript in _hooks:
		scr.call("ui_look_changed")
	_refresh_canvas(false)
	if not _swaps.is_empty():
		_retint()
	_swaps.clear()
	for n in _canvas:
		if is_instance_valid(n):
			(n as CanvasItem).queue_redraw()


func _excluded(n: Node) -> bool:
	if n == null:
		return true
	if is_ancestor_of(n):
		return true
	if game != null:
		for k in ["dev_panel", "expl_panel", "rts_panel"]:
			var p: Node = game.get(k)
			if p != null and is_instance_valid(p) and p.is_ancestor_of(n):
				return true
	return false




func _refresh_canvas(force: bool) -> void :
	var now: = Time.get_ticks_msec()
	if not force and now - _canvas_at < CANVAS_TTL_MS and not _canvas.is_empty():
		return
	_canvas_at = now
	_canvas.clear()
	_tint_index.clear()
	for n in get_tree().root.find_children("*", "CanvasItem", true, false):
		if _excluded(n):
			continue
		_canvas.append(n)
		if n is Control:
			var c: = n as Control
			for nm: String in COLOR_SLOTS:
				if c.has_theme_color_override(nm):
					_tint_index.append([c, 0, nm])
			for nm: String in STYLE_SLOTS:
				if c.has_theme_stylebox_override(nm):
					var sb: = c.get_theme_stylebox(nm) as StyleBoxFlat
					if sb != null:
						_tint_index.append([sb, 1, ""])
			if c is ColorRect:
				_tint_index.append([c, 2, "color"])
			if c is Label and (c as Label).label_settings != null:
				_tint_index.append([(c as Label).label_settings, 3, ""])


		var scr: = n.get_script() as Script
		if scr != null:
			var names: Variant = _box_members.get(scr)
			if names == null:
				names = []
				for p: Dictionary in scr.get_script_property_list():
					var t: = int(p["type"])
					if t == TYPE_NIL or (t == TYPE_OBJECT and String(p.get("class_name", "")).begins_with("StyleBox")):
						(names as Array).append(p["name"])
				_box_members[scr] = names
			for nm: String in names:
				var v: Variant = n.get(nm)
				if v is StyleBoxFlat:
					_tint_index.append([v, 1, ""])
		if n is Line2D:
			_tint_index.append([n, 2, "default_color"])
		elif n is Polygon2D:
			_tint_index.append([n, 2, "color"])


static func _rgb_key(v: Variant) -> String:
	if not v is Color:
		return ""
	var c: Color = v
	return "%.4f,%.4f,%.4f" % [c.r, c.g, c.b]








func _swapped(c: Color) -> Variant:
	var out: = c
	var hit: = false
	for pair: Array in _swaps:
		var old: Color = pair[0]
		var nv: Color = pair[1]
		if not DevPanel._differs(out, old):
			out = nv
			hit = true
		elif absf(out.r - old.r) < 0.0005 and absf(out.g - old.g) < 0.0005 and absf(out.b - old.b) < 0.0005\
		and not _neutral(old):
			out = Color(nv.r, nv.g, nv.b, out.a)
			hit = true
	return out if hit else null


static func _neutral(c: Color) -> bool:
	return (c.r > 0.999 and c.g > 0.999 and c.b > 0.999) or (c.r < 0.001 and c.g < 0.001 and c.b < 0.001)


func _retint() -> void :
	for t: Array in _tint_index:
		var o: Object = t[0]
		if not is_instance_valid(o):
			continue
		match int(t[1]):
			0:
				var c: = o as Control
				var nv: Variant = _swapped(c.get_theme_color(t[2]))
				if nv != null:
					c.add_theme_color_override(t[2], nv)
			1:
				var sb: = o as StyleBoxFlat
				for prop in ["bg_color", "border_color", "shadow_color"]:
					var nv: Variant = _swapped(sb.get(prop))
					if nv != null:
						sb.set(prop, nv)
			2:
				var nv: Variant = _swapped(o.get(t[2]))
				if nv != null:
					o.set(t[2], nv)
			3:
				var ls: = o as LabelSettings
				for prop in ["font_color", "outline_color", "shadow_color"]:
					var nv: Variant = _swapped(ls.get(prop))
					if nv != null:
						ls.set(prop, nv)






func _make_editor(e: Dictionary, box: HBoxContainer) -> Callable:
	if e["type"] != "rgba":
		return super._make_editor(e, box)
	var id: String = e["id"]
	var commit: = func(v: Variant) -> void :
		if _sync:
			return
		e["set"].call(v)
		_changes[id] = v
		_mark(id)
		_note_change(id)
	var cp: = ColorPickerButton.new()
	cp.focus_mode = Control.FOCUS_NONE
	cp.custom_minimum_size = Vector2(64, 20)
	cp.edit_alpha = true
	cp.tooltip_text = "the colour, its alpha in the picker too"
	box.add_child(cp)
	var sl: = HSlider.new()
	sl.min_value = 0.0
	sl.max_value = 1.0
	sl.step = 0.005
	sl.focus_mode = Control.FOCUS_NONE
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sl.custom_minimum_size = Vector2(90, 0)
	sl.tooltip_text = "transparency: 0 clear, 1 solid"
	box.add_child(sl)
	var sp: = _spin(0.0, 1.0, 0.005)
	sp.allow_greater = false
	sp.allow_lesser = false
	sp.custom_minimum_size = Vector2(72, 0)
	box.add_child(sp)
	cp.color_changed.connect( func(c: Color) -> void :
		if _sync:
			return
		_sync = true
		sl.value = c.a
		sp.value = c.a
		_sync = false
		commit.call(c))
	var set_alpha: = func(a: float) -> void :
		var c: Color = cp.color
		c.a = clampf(a, 0.0, 1.0)
		_sync = true
		cp.color = c
		sl.value = c.a
		sp.value = c.a
		_sync = false
		commit.call(c)
	sl.value_changed.connect( func(v: float) -> void :
		if not _sync:
			set_alpha.call(v))
	sp.value_changed.connect( func(v: float) -> void :
		if not _sync:
			set_alpha.call(v))
	sl.gui_input.connect( func(ev: InputEvent) -> void :
		if ev is InputEventMouseButton and ev.double_click and ev.button_index == MOUSE_BUTTON_LEFT:
			reset_row(id))
	return func(v: Variant) -> void :
		var c: = _as_color(v)
		cp.color = c
		sl.value = c.a
		sp.value = c.a



func _make_row(e: Dictionary) -> Control:
	var box: = super._make_row(e)
	var doc: = String(e.get("doc", ""))
	if doc != "" and box.get_child_count() > 1:
		var lab: = box.get_child(1) as Label
		if lab != null:
			lab.tooltip_text = "%s\n\n%s\n%s" % [doc.substr(0, 600), e["id"], e["where"]]
	return box



func move(id: String, v: Color) -> void :
	if not _built:
		_rebuild()
	for e in _entries:
		if e["id"] == id:
			e["set"].call(v)
			_changes[id] = v
			_mark(id)
			return
	push_warning("UiPanel.move: no row " + id)



func reset_row(id: String) -> void :
	super.reset_row(id)
	var s: Variant = _specs.get(id)
	if s == null or _changes.has(id) or (s["deps"] as Array).is_empty():
		return
	var v: Variant = _eval(s)
	if v is Color:
		_write(s, v)
	var r: Variant = _rows.get(id)
	if r != null:
		_sync = true
		r["push"].call(_read(s))
		_sync = false
		_mark(id)






func _add_head_buttons(head: HBoxContainer) -> void :

	for c in head.get_children():
		if c is Button and (c as Button).text == "CQB LAB":
			(c as Button).visible = false
	_pick_btn = Button.new()
	_pick_btn.text = "PICK"
	_pick_btn.toggle_mode = true
	_pick_btn.focus_mode = Control.FOCUS_NONE
	_pick_btn.tooltip_text = "then click anything on the screen: the panel opens the part that drew it"
	_pick_btn.toggled.connect( func(on: bool) -> void :
		_picking = on
		if on:
			_status.text = "PICK: click anything on the screen")
	head.add_child(_pick_btn)


func _input(ev: InputEvent) -> void :
	if not _picking or not _open:
		return
	var mb: = ev as InputEventMouseButton
	if mb == null or not mb.pressed or mb.button_index != MOUSE_BUTTON_LEFT:
		return
	if _panel != null and _panel.get_global_rect().has_point(mb.position):
		return
	get_viewport().set_input_as_handled()
	_picking = false
	if _pick_btn != null:
		_pick_btn.set_pressed_no_signal(false)
	pick_at(mb.position)




func pick_at(p: Vector2) -> PackedStringArray:
	if not _built:
		_rebuild()
	_refresh_canvas(true)
	var hits: Array = []
	for i in _canvas.size():
		var c: = _canvas[i] as Control
		if c == null or not is_instance_valid(c) or not c.is_visible_in_tree():
			continue
		var r: = c.get_global_rect()
		if r.size.x < 1.0 or r.size.y < 1.0 or not r.has_point(p):
			continue
		var layer_node: = c.get_canvas_layer_node()
		var layer: = layer_node.layer if layer_node != null else 0
		hits.append([layer, r.get_area(), i, c])
	hits.sort_custom( func(a: Array, b: Array) -> bool:
		if a[0] != b[0]:
			return a[0] > b[0]
		if not is_equal_approx(a[1], b[1]):
			return a[1] < b[1]
		return a[2] > b[2])
	var files: = PackedStringArray()
	for h: Array in hits:
		var n: Node = h[3]
		while n != null:
			var scr: = n.get_script() as GDScript
			if scr != null and scr.resource_path.begins_with(SOURCE_DIR) and not files.has(scr.resource_path):
				files.append(scr.resource_path)
			n = n.get_parent()
		if files.size() >= 6:
			break
	var opened: = ""
	for f in files:
		if _file_group.has(f):
			opened = f
			break
	if files.is_empty():
		_status.text = "PICK: no part of the UI under that point"
		return files


	var with: = _drawn_with(files[0])
	if opened == "" and not with.is_empty():
		opened = with[0][0]
	if opened == "":
		_status.text = "PICK: nothing on the panel drew that (%s)" % ", ".join(_stems(files))
		return files
	_search.text = _file_group[opened]
	_apply_filter()
	var first: = files[0]
	var said: = "PICK: %s" % first.get_file().get_basename().replace("_", " ")
	if not _file_group.has(first):
		said += " (no colours of its own)"
	if not with.is_empty():
		var w: = PackedStringArray()
		for pair: Array in with.slice(0, 3):
			w.append("%s %d" % [_file_group[pair[0]], int(pair[1])])
		said += " · draws with: " + ", ".join(w)
	said += " · open: " + String(_file_group[opened])
	if int(_file_inline.get(opened, 0)) > 0:
		said += " · %d of its colours inline, not here" % int(_file_inline[opened])
	_status.text = said
	return files




func _drawn_with(path: String) -> Array:
	var src: = FileAccess.get_file_as_string(path)
	var out: Array = []
	if src.is_empty():
		return out
	var alias: = RegEx.new()
	alias.compile("(?m)^(?:const|var|static var)\\s+(\\w+)\\s*(?::\\s*\\w+\\s*)?:?=\\s*preload\\(\"(res://scripts/ui/[\\w/]+\\.gd)\"\\)")
	var names: = {}
	for cls: String in _class_stem:
		names[cls] = SOURCE_DIR + String(_class_stem[cls]) + ".gd"
	for m in alias.search_all(src):
		names[m.get_string(1)] = m.get_string(2)
	var count: = {}
	for nm: String in names:
		var f: String = names[nm]
		if f == path or not _file_group.has(f):
			continue
		var re: = RegEx.new()
		re.compile("\\b%s\\." % nm)
		var n: = re.search_all(src).size()
		if n > 0:
			count[f] = int(count.get(f, 0)) + n
	for f: String in count:
		out.append([f, count[f]])
	out.sort_custom( func(a: Array, b: Array) -> bool: return int(a[1]) > int(b[1]))
	return out


func _stems(files: PackedStringArray) -> PackedStringArray:
	var out: = PackedStringArray()
	for f in files:
		out.append(f.get_file().get_basename().replace("_", " "))
	return out








func _on_save() -> void :
	var nm: = _name_edit.text.strip_edges()
	if nm.is_empty() or nm == DEFAULT_NAME:
		_status.text = "give it a name first — DEFAULT cannot be overwritten"
		return
	nm = nm.validate_filename()
	_flip(false)
	var pack: = {}
	for id: String in _changes:
		if _specs.has(id) and DevPanel._differs(_read(_specs[id]), _code.get(id)):
			pack[id] = DevPanel._pack(_read(_specs[id]))
	DirAccess.make_dir_recursive_absolute(_preset_dir)
	var f: = FileAccess.open(_preset_dir + nm + ".json", FileAccess.WRITE)
	if f == null:
		_status.text = "could not write " + _preset_dir + nm
		return
	f.store_string(JSON.stringify(pack, "  ", false))
	f.close()
	_sync_preset_list(nm)
	_status.text = "saved %d colours as \"%s\" · the game's own: python3 tools/bake_ui_look.py \"%s\"" % [pack.size(), nm, nm]


func _export_text(all: = false) -> String:
	var out: = PackedStringArray()
	out.append("# ---- Defilade · UI look (F7) ----")
	out.append("# %s" % Time.get_datetime_string_from_system(true, true))
	var moved: Array = []
	var follows: Array = []
	for e in _entries:
		var id: String = e["id"]
		var differs: = DevPanel._differs(e["get"].call(), _code.get(id))
		if _changes.has(id) and differs:
			moved.append(e)
		elif differs or all:
			follows.append(e)
	out.append("# %d colours moved by hand%s" % [moved.size(), "  (and every other row, as it is)" if all else ""])
	out.append("# To make it the game's own: SAVE it under a name, then  python3 tools/bake_ui_look.py \"NAME\"")
	out.append("")
	var last: = ""
	for e in moved:
		if e["group"] != last:
			last = e["group"]
			out.append("")
			out.append("## " + last.to_upper())
		out.append("%-38s = %-30s  # was %-30s  %s" % [e["id"], DevPanel._fmt(e["get"].call()), 
			DevPanel._fmt(_code.get(e["id"])), e["where"]])
	if not follows.is_empty():
		out.append("")
		out.append("## %s" % ("EVERY OTHER ROW" if all else "MADE FROM THOSE, AND MOVED WITH THEM (the source does this by itself)"))
		for e in follows:
			out.append("%-38s = %-30s  # was %-30s  %s" % [e["id"], DevPanel._fmt(e["get"].call()), 
				DevPanel._fmt(_code.get(e["id"])), e["where"]])
	out.append("")
	out.append("# ---- machine block: exact values, id -> literal ----")
	var pack: = {}
	for e in moved:
		pack[e["id"]] = DevPanel._pack(e["get"].call())
	out.append(JSON.stringify(pack, "  ", false))
	return "\n".join(out)





func _boot_tick() -> void :
	if _boot_done or game == null:
		return
	if game.get("command") == null and Engine.get_process_frames() < 600:
		return
	if Engine.get_process_frames() < 20:
		return
	_boot_done = true
	if bool(game.get("locked")):
		return
	for a: String in UserArgs.args:
		if a.begins_with("--uiload="):
			var got: = load_preset(a.split("=")[1])
			print("[uipanel] look %s -> %d applied, %d not found" % [a.split("=")[1], int(got.x), int(got.y)])
	for a: String in UserArgs.args:
		if a == "--uiexport":
			print(export_now(false))
	for a: String in UserArgs.args:
		if a.begins_with("--uipanel"):
			set_open(true)
			if a.contains("="):
				focus_group(a.split("=")[1])


func _process(delta: float) -> void :
	if not _boot_done:
		_boot_tick()
	if not _open:


		return
	super._process(delta)
