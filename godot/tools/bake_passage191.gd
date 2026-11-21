extends SceneTree
func area(p:PackedVector2Array)->float:
 var a=0.0
 for i in p.size():a+=p[i].cross(p[(i+1)%p.size()])
 return absf(a)*.5
func _initialize():
 var shapes=[]
 for i in 3:
  var image=Image.load_from_file(ProjectSettings.globalize_path("res://assets/revision191/asteroids/passage_%d_v1.webp"%i));var bitmap=BitMap.new();bitmap.create_from_image_alpha(image,.50)
  var polygons=bitmap.opaque_to_polygons(Rect2i(Vector2i.ZERO,image.get_size()),7.0);polygons.sort_custom(func(a,b):return area(a)>area(b))
  var points=PackedVector2Array()
  for point in polygons[0]:points.append(point/Vector2(image.get_size())*2.0-Vector2.ONE)
  shapes.append(points)
 var resource=Resource.new();resource.set_meta("outlines",shapes);ResourceSaver.save(resource,"res://data/passage_shapes191.tres")
 print("ASTEROID OUTLINES: ",shapes.map(func(p):return p.size()));quit()
