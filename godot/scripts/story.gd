class_name Story
extends RefCounted

const IMAGES = [preload("res://assets/story/earth-v1.png"), preload("res://assets/story/fleet-v1.png"), preload("res://assets/story/hope-v1.png")]
const INTRO = [
	{"title": "17.813 · SON DÜNYA", "text": "Büyük savaşlar Dünya’yı yaşanamaz hâle getirdi. İnsanlığın %97’si savaşlarda, kaynak kıtlığında ve zehirli atmosferde kayboldu. Hayatta kalanlar, gökyüzüne son kez umutla bakıyor.", "image": 0},
	{"title": "GALAXY MINER PROJESİ", "text": "Kalan kaynaklarla üç keşif gemisi inşa edildi. Görevin: asteroidlerden maden topla, gemini geliştir ve insanlığın yaşayabileceği yeni bir dünya bul. Her mineral, Dünya’da bekleyenler için bir gün daha demek.", "image": 1},
	{"title": "YÜZ GALAKSİLİK YOL", "text": "Geçitleri koruyan kaptanlar, yabancı yaşam ve karanlık kuşaklar yolunu kesecek. Duraklarda kaynaklarını dikkatle kullan. Kaybettiğin gövdeyi onarmak da yeni silahlar kadar pahalı. İnsanlığın son umudu artık senin ellerinde.", "image": 2}
]

static func transmission(galaxy: int) -> Dictionary:
	var messages = [
		["DÜNYA’DAN MESAJ", "Sinyalin ulaştı, pilot. Arıtma sistemleri topladığın madenlerle bir süre daha çalışacak. Gözümüz sende.", 0],
		["PULSAR BÖLGESİ", "Darbeli ışınım ve hızla geçen enkaz tespit edildi. Uyarı çizgilerini izle; enerji izlerine yaklaşma.", 2],
		["KEŞİF RAPORU", "Kobalt damarları ve organik hareketlilik tarandı. Nadir kaynaklar yeni silahları besleyebilir; canlı kümelere dikkat.", 2],
		["ATLAS BAKIM FİLOSU", "Hangar ekibin hazır. Arızalar silahlarını zayıflatır; mineral ayırarak bakım yap. Tamirden sonra yola çık.", 1],
		["YAŞAM İZİ", "Uzak bir dünyadan su ve atmosfer sinyali alındı. Henüz varmadık. Ama artık neden uçtuğumuzu biliyoruz.", 2]
	]
	var message = messages[galaxy % messages.size()]
	return {"title": "G%03d · %s" % [galaxy + 1, message[0]], "text": message[1], "image": message[2]}
