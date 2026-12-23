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
        push_error("A14B2D1_CHECK_FAIL "+tag+" "+JSON.stringify(detail));finish(2);return false
    checks+=1;print("A14B2D1_CHECK_PASS "+tag);return true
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
    print("A14B2D1_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"gear":gear,"master_blocked":v["master_blocked"],"real_player_bound":v["real_player_bound"]}))
func capture(stem: String) -> bool:
    if capture_root.is_empty(): return true
    var t: int=Time.get_ticks_usec()
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    var ok: bool=img!=null and not img.is_empty() and img.save_png(capture_root.path_join(stem+".png"))==OK
    print("A14B2D1_SHOT "+stem+" ms="+str(float(Time.get_ticks_usec()-t)/1000.0))
    return ok
func sell_one(iid: int,price: int,gen: int,high: bool) -> bool:
    var prefix: String="BLUE_" if high else "GREEN_"
    if not check(tap(page().find_child("FabaoInstance_"+str(iid),true,false),"idSaleCellTouch"),prefix+"SELECT"): return false
    var footer: Control=page().get("_sale_footer") as Control
    if not check(footer.get_node("idSellMoney").text==str(price),prefix+"QUOTE"): return false
    if not check(await capture(prefix+"Before"),prefix+"PRE_CAPTURE"): return false
    if not check(tap(footer,"idOk"),prefix+"SUBMIT"): return false
    if high:
        if not check(is_instance_valid(page().get("_sale_modal")) and page().call("a14b2d1_pending").is_empty(),"BLUE_MODAL"): return false
        if mode=="COMMIT":
            if not check(tap(page().get("_sale_modal"),"idCloseBtn") and page().call("a14b2d1_pending").is_empty() and int(view()["generation"])==gen,"BLUE_CANCEL"): return false
            if not check(tap(footer,"idOk") and is_instance_valid(page().get("_sale_modal")),"BLUE_REOPEN_MODAL"): return false
        if not check(await capture("BLUE_Confirm"),"BLUE_CONFIRM_CAPTURE"): return false
        if not check(tap(page().get("_sale_modal"),"idOk"),"BLUE_CONFIRM"): return false
    var q: Dictionary=page().call("a14b2d1_pending")
    if not check(not q.is_empty() and same(q["packet"],{"m_fabao_inst_ids":[iid]}) and int(q["generation"])==gen and q["confirmed"]==high and int(q["money"])==price,prefix+"NATIVE_1065",q): return false
    if mode=="COMMIT":
        var before: Dictionary=view()
        if not check(not page().call("a14b2d1_accept","wrong",1065,122,1,null).get("ok",false) and same(before,view()),prefix+"WRONG_TICKET"): return false
        if not check(not page().call("a14b2d1_accept",q["ticket"],1065,122,1,{}).get("ok",false) and same(before,view()),prefix+"BAD_BODY"): return false
    var result: Dictionary=page().call("a14b2d1_accept",q["ticket"],1065,122,1,null)
    if not check(result.get("ok",false) and result.get("published",false) and int(view()["generation"])==gen+1,prefix+"COMMIT",result.get("reason")): return false
    if not check(page().call("a14b2d1_pending").is_empty() and owner().call("runtime_gear",iid).is_empty() and page().find_child("FabaoInstance_"+str(iid),true,false)==null,prefix+"REFRESH"): return false
    if mode=="COMMIT":
        if not check(not page().call("a14b2d1_accept",q["ticket"],1065,122,1,null).get("ok",false) and int(view()["generation"])==gen+1,prefix+"DUPLICATE"): return false
    if not check(await capture(prefix+"After"),prefix+"POST_CAPTURE"): return false
    witness();return true
func _run() -> void:
    mode=OS.get_environment("JN_O11A14B2D1_MODE");capture_root=OS.get_environment("JN_O11A14B2D1_CAPTURE")
    main=load("res://Main.tscn").instantiate();root.add_child(main)
    await process_frame;await process_frame
    if not check(owner()==null and mode in ["COMMIT","REOPEN","VISUAL"],"UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}) and owner().call("a14b2d1_enabled"),"BIND"): return
    var v: Dictionary=view()
    if not check(int(v["generation"])==(89 if mode=="REOPEN" else 87) and v["master_blocked"]==14 and not v["real_player_bound"],"HEAD"): return
    if not check(open_list() and tap(page(),"idPage4") and int(page().get("_research_page"))==4,"SALE_TAB"): return
    if not check(page().find_child("FabaoInstance_709",true,false)==null and page().find_child("FabaoInstance_712",true,false)==null and page().find_child("FabaoInstance_703",true,false)==null,"OWNER_FILTER"): return
    if mode!="REOPEN":
        if mode=="COMMIT":
            if not check(owner().call("sale_ui_offer",{"m_fabao_inst_ids":[712]},true,87,v["token"]).is_empty() and owner().call("sale_ui_offer",{"m_fabao_inst_ids":[703]},true,87,v["token"]).is_empty(),"OWNER_DENIED"): return
        if not (await sell_one(706,15,87,false)): return
        if not (await sell_one(711,60,88,true)): return
    var head: Dictionary=view()
    if not check(int(head["generation"])==89 and int(head["state"]["resources"]["m_money"])==2682 and int(head["state"]["resources"]["m_gold"])==1,"FINAL_MONEY"): return
    if not check(head["state"]["bag"].size()==2 and owner().call("runtime_gear",706).is_empty() and owner().call("runtime_gear",711).is_empty() and not owner().call("runtime_gear",703).is_empty() and not owner().call("runtime_gear",704).is_empty(),"FINAL_BAG"): return
    if not check(int(owner().call("runtime_gear",709)["location"]["slot"])==2 and int(owner().call("runtime_gear",712)["location"]["slot"])==0,"EQUIPPED_UNCHANGED"): return
    if mode!="VISUAL":
        if not check(tap(page(),"idPage1") and tap(page().find_child("FabaoInstance_712",true,false),"idLianGong") and is_instance_valid(page().get("_enhance_detail")),"ENHANCE_ENTRY"): return
        if not check(tap(page().get("_enhance_detail"),"idWinClose") and tap(page(),"idPage3") and tap(page().find_child("FabaoInstance_712",true,false),"idSprite") and is_instance_valid(page().get("_develop_detail")),"DEVELOP_ENTRY"): return
    if mode=="REOPEN": witness()
    print("A14B2D1_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
