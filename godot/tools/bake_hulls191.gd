extends SceneTree
var scale_factor := .43
var origin:=Vector2(-160,-100)
var frame_size:=Vector2(330,200)
func area(points:PackedVector2Array)->float:
 var total=0.0
 for i in points.size():total+=points[i].cross(points[(i+1)%points.size()])
 return absf(total)*.5
func _initialize():
 var data={};var report=[];var ids=["kestrel","aegis","ravager"]
 var aliens=OS.get_cmdline_user_args().has("--aliens")
 if aliens:
  ids=["drone","interceptor","carrier","scavenger","bulwark","sniper","solar_scout","solar_heavy","solar_sniper"];scale_factor=1.0;origin=Vector2(-180,-130);frame_size=Vector2(360,260)
 else:
  for i in range(1,101):ids.append("relic_%03d"%i)
 for id in ids:
  var path=("res://assets/revision191/enemies/"+id+"_v4.webp") if aliens else ("res://assets/ships/"+id+"_v2.webp");var image=Image.load_from_file(ProjectSettings.globalize_path(path));var bitmap=BitMap.new();bitmap.create_from_image_alpha(image,.50)
  var inverse=BitMap.new();inverse.create(image.get_size());image.convert(Image.FORMAT_RGBA8);var bytes=image.get_data()
  for y in image.get_height():
   for x in image.get_width():
    if bytes[(y*image.get_width()+x)*4+3]<128:inverse.set_bit(x,y,true)
  var holes=[]
  for hole in inverse.opaque_to_polygons(Rect2i(Vector2i.ZERO,image.get_size()),4.0):
   var outside=false
   for point in hole:
    if point.x<2 or point.y<2 or point.x>image.get_width()-2 or point.y>image.get_height()-2:outside=true;break
   if outside or area(hole)<300.0:continue
   for expanded in Geometry2D.offset_polygon(hole,6.0,Geometry2D.JOIN_MITER):
    var points=PackedVector2Array()
    for pixel in expanded:points.append((origin+pixel/Vector2(image.get_size())*frame_size)*scale_factor)
    holes.append(points)
  var contours=bitmap.opaque_to_polygons(Rect2i(Vector2i.ZERO,image.get_size()),4.5)
  contours.sort_custom(func(a,b):return area(a)>area(b))
  var polygons=[];var boxes=[];var support=PackedVector2Array();var radius=0.0;var vertices=0
  for contour in contours:
   if area(contour)<500.0:continue
   for shrunk in Geometry2D.offset_polygon(contour,-6.0,Geometry2D.JOIN_MITER):
    if area(shrunk)<450.0:continue
    var polygon=PackedVector2Array()
    for pixel in shrunk:polygon.append((origin+pixel/Vector2(image.get_size())*frame_size)*scale_factor)
    if polygon.size()<3:continue
    var bounds=Rect2(polygon[0],Vector2.ZERO)
    for i in polygon.size():
     var p=polygon[i];var next=polygon[(i+1)%polygon.size()];bounds=bounds.expand(p);radius=maxf(radius,p.length())
     var count=maxi(1,ceili(p.distance_to(next)/8.0))
     for j in count:support.append(p.lerp(next,float(j)/count))
    polygons.append(polygon);boxes.append(bounds);vertices+=polygon.size()
  if polygons.is_empty():push_error("Empty hull "+id);quit(1);return
  data[id]={"polygons":polygons,"holes":holes,"boxes":boxes,"radius":radius,"support":support,"sha256":FileAccess.get_sha256(path)}
  report.append({"ship":id,"pieces":polygons.size(),"holes":holes.size(),"vertices":vertices,"support":support.size(),"radius":radius})
 var result=Resource.new();result.set_meta("hulls",data);ResourceSaver.save(result,"res://data/enemy_hulls191.tres" if aliens else "res://data/player_hulls191.tres")
 var out=FileAccess.open("res://../artifacts/revision191/enemy-hull-bake.json" if aliens else "res://../artifacts/revision191/hull-bake.json",FileAccess.WRITE);out.store_string(JSON.stringify(report,"  "));out.close()
 print("HULL BAKE: ",data.size()," ships");quit()
