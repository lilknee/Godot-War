class_name GunLay
extends RefCounted













































const SPEC: = {
	Vehicle.Kind.LEOPARD: {

		&"lo": deg_to_rad(-9.0), &"hi": deg_to_rad(20.0), 

		&"rate": deg_to_rad(14.0), 

		&"run": 0.34, 

		&"kick": 0.1, 

		&"jump": deg_to_rad(1.2), 

		&"stab": 0.9, 

		&"droop": deg_to_rad(-7.0), 
	}, 
	Vehicle.Kind.T90: {

		&"lo": deg_to_rad(-6.0), &"hi": deg_to_rad(14.0), 

		&"rate": deg_to_rad(12.0), 

		&"run": 0.3, 
		&"kick": 0.1, 

		&"jump": deg_to_rad(1.4), 
		&"stab": 0.9, 

		&"droop": deg_to_rad(-6.0), 

		&"follow": [&"ShtoraL", &"ShtoraR"], 
	}, 


	Vehicle.Kind.T72: {

		&"lo": deg_to_rad(-6.0), &"hi": deg_to_rad(14.0), 
		&"rate": deg_to_rad(12.0), 

		&"run": 0.3, 
		&"kick": 0.1, 
		&"jump": deg_to_rad(1.4), 
		&"stab": 0.9, 
		&"droop": deg_to_rad(-6.0), 


		&"follow": [&"Searchlight"], 
	}, 
}
static var on: = not UserArgs.args.has("--nogunlay")

var vehicle: Vehicle
var gun: Node3D
var muzzle: Marker3D
var spec: Dictionary
var rest: = Vector3.ZERO


var runner: Node3D
var runner_rest: = Vector3.ZERO


var followers: Array[Node3D] = []


var elev: = 0.0
var dead: = false




static func make(v: Vehicle, turret: Node3D) -> GunLay:
	if not on or turret == null or not SPEC.has(v.kind):
		return null
	var g: = turret.get_node_or_null("Gun") as Node3D
	if g == null:
		return null
	var gl: = GunLay.new()
	gl.vehicle = v
	gl.gun = g
	gl.spec = SPEC[v.kind]
	gl.rest = g.position
	var b: = g.get_node_or_null("Barrel") as Node3D
	gl.runner = b if b != null else g
	gl.runner_rest = gl.runner.position
	gl.muzzle = gl.runner.get_node_or_null("Muzzle") as Marker3D
	if gl.muzzle == null:
		gl.muzzle = g.get_node_or_null("Muzzle") as Marker3D
	for nm in gl.spec.get(&"follow", []):
		var f: = turret.get_node_or_null(NodePath(String(nm))) as Node3D
		if f != null:
			gl.followers.append(f)
	return gl




func lay(delta: float, aim: Vector3) -> void :
	var want: = 0.0
	if aim != Vector3.INF and gun.is_inside_tree():
		var to: = aim - gun.global_position
		var flat: = Vector2(to.x, to.z).length()
		if flat > 1.0:
			var t: = to.length() / Shell.SPEED
			want = atan2(to.y + 0.5 * Shell.GRAVITY * t * t, flat)
	want = clampf(want, float(spec[&"lo"]), float(spec[&"hi"]))
	elev = move_toward(elev, want, float(spec[&"rate"]) * delta)




func pose() -> void :
	if dead:
		return
	var v: = vehicle


	var nod: = 0.0
	if v._ride_body != null and not v._rs.is_empty():
		nod = v._ride_x.y * cos(v._turret_yaw) - v._ride_x.z * sin(v._turret_yaw)
	var r: = v._recoil
	var laid: = clampf(elev - nod * float(spec[&"stab"]), float(spec[&"lo"]), float(spec[&"hi"]))
	gun.rotation.x = laid + float(spec[&"jump"]) * r * r


	var run: = float(spec[&"run"]) * r * r * (3.0 - 2.0 * r)
	if runner == gun:
		gun.position = rest + gun.basis.z * run
	else:

		runner.position = runner_rest + Vector3(0.0, 0.0, run)
	for f in followers:
		f.rotation.x = laid



func kick() -> float:
	return float(spec[&"kick"])



func bore() -> Vector3:
	return - gun.global_transform.basis.z





func droop() -> void :
	dead = true
	var k: = fposmod(vehicle._turret_yaw * 7.31, 1.0)
	gun.rotation.x = lerpf(float(spec[&"droop"]), deg_to_rad(-2.0), k)
	gun.position = rest
	runner.position = runner_rest
	for f in followers:
		f.rotation.x = gun.rotation.x
