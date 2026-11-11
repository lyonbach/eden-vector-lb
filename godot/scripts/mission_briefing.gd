class_name MissionBriefing
extends RefCounted

static func destination(state) -> int:
	return mini(999,state.galaxy*10+state.stage+2)

static func captain(state) -> String:
	return ExpeditionLog.CAPTAINS[state.galaxy%ExpeditionLog.CAPTAINS.size()]

static func title(event: Dictionary,galaxy: int) -> String:
	if event.type not in ["surface","cave"]:return str(event.name)+" / "+ExpeditionText.t(event.type)
	return str(event.name)+" / "+ExpeditionText.t("biome_"+ExpeditionBiomes.profile(event,galaxy).kind)

static func body(state,event: Dictionary) -> String:
	var target=ExpeditionBiomes.target_count(event)
	var minimum=int(ExpeditionBiomes.minimum_time(event))
	var limit=int(event.duration)
	var goal="";var method="";var danger=""
	match str(event.type):
		"surface","cave":
			goal=ExpeditionText.t("scan_goal")%[target,minimum]
			method=ExpeditionText.t("scan_method")%limit
			danger=ExpeditionText.t(event.type+"_danger")
			if int(event.get("challenge",0))>=1:danger+="\n"+ExpeditionText.t("challenge_help")
		"rescue":
			var dest=destination(state)
			goal=ExpeditionText.t("rescue_goal")%[captain(state),dest/10+1,dest%10+1]
			method=ExpeditionText.t("rescue_method")%minimum
			danger=ExpeditionText.t("friendly_danger")
		"probe":
			goal=ExpeditionText.t("probe_goal")%limit
			method=ExpeditionText.t("probe_help")
			danger=ExpeditionText.t("friendly_danger")
	var reward=ExpeditionBiomes.reward(event,state.galaxy)
	var reward_detail = ExpeditionText.t("gear_unknown_reward")
	if reward in ExpeditionLog.available_gears(state):
		reward_detail = ExpeditionText.t(reward) + "\n" + ExpeditionText.t(reward + "_help")
	return ExpeditionText.t("objective_title")+"\n"+goal+"\n\n"+ExpeditionText.t("method_title")+"\n"+method+"\n\n"+ExpeditionText.t("danger_title")+"\n"+danger+"\n\n"+ExpeditionText.t("reward_title")+" · +1 XENIT\n"+reward_detail+"\n\n"+ExpeditionText.t("salvage_help")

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
