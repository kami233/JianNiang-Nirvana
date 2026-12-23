extends "res://scripts/original_brain/a11o8b_formation_ui_request_smoke.gd"
var sale_checks: int=0
func _initialize() -> void:
    create_timer(120.0).timeout.connect(func(): push_error("A11O8D_CHECK_FAIL WATCHDOG"); quit(2))
    call_deferred("_run")
func sale_check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A11O8D_CHECK_FAIL "+tag); quit(2); return false
    sale_checks+=1; print("A11O8D_CHECK_PASS "+tag); return true
func sale_footer(page: Control) -> Control:
    return page.get("_sale_footer") as Control if is_instance_valid(page) else null
func sale_modal(page: Control) -> Control:
    return page.get("_sale_modal") as Control if is_instance_valid(page) else null
func sale_select(page: Control,iid: int) -> bool:
    return tap(cell_of(page,iid),"idSaleCellTouch")
func sale_submit(page: Control) -> bool:
    return tap(sale_footer(page),"idOk")
func sale_packet(ids: Array) -> Dictionary:
    return {"m_fabao_inst_ids":ids.duplicate()}
func sale_answer(main: Node,t: Dictionary,code: int=1,body: Variant=null) -> Dictionary:
    return main.call("o8b_accept_isolated_response",str(t.get("ticket","")),1065,122,code,body)
func sale_witness(main: Node,page: Control,j: RefCounted,label: String) -> void:
    var receipt: Dictionary=j.call("load_latest")
    var ids: Array=[]
    for row in receipt.get("projection",{}).get("rows",[]): ids.append(row["fabao"]["m_fabao_inst_id"])
    print("A11O8D_WITNESS "+JSON.stringify({"step":label,"generation":receipt.get("generation"),"money":receipt.get("projection",{}).get("m_money"),"ids":ids,"last":main.get("_o8b_last"),"pending":pending(main),"selected":page.get("_sale_selected") if is_instance_valid(page) else [],"page_generation":page.get_meta("o7c_generation",0) if is_instance_valid(page) else -1,"publications":publications.size()}))
func sale_durable(r: Dictionary,prior: Dictionary,ids: Array,money: int) -> bool:
    if not r.get("ok",false): return false
    var a: Dictionary=r["projection"]
    var b: Dictionary=prior["projection"]
    var snap: Dictionary=a["snapshot"]
    var old: Dictionary=b["snapshot"]
    var got: Array=[]; var expected: Array=[]
    for row in a["rows"]: got.append(int(row["fabao"]["m_fabao_inst_id"]))
    for row in b["rows"]:
        var iid: int=int(row["fabao"]["m_fabao_inst_id"])
        if not ids.has(iid): expected.append(iid)
    got.sort(); expected.sort()
    return int(a["m_money"])==money and got==expected and int(a["equipment_count"])==int(b["equipment_count"])-ids.size() and int(a["bag_count"])==int(b["bag_count"])-ids.size() and snap["m_card_set"]==old["m_card_set"] and snap["m_other_item_set"]==old["m_other_item_set"] and snap["m_gold"]==old["m_gold"] and _events()==[_event_row("Event_Money_Changed",null),_event_row("Event_FabaoList_Changed",null)]
func _run() -> void:
    var temp: String=OS.get_environment("TEMP")
    if temp.is_empty(): temp=OS.get_environment("TMPDIR")
    if temp.is_empty(): temp="/tmp"
    var path: String=temp.replace("\\","/").path_join("JN_A11O7B_O8D_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()])
    var j: RefCounted=WriterScript.new()
    if not sale_check(DirAccess.make_dir_absolute(path)==OK and put(path.path_join("ISOLATED_ONLY.txt"),"A11O7B_TEST_ONLY") and j.call("attach",path),"ROOT"): return
    j.connect("committed",Callable(self,"_on_publish"))
    var genesis: Dictionary=fixture()
    # Preserve the already verified assistant level cap before adding sale-only rows.
    var cap_ok: bool=fixture_cap_witness(genesis)
    var bag: Array=genesis["snapshot"]["m_fabao_set"]["m_fabaos"]
    bag[1]=gear(103,231111001,3)
    bag.append(gear(106)); bag.append(gear(107))
    var r: Dictionary=j.call("commit",genesis,0,"")
    if not sale_check(cap_ok and r.get("ok",false) and r.get("generation")==1 and int(r["projection"]["equipment_count"])==7 and publications.size()==1,"GENESIS"): return
    var main: Node=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame
    var entry: BaseButton=main.get("quick_buttons").get("idZhuangBei") as BaseButton
    if not is_instance_valid(entry) or not main.call("bind_o7d_isolated_journal",j,30,[1]): sale_check(false,"READONLY_BIND"); return
    entry.pressed.emit();await process_frame
    var page: Control=page_of(main)
    if not sale_check(tap(page,"UIFabaoTabs/idPage4") and sale_select(page,102) and sale_submit(page) and pending(main).is_empty() and stable(j,r,1),"NO_SESSION_READONLY"): return
    await close_page(main)
    if not sale_check(main.call("detach_o7c_isolated_journal") and main.call("bind_o8b_isolated_journal",j,30,[1]),"EXPLICIT_BIND"): return
    entry.pressed.emit();await process_frame;page=page_of(main)
    if not sale_check(tap(page,"UIFabaoTabs/idPage4") and page.get("_research_page")==4 and is_instance_valid(cell_of(page,102)) and is_instance_valid(cell_of(page,103)) and not is_instance_valid(cell_of(page,101)) and not is_instance_valid(cell_of(page,104)) and not is_instance_valid(cell_of(page,105)),"SALE_ENTRY"): return
    if not sale_check(sale_submit(page) and pending(main).is_empty() and stable(j,r,1),"EMPTY_SELECTION"): return
    var gate: RefCounted=main.get("_o8b_gate")
    var denied: bool=true
    for ids in [[],[101],[104],[102,105],[999999],[102,102],[102,999999],["102"],[true],[102.5]]:
        var bad_request: Dictionary=gate.call("begin","o8d:bad:"+str(Crypto.new().generate_random_bytes(6).hex_encode()),1065,122,sale_packet(ids),1,str(r["token"]))
        denied=denied and not bad_request.get("ok",true) and not gate.call("has_pending")
    if not sale_check(denied and stable(j,r,1) and not main.call("_o8d_begin_from_sale",page,false).get("ok",true),"INVALID_REQUESTS"): return
    var picked: bool=sale_select(page,102) and sale_select(page,106)
    if not sale_check(picked and sale_footer(page).get_node("idSellSelectedNum").text=="2" and sale_footer(page).get_node("idSellMoney").text=="80" and page.get("_sale_selected")==[102,106],"BATCH_QUOTE"): return
    var clicked: bool=sale_submit(page)
    var t: Dictionary=pending(main)
    sale_witness(main,page,j,"BATCH_PENDING")
    if not sale_check(clicked and packet_is(t,1065,sale_packet([102,106]),1) and stable(j,r,1) and is_instance_valid(cell_of(page,102)),"BATCH_PENDING"): return
    if not sale_check(sale_submit(page) and pending(main)==t and main.get("_o8b_last").get("reason")=="REQUEST_IN_FLIGHT" and stable(j,r,1),"DUPLICATE_CLICK"): return
    var bad: Dictionary=main.call("o8b_accept_isolated_response","wrong-ticket",1065,122,1)
    if not sale_check(not bad.get("ok",true) and bad.get("reason")=="RESPONSE_SESSION_MISMATCH" and pending(main)==t and stable(j,r,1),"MISMATCH_NO_WRITE"): return
    bad=sale_answer(main,t,2)
    if not sale_check(not bad.get("ok",true) and bad.get("reason")=="SOURCE_OPERATION_FAILED" and pending(main).is_empty() and stable(j,r,1),"NG_NO_WRITE"): return
    clicked=sale_submit(page);t=pending(main);bad=sale_answer(main,t,1,{"money":999999,"m_fabao_inst_ids":[103]})
    if not sale_check(clicked and not bad.get("ok",true) and bad.get("reason")=="SALE_RESPONSE_HAS_BODY" and pending(main).is_empty() and stable(j,r,1),"FORGED_ACK_NO_WRITE"): return
    clicked=sale_submit(page);t=pending(main)
    if not sale_check(clicked and packet_is(t,1065,sale_packet([102,106]),1) and stable(j,r,1),"RETRY_BATCH"): return
    var prior: Dictionary=r
    r=sale_answer(main,t);await process_frame;await process_frame
    sale_witness(main,page,j,"BATCH_ACK")
    if not sale_check(r.get("ok",false) and r.get("generation")==2 and publications.size()==2 and page_of(main)==page and page.get_meta("o7c_generation",0)==2 and page.get("_research_page")==4 and row_of(page,102).is_empty() and row_of(page,106).is_empty() and cell_of(page,102)==null and cell_of(page,106)==null and page.get("_enhance_fixture_money")==12425 and page.get("_sale_selected").is_empty() and pending(main).is_empty(),"BATCH_ACK_REFRESH"): return
    if not sale_check(sale_durable(r,prior,[102,106],12425) and j.call("load_latest")==r,"BATCH_DURABLE"): return
    if not sale_check(not sale_answer(main,t).get("ok",true) and stable(j,r,2),"DUPLICATE_ACK"): return
    if not await shot("SaleIntent_after_batch"): sale_check(false,"SHOT_BATCH");return
    clicked=sale_select(page,103) and sale_submit(page)
    var modal: Control=sale_modal(page)
    if not sale_check(clicked and is_instance_valid(modal) and modal.name=="SaleConfirm_A11N1" and page.get("_sale_intent").get("money")==110 and pending(main).is_empty() and stable(j,r,2),"HIGH_QUALITY_MODAL"): return
    if not await shot("SaleIntent_confirm"): sale_check(false,"SHOT_CONFIRM");return
    if not sale_check(tap(modal,"idLayer/idCloseBtn") and pending(main).is_empty() and stable(j,r,2) and is_instance_valid(cell_of(page,103)),"HIGH_QUALITY_CANCEL"): return
    await process_frame
    clicked=sale_submit(page);modal=sale_modal(page)
    var confirmed: bool=tap(modal,"idLayer/idOk");t=pending(main)
    if not sale_check(clicked and confirmed and packet_is(t,1065,sale_packet([103]),2) and stable(j,r,2),"HIGH_QUALITY_CONFIRM"): return
    prior=r;r=sale_answer(main,t);await process_frame;await process_frame
    sale_witness(main,page,j,"HIGH_ACK")
    if not sale_check(r.get("ok",false) and r.get("generation")==3 and publications.size()==3 and page_of(main)==page and page.get_meta("o7c_generation",0)==3 and page.get("_research_page")==4 and row_of(page,103).is_empty() and cell_of(page,103)==null and page.get("_enhance_fixture_money")==12535 and sale_durable(r,prior,[103],12535),"HIGH_QUALITY_ACK_REFRESH"): return
    if not await shot("SaleIntent_after_high"): sale_check(false,"SHOT_HIGH");return
    if not sale_check(tap(page,"UIFabaoTabs/idPage1") and not row_of(page,101).is_empty() and not row_of(page,104).is_empty() and not row_of(page,105).is_empty() and not row_of(page,107).is_empty() and row_of(page,102).is_empty() and row_of(page,103).is_empty() and stable(j,r,3),"OWNED_UNCHANGED"): return
    var reopen: RefCounted=WriterScript.new()
    var same: bool=reopen.call("attach",path) and reopen.call("load_latest")==r
    var fresh_gate: RefCounted=load("res://scripts/original_brain/original_equipment_request_gate_stage88.gd").new()
    var reopened: bool=fresh_gate.call("open_session",reopen)
    var duplicate: Dictionary=fresh_gate.call("begin",str(t["tx_id"]),1065,122,sale_packet([107]),3,str(r["token"]))
    if not sale_check(same and reopened and not duplicate.get("ok",true) and duplicate.get("reason")=="REQUEST_ID_ALREADY_COMMITTED" and not fresh_gate.call("has_pending") and fresh_gate.call("close_session") and stable(j,r,3),"DURABLE_REOPEN"): return
    clicked=tap(page,"UIFabaoTabs/idPage4") and sale_select(page,107) and sale_submit(page);t=pending(main)
    var had: bool=clicked and packet_is(t,1065,sale_packet([107]),3)
    var refused: bool=not main.call("detach_o7c_isolated_journal")
    await close_page(main)
    bad=sale_answer(main,t)
    if not sale_check(had and refused and not is_instance_valid(page) and pending(main).is_empty() and not bad.get("ok",true) and stable(j,r,3),"CLOSE_CANCEL_PENDING"): return
    if not sale_check(main.call("detach_o7c_isolated_journal") and main.get("_o8b_gate")==null and main.get("_o7c_session")==null and not j.is_connected("committed",Callable(main,"_o7d_on_commit")) and not r.get("gameplay_authorized",true) and r.get("master_blocked")==14,"DETACH"): return
    main.queue_free();await process_frame;await process_frame
    reopen=null;gate=null
    for f in DirAccess.get_files_at(path): DirAccess.remove_absolute(path.path_join(f))
    if not sale_check(DirAccess.remove_absolute(path)==OK,"CLEANUP"): return
    print("A11O8D_SALE_SMOKE_PASS checks=%d master_blocked=14"%sale_checks);quit(0)
