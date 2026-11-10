class_name BiomeCard
extends Control
var event:Dictionary={}
var galaxy=0
func _ready():mouse_filter=Control.MOUSE_FILTER_IGNORE
func _draw():
	var p=ExpeditionBiomes.profile(event,galaxy)
	draw_rect(Rect2(Vector2.ZERO,size),p.sky)
	for layer in 3:
		var points=PackedVector2Array([Vector2(0,size.y)])
		for i in 32:
			var x=size.x*i/31
			points.append(Vector2(x,size.y*(.4+layer*.18)+sin(i*.4+p.phase+layer)*size.y*.13))
		points.append(Vector2(size.x,size.y));draw_colored_polygon(points,p.rock.darkened(.5-layer*.15))
	if p.cave:
		for i in 10:
			var x=(i+.5)*size.x/10
			draw_colored_polygon(PackedVector2Array([Vector2(x-12,0),Vector2(x+12,0),Vector2(x+5,20+sin(i+p.phase)*9)]),p.rock)
	else:
		draw_circle(Vector2(size.x*.8,size.y*.25),size.y*.12,p.light)
		if p.index in [0,3]:draw_circle(Vector2(size.x*.7,size.y*.2),size.y*.065,p.accent)
	draw_line(Vector2(0,size.y),size,p.accent,2,true)
	for i in 5:draw_line(Vector2(size.x*(i+1)/6,0),Vector2(size.x*(i+1)/6,size.y),Color(p.light,.05),1,true)
