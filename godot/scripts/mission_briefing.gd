class_name MissionBriefing
extends RefCounted

static func destination(state) -> int:
	return mini(999,state.galaxy*10+state.stage+2)

static func captain(state) -> String:
	return ExpeditionLog.CAPTAINS[state.galaxy%ExpeditionLog.CAPTAINS.size()]

static func title(event: Dictionary,galaxy: int) -> String:
	if event.type not in ["surface","cave"]:return str(event.name)+" / "+ExpeditionText.t(event.type)
	return str(event.name)+" / "+ExpeditionText.t("biome_"+ExpeditionBiomes.profile(event,galaxy).kind)

static func opening_line(event: Dictionary) -> String:
	return ExpeditionText.t("brief_signal_" + str(event.type))

static func body(state,event: Dictionary) -> String:
	var paragraphs: PackedStringArray = [opening_line(event)]
	var minimum := ceili(ExpeditionBiomes.minimum_time(event))
	match str(event.type):
		"surface", "cave":
			var survey := ExpeditionText.t("brief_survey") % [ExpeditionBiomes.target_count(event), minimum, int(event.duration)]
			paragraphs.append(survey + " " + ExpeditionText.t("brief_terrain_" + event.type))
		"rescue":
			paragraphs.append(ExpeditionText.t("brief_rescue") % [captain(state), minimum])
		"probe":
			paragraphs.append(ExpeditionText.t("brief_probe"))
	var reward := ExpeditionBiomes.reward(event,state.galaxy)
	var detail := ExpeditionText.t("brief_blueprint")
	if ExpeditionLog.available_gears(state).has(reward):
		detail = ExpeditionText.t("brief_known_gear") % [ExpeditionText.t(reward), ExpeditionText.t(reward + "_help")]
	paragraphs.append(ExpeditionText.t("brief_reward") + " " + detail)
	if event.type == "rescue":
		var dest := destination(state)
		var follow := ExpeditionText.t("brief_rescue_occupied")
		if state.exploration.passenger.is_empty():
			follow = ExpeditionText.t("brief_rescue_follow") % [dest / 10 + 1, dest % 10 + 1]
		paragraphs.append(follow)
	return "\n\n".join(paragraphs)

static func status(world) -> String:
	var e:Dictionary=world.run.exploration.activity
	var left=maxi(0,ceili(float(e.duration)-world.run.route_time))
	if e.type=="rescue":return ExpeditionText.t("flight_rescue")%[captain(world.run),float(world.mission.get("progress",0)),int(world.mission.get("hp",0)),left]
	if e.type=="probe":return ExpeditionText.t("probe_hp")%maxi(0,int(world.mission.get("hp",0)))+" · %ds"%left
	return ExpeditionText.t("flight_scan")%[int(world.mission.get("taken",0)),ExpeditionBiomes.target_count(e),maxi(0,ceili(ExpeditionBiomes.minimum_time(e)-world.run.route_time)),left]

static func passenger_status(state) -> String:
	var p:Dictionary=state.exploration.passenger
	if p.is_empty():return ""
	return ExpeditionText.t("escort_status")%[str(p.name),int(p.destination)/10+1,int(p.destination)%10+1,maxi(0,int(p.hp))]
