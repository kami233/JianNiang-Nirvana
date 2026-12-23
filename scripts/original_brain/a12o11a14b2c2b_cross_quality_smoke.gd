extends SceneTree
# Main.tscn, native controls, the same A11B/A13B account. No alternate game project.
var main: Node
var checks: int=0
var finished: bool=false
var mode: String=""
var capture_root: String=""
const PACKETS=[{"m_card_inst_id":[],"m_equipFabao_SlotIdx":200,"m_fabao_inst_id":[707],"m_fabao_to_card_inst_id":0,"m_recipe_id":1231111001},{"m_card_inst_id":[],"m_equipFabao_SlotIdx":0,"m_fabao_inst_id":[710],"m_fabao_to_card_inst_id":901,"m_recipe_id":1231111001}]
const ACKS=[{"m_item_id":231111001,"m_item_inst_id":711,"m_level":1,"m_type":1},{"m_equipFabao_SlotIdx":0,"m_fabao_to_card_inst_id":901,"m_gain_item":{"m_item_id":231111001,"m_item_inst_id":712,"m_level":1,"m_type":1},"m_return_item":{"m_gain_items":[]}}]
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
        push_error("A14B2C2B_CHECK_FAIL "+tag+" "+JSON.stringify(detail));finish(2);return false
    checks+=1;print("A14B2C2B_CHECK_PASS "+tag);return true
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
func open_upgrade(iid: int) -> Control:
    if not tap(page().find_child("FabaoInstance_"+str(iid),true,false),"idFuMo"): return null
    return page().get("_upgrade_detail") as Control
func witness() -> void:
    var v: Dictionary=view()
    var gear: Dictionary={}
    for iid in [703,704,706,707,709,710,711,712]: gear[str(iid)]=owner().call("runtime_gear",iid)
    print("A14B2C2B_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"gear":gear,"master_blocked":v["master_blocked"],"real_player_bound":v["real_player_bound"]}))
func capture(stem: String) -> bool:
    if capture_root.is_empty(): return true
    var t: int=Time.get_ticks_usec()
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    var ok: bool=img!=null and not img.is_empty() and img.save_png(capture_root.path_join(stem+".png"))==OK
    print("A14B2C2B_SHOT "+stem+" ms="+str(float(Time.get_ticks_usec()-t)/1000.0))
    return ok
func cross_one(i: int) -> bool:
    var prefix: String="BAG_" if i==0 else "EQUIPPED_"
    var iid: int=707 if i==0 else 710
    var out_id: int=711 if i==0 else 712
    var packet: Dictionary=PACKETS[i]
    var ack: Dictionary=ACKS[i]
    var response: int=9002006 if i==0 else 9002021
    var d: Control=open_upgrade(iid)
    if not check(is_instance_valid(d),prefix+"NATIVE_UPGRADE"): return false
    var proj: Dictionary=d.get("projection")
    if not check(int(proj["edge"]["recipe_id"])==1231111001 and proj.get("multi_material",false) and proj["materials"].size()==4 and int(proj["cost"])==10000 and proj["satisfy"] and not proj["warning"],prefix+"SOURCE_PROJECTION",proj): return false
    if not check(await capture(prefix+"Before"),prefix+"PRE_CAPTURE"): return false
    if not check(tap(d,"idFabaoCreate"),prefix+"REQUEST_BUTTON"): return false
    var q: Dictionary=page().call("a14b2c_pending")
    if not check(not q.is_empty() and same(q.get("packet"),packet) and int(q["generation"])==85+i,prefix+"NATIVE_1059",q): return false
    if mode=="COMMIT":
        var current: Dictionary=view()
        if not check(not page().call("a14b2c_accept","wrong",1059,122,response,ack).get("ok",false) and same(view(),current),prefix+"WRONG_TICKET"): return false
        if i==1:
            if not check(not page().call("a14b2c_accept",q["ticket"],1059,122,9002006,ack["m_gain_item"]).get("ok",false) and same(view(),current),prefix+"SHORT_ACK_DENIED"): return false
            var wrong: Dictionary=ack.duplicate(true);wrong["m_equipFabao_SlotIdx"]=2
            if not check(not page().call("a14b2c_accept",q["ticket"],1059,122,response,wrong).get("ok",false) and same(view(),current),prefix+"WRONG_SLOT_DENIED"): return false
        var bad: Dictionary=ack.duplicate(true)
        if i==0: bad["m_item_inst_id"]=iid
        else: bad["m_gain_item"]["m_item_inst_id"]=iid
        if not check(not page().call("a14b2c_accept",q["ticket"],1059,122,response,bad).get("ok",false) and same(view(),current),prefix+"BAD_GAIN_ATOMIC"): return false
    var res: Dictionary=page().call("a14b2c_accept",q["ticket"],1059,122,response,ack)
    if not check(res.get("ok",false) and res.get("published",false) and int(view()["generation"])==86+i,prefix+"COMMIT_1059",res.get("reason")): return false
    if not check(page().call("a14b2c_pending").is_empty() and not is_instance_valid(page().get("_upgrade_detail")),prefix+"RETURN_LIST"): return false
    if mode=="COMMIT":
        if not check(not page().call("a14b2c_accept",q["ticket"],1059,122,response,ack).get("ok",false) and int(view()["generation"])==86+i,prefix+"DUPLICATE_DENIED"): return false
    var out: Dictionary=owner().call("runtime_gear",out_id)
    if not check(not out.is_empty() and int(out["fid"])==231111001 and int(out["level"])==1 and int(out["enchant_level"])==0 and out["location"]["where"]==("BAG" if i==0 else "EQUIPPED") and (i==0 or (int(out["location"]["card"])==901 and int(out["location"]["slot"])==0)) and owner().call("runtime_gear",iid).is_empty(),prefix+"GAIN_OWNER",out): return false
    if not check(page().find_child("FabaoInstance_"+str(out_id),true,false)!=null and page().find_child("FabaoInstance_"+str(iid),true,false)==null,prefix+"LIST_REFRESH"): return false
    if not check(await capture(prefix+"After"),prefix+"POST_CAPTURE"): return false
    witness()
    return true
func _run() -> void:
    mode=OS.get_environment("JN_O11A14B2C2B_MODE");capture_root=OS.get_environment("JN_O11A14B2C2B_CAPTURE")
    main=load("res://Main.tscn").instantiate();root.add_child(main)
    await process_frame;await process_frame
    if not check(owner()==null and mode in ["COMMIT","REOPEN","VISUAL"],"UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}) and owner().call("a14b2c2b_enabled"),"BIND"): return
    var v: Dictionary=view()
    if not check(int(v["generation"])==(87 if mode=="REOPEN" else 84) and v["master_blocked"]==14 and not v["real_player_bound"],"HEAD",v.get("generation")): return
    if mode!="REOPEN":
        if mode=="COMMIT":
            if not check(owner().call("upgrade_ui_offer",PACKETS[0],84,v["token"]).is_empty(),"LOW_LEVEL_DENIED"): return
        var setup: Dictionary=owner().call("provision_a14b2c2b_test",84,v["token"])
        if not check(setup.get("ok",false) and setup.get("published",false) and int(view()["generation"])==85,"TEST_SETUP",setup.get("reason")): return
        witness()
        if not check(open_list(),"LIST"): return
        if not (await cross_one(0)): return
        if not (await cross_one(1)): return
    else:
        if not check(open_list(),"LIST"): return
    var head: Dictionary=view()
    if not check(int(head["generation"])==87 and int(head["state"]["resources"]["m_money"])==2607 and int(head["state"]["resources"]["m_gold"])==1 and same(head["state"]["resources"]["items"],{"8001":14}),"FINAL_RESOURCES"): return
    var a: Dictionary=owner().call("runtime_gear",711)
    var b: Dictionary=owner().call("runtime_gear",712)
    var prev: Dictionary=owner().call("runtime_gear",709)
    if not check(not a.is_empty() and a["location"]["where"]=="BAG" and not b.is_empty() and b["location"]["where"]=="EQUIPPED" and int(b["location"]["card"])==901 and int(b["location"]["slot"])==0 and owner().call("runtime_gear",707).is_empty() and owner().call("runtime_gear",710).is_empty(),"FINAL_OWNERS"): return
    if not check(not prev.is_empty() and int(prev["fid"])==231111101 and int(prev["location"]["card"])==901 and int(prev["location"]["slot"])==2,"OLD_GAIN_UNCHANGED",prev): return
    if mode!="VISUAL":
        var cell: Node=page().find_child("FabaoInstance_712",true,false)
        if not check(tap(cell,"idLianGong") and is_instance_valid(page().get("_enhance_detail")),"ENHANCE_ENTRY"): return
        if not check(tap(page().get("_enhance_detail"),"idWinClose") and tap(page(),"idPage3") and tap(page().find_child("FabaoInstance_712",true,false),"idSprite") and is_instance_valid(page().get("_develop_detail")),"DEVELOP_ENTRY"): return
        main.call("_close_native_page");await process_frame;await process_frame
        var entry: BaseButton=main.get("quick_buttons").get("idJianJi") as BaseButton
        if entry==null: entry=main.get("button_nodes").get("idJianJi") as BaseButton
        if not check(entry!=null and not entry.disabled,"ROSTER_ENTRY"): return
        entry.pressed.emit()
        if not check(is_instance_valid(page()) and page().has_method("detail_read"),"ROSTER_PAGE"): return
        var detail: Dictionary=page().call("detail_read",901)
        var slots: Array=detail.get("slots",[])
        if not check(detail.get("render_ok",false) and detail.get("token")==head["token"] and int(detail.get("generation",0))==87 and slots.size()==6 and slots[0].get("equipped",false) and int(slots[0]["fabao"]["m_fabao_inst_id"])==712 and slots[2].get("equipped",false) and int(slots[2]["fabao"]["m_fabao_inst_id"])==709,"DETAIL_READBACK",detail.get("reason")): return
    if mode=="REOPEN": witness()
    print("A14B2C2B_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
