extends SceneTree
var main: Node
var account: RefCounted
var store: RefCounted
var done: bool=false
var count: int=0
var mode: String
func _initialize() -> void:
    create_timer(180.0,true,false,true).timeout.connect(func():
        if not done: finish(3))
    call_deferred("_run")
func finish(code: int) -> void:
    if done: return
    done=true
    if is_instance_valid(main):
        main.call("_close_native_page")
        if main.get("_a5_ui_account")!=null and not main.call("detach_a5_test_ui"): code=2
        main.queue_free()
    quit(code)
func check(ok: bool,tag: String) -> bool:
    if not ok:
        push_error("93D6T5B3A_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T5B3A_CHECK_PASS "+tag);return true
func head() -> Dictionary: return account.call("account_view")
func same(a: Variant,b: Variant) -> bool: return store.call("_same",a,b)
func page() -> Control: return main.get("native_page_layer") as Control
func node_button(p: Node,id: String) -> BaseButton: return p.find_child(id,true,false) as BaseButton
func tap(p: Node,id: String) -> bool:
    var b: BaseButton=node_button(p,id)
    if b==null or b.disabled: return false
    b.pressed.emit();return true
func entry() -> bool:
    var b: BaseButton=main.get("quick_buttons").get("idZhenXing") as BaseButton
    if b==null: b=main.get("button_nodes").get("idZhenXing") as BaseButton
    if b==null or b.disabled: return false
    b.pressed.emit();return is_instance_valid(page())
func select_cell(i: int) -> bool:
    var c: Node=page().find_child("FormCell_"+str(i),true,false)
    return c!=null and tap(c,"idSprite")
func growth() -> Control: return page().get("_t5b2_eat_page") as Control
func rep() -> Dictionary: return growth().call("growth_report93")
func raw_card(iid: int) -> Dictionary:
    for c in head()["state"]["cards"]:
        if int(c["m_card_inst_id"])==iid: return c
    return {}
func packet(ids: Array,iid: int=902) -> Dictionary: return {"m_card_inst_id":iid,"m_target_card_inst_id":ids}
func quote(ids: Array,iid: int=902) -> Dictionary:
    var h: Dictionary=head();return account.call("t5b2_quote",packet(ids,iid),int(h["generation"]),str(h["token"]))
func shot(name_: String) -> bool:
    var path: String=OS.get_environment("JN_O13_T5B3A_SHOTS")
    if path.is_empty(): return true
    await process_frame;await RenderingServer.frame_post_draw
    var img: Image=root.get_texture().get_image()
    return img!=null and not img.is_empty() and img.save_png(path.path_join(name_+".png"))==OK
func attrs() -> Dictionary:
    var p: Dictionary=account.call("attributes",902)
    return {"hp":int(p.get("hp",0)),"att":int(p.get("att",0)),"def":int(p.get("def",0))}
func power_ok(expected: int) -> bool:
    var d: Dictionary=page().call("relation_power_report93")
    var l: Label=page().find_child("idZhandouli",true,false) as Label
    print("93D6T5B3A_PAGE "+JSON.stringify(d))
    return int(d.get("iid",0))==902 and int(d.get("generation",0))==int(head()["generation"]) and d.get("token","")==head()["token"] and int(d.get("power",0))==expected and l!=null and l.text==str(expected)
func _run() -> void:
    mode=OS.get_environment("JN_O13_T5B3A_MODE")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var h: Dictionary=head()
    if not check(int(h["generation"])==(207 if mode=="COMMIT" else 211) and account.call("t5b2_view_scope") and store.call("t5b3a_scope") and not account.call("support93_ui_scope"),"HEAD"): return
    if mode=="COMMIT":
        if not check(same(attrs(),{"hp":4486,"att":4115,"def":1495}) and int(raw_card(902)["m_exp"])==0 and not raw_card(13002).is_empty(),"BASE"): return
        if not check(not account.call("t5b2_can_issue",207) and account.call("t5b2_issue",packet([13002]),207,str(h["token"])).is_empty(),"OLD_TERMINAL"): return
        var r: Dictionary=account.call("t5b3a_stock",207,str(h["token"]))
        if not check(r.get("published",false) and int(head()["generation"])==208 and same(attrs(),{"hp":4486,"att":4115,"def":1495}),"STOCK"): return
        h=head()
        if not check(same(account.call("t5b2_candidates",902,208,str(h["token"])),[13002,13003,13004]),"CANDIDATES"): return
        if not check(same(quote([13002]),{"cost":200,"gain_exp":150,"preview_level":2,"preview_exp":150,"high_quality":false}) and quote([13002,13002]).is_empty() and quote([901]).is_empty(),"NO_LEVEL_QUOTE"): return
        if not check(entry() and select_cell(0) and power_ok(904),"FORM_ENTRY"): return
        if not check(tap(page(),"idLianGong") and is_instance_valid(growth()) and int(rep()["level"])==2 and rep()["missing"].is_empty(),"UPGRADE_ENTRY"): return
        var steps: Array=[[13002,2,150,200,904,4486,4115,1495],[13003,3,100,200,928,4683,4213,1559],[13004,4,0,300,952,4880,4311,1623]]
        for i in range(steps.size()):
            var step: Array=steps[i];var id: int=int(step[0]);var gen: int=208+i;var tag: String=str(i+1)
            h=head()
            if not check(int(h["generation"])==gen and account.call("t5b2_can_issue",gen) and same(rep()["selected"],[]),"READY_"+tag): return
            if not check(tap(growth(),"MaterialSlot_1") and is_instance_valid(growth().get("_picker93")),"PICKER_"+tag): return
            var pick: Control=growth().get("_picker93") as Control
            var cell: Node=pick.find_child("CardInstance_"+str(id),true,false)
            if not check(cell!=null and tap(cell,"idRowTap") and tap(pick,"idGo") and same(rep()["selected"],[id]) and same(h,head()),"SELECT_"+tag): return
            if not check(same(rep()["quote"],{"cost":step[3],"gain_exp":150,"preview_level":step[1],"preview_exp":step[2],"high_quality":false}),"QUOTE_"+tag): return
            if not check(tap(growth(),"idEatCard") and not rep()["request"].is_empty() and same(h,head()),"ISSUE_"+tag): return
            var ticket: String=str(rep()["request"]["ticket"])
            var bad: Dictionary=growth().call("accept_receipt93",ticket,1055,122,9002010,{"m_new_level":step[1],"m_new_exp":int(step[2])+1})
            if not check(not bad.get("published",false) and same(h,head()) and not rep()["request"].is_empty(),"WRONG_EXP_"+tag): return
            r=growth().call("accept_receipt93",ticket,1055,122,9002010,{"m_new_level":step[1],"m_new_exp":step[2]})
            if not check(r.get("published",false) and int(head()["generation"])==gen+1 and int(rep()["level"])==step[1] and int(rep()["exp"])==step[2] and rep()["selected"].is_empty(),"COMMIT_"+tag): return
            if not check(raw_card(id).is_empty() and same(attrs(),{"hp":step[5],"att":step[6],"def":step[7]}) and int(h["state"]["resources"]["m_money"])-int(head()["state"]["resources"]["m_money"])==step[3] and same(h["state"]["forms"],head()["state"]["forms"]),"ASSETS_"+tag): return
            bad=account.call("t5b2_accept",ticket,1055,122,9002010,{"m_new_level":step[1],"m_new_exp":step[2]})
            if not check(not bad.get("published",false) and int(head()["generation"])==gen+1,"LATE_"+tag): return
            if not check(tap(growth(),"idWinClose") and not is_instance_valid(growth()) and power_ok(int(step[4])),"RETURN_"+tag): return
            if not check(tap(page(),"idLianGong") and is_instance_valid(growth()) and int(rep()["level"])==step[1] and int(rep()["exp"])==step[2],"REENTER_"+tag): return
        if not check(node_button(growth(),"idEatCard").disabled and not account.call("t5b2_can_issue",211) and rep()["eligible"].is_empty(),"TERMINAL"): return
        if not check(tap(growth(),"idWinClose") and int(head()["state"]["resources"]["m_money"])==1742,"FINAL"): return
    else:
        if not check(raw_card(13002).is_empty() and raw_card(13003).is_empty() and raw_card(13004).is_empty() and int(raw_card(902)["m_level"])==4 and int(raw_card(902)["m_exp"])==0,"DISK_CARDS"): return
        if not check(same(attrs(),{"hp":4880,"att":4311,"def":1623}) and int(h["state"]["resources"]["m_money"])==1742,"DISK_ATTR"): return
        if not check(entry() and select_cell(0) and power_ok(952),"DISK_FORM"): return
        if not check(tap(page(),"idLianGong") and is_instance_valid(growth()) and int(rep()["level"])==4 and int(rep()["exp"])==0 and node_button(growth(),"idEatCard").disabled,"DISK_PAGE"): return
        if not check(tap(growth(),"idWinClose") and same(h,head()),"DISK_NO_WRITE"): return
    print("93D6T5B3A_PASS mode="+mode+" checks="+str(count));finish(0)
