class_name BossArsenal
extends RefCounted

const COLORS = [Color("ff9278"),Color("ed83d2"),Color("ffac71"),Color("f374a5"),Color("ff6d80"),Color("f5a77b"),Color("ff8d87"),Color("db7fab"),Color("ffb177"),Color("ff739b")]

static func fire(world, entity: Dictionary) -> void:
	var state=world.run
	var loadout=BossRoster.loadout(int(entity.get("identity",state.galaxy)))
	var primary=int(loadout.primary); var system=int(loadout.system)
	var phase=int(entity.get("combat_phase",0))
	if state.stage>=4:primary=(primary+phase*3)%10
	entity.volley=int(entity.get("volley",0))+1
	var aim=(world.player-entity.p).angle()
	var enraged=entity.hp<entity.max_hp*.45
	var count=mini(11,5+Campaign.threat(state.galaxy,state.stage)/2+(2 if enraged else 0))
	var angles:Array[float]=[];var speed=275.0;var look="bolt"
	match primary:
		0:
			for i in count: angles.append(aim+(i-(count-1)*.5)*.18)
		1:
			for i in count: angles.append(PI+sin(entity.age*.85)*.65+(i-(count-1)*.5)*.11)
			beam(world,entity,entity.p.y)
		2:
			for i in 14:
				if i%7 not in [2,3]: angles.append(entity.age*.24+float(i)*TAU/14)
			speed=225;look="orb"
		3:
			for sign_value in [-1,1]:
				for i in 3: angles.append(aim+sign_value*(.23+i*.10))
			speed=230;look="arc"
		4:
			for i in count: angles.append(aim+sin(entity.age)*.32+(i-(count-1)*.5)*.14)
			speed=315;look="needle"
		5:
			for i in (4 if enraged else 3): angles.append(aim+(i-1)*.28)
			speed=235;look="torpedo"
		6:
			for i in 3: angles.append(PI+(i-1)*.26)
			speed=160;look="mine"
		7:
			for i in mini(9,count): angles.append(PI+sin(entity.age+i*.52)*.56)
			speed=255;look="arc"
		8:
			for i in mini(7,count): angles.append(aim+(i-(mini(7,count)-1)*.5)*.22)
			speed=205;look="orb"
		9:
			for i in 7: angles.append(aim+[-.16,0,.16][i%3])
			speed=375;look="needle"
	if CosmicRegions.dyson(state.galaxy) and entity.volley%3==1:beam(world,entity,world.player.y)
	if system==1 and entity.volley%3==0: beam(world,entity,clampf(world.player.y+sin(entity.age)*75,180,world.bounds().y-160))
	entity.cooldown=maxf(1.3,2.8-Campaign.threat(state.galaxy,state.stage)*.075-(.2 if enraged else 0))
	if system==4:entity.cooldown*=1.14
	if state.stage>=7 and state.galaxy>=2:
		entity.cooldown*=.88 if phase==2 else .94 if phase==1 else 1.0
	if state.stage==9 and state.galaxy>=2 and phase==2 and entity.volley%3==0:
		# A delayed split fan keeps a visible central escape lane.
		for side in [-1,1]:
			for gap in [.28,.50]:
				if world.enemy_shots.size()>=156:break
				world.enemy_shots.append({"p":entity.p+Vector2(-entity.r,side*22),"v":Vector2.from_angle(aim+side*gap)*245,"r":6.0,"damage":12.0*Campaign.damage_scale(state.galaxy,state.stage),"life":7.0,"dead":false,"age":0.0,"delay":.95,"owner":entity.id,"look":"orb","color":COLORS[primary],"base_speed":245.0})
	var challenge = Campaign.boss_challenge(state.galaxy, state.stage)
	entity.cooldown *= 1.0 - challenge * (.055 + .035 * float(phase) / 2.0)
	var factor=Campaign.damage_scale(state.galaxy,state.stage)
	for i in angles.size():
		if world.enemy_shots.size()>=160: break
		var angle=angles[i]
		if system==9: angle+=(.17 if entity.volley%2==0 else -.17)
		var offset=Vector2(-entity.r,0)
		if primary==6:offset.x-=160
		if system==7:offset.y=(-58 if i%2==0 else 58)
		var delay=i*.065 if primary==9 else .55 if primary==6 else .0
		if entity.get("phase_warning",0)>0:delay=maxf(delay,.65)
		if system==8 and i%2==1:delay+=.34
		if system==9:delay+=.28
		world.enemy_shots.append({"p":entity.p+offset,"v":Vector2.from_angle(angle)*speed,"r":9.0 if look in ["orb","mine"] or system==6 else 7.0,
			"damage":14.0*factor*(.9 if system==6 else 1.0),"life":8.0,"dead":false,"age":0.0,"delay":delay,
			"owner":entity.id,"look":look,"color":COLORS[primary],"base_speed":speed,"homing":primary==5 or (system==2 and i<3),
			"homing_turn":1.0 if system==2 else .8,
			"curve":((.58 if system==3 else .42)*(1 if i%2==0 else -1)) if primary==7 or system==3 else .0,
			"split":system==4,"brake":system==5,"pulse":system==6 or system==9})

static func update(world, shot: Dictionary, dt: float) -> void:
	shot.age+=dt
	if shot.get("homing",false) and shot.age>.45 and shot.age<2.0:
		shot.v=Vector2.from_angle(rotate_toward(shot.v.angle(),(world.player-shot.p).angle(),dt*float(shot.get("homing_turn",.8))))*shot.base_speed
	if shot.get("curve",0)!=0:shot.v=shot.v.rotated(float(shot.curve)*dt)
	if shot.get("brake",false):shot.v=shot.v.normalized()*shot.base_speed*(.35+.65*clampf(absf(shot.age-1.0),0,1))
	if shot.get("split",false) and shot.age>1.15 and shot.p.x>world.player.x+160 and world.enemy_shots.size()<159:
		shot.split=false;shot.dead=true
		for direction in [-1,1]:
			var child=shot.duplicate(true);child.dead=false;child.v=shot.v.rotated(direction*.25);child.damage*=.6;child.r=5.0;child.life=4.0
			world.enemy_shots.append(child)

static func beam(world, entity: Dictionary, y: float) -> void:
	var count=world.hazards.size()
	world.spawn_pulsar_beam(y)
	if world.hazards.size()>count:world.hazards[-1].owner=entity.id

static func armor(entity: Dictionary) -> float:
	if int(entity.get("rank",0))<3:return 1.0
	return .68 if fposmod(float(entity.get("age",0))+int(entity.get("identity",0))*.3,7.0)<2.2 else 1.14

static func phase_tick(world,entity: Dictionary,dt: float) -> void:
	entity.phase_warning=maxf(0,float(entity.get("phase_warning",0))-dt)
	var phase=2 if entity.hp/entity.max_hp<.35 else 1 if entity.hp/entity.max_hp<.70 else 0
	if phase>int(entity.get("combat_phase",0)):
		entity.combat_phase=phase;entity.phase_warning=1.0
		entity.cooldown=maxf(1.0,entity.cooldown)
		world.burst(entity.p,Color("e7b1fc"),20,150);world.sound.emit("warning")
		if int(entity.get("rank",0))>=3:world.notice.emit(ExpeditionText.t("armor"))
		if world.run.stage==9 and world.run.galaxy>=2:beam(world,entity,world.player.y)
