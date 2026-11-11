class_name SceneryCourse
extends RefCounted

static func sample(galaxy: int, stage: int, route: int, fraction: float) -> Dictionary:
	var progress = clampf((stage+(route+clampf(fraction,0,1))/4.0)/10.0,0,1)
	var hue = fposmod(0.50+galaxy*0.6180339887,1.0)
	var image: int = [0,1,3,2,3,2][galaxy%6]
	var dyson = CosmicRegions.dyson(galaxy)
	if dyson: image = 3
	return {"progress":progress,"image":image,"landmark":"dyson" if dyson else "wreck" if image == 0 else "planet",
		"tint":Color.from_hsv(hue,0.13 if galaxy==0 else 0.27,1.0),
		"kind":galaxy%6,"zoom":1.18+progress*0.20+smoothstep(.85,.98,progress)*.045,"pan":Vector2(0.11-progress*0.22,sin(galaxy*.7)*.025),
		"planet":Vector2(1.02-progress*.57,.25+(galaxy%3)*.10)}
