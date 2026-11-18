class_name DysonArt
extends RefCounted

const SPHERE=preload("res://assets/backgrounds/parallax/dyson-sphere-v1.png")

static func background(a,size:Vector2,g:int,progress:float) -> void:
 var at=size*Vector2(.83-progress*.13,.43)+a.depth.offset(0)
 var radius=size.y*(.23+progress*.10)
 a.glow(at,radius*1.3,Color("efa84e"),.07)
 a.draw_set_transform(at,(g%3-1)*.12)
 a.draw_texture_rect(SPHERE,Rect2(Vector2.ONE*-radius,Vector2.ONE*radius*2),false,Color(.78,.84,.90,.94))
 a.draw_set_transform(Vector2.ZERO)

static func enemy(a,e:Dictionary,scale_factor:float=1.0) -> void:
 a.draw_set_transform(e.p,sin(e.age*2)*.08,Vector2.ONE*scale_factor)
 var shell=Color("314b60").lerp(Color("f8e3b9"),minf(.65,e.hit*3))
 var edge=Color("98afae");var core=Color("ffd78b")
 var heavy=e.kind in ["carrier","bulwark"]
 var width=44 if heavy else 29
 a.poly([Vector2(width,0),Vector2(12,-18),Vector2(-width,-23),Vector2(-width*.7,0),Vector2(-width,23),Vector2(12,18)],shell,edge,1.5)
 if e.kind=="sniper":
  a.poly([Vector2(-52,-5),Vector2(18,-9),Vector2(36,0),Vector2(18,9),Vector2(-52,5)],shell,edge,1)
 else:
  for side in [-1,1]:
   var at=Vector2(-8,side*(28 if heavy else 20))
   a.draw_rect(Rect2(at-Vector2(23,5),Vector2(46,10)),Color("142733"))
   a.draw_line(at-Vector2(19,0),at+Vector2(13,0),core,2,true)
 a.draw_circle(Vector2(5,0),10,Color("0b1b27"));a.draw_circle(Vector2(5,0),5,core)
 a.glow(Vector2(5,0),21,core,.2)
 if e.cooldown<.8:a.glow(Vector2(-width,0),20,core,.35)
 a.draw_set_transform(Vector2.ZERO)

static func boss(a,e:Dictionary) -> void:
 var gold=Color("d8b66d")
 for side in [-1,1]:
  for i in 3:
   var at=Vector2(-38+i*37,side*(72+i*5))
   a.poly([at+Vector2(-18,-7),at+Vector2(12,-10),at+Vector2(22,7),at+Vector2(-12,9)],Color("253c4c"),gold,1)
 a.draw_circle(Vector2(10,0),19,Color("102334"));a.draw_circle(Vector2(10,0),9,Color("e9bb68"))
 a.glow(Vector2(10,0),37,Color("f3bf69"),.3)
