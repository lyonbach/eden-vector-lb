extends SceneTree
var passed:=0
var failed:=0
func _initialize():call_deferred("test")
func check(ok:bool,label:String):
 if ok:passed+=1
 else:failed+=1;push_error(label)
func test():
 var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://assets/ships/human_manifest_v2.json"));check(manifest.ships.size()==106,"103 player hulls and three supporting human vessels")
 var hashes={}
 for row in manifest.ships:
  var path="res://assets/ships/"+row.file;var context=HashingContext.new();context.start(HashingContext.HASH_SHA256);context.update(FileAccess.get_file_as_bytes(path));var hash=context.finish().hex_encode()
  check(hash==row.sha256 and not hashes.has(hash),"Unique verified image "+row.id);hashes[hash]=true
  var texture=load(path) as Texture2D;check(texture!=null and texture.get_size()==Vector2(792,480),"Consistent image dimensions "+row.id)
  if texture==null:continue
  var image=texture.get_image();var edge=true
  for x in image.get_width():
   if image.get_pixel(x,0).a>.05 or image.get_pixel(x,image.get_height()-1).a>.05:edge=false
  for y in image.get_height():
   if image.get_pixel(0,y).a>.05 or image.get_pixel(image.get_width()-1,y).a>.05:edge=false
  check(edge,"Clear transparent framing "+row.id)
  if row.get("mission",false):
   check(HumanFleet.support(row.id)!=null,"Supporting vessel loads "+row.id)
  else:
   var spec=Catalog.ship_spec(row.id);check(spec.art.resource_path.ends_with("_v2.webp"),"Gameplay and hangar use final human image "+row.id)
   var engines=HumanFleet.engines(row.id);check(engines.size()==2 and engines.all(func(v):return v is Vector2 and v.x<0 and absf(v.y)<80),"Two valid aft nozzle anchors "+row.id)
 check(Catalog.ship_cache.size()<=12 and HumanFleet.support_cache.size()<=3,"Human texture owners remain bounded")
 check(Catalog.ship_spec("kestrel").speed>Catalog.ship_spec("aegis").speed and Catalog.ship_spec("aegis").shield>Catalog.ship_spec("ravager").shield and Catalog.ship_spec("ravager").weapon_power>Catalog.ship_spec("kestrel").weapon_power,"New starter graphics preserve scout/shield/assault specializations")
 Catalog.ship_cache.clear();HumanFleet.clear_cache();print("HUMAN ART 184: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0)
