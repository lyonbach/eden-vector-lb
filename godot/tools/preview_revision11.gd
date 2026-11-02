extends SceneTree

func _initialize():
	SaveStore.directory_override = "res://tests/.tmp/preview11"
	call_deferred("preview")

func preview():
	var main = load("res://scenes/main.tscn").instantiate(); root.add_child(main); current_scene = main
	await process_frame; await process_frame
	main.start_run(); main.finish_story(); main.run.galaxy = 0; main.run.stage = 3; main.world.begin(main.run); main.world.set_physics_process(false)
	main.run.time = 0; main.world.invulnerable = 100
	main.set_phase("flight"); main.ui.banner_left = 0; main.ui.widgets.banner.hide()
	for side in ["left","right"]:
		main.world.player = main.world.bounds() * (Vector2(0.2,0.3) if side == "left" else Vector2(0.78,0.72))
		for i in 60: main.painter.depth.follow(main.world.player,main.world.bounds(),0.016)
		await capture("depth-"+side)
	main.ui.show_comms(Campaign.boss(3),"KORDA","O geçitte yeniden karşılaşacağız. Geminizi bu kez kurtaramayacaksınız.")
	main.ui.toast("SON DALGA · EKRANDAKİ TEHDİTLERİ TEMİZLE")
	await capture("flight-messages")
	main.set_phase("paused"); await capture("pause-preferences")
	main.run.engine_level=18; main.run.shield_level=16; main.run.route=1; main.run.cleared_stages=3; main.run.cargo={"ferrite":500,"crystal":500,"iridium":200,"cobalt":50}
	main.set_phase("hangar"); main.ui.toast("GÜÇ GELİŞTİRİLDİ · YENİ DONANIM HAZIR")
	await capture("hangar-message")
	main.ui.select_hangar_tab("maneuver"); await capture("maneuver")
	for id in ["kestrel","aegis","ravager"]:
		main.selected_ship=id; main.set_phase("menu"); await capture("starter-"+id)
	main.request_quit()

func capture(name: String):
	await process_frame; await RenderingServer.frame_post_draw
	var folder=ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir().path_join("artifacts")
	root.get_texture().get_image().save_png(folder.path_join("godot-11-"+name+("-phone" if ViewportLayout.phone_mode() else "")+".png"))
