class_name BossCollapse
extends RefCounted

const DURATION := 2.8
const TIMES := [0.12, 0.58, 1.06, 1.62, 2.12, 2.48]
const POINTS := [Vector2(-85,-22),Vector2(56,18),Vector2(-12,0),Vector2(95,-12),Vector2(-42,21),Vector2.ZERO]

static func begin(world, entity: Dictionary) -> void:
	world.defeated_boss = entity.duplicate(true)
	world.defeated_boss.merge({"breaking":true,"collapse_age":0.0,"collapse_step":0,"collapse_done":false,"hit":.15},true)
	world.shake = 4.0
	world.sound.emit("explosion_boss_rupture")

static func active(world) -> bool:
	return not world.defeated_boss.is_empty() and world.defeated_boss.get("breaking",false) and not world.defeated_boss.get("collapse_done",false)

static func tick(world, dt: float) -> void:
	if not active(world): return
	var actor: Dictionary = world.defeated_boss
	actor.collapse_step=clampi(int(actor.get("collapse_step",0)),0,TIMES.size())
	actor.collapse_age += dt; actor.age += dt; actor.hit = maxf(0,actor.hit-dt)
	actor.p += Vector2(4,1.5)*dt
	while actor.collapse_step < TIMES.size() and actor.collapse_age >= TIMES[actor.collapse_step]:
		var n = int(actor.collapse_step); actor.collapse_step += 1
		if n == TIMES.size()-1:
			world.explosion(actor.p,190,true,"boss")
			world.sound.emit("explosion_boss")
			world.flash=maxf(world.flash,.12);world.flash_color=Color("ffe0b0")
		else:
			world.explosion(actor.p+POINTS[n],38+n*5,false,"capital")
			if n in [1,3]:world.sound.emit("explosion_boss_rupture")
	if actor.collapse_age >= DURATION:
		actor.collapse_done=true
		world.notice.emit("BOSS YOK EDİLDİ · GALAKSİ KURTARILDI")
		world.finish_transition_if_clear()

static func opacity(actor: Dictionary) -> float:
	return clampf((DURATION-float(actor.get("collapse_age",0)))/.65,0,1) if actor.get("breaking",false) else 1.0
