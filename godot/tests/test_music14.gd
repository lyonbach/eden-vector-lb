extends SceneTree

# Keep this playback test independent of which desktop window the user is using.
class FocusedGame extends "res://scripts/main.gd":
 func _notification(what: int) -> void:
  if what in [NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_APPLICATION_FOCUS_OUT]: return
  super._notification(what)

var passed=0
var failed=0
func check(value:bool,label:String):
 if value:passed+=1
 else:failed+=1;push_error("FAIL "+label)
func wait_until(condition:Callable):
 var deadline=Time.get_ticks_msec()+2000
 while not condition.call() and Time.get_ticks_msec()<deadline:
  await process_frame
func _initialize():call_deferred("tests")
func tests():
 var manifest=JSON.parse_string(FileAccess.get_file_as_string("res://assets/audio/original_music.json"))
 var extras=JSON.parse_string(FileAccess.get_file_as_string("res://assets/audio/music_additions.json"))
 for row in manifest.tracks+extras.tracks:
  var stream=load(MusicCatalog.path(row.id))
  check(stream is AudioStreamOggVorbis,"Music imports as OGG Vorbis: "+row.id)
  check(absf(stream.get_length()-float(row.frames)/row.sample_rate)<.003 and stream.packet_sequence.sampling_rate==row.sample_rate,"Full original song duration and sample rate: "+row.id)
  check(not stream.loop and is_zero_approx(stream.loop_offset),"No edited or overlapping loop region: "+row.id)
 if DisplayServer.get_name()=="headless":
  print("OGG MUSIC RESOURCE TESTS: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0);return
 AudioServer.set_bus_volume_db(0,-80)
 var master_effects=AudioServer.get_bus_effect_count(0);var bus_count=AudioServer.bus_count
 var sound=SoundSystem.new();root.add_child(sound);await process_frame
 check(sound.music_slots.size()==1 and sound.voices.size()==18 and sound.music.max_polyphony==1,"One music voice cannot layer songs during scene changes")
 check(sound.track=="menu" and sound.music.playing and sound.music.pitch_scale==1,"The original menu theme plays at its original speed")
 check(sound.music.bus=="Master" and AudioServer.get_bus_effect_count(0)==master_effects,"Music bypasses all SFX limiters and effects")
 check(sound.voices.all(func(v):return v.bus==sound.sfx_bus_name) and AudioServer.get_bus_effect_count(AudioServer.get_bus_index(sound.sfx_bus_name))==1,"Only SFX are routed through the limiter")
 var menu_stream=sound.music.stream;sound.set_track("menu")
 check(sound.music.stream==menu_stream,"Repeated current-track requests do not restart or duplicate playback")
 sound.set_track("digital_dojo")
 check(sound.playing_track=="digital_dojo" and sound.music.stream!=menu_stream and sound.music.playing,"New original song replaces the old stream immediately")
 for repeat in 2:
  for id in MusicCatalog.IDS:
   sound.set_track(id)
   check(sound.playing_track==id and sound.music_slots.filter(func(p):return p.playing).size()==1 and sound.music.pitch_scale==1,"Every rapid scene change has exactly one unmodified music voice")
 sound.suspend(true);sound.set_track("sector_7_glitch")
 check(sound.music.stream_paused,"Changing songs while paused remains silent")
 sound.suspend(false);check(not sound.music.stream_paused and sound.music.playing,"The original song resumes on unpause")
 sound.music_enabled=false
 sound.effect("warning")
 check(sound.music.stream_paused and sound.counters.get("warning",0)==1 and not AudioServer.is_bus_mute(0),"Muting music leaves effects and Master available")
 sound.music_enabled=true
 sound.effects_enabled=false
 sound.effect("warning")
 check(not sound.music.stream_paused and sound.music.playing and sound.counters.get("warning",0)==1 and not sound.voices.any(func(v):return v.playing),"Muting effects stops active voices without touching music")
 sound.effects_enabled=true
 sound.music.stop();sound.repeat_music()
 check(sound.music.playing and sound.playing_track=="sector_7_glitch","Whole-track repetition restarts the same original without a loop edit")
 sound.effect("hit_rock");sound.effect("hit_hull")
 check(sound.counters.get("hit_rock",0)==1 and sound.counters.get("hit_hull",0)==0,"Dense hits are throttled without masking firing")
 sound.last_hit -= 100
 sound.effect("hit_hull")
 check(sound.counters.get("hit_hull",0)==1,"The distinct hull cue can play after the impact cooldown")
 for i in 3:sound.effect("laser")
 var shot_pitches=sound.pools.weapon.filter(func(v):return v.playing).map(func(v):return v.pitch_scale)
 check(shot_pitches.size()==3 and shot_pitches.min()<1.0 and shot_pitches.max()>1.0,"Firing varies subtly while maintaining distinct weapon identity")
 sound.last_blast -= 100
 sound.effect("rock_small");sound.effect("rock_large");sound.effect("rock_small")
 check(sound.counters.get("rock_small",0)==1 and sound.counters.get("rock_large",0)==1,"A large blast is not suppressed by a small blast in the same frame")
 for i in 6:
  sound.last_blast -= 100
  sound.effect("explosion_boss")
 sound.last_blast -= 100
 sound.effect("rock_small")
 var boss_priority = SoundSystem.BLAST_PRIORITY.explosion_boss
 check(sound.counters.get("rock_small",0)==1 and sound.pools.blast.all(func(v):return v.get_meta("blast_priority",0)==boss_priority),"Small blasts cannot steal a busy boss-blast voice")
 sound.stop_all();sound.repeat_music()
 check(not sound.music.playing and sound.music.stream==null,"Shutdown cannot restart a finished music track")
 sound.queue_free();menu_stream=null;await process_frame;await create_timer(.2).timeout
 check(AudioServer.bus_count==bus_count and AudioServer.get_bus_effect_count(0)==master_effects,"Shutdown removes only the owned SFX bus")
 SaveStore.directory_override="res://tests/.tmp/music-polish-%d" % Time.get_ticks_usec()
 var game=load("res://scenes/main.tscn").instantiate()
 game.set_script(FocusedGame)
 game.animate_transitions=false
 root.add_child(game);await process_frame
 var home_path:String=game.audio.music.stream.resource_path
 game._on_action("story_replay","")
 check(game.ui.opening.visible and game.audio.track.is_empty() and not game.audio.music.playing,"The cinematic's own score replaces the menu music")
 game.finish_story()
 await process_frame
 check(game.audio.track=="menu" and game.audio.music.stream.resource_path==home_path and game.audio.music.playing,"Leaving the cinematic restores the menu music")
 game._on_action("music_volume","35")
 game._on_action("sound_volume","65")
 game.start_run()
 check(game.ui.opening.visible and game.audio.track.is_empty(),"The opening retains its own audio on a new voyage")
 check(is_equal_approx(game.ui.opening.player.volume,.5),"The opening uses the selected volume settings")
 game.finish_story()
 game.world.set_physics_process(false)
 check(game.phase=="flight" and game.audio.track==MusicCatalog.LAUNCH,"Launch Sequence starts when the introduction hands off to flight")
 var reduced_level:float=SoundSystem.MUSIC_DB+linear_to_db(.35)
 check(not game.ui.opening.player.is_playing() and game.audio.music.volume_db<reduced_level-15.0,
  "The movie is stopped and the game track starts quietly")
 await wait_until(func():return game.audio.music.volume_db>reduced_level-16.0)
 check(game.audio.music.volume_db>reduced_level-16.0 and game.audio.music.volume_db<reduced_level,
  "Gameplay music rises gradually toward the player's set volume")
 game._on_action("music_volume","55")
 var target_level:float=SoundSystem.MUSIC_DB+linear_to_db(.55)
 check(is_equal_approx(game.audio.music.volume_db,target_level+game.audio.music_transition_db),
  "Adjusting music volume during the fade preserves the transition")
 game.audio.suspend(true)
 var held_level:float=game.audio.music.volume_db
 await create_timer(.15).timeout
 check(is_equal_approx(game.audio.music.volume_db,held_level),"Pausing holds the music fade")
 game.audio.suspend(false)
 await wait_until(func():return is_equal_approx(game.audio.music.volume_db,target_level))
 check(is_equal_approx(game.audio.music.volume_db,target_level) and is_equal_approx(game.audio.effects_volume,.65),
  "The fade reaches the current music volume and preserves the separate effects volume")
 game.audio.music.seek(24.0)
 await create_timer(.16).timeout
 var launch_cursor:float=game.audio.current_launch_position()
 check(launch_cursor>=23.8,"Launch Sequence reached its test playback position")
 game.complete_route()
 check(game.phase=="hangar" and game.audio.track==MusicCatalog.STATION and game.audio.music.stream.get_length()>195.0,
  "The hangar plays the extended Lost Signal recording")
 var checkpoint:Dictionary=SaveStore.read("active")
 check(absf(checkpoint.launch_music.position-launch_cursor)<.3,"The saved flight position survives the station transition")
 game._on_action("depart","")
 check(game.audio.track==MusicCatalog.LAUNCH,"The next flight resumes Launch Sequence")
 await create_timer(.16).timeout
 check(absf(game.audio.music.get_playback_position()-launch_cursor)<.5,"The new flight resumes the audio at the same position")
 SaveStore.write("active",checkpoint)
 check(game.load_game() and game.phase=="hangar","The station checkpoint loads normally")
 game._on_action("depart","")
 await create_timer(.16).timeout
 check(absf(game.audio.music.get_playback_position()-launch_cursor)<.5,"Loading the checkpoint restores the launch music position")
 game.audio.music.seek(game.audio.music.stream.get_length()-.25)
 await wait_until(func():return game.audio.launch_finished and game.audio.track in MusicCatalog.FLIGHT_PLAYLIST)
 check(game.audio.launch_finished and game.audio.track in MusicCatalog.FLIGHT_PLAYLIST,"Normal flight music follows the completed Launch Sequence")
 game.run.galaxy=6
 game.run.stage=4
 game.run.route=2
 game.set_phase("hangar")
 check(game.begin_expedition(false) and game.run.exploration.activity.get("type")=="cave","Galaxy 7 Stage 5 offers a cave expedition")
 game.finish_story()
 await wait_until(func():return game.audio.playing_track=="the_lone_miner" and game.audio.music.get_playback_position()>0.0)
 check(game.phase=="flight" and game.audio.playing_track=="the_lone_miner" and game.audio.music.get_playback_position()>0.0,
  "The cave briefing starts The Lone Miner on the active music voice")
 game.queue_free();await process_frame;await create_timer(.2).timeout
 PlayerProfiles.remove_directory(SaveStore.folder())
 AudioServer.set_bus_volume_db(0,0);AudioServer.set_bus_mute(0,false)
 print("OGG MUSIC NATIVE TESTS: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0)
