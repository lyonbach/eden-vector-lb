extends SceneTree
var main
func _initialize():call_deferred("capture_all")
func capture(name: String):
 await process_frame;await process_frame;await RenderingServer.frame_post_draw
 var dir=ProjectSettings.globalize_path("res://../artifacts/"+("worlds12-phone" if ViewportLayout.phone_mode() else "worlds12"))
 DirAccess.make_dir_recursive_absolute(dir)
 root.get_texture().get_image().save_png(dir.path_join(name+".png"))
func capture_all():
 SaveStore.directory_override="res://tests/.tmp/worlds12-render"
 for key in ["profile","active","preferences","testbench"]:SaveStore.write(key,{})
 main=load("res://scenes/main.tscn").instantiate();root.add_child(main)
 await process_frame;await process_frame
 main.audio.enabled=false;main.world.set_physics_process(false);main.world.set_process(false)
 Loc.configure("tr");main.ui.rebuild();main.set_phase("menu");await capture("menu")
 for kind in ["surface","cave"]:
  for i in 6:
   main.run=RunState.create();main.run.galaxy=i*13;main.run.stage=4;main.run.route=2
   main.run.exploration.activity={"key":"preview","type":kind,"name":ExpeditionBiomes.site_name(main.run.galaxy,4),"seed":Campaign.encounter_seed(main.run.galaxy,4,7),"biome":i,"target":5,"min_duration":100,"duration":124}
   main.run.route_time=37;main.world.begin(main.run);main.set_phase("flight")
   main.world.set_physics_process(false);main.world.player=Vector2(main.world.bounds().x*.25,main.world.bounds().y*.53)
   if kind=="cave":
    var gap=ExpeditionFlight.corridor(main.world,main.world.player.x);main.world.player.y=(gap.x+gap.y)*.5
   for n in 3:
    main.world.spawn_drone("leech" if kind=="cave" else "manta")
    var e=main.world.entities[-1];e.p.x=main.world.bounds().x*(.55+n*.15);e.base_y=main.world.bounds().y*(.38+n*.12);e.species=i;e.species_color=ExpeditionBiomes.for_world(main.world).accent;e.age=2.0;e.motion=["glide","dive","swarm","hop","orbit","skitter"][i];ExpeditionFlight.adjust_enemy(main.world,e)
   main.world.mission.nodes=[{"p":main.world.player+Vector2(250,-20),"dead":false}];main.world.mission.taken=2
   main.ui.update_hud(main.run,main.world);await capture(kind+"-"+str(i))
 for g in [0,10,21,42,59,76,99]:
  main.run=RunState.create();main.run.galaxy=g;main.run.stage=8;main.run.route=0;main.world.begin(main.run);main.world.entities.clear();main.set_phase("flight");main.world.set_physics_process(false);main.ui.update_hud(main.run,main.world)
  await capture("galaxy-"+str(g+1))
 for locale in ["tr","en","ru"]:
  Loc.configure(locale);main.ui.rebuild();main.run=RunState.create();main.run.galaxy=10;main.run.stage=7;main.run.route=2;main.world.begin(main.run);main.set_phase("hangar");main.ui.show_exploration(main.run,4);await capture("exploration-"+locale)
  main.ui.screens.exploration.hide();main.begin_expedition(false);await capture("brief-"+locale)
 Loc.configure("tr");main.ui.rebuild();main.run=RunState.create();main.world.begin(main.run);main.world.entities.clear();main.set_phase("flight");main.world.set_physics_process(false)
 for i in ExplosionDesign.STYLES.size():main.world.explosion(Vector2(330+(i%3)*470,260+(i/3)*205),65,i>=6,ExplosionDesign.STYLES[i])
 main.world.tick_effects(.18);await capture("explosions")
 var bench=load("res://tests/fixtures/legacy_testbench.gd").new();bench.main=main;root.add_child(bench);bench.open_panel();bench.select_tab("worlds");await capture("test-atlas");bench.close_panel();bench.queue_free()
 quit()
