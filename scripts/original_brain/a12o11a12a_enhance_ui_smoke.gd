extends SceneTree
const A12AStore=preload("res://scripts/original_brain/original_a12_enhance_store_stage91a12.gd")
var main: Node
var checks: int=0
var finished: bool=false
func finish(code: int) -> void:
    if finished: return
    finished=true
    if is_instance_valid(main):
        main.call("_close_native_page")
        if main.get("_a5_ui_account")!=null: main.call("detach_a5_test_ui")
        main.queue_free()
    quit(code)
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("A12O11A12A_CHECK_FAIL "+tag);finish(2);return false
    checks+=1;print("A12O11A12A_CHECK_PASS "+tag);return true
func _initialize() -> void:
    create_timer(180.0,true,false,true).timeout.connect(func():
        if not finished: finish(3))
    call_deferred("_run")
func same(a: Variant,b: Variant) -> bool: return A12AStore.new().call("_same",a,b)
func owner() -> RefCounted: return main.get("_a5_ui_account") as RefCounted
func view() -> Dictionary: return owner().call("account_view")
func page() -> Control: return main.get("native_page_layer") as Control
func list_page() -> Control: return page().get("_wearing_page") as Control
func detail() -> Control: return list_page().get("_route_child") as Control
func tap(n: Node,id: String) -> bool:
    if not is_instance_valid(n): return false
    var b: BaseButton=n.find_child(id,true,false) as BaseButton
    if b==null or b.disabled or not b.is_visible_in_tree(): return false
    b.pressed.emit();return true
func text_at(n: Node,path: String) -> String:
    var l: Label=n.get_node_or_null("UIFabaoEnhanceBody/idContent/"+path) as Label
    return l.text if l!=null else ""
func detail_ok(lv: int,power: int,cost: int) -> bool:
    var d: Control=detail()
    return is_instance_valid(d) and d.get("missing").is_empty() and text_at(d,"idHeadImage/idLevel")==str(lv) and text_at(d,"idPower/idOldValue")==str(power) and text_at(d,"idMoney/idNeedMoney")==str(cost)
func gear(v: Dictionary) -> Dictionary: return A12AStore.new().call("_a10b_location",v["state"],702).get("gear",{})
func witness() -> void:
    var v: Dictionary=view();var attrs: Dictionary={};var gear_views: Dictionary={}
    for i in [901,902,903,904,905]: attrs[str(i)]=owner().call("attributes",i)
    for i in [701,702,703,704,705,706]: gear_views[str(i)]=owner().call("runtime_gear",i)
    print("A12O11A12A_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"master_raw":v["master"]["raw"],"attrs":attrs,"gear":gear_views,"master_blocked":v["master_blocked"],"real_player_bound":v["real_player_bound"]}))
func capture(stem: String) -> bool:
    var dest: String=OS.get_environment("JN_O11A12A_CAPTURE")
    if dest.is_empty(): return true
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(dest.path_join(stem+".png"))==OK
func open_detail() -> bool:
    return tap(list_page(),"idLianGong") and is_instance_valid(detail())
func _run() -> void:
    var mode: String=OS.get_environment("JN_O11A12A_MODE")
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    main=load("res://Main.tscn").instantiate();root.add_child(main)
    await process_frame
    await process_frame
    if not check(main.call("bind_a5_test_ui",path,{}),"OWNER"): return
    var v: Dictionary=view();var gen: int=52 if mode=="COMMIT" else 55
    if not check(int(v["generation"])==gen and v["master_blocked"]==14 and not v["real_player_bound"],"HEAD"): return
    witness()
    var entry: BaseButton=main.get("button_nodes").get("idZhenXing") as BaseButton
    if not check(entry!=null and not entry.disabled,"ENTRY"): return
    entry.pressed.emit();await process_frame
    if not check(is_instance_valid(page()) and tap(page().find_child("FormCell_1",true,false),"idSprite") and int(page().call("report")["selected"])==901,"NATIVE_CARD"): return
    if not check(tap(page().find_child("idItem1",true,false),"idWearingTap") and is_instance_valid(list_page()),"NATIVE_WEARING"): return
    if not check(open_detail(),"NATIVE_ENHANCE"): return
    if not check(detail_ok(8,448,102) if mode=="COMMIT" else detail_ok(14,484,507),"INITIAL_LABELS"): return
    if not check(same(v,view()),"ENTRY_NO_WRITE"): return
    if not check(await capture("V"+str(gen)+"_Enhance"),"CAPTURE_INITIAL"): return
    if mode=="COMMIT":
        var d: Control=detail()
        if not check(tap(d,"idEnhance"),"MANUAL_BUTTON"): return
        var t: Dictionary=d.call("pending_test")
        var first_ticket: String=str(t.get("ticket",""))
        if not check(t.get("packet")=={"m_from_card":true,"m_card_inst_id":901,"m_fabao_inst_id":702,"m_IsAuto":false} and t.get("code")==1058 and t.get("dest")==122 and same(v,view()),"PENDING_WIRE"): return
        d.call("_request",true)
        if not check(same(t,d.call("pending_test")) and same(v,view()),"DUP_CLICK"): return
        if not check(not d.call("accept_test","wrong",1058,122,9002005,{"m_cost_money":102,"m_level_add":[1]}) and same(v,view()),"WRONG_TICKET"): return
        if not check(not d.call("accept_test",t["ticket"],1058,122,2,{}) and d.call("pending_test").is_empty() and same(v,view()),"FAILURE_NO_WRITE"): return
        if not check(tap(d,"idEnhance"),"RETRY_BUTTON"): return
        t=d.call("pending_test")
        if not check(t["ticket"]!=first_ticket and not d.call("accept_test",first_ticket,1058,122,9002005,{"m_cost_money":102,"m_level_add":[1]}) and same(v,view()),"RETIRED_TICKET"): return
        if not check(not d.call("accept_test",t["ticket"],1058,122,9002005,{"m_cost_money":102,"m_level_add":[0]}) and same(v,view()),"INVALID_ACK"): return
        if not check(d.call("accept_test",t["ticket"],1058,122,9002005,{"m_cost_money":102,"m_level_add":[1]}),"ACK_53"): return
        var a: Dictionary=view()
        if not check(int(a["generation"])==53 and int(gear(a)["m_level"])==9 and int(a["state"]["resources"]["m_money"])==12116 and d.get("playing") and detail_ok(8,448,102),"ATOMIC_BEFORE_PLAY"): return
        witness()
        if not check(not d.call("accept_test",t["ticket"],1058,122,9002005,{"m_cost_money":102,"m_level_add":[1]}) and same(a,view()),"DUP_ACK"): return
        await create_timer(1.25).timeout
        if not check(not d.get("playing") and d.get("displayed_steps")==[9] and detail_ok(9,454,139) and same(a,view()),"MANUAL_PLAYBACK"): return
        if not check(await capture("V53_Manual"),"CAPTURE_MANUAL"): return
        if not check(tap(d,"idAutoEnhance"),"AUTO_BUTTON"): return
        t=d.call("pending_test")
        if not check(t.get("packet",{}).get("m_IsAuto")==true and same(a,view()),"AUTO_PENDING"): return
        if not check(d.call("accept_test",t["ticket"],1058,122,9002005,{"m_cost_money":325,"m_level_add":[1,2]}),"ACK_54"): return
        a=view()
        if not check(int(a["generation"])==54 and int(gear(a)["m_level"])==12 and int(a["state"]["resources"]["m_money"])==11791,"AUTO_ATOMIC"): return
        witness()
        await create_timer(1.25).timeout
        if not check(d.get("playing") and d.get("displayed_steps")==[10] and detail_ok(10,460,186) and same(a,view()),"AUTO_INTERMEDIATE"): return
        await create_timer(1.2).timeout
        if not check(not d.get("playing") and d.get("displayed_steps")==[10,12] and detail_ok(12,472,317) and same(a,view()),"AUTO_PLAYBACK"): return
        if not check(await capture("V54_Auto"),"CAPTURE_AUTO"): return
        if not check(tap(d,"idEnhance"),"EARLY_CLOSE_REQUEST"): return
        t=d.call("pending_test")
        if not check(d.call("accept_test",t["ticket"],1058,122,9002005,{"m_cost_money":317,"m_level_add":[2]}),"ACK_55"): return
        a=view()
        if not check(int(a["generation"])==55 and int(gear(a)["m_level"])==14 and int(a["state"]["resources"]["m_money"])==11474 and d.get("playing"),"EARLY_CLOSE_COMMIT"): return
        witness()
        if not check(tap(d,"idWinClose"),"CLOSE_DURING_PLAYBACK"): return
        await process_frame
        if not check(is_instance_valid(list_page()) and not is_instance_valid(d) and same(a,view()),"LIST_REFRESH"): return
        if not check(open_detail() and detail_ok(14,484,507),"FINAL_DETAIL_REFRESH"): return
        if not check(await capture("V55_Refresh"),"CAPTURE_REFRESH"): return
    else:
        if not check(int(gear(v)["m_level"])==14 and int(v["state"]["resources"]["m_money"])==11474,"REOPEN_LEDGER"): return
    if not check(tap(detail(),"idWinClose"),"DETAIL_CLOSE"): return
    if not check(tap(list_page(),"idWinClose"),"LIST_CLOSE"): return
    if not check(int(page().call("report")["selected"])==901,"FORMMAIN_RETURN"): return
    if not check(owner().call("attributes",901).get("att")==758 and owner().call("attributes",901).get("hp")==1538 and owner().call("attributes",901).get("def")==404,"ATTRS_RETAINED"): return
    main.call("_close_native_page");await process_frame
    if not check(main.call("detach_a5_test_ui"),"OWNER_RELEASE"): return
    print("A12O11A12A_SMOKE_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
