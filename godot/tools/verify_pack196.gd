extends SceneTree
var passed:=0
var failed:=0
func _initialize():call_deferred("test")
func check(ok:bool,label:String):
 if ok:passed+=1
 else:failed+=1;push_error(label)
func test():
 SaveStore.directory_override="/private/tmp/galaxy-miner-pack196"
 check(Difficulty.ORDER.size()==8,"Eight packaged difficulty tiers")
 check(Difficulty.rules("impossible").damage==2.50 and Difficulty.rules("impossible").health==3.60,"Final calibrated pressure values")
 var old=RunState.create("kestrel",{},"hardest").serialize();old.schema=8;old.difficulty_id="extreme"
 check(RunState.restore(old).difficulty_id=="hardest","Pack preserves legacy Extreme rules")
 var locked=CampaignProfile.normalize({});var cleared=CampaignProfile.normalize({"schema":4,"difficulty_records":{"standard":{"completed":true}}})
 for mode in Difficulty.POSTGAME:check(not Difficulty.available(mode,locked) and Difficulty.available(mode,cleared),"Pack gates postgame by pilot completion "+mode)
 for lang in Loc.LANGUAGES:
  Loc.configure(lang)
  for mode in Difficulty.ORDER:
   check(lang=="tr" or Loc.messages.has(Difficulty.rules(mode).title),"Packaged translated mode name "+lang+mode)
   check(lang=="tr" or Loc.messages.has(Difficulty.rules(mode).description),"Packaged translated mode explanation "+lang+mode)

 var solid=load("res://scripts/flight_obstacles.gd").new()
 check(solid.trace(Vector2.ZERO,Vector2(500,200),5).is_empty(),"Packaged obstacle system preserves open space")
 var obstacle_world=FlightWorld.new();root.add_child(obstacle_world);obstacle_world.begin(RunState.create());obstacle_world.set_process(false);obstacle_world.set_physics_process(false)
 obstacle_world.hazards=[{"kind":"gate","rock_profile":0,"p":Vector2(650,450),"gap":210.0,"v":Vector2.ZERO,"life":50.0,"age":0.0,"warning":0.0}];solid.refresh(obstacle_world)
 check(not solid.trace(Vector2(300,180),Vector2(1000,180),4).is_empty(),"Packaged solid rock blocks a fast projectile")
 check(solid.trace(Vector2(300,450),Vector2(1000,450),20).is_empty(),"Packaged opening remains traversable")
 obstacle_world.queue_free()
 for kind in CreatureEcology.KINDS:
  var creature=VoidCreatures.art(kind)
  check(creature!=null and creature.get_size()==(Vector2(768,512) if kind in ["manta","leech"] else Vector2(576,384)),"Packaged detailed void creature "+kind)
  check(creature.get_image().get_pixel(0,0).a<.01,"Packaged creature has no opaque backdrop "+kind)
 for kind in ["ice_moon","amber_giant"]:
  var landmark=load(OrbitScenery.PATHS[kind])
  check(landmark is Texture2D and landmark.get_size()==Vector2(512,512) and landmark.get_image().get_pixel(0,0).a<.01,"Packaged orbital landmark "+kind)
 check(ProjectSettings.get_setting("application/config/version")=="1.9.6","Exported application version")
 for biome in ["obsidian","glacier","mycelium","dunes","leviathan","tidal"]:
  var terrain=load("res://assets/revision192/surfaces/"+biome+"_mid_v1.webp") as Texture2D
  check(terrain!=null and terrain.get_size()==Vector2(2304,768),"Separate packaged terrain "+biome)
  check(terrain.get_image().get_pixel(1152,0).a<.02,"Transparent terrain sky "+biome)
 for i in [1,2]:
  var ignition=load("res://assets/audio/missile_ignition192_%d.wav"%i) as AudioStreamWAV
  check(ignition!=null and ignition.format==AudioStreamWAV.FORMAT_QOA and ignition.get_length()<=.20,"Short compressed ignition "+str(i))
 var art191_0=load("res://assets/revision191/enemies/drone_v4.webp") as Texture2D
 check(art191_0!=null and art191_0.get_size()==Vector2(720,520),"Updated alien/giant asteroid drone")
 check(EnemyHull.shapes["drone"].sha256=="869a30bcab9e2ee62064473b9da581ad4d334d5473c2a2b0af2d69572d4befb5","Packaged collision data matches alien source drone")
 var art191_1=load("res://assets/revision191/enemies/interceptor_v4.webp") as Texture2D
 check(art191_1!=null and art191_1.get_size()==Vector2(720,520),"Updated alien/giant asteroid interceptor")
 check(EnemyHull.shapes["interceptor"].sha256=="3fbd1cfb12ca22c39bcd90c21e485b271c0bc745ed5579259b2dbd98dbdba257","Packaged collision data matches alien source interceptor")
 var art191_2=load("res://assets/revision191/enemies/carrier_v4.webp") as Texture2D
 check(art191_2!=null and art191_2.get_size()==Vector2(720,520),"Updated alien/giant asteroid carrier")
 check(EnemyHull.shapes["carrier"].sha256=="38886cfa36d009574f991c2b11603ad26b295d6fdd89898c733d71ad2e9728f2","Packaged collision data matches alien source carrier")
 var art191_3=load("res://assets/revision191/enemies/scavenger_v4.webp") as Texture2D
 check(art191_3!=null and art191_3.get_size()==Vector2(720,520),"Updated alien/giant asteroid scavenger")
 check(EnemyHull.shapes["scavenger"].sha256=="7382a3a67aeab55b77f636b5c221befd32cf11604b4f376d7a7055e83b80dc2f","Packaged collision data matches alien source scavenger")
 var art191_4=load("res://assets/revision191/enemies/bulwark_v4.webp") as Texture2D
 check(art191_4!=null and art191_4.get_size()==Vector2(720,520),"Updated alien/giant asteroid bulwark")
 check(EnemyHull.shapes["bulwark"].sha256=="2b050d4bcd01111fd24142ff7024dd9ffd8b4923bc803dd19967b6b7f650802a","Packaged collision data matches alien source bulwark")
 var art191_5=load("res://assets/revision191/enemies/sniper_v4.webp") as Texture2D
 check(art191_5!=null and art191_5.get_size()==Vector2(720,520),"Updated alien/giant asteroid sniper")
 check(EnemyHull.shapes["sniper"].sha256=="75496627a0a11d417b6cb324b6e467f343220484f24f4fcbb9ef0eb53b3dfe84","Packaged collision data matches alien source sniper")
 var art191_6=load("res://assets/revision191/enemies/solar_scout_v4.webp") as Texture2D
 check(art191_6!=null and art191_6.get_size()==Vector2(720,520),"Updated alien/giant asteroid solar_scout")
 check(EnemyHull.shapes["solar_scout"].sha256=="5caf1bff8c1bdebf918725d596c95a9e1f09f61cbd361cbe8b294ce5ed314345","Packaged collision data matches alien source solar_scout")
 var art191_7=load("res://assets/revision191/enemies/solar_heavy_v4.webp") as Texture2D
 check(art191_7!=null and art191_7.get_size()==Vector2(720,520),"Updated alien/giant asteroid solar_heavy")
 check(EnemyHull.shapes["solar_heavy"].sha256=="ccf7b5cfb12f79f5b095cf51e4d8dd8a1b95315812c106ffa78d430967f53f0a","Packaged collision data matches alien source solar_heavy")
 var art191_8=load("res://assets/revision191/enemies/solar_sniper_v4.webp") as Texture2D
 check(art191_8!=null and art191_8.get_size()==Vector2(720,520),"Updated alien/giant asteroid solar_sniper")
 check(EnemyHull.shapes["solar_sniper"].sha256=="2c041ce1a72b48c0d297d53afb34362f5bcc26b4a12ed399949a72a57f832203","Packaged collision data matches alien source solar_sniper")
 var art191_9=load("res://assets/revision191/asteroids/passage_0_v1.webp") as Texture2D
 check(art191_9!=null and art191_9.get_size()==Vector2(1024,1024),"Updated alien/giant asteroid passage_0")
 var art191_10=load("res://assets/revision191/asteroids/passage_1_v1.webp") as Texture2D
 check(art191_10!=null and art191_10.get_size()==Vector2(1024,1024),"Updated alien/giant asteroid passage_1")
 var art191_11=load("res://assets/revision191/asteroids/passage_2_v1.webp") as Texture2D
 check(art191_11!=null and art191_11.get_size()==Vector2(1024,1024),"Updated alien/giant asteroid passage_2")
 check(PlayerHull.shapes.size()==103 and EnemyHull.shapes.size()==9,"All 103 player and nine enemy silhouette profiles are packaged")
 var hull_ids=["kestrel","aegis","ravager"]
 for i in range(1,101):hull_ids.append("relic_%03d"%i)
 for id in hull_ids:check(PlayerHull.shape(id).radius>20 and not PlayerHull.shape(id).polygons.is_empty(),"Native hull profile "+id)
 for i in [1,2]:
  var cue=load("res://assets/audio/missile_departure191_%d.wav"%i)
  check(cue is AudioStreamWAV and cue.format==AudioStreamWAV.FORMAT_QOA,"New low-latency compressed missile cue")
 var passage={"kind":"gate","rock_profile":2,"rock_seed":17813,"p":Vector2(600,360),"gap":210.0,"age":0.0}
 check(not RockPassage.collision(passage,Vector2(1280,720),Vector2(200,360),Vector2(1000,360),18,"kestrel"),"Open giant asteroid corridor is safe in export")
 for language in Loc.LANGUAGES:
  Loc.configure(language);check(language=="tr" or Loc.t("DEV ASTEROİDLER · ARADAN GEÇ")!="DEV ASTEROİDLER · ARADAN GEÇ","Localized giant asteroid notice")

 var asset_drone=load("res://assets/revision190/enemies/drone_v3.webp") as Texture2D
 check(asset_drone!=null and asset_drone.get_size()==Vector2(720,520),"Packaged detailed art drone")
 var pixels_drone=asset_drone.get_image()
 check(pixels_drone.get_pixel(0,0).a<.01 and pixels_drone.get_pixel(pixels_drone.get_width()-1,pixels_drone.get_height()-1).a<.01,"No detached sprite border drone")
 var asset_interceptor=load("res://assets/revision190/enemies/interceptor_v3.webp") as Texture2D
 check(asset_interceptor!=null and asset_interceptor.get_size()==Vector2(720,520),"Packaged detailed art interceptor")
 var pixels_interceptor=asset_interceptor.get_image()
 check(pixels_interceptor.get_pixel(0,0).a<.01 and pixels_interceptor.get_pixel(pixels_interceptor.get_width()-1,pixels_interceptor.get_height()-1).a<.01,"No detached sprite border interceptor")
 var asset_carrier=load("res://assets/revision190/enemies/carrier_v3.webp") as Texture2D
 check(asset_carrier!=null and asset_carrier.get_size()==Vector2(720,520),"Packaged detailed art carrier")
 var pixels_carrier=asset_carrier.get_image()
 check(pixels_carrier.get_pixel(0,0).a<.01 and pixels_carrier.get_pixel(pixels_carrier.get_width()-1,pixels_carrier.get_height()-1).a<.01,"No detached sprite border carrier")
 var asset_scavenger=load("res://assets/revision190/enemies/scavenger_v3.webp") as Texture2D
 check(asset_scavenger!=null and asset_scavenger.get_size()==Vector2(720,520),"Packaged detailed art scavenger")
 var pixels_scavenger=asset_scavenger.get_image()
 check(pixels_scavenger.get_pixel(0,0).a<.01 and pixels_scavenger.get_pixel(pixels_scavenger.get_width()-1,pixels_scavenger.get_height()-1).a<.01,"No detached sprite border scavenger")
 var asset_bulwark=load("res://assets/revision190/enemies/bulwark_v3.webp") as Texture2D
 check(asset_bulwark!=null and asset_bulwark.get_size()==Vector2(720,520),"Packaged detailed art bulwark")
 var pixels_bulwark=asset_bulwark.get_image()
 check(pixels_bulwark.get_pixel(0,0).a<.01 and pixels_bulwark.get_pixel(pixels_bulwark.get_width()-1,pixels_bulwark.get_height()-1).a<.01,"No detached sprite border bulwark")
 var asset_sniper=load("res://assets/revision190/enemies/sniper_v3.webp") as Texture2D
 check(asset_sniper!=null and asset_sniper.get_size()==Vector2(720,520),"Packaged detailed art sniper")
 var pixels_sniper=asset_sniper.get_image()
 check(pixels_sniper.get_pixel(0,0).a<.01 and pixels_sniper.get_pixel(pixels_sniper.get_width()-1,pixels_sniper.get_height()-1).a<.01,"No detached sprite border sniper")
 var asset_solar_scout=load("res://assets/revision190/enemies/solar_scout_v3.webp") as Texture2D
 check(asset_solar_scout!=null and asset_solar_scout.get_size()==Vector2(720,520),"Packaged detailed art solar_scout")
 var pixels_solar_scout=asset_solar_scout.get_image()
 check(pixels_solar_scout.get_pixel(0,0).a<.01 and pixels_solar_scout.get_pixel(pixels_solar_scout.get_width()-1,pixels_solar_scout.get_height()-1).a<.01,"No detached sprite border solar_scout")
 var asset_solar_heavy=load("res://assets/revision190/enemies/solar_heavy_v3.webp") as Texture2D
 check(asset_solar_heavy!=null and asset_solar_heavy.get_size()==Vector2(720,520),"Packaged detailed art solar_heavy")
 var pixels_solar_heavy=asset_solar_heavy.get_image()
 check(pixels_solar_heavy.get_pixel(0,0).a<.01 and pixels_solar_heavy.get_pixel(pixels_solar_heavy.get_width()-1,pixels_solar_heavy.get_height()-1).a<.01,"No detached sprite border solar_heavy")
 var asset_solar_sniper=load("res://assets/revision190/enemies/solar_sniper_v3.webp") as Texture2D
 check(asset_solar_sniper!=null and asset_solar_sniper.get_size()==Vector2(720,520),"Packaged detailed art solar_sniper")
 var pixels_solar_sniper=asset_solar_sniper.get_image()
 check(pixels_solar_sniper.get_pixel(0,0).a<.01 and pixels_solar_sniper.get_pixel(pixels_solar_sniper.get_width()-1,pixels_solar_sniper.get_height()-1).a<.01,"No detached sprite border solar_sniper")
 var asset_debris_hull_shard=load("res://assets/revision190/debris/hull_shard_v2.webp") as Texture2D
 check(asset_debris_hull_shard!=null and asset_debris_hull_shard.get_size()==Vector2(384,320),"Packaged detailed art debris_hull_shard")
 var pixels_debris_hull_shard=asset_debris_hull_shard.get_image()
 check(pixels_debris_hull_shard.get_pixel(0,0).a<.01 and pixels_debris_hull_shard.get_pixel(pixels_debris_hull_shard.get_width()-1,pixels_debris_hull_shard.get_height()-1).a<.01,"No detached sprite border debris_hull_shard")
 var asset_debris_engine_wreck=load("res://assets/revision190/debris/engine_wreck_v2.webp") as Texture2D
 check(asset_debris_engine_wreck!=null and asset_debris_engine_wreck.get_size()==Vector2(384,320),"Packaged detailed art debris_engine_wreck")
 var pixels_debris_engine_wreck=asset_debris_engine_wreck.get_image()
 check(pixels_debris_engine_wreck.get_pixel(0,0).a<.01 and pixels_debris_engine_wreck.get_pixel(pixels_debris_engine_wreck.get_width()-1,pixels_debris_engine_wreck.get_height()-1).a<.01,"No detached sprite border debris_engine_wreck")
 var asset_debris_stone_wreck=load("res://assets/revision190/debris/stone_wreck_v2.webp") as Texture2D
 check(asset_debris_stone_wreck!=null and asset_debris_stone_wreck.get_size()==Vector2(384,320),"Packaged detailed art debris_stone_wreck")
 var pixels_debris_stone_wreck=asset_debris_stone_wreck.get_image()
 check(pixels_debris_stone_wreck.get_pixel(0,0).a<.01 and pixels_debris_stone_wreck.get_pixel(pixels_debris_stone_wreck.get_width()-1,pixels_debris_stone_wreck.get_height()-1).a<.01,"No detached sprite border debris_stone_wreck")
 var asset_side_pulse=load("res://assets/revision190/modules/side_pulse_v1.webp") as Texture2D
 check(asset_side_pulse!=null and asset_side_pulse.get_size()==Vector2(384,224),"Packaged detailed art side_pulse")
 var pixels_side_pulse=asset_side_pulse.get_image()
 check(pixels_side_pulse.get_pixel(0,0).a<.01 and pixels_side_pulse.get_pixel(pixels_side_pulse.get_width()-1,pixels_side_pulse.get_height()-1).a<.01,"No detached sprite border side_pulse")
 var asset_side_laser=load("res://assets/revision190/modules/side_laser_v1.webp") as Texture2D
 check(asset_side_laser!=null and asset_side_laser.get_size()==Vector2(384,224),"Packaged detailed art side_laser")
 var pixels_side_laser=asset_side_laser.get_image()
 check(pixels_side_laser.get_pixel(0,0).a<.01 and pixels_side_laser.get_pixel(pixels_side_laser.get_width()-1,pixels_side_laser.get_height()-1).a<.01,"No detached sprite border side_laser")
 var asset_side_plasma=load("res://assets/revision190/modules/side_plasma_v1.webp") as Texture2D
 check(asset_side_plasma!=null and asset_side_plasma.get_size()==Vector2(384,224),"Packaged detailed art side_plasma")
 var pixels_side_plasma=asset_side_plasma.get_image()
 check(pixels_side_plasma.get_pixel(0,0).a<.01 and pixels_side_plasma.get_pixel(pixels_side_plasma.get_width()-1,pixels_side_plasma.get_height()-1).a<.01,"No detached sprite border side_plasma")
 var asset_passage_stone=load("res://assets/revision190/materials/passage-stone-v1.jpg") as Texture2D
 check(asset_passage_stone!=null and asset_passage_stone.get_size()==Vector2(768,768),"Packaged detailed art passage_stone")
 var asset_surface_obsidian_0=load("res://assets/revision190/surfaces/obsidian_0_v2.jpg") as Texture2D
 check(asset_surface_obsidian_0!=null and asset_surface_obsidian_0.get_size()==Vector2(1536,768),"Packaged detailed art surface_obsidian_0")
 var asset_surface_obsidian_1=load("res://assets/revision190/surfaces/obsidian_1_v2.jpg") as Texture2D
 check(asset_surface_obsidian_1!=null and asset_surface_obsidian_1.get_size()==Vector2(1536,768),"Packaged detailed art surface_obsidian_1")
 var asset_surface_glacier_0=load("res://assets/revision190/surfaces/glacier_0_v2.jpg") as Texture2D
 check(asset_surface_glacier_0!=null and asset_surface_glacier_0.get_size()==Vector2(1536,768),"Packaged detailed art surface_glacier_0")
 var asset_surface_glacier_1=load("res://assets/revision190/surfaces/glacier_1_v2.jpg") as Texture2D
 check(asset_surface_glacier_1!=null and asset_surface_glacier_1.get_size()==Vector2(1536,768),"Packaged detailed art surface_glacier_1")
 var asset_surface_mycelium_0=load("res://assets/revision190/surfaces/mycelium_0_v2.jpg") as Texture2D
 check(asset_surface_mycelium_0!=null and asset_surface_mycelium_0.get_size()==Vector2(1536,768),"Packaged detailed art surface_mycelium_0")
 var asset_surface_mycelium_1=load("res://assets/revision190/surfaces/mycelium_1_v2.jpg") as Texture2D
 check(asset_surface_mycelium_1!=null and asset_surface_mycelium_1.get_size()==Vector2(1536,768),"Packaged detailed art surface_mycelium_1")
 var asset_surface_dunes_0=load("res://assets/revision190/surfaces/dunes_0_v2.jpg") as Texture2D
 check(asset_surface_dunes_0!=null and asset_surface_dunes_0.get_size()==Vector2(1536,768),"Packaged detailed art surface_dunes_0")
 var asset_surface_dunes_1=load("res://assets/revision190/surfaces/dunes_1_v2.jpg") as Texture2D
 check(asset_surface_dunes_1!=null and asset_surface_dunes_1.get_size()==Vector2(1536,768),"Packaged detailed art surface_dunes_1")
 var asset_surface_leviathan_0=load("res://assets/revision190/surfaces/leviathan_0_v2.jpg") as Texture2D
 check(asset_surface_leviathan_0!=null and asset_surface_leviathan_0.get_size()==Vector2(1536,768),"Packaged detailed art surface_leviathan_0")
 var asset_surface_leviathan_1=load("res://assets/revision190/surfaces/leviathan_1_v2.jpg") as Texture2D
 check(asset_surface_leviathan_1!=null and asset_surface_leviathan_1.get_size()==Vector2(1536,768),"Packaged detailed art surface_leviathan_1")
 var asset_surface_tidal_0=load("res://assets/revision190/surfaces/tidal_0_v2.jpg") as Texture2D
 check(asset_surface_tidal_0!=null and asset_surface_tidal_0.get_size()==Vector2(1536,768),"Packaged detailed art surface_tidal_0")
 var asset_surface_tidal_1=load("res://assets/revision190/surfaces/tidal_1_v2.jpg") as Texture2D
 check(asset_surface_tidal_1!=null and asset_surface_tidal_1.get_size()==Vector2(1536,768),"Packaged detailed art surface_tidal_1")
 for kind in ["drone","interceptor","carrier","scavenger","bulwark","sniper"]:
  check(EncounterVisuals.enemy(kind)!=null and EncounterVisuals.enemy(kind,true)!=null,"Packaged regular and solar hull "+kind)
 for id in ["kestrel","aegis","ravager","relic_100"]:
  check(ShipFittings.mount(id,-1).y<0 and ShipFittings.mount(id,1).y>0,"Packaged hull hardpoints "+id)
 for language in Loc.LANGUAGES:
  Loc.configure(language);check(language=="tr" or Loc.t("KAYA GEÇİDİ · AÇIK KORİDORU İZLE")!="KAYA GEÇİDİ · AÇIK KORİDORU İZLE","Localized rock passage "+language)

 for id in ["kestrel","aegis","ravager"]:
  check(Catalog.ship_spec(id).art.resource_path.ends_with("_v2.webp"),"Starter human art "+id)
 for i in range(1,101):
  var id="relic_%03d"%i;var ship=Catalog.ship_spec(id)
  check(ship.art!=null and ship.art.get_size()==Vector2(792,480) and ship.art.resource_path.ends_with("_v2.webp"),"Human reward hull "+id)
  check(HumanFleet.engines(id).size()==2,"Exhaust geometry "+id)
  check(ResourceLoader.exists("res://assets/bosses/ships/boss_%03d_v2.webp"%i),"Alien boss hull %d"%i)
  check(ResourceLoader.exists("res://assets/bosses/portraits/captain_%03d_v2.jpg"%i),"Alien captain %d"%i)
 for id in ["rescue_transport","cargo_probe","atlas_escort"]:
  check(HumanFleet.support(id)!=null,"Mission support ship "+id)
 for cue in ["missile_launch","explosion_missile","explosion_boss_rupture"]:
  for i in [1,2]:
   var audio=load("res://assets/audio/%s_%d.wav"%[cue,i]) as AudioStreamWAV
   check(audio!=null and audio.format==AudioStreamWAV.FORMAT_QOA,"Compressed feedback cue "+cue+str(i))
 for locale in ExpeditionText.LOCALES:
  check(locale=="tr" or FileAccess.file_exists("res://data/locales/"+locale+".json"),"Packaged locale "+locale)
  Loc.configure(locale);check(not MissionAftermath.t("collapse").is_empty(),"Localized boss collapse "+locale)
 for id in MusicCatalog.IDS:
  check(ResourceLoader.exists(MusicCatalog.path(id)),"OGG music "+id)
 check(ResourceLoader.exists(OpeningCinematic.MOVIE_PATH),"Opening cinematic")
 check(FileAccess.file_exists(OpeningCinematic.SUBTITLES_PATH),"Localized cinematic subtitles")
 for path in ["res://tools/flow_test_panel.gd","res://tests/test_feedback184.gd","res://assets/audio/menu.wav","res://assets/audio/hangar.wav","res://assets/audio/boss.wav"]:
  check(not ResourceLoader.exists(path) and not FileAccess.file_exists(path),"Excluded development/raw master resource "+path)
 var audio_world=FlightWorld.new();root.add_child(audio_world);audio_world.set_process(false);audio_world.set_physics_process(false);var heard=[];audio_world.sound.connect(func(cue):heard.append(cue))
 var human_ids=["kestrel","aegis","ravager"]
 for i in range(1,101):human_ids.append("relic_%03d"%i)
 for id in human_ids:
  audio_world.begin(RunState.create(id));heard.clear();audio_world.fire_weapon();var cue=str(heard[0]) if not heard.is_empty() else "";var base=SoundSystem.SIGNATURE_SOUNDS.get(cue,{}).get("source",cue)
  check(heard.size()==1 and cue in SoundSystem.WEAPONS and ResourceLoader.exists("res://assets/audio/"+base+".wav"),"Packaged main firing audio "+id)
 audio_world.queue_free();await process_frame
 for path in ["res://tools/verify_audio186.gd","res://tests/test_audio_layout186.gd"]:check(not ResourceLoader.exists(path),"Native verification tool excluded "+path)
 var main=load("res://scenes/main.tscn").instantiate();main.profiles_enabled=false;main.cinematic_enabled=false;root.add_child(main);await process_frame
 check(not main.ui.widgets.has("calibrate_weapon"),"Bulk-calibration button is removed from the release UI")
 main.set_phase("menu");main.ui.show_new_game("standard");main.ui.shift_difficulty_page(1);main.ui.localize_visible();await process_frame
 for mode in Difficulty.POSTGAME:
  var choice=main.ui.widgets["difficulty_"+mode]
  check(choice.size.y<=56.01 and not choice.get_global_rect().intersects(main.ui.widgets.difficulty_info.get_global_rect()) and choice.tooltip_text.is_empty(),"Packaged difficulty spacing "+mode)
 main.ui.screens.new_game.hide()
 main.ui.screens.help.show();main.ui.localize_visible();var help_text=""
 for row in main.ui.screens.help.find_children("*","Label",true,false):help_text+=row.text+"\n"
 check(help_text.contains("100 galaksiyi bitirince dört ek zorluk açılır."),"Packaged guide explains post-campaign unlocks")
 main.ui.screens.help.hide()
 main.audio.enabled=false;main.run=RunState.create();main.run.stage=9;main.run.route=3;main.world.begin(main.run);main.world.set_process(false);main.world.set_physics_process(false);main.world.entities.clear();main.world.spawn_boss();main.world.destroy(main.world.entities.back());main.world.enemy_shots.clear();main.world.hazards.clear();main.ui.update_hud(main.run,main.world)
 check(main.ui.widgets.objective.text==MissionAftermath.t("collapse"),"Final boss reactor phase replaces field-clear prompt")
 main.queue_free();await process_frame;Catalog.ship_cache.clear();SignatureArsenal.cache.clear();HumanFleet.clear_cache();await process_frame
 print("PACK196: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0)
