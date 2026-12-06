class_name RoofStrike
extends RefCounted













































static var on: = not UserArgs.args.has("--oldmortarroof")

static var all_on: = not UserArgs.args.has("--oldshellroof")


static var hits: = 0
static var net_hits: = 0



const ON_ROOF: = 1.6



const WALL_LINE: = 0.55
const WALL_PIECE_W: = 0.95




static func mask(base: int, any_round: = false) -> int:
	return base | (Soldier.LAYER_ROOF if (all_on if any_round else on) else 0)




static func is_roof(collider, any_round: = false) -> bool:
	if not (all_on if any_round else on) or collider == null or not is_instance_valid(collider):
		return false
	var co: = collider as CollisionObject3D
	return co != null and (co.collision_layer & Soldier.LAYER_ROOF) != 0\
	and (co.collision_layer & Soldier.LAYER_WORLD) == 0







static func deck_under(space: PhysicsDirectSpaceState3D, at: Vector3) -> float:
	if not (on or all_on) or space == null:
		return NAN
	var q: = PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.3, 
		at + Vector3.DOWN * ON_ROOF, Soldier.LAYER_ROOF)
	q.collide_with_areas = false
	var h: = space.intersect_ray(q)
	if h.is_empty():
		return NAN
	return (h.position as Vector3).y + 0.02






static func hit(game, collider, at: Vector3) -> bool:
	if game == null or game.arena == null or Net.puppet():
		return false
	var found: = _find(game, collider, at)
	if found.is_empty():
		return false
	var b = found[0]
	var piece = found[1]
	var origin: Vector3 = (piece.get_meta("roof_body") as Node3D).global_position
	if not _break(game, b, piece, at):
		return false
	hits += 1
	NetWorks.note(game, [NetWorks.Ev.ROOF_HIT, game.arena.buildings.find(b), origin, at])
	return true





static func net_hit(game, bi: int, origin: Vector3, at: Vector3) -> void :
	if game == null or game.arena == null or bi < 0 or bi >= game.arena.buildings.size():
		return
	var b = game.arena.buildings[bi]
	if b == null or b.fallen:
		return
	for n in _pieces(b):
		var body = n.get_meta("roof_body")
		if is_instance_valid(body) and (body as Node3D).global_position.distance_to(origin) < 0.05:
			if _break(game, b, n, at):
				net_hits += 1
			return




static func _find(game, collider, at: Vector3) -> Array:
	if collider == null or not is_instance_valid(collider):
		return []
	var p: = Vector2(at.x, at.z)
	for b in game.arena.buildings:
		if b == null or b.fallen or not b.rect.grow(3.0).has_point(p):
			continue
		for n in _pieces(b):
			if n.get_meta("roof_body") == collider:
				return [b, n]
	return []



static func _pieces(b) -> Array:
	var out: Array = []
	var lists: Array = [[b.roof], b.roof_sections, b.roof_gables, b.roof_parts]
	for list: Array in lists:
		for n in list:
			if n != null and is_instance_valid(n) and n.has_meta("roof_body")\
			and not out.has(n):
				out.append(n)
	return out



static func _break(game, b, piece, at: Vector3) -> bool:
	var i: int = game.arena.buildings.find(b)
	var fr: BuildingFrame = game.arena.frames[i] if i >= 0 and i < game.arena.frames.size() else null
	if fr != null and fr.state == BuildingFrame.State.FALLEN:
		return false
	var what: = ""
	if b.roof_gables.has(piece):


		piece = _nearest_section(b, at)
		if piece == null:
			return false
	if b.roof_sections.has(piece):
		game._drop_roof_section(b, piece)
		b.roof_sections.erase(piece)
		if b.roof == null or not is_instance_valid(b.roof):
			b.roof = null
			for n2 in b.roof_sections:
				if n2 != null and is_instance_valid(n2):
					b.roof = n2
					b.roof_parts.erase(n2)
					break
		what = "a pitch's bay"
	elif piece.has_meta("roof_section"):
		_drop_flat_bay(game, b, piece)
		what = "a flat roof's bay"
	elif piece.has_meta("roof_slab") and piece is MeshInstance3D\
	and (piece as MeshInstance3D).mesh is BoxMesh:
		var bay = _split_slab(game, b, fr, piece as MeshInstance3D, at)
		if bay == null:
			return false
		_drop_flat_bay(game, b, bay)
		what = "a small flat roof, torn into bays"
	else:
		return false
	if fr != null:
		game._poll_roof_gables(b, fr)
	if game._log:
		var left: = 0
		for n in _pieces(b):
			left += 1
		print("[mortarroof] %s came in at (%.1f, %.1f, %.1f) on the building at %.0f,%.0f; %d roof pieces left" % [
			what, at.x, at.y, at.z, b.centre.x, b.centre.z, left])
	return true



static func _nearest_section(b, at: Vector3):
	var best = null
	var bd: = INF
	for n in b.roof_sections:
		if n == null or not is_instance_valid(n):
			continue
		var foot: Rect2 = n.get_meta("roof_foot", Rect2())
		var d: = foot.get_center().distance_to(Vector2(at.x, at.z)) if foot.has_area()\
		else (n as Node3D).global_position.distance_to(at)
		if d < bd:
			bd = d
			best = n
	return best






static func _drop_flat_bay(game, b, bay: MeshInstance3D) -> void :
	if not bay.has_meta("roof_foot"):
		bay.set_meta("roof_foot", _body_foot(bay))
	if not bay.has_meta("roof_shade"):
		for sh in b.shadow_roofs:
			if is_instance_valid(sh) and sh.mesh == bay.mesh:
				bay.set_meta("roof_shade", sh)
				break
	var walls: = _wall_pieces(b)
	for w in walls:
		b.roof_parts.erase(w)
	var was_primary: bool = b.roof == bay
	game._drop_roof_section(b, bay)
	b.roof_parts.append_array(walls)
	if was_primary or b.roof == null or not is_instance_valid(b.roof):
		b.roof = null
		for n2 in b.roof_parts:
			if n2 != null and is_instance_valid(n2) and n2.has_meta("roof_section")\
			and n2.has_meta("roof_visible"):
				b.roof = n2
				b.roof_parts.erase(n2)
				break



static func _body_foot(n: Node3D) -> Rect2:
	var body = n.get_meta("roof_body") if n.has_meta("roof_body") else null
	if body != null and is_instance_valid(body):
		for c in (body as Node).get_children():
			if c is CollisionShape3D and (c as CollisionShape3D).shape is BoxShape3D:
				var sz: Vector3 = ((c as CollisionShape3D).shape as BoxShape3D).size
				var o: Vector3 = (body as Node3D).global_position
				return Rect2(o.x - sz.x * 0.5, o.z - sz.z * 0.5, sz.x, sz.z)
	return Game._foot(n)




static func _wall_pieces(b) -> Array:
	var out: Array = []
	for n in b.roof_parts:
		if n == null or not is_instance_valid(n) or not (n is VisualInstance3D)\
		or n.has_meta("roof_section") or n.has_meta("roof_body"):
			continue
		var f: = Game._foot(n as Node3D)
		if minf(f.size.x, f.size.y) > WALL_PIECE_W:
			continue
		var c: = f.get_center()
		for w: Rect2 in b.wings:
			if not w.grow(WALL_LINE).has_point(c):
				continue
			var edge: = minf(minf(absf(c.x - w.position.x), absf(c.x - w.end.x)), 
				minf(absf(c.y - w.position.y), absf(c.y - w.end.y)))
			if edge < WALL_LINE:
				out.append(n)
				break
	return out







static func _split_slab(game, b, fr: BuildingFrame, slab: MeshInstance3D, at: Vector3) -> MeshInstance3D:


	var size: = Arena.box_mesh_size(slab)
	var xf: = Transform3D(slab.global_transform.basis.orthonormalized(), slab.global_transform.origin)
	var c: = xf.origin
	var long_x: bool = size.x >= size.z
	var length: float = size.x if long_x else size.z
	var width: float = size.z if long_x else size.x
	var bays: = maxi(2, int(ceil(length / BuildingFrame.ROOF_BAY)))
	var bay_len: = length / float(bays)
	var salt: = hash(Vector3i(roundi(c.x * 10.0), roundi(c.y * 10.0), roundi(c.z * 10.0))) & 2147483647

	var twin: MeshInstance3D = null
	for sh in b.shadow_roofs:
		if is_instance_valid(sh) and Arena.is_box_mesh(sh)\
		and (Arena.box_mesh_size(sh) - size).length() < 0.01\
		and sh.global_position.distance_to(c) < 0.01:
			twin = sh
			break
	var primary: bool = b.roof == slab
	var made: Array = []
	var under: MeshInstance3D = null
	var best: = INF
	for bay in bays:
		var mesh: = BuildingGen._roof_bay_mesh(Vector2(size.x, size.z), size.y, long_x, 
			bay, bays, salt)
		var mi: = MeshInstance3D.new()
		mi.mesh = mesh
		mi.transform = xf
		mi.material_override = slab.material_override
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visible = slab.visible
		mi.set_meta("roof_section", true)
		mi.set_meta("roof_slab", true)
		mi.set_meta("roof_visible", true)
		game.arena.add_child(mi)
		var along: = - length * 0.5 + bay_len * (float(bay) + 0.5)
		var off: = Vector3(along, 0.0, 0.0) if long_x else Vector3(0.0, 0.0, along)
		var box: = Vector3(bay_len, size.y, width) if long_x else Vector3(width, size.y, bay_len)
		mi.set_meta("roof_body", game.arena.add_roof_body(
			Transform3D(Basis.IDENTITY, c + off), box))
		var mid: = c + off
		mi.set_meta("roof_foot", Rect2(mid.x - box.x * 0.5, mid.z - box.z * 0.5, box.x, box.z))
		var shade: = MeshInstance3D.new()
		shade.mesh = mesh
		shade.transform = xf
		shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		shade.set_meta("roof_section", true)
		shade.set_meta("roof_slab", true)
		game.arena.add_child(shade)
		mi.set_meta("roof_shade", shade)
		b.shadow_roofs.append(shade)
		b.parts.append(mi)
		b.parts.append(shade)



		if fr != null and not is_same(fr.props, b.parts):
			fr.props.append(mi)
			fr.props.append(shade)
		made.append(mi)
		var d: = Vector2(mid.x - at.x, mid.z - at.z).length()
		if d < best:
			best = d
			under = mi

	BuildingGen.free_roof_body(slab)
	for n in [slab, twin]:
		if n == null:
			continue
		b.roof_parts.erase(n)
		b.parts.erase(n)
		if fr != null and not is_same(fr.props, b.parts):
			fr.props.erase(n)
		if n is MeshInstance3D:
			b.shadow_roofs.erase(n as MeshInstance3D)
		(n as Node).queue_free()
	if primary:
		b.roof = made[0]
		for k in range(1, made.size()):
			b.roof_parts.append(made[k])
	else:
		b.roof_parts.append_array(made)
	return under
