extends SceneTree
const Owner=preload("res://scripts/original_brain/original_acquisition_owner_stage91a3.gd")
const Account=preload("res://scripts/original_brain/original_acquisition_handoff_stage91a3.gd")
const Store=preload("res://scripts/original_brain/original_acquisition_store_stage91a3.gd")
const SPECIAL_PACKET={"m_fabao_id":237300001,"m_fabao_inst_id":704,"m_level":1,"m_enchant_exp":0,"m_enchant_level":1,"m_enchant_prop_id1":600,"m_enchant_prop_id2":0,"m_enchant_prop_id3":0}
const GAIN_EVENTS=["Event_FabaoList_Changed","Event_RecipeList_Changed","Event_GainUseItem_Changed","Event_ItemList_Changed"]
var owner: RefCounted=Owner.new()
var account: RefCounted=Account.new()
var checks: int=0
var active: bool=false
var finished: bool=false
var notifications: Array=[]
var reentry_denied: bool=true
func finish(code: int) -> void:
    if finished: return
    finished=true
    owner.call("close")
    if active: account.call("close_account")
    quit(code)
func check(ok: bool,label: String) -> bool:
    if not ok:
        push_error("A12O11A3_CHECK_FAIL "+label)
        finish(2)
        return false
    checks+=1
    print("A12O11A3_CHECK_PASS "+label)
    return true
func _initialize() -> void:
    create_timer(90.0,true,false,true).timeout.connect(func():
        if not finished:
            push_error("A12O11A3_CHECK_FAIL WATCHDOG")
            finish(3))
    call_deferred("_run")
func view() -> Dictionary: return account.call("account_view")
func row(id: int,iid: int,typ: int,lv: int=1) -> Dictionary: return {"m_type":typ,"m_item_id":id,"m_item_inst_id":iid,"m_level":lv}
func preview(r: Dictionary) -> Dictionary: return owner.call("preview_acquisition",r)
func issue() -> Dictionary: return owner.call("issue",1383,0)
func ack(q: Dictionary,rows: Array) -> Dictionary: return owner.call("accept",str(q.get("ticket","")),1383,122,9002013,{"m_gain_items":rows})
func on_event(ev: String,generation: int) -> void:
    notifications.append({"event":ev,"generation":generation,"seen":view().get("generation",0)})
    reentry_denied=reentry_denied and not issue().get("ok",false)
func gear_at(v: Dictionary,iid: int) -> Dictionary:
    for g in v["state"]["bag"]:
        if int(g["m_fabao_inst_id"])==iid: return g
    return {}
# Disk JSON integers may be represented as floats. Verify exact field set,
# numeric type and integral value; never truncate or accept string/bool values.
func special_packet_matches(raw: Dictionary) -> bool:
    if raw.size()!=SPECIAL_PACKET.size(): return false
    for key in SPECIAL_PACKET:
        if not raw.has(key): return false
        var value: Variant=raw[key]
        if typeof(value)!=TYPE_INT and typeof(value)!=TYPE_FLOAT: return false
        if not is_finite(float(value)) or floor(float(value))!=float(value) or float(value)!=float(SPECIAL_PACKET[key]): return false
    return true
func packet_self_test() -> bool:
    var disk: Dictionary={}
    for key in SPECIAL_PACKET: disk[key]=float(SPECIAL_PACKET[key])
    if not special_packet_matches(SPECIAL_PACKET) or not special_packet_matches(disk): return false
    for wrong in [true,"1",1.5,2,INF,NAN]:
        var mutated: Dictionary=disk.duplicate(true)
        mutated["m_level"]=wrong
        if special_packet_matches(mutated): return false
    var missing: Dictionary=disk.duplicate(true)
    missing.erase("m_enchant_prop_id3")
    var extra: Dictionary=disk.duplicate(true)
    extra["m_host"]=-1
    return not special_packet_matches(missing) and not special_packet_matches(extra)
func verify_special_rows(rows: Array,layer: String) -> bool:
    var found: int=0
    var valid: bool=true
    for raw in rows:
        if not raw is Dictionary: return false
        var iid: Variant=raw.get("m_fabao_inst_id")
        if (typeof(iid)==TYPE_INT or typeof(iid)==TYPE_FLOAT) and float(iid)==704.0:
            found+=1
            var types: Dictionary={}
            for key in raw: types[key]=type_string(typeof(raw[key]))
            var match_ok: bool=special_packet_matches(raw)
            print("A12O11A3H_PACKET_WITNESS "+JSON.stringify({"layer":layer,"packet":raw,"types":types,"match":match_ok}))
            valid=valid and match_ok
    print("A12O11A3H_PACKET_COUNT "+JSON.stringify({"layer":layer,"rows":rows.size(),"instance704":found}))
    return rows.size()==3 and found==1 and valid
func verify_special_view(v: Dictionary,phase: String) -> bool:
    var disk_ok: bool=verify_special_rows(v["state"]["bag"],phase+"_LEDGER")
    var packet_ok: bool=verify_special_rows(v["master"]["raw"]["m_fabao_set"]["m_fabaos"],phase+"_MASTER_RAW")
    return packet_self_test() and disk_ok and packet_ok
func recipe_count(v: Dictionary,id: int) -> int:
    var n: int=0
    for x in v["state"]["packet_context"]["m_recipe_set"]["m_recipe_ids"]:
        if int(x)==id: n+=1
    return n
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A3_MODE")
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    OS.unset_environment("JN_O11A3_EXPLICIT_TEST")
    if not check(not owner.call("configure") and not account.call("open_test_account",path,123),"EXPLICIT_TEST_FENCE"): return
    OS.set_environment("JN_O11A3_EXPLICIT_TEST","1")
    if not check(owner.call("configure") and account.call("open_test_account",path,123),"ACCOUNT_OPEN"): return
    active=true
    if not check(owner.call("bind_test",account),"OWNER_BIND"): return
    var contender: RefCounted=Account.new()
    if not check(not contender.call("open_test_account",path,123),"SINGLE_WRITER"): return
    owner.connect("committed_event",Callable(self,"on_event"))
    var before: Dictionary=view()
    var state: Dictionary=before["state"]
    if mode=="COMMIT":
        if not check(before["generation"]==6 and state["cards"].size()==2 and state["bag"].size()==2 and state["resources"]["items"]["8001"]==10,"A2_BASELINE_V6"): return
        var p: Dictionary=preview(row(156502004,903,0))
        if not check(p.get("ok",false) and not p["commit_allowed"] and p["source_fields"]["m_NowHp"]==597 and p["source_fields"]["att"]==301 and p["source_fields"]["def"]==150 and p["source_event_before_hp_assignment"],"NINGHAI_SOURCE_CREATION_PREVIEW"): return
        if not check(p["book"]["index"]==35 and p["book"]["reason"]=="SOURCE_CARD_OFFSET_UNRESOLVED" and not p["book"]["write_authorized"],"CARD_BOOK_OFFSET_FENCE"): return
        if not check(not preview(row(156502004,901,0)).get("ok",false),"CARD_DUPLICATE_ID_DENIED"): return
        p=preview(row(221111001,704,1))
        if not check(p.get("ok",false) and not p["commit_allowed"] and p["packet"]["m_enchant_level"]==0 and p["source_runtime"]["power"]==84 and p["book"]["index"]==145 and p["book"]["reason"]=="SOURCE_FREE_STATE_UNRESOLVED","ORDINARY_GEAR_BOOK_FENCE"): return
        p=preview(row(237300001,704,1))
        if not check(p.get("commit_allowed",false) and p["packet"]["m_enchant_level"]==1 and p["packet"]["m_enchant_prop_id1"]==600 and p["source_runtime"]["m_host"]==-1 and not p["book"]["mapped"],"SPECIAL_GEAR_SOURCE_INITIALIZATION"): return
        if not check(not preview(row(237300001,701,1)).get("ok",false) and not preview(row(237300001,702,1)).get("ok",false),"BAG_AND_EQUIPPED_INSTANCE_COLLISION"): return
        var full: Dictionary=state.duplicate(true)
        full["capacity"]["m_num_fabao_slots"]=2
        var store: RefCounted=Store.new()
        p=store.call("acquisition_plan",full,row(237300001,704,1))
        if not check(p.get("ok",false) and p["source_warning"] and p["source_would_insert"] and not p["commit_allowed"],"SOURCE_WARNING_VS_LOCAL_ADMISSION"): return
        p=preview(row(1221111001,0,3))
        if not check(p.get("commit_allowed",false) and not p["already_owned"] and p["target_id"]==221111001 and p["source_message_before_duplicate"],"RECIPE_TARGET_AND_INSERT"): return
        if not check(not preview(row(10001,0,3)).get("ok",false) and not preview(row(999999,0,3)).get("ok",false),"RECIPE_UNCLOSED_TARGET_REJECT"): return
        if not check(not owner.call("issue",1350,1).get("ok",false) and not owner.call("issue",1380,8).get("ok",false),"GUIDE_GAIN_ONLY_SCOPE"): return
        var q: Dictionary=issue()
        if not check(q.get("ok",false) and not issue().get("ok",false) and owner.call("cancel",q["ticket"]) and not ack(q,[row(237300001,704,1)]).get("ok",false),"CANCEL_LATE_ACK"): return
        q=issue()
        var result: Dictionary=ack(q,[row(8001,2,2),row(237300001,704,1),row(156502004,903,0)])
        if not check(not result.get("ok",false) and view()==before and notifications.is_empty(),"CARD_MIXED_BATCH_ATOMIC_DENIAL"): return
        q=issue()
        result=ack(q,[row(1221111001,0,3),row(221111001,704,1)])
        if not check(not result.get("ok",false) and view()==before and notifications.is_empty(),"MAPPED_GEAR_MIXED_BATCH_ATOMIC_DENIAL"): return
        q=issue()
        result=ack(q,[row(237300001,704,1),row(237300001,704,1)])
        if not check(not result.get("ok",false) and view()==before and notifications.is_empty(),"IN_BATCH_DUPLICATE_INSTANCE_ATOMIC_DENIAL"): return
        q=issue()
        var rows: Array=[row(237300001,704,1),row(1221111001,0,3),row(1221111001,0,3),row(8001,2,2)]
        result=ack(q,rows)
        var after: Dictionary=view()
        if not check(result.get("published",false) and after.get("generation",0)==7,"MIXED_GAIN_ATOMIC_COMMIT"): return
        if not check(verify_special_view(after,"COMMIT"),"NEW_SPECIAL_GEAR_PACKET"): return
        if not check(recipe_count(after,1221111001)==1 and after["state"]["resources"]["items"]["8001"]==12 and after["master"]["item8001"]==12,"RECIPE_DEDUP_AND_ITEM_GAIN"): return
        print("A12O11A3H_EVENT_WITNESS "+JSON.stringify({"expected":GAIN_EVENTS,"actual":result["event_intents"],"notifications":notifications,"reentry_denied":reentry_denied}))
        if not check(result["event_intents"]==GAIN_EVENTS and notifications.size()==GAIN_EVENTS.size() and reentry_denied,"EVENT_ORDER_AND_REENTRY"): return
        var ordered: bool=true
        for i in range(notifications.size()):
            ordered=ordered and notifications[i]["event"]==result["event_intents"][i] and notifications[i]["generation"]==7 and notifications[i]["seen"]==7
        if not check(ordered,"POST_COMMIT_EVENT_VISIBILITY"): return
        if not check(after["state"]["cards"]==state["cards"] and after["state"]["forms"]==state["forms"] and after["state"]["packet_context"]["m_card_book"]==state["packet_context"]["m_card_book"] and after["state"]["packet_context"]["m_fabao_book"]==state["packet_context"]["m_fabao_book"],"OLD_ROSTER_AND_BOOK_PRESERVED"): return
        if not check(after["master"]["raw"]["m_recipe_set"]["m_recipe_ids"].size()==3 and after["master"]["raw"]["m_fabao_set"]["m_fabaos"].size()==3,"PRIVATE_PACKET_REASSEMBLY"): return
        if not check(not ack(q,rows).get("ok",false) and view()==after,"DUPLICATE_TICKET_NO_WRITE"): return
        p=preview(row(1221111001,0,3))
        if not check(p["already_owned"] and p["event_intents"].is_empty(),"DUPLICATE_RECIPE_NO_EVENT"): return
    else:
        if not check(before["generation"]==7 and state["bag"].size()==3 and recipe_count(before,1221111001)==1 and state["resources"]["items"]["8001"]==12,"REOPEN_V7"): return
        if not check(verify_special_view(before,"REOPEN") and before["master"]["raw"]["m_recipe_set"]["m_recipe_ids"].size()==3,"REOPEN_PRIVATE_PACKET"): return
        if not check(not preview(row(237300001,704,1)).get("ok",false) and preview(row(1221111001,0,3))["already_owned"] and notifications.is_empty() and view()==before,"REOPEN_NO_GAIN_REPLAY"): return
    owner.call("close")
    if not check(not preview(row(237300001,705,1)).get("ok",false),"OWNER_CLOSE_FENCE"): return
    var closed: bool=account.call("close_account")
    active=false
    if not check(closed and view().is_empty(),"LEASE_RELEASE"): return
    print("A12O11A3_ACQUISITION_SMOKE_PASS mode=%s checks=%d master_blocked=14"%[mode,checks])
    finish(0)
