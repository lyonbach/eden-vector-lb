extends SceneTree
class RosterSheet extends Node2D:
	var items:Array=[]
	var portraits=true
	var page=0
	func _draw():
		var area=get_viewport_rect().size;var font=ThemeDB.fallback_font
		draw_rect(Rect2(Vector2.ZERO,area),Color("07121e"))
		draw_string(font,Vector2(24,29),"GALAXY MINER 0.9 / "+("KAPTANLAR" if portraits else "BOSS FİLOSU")+" / %d–%d" % [page*20+1,(page+1)*20],HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("8ae9d3"))
		var cell=Vector2(area.x/5,(area.y-50)/4)
		for i in items.size():
			var origin=Vector2(i%5*cell.x,int(i/5)*cell.y+47)
			draw_rect(Rect2(origin+Vector2(5,0),cell-Vector2(10,5)),Color("102334"))
			var image_size=Vector2.ONE*minf(cell.y-45,cell.x-20) if portraits else Vector2(cell.x-18,cell.y-47)
			draw_texture_rect(items[i].art,Rect2(origin+Vector2((cell.x-image_size.x)*.5,3),image_size),false)
			draw_string(font,origin+Vector2(10,cell.y-25),items[i].name,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("dbe7eb"))
			draw_string(font,origin+Vector2(10,cell.y-9),items[i].weapon,HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color("8baebb"))
func _initialize():
	SaveStore.directory_override="res://tests/.tmp/preview09";call_deferred("preview")
func preview():
	var main=load("res://scenes/main.tscn").instantiate();root.add_child(main);current_scene=main
	await process_frame;await process_frame
	main.start_run();main.finish_story();main.world.set_physics_process(false)
	DisplayServer.window_set_title("Galaxy Miner 0.9 / Kaptanlar ve Bosslar")
	var sheet=RosterSheet.new();root.add_child(sheet);main.ui.root.hide()
	if not ViewportLayout.phone_mode():
		for portraits in [true,false]:
			for page in 5:
				sheet.portraits=portraits;sheet.page=page;sheet.items.clear()
				for n in range(page*20,(page+1)*20):
					sheet.items.append({"art":BossRoster.portrait(n) if portraits else BossRoster.ship_art(n),"name":BossRoster.NAMES[n],"weapon":BossRoster.loadout(n).title})
				sheet.queue_redraw();await capture(("portraits-" if portraits else "boss-ships-")+str(page))
	sheet.hide();main.ui.root.show()
	for g in [0,1,2,3,4,5,6,7,8,9,99]:
		main.run=RunState.create();main.run.galaxy=g;main.run.stage=3;main.run.route=3;main.world.begin(main.run);main.world.entities.clear();main.set_phase("flight");main.ui.banner_left=0;main.ui.widgets.banner.hide()
		main.world.spawn_boss();var boss=main.world.get_boss();boss.p=Vector2(main.world.bounds().x-300,main.world.bounds().y*.5)
		main.world.enemy_attack(boss);main.world.fire_timer=100;main.world.invulnerable=100;main.world.tick(.50);main.ui.update_hud(main.run,main.world)
		await capture("encounter-%03d" % (g+1))
	main.run=RunState.create();main.run.stage=8;main.world.begin(main.run);main.world.entities.clear();main.set_phase("flight");main.ui.clear_comms();main.world.spawn_boss();main.world.get_boss().p=Vector2(main.world.bounds().x-300,main.world.bounds().y*.5)
	main.world.hit(main.world.get_boss(),1000000000);await capture("retreat")
	main.run=RunState.create();main.run.stage=9;main.world.begin(main.run);main.world.entities.clear();main.set_phase("flight");main.world.spawn_boss();main.world.get_boss().p=Vector2(main.world.bounds().x-300,main.world.bounds().y*.5)
	main.world.hit(main.world.get_boss(),1000000000);await capture("final-destruction")
	main.run=RunState.create();main.world.begin(main.run);main.world.entities.clear();main.set_phase("flight");main.ui.clear_comms();main.world.spawn_asteroid(850,{"y":420,"r":65});main.world.destroy(main.world.entities[-1],false);main.world.tick_effects(.28);main.ui.toast_left=0;main.ui.widgets.toast.hide();await capture("rock-debris")
	main.request_quit()
func capture(name:String):
	await process_frame;await RenderingServer.frame_post_draw
	var folder=ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir().path_join("artifacts")
	root.get_texture().get_image().save_png(folder.path_join("godot-09-"+name+("-phone" if ViewportLayout.phone_mode() else "")+".png"))
