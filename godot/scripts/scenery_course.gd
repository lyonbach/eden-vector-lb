class_name SceneryCourse
extends RefCounted

static func sample(galaxy: int, stage: int, route: int, fraction: float) -> Dictionary:
	var progress = clampf((stage+(route+clampf(fraction,0,1))/4.0)/10.0,0,1)
	var hue = fposmod(0.50+galaxy*0.6180339887,1.0)
	var image: int = [0,1,3,2,3,2][galaxy%6]
	var dyson = CosmicRegions.dyson(galaxy)
	if dyson: image = 3
	return {"progress":progress,"image":image,"landmark":"dyson" if dyson else "wreck" if image == 0 else "baked",
		"tint":Color.from_hsv(fposmod(hue + progress * .14, 1.0), lerpf(.20, .36, progress), 1.0),
		"kind":galaxy%6,"zoom":1.24+progress*0.29+smoothstep(.85,.98,progress)*.045,"pan":Vector2(0.11-progress*0.22,lerpf(-.020,.020,progress)+sin(galaxy*.7)*.005)}
