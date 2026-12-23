extends "res://scripts/original_brain/a11o7d_equipment_event_refresh_smoke.gd"
var bchecks: int=0
func _initialize() -> void:
    create_timer(120).timeout.connect(func(): push_error("A11O8B_CHECK_FAIL WATCHDOG"); quit(2))
    call_deferred("_run")
func bcheck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A11O8B_CHECK_FAIL "+tag); quit(2); return false
    bchecks+=1; print("A11O8B_CHECK_PASS "+tag); return true
func pending(main: Node) -> Dictionary:
    return main.call("o8b_pending_request")
func answer(main: Node,t: Dictionary,code: int=1) -> Dictionary:
    return main.call("o8b_accept_isolated_response",str(t.get("ticket","")),int(t.get("request_code",0)),122,code)
func stable(j: RefCounted,r: Dictionary,n: int) -> bool:
    return j.call("load_latest")==r and publications.size()==n
func iid_at(page: Control,slot: int) -> int:
    var card: Dictionary=page.call("_wearing_card")
    return int(card.get("gear",{}).get(slot,{}).get("instance_id",-1))
func candidate_of(page: Control) -> Control:
    return page.get("_wearing_page") as Control
func candidate_click(v: Control,iid: int) -> bool:
    if not is_instance_valid(v): return false
    var cell: Control=v.get("cells").get(iid) as Control
    return tap(cell,"idItemPutUpBtn")
func bcenter(page: Control,slot: int) -> Vector2:
    var cell: Control=page.call("_gesture_cell",slot)
    return cell.get_global_transform_with_canvas()*(cell.size*0.5)
func bmouse(point: Vector2,down: bool) -> void:
    var e:=InputEventMouseButton.new(); e.button_index=MOUSE_BUTTON_LEFT; e.position=point; e.global_position=point; e.pressed=down; e.button_mask=MOUSE_BUTTON_MASK_LEFT if down else 0
    root.push_input(e,true)
func bdrag(page: Control,src: int,dst: int) -> void:
    var a: Vector2=bcenter(page,src); var b: Vector2=bcenter(page,dst)
    bmouse(a,true)
    var e:=InputEventMouseMotion.new(); e.position=b; e.global_position=b; e.button_mask=MOUSE_BUTTON_MASK_LEFT
    root.push_input(e,true); bmouse(b,false)
func unload_button(page: Control) -> BaseButton:
    return (page.get("_cover") as Control).find_child("idFabaoEquip",true,false) as BaseButton
func packet_is(t: Dictionary,code: int,p: Dictionary,gen: int) -> bool:
    return t.get("ok",false) and t.get("request_code")==code and t.get("dest")==122 and t.get("generation")==gen and t.get("packet")==p and str(t.get("ticket","")).length()==48 and not t.get("published",true) and not t.get("gameplay_authorized",true)
func _run() -> void:
    var temp: String=OS.get_environment("TEMP")
    if temp.is_empty(): temp=OS.get_environment("TMPDIR")
    if temp.is_empty(): temp="/tmp"
    var path: String=temp.replace("\\","/").path_join("JN_A11O7B_O8B_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()])
    var j: RefCounted=WriterScript.new()
    if not bcheck(DirAccess.make_dir_absolute(path)==OK and put(path.path_join("ISOLATED_ONLY.txt"),"A11O7B_TEST_ONLY") and j.call("attach",path),"ROOT"): return
    j.connect("committed",Callable(self,"_on_publish"))
    var genesis: Dictionary=fixture()
    var r: Dictionary=j.call("commit",genesis,0,"")
    if not bcheck(fixture_cap_witness(genesis) and r.get("ok",false) and r.get("generation")==1 and publications.size()==1,"GENESIS"): return
    var main: Node=load("res://Main.tscn").instantiate(); root.add_child(main); await process_frame
    var form_entry: BaseButton=main.get("button_nodes").get("idZhenXing") as BaseButton
    if not bcheck(form_entry!=null and main.call("bind_o8b_isolated_journal",j,30,[1]) and not main.call("bind_o8b_isolated_journal",j,30,[1]) and pending(main).is_empty() and j.is_connected("committed",Callable(main,"_o7d_on_commit")),"EXPLICIT_BIND"): return
    form_entry.pressed.emit(); await process_frame
    var page: Control=page_of(main)
    if not bcheck(is_instance_valid(page) and page.get_meta("o7c_generation",0)==1 and iid_at(page,0)==101 and iid_at(page,2)==-1,"FORM_ENTRY"): return
    var slot: Control=page.call("_gesture_cell",0)
    if not tap(slot,"idWearingTap"): push_error("A11O8B_CHECK_FAIL OPEN_CANDIDATE");quit(2);return
    await process_frame
    var v: Control=candidate_of(page)
    var expected: Dictionary={"m_card_inst_id":1,"m_fabao_inst_id":102,"m_from_card_inst_id":0,"m_from_card":false,"m_slot_idx":0}
    var clicked: bool=candidate_click(v,102)
    var t: Dictionary=pending(main)
    print("A11O8B_CANDIDATE_WITNESS "+JSON.stringify({"clicked":clicked,"intent":v.get("last_intent") if is_instance_valid(v) else {},"packet":t.get("packet",{}),"generation":t.get("generation"),"last":main.get("_o8b_last")}))
    if not bcheck(clicked and packet_is(t,1056,expected,1) and stable(j,r,1) and iid_at(page,0)==101,"CANDIDATE_PENDING"): return
    if not bcheck(candidate_click(v,102) and pending(main)==t and stable(j,r,1) and main.get("_o8b_last").get("reason")=="REQUEST_IN_FLIGHT","DUPLICATE_CLICK"): return
    var bad: Dictionary=main.call("o8b_accept_isolated_response","wrong-ticket",1056,122,1)
    if not bcheck(not bad.get("ok",true) and bad.get("reason")=="RESPONSE_SESSION_MISMATCH" and pending(main)==t and stable(j,r,1),"MISMATCH_NO_WRITE"): return
    bad=answer(main,t,2)
    if not bcheck(not bad.get("ok",true) and bad.get("reason")=="SOURCE_OPERATION_FAILED" and pending(main).is_empty() and stable(j,r,1) and candidate_of(page)==v,"NG_NO_WRITE"): return
    if not bcheck(candidate_click(v,102) and packet_is(pending(main),1056,expected,1) and pending(main).get("ticket")!=t.get("ticket"),"RETRY_EQUIP"): return
    t=pending(main); r=answer(main,t); await process_frame; await process_frame
    if not bcheck(r.get("ok",false) and r.get("generation")==2 and publications.size()==2 and page_of(main)==page and not is_instance_valid(v) and iid_at(page,0)==102 and pending(main).is_empty(),"EQUIP_ACK"): return
    bdrag(page,0,2); await process_frame
    t=pending(main); expected={"m_card_inst_id":1,"m_fabao_inst_id":102,"m_from_card_inst_id":1,"m_from_card":true,"m_slot_idx":2}
    print("A11O8B_DRAG_WITNESS "+JSON.stringify({"intent":page.get("_gesture_intent"),"packet":t.get("packet",{}),"last":main.get("_o8b_last")}))
    if not bcheck(packet_is(t,1056,expected,2) and iid_at(page,0)==102 and iid_at(page,2)==-1 and stable(j,r,2),"DRAG_PENDING"): return
    r=answer(main,t); await process_frame; await process_frame
    slot=page.call("_gesture_cell",2)
    if not bcheck(r.get("ok",false) and r.get("generation")==3 and publications.size()==3 and page_of(main)==page and iid_at(page,0)==-1 and iid_at(page,2)==102 and slot!=null and slot.get_node("idLevel").text=="3" and pending(main).is_empty(),"DRAG_ACK"): return
    if not await shot("UIIntent_formation"): push_error("A11O8B_CHECK_FAIL SCREENSHOT");quit(2);return
    var btn: BaseButton=unload_button(page)
    if btn==null or btn.disabled: push_error("A11O8B_CHECK_FAIL UNLOAD_BUTTON");quit(2);return
    btn.pressed.emit(); await process_frame
    var modal: Control=page.get("_unload_modal") as Control
    if not bcheck(tap(modal,"idLayer/idCloseBtn") and pending(main).is_empty() and stable(j,r,3) and iid_at(page,2)==102,"UNLOAD_CANCEL"): return
    await process_frame; btn.pressed.emit();await process_frame;modal=page.get("_unload_modal") as Control
    var confirm: bool=tap(modal,"idLayer/idOk");t=pending(main)
    if not bcheck(confirm and packet_is(t,1077,{"m_card_inst_id":1},3) and stable(j,r,3) and iid_at(page,2)==102,"UNLOAD_CONFIRM_PENDING"): return
    r=answer(main,t);await process_frame;await process_frame
    if not bcheck(r.get("ok",false) and r.get("generation")==4 and publications.size()==4 and page_of(main)==page and page.call("_wearing_card")["gear"].is_empty() and pending(main).is_empty(),"UNLOAD_ACK"): return
    # Close a real root while another request is waiting. No late ACK can write.
    slot=page.call("_gesture_cell",0)
    if not tap(slot,"idWearingTap"): push_error("A11O8B_CHECK_FAIL REOPEN_CANDIDATE");quit(2);return
    await process_frame;v=candidate_of(page)
    if not candidate_click(v,102): push_error("A11O8B_CHECK_FAIL REOPEN_CLICK");quit(2);return
    t=pending(main)
    var live_refused: bool=not main.call("detach_o7c_isolated_journal")
    var had_pending: bool=packet_is(t,1056,{"m_card_inst_id":1,"m_fabao_inst_id":102,"m_from_card_inst_id":0,"m_from_card":false,"m_slot_idx":0},4)
    await close_page(main)
    bad=answer(main,t)
    if not bcheck(live_refused and had_pending and not is_instance_valid(page) and pending(main).is_empty() and not bad.get("ok",true) and stable(j,r,4),"CLOSE_CANCEL_PENDING"): return
    if not bcheck(main.call("detach_o7c_isolated_journal") and main.get("_o8b_gate")==null and main.get("_o7c_session")==null and not j.is_connected("committed",Callable(main,"_o7d_on_commit")) and not r.get("gameplay_authorized",true) and r.get("master_blocked")==14,"DETACH"): return
    main.queue_free();await process_frame;await process_frame
    for f in DirAccess.get_files_at(path): DirAccess.remove_absolute(path.path_join(f))
    if not bcheck(DirAccess.remove_absolute(path)==OK,"CLEANUP"): return
    print("A11O8B_UI_INTENT_SMOKE_PASS checks=%d master_blocked=14"%bchecks);quit(0)
