class_name LateSeat
extends RefCounted













static var on: bool = not UserArgs.args.has("--oldlateseat")





static func player_on(team: int, force: int, side_forces: Array, host_team: int, host_force: int, 
		host_name: String, clients: Dictionary, id: int) -> String:
	if team < 0 or team >= side_forces.size():
		return ""
	var n: = maxi(1, int(side_forces[team]))
	var want: = mini(maxi(force, 0), n - 1)
	if host_team == team and mini(maxi(host_force, 0), n - 1) == want:
		return host_name if host_name != "" else "the host"
	for c in clients:
		if c == id:
			continue
		var d: Dictionary = clients[c]
		if not d.has("team") or int(d.get("team", -1)) != team:
			continue
		if mini(maxi(int(d.get("force", 0)), 0), n - 1) == want:
			return String(d.get("name", "a player"))
	return ""




static func check(net, id: int) -> bool:
	if not on or net == null or not net.clients.has(id) or net.side_forces.is_empty():
		return false
	var lob = NetLobby.i
	if lob != null and is_instance_valid(lob) and (lob.royale() or lob.hunt() or lob.sandbox()):
		return false
	var d: Dictionary = net.clients[id]
	var team: = int(d.get("team", -1))
	if team < 0:
		return false
	var host_name: = String(net.get("my_name")) if net.get("my_name") != null else ""
	var who: = player_on(team, int(d.get("force", 0)), net.side_forces, int(net.my_team), int(net.my_force), 
		host_name, net.clients, id)
	if who == "":
		return false
	var name: = String(d.get("name", "a player"))
	d.team = -1
	d.force = 0
	print("[net] peer %d (%s) took a seat on side %d whose army %s already plays: he watches" % [id, name, team, who])
	net.call("_say", "%s joined to watch: %s already plays that seat" % [name, who])
	return true
