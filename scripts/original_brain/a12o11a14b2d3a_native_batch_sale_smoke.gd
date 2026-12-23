extends SceneTree
# Main.tscn, native controls, the same A11B/A13B account. No alternate game project.
var main: Node
var checks: int=0
var finished: bool=false
var mode: String=""
var capture_root: String=""
func _initialize() -> void:
    create_timer(120.0,true,false,true).timeout.connect(func():
        if not finished: finish(3))
    call_deferred("_run")
func finish(code: int) -> void:
    if finished: return
    finished=true
    if is_instance_valid(main):
        main.call("_close_native_page")
        if main.get("_a5_ui_account")!=null:
            if not main.call("detach_a5_test_ui"): code=2
        main.queue_free()
    quit(code)
func check(ok: bool,tag: String,detail: Variant=null) -> bool:
    if not ok:
        push_error("A14B2D3A_CHECK_FAIL "+tag+" "+JSON.stringify(detail));finish(2);return false
    checks+=1;print("A14B2D3A_CHECK_PASS "+tag);return true
func owner() -> RefCounted: return main.get("_a5_ui_account") as RefCounted
func view() -> Dictionary: return owner().call("account_view")
func page() -> Control: return main.get("native_page_layer") as Control
func same(a: Variant,b: Variant) -> bool: return owner().get("_store").call("_same",a,b)
func tap(n: Node,id: String) -> bool:
    if not is_instance_valid(n): return false
    var b: BaseButton=n.find_child(id,true,false) as BaseButton
    if b==null or b.disabled or not b.is_visible_in_tree(): return false
    b.pressed.emit();return true
func open_list() -> bool:
    var entry: BaseButton=main.get("quick_buttons").get("idZhuangBei") as BaseButton
    if entry==null: entry=main.get("button_nodes").get("idZhuangBei") as BaseButton
    if entry==null or entry.disabled: return false
    entry.pressed.emit()
    return is_instance_valid(page())
func witness() -> void:
    var v: Dictionary=view()
    var gear: Dictionary={}
    for iid in [703,704,706,709,711,712]: gear[str(iid)]=owner().call("runtime_gear",iid)
    print("A14B2D3A_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"gear":gear,"master_blocked":v["master_blocked"],"real_player_bound":v["real_player_bound"]}))
func capture(stem: String) -> bool:
    if capture_root.is_empty(): return true
    var t: int=Time.get_ticks_usec()
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    var ok: bool=img!=null and not img.is_empty() and img.save_png(capture_root.path_join(stem+".png"))==OK
    print("A14B2D3A_SHOT "+stem+" ms="+str(float(Time.get_ticks_usec()-t)/1000.0))
    return ok
func _run() -> void:
    mode=OS.get_environment("JN_O11A14B2D3A_MODE");capture_root=OS.get_environment("JN_O11A14B2D3A_CAPTURE")
    main=load("res://Main.tscn").instantiate();root.add_child(main)
    await process_frame;await process_frame
    if not check(owner()==null and mode in ["COMMIT","REOPEN","VISUAL"],"UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}) and owner().call("a14b2d1_enabled"),"BIND"): return
    var v: Dictionary=view()
    if not check(int(v["generation"])==(88 if mode=="REOPEN" else 87) and v["master_blocked"]==14 and not v["real_player_bound"],"HEAD"): return
    if not check(open_list() and tap(page(),"idPage4") and int(page().get("_research_page"))==4,"SALE_TAB"): return
    if not check(page().find_child("FabaoInstance_709",true,false)==null and page().find_child("FabaoInstance_712",true,false)==null and page().find_child("FabaoInstance_703",true,false)==null and page().find_child("FabaoInstance_704",true,false)==null,"OWNER_FILTER"): return
    if mode!="REOPEN":
        var footer: Control=page().get("_sale_footer") as Control
        if not check(tap(footer,"idFilter") and is_instance_valid(page().get("_sale_modal")),"SCREEN_OPEN"): return
        var screen: Control=page().get("_sale_modal") as Control
        if not check(tap(screen,"idErXing") and tap(screen,"idSanXing"),"SCREEN_COLORS"): return
        if not check(await capture("Batch_Screen"),"SCREEN_CAPTURE"): return
        if not check(tap(screen,"idQueRen") and not is_instance_valid(page().get("_sale_modal")),"SCREEN_ACCEPT"): return
        if not check(same(page().get("_sale_selected"),[706,711]) and footer.get_node("idSellSelectedNum").text=="2" and footer.get_node("idSellMoney").text=="75","BATCH_QUOTE",page().get("_sale_selected")): return
        if not check(await capture("Batch_Before"),"PRE_CAPTURE"): return
        if not check(tap(footer,"idOk") and is_instance_valid(page().get("_sale_modal")) and page().call("a14b2d1_pending").is_empty(),"HIGH_MODAL"): return
        if mode=="COMMIT":
            if not check(tap(page().get("_sale_modal"),"idCloseBtn") and page().call("a14b2d1_pending").is_empty() and same(v,view()),"CANCEL_UNCHANGED"): return
            if not check(tap(footer,"idOk") and is_instance_valid(page().get("_sale_modal")),"REOPEN_MODAL"): return
        if not check(await capture("Batch_Confirm"),"CONFIRM_CAPTURE"): return
        if not check(tap(page().get("_sale_modal"),"idOk"),"CONFIRM"): return
        var q: Dictionary=page().call("a14b2d1_pending")
        if not check(not q.is_empty() and same(q["packet"],{"m_fabao_inst_ids":[706,711]}) and int(q["generation"])==87 and q["confirmed"] and int(q["money"])==75,"NATIVE_1065",q): return
        if mode=="COMMIT":
            if not check(owner().call("sale_ui_offer",{"m_fabao_inst_ids":[706,703]},true,87,v["token"]).is_empty() and owner().call("sale_ui_offer",{"m_fabao_inst_ids":[711,712]},true,87,v["token"]).is_empty() and owner().call("sale_ui_offer",{"m_fabao_inst_ids":[706,706]},false,87,v["token"]).is_empty() and same(v,view()),"MIXED_OWNER_DUPLICATE_DENIED"): return
            if not check(not page().call("a14b2d1_accept","wrong",1065,122,1,null).get("ok",false) and not page().call("a14b2d1_accept",q["ticket"],1065,122,1,{}).get("ok",false) and same(v,view()),"BAD_ACK_DENIED"): return
        var result: Dictionary=page().call("a14b2d1_accept",q["ticket"],1065,122,1,null)
        if not check(result.get("ok",false) and result.get("published",false) and int(view()["generation"])==88,"BATCH_COMMIT",result.get("reason")): return
        if not check(page().call("a14b2d1_pending").is_empty() and page().get("_sale_selected").is_empty() and page().find_child("FabaoInstance_706",true,false)==null and page().find_child("FabaoInstance_711",true,false)==null,"LIST_REFRESH"): return
        if mode=="COMMIT":
            if not check(not page().call("a14b2d1_accept",q["ticket"],1065,122,1,null).get("ok",false) and int(view()["generation"])==88,"REPLAY_DENIED"): return
        if not check(await capture("Batch_After"),"POST_CAPTURE"): return
    var head: Dictionary=view()
    if not check(int(head["generation"])==88 and int(head["state"]["resources"]["m_money"])==2682 and int(head["state"]["resources"]["m_gold"])==1,"FINAL_RESOURCES"): return
    if not check(head["state"]["bag"].size()==2 and owner().call("runtime_gear",706).is_empty() and owner().call("runtime_gear",711).is_empty() and not owner().call("runtime_gear",703).is_empty() and not owner().call("runtime_gear",704).is_empty(),"FINAL_BAG"): return
    if not check(int(owner().call("runtime_gear",709)["location"]["slot"])==2 and int(owner().call("runtime_gear",712)["location"]["slot"])==0,"EQUIPPED_UNCHANGED"): return
    witness()
    print("A14B2D3A_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
