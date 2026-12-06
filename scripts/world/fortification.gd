class_name Fortification
extends Node3D























































const BUILD_TIME: = 34.0


const FULL_CREW: = 6









const WALL_ARMOUR: = 1.75








const OUT: = 0.34
const BAG_H: = 1.12


const OVERRUN: = 0.42

var game: Node = null
var team: = 0
var building = null


var progress: = 0.0
var _piles: Array[Sandbags] = []
var _flag: Node3D = null

var _armoured: Array = []
var _done: = false


func setup(g: Node, b, owner_team: int) -> void :
	game = g
	building = b
	team = owner_team
	if Net.role != Net.Role.OFF or ReplayRec.solo:
		NetWorks.born(g, self)
	_build_piles()
	_build_flag()








func garrison() -> int:
	if game == null or building == null or building.fallen:
		return 0
	var n: = 0
	for s in game.soldiers:
		if s.team != team or s.dead or s.downed:
			continue
		if building.contains(s.global_position):
			n += 1
	return n


func advance(delta: float) -> void :
	if _done or building == null or building.fallen:
		return
	var crew: = garrison()
	if crew <= 0:
		return
	apply_progress(clampf(progress
		+ delta / BUILD_TIME * (float(mini(crew, FULL_CREW)) / float(FULL_CREW)), 
		0.0, 1.0))





func apply_progress(to: float) -> void :
	if _done:
		return
	progress = to




	var raised: Array = []
	for p in _piles:
		if is_instance_valid(p):
			var had: = p.boxes.size()
			p.set_progress(progress, false)
			if had == 0 and not p.boxes.is_empty():
				raised.append(p)
	if not raised.is_empty():
		_announce(_extent(raised))
	if _flag != null and is_instance_valid(_flag):




		_flag.visible = progress > 0.8
	if progress >= 1.0:
		_done = true
		_armour_walls()
		if Net.tells():
			NetWorks.note(game, [NetWorks.Ev.FORT_DONE, self])













func remove(tell: = true) -> void :
	if NetWorks.outer(game):
		NetWorks.root(game, remove.bind(tell), [NetWorks.Ev.FORT_OFF, self, tell])
		return
	_unarmour_walls()


	var ext: Array = _extent(_piles) if tell else []
	for p in _piles:
		if is_instance_valid(p):
			p.remove(false)
	_piles.clear()
	if tell:
		_announce(ext)
	if is_inside_tree():
		get_parent().remove_child(self)
	queue_free()






func _extent(piles: Array) -> Array:
	var patch: = Rect2()
	var ids: = PackedInt32Array()
	for p in piles:
		if not is_instance_valid(p):
			continue
		var f: Rect2 = p.footprint()
		if f.size.x > 0.0:
			patch = f if patch.size.x <= 0.0 else patch.merge(f)
		ids.append_array(p.touched_ids())
	return [patch, ids]













func _announce(ext: Array) -> void :
	if ext.is_empty() or game == null:
		return
	var patch: Rect2 = ext[0]
	var ids: PackedInt32Array = ext[1]
	var seats: = _held(ids)
	Sandbags.announce(game, patch, ids)
	_reseat(seats)




func _held(ids: PackedInt32Array) -> Array:
	var out: Array = []
	if ids.is_empty() or game == null or not ("soldiers" in game):
		return out
	var touched: = {}
	for id in ids:
		touched[id] = true
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead:
			continue
		var br = s.get("brain")
		if br == null or not is_instance_valid(br) or br.cp == null:
			continue
		if touched.has(br.cp.source_box):
			out.append([br, br.cp.position, br.cp.normal])
	return out





const RESEAT: = 0.45

func _reseat(seats: Array) -> void :
	if seats.is_empty() or game == null or game.get("cover") == null:
		return
	for e in seats:
		var br = e[0]
		if br == null or not is_instance_valid(br) or br.body == null:
			continue

		if br.cp != null:
			continue
		var was: Vector3 = e[1]
		var facing: Vector3 = e[2]
		var best: CoverPoint = null
		var best_d: = RESEAT
		for p: CoverPoint in game.cover.near(was, RESEAT):
			if p.reserved_by != null and p.reserved_by != br.body:
				continue
			if p.normal.dot(facing) < 0.9:
				continue
			var d: = was.distance_to(p.position)
			if d < best_d:
				best_d = d
				best = p


		if best != null:
			br.cp = best
			best.reserved_by = br.body




func _build_piles() -> void :
	if building == null:
		return
	for o in building.windows:
		if not o.exterior:
			continue







		var n: Vector3 = o.normal
		var along: = Vector3( - n.z, 0.0, n.x)
		var half: float = BuildingGen.WINDOW_W * 0.5 + OVERRUN
		var base: Vector3 = o.pos + n * OUT
		base.y = 0.0
		var pile: = Sandbags.run(game, base - along * half, base + along * half, 
			BAG_H)
		pile.progress = 0.0




		pile.raise(self, team)
		_piles.append(pile)


func _build_flag() -> void :
	if building == null or building.windows.is_empty():
		return



	var o = building.doors[0] if not building.doors.is_empty()\
	else building.windows[0]
	var holder: = Node3D.new()
	holder.name = "Colours"
	add_child(holder)
	_flag = holder
	holder.visible = false

	var pole: = MeshInstance3D.new()
	var cyl: = CylinderMesh.new()
	cyl.top_radius = 0.035
	cyl.bottom_radius = 0.045
	cyl.height = 2.3
	cyl.radial_segments = 6
	pole.mesh = cyl
	pole.material_override = StructureMat.mat("plank")



	var at: Vector3 = o.pos + o.normal * 0.55 + Vector3(0.0, o.wall_h - 0.35, 0.0)
	var lean: = Basis(Vector3( - o.normal.z, 0.0, o.normal.x), deg_to_rad(-34.0))
	pole.transform = Transform3D(lean, at)
	holder.add_child(pole)

	var cloth: = MeshInstance3D.new()
	cloth.name = "Flag"
	cloth.mesh = ShapedMesh.flag_cloth()
	cloth.material_override = StructureMat.flag(team, _accent())
	cloth.transform = Transform3D(lean.scaled(Vector3(1.35, 0.85, 1.0)), 
		at + lean * Vector3(0.05, 0.55, 0.0))






	cloth.custom_aabb = AABB(Vector3(-0.2, -0.2, -0.7), Vector3(1.6, 1.6, 1.4))
	holder.add_child(cloth)


func _accent() -> Color:
	if game != null and game.get("TEAM_ACCENT") != null:
		var a = game.TEAM_ACCENT
		if a is Array and team < a.size():
			return a[team]
	return Color(0.35, 0.62, 0.95)











func _armour_walls() -> void :
	if game == null or game.get("arena") == null or building == null:
		return
	for b in game.arena.boxes:
		if b.get("dead", false) or float(b.get("armour", 1.0)) > 1.0:
			continue
		var c: Vector3 = b.center
		if not building.contains(Vector3(c.x, 0.0, c.z), 0.4):
			continue




		if not bool(b.get("dress", true)):
			continue
		b["armour"] = WALL_ARMOUR
		_armoured.append(b)


func _unarmour_walls() -> void :
	for b in _armoured:
		if b != null and typeof(b) == TYPE_DICTIONARY:
			b["armour"] = 1.0
	_armoured.clear()
