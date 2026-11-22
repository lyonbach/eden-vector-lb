class_name SignatureArsenal
extends RefCounted

# 10 physical emitters x 10 on-impact systems. Each of the 100 hulls owns one pairing.
const FORMS = ["ÇİFT SARMAL", "RAY TRENİ", "YÖRÜNGE", "BÖMERANG", "KRİSTAL YELPAZE", "KOR ALEVİ", "HİLAL DALGASI", "İYON MIZRAĞI", "AVCI DRON", "ÇAPRAZ ATEŞ"]
const TRAITS = ["YANKI", "ZİNCİR", "BUZ", "KOR", "PARÇALANMA", "ÇEKİM", "SEKME", "DELİCİ", "ŞOK", "REZONANS"]
const FORM_HELP = ["Birbirine dolanan iki enerji akışı.", "Ardışık uzun delici darbeler.", "Kısa yörüngeden fırlayan enerji küreleri.", "İleri gidip geri kıvrılan bıçaklar.", "Beş parçalı geniş kristal yelpaze.", "Kısa menzilli, geniş etkili sıcak plazma.", "Yayılan hilal biçimli enerji cephesi.", "Yavaş şarjlı, güçlü iyon mızrağı.", "Yakın hedefe yönelen avcı atışları.", "Önü ve çapraz yanları koruyan atışlar."]
const TRAIT_HELP = ["Hedefte gecikmeli bir yankı bırakır.", "Yakındaki ikinci hedefe enerji zincirler.", "Hedefi kısa süre yavaşlatır.", "Zırhta kısa süre yanan iz bırakır.", "Vuruşta iki küçük parça saçar.", "Atışların çevresindeki madenleri çeker.", "Yakın hedefe bir kez seker.", "Bir ek hedefi deler.", "Küçük bir alana şok hasarı verir.", "Her sekiz vuruşta küçük bir alan darbesi üretir."]
const RECIPES = [{"crystal":10,"iridium":3,"cobalt":1},{"ferrite":12,"iridium":4,"cobalt":1},{"crystal":12,"cobalt":2},{"ferrite":8,"crystal":6,"iridium":2},{"ferrite":10,"crystal":7,"cobalt":1},{"ferrite":16,"iridium":3},{"crystal":14,"cobalt":2},{"crystal":10,"iridium":5,"cobalt":2},{"ferrite":12,"crystal":5,"iridium":3},{"ferrite":10,"iridium":4,"cobalt":1}]
const FIRE_CUES = ["hybrid","laser","plasma","signature_return","pulse","magma","microwave","laser","signature_hunter","signature_crossfire"]
static var cache: Dictionary = {}

static func homing_efficiency(state) -> float:
	# Tracking converts more shots into hits. Pay for that accuracy with lower
	# early damage; research restores its full output without a permanent late-game penalty.
	return .70 + .30 * clampf((state.level-1)/59.0,0,1)

static func profile(generation: int) -> Dictionary:
	var n = clampi(generation, 1, 100) - 1
	return {"id": "signature_%03d" % (n + 1), "form": n % 10, "trait": n / 10, "title": FORMS[n % 10] + " / " + TRAITS[n / 10], "description": FORM_HELP[n % 10] + " " + TRAIT_HELP[n / 10], "recipe": RECIPES[n%10].duplicate(), "color": Color.from_hsv(fposmod(.43 + generation * .087, 1), .55, .95)}

static func weapon(generation: int) -> WeaponSpec:
	if cache.has(generation): return cache[generation]
	var spec: WeaponSpec = Catalog.WEAPONS.hybrid.duplicate()
	spec.damage = spec.damage.duplicate(); spec.intervals = spec.intervals.duplicate()
	var p = profile(generation)
	spec.title = p.title; spec.description = p.description
	if p.form == 7: spec.damage[0] *= 1.3; spec.intervals[0] *= 1.3
	cache[generation] = spec
	return spec

static func emit(world) -> void:
	var state = world.run; var p = profile(state.ship().generation); var stats = state.weapon_stats()
	var form = int(p.form); var effect_id = int(p.trait)
	var count = [2, 3, 3, 2, 5, 3, 1, 1, 3, 4][form]
	for spread in Armory.angles(state):
		for i in count:
			if world.shots.size() >= 200: break
			var angle = spread
			var kind = "plasma"; var speed = 1100.0; var width = 6.0; var length = 32.0
			var offset = Vector2.ZERO; var remaining = stats.pierce
			match form:
				0: offset.y = (i * 2 - 1) * 15; kind = "laser" if i == 0 else "plasma"
				1: offset.x = 0; kind = "laser"; length = 95; speed = 1950; width = 3
				2: angle += (i - 1) * .18; speed = 920; width = 8
				3: angle += (i * 2 - 1) * .12; speed = 950; width = 6; remaining = mini(5, remaining + 1)
				4: angle += (i - 2) * .16; kind = "pulse"; speed = 1050; width = 4
				5: angle += (i - 1) * .20; kind = "magma"; speed = 720; width = 10
				6: kind = "microwave"; speed = 900; width = 24; remaining = mini(5, remaining + 1)
				7: kind = "laser"; speed = 2200; width = 6; length = 190; remaining = mini(5, remaining + 1)
				8: angle += (i - 1) * .12; speed = 800; kind = "pulse"; width = 5
				9: angle += [-.62, -.08, .08, .62][i]; kind = "pulse"; width = 4
			var origin = world.player + Vector2(48, 0) + offset
			world.shots.append({"p": origin, "previous": origin, "v": Vector2.from_angle(angle) * speed, "kind": kind,
				"damage": stats.damage * ([.12,.38,.38,.12][i] if form == 9 else [.10,.20,.40,.20,.10][i] if form == 4 else 1.0/count) * (0.92 if effect_id in [0,1,3,4,6,8,9] else 1.0), "width": width, "length": length,
				"travel": 0.0, "previous_travel": 0.0, "remaining": remaining + int(effect_id == 7) + int(effect_id == 7 and state.signature_tier() >= 3), "hits": [],
				"life": 0.65 if form == 5 else 1.65, "dead": false, "source": "signature", "form": form, "trait": effect_id,
				"delay": i*.055 if form == 1 else 0.0, "age": 0.0, "phase": float(i) * TAU / count, "color": p.color, "sig_tier": state.signature_tier(), "resonance": 0})
	world.sound.emit(FIRE_CUES[form])

static func steer(world, shot: Dictionary, dt: float) -> void:
	shot.age += dt
	var form = int(shot.form)
	if form == 0: shot.v.y = sin(shot.age * 15 + shot.phase) * 200
	elif form == 2 and shot.age < .38:
		shot.p = world.player + Vector2(48, 0) + Vector2.from_angle(shot.age * 9 + shot.phase) * 42
		shot.v = Vector2(920, 0)
	elif form == 3 and shot.age > .55: shot.v = shot.v.rotated(dt * (3.1 if shot.phase < PI else -3.1))
	elif form == 8:
		var target = world.nearest_target(shot.p)
		if not target.is_empty(): shot.v = Vector2.from_angle(rotate_toward(shot.v.angle(), (target.p - shot.p).angle(), dt * 2.5)) * 800
	if shot.trait == 5:
		for ore in world.minerals:
			if not ore.dead and ore.p.distance_to(shot.p) < 110: ore.v += (world.player - ore.p).normalized() * dt * 600 * (1 + (shot.sig_tier - 1) * .15) * (1.2 if world.run.mod_active() else 1.0)

static func impact(world, shot: Dictionary, entity: Dictionary) -> void:
	var strength = (1 + (int(shot.sig_tier) - 1) * .15) * (1.2 if world.run.mod_active() else 1.0)
	var others = world.entities.filter(func(e): return not e.dead and e.id != entity.id and not shot.hits.has(e.id) and e.p.distance_to(entity.p) < 155 and world.obstacles.trace(entity.p,e.p).is_empty())
	var damage: float = shot.damage
	match int(shot.trait):
		0, 3:
			if not entity.dead and world.status_effects.size() < 60: world.status_effects.append({"target": entity.id, "p": entity.p, "time": .30 if shot.trait == 0 else .9, "damage": damage * .15 * strength, "color": shot.color})
		1:
			if not others.is_empty(): world.hit(others[0], damage * .20 * strength, "plasma"); world.burst(others[0].p, shot.color, 5)
		2: entity.slow = maxf(float(entity.get("slow", 0)), 1.2 + shot.sig_tier * .2)
		4:
			for sign_value in [-1, 1]:
				if world.shots.size() >= 200: break
				var fragment = shot.duplicate(true); fragment.p = entity.p; fragment.previous = entity.p; fragment.v = Vector2.from_angle(sign_value * .5) * 1000
				fragment.damage *= .12 * strength; fragment.source = "fragment"; fragment.remaining = 1; fragment.life = .45; fragment.dead = false; fragment.travel = 0; fragment.kind = "pulse"; fragment.width = 3
				world.shots.append(fragment)
		6:
			if not others.is_empty() and world.shots.size() < 200:
				var bounce = shot.duplicate(true); bounce.p = entity.p; bounce.previous = entity.p; bounce.v = (others[0].p - entity.p).normalized() * 1300
				bounce.damage *= .25 * strength; bounce.source = "ricochet"; bounce.remaining = 1; bounce.life = .4; bounce.dead = false; bounce.travel = 0
				world.shots.append(bounce)
		8:
			for e in others:
				if e.p.distance_to(entity.p) < 65: world.hit(e, damage * .15 * strength, "magma")
		9:
			world.signature_hits += 1
			if world.signature_hits % 8 == 0:
				world.explosion(entity.p, 42)
				for e in others: world.hit(e, damage * .25 * strength, "plasma")
