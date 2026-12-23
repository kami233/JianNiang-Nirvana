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
        push_error("93D6T5B2_CHECK_FAIL "+tag);finish(2);return false
    count+=1;print("93D6T5B2_CHECK_PASS "+tag);return true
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
    var path: String=OS.get_environment("JN_O13_T5B2_SHOTS")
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
    print("93D6T5B2_PAGE "+JSON.stringify(d))
    return int(d.get("iid",0))==902 and int(d.get("generation",0))==int(head()["generation"]) and d.get("token","")==head()["token"] and int(d.get("power",0))==expected and l!=null and l.text==str(expected)
func _run() -> void:
    mode=OS.get_environment("JN_O13_T5B2_MODE")
    if not check(mode in ["COMMIT","REOPEN"],"MODE"): return
    main=load("res://Main.tscn").instantiate();root.add_child(main);await process_frame;await process_frame
    var path: String=OS.get_environment("JN_O9D_SANDBOX_ROOT").path_join("JN_A11O9D_o9e_cb_a2_account")
    if not check(main.call("bind_a5_test_ui",path,{}),"BIND"): return
    account=main.get("_a5_ui_account") as RefCounted;store=account.get("_store") as RefCounted
    var h: Dictionary=head()
    if not check(int(h["generation"])==(205 if mode=="COMMIT" else 207) and account.call("t5b2_view_scope") and not account.call("support93_ui_scope"),"HEAD"): return
    if mode=="COMMIT":
        if not check(same(attrs(),{"hp":4289,"att":4017,"def":1431}),"BASE_ATTR"): return
        if not check(account.call("t5b2_entry",902) and not account.call("t5b2_entry",901) and not account.call("t5b2_entry",935) and account.call("t5b2_entry",905),"TARGET_RULES"): return
        if not check(quote([901]).is_empty() and quote([903]).is_empty() and quote([935]).is_empty(),"MATERIAL_FENCE"): return
        var r: Dictionary=account.call("t5b2_stock",205,str(h["token"]))
        if not check(r.get("published",false) and int(head()["generation"])==206 and raw_card(13001).size()>0 and raw_card(13002).size()>0,"STOCK"): return
        h=head()
        if not check(same(attrs(),{"hp":4289,"att":4017,"def":1431}) and same(account.call("t5b2_candidates",902,206,str(h["token"])),[13001,13002]),"CANDIDATES"): return
        if not check(same(quote([13001]),{"cost":100,"gain_exp":150,"preview_level":2,"preview_exp":0,"high_quality":false}) and same(quote([13001,13002]),{"cost":200,"gain_exp":300,"preview_level":2,"preview_exp":150,"high_quality":false}),"QUOTE_1_2"): return
        if not check(quote([13001,13001]).is_empty() and quote([902]).is_empty() and quote([13001],901).is_empty() and account.call("t5b2_quote",packet([13001]),205,str(h["token"])).is_empty(),"QUOTE_FENCES"): return
        if not check(entry() and select_cell(0) and power_ok(880),"FORM_ENTRY"): return
        if not check(tap(page(),"idLianGong") and is_instance_valid(growth()) and not page().get("_panel").visible,"UPGRADE_ENTRY"): return
        if not check(int(rep()["main"])==902 and int(rep()["level"])==1 and rep()["missing"].is_empty() and same(h,head()),"PAGE_OWNER"): return
        if not check(tap(growth(),"idAutoSelect") and same(rep()["selected"],[13001,13002]) and same(h,head()),"AUTO_DRAFT"): return
        if not check(tap(growth(),"MaterialSlot_1") and is_instance_valid(growth().get("_picker93")),"PICKER_ENTRY"): return
        var pick: Control=growth().get("_picker93") as Control
        var c: Node=pick.find_child("CardInstance_13002",true,false)
        if not check(c!=null and tap(c,"idRowTap") and tap(pick,"idGo") and same(rep()["selected"],[13001]) and same(h,head()),"PICKER_ONE"): return
        if not check(await shot("OrdinaryUpgradeDraft"),"SHOT_DRAFT"): return
        if not check(tap(growth(),"idEatCard") and not rep()["request"].is_empty() and same(h,head()),"ISSUE_NO_WRITE"): return
        var req_: Dictionary=rep()["request"];var ticket: String=str(req_["ticket"])
        if not check(int(req_["request_code"])==1055 and int(req_["dest"])==122 and same(req_["packet"],packet([13001])) and account.call("t5b2_issue",packet([13002]),206,str(h["token"])).is_empty(),"WIRE_BUSY"): return
        var bad: Dictionary=growth().call("accept_receipt93",ticket,1055,122,9002010,{"m_new_level":3,"m_new_exp":0})
        if not check(not bad.get("published",false) and same(h,head()) and not rep()["request"].is_empty(),"WRONG_RECEIPT"): return
        bad=growth().call("accept_receipt93","wrong",1055,122,9002010,{"m_new_level":2,"m_new_exp":0})
        if not check(not bad.get("published",false) and same(h,head()),"CORRELATION"): return
        bad=growth().call("accept_receipt93",ticket,1055,122,2,{})
        if not check(not bad.get("published",false) and rep()["request"].is_empty() and same(h,head()),"NG_NO_WRITE"): return
        if not check(tap(growth(),"idEatCard") and not rep()["request"].is_empty(),"REISSUE"): return
        ticket=str(rep()["request"]["ticket"])
        r=growth().call("accept_receipt93",ticket,1055,122,9002010,{"m_new_level":2,"m_new_exp":0})
        if not check(r.get("published",false) and int(head()["generation"])==207,"COMMIT"): return
        if not check(int(rep()["level"])==2 and int(rep()["exp"])==0 and rep()["published"] and rep()["selected"].is_empty(),"PAGE_REFRESH"): return
        if not check(raw_card(13001).is_empty() and not raw_card(13002).is_empty() and int(head()["state"]["resources"]["m_money"])==2442 and same(head()["state"]["forms"],h["state"]["forms"]),"ASSET_DELTA"): return
        if not check(same(attrs(),{"hp":4486,"att":4115,"def":1495}),"GROWN_ATTR"): return
        bad=account.call("t5b2_accept",ticket,1055,122,9002010,{"m_new_level":2,"m_new_exp":0})
        if not check(not bad.get("published",false) and int(head()["generation"])==207,"LATE_FENCE"): return
        if not check(tap(growth(),"idWinClose") and not is_instance_valid(growth()) and page().get("_panel").visible and power_ok(904),"FORM_RETURN"): return
        if not check(await shot("OrdinaryUpgradeReturned"),"SHOT_RETURN"): return
        if not check(select_cell(1) and node_button(page(),"idLianGong").disabled and select_cell(0) and power_ok(904),"SWITCH_REFRESH"): return
        if not check(tap(page(),"idLianGong") and is_instance_valid(growth()) and int(rep()["level"])==2 and node_button(growth(),"idEatCard").disabled and tap(growth(),"idWinClose"),"TERMINAL_FENCE"): return
    else:
        if not check(raw_card(13001).is_empty() and not raw_card(13002).is_empty() and int(raw_card(902)["m_level"])==2 and int(raw_card(902)["m_exp"])==0,"DISK_CARDS"): return
        if not check(int(h["state"]["resources"]["m_money"])==2442 and same(attrs(),{"hp":4486,"att":4115,"def":1495}),"DISK_ATTR"): return
        if not check(entry() and select_cell(0) and power_ok(904),"DISK_FORM"): return
        if not check(tap(page(),"idLianGong") and is_instance_valid(growth()) and int(rep()["level"])==2 and node_button(growth(),"idEatCard").disabled,"DISK_PAGE"): return
        if not check(tap(growth(),"idWinClose") and same(h,head()),"DISK_NO_WRITE"): return
    print("93D6T5B2_PASS mode="+mode+" checks="+str(count));finish(0)
