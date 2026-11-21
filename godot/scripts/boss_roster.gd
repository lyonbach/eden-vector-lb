class_name BossRoster
extends RefCounted

const NAMES = [
	"VARKON", "ORVEX", "SARETH", "KORDA", "NYRAX", "THALEN", "ZORVA", "VEYRA", "ARKHEL", "MORVEN",
	"DRAKIS", "ISEL", "KHEZRA", "NAEV", "RHYX", "VOLGRAN", "ELVORA", "SORN", "MAZREK", "ILYTH",
	"TARVOS", "VEKH", "ASHARA", "KORVIN", "VELDRIS", "ORENA", "ZHAAL", "NEMRA", "KRYSS", "SAEL",
	"VAROSH", "YLENA", "RHEKAR", "AXIRA", "MORDAL", "KESH", "SEVRA", "TYRAN", "NORVAK", "AZIEL",
	"GHOR", "EMBRIS", "XALEN", "RAZHA", "ILVEX", "KAER", "SORAYA", "DRELL", "ITHRA", "VESK",
	"NAZIR", "OZHEK", "MYRRA", "TALGOR", "ESKARA", "VENDEL", "KHOZ", "ALYRA", "SKARTH", "REYTH",
	"URDAN", "IXORA", "VHAL", "NERATH", "KOZRA", "EIRIS", "ZURAK", "OMRETH", "VAEL", "SHENRA",
	"KADREK", "YTHRA", "MAEVOR", "XENYA", "TORVAL", "OSKARIS", "ZHYRA", "ELDRAN", "KAELIS", "MORXA",
	"VEZHRAN", "IOLEN", "KRAEV", "SERAYA", "THORIX", "UVERA", "MYZEK", "AETHRA", "KORZEL", "NARETH",
	"ZAREK", "VEYLIN", "GHAROS", "ISSARA", "OZRYN", "TELVAK", "NAERIS", "XORATH", "ARKYRA", "VORAKH"
]
const PRIMARY_NAMES = ["KIZIL YELPAZE", "PULSAR TARAMASI", "YÖRÜNGE HALKASI", "ÇİFT MAKAS", "İYON MIZRAKLARI", "AVCI TORPİDOLARI", "GEÇİT MAYINLARI", "SARMAL AKINTI", "KORONA KÜRELERİ", "RAY YAYLIMI"]
const SYSTEM_NAMES = ["STANDART", "IŞIN DESTEĞİ", "GÜDÜM", "SPİRAL", "AYRIŞMA", "FRENLEME", "ŞOK", "ÇAPRAZ", "YANKI", "REZONANS"]
const Appearance = preload("res://scripts/boss_appearance.gd")
static var ship_cache: Dictionary = {}
static var portrait_cache: Dictionary = {}

static func loadout(galaxy: int) -> Dictionary:
	var n = clampi(galaxy,0,99)
	return {"primary":n%10,"system":n/10,"title":PRIMARY_NAMES[n%10]+" / "+SYSTEM_NAMES[n/10]}

static func ship_art(identity: int) -> Texture2D:
	if not ship_cache.has(identity):
		if ship_cache.size()>=6: ship_cache.erase(ship_cache.keys()[0])
		var detailed = "res://assets/bosses/ships/boss_%03d_v2.webp" % (identity + 1)
		ship_cache[identity]=load(detailed if ResourceLoader.exists(detailed) else "res://assets/bosses/ships/boss_%03d.svg" % (identity+1))
	return ship_cache[identity]

static func portrait(identity: int) -> Texture2D:
	if not portrait_cache.has(identity):
		if portrait_cache.size()>=6: portrait_cache.erase(portrait_cache.keys()[0])
		var detailed = "res://assets/bosses/portraits/captain_%03d_v2.jpg" % (identity + 1)
		portrait_cache[identity]=load(detailed if ResourceLoader.exists(detailed) else "res://assets/bosses/portraits/captain_%03d.svg" % (identity+1))
	return portrait_cache[identity]

static func accent(identity: int) -> Color:
	return Appearance.accent(identity)

static func clear_cache() -> void:
	ship_cache.clear(); portrait_cache.clear()
