class_name Loc
extends RefCounted

const LANGUAGES = {"tr":"Türkçe", "en":"English", "it":"Italiano", "de":"Deutsch", "es":"Español", "ru":"Русский"}
static var locale: String = "tr"
static var messages: Dictionary = {}
static var templates: Array = []
static var cache: Dictionary = {}
static var fragments: Array = []
static var amount_prefix: RegEx

static func configure(code: String) -> void:
	locale = code if LANGUAGES.has(code) else "tr"
	TranslationServer.set_locale(locale)
	messages.clear(); templates.clear(); cache.clear(); fragments.clear()
	if locale == "tr": return
	amount_prefix=RegEx.new();amount_prefix.compile("^([0-9.,]+[kM]? +)(.+)$")
	var path = "res://data/locales/"+locale+".json"
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	if parsed is Dictionary: messages = parsed
	var format = RegEx.new(); format.compile("%[-+0-9.]*[sdf]")
	for source in messages:
		var matches = format.search_all(source)
		if matches.is_empty():
			if source.length()>20 or source.begins_with(" ") or source.ends_with(" "):
				fragments.append(source)
			continue
		var pattern = "(?s)^"; var start = 0; var target: String = messages[source]; var slots: Array = []
		for item in matches:
			pattern += regex_escape(source.substr(start,item.get_start()-start).replace("%%","%"))
			var token = item.get_string()
			pattern += "(.+?)" if token.ends_with("s") else "([-+0-9.,]+)"
			slots.append(token); start = item.get_end()
		pattern += regex_escape(source.substr(start).replace("%%","%"))+"$"
		var rx = RegEx.new()
		if rx.compile(pattern) == OK: templates.append({"rx":rx,"target":target,"slots":slots,"weight":source.length()})
	templates.sort_custom(func(a,b): return a.weight > b.weight)
	fragments.sort_custom(func(a,b):return a.length()>b.length())

static func regex_escape(value: String) -> String:
	var result = ""
	for character in value:
		result += "\\"+character if character in "\\.^$|?*+()[]{}" else character
	return result

static func t(source: String) -> String:
	if locale == "tr" or source.is_empty() or FleetNames.is_ship_name(source): return source
	if cache.has(source): return cache[source]
	var result = render(source,0)
	if cache.size() > 2048: cache.clear()
	cache[source] = result
	return result

static func render(source: String, depth: int) -> String:
	if FleetNames.is_ship_name(source):return source
	if messages.has(source): return str(messages[source])
	if depth > 10: return source
	var clean=source.strip_edges()
	if not clean.is_empty() and clean!=source:
		var start=source.find(clean)
		return source.substr(0,start)+render(clean,depth+1)+source.substr(start+clean.length())
	for entry in templates:
		var match_value: RegExMatch = entry.rx.search(source)
		if match_value == null: continue
		var value: String = entry.target; var format = RegEx.new(); format.compile("%[-+0-9.]*[sdf]")
		var placeholders = format.search_all(value)
		if placeholders.size() != entry.slots.size(): continue
		for i in range(placeholders.size()-1,-1,-1):
			var item: RegExMatch = placeholders[i]
			var captured = render(match_value.get_string(i+1),depth+1) if entry.slots[i].ends_with("s") else match_value.get_string(i+1)
			value = value.substr(0,item.get_start())+captured+value.substr(item.get_end())
		return value.replace("%%","%")
	for prefix in ["✓ ","○ ","● "]:
		if source.begins_with(prefix): return prefix+render(source.substr(prefix.length()),depth+1)
	# Split complete UI fields before trimming a translated suffix or an amount.
	# Otherwise "01 / FÜZE" loses the space before '/', and "HESAPLAŞMA · ..."
	# loses the space after '·', leaving the remaining Turkish field unmatched.
	for separator in ["\n\n","\n"," · "," / "," → "," + ","   "]:
		if source.contains(separator):
			var pieces = source.split(separator); var translated: PackedStringArray=[]
			for piece in pieces: translated.append(render(piece,depth+1))
			return separator.join(translated)
	var numeric=amount_prefix.search(source)
	if numeric!=null: return numeric.get_string(1)+render(numeric.get_string(2),depth+1)
	for fragment in fragments:
		if fragment==source: continue
		if source.begins_with(fragment): return str(messages[fragment])+render(source.substr(fragment.length()),depth+1)
		if source.ends_with(fragment): return render(source.substr(0,source.length()-fragment.length()),depth+1)+str(messages[fragment])
	return source
