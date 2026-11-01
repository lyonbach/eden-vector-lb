extends SceneTree

class FleetSheet extends Node2D:
	var entries: Array=[]
	var page=0
	func _draw() -> void:
		var size=get_viewport_rect().size; var font=ThemeDB.fallback_font
		draw_rect(Rect2(Vector2.ZERO,size),Color("07121e"))
		draw_string(font,Vector2(28,30),"GALAXY MINER 0.8 / ÖZGÜN FİLO / %d–%d" % [page*20+1,(page+1)*20],HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("8bf4d6"))
		var cell=Vector2(size.x/4,(size.y-55)/5)
		for i in entries.size():
			var at=Vector2(i%4*cell.x,int(i/4)*cell.y+52)
			draw_rect(Rect2(at+Vector2(6,0),cell-Vector2(12,6)),Color("112435"))
			draw_texture_rect(entries[i].art,Rect2(at+Vector2(8,3),Vector2(cell.x-16,cell.y-36)),false)
			draw_string(font,at+Vector2(15,cell.y-22),entries[i].title+" · "+entries[i].role,HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("cfdfeb"))
			draw_string(font,at+Vector2(15,cell.y-7),entries[i].weapon,HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("7fbbaa"))

func _initialize() -> void:
	SaveStore.directory_override="res://tests/.tmp/preview08"; call_deferred("preview")
func preview() -> void:
	var main=load("res://scenes/main.tscn").instantiate(); root.add_child(main); current_scene=main
	await process_frame; await process_frame
	DisplayServer.window_set_title("Galaxy Miner 0.8 / Görsel Kontrol")
	main.start_run(); main.finish_story(); main.world.set_physics_process(false); main.world.set_process(false)
	var sheet=FleetSheet.new(); root.add_child(sheet); main.ui.root.hide()
	if not ViewportLayout.phone_mode():
		for page in 5:
			sheet.page=page; sheet.entries.clear()
			for n in range(page*20+1,(page+1)*20+1):
				var spec=Catalog.ship_spec("relic_%03d" % n)
				sheet.entries.append({"art":spec.art,"title":spec.title,"role":spec.role,"weapon":SignatureArsenal.profile(n).title})
			sheet.queue_redraw(); await capture("fleet-%d" % page)
	sheet.hide(); main.ui.root.show()
	for n in 10:
		main.run=RunState.create("relic_%03d" % (n+1)); main.run.galaxy=n; main.run.stage=5; main.run.cleared_stages=n*10+5; main.run.level=30; main.run.speed_level=24
		main.world.begin(main.run); main.world.entities.clear(); main.set_phase("flight"); main.ui.clear_comms(); main.ui.widgets.banner.hide(); main.ui.banner_left=0
		main.world.invulnerable=100; main.world.fire_timer=100; main.world.fire_weapon()
		for frame in 12: main.world.tick(1.0/60)
		main.ui.update_hud(main.run,main.world); await capture("signature-%02d" % (n+1))
	main.run.galaxy=6; main.run.stage=3; main.world.begin(main.run); main.world.entities.clear(); main.world.gate_timer=0; main.world.tick_gates(.01); main.world.hazards[0].p.x=main.world.bounds().x*.62; await capture("gate")
	main.run.galaxy=2; main.world.begin(main.run); main.world.entities.clear(); main.world.spawn_enemy_wave()
	for i in main.world.entities.size(): main.world.entities[i].p=Vector2(900+i*40,350+i*26)
	await capture("flock")
	main.run.galaxy=49; main.run.stage=8; main.run.cleared_stages=498; main.run.level=65; main.run.speed_level=55; main.run.route=1; main.run.weapon_id="pulse"
	for key in Catalog.MINERALS: main.run.cargo[key]=10000
	main.set_phase("hangar")
	for tab in ["weapons","speed","modules"]: main.ui.select_hangar_tab(tab); await capture("hangar-"+tab)
	main.ui.show_operations(main.run); await capture("operations"); main.run.send_aid(); main.ui.show_operations(main.run); await capture("operations-sent"); main.ui.screens.operations.hide()
	main.run.galaxy=9; main.run.stage=9; main.run.stage_resolved=false; main.set_phase("flight"); main._on_victory(); main.finish_boss_exit(); await capture("chapter-result")
	main._on_action("story_next",""); await capture("earth-response"); main._on_action("story_next",""); main.next_galaxy("reward"); await capture("belt-briefing")
	main.request_quit()
func capture(name: String) -> void:
	await process_frame; await RenderingServer.frame_post_draw
	var folder=ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir().path_join("artifacts"); DirAccess.make_dir_recursive_absolute(folder)
	root.get_texture().get_image().save_png(folder.path_join("godot-08-"+name+("-phone" if ViewportLayout.phone_mode() else "")+".png"))
