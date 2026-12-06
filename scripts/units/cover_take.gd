class_name CoverTake
extends RefCounted

































static var DIR: = _arg("--covertakedir=", "res://Assets/kubold_cover/")
static var EXT: = "res" if _arg("--covertakedir=", "") != "" else "fbx"




const ROOT_BONE: = "Root"


static func _arg(prefix: String, def: String) -> String:
	for a in UserArgs.args:
		if str(a).begins_with(prefix):
			return str(a).substr(prefix.length())
	return def

enum Cover{LOW, HIGH}








const ROLES: = {
	"hold": {"lo": ["CoverLo_Cover{S}"], "hi": ["CoverHi_Cover{S}"], "loop": true}, 
	"up": {"lo": ["CoverLo_Cover{S}2AimU"], "hi": ["CoverHi_Cover{S}2Aim{S}"]}, 
	"aim": {"lo": ["CoverLo_AimU"], "hi": ["CoverHi_Aim{S}"], "loop": true}, 
	"down": {"lo": ["CoverLo_AimU2Cover{S}"], "hi": ["CoverHi_Aim{S}2Cover{S}"]}, 
	"reload": {"lo": ["CoverLo_Reload{S}"], "hi": ["CoverHi_Reload{S}"]}, 
	"shift": {"lo": ["CoverLo_Cover{S}2Cover{O}"], "hi": ["CoverHi_Cover{S}2Cover{O}"]}, 
	"fire": {"lo": ["CoverLo_Aim{S}_Burst_Add"], "hi": ["CoverHi_Aim{S}_Burst_Add"]}, 
	"in": {"lo": ["CoverLo_Idle2Cover{S}"], "hi": ["CoverHi_Idle2Cover{S}"]}, 
	"out": {"lo": ["CoverLo_Cover{S}2Idle"], "hi": ["CoverHi_Cover{S}2Idle"]}, 
	"side_up": {"lo": ["CoverLo_Cover{S}2Aim{S}"], "hi": []}, 
	"side_aim": {"lo": ["CoverLo_Aim{S}"], "hi": [], "loop": true}, 
	"side_down": {"lo": ["CoverLo_Aim{S}2Cover{S}"], "hi": []}, 

	"walk_start": {"lo": ["CoverLo_Walk{S}Start"], "hi": ["CoverHi_Walk{S}Start"]}, 
	"walk": {"lo": ["CoverLo_Walk{S}"], "hi": ["CoverHi_Walk{S}"], "loop": true}, 
	"walk_stop": {"lo": ["CoverLo_Walk{S}Stop_LU"], "hi": ["CoverHi_Walk{S}Stop_LU"]}, 
	"walk_stop2": {"lo": ["CoverLo_Walk{S}Stop_RU"], "hi": ["CoverHi_Walk{S}Stop_RU"]}, 
}
const SIDES: = ["L", "R"]



const ORDER_ROLES: Array[String] = ["hold", "up", "aim", "down", "reload", "shift", 
	"fire", "in", "out", "side_up", "side_aim", "side_down", 
	"walk_start", "walk", "walk_stop", "walk_stop2"]


const KEEP_REF: = "walking_gun"


const NEED: = ["hold", "up", "aim", "down"]



static var enabled: = not UserArgs.args.has("--nocovertake")

static var _takes: = {}
static var _order: Array[String] = []
static var _found: = {}
static var _built: = false
static var _summary: = "no cover takes"


static var _left: = {}


static var _left_ref: = Vector3.INF

const LEFT_ON: = Vector2(0.05, 0.13)




static func key_for(high: bool, role: String, side: float) -> String:
	return "%s_%s_%s" % ["hi" if high else "lo", role, "r" if side >= 0.0 else "l"]




static func takes() -> Dictionary:
	if _built:
		return _takes
	_built = true
	_order.clear()
	for role in ORDER_ROLES:
		for cv in ["lo", "hi"]:
			for s in ["l", "r"]:
				_order.append("%s_%s_%s" % [cv, role, s])
	if not enabled:
		_summary = "cover takes off (--nocovertake)"
		return _takes
	var files: = _files()
	if files.is_empty():
		_summary = "no cover takes in " + DIR
		return _takes


	var made: = {}
	var walk_scale: = _walk_scale(files)
	for cv in ["lo", "hi"]:
		for s in SIDES:
			for role in ORDER_ROLES:
				var row: Dictionary = ROLES[role]
				var hit: = _match(files, row.get(cv, []), s)
				if hit.is_empty():
					continue
				var key: = "%s_%s_%s" % [cv, role, s.to_lower()]
				var once: = "%s#%s" % hit
				if made.has(once):
					_takes[key] = made[once]
					_found[key] = str(hit[1])
					continue
				var c: = FluidTake.prepare(key, hit[0], Vector2.ZERO, {
					"loop": bool(row.get("loop", false)), "root": FluidTake.Root.KEEP, 
					"take": hit[1], "root_bone": ROOT_BONE, 
					"pos_scale": walk_scale if str(hit[0]).contains("Additionals") else 1.0})
				if c == null:
					continue
				c.baked = StringName("kc_" + key)
				c.baked_len = c.length
				_takes[key] = c
				made[once] = c
				_found[key] = str(hit[1])
	_anchor("lo")
	_anchor("hi")
	_fit_low()
	_fit_high("l")
	_fit_high("r")
	_apply_places()
	_walks()
	_measure_left()
	_summary = "%d cover takes (%s)" % [_takes.size(), "ready" if ready() else "not enough to deal"]
	return _takes





















const SPLICES: = [
	["aim", 0.0, "down", 0.0], ["aim", 0.0, "up", 1.0], ["up", 0.0, "hold", 0.0], 
	["hold", 0.0, "reload", 0.0], ["hold", 0.0, "shift", 0.0], ["hold", 0.0, "out", 0.0], 
	["hold", 0.0, "in", 1.0], ["hold", 0.0, "side_up", 0.0], 
	["side_up", 1.0, "side_aim", 0.0], ["side_aim", 0.0, "side_down", 0.0], 


	["hold", 0.0, "walk_start", 0.0], ["walk_start", 1.0, "walk", 0.0], 
	["hold", 0.0, "walk_stop", 1.0], ["hold", 0.0, "walk_stop2", 1.0], 
]





static var LOW_IN: = 0.0



const LOW_TOP: = 1.1
const LOW_GAP: = 0.03



const FLESH: = [0.11, 0.15, 0.05, 0.05, 0.07, 0.07, 0.07, 0.07]
const FLESH_HIPS: = 0.14


static var _place: = {}




static func _hips_at(c: FluidTake, p: float) -> Array:
	var rig: = FluidTake.Rig.shared()
	var tracks: = rig.tracks_of(c.anim)
	var g: = rig.pose(c.anim, tracks, c._src_time(p))
	var hb: Transform3D = g[rig.bones["Hips"]]
	return [Vector2(hb.origin.x, hb.origin.z), FluidTake.twist_y(hb.basis)]


static func _rot(v: Vector2, a: float) -> Vector2:

	return Vector2(v.x * cos(a) + v.y * sin(a), - v.x * sin(a) + v.y * cos(a))


static func _anchor(cv: String) -> void :
	for s in ["l", "r"]:
		var root: FluidTake = _takes.get("%s_aim_%s" % [cv, s], null)
		if root == null:
			continue
		var place: = {}
		if not _place.has(root.key):
			var dir: = sight_dir(root, 0.5)
			var turn: = - atan2(dir.x, dir.z) if dir != Vector3.ZERO else - root.twist0
			var h0: Array = _hips_at(root, 0.0)
			var off: Vector2 = - _rot(h0[0], turn)
			_place[root.key] = [turn, off]
		place["aim"] = _place[root.key]
		var grew: = true
		while grew:
			grew = false
			for sp in SPLICES:
				var xr: String = sp[0]
				var yr: String = sp[2]
				var x: FluidTake = _takes.get("%s_%s_%s" % [cv, xr, s], null)
				var y: FluidTake = _takes.get("%s_%s_%s" % [cv, yr, s], null)
				if x == null or y == null or not place.has(xr) or place.has(yr):
					continue
				if _place.has(y.key):
					place[yr] = _place[y.key]
					grew = true
					continue
				var ax: Array = place[xr]
				var hx: Array = _hips_at(x, float(sp[1]))
				var hy: Array = _hips_at(y, float(sp[3]))
				var phi: = float(hx[1]) - float(hy[1])
				var turn: float = float(ax[0]) + phi
				var off: Vector2 = _rot(hx[0] - _rot(hy[0], phi), float(ax[0])) + ax[1]
				place[yr] = [turn, off]
				_place[y.key] = [turn, off]
				grew = true





static func _fit_low() -> void :
	var s: = Soldier.MODEL_SCALE
	var face: = CoverSystem.STANDOFF / s
	var nearest: = - INF
	var who: = ""
	for key in _place:
		if not str(key).begins_with("lo_") or not FIT_ROLES.has(str(key).get_slice("_", 1)):
			continue
		var c: = _take_of(key)
		if c == null:
			continue
		var pl: Array = _place[key]
		for k in FluidTake.SAMPLES:
			var p: = float(k) / float(FluidTake.SAMPLES - 1)
			var h: Array = _hips_at(c, p)
			var at: Vector2 = _rot(h[0], float(pl[0])) + (pl[1] as Vector2)
			var head: = float(pl[0]) + float(h[1])
			var f: = c.feature_at(p)
			var hips_y: = c.hips_at(p)
			if hips_y * s < LOW_TOP:
				nearest = maxf(nearest, at.y + FLESH_HIPS / s)
			for j in mini(FLESH.size(), f.size() - 1):
				var v: Vector3 = f[j]
				if (hips_y + v.y) * s >= LOW_TOP:
					continue
				var flat: = _rot(Vector2(v.x, v.z), head)
				var z: = at.y + flat.y + float(FLESH[j]) / s
				if z > nearest:
					nearest = z
					who = "%s %s at %.2f" % [key, FluidTake.FEATURE_BONES[j], p]
	if nearest == - INF:
		return
	var shift: = face - LOW_GAP / s - nearest
	LOW_IN = shift * s
	_fit_who = who
	for key in _place:
		if str(key).begins_with("lo_"):
			var pl: Array = _place[key]
			_place[key] = [pl[0], (pl[1] as Vector2) + Vector2(0.0, shift)]


static var _fit_who: = ""















const HIGH_GAP: = 0.02


static var _wall: = {}
const WALL_BONES: = ["Hips", "Chest", "UpperChest", "Head", "LeftUpperArm", 
	"RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftHand", "RightHand", 
	"LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot"]

const WALL_FLESH: = [0.14, 0.15, 0.15, 0.11, 0.07, 0.07, 0.05, 0.05, 0.05, 0.05, 
	0.07, 0.07, 0.07, 0.07]
const HIGH_IN: = ["hold", "reload"]
const HIGH_OUT: = ["up", "aim", "down"]




static func _joints_at(c: FluidTake, p: float, pl: Array) -> Array:
	var out: = []
	var rig: = FluidTake.Rig.shared()
	var tracks: = rig.tracks_of(c.anim)
	var g: = rig.pose(c.anim, tracks, c._src_time(p))
	var s: = Soldier.MODEL_SCALE
	for j in WALL_BONES.size():
		var b: = int(rig.bones.get(WALL_BONES[j], -1))
		if b < 0:
			continue
		var o: Vector3 = (g[b] as Transform3D).origin
		var at: Vector2 = _rot(Vector2(o.x, o.z), float(pl[0])) + (pl[1] as Vector2)
		out.append([Vector3(at.x, o.y, at.y), float(WALL_FLESH[j]) / s])
	return out


static func _fit_high(side: String) -> void :
	var gap: = HIGH_GAP / Soldier.MODEL_SCALE
	var dir: = -1.0 if side == "r" else 1.0

	var seen: = []
	for role in HIGH_IN + HIGH_OUT:
		var c: FluidTake = _takes.get("hi_%s_%s" % [role, side], null)
		if c == null or not _place.has(c.key):
			continue
		for k in FluidTake.SAMPLES:
			var p: = float(k) / float(FluidTake.SAMPLES - 1)
			var js: = _joints_at(c, p, _place[c.key])
			if role == "aim":
				js.append_array(_rifle_at(c, p, _place[c.key]))
			seen.append([role, p, js])

	var face: = - INF
	for row in seen:
		if HIGH_IN.has(row[0]):
			for jr in row[2]:
				face = maxf(face, (jr[0] as Vector3).z + float(jr[1]))
	if face == - INF:
		return
	face += gap
	var corner: = INF * dir
	var who: = ""
	for _pass in 2:


		corner = INF * dir
		for row in seen:
			if row[0] != "aim":
				continue
			for jr in row[2]:
				var q: Vector3 = jr[0]
				var r: = float(jr[1])
				if q.z + r <= face:
					continue
				var x: = q.x + r if dir < 0.0 else q.x - r
				if (dir < 0.0 and x > corner) or (dir > 0.0 and x < corner):
					corner = x
					who = "%s at %.2f" % [row[0], row[1]]
		if absf(corner) == INF:
			return
		corner += - dir * gap



		for row in seen:
			for jr in row[2]:
				var q: Vector3 = jr[0]
				var r: = float(jr[1])
				var inside: = q.x + r > corner if dir < 0.0 else q.x - r < corner
				if inside and q.z + r + gap > face:
					face = q.z + r + gap
	_wall[side] = {"face": face, "corner": corner, "dir": dir, "who": who}





static func _rifle_at(c: FluidTake, p: float, pl: Array) -> Array:
	var out: = []
	var rig: = FluidTake.Rig.shared()
	var tracks: = rig.tracks_of(c.anim)
	var g: = rig.pose(c.anim, tracks, c._src_time(p))
	var lh: = int(rig.bones.get("LeftHand", -1))
	if lh < 0:
		return out
	var o: Vector3 = (g[lh] as Transform3D).origin
	var d: = sight_dir(c, p)
	var s: = Soldier.MODEL_SCALE
	for k in 3:
		var q: = o + d * (RIFLE_REACH * float(k) / 2.0) / s
		var at: Vector2 = _rot(Vector2(q.x, q.z), float(pl[0])) + (pl[1] as Vector2)
		out.append([Vector3(at.x, q.y, at.y), 0.03 / s])
	return out




const RIFLE_REACH: = 0.45









const IN_TRAVEL: = 0.3




static func in_from(c: FluidTake) -> float:
	if c == null:
		return 0.0
	if _in_from.has(c.key):
		return _in_from[c.key]
	var end: Array = _hips_at(c, 1.0)
	var lim: = IN_TRAVEL / Soldier.MODEL_SCALE
	var p: = 1.0
	for k in range(FluidTake.SAMPLES - 1, -1, -1):
		var q: = float(k) / float(FluidTake.SAMPLES - 1)
		var h: Array = _hips_at(c, q)
		if (h[0] as Vector2).distance_to(end[0]) > lim:
			break
		p = q
	TickCrew.keep(_in_from, c.key, p)
	return p


static var _in_from: = {}





const FIT_ROLES: = ["hold", "up", "aim", "down", "reload", "shift"]


static func _take_of(key: String) -> FluidTake:
	for k in _takes:
		if (_takes[k] as FluidTake).key == key:
			return _takes[k]
	return null




static func _apply_places() -> void :
	for key in _place:
		var c: FluidTake = null
		for k in _takes:
			if (_takes[k] as FluidTake).key == key:
				c = _takes[k]
				break
		if c == null:
			continue
		var pl: Array = _place[key]
		c.turn = float(pl[0])
		var st: Vector2 = - _rot(pl[1], - float(pl[0]))
		c.root_at = Vector3(st.x, 0.0, st.y) / maxf(c.motion_scale, 0.0001)












const WALK_ROLES: = ["walk_start", "walk", "walk_stop", "walk_stop2"]

static var _walk_axis: = {}


static var _along: = {}

static var _stop_from: = {}
static var _stop_d: = {}


static func _walks() -> void :
	for cv in ["lo", "hi"]:
		for s in ["l", "r"]:
			var loop: FluidTake = _takes.get("%s_walk_%s" % [cv, s], null)
			var hold: FluidTake = _takes.get("%s_hold_%s" % [cv, s], null)
			if loop == null or hold == null or not _place.has(loop.key) or not _place.has(hold.key):
				continue
			var lp: Array = _place[loop.key]
			var net: Vector2 = _rot((_hips_at(loop, 1.0)[0] as Vector2) - (_hips_at(loop, 0.0)[0] as Vector2), 
				float(lp[0]))
			if net.length() < 0.05:
				continue
			var axis: = net.normalized()
			_walk_axis["%s_%s" % [cv, s]] = axis
			var hp: Array = _place[hold.key]
			var pin: float = (_rot(_hips_at(hold, 0.0)[0], float(hp[0])) + (hp[1] as Vector2)).dot(axis)
			for role in WALK_ROLES:
				var c: FluidTake = _takes.get("%s_%s_%s" % [cv, role, s], null)
				if c == null or not _place.has(c.key):
					continue
				var pl: Array = _place[c.key]
				var curve: = PackedFloat32Array()
				curve.resize(FluidTake.SAMPLES)
				var a0: = 0.0
				for k in FluidTake.SAMPLES:
					var p: = float(k) / float(FluidTake.SAMPLES - 1)
					var at: Vector2 = _rot(_hips_at(c, p)[0], float(pl[0])) + (pl[1] as Vector2)
					var a: = at.dot(axis)
					if k == 0:
						a0 = a
					curve[k] = a - a0
				_along[c.key] = curve
				c.root_mode = FluidTake.Root.ALONG
				c.along_axis = Vector3(axis.x, 0.0, axis.y)
				c.along_pin = pin
			for role in ["walk_stop", "walk_stop2"]:
				var st: FluidTake = _takes.get("%s_%s_%s" % [cv, role, s], null)
				if st != null:
					var f: = st.feature_at(0.0)
					var at: = loop.best_phase(f)
					_stop_from[st.key] = at
					_stop_d[st.key] = loop.distance_at(f, at)



static func walk_ready(high: bool) -> bool:
	takes()
	for s in ["l", "r"]:
		if not _walk_axis.has("%s_%s" % ["hi" if high else "lo", s]):
			return false
		for role in WALK_ROLES:
			var c: FluidTake = _takes.get("%s_%s_%s" % ["hi" if high else "lo", role, s], null)
			if c == null or not _along.has(c.key):
				return false
	return true



static func walk_axis(high: bool, side: float) -> Vector2:
	takes()
	return _walk_axis.get("%s_%s" % ["hi" if high else "lo", "r" if side >= 0.0 else "l"], Vector2.ZERO)




static func along_at(c: FluidTake, p: float) -> float:
	if c == null:
		return 0.0
	var curve: PackedFloat32Array = _along.get(c.key, PackedFloat32Array())
	if curve.is_empty():
		return 0.0
	return FluidTake._read(curve, p) * Soldier.MODEL_SCALE



static func along_speed(c: FluidTake, p: float) -> float:
	if c == null or c.length <= 0.0:
		return 0.0
	var e: = 1.0 / float(FluidTake.SAMPLES - 1)
	var p0: = clampf(p - e, 0.0, 1.0)
	var p1: = clampf(p + e, 0.0, 1.0)
	if p1 <= p0:
		return 0.0
	return (along_at(c, p1) - along_at(c, p0)) / ((p1 - p0) * c.length)



static func stop_from(c: FluidTake) -> float:
	if c == null:
		return -1.0
	return float(_stop_from.get(c.key, -1.0))






static func _measure_left() -> void :
	var ref_take: FluidTake = _takes.get("lo_aim_r", _takes.get("hi_aim_r", null))
	if ref_take == null:
		return
	var ref: = _hands(ref_take)
	if ref.is_empty():
		return
	_left_ref = ref[ref.size() / 2]
	var seen: = {}
	for key in _takes:
		var c: FluidTake = _takes[key]
		if seen.has(c.key):
			continue
		seen[c.key] = true
		var rel: = _hands(c)
		var on: = PackedFloat32Array()
		on.resize(rel.size())
		for k in rel.size():
			on[k] = 1.0 - smoothstep(LEFT_ON.x, LEFT_ON.y, rel[k].distance_to(_left_ref))
		_left[c.key] = on



static func _hands(c: FluidTake) -> PackedVector3Array:
	var out: = PackedVector3Array()
	var rig: = FluidTake.Rig.shared()
	if rig == null or c.anim == null:
		return out
	var lh: = int(rig.bones.get("LeftHand", -1))
	var rh: = int(rig.bones.get("RightHand", -1))
	if lh < 0 or rh < 0:
		return out
	var tracks: = rig.tracks_of(c.anim)
	out.resize(FluidTake.SAMPLES)
	for k in FluidTake.SAMPLES:
		var p: = float(k) / float(FluidTake.SAMPLES - 1)
		var g: = rig.pose(c.anim, tracks, c._src_time(p))
		var r: Transform3D = g[rh]
		out[k] = r.basis.orthonormalized().inverse() * ((g[lh] as Transform3D).origin - r.origin)
	return out





static func left_on(c: FluidTake, p: float) -> float:
	if c == null or c.key.contains("_fire_"):
		return 1.0
	var on: PackedFloat32Array = _left.get(c.key, PackedFloat32Array())
	var n: = on.size()
	if n == 0:
		return 1.0
	if c.loop:
		p = fposmod(p, 1.0)
	var x: = clampf(p, 0.0, 1.0) * float(n - 1)
	var i: = int(x)
	if i >= n - 1:
		return on[n - 1]
	return lerpf(on[i], on[i + 1], x - float(i))







static func _walk_scale(files: Dictionary) -> float:
	var hold: Array = files.get(_norm("CoverHi_CoverR"), [])
	var start: Array = files.get(_norm("CoverHi_WalkRStart"), [])
	if hold.is_empty() or start.is_empty():
		return 1.0
	var a: = FluidTake.prepare("ws_hold", hold[0], Vector2.ZERO, {"loop": false, 
		"root": FluidTake.Root.KEEP, "take": hold[1], "root_bone": ROOT_BONE})
	var b: = FluidTake.prepare("ws_start", start[0], Vector2.ZERO, {"loop": false, 
		"root": FluidTake.Root.KEEP, "take": start[1], "root_bone": ROOT_BONE})
	if a == null or b == null or b.hips_at(0.0) < 0.05:
		return 1.0
	_walk_scale_seen = a.hips_at(0.0) / b.hips_at(0.0)
	return _walk_scale_seen


static var _walk_scale_seen: = 1.0


static func _peak_speed(c: FluidTake) -> float:
	var top: = 0.0
	for k in FluidTake.SAMPLES:
		top = maxf(top, absf(along_speed(c, float(k) / float(FluidTake.SAMPLES - 1))))
	return top


static func summary() -> String:
	takes()
	return _summary


static func take(key: String) -> FluidTake:
	return takes().get(key, null)



static func high_ready() -> bool:
	var t: = takes()
	for role in NEED:
		for s in ["l", "r"]:
			if not t.has("hi_%s_%s" % [role, s]):
				return false
	return true


static var _high: = {}






static func high_frame(s: String) -> Dictionary:
	takes()
	if _high.has(s):
		return _high[s]
	var out: = {}
	var hold: FluidTake = _takes.get("hi_hold_" + s, null)
	var aim: FluidTake = _takes.get("hi_aim_" + s, null)
	if hold != null and aim != null and _place.has(hold.key) and _place.has(aim.key):
		for pair in [["hold", hold], ["aim", aim]]:
			var c: FluidTake = pair[1]
			var pl: Array = _place[c.key]
			var h: Array = _hips_at(c, 0.0)
			out[pair[0]] = _rot(h[0], float(pl[0])) + (pl[1] as Vector2)
			out[pair[0] + "_yaw"] = float(pl[0]) + float(h[1])
		if _wall.has(s):
			out["corner"] = Vector2(float(_wall[s]["corner"]), float(_wall[s]["face"]))
			out["dir"] = float(_wall[s]["dir"])

		var rig: = FluidTake.Rig.shared()
		var hd: = int(rig.bones.get("Head", -1))
		if hd >= 0:
			var g: = rig.pose(aim.anim, rig.tracks_of(aim.anim), aim._src_time(0.0))
			var o: Vector3 = (g[hd] as Transform3D).origin
			var pl: Array = _place[aim.key]
			out["aim_head"] = _rot(Vector2(o.x, o.z), float(pl[0])) + (pl[1] as Vector2)
	TickCrew.keep(_high, s, out)
	return out



static func ready() -> bool:
	var t: = takes()
	for role in NEED:
		for s in ["l", "r"]:
			if not t.has("lo_%s_%s" % [role, s]):
				return false
	return true



static func _files() -> Dictionary:
	var out: = {}
	_scan(DIR, out, 0)



	if EXT == "fbx" and ResourceLoader.exists(WALKS):
		var lib: = load(WALKS) as AnimationLibrary
		if lib != null:
			for nm in lib.get_animation_list():
				out[_norm(String(nm))] = [WALKS, String(nm)]
	return out


const WALKS: = "res://Assets/kubold_cover/kubold_walks.res"


static func _scan(dir: String, out: Dictionary, depth: int) -> void :
	if depth > 3:
		return





	var files: = PackedStringArray()
	var dirs: = PackedStringArray()
	if dir.begins_with("res://"):
		for f in ResourceLoader.list_directory(dir):
			if f.ends_with("/"):
				dirs.append(f.trim_suffix("/"))
			else:
				files.append(f)
		files.sort()
		dirs.sort()
	else:
		var d: = DirAccess.open(dir)
		if d == null:
			return
		files = d.get_files()
		dirs = d.get_directories()
	for f in files:
		if f.get_extension().to_lower() != EXT:
			continue
		var path: = dir.path_join(f)
		var lib: = load(path) as AnimationLibrary
		if lib == null:
			continue
		var names: = lib.get_animation_list()
		if names.size() == 1:

			out[_norm(f.get_basename())] = [path, String(names[0])]
		else:
			for n in names:
				out[_norm(String(n))] = [path, String(n)]
	for sub in dirs:
		_scan(dir.path_join(sub), out, depth + 1)


static func _norm(s: String) -> String:
	var o: = ""
	for ch in s.to_lower():
		if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9"):
			o += ch
	return o



static func _match(files: Dictionary, names: Array, side: String) -> Array:
	var other: = "L" if side == "R" else "R"
	for n in names:
		var k: = _norm(str(n).replace("{S}", side).replace("{O}", other))
		if files.has(k):
			return files[k]

	for n in names:
		var k: = _norm(str(n).replace("{S}", side).replace("{O}", other))
		for f in files:
			if str(f).ends_with(k) and not str(f).ends_with("2" + k):
				return files[f]
	return []





static func sight_dir(c: FluidTake, p: float) -> Vector3:
	var rig: = FluidTake.Rig.shared()
	if rig == null or c.anim == null:
		return Vector3.ZERO
	var tracks: = rig.tracks_of(c.anim)
	var g: = rig.pose(c.anim, tracks, c.from + clampf(p, 0.0, 1.0) * c.length)
	var lh: = int(rig.bones.get("LeftHand", -1))
	var hd: = int(rig.bones.get("Head", -1))
	if lh < 0 or hd < 0:
		return Vector3.ZERO
	var d: Vector3 = (g[lh] as Transform3D).origin - (g[hd] as Transform3D).origin
	d.y = 0.0
	return d.normalized() if d.length_squared() > 0.0001 else Vector3.ZERO





static func aim_dir(c: FluidTake, p: float) -> Vector3:
	var rig: = FluidTake.Rig.shared()
	if rig == null or c.anim == null:
		return Vector3.ZERO
	var tracks: = rig.tracks_of(c.anim)
	var g: = rig.pose(c.anim, tracks, c.from + clampf(p, 0.0, 1.0) * c.length)
	var lh: = int(rig.bones.get("LeftHand", -1))
	var rh: = int(rig.bones.get("RightHand", -1))
	if lh < 0 or rh < 0:
		return Vector3.ZERO
	var d: Vector3 = (g[lh] as Transform3D).origin - (g[rh] as Transform3D).origin
	d.y = 0.0
	return d.normalized() if d.length_squared() > 0.0001 else Vector3.ZERO




static func extend(lib: AnimationLibrary) -> void :
	var t: = takes()
	if t.is_empty():
		return
	if not lib.has_animation(KEEP_REF):
		push_error("cover take: the library has no '%s' to read its bones off" % KEEP_REF)
		return
	var keep: = {}
	var ref: Animation = lib.get_animation(KEEP_REF)
	for tr in ref.get_track_count():
		keep[str(ref.track_get_path(tr)).get_slice(":", 1)] = true
	for key in _order:
		var c: FluidTake = t.get(key, null)
		if c == null or lib.has_animation(c.baked):
			continue
		var a: Animation = null
		if key.contains("_fire_"):

			var base: FluidTake = t.get(key.replace("_fire_", "_aim_"), null)
			if base == null or not lib.has_animation(base.baked):
				continue
			a = _bake_fire(c, lib.get_animation(base.baked))
		else:
			a = c.bake(c.baked, keep)
		if a != null:
			lib.add_animation(c.baked, a)











static func _bake_fire(fire: FluidTake, base: Animation) -> Animation:
	var rig: = FluidTake.Rig.shared()
	if rig == null or fire.anim == null:
		return null
	var tracks: = rig.tracks_of(fire.anim)
	var a: = Animation.new()
	a.length = fire.length
	a.loop_mode = Animation.LOOP_NONE
	a.step = 1.0 / FluidTake.SAMPLE_FPS
	var steps: = maxi(2, int(ceil(fire.length * FluidTake.SAMPLE_FPS)) + 1)
	var t0: = fire._src_time(0.0)
	var hips_q0: = Quaternion.IDENTITY
	var hips_rt: int = tracks.rot.get("Hips", -1)
	if hips_rt >= 0:
		hips_q0 = fire.anim.rotation_track_interpolate(hips_rt, t0).normalized()
	for tr in base.get_track_count():
		var path: = base.track_get_path(tr)
		var bone: = str(path).get_slice(":", 1)
		var ty: = base.track_get_type(tr)
		var nt: = a.add_track(ty)
		a.track_set_path(nt, path)
		if ty == Animation.TYPE_ROTATION_3D:
			var q_base: = base.rotation_track_interpolate(tr, 0.0).normalized()
			var src: int = tracks.rot.get(bone, -1)
			var q_ref: = Quaternion.IDENTITY
			if src >= 0:
				q_ref = fire.anim.rotation_track_interpolate(src, t0).normalized()
			for k in steps:
				var u: = float(k) / float(steps - 1)
				var q: = q_base
				if src >= 0:
					var q_t: = fire.anim.rotation_track_interpolate(src, fire._src_time(u)).normalized()
					q = q_base * (q_ref.inverse() * q_t)
				a.rotation_track_insert_key(nt, fire.length * u, q.normalized())
		elif ty == Animation.TYPE_POSITION_3D:
			var p_base: = base.position_track_interpolate(tr, 0.0)
			var q_hips: = base.rotation_track_interpolate(
				base.find_track(path, Animation.TYPE_ROTATION_3D), 0.0).normalized()\
				if base.find_track(path, Animation.TYPE_ROTATION_3D) >= 0 else Quaternion.IDENTITY
			var src: int = tracks.pos.get(bone, -1)
			var v0: = Vector3.ZERO
			if src >= 0:
				v0 = fire.anim.position_track_interpolate(src, t0)
			for k in steps:
				var u: = float(k) / float(steps - 1)
				var v: = p_base
				if src >= 0:
					var d: = fire.anim.position_track_interpolate(src, fire._src_time(u)) - v0
					v = p_base + q_hips * (hips_q0.inverse() * d)
				a.position_track_insert_key(nt, fire.length * u, v)
	return a









const RIFLE_BAKE: = "res://Assets/kubold_cover/kubold_rifle.res"
static var _rifle: = {}
static var _rifle_fps: = 30.0
static var _rifle_read: = false


const RIFLE_STRIDE: = 11


static func _rifle_track(c: FluidTake) -> PackedFloat32Array:
	if c == null:
		return PackedFloat32Array()
	if not _rifle_read:
		_rifle_read = true
		if DIR == "res://Assets/kubold_cover/" and ResourceLoader.exists(RIFLE_BAKE):
			var r: = load(RIFLE_BAKE)
			if r != null and r.has_meta("takes") and int(r.get_meta("stride", 8)) == RIFLE_STRIDE:
				_rifle = r.get_meta("takes")
				_rifle_fps = float(r.get_meta("fps", 30.0))
	return _rifle.get(str(_found.get(c.key, "")), PackedFloat32Array())



static func has_rifle(c: FluidTake) -> bool:
	return c != null and not _rifle_track(c).is_empty()





static func rifle_at(c: FluidTake, p: float) -> Transform3D:
	if c.key.contains("_fire_"):
		var aim: FluidTake = _takes.get(c.key.replace("_fire_", "_aim_"), null)
		if has_rifle(aim):
			return _rifle_sample(aim, 0.0, 0) * _rifle_sample(c, 0.0, 0).affine_inverse()\
			* _rifle_sample(c, p, 0)
	return _rifle_sample(c, p, 0)




static func left_src(c: FluidTake, p: float) -> float:
	if c == null:
		return -1.0
	if c.key.contains("_fire_"):
		return 1.0
	var d: = _rifle_track(c)
	if d.is_empty():
		return -1.0
	var n: = d.size() / RIFLE_STRIDE
	var f: = c._src_time(p) * _rifle_fps
	var i: = clampi(int(floor(f)), 0, n - 1)
	var j: = mini(i + 1, n - 1)
	return lerpf(d[i * RIFLE_STRIDE + 7], d[j * RIFLE_STRIDE + 7], clampf(f - float(i), 0.0, 1.0))




static func left_hand_at(c: FluidTake, p: float) -> Vector3:
	if c.key.contains("_fire_"):
		var aim: FluidTake = _takes.get(c.key.replace("_fire_", "_aim_"), null)
		if has_rifle(aim):
			return left_hand_at(aim, 0.0)
	var d: = _rifle_track(c)
	if d.is_empty():
		return Vector3.ZERO
	var n: = d.size() / RIFLE_STRIDE
	var f: = c._src_time(p) * _rifle_fps
	var i: = clampi(int(floor(f)), 0, n - 1)
	var j: = mini(i + 1, n - 1)
	var u: = clampf(f - float(i), 0.0, 1.0)
	var a: = Vector3(d[i * RIFLE_STRIDE + 8], d[i * RIFLE_STRIDE + 9], d[i * RIFLE_STRIDE + 10])
	var b: = Vector3(d[j * RIFLE_STRIDE + 8], d[j * RIFLE_STRIDE + 9], d[j * RIFLE_STRIDE + 10])
	return a.lerp(b, u)


static func _rifle_sample(c: FluidTake, p: float, _unused: int) -> Transform3D:
	var d: = _rifle_track(c)
	if d.is_empty():
		return Transform3D.IDENTITY
	var n: = d.size() / RIFLE_STRIDE
	var f: = c._src_time(p) * _rifle_fps
	var i: = clampi(int(floor(f)), 0, n - 1)
	var j: = mini(i + 1, n - 1)
	var u: = clampf(f - float(i), 0.0, 1.0)
	var o: = i * RIFLE_STRIDE
	var e: = j * RIFLE_STRIDE
	var qa: = Quaternion(d[o], d[o + 1], d[o + 2], d[o + 3])
	var qb: = Quaternion(d[e], d[e + 1], d[e + 2], d[e + 3])
	var pa: = Vector3(d[o + 4], d[o + 5], d[o + 6])
	var pb: = Vector3(d[e + 4], d[e + 5], d[e + 6])
	return Transform3D(Basis(qa.slerp(qb, u)), pa.lerp(pb, u))



static func clip_index(c: FluidTake) -> int:
	if c == null:
		return 0
	takes()
	var i: = _order.find(c.key)
	return i + 1 if i >= 0 else 0


static func clip_at(i: int) -> FluidTake:
	takes()
	if i <= 0 or i > _order.size():
		return null
	return take(_order[i - 1])



static func describe() -> String:
	var out: = []
	takes()
	for key in _order:
		var c: FluidTake = _takes.get(key, null)
		if c == null:
			continue
		out.append("%-14s %-34s %5.2f s  travel %.2f m  turn %+6.1f deg  hips %.2f->%.2f  head %.2f->%.2f%s"
			%[key, str(_found.get(key, "")), c.length, c.travel_m, rad_to_deg(c.yaw_total), 
				c.hips_at(0.0), c.hips_at(1.0), c.head_at(0.0), c.head_at(1.0), 
				"  loop" if c.loop else ""])
	for key in _place:
		var pl: Array = _place[key]
		out.append("placed %-14s turn %+7.1f deg  at (%+.2f, %+.2f) m" % [key, 
			rad_to_deg(float(pl[0])), (pl[1] as Vector2).x, (pl[1] as Vector2).y])
	if _fit_who != "":
		out.append("LOW drawn %.2f m in toward the wall; nearest to it: %s" % [LOW_IN, _fit_who])
	out.append("the walks' places scaled by %.3f to the cover file's" % _walk_scale_seen)
	for key in _order:
		var c: FluidTake = _takes.get(key, null)
		if c == null or not _along.has(c.key) or not str(key).contains("_walk"):
			continue
		var top: = 0.0
		for k in FluidTake.SAMPLES:
			top = maxf(top, c.head_at(float(k) / float(FluidTake.SAMPLES - 1)))
		var line: = "walk %-18s along %+.2f m in %.2f s (%.2f m/s, at most %.2f); head at most %.2f m drawn" % [key, 
			along_at(c, 1.0), c.length, along_at(c, 1.0) / maxf(c.length, 0.01), 
			_peak_speed(c), top * Soldier.MODEL_SCALE]
		if _stop_from.has(c.key):
			line += "; opens on the walk at %.2f (%.4f m2)" % [_stop_from[c.key], _stop_d[c.key]]
		out.append(line)
	for k in _walk_axis:
		var a: Vector2 = _walk_axis[k]
		out.append("walks %s: along the wall at %+.1f deg in the cover's frame" % [k, rad_to_deg(atan2(a.x, a.y))])
	for k in ["lo_aim_r", "hi_aim_l", "hi_aim_r"]:
		var c: FluidTake = _takes.get(k, null)
		if c != null:
			var a: = sight_dir(c, 0.5)
			var b: = aim_dir(c, 0.5)
			out.append("%s: sight %+.1f deg, the line between his hands %+.1f deg (its own frame)"
				%[k, rad_to_deg(atan2(a.x, a.z)), rad_to_deg(atan2(b.x, b.z))])
	for sd in _wall:
		var wl: Dictionary = _wall[sd]
		var hf: = high_frame(sd)
		var s: = Soldier.MODEL_SCALE
		out.append("HIGH %s: face at z %+.2f, corner at x %+.2f (drawn m, set by his %s); cover loop's pelvis %.2f off the face, %.2f behind the corner; aim's %.2f off, %.2f past it"
			%[sd, float(wl.face) * s, float(wl.corner) * s, str(wl.get("who", "")), 
				(float(wl.face) - (hf["hold"] as Vector2).y) * s, 
				( - float(wl.dir) * ((hf["hold"] as Vector2).x - float(wl.corner))) * s, 
				(float(wl.face) - (hf["aim"] as Vector2).y) * s, 
				(float(wl.dir) * ((hf["aim"] as Vector2).x - float(wl.corner))) * s])
	return "\n".join(out)
