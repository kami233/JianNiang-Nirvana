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
        push_error("A14B2D3B2_CHECK_FAIL "+tag+" "+JSON.stringify(detail));finish(2);return false
    checks+=1;print("A14B2D3B2_CHECK_PASS "+tag);return true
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
    var entry: BaseButton=main.get("quick_buttons").get("idZhuShou") as BaseButton
    if entry==null: entry=main.get("button_nodes").get("idZhuShou") as BaseButton
    if entry==null or entry.disabled: return false
    entry.pressed.emit()
    return is_instance_valid(page())
func witness() -> void:
    var v: Dictionary=view()
    var gear: Dictionary={}
    for iid in [704,709,712,713,714,715,716,717,718]: gear[str(iid)]=owner().call("runtime_gear",iid)
    print("A14B2D3B2_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"gear":gear,"master_blocked":v["master_blocked"],"real_player_bound":v["real_player_bound"]}))
func capture(stem: String) -> bool:
    if capture_root.is_empty(): return true
    var t: int=Time.get_ticks_usec()
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    var ok: bool=img!=null and not img.is_empty() and img.save_png(capture_root.path_join(stem+".png"))==OK
    print("A14B2D3B2_SHOT "+stem+" ms="+str(float(Time.get_ticks_usec()-t)/1000.0))
    return ok
func cell(iid: int) -> Control:
    return page().find_child("AssistantInstance_"+str(iid),true,false) as Control
func _run() -> void:
    mode=OS.get_environment("JN_O11A14B2D3B2_MODE");capture_root=OS.get_environment("JN_O11A14B2D3B2_CAPTURE")
    main=load("res://Main.tscn").instantiate();root.add_child(main)
    await process_frame;await process_frame
    if not check(owner()==null and mode in ["COMMIT","REOPEN","VISUAL"],"UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}) and owner().call("a14b2d3b2_enabled"),"BIND"): return
    var v: Dictionary=view()
    if not check(int(v["generation"])==(94 if mode=="REOPEN" else 92) and v["master_blocked"]==14 and not v["real_player_bound"],"HEAD"): return
    if mode!="REOPEN":
        var stock: Dictionary=owner().call("provision_a14b2d3b2_test",92,v["token"])
        if not check(stock.get("published",false) and int(view()["generation"])==93,"SETUP",stock.get("reason")): return
    if not check(open_list() and page().name=="NativePage_Assistant_A11I" and page().get("_d3b1_account")==owner(),"ASSISTANT_ENTRY"): return
    if mode!="REOPEN":
        if not check(cell(704)!=null and cell(714)!=null and cell(717)!=null and cell(713)==null,"MATERIALS"): return
        if not check(tap(cell(704),"idFuMo") and is_instance_valid(page().get("_detail")),"UPGRADE_ENTRY"): return
        var child: Control=page().get("_detail") as Control
        var p: Dictionary=child.get("projection")
        if not check(child.get("_o8f_enabled") and p.get("cost")==0 and int(p["edge"]["recipe_id"])==1237300101 and p["candidates"].size()==4 and p["satisfy"],"SOURCE_RECIPE",p): return
        if not check(await capture("Assistant_Upgrade_Before"),"PRE_CAPTURE"): return
        if not check(tap(child,"idFabaoCreate"),"CREATE_BUTTON"): return
        var q: Dictionary=page().call("a14b2d3b2_pending")
        if not check(not q.is_empty() and int(q["generation"])==93,"PENDING",q): return
        var packet: Dictionary=q["packet"]
        var ids: Array=packet["m_fabao_inst_id"].duplicate();ids.sort()
        if not check(same(ids,[704,714,715,716,717]) and int(packet["m_fabao_inst_id"].back())==704 and int(packet["m_recipe_id"])==1237300101 and int(packet["m_fabao_to_card_inst_id"])==0 and int(packet["m_equipFabao_SlotIdx"])==200,"NATIVE_1059",q): return
        var ack: Dictionary={"m_type":1,"m_item_id":237300101,"m_item_inst_id":718,"m_level":1}
        if mode=="COMMIT":
            var before: Dictionary=view()
            var bad: Dictionary=ack.duplicate(true);bad["m_item_id"]=237300001
            if not check(not page().call("a14b2d3b2_accept","bad",1059,122,9002006,ack).get("ok",false) and not page().call("a14b2d3b2_accept",q["ticket"],1059,122,9002006,bad).get("ok",false) and same(before,view()),"BAD_ACK_DENIED"): return
        var result: Dictionary=page().call("a14b2d3b2_accept",q["ticket"],1059,122,9002006,ack)
        if not check(result.get("published",false) and int(view()["generation"])==94,"COMMIT_1059",result.get("reason")): return
        if not check(page().call("a14b2d3b2_pending").is_empty() and not is_instance_valid(page().get("_detail")) and cell(718)!=null,"REFRESH"): return
        if mode=="COMMIT":
            if not check(not page().call("a14b2d3b2_accept",q["ticket"],1059,122,9002006,ack).get("ok",false) and int(view()["generation"])==94,"DUPLICATE"): return
    var head: Dictionary=view()
    if not check(int(head["generation"])==94 and int(head["state"]["resources"]["m_money"])==2742 and int(head["state"]["resources"]["m_gold"])==1,"FINAL_RESOURCES"): return
    var gone: bool=true
    for iid in [704,714,715,716,717]: gone=gone and owner().call("runtime_gear",iid).is_empty() and cell(iid)==null
    if not check(gone and cell(718)!=null and head["state"]["bag"].size()==2,"FINAL_BAG"): return
    var gear: Dictionary=owner().call("runtime_gear",718)
    if not check(int(gear.get("fid",0))==237300101 and int(gear.get("level",0))==1 and gear.get("location",{}).get("where")=="BAG","GAIN_OWNER"): return
    if not check(int(owner().call("runtime_gear",709)["location"]["slot"])==2 and int(owner().call("runtime_gear",712)["location"]["slot"])==0 and not owner().call("runtime_gear",713).is_empty(),"ORDINARY_UNCHANGED"): return
    if mode!="REOPEN":
        if not check(await capture("Assistant_Upgrade_After"),"POST_CAPTURE"): return
    if not check(tap(cell(718),"idCellTouch") and is_instance_valid(page().get("_detail")),"GAIN_DETAIL"): return
    if not check(tap(page().get("_detail"),"idWinClose") and tap(page(),"idPage2") and cell(718)!=null and cell(713)==null,"SALE_RETAINED"): return
    witness()
    print("A14B2D3B2_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
