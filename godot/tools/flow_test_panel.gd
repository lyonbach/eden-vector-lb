extends CanvasLayer
const Model=preload("res://tools/flow_economy.gd")
var main
var model=Model.new()
var root:Control
var panel:Control
var busy=false
var notice:Label
var opened=false
var resume_after_panel=false
var skip_button:Button
var test_button:Button

func _ready():
	if SaveStore.directory_override!="user://galaxy_miner_flow13_test" and not SaveStore.directory_override.begins_with("res://tests/.tmp/"):
		queue_free();return
	main.postgame_preview=true;main.ui.update_difficulty_profile(main.profile,true)
	layer=90;model.calibrate(get_tree())
	root=Control.new();root.mouse_filter=Control.MOUSE_FILTER_IGNORE;root.theme=main.ui.root.theme;add_child(root)
	rebuild();get_viewport().size_changed.connect(rebuild)

func rebuild():
	for c in root.get_children():root.remove_child(c);c.queue_free()
	var safe=ViewportLayout.safe_rect(get_viewport());root.position=safe.position
	root.scale=Vector2.ONE*ViewportLayout.ui_scale(safe,ViewportLayout.phone_mode());root.size=safe.size/root.scale
	var s=root.size
	skip_button=main.ui.button(root,"GEÇ / F6",Rect2(s.x-126,s.y*.43,116,56),"unused","",true)
	skip_button.pressed.connect(step)
	test_button=main.ui.button(root,"TEST / F2",Rect2(s.x-126,s.y*.43+64,116,56),"unused")
	test_button.pressed.connect(toggle)
	panel=Control.new();panel.size=s;root.add_child(panel)
	var dim=ColorRect.new();dim.color=Color("020b14e8");dim.size=s;panel.add_child(dim)
	var size=Vector2(minf(800,s.x-24),minf(580,s.y-16))
	var p=main.ui.box(panel,Rect2((s-size)*.5,size))
	main.ui.text(p,"AKIŞ TESTİ · NORMAL EKONOMİ",Rect2(22,16,size.x-44,34),23,GameUI.MINT,true)
	var content="F6 / GEÇ: Kalan uçuşu tahmini ortalama normal maden ve aşınmayla tamamlar; gerçek hangarda durur. Yükseltmeleri ve tamiri kendin yap. İstediğinde tuşa basmadan normal oyna.\n\nVarsayım: en çok %55 yok etme, %60 toplama; zayıf silah daha az maden açar. Nadir bonuslar ve otomatik tamir yok. Boss becerisini ölçmek için savaşını normal oyna.\n\nKeşif sinyalinde önce OYNA / ANA ROTA seçersin. Manzarayı görmek için keşfi normal oyna; F6 onu da özetler.\n\nYeni seferde sinematik oynar. F6 / ATLA videoyu geçer; F2 yardım açıkken video duraklar. Yazılı hikâyede F6 bir sayfa ilerler. Galaksi sonunda gemi seçimini sen yaparsın. Bu pencere ayrı kayıt kullanır. Eski test kayıtları korunur. Bitirme sonrası zorlukları burada önceden deneyebilirsin; bu denemeler gerçek bitirme kilidini açmaz."
	main.ui.story_text(p,Rect2(22,64,size.x-44,size.y-236),17).text=content
	notice=main.ui.text(p,"",Rect2(22,size.y-164,size.x-44,38),14,Color("edc68b"));notice.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var w=(size.x-54)*.5
	main.ui.button(p,"YENİ SEFER",Rect2(22,size.y-116,w,48),"unused").pressed.connect(new_campaign)
	main.ui.button(p,"KAYITLAR",Rect2(32+w,size.y-116,w,48),"unused").pressed.connect(saves)
	main.ui.button(p,"OYUNA DÖN / F2",Rect2(22,size.y-58,size.x-44,48),"unused","",true).pressed.connect(toggle)
	panel.visible=opened

func toggle():
	if main.transition_busy:return
	opened=not opened;panel.visible=opened
	if opened:
		resume_after_panel=main.phase=="flight"
		if resume_after_panel:main.pause_game()
		var steps=int(main.run.story_state.get("flow_test",{}).get("steps",0)) if main.run!=null else 0
		notice.text="Ortalama geçilen uçuş: %d · Silah ve maden hilesi kapalı"%steps
	elif resume_after_panel and main.phase=="paused":main.resume_game()
	if main.ui.opening.visible:
		main.ui.opening.set_playback_paused(opened or modal_open() or not main.window_focused)

func new_campaign():
	if main.transition_busy:return
	opened=false;resume_after_panel=false;panel.hide();main.set_phase("menu");main._on_action("start","")

func saves():
	if main.transition_busy:return
	opened=false;resume_after_panel=false;panel.hide()
	if main.phase=="flight":main.pause_game()
	main.show_saves()

func modal_open() -> bool:
	for key in ["fleet","saves","settings","help","operations","exploration","new_game","confirm_new","gameover_story","discovery","scores","profiles","profile_delete"]:
		if main.ui.screens.has(key) and main.ui.screens[key].visible:return true
	return main.ui.screens.cinematic_archive.visible and not main.ui.opening.visible

func step():
	if busy or opened or main.quitting or main.transition_busy or modal_open():return
	busy=true;main.fast_forwarding=true
	advance_once()
	main.fast_forwarding=false;busy=false

func advance_once():
	if main.phase=="menu" and main.ui.opening.visible:main._on_action("story_skip","");return
	if main.phase=="story":main._on_action("story_next","");return
	if main.phase=="boss_exit":main.finish_boss_exit();return
	if main.phase=="stage_clear":
		main.next_stage()
		if main.phase!="flight":return
	if main.phase=="galaxy_clear":main.ui.toast("DEVAM EDECEĞİN GEMİYİ GALAKSİ EKRANINDAN SEÇ");return
	if main.phase in ["defeat","game_over","victory"]:main.ui.toast("KAYIT / YENİ SEFER VEYA YEDEK GEMİ SEÇ");return
	if main.phase=="menu" or main.run==null:new_campaign();return
	if main.phase=="hangar":main._on_action("depart","")
	if main.phase=="paused":main.resume_game()
	if main.phase!="flight":return
	var s=main.run
	if main.world.salvage_left>0:main.world.finish_salvage();return
	# F6 may be pressed during the real breakup or cleanup. That boss has
	# already been defeated; never create or charge for another encounter.
	if not main.world.defeated_boss.is_empty():
		s.practice=true
		for entity in main.world.entities:entity.dead=true
		main.world.enemy_shots.clear();main.world.hazards.clear()
		if BossCollapse.active(main.world):BossCollapse.tick(main.world,BossCollapse.DURATION)
		main.world.salvage_left=0;main.world.finish_transition_if_clear();main.save_game(true)
		return
	var estimate=model.estimate(main.world)
	if estimate.blocked:
		main.pause_game()
		main.ui.toast("BU DONANIMLA BOSS TAHMİNİ 3 DAKİKAYI AŞIYOR · NORMAL OYNA VEYA ÖNCEKİ KAYITTAN GELİŞTİR");return
	var gain=Model.award(s,estimate)
	if gain.is_empty():main.ui.toast("BU UÇUŞUN ORTALAMA ÖDÜLÜ ZATEN İŞLENDİ");return
	s.practice=true;s.time+=estimate.remaining
	if Model.apply_wear(s,estimate):
		main._on_defeat();return
	var mission=main.world.mission
	if not ExpeditionLog.active(s) and not mission.is_empty() and not mission.get("done",false) and not mission.get("failed",false):
		if mission.type in ["rescue","relay","escort"]:
			if Model.outcome(s,"mission"):main.world.complete_mission()
			else:mission.failed=true
	for entity in main.world.entities:
		if entity.kind!="boss":entity.dead=true
	main.world.enemy_shots.clear();main.world.hazards.clear();main.world.minerals.clear()
	if ExpeditionLog.active(s):
		mission.done=estimate.success and not mission.get("failed",false)
		mission.failed=not mission.done
		main.world.entities.clear();s.route_time=s.route_spec().duration;main.world.salvage_left=0;main.world.finish_transition_if_clear()
	elif s.in_belt:
		main.world.entities.clear();s.route_time=s.route_spec().duration;main.world.salvage_left=0;main.world.finish_transition_if_clear()
	elif s.route==3:
		if main.world.get_boss().is_empty():main.world.spawn_boss()
		main.world.destroy(main.world.get_boss(),false)
		if BossCollapse.active(main.world):BossCollapse.tick(main.world,BossCollapse.DURATION)
	else:
		s.route_time=s.route_spec().duration;main.world.salvage_left=0;main.world.finish_transition_if_clear()
	main.save_game(true);main.ui.update_hud(main.run,main.world)
	main.ui.toast("ORTALAMA + "+Catalog.cost_text(gain)+" · GÖVDE −%d"%ceili(float(estimate.wear)*Difficulty.rules(s.difficulty_id).damage))

func _unhandled_key_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		var key=event.physical_keycode if event.physical_keycode else event.keycode
		if key==KEY_F6:step();get_viewport().set_input_as_handled()
		elif key==KEY_F2:toggle();get_viewport().set_input_as_handled()

func _process(_dt):
	if main.ui.opening.visible:
		main.ui.opening.set_playback_paused(opened or modal_open() or not main.window_focused)
	if not is_instance_valid(skip_button):return
	var usable=not opened and not modal_open() and main.phase!="story" and not main.ui.opening.visible
	skip_button.visible=usable;test_button.visible=usable
