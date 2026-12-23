extends RefCounted
# Private synthetic candidate only. No writer lease, commit, event dispatch or ledger mutation.
const T8DStore=preload("res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd")
const T8DContext=preload("res://scripts/original_brain/original_battle_context_owner_preflight_stage93d7c.gd")
const PHASES=["BEGIN","SETTLING","LAST_HIT","BOX_REVEAL_COMPLETE"]
const MODES=["PVC","PVE","PVP","JingJi","Plunder","Limited","Repair","Expedition","SociatyFight"]
func hash_d(v: Variant) -> String:
    return JSON.stringify(v,"",true,true).sha256_text()
func deny_d(reason: String,index: int=-1,trace: Array=[]) -> Dictionary:
    # Failure never exposes a candidate state, commit receipt or dispatchable events.
    return {"ok":false,"reason":reason,"failed_index":index,"completed_intent_ids":trace.duplicate(),"published":false,"settlement_authorized":false,"complete_settlement":false}
func scope_d(state: Dictionary,plan: Dictionary,store: RefCounted) -> bool:
    return OS.get_environment("JN_O13_T8D_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8C_EXPLICIT_TEST")=="1" and state.get("scope")=="O9D_EXPLICIT_TEST_ONLY" and store.call("valid_state",state) and state["packet_context"]["m_MyId"]==123 and plan.get("scope")=="SYNTHETIC_INTENT_ONLY" and plan.get("publishable")==false and plan.get("settlement_authorized")==false and plan.get("real_player_bound")==false and plan.get("identity") is String and str(plan["identity"]).begins_with("123:TEST_")
func hex_d(v: Variant) -> bool:
    if not v is String or v.length()!=64: return false
    for i in range(v.length()):
        if not "0123456789abcdefABCDEF".contains(v.substr(i,1)): return false
    return true
func resource_d(store: RefCounted,state: Dictionary,ops: Array) -> Dictionary:
    return store.call("_derive",state,ops)
func apply_d(store: RefCounted,ctx: RefCounted,state: Dictionary,raw: Dictionary,config: Dictionary,scene: int,idx: int,mode: String) -> Dictionary:
    var op: String=str(raw.get("operation",""))
    var amount: Variant=raw.get("requested_delta")
    if op in ["AddMoney","AddGold"]:
        if op=="AddMoney" and amount==null and mode=="PVE" and raw["phase"]=="BEGIN" and raw.get("source")=="GBattle:GetPvECostMoney()": amount=0
        if not store.call("_integer",amount,0,2147483647): return deny_d("DIRECT_DELTA_RANGE")
        return resource_d(store,state,[{"domain":"m_money" if op=="AddMoney" else "m_gold","delta":int(amount)}])
    if op in ["GainItem","GainItemCurrency"]:
        var r: Variant=raw.get("source_row")
        if not r is Dictionary or not store.call("_integer",r.get("m_type"),0,3) or not store.call("_integer",r.get("m_item_id"),1,4294967295) or not store.call("_integer",r.get("m_item_inst_id"),0,4294967295): return deny_d("GAIN_ROW")
        if r.has("m_hit") and r["m_hit"]!=1: return deny_d("UNCLAIMED_BOX_ROW")
        if r.has("m_quantity"): return deny_d("GAIN_QUANTITY_ALIAS_HELD")
        var lv: Variant=r.get("m_item_level",1)
        if lv==null: lv=1
        if not store.call("_integer",lv,0,255): return deny_d("GAIN_LEVEL")
        var row: Dictionary={"m_type":int(r["m_type"]),"m_item_id":int(r["m_item_id"]),"m_item_inst_id":int(r["m_item_inst_id"]),"m_level":int(lv)}
        if row["m_type"]!=2:
            # Inspect only at its actual position. Never grant the instance or recipe.
            var pre: Dictionary=ctx.call("instances_c",state,[{"phase":raw["phase"],"row":row}])
            var reason: String="INSTANCE_OR_RECIPE_HELD"
            if pre.get("ok",false) and pre.get("rows",[]).size()==1: reason+=":"+str(pre["rows"][0].get("reason","UNKNOWN"))
            return deny_d(reason)
        var id: int=row["m_item_id"]
        if id>=1300000000 or (id>=1000000000 and id<1100000000):
            # SCMaster passes the reason string as bLimited (Lua truthy) for energy.
            var base: int=1300000000 if id>=1300000000 else 1000000000
            var count: int=row["m_item_inst_id"]
            var unit: int=id-base
            if count>0 and unit>2147483647/count: return deny_d("GAIN_CURRENCY_OVERFLOW")
            var n: int=unit*count
            if op!="GainItemCurrency" or raw.get("currency")!=("reputation" if base==1300000000 else "energy") or amount!=n: return deny_d("GAIN_CURRENCY_BINDING")
            return ctx.call("context_c",state,"AddReputation" if base==1300000000 else "AddEnergy",[n] if base==1300000000 else [n,true],config)
        var converted: Dictionary=store.call("_gain_ops",[row])
        if not converted.get("ok",false): return deny_d("GAIN_OWNER_HELD:"+str(converted.get("reason","UNKNOWN")))
        if op=="GainItemCurrency":
            if converted["deltas"].size()!=1: return deny_d("GAIN_CURRENCY_BINDING")
            var d: Dictionary=converted["deltas"][0]
            if d.get("domain")!=("m_money" if raw.get("currency")=="money" else "m_gold" if raw.get("currency")=="gold" else "INVALID") or d.get("delta")!=amount: return deny_d("GAIN_CURRENCY_BINDING")
        return resource_d(store,state,converted["deltas"])
    if op in ["AddExp","AddExploit","AddReputation","AddCampWarPVEPoints","AddCampWarPVPPoints"]:
        return ctx.call("context_c",state,op,[amount],config)
    if op in ["StepFBProcess","StepFBExProcess"]:
        return ctx.call("context_c",state,op,[scene,idx],config)
    if op in ["SetSceneStar","AddSceneTimes"]:
        var expected_table: String="RestrictScene" if mode=="Limited" else "MaintainScene" if mode=="Repair" else "countryScene" if scene>=3000 else "ActivityScenes" if scene>=2500 else "NormalScenes" if scene<400 else ""
        var source_rows: Array=config.get("scenes",{}).get(expected_table,{}).get(str(scene),[])
        var source_ix: int=idx if mode in ["Limited","Repair"] else idx+1
        if expected_table.is_empty() or source_ix<1 or source_ix>source_rows.size(): return deny_d("SCENE_MODE_CONFIG")
    if op=="SetSceneStar":
        if not store.call("_integer",raw.get("star"),0,3): return deny_d("STAR_RANGE")
        return ctx.call("scene_c",state,"star",scene,idx,int(raw["star"]),config)
    if op=="AddSceneTimes":
        if amount!=1: return deny_d("COUNTER_DELTA_SCOPE")
        return ctx.call("scene_c",state,"counter",scene,idx,1,config)
    if op=="AddEnergy":
        # Explicit admission fence, not a change to the original AddEnergy arithmetic.
        var cfg: String=str(raw.get("config",""));var tables: Dictionary=config.get("scenes",{})
        var expected_cfg: String="RestrictScene" if mode=="Limited" else "MaintainScene" if mode=="Repair" else "countryScene" if scene>=3000 else "ActivityScenes" if scene>=2500 else "NormalScenes" if scene<400 else ""
        var ix: int=idx if mode in ["Limited","Repair"] else idx+1
        if cfg!=expected_cfg or raw.get("index")!=ix or ix<1: return deny_d("SCENE_ENERGY_BINDING")
        var rows: Array=tables.get(cfg,{}).get(str(scene),[])
        if ix>rows.size() or not store.call("_integer",rows[ix-1].get("energy"),0,255): return deny_d("SCENE_ENERGY_CONFIG")
        if int(state["packet_context"]["m_energy"])<int(rows[ix-1]["energy"]): return deny_d("ENERGY_ADMISSION")
        return ctx.call("context_c",state,"SceneEnergy",[cfg,scene,ix],config)
    return deny_d("OWNER_HELD:"+op)
func source_rank_d(mode: String,phase: String,op: String) -> int:
    if phase in ["LAST_HIT","BOX_REVEAL_COMPLETE"]: return 0 if op in ["GainItem","GainItemCurrency"] else -1
    if phase=="BEGIN":
        if mode=="PVE": return ["AddMoney","AddCampWarPVEPoints"].find(op)
        if mode=="PVP": return ["AddCampWarPVPPoints"].find(op)
        return -1
    var normalized: String="GainItem" if op=="GainItemCurrency" else "StepFBProcess" if op=="StepFBExProcess" else op
    var order: Array=[]
    match mode:
        "PVC": order=["StepFBProcess","GainItem","AddMoney","AddGold","AddExploit","AddExp","SetSceneStar","AddSceneTimes","AddEnergy"]
        "PVE","PVP": order=["GainItem","AddMoney","AddGold","AddExploit","AddExp"]
        "Limited","Repair": order=["GainItem","AddMoney","AddGold","AddExploit","AddExp","SetSceneStar","AddSceneTimes","AddEnergy"]
        "JingJi": order=["AddReputation","ConditionalArenaCost"]
        "Plunder": order=["GainItem","RobCounter"]
        "Expedition": order=["GainItem","AddMoney","AddGold","AddYuanzhengbi"]
    return order.find(normalized)
func candidate_d(state: Dictionary,plan: Dictionary,config: Dictionary,generation: int,token: String) -> Dictionary:
    var store: RefCounted=T8DStore.new();var ctx: RefCounted=T8DContext.new()
    if not scope_d(state,plan,store): return deny_d("SCOPE_OR_STATE")
    if generation<1 or not hex_d(token) or not hex_d(plan.get("report_sha256")) or not hex_d(plan.get("context_sha256")): return deny_d("ANCHOR_SHAPE")
    if not plan.get("mode") in MODES or not plan.get("intents") is Array or plan["intents"].size()>128 or not plan.get("blockers") is Array or not plan.get("attacker_win") is bool: return deny_d("PLAN_SHAPE")
    if "REPLAY_OR_SKIP_NO_PUBLISH" in plan["blockers"]: return deny_d("REPLAY_OR_SKIP")
    if plan["mode"]=="SociatyFight": return deny_d("SOCIETY_OWNER_HELD")
    if plan["intents"].is_empty() and not (plan["mode"]=="PVC" and not plan["attacker_win"]): return deny_d("EMPTY_PLAN_HELD")
    var seen: Dictionary={};var seen_ops: Dictionary={};var last_phase: int=-1;var last_rank: int=-1;var scene: int=-1;var idx: int=-1
    for raw in plan["intents"]:
        if not raw is Dictionary or not raw.get("phase") in PHASES or not raw.get("operation") is String or not raw.get("intent_id") is String: return deny_d("INTENT_SHAPE")
        var phase: int=PHASES.find(raw["phase"]);var id: String=raw["intent_id"]
        if phase<last_phase: return deny_d("PHASE_ORDER")
        if phase!=last_phase: last_rank=-1
        last_phase=phase
        if not id.begins_with(str(plan["identity"])+":"+str(raw["phase"])+":"+str(raw["operation"])+":") or seen.has(id): return deny_d("INTENT_ID")
        seen[id]=true
        var rank: int=source_rank_d(str(plan["mode"]),str(raw["phase"]),str(raw["operation"]))
        if rank<0 or rank<last_rank: return deny_d("SOURCE_ORDER")
        last_rank=rank
        var op_key: String=str(raw["phase"])+":"+str(rank)
        if not raw["operation"] in ["GainItem","GainItemCurrency"]:
            if seen_ops.has(op_key): return deny_d("DUPLICATE_SOURCE_OPERATION")
            seen_ops[op_key]=true
        if raw["operation"] in ["StepFBProcess","StepFBExProcess","SetSceneStar","AddSceneTimes"]:
            if not store.call("_integer",raw.get("sceneid"),0,32767) or not store.call("_integer",raw.get("fightidx"),0,255): return deny_d("SCENE_BINDING")
            if scene!=-1 and (scene!=int(raw["sceneid"]) or idx!=int(raw["fightidx"])): return deny_d("SCENE_BINDING")
            scene=int(raw["sceneid"]);idx=int(raw["fightidx"])
    # This is an ordered evaluator, not a trusted plan generator. T8A remains the source of plans.
    var next: Dictionary=state.duplicate(true);var steps: Array=[];var ids: Array=[]
    for raw in plan["intents"]:
        var before_hash: String=hash_d(next)
        var r: Dictionary=apply_d(store,ctx,next,raw,config,scene,idx,str(plan["mode"]))
        if not r.get("ok",false): return deny_d(str(r.get("reason","OWNER_FAILURE")),ids.size(),ids)
        if r.get("published",true) or r.get("settlement_authorized",false) or not r.get("state") is Dictionary or not store.call("valid_state",r["state"]): return deny_d("OWNER_POST_STATE",ids.size(),ids)
        for k in ["cards","bag","forms","book","schema","scope"]:
            if not store.call("_same",r["state"][k],state[k]): return deny_d("NON_OWNER_DRIFT",ids.size(),ids)
        next=r["state"]
        ids.append(raw["intent_id"])
        steps.append({"id":raw["intent_id"],"phase":raw["phase"],"operation":raw["operation"],"before":before_hash,"after":hash_d(next),"event_intents":r.get("event_intents",r.get("events",[])).duplicate(true)})
    var receipt: Dictionary={"kind":"BATTLE_CANDIDATE_PREFLIGHT_ONLY_V1","identity":plan["identity"],"base_generation":generation,"base_token":token,"base_state_sha256":hash_d(state),"plan_sha256":hash_d(plan),"config_sha256":hash_d(config),"candidate_sha256":hash_d(next),"steps":steps,"trusted_identity":false,"commit_allowed":false,"published":false}
    receipt["receipt_sha256"]=hash_d(receipt)
    return {"ok":true,"state":next,"receipt":receipt,"candidate_changed":not store.call("_same",state,next),"published":false,"settlement_authorized":false,"complete_settlement":false,"master_blocked":14}
func verify_receipt_d(state: Dictionary,plan: Dictionary,config: Dictionary,generation: int,token: String,receipt: Dictionary) -> bool:
    # A matching receipt is evidence of repeatable calculation, not authentication or replay authorization.
    var expected: Dictionary=candidate_d(state,plan,config,generation,token)
    return expected.get("ok",false) and T8DStore.new().call("_same",expected["receipt"],receipt)
