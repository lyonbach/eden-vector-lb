extends SceneTree
func _initialize():
	SaveStore.directory_override="res://tests/.tmp/preview_final"
	call_deferred("preview")
func preview():
	SaveStore.write("preferences",{});SaveStore.write("profile",{})
	var main=load("res://scenes/main.tscn").instantiate();root.add_child(main);current_scene=main
	await process_frame;await process_frame
	for language in Loc.LANGUAGES:
		main.set_phase("menu");main._on_action("language",language)
		await capture(main,"settings-"+language)
		main.ui.screens.settings.hide();await capture(main,"menu-"+language)
		main.ui.screens.help.show();await capture(main,"help-"+language);main.ui.screens.help.hide()
		main.run=RunState.create("ravager");main.run.cleared_stages=20;main.run.route=1;main.run.cargo={"ferrite":600,"crystal":400,"iridium":150,"cobalt":30}
		main.world.begin(main.run);main.world.set_physics_process(false);main.set_phase("hangar")
		await capture(main,"hangar-"+language)
		main.ui.select_hangar_tab("maneuver");await capture(main,"maneuver-"+language)
		main.set_phase("menu");main.ui.show_records(CampaignProfile.normalize({}));await capture(main,"records-"+language)
	Loc.configure("en");main.ui.rebuild()
	for pair in [[0,0],[0,4],[0,9],[1,0],[2,0],[3,0],[4,0],[5,0],[99,9]]:
		main.run=RunState.create("kestrel");main.run.galaxy=pair[0];main.run.stage=pair[1];main.run.route=3 if pair[1]==9 else 0;main.run.route_time=20 if pair[1]==9 else 0
		main.world.begin(main.run);main.world.set_physics_process(false);main.world.entities.clear();main.set_phase("flight");main.run.time=20
		main.ui.clear_comms();main.ui.widgets.banner.hide();main.ui.banner_left=0
		await capture(main,"g%03d-s%02d"%[pair[0]+1,pair[1]+1])
	main.run.galaxy=0;main.run.stage=0;main.world.reset_field();main.set_phase("flight");main.world.spawn_boss();main.world.entities[0].p=main.world.bounds()*Vector2(.78,.5)
	main.world.hit(main.world.entities[0],main.world.entities[0].hp*.8);main.ui.update_hud(main.run,main.world)
	main.ui.clear_comms();main.ui.banner_left=0;main.ui.widgets.banner.hide();await capture(main,"boss-damaged")
	main.world.destroy(main.world.entities[0]);main.ui.update_hud(main.run,main.world);await capture(main,"boss-defeated")
	main.request_quit()
func capture(main,name: String):
	main.ui.localize_visible();await process_frame;await RenderingServer.frame_post_draw
	var folder=ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir().path_join("artifacts")
	root.get_texture().get_image().save_png(folder.path_join("final-"+name+".png"))
