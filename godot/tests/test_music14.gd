extends SceneTree
var passed=0
var failed=0
func check(value:bool,label:String):
 if value:passed+=1
 else:failed+=1;push_error("FAIL "+label)
func _initialize():call_deferred("tests")
func tests():
 for id in MusicCatalog.IDS:
  var stream=load(MusicCatalog.path(id))
  check(stream is AudioStreamOggVorbis and stream.get_length()>30,"Compressed track decodes with a full arrangement: "+id)
 if DisplayServer.get_name()=="headless":
  print("MUSIC 14 RESOURCE TESTS: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0);return
 AudioServer.set_bus_volume_db(0,-80)
 var sound=SoundSystem.new();root.add_child(sound);await process_frame
 sound.set_process(false)
 check(sound.music_slots.size()==1 and sound.voices.size()==18,"Exactly one music voice is allocated independently of SFX")
 sound._process(.7);check(sound.music.playing and sound.music.stream.loop,"Menu music plays and loops")
 await create_timer(.3).timeout
 var old=sound.music.stream
 sound.set_track("hyperspace");sound._process(.06)
 check(sound.music.stream==old and sound.playing_track=="digital_dojo" and sound.track=="hyperspace","Outgoing song fades alone before the destination starts")
 sound._process(.07)
 check(sound.playing_track=="hyperspace" and sound.music.stream!=old and sound.music_slots.filter(func(p):return p.playing).size()==1,"The stream is replaced only after the outgoing song is silent")
 sound._process(.4);await process_frame
 check(sound.fade_state=="idle" and sound.positions.get("digital_dojo",0)>0,"Sequential fade completes and retains the outgoing position")
 var resume_at=float(sound.positions.digital_dojo)
 sound.set_track("digital_dojo");sound._process(.7);await create_timer(.15).timeout
 check(sound.music.get_playback_position()>=resume_at-.02,"Returning to the menu resumes its arrangement")
 sound.set_track("hyperspace");sound._process(.04);old=sound.music.stream
 sound.set_track("digital_dojo");sound._process(.7)
 check(sound.music.stream==old and sound.playing_track=="digital_dojo","Returning to the current song during fade-out cancels the replacement without restarting")
 sound.suspend(true);sound.set_track("sector_7_glitch");sound._process(.3)
 check(sound.music.stream_paused and sound.fade_elapsed==0,"A paused transition cannot play either song audibly")
 sound.suspend(false);sound._process(.7)
 check(not sound.music.stream_paused and sound.music.playing,"Music resumes after unpausing")
 sound.toggle();check(not sound.enabled and sound.music.stream_paused and AudioServer.is_bus_mute(0),"Mute suspends music and mutes SFX together")
 sound.toggle();check(sound.enabled and not sound.music.stream_paused and not AudioServer.is_bus_mute(0),"Unmute restores the current track")
 for repeat in 3:
  for id in MusicCatalog.IDS:
   sound.set_track(id);sound._process(.03)
   check(sound.music_slots.filter(func(p):return p.playing).size()<=1,"Rapid scene changes never play two songs at once")
 sound._process(.7)
 check(sound.playing_track==MusicCatalog.IDS[-1] and sound.fade_state=="idle" and sound.get_child_count()==19,"Only the last requested song remains, without extra players")
 sound.stop_all();check(not sound.music.playing and sound.music.stream==null,"Shutdown releases the music stream")
 sound.queue_free();old=null;await process_frame;await create_timer(.2).timeout;AudioServer.set_bus_volume_db(0,0);AudioServer.set_bus_mute(0,false)
 print("MUSIC 14 NATIVE TESTS: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0)
