extends SceneTree

var passed=0
var failed=0
func check(value: bool, label: String) -> void:
	if value: passed+=1
	else: failed+=1;push_error("FAIL "+label)
func _initialize(): call_deferred("tests")
func tests():
	SaveStore.directory_override="res://tests/.tmp/final"
	SaveStore.write("preferences",{});SaveStore.write("profile",{})
	Loc.configure("tr")
	var normal=RunState.create("kestrel",{},"standard")
	var easy=RunState.create("kestrel",{},"explorer")
	var hard=RunState.create("kestrel",{},"veteran")
	for state in [easy,normal,hard]:state.shield=0;state.hull=90;state.take_damage(20)
	check(easy.hull==75 and normal.hull==70 and hard.hull==66,"Three difficulties apply bounded incoming damage once")
	check(normal.stage_damage==1,"Accepted damage counts shield and hull hits for clean-stage eligibility")
	normal.shield=20;normal.take_damage(1);check(normal.stage_damage==2 and normal.hull==70,"Shield-only damage disqualifies clean stages")
	var legacy=normal.serialize();legacy.schema=6;legacy.erase("difficulty_id");legacy.erase("stage_damage");legacy.erase("run_id")
	var old=RunState.restore(legacy)
	check(old.difficulty_id=="standard" and old.stage_damage==-1 and old.run_id=="legacy-campaign","Old saves keep Standard and unknown hit tracking cannot award a clean stage")
	var restored=RunState.restore(hard.serialize())
	check(restored.difficulty_id=="veteran" and restored.run_id==hard.run_id,"New saves retain difficulty and identity")
	old.stage_resolved=true;old.advance_stage();check(old.stage_damage==0,"A new stage resets damage tracking")
	var profile=CampaignProfile.normalize({})
	normal.score=1000;PilotLog.observe(profile,normal);PilotLog.observe(profile,normal)
	check(profile.total_score==1000 and profile.best_score==1000,"Repeated autosaves never add score twice")
	var rewind=RunState.restore(normal.serialize());rewind.score=400;PilotLog.observe(profile,rewind)
	check(profile.total_score==1000,"Loading an older manual save cannot duplicate cumulative score")
	rewind.score=1200;PilotLog.observe(profile,rewind);check(profile.total_score==1200,"Only new score beyond the saved high-water mark counts")
	hard.score=1000;PilotLog.observe(profile,hard);check(profile.total_score==2450 and profile.difficulty_records.veteran.best==1250,"Difficulty records use the displayed score multiplier")
	hard.practice=true;hard.score=50000;PilotLog.observe(profile,hard,true);check(profile.total_score==2450 and not profile.achievements.has("first_stage"),"Practice sessions cannot add score or badges")
	hard.practice=false;hard.stage_resolved=true;hard.galaxy=6;hard.stage=1;hard.stage_damage=1
	PilotLog.observe(profile,hard,true);check(not profile.achievements.has("precision_7_2"),"Damage blocks the targeted galaxy7 stage2 badge")
	hard.stage_damage=0;PilotLog.observe(profile,hard,true)
	check(profile.achievements.has("precision_7_2") and profile.achievements.has("clean_stage"),"Clean stage target unlocks exactly at the specified location")
	var earned=PilotLog.observe(profile,hard,true);check(earned.is_empty(),"Badge claims are idempotent")
	for mode in Difficulty.ORDER:
		var win=RunState.create("aegis",{},mode);win.galaxy=99;win.stage=9;win.stage_resolved=true;win.campaign_complete=true;win.cleared_stages=1000
		CampaignProfile.claim(profile,win);PilotLog.observe(profile,win,true)
		check(profile.achievements.has("win_"+mode),"Campaign completion has a distinct "+mode+" badge")
	check(profile.wins==Difficulty.ORDER.size(),"Completing the campaign again on another difficulty counts independently of hull unlocks")
	check(PilotLog.seed_profile(CampaignProfile.normalize({"bank":{"ferrite":500},"stages":50}),"veteran").stages==0,"A new difficulty does not inherit another difficulty's research")
	check(CampaignProfile.normalize({"bank":"bad"}).bank is Dictionary,"Malformed legacy profile inventory is normalized")
	SaveStore.write("profile",profile);check(SaveStore.read("profile").achievements==profile.achievements,"Records and badges persist on disk")
	var world=FlightWorld.new();root.add_child(world);world.set_physics_process(false);world.set_process(false)
	var healths=[]
	for mode in Difficulty.ORDER:
		var state=RunState.create("aegis",{},mode);world.begin(state);world.entities.clear();world.spawn_boss();healths.append(world.get_boss().hp)
	check(healths[0]<healths[1] and healths[1]<healths[2] and healths[2]/healths[1]<=1.15+0.001,"Difficulty health remains modest and monotonic")
	for g in 100:
		var a=SceneryCourse.sample(g,0,0,0);var b=SceneryCourse.sample(g,4,0,0);var c=SceneryCourse.sample(g,9,3,1)
		check(a.progress<b.progress and b.progress<c.progress and a.zoom<b.zoom and b.zoom<c.zoom and a.image==c.image,"Galaxy%d camera approaches the boss area without stacking another backdrop"%g)
		if g<99:check(a.tint!=SceneryCourse.sample(g+1,0,0,0).tint,"Adjacent galaxies have distinct palettes")
		var left=SceneryCourse.sample(g,2,0,1);var right=SceneryCourse.sample(g,2,1,0)
		check(is_equal_approx(left.progress,right.progress),"Maintenance-stop scenery progress is continuous")
	world.queue_free();await process_frame
	var main=load("res://scenes/main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
	var rows=[]
	for id in ["kestrel","aegis","ravager"]:rows.append(main.ui.starter_readout(Catalog.ship_spec(id)))
	check(rows[0]!=rows[1] and rows[1]!=rows[2] and rows[0].contains("530") and rows[1].contains("390") and rows[2].contains("460"),"All three cards show distinct actual speed/shield/fire values")
	check(main.ui.widgets.credits.position.y<main.ui.widgets.score.position.y,"Phone credits are raised above the score")
	main.selected_difficulty="veteran";main.start_run();main.finish_story();main.world.set_physics_process(false)
	main._on_action("difficulty","explorer");check(main.run.difficulty_id=="veteran" and main.selected_difficulty=="veteran","Difficulty cannot change during an active voyage")
	main.world.entities.clear();main.world.spawn_boss();main.world.entities[0].p=Vector2(850,300)
	main.ui.update_hud(main.run,main.world);var start_title=main.ui.widgets.boss_title.text
	main.world.hit(main.world.entities[0],main.world.entities[0].hp*.4);main.ui.update_hud(main.run,main.world)
	check(main.ui.widgets.boss_title.text!=start_title and main.ui.widgets.boss_title.text.contains("60%"),"Boss damage shows a live remaining-health percentage")
	main.world.destroy(main.world.entities[0]);main.ui.update_hud(main.run,main.world)
	check(main.ui.widgets.boss_title.visible and main.ui.widgets.boss_title.text.contains("YENİLDİ") and main.ui.widgets.boss_bar.value==0,"Defeated early-stage bosses keep explicit zero-health retreat feedback")
	main.set_phase("menu")
	for locale in Loc.LANGUAGES:
		main._on_action("language",locale);await process_frame;await process_frame
		check(Loc.locale==locale and main.ui.screens.settings.visible,"Language selection rebuilds safely: "+locale)
		main.ui.screens.settings.hide();main.ui.screens.help.show();main.ui.localize_visible();await process_frame
		check(main.ui.screens.help.find_children("*","ScrollContainer",true,false).size()==1,"Help remains scrollable: "+locale)
		main.ui.screens.help.hide();main.ui.show_records(profile);await process_frame
		check(main.ui.widgets.badges.size()==PilotLog.BADGES.size(),"All badge descriptions are visible in the log: "+locale)
		main.ui.screens.records.hide()
		if locale!="tr":
			check(Loc.t("600 FERRİT")!="600 FERRİT" and Loc.t("150 KRİSTAL")!="150 KRİSTAL","Counted mineral names localize: "+locale)
			check(Loc.t("AYARLAR")!="AYARLAR" and Loc.t("BOSS YENİLDİ · GERİ ÇEKİLİYOR")!="BOSS YENİLDİ · GERİ ÇEKİLİYOR","Core menu and defeat feedback translated: "+locale)
			check(not Loc.t("G007 · STAGE 02 · ROTA 1/3").contains("ROTA"),"Nested formatted route labels translate: "+locale)
			check(not Loc.t(" · KONVOY 65%").contains("KONVOY"),"Escaped percent formats translate: "+locale)
			var t=Loc.t("TİTREŞİM: AÇIK");check(not t.contains("TİTREŞİM") and not t.contains("AÇIK"),"Concatenated preference labels translate: "+locale)
			for page in Story.INTRO:check(Loc.t(page.text)!=page.text,"Intro page translated: "+locale)
			for arc in CampaignStory.ARCS:
				for key in ["open","clue","result"]:check(Loc.t(arc[key])!=arc[key],"Chapter story translated: "+locale+"/"+key)
		main.ui.screens.help.hide();main.ui.screens.settings.show();main.ui.localize_visible()
		for child in main.ui.screens.settings.find_children("*","Button",true,false):
			check(child.position.y+child.size.y<=child.get_parent().size.y+1,"Settings controls fit vertically: "+locale)
		main.ui.screens.settings.hide();main.set_phase("hangar");main.ui.localize_visible();await process_frame
		var save: Button=main.ui.save_buttons[0]
		for candidate in main.ui.save_buttons:
			if candidate.is_visible_in_tree():save=candidate
		check(save.size.x<=191,"Translated save control preserves its phone width: "+locale)
		for control in save.get_parent().get_children():
			if control is Button and control!=save and absf(control.position.y-save.position.y)<1 and control.position.x>save.position.x:
				check(save.position.x+save.size.x<=control.position.x,"Hangar save never overlaps adjacent footer controls: "+locale)
		main.set_phase("menu")
	Loc.configure("en")
	var foreign=RegEx.new();foreign.compile("[çÇğĞıİöÖşŞüÜ]")
	for index in 3:
		var page=Story.intro_page(index);var translated=Loc.t(page.text)
		check(foreign.search(translated)==null,"Composed intro page has no untranslated Turkish: "+str(index))
	for g in 100:
		var sample=RunState.create();sample.galaxy=g
		var translated=Loc.t(Story.transmission(g,sample).text)
		check(foreign.search(translated)==null,"Composed galaxy transmission is fully localized: "+str(g))
	var sample=RunState.create();sample.story_state.aid={"0":true}
	check(foreign.search(Loc.t(CampaignStory.aid_report(sample,0)))==null,"Aid report with dynamic counters localizes fully")
	main.queue_free();await process_frame;Loc.configure("tr");Catalog.ship_cache.clear();BossRoster.clear_cache()
	print("FINAL TESTS: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0)
