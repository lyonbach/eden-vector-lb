class_name VoidCreatures
extends RefCounted
static var textures:Dictionary={}
static func art(kind:String)->Texture2D:
 if not textures.has(kind):textures[kind]=load("res://assets/revision195/creatures/"+kind+"_v1.webp")
 return textures[kind]
static func draw(a,e:Dictionary)->void:
 var texture=art(e.kind);var tint=Color.WHITE.lerp(Color("ffe4ba"),clampf(float(e.hit)*3,0,.45))
 var points=PackedVector2Array();var uvs=PackedVector2Array();var colors=PackedColorArray()
 for x in 9:
  var u=x/8.0
  for y in 3:
   var v=y/2.0
   var drift=sin(e.age*4+u*4+e.phase)*u*u*1.7
   var fin=(v-.5)*sin(e.age*3+e.phase)*1.8
   points.append(Vector2(lerpf(-48,48,u),lerpf(-32,32,v)+drift+fin));uvs.append(Vector2(u,v));colors.append(tint)
 a.draw_set_transform(e.p,sin(e.age*1.5+e.phase)*.025)
 ExpeditionArt.draw_textured_strip(a,points,uvs,colors,3,texture)
 a.draw_set_transform(Vector2.ZERO)
