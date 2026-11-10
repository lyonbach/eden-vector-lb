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
 check(sound.music_slots.size()==2 and sound.voices.size()==18,"Music crossfades have a fixed two-player budget independent of SFX")
 sound._process(.7);check(sound.music.playing and sound.music.stream.loop,"Menu music plays and loops")
 await create_timer(.3).timeout
 sound.set_track("hyperspace");sound._process(.3)
 check(sound.music_slots[0].playing and sound.music_slots[1].playing,"Both music players overlap during the transition")
 sound._process(.4);await process_frame
 check(sound.music_slots.filter(func(p):return p.playing).size()==1 and sound.positions.get("digital_dojo",0)>0,"Outgoing music stops after fading and retains its position")
 sound.set_track("digital_dojo");sound._process(.7);await create_timer(.15).timeout
 check(sound.music.get_playback_position()>.15,"Returning to the menu resumes its arrangement instead of replaying its opening")
 sound.suspend(true)
 sound.set_track("sector_7_glitch");sound._process(.3)
 check(sound.music.stream_paused and sound.fade_elapsed==0,"A paused transition stays paused without consuming its fade")
 sound.suspend(false);sound._process(.7)
 check(not sound.music.stream_paused and sound.music.playing,"Music resumes after unpausing")
 sound.toggle();check(not sound.enabled and sound.music.stream_paused and AudioServer.is_bus_mute(0),"Mute suspends music and mutes SFX together")
 sound.toggle();check(sound.enabled and not sound.music.stream_paused and not AudioServer.is_bus_mute(0),"Unmute restores the current track")
 for id in MusicCatalog.IDS:
  sound.set_track(id);sound._process(.1)
 sound._process(.7)
 check(sound.music_slots.filter(func(p):return p.stream!=null).size()==1 and sound.get_child_count()==20,"Rapid scene changes cannot leak streams or audio players")
 sound.stop_all();check(sound.music_slots.all(func(p):return not p.playing and p.stream==null),"Shutdown releases both decoded music streams")
 sound.queue_free();await process_frame;await create_timer(.2).timeout;AudioServer.set_bus_volume_db(0,0);AudioServer.set_bus_mute(0,false)
 print("MUSIC 14 NATIVE TESTS: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0)
