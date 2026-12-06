class_name ChatLog
extends RefCounted











static var kept: = 0
static var sent: = 0


static func line(from_id: int, who: String, team: int, text: String, local: = false, mode: = "") -> void :
	var side: = team & 15
	var team_only: = text.begins_with(ChatBox.TEAM_TAG)
	var shown: = text.trim_prefix(ChatBox.TEAM_TAG)
	if shown.begins_with(ChatBox.MARK_TAG):
		shown = "marked a spot at %s" % shown.trim_prefix(ChatBox.MARK_TAG)
	PlayLog.note("CHAT", "%s%s%s: %s" % ["(team) " if team_only else "", "" if local else "side %d  " % side, 
		who if who != "" else "game", shown])
	kept += 1
	if local or not Net.is_host() or not SentryReport.on:
		return
	SentryReport.chat_line(who, side, shown, {"channel": "team" if team_only else "all", "from": from_id, 
		"mode": mode})
	sent += 1
