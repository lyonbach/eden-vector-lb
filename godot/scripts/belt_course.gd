class_name BeltCourse
extends RefCounted

static func profile(state,rect:Rect2) -> Dictionary:
	var p=clampf(state.galaxy/98.0,0,1)
	var minimum=minf(145,rect.size.y*.56)
	var start=maxf(minimum,minf(225,rect.size.y*.48))
	var gap=maxf(minimum,start*(1-p*.34))
	var tempo=.95 if state.difficulty_id=="explorer" else 1.06 if state.difficulty_id=="veteran" else 1.0
	return {"gap":gap,"interval":1.4-p*.48,"speed_min":(285+p*130)*tempo,
		"speed_max":(380+p*170)*tempo,"count":6+int(p>=.35)+int(p>=.75),
		"shift":minf(gap*.32,minf(rect.size.y*(.06+p*.05),state.maneuver_speed()*(1.4-p*.48)*.30))}
