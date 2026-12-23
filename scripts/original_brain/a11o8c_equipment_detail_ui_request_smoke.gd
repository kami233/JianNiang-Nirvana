extends "res://scripts/original_brain/a11o8b_formation_ui_request_smoke.gd"
var cchecks: int=0
const ENHANCE_PATH="UIFabaoEnhanceBody/idContent/"
const MATERIAL_PATH="UIFabaoEnchantBody/idMaterials/"
const PROP_PATH="UIFabaoEnchantBody/idProps/"
func _initialize() -> void:
    create_timer(120.0).timeout.connect(func(): push_error("A11O8C_CHECK_FAIL WATCHDOG"); quit(2))
    call_deferred("_run")
func ccheck(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A11O8C_CHECK_FAIL "+tag); quit(2); return false
    cchecks+=1; print("A11O8C_CHECK_PASS "+tag); return true
func cv(page: Control,key: String) -> Control:
    return page.get(key) as Control if is_instance_valid(page) else null
func respond(main: Node,t: Dictionary,code: int,body: Variant=null) -> Dictionary:
    return main.call("o8b_accept_isolated_response",str(t.get("ticket","")),int(t.get("request_code",0)),122,code,body)
func is_gear(page: Control,iid: int,lv: int,dev: int,exp: int) -> bool:
    var fb: Dictionary=row_of(page,iid).get("fabao",{})
    return int(fb.get("m_level",-1))==lv and int(fb.get("m_enchant_level",-1))==dev and int(fb.get("m_enchant_exp",-1))==exp
func exact_c_number(v: Variant,n: int) -> bool:
    return (typeof(v)==TYPE_INT or typeof(v)==TYPE_FLOAT) and is_finite(float(v)) and float(v)==float(n)
func witness(main: Node,page: Control,j: RefCounted,label: String) -> void:
    var read: Dictionary=j.call("load_latest")
    print("A11O8C_WITNESS "+JSON.stringify({"step":label,"pending":pending(main).get("packet",{}),"last":main.get("_o8b_last"),"generation":read.get("generation"),"page_generation":page.get_meta("o7c_generation",0) if is_instance_valid(page) else -1,"publications":publications.size(),"money":page.get("_develop_money") if is_instance_valid(page) else -1,"gold":page.get("_develop_gold") if is_instance_valid(page) else -1,"gear":row_of(page,102).get("fabao",{}) if is_instance_valid(page) else {}}))
func _run() -> void:
    var temp: String=OS.get_environment("TEMP")
    if temp.is_empty(): temp=OS.get_environment("TMPDIR")
    if temp.is_empty(): temp="/tmp"
    var path: String=temp.replace("\\","/").path_join("JN_A11O7B_O8C_%d_%d"%[OS.get_process_id(),Time.get_ticks_usec()])
    var j: RefCounted=WriterScript.new()
    if not ccheck(DirAccess.make_dir_absolute(path)==OK and put(path.path_join("ISOLATED_ONLY.txt"),"A11O7B_TEST_ONLY") and j.call("attach",path),"ROOT"): return
    j.connect("committed",Callable(self,"_on_publish"))
    var genesis: Dictionary=fixture()
    # Only this detached fixture has an orange third property, verified in EnchantProps.lua (105).
    genesis["snapshot"]["m_fabao_set"]["m_fabaos"][0]["m_enchant_prop_id3"]=105
    var r: Dictionary=j.call("commit",genesis,0,"")
    if not ccheck(fixture_cap_witness(genesis) and r.get("ok",false) and r.get("generation")==1 and publications.size()==1,"GENESIS"): return
    var main: Node=load("res://Main.tscn").instantiate(); root.add_child(main); await process_frame
    var entry: BaseButton=main.get("quick_buttons").get("idZhuangBei") as BaseButton
    if not ccheck(entry!=null and main.call("bind_o7d_isolated_journal",j,30,[1]),"READONLY_BIND"): return
    entry.pressed.emit(); await process_frame
    var page: Control=page_of(main)
    if not ccheck(is_instance_valid(page) and tap(cell_of(page,102),"idLianGong"),"READONLY_ENTRY"): return
    var child: Control=cv(page,"_enhance_detail")
    if not ccheck(tap(child,ENHANCE_PATH+"idEnhance") and pending(main).is_empty() and stable(j,r,1),"NO_SESSION_NO_WRITE"): return
    if not tap(child,"idWinClose"): ccheck(false,"READONLY_CHILD_CLOSE"); return
    await close_page(main)
    if not ccheck(main.call("detach_o7c_isolated_journal") and main.call("bind_o8b_isolated_journal",j,30,[1]),"EXPLICIT_BIND"): return
    entry.pressed.emit(); await process_frame; page=page_of(main)
    if not ccheck(is_instance_valid(page) and page.get_meta("o7c_generation",0)==1 and tap(cell_of(page,102),"idLianGong"),"FORMAL_ENHANCE_ENTRY"): return
    child=cv(page,"_enhance_detail")
    var clicked: bool=tap(child,ENHANCE_PATH+"idEnhance")
    var t: Dictionary=pending(main)
    var manual: Dictionary=enhance()["packet"].duplicate(true);manual["m_IsAuto"]=false
    witness(main,page,j,"MANUAL")
    if not ccheck(clicked and packet_is(t,1058,manual,1) and stable(j,r,1),"MANUAL_PENDING"): return
    if not ccheck(tap(child,ENHANCE_PATH+"idAutoEnhance") and pending(main)==t and main.get("_o8b_last").get("reason")=="REQUEST_IN_FLIGHT" and stable(j,r,1),"DUPLICATE_CLICK"): return
    var bad: Dictionary=respond(main,t,2)
    if not ccheck(not bad.get("ok",true) and bad.get("reason")=="SOURCE_OPERATION_FAILED" and pending(main).is_empty() and cv(page,"_enhance_detail")==child and stable(j,r,1),"FAILURE_NO_WRITE"): return
    clicked=tap(child,ENHANCE_PATH+"idAutoEnhance");t=pending(main)
    if not ccheck(clicked and packet_is(t,1058,enhance()["packet"],1) and stable(j,r,1),"AUTO_PENDING"): return
    r=respond(main,t,9002005,enhance()["result"]);await process_frame;await process_frame
    witness(main,page,j,"ENHANCE_ACK")
    if not ccheck(r.get("ok",false) and r.get("generation")==2 and publications.size()==2 and page_of(main)==page and not is_instance_valid(child) and page.get_meta("o7c_generation",0)==2 and is_gear(page,102,6,1,30) and cell_of(page,102).get_node("idSprite/idLevel").text=="6" and page.get("_enhance_fixture_money")==12225 and pending(main).is_empty(),"ENHANCE_ACK_REFRESH"): return
    if not ccheck(not respond(main,t,9002005,enhance()["result"]).get("ok",true) and stable(j,r,2),"DUPLICATE_ACK"): return
    if not ccheck(tap(cell_of(page,102),"idLianGong") and is_instance_valid(cv(page,"_enhance_detail")) and cv(page,"_enhance_detail").get("projection").get("level")==6,"REOPEN_ENHANCE_V2"): return
    child=cv(page,"_enhance_detail")
    if not await shot("DetailIntent_enhance"): ccheck(false,"SCREENSHOT_ENHANCE");return
    if not tap(child,"idWinClose"): ccheck(false,"ENHANCE_CHILD_CLOSE");return
    await process_frame
    if not ccheck(tap(page,"UIFabaoTabs/idPage3") and tap(cell_of(page,102),"idSprite"),"FORMAL_DEVELOP_ENTRY"): return
    child=cv(page,"_develop_detail")
    if not ccheck(tap(child,MATERIAL_PATH+"idEnchant") and child.get("last_intent")=="SELECT_MATERIAL" and pending(main).is_empty() and stable(j,r,2),"EMPTY_MATERIAL_BLOCK"): return
    var picked: bool=tap(child,MATERIAL_PATH+"idItem1/idMaterialTap") and tap(child,MATERIAL_PATH+"idItem1/idMaterialTap")
    clicked=tap(child,MATERIAL_PATH+"idEnchant");t=pending(main)
    witness(main,page,j,"DEVELOP_PENDING")
    if not ccheck(picked and clicked and packet_is(t,1450,develop()["packet"],2) and stable(j,r,2) and child.get("projection").get("resource_cost")==20,"DEVELOP_PENDING"): return
    bad=respond(main,t,9003530,{"m_final_exp":11,"m_final_level":2})
    if not ccheck(not bad.get("ok",true) and pending(main).is_empty() and stable(j,r,2) and cv(page,"_develop_detail")==child,"DEVELOP_BAD_RESULT"): return
    clicked=tap(child,MATERIAL_PATH+"idEnchant");t=pending(main)
    if not ccheck(clicked and packet_is(t,1450,develop()["packet"],2),"DEVELOP_RETRY"): return
    r=respond(main,t,9003530,develop()["result"]);await process_frame;await process_frame
    witness(main,page,j,"DEVELOP_ACK")
    var ctx: Dictionary=r.get("document",{}).get("responses",[]).back().get("context",{}) if r.get("ok",false) else {}
    if not ccheck(r.get("ok",false) and r.get("generation")==3 and publications.size()==3 and page_of(main)==page and not is_instance_valid(child) and page.get("_research_page")==3 and page.get_meta("o7c_generation",0)==3 and page.get("_develop_money")==12205 and page.get("_develop_owned").get("7011")==0 and is_gear(page,102,6,2,10) and ctx.size()==2 and exact_c_number(ctx.get("m_cost"),20) and exact_c_number(ctx.get("m_old_enchant_level"),1),"DEVELOP_ACK_REFRESH"): return
    if not ccheck(tap(cell_of(page,102),"idSprite") and is_instance_valid(cv(page,"_develop_detail")),"REOPEN_DEVELOP_V3"): return
    child=cv(page,"_develop_detail")
    if not await shot("DetailIntent_develop"): ccheck(false,"SCREENSHOT_DEVELOP");return
    if not ccheck(tap(child,PROP_PATH+"idLock1") and tap(child,PROP_PATH+"idReset") and is_instance_valid(cv(child,"_reset_modal")) and pending(main).is_empty() and stable(j,r,3),"ORANGE_CONFIRM_NO_REQUEST"): return
    var modal: Control=cv(child,"_reset_modal")
    if not ccheck(tap(modal,"idLayer/idCloseBtn") and pending(main).is_empty() and stable(j,r,3),"ORANGE_CANCEL"): return
    await process_frame
    clicked=tap(child,PROP_PATH+"idReset");modal=cv(child,"_reset_modal")
    var confirmed: bool=tap(modal,"idLayer/idOk");t=pending(main)
    witness(main,page,j,"RESET_PENDING")
    if not ccheck(clicked and confirmed and packet_is(t,1451,reset()["packet"],3) and stable(j,r,3),"RESET_CONFIRM_PENDING"): return
    var invalid: Dictionary=reset()["result"].duplicate(true);invalid["m_prop_id1"]=152
    bad=respond(main,t,9003531,invalid)
    if not ccheck(not bad.get("ok",true) and pending(main).is_empty() and stable(j,r,3) and cv(page,"_develop_detail")==child,"RESET_LOCK_REJECTED"): return
    clicked=tap(child,PROP_PATH+"idReset");modal=cv(child,"_reset_modal");confirmed=tap(modal,"idLayer/idOk");t=pending(main)
    if not ccheck(clicked and confirmed and packet_is(t,1451,reset()["packet"],3),"RESET_RETRY"): return
    r=respond(main,t,9003531,reset()["result"]);await process_frame;await process_frame
    witness(main,page,j,"RESET_ACK")
    var fb: Dictionary=row_of(page,102).get("fabao",{})
    if not ccheck(r.get("ok",false) and r.get("generation")==4 and publications.size()==4 and page_of(main)==page and not is_instance_valid(child) and page.get_meta("o7c_generation",0)==4 and page.get("_develop_gold")==2 and fb.get("m_enchant_prop_id1")==151 and fb.get("m_enchant_prop_id2")==201 and fb.get("m_enchant_prop_id3")==152 and pending(main).is_empty(),"RESET_ACK_REFRESH"): return
    if not ccheck(tap(cell_of(page,102),"idSprite") and is_instance_valid(cv(page,"_develop_detail")),"REOPEN_RESET_V4"): return
    child=cv(page,"_develop_detail")
    if not await shot("DetailIntent_reset"): ccheck(false,"SCREENSHOT_RESET");return
    if not ccheck(tap(child,PROP_PATH+"idReset") and child.get("last_intent")=="GOLD_INSUFFICIENT" and pending(main).is_empty() and stable(j,r,4),"RESET_INSUFFICIENT_GOLD"): return
    if not tap(child,"idWinClose"): ccheck(false,"RESET_CHILD_CLOSE");return
    await process_frame
    if not tap(page,"UIFabaoTabs/idPage1") or not tap(cell_of(page,102),"idLianGong"): ccheck(false,"REOPEN_ENHANCE");return
    child=cv(page,"_enhance_detail");clicked=tap(child,ENHANCE_PATH+"idEnhance");t=pending(main)
    var live_refused: bool=not main.call("detach_o7c_isolated_journal")
    var had_pending: bool=clicked and packet_is(t,1058,manual,4) and stable(j,r,4)
    await close_page(main)
    bad=respond(main,t,9002005,enhance()["result"])
    if not ccheck(live_refused and had_pending and not is_instance_valid(page) and pending(main).is_empty() and not bad.get("ok",true) and stable(j,r,4),"ROOT_CLOSE_CANCELS_PENDING"): return
    if not ccheck(main.call("detach_o7c_isolated_journal") and main.get("_o8b_gate")==null and main.get("_o7c_session")==null and not j.is_connected("committed",Callable(main,"_o7d_on_commit")) and not r.get("gameplay_authorized",true) and r.get("master_blocked")==14,"DETACH"): return
    main.queue_free();await process_frame;await process_frame
    for f in DirAccess.get_files_at(path): DirAccess.remove_absolute(path.path_join(f))
    if not ccheck(DirAccess.remove_absolute(path)==OK,"CLEANUP"): return
    print("A11O8C_DETAIL_UI_INTENT_SMOKE_PASS checks=%d master_blocked=14"%cchecks);quit(0)
