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
        push_error("A14B2D3B3_CHECK_FAIL "+tag+" "+JSON.stringify(detail));finish(2);return false
    checks+=1;print("A14B2D3B3_CHECK_PASS "+tag);return true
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
    for iid in [709,712,713,718,719,720,721,722,723,724,725]: gear[str(iid)]=owner().call("runtime_gear",iid)
    print("A14B2D3B3_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"gear":gear,"master_blocked":v["master_blocked"],"real_player_bound":v["real_player_bound"]}))
func capture(stem: String) -> bool:
    if capture_root.is_empty(): return true
    var t: int=Time.get_ticks_usec()
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    var ok: bool=img!=null and not img.is_empty() and img.save_png(capture_root.path_join(stem+".png"))==OK
    print("A14B2D3B3_SHOT "+stem+" ms="+str(float(Time.get_ticks_usec()-t)/1000.0))
    return ok
func cell(iid: int) -> Control:
    return page().find_child("AssistantInstance_"+str(iid),true,false) as Control
const PACKETS=[{"m_recipe_id":1237300201,"m_card_inst_id":[],"m_fabao_inst_id":[719,720,721,722,718],"m_equipFabao_SlotIdx":5,"m_fabao_to_card_inst_id":901},{"m_recipe_id":1247300001,"m_card_inst_id":[],"m_fabao_inst_id":[723],"m_equipFabao_SlotIdx":200,"m_fabao_to_card_inst_id":0}]
const ACKS=[{"m_gain_item":{"m_type":1,"m_item_id":237300201,"m_item_inst_id":724,"m_level":1},"m_return_item":{"m_gain_items":[]},"m_equipFabao_SlotIdx":5,"m_fabao_to_card_inst_id":901},{"m_type":1,"m_item_id":247300001,"m_item_inst_id":725,"m_level":1}]
func one(i: int) -> bool:
    var prefix: String="EQUIPPED_" if i==0 else "CROSS_"
    var iid: int=718 if i==0 else 723
    var gain: int=724+i
    var before: Dictionary=view()
    if not check(cell(iid)!=null and tap(cell(iid),"idFuMo") and is_instance_valid(page().get("_detail")),prefix+"UPGRADE_ENTRY"): return false
    var child: Control=page().get("_detail") as Control
    var p: Dictionary=child.get("projection")
    if not check(child.get("_o8f_enabled") and p.get("cost")==0 and int(p["edge"]["recipe_id"])==int(PACKETS[i]["m_recipe_id"]) and p["satisfy"] and bool(p["multi_material"])==(i==1),prefix+"SOURCE_RECIPE",p): return false
    if not check(await capture(prefix+"Before"),prefix+"PRE_CAPTURE"): return false
    if not check(tap(child,"idFabaoCreate"),prefix+"CREATE_BUTTON"): return false
    var q: Dictionary=page().call("a14b2d3b2_pending")
    if not check(not q.is_empty() and int(q["generation"])==95+i,prefix+"PENDING",q): return false
    var packet: Dictionary=q["packet"].duplicate(true)
    var ids: Array=packet["m_fabao_inst_id"].duplicate();ids.sort()
    var expected: Dictionary=PACKETS[i].duplicate(true);var want: Array=expected["m_fabao_inst_id"].duplicate();want.sort()
    var primary: int=int(packet["m_fabao_inst_id"].back());packet.erase("m_fabao_inst_id");expected.erase("m_fabao_inst_id")
    if not check(same(packet,expected) and same(ids,want) and primary==iid,prefix+"NATIVE_1059",q): return false
    var code: int=9002021 if i==0 else 9002006
    var ack: Dictionary=ACKS[i].duplicate(true)
    if mode=="COMMIT":
        var bad: Dictionary=ack.duplicate(true)
        if i==0: bad["m_equipFabao_SlotIdx"]=4
        else: bad["m_item_id"]=237300001
        if not check(not page().call("a14b2d3b2_accept",q["ticket"],1059,122,code,bad).get("ok",false) and same(before,view()),prefix+"BAD_ACK_DENIED"): return false
        if i==0:
            if not check(not page().call("a14b2d3b2_accept",q["ticket"],1059,122,9002006,ack["m_gain_item"]).get("ok",false) and same(before,view()),prefix+"SHORT_DENIED"): return false
    var result: Dictionary=page().call("a14b2d3b2_accept",q["ticket"],1059,122,code,ack)
    if not check(result.get("published",false) and int(view()["generation"])==96+i,prefix+"COMMIT_1059",result.get("reason")): return false
    if not check(page().call("a14b2d3b2_pending").is_empty() and not is_instance_valid(page().get("_detail")) and cell(gain)!=null and cell(iid)==null,prefix+"REFRESH"): return false
    if mode=="COMMIT":
        if not check(not page().call("a14b2d3b2_accept",q["ticket"],1059,122,code,ack).get("ok",false) and int(view()["generation"])==96+i,prefix+"DUPLICATE"): return false
    return check(await capture(prefix+"After"),prefix+"POST_CAPTURE")
func _run() -> void:
    mode=OS.get_environment("JN_O11A14B2D3B3_MODE");capture_root=OS.get_environment("JN_O11A14B2D3B3_CAPTURE")
    main=load("res://Main.tscn").instantiate();root.add_child(main)
    await process_frame;await process_frame
    if not check(owner()==null and mode in ["COMMIT","REOPEN","VISUAL"],"UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}) and owner().call("a14b2d3b3_enabled"),"BIND"): return
    var v: Dictionary=view()
    if not check(int(v["generation"])==(97 if mode=="REOPEN" else 94) and v["master_blocked"]==14 and not v["real_player_bound"],"HEAD"): return
    if mode!="REOPEN":
        var stock: Dictionary=owner().call("provision_a14b2d3b3_test",94,v["token"])
        if not check(stock.get("published",false) and int(view()["generation"])==95,"SETUP",stock.get("reason")): return
    if not check(open_list() and page().name=="NativePage_Assistant_A11I" and page().get("_d3b1_account")==owner(),"ASSISTANT_ENTRY"): return
    if mode!="REOPEN":
        if not await one(0): return
        if not await one(1): return
    var head: Dictionary=view()
    if not check(int(head["generation"])==97 and int(head["state"]["resources"]["m_money"])==2742 and int(head["state"]["resources"]["m_gold"])==1 and not head["state"]["resources"]["items"].has("441000005"),"FINAL_RESOURCES"): return
    var gone: bool=true
    for iid in [718,719,720,721,722,723]: gone=gone and owner().call("runtime_gear",iid).is_empty() and cell(iid)==null
    if not check(gone and cell(724)!=null and cell(725)!=null and head["state"]["bag"].size()==2,"FINAL_BAG"): return
    var a: Dictionary=owner().call("runtime_gear",724);var b: Dictionary=owner().call("runtime_gear",725)
    if not check(int(a.get("fid",0))==237300201 and a.get("location",{}).get("where")=="EQUIPPED" and int(a["location"]["card"])==901 and int(a["location"]["slot"])==5 and int(b.get("fid",0))==247300001 and b.get("location",{}).get("where")=="BAG","GAIN_OWNER"): return
    if not check(int(owner().call("runtime_gear",709)["location"]["slot"])==2 and int(owner().call("runtime_gear",712)["location"]["slot"])==0 and not owner().call("runtime_gear",713).is_empty(),"ORDINARY_UNCHANGED"): return
    if not check(tap(cell(725),"idCellTouch") and is_instance_valid(page().get("_detail")),"GAIN_DETAIL"): return
    if not check(tap(page().get("_detail"),"idWinClose") and tap(page(),"idPage2") and cell(725)!=null and cell(713)==null,"SALE_RETAINED"): return
    witness()
    print("A14B2D3B3_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
