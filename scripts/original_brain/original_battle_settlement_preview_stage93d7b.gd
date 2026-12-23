extends RefCounted
# Private calculation only. No attach, writer lease, commit, or Master publication.
const Store = preload("res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd")
const PHASES = ["BEGIN", "SETTLING", "LAST_HIT", "BOX_REVEAL_COMPLETE"]
func deny_b(reason: String) -> Dictionary:
    return {"ok":false,"reason":reason,"published":false,"settlement_authorized":false}
func preview_b(state: Dictionary, plan: Dictionary) -> Dictionary:
    if OS.get_environment("JN_O13_T8B_EXPLICIT_TEST")!="1": return deny_b("SCOPE")
    var store: RefCounted=Store.new()
    if not store.call("valid_state",state) or int(state["packet_context"]["m_MyId"])!=123 or state.get("scope")!="O9D_EXPLICIT_TEST_ONLY": return deny_b("STATE")
    if plan.get("scope")!="SYNTHETIC_INTENT_ONLY" or plan.get("publishable")!=false or plan.get("settlement_authorized")!=false or plan.get("real_player_bound")!=false or not str(plan.get("identity","")).begins_with("123:TEST_"): return deny_b("PLAN_SCOPE")
    if not plan.get("intents") is Array or not plan.get("blockers") is Array: return deny_b("PLAN_SHAPE")
    if "REPLAY_OR_SKIP_NO_PUBLISH" in plan["blockers"]: return deny_b("REPLAY_OR_SKIP")
    var seen: Dictionary={}
    for raw in plan["intents"]:
        if not raw is Dictionary or not raw.get("phase") in PHASES or not raw.get("intent_id") is String or not str(raw["intent_id"]).begins_with(str(plan["identity"])+":") or seen.has(raw["intent_id"]): return deny_b("INTENT_ID")
        seen[raw["intent_id"]]=true
    var next: Dictionary=state.duplicate(true)
    var phases: Dictionary={}
    for phase in PHASES:
        var ops: Array=[]
        var routed: Array=[]
        var held: Array=[]
        var acquisitions: Array=[]
        for raw in plan["intents"]:
            if raw["phase"]!=phase: continue
            var op: String=str(raw.get("operation",""))
            var iid: String=raw["intent_id"]
            if op in ["AddMoney","AddGold"] and raw.get("requested_delta")!=null:
                var amount: Variant=raw["requested_delta"]
                if not store.call("_integer",amount,0,2147483647): return deny_b("DIRECT_DELTA_RANGE")
                ops.append({"domain":"m_money" if op=="AddMoney" else "m_gold","delta":int(amount)})
                routed.append(iid)
            elif op in ["GainItem","GainItemCurrency"]:
                var r: Variant=raw.get("source_row")
                if not r is Dictionary or not store.call("_integer",r.get("m_type"),0,3) or not store.call("_integer",r.get("m_item_id"),1,4294967295) or not store.call("_integer",r.get("m_item_inst_id"),0,4294967295): return deny_b("GAIN_ROW")
                var lv: Variant=r.get("m_item_level")
                if lv==null: lv=1
                if not store.call("_integer",lv,0,255): return deny_b("GAIN_LEVEL")
                var row: Dictionary={"m_type":int(r["m_type"]),"m_item_id":int(r["m_item_id"]),"m_item_inst_id":int(r["m_item_inst_id"]),"m_level":int(lv)}
                if row["m_type"]==2:
                    var converted: Dictionary=store.call("_gain_ops",[row])
                    if converted.get("ok",false):
                        ops.append_array(converted["deltas"])
                        routed.append(iid)
                    else: held.append({"id":iid,"reason":converted.get("reason","GAIN_BLOCKED")})
                elif row["m_type"] in [0,1]:
                    var candidate: Dictionary=store.call("acquisition_plan",next,row)
                    acquisitions.append({"id":iid,"row":row,"candidate":candidate})
                    held.append({"id":iid,"reason":candidate.get("reason","INSTANCE_RECEIPT_REQUIRED")})
                else: held.append({"id":iid,"reason":"RECIPE_OWNER_UNRESOLVED"})
            else: held.append({"id":iid,"reason":"OWNER_OR_CONFIG_UNRESOLVED"})
        var events: Array=[]
        var before: Dictionary=next["resources"].duplicate(true)
        if not ops.is_empty():
            var result: Dictionary=store.call("_derive",next,ops)
            if not result.get("ok",false): return deny_b("DERIVE_"+phase+":"+str(result.get("reason","UNKNOWN")))
            if result.get("published",true) or not result.get("state") is Dictionary: return deny_b("PUBLISH_FENCE")
            next=result["state"]
            events=result["event_intents"]
        phases[phase]={"ops":ops,"routed":routed,"held":held,"acquisitions":acquisitions,"before":before,"after":next["resources"].duplicate(true),"events":events}
    for k in state:
        if k!="resources" and not store.call("_same",next[k],state[k]): return deny_b("NON_RESOURCE_DRIFT")
    if not store.call("valid_state",next): return deny_b("POST_STATE")
    return {"ok":true,"state":next,"phases":phases,"published":false,"settlement_authorized":false,"complete_settlement":false,"master_blocked":14}
