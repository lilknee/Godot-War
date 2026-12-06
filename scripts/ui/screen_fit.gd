class_name ScreenFit
extends RefCounted





















const FREE: = &"screen_free"



const PICTURE: = 1 << 19

const SLACK: = 1.0

const SEEN_ALPHA: = 0.02



static func picture(c: CanvasItem) -> void :
	c.visibility_layer |= PICTURE



static func allow_off(c: Node) -> void :
	c.set_meta(FREE, true)





static func room(c: CanvasItem) -> Rect2:
	return c.get_viewport_rect()





static func inside(r: Rect2, area: Rect2, margin: = 0.0) -> Vector2:
	var inner: = area.grow( - margin)
	var p: = r.position
	p.x = minf(p.x, inner.end.x - r.size.x)
	p.y = minf(p.y, inner.end.y - r.size.y)
	p.x = maxf(p.x, inner.position.x)
	p.y = maxf(p.y, inner.position.y)
	return p








static func resize(c: Control, s: Vector2) -> void :
	c.custom_minimum_size = s
	c.size = s



static func screen_rect(c: Control) -> Rect2:
	return c.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, c.size)









static func offenders(top: Node, view: Rect2) -> Array:
	var out: Array = []
	for c: Control in judged(top):
		var r: = screen_rect(c)
		if r.encloses(view):
			continue
		var over: = Vector4(maxf(view.position.x - r.position.x, 0.0), maxf(view.position.y - r.position.y, 0.0), 
			maxf(r.end.x - view.end.x, 0.0), maxf(r.end.y - view.end.y, 0.0))
		if over.x > SLACK or over.y > SLACK or over.z > SLACK or over.w > SLACK:
			out.append({"node": c, "rect": r, "over": over})
	return out




static func judged(top: Node) -> Array:
	var out: Array = []
	var vp: = top.get_viewport()
	for n in top.find_children("*", "Control", true, false):
		var c: = n as Control
		if c.get_viewport() != vp or not c.is_visible_in_tree():
			continue
		var layer: = c.get_canvas_layer_node()
		if layer != null and not layer.visible:
			continue
		if c.size.x < 2.0 or c.size.y < 2.0:
			continue
		if _freed(c) or _clipped(c) or _alpha(c) < SEEN_ALPHA:
			continue
		out.append(c)
	return out




static func said(o: Dictionary) -> String:
	var c: Control = o.node
	var names: = String(c.get_path()).split("/")
	var tail: = "/".join(names.slice(maxi(names.size() - 3, 0)))
	var cls: = ""
	var s: = c.get_script() as Script
	if s != null and s.get_global_name() != &"":
		cls = " (%s)" % s.get_global_name()
	var r: Rect2 = o.rect
	var v: Vector4 = o.over
	var edges: PackedStringArray = []
	for k in 4:
		if v[k] > SLACK:
			edges.append("%s %.0f px" % [["left", "top", "right", "bottom"][k], v[k]])
	return "%s%s at (%.0f, %.0f) %.0f x %.0f: past the %s" % [tail, cls, r.position.x, r.position.y, 
		r.size.x, r.size.y, ", ".join(edges)]


static func _freed(c: Node) -> bool:
	var n: = c
	while n != null:
		if n.has_meta(FREE):
			return true
		n = n.get_parent()
	return false


static func _clipped(c: Control) -> bool:
	var n: = c.get_parent()
	while n != null and n is CanvasItem:
		if n is Control and (n as Control).clip_contents:
			return true
		if (n as CanvasItem).clip_children != CanvasItem.CLIP_CHILDREN_DISABLED:
			return true
		n = n.get_parent()
	return false


static func _alpha(c: CanvasItem) -> float:
	var a: = c.self_modulate.a
	var n: Node = c
	while n != null and n is CanvasItem:
		a *= (n as CanvasItem).modulate.a
		n = n.get_parent()
	return a


































const OVER: = &"screen_over"

const SHARE: = 3.0

const WHOLE: = 0.9



static var parts_n: = 0



static func allow_over(c: Node, why: String) -> void :
	c.set_meta(OVER, why)






static func overlaps(top: Node, view: Rect2) -> Array:
	var ps: = parts(top, view)
	var found: = {}
	var out: Array = []
	for j in ps.size():
		var b: Dictionary = ps[j]
		if b.floats:
			continue
		var br: Rect2 = b.rect
		for i in j:
			var a: Dictionary = ps[i]
			if a.owner == b.owner:
				continue
			var ar: Rect2 = a.rect
			var x: = ar.intersection(br)
			if x.size.x <= SHARE or x.size.y <= SHARE:
				continue
			var an: Control = a.node
			var bn: Control = b.node
			if an == bn or an.is_ancestor_of(bn) or bn.is_ancestor_of(an):
				continue


			if not ((b.draws and a.draws) or (b.takes and a.acts)):
				continue
			var b_in_a: = ar.grow(SLACK).encloses(br)
			var a_in_b: = br.grow(SLACK).encloses(ar)


			if a.ground:
				continue
			if a.layer == b.layer:


				if b_in_a:
					continue
				if a_in_b and not (b.takes and a.acts):
					continue
			var key: = "%d|%d" % [(b.owner as Control).get_instance_id(), (a.owner as Control).get_instance_id()]
			if found.has(key):
				var e: Dictionary = out[int(found[key])]
				e.n = int(e.n) + 1
				if x.get_area() > (e.rect as Rect2).get_area():
					e.rect = x
					e.over_part = bn
					e.under_part = an
				continue
			found[key] = out.size()
			out.append({"over": b.owner, "under": a.owner, "rect": x, "n": 1, "over_part": bn, "under_part": an, 
				"kind": "hides" if a_in_b else ("on" if b_in_a else "crosses")})
	return out







static func parts(top: Node, view: Rect2) -> Array:
	var raw: Array = []
	var vp: = top.get_viewport()
	var k: = 0
	for n in top.find_children("*", "Control", true, false):
		var c: = n as Control
		k += 1
		if c.get_viewport() != vp or not c.is_visible_in_tree():
			continue
		var cl: = c.get_canvas_layer_node()
		if cl != null and not cl.visible:
			continue
		if c.size.x < 2.0 or c.size.y < 2.0 or _freed(c) or _alpha(c) < SEEN_ALPHA:
			continue
		var takes: = c.mouse_filter != Control.MOUSE_FILTER_IGNORE
		var draws: = _draws(c)
		if not takes and not draws:
			continue
		var full: = screen_rect(c)
		var whole: = full.size.x >= view.size.x * WHOLE and full.size.y >= view.size.y * WHOLE
		var said: Array = c.call(&"screen_parts") if c.has_method(&"screen_parts") else []
		var order: = [cl.layer if cl != null else 0, _z(c), k]
		var floats: = _floats(c)
		if not said.is_empty() or (c.has_method(&"screen_parts") and whole):

			var xf: = c.get_global_transform_with_canvas()
			for s in said:
				var sr: = _cut(c, xf * (s as Rect2), view)
				if sr.size.x >= 2.0 and sr.size.y >= 2.0:
					raw.append({"node": c, "rect": sr, "layer": order[0], "order": order, "owner": c, "takes": false, 
						"acts": false, "draws": true, "floats": floats, "veil": false, "ground": false})
			continue
		if whole and not takes:
			continue
		var r: = _cut(c, full, view)
		if r.size.x < 2.0 or r.size.y < 2.0:
			continue
		raw.append({"node": c, "rect": r, "layer": order[0], "order": order, "owner": owner_of(c, view), "takes": takes, 
			"acts": _acts(c), "draws": draws, "floats": floats, "veil": whole and takes, "ground": _ground(c, full, view)})
	raw.sort_custom( func(a: Dictionary, b: Dictionary) -> bool: return a.order < b.order)
	var from: = 0
	for i in raw.size():
		if raw[i].veil:
			from = i + 1
	parts_n = raw.size() - from
	return raw.slice(from)




static func blind(top: Node, view: Rect2) -> Array:
	var out: Array = []
	var vp: = top.get_viewport()
	for n in top.find_children("*", "Control", true, false):
		var c: = n as Control
		if c.get_viewport() != vp or not c.is_visible_in_tree() or _freed(c) or _alpha(c) < SEEN_ALPHA:
			continue
		var cl: = c.get_canvas_layer_node()
		if cl != null and not cl.visible:
			continue
		if c.mouse_filter != Control.MOUSE_FILTER_IGNORE or c.has_method(&"screen_parts") or _floats(c):
			continue


		if not (c.has_method(&"_draw") or not c.draw.get_connections().is_empty()):
			continue
		var full: = screen_rect(c)
		if full.size.x >= view.size.x * WHOLE and full.size.y >= view.size.y * WHOLE:
			out.append(c)
	return out




static func owner_of(c: Control, view: Rect2) -> Control:
	var own: = c
	var n: = c.get_parent()
	while n != null and n is CanvasItem:
		if n is Control:
			var p: = n as Control
			if (p.mouse_filter != Control.MOUSE_FILTER_IGNORE or _draws(p))\
			and not (p.size.x >= view.size.x * WHOLE and p.size.y >= view.size.y * WHOLE):
				own = p
		n = n.get_parent()
	return own




static func said_pair(o: Dictionary) -> String:
	var x: Rect2 = o.rect
	var inner: = ""
	if o.over_part != o.over or o.under_part != o.under:
		inner = " (%s on %s)" % [_short(o.over_part), _short(o.under_part)]
	return "%s  %s  %s: they share %.0f x %.0f px at (%.0f, %.0f)%s%s" % [_named(o.over), 
		{"crosses": "CROSSES", "on": "STANDS ON", "hides": "HIDES"}[String(o.kind)], _named(o.under), 
		x.size.x, x.size.y, x.position.x, x.position.y, "" if int(o.n) <= 1 else ", %d of their parts" % int(o.n), inner]


static func _short(c: Control) -> String:
	var r: = screen_rect(c)
	var said: = ""
	if c is Button and (c as Button).text != "":
		said = " \"%s\"" % (c as Button).text
	elif c is Label and (c as Label).text != "":
		said = " \"%s\"" % (c as Label).text.substr(0, 28)
	return "%s %s%s at (%.0f, %.0f) %.0f x %.0f" % [c.get_class(), c.name, said, r.position.x, r.position.y, r.size.x, r.size.y]




static func _ground(c: Control, full: Rect2, view: Rect2) -> bool:
	if c.mouse_filter != Control.MOUSE_FILTER_IGNORE or c.has_method(&"_draw"):
		return false
	if not (c is TextureRect or c is ColorRect or c is Panel or c is NinePatchRect):
		return false
	return full.size.x >= view.size.x * WHOLE or full.size.y >= view.size.y * WHOLE


static func _named(c: Control) -> String:
	var names: = String(c.get_path()).split("/")
	var tail: = "/".join(names.slice(maxi(names.size() - 3, 0)))
	var cls: = c.get_class()
	var s: = c.get_script() as Script
	if s != null and s.get_global_name() != &"":
		cls = String(s.get_global_name())
	var said: = ""
	if c is Button and (c as Button).text != "":
		said = " \"%s\"" % (c as Button).text
	elif c is Label and (c as Label).text != "":
		said = " \"%s\"" % (c as Label).text.substr(0, 28)
	elif c.get("word") is String and String(c.get("word")) != "":
		said = " \"%s\"" % String(c.get("word"))
	var cl: = c.get_canvas_layer_node()
	var r: = screen_rect(c)
	return "%s (%s%s, layer %d) at (%.0f, %.0f) %.0f x %.0f" % [tail, cls, said, cl.layer if cl != null else 0, 
		r.position.x, r.position.y, r.size.x, r.size.y]



static func _draws(c: Control) -> bool:
	if c is Label:
		return (c as Label).text.strip_edges() != ""
	if c is RichTextLabel:
		return (c as RichTextLabel).get_parsed_text().strip_edges() != ""
	if c is TextureRect:
		return (c as TextureRect).texture != null
	if c is ColorRect:
		return (c as ColorRect).color.a >= SEEN_ALPHA
	if c is Panel or c is PanelContainer:
		return _box_seen(c.get_theme_stylebox(&"panel"))
	if c is BaseButton or c is LineEdit or c is TextEdit or c is Range or c is ItemList or c is Tree or c is TabBar\
	or c is TabContainer or c is NinePatchRect or c is VideoStreamPlayer:
		return true
	return c.has_method(&"_draw") or not c.draw.get_connections().is_empty()



static func _acts(c: Control) -> bool:
	if c.mouse_filter == Control.MOUSE_FILTER_IGNORE:
		return false
	if c is BaseButton or c is LineEdit or c is TextEdit or c is Range or c is ItemList or c is Tree or c is TabBar:
		return true
	return c.has_method(&"_gui_input") or not c.gui_input.get_connections().is_empty()


static func _box_seen(sb: StyleBox) -> bool:
	if sb == null or sb is StyleBoxEmpty:
		return false
	if sb is StyleBoxFlat:
		var f: = sb as StyleBoxFlat
		var rim: = f.border_color.a >= SEEN_ALPHA and (f.border_width_left > 0 or f.border_width_top > 0
			or f.border_width_right > 0 or f.border_width_bottom > 0)
		return f.bg_color.a >= SEEN_ALPHA or rim or (f.shadow_size > 0 and f.shadow_color.a >= SEEN_ALPHA)
	if sb is StyleBoxTexture:
		return (sb as StyleBoxTexture).texture != null
	return true



static func _floats(c: Node) -> bool:
	var n: = c
	while n != null:
		if n.has_meta(OVER):
			return true
		n = n.get_parent()
	return false



static func _cut(c: Control, r: Rect2, view: Rect2) -> Rect2:
	var out: = r.intersection(view)
	var n: = c.get_parent()
	while n != null and n is CanvasItem:
		if n is Control and (n as Control).clip_contents:
			out = out.intersection(screen_rect(n as Control))
		n = n.get_parent()
	return out



static func _z(c: CanvasItem) -> int:
	var z: = c.z_index
	var n: CanvasItem = c
	while n.z_as_relative and n.get_parent() is CanvasItem:
		n = n.get_parent() as CanvasItem
		z += n.z_index
	return z














const WALK_MS: = 1500

static var _walk_at: = -1000000
static var _walk_top: = 0

static var _walk: Array = []






static func standing(top: Node, view: Rect2, skip: Node = null, walk: = true) -> Array[Rect2]:
	var now: = Time.get_ticks_msec()


	var due: = WALK_MS if walk else WALK_MS * 4
	if now - _walk_at > due or now < _walk_at or _walk_top != top.get_instance_id():
		_walk_at = now
		_walk_top = top.get_instance_id()
		_walk = _owners(top)
	var out: Array[Rect2] = []
	for c in _walk:
		if not is_instance_valid(c):
			continue
		var p: = c as Control


		if not p.is_visible_in_tree() or p.modulate.a < SEEN_ALPHA:
			continue
		if skip != null and (p == skip or skip.is_ancestor_of(p)):
			continue
		if p.has_method(&"screen_parts"):
			var xf: = p.get_global_transform_with_canvas()
			for s in (p.call(&"screen_parts") as Array):
				var sr: = (xf * (s as Rect2)).intersection(view)
				if sr.size.x >= 2.0 and sr.size.y >= 2.0:
					out.append(sr)
			continue
		var r: = screen_rect(p)
		if r.size.x >= view.size.x * WHOLE and r.size.y >= view.size.y * WHOLE:
			continue
		var held: = r.grow(1.0) if r.size.x >= 2.0 and r.size.y >= 2.0 else Rect2()
		r = r.intersection(view)
		if r.size.x >= 2.0 and r.size.y >= 2.0:
			out.append(r)


		for ch in p.get_children():
			var k: = ch as Control
			if k == null or not k.visible or k.size.x < 2.0 or k.size.y < 2.0 or k.has_meta(FREE):
				continue
			var kr: = screen_rect(k)
			if held.encloses(kr):
				continue
			kr = kr.intersection(view)
			if kr.size.x >= 2.0 and kr.size.y >= 2.0:
				out.append(kr)
	return out





static var _now_frame: = -1
static var _now_rects: Array[Rect2] = []


static func standing_now(top: Node, view: Rect2) -> Array[Rect2]:
	var f: = Engine.get_process_frames()
	if f != _now_frame:
		_now_frame = f
		_now_rects = standing(top, view, null, false)
	return _now_rects



static func walk_again() -> void :
	_walk_at = -1000000






static var menus_clear: bool = not UserArgs.args.has("--oldmenuroom")

static var cluster_clear: bool = not UserArgs.args.has("--oldmenublock")


static var clear_frame: = -1000







static func clear_of(box: Rect2, taken: Array[Rect2], view: Rect2, gap: = 8.0, keep: = 8.0) -> Vector2:
	clear_frame = Engine.get_process_frames()
	var best: = box.position
	var best_d: = INF
	var tries: Array[Vector2] = [box.position]
	for _depth in 4:
		var next: Array[Vector2] = []
		for at in tries:
			var r: = Rect2(at, box.size)
			var wide: = r.grow(gap - 0.5)
			var hit: = Rect2()
			var met: = false
			for t in taken:
				if t.intersects(wide):
					hit = t
					met = true
					break
			if not met:
				var d: = at.distance_squared_to(box.position)
				if d < best_d:
					best_d = d
					best = at
				continue
			for w: Vector2 in [Vector2(hit.position.x - gap - r.size.x, at.y), Vector2(hit.end.x + gap, at.y), 
					Vector2(at.x, hit.position.y - gap - r.size.y), Vector2(at.x, hit.end.y + gap)]:
				if w.x >= view.position.x + keep and w.y >= view.position.y + keep\
				and w.x + r.size.x <= view.end.x - keep and w.y + r.size.y <= view.end.y - keep:
					next.append(w)
		if best_d == 0.0 or next.is_empty():
			break
		tries = next





	if best_d == INF and cluster_clear:
		var block: = Rect2()
		var any: = false
		var home: = Rect2(box.position, box.size).grow(gap - 0.5)
		for t in taken:
			if t.intersects(home):
				block = block.merge(t) if any else t
				any = true
		for _round in 5:
			if not any:
				break
			var grew: = false
			for w: Vector2 in [Vector2(block.position.x - gap - box.size.x, box.position.y), 
					Vector2(block.end.x + gap, box.position.y), Vector2(box.position.x, block.position.y - gap - box.size.y), 
					Vector2(box.position.x, block.end.y + gap)]:
				if w.x < view.position.x + keep or w.y < view.position.y + keep\
				or w.x + box.size.x > view.end.x - keep or w.y + box.size.y > view.end.y - keep:
					continue
				var wide: = Rect2(w, box.size).grow(gap - 0.5)
				var clear: = true
				for t in taken:
					if t.intersects(wide):
						clear = false
						if not block.encloses(t):
							block = block.merge(t)
							grew = true
				if clear:
					var d: = w.distance_squared_to(box.position)
					if d < best_d:
						best_d = d
						best = w
			if best_d < INF or not grew:
				break
	return best







static func room_for(block: Rect2, taken: Array[Rect2], lanes: PackedFloat32Array, top: float, gap: = 8.0, 
		down: = false, bottom: = INF) -> Vector2:
	var best: = Vector2.INF
	var best_d: = INF
	for dx in lanes:
		var r: = Rect2(block.position + Vector2(dx, 0.0), block.size)
		var ok: = false
		for _k in 24:
			var foot: = INF
			var head: = - INF
			var wide: = r.grow(gap - 0.5)
			for t in taken:
				if t.intersects(wide):
					foot = minf(foot, t.position.y)
					head = maxf(head, t.end.y)
			if foot == INF:
				ok = true
				break
			if down:
				r.position.y = head + gap
				if r.end.y > bottom:
					break
				continue
			r.position.y = foot - gap - r.size.y
			if r.position.y < top:
				break
		if not ok:
			continue
		var d: = absf(dx) + absf(r.position.y - block.position.y)
		if d < best_d - 0.5:
			best_d = d
			best = r.position - block.position
	return best




static func _owners(top: Node) -> Array:
	var out: Array = []
	var view: = Rect2(Vector2.ZERO, Vector2(1600.0, 900.0))
	var vp: = top.get_viewport()
	if vp != null:
		view = vp.get_visible_rect()
	for l in layers(top):
		if (l as Node).get_viewport() == vp:
			_owners_under(l, view, out, 0)
	return out











static func layers(top: Node) -> Array:
	var tree: = top.get_tree() if top != null and top.is_inside_tree() else null
	if tree == null:
		return []
	_reg_asked = Time.get_ticks_msec()
	if _reg_tree != tree.get_instance_id():
		_reg_tree = tree.get_instance_id()
		_reg = tree.root.find_children("*", "CanvasLayer", true, false)
		var seen: = Callable(ScreenFit, "_node_in")
		if not tree.node_added.is_connected(seen):
			tree.node_added.connect(seen)
	var out: Array = []
	var k: = 0
	while k < _reg.size():
		var l = _reg[k]
		if not is_instance_valid(l):
			_reg.remove_at(k)
			continue
		k += 1
		var layer: = l as Node
		if layer.is_inside_tree() and (top == tree.root or top.is_ancestor_of(layer)):
			out.append(layer)
	return out




const REG_KEEP_MS: = 20000
const REG_LOOK: = 4095

static var _reg: Array = []
static var _reg_tree: = 0
static var _reg_asked: = 0
static var _reg_in: = 0




static func _node_in(n: Node) -> void :
	if n is CanvasLayer and not _reg.has(n):
		_reg.append(n)
	_reg_in += 1
	if _reg_in & REG_LOOK == 0 and Time.get_ticks_msec() - _reg_asked > REG_KEEP_MS:
		var tree: = n.get_tree()
		var seen: = Callable(ScreenFit, "_node_in")
		if tree != null and tree.node_added.is_connected(seen):
			tree.node_added.disconnect(seen)
		_reg_tree = 0
		_reg.clear()



static func nodes_seen() -> int:
	return _reg_in


static func _owners_under(n: Node, view: Rect2, out: Array, depth: int) -> void :
	if depth > 6:
		return
	for ch in n.get_children():
		if ch is CanvasLayer or not (ch is Control):
			continue
		var c: = ch as Control

		if c.has_meta(FREE):
			continue
		var whole: = c.size.x >= view.size.x * WHOLE and c.size.y >= view.size.y * WHOLE
		if c.has_method(&"screen_parts") or ( not whole and (c.mouse_filter != Control.MOUSE_FILTER_IGNORE or _draws_kind(c))):
			out.append(c)
			continue
		_owners_under(c, view, out, depth + 1)



static func _draws_kind(c: Control) -> bool:
	if c is Label or c is RichTextLabel or c is TextureRect or c is ColorRect or c is Panel or c is PanelContainer\
	or c is BaseButton or c is LineEdit or c is TextEdit or c is Range or c is ItemList or c is Tree\
	or c is TabBar or c is TabContainer or c is NinePatchRect or c is VideoStreamPlayer:
		return true
	return c.has_method(&"_draw") or not c.draw.get_connections().is_empty()
