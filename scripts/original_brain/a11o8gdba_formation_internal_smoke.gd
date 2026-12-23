extends "res://scripts/original_brain/a11o8f_make_ui_intent_smoke.gd"
const GDBA_ENHANCE="UIFabaoEnhanceBody/idContent/"
func _initialize() -> void:
    create_timer(180.0).timeout.connect(func(): push_error("A11O8GDBA_CHECK_FAIL WATCHDOG");quit(2))
    call_deferred("_run")
func gdba_check(ok: bool,tag: String,detail: Variant=null) -> bool:
    if not ok:
        push_error("A11O8GDBA_CHECK_FAIL "+tag+" "+JSON.stringify(detail));quit(2);return false
    print("A11O8GDBA_CHECK_PASS "+tag);return true
func gdba_open(page: Control,slot: int,button: String) -> bool:
    if not tap(page.call("_gesture_cell",slot),"idWearingTap"): return false
    var v: Control=candidate_of(page)
    return is_instance_valid(v) and tap(v,"UIFabaoList/idLayer/"+button) and is_instance_valid(v.get("_route_child"))
func gdba_child(page: Control) -> Control:
    var v: Control=candidate_of(page)
    return v.get("_route_child") as Control if is_instance_valid(v) else null
func gdba_ack(main: Node,t: Dictionary,code: int,body: Variant=null) -> Dictionary:
    return main.call("o8b_accept_isolated_response",str(t.get("ticket","")),int(t.get("request_code",0)),122,code,body)
func _run() -> void:
    var temp: String=OS.get_environment("TEMP")
    if temp.is_empty(): temp=OS.get_environment("TMPDIR")
    if temp.is_empty(): temp="/tmp"
    var path: String=temp.replace("\\","/").path_join("JN_A11O7B_O8GDBA_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()])
    var j: RefCounted=WriterScript.new()
    if not gdba_check(not DirAccess.dir_exists_absolute(path) and DirAccess.make_dir_absolute(path)==OK and put(path.path_join("ISOLATED_ONLY.txt"),"A11O7B_TEST_ONLY") and j.call("attach",path),"ROOT"): return
    j.connect("committed",Callable(self,"_on_publish"))
    var genesis: Dictionary=fixture()
    var s: Dictionary=genesis["snapshot"]
    s["m_money"]=35000
    s["m_card_set"]["m_cards"][0]["m_level"]=50
    s["m_card_set"]["m_cards"][0]["m_slots"].append({"m_slot_idx":2,"m_fabao":gear(106,221112001,20)})
    s["m_fabao_set"]["m_fabaos"][1]=gear(103,221112001,20)
    var r: Dictionary=j.call("commit",genesis,0,"")
    if not gdba_check(r.get("ok",false) and stable(j,r,1),"GENESIS",r): return
    var main: Node=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame
    var entry: BaseButton=main.get("button_nodes").get("idZhenXing") as BaseButton
    if not gdba_check(is_instance_valid(entry) and main.call("bind_o7d_isolated_journal",j,50,[1]),"READONLY_BIND"): return
    entry.pressed.emit();await process_frame
    var page: Control=page_of(main)
    if not gdba_check(is_instance_valid(page) and gdba_open(page,0,"idLianGong") and tap(gdba_child(page),GDBA_ENHANCE+"idEnhance") and pending(main).is_empty() and stable(j,r,1),"READONLY_NO_WRITE"): return
    await close_page(main)
    if not gdba_check(main.call("detach_o7c_isolated_journal") and main.call("bind_o8b_isolated_journal",j,50,[1]),"SESSION"): return
    entry.pressed.emit();await process_frame;page=page_of(main)
    if not gdba_check(gdba_open(page,0,"idLianGong"),"ENHANCE_ENTRY"): return
    var v: Control=candidate_of(page)
    var child: Control=gdba_child(page)
    if not gdba_check(not main.call("_gdba_begin_internal",page,v,child).get("ok",true) and pending(main).is_empty(),"UNSIGNALED"): return
    var ep: Dictionary=enhance()["packet"].duplicate(true);ep["m_from_card"]=true;ep["m_card_inst_id"]=1;ep["m_fabao_inst_id"]=101;ep["m_IsAuto"]=false
    var clicked: bool=tap(child,GDBA_ENHANCE+"idEnhance")
    var t: Dictionary=pending(main)
    if not gdba_check(clicked and packet_is(t,1058,ep,1) and stable(j,r,1),"ENHANCE_PENDING",{"ticket":t,"last":main.get("_o8b_last")}): return
    if not gdba_check(tap(child,GDBA_ENHANCE+"idAutoEnhance") and pending(main)==t and stable(j,r,1),"DUPLICATE_CLICK"): return
    if not gdba_check(not gdba_ack(main,t,2).get("ok",true) and pending(main).is_empty() and stable(j,r,1),"NG_NO_WRITE"): return
    ep["m_IsAuto"]=true
    clicked=tap(child,GDBA_ENHANCE+"idAutoEnhance");t=pending(main)
    if not gdba_check(clicked and packet_is(t,1058,ep,1) and tap(child,"idWinClose") and pending(main).is_empty() and not gdba_ack(main,t,9002005,enhance()["result"]).get("ok",true) and stable(j,r,1),"CHILD_CLOSE_CANCEL"): return
    if not gdba_check(tap(v,"UIFabaoList/idLayer/idLianGong"),"ENHANCE_REOPEN"): return
    child=gdba_child(page)
    if not await shot("FormationInternal_enhance"): gdba_check(false,"SHOT_ENHANCE");return
    clicked=tap(child,GDBA_ENHANCE+"idAutoEnhance");t=pending(main)
    if not gdba_check(clicked and packet_is(t,1058,ep,1),"ENHANCE_RETRY"): return
    r=gdba_ack(main,t,9002005,enhance()["result"]);await process_frame;await process_frame
    if not gdba_check(r.get("ok",false) and stable(j,r,2) and page_of(main)==page and not is_instance_valid(v) and page.get_meta("o7c_generation",0)==2 and iid_at(page,0)==101 and int(make_row(r,101)["fabao"]["m_level"])==6 and int(r["projection"]["m_money"])==34880,"ENHANCE_ACK",r): return
    if not gdba_check(not gdba_ack(main,t,9002005,enhance()["result"]).get("ok",true) and stable(j,r,2),"DUPLICATE_ACK"): return
    if not gdba_check(gdba_open(page,2,"idFuMo"),"UPGRADE_ENTRY"): return
    v=candidate_of(page);child=gdba_child(page)
    if not gdba_check(child.get("_o8f_enabled") and f_pick(child,103),"SELECT_MATERIAL"): return
    if not await shot("FormationInternal_upgrade"): gdba_check(false,"SHOT_UPGRADE");return
    var up: Dictionary=make_packet(1221112101,[103,106],2,1)
    clicked=tap(child,F_UPGRADE);t=pending(main)
    if not gdba_check(clicked and packet_is(t,1059,up,2) and stable(j,r,2),"UPGRADE_PENDING",{"ticket":t,"last":main.get("_o8b_last")}): return
    var bad: Dictionary=gdba_ack(main,t,9002021,make_long(make_gain(221112101,201,4),0,1))
    if not gdba_check(not bad.get("ok",true) and stable(j,r,2) and pending(main).is_empty(),"WRONG_SLOT_NO_WRITE"): return
    clicked=tap(child,F_UPGRADE);t=pending(main)
    if not gdba_check(clicked and packet_is(t,1059,up,2),"UPGRADE_RETRY"): return
    r=gdba_ack(main,t,9002021,make_long(make_gain(221112101,201,4),2,1));await process_frame;await process_frame
    if not gdba_check(r.get("ok",false) and stable(j,r,3) and page_of(main)==page and not is_instance_valid(v) and page.get_meta("o7c_generation",0)==3 and iid_at(page,2)==201 and iid_at(page,0)==101 and make_row(r,103).is_empty() and make_row(r,106).is_empty() and make_created(r,201,221112101,4,"EQUIPPED",1,2) and int(r["projection"]["m_money"])==29880,"UPGRADE_ACK",r): return
    if not gdba_check(not gdba_ack(main,t,9002021,make_long(make_gain(221112101,201,4),2,1)).get("ok",true) and stable(j,r,3),"UPGRADE_DUPLICATE"): return
    if not gdba_check(gdba_open(page,2,"idFuMo") and int(gdba_child(page).get("projection").get("instance_id",0))==201,"NEW_INSTANCE_REENTRY"): return
    await close_page(main)
    if not gdba_check(main.call("detach_o7c_isolated_journal") and pending(main).is_empty() and stable(j,r,3),"DETACH"): return
    main.queue_free();await process_frame;await process_frame
    var reopened: RefCounted=WriterScript.new()
    if not gdba_check(reopened.call("attach",path) and reopened.call("load_latest")==r,"REOPEN"): return
    reopened=null;j=null
    for f in DirAccess.get_files_at(path): DirAccess.remove_absolute(path.path_join(f))
    if not gdba_check(DirAccess.remove_absolute(path)==OK,"CLEANUP"): return
    print("A11O8GDBA_INTERNAL_SMOKE_PASS checks=26 master_blocked=14");quit(0)
