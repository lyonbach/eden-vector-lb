extends SceneTree
class LayerView extends Node2D:
 var world
 var parallax_enabled=true
 var depth=ParallaxField.new()
 func _draw():
  if world!=null and world.run!=null:ExpeditionArt.background(self)
var view
var world
var rows=[]
func _initialize():call_deferred("verify")
func frame(time:float,path:String)->Image:
 world.run.route_time=time;view.queue_redraw();await process_frame;await process_frame;await RenderingServer.frame_post_draw
 var result=root.get_texture().get_image();result.save_png(ProjectSettings.globalize_path(path));return result
func verify():
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../artifacts/revision193"))
 DisplayServer.window_set_size(Vector2i(1280,720));await process_frame
 world=FlightWorld.new();root.add_child(world);world.set_process(false);world.set_physics_process(false)
 view=LayerView.new();view.world=world;root.add_child(view);await process_frame
 for mode in ["desktop","phone"]:
  DisplayServer.window_set_size(Vector2i(844,390) if mode=="phone" else Vector2i(1280,720));await process_frame;await process_frame
  var contact=Image.create(1152,1296,false,Image.FORMAT_RGB8)
  for biome in 6:
   for variant in 3:
    var seed=17813+biome*73;seed+=posmod(variant-seed,3)
    var state=RunState.create();state.galaxy=biome;state.exploration.activity={"key":"depth","type":"surface","seed":seed,"biome":biome,"duration":124.0,"min_duration":90.0}
    world.begin(state);var p=ExpeditionBiomes.for_world(world);ExpeditionArt.prepare(p);var size=world.bounds();var width=ExpeditionArt.surface_terrain_size(size).x
    var travel=(width*2-size.x*.5-float(posmod(p.seed,1901)))/ExpeditionArt.SURFACE_MID_SPEED
    var time=travel/p.speed;var prefix="res://../artifacts/revision193/"+mode+"-seam-%d-%d"%[biome,variant]
    var before=await frame(time-.018,prefix+"-before.png")
    var after=await frame(time+.018,prefix+"-after.png")
    var sky=0.0;var full=0.0;var sky_count=0;var full_count=0;var maximum=0.0
    for y in range(0,before.get_height(),4):
     for x in range(0,before.get_width(),4):
      var a=before.get_pixel(x,y);var b=after.get_pixel(x,y);var diff=(absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b))/3.0
      full+=diff;full_count+=1
      if y<before.get_height()*.16:sky+=diff;sky_count+=1;maximum=maxf(maximum,diff)
    var row={"mode":mode,"biome":biome,"variant":variant,"sky_mean_delta":sky/sky_count,"sky_max_delta":maximum,"frame_mean_delta":full/full_count};rows.append(row)
    assert(row.sky_mean_delta<.002,"Sky/planet should not dissolve or switch during a terrain tile transition")
    assert(row.frame_mean_delta<.08,"Terrain should cross the seam without a screen jump")
    after.resize(384,216,Image.INTERPOLATE_LANCZOS);after.convert(Image.FORMAT_RGB8);contact.blit_rect(after,Rect2i(0,0,384,216),Vector2i(variant*384,biome*216))
  contact.save_jpg(ProjectSettings.globalize_path("res://../artifacts/revision193/"+mode+"-all-backgrounds.jpg"),.94)
 var f=FileAccess.open("res://../artifacts/revision193/depth-pixel-verification.json",FileAccess.WRITE);f.store_string(JSON.stringify(rows,"  "));f.close()
 view.queue_free();world.queue_free();await process_frame;Catalog.ship_cache.clear();print("DEPTH PIXEL193:36seams passed");quit()
