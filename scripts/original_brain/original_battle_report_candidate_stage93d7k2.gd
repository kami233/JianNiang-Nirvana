extends RefCounted
# Fixture-only report -> existing ordered candidate. No writer, notification synthesis, UI or dispatch.
const Admission=preload("res://scripts/original_brain/original_battle_report_admission_stage93d7k1.gd")
const Ordered=preload("res://scripts/original_brain/original_battle_ordered_candidate_stage93d7d.gd")
const Context=preload("res://scripts/original_brain/original_battle_context_owner_preflight_stage93d7c.gd")
const Store=preload("res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd")
const CONFIG_SHA="acf138cc7416321357928b102ce4fa05f7928c39e5f311c17e443c84f023c661"
var _admission: RefCounted
var _state: Dictionary={}
var _config: Dictionary={}
var _token: String=""
func scope_k2() -> bool:
    return OS.get_environment("JN_O13_T8K2_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8K1_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8D_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8C_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_T8F_WRITE")=="0" and OS.get_environment("JN_O9D_CUTPOINT").is_empty()
func deny_k2(reason: String, plan: Dictionary={}) -> Dictionary:
    return {"ok":false,"reason":reason,"plan":plan.duplicate(true),"published":false,"settlement_authorized":false,"commit_allowed":false,"complete_settlement":false,"event_intents":[]}
func open_k2() -> Dictionary:
    _state={};_config={};_token="";_admission=null
    if not scope_k2():return deny_k2("READ_SCOPE")
    var path: String=OS.get_environment("JN_O13_T8K2_CONFIG")
    if FileAccess.get_sha256(path).to_lower()!=CONFIG_SHA:return deny_k2("CONFIG_HASH")
    var config: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
    if not config is Dictionary:return deny_k2("CONFIG")
    var admission: RefCounted=Admission.new()
    var opened: Dictionary=admission.call("open_k1")
    if not opened.get("ok",false):return deny_k2(str(opened.get("reason","ADMISSION")))
    var head: Dictionary=admission.get("_head_k1")
    if head.get("generation")!=287 or not Store.new().call("valid_state",head["state"]):return deny_k2("HEAD")
    _admission=admission;_state=head["state"].duplicate(true);_token=opened["token"];_config=config
    return {"ok":true,"generation":287,"token":_token,"published":false,"settlement_authorized":false}
func add_k2(rows: Array,identity: String,phase: String,op: String,args: Dictionary) -> void:
    var row: Dictionary=args.duplicate(true)
    row["phase"]=phase;row["operation"]=op;row["intent_id"]=identity+":"+phase+":"+op+":"+str(rows.size());rows.append(row)
func plan_k2(binding: Dictionary) -> Dictionary:
    # Internal: caller must obtain binding from pinned K1 raw+request admission.
    var id: String=binding["identity"];var data: Dictionary=binding["result"];var mode: String=data["m_fightType"];var rows: Array=[];var packet: Dictionary=binding["packet"]
    var drops: Dictionary=data["m_drop_items"]
    if not mode in ["PVC","PVE","PVP"] or not data["m_attacker_win"] or not drops["m_sociatydrops"].is_empty():return {}
    if mode=="PVC":
        var scene: int=int(packet["m_scene_id"]);var idx: int=int(packet["m_fight_idx"])
        if scene<0 or scene>=200:return {}
        add_k2(rows,id,"SETTLING","StepFBProcess",{"sceneid":scene,"fightidx":idx})
    elif mode=="PVE":
        if not data["m_consume_cell_pve_times"] or data["m_consume_cell_pvp_times"] or not drops["m_boxes"].is_empty():return {}
        add_k2(rows,id,"BEGIN","AddMoney",{"requested_delta":null,"source":"GBattle:GetPvECostMoney()"})
        add_k2(rows,id,"BEGIN","AddCampWarPVEPoints",{"requested_delta":-1})
    elif mode=="PVP":
        if not data["m_consume_cell_pvp_times"] or data["m_consume_cell_pve_times"]:return {}
        add_k2(rows,id,"BEGIN","AddCampWarPVPPoints",{"requested_delta":-1})
    for row in drops["m_normaldrops"]:
        add_k2(rows,id,"SETTLING","GainItem",{"source_row":row})
    for pair in [["AddMoney","m_money"],["AddGold","m_gold"],["AddExploit","m_exploit"],["AddExp","m_exp"]]:
        add_k2(rows,id,"SETTLING",pair[0],{"requested_delta":data[pair[1]]})
    if mode=="PVC":
        var scene: int=int(packet["m_scene_id"]);var idx: int=int(packet["m_fight_idx"])
        add_k2(rows,id,"SETTLING","SetSceneStar",{"sceneid":scene,"fightidx":idx,"star":data["m_star"]})
        add_k2(rows,id,"SETTLING","AddSceneTimes",{"sceneid":scene,"fightidx":idx,"requested_delta":1})
        add_k2(rows,id,"SETTLING","AddEnergy",{"config":"NormalScenes","index":idx+1})
    for row in drops["m_extradrops"]:
        add_k2(rows,id,"LAST_HIT","GainItem",{"source_row":row})
    if not drops["m_boxes"].is_empty():
        if mode!="PVP" or not binding["box"].get("ok",false):return {}
        var hits: int=0
        for row in drops["m_boxes"]:
            if row.get("m_hit")==1:
                hits+=1;add_k2(rows,id,"BOX_REVEAL_COMPLETE","GainItem",{"source_row":row})
        if hits!=1:return {}
    var d: RefCounted=Ordered.new()
    return {"identity":id,"scope":"SYNTHETIC_INTENT_ONLY","mode":mode,"attacker_win":true,"publishable":false,"settlement_authorized":false,"real_player_bound":false,"blockers":["REAL_SETTLEMENT_FROZEN","STORE_OP_NOT_REGISTERED","TRUSTED_BATTLE_ID_UNBOUND","CARD_SYNC_OWNER_PENDING"],"report_sha256":binding["raw_sha256"],"context_sha256":d.call("hash_d",{"packet":packet,"members":binding["members"],"transaction_key":binding["transaction_key"],"generation":binding["generation"],"token":binding["token"]}),"intents":rows}
func binding_k2(name: String,packet: Dictionary,raw: String) -> Dictionary:
    if not scope_k2() or _admission==null or _state.is_empty():return deny_k2("READ_SCOPE")
    var bound: Dictionary=_admission.call("probe_k1",name,packet,raw)
    if not bound.get("ok",false):return deny_k2(str(bound.get("reason","ADMISSION")))
    return bound
func candidate_k2(name: String,packet: Dictionary,raw: String) -> Dictionary:
    var bound: Dictionary=binding_k2(name,packet,raw)
    if not bound.get("ok",false):return bound
    var plan: Dictionary=plan_k2(bound)
    if plan.is_empty():return deny_k2("PLAN_SCOPE")
    var ctx: Dictionary=_state["packet_context"]
    if plan["mode"]=="PVC":
        var scene: String=str(int(packet["m_scene_id"]));var idx: int=int(packet["m_fight_idx"])
        var scene_rows: Array=_config["scenes"]["NormalScenes"].get(scene,[])
        if idx<0 or idx>=scene_rows.size():return deny_k2("SCENE_CONFIG",plan)
        if int(ctx["m_energy"])<int(scene_rows[idx]["energy"]):return deny_k2("OPENING_ENERGY_ADMISSION",plan)
    if plan["mode"]=="PVE" and int(ctx["m_camp_war_pve_points"])<=0:return deny_k2("OPENING_PVE_POINTS",plan)
    if plan["mode"]=="PVP" and int(ctx["m_camp_war_pvp_points"])<=0:return deny_k2("OPENING_PVP_POINTS",plan)
    var d: RefCounted=Ordered.new()
    var result: Dictionary=d.call("candidate_d",_state,plan,_config,287,_token)
    if not result.get("ok",false):return deny_k2(str(result.get("reason","ORDERED")),plan)
    var receipt: Dictionary={"kind":"REPORT_BOUND_PRIVATE_REWARD_CANDIDATE_V1","scope":"T8K2_FIXTURE_ONLY","identity":bound["identity"],"transaction_key":bound["transaction_key"],"raw_sha256":bound["raw_sha256"],"request_code":bound["request_code"],"response_code":bound["response_code"],"packet":bound["packet"],"binding_sha256":d.call("hash_d",bound),"members":bound["members"],"hp_rows":bound["hp_rows"],"box":bound["box"],"ordered_receipt":result["receipt"],"card_sync_pending":true,"card_sync_code":9003090,"leader_postbattle_bound":false,"trusted_identity":false,"commit_allowed":false,"published":false,"complete_settlement":false}
    receipt["receipt_sha256"]=d.call("hash_d",receipt)
    return {"ok":true,"plan":plan,"state":result["state"],"receipt":receipt,"published":false,"settlement_authorized":false,"commit_allowed":false,"complete_settlement":false,"event_intents":[]}
func verify_k2(name: String,packet: Dictionary,raw: String,receipt: Dictionary) -> bool:
    var expected: Dictionary=candidate_k2(name,packet,raw)
    return expected.get("ok",false) and Store.new().call("_same",expected["receipt"],receipt)
func diagnostic_k2(name: String,packet: Dictionary,raw: String) -> Dictionary:
    # Only detached arithmetic test, NOT a legitimate opening, head, or receipt.
    var bound: Dictionary=binding_k2(name,packet,raw)
    if not bound.get("ok",false):return bound
    var plan: Dictionary=plan_k2(bound)
    if plan.is_empty() or not plan["mode"] in ["PVC","PVP"]:return deny_k2("DIAGNOSTIC_SCOPE")
    var c: RefCounted=Context.new();var d: RefCounted=Ordered.new()
    var prep: Dictionary=c.call("context_c",_state,"AddEnergy" if plan["mode"]=="PVC" else "AddCampWarPVPPoints",[6,false] if plan["mode"]=="PVC" else [10],_config)
    if not prep.get("ok",false):return deny_k2("DIAGNOSTIC_PREP")
    var detached: Dictionary=prep["state"]
    var r: Dictionary=d.call("candidate_d",detached,plan,_config,287,d.call("hash_d",detached))
    if not r.get("ok",false):return deny_k2(str(r.get("reason","DIAGNOSTIC_ORDERED")))
    var p: Dictionary=r["state"]["packet_context"]
    return {"ok":true,"scope":"DETACHED_FUNDED_ARITHMETIC_ONLY","ledger_anchor":false,"resources":r["state"]["resources"],"energy":p["m_energy"],"pvp_points":p["m_camp_war_pvp_points"],"pvp_timer":p["m_camp_war_pvp_restore_seconds_left"],"exp":p["m_exp"],"exploit":p["m_exploit"],"normal_stars":p["m_copy_map_stars"],"counters":p["m_fight_counter_set"],"ongoing_scene":p["m_ongoing_copy_map_id"],"ongoing_idx":p["m_ongoing_fight_idx"],"published":false,"settlement_authorized":false,"commit_allowed":false,"complete_settlement":false,"event_intents":[]}
func unchanged_k2() -> bool:
    return scope_k2() and _admission!=null and _admission.call("unchanged_k1")
