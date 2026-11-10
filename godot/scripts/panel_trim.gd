class_name PanelTrim
extends Control
var accent=Color("79edcb")
func _ready():mouse_filter=Control.MOUSE_FILTER_IGNORE
func _draw():
 for i in 6:draw_rect(Rect2(2,2+i*5,maxf(1,size.x-4),5),Color(accent,.045*(1-i/6.0)))
 draw_line(Vector2(12,1),Vector2(minf(size.x-12,96),1),Color(accent,.7),2,true)
 draw_line(Vector2(1,12),Vector2(1,minf(size.y-12,48)),Color(accent,.3),1,true)
 var x=size.x-18
 draw_colored_polygon(PackedVector2Array([Vector2(x,1),Vector2(x+10,1),Vector2(x+10,11)]),Color(accent,.35))
