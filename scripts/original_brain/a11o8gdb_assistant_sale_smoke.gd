extends "res://scripts/original_brain/a11o8gdaa_assistant_ui_smoke.gd"
func _initialize() -> void:
    create_timer(180.0).timeout.connect(func(): push_error("A11O8GDB_CHECK_FAIL WATCHDOG");quit(2))
    call_deferred("_run")
func db_check(ok: bool,tag: String,detail: Variant=null) -> bool:
    if not ok:
        print("A11O8GDB_WITNESS "+JSON.stringify({"tag":tag,"detail":detail}))
        push_error("A11O8GDB_CHECK_FAIL "+tag);quit(2);return false
    print("A11O8GDB_CHECK_PASS "+tag);return true
func db_select(page: Control,iid: int) -> bool:
    return tap(aa_cell(page,iid),"idCellTouch")
func db_submit(page: Control) -> bool:
    return tap(page,"UIAssistant/idBottom/idOk")
func db_packet(ids: Array) -> Dictionary:
    return {"m_fabao_inst_ids":ids.duplicate()}
func db_ack(main: Node,t: Dictionary,code: int=1,body: Variant=null) -> Dictionary:
    return main.call("o8b_accept_isolated_response",str(t.get("ticket","")),1065,122,code,body)
func _run() -> void:
    var genesis: Dictionary=fixture()
    var snap: Dictionary=genesis["snapshot"]
    var bag: Array=snap["m_fabao_set"]["m_fabaos"]
    bag.append(gca_gear(201,237100001,1))
    bag.append(gca_gear(202,247200001,1))
    bag.append(gca_gear(203,257300001,1))
    bag.append(gca_gear(204,237200001,1))
    var card: Dictionary=gca_card("xb",900001)
    card["m_slots"].append({"m_slot_idx":3,"m_fabao":gca_gear(205,237100001,1)})
    snap["m_card_set"]["m_cards"].append(card)
    var temp: String=OS.get_environment("TEMP")
    if temp.is_empty(): temp=OS.get_environment("TMPDIR")
    if temp.is_empty(): temp="/tmp"
    var path: String=temp.replace("\\","/").path_join("JN_A11O7B_O8GDB_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()])
    var j: RefCounted=WriterScript.new()
    if not db_check(not DirAccess.dir_exists_absolute(path) and DirAccess.make_dir_absolute(path)==OK and put(path.path_join("ISOLATED_ONLY.txt"),"A11O7B_TEST_ONLY") and j.call("attach",path),"ROOT"): return
    j.connect("committed",Callable(self,"_on_publish"))
    var r: Dictionary=j.call("commit",genesis,0,"")
    if not db_check(r.get("ok",false) and stable(j,r,1),"GENESIS",r): return
    var main: Node=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame
    var entry: BaseButton=main.get("quick_buttons").get("idZhuShou") as BaseButton
    if not db_check(is_instance_valid(entry) and main.call("bind_o7d_isolated_journal",j,50,[1]),"READONLY_BIND"): return
    entry.pressed.emit();await process_frame
    var page: Control=page_of(main)
    if not db_check(tap(page,"UIAssistant/idPage2") and db_select(page,201) and db_submit(page) and pending(main).is_empty() and stable(j,r,1),"READONLY_NO_WRITE"): return
    if not db_check(tap(page,"UIAssistant/idWinClose"),"READONLY_CLOSE"): return
    await process_frame;await process_frame
    if not db_check(main.call("detach_o7c_isolated_journal") and main.call("bind_o8b_isolated_journal",j,50,[1]),"SESSION"): return
    entry.pressed.emit();await process_frame;page=page_of(main)
    if not db_check(tap(page,"UIAssistant/idPage2") and aa_cell(page,201)!=null and aa_cell(page,202)!=null and aa_cell(page,203)!=null and aa_cell(page,204)!=null and aa_cell(page,205)==null and aa_cell(page,102)==null,"ENTRY"): return
    if not db_check(db_submit(page) and pending(main).is_empty() and not main.call("_o8gdb_begin_assistant_sale",page).get("ok",true) and stable(j,r,1),"EMPTY_UNSIGNALED"): return
    var gate: RefCounted=main.get("_o8b_gate")
    var denied: bool=true
    for ids in [[],[205],[201,102],[201,201],[201,999999],["201"],[201.5],[true]]:
        var bad: Dictionary=gate.call("begin","o8gdb:bad:"+Crypto.new().generate_random_bytes(8).hex_encode(),1065,122,db_packet(ids),1,str(r["token"]))
        denied=denied and not bad.get("ok",true) and not gate.call("has_pending")
    if not db_check(denied and stable(j,r,1),"INVALID_REQUESTS"): return
    if not db_check(tap(page,"UIAssistant/idClassPage2") and tap(page,"UIAssistant/idBottom/idFilter"),"SCREEN_OPEN"): return
    var modal: Control=page.get("_sale_modal") as Control
    if not db_check(tap(modal,"idLayer/idSanXing") and tap(modal,"idLayer/idQueRen") and page.get("_selected")==[201] and pending(main).is_empty(),"SCREEN_BLUE_ONLY"): return
    if not db_check(tap(page,"UIAssistant/idClassPage1") and page.get("_selected").is_empty() and db_select(page,201) and db_select(page,202) and db_select(page,203) and page.get("_selected_money").text=="760","MIXED_QUALITY_QUOTE"): return
    if not await shot("AssistantSale_selected"): db_check(false,"SHOT");return
    var clicked: bool=db_submit(page)
    var t: Dictionary=pending(main)
    if not db_check(clicked and not is_instance_valid(page.get("_sale_modal")) and packet_is(t,1065,db_packet([201,202,203]),1) and stable(j,r,1),"DIRECT_PENDING",t): return
    if not db_check(db_submit(page) and pending(main)==t and stable(j,r,1),"DUPLICATE_CLICK"): return
    if not db_check(not db_ack(main,t,2).get("ok",true) and pending(main).is_empty() and stable(j,r,1),"NG_NO_WRITE"): return
    clicked=db_submit(page);t=pending(main)
    if not db_check(clicked and not db_ack(main,t,1,{"money":999999}).get("ok",true) and pending(main).is_empty() and stable(j,r,1),"FORGED_ACK_NO_WRITE"): return
    clicked=db_submit(page);t=pending(main)
    if not db_check(clicked and packet_is(t,1065,db_packet([201,202,203]),1),"RETRY"): return
    var prior: Dictionary=r
    r=db_ack(main,t);await process_frame;await process_frame
    if not db_check(r.get("ok",false) and stable(j,r,2) and page_of(main)==page and page.get_meta("o7c_generation",0)==2 and page.get("_page")==2 and page.get("_selected").is_empty() and page.get("_selected_money").text=="0" and aa_cell(page,201)==null and aa_cell(page,202)==null and aa_cell(page,203)==null and aa_cell(page,204)!=null,"ACK_REFRESH",r): return
    var before: Dictionary=prior["projection"]["snapshot"]
    var after: Dictionary=r["projection"]["snapshot"]
    var expected: Array=before["m_fabao_set"]["m_fabaos"].filter(func(g: Dictionary): return not [201,202,203].has(int(g["m_fabao_inst_id"])))
    if not db_check(int(after["m_money"])==int(before["m_money"])+760 and after["m_fabao_set"]["m_fabaos"]==expected and after["m_card_set"]==before["m_card_set"] and after["m_other_item_set"]==before["m_other_item_set"] and after["m_gold"]==before["m_gold"] and _events()==[_event_row("Event_Money_Changed",null),_event_row("Event_FabaoList_Changed",null)],"DURABLE_EVENTS",r): return
    if not db_check(not db_ack(main,t).get("ok",true) and stable(j,r,2),"DUPLICATE_ACK"): return
    if not await shot("AssistantSale_after"): db_check(false,"SHOT_AFTER");return
    var reopen: RefCounted=WriterScript.new()
    var fresh: RefCounted=load("res://scripts/original_brain/original_equipment_request_gate_stage88.gd").new()
    var opened: bool=reopen.call("attach",path) and reopen.call("load_latest")==r and fresh.call("open_session",reopen)
    var dup: Dictionary=fresh.call("begin",str(t["tx_id"]),1065,122,db_packet([204]),2,str(r["token"]))
    if not db_check(opened and not dup.get("ok",true) and dup.get("reason")=="REQUEST_ID_ALREADY_COMMITTED" and fresh.call("close_session"),"REOPEN"): return
    clicked=db_select(page,204) and db_submit(page);t=pending(main)
    if not db_check(clicked and packet_is(t,1065,db_packet([204]),2) and not main.call("detach_o7c_isolated_journal") and tap(page,"UIAssistant/idWinClose"),"CLOSE_PENDING"): return
    await process_frame;await process_frame
    if not db_check(pending(main).is_empty() and not db_ack(main,t).get("ok",true) and stable(j,r,2) and main.call("detach_o7c_isolated_journal"),"DETACH"): return
    main.queue_free();await process_frame;await process_frame;fresh=null;reopen=null;gate=null;j=null
    for f in DirAccess.get_files_at(path): DirAccess.remove_absolute(path.path_join(f))
    if not db_check(DirAccess.remove_absolute(path)==OK,"CLEANUP"): return
    print("A11O8GDB_ASSISTANT_SALE_SMOKE_PASS checks=24 master_blocked=14");quit(0)
