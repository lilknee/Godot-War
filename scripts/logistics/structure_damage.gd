class_name StructureDamage
extends RefCounted































































static var site_aim_low: bool = not UserArgs.args.has("--oldsiteaim")













class Target:
	extends RefCounted
	var host: Node3D = null


	var asker: = -1

	func _init(h: Node3D) -> void :
		host = h

	func standing() -> bool:
		if host == null or not is_instance_valid(host) or float(host.hp) <= 0.0:
			return false





		if asker >= 0 and host is Fob and host.being_taken_by(asker):
			return false
		return true

	func team() -> int:
		return int(host.team) if standing() else -1

	func centre() -> Vector3:


		if host is Facility:
			return (host as Facility).target_centre()
		return host.global_position


	func half_extent() -> Vector2:
		if host is Facility:
			var h: Vector3 = host.hull_size()
			return Vector2(h.x, h.z) * 0.5
		return Vector2.ONE * (Fob.PAD * 0.5)




	func aim_point(from: Vector3) -> Vector3:
		var mid: = centre()

		if StructureDamage.site_aim_low and host != null and is_instance_valid(host) and host.get("built") == false:
			return Vector3(mid.x, 0.0, mid.z)
		var e: = half_extent() - Vector2(0.3, 0.3)
		return Vector3(clampf(from.x, mid.x - e.x, mid.x + e.x), 1.1, 
			clampf(from.z, mid.z - e.y, mid.z + e.y))




	func footprint_has(p: Vector3, grow: float) -> bool:
		var mid: = centre()
		var e: = half_extent() + Vector2(grow, grow)
		return absf(p.x - mid.x) <= e.x and absf(p.z - mid.z) <= e.y



	func chip(amount: float) -> void :
		if standing():
			host.take_blast(amount)




static func target_at(game: Node, at: Vector3, not_team: int, pad: = 1.0) -> Target:
	var net = game.get("supply") if game != null else null
	if net == null or at == Vector3.INF:
		return null
	var hosts: Array = []
	hosts.append_array(net.fobs)
	hosts.append_array(net.facilities)
	for h in hosts:
		if not is_instance_valid(h) or int(h.team) == not_team or float(h.hp) <= 0.0:
			continue
		if not (h as Node3D).is_visible_in_tree():
			continue
		var t: = Target.new(h)
		var e: = t.half_extent() + Vector2(pad, pad)
		var c: Vector3 = t.centre()
		if absf(at.x - c.x) <= e.x and absf(at.z - c.z) <= e.y:
			return t
	return null




static func nearest(game: Node, from: Vector3, not_team: int, reach: float, 
		bunkers: = false) -> Target:
	var net = game.get("supply") if game != null else null
	var best: Target = null
	var best_d: = reach



	if bunkers and game != null and game.get("bunkers") != null:
		for bk in game.bunkers:

			if not is_instance_valid(bk) or int(bk.team) == not_team or int(bk.team) < 0\
			or not bk.built or bk.fallen:
				continue
			var tb: Target = bk.target()
			var ab: = tb.aim_point(from)
			var db: = Vector2(from.x - ab.x, from.z - ab.z).length()
			if db < best_d:
				best_d = db
				best = tb
	if net == null:
		return best
	var hosts: Array = []
	hosts.append_array(net.fobs)
	hosts.append_array(net.facilities)
	for h in hosts:
		if not is_instance_valid(h) or int(h.team) == not_team or float(h.hp) <= 0.0:
			continue

		if h is Fob and (h as Fob).being_taken_by(not_team):
			continue
		var t: = Target.new(h)
		t.asker = not_team
		var a: = t.aim_point(from)
		var d: = Vector2(from.x - a.x, from.z - a.z).length()
		if d < best_d:
			best_d = d
			best = t
	return best








const SHED_CHUNKS: = 26
const SHED_SPAN: = 0.3
const SHED_UP: = 2.6
const SHED_OUT: = 2.4




const SMOKE_EVERY: = Vector2(1.9, 0.42)






static func footprint(node: Node3D) -> Rect2:
	var box: = AABB()
	var first: = true
	for c in node.get_children():
		var mi: = c as VisualInstance3D
		if mi == null:
			continue

		var a: AABB = mi.transform * mi.get_aabb()
		if first:
			box = a
			first = false
		else:
			box = box.merge(a)
	if first:
		return Rect2()
	var at: Vector3 = node.global_position
	return Rect2(at.x + box.position.x, at.z + box.position.z, 
		maxf(box.size.x, 0.6), maxf(box.size.z, 0.6))








static func shed_at(i: int, n: int, crumble_at: float) -> float:
	if n <= 0:
		return 0.0
	return crumble_at * (1.0 - float(i + 1) / float(n + 1))










static var debris_paint_off: bool = not UserArgs.args.has("--oldshedpaint")

static var debris_paint_skipped: = 0

const NOT_DEBRIS: = ["TeamPaint", "Canvas", "Insignia", "Beacon", "Entrance lights", "Screen", "Hazard"]


static func _debris_mat(mi: MeshInstance3D) -> Material:
	for i in mi.mesh.get_surface_count():
		var own: Material = mi.mesh.surface_get_material(i)
		var nm: = String(own.resource_name) if own != null else ""
		var skip: = false
		for pre: String in NOT_DEBRIS:
			if nm.begins_with(pre):
				skip = true
				break
		if skip:
			debris_paint_skipped += 1
			continue
		if own != null:
			return own
	return null









static func shed(game: Node, node: Node3D, rng: RandomNumberGenerator) -> void :
	if node == null or not is_instance_valid(node):
		return
	var foot: = footprint(node)
	var mat: Material = null
	for c in node.get_children():
		var mi: = c as MeshInstance3D
		if mi != null and mi.mesh != null and mi.mesh.get_surface_count() > 0:
			mat = _debris_mat(mi) if debris_paint_off else mi.mesh.surface_get_material(0)
			if mat != null:
				break


	if mat == null:
		mat = StructureMat.mat("sandbag")
	var fx: CollapseFX = game.get("collapse_fx") if game != null else null
	if fx != null and mat != null and foot.size.x > 0.0:
		fx.burst(foot, node.global_position.y + 0.9, SHED_CHUNKS, SHED_SPAN, 
			mat, rng, SHED_UP, SHED_OUT, 0.0)
	if game != null:
		var mid: = Vector3(foot.get_center().x, 0.4, foot.get_center().y)



		game.spawn_dust(mid, Vector3.UP, 9, 2.1, 2.4)
		game.on_sound(null, mid, Game.Sfx.IMPACT, false)






	var parent: = node.get_parent()
	if parent != null:
		parent.remove_child(node)
	node.queue_free()
