extends SceneTree
var passed:=0
var failed:=0
func _initialize():call_deferred("test")
func check(ok:bool,label:String):
 if ok:passed+=1
 else:failed+=1;push_error(label)
func image_check(path:String,expected:Vector2i,transparent:bool):
 var texture=load("res://assets/"+path) as Texture2D
 var image=texture.get_image() if texture!=null else null
 check(image!=null and image.get_size()==expected,"Correct dimensions: "+path)
 if image==null:return
 if transparent:
  # Lossy WebP can leave invisible alpha below 1/255 in the transparent pad.
  # Measure the visible silhouette instead of treating that fringe as a limb.
  var low=expected;var high=Vector2i(-1,-1)
  for y in range(0,expected.y,4):
   for x in range(0,expected.x,4):
    if image.get_pixel(x,y).a>.05:
     low=Vector2i(mini(low.x,x),mini(low.y,y));high=Vector2i(maxi(high.x,x),maxi(high.y,y))
  var rect=Rect2i(low,high-low+Vector2i.ONE)
  check(rect.size.x>expected.x*.45 and rect.size.y>expected.y*.08,"Readable, nonempty silhouette: "+path)
  check(rect.position.x>0 and rect.position.y>0 and rect.end.x<expected.x and rect.end.y<expected.y,"No appendage is cut at the frame edge: "+path)
 var edge_clean=true
 if transparent:
  for x in range(expected.x):
   if image.get_pixel(x,0).a>.05 or image.get_pixel(x,expected.y-1).a>.05:edge_clean=false
  for y in range(expected.y):
   if image.get_pixel(0,y).a>.05 or image.get_pixel(expected.x-1,y).a>.05:edge_clean=false
  check(edge_clean,"Transparent edges, no rectangular background: "+path)
func test():
 var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://assets/bosses/art_manifest_v2.json"))
 check(manifest is Dictionary,"Final asset manifest exists")
 if not manifest is Dictionary:quit(1);return
 check(manifest.bosses.size()==100 and manifest.creatures.size()==12,"All galaxies and habitats have final art")
 var seen={}
 for row in manifest.bosses:
  check(Campaign.boss(row.identity).short_name==row.captain,"Artwork identity matches saved boss: "+row.captain)
  for key in ["portrait","ship"]:
   var data:PackedByteArray=FileAccess.get_file_as_bytes("res://assets/"+row[key].file)
   var context=HashingContext.new();context.start(HashingContext.HASH_SHA256);context.update(data);var hash=context.finish().hex_encode()
   check(hash==row[key].sha256 and not seen.has(hash),"Unique, verified final image: "+row[key].file);seen[hash]=true
  image_check(row.portrait.file,Vector2i(512,512),false)
  image_check(row.ship.file,Vector2i(768,558),true)
  check(BossRoster.ship_art(row.identity).resource_path.ends_with("_v2.webp") and BossRoster.portrait(row.identity).resource_path.ends_with("_v2.jpg"),"Runtime uses the final art for galaxy "+str(row.galaxy))
  check(BossRoster.ship_cache.size()<=6 and BossRoster.portrait_cache.size()<=6,"Boss memory caches remain bounded")
 for row in manifest.creatures:
  image_check(row.file,Vector2i(512,384),true)
  check(ExpeditionCreatures.habitat_art(row.habitat=="cave",row.biome)!=null,"Habitat art is available at runtime: "+row.biome)
  check(ExpeditionCreatures.art_cache.size()<=4,"Creature memory cache remains bounded")
 BossRoster.clear_cache();ExpeditionCreatures.clear_cache()
 check(BossRoster.ship_cache.is_empty() and BossRoster.portrait_cache.is_empty() and ExpeditionCreatures.art_cache.is_empty(),"Leaving the game releases art caches")
 print("BOSS ART 183: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0)
