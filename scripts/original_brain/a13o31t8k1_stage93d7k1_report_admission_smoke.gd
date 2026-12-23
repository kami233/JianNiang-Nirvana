extends SceneTree
const BridgeK1=preload("res://scripts/original_brain/original_battle_report_admission_stage93d7k1.gd")
const DecodeK1=preload("res://scripts/original_brain/original_fight_report_parser_stage93d6t6a.gd")
const HBridgeK1=preload("res://scripts/original_brain/original_battle_result_owner_preflight_stage93d7h.gd")
var checks: int=0
func _initialize() -> void:
    create_timer(600.0,true,false,true).timeout.connect(func():quit(3));call_deferred("_run")
func ck(ok: bool,tag: String) -> bool:
    if not ok:push_error("93D7K1_CHECK_FAIL "+tag);quit(2);return false
    checks+=1;print("93D7K1_CHECK_PASS "+tag);return true
func same(a: Variant,b: Variant) -> bool:
    if a is Dictionary and b is Dictionary:
        if a.size()!=b.size():return false
        for k in a:
            if not b.has(k) or not same(a[k],b[k]):return false
        return true
    if a is Array and b is Array:
        if a.size()!=b.size():return false
        for i in range(a.size()):
            if not same(a[i],b[i]):return false
        return true
    if (a is int or a is float) and (b is int or b is float):return float(a)==float(b)
    return typeof(a)==typeof(b) and a==b
func readonly(v: Dictionary) -> bool:
    return not v.get("trusted_identity",true) and not v.get("settlement_authorized",true) and not v.get("published",true) and not v.get("live_page_binding_allowed",true) and v.get("event_intents",[1]).is_empty()
func write_witness(v: Dictionary) -> bool:
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8K1_WITNESS"),FileAccess.WRITE)
    if f==null:return false
    f.store_string(JSON.stringify(v));f.close();return true
func _run() -> void:
    var mode: String=OS.get_environment("JN_O13_T8K1_MODE")
    var f: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8K1_INPUT")))
    var expected: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8K1_DROPS")))
    if not ck(mode in ["BEFORE","AFTER"] and f is Dictionary and expected is Dictionary,"INPUT"):return
    var b: RefCounted=BridgeK1.new()
    OS.set_environment("JN_O13_T8K1_EXPLICIT_TEST","0")
    if not ck(b.call("open_k1").get("reason")=="READ_SCOPE","DEFAULT_FENCE"):return
    OS.set_environment("JN_O13_T8K1_EXPLICIT_TEST","1");OS.set_environment("JN_O13_T8F_WRITE","1")
    if not ck(b.call("open_k1").get("reason")=="READ_SCOPE","WRITE_FENCE"):return
    OS.set_environment("JN_O13_T8F_WRITE","0")
    var opened: Dictionary=b.call("open_k1")
    if mode=="AFTER":
        if not ck(opened.get("reason")=="ANCHOR_V287" and readonly(opened),"V288_RETRO_BIND_FENCE"):return
        var old: RefCounted=HBridgeK1.new();var paid: Dictionary=old.call("read_h",f["historical_key"])
        if not ck(paid.get("ok",false) and paid["generation"]==288 and paid["token"]==f["token_288"] and paid["skip_settling"] and paid["skip_popup_grants"] and not paid["live_page_binding_allowed"],"HISTORIC_RECEIPT_UNCHANGED"):return
        if not ck(write_witness({"generation":288,"token":paid["token"],"receipt_sha256":paid["receipt_sha256"],"retro_binding":opened}),"WITNESS"):return
        print("93D7K1_PASS mode=AFTER checks="+str(checks));quit(0);return
    if not ck(opened.get("ok",false) and opened["generation"]==287 and opened["token"]==f["token_287"],"V287_SEMANTIC_HEAD"):return
    var members: Array=b.call("members_k1",0)
    if not ck(same(members,f["members"]) and members.size()==2 and members[0]["instance_id"]==902 and members[1]["instance_id"]==904,"ACTUAL_FORM_SNAPSHOT"):return
    if not ck(members[0]["pos"]==0 and members[1]["pos"]==2 and b.call("members_k1",8)[0]["instance_id"]==935,"POSITION_NOT_COMPACTED"):return
    var out: Dictionary={};var keys: Array=[]
    for tag in ["PVC_WIN","PVE_WIN","PVP_BOX"]:
        var case_data: Dictionary=f["cases"][tag]
        var r: Dictionary=b.call("probe_k1",tag,case_data["packet"],case_data["raw"])
        if not r.get("ok",false):print("K1_REASON "+str(r))
        if not ck(r.get("ok",false) and r["raw_sha256"]==case_data["raw_sha256"] and same(r["packet"],case_data["packet"]) and r["generation"]==287 and r["token"]==f["token_287"] and r["formation_orientation"]==0,tag+"_RAW_REQUEST_HEAD"):return
        if not ck(r["leader_instance"]==902 and r["leader_prebattle_path"]=="Res/Cards/Alats/151102002_1.png" and not r["leader_postbattle_bound"] and same(r["members"],members),tag+"_LEADER_PRESTATE"):return
        var rows: Array=r["hp_rows"];var ui: Array=r["result"]["m_cardsXueLiang"]
        if not ck(rows.size()==2 and ui.size()==2 and rows[0]["instance_id"]==902 and rows[1]["instance_id"]==904 and rows[0]["m_resultHP"]==2700 and rows[1]["m_resultHP"]==547 and is_equal_approx(float(ui[0]["percentage"]),67.5) and is_equal_approx(float(ui[1]["percentage"]),54700.0/601.0),tag+"_HP_PROJECTION"):return
        if not ck(same(r["result"]["m_drop_items"],expected[tag]) and readonly(r) and r["transaction_key"]!=f["historical_key"] and not keys.has(r["transaction_key"]),tag+"_DROPS_AND_FENCE"):return
        keys.append(r["transaction_key"]);out[tag]=r
    if not ck(out["PVC_WIN"]["result"]["m_star"]==3 and out["PVC_WIN"]["result"]["m_attacker_win"] and out["PVC_WIN"]["result"]["m_exp"]==5,"PVC_STAR_REWARD"):return
    if not ck(out["PVE_WIN"]["result"]["m_star"]==0 and out["PVE_WIN"]["result"]["m_exp"]==0 and out["PVE_WIN"]["result"]["m_exploit"]==0 and out["PVE_WIN"]["result"]["m_gold"]==2 and out["PVE_WIN"]["result"]["m_consume_cell_pve_times"],"PVE_WIRE_FIELDS_AND_SWAP"):return
    var box: Dictionary=out["PVP_BOX"]["box"]
    if not ck(box.get("ok",false) and box["rows"].size()==3 and box["hit_index"]==1 and box["rows"][1]["item"]["m_item_id"]==6076 and box["rows"][0]["item"]["m_hit"]==0 and box["rows"][2]["item"]["m_hit"]==0 and not box["visual_ready"],"PVP_FULL_BOX_CHOICES"):return
    var pvc: Dictionary=f["cases"]["PVC_WIN"];var req_wrong: Dictionary=pvc["packet"].duplicate(true);req_wrong["m_form_idx"]=8
    if not ck(b.call("probe_k1","PVC_WIN",req_wrong,pvc["raw"]).get("reason")=="REQUEST_BINDING","REQUEST_SWAP_FENCE"):return
    if not ck(b.call("probe_k1","PVC_WIN",pvc["packet"],f["archived_raw"]).get("reason")=="RAW_BINDING" and b.call("probe_k1","PVC_WIN",pvc["packet"],f["cases"]["PVE_WIN"]["raw"]).get("reason")=="RAW_BINDING","UNRELATED_REPORT_FENCE"):return
    var archived: Dictionary=DecodeK1.parse_report(f["archived_raw"])
    if not ck(not archived.is_empty() and not b.call("match_report_k1",archived["report"],members).get("ok",false),"ARCHIVED_FORM_MISMATCH"):return
    var report: Dictionary=pvc["decoded"]["report"].duplicate(true);report["m_fighters"][0]["m_card_id"]=151102912
    if not ck(b.call("match_report_k1",report,members).get("reason")=="CARD_CONFIG","CONFIG_FENCE"):return
    report=pvc["decoded"]["report"].duplicate(true);report["m_fighters"][0]["m_hp"]+=1
    if not ck(b.call("match_report_k1",report,members).get("reason")=="INITIAL_HP","PRE_HP_FENCE"):return
    report=pvc["decoded"]["report"].duplicate(true);report["m_fighters"].append(report["m_fighters"][0].duplicate(true))
    if not ck(b.call("match_report_k1",report,members).get("reason")=="FIGHTER_POSITION","DUPLICATE_POSITION_FENCE"):return
    report=pvc["decoded"]["report"].duplicate(true);report.erase("m_fighters_hp")
    if not ck(b.call("match_report_k1",report,members).get("reason")=="FINAL_HP_ABSENT","ABSENT_HP_FENCE"):return
    report=pvc["decoded"]["report"].duplicate(true);report["m_fighters_hp"].pop_back()
    if not ck(b.call("match_report_k1",report,members).get("reason")=="FINAL_HP_COVERAGE","MISSING_HP_FENCE"):return
    report=pvc["decoded"]["report"].duplicate(true);report["m_fighters_hp"][1]["fPos"]=0
    if not ck(b.call("match_report_k1",report,members).get("reason")=="FINAL_HP_POSITION","DUPLICATE_HP_FENCE"):return
    report=pvc["decoded"]["report"].duplicate(true);report["m_fighters_hp"][0]["fHP"]=4001
    if not ck(b.call("match_report_k1",report,members).get("reason")=="FINAL_HP_RANGE","HP_RANGE_FENCE"):return
    report=pvc["decoded"]["report"].duplicate(true);report["m_fighters_hp"][0]["fHP"]=0
    if not ck(b.call("match_report_k1",report,members)["rows"][0]["m_resultHP"]==0,"EXPLICIT_ZERO_HP"):return
    var again: Dictionary=b.call("probe_k1","PVC_WIN",pvc["packet"],pvc["raw"])
    if not ck(same(again,out["PVC_WIN"]),"DETERMINISTIC"):return
    again["members"][0]["instance_id"]=999
    if not ck(same(b.call("probe_k1","PVC_WIN",pvc["packet"],pvc["raw"]),out["PVC_WIN"]),"DETACHED_PROJECTION"):return
    if not ck(b.call("unchanged_k1"),"NO_LEDGER_MUTATION"):return
    if not ck(write_witness(out),"WITNESS"):return
    print("93D7K1_PASS mode=BEFORE checks="+str(checks));quit(0)
