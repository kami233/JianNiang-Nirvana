extends SceneTree
const Plan = preload("res://scripts/original_brain/original_canonical_import_plan_stage89a.gd")
const Receipt = preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
const Debit = preload("res://scripts/original_brain/original_formal_asset_debit_journal_stage61.gd")
const CardState = preload("res://scripts/original_brain/original_formal_card_state_journal_stage62.gd")
const Equipment = preload("res://scripts/original_brain/original_formal_equipment_response_journal_stage63.gd")
const Record = preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
var count: int=0
var finished: bool=false
var step: String="INIT"
func check(ok: bool, tag: String) -> bool:
    step=tag
    if not ok:
        finished=true
        push_error("A11O9A_CHECK_FAIL "+tag)
        quit(2)
        return false
    count+=1
    print("A11O9A_CHECK_PASS "+tag)
    return true
func watchdog() -> void:
    if not finished:
        push_error("A11O9A_CHECK_FAIL WATCHDOG "+step)
        quit(3)
func _initialize() -> void:
    create_timer(90.0,true,false,true).timeout.connect(watchdog)
    call_deferred("_run")
func blank(month: int) -> Dictionary:
    return {"schema":1,"year":2026,"month":month,"step":0,"last_claim_day":0,"signed_in":false,"money":0,"gold":0,"items":{}}
func snap(s: Dictionary) -> Dictionary:
    return {"ok":true,"exists":true,"state":s}
func claim_five(receipt: RefCounted,s: Dictionary) -> Dictionary:
    var state: Dictionary=s.duplicate(true)
    for day in range(1,6):
        state["signed_in"]=false
        var source: Dictionary=receipt.call("_source_row",int(state["month"]),day)
        if source.is_empty(): return {}
        var proposed: Dictionary=state.duplicate(true)
        proposed["step"]=day
        proposed["signed_in"]=true
        proposed["last_claim_day"]=day
        var typ: int=int(source["runtime_type"])
        var qty: int=int(source["local_quantity"])
        var cid: int=int(source["item_id"])
        if typ==3: proposed["money"]+=qty
        elif typ==4: proposed["gold"]+=qty
        else: proposed["items"][str(cid)]=int(proposed["items"].get(str(cid),0))+qty
        var prepared: Dictionary=receipt.call("prepare",state,proposed,cid,typ,qty,day)
        if not prepared.get("ok",false): return {}
        state=prepared["state"]
    return state
func fingerprint(path: String) -> String:
    return FileAccess.get_sha256(path) if FileAccess.file_exists(path) else "ABSENT"
func _run() -> void:
    var planner: RefCounted=Plan.new()
    var receipt: RefCounted=Receipt.new()
    var record: RefCounted=Record.new()
    if not check(not planner.call("build",{"ok":true,"exists":false,"state":{}}).get("ok",false),"ABSENT_NO_GENESIS"): return
    if not check(not planner.call("build",{"ok":false}).get("ok",false),"INVALID_NO_DEFAULTS"): return
    var empty: Dictionary=planner.call("build",snap(blank(1)))
    if not check(empty.get("ok",false) and empty["receipt_count"]==0 and empty["currency"]["money"]["remaining"]==0 and empty["account_balance"]==null and empty["profile"]==null,"EMPTY_RECEIPTS_NOT_ACCOUNT_ZERO"): return
    step="FIXTURE_JAN"
    var jan: Dictionary=claim_five(receipt,blank(1))
    if not check(not jan.is_empty(),"SOURCE_JAN_FIVE_CLAIMS"): return
    var j: Dictionary=receipt.call("_journal",jan)
    var deb: Dictionary=Debit.new().call("prepare",jan,j["claims"],"O9A_JAN_DEBIT","money",1250)
    if not check(deb.get("ok",false),"FIRST_DEBIT"): return
    jan=deb["state"]
    var feb: Dictionary=receipt.call("preserve_on_rollover",blank(2),jan)
    feb=claim_five(receipt,feb)
    if not check(not feb.is_empty() and receipt.call("_journal",feb)["claims"].size()==10,"CROSS_MONTH_RECEIPTS_RETAINED"): return
    j=receipt.call("_journal",feb)
    deb=Debit.new().call("prepare",feb,j["claims"],"O9A_FEB_DEBIT","money",750)
    if not check(deb.get("ok",false),"SECOND_DEBIT"): return
    feb=deb["state"]
    var plan: Dictionary=planner.call("build",snap(feb))
    if not check(plan.get("ok",false) and plan["currency"]["money"]["earned"]==20000 and plan["currency"]["money"]["spent"]==2000 and plan["currency"]["money"]["remaining"]==18000 and plan["currency"]["gold"]["remaining"]==1000 and plan["account_balance"]==null,"CURRENCY_CONSERVATION_NO_DOUBLE_COUNT"): return
    if not check(plan["items"].size()==1 and plan["items"]["7006"]["quantity"]==4 and plan["chips"].size()==2 and plan["chips"]["651101005"]["quantity"]==15 and plan["chips"]["651102004"]["quantity"]==15,"ITEM_CHIP_PARTITION_PROVENANCE"): return
    var ids: Array=plan["cards"].keys()
    ids.sort()
    if not check(ids.size()==2 and plan["cards"][ids[0]]["receipt_key"]=="2026-01-03" and plan["cards"][ids[1]]["receipt_key"]=="2026-02-03","CARD_ID_RECEIPT_IDENTITY"): return
    if not check(plan["cards"][ids[0]]["observed_state"]["current_hp"]==null and plan["cards"][ids[0]]["observed_state"]["exp"]==null and plan["cards"][ids[0]]["slots"]==null,"UNKNOWN_HP_EXP_SLOTS_NOT_DEFAULTED"): return
    var prepared: Dictionary=CardState.new().call("prepare",feb,j["claims"],"O9A_HP",int(ids[0]),"CURRENT_HP",{"hp":321})
    if not check(prepared.get("ok",false),"CARD_STATE_EVIDENCE_PREPARED"): return
    feb=prepared["state"]
    var card_state: Dictionary=receipt.call("card_state_projection",feb)
    prepared=Equipment.new().call("prepare",feb,card_state,"O9A_GUIDE","GUIDE_GAIN",{"guide_id":0,"code":9002013,"m_type":1,"m_item_id":221111001,"m_item_inst_id":9901,"m_level":1})
    if not check(prepared.get("ok",false),"GUIDE_EVIDENCE_PREPARED"): return
    feb=prepared["state"]
    var untouched: Dictionary=feb.duplicate(true)
    plan=planner.call("build",snap(feb))
    if not check(plan.get("ok",false) and plan["cards"][ids[0]]["observed_state"]["current_hp"]==321 and plan["cards"][ids[0]]["state_authorized"]==false and plan["cards"][ids[1]]["observed_state"]["current_hp"]==null,"CURRENT_HP_EXACT_NOT_HEALED"): return
    if not check(plan["equipment"]==null and plan["equipment_quarantine"]["equipment_count"]==1 and plan["equipment_quarantine"]["admitted"]==false,"GUIDE_EQUIPMENT_QUARANTINE"): return
    if not check(feb==untouched and plan==planner.call("build",snap(feb)),"PURE_DETERMINISTIC_REPLAY"): return
    plan["provenance"]["claims"].clear()
    plan["equipment_quarantine"]["journal"]["entries"].clear()
    if not check(feb==untouched,"DETACHED_NO_MUTABLE_ALIAS"): return
    var modified: Dictionary=feb.duplicate(true)
    modified["money"]=999999
    modified["items"]["7006"]=999
    plan=planner.call("build",snap(modified))
    if not check(plan.get("ok",false) and plan["monthly_counters"]["money_matches"]==false and plan["monthly_counters"]["item_mismatch_kinds"]==1 and plan["currency"]["money"]["remaining"]==18000 and plan["items"]["7006"]["quantity"]==4,"UNRECEIPTED_COUNTERS_NOT_IMPORTED"): return
    modified=feb.duplicate(true)
    modified["a10s_asset_receipts"]["claims"]["2026-01-01"]["quantity"]=10001
    if not check(not planner.call("build",snap(modified)).get("ok",false),"TAMPERED_SOURCE_RECEIPT_BLOCKED"): return
    modified=feb.duplicate(true)
    modified["a10u_asset_debits"]["entries"][0]["amount"]=999999
    if not check(not planner.call("build",snap(modified)).get("ok",false),"OVERDRAWN_JOURNAL_BLOCKED"): return
    modified=feb.duplicate(true)
    modified["a10v_card_state_journal"]["entries"][0]["instance_id"]=999
    if not check(not planner.call("build",snap(modified)).get("ok",false),"ORPHAN_CARD_STATE_BLOCKED"): return
    modified=feb.duplicate(true)
    modified["a10w_equipment_journal"]["entries"][0]["fields"]["m_item_inst_id"]=int(ids[0])
    if not check(not planner.call("build",snap(modified)).get("ok",false),"GUIDE_CARD_ID_COLLISION_BLOCKED"): return
    step="LIVE_READONLY"
    var project: String=ProjectSettings.globalize_path("res://").replace("\\","/").trim_suffix("/")
    var path: String=project.get_base_dir().path_join("_SAVE/signin_local_state.json")
    var paths: Array[String]=[path,project.get_base_dir().path_join("_SAVE/jn_gm_player_state_v1.json"),"user://save_v1.json"]
    var before: Array[String]=[]
    for p in paths: before.append(fingerprint(p))
    var live: Dictionary=receipt.call("snapshot",path)
    var live_plan: Dictionary=planner.call("build",live)
    var public_report: Dictionary=planner.call("public_summary",live_plan)
    if not check(public_report.get("migration_authorized")==false and public_report.get("master_blocked")==14 and public_report.get("status") in ["PARTIAL_CANDIDATE_NO_AUTHORITY","BLOCKED"],"LIVE_CLASSIFIED_NO_GENESIS"): return
    var after: Array[String]=[]
    for p in paths: after.append(fingerprint(p))
    if not check(before==after and not before.has("") and (not live.get("ok",false) or receipt.call("_same_disk",path,live)),"LIVE_SAVE_HASH_UNCHANGED"): return
    if not check(record.get("m_info")==null and not record.call("is_packet_bound") and plan["migration_authorized"]==false and plan["real_player_bound"]==false and plan["forms"]==null and plan["capacity"]==null and plan["book"]==null,"MASTER_AND_UNKNOWN_FIELDS_LOCKED"): return
    print("A11O9A_CANDIDATE_JSON "+JSON.stringify(public_report))
    finished=true
    print("A11O9A_CANONICAL_IMPORT_SMOKE_PASS checks=%d master_blocked=14" % count)
    quit(0)
