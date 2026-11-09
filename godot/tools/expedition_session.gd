extends SceneTree

class DemoPanel extends CanvasLayer:
 var main
 var panel: Panel
 var shade: ColorRect
 var god_mode=false
 var was_flight=false
 var god_button: Button
 func _ready():
  layer=90
  var root=Control.new();root.mouse_filter=Control.MOUSE_FILTER_IGNORE;add_child(root)
  root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  var size=get_viewport().get_visible_rect().size
  main.ui.button(root,'KEŞİF TESTİ / F2',Rect2(size.x-205,size.y*.5-28,190,56),'unused').pressed.connect(toggle)
  shade=ColorRect.new();shade.color=Color("020813d9");shade.size=size;root.add_child(shade)
  panel=Panel.new();panel.position=(size-Vector2(780,610))*.5;panel.size=Vector2(780,610);panel.add_theme_stylebox_override('panel',main.ui.style(Color('081724f7'),Color('79edcb')));root.add_child(panel)
  main.ui.text(panel,'GALAXY MINER 1.1 / AYRI DENEME',Rect2(24,20,730,38),25,GameUI.MINT,true)
  var hint=main.ui.text(panel,'Bu pencere ayrı kayıt kullanır. Özel görevleri buradan doğrudan açabilirsin. Normal mineral dengesini denemek için Yeni Sefer seç. WASD / oklar: hareket. Esc: duraklat. F2: bu panel.',Rect2(24,68,730,85),18,GameUI.MUTED);hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;hint.size=Vector2(730,85);hint.clip_contents=true
  var labels=['GEZEGEN YÜZEYİ','KRİSTAL MAĞARASI','KURTARMA / REFAKAT','DÜNYA’YA YARDIM SONDASI','YENİ SEFER / GERÇEK EKONOMİ','GAME OVER SAHNESİ']
  var commands=['surface','cave','rescue','probe','new','gameover']
  for i in commands.size():
   var b=main.ui.button(panel,labels[i],Rect2(24+(i%2)*370,166+(i/2)*76,358,64),'unused')
   b.pressed.connect(choose.bind(commands[i]))
  god_button=main.ui.button(panel,'HASAR AÇIK',Rect2(24,408,358,56),'unused');god_button.pressed.connect(func():god_mode=not god_mode;god_button.text='HASAR KAPALI' if god_mode else 'HASAR AÇIK')
  var close=main.ui.button(panel,'OYUNA DÖN / F2',Rect2(394,408,358,56),'unused','',true);close.pressed.connect(toggle)
  var note=main.ui.text(panel,'Keşif donanımları: hangarda KEŞİF / DONANIM. Dört isimli kayıt: duraklatma veya hangarda SEFER KAYITLARI. Bu panel mobil paketlere dahil edilmez.',Rect2(24,484,730,92),18,GameUI.MUTED);note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;note.size=Vector2(730,92);note.clip_contents=true
 func toggle():
  if panel.visible:
   panel.hide();shade.hide()
   if was_flight and main.phase=='paused':main.resume_game()
  else:
   was_flight=main.phase=='flight'
   if was_flight:main.pause_game()
   panel.show();shade.show()
 func choose(kind: String):
  panel.hide();shade.hide();was_flight=false
  if kind=='new':
   main.set_phase('menu');main._on_action('start','');return
  main.run=RunState.create('kestrel');main.run.practice=true
  main.run.route=2;main.run.stage={'surface':1,'cave':4,'rescue':7,'probe':0,'gameover':0}[kind]
  main.run.cargo={'ferrite':150,'crystal':90,'iridium':20,'cobalt':4}
  main.excursion_return.clear();main.world.begin(main.run);main.set_phase('hangar')
  if kind=='gameover':
   main.run.credits=0;main.run.shield=0;main.run.hull=1;main.set_phase('flight');main.world.invulnerable=0;main.world.hurt(100000)
  else:main.begin_expedition(kind=='probe')
 func _unhandled_key_input(event):
  if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==KEY_F2:
   toggle();get_viewport().set_input_as_handled()
 func _process(_dt):
  if god_mode and main.run!=null and main.phase=='flight':main.world.invulnerable=maxf(2,main.world.invulnerable)

func _initialize():
 SaveStore.directory_override='user://galaxy_miner_expedition11_preview'
 call_deferred('launch')
func launch():
 var main=load('res://scenes/main.tscn').instantiate();root.add_child(main);current_scene=main
 root.close_requested.connect(main.request_quit)
 await process_frame;await process_frame
 DisplayServer.window_set_title('Galaxy Miner 1.1 — Keşif Denemesi / Ayrı Kayıt')
 var panel=DemoPanel.new();panel.main=main;root.add_child(panel)
