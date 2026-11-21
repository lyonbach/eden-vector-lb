class_name ExpeditionCreatures
extends RefCounted

static var art_cache: Dictionary = {}

static func clear_cache() -> void:
	art_cache.clear()

static func habitat_art(cave: bool, biome: String) -> Texture2D:
	var key = ("cave_" if cave else "surface_") + biome
	if not art_cache.has(key):
		var path = "res://assets/enemies/biomes/" + key + "_v2.webp"
		if not ResourceLoader.exists(path): return null
		if art_cache.size() >= 4: art_cache.erase(art_cache.keys()[0])
		art_cache[key] = load(path)
	return art_cache[key]

static func draw(a,e: Dictionary) -> void:
	var profile: Dictionary = ExpeditionBiomes.for_world(a.world)
	var cave = bool(e.get("species_cave", profile.cave))
	var biome = str(e.get("species_habitat", profile.kind))
	var art = habitat_art(cave, biome)
	if art != null:
		var breath = 1.0 + sin(e.age * 2.8 + e.phase) * .018
		a.draw_set_transform(e.p, sin(e.age * 1.7 + e.phase) * .055, Vector2(breath, 2.0 - breath))
		var ambient: Color = e.get("species_light", profile.light)
		var tint = Color.WHITE.lerp(ambient, .07).lerp(Color("ffe4ba"), clampf(float(e.hit) * 3, 0, .45))
		a.draw_texture_rect(art, Rect2(-50, -37.5, 100, 75), false, tint)
		a.draw_set_transform(Vector2.ZERO)
		return
	var variant=posmod(int(e.get("species_seed",0)),3)
	a.draw_set_transform(e.p,sin(e.age*2)*.12,Vector2(1+variant*.09,1-variant*.045))
	var c:Color=e.species_color
	var shell=c.darkened(.65).lerp(Color("f8e7d5"),clampf(float(e.hit)*3,0,.65))
	var pulse=sin(e.age*5+e.phase)
	match int(e.species):
		0: # Armoured ember beetle, four angular claws.
			for side in [-1,1]:
				for n in 2:a.poly([Vector2(-12+n*18,side*9),Vector2(-30+n*20,side*(29+pulse*2)),Vector2(15+n*8,side*16)],shell,c,1)
			a.poly([Vector2(-30,0),Vector2(-7,-17),Vector2(23,-10),Vector2(33,0),Vector2(23,10),Vector2(-7,17)],shell,c,1.5)
		1: # Ice ray, broad wings and translucent membranes.
			a.poly([Vector2(31,0),Vector2(-20,-36-pulse*5),Vector2(-6,-8),Vector2(-32,0),Vector2(-6,8),Vector2(-20,36+pulse*5)],shell,c,1.5)
			a.draw_line(Vector2(-30,0),Vector2(-48,pulse*8),c,2,true)
		2: # Spore jelly with animated trailing tentacles.
			a.draw_arc(Vector2(3,0),23,-PI*.65,PI*.65,28,c,3,true)
			for n in 5:
				var points=PackedVector2Array()
				for i in 8:points.append(Vector2(5-i*7,(n-2)*7+sin(i*.7+e.age*5+n)*5))
				a.draw_polyline(points,Color(c,.7),2,true)
		3: # Sand burrower: segmented carapace and mandibles.
			for n in 4:
				var r=15-n*2.5;var at=Vector2(17-n*15,sin(e.age*5+n)*5)
				a.draw_circle(at,r,shell);a.draw_arc(at,r,-2,2,20,c,1.5,true)
			a.poly([Vector2(25,-8),Vector2(37,-18),Vector2(32,-2)],c)
		4: # Levitation sentinel: rotating bony rings and floating core.
			for n in 3:a.draw_arc(Vector2.ZERO,20+n*8,e.age+n,e.age+n+PI*1.4,24,Color(c,.8-n*.2),2,true)
			a.poly([Vector2(-20,0),Vector2(0,-20),Vector2(20,0),Vector2(0,20)],shell,c,2)
		5: # Tidal eel: long body, fins and light nodes.
			var points=PackedVector2Array()
			for i in 12:points.append(Vector2(28-i*7,sin(e.age*5+i*.6)*8))
			a.draw_polyline(points,shell,13,true);a.draw_polyline(points,c,2,true)
			for i in [1,4,7]:a.poly([points[i],points[i]+Vector2(-8,-18),points[i]+Vector2(-15,0)],shell,c,1)
	a.glow(Vector2(15,0),16,c,.25);a.draw_circle(Vector2(15,-3),3,Color("e8fcff"))
	a.draw_set_transform(Vector2.ZERO)
