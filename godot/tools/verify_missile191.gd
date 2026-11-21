extends SceneTree
var passed:=0
var failed:=0
func _initialize():call_deferred("verify")
func check(ok:bool,label:String):
 if ok:passed+=1
 else:failed+=1;push_error(label)
func verify():
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://../artifacts/revision191"))
 var audio=SoundSystem.new();root.add_child(audio);audio.set_track("");var index=AudioServer.get_bus_index(audio.sfx_bus_name)
 var recorder=AudioEffectRecord.new();AudioServer.add_bus_effect(index,recorder);var rows=[]
 for variant in [1,2]:
  recorder.set_recording_active(true);await create_timer(.10).timeout;audio.effect("missile");await create_timer(.75).timeout;recorder.set_recording_active(false)
  var clip=recorder.get_recording();var data=clip.data;var peak=0.0;var energy=0.0
  for at in range(0,data.size(),2):
   var sample=data.decode_s16(at)/32768.0;peak=maxf(peak,absf(sample));energy+=sample*sample
  var rms=sqrt(energy/maxi(1,data.size()/2))
  check(rms>.01 and peak>.09,"Missile launch remains audible through the actual SFX mixer")
  check(peak<.5,"The launch stays inside the mixer peak ceiling")
  check(audio.counters.get("missile",0)==variant,"Exactly one launch voice event per salvo")
  var voices=audio.pools.weapon.filter(func(v):return v.stream!=null)
  check(voices.any(func(v):return v.stream.resource_path.contains("missile_departure191")),"New rocket cue reaches the weapon voice pool")
  clip.save_to_wav(ProjectSettings.globalize_path("res://../artifacts/revision191/launch-post-mix-%d.wav"%variant));rows.append({"variant":variant,"rms_dbfs":linear_to_db(rms),"peak":peak})
 var f=FileAccess.open("res://../artifacts/revision191/missile-mix-verification.json",FileAccess.WRITE);f.store_string(JSON.stringify({"passed":passed,"failed":failed,"clips":rows},"  "));f.close()
 audio.queue_free();await process_frame;print("MISSILE191: %d passed, %d failed"%[passed,failed]);quit(1 if failed else 0)
