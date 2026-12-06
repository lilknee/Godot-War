class_name CampaignMindProposal
extends RefCounted


static var _cut_ca6916_1: bool = false
var fac: = ""
var what: = ""
var key: = ""
var label: = ""
var score: = 0.0
var bar: = 1.0
var keep: = false
var urgency: = 0.0
var parts: = {}
var dice: = {}
var cands: Array = []
var units: = PackedInt32Array()
var areas: = PackedInt32Array()
var pin_s: = 0.0
var slot: = &""
var cost: = {}
var ev: = PackedInt32Array()
var blind: = false
var at: = Vector2.INF
var acts: Array = []
var initiative: = false
var why: = ""
var say: = ""
func act(verb: String, args: Dictionary) -> CampaignMindProposal:
	if not _cut_ca6916_1:
		_cut_ca6916_1 = true
		print("[demo-cut] res://scripts/ai/campaign_mind_proposal.gd:act")
	var _cut: CampaignMindProposal
	return _cut
