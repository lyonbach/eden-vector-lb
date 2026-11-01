class_name BossPortrait
extends Control

var identity: int = 0
var accent: Color = Color("edb27f")
var art: Texture2D

func configure(spec: Dictionary) -> void:
	identity=clampi(int(spec.get("identity",0)),0,99)
	accent=spec.get("color",Color("edb27f"));art=BossRoster.portrait(identity);queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("07111d"))
	if art!=null:draw_texture_rect(art,Rect2(Vector2.ZERO,size),false)
	draw_rect(Rect2(Vector2.ONE,size-Vector2.ONE*2),Color(accent,.5),false,1)
