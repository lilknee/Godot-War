class_name RadarOrder
extends RefCounted





static var on: bool = not UserArgs.args.has("--noradarorder")



static func take(r: RtsRadar, event: InputEvent, game) -> bool:
	if not on or not (event is InputEventMouseButton) or game == null or game.get("command") == null:
		return false
	var mb: = event as InputEventMouseButton
	if mb.button_index != MOUSE_BUTTON_RIGHT or not mb.pressed or not r._on_glass(mb.position):
		return false
	var c = game.command
	if c == null or c.build_mode or (c.selected_men.is_empty() and c.selected_vehicles.is_empty()):
		return false
	var w: Vector2 = r._map_to_world(mb.position)
	var at: = Vector3(w.x, 0.0, w.y)
	if Terraces.on:
		at.y = Terraces.y_at(at)
	c.order_held_to(at)
	r.accept_event()
	return true
