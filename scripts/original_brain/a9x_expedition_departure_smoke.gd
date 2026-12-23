extends SceneTree
const Record=preload("res://scripts/original_brain/original_baseinfo_packet_record.gd")
const Owner=preload("res://scripts/original_brain/original_card_fabao_form_owner_stage28.gd")
const Port=preload("res://scripts/original_brain/original_expedition_departure_stage38.gd")
const Gate=preload("res://scripts/original_brain/original_expedition_departure_gate_stage38.gd")
var port: RefCounted
var record: RefCounted
var owner: RefCounted
var passed: int=0
func _initialize() -> void:
    call_deferred("_run")
func _ok(v: bool,label: String) -> bool:
    if v:
        passed+=1
        print("A9X_CHECK_PASS "+label)
        return true
    push_error("A9X_EXPEDITION_DEPARTURE_SMOKE_FAILED "+label)
    if port!=null: print(JSON.stringify(port.call("departure_snapshot")))
    quit(1)
    return false
func _card(id: int,inst: int) -> Dictionary:
    return {"m_card_id":id,"m_card_inst_id":inst,"m_level":1,"m_slots":[],"m_NowHp":400,"m_NowDamagedState":2}
func _slot(p: int,inst: int) -> Dictionary:
    return {"m_pos":p,"m_card_inst_id":inst}
func _setup() -> bool:
    record=Record.new()
    owner=Owner.new()
    port=Port.new()
    if not owner.call("open_isolated",record): return false
    var cards: Array=[_card(145101001,901),_card(151102002,902),_card(145101001,903),_card(151102013,904),_card(151102002,905),_card(151102003,906),_card(151102005,907)]
    var forms: Array=[{"m_form_idx":0,"m_slots":[_slot(0,901),_slot(1,902),_slot(2,907)]},{"m_form_idx":1,"m_slots":[_slot(0,901),_slot(3,902)]},{"m_form_idx":8,"m_slots":[_slot(0,901)]}]
    if not (owner.call("stage_isolated_subset",cards,[],forms) as Dictionary).get("ok",false): return false
    if not (owner.call("run_source_onloaded_subset") as Dictionary).get("ok",false): return false
    return bool(port.call("open_departure_fixture",record,owner,150000,1500,{"consumed":7}))
func _open() -> bool:
    return bool(port.call("draft_open",0,[901,902,903,904,905,906,907]))
func _apply(code: int) -> bool:
    return bool(port.call("apply_decoded_expedition",code,{"m_info":[]}))
func _snap() -> Dictionary:
    return port.call("departure_snapshot")
func _pending() -> Dictionary:
    return _snap()["pending"]
func _form(i: int) -> Dictionary:
    return owner.call("runtime_form",i+1)
func _recall() -> Dictionary:
    return port.call("recall_begin",901,0)
func _reply(t: int,c: int) -> bool:
    return bool(port.call("recall_reply",t,c))
func _begin(f: int) -> Dictionary:
    return port.call("departure_begin",f)
func _depart(t: int,c: int) -> bool:
    return bool(port.call("departure_reply",t,c))
func _toggle(i: int) -> String:
    return str(port.call("draft_toggle",i))
func _end() -> void:
    port.call("close_fixture")
    owner.call("close_isolated")
func _run() -> void:
    if not _ok(_setup(),"FIXTURE_OPEN"): return
    if not _ok(not _open() and _begin(0).is_empty(),"UNKNOWN_BLOCKED"): return
    if not _ok(_apply(9002001) and _open(),"EMPTY_SNAPSHOT_OPEN"): return
    if not _ok(_begin(0).is_empty() and _begin(2).is_empty(),"EMPTY_AND_INVALID_FORM_BLOCKED"): return
    var ledger: Dictionary=(port.call("guild_transaction_snapshot") as Dictionary)["ledger"]
    var before_card: Dictionary=(owner.call("card_alias",901) as Dictionary).duplicate(true)
    if not _ok(_toggle(901)=="RECALL_CONFIRM_INTENT","RECALL_INTENT"): return
    var first: Dictionary=_recall()
    if not _ok(not first.is_empty() and first["code"]==1054 and first["dest"]==122 and first["packet"]["m_form"]["m_form_idx"]==0,"FIRST_RECALL_PACKET"): return
    if not _ok(_form(0)=={2:902,3:907} and _form(1)=={4:902} and _form(8).is_empty(),"ALL_LOCAL_REMOVALS_BEFORE_FIRST_RESPONSE"): return
    if not _ok(first["packet"]["m_form"]["m_slots"]==[_slot(1,902),_slot(0,907)],"SOURCE_EVEN_POSITION_REWRITE"): return
    if not _ok(_recall().is_empty() and _begin(0).is_empty() and _toggle(901)=="BLOCKED","PENDING_RECALL_FENCE"): return
    if not _ok(not _reply(int(first["token"])+99,1) and _pending()==first,"WRONG_RESPONSE_TOKEN"): return
    if not _ok(_reply(int(first["token"]),1) and _form(0)=={2:902,1:907} and _pending()["packet"]["m_form"]["m_form_idx"]==1,"FIRST_ACK_ADVANCES"): return
    var second: Dictionary=_pending()
    if not _ok(not _reply(int(first["token"]),1) and _reply(int(second["token"]),1) and _pending()["packet"]["m_form"]["m_form_idx"]==8,"SECOND_ACK_ADVANCES"): return
    if not _ok(_reply(int(_pending()["token"]),1) and _pending().is_empty() and _snap()["queue"].is_empty(),"THIRD_ACK_FINISHES"): return
    if not _ok(_toggle(901)=="SELECTED" and _toggle(906)=="SELECTED","RECALLED_CARD_SELECTABLE"): return
    var p0: Dictionary=port.call("departure_packet",0)
    var p1: Dictionary=port.call("departure_packet",1)
    if not _ok(p0=={"m_sea_id":0,"m_form":{"m_form_idx":0,"m_slots":[_slot(0,901),_slot(2,906)]},"m_cardtype":"51000"},"ATTACK_PACKET_AND_PROFESSION_PADDING"): return
    if not _ok(p1["m_form"]["m_slots"]==[_slot(0,901),_slot(1,906)] and p1["m_cardtype"]=="51000","DEFENSE_PACKET"): return
    if not _ok(not port.call("draft_add_projection",true),"DIRECT_ADD_BLOCKED"): return
    var tx: Dictionary=_begin(0)
    if not _ok(not tx.is_empty() and tx["code"]==1316 and tx["dest"]==122 and tx["packet"]==p0 and _begin(1).is_empty(),"DEPARTURE_SESSION"): return
    if not _ok(not _depart(int(tx["token"]),1) and not _depart(int(tx["token"])+1,9003408),"WRONG_CODE_AND_TOKEN"): return
    if not _ok(_depart(int(tx["token"]),2) and _snap()["draft"]["shared"]["info"]["m_info"][0]["m_target_cards"].is_empty() and _snap()["draft"]["ids"]==[901,906],"FAILURE_KEEP_SELECTION_NO_OCCUPANCY"): return
    tx=_begin(1)
    if not _ok(not tx.is_empty() and _depart(int(tx["token"]),9003408),"SUCCESS_RESPONSE"): return
    if not _ok(_snap()["draft"]["shared"]["info"]["m_info"][0]["m_target_cards"]==[{"m_inst_id":901},{"m_inst_id":906}] and _snap()["success_projection"] and _pending().is_empty(),"ID_ONLY_SUCCESS_NOT_SERVER_SNAPSHOT"): return
    var trace: Array=_snap()["trace"]
    if not _ok(trace.slice(trace.size()-4)==[["AddSeaInfo"],["StartTimerIntent"],["closeSelPanelIntent"],["RemoveSessionIntent","departure"]],"CALLBACK_ORDER"): return
    if not _ok(not _depart(int(tx["token"]),9003408) and _begin(0).is_empty() and _toggle(901)=="BLOCKED","DUPLICATE_AND_POST_SUCCESS_FENCE"): return
    if not _ok((port.call("source_membership",901) as Dictionary)["using"]==100 and owner.call("card_alias",901)==before_card and (port.call("guild_transaction_snapshot") as Dictionary)["ledger"]==ledger,"OCCUPANCY_NO_HP_OR_LEDGER_WRITE"): return
    if not _ok(Gate.new().call("audit_departure",record,owner,port),"MASTER_FENCE"): return
    _end()
    if not _ok(_setup() and _apply(9002001) and _open(),"FAILURE_FIXTURE_OPEN"): return
    first=_recall()
    if not _ok(not first.is_empty() and _reply(int(first["token"]),2),"RECALL_FAILURE"): return
    if not _ok(_form(0)=={1:901,2:902,3:907} and _form(1)=={4:902} and _form(8).is_empty() and _snap()["failed"] and _pending().is_empty() and _snap()["queue"].size()==3,"SOURCE_RECOVER_CURRENT_ONLY"): return
    if not _ok(_begin(0).is_empty() and _toggle(903)=="BLOCKED" and _recall().is_empty(),"RECONCILIATION_FENCE"): return
    _end()
    if not _ok(_setup() and _apply(9002001) and _open() and _toggle(903)=="SELECTED","STALE_FIXTURE_OPEN"): return
    tx=_begin(0)
    if not _ok(not tx.is_empty() and _apply(9003085) and not _depart(int(tx["token"]),9003408) and _snap()["failed"] and _snap()["draft"]["shared"]["info"]["m_info"].is_empty(),"STALE_SUCCESS_REJECTED"): return
    if not _ok(port.call("recall_slots",1,{1:1,2:2,3:3,4:4,5:5},0)==[_slot(0,1),_slot(1,2),_slot(2,3),_slot(3,4),_slot(5,5)],"ODD_RECALL_FIFTH_SLOT"): return
    if not _ok(port.call("recall_slots",1,{4:2},7)==[_slot(4,2)],"GUIDE_STEP_7_REWRITE"): return
    _end()
    print("A9X_EXPEDITION_DEPARTURE_SMOKE_PASS checks=%d master_blocked=14"%passed)
    quit(0)
