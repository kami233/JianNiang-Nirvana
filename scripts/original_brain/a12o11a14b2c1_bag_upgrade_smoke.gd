extends SceneTree
# Main.tscn, native controls, the same A11B/A13B account. No alternate game project.
var main: Node
var checks: int=0
var finished: bool=false
var mode: String=""
var capture_root: String=""
const PACKET={"m_recipe_id":1221111101,"m_card_inst_id":[],"m_fabao_inst_id":[705,701],"m_equipFabao_SlotIdx":200,"m_fabao_to_card_inst_id":0}
const ACK={"m_type":1,"m_item_id":221111101,"m_item_inst_id":707,"m_level":1}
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
        push_error("A14B2C1_CHECK_FAIL "+tag+" "+JSON.stringify(detail));finish(2);return false
    checks+=1;print("A14B2C1_CHECK_PASS "+tag);return true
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
func open_upgrade() -> Control:
    if not tap(page().find_child("FabaoInstance_701",true,false),"idFuMo"): return null
    return page().get("_upgrade_detail") as Control
func witness() -> void:
    var v: Dictionary=view()
    var gear: Dictionary={}
    for iid in [701,702,703,704,705,706,707]: gear[str(iid)]=owner().call("runtime_gear",iid)
    print("A14B2C1_WITNESS "+JSON.stringify({"generation":v["generation"],"token":v["token"],"state":v["state"],"gear":gear,"master_blocked":v["master_blocked"],"real_player_bound":v["real_player_bound"]}))
func capture(stem: String) -> bool:
    if capture_root.is_empty(): return true
    var t: int=Time.get_ticks_usec()
    await process_frame
    await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    var ok: bool=img!=null and not img.is_empty() and img.save_png(capture_root.path_join(stem+".png"))==OK
    print("A14B2C1_SHOT "+stem+" ms="+str(float(Time.get_ticks_usec()-t)/1000.0))
    return ok
func _run() -> void:
    mode=OS.get_environment("JN_O11A14B2C1_MODE");capture_root=OS.get_environment("JN_O11A14B2C1_CAPTURE")
    main=load("res://Main.tscn").instantiate();root.add_child(main)
    await process_frame;await process_frame
    if not check(owner()==null and mode in ["COMMIT","REOPEN","VISUAL"],"UNBOUND"): return
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}) and owner().call("a14b2c_enabled"),"BIND"): return
    var v: Dictionary=view()
    if not check(int(v["generation"])==(82 if mode=="REOPEN" else 80) and v["master_blocked"]==14 and not v["real_player_bound"],"HEAD",v.get("generation")): return
    if mode!="REOPEN":
        if mode=="COMMIT":
            if not check(owner().call("upgrade_ui_offer",PACKET,80,v["token"]).is_empty(),"LOW_LEVEL_DENIED"): return
        var setup: Dictionary=owner().call("provision_a14b2c_test",80,v["token"])
        if not check(setup.get("ok",false) and setup.get("published",false) and int(view()["generation"])==81,"TEST_SETUP",setup.get("reason")): return
        witness()
        if not check(open_list(),"LIST"): return
        var d: Control=open_upgrade()
        if not check(is_instance_valid(d),"NATIVE_UPGRADE"): return
        var projection: Dictionary=d.get("projection")
        if not check(int(projection["edge"]["recipe_id"])==1221111101 and int(projection["cost"])==5000 and projection["satisfy"] and not projection["warning"],"SOURCE_PROJECTION",projection): return
        if not check(await capture("Upgrade_Before"),"PRE_CAPTURE"): return
        if not check(tap(d,"idFabaoCreate"),"REQUEST_BUTTON"): return
        var q: Dictionary=page().call("a14b2c_pending")
        if not check(not q.is_empty() and same(q.get("packet"),PACKET) and int(q["generation"])==81,"NATIVE_1059",q): return
        if mode=="COMMIT":
            var current: Dictionary=view()
            if not check(not page().call("a14b2c_accept","wrong",1059,122,9002006,ACK).get("ok",false) and same(view(),current),"WRONG_TICKET"): return
            var bad: Dictionary=ACK.duplicate(true);bad["m_item_inst_id"]=702
            var denied: Dictionary=page().call("a14b2c_accept",q["ticket"],1059,122,9002006,bad)
            if not check(not denied.get("ok",false) and same(view(),current),"BAD_GAIN_ATOMIC",denied): return
        var result: Dictionary=page().call("a14b2c_accept",q["ticket"],1059,122,9002006,ACK)
        if not check(result.get("ok",false) and result.get("published",false) and int(view()["generation"])==82,"COMMIT_1059",result.get("reason")): return
        if not check(page().call("a14b2c_pending").is_empty() and not is_instance_valid(page().get("_upgrade_detail")),"RETURN_LIST"): return
        if mode=="COMMIT":
            if not check(not page().call("a14b2c_accept",q["ticket"],1059,122,9002006,ACK).get("ok",false) and int(view()["generation"])==82,"DUPLICATE_DENIED"): return
    else:
        if not check(open_list(),"LIST"): return
    var head: Dictionary=view()
    if not check(int(head["generation"])==82 and int(head["state"]["resources"]["m_money"])==2607 and int(head["state"]["resources"]["m_gold"])==1,"FINAL_RESOURCES"): return
    var out: Dictionary=owner().call("runtime_gear",707)
    var existing: Dictionary=owner().call("runtime_gear",702)
    if not check(not out.is_empty() and int(out["fid"])==221111101 and int(out["level"])==1 and out["location"]["where"]=="BAG" and owner().call("runtime_gear",701).is_empty() and owner().call("runtime_gear",705).is_empty(),"GAIN_AND_MATERIALS",out): return
    if not check(int(existing["level"])==20 and int(existing["enchant_level"])==4 and existing["location"]["where"]=="EQUIPPED" and int(existing["location"]["card"])==901 and int(existing["location"]["slot"])==2,"OLD_EQUIPPED_UNCHANGED",existing): return
    if not check(page().find_child("FabaoInstance_707",true,false)!=null and page().find_child("FabaoInstance_701",true,false)==null and page().find_child("FabaoInstance_705",true,false)==null,"LIST_REFRESH"): return
    if not check(await capture("Upgrade_After"),"POST_CAPTURE"): return
    if mode!="VISUAL":
        # One short positive entry regression, not the full historical suite.
        var cell: Node=page().find_child("FabaoInstance_702",true,false)
        if not check(tap(cell,"idLianGong") and is_instance_valid(page().get("_enhance_detail")),"ENHANCE_ENTRY"): return
        if not check(tap(page().get("_enhance_detail"),"idWinClose") and tap(page(),"idPage3") and tap(page().find_child("FabaoInstance_702",true,false),"idSprite") and is_instance_valid(page().get("_develop_detail")),"DEVELOP_ENTRY"): return
    witness()
    print("A14B2C1_PASS mode="+mode+" checks="+str(checks)+" master_blocked=14")
    finish(0)
