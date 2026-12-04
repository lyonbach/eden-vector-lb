class_name MissionAftermath
extends RefCounted

const TEXT = {
	"rescue_thanks": [
		"Kaptan %s: “Bizi oradan çıkardın. Teşekkür ederiz, komutan.”",
		"Captain %s: “You got us out. Thank you, commander.”",
		"Capitano %s: «Ci hai portati in salvo. Grazie, comandante.»",
		"Kapitän %s: „Du hast uns gerettet. Danke, Commander.“",
		"Capitán %s: «Nos sacaste de allí. Gracias, comandante.»",
		"Капитан %s: «Ты нас вытащил. Спасибо, командир». "
	],
	"probe_thanks": [
		"Dünya Kontrol: “Kargo sığınaklara ulaştı. Bu malzemeler hayat kurtaracak. Teşekkürler, Eden Vector.”",
		"Earth Control: “Cargo received at the shelters. These supplies will save lives. Thank you, Eden Vector.”",
		"Controllo Terra: «Carico ricevuto nei rifugi. Queste scorte salveranno vite. Grazie, Eden Vector.»",
		"Erdkontrolle: „Fracht in den Schutzräumen angekommen. Diese Vorräte retten Leben. Danke, Eden Vector.“",
		"Control Terrestre: «Carga recibida en los refugios. Estos suministros salvarán vidas. Gracias, Eden Vector.»",
		"Центр Земли: «Груз доставлен в убежища. Эти запасы спасут жизни. Спасибо, Eden Vector». "
	],
	"surface_thanks": [
		"ATLAS Araştırma: “Numuneler ve yüzey kayıtları güvence altında. Bu keşif insanlık için yeni bir adım.”",
		"ATLAS Research: “Surface records and samples secured. This discovery is another step forward for humanity.”",
		"Ricerca ATLAS: «Campioni e dati di superficie al sicuro. Un altro passo per l’umanità.»",
		"ATLAS-Forschung: „Oberflächendaten und Proben gesichert. Ein weiterer Schritt für die Menschheit.“",
		"Investigación ATLAS: «Muestras y datos de superficie asegurados. Otro paso para la humanidad.»",
		"Научный отдел ATLAS: «Образцы и данные поверхности получены. Ещё один шаг для человечества». "
	],
	"cave_thanks": [
		"ATLAS Araştırma: “Mağara numuneleri sağlam. Bilinmeyen cevherin yapısını çözebiliriz. İyi iş çıkardın.”",
		"ATLAS Research: “Cave samples intact. We can now study the unknown ore. Good work.”",
		"Ricerca ATLAS: «Campioni della grotta intatti. Possiamo studiare il nuovo minerale. Ottimo lavoro.»",
		"ATLAS-Forschung: „Höhlenproben unversehrt. Wir können das unbekannte Erz untersuchen. Gute Arbeit.“",
		"Investigación ATLAS: «Muestras de la cueva intactas. Ya podemos estudiar el mineral. Buen trabajo.»",
		"Научный отдел ATLAS: «Образцы из пещеры целы. Теперь можно изучить новую руду. Отличная работа». "
	],
	"rewards": [
		"KAZANILAN ÖDÜLLER",
		"REWARDS RECEIVED",
		"RICOMPENSE OTTENUTE",
		"ERHALTENE BELOHNUNGEN",
		"RECOMPENSAS RECIBIDAS",
		"ПОЛУЧЕННЫЕ НАГРАДЫ"
	],
	"new_gear": [
		"YENİ DONANIM: %s",
		"NEW GEAR: %s",
		"NUOVO EQUIPAGGIAMENTO: %s",
		"NEUES MODUL: %s",
		"EQUIPO NUEVO: %s",
		"НОВЫЙ МОДУЛЬ: %s"
	],
	"known_gear": [
		"%s zaten hangarında mevcut; kazanılmış yükseltmeleri korunuyor.",
		"%s is already in your hangar; its purchased upgrades are retained.",
		"%s è già nell’hangar; i potenziamenti acquistati restano.",
		"%s ist bereits im Hangar; gekaufte Stufen bleiben erhalten.",
		"%s ya está en el hangar; conserva las mejoras compradas.",
		"%s уже в ангаре; купленные улучшения сохранены."
	],
	"escort_next": [
		"SIRADAKİ HEDEF: %s gemisine G%03d / Stage %02d kolonisine kadar refakat et. Koloniye sağlam varınca ek ödül verilecek.",
		"NEXT OBJECTIVE: escort %s to the colony at G%03d / Stage %02d. Arriving safely grants an additional reward.",
		"PROSSIMO OBIETTIVO: scorta %s alla colonia G%03d / Fase %02d. Arrivo sicuro: ricompensa aggiuntiva.",
		"NÄCHSTES ZIEL: begleite %s zur Kolonie G%03d / Stufe %02d. Sichere Ankunft bringt eine Zusatzbelohnung.",
		"SIGUIENTE OBJETIVO: escolta a %s hasta G%03d / Etapa %02d. Llegar a salvo otorga otra recompensa.",
		"СЛЕДУЮЩАЯ ЦЕЛЬ: сопроводи %s до колонии Г%03d / этап %02d. За безопасное прибытие — дополнительная награда."
	],
	"arrival_thanks": [
		"Kaptan %s: “Koloniye ulaştık. Hepimizi eve getirdin. Bu iyiliğini unutmayacağız.”",
		"Captain %s: “We reached the colony. You brought us home. We will remember this.”",
		"Capitano %s: «Siamo alla colonia. Ci hai riportati a casa. Non lo dimenticheremo.»",
		"Kapitän %s: „Wir sind an der Kolonie. Du hast uns heimgebracht. Das vergessen wir nicht.“",
		"Capitán %s: «Llegamos a la colonia. Nos trajiste a casa. No lo olvidaremos.»",
		"Капитан %s: «Мы в колонии. Ты доставил нас домой. Мы этого не забудем». "
	],
	"quick_thanks": [
		"ATLAS: Teşekkürler. İnsanlarımız güvende.",
		"ATLAS: Thank you. Our people are safe.",
		"ATLAS: Grazie. La nostra gente è al sicuro.",
		"ATLAS: Danke. Unsere Leute sind sicher.",
		"ATLAS: Gracias. Nuestra gente está a salvo.",
		"ATLAS: Спасибо. Наши люди в безопасности."
	],
	"settled": [
		"Bu görevin ödülü daha önce kayda işlendi.",
		"This mission’s reward has already been recorded.",
		"La ricompensa è già stata registrata.",
		"Die Belohnung wurde bereits verbucht.",
		"La recompensa ya está registrada.",
		"Награда за это задание уже учтена."
	],
	"collapse": [
		"BOSS KRİTİK · REAKTÖR ÇÖKÜYOR",
		"BOSS CRITICAL · REACTOR COLLAPSE",
		"BOSS CRITICO · COLLASSO DEL REATTORE",
		"BOSS KRITISCH · REAKTORKOLLAPS",
		"JEFE CRÍTICO · COLAPSO DEL REACTOR",
		"БОСС КРИТИЧЕН · РЕАКТОР РАЗРУШАЕТСЯ"
	],
	"credits": [
		"KREDİ",
		"CREDITS",
		"CREDITI",
		"KREDITE",
		"CRÉDITOS",
		"КРЕДИТЫ"
	],
	"score": [
		"PUAN",
		"SCORE",
		"PUNTI",
		"PUNKTE",
		"PUNTOS",
		"ОЧКИ"
	],
	"xenite": [
		"XENİT",
		"XENITE",
		"XENITE",
		"XENIT",
		"XENITA",
		"КСЕНИТ"
	]
}

static func t(key: String) -> String:
	return TEXT[key][maxi(0,ExpeditionText.LOCALES.find(Loc.locale))]

static func capture(state) -> Dictionary:
	return {"cargo":state.cargo.duplicate(),"xenite":int(state.exploration.xenite),"gears":ExpeditionLog.available_gears(state).duplicate(),"credits":state.credits,"score":state.score}

static func receipt(state, before: Dictionary) -> String:
	var lines: PackedStringArray=[]
	var ore={}
	for key in Catalog.MINERALS:
		var amount=int(state.cargo.get(key,0))-int(before.cargo.get(key,0))
		if amount>0:ore[key]=amount
	if not ore.is_empty():lines.append("+"+Catalog.cost_text(ore))
	var xenite=int(state.exploration.xenite)-int(before.xenite)
	if xenite>0:lines.append("+%d "%xenite+t("xenite"))
	if state.credits>int(before.credits):lines.append("+%d "%(state.credits-int(before.credits))+t("credits"))
	if state.score>int(before.score):lines.append("+%d "%(state.score-int(before.score))+t("score"))
	for gear in ExpeditionLog.available_gears(state):
		if not before.gears.has(gear):lines.append(t("new_gear")%ExpeditionText.t(gear))
	return t("rewards")+"\n"+("\n".join(lines) if not lines.is_empty() else t("settled"))

static func result(state,event: Dictionary,success: bool,before: Dictionary) -> String:
	if not success:return ExpeditionText.t("probe_result_fail" if event.type=="probe" else "failure_help")
	var kind=str(event.type)
	var body=t("rescue_thanks")%ExpeditionLog.CAPTAINS[state.galaxy%ExpeditionLog.CAPTAINS.size()] if kind=="rescue" else t("probe_thanks" if kind=="probe" else "cave_thanks" if kind=="cave" else "surface_thanks")
	body+="\n\n"+receipt(state,before)
	var gear="broadside" if kind=="probe" else ExpeditionBiomes.reward(event,state.galaxy)
	if before.gears.has(gear):body+="\n\n"+t("known_gear")%ExpeditionText.t(gear)
	elif ExpeditionLog.available_gears(state).has(gear):body+="\n"+ExpeditionText.t(gear+"_help")
	if kind=="rescue" and not state.exploration.passenger.is_empty():
		var p:Dictionary=state.exploration.passenger
		body+="\n\n"+t("escort_next")%[p.name,int(p.destination)/10+1,int(p.destination)%10+1]
	return body

static func arrival(state,name: String,before: Dictionary) -> String:
	return t("arrival_thanks")%name+"\n\n"+receipt(state,before)

static func quick(state,kind: String,before: Dictionary) -> String:
	var outcome := t("quick_thanks") if kind in ["rescue", "escort", "relay"] else Loc.t("GÖREV TAMAMLANDI")
	return outcome + "\n" + receipt(state, before).replace("\n", " · ")
