class_name SaveSlots
extends RefCounted

const COUNT = 4

static func key(index: int) -> String:
	return "manual_%d" % (index+1)

static func rows() -> Array:
	var result: Array = []
	for i in COUNT:
		var data = SaveStore.read(key(i))
		result.append({"index":i,"name":str(data.get("slot_name",ExpeditionText.t("save_name")+" "+str(i+1))),"data":data})
	return result

static func write(index: int,name: String,snapshot: Dictionary) -> bool:
	if index<0 or index>=COUNT or not snapshot.get("run") is Dictionary or not snapshot.get("world") is Dictionary: return false
	var data = snapshot.duplicate(true)
	data.slot_name=name.replace("\n"," ").replace("\r"," ").strip_edges().left(32)
	if data.slot_name.is_empty(): data.slot_name=ExpeditionText.t("save_name")+" "+str(index+1)
	data.saved_at=Time.get_unix_time_from_system()
	return SaveStore.write(key(index),data)

static func latest() -> String:
	var chosen = ""; var newest = -1.0
	for row in rows():
		if row.data.get("run") is Dictionary and float(row.data.get("saved_at",0))>newest:
			chosen=key(row.index); newest=float(row.data.get("saved_at",0))
	return chosen
