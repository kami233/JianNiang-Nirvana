extends "res://scripts/original_brain/a11o8eb_make_recipe_expansion_smoke.gd"
var f_checks: int=0
const F_CREATE="UIFabaoCreateBody/idSummary/idMaterialBlock/idFabaoCreate"
const F_UPGRADE="UIFabaoUpgradeBody/idMaterialBlock/idFabaoCreate"
const F_MATERIAL="UIFabaoUpgradeBody/idMaterialBlock/idMaterials/idItem1/idMaterialTap"
func _initialize() -> void:
    create_timer(120.0).timeout.connect(func(): push_error("A11O8F_CHECK_FAIL WATCHDOG");quit(2))
    call_deferred("_run")
func fcheck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A11O8F_CHECK_FAIL "+tag);quit(2);return false
    f_checks+=1;print("A11O8F_CHECK_PASS "+tag);return true
func f_child(page: Control,key: String) -> Control:
    return page.get(key) as Control if is_instance_valid(page) else null
func f_research(page: Control) -> bool:
    if not tap(page,"UIFabaoTabs/idPage2"): return false
    var cell: Control=page.find_child("ResearchConfig_221111001",true,false) as Control
    return tap(cell,"idSprite")
func f_pick(child: Control,iid: int) -> bool:
    if not tap(child,F_MATERIAL): return false
    var selector: Control=f_child(child,"_m3_selector")
    return tap(selector,"UIFabaoList/idView/idChildView/MaterialInstance_"+str(iid)+"/idSelectMaterial")
func f_ack(main: Node,t: Dictionary,code: int,body: Variant=null) -> Dictionary:
    return main.call("o8b_accept_isolated_response",str(t.get("ticket","")),1059,122,code,body)
func f_witness(main: Node,page: Control,j: RefCounted,label: String) -> void:
    var rec: Dictionary=j.call("load_latest")
    print("A11O8F_WITNESS "+JSON.stringify({"step":label,"pending":pending(main),"last":main.get("_o8b_last"),"generation":rec.get("generation"),"page_generation":page.get_meta("o7c_generation",0) if is_instance_valid(page) else -1,"money":rec.get("projection",{}).get("m_money"),"publications":publications.size()}))
func f_receipt(main: Node,page: Control,j: RefCounted,r: Dictionary,gen: int,balance: int) -> bool:
    return r.get("ok",false) and r.get("generation")==gen and stable(j,r,gen) and int(r["projection"]["m_money"])==balance and page_of(main)==page and page.get_meta("o7c_generation",0)==gen and pending(main).is_empty()
func _run() -> void:
    var temp: String=OS.get_environment("TEMP")
    if temp.is_empty(): temp=OS.get_environment("TMPDIR")
    if temp.is_empty(): temp="/tmp"
    var path: String=temp.replace("\\","/").path_join("JN_A11O7B_O8F_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()])
    var j: RefCounted=WriterScript.new()
    if not fcheck(DirAccess.make_dir_absolute(path)==OK and put(path.path_join("ISOLATED_ONLY.txt"),"A11O7B_TEST_ONLY") and j.call("attach",path),"ROOT"): return
    j.connect("committed",Callable(self,"_on_publish"))
    var genesis: Dictionary=fixture()
    var cap_ok: bool=fixture_cap_witness(genesis)
    var s: Dictionary=genesis["snapshot"]
    s["m_money"]=35000
    s["m_card_set"]["m_cards"][0]["m_level"]=50
    s["m_card_set"]["m_cards"][0]["m_slots"][0]["m_fabao"]=gear(101,221111001,20)
    s["m_fabao_set"]["m_fabaos"][0]=gear(102,221111001,20)
    s["m_fabao_set"]["m_fabaos"][1]=eb_gear(103,231111001,40)
    s["m_fabao_set"]["m_fabaos"].append(eb_gear(106,231111001,40))
    s["m_other_item_set"]["m_items"].append({"m_item_id":421111001,"m_quantity":1})
    for material in [421000001,421000002,421000003,421000004]: s["m_other_item_set"]["m_items"].append({"m_item_id":material,"m_quantity":6})
    var r: Dictionary=j.call("commit",genesis,0,"")
    if not fcheck(cap_ok and r.get("ok",false) and r.get("generation")==1 and int(r["projection"]["equipment_count"])==6 and publications.size()==1,"GENESIS"): return
    var main: Node=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame
    var entry: BaseButton=main.get("quick_buttons").get("idZhuangBei") as BaseButton
    var form_entry: BaseButton=main.get("button_nodes").get("idZhenXing") as BaseButton
    if not fcheck(is_instance_valid(entry) and is_instance_valid(form_entry) and main.call("bind_o7d_isolated_journal",j,50,[1]),"READONLY_BIND"): return
    entry.pressed.emit();await process_frame
    var page: Control=page_of(main)
    if not fcheck(is_instance_valid(page) and f_research(page),"READONLY_RESEARCH_ENTRY"): return
    var child: Control=f_child(page,"_research_detail")
    var button: BaseButton=child.get_node_or_null(F_CREATE) as BaseButton if is_instance_valid(child) else null
    if not fcheck(is_instance_valid(button) and button.disabled and pending(main).is_empty() and stable(j,r,1),"NO_SESSION_CREATE_DISABLED"): return
    await close_page(main)
    if not fcheck(main.call("detach_o7c_isolated_journal") and main.call("bind_o8b_isolated_journal",j,50,[1]),"EXPLICIT_BIND"): return
    entry.pressed.emit();await process_frame;page=page_of(main)
    if not fcheck(is_instance_valid(page) and f_research(page),"FORMAL_RESEARCH_ENTRY"): return
    child=f_child(page,"_research_detail")
    if not fcheck(is_instance_valid(child) and child.get("_o8f_enabled") and not main.call("_o8f_begin_from_make",page,child).get("ok",true) and pending(main).is_empty(),"NO_UNSIGNALED_INTENT"): return
    if not await shot("MakeIntent_research"): fcheck(false,"SHOT_RESEARCH");return
    var clicked: bool=tap(child,F_CREATE)
    var t: Dictionary=pending(main)
    var cp: Dictionary=make_packet(1221111001,[])
    f_witness(main,page,j,"CREATE_PENDING")
    if not fcheck(clicked and packet_is(t,1059,cp,1) and stable(j,r,1),"CREATE_PENDING_NO_WRITE"): return
    if not fcheck(tap(child,F_CREATE) and pending(main)==t and main.get("_o8b_last").get("reason")=="REQUEST_IN_FLIGHT" and stable(j,r,1),"DUPLICATE_CLICK"): return
    var ng: Dictionary=f_ack(main,t,2)
    if not fcheck(not ng.get("ok",true) and pending(main).is_empty() and stable(j,r,1) and f_child(page,"_research_detail")==child,"CREATE_NG_NO_WRITE"): return
    clicked=tap(child,F_CREATE);t=pending(main)
    if not fcheck(clicked and packet_is(t,1059,cp,1),"CREATE_RETRY"): return
    r=f_ack(main,t,9002006,make_gain(221111001,201));await process_frame;await process_frame
    f_witness(main,page,j,"CREATE_ACK")
    if not fcheck(f_receipt(main,page,j,r,2,30000) and not is_instance_valid(child) and page.get("_research_page")==2 and make_created(r,201,221111001,1,"BAG") and make_stock(r,421111001)==0,"CREATE_ACK_REFRESH"): return
    var consumed: bool=true
    for material in [421000001,421000002,421000003,421000004]: consumed=consumed and make_stock(r,material)==1
    if not fcheck(consumed and int(make_row(r,201)["fabao"]["m_level"])==1 and not f_ack(main,t,9002006,make_gain(221111001,201)).get("ok",true) and stable(j,r,2),"CREATE_DURABLE_AND_DUPLICATE"): return
    if not fcheck(tap(page,"UIFabaoTabs/idPage1") and tap(cell_of(page,101),"idFuMo"),"EQUIPPED_UPGRADE_ENTRY"): return
    child=f_child(page,"_upgrade_detail")
    if not fcheck(is_instance_valid(child) and f_pick(child,102) and child.get("_m3_selected")==[102],"SELECT_BAG_MATERIAL"): return
    if not await shot("MakeIntent_upgrade"): fcheck(false,"SHOT_UPGRADE");return
    clicked=tap(child,F_UPGRADE);t=pending(main)
    var ep: Dictionary=make_packet(1221111101,[102,101],0,1)
    f_witness(main,page,j,"EQUIPPED_UPGRADE_PENDING")
    if not fcheck(clicked and packet_is(t,1059,ep,2) and stable(j,r,2),"EQUIPPED_UPGRADE_PENDING"): return
    var bad: Dictionary=f_ack(main,t,9002021,make_long(make_gain(221111101,202,4),2,1))
    if not fcheck(not bad.get("ok",true) and pending(main).is_empty() and stable(j,r,2) and f_child(page,"_upgrade_detail")==child,"UPGRADE_WRONG_SLOT_REJECTED"): return
    clicked=tap(child,F_UPGRADE);t=pending(main)
    if not fcheck(clicked and packet_is(t,1059,ep,2),"UPGRADE_RETRY"): return
    r=f_ack(main,t,9002021,make_long(make_gain(221111101,202,4),0,1,[eb_return(7011,1)]));await process_frame;await process_frame
    f_witness(main,page,j,"EQUIPPED_UPGRADE_ACK")
    var upgraded: Dictionary=make_row(r,202)
    if not fcheck(f_receipt(main,page,j,r,3,25000) and not is_instance_valid(child) and make_row(r,101).is_empty() and make_row(r,102).is_empty() and make_created(r,202,221111101,4,"EQUIPPED",1,0) and cell_of(page,202)!=null and make_stock(r,7011)==3,"EQUIPPED_UPGRADE_ACK_REFRESH"): return
    await close_page(main);form_entry.pressed.emit();await process_frame
    var form: Control=page_of(main)
    if not fcheck(is_instance_valid(form) and form.get_meta("o7c_generation",0)==3 and iid_at(form,0)==202 and form.call("_gesture_cell",0).get_node("idLevel").text=="4","FORM_REENTRY_NEW_INSTANCE"): return
    await close_page(main);entry.pressed.emit();await process_frame;page=page_of(main)
    if not fcheck(tap(cell_of(page,103),"idFuMo"),"BLUE_BAG_UPGRADE_ENTRY"): return
    child=f_child(page,"_upgrade_detail")
    if not fcheck(is_instance_valid(child) and f_pick(child,106) and child.get("_m3_selected")==[106],"BLUE_SELECT_MATERIAL"): return
    clicked=tap(child,F_UPGRADE);t=pending(main)
    var bp: Dictionary=make_packet(1231111101,[106,103])
    if not fcheck(clicked and packet_is(t,1059,bp,3) and stable(j,r,3),"BLUE_BAG_PENDING"): return
    r=f_ack(main,t,9002006,make_gain(231111101,203,40));await process_frame;await process_frame
    f_witness(main,page,j,"BLUE_BAG_ACK")
    if not fcheck(f_receipt(main,page,j,r,4,15000) and not is_instance_valid(child) and eb_created(r,203,231111101,40,"BAG") and cell_of(page,203)!=null and make_row(r,103).is_empty() and make_row(r,106).is_empty() and make_row(r,202)==upgraded,"BLUE_BAG_ACK_REFRESH"): return
    # No new pending request allowed when the recipe's blueprint was consumed.
    var returned_to_research: bool=tap(page,"UIFabaoTabs/idPage2")
    var depleted: Control=page.find_child("ResearchConfig_221111001",true,false) as Control
    var depleted_button: BaseButton=depleted.get_node_or_null("idSprite") as BaseButton if is_instance_valid(depleted) else null
    if not fcheck(returned_to_research and is_instance_valid(depleted_button) and depleted_button.disabled and not tap(depleted,"idSprite") and pending(main).is_empty() and stable(j,r,4),"DEPLETED_BLUEPRINT_NO_WRITE"): return
    await close_page(main)
    if not fcheck(not is_instance_valid(page) and main.call("detach_o7c_isolated_journal") and not j.is_connected("committed",Callable(main,"_o7d_on_commit")) and pending(main).is_empty() and not r.get("gameplay_authorized",true) and r.get("master_blocked")==14,"DETACH_AND_BOUNDARY"): return
    main.queue_free();await process_frame;await process_frame;j=null
    for f in DirAccess.get_files_at(path): DirAccess.remove_absolute(path.path_join(f))
    if not fcheck(DirAccess.remove_absolute(path)==OK,"CLEANUP"): return
    print("A11O8F_UI_SMOKE_PASS checks=%d master_blocked=14"%f_checks);quit(0)
