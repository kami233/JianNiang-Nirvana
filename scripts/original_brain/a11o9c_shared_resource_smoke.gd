extends SceneTree
const Port = preload("res://scripts/original_brain/original_canonical_shared_resource_stage89c.gd")
const Receipt = preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
var count: int=0
var finished: bool=false
var step: String="INIT"
func check(ok: bool, tag: String) -> bool:
    step=tag
    if not ok:
        finished=true
        push_error("A11O9C_CHECK_FAIL "+tag)
        quit(2)
        return false
    count+=1
    print("A11O9C_CHECK_PASS "+tag)
    return true
func watchdog() -> void:
    if not finished:
        push_error("A11O9C_CHECK_FAIL WATCHDOG "+step)
        quit(3)
func _initialize() -> void:
    create_timer(90.0,true,false,true).timeout.connect(watchdog)
    call_deferred("_run")
func fingerprint(path: String) -> String:
    return FileAccess.get_sha256(path) if FileAccess.file_exists(path) else "ABSENT"
func rejects(v: Dictionary, reason: String) -> bool:
    return not v.get("ok",false) and v.get("reason")==reason
func gear(iid: int) -> Dictionary:
    return {"m_fabao_inst_id":iid,"m_fabao_id":221111001,"m_level":1}
func card(iid: int, slots: Variant) -> Dictionary:
    return {"m_card_inst_id":iid,"m_card_id":156502004,"m_level":1,"m_slots":slots}
func _run() -> void:
    var p: RefCounted=Port.new()
    var record: RefCounted=Record.new()
    var defs: Dictionary=p.call("definitions")
    if not check(defs.size()==569 and p.call("stack_domain",defs,"7006")=="items" and p.call("stack_domain",defs,"651101005")=="chips","SOURCE_ITEM_PARTITION"): return
    var raw: Dictionary={"m_money":18000,"m_gold":1000,"items":{"7006":4},"chips":{"651101005":15}}
    var before: Dictionary=raw.duplicate(true)
    var v: Dictionary=p.call("prepare_resource_delta",raw,[{"domain":"m_money","delta":-1250},{"domain":"m_gold","delta":-25}])
    if not check(v.get("ok",false) and v["state"]["m_money"]==16750 and v["state"]["m_gold"]==975 and v["event_intents"]==["Event_Money_Changed","Event_Gold_Changed"],"CURRENCY_FIELDS_AND_EVENTS"): return
    v=p.call("prepare_resource_delta",raw,[{"domain":"m_money","delta":0},{"domain":"m_gold","delta":0}])
    if not check(v.get("ok",false) and v["state"]==raw and v["event_intents"].is_empty(),"ZERO_CURRENCY_NO_EVENT"): return
    v=p.call("prepare_resource_delta",raw,[{"domain":"items","id":7006,"delta":-4},{"domain":"chips","id":651101005,"delta":-15}])
    if not check(v.get("ok",false) and not v["state"]["items"].has("7006") and v["state"]["chips"]=={"651101005":0},"ITEM_ZERO_REMOVED_CHIP_ZERO_RETAINED"): return
    if not check(v["event_intents"]==["Event_ItemList_Changed","Event_ChipList_Changed"] and v["published"]==false,"STACK_EVENT_INTENTS_ONLY"): return
    var add: Dictionary=p.call("prepare_resource_delta",v["state"],[{"domain":"chips","id":651101005,"delta":2},{"domain":"items","id":7006,"delta":3}])
    if not check(add.get("ok",false) and add["state"]["chips"]["651101005"]==2 and add["state"]["items"]["7006"]==3,"STACK_REACQUIRE_NO_DUPLICATE"): return
    var usable: int=0
    for k in defs:
        var t: int=int(defs[k]["c_item_type"])
        if t in [7,11,15] and int(k)!=6061 and usable==0: usable=int(k)
    if not check(usable>0 and p.call("stack_domain",{"branch_fixture":{"c_item_type":17}},"branch_fixture")=="chips","SOURCE_TYPE17_BRANCH_AND_USE_ITEM"): return
    v=p.call("prepare_resource_delta",raw,[{"domain":"items","id":usable,"delta":1}])
    if not check(v.get("ok",false) and v["event_intents"]==["Event_GainUseItem_Changed","Event_ItemList_Changed"],"USE_ITEM_GAIN_EVENT_ORDER"): return
    v=p.call("prepare_resource_delta",raw,[{"domain":"items","id":6061,"delta":1}])
    if not check(v.get("ok",false) and v["event_intents"].has("Event_ItemShouShenLing_Changed") and v["event_intents"].back()=="Event_ItemList_Changed","ITEM_6061_SPECIAL_EVENT_INTENT"): return
    if not check(rejects(p.call("prepare_resource_delta",raw,[{"domain":"m_money","delta":-1},{"domain":"items","id":7006,"delta":-5}]),"STACK_OVERDRAW_OR_OVERFLOW") and raw==before,"BATCH_FAILURE_NO_PARTIAL_MUTATION"): return
    if not check(rejects(p.call("prepare_resource_delta",raw,[{"domain":"m_gold","delta":-1001}]),"CURRENCY_OVERDRAW_OR_OVERFLOW"),"CURRENCY_OVERDRAW_BLOCKED"): return
    if not check(rejects(p.call("prepare_resource_delta",raw,[{"domain":"m_money","delta":2147483647}]),"CURRENCY_OVERDRAW_OR_OVERFLOW"),"CURRENCY_OVERFLOW_BLOCKED"): return
    if not check(rejects(p.call("prepare_resource_delta",raw,[{"domain":"items","id":651101005,"delta":1}]),"STACK_WRONG_DOMAIN"),"CROSS_PARTITION_BLOCKED"): return
    if not check(rejects(p.call("prepare_resource_delta",raw,[{"domain":"items","id":2147483647,"delta":1}]),"STACK_WRONG_DOMAIN"),"UNKNOWN_CONFIG_BLOCKED"): return
    if not check(rejects(p.call("prepare_resource_delta",raw,[{"domain":"m_money","delta":1.5}]),"DELTA_INVALID"),"FRACTIONAL_DELTA_BLOCKED"): return
    if not check(rejects(p.call("prepare_resource_delta",{"m_money":0},[{"domain":"m_gold","delta":1}]),"RESOURCE_FIXTURE_INCOMPLETE"),"UNKNOWN_ACCOUNT_NOT_DEFAULTED"): return
    v=p.call("prepare_resource_delta",raw,[{"domain":"m_money","delta":1}])
    v["state"]["items"]["7006"]=99
    if not check(raw==before,"DETACHED_RESOURCE_RESULT"): return
    var cards: Array=[card(1,[{"m_slot_idx":0,"m_fabao":gear(101)}]),card(2,[])]
    var bag: Array=[gear(102)]
    var caps: Dictionary={"m_num_card_slots":2,"m_num_fabao_slots":2}
    var cv: Dictionary=p.call("capacity_view",cards,bag,[],caps)
    if not check(cv.get("ok",false) and cv["cards"]==2 and cv["bag_gear"]==1 and cv["observed_total_gear"]==2 and cv["card_full"]==true and cv["bag_full"]==false,"CAPACITY_COUNTS_BAG_NOT_EQUIPPED"): return
    if not check(p.call("admission",cv,"bag",1).get("ok",false) and rejects(p.call("admission",cv,"bag",2),"LOCAL_ADMISSION_CAPACITY_EXCEEDED") and rejects(p.call("admission",cv,"cards",1),"LOCAL_ADMISSION_CAPACITY_EXCEEDED"),"LOCAL_ADMISSION_BATCH_BOUNDARY"): return
    var unknown: Dictionary=p.call("capacity_view",cards,null,null,null)
    if not check(unknown.get("ok",false) and unknown["card_full"]==null and unknown["bag_gear"]==null and unknown["bag_full"]==null and rejects(p.call("admission",unknown,"bag",1),"CAPACITY_UNKNOWN"),"UNKNOWN_CAPACITY_NOT_EMPTY"): return
    var over: Dictionary=p.call("capacity_view",cards,bag,[],{"m_num_card_slots":1,"m_num_fabao_slots":0})
    if not check(over.get("ok",false) and over["cards"]==2 and over["card_full"]==true and over["bag_full"]==true,"OBSERVED_OVER_CAP_NOT_DROPPED"): return
    if not check(rejects(p.call("capacity_view",cards,[gear(101)],[],caps),"DUPLICATE_GEAR_INSTANCE"),"CAPACITY_USES_O9B_GRAPH"): return
    v=p.call("capacity_source_preview",{"m_num_card_slots":238,"m_num_fabao_slots":239},"cards",5)
    if not check(v.get("ok",false) and v["state"]["m_num_card_slots"]==240 and v["state"]["m_num_fabao_slots"]==239 and v["source_message"]==false,"SOURCE_CARD_CAP_240"): return
    v=p.call("capacity_source_preview",{"m_num_card_slots":238,"m_num_fabao_slots":239},"bag",5)
    if not check(v.get("ok",false) and v["state"]["m_num_fabao_slots"]==244 and v["state"]["m_num_card_slots"]==238 and v["anomaly"] and not v["purchase_authorized"],"SOURCE_FABAO_CAP_ANOMALY_NOT_FIXED"): return
    v=p.call("capacity_source_preview",{"m_num_card_slots":245,"m_num_fabao_slots":20},"bag",5)
    if not check(v.get("ok",false) and v["state"]["m_num_card_slots"]==240 and v["state"]["m_num_fabao_slots"]==25 and not v["source_message"],"SOURCE_FABAO_CROSS_FIELD_CLAMP"): return
    v=p.call("capacity_source_preview",caps,"bag",0)
    if not check(v.get("ok",false) and v["state"]==caps and not v["source_message"],"ZERO_CAPACITY_NO_CHANGE"): return
    var book: Dictionary=p.call("decode_book",[65,160],[128,1],1)
    if not check(book.get("ok",false) and book["card_book"]["1"]==1 and book["card_book"]["7"]==1 and book["card_book"]["2"]==0 and book["card_book"]["14"]==1 and book["card_book"]["16"]==1,"BOOK_CARD_LSB_BIT_ORDER"): return
    if not check(book["fabao_book"]["8"]==1 and book["fabao_book"]["9"]==1 and book["fabao_book"]["1"]==0 and book["event_intents"]==["Event_FabaoBook_Changed","Event_CardBook_Changed"],"BOOK_FABAO_BIT_ORDER_AND_EVENTS"): return
    book=p.call("decode_book",[65],[0],35)
    if not check(book.get("ok",false) and book["card_book"]["35"]==1 and book["card_book"]["41"]==1 and book["card_book"]["1"]==65 and book["card_offset_ambiguous"] and not book["write_authorized"],"BOOK_OFFSET_SOURCE_PREFIX_RETAINED"): return
    if not check(rejects(p.call("decode_book",[256],[0],1),"BOOK_BYTE_INVALID") and rejects(p.call("decode_book",[0],[0.5],1),"BOOK_BYTE_INVALID") and rejects(p.call("decode_book",null,[],1),"BOOK_FIELDS_UNKNOWN_OR_INVALID"),"BOOK_INVALID_OR_UNKNOWN_BLOCKED"): return
    var ci: Dictionary=p.call("acquisition_book_intent","card",156502004,1)
    var gi: Dictionary=p.call("acquisition_book_intent","fabao",221111001,1)
    if not check(ci.get("mapped",false) and ci["index"]==35 and ci["requested_state"]==1 and not ci["write_authorized"],"NINGHAI_BOOK_SOURCE_INDEX"): return
    if not check(gi.get("mapped",false) and gi["index"]==145 and gi["reason"]=="SOURCE_FREE_STATE_UNRESOLVED" and not gi["write_authorized"],"GEAR_BOOK_FREE_STATE_BLOCKED"): return
    if not check(p.call("acquisition_book_intent","card",156502004,35)["reason"]=="SOURCE_CARD_OFFSET_UNRESOLVED" and not p.call("acquisition_book_intent","fabao",2147483647,1)["mapped"],"BOOK_OFFSET_AND_UNMAPPED_FENCE"): return
    step="LIVE_READONLY"
    var project: String=ProjectSettings.globalize_path("res://").replace("\\","/").trim_suffix("/")
    var path: String=project.get_base_dir().path_join("_SAVE/signin_local_state.json")
    var paths: Array[String]=[path,project.get_base_dir().path_join("_SAVE/jn_gm_player_state_v1.json"),"user://save_v1.json"]
    var hashes: Array[String]=[]
    for f in paths: hashes.append(fingerprint(f))
    var live: Dictionary=Receipt.new().call("snapshot",path)
    var report: Dictionary=p.call("live_summary",live)
    var after: Array[String]=[]
    for f in paths: after.append(fingerprint(f))
    if not check(hashes==after and not hashes.has("") and not report["account_known"] and not report["capacity_known"] and not report["book_known"] and not report["migration_authorized"] and not report["real_player_bound"] and report["master_blocked"]==14 and record.get("m_info")==null and not record.call("is_packet_bound"),"LIVE_READONLY_AND_MASTER_FENCE"): return
    print("A11O9C_SHARED_JSON "+JSON.stringify(report))
    finished=true
    print("A11O9C_SHARED_RESOURCE_SMOKE_PASS checks=%d master_blocked=14" % count)
    quit(0)
