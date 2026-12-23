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
        push_error("A14B2D2_CHECK_FAIL "+tag+" "+JSON.stringify(detail));finish(2);return false
    checks+=1;print("A14B2D2_CHECK_PASS "+tag);return true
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
    for iid in [703,704,709,712,713]: gear[str(iid)]=owner().call("runtime_gear",iid)
    print("A14B2D2_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"gear":gear,"master_blocked":v["master_blocked"],"real_player_bound":v["real_player_bound"]}))
func capture(stem: String) -> bool:
    if capture_root.is_empty(): return true
    var t: int=Time.get_ticks_usec()
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    var ok: bool=img!=null and not img.is_empty() and img.save_png(capture_root.path_join(stem+".png"))==OK
    print("A14B2D2_SHOT "+stem+" ms="+str(float(Time.get_ticks_usec()-t)/1000.0))
    return ok
func _run() -> void:
    mode=OS.get_environment("JN_O11A14B2D2_MODE");capture_root=OS.get_environment("JN_O11A14B2D2_CAPTURE")
    main=load("res://Main.tscn").instantiate();root.add_child(main)
    await process_frame;await process_frame
    if not check(owner()==null and mode in ["COMMIT","REOPEN","VISUAL"],"UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}) and owner().call("a14b2d2_enabled"),"BIND"): return
    var v: Dictionary=view()
    if not check(int(v["generation"])==(91 if mode=="REOPEN" else 89) and v["master_blocked"]==14 and not v["real_player_bound"],"HEAD"): return
    if mode!="REOPEN":
        var stock: Dictionary=owner().call("provision_a14b2d2_test",89,v["token"])
        if not check(stock.get("ok",false) and stock.get("published",false) and int(view()["generation"])==90,"SETUP",stock.get("reason")): return
    if not check(open_list() and tap(page(),"idPage2") and int(page().get("_research_page"))==2,"RESEARCH_TAB"): return
    if mode!="REOPEN":
        var cell: Control=page().find_child("ResearchConfig_221111001",true,false) as Control
        if not check(is_instance_valid(cell) and cell.get_node("idCreateNotEnough").text=="可研制","RECIPE_READY"): return
        if not check(tap(cell,"idSprite") and is_instance_valid(page().get("_research_detail")),"NATIVE_DETAIL"): return
        var child: Control=page().get("_research_detail") as Control
        if not check(await capture("Research_Before"),"PRE_CAPTURE"): return
        if not check(tap(child,"idFabaoCreate"),"CREATE_BUTTON"): return
        var q: Dictionary=page().call("a14b2d2_pending")
        var packet: Dictionary={"m_recipe_id":1221111001,"m_card_inst_id":[],"m_fabao_inst_id":[],"m_equipFabao_SlotIdx":200,"m_fabao_to_card_inst_id":0}
        if not check(not q.is_empty() and same(q["packet"],packet) and int(q["generation"])==90,"NATIVE_1059",q): return
        var ack: Dictionary={"m_type":1,"m_item_id":221111001,"m_item_inst_id":713,"m_level":1}
        if mode=="COMMIT":
            var before: Dictionary=view()
            if not check(not page().call("a14b2d2_accept","wrong",1059,122,9002006,ack).get("ok",false) and same(before,view()),"WRONG_TICKET"): return
            var bad: Dictionary=ack.duplicate(true);bad["m_item_id"]=221111101
            if not check(not page().call("a14b2d2_accept",q["ticket"],1059,122,9002006,bad).get("ok",false) and same(before,view()),"WRONG_GAIN"): return
        var result: Dictionary=page().call("a14b2d2_accept",q["ticket"],1059,122,9002006,ack)
        if not check(result.get("ok",false) and result.get("published",false) and int(view()["generation"])==91,"COMMIT_1059",result.get("reason")): return
        if not check(page().call("a14b2d2_pending").is_empty() and not is_instance_valid(page().get("_research_detail")),"DETAIL_CLOSED"): return
        var after: Control=page().find_child("ResearchConfig_221111001",true,false) as Control
        if not check(is_instance_valid(after) and after.get_node("idCreateNotEnough").text=="缺少图纸","RECIPE_REFRESH"): return
        if mode=="COMMIT":
            if not check(not page().call("a14b2d2_accept",q["ticket"],1059,122,9002006,ack).get("ok",false) and int(view()["generation"])==91,"DUPLICATE"): return
    var head: Dictionary=view()
    if not check(int(head["generation"])==91 and int(head["state"]["resources"]["m_money"])==2682 and int(head["state"]["resources"]["m_gold"])==1,"FINAL_MONEY"): return
    if not check(same(head["state"]["resources"]["items"],{"8001":14}) and same(head["state"]["resources"]["chips"],{"655101001":3}),"FINAL_STOCK"): return
    var gear: Dictionary=owner().call("runtime_gear",713)
    if not check(head["state"]["bag"].size()==3 and int(gear.get("fid",0))==221111001 and int(gear.get("level",0))==1 and gear.get("location",{}).get("where")=="BAG","GAIN_BAG"): return
    if not check(int(owner().call("runtime_gear",709)["location"]["slot"])==2 and int(owner().call("runtime_gear",712)["location"]["slot"])==0,"EQUIPPED_UNCHANGED"): return
    if not check(tap(page(),"idPage1") and is_instance_valid(page().find_child("FabaoInstance_713",true,false)),"OWNED_LIST"): return
    if mode!="REOPEN":
        if not check(await capture("Research_After"),"POST_CAPTURE"): return
    if mode!="VISUAL":
        if not check(tap(page(),"idPage4") and int(page().get("_research_page"))==4,"SALE_ENTRY"): return
    witness()
    print("A14B2D2_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
