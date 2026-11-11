class_name ExpeditionLog
extends RefCounted

const GEARS = ["wingmate", "lattice", "ion", "broadside", "prism", "repulsor"]
const CAPTAINS = ["Mira Sol", "Ada Voss", "Enzo Vale", "Nika Orlov", "Lina Reyes", "Orion Reed"]

static func empty() -> Dictionary:
	return {"activity":{}, "completed":{}, "blueprints":{}, "gears":{}, "active_gear":"", "xenite":0, "passenger":{}, "contracts":{}, "decisions":{}}

static func restore(data) -> Dictionary:
	var result = empty()
	if not data is Dictionary: return result
	for key in ["activity","completed","blueprints","gears","passenger","contracts","decisions"]:
		if data.get(key) is Dictionary: result[key] = data[key].duplicate(true)
	result.xenite = clampi(int(data.get("xenite",0)),0,9999)
	for id in result.gears.keys():
		if not GEARS.has(id): result.gears.erase(id)
		else: result.gears[id] = clampi(int(result.gears[id]),1,12)
	result.active_gear = str(data.get("active_gear","")) if GEARS.has(data.get("active_gear","")) else ""
	return result

static func active(state) -> bool:
	return not state.exploration.activity.is_empty()

static func event_key(state) -> String:
	return "%d:%d" % [state.galaxy,state.stage]

static func scheduled(galaxy: int,stage: int) -> bool:
	return stage in [1,4,7] or (galaxy%5==4 and stage in [3,6])

static func offer(state) -> Dictionary:
	if state.in_belt or active(state) or state.route != 2 or not scheduled(state.galaxy,state.stage) or state.exploration.completed.has(event_key(state)): return {}
	var index = state.stage / 3
	var type = ["surface","cave","rescue"][(state.galaxy+index)%3]
	if state.stage in [3,6]:type=["surface","cave"][(state.galaxy/5+[3,6].find(state.stage))%2]
	var seed = Campaign.encounter_seed(state.galaxy,state.stage,7)
	return {"key":event_key(state),"type":type,"challenge":1,"challenge_progress":state.galaxy*10+state.stage,"duration":90.0 if type=="rescue" else 116.0+float(seed%3)*8,"min_duration":68.0 if type=="rescue" else 92.0+float(seed%3)*8,"target":5,"biome":(state.galaxy+index*2)%6,"seed":seed,"name":ExpeditionBiomes.site_name(state.galaxy,state.stage)}

static func needs_choice(state) -> bool:
	var proposal=offer(state)
	return not proposal.is_empty() and not state.exploration.decisions.has(proposal.key)

static func decide(state,choice: String) -> void:
	var proposal=offer(state)
	if not proposal.is_empty():state.exploration.decisions[proposal.key]=choice

static func start(state, proposal: Dictionary) -> bool:
	if proposal.is_empty() or active(state) or state.in_belt: return false
	if state.exploration.completed.has(proposal.key): return false
	state.exploration.decisions[proposal.key]="accepted"
	state.exploration.activity = proposal.duplicate(true)
	state.exploration.activity.return_time = state.route_time
	state.route_time = 0
	return true

static func finish(state, success: bool) -> Dictionary:
	if not active(state): return {}
	var event: Dictionary = state.exploration.activity.duplicate(true)
	state.exploration.activity.clear()
	state.route_time = float(event.get("return_time",0))
	if state.exploration.completed.has(event.key): return event
	state.exploration.completed[event.key] = "complete" if success else "failed"
	if event.type=="probe":
		finish_contract(state,str(event.contract),success)
	elif success:
		state.exploration.xenite += 1
		var gear = ExpeditionBiomes.reward(event,state.galaxy)
		unlock(state,gear)
		if event.type=="rescue" and state.exploration.passenger.is_empty():
			state.exploration.passenger={"name":CAPTAINS[state.galaxy%CAPTAINS.size()],"ship":Campaign.reward_id(state.galaxy),"destination":mini(999,state.galaxy*10+state.stage+2),"hp":100.0,"origin":state.galaxy*10+state.stage}
		state.collect("ferrite",12*state.mineral_yield()); state.collect("crystal",6*state.mineral_yield())
	return event

static func unlock(state, id: String) -> void:
	if not GEARS.has(id): return
	state.exploration.blueprints[id]=true
	if not state.exploration.gears.has(id): state.exploration.gears[id]=1
	if state.exploration.active_gear.is_empty(): state.exploration.active_gear=id

static func gear_tier(state, id: String = "") -> int:
	return int(state.exploration.gears.get(id if not id.is_empty() else state.exploration.active_gear,0))

static func available_gears(state) -> Array:
	return GEARS.filter(func(id): return state.exploration.blueprints.get(id, false) and gear_tier(state, id) > 0)

static func gear_cost(state, id: String) -> Dictionary:
	var tier = gear_tier(state,id)
	return {"ferrite":(40+tier*24)*state.mineral_yield(),"crystal":(18+tier*14)*state.mineral_yield(),"iridium":(2+tier)*state.mineral_yield()}

static func gear_lock(state, id: String) -> String:
	if not state.exploration.blueprints.get(id,false): return ExpeditionText.t("undiscovered")
	var tier = gear_tier(state,id)
	if tier>=12: return Loc.t("MAKSİMUM KADEME")
	var required = [0,5,20,50,100,180,280,400,540,680,820,950][tier]
	if state.total_progress()<required:return Loc.t("%d STAGE GEREKİR") % required
	return ""

static func upgrade_gear(state,id: String) -> bool:
	if not GEARS.has(id) or not gear_lock(state,id).is_empty(): return false
	var xenite = 1+gear_tier(state,id)
	if state.exploration.xenite<xenite or not state.pay(gear_cost(state,id)): return false
	state.exploration.xenite-=xenite; state.exploration.gears[id]=gear_tier(state,id)+1
	return true

static func equip_gear(state,id: String) -> bool:
	if id!="" and not state.exploration.blueprints.get(id,false): return false
	state.exploration.active_gear=id
	return true

static func contract_key(state) -> String:
	return "%d:%d" % [state.galaxy,mini(2,state.stage/4)]

static func contract_cost(state) -> Dictionary:
	var kind = (state.galaxy+mini(2,state.stage/4))%3
	var recipes = [{"ferrite":60,"crystal":24,"iridium":2},{"ferrite":32,"crystal":44,"cobalt":1},{"ferrite":48,"crystal":20,"iridium":5}]
	var cost: Dictionary = recipes[kind].duplicate()
	for key in cost: cost[key]*=state.mineral_yield()
	return cost

static func contract_done(state) -> bool:
	return state.exploration.contracts.has(contract_key(state))

static func reserve_contract(state) -> bool:
	if contract_done(state) or active(state) or not state.pay(contract_cost(state)): return false
	state.exploration.contracts[contract_key(state)]="pending"
	return true

static func finish_contract(state,key: String,success: bool) -> bool:
	if state.exploration.contracts.get(key,"")!="pending": return false
	state.exploration.contracts[key]="delivered" if success else "lost"
	if success:
		var aid: Dictionary = state.story_state.get("aid",{})
		aid[str(state.galaxy)]=true; state.story_state.aid=aid
		state.exploration.xenite+=1; unlock(state,"broadside")
	return true

static func arrive(state) -> String:
	var passenger: Dictionary = state.exploration.passenger
	if passenger.is_empty() or state.galaxy*10+state.stage<int(passenger.destination): return ""
	var name = str(passenger.name)
	state.exploration.passenger.clear(); state.exploration.xenite+=2
	state.collect("iridium",8*state.mineral_yield()); state.score+=2500
	return name

static func fleet(state,owned: Array) -> Array:
	return owned.filter(func(id):return not state.fleet_risk or not state.lost_ships.has(id))

static func no_fleet(state,owned: Array) -> bool:
	return fleet(state,owned).is_empty()
