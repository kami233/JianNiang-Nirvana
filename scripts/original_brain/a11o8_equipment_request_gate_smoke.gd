extends "res://scripts/original_brain/a11o7d_equipment_event_refresh_smoke.gd"
const RequestGate=preload("res://scripts/original_brain/original_equipment_request_gate_stage88.gd")
var nchecks: int=0
func _initialize() -> void:
    create_timer(120).timeout.connect(func(): push_error("A11O8_CHECK_FAIL WATCHDOG"); quit(2))
    call_deferred("_run")
func verify8(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A11O8_CHECK_FAIL "+tag)
        quit(2)
        return false
    nchecks+=1
    print("A11O8_CHECK_PASS "+tag)
    return true
func begin_op(gate: RefCounted,r: Dictionary,op: Dictionary,tx: String,ttl: int=30000) -> Dictionary:
    return gate.call("begin",tx,int(op["request_code"]),int(op["dest"]),op["packet"],int(r["generation"]),str(r["token"]),ttl)
func accept_op(gate: RefCounted,ticket: Dictionary,op: Dictionary) -> Dictionary:
    return gate.call("accept",str(ticket.get("ticket","")),int(op["request_code"]),int(op["dest"]),int(op["response_code"]),op.get("result"))
func unchanged(j: RefCounted,r: Dictionary,count: int) -> bool:
    var fresh: Dictionary=j.call("load_latest")
    return fresh==r and publications.size()==count
func denied(r: Dictionary,reason: String="") -> bool:
    return not r.get("ok",true) and not r.get("published",true) and not r.get("gameplay_authorized",true) and (reason.is_empty() or r.get("reason")==reason)
# Test against the exact clock used by the gate. A SceneTreeTimer is driven by
# the game loop and is not an elapsed-time witness in a headless run.
# Read the sealed deadline for diagnostics only; never mutate the pending state.
func expiry_case(gate: RefCounted,j: RefCounted,r: Dictionary,op: Dictionary,tx: String,poll_first: bool) -> bool:
    var mode: String="POLL_THEN_ACCEPT" if poll_first else "DIRECT_ACCEPT"
    var before: int=Time.get_ticks_msec()
    var t: Dictionary=begin_op(gate,r,op,tx,1)
    var after_begin: int=Time.get_ticks_msec()
    if not t.get("ok",false):
        print("A11O8A_EXPIRY_WITNESS "+JSON.stringify({"mode":mode,"begin_ok":false,"reason":t.get("reason","UNKNOWN"),"before":before,"after_begin":after_begin}))
        return false
    var pending: Dictionary=gate.get("_pending")
    var deadline: int=int(pending.get("deadline",-1))
    var valid_deadline: bool=deadline>=before+1 and deadline<=after_begin+1 and pending.get("ticket","")==t.get("ticket","")
    if not valid_deadline:
        print("A11O8A_EXPIRY_WITNESS "+JSON.stringify({"mode":mode,"begin_ok":true,"deadline_valid":false,"before":before,"after_begin":after_begin,"deadline":deadline}))
        return false
    # Wait a bounded number of short wall-time sleeps, with a 10 ms margin.
    # No has_pending() call is made here (it would consume the expired entry).
    var target: int=deadline+10
    for i in range(100):
        if Time.get_ticks_msec()>=target: break
        OS.delay_msec(5)
    var now: int=Time.get_ticks_msec()
    if now<target:
        print("A11O8A_EXPIRY_WITNESS "+JSON.stringify({"mode":mode,"deadline":deadline,"now":now,"clock_wait_ok":false}))
        return false
    var before_unchanged: bool=unchanged(j,r,1)
    # Prove the expired request still occupies the internal slot before the
    # expiry path is called. This is a read-only white-box test witness.
    var still_sealed: bool=not (gate.get("_pending") as Dictionary).is_empty()
    var poll_ok: bool=true
    if poll_first: poll_ok=not gate.call("has_pending")
    var response: Dictionary=accept_op(gate,t,op)
    # Check raw emptiness before a second has_pending() could mask a failure
    # of accept() itself to clear the expired entry.
    var cleared: bool=(gate.get("_pending") as Dictionary).is_empty()
    var no_pending: bool=not gate.call("has_pending")
    var no_commit: bool=unchanged(j,r,1)
    var reused: Dictionary=begin_op(gate,r,op,tx)
    var id_retained: bool=denied(reused,"REQUEST_ID_ALREADY_USED_IN_SESSION")
    var ok: bool=valid_deadline and still_sealed and before_unchanged and poll_ok and denied(response,"NO_PENDING_REQUEST") and cleared and no_pending and no_commit and id_retained and unchanged(j,r,1)
    print("A11O8A_EXPIRY_WITNESS "+JSON.stringify({"mode":mode,"begin_ok":true,"ttl_ms":1,"before":before,"after_begin":after_begin,"deadline":deadline,"now":now,"past_deadline_ms":now-deadline,"still_sealed":still_sealed,"before_unchanged":before_unchanged,"poll_ok":poll_ok,"response_reason":response.get("reason","UNKNOWN"),"response_ok":response.get("ok",false),"cleared":cleared,"no_pending":no_pending,"no_commit":no_commit,"id_retained":id_retained,"publications":publications.size(),"ok":ok}))
    if ok: print("A11O8A_EXPIRY_PASS "+mode)
    return ok
# A11O8AA: JSON numbers may be floats, unlike GDScript literal ints.
# Exact scalar validation is strict on shape, type class and value. Never coerce
# strings/bools, never truncate a fractional cost, and never change the receipt.
func exact_number_8aa(value: Variant,expected: int) -> bool:
    if typeof(value)==TYPE_INT: return value==expected
    if typeof(value)==TYPE_FLOAT: return is_finite(float(value)) and float(value)==float(expected)
    return false
func exact_develop_context_8aa(value: Variant) -> bool:
    if not value is Dictionary or value.size()!=2: return false
    return value.has("m_cost") and value.has("m_old_enchant_level") and exact_number_8aa(value["m_cost"],20) and exact_number_8aa(value["m_old_enchant_level"],1)
func develop_context_self_test_8aa() -> bool:
    var expected: Dictionary={"m_cost":20,"m_old_enchant_level":1}
    var parsed: Variant=JSON.parse_string(JSON.stringify(expected,"",true,true))
    var ok: bool=exact_develop_context_8aa(expected) and exact_develop_context_8aa(parsed) and exact_develop_context_8aa({"m_cost":20.0,"m_old_enchant_level":1.0})
    for bad in [null,[],{}, {"m_cost":20}, {"m_cost":20,"m_old_enchant_level":1,"extra":0}, {"m_cost":"20","m_old_enchant_level":1}, {"m_cost":20,"m_old_enchant_level":true}, {"m_cost":20.5,"m_old_enchant_level":1}, {"m_cost":19,"m_old_enchant_level":1}, {"m_cost":20,"m_old_enchant_level":0}]:
        if exact_develop_context_8aa(bad): ok=false
    var raw_equal: bool=parsed is Dictionary and parsed==expected
    print("A11O8AA_CONTEXT_SELF_TEST "+JSON.stringify({"ok":ok,"json_dictionary_literal_equal":raw_equal,"parsed":parsed,"parsed_cost_type":typeof(parsed.get("m_cost")) if parsed is Dictionary else -1,"parsed_level_type":typeof(parsed.get("m_old_enchant_level")) if parsed is Dictionary else -1}))
    if ok: print("A11O8AA_CONTEXT_PASS STRICT_JSON_NUMERIC_SHAPE")
    return ok
func develop_commit_witness_8aa(j: RefCounted,r: Dictionary,main: Node,page: Control) -> bool:
    var doc: Dictionary=r.get("document",{})
    var ops: Array=doc.get("responses",[])
    var last: Dictionary=ops.back() if not ops.is_empty() else {}
    var context: Variant=last.get("context")
    var packet: Dictionary=last.get("packet",{})
    var result: Dictionary=last.get("result",{})
    var projection: Dictionary=r.get("projection",{})
    var stock: int=0
    for item in projection.get("item_rows",[]):
        if int(item.get("m_item_id",-1))==7011: stock+=int(item.get("m_quantity",0))
    var gear: Dictionary={}
    for row in projection.get("rows",[]):
        var fb: Dictionary=row.get("fabao",{})
        if exact_number_8aa(fb.get("m_fabao_inst_id"),102): gear=fb;break
    var live: bool=is_instance_valid(page) and page_of(main)==page
    var owned: Dictionary=page.get("_develop_owned") if live else {}
    var ui_money: Variant=page.get("_develop_money") if live else null
    var ui_gen: Variant=page.get_meta("o7c_generation",0) if live else null
    var ui_gear: Dictionary={}
    if live: ui_gear=row_of(page,102).get("fabao",{})
    var fresh: Dictionary=j.call("load_latest")
    var refresh: Dictionary=main.get("_o7d_last")
    var terms: Dictionary={
        "receipt_ok":r.get("ok",false) and r.get("published",false),
        "generation_3":exact_number_8aa(r.get("generation"),3),
        "three_publications":publications.size()==3,
        "context_exact":exact_develop_context_8aa(context),
        "request_target":last.get("tx_id")=="o8:develop" and exact_number_8aa(last.get("request_code"),1450) and exact_number_8aa(packet.get("m_fabao_inst_id"),102),
        "response_values":exact_number_8aa(result.get("m_final_level"),2) and exact_number_8aa(result.get("m_final_exp"),10),
        "durable_receipt":fresh==r,
        "ledger_money":exact_number_8aa(projection.get("m_money"),12205),
        "ledger_stock":projection.has("item_rows") and stock==0,
        "ledger_gear":exact_number_8aa(gear.get("m_enchant_level"),2) and exact_number_8aa(gear.get("m_enchant_exp"),10) and exact_number_8aa(gear.get("m_level"),6),
        "same_page":live,
        "ui_generation":exact_number_8aa(ui_gen,3),
        "ui_money":exact_number_8aa(ui_money,12205),
        "ui_stock":exact_number_8aa(owned.get("7011"),0),
        "ui_gear":exact_number_8aa(ui_gear.get("m_enchant_level"),2) and exact_number_8aa(ui_gear.get("m_enchant_exp"),10) and exact_number_8aa(ui_gear.get("m_level"),6),
        "source_events":_events()==[_event_row("Event_ItemList_Changed",null),_event_row("Event_FabaoList_Changed",102)],
        "refresh":refresh.get("ok",false) and refresh.get("action")=="REFRESHED_SAME_PAGE" and exact_number_8aa(refresh.get("generation"),3)
    }
    var ok: bool=true
    for key in terms:
        if not terms[key]: ok=false
    print("A11O8AA_DEVELOP_WITNESS "+JSON.stringify({"ok":ok,"terms":terms,"context":context,"old_dictionary_equal":context is Dictionary and context=={"m_cost":20,"m_old_enchant_level":1},"cost_type":typeof(context.get("m_cost")) if context is Dictionary else -1,"old_level_type":typeof(context.get("m_old_enchant_level")) if context is Dictionary else -1,"receipt_reason":r.get("reason",""),"generation":r.get("generation"),"publications":publications.size(),"ledger_money":projection.get("m_money"),"ledger_stock":stock,"ledger_gear":gear,"ui_money":ui_money,"ui_owned":owned,"ui_generation":ui_gen,"ui_gear":ui_gear,"refresh":refresh}))
    if ok: print("A11O8AA_CONTEXT_PASS DURABLE_DEVELOP_AND_FORMAL_UI")
    return ok
# O8AB: honor the existing formal-page lifetime fence. No production changes.
# Exercise both refusal while the page is live and successful teardown after
# the normal close_requested signal. Keep the V9 ledger and event count fixed.
func teardown_witness_8ab(main: Node,page: Control,j: RefCounted,gate: RefCounted,r: Dictionary) -> bool:
    var callback: Callable=Callable(main,"_o7d_on_commit")
    var reader: RefCounted=main.get("_o7c_session")
    var before: Dictionary={
        "page_live":is_instance_valid(page) and page_of(main)==page,
        "session_live":reader!=null and main.get("_o7d_writer")==j,
        "subscription_live":j.is_connected("committed",callback),
        "generation_9":exact_number_8aa(main.get("_o7d_generation"),9) and exact_number_8aa(r.get("generation"),9),
        "ledger_unchanged":unchanged(j,r,9),
        "no_pending":not gate.call("has_pending")
    }
    for key in before:
        if not before[key]:
            print("A11O8AB_TEARDOWN_WITNESS "+JSON.stringify({"phase":"PRECONDITION","ok":false,"terms":before}));return false
    var refused: bool=not main.call("detach_o7c_isolated_journal")
    var live_terms: Dictionary={"detach_refused":refused,"page_retained":is_instance_valid(page) and page_of(main)==page,"reader_retained":main.get("_o7c_session")==reader,"writer_retained":main.get("_o7d_writer")==j,"subscription_retained":j.is_connected("committed",callback),"ledger_unchanged":unchanged(j,r,9)}
    var live_ok: bool=true
    for key in live_terms:
        if not live_terms[key]: live_ok=false
    print("A11O8AB_TEARDOWN_WITNESS "+JSON.stringify({"phase":"LIVE_DETACH_REFUSED","ok":live_ok,"terms":live_terms}))
    if not live_ok: return false
    print("A11O8AB_TEARDOWN_PASS LIVE_DETACH_REFUSED")
    # Reuse O7C's already-certified normal page close, not direct field writes.
    await close_page(main)
    var closed_terms: Dictionary={"main_alive":is_instance_valid(main),"native_page_cleared":page_of(main)==null,"former_page_freed":not is_instance_valid(page),"reader_retained":main.get("_o7c_session")==reader,"writer_retained":main.get("_o7d_writer")==j,"subscription_retained":j.is_connected("committed",callback),"ledger_unchanged":unchanged(j,r,9)}
    var closed_ok: bool=true
    for key in closed_terms:
        if not closed_terms[key]: closed_ok=false
    print("A11O8AB_TEARDOWN_WITNESS "+JSON.stringify({"phase":"PAGE_CLOSE_BEFORE_DETACH","ok":closed_ok,"terms":closed_terms}))
    if not closed_ok: return false
    print("A11O8AB_TEARDOWN_PASS PAGE_CLOSE_BEFORE_DETACH")
    var detached: bool=main.call("detach_o7c_isolated_journal")
    var session_closed: bool=gate.call("close_session")
    var late: Dictionary=accept_op(gate,{},enhance())
    var terms: Dictionary={"detach_ok":detached,"reader_released":main.get("_o7c_session")==null,"writer_released":main.get("_o7d_writer")==null,"subscription_released":not j.is_connected("committed",callback),"refresh_state_cleared":main.get("_o7d_generation")==0 and main.get("_o7d_refreshes")==0 and (main.get("_o7d_last") as Dictionary).is_empty() and (main.get("_o7c_last_status") as Dictionary).is_empty(),"session_closed":session_closed,"no_pending":not gate.call("has_pending"),"closed_session_rejects_response":denied(late,"SESSION_NOT_READY"),"closed_session_rejects_request":denied(begin_op(gate,r,enhance(),"o8:closed"),"SESSION_NOT_READY"),"ledger_unchanged":unchanged(j,r,9)}
    var ok: bool=true
    for key in terms:
        if not terms[key]: ok=false
    print("A11O8AB_TEARDOWN_WITNESS "+JSON.stringify({"phase":"DETACH_SESSION_RELEASE","ok":ok,"terms":terms,"late_reason":late.get("reason",""),"publications":publications.size(),"generation":r.get("generation")}))
    if ok: print("A11O8AB_TEARDOWN_PASS DETACH_SESSION_RELEASE")
    return ok
func _run() -> void:
    if not develop_context_self_test_8aa():
        push_error("A11O8_CHECK_FAIL JSON_CONTEXT_SELF_TEST");quit(2);return
    var temp: String=OS.get_environment("TEMP")
    if temp.is_empty(): temp=OS.get_environment("TMPDIR")
    if temp.is_empty(): temp="/tmp"
    var path: String=temp.replace("\\","/").path_join("JN_A11O7B_O8_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()])
    var j: RefCounted=WriterScript.new()
    if not verify8(DirAccess.make_dir_absolute(path)==OK and put(path.path_join("ISOLATED_ONLY.txt"),"A11O7B_TEST_ONLY") and j.call("attach",path),"ISOLATED_ROOT"): return
    j.connect("committed",Callable(self,"_on_publish"))
    var genesis: Dictionary=fixture()
    if not verify8(fixture_cap_witness(genesis),"SOURCE_CAP_GENESIS"): return
    var r: Dictionary=j.call("commit",genesis,0,"")
    var gate: RefCounted=RequestGate.new()
    if not verify8(r.get("ok",false) and r.get("generation")==1 and publications.size()==1 and gate.call("open_session",j) and not gate.call("open_session",j) and not RequestGate.new().call("open_session",JournalScript.new()),"EXPLICIT_SESSION_FENCE"): return
    var op: Dictionary=enhance()
    if not verify8(denied(accept_op(gate,{},op),"NO_PENDING_REQUEST") and unchanged(j,r,1),"UNSOLICITED_RESPONSE"): return
    var bad: Dictionary=op.duplicate(true);bad["dest"]=121
    var bad_owner: Dictionary=op.duplicate(true);bad_owner["packet"]["m_from_card"]=true;bad_owner["packet"]["m_card_inst_id"]=1
    var extra: Dictionary=op.duplicate(true);extra["packet"]["m_cost_money"]=0
    if not verify8(denied(begin_op(gate,r,bad,"o8:bad_dest")) and denied(begin_op(gate,r,bad_owner,"o8:bad_owner")) and denied(begin_op(gate,r,extra,"o8:extra")) and unchanged(j,r,1),"BAD_REQUEST_SHAPE_DEST_OWNER"): return
    var stale: Dictionary=r.duplicate(true);stale["token"]="stale"
    if not verify8(denied(begin_op(gate,stale,op,"o8:stale"),"REQUEST_STALE_STATE"),"STALE_REQUEST_FENCE"): return
    var t: Dictionary=begin_op(gate,r,op,"o8:ng")
    if not verify8(t.get("ok",false) and gate.call("has_pending") and denied(begin_op(gate,r,op,"o8:second"),"REQUEST_IN_FLIGHT") and unchanged(j,r,1),"ONE_PENDING_NO_COMMIT"): return
    if not verify8(denied(gate.call("accept","wrong",1058,122,9002005,op["result"]),"RESPONSE_SESSION_MISMATCH") and denied(gate.call("accept",t["ticket"],1056,122,1),"RESPONSE_SESSION_MISMATCH") and denied(gate.call("accept",t["ticket"],1058,121,9002005,op["result"]),"RESPONSE_SESSION_MISMATCH") and gate.call("has_pending") and unchanged(j,r,1),"MISMATCH_PRESERVES_PENDING"): return
    if not verify8(denied(gate.call("accept",t["ticket"],1058,122,2),"SOURCE_OPERATION_FAILED") and not gate.call("has_pending") and unchanged(j,r,1) and denied(begin_op(gate,r,op,"o8:ng"),"REQUEST_ID_ALREADY_USED_IN_SESSION"),"NG_CONSUMED_NO_PUBLICATION"): return
    t=begin_op(gate,r,op,"o8:wrong_code")
    if not verify8(t.get("ok",false) and denied(gate.call("accept",t["ticket"],1058,122,1),"RESPONSE_CODE_MISMATCH") and not gate.call("has_pending") and unchanged(j,r,1),"WRONG_SUCCESS_CODE_CONSUMED"): return
    t=begin_op(gate,r,op,"o8:invalid_result")
    var invalid: Dictionary=op["result"].duplicate(true);invalid["m_cost_money"]=12346
    if not verify8(t.get("ok",false) and denied(gate.call("accept",t["ticket"],1058,122,9002005,invalid),"RESPONSE_REPLAY_OR_SOURCE_CAP_REJECTED") and unchanged(j,r,1),"INSUFFICIENT_RESOURCE_NO_COMMIT"): return
    t=begin_op(gate,r,op,"o8:source_cap")
    invalid=op["result"].duplicate(true);invalid["m_level_add"]=[18]
    var cap_cfg: Dictionary=CatalogScript.new().call("config","Fabaos",221111001)
    if not verify8(int(cap_cfg.get("lvlimit",0))==20 and t.get("ok",false) and denied(gate.call("accept",t["ticket"],1058,122,9002005,invalid),"RESPONSE_REPLAY_OR_SOURCE_CAP_REJECTED") and unchanged(j,r,1),"SOURCE_LEVEL_CAP_POST_RESPONSE"): return
    t=begin_op(gate,r,op,"o8:cancel")
    if not verify8(t.get("ok",false) and not gate.call("cancel","wrong") and gate.call("cancel",t["ticket"]) and denied(accept_op(gate,t,op),"NO_PENDING_REQUEST") and unchanged(j,r,1),"CANCEL_LATE_RESPONSE"): return
    var expired_direct: bool=expiry_case(gate,j,r,op,"o8:expire",false)
    var expired_polled: bool=false
    if expired_direct: expired_polled=expiry_case(gate,j,r,op,"o8:expire_poll",true)
    if not verify8(expired_direct and expired_polled,"EXPIRED_RESPONSE"): return
    var main: Node=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame
    var entry: BaseButton=main.get("quick_buttons").get("idZhuangBei") as BaseButton
    var form_entry: BaseButton=main.get("button_nodes").get("idZhenXing") as BaseButton
    if not verify8(entry!=null and form_entry!=null and main.call("bind_o7d_isolated_journal",j,30,[1]),"FORMAL_EVENT_BIND"): return
    entry.pressed.emit();await process_frame
    var page: Control=page_of(main)
    if not verify8(page!=null and page.get_meta("o7c_generation",0)==1 and cell_of(page,102)!=null and cell_of(page,102).get_node("idSprite/idLevel").text=="3","FORMAL_LIST_V1"): return
    t=begin_op(gate,r,op,"o8:enhance")
    # The returned packet and caller's input are detached from the sealed request.
    if not verify8(t.get("ok",false) and unchanged(j,r,1),"REQUEST_SEALED_BEFORE_RESPONSE"): return
    t["packet"]["m_fabao_inst_id"]=103;op["packet"]["m_fabao_inst_id"]=103
    r=accept_op(gate,t,op);await process_frame
    if not verify8(r.get("ok",false) and r.get("generation")==2 and publications.size()==2 and r["document"]["responses"].back()["packet"]["m_fabao_inst_id"]==102 and page_of(main)==page and cell_of(page,102).get_node("idSprite/idLevel").text=="6" and cell_of(page,103).get_node("idSprite/idLevel").text=="3" and page.get("_enhance_fixture_money")==12225,"SEALED_TARGET_AND_SAME_PAGE_REFRESH"): return
    var original_cell: Control=cell_of(page,102)
    if not verify8(denied(accept_op(gate,t,op),"NO_PENDING_REQUEST") and unchanged(j,r,2) and cell_of(page,102)==original_cell,"DUPLICATE_RESPONSE_NO_REBUILD"): return
    op=develop();bad=op.duplicate(true);bad["packet"]["m_materials"][0]["m_quantity"]=3
    if not verify8(denied(begin_op(gate,r,bad,"o8:stock")) and unchanged(j,r,2),"DEVELOP_STOCK_PREFLIGHT"): return
    t=begin_op(gate,r,op,"o8:develop_bad");invalid=op["result"].duplicate(true);invalid["m_final_exp"]=11
    if not verify8(t.get("ok",false) and denied(gate.call("accept",t["ticket"],1450,122,9003530,invalid)) and unchanged(j,r,2),"DEVELOP_RESULT_MISMATCH"): return
    t=begin_op(gate,r,op,"o8:develop");r=accept_op(gate,t,op);await process_frame
    if not verify8(develop_commit_witness_8aa(j,r,main,page),"DEVELOP_CONTEXT_DERIVED_AND_REFRESHED"): return
    op=reset();t=begin_op(gate,r,op,"o8:locked");invalid=op["result"].duplicate(true);invalid["m_prop_id1"]=152
    if not verify8(t.get("ok",false) and denied(gate.call("accept",t["ticket"],1451,122,9003531,invalid)) and unchanged(j,r,3),"RESET_LOCK_REJECTED"): return
    t=begin_op(gate,r,op,"o8:reset");r=accept_op(gate,t,op);await process_frame
    if not verify8(r.get("ok",false) and r.get("generation")==4 and publications.size()==4 and page.get("_develop_gold")==2 and row_of(page,102)["fabao"]["m_enchant_prop_id2"]==201,"RESET_COMMIT_REFRESH"): return
    await close_page(main);form_entry.pressed.emit();await process_frame;page=page_of(main)
    op=equip();t=begin_op(gate,r,op,"o8:equip_bad")
    if not verify8(t.get("ok",false) and denied(gate.call("accept",t["ticket"],1056,122,1,{"m_fabao_inst_id":103}),"MOVE_RESPONSE_HAS_BODY") and unchanged(j,r,4),"MOVE_ACK_CANNOT_OVERRIDE_TARGET"): return
    t=begin_op(gate,r,op,"o8:equip");r=accept_op(gate,t,op);await process_frame
    var slot: Control=page.find_child("idItem3",true,false) as Control if page!=null else null
    if not verify8(r.get("ok",false) and r.get("generation")==5 and publications.size()==5 and page_of(main)==page and page.get_meta("o7c_generation",0)==5 and page.call("_wearing_card")["gear"][2]["instance_id"]==102 and slot!=null and slot.get_node("idLevel").text=="6" and slot.has_node("idKaiFaLevelDi/idKaiFaLevel2"),"EQUIP_ACK_FORM_REFRESH"): return
    if not await shot("RequestGate_formation"): quit(2);return
    op=_unload();t=begin_op(gate,r,op,"o8:stale_ack")
    # Simulate a different, already-authorized writer operation while waiting.
    # Existing O7D is intentionally still callable for historical routes.
    var direct: Dictionary=op.duplicate(true);direct["tx_id"]="o8:external_unload";direct["seq"]=5
    r=commit_next(j,r,direct);await process_frame
    if not verify8(t.get("ok",false) and r.get("ok",false) and r.get("generation")==6 and denied(accept_op(gate,t,op),"RESPONSE_STALE_STATE") and unchanged(j,r,6) and not page.call("_wearing_card")["gear"].has(2),"STALE_ACK_AFTER_OTHER_COMMIT"): return
    op=equip(6);t=begin_op(gate,r,op,"o8:reequip");r=accept_op(gate,t,op);await process_frame
    if not verify8(r.get("ok",false) and r.get("generation")==7 and page.call("_wearing_card")["gear"].has(2),"REEQUIP_NEW_TRANSACTION"): return
    op=_unload(7);t=begin_op(gate,r,op,"o8:unload");r=accept_op(gate,t,op);await process_frame
    if not verify8(r.get("ok",false) and r.get("generation")==8 and publications.size()==8 and not page.call("_wearing_card")["gear"].has(2),"UNLOAD_MATCHED_ACK"): return
    # All unload affects remaining slot 0 of card 1, not card 2.
    op={"request_code":1077,"dest":122,"response_code":1,"packet":{"m_card_inst_id":1}}
    t=begin_op(gate,r,op,"o8:unload_all");r=accept_op(gate,t,op);await process_frame
    if not verify8(r.get("ok",false) and r.get("generation")==9 and publications.size()==9 and page.call("_wearing_card")["gear"].is_empty() and r["projection"]["equipment_count"]==5,"UNLOAD_ALL_MATCHED_ACK"): return
    var teardown_ok: bool=await teardown_witness_8ab(main,page,j,gate,r)
    if not verify8(teardown_ok,"DETACH_AND_CLOSE"): return
    main.queue_free();await process_frame;await process_frame
    var reopened: RefCounted=WriterScript.new();var new_gate: RefCounted=RequestGate.new()
    if not verify8(reopened.call("attach",path) and reopened.call("load_latest")==r and new_gate.call("open_session",reopened) and denied(begin_op(new_gate,r,enhance(),"o8:enhance"),"REQUEST_ID_ALREADY_COMMITTED") and denied(accept_op(new_gate,t,op),"NO_PENDING_REQUEST"),"REOPEN_DURABLE_DUPLICATE_FENCE"): return
    if not verify8(new_gate.call("close_session") and r.get("master_blocked")==14 and not r.get("gameplay_authorized",true),"MASTER_BOUNDARY"): return
    for f in DirAccess.get_files_at(path): DirAccess.remove_absolute(path.path_join(f))
    if not verify8(DirAccess.remove_absolute(path)==OK,"ISOLATED_CLEANUP"): return
    print("A11O8_REQUEST_GATE_SMOKE_PASS checks=%d master_blocked=14"%nchecks);quit(0)
