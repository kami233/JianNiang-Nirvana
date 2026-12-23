extends SceneTree
const Bridge=preload("res://scripts/original_brain/original_battle_card_sync_candidate_stage93d7k3.gd")
const Ordered=preload("res://scripts/original_brain/original_battle_ordered_candidate_stage93d7d.gd")
const Store=preload("res://scripts/original_brain/original_a13b_reset_store_stage91a13b.gd")
var checks: int=0
func _initialize() -> void:
    create_timer(600.0,true,false,true).timeout.connect(func():quit(3));call_deferred("_run")
func ck(ok: bool,tag: String) -> bool:
    if not ok:push_error("93D7K3_CHECK_FAIL "+tag);quit(2);return false
    checks+=1;print("93D7K3_CHECK_PASS "+tag);return true
func same(a: Variant,b: Variant) -> bool:
    return Store.new().call("_same",a,b)
func fenced(r: Dictionary) -> bool:
    return not r.get("published",true) and not r.get("settlement_authorized",true) and not r.get("commit_allowed",true) and not r.get("complete_settlement",true) and r.get("event_intents",[1]).is_empty()
func blocked(r: Dictionary,reason: String) -> bool:
    return not r.get("ok",false) and r.get("reason")==reason and not r.has("state") and not r.has("receipt") and fenced(r)
func _run() -> void:
    var f: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8K1_INPUT")))
    var n: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8K3_SYNC")))
    var e: Variant=JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8K3_EXPECTED")))
    if not ck(f is Dictionary and n is Dictionary and e is Dictionary,"INPUT"):return
    var b: RefCounted=Bridge.new();var pve: Dictionary=f["cases"]["PVE_WIN"];var pvc: Dictionary=f["cases"]["PVC_WIN"];var pvp: Dictionary=f["cases"]["PVP_BOX"]
    OS.set_environment("JN_O13_T8K3_EXPLICIT_TEST","0")
    if not ck(blocked(b.call("open_k3"),"READ_SCOPE"),"DEFAULT_FENCE"):return
    OS.set_environment("JN_O13_T8K3_EXPLICIT_TEST","1");OS.set_environment("JN_O13_T8F_WRITE","1")
    if not ck(blocked(b.call("open_k3"),"READ_SCOPE"),"WRITE_FENCE"):return
    OS.set_environment("JN_O13_T8F_WRITE","0")
    var path: String=OS.get_environment("JN_O13_T8K3_SYNC");OS.set_environment("JN_O13_T8K3_SYNC",OS.get_environment("JN_O13_T8K1_INPUT"))
    if not ck(blocked(b.call("open_k3"),"FIXTURE_HASH"),"FIXTURE_HASH_FENCE"):return
    OS.set_environment("JN_O13_T8K3_SYNC",path)
    var opened: Dictionary=b.call("open_k3")
    if not ck(opened.get("ok",false) and opened["generation"]==287 and opened["token"]==f["token_287"],"ACTUAL_HEAD"):return
    var r: Dictionary=b.call("candidate_k3","PVE_WIN",pve["packet"],pve["raw"],n)
    if not r.get("ok",false):print("K3_REASON "+str(r))
    if not ck(r.get("ok",false) and fenced(r),"COMBINED_CANDIDATE"):return
    var rc: Dictionary=r["receipt"];var d: RefCounted=Ordered.new()
    if not ck(same(r["state"],e["state"]),"FULL_STATE"):return
    if not ck(same(rc["changes"],e["changes"]) and rc["changes"][0]["instance_id"]==904 and rc["changes"][1]["instance_id"]==902,"INSTANCE_NOT_ARRAY_ORDER"):return
    var c: Dictionary={}
    for card in r["state"]["cards"]:c[int(card["m_card_inst_id"])]=card
    if not ck(c[902]["m_NowHp"]==2700 and c[902]["m_NowDamagedState"]==3 and c[904]["m_NowHp"]==547 and c[904]["m_NowDamagedState"]==1,"HP_DAMAGE_EXPLICIT"):return
    if not ck(c[902]["m_NowMaxHp"]==4000 and c[904]["m_NowMaxHp"]==601,"MAX_HP_UNCHANGED"):return
    if not ck(c[901]["m_NowHp"]==300 and c[903]["m_NowHp"]==450 and c[903]["m_NowDamagedState"]==2,"SAME_CONFIG_OTHER_INSTANCE_UNCHANGED"):return
    if not ck(rc["leader_instance"]==902 and rc["leader_postbattle_path"]==e["leader_path"] and rc["leader_postbattle_fixture_bound"],"LEADER_POSTSTATE_REFERENCE"):return
    if not ck(same(rc["reward_event_intents"],e["reward_events"]) and same(rc["sync_event_intents"],e["sync_events"]) and not rc["cross_stream_order_certified"],"EVENT_STREAMS_NOT_DISPATCHED"):return
    if not ck(rc["base_generation"]==287 and rc["base_token"]==f["token_287"] and rc["transaction_key"]!=f["historical_key"] and rc["candidate_sha256"]==d.call("hash_d",r["state"]) and rc["notification_sha256"]==d.call("hash_d",n),"RECEIPT_ANCHORS"):return
    if not ck(b.call("verify_k3","PVE_WIN",pve["packet"],pve["raw"],n,rc),"RECOMPUTE"):return
    var forged: Dictionary=rc.duplicate(true);forged["changes"][0]["after_damage"]=3;forged.erase("receipt_sha256");forged["receipt_sha256"]=d.call("hash_d",forged)
    if not ck(not b.call("verify_k3","PVE_WIN",pve["packet"],pve["raw"],n,forged),"REHASHED_RECEIPT_TAMPER"):return
    var x: Dictionary=n.duplicate(true);x["code"]=9002020
    if not ck(blocked(b.call("candidate_k3","PVE_WIN",pve["packet"],pve["raw"],x),"SYNC_BINDING"),"CODE_FENCE"):return
    x=n.duplicate(true);x["base_token"]=f["token_288"]
    if not ck(blocked(b.call("candidate_k3","PVE_WIN",pve["packet"],pve["raw"],x),"SYNC_BINDING"),"STALE_NOTIFICATION"):return
    x=n.duplicate(true);x["identity"]=pvc["identity"]
    if not ck(blocked(b.call("candidate_k3","PVE_WIN",pve["packet"],pve["raw"],x),"SYNC_BINDING"),"OTHER_BATTLE"):return
    x=n.duplicate(true);x["count"]=1
    if not ck(blocked(b.call("candidate_k3","PVE_WIN",pve["packet"],pve["raw"],x),"COUNT"),"COUNT_FENCE"):return
    x=n.duplicate(true);x["rows"][1]=[904,547,1,601]
    if not ck(blocked(b.call("candidate_k3","PVE_WIN",pve["packet"],pve["raw"],x),"DUPLICATE_INSTANCE"),"DUPLICATE_ATOMIC"):return
    x=n.duplicate(true);x["rows"][1][0]=903
    if not ck(blocked(b.call("candidate_k3","PVE_WIN",pve["packet"],pve["raw"],x),"NON_MEMBER"),"OTHER_OWNED_CARD_ATOMIC"):return
    x=n.duplicate(true);x["rows"][1][0]=9999
    if not ck(blocked(b.call("candidate_k3","PVE_WIN",pve["packet"],pve["raw"],x),"NON_MEMBER"),"UNKNOWN_CARD_ATOMIC"):return
    x=n.duplicate(true);x["rows"].pop_back();x["count"]=1
    if not ck(blocked(b.call("candidate_k3","PVE_WIN",pve["packet"],pve["raw"],x),"COVERAGE"),"MISSING_MEMBER_ATOMIC"):return
    x=n.duplicate(true);x["rows"][1][1]=2699
    if not ck(blocked(b.call("candidate_k3","PVE_WIN",pve["packet"],pve["raw"],x),"REPORT_HP_MISMATCH"),"REPORT_HP_MISMATCH"):return
    x=n.duplicate(true);x["rows"][1][3]=9999
    if not ck(blocked(b.call("candidate_k3","PVE_WIN",pve["packet"],pve["raw"],x),"MAX_HP_MISMATCH"),"MAX_HP_FENCE"):return
    x=n.duplicate(true);x["rows"][1][2]=256
    if not ck(blocked(b.call("candidate_k3","PVE_WIN",pve["packet"],pve["raw"],x),"WIRE_RANGE"),"UCHAR_FENCE"):return
    x=n.duplicate(true);x["rows"][1][2]=4
    if not ck(blocked(b.call("candidate_k3","PVE_WIN",pve["packet"],pve["raw"],x),"DAMAGE_DOMAIN"),"DAMAGE_DOMAIN_FENCE"):return
    x=n.duplicate(true);x["rows"][1][2]=2
    if not ck(blocked(b.call("candidate_k3","PVE_WIN",pve["packet"],pve["raw"],x),"FIXTURE_CONTENT"),"UNISSUED_DAMAGE_FENCE"):return
    x=n.duplicate(true);x["rows"][1][1]=-1
    if not ck(blocked(b.call("candidate_k3","PVE_WIN",pve["packet"],pve["raw"],x),"WIRE_RANGE"),"UINT_FENCE"):return
    if not ck(blocked(b.call("candidate_k3","PVC_WIN",pvc["packet"],pvc["raw"],n),"OPENING_ENERGY_ADMISSION") and blocked(b.call("candidate_k3","PVP_BOX",pvp["packet"],pvp["raw"],n),"OPENING_PVP_POINTS"),"REWARD_ADMISSION_PRESERVED"):return
    var again: Dictionary=b.call("candidate_k3","PVE_WIN",pve["packet"],pve["raw"],n)
    if not ck(same(again,r),"DETERMINISTIC"):return
    again["state"]["cards"][1]["m_NowHp"]=0;again["receipt"]["notification"]["rows"][0][1]=0
    if not ck(same(b.call("candidate_k3","PVE_WIN",pve["packet"],pve["raw"],n),r) and same(n["rows"],[[904,547,1,601],[902,2700,3,4000]]),"DETACHED_RESULT"):return
    if not ck(b.call("unchanged_k3"),"NO_LEDGER_MUTATION"):return
    OS.set_environment("JN_O13_T8K3_EXPLICIT_TEST","0")
    if not ck(blocked(b.call("candidate_k3","PVE_WIN",pve["packet"],pve["raw"],n),"READ_SCOPE"),"CLOSED_SCOPE"):return
    var file: FileAccess=FileAccess.open(OS.get_environment("JN_O13_T8K3_WITNESS"),FileAccess.WRITE)
    if not ck(file!=null,"WITNESS"):return
    file.store_string(JSON.stringify(r));file.close();print("93D7K3_PASS checks="+str(checks));quit(0)
