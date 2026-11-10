class_name SceneryCourse
extends RefCounted

static func sample(galaxy: int, stage: int, route: int, fraction: float) -> Dictionary:
	var progress = clampf((stage+(route+clampf(fraction,0,1))/4.0)/10.0,0,1)
	var hue = fposmod(0.50+galaxy*0.6180339887,1.0)
	return {"progress":progress,"image":[0,1,3,2,3,2][galaxy%6],"second":[3,2,1,3,0,1][galaxy%6],
		"tint":Color.from_hsv(hue,0.13 if galaxy==0 else 0.27,1.0),"arena":smoothstep(0.82,0.96,progress),
		"kind":galaxy%6,"zoom":1.18+progress*0.20,"pan":Vector2(0.11-progress*0.22,sin(galaxy*.7)*.025),
		"planet":Vector2(1.02-progress*.57,.25+(galaxy%3)*.10),"ruin":Vector2(1.4-progress*1.05,.91-(galaxy%2)*.2)}

static func landmark_scale(progress: float) -> Dictionary:
	var planet_width=.77+clampf(progress,0,1)*.22
	return {"planet_width":planet_width,"ruin_width":planet_width*.28,"ruin_depth":0,"planet_depth":1}
