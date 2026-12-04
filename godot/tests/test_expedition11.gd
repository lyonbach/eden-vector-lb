extends SceneTree

var passed: int=0
var failed: int=0
var main

func check(value: bool,label: String) -> void:
	if value:passed+=1
	else:failed+=1;push_error("FAIL "+label)

func _initialize() -> void:call_deferred("tests")

func tap(control: Control) -> void:
	var at=control.get_global_transform_with_canvas()*(control.size*.5)
	for down in [true,false]:
		var e=InputEventScreenTouch.new();e.index=0;e.pressed=down;e.position=at;root.push_input(e,true)

func setup(stage: int=1) -> void:
	main.run=RunState.create();main.run.stage=stage;main.run.route=2
	main.run.cargo={"ferrite":5000,"crystal":5000,"iridium":5000,"cobalt":5000}
	main.world.begin(main.run);main.set_phase("hangar")

func quiet() -> void:
	main.world.entities.clear();main.world.enemy_shots.clear();main.world.hazards.clear()
	main.world.spawn_timer=999;main.world.drone_timer=999;main.world.invulnerable=999

func complete_excursion() -> void:
	quiet()
	for frame in 3400:
		if main.phase!="flight":break
		if not main.world.mission.get("nodes",[]).is_empty():
			main.world.player=main.world.mission.nodes[0].p;main.world.velocity=Vector2.ZERO
		if main.run.exploration.activity.type=="rescue":main.world.player=main.world.mission.p;main.world.velocity=Vector2.ZERO
		main.world.tick(.05)

func tests() -> void:
	SaveStore.directory_override="res://tests/.tmp/expedition11"
	for slot in ["profile","preferences","active","manual","checkpoint","manual_1","manual_2","manual_3","manual_4"]:SaveStore.write(slot,{})
	main=load("res://scenes/main.tscn").instantiate();root.add_child(main)
	await process_frame;await process_frame
	check(not main.ui.ship_cards.kestrel.is_visible_in_tree(),"Main menu cannot suggest that Continue changes ships")
	tap(main.ui.widgets.start_button)
	check(main.ui.screens.new_game.visible and main.ui.ship_cards.kestrel.is_visible_in_tree(),"New Campaign opens its own ship selection")
	tap(main.ui.ship_cards.ravager);tap(main.ui.widgets.difficulty_veteran)
	check(main.selected_ship=="ravager" and main.selected_difficulty=="veteran","Native new-campaign controls choose a hull and Hard difficulty")
	main.start_run();main.finish_story()
	check(main.run.fleet_risk and main.run.ship_id=="ravager","New campaign applies the selected rules")
	for stage in [1,4,7]:
		setup(stage)
		var original=main.world.snapshot();var expected=ExpeditionLog.offer(main.run).type
		tap(main.ui.widgets.explore_button);tap(main.ui.widgets.expedition_launch)
		check(main.phase=="story" and ExpeditionLog.active(main.run) and not main.world.active,"Excursion starts with a safe illustrated briefing: "+expected)
		main.finish_story();quiet();main.world.tick(.5);main.save_game()
		var saved=main.run.exploration.duplicate(true);var mission=main.world.mission.duplicate(true)
		check(main.load_game() and main.phase=="paused" and main.run.exploration==saved and main.world.mission==mission and main.excursion_return==original,"Active excursion and return point survive a real save/load: "+expected)
		main.resume_game();complete_excursion()
		check(main.phase=="story" and main.story_kind=="expedition_result" and not ExpeditionLog.active(main.run) and main.run.exploration.xenite==1,"Survey beacons grant the reward only after the flight ends: "+expected)
		main.finish_story()
		check(main.phase=="hangar" and main.run.stage==stage and main.run.route==2 and main.world.entities==original.entities,"Optional return does not advance or erase the main route: "+expected)
		var before=main.run.serialize();main.finish_expedition(true)
		check(main.run.serialize()==before and ExpeditionLog.offer(main.run).is_empty(),"Completed optional rewards cannot be farmed by callbacks/re-entry: "+expected)
		if expected=="rescue":
			check(not main.run.exploration.passenger.is_empty(),"A rescued captain really joins the player")
			main.run=RunState.restore(main.run.serialize());main.run.stage=8
			check(ExpeditionLog.arrive(main.run)=="","Passenger cannot be delivered before the destination")
			main.run.stage=9
			check(not ExpeditionLog.arrive(main.run).is_empty() and main.run.exploration.xenite==3,"Passenger arrives at the saved destination and grants salvage")
			check(ExpeditionLog.arrive(main.run)=="" and main.run.exploration.xenite==3,"Passenger delivery is idempotent")
	setup(4);main.begin_expedition(false);main.finish_story();quiet()
	main.world.invulnerable=0;main.run.shield=0
	var hull=main.run.hull;var gap=ExpeditionFlight.corridor(main.world,main.world.player.x)
	main.world.player.y=gap.x-30;ExpeditionFlight.after_move(main.world)
	check(main.run.hull<hull and main.world.player.y>=gap.x+18,"Cave roof is a real damaging boundary with a safe escape position")
	main.pause_game();tap(main.ui.widgets.abort_expedition);main.finish_story()
	check(main.phase=="hangar" and main.run.exploration.xenite==0 and main.run.hull<hull,"Abort keeps damage and returns without a free discovery")
	for success in [false,true]:
		setup(0);var cargo=main.run.cargo.duplicate();var cost=main.run.aid_cost()
		check(main.begin_expedition(true),"Earth cargo can launch a paid escort")
		for key in cost:check(main.run.cargo[key]==cargo[key]-cost[key],"Probe spends the precise cargo cost: "+key)
		main.finish_story();quiet();main.world.mission.hp=100 if success else 0
		main.run.route_time=main.run.route_spec().duration;main.world.tick(.01)
		check(main.run.exploration.contracts.get("0:0")==("delivered" if success else "lost"),"Probe delivery reflects actual survival: "+str(success))
		check(main.run.exploration.xenite==(1 if success else 0),"Probe reward is tied to successful arrival")
		main.finish_story();check(not main.begin_expedition(true),"A processed Earth order cannot charge or reward twice")
	setup();main.pause_game();main.show_saves()
	for i in SaveSlots.COUNT:
		main.ui.widgets.save_names[i].text="Atlas "+str(i+1);main.run.score=1000+i
		check(main.save_named(i),"Each named slot can store its own campaign")
		check(SaveStore.read(SaveSlots.key(i)).slot_name=="Atlas "+str(i+1),"Save name persists independently of the filename")
	check(not SaveSlots.write(-1,"bad",main.snapshot_data()) and not SaveSlots.write(4,"bad",main.snapshot_data()),"Invalid save indices cannot escape the four slots")
	check(main.load_game("manual_1") and main.run.score==1000,"Loading one slot restores that exact earlier state")
	main.set_phase("paused");main.show_saves();await process_frame;await process_frame;tap(main.ui.widgets.save_names[0])
	check(root.gui_get_focus_owner()==main.ui.widgets.save_names[0],"Native touch can focus a save-name field without mouse emulation")
	main.ui.screens.saves.hide();main.run.fleet_risk=true;main.run.lost_ships=["kestrel","aegis"];main.run.ship_id="ravager";main.run.hull=1;main.run.credits=2
	main.world.begin(main.run);main.set_phase("flight");main.world.invulnerable=0;main.run.shield=0;main.world.hurt(100000)
	check(main.phase=="game_over" and main.run.credits==2 and ExpeditionLog.no_fleet(main.run,main.profile.ships),"Optional fleet risk ends a campaign when all owned hulls are lost")
	if main.ui.opening.visible: main.ui.opening_skip.pressed.emit()
	check(main.ui.screens.gameover_story.visible and main.ui.widgets.replacement.disabled,"Game Over has an illustrated ending and cannot sell an unavailable hull")
	check(main.load_game("manual_1") and main.run.lost_ships.is_empty(),"Loading an earlier slot restores its living fleet")
	setup();ExpeditionLog.unlock(main.run,"wingmate");main.run.exploration.xenite=100;main.run.cleared_stages=999
	check(ExpeditionLog.upgrade_gear(main.run,"wingmate") and ExpeditionLog.gear_tier(main.run)==2,"Discovery upgrades consume their own research resource")
	main.world.begin(main.run);main.world.shots.clear();ExpeditionFlight.gear_tick(main.world,.1)
	check(not main.world.shots.is_empty() and main.world.shots[0].source=="support","The wingmate is a functioning weapon, not only an icon")
	main.run.exploration.active_gear="lattice";ExpeditionLog.unlock(main.run,"lattice");main.run.shield=0;main.world.invulnerable=0;main.world.active=true
	hull=main.run.hull;main.world.hurt(30)
	check(main.run.hull>hull-30 and main.world.lattice_cooldown==28,"Lattice shield mitigates a real hit and starts its cooldown")
	var roundtrip=RunState.restore(main.run.serialize())
	check(roundtrip.exploration==main.run.exploration,"All expedition blueprints, investments and equipment survive a save")
	var field=main.world.snapshot()
	main.world.restore(roundtrip,field)
	check(main.world.lattice_cooldown==field.lattice_cooldown and main.world.support_timer==field.support_timer,"Restoring a flight does not reset discovery weapon cooldowns")
	setup();ExpeditionLog.unlock(main.run,"ion");main.run.exploration.active_gear="ion";main.run.missile_level=1
	main.world.begin(main.run);quiet();main.world.fire_timer=999
	main.world.spawn_asteroid(main.world.player.x+220,{"r":22,"y":main.world.player.y});main.world.entities[-1].v=Vector2.ZERO;main.world.entities[-1].hp=500
	main.world.fire_missiles();var slowed=false
	for i in 40:
		main.world.tick(.05)
		if not main.world.entities.is_empty() and main.world.entities[0].get("slow",0)>0:slowed=true;break
	check(slowed,"Ion equipment changes an actual homing missile hit into a slowing hit")
	ExpeditionLog.unlock(main.run,"broadside");main.run.exploration.active_gear="broadside";main.world.support_timer=0;main.world.shots.clear()
	ExpeditionFlight.gear_tick(main.world,.01)
	check(main.world.shots.size()==2 and main.world.shots[0].v.y*main.world.shots[1].v.y<0,"Broadside equipment fires two real shots toward opposite flanks")
	main.run.exploration.gears.broadside=8;ExpeditionLog.unlock(main.run,"broadside")
	check(ExpeditionLog.gear_tier(main.run)==8,"Rediscovering a blueprint cannot reset purchased equipment tiers")
	var credits=main.run.credits;main.run.credits=6
	check(not main.run.award_credit() and main.run.credits==6,"New credit rewards cannot accumulate unlimited replacement lives")
	main.run.credits=12
	check(not main.run.award_credit() and main.run.credits==12,"Older earned credit balances are preserved during migration")
	main.run.credits=credits
	for locale in ExpeditionText.LOCALES:
		Loc.configure(locale)
		for key in ExpeditionText.STRINGS:
			check(not ExpeditionText.t(key).is_empty(),"Exploration text exists: "+locale+"/"+key)
	Loc.configure("tr")
	main.queue_free();await process_frame
	print("EXPEDITION 11 TESTS: %d passed, %d failed" % [passed,failed]);quit(1 if failed else 0)
