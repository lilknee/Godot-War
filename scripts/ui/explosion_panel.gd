class_name ExplosionPanel
extends DevPanel






































const KEY: = KEY_N
const PRESETS: = "user://explosion_presets/"
const EXPORT_TO: = "user://explosion_tuning.txt"






const SKIP: = [
	"sheet_paths", "vehicle_sheet_paths", "bomb_sheet_paths", 

	"xg_grenade_sheet_paths", "xg_rocket_sheet_paths", "xg_shell_sheet_paths", 
	"xg_wreck_sheet_paths", "xg_bomb_sheet_paths", "xg_grad_sheet_paths", "xg_hind_sheet_paths", 

	"smoke_sheet_paths", 
	"crater_albedo_paths", "crater_normal_paths", 
	"shock_sheet", "shock_ring_sheet", "debris_sheet", 
	"resource_local_to_scene", "resource_name", "resource_path", "script", 
]




const TIERS: = [
	["GRENADE", ExplosionFX.Kind.GRENADE], 
	["ROCKET", ExplosionFX.Kind.ROCKET], 
	["SHELL", ExplosionFX.Kind.SHELL], 
	["VEHICLE", ExplosionFX.Kind.VEHICLE], 
	["BOMB_SMALL", ExplosionFX.Kind.BOMB_SMALL], 
	["BOMB", ExplosionFX.Kind.BOMB], 
	["HEAVY_ARTILLERY", ExplosionFX.Kind.HEAVY_ARTILLERY], 
	["AIR_BOMB", ExplosionFX.Kind.AIR_BOMB], 
]




var tier: = 6




var fire_scale: = 1.0
var fire_offset: = 11.0












var loop: = false
var loop_every: = 1.8
var _loop_t: = 0.0



var combo: = false





var combo_on: = [true, true, true]
var combo_kind: = [0, 2, 4]
var combo_delay: = [0.0, 0.18, 0.42]
var combo_scale: = [1.0, 0.8, 1.25]
var combo_offset: = [0.0, 3.2, 5.5]





var _pending: Array = []





var _shot: = 0


func _init() -> void :
	_title = "DEV · EXPLOSIONS"
	_preset_dir = PRESETS
	_export_path = EXPORT_TO
	_toggle_keys = [KEY]


	_width = 620


	_collapsed["TIER"] = false









func _add_head_buttons(head: HBoxContainer) -> void :
	var fire: = Button.new()
	fire.text = "FIRE"
	fire.focus_mode = Control.FOCUS_NONE
	fire.tooltip_text = "one of the selected tier, at the camera"
	fire.pressed.connect(fire_one)
	head.add_child(fire)
	var lp: = Button.new()
	lp.text = "LOOP"
	lp.toggle_mode = true
	lp.focus_mode = Control.FOCUS_NONE
	lp.tooltip_text = "keep firing, so a slider drag is an animation"
	lp.toggled.connect( func(on: bool) -> void :
		loop = on
		_loop_t = 0.0)
	head.add_child(lp)


func _tier_opts() -> Array:
	var out: Array = []
	for i in TIERS.size():
		out.append([TIERS[i][0], i])
	return out




func _plate_mode_opts() -> Array:
	var out: Array = []
	for i in ExplosionFX.PLATE_MODE_NAMES.size():
		out.append([String(ExplosionFX.PLATE_MODE_NAMES[i]).to_upper(), i])
	return out






func _set_plate_mode(m: int) -> void :
	if m < 0 or m >= ExplosionFX.PLATE_MODE_NAMES.size() or m == ExplosionFX.plate_mode:
		return
	ExplosionFX.plate_mode = m
	var fx: = _fx()
	if fx != null:
		fx._load_bags()
		fx.rebuild_plates()


func fire_one() -> void :
	if game == null:
		return
	var ang: = TAU * float(_shot % 8) / 8.0
	_shot += 1
	if combo and _combo_allowed():
		for i in combo_on.size():
			if not combo_on[i]:
				continue
			_pending.append([float(combo_delay[i]), int(TIERS[combo_kind[i]][1]), 
				float(combo_scale[i]), float(combo_offset[i]), ang])
		return
	_spawn(int(TIERS[tier][1]), fire_scale, fire_offset - 11.0, ang)


	var fx = game.get("_explosions")
	if fx != null:
		print("[explpanel] FIRE %s x%.2f: %s" % [TIERS[tier][0], fire_scale, fx.describe_last()])



func _spawn(kind: int, scale: float, off: float, ang: float) -> void :
	if game == null:
		return
	var r: = 11.0 + off
	var at: Vector3 = game._cam_pivot.position\
	+ Vector3(cos(ang) * r, 0.0, sin(ang) * r)



	var lift: = 0.0 if ExplosionPreset.grounded(kind) else 0.15
	game.on_explosion(at + Vector3.UP * lift, 0, Vector3.UP, scale, kind)










func _combo_allowed() -> bool:
	return game != null and game.cfg != null\
	and game.cfg.mode == MatchConfig.Mode.RANGE


func _process(delta: float) -> void :
	super._process(delta)


	var i: = _pending.size() - 1
	while i >= 0:
		var e: Array = _pending[i]
		e[0] = float(e[0]) - delta
		if float(e[0]) <= 0.0:
			_spawn(int(e[1]), float(e[2]), float(e[3]), float(e[4]))
			_pending.remove_at(i)
		i -= 1
	if loop and game != null:
		_loop_t -= delta
		if _loop_t <= 0.0:
			_loop_t = maxf(loop_every, 0.15)
			fire_one()








func _rebuild_registry() -> void :
	_entries.clear()
	var p: ExplosionPreset = _preset()
	if p == null:
		return

	_add("tier", "TIER", "FIRE kind", "explosion_panel.gd  TIERS", "enum", 
		func() -> Variant: return tier, 
		func(v: Variant) -> void :
			tier = int(v)
			_apply_filter(), 



		{"opts": _tier_opts()})

	_add("loop_every", "TIER", "loop seconds", "explosion_panel.gd  loop_every", 
		"float", 
		func() -> Variant: return loop_every, 
		func(v: Variant) -> void : loop_every = float(v), 
		{"lo": 0.2, "hi": 6.0, "step": 0.05})



	_add("fire_scale", "TIER", "size x", "explosion_panel.gd  fire_scale", "float", 
		func() -> Variant: return fire_scale, 
		func(v: Variant) -> void : fire_scale = float(v), 
		{"lo": 0.25, "hi": 4.0, "step": 0.05})
	_add("fire_offset", "TIER", "stand-off m", "explosion_panel.gd  fire_offset", "float", 
		func() -> Variant: return fire_offset, 
		func(v: Variant) -> void : fire_offset = float(v), 
		{"lo": 0.0, "hi": 40.0, "step": 0.5})





	_add("xgmode", "TIER", "plate layers", "explosion_fx.gd  plate_mode", "enum", 
		func() -> Variant: return ExplosionFX.plate_mode, 
		func(v: Variant) -> void : _set_plate_mode(int(v)), 
		{"opts": _plate_mode_opts()})

	_combo_rows()

	var group: = "Misc"
	for info in p.get_property_list():
		var name: String = info["name"]
		if info["usage"] & PROPERTY_USAGE_GROUP:
			group = name
			continue
		if not (info["usage"] & PROPERTY_USAGE_EDITOR):
			continue
		if SKIP.has(name):
			continue
		var type: = _widget_for(info)
		if type == "":
			continue
		var lo: = 0.0
		var hi: = 1.0
		var step: = 0.0
		if type in ["float", "int"]:
			var r: = _range_for(info, p.get(name))
			lo = r.x
			hi = r.y
			step = r.z
		_add("expl." + name, group, name, "explosion_preset.gd  " + name, type, 
			func() -> Variant: return p.get(name), 
			func(v: Variant) -> void : _write(name, v), 
			{"lo": lo, "hi": hi, "step": step})

	_pin_groups()

	for e in _entries:
		var id: String = e["id"]
		if not _code.has(id):
			_code[id] = e["get"].call()
		if not _base.has(id):
			_base[id] = _code[id]
		if _changes.has(id):
			e["set"].call(_changes[id])














const PINNED_GROUPS: = ["Blast shadow", "Lingering smoke"]









func _pin_groups() -> void :
	if PINNED_GROUPS.is_empty():
		return
	var head: Array = []
	var rest: Array = []
	var bands: = {}
	for g in PINNED_GROUPS:
		bands[g] = []
	for e in _entries:
		if not String(e["id"]).begins_with("expl."):
			head.append(e)
		elif bands.has(e["group"]):
			bands[e["group"]].append(e)
		else:
			rest.append(e)
	var out: Array = head
	for g in PINNED_GROUPS:
		out += bands[g]
	_entries = out + rest






















func _combo_rows() -> void :
	if not _combo_allowed():
		return
	var g: = "COMBINE  (range only)"
	_add("combo", g, "combine on", "explosion_panel.gd  combo", "bool", 
		func() -> Variant: return combo, 
		func(v: Variant) -> void : combo = bool(v))
	for i in combo_on.size():
		var n: = i
		_add("combo.on%d" % n, g, "%d · fire this one" % (n + 1), 
			"explosion_panel.gd  combo_on", "bool", 
			func() -> Variant: return combo_on[n], 
			func(v: Variant) -> void : combo_on[n] = bool(v))
		_add("combo.kind%d" % n, g, "%d · tier" % (n + 1), 
			"explosion_panel.gd  combo_kind", "enum", 
			func() -> Variant: return combo_kind[n], 
			func(v: Variant) -> void : combo_kind[n] = int(v), 
			{"opts": _tier_opts()})
		_add("combo.delay%d" % n, g, "%d · delay s" % (n + 1), 
			"explosion_panel.gd  combo_delay", "float", 
			func() -> Variant: return combo_delay[n], 
			func(v: Variant) -> void : combo_delay[n] = float(v), 
			{"lo": 0.0, "hi": 2.5, "step": 0.01})
		_add("combo.scale%d" % n, g, "%d · size x" % (n + 1), 
			"explosion_panel.gd  combo_scale", "float", 
			func() -> Variant: return combo_scale[n], 
			func(v: Variant) -> void : combo_scale[n] = float(v), 
			{"lo": 0.2, "hi": 3.5, "step": 0.01})
		_add("combo.offset%d" % n, g, "%d · stand-off m" % (n + 1), 
			"explosion_panel.gd  combo_offset", "float", 
			func() -> Variant: return combo_offset[n], 
			func(v: Variant) -> void : combo_offset[n] = float(v), 
			{"lo": 0.0, "hi": 14.0, "step": 0.1})


func _write(name: String, v: Variant) -> void :
	var p: ExplosionPreset = _preset()
	if p == null:
		return
	p.set(name, v)
	if game == null or game._explosions == null:
		return





	if REBUILDS.has(name):
		game._explosions.setup(p)
	elif BLAST_SMOKE_ROWS.has(name):
		game._explosions.rebuild_blast_smoke()
	elif PLATE_ROWS.has(name):
		game._explosions.rebuild_plates()
	elif LIVE_PLATE_ROWS.has(name):
		game._explosions.apply_plate_settings()






const BLAST_SMOKE_ROWS: = ["blast_smoke_count", "blast_smoke_pool"]



const REBUILDS: = [
	"smoke_enabled", "smoke_count", "dust_enabled", "dust_count", 
	"chunk_enabled", "chunk_count", "crater_enabled", "blast_smoke_enabled", 
	"heavy_shock_enabled", "armour_shock_enabled", 


	"smoke_life", 
]













const LIVE_PLATE_ROWS: = [
	"burst_size", "soft_dist", 
	"shadow_enabled", "shadow_lift", "shadow_opacity", "shadow_size", 
	"shadow_spin", "shadow_stretch", 
	"smoke_shadow", "smoke_shadow_grow", "smoke_shadow_lift", 
	"smoke_shadow_opacity", "smoke_shadow_rise", "smoke_shadow_wane", 
	"smoke_shadow_life", 
	"shock_enabled", "shock_energy", "shock_lift", "shock_opacity", "shock_size", 
	"debris_enabled", "debris_energy", "debris_lift", "debris_opacity", 
	"debris_roll", "debris_size", 
]



const PLATE_ROWS: = [
	"debris_sheet", "shock_ring_sheet", "shock_sheet", 
]


func _preset() -> ExplosionPreset:
	if game == null:
		return null
	return game._explosion_preset



func _widget_for(info: Dictionary) -> String:
	match int(info["type"]):
		TYPE_BOOL: return "bool"
		TYPE_INT: return "int"
		TYPE_FLOAT: return "float"
		TYPE_COLOR: return "color"
		TYPE_VECTOR3: return "vec3"
		TYPE_VECTOR2: return "vec2"
	return ""










func _range_for(info: Dictionary, v: Variant) -> Vector3:
	if int(info["hint"]) == PROPERTY_HINT_RANGE:
		var bits: PackedStringArray = String(info["hint_string"]).split(",")
		if bits.size() >= 2:
			var lo: = float(bits[0])
			var hi: = float(bits[1])
			var st: = float(bits[2]) if bits.size() > 2 else 0.0
			return Vector3(lo, hi, st)
	var f: float = absf(float(v))
	var hi2: = maxf(1.0, f * 3.0)
	var lo2: float = - hi2 if float(v) < 0.0 else 0.0
	return Vector3(lo2, hi2, _nice_step(lo2, hi2, 0.0))




func _stale() -> bool:
	var p: ExplosionPreset = _preset()
	return p != null and _token != int(p.get_instance_id())


func _skin_token() -> int:
	var p: ExplosionPreset = _preset()
	return 0 if p == null else int(p.get_instance_id())



























const THUMB: = 72
const CARDS_PER_ROW: = 5


const BAKED_DIR: = "res://Assets/Explosions/baked/"




var _plates: Array = []

var _plate: = -1
var _plate_box: VBoxContainer
var _plate_cards: Array[Button] = []
var _plate_grid: GridContainer
var _plate_note: Label

var _plate_scroll: ScrollContainer
var _plate_fold: Button








func _collect_plates() -> Array:
	var p: ExplosionPreset = _preset()
	if p == null:
		return []
	var by_path: = {}
	var order: Array = []
	var bags: = [["airburst", p.sheet_paths], ["grounded", p.vehicle_sheet_paths], 
		["bomb", p.bomb_sheet_paths]]
	for bag in bags:
		for path in bag[1] as PackedStringArray:
			if not by_path.has(path):
				by_path[path] = {"path": path, "name": path.get_file().get_basename(), 
					"bags": [], "meta": _read_sidecar(path)}
				order.append(by_path[path])
			(by_path[path]["bags"] as Array).append(bag[0])









	for name in CookoffFX.SHEETS:
		var cpath: String = CookoffFX.DIR + name + ".png"
		if by_path.has(cpath):
			(by_path[cpath]["bags"] as Array).append("cook-off")
			continue
		if not ResourceLoader.exists(cpath):
			continue
		var crec: = {"path": cpath, "name": name, "bags": ["cook-off"], 
			"meta": _read_sidecar(cpath)}
		by_path[cpath] = crec
		order.append(crec)








	var xg_lists: Array = p.xg_lists()
	for li in xg_lists.size():
		var spec: = ["layered " + str(ExplosionPreset.XG_LIST_NAMES[li]), xg_lists[li]]
		for lpath in spec[1] as PackedStringArray:



			for style: String in ["", "desert", "snow"]:
				var xpath: = ExplosionFX.style_path(lpath, style)
				if style != "" and xpath == lpath:
					continue
				if not by_path.has(xpath):
					if not ResourceLoader.exists(xpath):
						continue
					by_path[xpath] = {"path": xpath, 
						"name": xpath.get_file().get_basename(), "bags": [], 
						"meta": _read_sidecar(xpath)}
					order.append(by_path[xpath])
				(by_path[xpath]["bags"] as Array).append(
					spec[0] + ("" if style == "" else " (%s)" % style))





	for spath in p.smoke_sheet_paths:
		for style: String in ["", "desert", "snow"]:
			var sp: = ExplosionFX.style_path(spath, style)
			if style != "" and sp == spath:
				continue
			if by_path.has(sp) or not ResourceLoader.exists(sp):
				continue
			by_path[sp] = {"path": sp, "name": sp.get_file().get_basename(), 
				"bags": ["smoke grenade" + ("" if style == "" else " (%s)" % style)], 
				"meta": _read_sidecar(sp)}
			order.append(by_path[sp])










	for path in _baked_on_disk():
		if by_path.has(path):
			continue
		var rec: = {"path": path, "name": path.get_file().get_basename(), 
			"bags": ["unused"], "meta": _read_sidecar(path)}
		by_path[path] = rec
		order.append(rec)
	return order








func _baked_on_disk() -> PackedStringArray:
	var out: = PackedStringArray()
	var dir: = DirAccess.open(BAKED_DIR)
	if dir == null:
		return out
	var names: = dir.get_files()
	names.sort()
	for f in names:
		if not f.ends_with(".json"):
			continue
		var meta: = _read_sidecar(BAKED_DIR + f.get_basename() + ".png")
		var sheet: = str(meta.get("sheet", ""))
		if sheet.is_empty():
			continue
		var path: = BAKED_DIR + sheet
		if ResourceLoader.exists(path):
			out.append(path)
	return out


func _read_sidecar(path: String) -> Dictionary:
	var side: = path.get_basename() + ".json"
	if not FileAccess.file_exists(side):
		return {}
	var txt: = FileAccess.get_file_as_string(side)
	var got: Variant = JSON.parse_string(txt)
	return got if got is Dictionary else {}












func _plate_thumb(rec: Dictionary) -> Texture2D:
	var tex: = ExplosionPreset.tex(str(rec["path"]))
	if tex == null:
		return null
	var img: = tex.get_image()
	if img == null:
		return null
	var meta: Dictionary = rec["meta"]
	var cols: = int(meta.get("cols", 8))
	var rows: = int(meta.get("rows", 8))
	var n: = int(meta.get("frames", cols * rows))
	var f: int = clampi(int(meta.get("thumb_cell", n / 3)), 0, maxi(n - 1, 0))
	var cw: = int(img.get_width() / maxi(cols, 1))
	var chh: = int(img.get_height() / maxi(rows, 1))
	@warning_ignore("integer_division")
	var r: = f / cols
	var c: = f % cols








	var box: Array = meta.get("content", [0.0, 0.0, 1.0, 1.0])

	var x0: = clampf(float(box[0]), 0.0, 1.0)
	var x1: = clampf(float(box[2]), 0.0, 1.0)
	var y0: = 1.0 - clampf(float(box[3]), 0.0, 1.0)
	var y1: = 1.0 - clampf(float(box[1]), 0.0, 1.0)


	var span: float = maxf(maxf(x1 - x0, y1 - y0), 0.05)
	var mx: = (x0 + x1) * 0.5
	var my: = (y0 + y1) * 0.5










	var side: = int(round(span * chh))
	var sw: int = clampi(side, 4, cw)
	var sh: int = clampi(side, 4, chh)
	var sx: = clampi(int(round(mx * cw)) - sw / 2, 0, maxi(cw - sw, 0))
	var sy: = clampi(int(round(my * chh)) - sh / 2, 0, maxi(chh - sh, 0))
	var cell: = img.get_region(Rect2i(c * cw + sx, r * chh + sy, sw, sh))
	cell.convert(Image.FORMAT_RGBAF)
	var out: = Image.create(THUMB, THUMB, false, Image.FORMAT_RGBA8)




	var tw: int = maxi(int(round(float(THUMB) * float(sw) / float(maxi(sh, 1)))), 1)
	var th: = THUMB
	if tw > THUMB:
		th = maxi(int(round(float(THUMB) * float(sh) / float(maxi(sw, 1)))), 1)
		tw = THUMB
	var ox: = (THUMB - tw) / 2
	var oy: = (THUMB - th) / 2
	cell.resize(tw, th, Image.INTERPOLATE_LANCZOS)
	for y in THUMB:
		for x in THUMB:
			var px: = Color(0.0, 0.0, 0.0, 0.0)
			if x >= ox and x < ox + tw and y >= oy and y < oy + th:
				px = cell.get_pixel(x - ox, y - oy)



			var bg: = 0.3 if (int(x / 8) + int(y / 8)) % 2 == 0 else 0.36
			out.set_pixel(x, y, Color(
				px.r + bg * (1.0 - px.a), 
				px.g + bg * (1.0 - px.a), 
				px.b + bg * (1.0 - px.a), 1.0))
	return ImageTexture.create_from_image(out)


func _build_extra(col: VBoxContainer) -> void :
	_plate_box = VBoxContainer.new()
	_plate_box.add_theme_constant_override("separation", 2)
	col.add_child(_plate_box)

	var head: = HBoxContainer.new()
	_plate_box.add_child(head)
	var lab: = Label.new()
	lab.text = "PLATES"
	lab.add_theme_font_size_override("font_size", 11)
	lab.add_theme_color_override("font_color", Color(0.62, 0.78, 0.95))
	head.add_child(lab)
	var gap: = Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(gap)
	for spec in [["ALL", _on_plate_unpin, "stop pinning -- fire the bags as authored"], 
			["COPY", _on_plate_copy, "this plate's whole profile to the clipboard"], 
			["COPY ALL", _on_plate_copy_all, "every plate's profile to the clipboard"]]:
		var b: = Button.new()
		b.text = spec[0]
		b.focus_mode = Control.FOCUS_NONE
		b.tooltip_text = spec[2]
		b.pressed.connect(spec[1])
		head.add_child(b)
	_plate_fold = Button.new()
	_plate_fold.text = "HIDE"
	_plate_fold.focus_mode = Control.FOCUS_NONE
	_plate_fold.tooltip_text = "fold the plate cards away, so the settings get the whole panel"
	_plate_fold.pressed.connect(_on_plate_fold)
	head.add_child(_plate_fold)

	_plate_note = Label.new()
	_plate_note.add_theme_font_size_override("font_size", 10)
	_plate_note.add_theme_color_override("font_color", Color(0.66, 0.7, 0.75))
	_plate_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_plate_box.add_child(_plate_note)







	_plate_scroll = ScrollContainer.new()
	_plate_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_plate_scroll.custom_minimum_size = Vector2(0.0, (THUMB + 23) * 2.5)
	_plate_box.add_child(_plate_scroll)







func _on_plate_fold() -> void :
	_plate_scroll.visible = not _plate_scroll.visible
	_plate_fold.text = "HIDE" if _plate_scroll.visible else "SHOW"



func set_open(on: bool) -> void :
	super.set_open(on)
	if on and _plate_box != null and _plates.is_empty():
		_rebuild_plate_cards()


func _rebuild_plate_cards() -> void :
	if _plate_box == null:
		return



	if _plate_grid != null and is_instance_valid(_plate_grid):
		_plate_grid.queue_free()
	_plate_cards.clear()
	_plates = _collect_plates()

	var grid: = GridContainer.new()
	_plate_grid = grid
	grid.columns = CARDS_PER_ROW
	grid.add_theme_constant_override("h_separation", 3)
	grid.add_theme_constant_override("v_separation", 3)
	_plate_scroll.add_child(grid)
	for i in _plates.size():
		var rec: Dictionary = _plates[i]
		var b: = Button.new()
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(THUMB + 10, THUMB + 20)
		b.tooltip_text = _plate_tooltip(rec)
		var idx: = i
		b.pressed.connect( func() -> void : _on_plate_picked(idx))
		grid.add_child(b)








		var box: = VBoxContainer.new()
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		box.add_theme_constant_override("separation", 0)
		b.add_child(box)

		var pic: = TextureRect.new()
		pic.texture = _plate_thumb(rec)
		pic.custom_minimum_size = Vector2(THUMB, THUMB)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(pic)

		var name: = Label.new()



		name.text = str(rec["name"]).replace("exp_", "")
		name.add_theme_font_size_override("font_size", 9)
		name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name.clip_text = true
		name.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(name)




		if (rec["bags"] as Array) == ["unused"]:
			pic.modulate = Color(1.0, 1.0, 1.0, 0.55)
			name.add_theme_color_override("font_color", Color(0.85, 0.66, 0.32))
		_plate_cards.append(b)
	_sync_plate_cards()


func _plate_tooltip(rec: Dictionary) -> String:
	var m: Dictionary = rec["meta"]
	return "%s\n%d cells (%dx%d) · %.2f s · in %s\nclick to pin: FIRE draws this and nothing else"\
	%[rec["name"], int(m.get("frames", 0)), int(m.get("cols", 0)), 
		int(m.get("rows", 0)), float(m.get("duration", 0.0)), 
		", ".join(PackedStringArray(rec["bags"]))]


func _sync_plate_cards() -> void :
	for i in _plate_cards.size():
		var b: = _plate_cards[i]
		if b != null and is_instance_valid(b):
			b.button_pressed = i == _plate
	if _plate < 0 or _plate >= _plates.size():
		_plate_note.text = "no plate pinned — every kind draws its own bag, shuffled"
		return
	_plate_note.text = _plate_summary(_plates[_plate])








func _plate_summary(rec: Dictionary) -> String:
	var m: Dictionary = rec["meta"]
	var box: Array = m.get("content", [0.0, 0.0, 1.0, 1.0])
	var sf: float = float(m.get("seat_follow", -1.0))
	return "%s · %d cells %dx%d · %.2f s · ease %.2f · fills %.2f x %.2f of a cell\n%s · seat-follow %s · deck %.3f · bags: %s" % [
		rec["name"], int(m.get("frames", 0)), int(m.get("cols", 0)), 
		int(m.get("rows", 0)), float(m.get("duration", 0.0)), 
		float(m.get("ease", 1.0)), 
		float(box[2]) - float(box[0]), float(box[3]) - float(box[1]), 
		"upright (shot from the horizon)" if bool(m.get("upright", true))
			else "screen-parallel (shot down the iso pitch)", 
		"preset" if sf < 0.0 else "%.2f" % sf, 
		float(m.get("deck", 0.0)), 
		", ".join(PackedStringArray(rec["bags"]))]








func _on_plate_picked(i: int) -> void :
	_plate = -1 if i == _plate else i
	var fx: = _fx()
	if fx != null:
		ExplosionFX.only_sheet = "" if _plate < 0\
		else str((_plates[_plate] as Dictionary)["name"])


		fx._load_bags()
	_sync_plate_cards()
	if _plate >= 0:
		fire_one()


func _on_plate_unpin() -> void :
	if _plate < 0:
		return
	_on_plate_picked(_plate)


func _fx() -> ExplosionFX:
	if game == null:
		return null
	var f: Variant = game.get("_explosions")
	return f as ExplosionFX


func _on_plate_copy() -> void :
	if _plate < 0 or _plate >= _plates.size():
		_status.text = "no plate pinned — click a card first, or COPY ALL"
		return
	var txt: = _plate_export([_plates[_plate]])
	DisplayServer.clipboard_set(txt)
	print(txt)
	_status.text = "%s copied to clipboard (and stdout)"\
	%(_plates[_plate] as Dictionary)["name"]


func _on_plate_copy_all() -> void :
	if _plates.is_empty():
		_rebuild_plate_cards()
	var txt: = _plate_export(_plates)
	DisplayServer.clipboard_set(txt)
	print(txt)
	_status.text = "%d plate profiles copied to clipboard (and stdout)" % _plates.size()









func _plate_export(recs: Array) -> String:
	var out: = PackedStringArray()
	out.append("# explosion plates — %s" % Time.get_datetime_string_from_system())
	out.append("# sidecars: Assets/Explosions/baked/<name>.json  (measured at bake time)")
	out.append("# bags:     scripts/fx/explosion_preset.gd  sheet_paths / vehicle_sheet_paths / bomb_sheet_paths")
	out.append("#           (layered: xg_grenade / xg_rocket / xg_shell / xg_wreck / xg_bomb / xg_grad / xg_hind _sheet_paths)")
	out.append("# to remove a plate: take its line out of EVERY bag listed below, then")
	out.append("#   delete <name>.png, <name>_data.png, <name>_flow.png, <name>.json and the three .import files")
	out.append("")
	for r in recs:
		var rec: Dictionary = r
		var m: Dictionary = rec["meta"]
		out.append("[%s]" % rec["name"])
		out.append("  bags          %s" % ", ".join(PackedStringArray(rec["bags"])))
		out.append("  sheet         %s" % rec["path"])
		if m.is_empty():
			out.append("  (no sidecar — this plate has no measurements on disk)")
			out.append("")
			continue
		out.append("  cells         %d  (%d x %d grid)"
			%[int(m.get("frames", 0)), int(m.get("cols", 0)), int(m.get("rows", 0))])
		out.append("  duration      %.3f s   ease %.2f" % [float(m.get("duration", 0.0)), 
			float(m.get("ease", 1.0))])
		var box: Array = m.get("content", [0.0, 0.0, 1.0, 1.0])
		out.append("  content       %.4f %.4f -> %.4f %.4f  (fills %.3f x %.3f of a cell)"
			%[box[0], box[1], box[2], box[3], 
				float(box[2]) - float(box[0]), float(box[3]) - float(box[1])])
		out.append("  deck          %.4f   centroid %.4f" % [float(m.get("deck", 0.0)), 
			float(m.get("centroid", -1.0))])
		var rise: Array = m.get("base", [])
		if rise.size() >= 2:
			out.append("  base rise     %.4f -> %.4f   (how far its ground line climbs)"
				%[float(rise[0]), float(rise[rise.size() - 1])])
		var sf: float = float(m.get("seat_follow", -1.0))
		out.append("  seat_follow   %s   # 0 for a fixed-camera grid bake; -1 uses ExplosionPreset.plate_seat_follow"
			%("preset (%.2f)" % _preset_follow() if sf < 0.0 else "%.2f" % sf))
		out.append("  upright       %s   # camera_pitch %.2f — false means shot down the iso pitch, drawn screen-parallel"
			%[m.get("upright", true), float(m.get("camera_pitch", 0.0))])
		var lc: Array = m.get("late_color", [])
		if lc.size() == 3:
			out.append("  late_color    %.4f %.4f %.4f   # what the aftermath smoke column is tinted to"
				%[lc[0], lc[1], lc[2]])
		out.append("  source        %s" % m.get("source", "?"))
		if m.has("argv"):
			out.append("  re-import     python3 tools/import_ue_sheet.py %s" % m["argv"])
		out.append("")
	return "\n".join(out)


func _preset_follow() -> float:
	var p: ExplosionPreset = _preset()
	return p.plate_seat_follow if p != null else 1.0
