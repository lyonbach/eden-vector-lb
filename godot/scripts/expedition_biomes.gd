class_name ExpeditionBiomes
extends RefCounted

# Persistent site IDs contain only integers/strings; art and collisions share this profile.
const SURFACE = ["obsidian","glacier","mycelium","dunes","leviathan","tidal"]
const CAVES = ["crystal","magma","ice","roots","archive","magnetic"]
const COLORS = [["210e23","c75551","ffb87a","e36d48"],["101e38","678caa","dbfcff","72e6eb"],["190e30","704b8d","f3c6ff","cf7be4"],["271530","b57b62","ffdfa1","ecbb6c"],["0e2039","427a9b","a2e9ff","69bce8"],["22162e","827096","f4c3dc","e7a5ca"]]
const CAVE_COLORS = [["100f28","3c355a","c7aeff","a48bff"],["240f1a","59333d","ffce88","fb774d"],["091c30","325b76","cefbff","74d8ed"],["0c201e","305647","d9f3b0","93ce83"],["161e30","455569","f0daa1","dab771"],["111831","374878","b5cfff","7e9eff"]]
const PREFIX = ["Aev","Ner","Vey","Thal","Ith","Kel","Ory","Syl","Esh","Zha"]
const SUFFIX = ["ara","eth","ion","ora","une","is","arae","yx","eia","oth"]

static func site_name(galaxy: int, stage: int) -> String:
	return PREFIX[posmod(galaxy,10)]+SUFFIX[posmod(galaxy/10,10)]+[" Prime"," Veil"," Reach"][posmod(stage/3,3)]

static func biome_index(event: Dictionary, galaxy: int) -> int:
	return posmod(int(event.get("biome",galaxy)), CAVES.size())

static func profile(event: Dictionary, galaxy: int=0) -> Dictionary:
	var cave = event.get("type","")=="cave"
	var seed = int(event.get("seed",17813))
	var index = biome_index(event, galaxy)
	var palette = CAVE_COLORS[index] if cave else COLORS[index]
	var challenge=clampf(float(event.get("challenge_progress",galaxy*10))/999.0,0,1) if int(event.get("challenge",0))>=1 else -1.0
	var shift = float(posmod(seed,17)-8)*.002
	var colors=[]
	for hex in palette:
		var color=Color(hex);colors.append(Color.from_hsv(fposmod(color.h+shift,1),color.s,color.v))
	return {"id":("cave" if cave else "surface")+":"+str(seed),"kind":CAVES[index] if cave else SURFACE[index],"index":index,"seed":seed,"phase":float(posmod(seed,103))*.061,"layout":posmod(seed/17,3),"speed":(126.0+posmod(seed,5)*6)*(1.10+challenge*.10 if challenge>=0 else 1.0),"challenge":challenge,"sky":colors[0],"rock":colors[1],"light":colors[2],"accent":colors[3],"cave":cave}

static func for_world(world) -> Dictionary:
	var event:Dictionary=world.run.exploration.activity
	var key=str(event.get("type",""))+":"+str(event.get("seed",0))+":"+str(event.get("biome",world.run.galaxy))
	if world.mission.get("environment_key","")!=key:
		world.mission.environment=profile(event,world.run.galaxy);world.mission.environment_key=key
	return world.mission.environment

static func floor_at(p: Dictionary, rect: Rect2, distance: float) -> float:
	var q=distance/maxf(1,rect.size.y)
	var w=sin(q*2.7+p.phase)*.5+.5
	var peak=pow(maxf(0,sin(q*4.8+p.phase)),6)
	var height=.055+w*.055
	match int(p.index):
		0:height+=peak*.18+absf(sin(q*9))*.025
		1:height+=pow(maxf(0,sin(q*3.6+p.phase)),3)*.15
		2:height+=peak*.115+pow(maxf(0,sin(q*5.8)),8)*.045
		3:height+=pow(w,2)*.18
		4:height+=pow(maxf(0,sin(q*2+p.phase)),4)*.20
		5:height+=peak*.09+sin(q*11)*.012
	if p.get("challenge",-1.0)>=0:height=minf(.43,height*(1.15+p.challenge*.35))
	return rect.end.y-rect.size.y*height

static func gap_at(p: Dictionary, rect: Rect2, distance: float) -> Vector2:
	var q=distance/maxf(1,rect.size.y)
	var center=rect.get_center().y+sin(q*2.0+p.phase)*rect.size.y*.11+sin(q*5.2+p.phase*.5)*rect.size.y*.025
	var chamber=sin(q*1.6+p.phase)*.5+.5
	var half=rect.size.y*(.295+chamber*(.085 if p.layout==1 else .045 if p.layout==2 else .025))
	if p.get("challenge",-1.0)>=0:half=maxf(minf(rect.size.y*.34,64),half*(.86-p.challenge*.15))
	center=clampf(center,rect.position.y+half+rect.size.y*.035,rect.end.y-half-rect.size.y*.035)
	var tooth=pow(maxf(0,sin(q*(4.5+p.layout)+p.phase)),8)*rect.size.y*.055
	if p.index==3:center+=sin(q*3.3)*rect.size.y*.035
	if p.index==4:tooth=pow(maxf(0,sin(q*3+p.phase)),12)*rect.size.y*.055
	return Vector2(center-half+tooth,center+half-tooth*.65)

static func reward(event: Dictionary, galaxy: int) -> String:
	match str(event.get("type","")):
		"surface":return "prism" if galaxy>=10 and (galaxy/10)%2==1 else "wingmate"
		"cave":return "repulsor" if galaxy>=20 and (galaxy/10)%2==0 else "lattice"
		"rescue":return "ion"
		_:return "broadside"

static func minimum_time(event: Dictionary) -> float:
	return float(event.get("min_duration",28.0))

static func target_count(event: Dictionary) -> int:
	return int(event.get("target",3))
