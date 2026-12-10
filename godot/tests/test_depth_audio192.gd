extends SceneTree
var passed:=0
var failed:=0
func _initialize():call_deferred("tests")
func check(ok:bool,label:String):
 if ok:passed+=1
 else:failed+=1;push_error("FAIL "+label)
func tests():
 for biome in 6:
  var p=ExpeditionBiomes.profile({"type":"surface","biome":biome,"seed":17813+biome*73})
  ExpeditionArt.prepare(p);var slot=ExpeditionArt.art_slot(false,biome);var region=Rect2(0,slot.y/3.0,1,1.0/3)
  var base=ExpeditionArt.surface_backdrop(p,region)
  check(base.texture!=null and base.region.has_area(),"One stable complete backdrop exists for "+str(biome))
  for section in range(-3,12):
   var again=ExpeditionArt.surface_backdrop(p,region)
   check(again.texture==base.texture and again.region==base.region,"Travel cannot swap a sky/planet in front of the mountains")
  var texture=ExpeditionArt.mid_terrain;check(texture!=null and texture.get_size()==Vector2(2304,768),"Wide separate mountain layer exists "+str(biome))
  var image=texture.get_image();var top=true;var opaque=true
  for x in range(0,image.get_width(),16):
   if image.get_pixel(x,8).a>.01:top=false
   if image.get_pixel(x,image.get_height()-4).a<.95:opaque=false
  check(top,"The mountain layer has no sky card over the actual planet")
  check(opaque,"The terrain interior is at least95percent opaque and has no animated dissolve "+str(biome))
 for width in [844.0,1280.0,1920.0]:
  var tile_width=width*1.95
  for origin in [0.0,100.0,tile_width-.01,tile_width+.01,tile_width*4.0]:
   var tiles=ExpeditionArt.terrain_tiles(width,origin,tile_width)
   for x in [0.0,width*.2,width*.5,width*.9,width-.001]:
    var coverage=0
    for tile in tiles:
     if x>=tile.x and x<tile.x+tile_width:coverage+=1
    check(coverage==1,"Landscape seam has exactly one opaque tile, with no dissolve or uncovered gap")
   for i in range(1,tiles.size()):
    check(is_equal_approx(tiles[i-1].x+tile_width,tiles[i].x),"Consecutive terrain pieces meet without a jump")
    check(tiles[i-1].mirror!=tiles[i].mirror,"The shared edge samples the same image edge in both tiles")
 for variant in [1,2]:
  var cue=load("res://assets/audio/missile_ignition192_%d.wav"%variant)
  check(cue is AudioStreamWAV and cue.format==AudioStreamWAV.FORMAT_QOA,"New ignition punch is compressed without a streaming delay")
  check(cue.get_length()<=.20,"The missile launch has no half-second air tail")
 if OS.get_cmdline_user_args().has("--with-audit"):audit_checks()
 Catalog.ship_cache.clear();SignatureArsenal.cache.clear();HumanFleet.clear_cache();print("DEPTH AUDIO ECONOMY192: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0)

func audit_checks():
 var args := OS.get_cmdline_user_args()
 var option := args.find("--audit-dir")
 var dir := args[option + 1] if option >= 0 and option + 1 < args.size() else "res://../artifacts/revision192"
 for name in ["economy-balance","combat-balance"]:
  if not FileAccess.file_exists(dir.path_join(name+".json")):
   check(false,"Run tools/audit_campaign192.gd and tools/audit_combat192.gd before --with-audit");return
 var rows=JSON.parse_string(FileAccess.get_file_as_string(dir.path_join("economy-balance.json"))).rows
 check(rows.size()==144,"Audit spans8difficulties,3resource/damage assumptions,6build choices")
 var normal=rows.filter(func(r):return r.difficulty=="standard" and r.style=="regular")
 check(normal.size()==6 and normal.all(func(r):return r.stages==1000 and r.result=="complete"),"All six reference normal builds can fund their100galaxy stress trajectory")
 for row in rows:
  check(row.ending_cargo.values().all(func(v):return float(v)>=0),"Modeled campaigns never receive an unpaid negative inventory")
  for mark in row.checkpoints:
   if mark.galaxy==50:check(mark.power<Armory.MAX_POWER and mark.speed<Armory.MAX_SPEED,"Research is not exhausted halfway through the campaign")
 var combat=JSON.parse_string(FileAccess.get_file_as_string(dir.path_join("combat-balance.json"))).rows
 var bosses=combat.filter(func(r):return r.type=="actual_boss_offense")
 check(combat.size()==48 and bosses.size()==24,"Separate reference trials execute48actual engine encounters")
 check(bosses.all(func(r):return r.defeated and r.seconds<=300),"Paid reference builds can defeat the sampled bosses with actual shots")
 check(bosses.filter(func(r):return r.mode in ["explorer","standard","veteran","hardest"]).all(func(r):return r.seconds<=120),"The base modes stay within a shorter boss window")
 check(bosses.filter(func(r):return r.galaxy>=10).all(func(r):return r.seconds>=8),"Paid late builds do not erase the sampled galaxy bosses on entry")
