extends SceneTree
const L=preload("res://scripts/original_brain/original_battle_request_preflight_stage93d7l.gd")
var checks: int=0
func _initialize() -> void:
    create_timer(600.0,true,false,true).timeout.connect(func():quit(3));call_deferred("_run")
func ck(ok: bool,tag: String) -> bool:
    if not ok:push_error("93D7L_CHECK_FAIL "+tag);quit(2);return false
    checks+=1;print("93D7L_CHECK_PASS "+tag);return true
func safe_result(v: Dictionary) -> bool:
    return not v.get("admitted",true) and not v.get("trusted_identity",true) and not v.get("published",true) and not v.get("settlement_authorized",true) and not v.get("real_transport",true) and v.get("event_intents",[1]).is_empty()
func _run() -> void:
    var b: RefCounted=L.new()
    OS.set_environment("JN_O13_T8L_EXPLICIT_TEST","0")
    if not ck(b.call("open_l").get("reason")=="READ_SCOPE","DEFAULT_FENCE"):return
    OS.set_environment("JN_O13_T8L_EXPLICIT_TEST","1");OS.set_environment("JN_O13_T8F_WRITE","1")
    if not ck(b.call("open_l").get("reason")=="READ_SCOPE","WRITE_FENCE"):return
    OS.set_environment("JN_O13_T8F_WRITE","0")
    var config: String=OS.get_environment("JN_O13_T8L_CONFIG");OS.set_environment("JN_O13_T8L_CONFIG",config+".missing")
    if not ck(b.call("open_l").get("reason")=="CONFIG_HASH","CONFIG_FENCE"):return
    OS.set_environment("JN_O13_T8L_CONFIG",config)
    var opened: Dictionary=b.call("open_l")
    if not ck(opened.get("ok",false) and opened["generation"]==287 and not opened["published"],"V287_SEMANTIC_HEAD"):return
    var pvc: Dictionary={"m_form_idx":0,"m_scene_id":0,"m_fight_idx":0};var pve: Dictionary={"m_form_idx":0,"m_map_id":1,"m_town_idx":0};var pvp: Dictionary=pve.duplicate(true);pvp["m_target_player_id"]=456
    var a: Dictionary=b.call("probe_l","PVC",pvc);var e: Dictionary=b.call("probe_l","PVE",pve);var p: Dictionary=b.call("probe_l","PVP",pvp)
    if not ck(a.get("ok",false) and a["reason"]=="ENERGY" and not a["source_ready"] and a["scene"]["energy"]==6,"PVC_ACTUAL_NO_ENERGY"):return
    if not ck(e.get("ok",false) and e["source_ready"] and e["conditions"]["pve"]==5 and not e["admitted"],"PVE_LOCAL_READY_TARGET_HELD"):return
    if not ck(p.get("ok",false) and p["reason"]=="PVP_POINTS" and p["conditions"]["pvp"]==0,"PVP_ACTUAL_NO_POINTS"):return
    if not ck(a["members"].size()==2 and a["members"][0]["pos"]==0 and a["members"][1]["pos"]==2 and a["members"][0]["instance_id"]==902 and a["members"][1]["instance_id"]==904,"POSITION_AND_INSTANCE"):return
    if not ck(a["card_records"].size()==2 and a["card_records"][0]["m_NowHp"]==2800 and a["card_records"][1]["m_NowHp"]==597 and a["card_records"][1]["m_NowMaxHp"]==601,"RAW_CARD_SNAPSHOT"):return
    if not ck(a["request_code"]==1053 and e["request_code"]==1520 and p["request_code"]==1522 and a["response_code"]==9002020 and e["dest"]==122 and p["wire"].size()==4 and p["wire"][3]["type"]=="UINT","WIRE_ROUTE"):return
    if not ck(a["wire"][0]["field"]=="m_form_idx" and a["wire"][1]["field"]=="m_scene_id" and a["wire"][2]["field"]=="m_fight_idx" and a["wire"][0]["type"]=="UCHAR" and a["wire"][1]["type"]=="UINT","WIRE_ORDER"):return
    if not ck(safe_result(a) and safe_result(e) and safe_result(p),"NO_ADMISSION_OR_EVENTS"):return
    if not ck(b.call("probe_l","PVE",pvc).get("reason")=="REQUEST_FIELDS","CROSS_MODE_FIELDS"):return
    var bad: Dictionary=pvc.duplicate(true);bad["m_energy"]=99
    if not ck(b.call("probe_l","PVC",bad).get("reason")=="REQUEST_FIELDS","CLIENT_COST_FENCE"):return
    bad=pvc.duplicate(true);bad["m_fight_idx"]=256
    if not ck(b.call("probe_l","PVC",bad).get("reason")=="REQUEST_RANGE","UCHAR_FENCE"):return
    bad=pvc.duplicate(true);bad["m_scene_id"]=4294967296
    if not ck(b.call("probe_l","PVC",bad).get("reason")=="REQUEST_RANGE","UINT_FENCE"):return
    bad=pvc.duplicate(true);bad["m_fight_idx"]=0.5
    if not ck(b.call("probe_l","PVC",bad).get("reason")=="REQUEST_RANGE","FRACTION_FENCE"):return
    bad=pvc.duplicate(true);bad["m_form_idx"]=8
    if not ck(b.call("probe_l","PVC",bad).get("reason")=="FORM_SCOPE","EXPEDITION_FORM_FENCE"):return
    bad=pvc.duplicate(true);bad["m_scene_id"]=399
    if not ck(b.call("probe_l","PVC",bad).get("reason")=="SCENE_CONFIG","UNKNOWN_SCENE_FENCE"):return
    bad=pvc.duplicate(true);bad["m_fight_idx"]=255
    if not ck(b.call("probe_l","PVC",bad).get("reason")=="SCENE_CONFIG","UNKNOWN_FIGHT_FENCE"):return
    bad=pvp.duplicate(true);bad["m_target_player_id"]=0
    if not ck(b.call("probe_l","PVP",bad).get("reason")=="TARGET_ID","ZERO_TARGET_FENCE"):return
    if not ck(b.call("probe_l","Expedition",pve).get("reason")=="MODE","MODE_SCOPE"):return
    var raw: String=FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8L_ORACLE"))
    if not ck(raw.sha256_text()=="2f927c7f1dacb60bf5c93b9aec191e6b20cd2964dfeb5d84d87744d0515291e2","ORACLE_FIXTURE_HASH"):return
    var tests: Array=JSON.parse_string(raw)
    var observed: Dictionary={}
    for t in tests:
        var row: Dictionary=b.call("scene_l",int(t["scene"]),int(t["idx"])) if t["mode"]=="PVC" else {}
        var got: String=b.call("source_gate_l",t["mode"],row,t["conditions"])
        if got!=t["expected"]:print("ORACLE_DETAIL "+str(t)+" got="+got)
        if not ck(got==t["expected"],"LUA_"+str(t["name"])):return
        observed[t["name"]]=got
    var again: Dictionary=b.call("probe_l","PVC",pvc)
    again["members"][0]["instance_id"]=999;again["card_records"][0]["m_NowHp"]=0;again["scene"]["energy"]=0
    var detached: Dictionary=b.call("probe_l","PVC",pvc)
    if not ck(detached["members"][0]["instance_id"]==902 and detached["card_records"][0]["m_NowHp"]==2800 and detached["scene"]["energy"]==6,"DETACHED_SNAPSHOT"):return
    if not ck(b.call("unchanged_l"),"NO_LEDGER_MUTATION"):return
    var f: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8L_WITNESS"),FileAccess.WRITE)
    if f!=null:f.store_string(JSON.stringify({"PVC":a,"PVE":e,"PVP":p,"oracle":observed},"",true,true));f.close()
    if not ck(f!=null,"WITNESS"):return
    print("93D7L_PASS checks="+str(checks));quit(0)
